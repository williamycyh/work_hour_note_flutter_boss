import 'package:shared_preferences/shared_preferences.dart';

import '../night_premium_config.dart';

/// 印尼加班倍率（PP 35/2021 法定默认 + 可选夜班）。
///
/// - 平日：第 1 小时 [weekdayFirstHour]，之后 [weekdayAfterFirst]
/// - 休息日 / 法定假日：各自三档（默认相同 2 / 3 / 4，可分开改）
/// - N = 弹窗应工作时数
class IdOvertimeRates {
  static const String jobKey = 'overtimeRates';

  static const String _keyWeekdayFirst = 'id_overtime_weekday_first';
  static const String _keyWeekdayAfter = 'id_overtime_weekday_after';
  static const String _keyRestWithin = 'id_overtime_rest_within_n';
  static const String _keyRestNPlus1 = 'id_overtime_rest_n_plus_1';
  static const String _keyRestAfter = 'id_overtime_rest_after_n_plus_1';
  static const String _keyHolidayWithin = 'id_overtime_holiday_within_n';
  static const String _keyHolidayNPlus1 = 'id_overtime_holiday_n_plus_1';
  static const String _keyHolidayAfter = 'id_overtime_holiday_after_n_plus_1';
  static const String _keyNightRate = 'id_overtime_night';
  static const String _keyNightEnabled = 'id_overtime_night_enabled';
  static const String _keyNightStart = 'id_overtime_night_start';
  static const String _keyNightEnd = 'id_overtime_night_end';

  final double weekdayFirstHour;
  final double weekdayAfterFirst;

  final double restWithinN;
  final double restHourNPlus1;
  final double restAfterNPlus1;

  final double holidayWithinN;
  final double holidayHourNPlus1;
  final double holidayAfterNPlus1;

  final NightPremiumConfig night;

  const IdOvertimeRates({
    this.weekdayFirstHour = 1.5,
    this.weekdayAfterFirst = 2.0,
    this.restWithinN = 2.0,
    this.restHourNPlus1 = 3.0,
    this.restAfterNPlus1 = 4.0,
    this.holidayWithinN = 2.0,
    this.holidayHourNPlus1 = 3.0,
    this.holidayAfterNPlus1 = 4.0,
    this.night = NightPremiumConfig.disabled,
  });

  static const legalDefaults = IdOvertimeRates();

  static const _allKeys = [
    _keyWeekdayFirst,
    _keyWeekdayAfter,
    _keyRestWithin,
    _keyRestNPlus1,
    _keyRestAfter,
    _keyHolidayWithin,
    _keyHolidayNPlus1,
    _keyHolidayAfter,
    _keyNightRate,
    _keyNightEnabled,
    _keyNightStart,
    _keyNightEnd,
  ];

  static String formulaToken(double rate) {
    if (rate == rate.roundToDouble()) {
      return rate.toInt().toString();
    }
    final s = rate.toStringAsFixed(2);
    return s.replaceFirst(RegExp(r'\.?0+$'), '');
  }

  static String displayToken(double rate) => formulaToken(rate);

  IdOvertimeRates copyWith({
    double? weekdayFirstHour,
    double? weekdayAfterFirst,
    double? restWithinN,
    double? restHourNPlus1,
    double? restAfterNPlus1,
    double? holidayWithinN,
    double? holidayHourNPlus1,
    double? holidayAfterNPlus1,
    NightPremiumConfig? night,
  }) =>
      IdOvertimeRates(
        weekdayFirstHour: weekdayFirstHour ?? this.weekdayFirstHour,
        weekdayAfterFirst: weekdayAfterFirst ?? this.weekdayAfterFirst,
        restWithinN: restWithinN ?? this.restWithinN,
        restHourNPlus1: restHourNPlus1 ?? this.restHourNPlus1,
        restAfterNPlus1: restAfterNPlus1 ?? this.restAfterNPlus1,
        holidayWithinN: holidayWithinN ?? this.holidayWithinN,
        holidayHourNPlus1: holidayHourNPlus1 ?? this.holidayHourNPlus1,
        holidayAfterNPlus1: holidayAfterNPlus1 ?? this.holidayAfterNPlus1,
        night: night ?? this.night,
      );

  Map<String, dynamic> toMap() => {
        'weekdayFirstHour': weekdayFirstHour,
        'weekdayAfterFirst': weekdayAfterFirst,
        'restWithinN': restWithinN,
        'restHourNPlus1': restHourNPlus1,
        'restAfterNPlus1': restAfterNPlus1,
        'holidayWithinN': holidayWithinN,
        'holidayHourNPlus1': holidayHourNPlus1,
        'holidayAfterNPlus1': holidayAfterNPlus1,
        ...night.toMap(),
      };

  Map<String, dynamic> toJobFields() => {jobKey: toMap()};

  static IdOvertimeRates? fromMap(Map<String, dynamic>? src) {
    if (src == null) return null;
    final nested = src[jobKey];
    final map = nested is Map
        ? Map<String, dynamic>.from(nested)
        : Map<String, dynamic>.from(src);
    if (!map.containsKey('weekdayFirstHour') &&
        !map.containsKey('weekdayAfterFirst') &&
        !map.containsKey('restWithinN') &&
        !map.containsKey('holidayWithinN')) {
      return null;
    }
    const d = legalDefaults;
    return IdOvertimeRates(
      weekdayFirstHour:
          (map['weekdayFirstHour'] as num?)?.toDouble() ?? d.weekdayFirstHour,
      weekdayAfterFirst:
          (map['weekdayAfterFirst'] as num?)?.toDouble() ?? d.weekdayAfterFirst,
      restWithinN:
          (map['restWithinN'] as num?)?.toDouble() ?? d.restWithinN,
      restHourNPlus1:
          (map['restHourNPlus1'] as num?)?.toDouble() ?? d.restHourNPlus1,
      restAfterNPlus1:
          (map['restAfterNPlus1'] as num?)?.toDouble() ?? d.restAfterNPlus1,
      holidayWithinN:
          (map['holidayWithinN'] as num?)?.toDouble() ?? d.holidayWithinN,
      holidayHourNPlus1:
          (map['holidayHourNPlus1'] as num?)?.toDouble() ?? d.holidayHourNPlus1,
      holidayAfterNPlus1:
          (map['holidayAfterNPlus1'] as num?)?.toDouble() ??
              d.holidayAfterNPlus1,
      night: NightPremiumConfig.fromMap(map, fallback: d.night),
    );
  }

  static IdOvertimeRates fromJobMap(
    Map<String, dynamic> job, {
    IdOvertimeRates fallback = legalDefaults,
  }) =>
      fromMap(job) ?? fallback;

  static Future<IdOvertimeRates> load() async {
    final prefs = await SharedPreferences.getInstance();
    const d = legalDefaults;
    final nightRate = prefs.getDouble(_keyNightRate) ?? d.night.rate;
    final nightEnabled = prefs.containsKey(_keyNightEnabled)
        ? (prefs.getBool(_keyNightEnabled) ?? false)
        : false;

    return IdOvertimeRates(
      weekdayFirstHour:
          prefs.getDouble(_keyWeekdayFirst) ?? d.weekdayFirstHour,
      weekdayAfterFirst:
          prefs.getDouble(_keyWeekdayAfter) ?? d.weekdayAfterFirst,
      restWithinN: prefs.getDouble(_keyRestWithin) ?? d.restWithinN,
      restHourNPlus1: prefs.getDouble(_keyRestNPlus1) ?? d.restHourNPlus1,
      restAfterNPlus1: prefs.getDouble(_keyRestAfter) ?? d.restAfterNPlus1,
      holidayWithinN:
          prefs.getDouble(_keyHolidayWithin) ?? d.holidayWithinN,
      holidayHourNPlus1:
          prefs.getDouble(_keyHolidayNPlus1) ?? d.holidayHourNPlus1,
      holidayAfterNPlus1:
          prefs.getDouble(_keyHolidayAfter) ?? d.holidayAfterNPlus1,
      night: NightPremiumConfig(
        enabled: nightEnabled,
        rate: nightRate,
        startMinutes:
            prefs.getInt(_keyNightStart) ?? d.night.startMinutes,
        endMinutes: prefs.getInt(_keyNightEnd) ?? d.night.endMinutes,
      ),
    );
  }

  static Future<void> saveAll(IdOvertimeRates rates) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_keyWeekdayFirst, rates.weekdayFirstHour);
    await prefs.setDouble(_keyWeekdayAfter, rates.weekdayAfterFirst);
    await prefs.setDouble(_keyRestWithin, rates.restWithinN);
    await prefs.setDouble(_keyRestNPlus1, rates.restHourNPlus1);
    await prefs.setDouble(_keyRestAfter, rates.restAfterNPlus1);
    await prefs.setDouble(_keyHolidayWithin, rates.holidayWithinN);
    await prefs.setDouble(_keyHolidayNPlus1, rates.holidayHourNPlus1);
    await prefs.setDouble(_keyHolidayAfter, rates.holidayAfterNPlus1);
    await prefs.setBool(_keyNightEnabled, rates.night.enabled);
    await prefs.setDouble(_keyNightRate, rates.night.rate);
    await prefs.setInt(_keyNightStart, rates.night.startMinutes);
    await prefs.setInt(_keyNightEnd, rates.night.endMinutes);
  }

  static Future<void> clearPersisted() async {
    final prefs = await SharedPreferences.getInstance();
    for (final k in _allKeys) {
      await prefs.remove(k);
    }
  }
}
