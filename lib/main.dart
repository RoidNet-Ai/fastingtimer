import 'package:material_ui/material_ui.dart';

import 'core/config.dart';
import 'core/store.dart';
import 'features/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(FastingTimerApp(store: await Store.open()));
}

class FastingTimerApp extends StatelessWidget {
  const FastingTimerApp({super.key, required this.store});
  final Store store;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Fasting Timer',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: AppValues.seed),
        ),
        darkTheme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
              seedColor: AppValues.seed, brightness: Brightness.dark),
        ),
        home: HomePage(store: store),
      );
}
