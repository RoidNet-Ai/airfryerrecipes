import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../core/billing.dart';
import '../core/theme.dart';
import '../data/models.dart';
import 'artwork.dart';
import 'paywall.dart';
import 'times_page.dart';
import 'guides_page.dart';
import 'recipe_page.dart';
import 'recipes_page.dart';
import 'widgets.dart';

/// The first screen: one promise, the fastest route to tonight's food, and
/// the two tools people open the app for.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    final theme = Theme.of(context);
    final p = Palette.of(c.spec, theme.brightness);
    final quick = c.content.recipes
        .where((r) => r.maxMinutes <= 15)
        .take(6)
        .toList(growable: false);
    final recent = c.cooked.take(3).toList(growable: false);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        PageHeader(
          kicker: s.t('homeKicker'),
          title: c.spec.name(c.arabic),
        ),
        const SizedBox(height: 16),
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: HeroArt(
            motif: c.spec.motif,
            height: 170,
            caption: c.spec.tagline(c.arabic),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: Text(
                s.t('homeFreeNote', {
                  'free': '${c.freeShown}',
                  'total': '${c.content.recipes.length}',
                }),
                style: theme.textTheme.bodySmall,
              ),
            ),
            GestureDetector(
              onTap: () => showPaywall(context),
              child: Pill(
                text: Billing.isPro.value ? s.t('proBadge') : s.t('freeBadge'),
                tone: PillTone.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        SectionCard(
          title: s.t('homeQuick'),
          trailing: TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => Scaffold(
                  appBar: AppBar(title: Text(s.t('tabRecipes'))),
                  body: const RecipesPage(),
                ),
              ),
            ),
            child: Text(s.t('seeAll')),
          ),
          child: Column(
            children: [
              for (final recipe in quick)
                _QuickRow(recipe: recipe),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SectionCard(
          title: s.t('homeChart'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(s.t('homeChartBody'), style: theme.textTheme.bodyMedium),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const ChartPage()),
                ),
                child: Text(s.t('tabTimes')),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SectionCard(
          title: s.t('homeGuides'),
          trailing: TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const GuidesPage()),
            ),
            child: Text(s.t('seeAll')),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final guide in c.content.guides.take(3))
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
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
                          child: Text(
                            guide.text(c.arabic).title,
                            style: theme.textTheme.bodyLarge,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SectionCard(
          title: s.t('homeCooked'),
          child: recent.isEmpty
              ? Text(s.t('cookedEmpty'), style: theme.textTheme.bodyMedium)
              : Column(
                  children: [
                    for (final entry in recent)
                      if (c.content.recipe(entry.recipeId) != null)
                        _CookedRow(recipe: c.content.recipe(entry.recipeId)!),
                  ],
                ),
        ),
      ],
    );
  }
}

class _QuickRow extends StatelessWidget {
  const _QuickRow({required this.recipe});
  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    final theme = Theme.of(context);
    final p = Palette.of(c.spec, theme.brightness);
    return InkWell(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => RecipePage(recipe: recipe)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Icon(categoryIcon(recipe.categoryId), size: 22, color: p.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(recipe.text(c.arabic).title,
                      style: theme.textTheme.bodyLarge),
                  Text(
                    '${c.temp(recipe.tempC)} · ${recipe.timeLabel()} ${s.t('minutesShort')}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            if (!c.isUnlocked(recipe.id))
              Icon(Icons.lock_outline, size: 18, color: p.inkSoft),
          ],
        ),
      ),
    );
  }
}

class _CookedRow extends StatelessWidget {
  const _CookedRow({required this.recipe});
  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(recipe.text(c.arabic).title,
                style: theme.textTheme.bodyLarge),
          ),
          Text(recipe.timeLabel(), style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
