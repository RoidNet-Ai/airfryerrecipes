import '../core/config/app_config.dart';

/// The app's identity. Colours live here so the theme can be built from data
/// rather than from a hardcoded palette inside a widget.
class AppSpec {
  const AppSpec();

  String get package => AppConfig.packageName;
  String get motif => 'fryer';
  final String nameEn = AppConfig.nameEn;
  final String nameAr = AppConfig.nameAr;

  String name(bool arabic) => arabic ? nameAr : nameEn;
  String tagline(bool arabic) =>
      arabic ? AppConfig.taglineAr : AppConfig.taglineEn;

  String get palettePaper => '#FDF5EA';
  String get paletteInk => '#23180F';
  String get palettePrimary => '#C2410C';
  String get paletteAccent => '#1F6B4F';
}
