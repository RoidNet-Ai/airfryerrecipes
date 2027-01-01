/// The content model, read from assets/content.json. One entry per language,
/// so a screen never has to decide what to do when a translation is missing:
/// the loader refuses to start with one missing.
library;

class Localized {
  const Localized({
    required this.title,
    required this.body,
    this.note = '',
    this.items = const [],
    this.steps = const [],
    this.tip = '',
  });

  final String title;
  final List<String> body;
  final String note;
  final List<String> items;
  final List<String> steps;
  final String tip;

  static Localized from(Map<String, dynamic> m) => Localized(
        title: (m['title'] ?? m['name'] ?? '') as String,
        body: _strings(m['body']),
        note: (m['note'] ?? '') as String,
        items: _strings(m['ingredients']),
        steps: _strings(m['steps']),
        tip: (m['tip'] ?? '') as String,
      );

  static List<String> _strings(Object? value) {
    if (value is List) {
      return value.whereType<String>().toList(growable: false);
    }
    return const [];
  }
}

class Category {
  const Category({
    required this.id,
    required this.en,
    required this.ar,
    required this.icon,
  });

  final String id;
  final String en;
  final String ar;
  final String icon;

  String label(bool arabic) => arabic ? ar : en;

  factory Category.from(Map<String, dynamic> m) => Category(
        id: m['id'] as String,
        en: m['en'] as String,
        ar: m['ar'] as String,
        icon: (m['icon'] ?? 'dish') as String,
      );
}

class Recipe {
  const Recipe({
    required this.id,
    required this.categoryId,
    required this.tempC,
    required this.minutes,
    required this.maxMinutes,
    required this.serves,
    required this.preheat,
    required this.shake,
    required this.tags,
    required this.en,
    required this.ar,
  });

  final String id;
  final String categoryId;
  final int tempC;
  final int minutes;
  final int maxMinutes;
  final int serves;
  final bool preheat;
  final bool shake;
  final List<String> tags;
  final Localized en;
  final Localized ar;

  Localized text(bool arabic) => arabic ? ar : en;

  /// The range as one line, in Latin digits in both languages.
  String timeLabel() => minutes == maxMinutes ? '$minutes' : '$minutes-$maxMinutes';

  factory Recipe.from(Map<String, dynamic> m) => Recipe(
        id: m['id'] as String,
        categoryId: m['cat'] as String,
        tempC: (m['tempC'] as num).toInt(),
        minutes: (m['minutes'] as num).toInt(),
        maxMinutes: (m['timeMax'] as num?)?.toInt() ??
            (m['minutes'] as num).toInt(),
        serves: (m['serves'] as num?)?.toInt() ?? 2,
        preheat: (m['preheat'] ?? true) as bool,
        shake: (m['shake'] ?? false) as bool,
        tags: Localized._strings(m['tags']),
        en: Localized.from((m['en'] as Map).cast<String, dynamic>()),
        ar: Localized.from((m['ar'] as Map).cast<String, dynamic>()),
      );
}

class ChartFood {
  const ChartFood({
    required this.id,
    required this.categoryId,
    required this.tempC,
    required this.minutes,
    required this.maxMinutes,
    required this.shake,
    required this.state,
    required this.en,
    required this.ar,
  });

  final String id;
  final String categoryId;
  final int tempC;
  final int minutes;
  final int maxMinutes;
  final bool shake;

  /// raw, frozen or bakery: what you are starting from decides the time.
  final String state;
  final Localized en;
  final Localized ar;

  Localized text(bool arabic) => arabic ? ar : en;

  String timeLabel() => minutes == maxMinutes ? '$minutes' : '$minutes-$maxMinutes';

  factory ChartFood.from(Map<String, dynamic> m) => ChartFood(
        id: m['id'] as String,
        categoryId: m['cat'] as String,
        tempC: (m['tempC'] as num).toInt(),
        minutes: (m['min'] as num).toInt(),
        maxMinutes: (m['max'] as num).toInt(),
        shake: (m['shake'] ?? false) as bool,
        state: (m['state'] ?? 'raw') as String,
        en: Localized.from((m['en'] as Map).cast<String, dynamic>()),
        ar: Localized.from((m['ar'] as Map).cast<String, dynamic>()),
      );
}

class Guide {
  const Guide({
    required this.id,
    required this.icon,
    required this.en,
    required this.ar,
  });

  final String id;
  final String icon;
  final Localized en;
  final Localized ar;

  Localized text(bool arabic) => arabic ? ar : en;

  factory Guide.from(Map<String, dynamic> m) => Guide(
        id: m['id'] as String,
        icon: (m['icon'] ?? 'book') as String,
        en: Localized.from((m['en'] as Map).cast<String, dynamic>()),
        ar: Localized.from((m['ar'] as Map).cast<String, dynamic>()),
      );
}

/// The whole content pack, already parsed.
class ContentPack {
  const ContentPack({
    required this.categories,
    required this.recipes,
    required this.chart,
    required this.guides,
  });

  final List<Category> categories;
  final List<Recipe> recipes;
  final List<ChartFood> chart;
  final List<Guide> guides;

  Category? category(String id) {
    for (final c in categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  Recipe? recipe(String id) {
    for (final r in recipes) {
      if (r.id == id) return r;
    }
    return null;
  }

  factory ContentPack.from(Map<String, dynamic> m) => ContentPack(
        categories: (m['categories'] as List)
            .map((e) => Category.from((e as Map).cast<String, dynamic>()))
            .toList(growable: false),
        recipes: (m['recipes'] as List)
            .map((e) => Recipe.from((e as Map).cast<String, dynamic>()))
            .toList(growable: false),
        chart: (m['chart'] as List)
            .map((e) => ChartFood.from((e as Map).cast<String, dynamic>()))
            .toList(growable: false),
        guides: (m['guides'] as List)
            .map((e) => Guide.from((e as Map).cast<String, dynamic>()))
            .toList(growable: false),
      );
}
