import '../region_factory.dart';
import 'us_overtime_rates.dart';

/// 工作周内某一天的工时（用于周池推算）。
class UsWeekDayHours {
  const UsWeekDayHours({required this.date, required this.hours});

  final DateTime date;
  final double hours;
}

/// 美国加班计算（独立于其他国家）。
///
/// - Federal：仅周 > [UsOvertimeRates.weeklyThresholdHours] × weeklyOt
/// - California：日档 + 第 7 连续工作日 + 周档；同一小时不叠倍率
class UsWageCal {
  UsWageCal._();

  static String _money(double amount) {
    // 单测 / 无 Region 绑定时用简单 USD 展示，避免依赖 CountryProvider。
    try {
      return RegionFactory.current.formatMoney(amount);
    } catch (_) {
      return '\$${amount.toStringAsFixed(2)}';
    }
  }

  static String _hours(double hours) {
    final totalMinutes = (hours * 60).round();
    final h = totalMinutes ~/ 60;
    final m = totalMinutes % 60;
    if (m == 0) return '$h';
    if (m == 30) return '$h.5';
    return (totalMinutes / 60.0).toStringAsFixed(2);
  }

  static String _tok(double rate) => UsOvertimeRates.formulaToken(rate);

  /// 含 [date] 的工作周 [start, end]（按日、含首尾）。
  static ({DateTime start, DateTime end}) workweekBounds(
    DateTime date, {
    required int workweekStartWeekday,
  }) {
    final d = DateTime(date.year, date.month, date.day);
    final startWd = workweekStartWeekday;
    var diff = (d.weekday - startWd) % 7;
    if (diff < 0) diff += 7;
    final start = d.subtract(Duration(days: diff));
    final end = start.add(const Duration(days: 6));
    return (start: start, end: end);
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// 计算单日工资。
  ///
  /// [otherDaysInWeek]：同一工作周内、**不含本日**、已落库的其他天工时。
  /// [sameDayOtherHours]：本日其他记录已落库工时（不含正在算的这条）。
  /// [overtimeOnly]：月薪「只记加班」时底薪段 normalWage=0，只付加班溢价。
  static Map<String, dynamic> calculateDay({
    required DateTime date,
    required double totalHours,
    required double hourlyRate,
    required List<UsWeekDayHours> otherDaysInWeek,
    double sameDayOtherHours = 0.0,
    UsOvertimeRates rates = UsOvertimeRates.legalDefaults,
    bool overtimeOnly = false,
  }) {
    if (hourlyRate <= 0 || totalHours <= 0) {
      return {
        'normalWage': 0.0,
        'overtimeWage': 0.0,
        'overtimeHours': 0.0,
        'normalWageFormula': '',
        'overtimeWageFormula': '',
        'otHours15': 0.0,
        'otHours2': 0.0,
        'otHoursWeekly': 0.0,
        'otIncome15': 0.0,
        'otIncome2': 0.0,
        'otIncomeWeekly': 0.0,
        'otRate15': rates.weeklyOtRate,
        'otRate2': rates.dailyDoubleRate,
        'otRateWeekly': rates.weeklyOtRate,
      };
    }

    final day = DateTime(date.year, date.month, date.day);
    final classified = rates.rule == UsOtRule.california
        ? _classifyCaliforniaDayMarginal(
            day: day,
            todayHours: totalHours,
            sameDayOtherHours: sameDayOtherHours,
            otherDays: otherDaysInWeek,
            rates: rates,
          )
        : _classifyFederalDay(
            todayHours: totalHours,
            sameDayOtherHours: sameDayOtherHours,
            otherDays: otherDaysInWeek,
            rates: rates,
          );

    final r1 = classified.hoursAt1;
    final r15 = classified.hoursAt15;
    final r2 = classified.hoursAt2;
    final rWeekly = classified.weeklyUpgradeHours;

    final normalWage = overtimeOnly ? 0.0 : hourlyRate * r1;
    final normalWageFormula = (!overtimeOnly && r1 > 0)
        ? '${_money(hourlyRate)} × ${_hours(r1)}h'
        : '';
    final overtimeWage = classified.grossAtOtRates(hourlyRate);
    final overtimeWageFormula = classified.formulaOtFull(hourlyRate);
    final overtimeHours = r15 + r2 + rWeekly;
    final income15 = hourlyRate * classified.rate15 * r15;
    final income2 = hourlyRate * classified.rate2 * r2;
    final incomeWeekly =
        hourlyRate * classified.weeklyUpgradeRate * rWeekly;

    return {
      'normalWage': normalWage,
      'overtimeWage': overtimeWage,
      'overtimeHours': overtimeHours,
      'normalWageFormula': normalWageFormula,
      'overtimeWageFormula': overtimeWageFormula,
      'otHours15': r15,
      'otHours2': r2,
      'otHoursWeekly': rWeekly,
      'otIncome15': income15,
      'otIncome2': income2,
      'otIncomeWeekly': incomeWeekly,
      'otRate15': classified.rate15,
      'otRate2': classified.rate2,
      'otRateWeekly': classified.weeklyUpgradeRate,
    };
  }

  static _DayBuckets _classifyFederalDay({
    required double todayHours,
    required double sameDayOtherHours,
    required List<UsWeekDayHours> otherDays,
    required UsOvertimeRates rates,
  }) {
    final prior = otherDays.fold<double>(0.0, (s, e) => s + e.hours) +
        sameDayOtherHours;
    final remain =
        (rates.weeklyThresholdHours - prior).clamp(0.0, double.infinity);
    final at1 = todayHours < remain ? todayHours : remain;
    final at15 = todayHours - at1;
    return _DayBuckets(
      hoursAt1: at1,
      hoursAt15: at15,
      hoursAt2: 0,
      rate15: rates.weeklyOtRate,
      rate2: rates.dailyDoubleRate,
    );
  }

  /// 本日可能已有其他记录：先按「已有」再按「已有+本条」分类，差额归本条。
  static _DayBuckets _classifyCaliforniaDayMarginal({
    required DateTime day,
    required double todayHours,
    required double sameDayOtherHours,
    required List<UsWeekDayHours> otherDays,
    required UsOvertimeRates rates,
  }) {
    final full = _classifyCaliforniaDay(
      day: day,
      todayHours: sameDayOtherHours + todayHours,
      otherDays: otherDays,
      rates: rates,
    );
    if (sameDayOtherHours <= 0) return full;

    final already = _classifyCaliforniaDay(
      day: day,
      todayHours: sameDayOtherHours,
      otherDays: otherDays,
      rates: rates,
    );
    return _DayBuckets(
      hoursAt1: (full.hoursAt1 - already.hoursAt1).clamp(0.0, todayHours),
      hoursAt15: (full.hoursAt15 - already.hoursAt15).clamp(0.0, todayHours),
      hoursAt2: (full.hoursAt2 - already.hoursAt2).clamp(0.0, todayHours),
      rate15: full.rate15,
      rate2: full.rate2,
      weeklyUpgradeHours: (full.weeklyUpgradeHours - already.weeklyUpgradeHours)
          .clamp(0.0, todayHours),
      weeklyUpgradeRate: full.weeklyUpgradeRate,
    );
  }

  static _DayBuckets _classifyCaliforniaDay({
    required DateTime day,
    required double todayHours,
    required List<UsWeekDayHours> otherDays,
    required UsOvertimeRates rates,
  }) {
    if (todayHours <= 0) {
      return const _DayBuckets(
        hoursAt1: 0,
        hoursAt15: 0,
        hoursAt2: 0,
        rate15: 1.5,
        rate2: 2.0,
      );
    }

    final days = <UsWeekDayHours>[
      ...otherDays,
      UsWeekDayHours(date: day, hours: todayHours),
    ]..sort((a, b) => a.date.compareTo(b.date));

    var consecutive = 0;
    DateTime? prevWorkDay;
    var weeklyStraight = 0.0;
    _DayBuckets? todayBuckets;

    for (final d in days) {
      final h = d.hours;
      if (h <= 0) continue;

      final dDay = DateTime(d.date.year, d.date.month, d.date.day);
      // 日历上非连续（中间有休息日）则重新起算。
      if (prevWorkDay != null && dDay.difference(prevWorkDay).inDays > 1) {
        consecutive = 0;
      }
      consecutive += 1;
      prevWorkDay = dDay;

      final isSeventh = consecutive >= 7;
      final buckets = _classifyCaliforniaOneDay(
        hours: h,
        isSeventh: isSeventh,
        weeklyStraightSoFar: weeklyStraight,
        rates: rates,
      );
      weeklyStraight += buckets.hoursAt1;
      if (_sameDay(d.date, day)) {
        todayBuckets = buckets;
      }
    }

    return todayBuckets ??
        const _DayBuckets(
          hoursAt1: 0,
          hoursAt15: 0,
          hoursAt2: 0,
          rate15: 1.5,
          rate2: 2.0,
        );
  }

  static _DayBuckets _classifyCaliforniaOneDay({
    required double hours,
    required bool isSeventh,
    required double weeklyStraightSoFar,
    required UsOvertimeRates rates,
  }) {
    final otAfter = rates.dailyOtAfterHours;
    final doubleAfter = rates.dailyDoubleAfterHours;
    final weeklyCap = rates.weeklyThresholdHours;

    if (isSeventh) {
      final at15 = hours < otAfter ? hours : otAfter;
      final at2 = hours > otAfter ? hours - otAfter : 0.0;
      return _DayBuckets(
        hoursAt1: 0,
        hoursAt15: at15,
        hoursAt2: at2,
        rate15: rates.seventhDayOtRate,
        rate2: rates.seventhDayDoubleRate,
      );
    }

    final rawStraight = hours < otAfter ? hours : otAfter;
    final raw15 = () {
      if (hours <= otAfter) return 0.0;
      final end = hours < doubleAfter ? hours : doubleAfter;
      return end - otAfter;
    }();
    final raw2 = hours > doubleAfter ? hours - doubleAfter : 0.0;

    final remain =
        (weeklyCap - weeklyStraightSoFar).clamp(0.0, double.infinity);
    final at1 = rawStraight < remain ? rawStraight : remain;
    final weeklyUpgrade = rawStraight - at1;

    return _DayBuckets(
      hoursAt1: at1,
      hoursAt15: raw15,
      hoursAt2: raw2,
      rate15: rates.dailyOtRate,
      rate2: rates.dailyDoubleRate,
      weeklyUpgradeHours: weeklyUpgrade,
      weeklyUpgradeRate: rates.weeklyOtRate,
    );
  }
}

class _DayBuckets {
  const _DayBuckets({
    required this.hoursAt1,
    required this.hoursAt15,
    required this.hoursAt2,
    required this.rate15,
    required this.rate2,
    this.weeklyUpgradeHours = 0,
    this.weeklyUpgradeRate = 1.5,
  });

  final double hoursAt1;
  final double hoursAt15;
  final double hoursAt2;
  final double rate15;
  final double rate2;
  /// 因周 40h 从 1.0 升上来的小时（加州）；倍率用 [weeklyUpgradeRate]。
  final double weeklyUpgradeHours;
  final double weeklyUpgradeRate;

  double grossAtOtRates(double hourly) =>
      hourly * rate15 * hoursAt15 +
      hourly * rate2 * hoursAt2 +
      hourly * weeklyUpgradeRate * weeklyUpgradeHours;

  String formulaOtFull(double hourly) {
    final parts = <String>[];
    if (hoursAt15 > 0) {
      parts.add(
        '${UsWageCal._money(hourly)} × ${UsWageCal._tok(rate15)} × ${UsWageCal._hours(hoursAt15)}h',
      );
    }
    if (weeklyUpgradeHours > 0) {
      parts.add(
        '${UsWageCal._money(hourly)} × ${UsWageCal._tok(weeklyUpgradeRate)} × ${UsWageCal._hours(weeklyUpgradeHours)}h',
      );
    }
    if (hoursAt2 > 0) {
      parts.add(
        '${UsWageCal._money(hourly)} × ${UsWageCal._tok(rate2)} × ${UsWageCal._hours(hoursAt2)}h',
      );
    }
    return parts.join(' + ');
  }
}
