import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/billing.dart';
import '../core/config/app_config.dart';
import '../core/l10n.dart';
import 'models.dart';
import 'spec.dart';

/// One line of the shopping list: the ingredient text and whether it is done.
class ShoppingLine {
  ShoppingLine(this.text, {this.recipeId = '', this.checked = false});

  final String text;
  final String recipeId;
  bool checked;

  Map<String, dynamic> toJson() =>
      {'text': text, 'recipe': recipeId, 'checked': checked};

  static ShoppingLine fromJson(Map<String, dynamic> m) => ShoppingLine(
        (m['text'] ?? '') as String,
        recipeId: (m['recipe'] ?? '') as String,
        checked: (m['checked'] ?? false) as bool,
      );
}

/// One entry in the cooking log: what was cooked and when.
class CookedEntry {
  CookedEntry(this.recipeId, this.at, {this.rating = 0});

  final String recipeId;
  final DateTime at;
  int rating;

  Map<String, dynamic> toJson() => {
        'recipe': recipeId,
        'at': at.toIso8601String(),
        'rating': rating,
      };

  static CookedEntry fromJson(Map<String, dynamic> m) => CookedEntry(
        (m['recipe'] ?? '') as String,
        DateTime.tryParse((m['at'] ?? '') as String) ?? DateTime(2026),
        rating: (m['rating'] as num?)?.toInt() ?? 0,
      );
}

/// Everything the screens read and change, in one place.
///
/// The free share is a rule, not a number typed per recipe: 35 percent of the
/// library, capped at 100 recipes, spread across the categories so no single
/// category is entirely locked. Pro unlocks the rest.
class AppController extends ChangeNotifier {
  AppController._(this.content, this._prefs) {
    _stringsEn = L('en');
    _stringsAr = L('ar');
  }

  final AppSpec spec = const AppSpec();
  final ContentPack content;
  final SharedPreferences _prefs;

  late final L _stringsEn;
  late final L _stringsAr;

  static const String _languageKey = 'language';
  static const String _unitsKey = 'units';
  static const String _favoritesKey = 'favorites';
  static const String _shoppingKey = 'shopping';
  static const String _cookedKey = 'cooked';
  static const String _freeCap = 'free_cap';

  String language = 'system';
  String units = 'C';
  Set<String> favorites = {};
  List<ShoppingLine> shopping = [];
  List<CookedEntry> cooked = [];

  L get strings => arabic ? _stringsAr : _stringsEn;
  bool get arabic => language == 'ar';

  static Future<AppController> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = await rootBundle.loadString('assets/content.json');
    final pack = ContentPack.from(jsonDecode(raw) as Map<String, dynamic>);
    final controller = AppController._(pack, prefs);
    controller._restore();
    Billing.isPro.addListener(controller._onPro);
    return controller;
  }

  @visibleForTesting
  static AppController forTest(ContentPack content, SharedPreferences prefs) {
    final controller = AppController._(content, prefs);
    controller._restore();
    return controller;
  }

  void _onPro() => notifyListeners();

  void _restore() {
    final forced = AppConfig.forcedLanguage;
    language = forced.isNotEmpty
        ? forced
        : (_prefs.getString(_languageKey) ?? 'system');
    units = _prefs.getString(_unitsKey) ?? 'C';
    favorites = (_prefs.getStringList(_favoritesKey) ?? const []).toSet();
    shopping = _decodeList(_prefs.getString(_shoppingKey))
        .map(ShoppingLine.fromJson)
        .toList();
    cooked =
        _decodeList(_prefs.getString(_cookedKey)).map(CookedEntry.fromJson).toList();
  }

  static List<Map<String, dynamic>> _decodeList(String? raw) {
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map>()
            .map((e) => e.cast<String, dynamic>())
            .toList();
      }
    } catch (_) {
      // A corrupted preference is not a reason to refuse to start: the app
      // opens with an empty list and the next write repairs it.
    }
    return const [];
  }

  Future<void> setLanguage(String value) async {
    language = value;
    await _prefs.setString(_languageKey, value);
    notifyListeners();
  }

  Future<void> setUnits(String value) async {
    units = value;
    await _prefs.setString(_unitsKey, value);
    notifyListeners();
  }

  /// Celsius is the number the content stores; Fahrenheit is a display of the
  /// same number, so the two can never disagree.
  String temp(int celsius) =>
      units == 'F' ? '${(celsius * 9 / 5 + 32).round()}°F' : '$celsius°C';

  Future<void> toggleFavorite(String id) async {
    if (!favorites.remove(id)) favorites.add(id);
    await _prefs.setStringList(_favoritesKey, favorites.toList());
    notifyListeners();
  }

  bool isFavorite(String id) => favorites.contains(id);

  // ---------------------------------------------------------------- free share

  /// How many recipes the free tier opens: 35 percent of the library, and
  /// never more than 100 however large the library grows.
  int get freeCount {
    final share = (content.recipes.length * 0.35).ceil();
    final cap = int.tryParse(_freeCap) ?? 100;
    return share < cap ? share : cap;
  }

  /// The free set is built per category, so every category shows something
  /// usable instead of the first category being free and the rest locked.
  late final Set<String> _free = _buildFreeSet();

  Set<String> _buildFreeSet() {
    final byCategory = <String, List<Recipe>>{};
    for (final recipe in content.recipes) {
      byCategory.putIfAbsent(recipe.categoryId, () => []).add(recipe);
    }
    final out = <String>{};
    for (final entry in byCategory.entries) {
      final take = (entry.value.length * 0.35).ceil();
      for (var i = 0; i < take && i < entry.value.length; i++) {
        out.add(entry.value[i].id);
      }
    }
    // The per-category rounding can land a little above the library share;
    // the cap is the promise, so trim back to it if it does.
    if (out.length > freeCount) {
      final keep = out.toList()..sort();
      out
        ..clear()
        ..addAll(keep.take(freeCount));
    }
    return out;
  }

  bool isFree(String recipeId) => _free.contains(recipeId);

  bool isUnlocked(String recipeId) => Billing.isPro.value || _free.contains(recipeId);

  int get freeShown => _free.length;

  // ------------------------------------------------------------------ shopping

  Future<void> addToShopping(Recipe recipe) async {
    final text = recipe.text(arabic);
    for (final line in text.items) {
      final exists = shopping.any(
        (s) => s.text == line && s.recipeId == recipe.id,
      );
      if (!exists) shopping.add(ShoppingLine(line, recipeId: recipe.id));
    }
    await _saveShopping();
  }

  Future<void> toggleShopping(int index) async {
    if (index < 0 || index >= shopping.length) return;
    shopping[index].checked = !shopping[index].checked;
    await _saveShopping();
  }

  Future<void> removeShopping(int index) async {
    if (index < 0 || index >= shopping.length) return;
    shopping.removeAt(index);
    await _saveShopping();
  }

  Future<void> clearShopping() async {
    shopping = [];
    await _saveShopping();
  }

  Future<void> _saveShopping() async {
    await _prefs.setString(
      _shoppingKey,
      jsonEncode(shopping.map((s) => s.toJson()).toList()),
    );
    notifyListeners();
  }

  String shoppingText() {
    final buffer = StringBuffer();
    for (final line in shopping) {
      buffer.writeln('${line.checked ? '[x]' : '[ ]'} ${line.text}');
    }
    return buffer.toString().trimRight();
  }

  // -------------------------------------------------------------------- cooked

  Future<void> logCooked(String recipeId, {int rating = 0}) async {
    cooked.insert(0, CookedEntry(recipeId, DateTime.now(), rating: rating));
    if (cooked.length > 200) cooked = cooked.take(200).toList();
    await _prefs.setString(
      _cookedKey,
      jsonEncode(cooked.map((c) => c.toJson()).toList()),
    );
    notifyListeners();
  }

  int get cookedCount => cooked.length;

  // ------------------------------------------------------------------ browsing

  List<Recipe> recipesIn(String categoryId) =>
      content.recipes.where((r) => r.categoryId == categoryId).toList();

  List<Recipe> search(String query, {String categoryId = ''}) {
    final q = query.trim().toLowerCase();
    return content.recipes.where((r) {
      if (categoryId.isNotEmpty && r.categoryId != categoryId) return false;
      if (q.isEmpty) return true;
      final en = r.en;
      final ar = r.ar;
      final haystack = [
        en.title,
        ar.title,
        en.note,
        ar.note,
        ...en.items,
        ...ar.items,
        ...r.tags,
      ].join(' ').toLowerCase();
      return haystack.contains(q);
    }).toList();
  }

  List<ChartFood> chartSearch(String query, {String categoryId = ''}) {
    final q = query.trim().toLowerCase();
    return content.chart.where((f) {
      if (categoryId.isNotEmpty && f.categoryId != categoryId) return false;
      if (q.isEmpty) return true;
      return '${f.en.title} ${f.ar.title} ${f.en.note} ${f.ar.note}'
          .toLowerCase()
          .contains(q);
    }).toList();
  }

  @override
  void dispose() {
    Billing.isPro.removeListener(_onPro);
    super.dispose();
  }
}
