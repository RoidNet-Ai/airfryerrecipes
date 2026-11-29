/// EN + AR UI strings.
class S {
  S(this.code);
  final String code;
  bool get rtl => code == 'ar';

  static const _en = {
    'app_name': 'Air Fryer Recipes',
    'recipes': 'Recipes',
    'chart': 'Time & Temp',
    'favorites': 'Favorites',
    'search': 'Search recipes...',
    'minutes': 'min',
    'servings': 'servings',
    'ingredients': 'Ingredients',
    'steps': 'Steps',
    'food': 'Food',
    'temp': 'Temp F',
    'time': 'Time',
    'notes': 'Notes',
    'no_favs': 'No favorites yet. Tap the heart on any recipe.',
    'safety': 'Always cook meat to safe internal temperatures.',
  };
  static const _ar = {
    'app_name': 'وصفات القلاية الهوائية',
    'recipes': 'الوصفات',
    'chart': 'الحرارة والوقت',
    'favorites': 'المفضلة',
    'search': 'ابحث في الوصفات...',
    'minutes': 'دقيقة',
    'servings': 'حصص',
    'ingredients': 'المكونات',
    'steps': 'الخطوات',
    'food': 'الطعام',
    'temp': 'الحرارة ف',
    'time': 'الوقت',
    'notes': 'ملاحظات',
    'no_favs': 'لا مفضلة بعد. اضغط القلب على أي وصفة.',
    'safety': 'اطهِ اللحوم دائمًا حتى تصل لدرجة حرارة آمنة.',
  };

  String t(String k) => (code == 'ar' ? _ar : _en)[k] ?? _en[k] ?? k;

  static const catAr = {
    'Chicken': 'دجاج',
    'Meat': 'لحوم',
    'Fish & Seafood': 'سمك وبحريات',
    'Vegetables': 'خضروات',
    'Frozen Foods': 'أطعمة مجمدة',
    'Snacks': 'وجبات خفيفة',
    'Desserts': 'حلويات',
  };
  String cat(String c) => code == 'ar' ? (catAr[c] ?? c) : c;
}
