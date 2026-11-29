import 'package:fastingtimer/core/store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late DateTime t;
  Future<Store> open() async {
    SharedPreferences.setMockInitialValues({});
    t = DateTime(2026, 11, 30, 20);
    return Store.open(clock: () => t);
  }

  test('start and end a fast stores a record', () async {
    final s = await open();
    await s.setPlan('p168');
    await s.startFast();
    expect(s.activeStart, isNotNull);
    t = t.add(const Duration(hours: 16, minutes: 1));
    final r = await s.endFast();
    expect(r!.reachedTarget, isTrue);
    expect(s.activeStart, isNull);
    expect(s.history.length, 1);
  });
  test('plan change mid-fast does not change the active goal', () async {
    final s = await open();
    await s.setPlan('p168');
    await s.startFast();
    await s.setPlan('p204');
    expect(s.activeTarget, 16);
    expect(s.targetHours, 20);
  });
  test('custom hours drive the goal', () async {
    final s = await open();
    await s.setPlan('custom');
    await s.setCustomHours(14);
    expect(s.targetHours, 14);
  });
  test('water adds per day and weight keeps one entry per day', () async {
    final s = await open();
    await s.addWater(250);
    await s.addWater(250);
    expect(s.waterOn(t), 500);
    t = t.add(const Duration(days: 1));
    expect(s.waterOn(t), 0);
    await s.addWeight(80.0);
    await s.addWeight(79.5);
    expect(s.weights.length, 1);
    expect(s.weights.single.value, 79.5);
  });
  test('discard removes the active fast without history', () async {
    final s = await open();
    await s.startFast();
    await s.cancelFast();
    expect(s.activeStart, isNull);
    expect(s.history, isEmpty);
  });
}
