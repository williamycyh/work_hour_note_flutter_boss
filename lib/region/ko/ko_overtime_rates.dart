import 'package:shared_preferences/shared_preferences.dart';

/// 韩国加班费率配置。
/// 时薪制挂在每份工作的 [jobKey]；月薪加班制仍用全局 SharedPreferences。
class KoOvertimeRates {
  /// 时薪工作 map 上的费率字段。
  static const String jobKey = 'overtimeRates';

  static const String _keyGeneralOvertime = 'ko_general_overtime';
  static const String _keyOvertimeRate = 'ko_overtime_rate';
  static const String _keyHolidayWithin8h = 'ko_holiday_within_8h';
  static const String _keyHolidayOver8h = 'ko_holiday_over_8h';
  static const String _keyNightWork = 'ko_night_work';
  static const String _keyFiveOrMoreEmployees = 'ko_five_or_more_employees';

  /// 普通加班（일반 초과근무）：超过合同工时但未超过法定日8h、周40h，默认1.0倍
  static const double defaultGeneralOvertime = 1.0;

  /// 延长劳动（연장근로）：100% + 50% = 1.5倍
  static const double defaultOvertimeRate = 1.5;

  /// 假日劳动8小时以内（공휴일근로 8시간 이내）：100% + 50% = 1.5倍
  static const double defaultHolidayWithin8h = 1.5;

  /// 假日劳动超过8小时（공휴일근로 8시간 초과）：100% + 100% = 2.0倍
  static const double defaultHolidayOver8h = 2.0;

  /// 夜间劳动加给（야간근로）：额外 +50% = 0.5
  static const double defaultNightWork = 0.5;

  /// 5人以下默认：全部 1.0，夜间加给 0
  static const double underFiveOvertimeRate = 1.0;
  static const double underFiveHolidayWithin8h = 1.0;
  static const double underFiveHolidayOver8h = 1.0;
  static const double underFiveNightWork = 0.0;

  final double generalOvertime;
  final double overtimeRate;
  final double holidayWithin8h;
  final double holidayOver8h;
  final double nightWork;

  /// 常时劳动者5人以上（제11조）：true 则适用法定割增工资
  final bool fiveOrMoreEmployees;

  const KoOvertimeRates({
    this.generalOvertime = defaultGeneralOvertime,
    this.overtimeRate = defaultOvertimeRate,
    this.holidayWithin8h = defaultHolidayWithin8h,
    this.holidayOver8h = defaultHolidayOver8h,
    this.nightWork = defaultNightWork,
    this.fiveOrMoreEmployees = true,
  });

  static const KoOvertimeRates legalDefaults = KoOvertimeRates();

  static const KoOvertimeRates underFiveDefaults = KoOvertimeRates(
    overtimeRate: underFiveOvertimeRate,
    holidayWithin8h: underFiveHolidayWithin8h,
    holidayOver8h: underFiveHolidayOver8h,
    nightWork: underFiveNightWork,
    fiveOrMoreEmployees: false,
  );

  /// 从时薪工作 map（含 [jobKey]）或费率子 map（[toMap] 输出）解析；无效时返回 null。
  /// 不含费率字段的工作 map 必须返回 null，以便迁移补全。
  static KoOvertimeRates? fromMap(Map<String, dynamic>? map) {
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
    final fiveOrMore = src['fiveOrMoreEmployees'] as bool? ?? true;
    final d = fiveOrMore ? legalDefaults : underFiveDefaults;
    return KoOvertimeRates(
      generalOvertime:
          (src['generalOvertime'] as num?)?.toDouble() ?? d.generalOvertime,
      overtimeRate:
          (src['overtimeRate'] as num?)?.toDouble() ?? d.overtimeRate,
      holidayWithin8h:
          (src['holidayWithin8h'] as num?)?.toDouble() ?? d.holidayWithin8h,
      holidayOver8h:
          (src['holidayOver8h'] as num?)?.toDouble() ?? d.holidayOver8h,
      nightWork: (src['nightWork'] as num?)?.toDouble() ?? d.nightWork,
      fiveOrMoreEmployees: fiveOrMore,
    );
  }

  static bool _hasRateFields(Map<String, dynamic> map) =>
      map.containsKey('generalOvertime') ||
      map.containsKey('overtimeRate') ||
      map.containsKey('holidayWithin8h') ||
      map.containsKey('holidayOver8h') ||
      map.containsKey('nightWork') ||
      map.containsKey('fiveOrMoreEmployees');

  /// 从时薪工作 map 解析；无配置时用 [fallback]（通常为全局或法定默认）。
  static KoOvertimeRates fromJobMap(
    Map<String, dynamic>? job, {
    KoOvertimeRates fallback = legalDefaults,
  }) =>
      fromMap(job) ?? fallback;

  Map<String, dynamic> toMap() => {
        'generalOvertime': generalOvertime,
        'overtimeRate': overtimeRate,
        'holidayWithin8h': holidayWithin8h,
        'holidayOver8h': holidayOver8h,
        'nightWork': nightWork,
        'fiveOrMoreEmployees': fiveOrMoreEmployees,
      };

  /// 写入时薪工作 map 的费率字段。
  Map<String, dynamic> toJobFields() => {jobKey: toMap()};

  KoOvertimeRates copyWith({
    double? generalOvertime,
    double? overtimeRate,
    double? holidayWithin8h,
    double? holidayOver8h,
    double? nightWork,
    bool? fiveOrMoreEmployees,
  }) =>
      KoOvertimeRates(
        generalOvertime: generalOvertime ?? this.generalOvertime,
        overtimeRate: overtimeRate ?? this.overtimeRate,
        holidayWithin8h: holidayWithin8h ?? this.holidayWithin8h,
        holidayOver8h: holidayOver8h ?? this.holidayOver8h,
        nightWork: nightWork ?? this.nightWork,
        fiveOrMoreEmployees: fiveOrMoreEmployees ?? this.fiveOrMoreEmployees,
      );

  /// 切换 5 人门槛时套用对应默认倍率（保留用户已改的 generalOvertime）。
  KoOvertimeRates applyEmployeeCountDefaults(bool fiveOrMore) {
    final d = fiveOrMore ? legalDefaults : underFiveDefaults;
    return KoOvertimeRates(
      generalOvertime: generalOvertime,
      overtimeRate: d.overtimeRate,
      holidayWithin8h: d.holidayWithin8h,
      holidayOver8h: d.holidayOver8h,
      nightWork: d.nightWork,
      fiveOrMoreEmployees: fiveOrMore,
    );
  }

  static Future<KoOvertimeRates> load() async {
    final prefs = await SharedPreferences.getInstance();
    final fiveOrMore =
        prefs.getBool(_keyFiveOrMoreEmployees) ?? true;
    final d = fiveOrMore ? _defaultsFivePlus : _defaultsUnderFive;
    return KoOvertimeRates(
      generalOvertime:
          prefs.getDouble(_keyGeneralOvertime) ?? d.generalOvertime,
      overtimeRate: prefs.getDouble(_keyOvertimeRate) ?? d.overtimeRate,
      holidayWithin8h:
          prefs.getDouble(_keyHolidayWithin8h) ?? d.holidayWithin8h,
      holidayOver8h:
          prefs.getDouble(_keyHolidayOver8h) ?? d.holidayOver8h,
      nightWork: prefs.getDouble(_keyNightWork) ?? d.nightWork,
      fiveOrMoreEmployees: fiveOrMore,
    );
  }

  static const KoOvertimeRates _defaultsFivePlus = legalDefaults;

  static const KoOvertimeRates _defaultsUnderFive = underFiveDefaults;

  /// 切换为 5人以下 时写入默认费率（仍可手动修改）
  static Future<void> applyUnderFiveDefaults() async {
    await saveGeneralOvertime(_defaultsUnderFive.generalOvertime);
    await saveOvertimeRate(_defaultsUnderFive.overtimeRate);
    await saveHolidayWithin8h(_defaultsUnderFive.holidayWithin8h);
    await saveHolidayOver8h(_defaultsUnderFive.holidayOver8h);
    await saveNightWork(_defaultsUnderFive.nightWork);
  }

  /// 切换为 5人以上 时写入法定默认费率
  static Future<void> applyFivePlusDefaults() async {
    await saveGeneralOvertime(_defaultsFivePlus.generalOvertime);
    await saveOvertimeRate(_defaultsFivePlus.overtimeRate);
    await saveHolidayWithin8h(_defaultsFivePlus.holidayWithin8h);
    await saveHolidayOver8h(_defaultsFivePlus.holidayOver8h);
    await saveNightWork(_defaultsFivePlus.nightWork);
  }

  static Future<void> saveGeneralOvertime(double v) async =>
      (await SharedPreferences.getInstance()).setDouble(_keyGeneralOvertime, v);

  static Future<void> saveOvertimeRate(double v) async =>
      (await SharedPreferences.getInstance()).setDouble(_keyOvertimeRate, v);

  static Future<void> saveHolidayWithin8h(double v) async =>
      (await SharedPreferences.getInstance()).setDouble(_keyHolidayWithin8h, v);

  static Future<void> saveHolidayOver8h(double v) async =>
      (await SharedPreferences.getInstance()).setDouble(_keyHolidayOver8h, v);

  static Future<void> saveNightWork(double v) async =>
      (await SharedPreferences.getInstance()).setDouble(_keyNightWork, v);

  static Future<void> saveFiveOrMoreEmployees(bool v) async =>
      (await SharedPreferences.getInstance())
          .setBool(_keyFiveOrMoreEmployees, v);

  static Future<void> clearPersisted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyGeneralOvertime);
    await prefs.remove(_keyOvertimeRate);
    await prefs.remove(_keyHolidayWithin8h);
    await prefs.remove(_keyHolidayOver8h);
    await prefs.remove(_keyNightWork);
    await prefs.remove(_keyFiveOrMoreEmployees);
  }
}
