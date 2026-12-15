import 'package:shared_preferences/shared_preferences.dart';

/// 美国加班规则档位：联邦 FLSA 或加州。
enum UsOtRule {
  federal,
  california;

  static UsOtRule fromStorage(String? raw) {
    if (raw == UsOtRule.california.name) return UsOtRule.california;
    return UsOtRule.federal;
  }
}

/// 美国加班倍率与阈值（Federal / California）。
///
/// prefs / job map 前缀均为 `us_*`，不与其他国家共用。
class UsOvertimeRates {
  static const String jobKey = 'overtimeRates';

  static const String _keyRule = 'us_ot_rule';
  static const String _keyWeeklyOt = 'us_overtime_weekly';
  static const String _keyDailyOt = 'us_overtime_daily';
  static const String _keyDailyDouble = 'us_overtime_daily_double';
  static const String _keySeventhOt = 'us_overtime_seventh';
  static const String _keySeventhDouble = 'us_overtime_seventh_double';
  static const String _keyWeeklyThreshold = 'us_weekly_threshold';
  static const String _keyDailyOtAfter = 'us_daily_ot_after';
  static const String _keyDailyDoubleAfter = 'us_daily_double_after';
  static const String _keyWorkweekStart = 'us_workweek_start';

  /// [UsOtRule.federal] 或 [UsOtRule.california]
  final UsOtRule rule;

  /// 周加班倍率（默认 1.5）
  final double weeklyOtRate;

  /// 日加班倍率 8–12h（加州，默认 1.5）
  final double dailyOtRate;

  /// 日双倍 >12h（加州，默认 2.0）
  final double dailyDoubleRate;

  /// 第 7 连续工作日前 8h（默认 1.5）
  final double seventhDayOtRate;

  /// 第 7 连续工作日超 8h（默认 2.0）
  final double seventhDayDoubleRate;

  /// 周标准工时阈值（默认 40）
  final double weeklyThresholdHours;

  /// 日加班起点小时（默认 8）
  final double dailyOtAfterHours;

  /// 日双倍起点小时（默认 12）
  final double dailyDoubleAfterHours;

  /// 工作周起始 weekday：`DateTime.monday`…`DateTime.sunday`（默认周日）
  final int workweekStartWeekday;

  const UsOvertimeRates({
    this.rule = UsOtRule.federal,
    this.weeklyOtRate = 1.5,
    this.dailyOtRate = 1.5,
    this.dailyDoubleRate = 2.0,
    this.seventhDayOtRate = 1.5,
    this.seventhDayDoubleRate = 2.0,
    this.weeklyThresholdHours = 40.0,
    this.dailyOtAfterHours = 8.0,
    this.dailyDoubleAfterHours = 12.0,
    this.workweekStartWeekday = DateTime.sunday,
  });

  static const legalDefaults = UsOvertimeRates();

  static const _allKeys = [
    _keyRule,
    _keyWeeklyOt,
    _keyDailyOt,
    _keyDailyDouble,
    _keySeventhOt,
    _keySeventhDouble,
    _keyWeeklyThreshold,
    _keyDailyOtAfter,
    _keyDailyDoubleAfter,
    _keyWorkweekStart,
  ];

  static String formulaToken(double rate) {
    if (rate == rate.roundToDouble()) return rate.toInt().toString();
    final s = rate.toStringAsFixed(2);
    return s.replaceFirst(RegExp(r'\.?0+$'), '');
  }

  static String displayToken(double rate) => formulaToken(rate);

  UsOvertimeRates copyWith({
    UsOtRule? rule,
    double? weeklyOtRate,
    double? dailyOtRate,
    double? dailyDoubleRate,
    double? seventhDayOtRate,
    double? seventhDayDoubleRate,
    double? weeklyThresholdHours,
    double? dailyOtAfterHours,
    double? dailyDoubleAfterHours,
    int? workweekStartWeekday,
  }) =>
      UsOvertimeRates(
        rule: rule ?? this.rule,
        weeklyOtRate: weeklyOtRate ?? this.weeklyOtRate,
        dailyOtRate: dailyOtRate ?? this.dailyOtRate,
        dailyDoubleRate: dailyDoubleRate ?? this.dailyDoubleRate,
        seventhDayOtRate: seventhDayOtRate ?? this.seventhDayOtRate,
        seventhDayDoubleRate:
            seventhDayDoubleRate ?? this.seventhDayDoubleRate,
        weeklyThresholdHours:
            weeklyThresholdHours ?? this.weeklyThresholdHours,
        dailyOtAfterHours: dailyOtAfterHours ?? this.dailyOtAfterHours,
        dailyDoubleAfterHours:
            dailyDoubleAfterHours ?? this.dailyDoubleAfterHours,
        workweekStartWeekday:
            workweekStartWeekday ?? this.workweekStartWeekday,
      );

  Map<String, dynamic> toJobFields() => {
        jobKey: {
          'rule': rule.name,
          'weeklyOt': weeklyOtRate,
          'dailyOt': dailyOtRate,
          'dailyDouble': dailyDoubleRate,
          'seventhOt': seventhDayOtRate,
          'seventhDouble': seventhDayDoubleRate,
          'weeklyThreshold': weeklyThresholdHours,
          'dailyOtAfter': dailyOtAfterHours,
          'dailyDoubleAfter': dailyDoubleAfterHours,
          'workweekStart': workweekStartWeekday,
        },
      };

  static UsOvertimeRates? fromMap(Map<String, dynamic> job) {
    final raw = job[jobKey];
    if (raw is! Map) return null;
    return fromJobMap(job);
  }

  static UsOvertimeRates fromJobMap(
    Map<String, dynamic> job, {
    UsOvertimeRates fallback = legalDefaults,
  }) {
    final raw = job[jobKey];
    if (raw is! Map) return fallback;
    final m = Map<String, dynamic>.from(raw);
    return UsOvertimeRates(
      rule: UsOtRule.fromStorage(m['rule'] as String?),
      weeklyOtRate: (m['weeklyOt'] as num?)?.toDouble() ?? fallback.weeklyOtRate,
      dailyOtRate: (m['dailyOt'] as num?)?.toDouble() ?? fallback.dailyOtRate,
      dailyDoubleRate:
          (m['dailyDouble'] as num?)?.toDouble() ?? fallback.dailyDoubleRate,
      seventhDayOtRate:
          (m['seventhOt'] as num?)?.toDouble() ?? fallback.seventhDayOtRate,
      seventhDayDoubleRate: (m['seventhDouble'] as num?)?.toDouble() ??
          fallback.seventhDayDoubleRate,
      weeklyThresholdHours: (m['weeklyThreshold'] as num?)?.toDouble() ??
          fallback.weeklyThresholdHours,
      dailyOtAfterHours:
          (m['dailyOtAfter'] as num?)?.toDouble() ?? fallback.dailyOtAfterHours,
      dailyDoubleAfterHours: (m['dailyDoubleAfter'] as num?)?.toDouble() ??
          fallback.dailyDoubleAfterHours,
      workweekStartWeekday:
          (m['workweekStart'] as num?)?.toInt() ?? fallback.workweekStartWeekday,
    );
  }

  static Future<UsOvertimeRates> load() async {
    final prefs = await SharedPreferences.getInstance();
    return UsOvertimeRates(
      rule: UsOtRule.fromStorage(prefs.getString(_keyRule)),
      weeklyOtRate: prefs.getDouble(_keyWeeklyOt) ?? legalDefaults.weeklyOtRate,
      dailyOtRate: prefs.getDouble(_keyDailyOt) ?? legalDefaults.dailyOtRate,
      dailyDoubleRate:
          prefs.getDouble(_keyDailyDouble) ?? legalDefaults.dailyDoubleRate,
      seventhDayOtRate:
          prefs.getDouble(_keySeventhOt) ?? legalDefaults.seventhDayOtRate,
      seventhDayDoubleRate: prefs.getDouble(_keySeventhDouble) ??
          legalDefaults.seventhDayDoubleRate,
      weeklyThresholdHours: prefs.getDouble(_keyWeeklyThreshold) ??
          legalDefaults.weeklyThresholdHours,
      dailyOtAfterHours:
          prefs.getDouble(_keyDailyOtAfter) ?? legalDefaults.dailyOtAfterHours,
      dailyDoubleAfterHours: prefs.getDouble(_keyDailyDoubleAfter) ??
          legalDefaults.dailyDoubleAfterHours,
      workweekStartWeekday:
          prefs.getInt(_keyWorkweekStart) ?? legalDefaults.workweekStartWeekday,
    );
  }

  static Future<void> saveAll(UsOvertimeRates rates) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyRule, rates.rule.name);
    await prefs.setDouble(_keyWeeklyOt, rates.weeklyOtRate);
    await prefs.setDouble(_keyDailyOt, rates.dailyOtRate);
    await prefs.setDouble(_keyDailyDouble, rates.dailyDoubleRate);
    await prefs.setDouble(_keySeventhOt, rates.seventhDayOtRate);
    await prefs.setDouble(_keySeventhDouble, rates.seventhDayDoubleRate);
    await prefs.setDouble(_keyWeeklyThreshold, rates.weeklyThresholdHours);
    await prefs.setDouble(_keyDailyOtAfter, rates.dailyOtAfterHours);
    await prefs.setDouble(_keyDailyDoubleAfter, rates.dailyDoubleAfterHours);
    await prefs.setInt(_keyWorkweekStart, rates.workweekStartWeekday);
  }

  static Future<void> clearPersisted() async {
    final prefs = await SharedPreferences.getInstance();
    for (final k in _allKeys) {
      await prefs.remove(k);
    }
  }

  /// Nonexempt 月薪 → 时薪（DIR：月薪×12÷52÷每周标准工时）。
  static double monthlyToHourly({
    required double monthlySalary,
    double weeklyHours = 40.0,
  }) {
    if (monthlySalary <= 0 || weeklyHours <= 0) return 0.0;
    return monthlySalary * 12.0 / 52.0 / weeklyHours;
  }
}
