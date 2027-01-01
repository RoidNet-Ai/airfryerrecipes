import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The content pack is the app. These tests read the same file the app ships
/// and refuse a pack that is missing a language, a step, or a sane number.
void main() {
  late Map<String, dynamic> pack;
  late List<dynamic> recipes;
  late List<dynamic> chart;
  late List<dynamic> guides;
  late List<dynamic> categories;

  setUpAll(() {
    final raw = File('assets/content.json').readAsStringSync();
    pack = jsonDecode(raw) as Map<String, dynamic>;
    recipes = pack['recipes'] as List<dynamic>;
    chart = pack['chart'] as List<dynamic>;
    guides = pack['guides'] as List<dynamic>;
    categories = pack['categories'] as List<dynamic>;
  });

  test('the pack has a real library, not a demo', () {
    expect(recipes.length, greaterThanOrEqualTo(60));
    expect(chart.length, greaterThanOrEqualTo(60));
    expect(guides.length, greaterThanOrEqualTo(10));
    expect(categories.length, greaterThanOrEqualTo(6));
  });

  test('every recipe is complete in both languages', () {
    for (final entry in recipes) {
      final r = entry as Map<String, dynamic>;
      final id = r['id'] as String;
      for (final lang in ['en', 'ar']) {
        final text = r[lang] as Map<String, dynamic>?;
        expect(text, isNotNull, reason: '$id has no $lang');
        expect((text!['title'] as String).trim(), isNotEmpty,
            reason: '$id $lang title');
        expect((text['note'] as String).trim(), isNotEmpty,
            reason: '$id $lang note');
        // A frozen bag of nuggets is one ingredient and saying otherwise
        // would be a lie. The library-level average below is what keeps this
        // from passing a stub pack.
        expect((text['ingredients'] as List), isNotEmpty,
            reason: '$id $lang ingredients');
        expect((text['steps'] as List).length, greaterThanOrEqualTo(3),
            reason: '$id $lang steps');
        expect((text['tip'] as String).trim(), isNotEmpty,
            reason: '$id $lang tip');
      }
    }
  });

  test('the library averages real ingredient lists, not one-liners', () {
    var lines = 0;
    for (final entry in recipes) {
      for (final lang in ['en', 'ar']) {
        lines += ((entry as Map)[lang]['ingredients'] as List).length;
      }
    }
    final average = lines / (recipes.length * 2);
    expect(average, greaterThanOrEqualTo(4),
        reason: 'average ingredients per recipe/language is $average');
  });

  test('ids are unique and every category is used', () {
    final ids = recipes.map((r) => (r as Map)['id'] as String).toList();
    expect(ids.toSet().length, ids.length);
    final used = recipes.map((r) => (r as Map)['cat'] as String).toSet();
    for (final c in categories) {
      expect(used, contains((c as Map)['id']), reason: 'category with no recipe');
    }
  });

  test('temperatures and times are inside what an air fryer can do', () {
    for (final entry in [...recipes, ...chart]) {
      final r = entry as Map<String, dynamic>;
      final temp = (r['tempC'] as num).toInt();
      expect(temp, inInclusiveRange(70, 230), reason: '${r['id']} temp');
      final min = (r['minutes'] as num?)?.toInt() ?? (r['min'] as num).toInt();
      final max = (r['timeMax'] as num?)?.toInt() ?? (r['max'] as num).toInt();
      expect(min, greaterThan(0), reason: '${r['id']} minutes');
      expect(max, greaterThanOrEqualTo(min), reason: '${r['id']} range');
    }
  });

  test('no Arabic-Indic digits anywhere in the content', () {
    final arabicIndic = RegExp('[\u0660-\u0669\u06F0-\u06F9]');
    final offenders = <String>[];
    void walk(Object? value, String path) {
      if (value is String) {
        if (arabicIndic.hasMatch(value)) offenders.add('$path: $value');
      } else if (value is List) {
        for (var i = 0; i < value.length; i++) {
          walk(value[i], '$path[$i]');
        }
      } else if (value is Map) {
        value.forEach((k, v) => walk(v, '$path.$k'));
      }
    }

    walk(pack, 'content');
    expect(offenders, isEmpty, reason: offenders.take(5).join('\n'));
  });

  test('the free share is 35 percent capped at 100', () {
    // The same rule the controller applies, checked against the real library.
    final share = (recipes.length * 0.35).ceil();
    final free = share < 100 ? share : 100;
    expect(free, greaterThanOrEqualTo(20));
    expect(free, lessThan(recipes.length));
  });

  test('every guide is complete in both languages and the safety one names a source', () {
    for (final entry in guides) {
      final g = entry as Map<String, dynamic>;
      for (final lang in ['en', 'ar']) {
        final text = g[lang] as Map<String, dynamic>?;
        expect(text, isNotNull, reason: '${g['id']} $lang');
        expect((text!['title'] as String).trim(), isNotEmpty);
        expect((text['body'] as List).length, greaterThanOrEqualTo(2));
      }
    }
    final safety = guides.firstWhere((g) => (g as Map)['id'] == 'safety-source')
        as Map<String, dynamic>;
    final body = ((safety['en'] as Map)['body'] as List).join(' ');
    expect(body, contains('fda.gov'));
    expect(body.toLowerCase(), contains('not affiliated'));
  });
}
