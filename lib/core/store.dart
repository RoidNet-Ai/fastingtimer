import 'package:shared_preferences/shared_preferences.dart';

import 'config.dart';
import 'stats.dart';

/// On-device data only. No account, nothing leaves the phone.
class Store {
  Store(this._p, {DateTime Function()? clock}) : now = clock ?? DateTime.now;
  final SharedPreferences _p;
  final DateTime Function() now;

  static Future<Store> open({DateTime Function()? clock}) async =>
      Store(await SharedPreferences.getInstance(), clock: clock);

  // Language
  String get locale => _p.getString('locale') ?? AppValues.defaultLocale;
  Future<void> setLocale(String v) => _p.setString('locale', v);

  // Plan choice (plan id or 'custom' with hours)
  String get planId => _p.getString('plan') ?? AppValues.defaultPlanId;
  int get customHours => _p.getInt('custom_hours') ?? 14;
  Future<void> setPlan(String id) => _p.setString('plan', id);
  Future<void> setCustomHours(int h) => _p.setInt('custom_hours', h);

  int get targetHours {
    if (planId == 'custom') return customHours;
    return AppValues.plans
        .firstWhere((p) => p.id == planId, orElse: () => AppValues.plans.first)
        .fastHours;
  }

  // Active fast
  DateTime? get activeStart {
    final v = _p.getInt('active_start');
    return v == null ? null : DateTime.fromMillisecondsSinceEpoch(v);
  }

  int get activeTarget => _p.getInt('active_target') ?? targetHours;

  Future<void> startFast() async {
    await _p.setInt('active_start', now().millisecondsSinceEpoch);
    await _p.setInt('active_target', targetHours);
  }

  /// Ends the active fast and stores it. Returns the record.
  Future<FastRecord?> endFast() async {
    final s = activeStart;
    if (s == null) return null;
    final rec = FastRecord(s, now(), activeTarget);
    final list = _p.getStringList('history') ?? [];
    await _p.setStringList('history', [...list, rec.encode()]);
    await _p.remove('active_start');
    await _p.remove('active_target');
    return rec;
  }

  Future<void> cancelFast() async {
    await _p.remove('active_start');
    await _p.remove('active_target');
  }

  List<FastRecord> get history => [
        for (final s in _p.getStringList('history') ?? const <String>[])
          if (FastRecord.decode(s) != null) FastRecord.decode(s)!,
      ];

  // Water
  int get waterGoal => _p.getInt('water_goal') ?? AppValues.defaultWaterGoalMl;
  Future<void> setWaterGoal(int ml) => _p.setInt('water_goal', ml);
  int waterOn(DateTime d) => _p.getInt('water_${dayKey(d)}') ?? 0;
  Future<void> addWater(int ml) async {
    final k = 'water_${dayKey(now())}';
    final v = ((_p.getInt(k) ?? 0) + ml).clamp(0, 20000);
    await _p.setInt(k, v);
  }

  // Weight (kg), one entry per day, latest wins
  List<MapEntry<String, double>> get weights {
    final out = <MapEntry<String, double>>[];
    for (final s in _p.getStringList('weights') ?? const <String>[]) {
      final p = s.split('|');
      final v = p.length == 2 ? double.tryParse(p[1]) : null;
      if (v != null) out.add(MapEntry(p[0], v));
    }
    return out;
  }

  Future<void> addWeight(double kg) async {
    final today = dayKey(now());
    final list = [
      for (final e in weights)
        if (e.key != today) e,
      MapEntry(today, kg),
    ];
    final keep = list.length > AppValues.maxWeights
        ? list.sublist(list.length - AppValues.maxWeights)
        : list;
    await _p.setStringList('weights', [for (final e in keep) '${e.key}|${e.value}']);
  }

  Future<void> clearAll() => _p.clear();
}
