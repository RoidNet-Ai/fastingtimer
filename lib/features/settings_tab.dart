import 'package:material_ui/material_ui.dart';

import '../core/config.dart';
import '../core/store.dart';
import '../core/strings.dart';

import '../core/widgets/roidnet_settings_section.dart';
class SettingsTab extends StatelessWidget {
  const SettingsTab(
      {super.key, required this.store, required this.s, required this.onChanged});
  final Store store;
  final S s;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final goal = store.waterGoal;
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(s.t('language'), style: theme.textTheme.titleMedium),
      const SizedBox(height: 8),
      Wrap(spacing: 8, children: [
        for (final l in kLocales)
          ChoiceChip(
            label: Text(localeNames[l]!),
            selected: store.locale == l,
            onSelected: (_) async {
              await store.setLocale(l);
              onChanged();
            },
          ),
      ]),
      const Divider(height: 32),
      Text(s.t('water_goal'), style: theme.textTheme.titleMedium),
      Row(children: [
        IconButton(
          icon: const Icon(Icons.remove_circle_outline),
          onPressed: goal <= AppConfig.waterGoalMinMl
              ? null
              : () async {
                  await store.setWaterGoal(goal - AppConfig.waterGoalStepMl);
                  onChanged();
                },
        ),
        Expanded(
            child: Text('$goal ml',
                textAlign: TextAlign.center, style: theme.textTheme.titleLarge)),
        IconButton(
          icon: const Icon(Icons.add_circle_outline),
          onPressed: goal >= AppConfig.waterGoalMaxMl
              ? null
              : () async {
                  await store.setWaterGoal(goal + AppConfig.waterGoalStepMl);
                  onChanged();
                },
        ),
      ]),
      Text(s.t('water_goal_note'), style: theme.textTheme.bodySmall),
      const Divider(height: 32),
      Text(s.t('disclaimer_title'), style: theme.textTheme.titleMedium),
      const SizedBox(height: 6),
      Text(s.t('disclaimer')),
      const SizedBox(height: 6),
      Text(s.t('about_ads'), style: theme.textTheme.bodySmall),
      const Divider(height: 32),
      Text(s.t('privacy'), style: theme.textTheme.titleMedium),
      const SizedBox(height: 6),
      Text(s.t('privacy_note')),
      const SizedBox(height: 12),
      OutlinedButton(
        onPressed: () async {
          final ok = await showDialog<bool>(
            context: context,
            builder: (c) => Directionality(
              textDirection: s.rtl ? TextDirection.rtl : TextDirection.ltr,
              child: AlertDialog(
                content: Text(s.t('erase_confirm')),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(c, false),
                      child: Text(s.t('no'))),
                  TextButton(
                      onPressed: () => Navigator.pop(c, true),
                      child: Text(s.t('yes'))),
                ],
              ),
            ),
          );
          if (ok == true) {
            final loc = store.locale;
            await store.clearAll();
            await store.setLocale(loc);
            onChanged();
          }
        },
        child: Text(s.t('erase')),
      ),
          const SizedBox(height: 12),
          RoidnetSettingsSection(skip: {}),
        ]);
  }
}
