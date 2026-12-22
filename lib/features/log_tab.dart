import 'package:material_ui/material_ui.dart';

import '../core/config.dart';
import '../core/stats.dart';
import '../core/store.dart';
import '../core/strings.dart';

class LogTab extends StatefulWidget {
  const LogTab(
      {super.key, required this.store, required this.s, required this.onChanged});
  final Store store;
  final S s;
  final VoidCallback onChanged;

  @override
  State<LogTab> createState() => _LogTabState();
}

class _LogTabState extends State<LogTab> {
  final _ctl = TextEditingController();

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  Store get st => widget.store;
  S get s => widget.s;

  Future<void> _saveWeight() async {
    final v = double.tryParse(_ctl.text.replaceAll(',', '.'));
    if (v == null || v < 20 || v > 400) return;
    await st.addWeight(v);
    _ctl.clear();
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final water = st.waterOn(st.now());
    final goal = st.waterGoal;
    final weights = st.weights;
    final hist = st.history.reversed.take(30).toList();

    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(s.t('water_title'), style: theme.textTheme.titleLarge),
      const SizedBox(height: 8),
      LinearProgressIndicator(
          value: (water / goal).clamp(0.0, 1.0), minHeight: 10),
      const SizedBox(height: 4),
      Text(s.f('water_of', {'a': water, 'g': goal})),
      const SizedBox(height: 8),
      FilledButton.tonalIcon(
        icon: const Icon(Icons.local_drink),
        label: Text(s.f('water_add', {'ml': AppValues.glassMl})),
        onPressed: () async {
          await st.addWater(AppValues.glassMl);
          widget.onChanged();
        },
      ),
      const Divider(height: 32),
      Text(s.t('weight_title'), style: theme.textTheme.titleLarge),
      const SizedBox(height: 8),
      Row(children: [
        Expanded(
          child: TextField(
            controller: _ctl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
                labelText: s.t('weight_hint'), border: const OutlineInputBorder()),
          ),
        ),
        const SizedBox(width: 8),
        FilledButton(onPressed: _saveWeight, child: Text(s.t('weight_save'))),
      ]),
      const SizedBox(height: 8),
      Text(weights.isEmpty
          ? s.t('weight_none')
          : s.f('weight_last', {'w': weights.last.value.toStringAsFixed(1)})),
      if (weights.length >= 2) ...[
        const SizedBox(height: 8),
        SizedBox(
            height: 80,
            child: CustomPaint(
                painter: _Trend([for (final e in weights) e.value],
                    theme.colorScheme.primary),
                size: Size.infinite)),
      ],
      const Divider(height: 32),
      Text(s.t('history_title'), style: theme.textTheme.titleLarge),
      const SizedBox(height: 8),
      if (hist.isEmpty) Text(s.t('history_none')),
      for (final r in hist)
        ListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          leading: Icon(r.reachedTarget ? Icons.check_circle : Icons.timelapse,
              color: r.reachedTarget ? theme.colorScheme.primary : null),
          title: Text(s.f('history_item', {
            'h': r.length.inHours,
            'm': r.length.inMinutes % 60,
            'g': r.targetHours
          })),
          subtitle: Text(
              '${dayKey(r.end)}  ·  ${r.reachedTarget ? s.t('met') : s.t('not_met')}'),
        ),
    ]);
  }
}

class _Trend extends CustomPainter {
  _Trend(this.v, this.color);
  final List<double> v;
  final Color color;

  @override
  void paint(Canvas c, Size size) {
    final lo = v.reduce((a, b) => a < b ? a : b);
    final hi = v.reduce((a, b) => a > b ? a : b);
    final span = (hi - lo) == 0 ? 1.0 : hi - lo;
    final p = Path();
    for (var i = 0; i < v.length; i++) {
      final x = size.width * i / (v.length - 1);
      final y = size.height - size.height * (v[i] - lo) / span;
      i == 0 ? p.moveTo(x, y) : p.lineTo(x, y);
    }
    c.drawPath(
        p,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3);
  }

  @override
  bool shouldRepaint(_Trend o) => o.v != v;
}
