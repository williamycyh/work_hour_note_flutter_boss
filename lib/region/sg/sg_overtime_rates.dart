import 'package:shared_preferences/shared_preferences.dart';

/// 新加坡加班规则（MOM Part 4 默认，可改）。
///
/// - Working：超出 N → [weekdayOtRate]× 时薪
/// - Rest day：日薪倍数台阶 + 超出 OT
/// - Off day：全部工时 × [offDayOtRate] 时薪（默认 1.5，非日薪台阶）
/// - Public holiday：额外日薪 + 超出 OT；时薪另计工时工资
class SgOvertimeRates {
  static const String jobKey = 'overtimeRates';

  static const String _keyWeekdayOt = 'sg_overtime_weekday';
  static const String _keyRestHalf = 'sg_overtime_rest_up_to_half_days';
  static const String _keyRestMore = 'sg_overtime_rest_more_than_half_days';
  static const String _keyRestBeyond = 'sg_overtime_rest_beyond_ot';
  static const String _keyOffDayOt = 'sg_overtime_off_day';
  static const String _keyHolidayExtra = 'sg_overtime_holiday_extra_days';
  static const String _keyHolidayBeyond = 'sg_overtime_holiday_beyond_ot';

  final double weekdayOtRate;
  final double restUpToHalfDays;
  final double restMoreThanHalfDays;
  final double restBeyondOtRate;

  /// Off day / non-working day：工时 × 倍率 × 时薪（默认 1.5）。
  final double offDayOtRate;

  final double holidayExtraDays;
  final double holidayBeyondOtRate;

  const SgOvertimeRates({
    this.weekdayOtRate = 1.5,
    this.restUpToHalfDays = 1.0,
    this.restMoreThanHalfDays = 2.0,
    this.restBeyondOtRate = 1.5,
    this.offDayOtRate = 1.5,
    this.holidayExtraDays = 1.0,
    this.holidayBeyondOtRate = 1.5,
  });

  static const legalDefaults = SgOvertimeRates();

  static const _allKeys = [
    _keyWeekdayOt,
    _keyRestHalf,
    _keyRestMore,
    _keyRestBeyond,
    _keyOffDayOt,
    _keyHolidayExtra,
    _keyHolidayBeyond,
  ];

  static String formulaToken(double rate) {
    if (rate == rate.roundToDouble()) {
      return rate.toInt().toString();
    }
    final s = rate.toStringAsFixed(2);
    return s.replaceFirst(RegExp(r'\.?0+$'), '');
  }

  static String displayToken(double rate) => formulaToken(rate);

  SgOvertimeRates copyWith({
    double? weekdayOtRate,
    double? restUpToHalfDays,
    double? restMoreThanHalfDays,
    double? restBeyondOtRate,
    double? offDayOtRate,
    double? holidayExtraDays,
    double? holidayBeyondOtRate,
  }) =>
      SgOvertimeRates(
        weekdayOtRate: weekdayOtRate ?? this.weekdayOtRate,
        restUpToHalfDays: restUpToHalfDays ?? this.restUpToHalfDays,
        restMoreThanHalfDays:
            restMoreThanHalfDays ?? this.restMoreThanHalfDays,
        restBeyondOtRate: restBeyondOtRate ?? this.restBeyondOtRate,
        offDayOtRate: offDayOtRate ?? this.offDayOtRate,
        holidayExtraDays: holidayExtraDays ?? this.holidayExtraDays,
        holidayBeyondOtRate:
            holidayBeyondOtRate ?? this.holidayBeyondOtRate,
      );

  Map<String, dynamic> toMap() => {
        'weekdayOtRate': weekdayOtRate,
        'restUpToHalfDays': restUpToHalfDays,
        'restMoreThanHalfDays': restMoreThanHalfDays,
        'restBeyondOtRate': restBeyondOtRate,
        'offDayOtRate': offDayOtRate,
        'holidayExtraDays': holidayExtraDays,
        'holidayBeyondOtRate': holidayBeyondOtRate,
      };

  Map<String, dynamic> toJobFields() => {jobKey: toMap()};

  static SgOvertimeRates? fromMap(Map<String, dynamic>? src) {
    if (src == null) return null;
    final nested = src[jobKey];
    final map = nested is Map
        ? Map<String, dynamic>.from(nested)
        : Map<String, dynamic>.from(src);
    if (!map.containsKey('weekdayOtRate') &&
        !map.containsKey('restUpToHalfDays') &&
        !map.containsKey('restMoreThanHalfDays') &&
        !map.containsKey('offDayOtRate')) {
      return null;
    }
    const d = legalDefaults;
    return SgOvertimeRates(
      weekdayOtRate:
          (map['weekdayOtRate'] as num?)?.toDouble() ?? d.weekdayOtRate,
      restUpToHalfDays: (map['restUpToHalfDays'] as num?)?.toDouble() ??
          d.restUpToHalfDays,
      restMoreThanHalfDays:
          (map['restMoreThanHalfDays'] as num?)?.toDouble() ??
              d.restMoreThanHalfDays,
      restBeyondOtRate: (map['restBeyondOtRate'] as num?)?.toDouble() ??
          d.restBeyondOtRate,
      offDayOtRate:
          (map['offDayOtRate'] as num?)?.toDouble() ?? d.offDayOtRate,
      holidayExtraDays: (map['holidayExtraDays'] as num?)?.toDouble() ??
          d.holidayExtraDays,
      holidayBeyondOtRate:
          (map['holidayBeyondOtRate'] as num?)?.toDouble() ??
              d.holidayBeyondOtRate,
    );
  }

  static SgOvertimeRates fromJobMap(
    Map<String, dynamic> job, {
    SgOvertimeRates fallback = legalDefaults,
  }) =>
      fromMap(job) ?? fallback;

  static Future<SgOvertimeRates> load() async {
    final prefs = await SharedPreferences.getInstance();
    const d = legalDefaults;
    return SgOvertimeRates(
      weekdayOtRate: prefs.getDouble(_keyWeekdayOt) ?? d.weekdayOtRate,
      restUpToHalfDays:
          prefs.getDouble(_keyRestHalf) ?? d.restUpToHalfDays,
      restMoreThanHalfDays:
          prefs.getDouble(_keyRestMore) ?? d.restMoreThanHalfDays,
      restBeyondOtRate:
          prefs.getDouble(_keyRestBeyond) ?? d.restBeyondOtRate,
      offDayOtRate: prefs.getDouble(_keyOffDayOt) ?? d.offDayOtRate,
      holidayExtraDays:
          prefs.getDouble(_keyHolidayExtra) ?? d.holidayExtraDays,
      holidayBeyondOtRate:
          prefs.getDouble(_keyHolidayBeyond) ?? d.holidayBeyondOtRate,
    );
  }

  static Future<void> saveAll(SgOvertimeRates rates) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_keyWeekdayOt, rates.weekdayOtRate);
    await prefs.setDouble(_keyRestHalf, rates.restUpToHalfDays);
    await prefs.setDouble(_keyRestMore, rates.restMoreThanHalfDays);
    await prefs.setDouble(_keyRestBeyond, rates.restBeyondOtRate);
    await prefs.setDouble(_keyOffDayOt, rates.offDayOtRate);
    await prefs.setDouble(_keyHolidayExtra, rates.holidayExtraDays);
    await prefs.setDouble(_keyHolidayBeyond, rates.holidayBeyondOtRate);
  }

  static Future<void> clearPersisted() async {
    final prefs = await SharedPreferences.getInstance();
    for (final k in _allKeys) {
      await prefs.remove(k);
    }
  }
}
