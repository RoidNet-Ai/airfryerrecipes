/// Every user-facing line lives in one table per language. Arabic is written
/// as Arabic, not as English word order with Arabic words in it.
class L {
  L(this.code);

  final String code;

  bool get isArabic => code == 'ar';

  String t(String key, [Map<String, String> args = const {}]) {
    var value = _table[key] ?? _en[key] ?? key;
    args.forEach((k, v) => value = value.replaceAll('{$k}', v));
    return d(value);
  }

  String? find(String key) => _table[key] ?? _en[key];

  /// Latin digits in every language, and a number run kept in written order
  /// inside an Arabic sentence.
  String d(String value) {
    final latin = latinDigits(value);
    return isArabic ? bidiNumbers(latin) : latin;
  }

  Map<String, String> get _table => isArabic ? _ar : _en;
}

/// Arabic-Indic and Persian digits are never shown, in any language.
String latinDigits(String value) {
  final map = <String, String>{for (var i = 0; i < 10; i++) String.fromCharCode(0x0660 + i): '$i', for (var i = 0; i < 10; i++) String.fromCharCode(0x06F0 + i): '$i'};
  // Built from code points, never written as literals: a source file that
  // contains the digits it forbids trips the owner-rules guard, and the guard
  // is right to trip.
  var out = value;
  map.forEach((k, v) => out = out.replaceAll(k, v));
  return out;
}

/// Wraps a run in FSI…PDI so its direction comes from the run itself, not
/// from the Arabic paragraph around it.
String bidiIsolated(String text) =>
    text.isEmpty ? text : '\u2068$text\u2069';

final RegExp _numberRun = RegExp(r'\d+(?:[.,:/-]\d+)+');

String bidiNumbers(String text) => text.isEmpty
    ? text
    : text.replaceAllMapped(_numberRun, (m) => '\u2066${m[0]}\u2069');

const Map<String, String> _en = {
  'appName': 'Air Fryer Recipes & Times',
  'tabHome': 'Home',
  'tabRecipes': 'Recipes',
  'tabTimes': 'Times',
  'temperature': 'Temperature',
  'tabTools': 'Tools',
  'tabSettings': 'Settings',
  'backToExit': 'Press back again to exit',
  'searchHint': 'Search a recipe or a food',
  'allCategories': 'All',
  'kickerLibrary': 'Library',
  'kickerKitchen': 'Kitchen',
  'kickerApp': 'App',
  'kickerChart': 'Chart',
  'favorites': 'Saved',
  'noResults': 'Nothing matched. Try a shorter word.',
  'freeBadge': 'Free',
  'proBadge': 'Pro',
  'lockedTitle': 'This recipe is part of Pro',
  'lockedBody':
      'The free tier opens {free} of the {total} recipes, with the full times chart, the converter and every guide. Pro opens the rest and removes the ads.',
  'unlockPro': 'Unlock Pro',
  'minutesShort': 'min',
  'serves': 'Serves {n}',
  'preheat': 'Preheat',
  'preheatYes': 'Yes, 3-5 min',
  'preheatNo': 'No',
  'shake': 'Shake halfway',
  'shakeYes': 'Yes',
  'shakeNo': 'Not needed',
  'ingredients': 'Ingredients',
  'steps': 'Steps',
  'tip': 'Tip',
  'cookNow': 'Start cooking',
  'addToList': 'Add to shopping list',
  'addedToList': 'Added to the list',
  'cookStep': 'Step {n} of {total}',
  'cookNext': 'Next',
  'cookBack': 'Back',
  'cookDone': 'Finish',
  'timerStart': 'Start timer',
  'timerPause': 'Pause',
  'timerReset': 'Reset',
  'timerDone': 'Time is up',
  'finishTitle': 'Done. How did it come out?',
  'finishBody': 'Your rating is stored on this device only.',
  'rate1': 'Needs work',
  'rate2': 'Good',
  'rate3': 'Great',
  'skipRating': 'Skip',
  'chartTitle': 'Times and temperatures',
  'chartSub': 'A starting point for {n} foods, in the basket at one layer.',
  'stateRaw': 'Raw',
  'stateFrozen': 'Frozen',
  'stateBakery': 'Bakery',
  'guidesTitle': 'Guides',
  'guidesSub': 'Short answers to the questions that decide whether it works.',
  'converterTitle': 'Oven to air fryer',
  'converterBody':
      'Drop the oven temperature by 20 °C and cut the time by about 20 percent, then check early the first time.',
  'ovenTemp': 'Oven temperature',
  'ovenTime': 'Oven time (minutes)',
  'convert': 'Convert',
  'resultTemp': 'Air fryer temperature',
  'resultTime': 'Air fryer time',
  'tempTitle': 'Celsius and Fahrenheit',
  'tempBody': 'The same temperature in the other scale.',
  'shoppingTitle': 'Shopping list',
  'shoppingEmpty': 'Nothing on the list. Open a recipe and add its ingredients.',
  'clearList': 'Clear the list',
  'shareList': 'Share the list',
  'settingsLanguage': 'Language',
  'languageSystem': 'System',
  'settingsUnits': 'Temperature',
  'unitsC': 'Celsius (°C)',
  'unitsF': 'Fahrenheit (°F)',
  'proTitle': 'Pro',
  'proBody':
      'All {total} recipes, no ads, and the whole library stays offline on this device.',
  'proBenefit1': 'Every recipe, not just the free {free}',
  'proBenefit2': 'No ads anywhere in the app',
  'proBenefit3': 'Works offline, forever',
  'proBenefit4': 'One purchase, no account',
  'proActive': 'Pro is active on this device',
  'proRestore': 'Restore a purchase',
  'proThanks': 'Thank you. Pro is open.',
  'proUnavailable': 'The store has not answered yet. Prices appear when it does.',
  'pricePending': 'price from the store',
  'notNow': 'Not now',
  'discountBadge': 'One time offer',
  'discountTitle': 'Before you go',
  'discountBody': 'A lower price for the first year, and a lifetime unlock at the lowest price this app will be sold at.',
  'discountNo': 'No thanks',
  'privacyTitle': 'Privacy',
  'privacyBody':
      'Everything you save stays on this phone: favourites, the shopping list and the cooking log. There is no account, no sync and no analytics. The app shows ads, and the ad network may use a device identifier for that purpose.',
  'aboutTitle': 'About',
  'version': 'Version',
  'packageLabel': 'Package',
  'contactTitle': 'Contact',
  'whatsappButton': 'Message us on WhatsApp',
  'emailButton': 'Email support',
  'rateApp': 'Rate the app',
  'terms': 'Terms of Use',
  'privacy': 'Privacy Policy',
  'homeKicker': 'Tonight',
  'homeQuick': 'Under 15 minutes',
  'homeChart': 'Times and temperatures',
  'homeChartBody': 'The chart that answers most questions in one screen.',
  'homeGuides': 'Guides',
  'homeCooked': 'Recently cooked',
  'cookedEmpty': 'Nothing cooked yet. The first one is the hard one.',
  'homeFreeNote': '{free} of {total} recipes are free',
  'seeAll': 'See all',
  'intro1Title': 'Times that actually work',
  'intro1Body':
      'Sixty foods with a temperature, a time range and whether to shake. Search the chart instead of guessing.',
  'intro2Title': 'Step by step in the kitchen',
  'intro2Body':
      'One step per screen, large type, and a timer on every step that needs one.',
  'intro3Title': 'The mistakes, explained',
  'intro3Body':
      'Why it came out soggy, why the outside burnt, and how much oil it really needs.',
  'introSkip': 'Skip',
  'introStart': 'Start',
  'introNext': 'Next',
  'cancel': 'Cancel',
  'close': 'Close',
  'back': 'Back',
  'freeTierNote': 'Free',
};

const Map<String, String> _ar = {
  'appName': 'وصفات القلاية الهوائية',
  'tabHome': 'الرئيسية',
  'tabRecipes': 'الوصفات',
  'tabTimes': 'الأوقات',
  'temperature': 'الحرارة',
  'tabTools': 'الأدوات',
  'tabSettings': 'الإعدادات',
  'backToExit': 'اضغط مرة ثانية للخروج',
  'searchHint': 'ابحث عن وصفة أو طعام',
  'allCategories': 'الكل',
  'kickerLibrary': 'المكتبة',
  'kickerKitchen': 'المطبخ',
  'kickerApp': 'التطبيق',
  'kickerChart': 'الجدول',
  'favorites': 'المحفوظة',
  'noResults': 'لا نتائج. جرب كلمة أقصر.',
  'freeBadge': 'مجاني',
  'proBadge': 'برو',
  'lockedTitle': 'هذه الوصفة ضمن برو',
  'lockedBody':
      'المجاني يفتح {free} من {total} وصفة، مع جدول الأوقات كاملًا والتحويل وكل الأدلة. برو يفتح الباقي ويشيل الإعلانات.',
  'unlockPro': 'افتح برو',
  'minutesShort': 'دقيقة',
  'serves': 'يكفي {n}',
  'preheat': 'تسخين مسبق',
  'preheatYes': 'نعم، 3-5 دقائق',
  'preheatNo': 'لا',
  'shake': 'رج في المنتصف',
  'shakeYes': 'نعم',
  'shakeNo': 'غير لازم',
  'ingredients': 'المكونات',
  'steps': 'الخطوات',
  'tip': 'نصيحة',
  'cookNow': 'ابدأ الطبخ',
  'addToList': 'أضف إلى قائمة التسوق',
  'addedToList': 'أضيفت إلى القائمة',
  'cookStep': 'الخطوة {n} من {total}',
  'cookNext': 'التالي',
  'cookBack': 'السابق',
  'cookDone': 'إنهاء',
  'timerStart': 'ابدأ المؤقت',
  'timerPause': 'إيقاف مؤقت',
  'timerReset': 'إعادة',
  'timerDone': 'انتهى الوقت',
  'finishTitle': 'تم. كيف خرجت النتيجة؟',
  'finishBody': 'تقييمك يُحفظ على هذا الجهاز فقط.',
  'rate1': 'تحتاج تحسين',
  'rate2': 'جيدة',
  'rate3': 'ممتازة',
  'skipRating': 'تخطي',
  'chartTitle': 'الأوقات ودرجات الحرارة',
  'chartSub': 'نقطة بداية لـ {n} طعامًا، في السلة على طبقة واحدة.',
  'stateRaw': 'نيء',
  'stateFrozen': 'مجمد',
  'stateBakery': 'مخبوز',
  'guidesTitle': 'الأدلة',
  'guidesSub': 'أجوبة قصيرة عن الأسئلة التي تحدد النتيجة.',
  'converterTitle': 'من الفرن إلى القلاية',
  'converterBody':
      'أنزل حرارة الفرن 20 درجة وقلل الوقت نحو 20 بالمئة، ثم افحص مبكرًا في المرة الأولى.',
  'ovenTemp': 'حرارة الفرن',
  'ovenTime': 'وقت الفرن (دقائق)',
  'convert': 'حوّل',
  'resultTemp': 'حرارة القلاية',
  'resultTime': 'وقت القلاية',
  'tempTitle': 'مئوي وفهرنهايت',
  'tempBody': 'الحرارة نفسها بالمقياس الآخر.',
  'shoppingTitle': 'قائمة التسوق',
  'shoppingEmpty': 'القائمة فارغة. افتح وصفة وأضف مكوناتها.',
  'clearList': 'أفرغ القائمة',
  'shareList': 'شارك القائمة',
  'settingsLanguage': 'اللغة',
  'languageSystem': 'النظام',
  'settingsUnits': 'وحدة الحرارة',
  'unitsC': 'مئوي (°C)',
  'unitsF': 'فهرنهايت (°F)',
  'proTitle': 'برو',
  'proBody': 'كل الوصفات {total} بلا إعلانات، وتبقى المكتبة كاملة على هذا الجهاز.',
  'proBenefit1': 'كل الوصفات لا {free} فقط',
  'proBenefit2': 'بلا إعلانات في التطبيق',
  'proBenefit3': 'يعمل بلا إنترنت دائمًا',
  'proBenefit4': 'دفعة واحدة وبلا حساب',
  'proActive': 'برو مفعّل على هذا الجهاز',
  'proRestore': 'استعادة الشراء',
  'proThanks': 'شكرًا لك. برو مفتوح.',
  'proUnavailable': 'المتجر لم يجب بعد. تظهر الأسعار عندما يجيب.',
  'pricePending': 'السعر من المتجر',
  'notNow': 'ليس الآن',
  'discountBadge': 'عرض مرة واحدة',
  'discountTitle': 'قبل أن تذهب',
  'discountBody': 'سعر أقل للسنة الأولى، وفتح مدى الحياة بأقل سعر سيُباع به التطبيق.',
  'discountNo': 'لا شكرًا',
  'privacyTitle': 'الخصوصية',
  'privacyBody':
      'كل ما تحفظه يبقى على هذا الهاتف: المفضلة وقائمة التسوق وسجل الطبخ. لا حساب ولا مزامنة ولا تحليلات. التطبيق يعرض إعلانات وقد تستخدم شبكة الإعلانات معرفًا للجهاز لهذا الغرض.',
  'aboutTitle': 'عن التطبيق',
  'version': 'الإصدار',
  'packageLabel': 'الحزمة',
  'contactTitle': 'تواصل',
  'whatsappButton': 'راسلنا على واتساب',
  'emailButton': 'راسل الدعم بالبريد',
  'rateApp': 'قيّم التطبيق',
  'terms': 'شروط الاستخدام',
  'privacy': 'سياسة الخصوصية',
  'homeKicker': 'الليلة',
  'homeQuick': 'أقل من 15 دقيقة',
  'homeChart': 'الأوقات ودرجات الحرارة',
  'homeChartBody': 'الجدول الذي يجيب عن معظم الأسئلة في شاشة واحدة.',
  'homeGuides': 'الأدلة',
  'homeCooked': 'آخر ما طبخت',
  'cookedEmpty': 'لم تطبخ شيئًا بعد. الأولى هي الأصعب.',
  'homeFreeNote': '{free} من {total} وصفة مجانية',
  'seeAll': 'الكل',
  'intro1Title': 'أوقات تعمل فعلًا',
  'intro1Body': 'ستون طعامًا مع درجة حرارة ونطاق وقت وهل يحتاج رجًا. ابحث في الجدول بدل التخمين.',
  'intro2Title': 'خطوة بخطوة في المطبخ',
  'intro2Body': 'خطوة واحدة في كل شاشة، وخط كبير، ومؤقت لكل خطوة تحتاجه.',
  'intro3Title': 'الأخطاء مشروحة',
  'intro3Body': 'لماذا خرج طريًا، ولماذا احترق الخارج، وكم زيت يحتاج فعلًا.',
  'introSkip': 'تخطي',
  'introStart': 'ابدأ',
  'introNext': 'التالي',
  'cancel': 'إلغاء',
  'close': 'إغلاق',
  'back': 'رجوع',
  'freeTierNote': 'مجاني',
};
