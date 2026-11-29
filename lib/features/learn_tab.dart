import 'package:material_ui/material_ui.dart';

import '../core/strings.dart';

/// Education cards; keys l1..l6 in the string tables.
const learnCount = 6;

class LearnTab extends StatelessWidget {
  const LearnTab({super.key, required this.s});
  final S s;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(s.t('learn_title'), style: theme.textTheme.titleLarge),
      const SizedBox(height: 4),
      Text(s.t('learn_note'), style: theme.textTheme.bodySmall),
      const SizedBox(height: 12),
      for (var i = 1; i <= learnCount; i++)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(s.t('l${i}_t'), style: theme.textTheme.titleMedium),
              const SizedBox(height: 6),
              Text(s.t('l${i}_b')),
            ]),
          ),
        ),
    ]);
  }
}
