import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app.dart';
import '../core/config/app_config.dart';
import '../core/theme.dart';
import '../data/models.dart';
import 'widgets.dart';

class GuidesPage extends StatelessWidget {
  const GuidesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    final theme = Theme.of(context);
    final p = Palette.of(c.spec, theme.brightness);
    return Scaffold(
      appBar: AppBar(title: Text(s.t('guidesTitle'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Text(s.t('guidesSub'), style: theme.textTheme.bodyMedium),
          const SizedBox(height: 14),
          for (final guide in c.content.guides)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SectionCard(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                child: InkWell(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => GuidePage(guide: guide),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.chevron_right, size: 18, color: p.primary),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(guide.text(c.arabic).title,
                            style: theme.textTheme.bodyLarge),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class GuidePage extends StatelessWidget {
  const GuidePage({super.key, required this.guide});

  final Guide guide;

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final theme = Theme.of(context);
    final p = Palette.of(c.spec, theme.brightness);
    final text = guide.text(c.arabic);
    final links = RegExp(r'https?://[^\s]+');

    return Scaffold(
      appBar: AppBar(title: Text(c.strings.t('guidesTitle'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Text(text.title, style: theme.textTheme.headlineMedium),
          const SizedBox(height: 14),
          for (final paragraph in text.body)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: paragraph.contains(links)
                  ? _LinkLine(paragraph: paragraph)
                  : Text(paragraph, style: theme.textTheme.bodyLarge),
            ),
          if (guide.id == 'safety-source') ...[
            const SizedBox(height: 6),
            Text(
              c.arabic
                  ? 'المصدر الرسمي'
                  : 'Official source',
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 6),
            OutlinedButton(
              onPressed: () => launchUrl(
                Uri.parse(AppConfig.tagged(
                    'https://www.fda.gov/food/food-safety-during-emergencies/safe-minimum-internal-temperature-chart')),
                mode: LaunchMode.externalApplication,
              ),
              child: const Text('FDA · safe minimum internal temperatures'),
            ),
            const SizedBox(height: 8),
            Text(
              c.arabic
                  ? 'هذا التطبيق دليل طبخ مستقل ولا يقدم نصيحة طبية، وغير تابع لأي جهة حكومية أو مصنع قلايات.'
                  : 'This app is an independent cooking guide. It gives no medical advice and is not affiliated with any government body or air fryer manufacturer.',
              style: theme.textTheme.bodySmall?.copyWith(color: p.inkSoft),
            ),
          ],
        ],
      ),
    );
  }
}

class _LinkLine extends StatelessWidget {
  const _LinkLine({required this.paragraph});
  final String paragraph;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final match = RegExp(r'https?://[^\s]+').firstMatch(paragraph);
    if (match == null) return Text(paragraph, style: theme.textTheme.bodyLarge);
    final before = paragraph.substring(0, match.start).trimRight();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(before, style: theme.textTheme.bodyLarge),
        const SizedBox(height: 6),
        InkWell(
          onTap: () => launchUrl(Uri.parse(AppConfig.tagged(match.group(0)!)),
              mode: LaunchMode.externalApplication),
          child: Text(
            match.group(0)!,
            style: theme.textTheme.bodyMedium?.copyWith(
              decoration: TextDecoration.underline,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
      ],
    );
  }
}
