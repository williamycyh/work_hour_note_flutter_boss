import 'package:shared_preferences/shared_preferences.dart';

/// 台湾加班倍率（劳基法分段）。默认与历史硬编码完全一致：4/3、5/3、8/3、2。
///
/// 全局存 SharedPreferences；未写入前 [load] 会用默认值并种子化写入，保证键存在且算薪不变。
class TwOvertimeRates {
  static const String jobKey = 'overtimeRates';

  static const String _keyWeekdayOtFirst2 = 'tw_overtime_weekday_first2';
  static const String _keyWeekdayOtAfter2 = 'tw_overtime_weekday_after2';
  static const String _keyRestDayOtFirst2 = 'tw_overtime_rest_first2';
  static const String _keyRestDayOt3to8 = 'tw_overtime_rest_3to8';
  static const String _keyRestDayOtAfter8 = 'tw_overtime_rest_after8';
  static const String _keyHolidayOtFirst2 = 'tw_overtime_holiday_first2';
  static const String _keyHolidayOtAfter2 = 'tw_overtime_holiday_after2';
  static const String _keyStatutoryOtFirst2 = 'tw_overtime_statutory_first2';
  static const String _keyStatutoryOtAfter2 = 'tw_overtime_statutory_after2';
  static const String _keyHourlyStatutoryOt = 'tw_overtime_hourly_statutory';
  static const String _keyEmergencyWeekdayOt = 'tw_overtime_emergency_weekday';
  static const String _keyEmergencyHolidayOtAfter8 =
      'tw_overtime_emergency_holiday_after8';
  static const String _keyEmergencyStatutoryOtAfter8 =
      'tw_overtime_emergency_statutory_after8';

  /// 与旧代码 `_multiplyByFraction(..., 4, 3)` 相同。
  static const double defaultFourThirds = 4 / 3;

  /// 与旧代码 `_multiplyByFraction(..., 5, 3)` 相同。
  static const double defaultFiveThirds = 5 / 3;

  /// 与旧代码 `_multiplyByFraction(..., 8, 3)` 相同。
  static const double defaultEightThirds = 8 / 3;

  static const double defaultDouble = 2.0;

  // 平日加班
  final double weekdayOtFirst2;
  final double weekdayOtAfter2;

  // 休息日加班
  final double restDayOtFirst2;
  final double restDayOt3to8;
  final double restDayOtAfter8;

  // 休假日超 8h（月薪/时薪休假日）
  final double holidayOtFirst2;
  final double holidayOtAfter2;

  // 例假日超 8h（月薪分段；时薪例假另见 hourlyStatutoryOt）
  final double statutoryOtFirst2;
  final double statutoryOtAfter2;

  /// 时薪制例假日超 8h 统一倍率（历史为 2）。
  final double hourlyStatutoryOt;

  // 紧急出勤
  final double emergencyWeekdayOt;
  final double emergencyHolidayOtAfter8;
  final double emergencyStatutoryOtAfter8;

  const TwOvertimeRates({
    this.weekdayOtFirst2 = defaultFourThirds,
    this.weekdayOtAfter2 = defaultFiveThirds,
    this.restDayOtFirst2 = defaultFourThirds,
    this.restDayOt3to8 = defaultFiveThirds,
    this.restDayOtAfter8 = defaultEightThirds,
    this.holidayOtFirst2 = defaultFourThirds,
    this.holidayOtAfter2 = defaultFiveThirds,
    this.statutoryOtFirst2 = defaultFourThirds,
    this.statutoryOtAfter2 = defaultFiveThirds,
    this.hourlyStatutoryOt = defaultDouble,
    this.emergencyWeekdayOt = defaultDouble,
    this.emergencyHolidayOtAfter8 = defaultDouble,
    this.emergencyStatutoryOtAfter8 = defaultDouble,
  });

  static const TwOvertimeRates legalDefaults = TwOvertimeRates();

  static const _allKeys = [
    _keyWeekdayOtFirst2,
    _keyWeekdayOtAfter2,
    _keyRestDayOtFirst2,
    _keyRestDayOt3to8,
    _keyRestDayOtAfter8,
    _keyHolidayOtFirst2,
    _keyHolidayOtAfter2,
    _keyStatutoryOtFirst2,
    _keyStatutoryOtAfter2,
    _keyHourlyStatutoryOt,
    _keyEmergencyWeekdayOt,
    _keyEmergencyHolidayOtAfter8,
    _keyEmergencyStatutoryOtAfter8,
  ];

  /// 对时薪做倍率：默认法定值仍走整数分数路径，与旧 `_multiplyByFraction` 位级一致。
  static double apply(double base, double rate) {
    if (_near(rate, defaultFourThirds)) return (base * 4) / 3;
    if (_near(rate, defaultFiveThirds)) return (base * 5) / 3;
    if (_near(rate, defaultEightThirds)) return (base * 8) / 3;
    if (_near(rate, defaultDouble)) return base * 2.0;
    return base * rate;
  }

  /// 公式里的倍率文案：法定默认保持 `4/3` 等，自定义则打印数值。
  static String formulaToken(double rate) {
    if (_near(rate, defaultFourThirds)) return '4/3';
    if (_near(rate, defaultFiveThirds)) return '5/3';
    if (_near(rate, defaultEightThirds)) return '8/3';
    if (_near(rate, defaultDouble)) return '2';
    final s = rate.toStringAsFixed(4);
    return s
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  /// 列表/编辑框展示用。默认仍显示习惯的 1.34/1.67/2.67。
  static String displayToken(double rate) {
    if (_near(rate, defaultFourThirds)) return '1.34';
    if (_near(rate, defaultFiveThirds)) return '1.67';
    if (_near(rate, defaultEightThirds)) return '2.67';
    if (_near(rate, defaultDouble)) return '2.0';
    return rate.toStringAsFixed(2);
  }

  /// 用户输入：按小数原样解析。
  static double? parseInput(String raw) {
    final t = raw.trim();
    if (t.isEmpty) return null;
    return double.tryParse(t);
  }

  static bool _near(double a, double b) => (a - b).abs() < 1e-12;

  static bool _hasRateFields(Map<String, dynamic> map) =>
      map.containsKey('weekdayOtFirst2') ||
      map.containsKey('weekdayOtAfter2') ||
      map.containsKey('restDayOtFirst2') ||
      map.containsKey('restDayOt3to8') ||
      map.containsKey('restDayOtAfter8') ||
      map.containsKey('holidayOtFirst2') ||
      map.containsKey('holidayOtAfter2') ||
      map.containsKey('statutoryOtFirst2') ||
      map.containsKey('statutoryOtAfter2') ||
      map.containsKey('hourlyStatutoryOt') ||
      map.containsKey('emergencyWeekdayOt') ||
      map.containsKey('emergencyHolidayOtAfter8') ||
      map.containsKey('emergencyStatutoryOtAfter8');

  static TwOvertimeRates? fromMap(Map<String, dynamic>? map) {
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
    return TwOvertimeRates(
      weekdayOtFirst2: (src['weekdayOtFirst2'] as num?)?.toDouble() ??
          defaultFourThirds,
      weekdayOtAfter2: (src['weekdayOtAfter2'] as num?)?.toDouble() ??
          defaultFiveThirds,
      restDayOtFirst2: (src['restDayOtFirst2'] as num?)?.toDouble() ??
          defaultFourThirds,
      restDayOt3to8:
          (src['restDayOt3to8'] as num?)?.toDouble() ?? defaultFiveThirds,
      restDayOtAfter8: (src['restDayOtAfter8'] as num?)?.toDouble() ??
          defaultEightThirds,
      holidayOtFirst2: (src['holidayOtFirst2'] as num?)?.toDouble() ??
          defaultFourThirds,
      holidayOtAfter2: (src['holidayOtAfter2'] as num?)?.toDouble() ??
          defaultFiveThirds,
      statutoryOtFirst2: (src['statutoryOtFirst2'] as num?)?.toDouble() ??
          defaultFourThirds,
      statutoryOtAfter2: (src['statutoryOtAfter2'] as num?)?.toDouble() ??
          defaultFiveThirds,
      hourlyStatutoryOt: (src['hourlyStatutoryOt'] as num?)?.toDouble() ??
          defaultDouble,
      emergencyWeekdayOt: (src['emergencyWeekdayOt'] as num?)?.toDouble() ??
          defaultDouble,
      emergencyHolidayOtAfter8:
          (src['emergencyHolidayOtAfter8'] as num?)?.toDouble() ??
              defaultDouble,
      emergencyStatutoryOtAfter8:
          (src['emergencyStatutoryOtAfter8'] as num?)?.toDouble() ??
              defaultDouble,
    );
  }

  static TwOvertimeRates fromJobMap(
    Map<String, dynamic>? job, {
    TwOvertimeRates fallback = legalDefaults,
  }) =>
      fromMap(job) ?? fallback;

  Map<String, dynamic> toMap() => {
        'weekdayOtFirst2': weekdayOtFirst2,
        'weekdayOtAfter2': weekdayOtAfter2,
        'restDayOtFirst2': restDayOtFirst2,
        'restDayOt3to8': restDayOt3to8,
        'restDayOtAfter8': restDayOtAfter8,
        'holidayOtFirst2': holidayOtFirst2,
        'holidayOtAfter2': holidayOtAfter2,
        'statutoryOtFirst2': statutoryOtFirst2,
        'statutoryOtAfter2': statutoryOtAfter2,
        'hourlyStatutoryOt': hourlyStatutoryOt,
        'emergencyWeekdayOt': emergencyWeekdayOt,
        'emergencyHolidayOtAfter8': emergencyHolidayOtAfter8,
        'emergencyStatutoryOtAfter8': emergencyStatutoryOtAfter8,
      };

  Map<String, dynamic> toJobFields() => {jobKey: toMap()};

  TwOvertimeRates copyWith({
    double? weekdayOtFirst2,
    double? weekdayOtAfter2,
    double? restDayOtFirst2,
    double? restDayOt3to8,
    double? restDayOtAfter8,
    double? holidayOtFirst2,
    double? holidayOtAfter2,
    double? statutoryOtFirst2,
    double? statutoryOtAfter2,
    double? hourlyStatutoryOt,
    double? emergencyWeekdayOt,
    double? emergencyHolidayOtAfter8,
    double? emergencyStatutoryOtAfter8,
  }) =>
      TwOvertimeRates(
        weekdayOtFirst2: weekdayOtFirst2 ?? this.weekdayOtFirst2,
        weekdayOtAfter2: weekdayOtAfter2 ?? this.weekdayOtAfter2,
        restDayOtFirst2: restDayOtFirst2 ?? this.restDayOtFirst2,
        restDayOt3to8: restDayOt3to8 ?? this.restDayOt3to8,
        restDayOtAfter8: restDayOtAfter8 ?? this.restDayOtAfter8,
        holidayOtFirst2: holidayOtFirst2 ?? this.holidayOtFirst2,
        holidayOtAfter2: holidayOtAfter2 ?? this.holidayOtAfter2,
        statutoryOtFirst2: statutoryOtFirst2 ?? this.statutoryOtFirst2,
        statutoryOtAfter2: statutoryOtAfter2 ?? this.statutoryOtAfter2,
        hourlyStatutoryOt: hourlyStatutoryOt ?? this.hourlyStatutoryOt,
        emergencyWeekdayOt: emergencyWeekdayOt ?? this.emergencyWeekdayOt,
        emergencyHolidayOtAfter8:
            emergencyHolidayOtAfter8 ?? this.emergencyHolidayOtAfter8,
        emergencyStatutoryOtAfter8:
            emergencyStatutoryOtAfter8 ?? this.emergencyStatutoryOtAfter8,
      );

  static Future<TwOvertimeRates> load() async {
    final prefs = await SharedPreferences.getInstance();
    final missingAny = _allKeys.any((k) => !prefs.containsKey(k));
    final rates = TwOvertimeRates(
      weekdayOtFirst2:
          prefs.getDouble(_keyWeekdayOtFirst2) ?? defaultFourThirds,
      weekdayOtAfter2:
          prefs.getDouble(_keyWeekdayOtAfter2) ?? defaultFiveThirds,
      restDayOtFirst2:
          prefs.getDouble(_keyRestDayOtFirst2) ?? defaultFourThirds,
      restDayOt3to8: prefs.getDouble(_keyRestDayOt3to8) ?? defaultFiveThirds,
      restDayOtAfter8:
          prefs.getDouble(_keyRestDayOtAfter8) ?? defaultEightThirds,
      holidayOtFirst2:
          prefs.getDouble(_keyHolidayOtFirst2) ?? defaultFourThirds,
      holidayOtAfter2:
          prefs.getDouble(_keyHolidayOtAfter2) ?? defaultFiveThirds,
      statutoryOtFirst2:
          prefs.getDouble(_keyStatutoryOtFirst2) ?? defaultFourThirds,
      statutoryOtAfter2:
          prefs.getDouble(_keyStatutoryOtAfter2) ?? defaultFiveThirds,
      hourlyStatutoryOt:
          prefs.getDouble(_keyHourlyStatutoryOt) ?? defaultDouble,
      emergencyWeekdayOt:
          prefs.getDouble(_keyEmergencyWeekdayOt) ?? defaultDouble,
      emergencyHolidayOtAfter8:
          prefs.getDouble(_keyEmergencyHolidayOtAfter8) ?? defaultDouble,
      emergencyStatutoryOtAfter8:
          prefs.getDouble(_keyEmergencyStatutoryOtAfter8) ?? defaultDouble,
    );
    // 首次（或缺键）写入 SP，未改用户行为仍是法定默认。
    if (missingAny) {
      await rates.saveAll();
    }
    return rates;
  }

  Future<void> saveAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_keyWeekdayOtFirst2, weekdayOtFirst2);
    await prefs.setDouble(_keyWeekdayOtAfter2, weekdayOtAfter2);
    await prefs.setDouble(_keyRestDayOtFirst2, restDayOtFirst2);
    await prefs.setDouble(_keyRestDayOt3to8, restDayOt3to8);
    await prefs.setDouble(_keyRestDayOtAfter8, restDayOtAfter8);
    await prefs.setDouble(_keyHolidayOtFirst2, holidayOtFirst2);
    await prefs.setDouble(_keyHolidayOtAfter2, holidayOtAfter2);
    await prefs.setDouble(_keyStatutoryOtFirst2, statutoryOtFirst2);
    await prefs.setDouble(_keyStatutoryOtAfter2, statutoryOtAfter2);
    await prefs.setDouble(_keyHourlyStatutoryOt, hourlyStatutoryOt);
    await prefs.setDouble(_keyEmergencyWeekdayOt, emergencyWeekdayOt);
    await prefs.setDouble(
        _keyEmergencyHolidayOtAfter8, emergencyHolidayOtAfter8);
    await prefs.setDouble(
        _keyEmergencyStatutoryOtAfter8, emergencyStatutoryOtAfter8);
  }

  static Future<void> saveWeekdayOtFirst2(double v) async =>
      (await SharedPreferences.getInstance())
          .setDouble(_keyWeekdayOtFirst2, v);

  static Future<void> saveWeekdayOtAfter2(double v) async =>
      (await SharedPreferences.getInstance())
          .setDouble(_keyWeekdayOtAfter2, v);

  static Future<void> saveRestDayOtFirst2(double v) async =>
      (await SharedPreferences.getInstance())
          .setDouble(_keyRestDayOtFirst2, v);

  static Future<void> saveRestDayOt3to8(double v) async =>
      (await SharedPreferences.getInstance()).setDouble(_keyRestDayOt3to8, v);

  static Future<void> saveRestDayOtAfter8(double v) async =>
      (await SharedPreferences.getInstance())
          .setDouble(_keyRestDayOtAfter8, v);

  static Future<void> saveHolidayOtFirst2(double v) async =>
      (await SharedPreferences.getInstance())
          .setDouble(_keyHolidayOtFirst2, v);

  static Future<void> saveHolidayOtAfter2(double v) async =>
      (await SharedPreferences.getInstance())
          .setDouble(_keyHolidayOtAfter2, v);

  static Future<void> saveStatutoryOtFirst2(double v) async =>
      (await SharedPreferences.getInstance())
          .setDouble(_keyStatutoryOtFirst2, v);

  static Future<void> saveStatutoryOtAfter2(double v) async =>
      (await SharedPreferences.getInstance())
          .setDouble(_keyStatutoryOtAfter2, v);

  static Future<void> saveHourlyStatutoryOt(double v) async =>
      (await SharedPreferences.getInstance())
          .setDouble(_keyHourlyStatutoryOt, v);

  static Future<void> saveEmergencyWeekdayOt(double v) async =>
      (await SharedPreferences.getInstance())
          .setDouble(_keyEmergencyWeekdayOt, v);

  static Future<void> saveEmergencyHolidayOtAfter8(double v) async =>
      (await SharedPreferences.getInstance())
          .setDouble(_keyEmergencyHolidayOtAfter8, v);

  static Future<void> saveEmergencyStatutoryOtAfter8(double v) async =>
      (await SharedPreferences.getInstance())
          .setDouble(_keyEmergencyStatutoryOtAfter8, v);

  static Future<void> clearPersisted() async {
    final prefs = await SharedPreferences.getInstance();
    for (final k in _allKeys) {
      await prefs.remove(k);
    }
  }
}
