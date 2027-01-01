import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../core/theme.dart';
import '../data/models.dart';
import 'recipe_page.dart';
import 'widgets.dart';

IconData categoryIcon(String id) => switch (id) {
      'chicken' => Icons.egg_alt_outlined,
      'beef' => Icons.kebab_dining,
      'fish' => Icons.set_meal,
      'vegetables' => Icons.eco_outlined,
      'potatoes' => Icons.local_dining,
      'breakfast' => Icons.free_breakfast_outlined,
      'snacks' => Icons.tapas_outlined,
      'desserts' => Icons.icecream_outlined,
      'frozen' => Icons.ac_unit,
      'bakery' => Icons.bakery_dining_outlined,
      _ => Icons.restaurant_menu,
    };

/// Open the recipes tab from anywhere in the shell.
void openRecipesTab(BuildContext context) => ShellHome.request();

/// The library: search, a category filter, and a saved view.
class RecipesPage extends StatefulWidget {
  const RecipesPage({super.key});

  @override
  State<RecipesPage> createState() => _RecipesPageState();
}

class _RecipesPageState extends State<RecipesPage> {
  String _query = '';
  String _category = '';
  bool _savedOnly = false;

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    final theme = Theme.of(context);
    final p = Palette.of(c.spec, theme.brightness);

    final results = c
        .search(_query, categoryId: _category)
        .where((r) => !_savedOnly || c.isFavorite(r.id))
        .toList(growable: false);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        PageHeader(
          kicker: s.t('kickerLibrary'),
          title: s.t('tabRecipes'),
          subtitle: s.t('homeFreeNote', {
            'free': '${c.freeShown}',
            'total': '${c.content.recipes.length}',
          }),
        ),
        const SizedBox(height: 14),
        TextField(
          onChanged: (v) => setState(() => _query = v),
          decoration: InputDecoration(
            hintText: s.t('searchHint'),
            prefixIcon: const Icon(Icons.search, size: 20),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _Chip(
                label: s.t('favorites'),
                selected: _savedOnly,
                onTap: () => setState(() => _savedOnly = !_savedOnly),
              ),
              _Chip(
                label: s.t('allCategories'),
                selected: _category.isEmpty,
                onTap: () => setState(() => _category = ''),
              ),
              for (final category in c.content.categories)
                _Chip(
                  label: category.label(c.arabic),
                  selected: _category == category.id,
                  onTap: () => setState(() => _category = category.id),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (results.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: Text(
              s.t('noResults'),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          )
        else
          for (final recipe in results)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _RecipeCard(recipe: recipe),
            ),
        const SizedBox(height: 8),
        Text(
          s.t('homeFreeNote', {
            'free': '${c.freeShown}',
            'total': '${c.content.recipes.length}',
          }),
          style: theme.textTheme.bodySmall?.copyWith(color: p.inkSoft),
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
      ),
    );
  }
}

class _RecipeCard extends StatelessWidget {
  const _RecipeCard({required this.recipe});
  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    final theme = Theme.of(context);
    final p = Palette.of(c.spec, theme.brightness);
    final locked = !c.isUnlocked(recipe.id);
    return SectionCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => RecipePage(recipe: recipe)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: p.primarySoft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(categoryIcon(recipe.categoryId),
                  color: p.primary, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(recipe.text(c.arabic).title,
                      style: theme.textTheme.titleMedium),
                  const SizedBox(height: 3),
                  Text(
                    '${c.temp(recipe.tempC)} · ${recipe.timeLabel()} ${s.t('minutesShort')} · ${s.t('serves', {'n': '${recipe.serves}'})}',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    recipe.text(c.arabic).note,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (locked)
              Icon(Icons.lock_outline, size: 18, color: p.inkSoft)
            else
              Icon(
                c.isFavorite(recipe.id) ? Icons.bookmark : Icons.bookmark_border,
                size: 20,
                color: p.primary,
              ),
          ],
        ),
      ),
    );
  }
}
