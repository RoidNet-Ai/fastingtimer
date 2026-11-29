import 'package:material_ui/material_ui.dart';

import '../core/config.dart';
import '../core/stats.dart';
import '../core/store.dart';
import '../core/strings.dart';
import 'home_page.dart';

class TimerTab extends StatelessWidget {
  const TimerTab(
      {super.key, required this.store, required this.s, required this.onChanged});
  final Store store;
  final S s;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final start = store.activeStart;
    final hist = store.history;
    final now = store.now();
    final active = start != null;
    final target = active ? store.activeTarget : store.targetHours;
    final elapsed = active ? now.difference(start) : Duration.zero;
    final goal = Duration(hours: target);
    final frac = active ? (elapsed.inSeconds / goal.inSeconds).clamp(0.0, 1.0) : 0.0;
    final reached = active && elapsed >= goal;

    return ListView(padding: const EdgeInsets.all(16), children: [
      if (!active) ...[
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final id in planIds)
            ChoiceChip(
              label: Text(planLabel(s, id)),
              selected: store.planId == id,
              onSelected: (_) async {
                await store.setPlan(id);
                onChanged();
              },
            ),
        ]),
        const SizedBox(height: 8),
        Text(
            store.planId == 'custom'
                ? s.f('custom_hours', {'h': store.customHours})
                : planDesc(s, store.planId, store.targetHours),
            style: theme.textTheme.bodyMedium),
        if (store.planId == 'custom')
          Slider(
            value: store.customHours.toDouble(),
            min: AppConfig.customMinHours.toDouble(),
            max: AppConfig.customMaxHours.toDouble(),
            divisions: AppConfig.customMaxHours - AppConfig.customMinHours,
            label: '${store.customHours}',
            onChanged: (v) async {
              await store.setCustomHours(v.round());
              onChanged();
            },
          ),
      ],
      const SizedBox(height: 16),
      Center(
        child: SizedBox(
          width: 240,
          height: 240,
          child: Stack(alignment: Alignment.center, children: [
            SizedBox(
              width: 240,
              height: 240,
              child: CircularProgressIndicator(
                value: frac,
                strokeWidth: 14,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
              ),
            ),
            Column(mainAxisSize: MainAxisSize.min, children: [
              Text(active ? s.t('fasting_now') : s.t('tab_timer'),
                  style: theme.textTheme.titleMedium),
              Text(active ? formatHms(elapsed) : formatHms(goal),
                  style: theme.textTheme.displaySmall
                      ?.copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
              Text(s.f('target_label', {'h': target}),
                  style: theme.textTheme.bodyMedium),
            ]),
          ]),
        ),
      ),
      const SizedBox(height: 12),
      Center(
        child: Text(
          active
              ? (reached
                  ? s.t('goal_reached')
                  : s.f('remaining', {'t': formatHms(goal - elapsed)}))
              : s.t('idle_hint'),
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge,
        ),
      ),
      const SizedBox(height: 16),
      if (!active)
        FilledButton.icon(
          icon: const Icon(Icons.play_arrow),
          label: Text(s.t('start_fast')),
          onPressed: () async {
            await store.startFast();
            onChanged();
          },
        )
      else
        Row(children: [
          Expanded(
            child: FilledButton.icon(
              icon: const Icon(Icons.stop),
              label: Text(s.t('end_fast')),
              onPressed: () async {
                await store.endFast();
                onChanged();
              },
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton(
            onPressed: () async {
              await store.cancelFast();
              onChanged();
            },
            child: Text(s.t('cancel_fast')),
          ),
        ]),
      const SizedBox(height: 24),
      Row(children: [
        _stat(theme, s.t('streak'), '${currentStreak(hist, now)} ${s.t('days')}'),
        _stat(theme, s.t('best_streak'), '${bestStreak(hist)} ${s.t('days')}'),
        _stat(theme, s.t('fasts_done'), '${hist.length}'),
      ]),
    ]);
  }

  Widget _stat(ThemeData theme, String label, String value) => Expanded(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            child: Column(children: [
              Text(value, style: theme.textTheme.titleLarge),
              Text(label, style: theme.textTheme.bodySmall),
            ]),
          ),
        ),
      );
}
