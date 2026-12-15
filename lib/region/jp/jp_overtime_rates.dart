import 'package:shared_preferences/shared_preferences.dart';

/// 日本加班费率配置。
/// 时薪制挂在每份工作的 [jobKey]；月薪加班制仍用全局 SharedPreferences。
class JpOvertimeRates {
  /// 时薪工作 map 上的费率字段。
  static const String jobKey = 'overtimeRates';

  // SharedPreferences keys
  static const String _keyWeekdayUnder60h = 'jp_overtime_weekday_under60h';
  static const String _keyWeekdayOver60h = 'jp_overtime_weekday_over60h';
  static const String _keyLegalHoliday = 'jp_overtime_legal_holiday';
  static const String _keyLateNight = 'jp_overtime_late_night';
  static const String _keyWithinStatutoryDaily =
      'jp_overtime_within_statutory_daily';
  static const String _keyFlexibleSpecialIndustry =
      'jp_flexible_special_industry';

  // 法定默认倍率
  static const double defaultWeekdayUnder60h = 1.25;
  static const double defaultWeekdayOver60h = 1.50;
  static const double defaultLegalHoliday = 1.35;
  static const double defaultLateNight = 0.25;
  /// 法定内残業（1日8時間まで）：超过所定但未超日8h
  static const double defaultWithinStatutoryDaily = 1.0;

  final double weekdayUnder60h;
  final double weekdayOver60h;
  final double legalHoliday;
  final double lateNight;
  final double withinStatutoryDaily;
  /// 弹性工作制：特定行业开关（true = 44h制，false = 40h制）
  final bool flexibleSpecialIndustry;

  const JpOvertimeRates({
    this.weekdayUnder60h = defaultWeekdayUnder60h,
    this.weekdayOver60h = defaultWeekdayOver60h,
    this.legalHoliday = defaultLegalHoliday,
    this.lateNight = defaultLateNight,
    this.withinStatutoryDaily = defaultWithinStatutoryDaily,
    this.flexibleSpecialIndustry = false,
  });

  static const JpOvertimeRates legalDefaults = JpOvertimeRates();

  /// 从时薪工作 map（含 [jobKey]）或费率子 map（[toMap] 输出）解析；无效时返回 null。
  /// 不含费率字段的工作 map 必须返回 null，以便迁移补全。
  static JpOvertimeRates? fromMap(Map<String, dynamic>? map) {
    if (map == null || map.isEmpty) return null;
    final nested = map[jobKey];
    final Map<String, dynamic> src;
    if (nested is Map) {
      src = Map<String, dynamic>.from(nested);
    } else if (map.containsKey(jobKey)) {
      return null;
    } else if (_hasRateFields(map)) {
      src = Map<String, dynamic>.from(map);
    } else {
      return null;
    }
    if (src.isEmpty) return null;
    return JpOvertimeRates(
      weekdayUnder60h:
          (src['weekdayUnder60h'] as num?)?.toDouble() ?? defaultWeekdayUnder60h,
      weekdayOver60h:
          (src['weekdayOver60h'] as num?)?.toDouble() ?? defaultWeekdayOver60h,
      legalHoliday:
          (src['legalHoliday'] as num?)?.toDouble() ?? defaultLegalHoliday,
      lateNight: (src['lateNight'] as num?)?.toDouble() ?? defaultLateNight,
      withinStatutoryDaily: (src['withinStatutoryDaily'] as num?)?.toDouble() ??
          defaultWithinStatutoryDaily,
      flexibleSpecialIndustry: src['flexibleSpecialIndustry'] as bool? ?? false,
    );
  }

  static bool _hasRateFields(Map<String, dynamic> map) =>
      map.containsKey('weekdayUnder60h') ||
      map.containsKey('weekdayOver60h') ||
      map.containsKey('legalHoliday') ||
      map.containsKey('lateNight') ||
      map.containsKey('withinStatutoryDaily') ||
      map.containsKey('flexibleSpecialIndustry');

  static JpOvertimeRates fromJobMap(
    Map<String, dynamic>? job, {
    JpOvertimeRates fallback = legalDefaults,
  }) =>
      fromMap(job) ?? fallback;

  Map<String, dynamic> toMap() => {
        'weekdayUnder60h': weekdayUnder60h,
        'weekdayOver60h': weekdayOver60h,
        'legalHoliday': legalHoliday,
        'lateNight': lateNight,
        'withinStatutoryDaily': withinStatutoryDaily,
        'flexibleSpecialIndustry': flexibleSpecialIndustry,
      };

  Map<String, dynamic> toJobFields() => {jobKey: toMap()};

  JpOvertimeRates copyWith({
    double? weekdayUnder60h,
    double? weekdayOver60h,
    double? legalHoliday,
    double? lateNight,
    double? withinStatutoryDaily,
    bool? flexibleSpecialIndustry,
  }) =>
      JpOvertimeRates(
        weekdayUnder60h: weekdayUnder60h ?? this.weekdayUnder60h,
        weekdayOver60h: weekdayOver60h ?? this.weekdayOver60h,
        legalHoliday: legalHoliday ?? this.legalHoliday,
        lateNight: lateNight ?? this.lateNight,
        withinStatutoryDaily:
            withinStatutoryDaily ?? this.withinStatutoryDaily,
        flexibleSpecialIndustry:
            flexibleSpecialIndustry ?? this.flexibleSpecialIndustry,
      );

  static Future<JpOvertimeRates> load() async {
    final prefs = await SharedPreferences.getInstance();
    return JpOvertimeRates(
      weekdayUnder60h:
          prefs.getDouble(_keyWeekdayUnder60h) ?? defaultWeekdayUnder60h,
      weekdayOver60h:
          prefs.getDouble(_keyWeekdayOver60h) ?? defaultWeekdayOver60h,
      legalHoliday: prefs.getDouble(_keyLegalHoliday) ?? defaultLegalHoliday,
      lateNight: prefs.getDouble(_keyLateNight) ?? defaultLateNight,
      withinStatutoryDaily: prefs.getDouble(_keyWithinStatutoryDaily) ??
          defaultWithinStatutoryDaily,
      flexibleSpecialIndustry:
          prefs.getBool(_keyFlexibleSpecialIndustry) ?? false,
    );
  }

  static Future<void> saveWeekdayUnder60h(double v) async =>
      (await SharedPreferences.getInstance()).setDouble(_keyWeekdayUnder60h, v);

  static Future<void> saveWeekdayOver60h(double v) async =>
      (await SharedPreferences.getInstance()).setDouble(_keyWeekdayOver60h, v);

  static Future<void> saveLegalHoliday(double v) async =>
      (await SharedPreferences.getInstance()).setDouble(_keyLegalHoliday, v);

  static Future<void> saveLateNight(double v) async =>
      (await SharedPreferences.getInstance()).setDouble(_keyLateNight, v);

  static Future<void> saveWithinStatutoryDaily(double v) async =>
      (await SharedPreferences.getInstance())
          .setDouble(_keyWithinStatutoryDaily, v);

  static Future<void> saveFlexibleSpecialIndustry(bool v) async =>
      (await SharedPreferences.getInstance())
          .setBool(_keyFlexibleSpecialIndustry, v);

  /// 离开日本地区时清除 prefs 中的 JP 加班倍率配置。
  static Future<void> clearPersisted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyWeekdayUnder60h);
    await prefs.remove(_keyWeekdayOver60h);
    await prefs.remove(_keyLegalHoliday);
    await prefs.remove(_keyLateNight);
    await prefs.remove(_keyWithinStatutoryDaily);
    await prefs.remove(_keyFlexibleSpecialIndustry);
  }
}
