import 'package:material_ui/material_ui.dart';

/// Single source for app-wide values (no hardcoded rules elsewhere).
class AppConfig {
  static const packageName = 'com.roidnet.fastingtimer';
  static const seed = Color(0xFF14532D);
  static const defaultLocale = 'en';

  /// Fasting plans as hours fasting. The eating window is 24 minus fasting hours.
  /// Plan names are common community labels, not medical protocols.
  static const plans = <Plan>[
    Plan('p168', 16),
    Plan('p186', 18),
    Plan('p204', 20),
    Plan('omad', 23),
  ];
  static const customMinHours = 12;
  static const customMaxHours = 23;
  static const defaultPlanId = 'p168';

  /// One tap on the water button adds this many millilitres.
  static const glassMl = 250;

  /// Default personal water target in millilitres. Users can change it.
  /// MedlinePlus gives a total of 2.7 to 3.7 litres of water a day for adults
  /// from food and drinks together, and says needs vary:
  /// https://medlineplus.gov/ency/article/002471.htm
  static const defaultWaterGoalMl = 2000;
  static const waterGoalStepMl = 250;
  static const waterGoalMinMl = 500;
  static const waterGoalMaxMl = 4000;

  /// Weight entries kept per user (oldest dropped).
  static const maxWeights = 120;
}

class Plan {
  const Plan(this.id, this.fastHours);
  final String id;
  final int fastHours;
  int get eatHours => 24 - fastHours;
}
