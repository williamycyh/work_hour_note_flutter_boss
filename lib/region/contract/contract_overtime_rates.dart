import 'package:shared_preferences/shared_preferences.dart';

import '../../utils/work_day_type_constants.dart';
import '../night_premium_config.dart';

/// 合约制加班费率：平日 / 休息日 / 法定假日 / 深夜加给（均可为 0）。
/// 深夜时段 [nightStartMinutes, nightEndMinutes) 可跨午夜（默认 22:00–05:00）。
class ContractOvertimeRates {
  static const String jobKey = 'overtimeRates';

  static const int defaultNightStartMinutes = 22 * 60;
  static const int defaultNightEndMinutes = 5 * 60;

  final String prefsPrefix;
  final double weekdayRate;
  final double restDayRate;
  final double holidayRate;
  final double nightRate;
  /// 是否启用夜更 / 深夜津贴（关闭时不展示费率与时段设置，记工也不显示夜更字段）。
  final bool nightPremiumEnabled;
  /// 深夜开始（当天 0 点起的分钟数，0–1439）。
  final int nightStartMinutes;
  /// 深夜结束（当天 0 点起的分钟数；小于 [nightStartMinutes] 表示跨午夜）。
  final int nightEndMinutes;

  const ContractOvertimeRates({
    required this.prefsPrefix,
    this.weekdayRate = 0.0,
    this.restDayRate = 0.0,
    this.holidayRate = 0.0,
    this.nightRate = 0.0,
    this.nightPremiumEnabled = false,
    this.nightStartMinutes = defaultNightStartMinutes,
    this.nightEndMinutes = defaultNightEndMinutes,
  });

  static ContractOvertimeRates defaults(String prefsPrefix) =>
      ContractOvertimeRates(prefsPrefix: prefsPrefix);

  String get _keyWeekday => '${prefsPrefix}_overtime_weekday';
  String get _keyRestDay => '${prefsPrefix}_overtime_rest_day';
  String get _keyHoliday => '${prefsPrefix}_overtime_holiday';
  String get _keyNight => '${prefsPrefix}_overtime_night';
  String get _keyNightEnabled => '${prefsPrefix}_overtime_night_enabled';
  String get _keyNightStart => '${prefsPrefix}_overtime_night_start';
  String get _keyNightEnd => '${prefsPrefix}_overtime_night_end';

  double rateFor(int workDayType) {
    switch (workDayType) {
      case WorkDayTypeConstants.scheduledOff:
        return restDayRate;
      case WorkDayTypeConstants.publicHoliday:
        return holidayRate;
      case WorkDayTypeConstants.normalDay:
      default:
        return weekdayRate;
    }
  }

  static String formatClockMinutes(int minutes) =>
      NightPremiumConfig.formatClockMinutes(minutes);

  static ContractOvertimeRates? fromMap(
    String prefsPrefix,
    Map<String, dynamic>? map,
  ) {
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
    return ContractOvertimeRates(
      prefsPrefix: prefsPrefix,
      weekdayRate: (src['weekdayRate'] as num?)?.toDouble() ?? 0.0,
      restDayRate: (src['restDayRate'] as num?)?.toDouble() ?? 0.0,
      holidayRate: (src['holidayRate'] as num?)?.toDouble() ?? 0.0,
      nightRate: (src['nightRate'] as num?)?.toDouble() ?? 0.0,
      nightPremiumEnabled: src['nightPremiumEnabled'] as bool? ??
          ((src['nightRate'] as num?)?.toDouble() ?? 0.0) > 0,
      nightStartMinutes: (src['nightStartMinutes'] as num?)?.toInt() ??
          defaultNightStartMinutes,
      nightEndMinutes: (src['nightEndMinutes'] as num?)?.toInt() ??
          defaultNightEndMinutes,
    );
  }

  static bool _hasRateFields(Map<String, dynamic> map) =>
      map.containsKey('weekdayRate') ||
      map.containsKey('restDayRate') ||
      map.containsKey('holidayRate') ||
      map.containsKey('nightRate') ||
      map.containsKey('nightPremiumEnabled') ||
      map.containsKey('nightStartMinutes') ||
      map.containsKey('nightEndMinutes');

  static ContractOvertimeRates fromJobMap(
    String prefsPrefix,
    Map<String, dynamic>? job, {
    ContractOvertimeRates? fallback,
  }) =>
      fromMap(prefsPrefix, job) ??
      fallback ??
      ContractOvertimeRates.defaults(prefsPrefix);

  Map<String, dynamic> toMap() => {
        'weekdayRate': weekdayRate,
        'restDayRate': restDayRate,
        'holidayRate': holidayRate,
        'nightRate': nightRate,
        'nightPremiumEnabled': nightPremiumEnabled,
        'nightStartMinutes': nightStartMinutes,
        'nightEndMinutes': nightEndMinutes,
      };

  Map<String, dynamic> toJobFields() => {jobKey: toMap()};

  ContractOvertimeRates copyWith({
    double? weekdayRate,
    double? restDayRate,
    double? holidayRate,
    double? nightRate,
    bool? nightPremiumEnabled,
    int? nightStartMinutes,
    int? nightEndMinutes,
  }) =>
      ContractOvertimeRates(
        prefsPrefix: prefsPrefix,
        weekdayRate: weekdayRate ?? this.weekdayRate,
        restDayRate: restDayRate ?? this.restDayRate,
        holidayRate: holidayRate ?? this.holidayRate,
        nightRate: nightRate ?? this.nightRate,
        nightPremiumEnabled: nightPremiumEnabled ?? this.nightPremiumEnabled,
        nightStartMinutes: nightStartMinutes ?? this.nightStartMinutes,
        nightEndMinutes: nightEndMinutes ?? this.nightEndMinutes,
      );

  Future<ContractOvertimeRates> load() async {
    final prefs = await SharedPreferences.getInstance();
    final loadedNightRate = prefs.getDouble(_keyNight) ?? nightRate;
    final enabled = prefs.containsKey(_keyNightEnabled)
        ? (prefs.getBool(_keyNightEnabled) ?? false)
        : loadedNightRate > 0;
    return ContractOvertimeRates(
      prefsPrefix: prefsPrefix,
      weekdayRate: prefs.getDouble(_keyWeekday) ?? weekdayRate,
      restDayRate: prefs.getDouble(_keyRestDay) ?? restDayRate,
      holidayRate: prefs.getDouble(_keyHoliday) ?? holidayRate,
      nightRate: loadedNightRate,
      nightPremiumEnabled: enabled,
      nightStartMinutes:
          prefs.getInt(_keyNightStart) ?? nightStartMinutes,
      nightEndMinutes: prefs.getInt(_keyNightEnd) ?? nightEndMinutes,
    );
  }

  Future<void> saveWeekdayRate(double v) async =>
      (await SharedPreferences.getInstance()).setDouble(_keyWeekday, v);

  Future<void> saveRestDayRate(double v) async =>
      (await SharedPreferences.getInstance()).setDouble(_keyRestDay, v);

  Future<void> saveHolidayRate(double v) async =>
      (await SharedPreferences.getInstance()).setDouble(_keyHoliday, v);

  Future<void> saveNightRate(double v) async =>
      (await SharedPreferences.getInstance()).setDouble(_keyNight, v);

  Future<void> saveNightPremiumEnabled(bool v) async =>
      (await SharedPreferences.getInstance()).setBool(_keyNightEnabled, v);

  Future<void> saveNightStartMinutes(int v) async =>
      (await SharedPreferences.getInstance()).setInt(_keyNightStart, v);

  Future<void> saveNightEndMinutes(int v) async =>
      (await SharedPreferences.getInstance()).setInt(_keyNightEnd, v);

  static Future<void> clearPersisted(String prefsPrefix) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('${prefsPrefix}_overtime_weekday');
    await prefs.remove('${prefsPrefix}_overtime_rest_day');
    await prefs.remove('${prefsPrefix}_overtime_holiday');
    await prefs.remove('${prefsPrefix}_overtime_night');
    await prefs.remove('${prefsPrefix}_overtime_night_enabled');
    await prefs.remove('${prefsPrefix}_overtime_night_start');
    await prefs.remove('${prefsPrefix}_overtime_night_end');
  }
}
