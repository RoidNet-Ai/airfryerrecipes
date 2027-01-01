import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../core/theme.dart';
import '../data/models.dart';
import 'cook_page.dart';
import 'paywall.dart';
import 'recipes_page.dart';
import 'widgets.dart';

/// One recipe, read top to bottom: what it is, what it needs, what you do,
/// and the one thing that usually goes wrong.
class RecipePage extends StatelessWidget {
  const RecipePage({super.key, required this.recipe});

  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    final theme = Theme.of(context);
    final p = Palette.of(c.spec, theme.brightness);
    final text = recipe.text(c.arabic);
    final locked = !c.isUnlocked(recipe.id);
    final category = c.content.category(recipe.categoryId);

    return Scaffold(
      appBar: AppBar(
        title: Text(category?.label(c.arabic) ?? s.t('tabRecipes')),
        actions: [
          IconButton(
            tooltip: s.t('favorites'),
            onPressed: () => c.toggleFavorite(recipe.id),
            icon: Icon(
              c.isFavorite(recipe.id) ? Icons.bookmark : Icons.bookmark_border,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Text(text.title, style: theme.textTheme.displayLarge),
          const SizedBox(height: 6),
          Text(text.note, style: theme.textTheme.bodyLarge),
          const SizedBox(height: 16),
          SectionCard(
            child: Wrap(
              spacing: 18,
              runSpacing: 14,
              children: [
                Figure(
                  value: c.temp(recipe.tempC),
                  label: s.t('tabTimes'),
                  icon: Icons.thermostat,
                ),
                Figure(
                  value: recipe.timeLabel(),
                  label: s.t('minutesShort'),
                  icon: Icons.timer_outlined,
                ),
                Figure(
                  value: '${recipe.serves}',
                  label: s.t('serves', {'n': '${recipe.serves}'}),
                  icon: Icons.people_outline,
                ),
                Figure(
                  value: recipe.preheat ? s.t('shakeYes') : s.t('shakeNo'),
                  label: s.t('preheat'),
                  icon: Icons.local_fire_department_outlined,
                ),
                Figure(
                  value: recipe.shake ? s.t('shakeYes') : s.t('shakeNo'),
                  label: s.t('shake'),
                  icon: Icons.swap_vert,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (locked) ...[
            SectionCard(
              color: p.primarySoft,
              title: s.t('lockedTitle'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.t('lockedBody', {
                      'free': '${c.freeShown}',
                      'total': '${c.content.recipes.length}',
                    }),
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => showPaywall(context),
                    child: Text(s.t('unlockPro')),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SectionCard(
              title: s.t('ingredients'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final item in text.items)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text('· $item', style: theme.textTheme.bodyLarge),
                    ),
                ],
              ),
            ),
          ] else ...[
            SectionCard(
              title: s.t('ingredients'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final item in text.items)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text('· $item', style: theme.textTheme.bodyLarge),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SectionCard(
              title: s.t('steps'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < text.steps.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 26,
                            height: 26,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: p.primary,
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: Text(
                              '${i + 1}',
                              style: theme.textTheme.labelLarge
                                  ?.copyWith(color: Colors.white),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(itemOrEmpty(text.steps[i]),
                                style: theme.textTheme.bodyLarge),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            if (text.tip.isNotEmpty) ...[
              const SizedBox(height: 14),
              SectionCard(
                color: p.accentSoft,
                title: s.t('tip'),
                child: Text(text.tip, style: theme.textTheme.bodyLarge),
              ),
            ],
          ],
          const SizedBox(height: 18),
          if (!locked) ...[
            FilledButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => CookPage(recipe: recipe),
                ),
              ),
              child: Text(s.t('cookNow')),
            ),
            const SizedBox(height: 10),
          ],
          OutlinedButton.icon(
            onPressed: () async {
              await c.addToShopping(recipe);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(s.t('addedToList'))),
              );
            },
            icon: const Icon(Icons.add_shopping_cart, size: 20),
            label: Text(s.t('addToList')),
          ),
        ],
      ),
    );
  }
}

String itemOrEmpty(String value) => value.isEmpty ? ' ' : value;
