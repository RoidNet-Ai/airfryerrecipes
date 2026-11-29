import 'package:flutter_test/flutter_test.dart';
import 'package:airfryerrecipes/core/recipes.dart';

void main() {
  test('recipe bank is well formed', () {
    expect(recipes.length, greaterThanOrEqualTo(40));
    final ids = <String>{};
    for (final r in recipes) {
      expect(ids.add(r.id), isTrue, reason: 'duplicate id ${r.id}');
      expect(categories, contains(r.cat));
      expect(r.tempF, inInclusiveRange(250, 450));
      expect(r.minutes, inInclusiveRange(1, 90));
      expect(r.ingredients.length, greaterThanOrEqualTo(1));
      expect(r.steps.length, greaterThanOrEqualTo(2));
    }
  });

  test('master chart is well formed', () {
    expect(masterChart.length, greaterThanOrEqualTo(25));
    for (final r in masterChart) {
      expect(r.tempF, inInclusiveRange(250, 450));
      expect(r.food.isNotEmpty, isTrue);
      expect(r.minutes.contains('-'), isTrue);
    }
  });
}
