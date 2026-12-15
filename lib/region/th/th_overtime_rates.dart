import 'package:shared_preferences/shared_preferences.dart';

import '../night_premium_config.dart';

/// 泰国加班倍率。
///
/// - 月薪制：读全局 SharedPreferences
/// - 时薪制：挂在每份工作的 [jobKey]；无配置时回退全局 / 法定默认
/// - 夜班加给 [night]：可选，默认关闭（非法定强制）
class ThOvertimeRates {
  static const String jobKey = 'overtimeRates';

  static const String _keyWeekdayOt = 'th_overtime_weekday';
  static const String _keyMonthlyRestWithin8 = 'th_overtime_monthly_rest_within8';
  static const String _keyMonthlyRestAfter8 = 'th_overtime_monthly_rest_after8';
  static const String _keyMonthlyHolidayWithin8 =
      'th_overtime_monthly_holiday_within8';
  static const String _keyMonthlyHolidayAfter8 =
      'th_overtime_monthly_holiday_after8';
  static const String _keyHourlyRestWithin8 = 'th_overtime_hourly_rest_within8';
  static const String _keyHourlyRestAfter8 = 'th_overtime_hourly_rest_after8';
  static const String _keyHourlyHolidayWithin8 =
      'th_overtime_hourly_holiday_within8';
  static const String _keyHourlyHolidayAfter8 =
      'th_overtime_hourly_holiday_after8';
  static const String _keyNightRate = 'th_overtime_night';
  static const String _keyNightEnabled = 'th_overtime_night_enabled';
  static const String _keyNightStart = 'th_overtime_night_start';
  static const String _keyNightEnd = 'th_overtime_night_end';

  final double weekdayOt;
  final double monthlyRestWithin8;
  final double monthlyRestAfter8;
  final double monthlyHolidayWithin8;
  final double monthlyHolidayAfter8;
  final double hourlyRestWithin8;
  final double hourlyRestAfter8;
  final double hourlyHolidayWithin8;
  final double hourlyHolidayAfter8;
  final NightPremiumConfig night;

  const ThOvertimeRates({
    this.weekdayOt = 1.5,
    this.monthlyRestWithin8 = 1.0,
    this.monthlyRestAfter8 = 3.0,
    this.monthlyHolidayWithin8 = 1.0,
    this.monthlyHolidayAfter8 = 3.0,
    this.hourlyRestWithin8 = 2.0,
    this.hourlyRestAfter8 = 3.0,
    this.hourlyHolidayWithin8 = 2.0,
    this.hourlyHolidayAfter8 = 3.0,
    this.night = NightPremiumConfig.disabled,
  });

  static const legalDefaults = ThOvertimeRates();

  static const _allKeys = [
    _keyWeekdayOt,
    _keyMonthlyRestWithin8,
    _keyMonthlyRestAfter8,
    _keyMonthlyHolidayWithin8,
    _keyMonthlyHolidayAfter8,
    _keyHourlyRestWithin8,
    _keyHourlyRestAfter8,
    _keyHourlyHolidayWithin8,
    _keyHourlyHolidayAfter8,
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

  ThOvertimeRates copyWith({
    double? weekdayOt,
    double? monthlyRestWithin8,
    double? monthlyRestAfter8,
    double? monthlyHolidayWithin8,
    double? monthlyHolidayAfter8,
    double? hourlyRestWithin8,
    double? hourlyRestAfter8,
    double? hourlyHolidayWithin8,
    double? hourlyHolidayAfter8,
    NightPremiumConfig? night,
  }) =>
      ThOvertimeRates(
        weekdayOt: weekdayOt ?? this.weekdayOt,
        monthlyRestWithin8: monthlyRestWithin8 ?? this.monthlyRestWithin8,
        monthlyRestAfter8: monthlyRestAfter8 ?? this.monthlyRestAfter8,
        monthlyHolidayWithin8:
            monthlyHolidayWithin8 ?? this.monthlyHolidayWithin8,
        monthlyHolidayAfter8: monthlyHolidayAfter8 ?? this.monthlyHolidayAfter8,
        hourlyRestWithin8: hourlyRestWithin8 ?? this.hourlyRestWithin8,
        hourlyRestAfter8: hourlyRestAfter8 ?? this.hourlyRestAfter8,
        hourlyHolidayWithin8: hourlyHolidayWithin8 ?? this.hourlyHolidayWithin8,
        hourlyHolidayAfter8: hourlyHolidayAfter8 ?? this.hourlyHolidayAfter8,
        night: night ?? this.night,
      );

  Map<String, dynamic> toMap() => {
        'weekdayOt': weekdayOt,
        'monthlyRestWithin8': monthlyRestWithin8,
        'monthlyRestAfter8': monthlyRestAfter8,
        'monthlyHolidayWithin8': monthlyHolidayWithin8,
        'monthlyHolidayAfter8': monthlyHolidayAfter8,
        'hourlyRestWithin8': hourlyRestWithin8,
        'hourlyRestAfter8': hourlyRestAfter8,
        'hourlyHolidayWithin8': hourlyHolidayWithin8,
        'hourlyHolidayAfter8': hourlyHolidayAfter8,
        ...night.toMap(),
      };

  Map<String, dynamic> toJobFields() => {jobKey: toMap()};

  static bool _hasRateFields(Map<String, dynamic> map) =>
      map.containsKey('weekdayOt') ||
      map.containsKey('monthlyRestWithin8') ||
      map.containsKey('monthlyRestAfter8') ||
      map.containsKey('monthlyHolidayWithin8') ||
      map.containsKey('monthlyHolidayAfter8') ||
      map.containsKey('hourlyRestWithin8') ||
      map.containsKey('hourlyRestAfter8') ||
      map.containsKey('hourlyHolidayWithin8') ||
      map.containsKey('hourlyHolidayAfter8') ||
      NightPremiumConfig.mapHasFields(map);

  static ThOvertimeRates? fromMap(Map<String, dynamic>? map) {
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
    const d = legalDefaults;
    return ThOvertimeRates(
      weekdayOt: (src['weekdayOt'] as num?)?.toDouble() ?? d.weekdayOt,
      monthlyRestWithin8:
          (src['monthlyRestWithin8'] as num?)?.toDouble() ?? d.monthlyRestWithin8,
      monthlyRestAfter8:
          (src['monthlyRestAfter8'] as num?)?.toDouble() ?? d.monthlyRestAfter8,
      monthlyHolidayWithin8: (src['monthlyHolidayWithin8'] as num?)?.toDouble() ??
          d.monthlyHolidayWithin8,
      monthlyHolidayAfter8: (src['monthlyHolidayAfter8'] as num?)?.toDouble() ??
          d.monthlyHolidayAfter8,
      hourlyRestWithin8:
          (src['hourlyRestWithin8'] as num?)?.toDouble() ?? d.hourlyRestWithin8,
      hourlyRestAfter8:
          (src['hourlyRestAfter8'] as num?)?.toDouble() ?? d.hourlyRestAfter8,
      hourlyHolidayWithin8: (src['hourlyHolidayWithin8'] as num?)?.toDouble() ??
          d.hourlyHolidayWithin8,
      hourlyHolidayAfter8: (src['hourlyHolidayAfter8'] as num?)?.toDouble() ??
          d.hourlyHolidayAfter8,
      night: NightPremiumConfig.fromMap(src, fallback: d.night),
    );
  }

  static ThOvertimeRates fromJobMap(
    Map<String, dynamic>? job, {
    ThOvertimeRates fallback = legalDefaults,
  }) =>
      fromMap(job) ?? fallback;

  static Future<ThOvertimeRates> load() async {
    final prefs = await SharedPreferences.getInstance();
    const d = legalDefaults;
    final nightRate = prefs.getDouble(_keyNightRate) ?? d.night.rate;
    final nightEnabled = prefs.containsKey(_keyNightEnabled)
        ? (prefs.getBool(_keyNightEnabled) ?? false)
        : false;
    return ThOvertimeRates(
      weekdayOt: prefs.getDouble(_keyWeekdayOt) ?? d.weekdayOt,
      monthlyRestWithin8:
          prefs.getDouble(_keyMonthlyRestWithin8) ?? d.monthlyRestWithin8,
      monthlyRestAfter8:
          prefs.getDouble(_keyMonthlyRestAfter8) ?? d.monthlyRestAfter8,
      monthlyHolidayWithin8:
          prefs.getDouble(_keyMonthlyHolidayWithin8) ?? d.monthlyHolidayWithin8,
      monthlyHolidayAfter8:
          prefs.getDouble(_keyMonthlyHolidayAfter8) ?? d.monthlyHolidayAfter8,
      hourlyRestWithin8:
          prefs.getDouble(_keyHourlyRestWithin8) ?? d.hourlyRestWithin8,
      hourlyRestAfter8:
          prefs.getDouble(_keyHourlyRestAfter8) ?? d.hourlyRestAfter8,
      hourlyHolidayWithin8:
          prefs.getDouble(_keyHourlyHolidayWithin8) ?? d.hourlyHolidayWithin8,
      hourlyHolidayAfter8:
          prefs.getDouble(_keyHourlyHolidayAfter8) ?? d.hourlyHolidayAfter8,
      night: NightPremiumConfig(
        enabled: nightEnabled,
        rate: nightRate,
        startMinutes:
            prefs.getInt(_keyNightStart) ?? d.night.startMinutes,
        endMinutes: prefs.getInt(_keyNightEnd) ?? d.night.endMinutes,
      ),
    );
  }

  static Future<void> saveAll(ThOvertimeRates rates) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_keyWeekdayOt, rates.weekdayOt);
    await prefs.setDouble(_keyMonthlyRestWithin8, rates.monthlyRestWithin8);
    await prefs.setDouble(_keyMonthlyRestAfter8, rates.monthlyRestAfter8);
    await prefs.setDouble(
        _keyMonthlyHolidayWithin8, rates.monthlyHolidayWithin8);
    await prefs.setDouble(_keyMonthlyHolidayAfter8, rates.monthlyHolidayAfter8);
    await prefs.setDouble(_keyHourlyRestWithin8, rates.hourlyRestWithin8);
    await prefs.setDouble(_keyHourlyRestAfter8, rates.hourlyRestAfter8);
    await prefs.setDouble(
        _keyHourlyHolidayWithin8, rates.hourlyHolidayWithin8);
    await prefs.setDouble(_keyHourlyHolidayAfter8, rates.hourlyHolidayAfter8);
    await prefs.setDouble(_keyNightRate, rates.night.rate);
    await prefs.setBool(_keyNightEnabled, rates.night.enabled);
    await prefs.setInt(_keyNightStart, rates.night.startMinutes);
    await prefs.setInt(_keyNightEnd, rates.night.endMinutes);
  }

  static Future<void> clearPersisted() async {
    final prefs = await SharedPreferences.getInstance();
    for (final key in _allKeys) {
      await prefs.remove(key);
    }
  }
}
