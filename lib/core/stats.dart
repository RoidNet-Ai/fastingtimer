/// One finished fast.
class FastRecord {
  const FastRecord(this.start, this.end, this.targetHours);
  final DateTime start;
  final DateTime end;
  final int targetHours;

  Duration get length => end.difference(start);
  bool get reachedTarget => length >= Duration(hours: targetHours);

  String encode() =>
      '${start.millisecondsSinceEpoch}|${end.millisecondsSinceEpoch}|$targetHours';

  static FastRecord? decode(String s) {
    final p = s.split('|');
    if (p.length != 3) return null;
    final a = int.tryParse(p[0]), b = int.tryParse(p[1]), c = int.tryParse(p[2]);
    if (a == null || b == null || c == null) return null;
    return FastRecord(DateTime.fromMillisecondsSinceEpoch(a),
        DateTime.fromMillisecondsSinceEpoch(b), c);
  }
}

DateTime dayOf(DateTime t) => DateTime(t.year, t.month, t.day);

String dayKey(DateTime t) =>
    '${t.year.toString().padLeft(4, '0')}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';

/// Days on which a fast that reached its target ended.
Set<DateTime> completedDays(Iterable<FastRecord> r) =>
    {for (final f in r) if (f.reachedTarget) dayOf(f.end)};

/// Current streak: consecutive days with a completed fast, counted back from
/// today. A streak is still alive if the latest completed day is yesterday.
int currentStreak(Iterable<FastRecord> r, DateTime now) {
  final days = completedDays(r);
  var d = dayOf(now);
  if (!days.contains(d)) d = d.subtract(const Duration(days: 1));
  var n = 0;
  while (days.contains(d)) {
    n++;
    d = DateTime(d.year, d.month, d.day - 1);
  }
  return n;
}

int bestStreak(Iterable<FastRecord> r) {
  final days = completedDays(r).toList()..sort();
  var best = 0, run = 0;
  DateTime? prev;
  for (final d in days) {
    run = prev != null && DateTime(prev.year, prev.month, prev.day + 1) == d
        ? run + 1
        : 1;
    if (run > best) best = run;
    prev = d;
  }
  return best;
}

/// Average length in hours of completed-target fasts, or null.
double? averageHours(Iterable<FastRecord> r) {
  if (r.isEmpty) return null;
  final total = r.fold<int>(0, (a, f) => a + f.length.inMinutes);
  return total / r.length / 60;
}

String formatHms(Duration d) {
  final h = d.inHours, m = d.inMinutes % 60, s = d.inSeconds % 60;
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(h)}:${two(m)}:${two(s)}';
}
