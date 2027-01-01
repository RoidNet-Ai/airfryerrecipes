import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../core/ads/ad_flow.dart';
import '../core/theme.dart';
import '../data/models.dart';
import 'widgets.dart';

/// Cooking mode: one step per screen, large type, and a timer that is part of
/// the step rather than a separate app.
class CookPage extends StatefulWidget {
  const CookPage({super.key, required this.recipe});

  final Recipe recipe;

  @override
  State<CookPage> createState() => _CookPageState();
}

class _CookPageState extends State<CookPage> {
  final PageController _controller = PageController();
  int _index = 0;
  int _timerMinutes = 5;
  Timer? _timer;
  int _remaining = 0;
  bool _running = false;

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _setMinutes(int minutes) {
    setState(() {
      _timerMinutes = minutes.clamp(1, 90);
      if (!_running) _remaining = _timerMinutes * 60;
    });
  }

  void _toggle() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
      return;
    }
    if (_remaining <= 0) _remaining = _timerMinutes * 60;
    setState(() => _running = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() {
        _remaining--;
        if (_remaining <= 0) {
          _running = false;
          t.cancel();
        }
      });
    });
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _running = false;
      _remaining = _timerMinutes * 60;
    });
  }

  String get _clock {
    final total = _remaining <= 0 && !_running ? _timerMinutes * 60 : _remaining;
    final m = (total ~/ 60).toString().padLeft(2, '0');
    final s = (total % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _finish() async {
    _timer?.cancel();
    final c = AppScope.of(context);
    final s = c.strings;
    final rating = await showModalBottomSheet<int>(
      context: context,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(s.t('finishTitle'), style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 6),
              Text(s.t('finishBody'), style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 14),
              for (final pair in [
                (3, s.t('rate3')),
                (2, s.t('rate2')),
                (1, s.t('rate1')),
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(pair.$1),
                    child: Text(pair.$2),
                  ),
                ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(0),
                child: Text(s.t('skipRating')),
              ),
            ],
          ),
        ),
      ),
    );
    await c.logCooked(widget.recipe.id, rating: rating ?? 0);
    await AdFlow.atBreak();
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    final theme = Theme.of(context);
    final p = Palette.of(c.spec, theme.brightness);
    final text = widget.recipe.text(c.arabic);
    final steps = text.steps;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.recipe.text(c.arabic).title, maxLines: 1),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
              child: Row(
                children: [
                  Text(
                    s.t('cookStep', {
                      'n': '${_index + 1}',
                      'total': '${steps.length}',
                    }),
                    style: theme.textTheme.labelLarge?.copyWith(color: p.primary),
                  ),
                  const Spacer(),
                  Text(
                    '${c.temp(widget.recipe.tempC)} · ${widget.recipe.timeLabel()} ${s.t('minutesShort')}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: steps.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) => SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
                  child: Text(
                    steps[i],
                    style: theme.textTheme.headlineMedium?.copyWith(height: 1.45),
                  ),
                ),
              ),
            ),
            Container(
              margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              decoration: BoxDecoration(
                color: p.card,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: p.line),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        onPressed: () => _setMinutes(_timerMinutes - 1),
                        icon: const Icon(Icons.remove_circle_outline),
                        tooltip: '-1',
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Text(
                          _remaining > 0 || _running
                              ? _clock
                              : '$_timerMinutes:00',
                          style: theme.textTheme.displayLarge?.copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                            color: _remaining == 0 && !_running && _timer != null
                                ? p.accent
                                : p.ink,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => _setMinutes(_timerMinutes + 1),
                        icon: const Icon(Icons.add_circle_outline),
                        tooltip: '+1',
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton(
                          onPressed: _toggle,
                          child: Text(
                            _running ? s.t('timerPause') : s.t('timerStart'),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton(
                        onPressed: _reset,
                        child: Text(s.t('timerReset')),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _index == 0
                          ? null
                          : () => _controller.previousPage(
                                duration: const Duration(milliseconds: 220),
                                curve: Curves.easeOut,
                              ),
                      child: Text(s.t('cookBack')),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        if (_index == steps.length - 1) {
                          _finish();
                        } else {
                          _controller.nextPage(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOut,
                          );
                        }
                      },
                      child: Text(
                        _index == steps.length - 1
                            ? s.t('cookDone')
                            : s.t('cookNext'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
