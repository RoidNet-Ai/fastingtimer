import 'package:fastingtimer/core/stats.dart';
import 'package:flutter_test/flutter_test.dart';

FastRecord rec(DateTime end, int hours, int target) =>
    FastRecord(end.subtract(Duration(hours: hours)), end, target);

void main() {
  final now = DateTime(2026, 11, 30, 9);
  test('target reached only at or above goal', () {
    expect(rec(now, 16, 16).reachedTarget, isTrue);
    expect(rec(now, 15, 16).reachedTarget, isFalse);
  });
  test('streak counts consecutive completed days', () {
    final r = [
      rec(DateTime(2026, 11, 30, 8), 16, 16),
      rec(DateTime(2026, 11, 29, 8), 17, 16),
      rec(DateTime(2026, 11, 28, 8), 16, 16),
      rec(DateTime(2026, 11, 26, 8), 16, 16),
    ];
    expect(currentStreak(r, now), 3);
    expect(bestStreak(r), 3);
  });
  test('streak stays alive if last completed day is yesterday', () {
    final r = [rec(DateTime(2026, 11, 29, 8), 16, 16)];
    expect(currentStreak(r, now), 1);
  });
  test('streak resets after a missed day and ignores early ends', () {
    final r = [
      rec(DateTime(2026, 11, 27, 8), 16, 16),
      rec(DateTime(2026, 11, 30, 8), 10, 16),
    ];
    expect(currentStreak(r, now), 0);
  });
  test('record round trip and bad input', () {
    final a = rec(now, 16, 16);
    final b = FastRecord.decode(a.encode())!;
    expect(b.start, a.start);
    expect(b.targetHours, 16);
    expect(FastRecord.decode('x|y'), isNull);
  });
  test('formatHms', () {
    expect(formatHms(const Duration(hours: 16, minutes: 5, seconds: 9)), '16:05:09');
  });
}
