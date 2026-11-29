import 'package:material_ui/material_ui.dart';
import 'package:fastingtimer/core/strings.dart';
import 'package:fastingtimer/core/store.dart';
import 'package:fastingtimer/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('start, end a fast, add water and switch language', (tester) async {
    SharedPreferences.setMockInitialValues({});
    var t = DateTime(2026, 11, 30, 20);
    final store = await Store.open(clock: () => t);
    await tester.pumpWidget(FastingTimerApp(store: store));
    await tester.pumpAndSettle();

    expect(find.text('Start fast'), findsOneWidget);
    await tester.tap(find.text('Start fast'));
    await tester.pumpAndSettle();
    expect(find.text('End fast'), findsOneWidget);
    t = t.add(const Duration(hours: 16));
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Goal reached. You can end your fast any time.'), findsOneWidget);
    await tester.tap(find.text('End fast'));
    await tester.pumpAndSettle();
    expect(store.history.length, 1);
    expect(find.text('Start fast'), findsOneWidget);

    await tester.tap(find.text('Log'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Add a glass'));
    await tester.pumpAndSettle();
    expect(find.text('250 of 2000 ml'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(localeNames['ar']!));
    await tester.pumpAndSettle();
    expect(find.text(S('ar').t('tab_timer')), findsWidgets);
    expect(find.text(S('ar').t('disclaimer_title')), findsOneWidget);
  });

  testWidgets('erase keeps language and clears data', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = await Store.open();
    await store.addWater(500);
    await store.setLocale('ar');
    await tester.pumpWidget(FastingTimerApp(store: store));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S('ar').t('tab_settings')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text(S('ar').t('erase')), 200,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text(S('ar').t('erase')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S('ar').t('yes')));
    await tester.pumpAndSettle();
    expect(store.waterOn(store.now()), 0);
    expect(store.locale, 'ar');
  });
}
