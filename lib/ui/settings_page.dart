import 'dart:io';

import 'package:in_app_review/in_app_review.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app.dart';
import '../core/billing.dart';
import '../core/config/app_config.dart';
import '../core/theme.dart';
import 'paywall.dart';
import 'widgets.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    final theme = Theme.of(context);
    final p = Palette.of(c.spec, theme.brightness);
    final arabic = c.arabic;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
      children: [
        PageHeader(kicker: s.t('tabSettings'), title: s.t('tabSettings')),
        const SizedBox(height: 16),
        SectionCard(
          title: s.t('settingsLanguage'),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final entry in [
                ('system', s.t('languageSystem')),
                ('en', 'English'),
                ('ar', 'العربية'),
              ])
                ChoiceChip(
                  label: Text(entry.$2),
                  selected: c.language == entry.$1,
                  onSelected: (_) => c.setLanguage(entry.$1),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: s.t('settingsUnits'),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: Text(s.t('unitsC')),
                selected: c.units == 'C',
                onSelected: (_) => c.setUnits('C'),
              ),
              ChoiceChip(
                label: Text(s.t('unitsF')),
                selected: c.units == 'F',
                onSelected: (_) => c.setUnits('F'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: s.t('proTitle'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                Billing.isPro.value
                    ? s.t('proActive')
                    : s.t('proBody', {
                        'total': '${c.content.recipes.length}',
                        'free': '${c.freeShown}',
                      }),
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed:
                    Billing.isPro.value ? null : () => showPaywall(context),
                child: Text(Billing.isPro.value
                    ? s.t('proActive')
                    : s.t('unlockPro')),
              ),
              TextButton(
                onPressed: () => Billing.restore(),
                child: Text(s.t('proRestore')),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: s.t('privacyTitle'),
          child: Text(
            s.t('privacyBody'),
            style: theme.textTheme.bodyMedium?.copyWith(color: p.inkSoft),
          ),
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: s.t('contactTitle'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (arabic)
                FilledButton(
                  onPressed: () => _open(
                    'https://wa.me/${AppConfig.whatsappNumber}'
                    '?text=${Uri.encodeComponent(AppConfig.whatsappMessageAr)}',
                  ),
                  child: Text(s.t('whatsappButton')),
                )
              else
                FilledButton(
                  onPressed: () => _open(
                    'mailto:${AppConfig.supportEmail}'
                    '?subject=${Uri.encodeComponent(AppConfig.nameEn)}',
                  ),
                  child: Text(s.t('emailButton')),
                ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => _rate(context),
                child: Text(s.t('rateApp')),
              ),
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.center,
                children: [
                  TextButton(
                    onPressed: () =>
                        _open(AppConfig.tagged(AppConfig.privacyUrl)),
                    child: Text(s.t('privacy')),
                  ),
                  TextButton(
                    onPressed: () => _open(AppConfig.tagged(AppConfig.termsUrl)),
                    child: Text(s.t('terms')),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: s.t('aboutTitle'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FactRow(label: s.t('version'), value: '1.0.0'),
              FactRow(label: s.t('packageLabel'), value: c.spec.package),
              FactRow(label: 'RoidNet', value: AppConfig.websiteUrl),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _open(String url) async {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  Future<void> _rate(BuildContext context) async {
    try {
      final review = InAppReview.instance;
      if (await review.isAvailable().timeout(const Duration(seconds: 3))) {
        await review.requestReview().timeout(const Duration(seconds: 3));
        return;
      }
    } catch (_) {
      // A store that cannot answer is not an error the person needs to see.
    }
    await _open(Platform.isAndroid
        ? AppConfig.storeUrlAndroid
        : AppConfig.storeUrlIos);
  }
}
