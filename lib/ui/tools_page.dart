import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../app.dart';
import '../core/theme.dart';
import 'widgets.dart';

/// Two calculators and the shopping list. All of it works offline and none of
/// it needs the store.
class ToolsPage extends StatefulWidget {
  const ToolsPage({super.key});

  @override
  State<ToolsPage> createState() => _ToolsPageState();
}

class _ToolsPageState extends State<ToolsPage> {
  final _ovenTemp = TextEditingController(text: '200');
  final _ovenTime = TextEditingController(text: '30');
  int? _airTemp;
  int? _airTime;

  @override
  void dispose() {
    _ovenTemp.dispose();
    _ovenTime.dispose();
    super.dispose();
  }

  /// The rule this app states in its own guide: 20 degrees lower, and about
  /// 20 percent less time, rounded to the nearest minute with a floor of 1.
  void _convert() {
    final temp = int.tryParse(_ovenTemp.text.trim());
    final time = int.tryParse(_ovenTime.text.trim());
    setState(() {
      _airTemp = temp == null ? null : (temp - 20).clamp(80, 240);
      _airTime = time == null ? null : (time * 0.8).round().clamp(1, 240);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    final theme = Theme.of(context);
    final p = Palette.of(c.spec, theme.brightness);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        PageHeader(kicker: s.t('kickerKitchen'), title: s.t('tabTools')),
        const SizedBox(height: 14),
        SectionCard(
          title: s.t('converterTitle'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(s.t('converterBody'), style: theme.textTheme.bodyMedium),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ovenTemp,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: s.t('ovenTemp')),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _ovenTime,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: s.t('ovenTime')),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _convert,
                child: Text(s.t('convert')),
              ),
              if (_airTemp != null && _airTime != null) ...[
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Figure(
                        value: c.temp(_airTemp!),
                        label: s.t('resultTemp'),
                        icon: Icons.thermostat,
                      ),
                    ),
                    Expanded(
                      child: Figure(
                        value: '$_airTime',
                        label: '${s.t('resultTime')} · ${s.t('minutesShort')}',
                        icon: Icons.timer_outlined,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        SectionCard(
          title: s.t('shoppingTitle'),
          trailing: c.shopping.isEmpty
              ? null
              : TextButton(
                  onPressed: () => SharePlus.instance.share(
                    ShareParams(text: c.shoppingText()),
                  ),
                  child: Text(s.t('shareList')),
                ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (c.shopping.isEmpty)
                Text(s.t('shoppingEmpty'), style: theme.textTheme.bodyMedium)
              else ...[
                for (var i = 0; i < c.shopping.length; i++)
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    value: c.shopping[i].checked,
                    onChanged: (_) => c.toggleShopping(i),
                    title: Text(
                      c.shopping[i].text,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        decoration: c.shopping[i].checked
                            ? TextDecoration.lineThrough
                            : null,
                        color: c.shopping[i].checked ? p.inkSoft : p.ink,
                      ),
                    ),
                    secondary: IconButton(
                      tooltip: s.t('clearList'),
                      onPressed: () => c.removeShopping(i),
                      icon: const Icon(Icons.close, size: 18),
                    ),
                  ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: c.clearShopping,
                  child: Text(s.t('clearList')),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
