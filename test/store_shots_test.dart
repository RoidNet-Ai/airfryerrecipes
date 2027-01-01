// Store capture harness: draws the app's own screens at store size and writes
// PNGs. Run with:
//   flutter test --dart-define=CAPTURE_MODE=true test/store_shots_test.dart
// One file per screen per language, under store/captures/.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:airfryerrecipes/app.dart';
import 'package:airfryerrecipes/core/theme.dart';
import 'package:airfryerrecipes/data/models.dart';
import 'package:airfryerrecipes/data/store.dart';
import 'package:airfryerrecipes/ui/cook_page.dart';
import 'package:airfryerrecipes/ui/guides_page.dart';
import 'package:airfryerrecipes/ui/home_page.dart';
import 'package:airfryerrecipes/ui/recipe_page.dart';
import 'package:airfryerrecipes/ui/recipes_page.dart';
import 'package:airfryerrecipes/ui/settings_page.dart';
import 'package:airfryerrecipes/ui/times_page.dart';
import 'package:airfryerrecipes/ui/tools_page.dart';

const double _width = 1080;
const double _height = 1920;

/// The test runner ships one font, and it draws every character as a box. A
/// capture built without the app's own fonts is a page of rectangles, so the
/// real fonts are loaded first.
Future<void> _loadFonts() async {
  final fonts = <String, List<String>>{
    'Almarai': [
      'assets/fonts/almarai/Almarai-Regular.ttf',
      'assets/fonts/almarai/Almarai-Bold.ttf',
      'assets/fonts/almarai/Almarai-ExtraBold.ttf',
    ],
    'Noto Sans': [
      'assets/fonts/noto/NotoSans-Regular.ttf',
      'assets/fonts/noto/NotoSans-Bold.ttf',
    ],
  };
  for (final entry in fonts.entries) {
    final loader = FontLoader(entry.key);
    for (final path in entry.value) {
      loader.addFont(rootBundle.load(path));
    }
    await loader.load();
  }
  // The material glyphs are not in the test bundle either, so every icon in a
  // capture drew as an empty box. They ship with the SDK the test runs on.
  final root = Platform.environment['FLUTTER_ROOT'] ?? '';
  final icons = File('$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (icons.existsSync()) {
    final loader = FontLoader('MaterialIcons')
      ..addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync())));
    await loader.load();
  }
}

Future<void> _capture(WidgetTester tester, String name) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(const ValueKey('capture')),
  );
  late final ui.Image image;
  late final ByteData? bytes;
  // toImage needs the real raster, and the fake clock of a widget test does
  // not run one. Without runAsync it never returns.
  await tester.runAsync(() async {
    image = await boundary.toImage(pixelRatio: 1);
    bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  });
  final dir = Directory('store/captures');
  if (!dir.existsSync()) dir.createSync(recursive: true);
  File('${dir.path}/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // This file writes files, so it only runs when a capture run asks for it:
  // the ordinary suite must not spend a minute drawing sixteen screens and
  // leaving them in the tree.
  if (!const bool.fromEnvironment('CAPTURE_MODE')) {
    test('store capture is skipped unless CAPTURE_MODE is set', () {}, skip: true);
    return;
  }

  final pack = ContentPack.from(
    jsonDecode(File('assets/content.json').readAsStringSync())
        as Map<String, dynamic>,
  );
  final recipe = pack.recipes.firstWhere((r) => r.maxMinutes <= 20);

  for (final lang in const ['en', 'ar']) {
    testWidgets('capture $lang', (tester) async {
      await tester.runAsync(_loadFonts);
      tester.view.physicalSize = const Size(_width, _height);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      SharedPreferences.setMockInitialValues({
        'language': lang,
        'favorites': [recipe.id],
        'cooked': jsonEncode([
          {'recipe': recipe.id, 'at': '2026-12-30T19:00:00', 'rating': 3},
        ]),
      });
      final prefs = await SharedPreferences.getInstance();
      final controller = AppController.forTest(pack, prefs);

      Future<void> shot(String name, Widget page) async {
        await tester.pumpWidget(
          AppScope(
            controller: controller,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: AppTheme.build(controller.spec, Brightness.light,
                  arabic: lang == 'ar'),
              locale: Locale(lang),
              supportedLocales: const [Locale('en'), Locale('ar')],
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              builder: (context, child) => Directionality(
                textDirection:
                    lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
                child: RepaintBoundary(
                  key: const ValueKey('capture'),
                  child: child ?? const SizedBox.shrink(),
                ),
              ),
              home: Scaffold(body: page),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 400));
        while (tester.takeException() != null) {}
        await _capture(tester, '${lang}_$name');
      }

      final problems = <String>[];
      Future<void> guarded(String name, Widget page) async {
        await shot(name, page);
        final error = tester.takeException();
        if (error != null) problems.add('$lang $name: $error');
        while (tester.takeException() != null) {}
      }

      await guarded('home', const HomePage());
      await guarded('recipes', const RecipesPage());
      await guarded('recipe', RecipePage(recipe: recipe));
      await guarded('cook', CookPage(recipe: recipe));
      await guarded('times', const TimesPage());
      await guarded('tools', const ToolsPage());
      await guarded('guides', const GuidesPage());
      await guarded('settings', const SettingsPage());

      expect(problems, isEmpty, reason: problems.join('\n'));
    });
  }
}
