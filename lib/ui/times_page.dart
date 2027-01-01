import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../core/theme.dart';
import 'recipes_page.dart' show categoryIcon;
import 'widgets.dart';

/// The times and temperatures chart, as a tab and as a page pushed from home.
class TimesPage extends StatelessWidget {
  const TimesPage({super.key});

  @override
  Widget build(BuildContext context) => const _ChartBody(embedded: true);
}

class ChartPage extends StatelessWidget {
  const ChartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(c.strings.t('chartTitle'))),
      body: const _ChartBody(embedded: false),
    );
  }
}

class _ChartBody extends StatefulWidget {
  const _ChartBody({required this.embedded});
  final bool embedded;

  @override
  State<_ChartBody> createState() => _ChartBodyState();
}

class _ChartBodyState extends State<_ChartBody> {
  String _query = '';
  String _category = '';

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    final theme = Theme.of(context);
    final p = Palette.of(c.spec, theme.brightness);
    final rows = c.chartSearch(_query, categoryId: _category);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        if (widget.embedded)
          PageHeader(
            kicker: s.t('kickerChart'),
            title: s.t('chartTitle'),
            subtitle: s.t('chartSub', {'n': '${c.content.chart.length}'}),
          ),
        if (widget.embedded) const SizedBox(height: 14),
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
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: ChoiceChip(
                  label: Text(s.t('allCategories')),
                  selected: _category.isEmpty,
                  onSelected: (_) => setState(() => _category = ''),
                ),
              ),
              for (final category in c.content.categories)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: ChoiceChip(
                    label: Text(category.label(c.arabic)),
                    selected: _category == category.id,
                    onSelected: (_) => setState(() => _category = category.id),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(
          s.t('chartSub', {'n': '${c.content.chart.length}'}),
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 10),
        if (rows.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: Text(
              s.t('noResults'),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          )
        else
          for (final food in rows)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SectionCard(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(categoryIcon(food.categoryId),
                        size: 20, color: p.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(food.text(c.arabic).title,
                              style: theme.textTheme.titleSmall),
                          const SizedBox(height: 2),
                          Text(food.text(c.arabic).note,
                              style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(c.temp(food.tempC),
                            style: theme.textTheme.titleSmall
                                ?.copyWith(color: p.primary)),
                        Text('${food.timeLabel()} ${s.t('minutesShort')}',
                            style: theme.textTheme.bodySmall),
                        if (food.shake)
                          Text(s.t('shakeYes'),
                              style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}
