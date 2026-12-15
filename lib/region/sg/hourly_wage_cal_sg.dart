import '../../utils/work_day_type_constants.dart';
import '../region_factory.dart';
import 'sg_labels.dart';
import 'sg_overtime_rates.dart';

/// 新加坡时薪/日薪算薪（MOM Part 4）。
///
/// 日薪必须用 [dailyRate]（法定 daily basic），**不要**用 hourly×N。
/// Off day = [WorkDayTypeConstants.mandatoryOff]。
class HourlyWageCalSG {
  static const defaultTierHours = 8.0;

  static String _formatMoney(double amount) =>
      RegionFactory.current.formatMoney(amount);

  static String _formatHours(double hours) {
    final totalMinutes = (hours * 60).round();
    final h = totalMinutes ~/ 60;
    final m = totalMinutes % 60;
    if (m == 0) return '$h';
    if (m == 30) return '$h.5';
    return '$totalMinutes/60';
  }

  static String _tok(double rate) => SgOvertimeRates.formulaToken(rate);

  static double tierHours(double requiredHours) =>
      requiredHours > 0 ? requiredHours : defaultTierHours;

  /// 有效日薪：优先调用方传入；否则回退 hourly×8（仅无设置时的兜底）。
  static double resolveDailyRate({
    required double dailyRate,
    required double hourlyWage,
  }) {
    if (dailyRate > 0) return dailyRate;
    if (hourlyWage > 0) return hourlyWage * defaultTierHours;
    return 0.0;
  }

  static Map<String, dynamic> calculateHourlyWageAndOvertime({
    required int workDayType,
    required double totalHours,
    required double agreedHourlyWage,
    double? overtimeBaseHourlyWage,
    double normalHours = 8.0,
    double dailyRate = 0.0,
    SgOvertimeRates rates = SgOvertimeRates.legalDefaults,
  }) {
    workDayType = SgLabels.normalizeWorkDayType(workDayType);
    final baseWage = overtimeBaseHourlyWage ?? agreedHourlyWage;
    final daily = resolveDailyRate(
      dailyRate: dailyRate,
      hourlyWage: baseWage,
    );
    double normalWage = 0.0;
    double overtimeWage = 0.0;
    String normalWageFormula = '';
    String overtimeWageFormula = '';

    switch (workDayType) {
      case WorkDayTypeConstants.normalDay:
        final required = tierHours(normalHours);
        final normalWorkHours =
            totalHours > required ? required : totalHours;
        normalWage = agreedHourlyWage * normalWorkHours;
        normalWageFormula =
            '${_formatMoney(agreedHourlyWage)} × ${_formatHours(normalWorkHours)}';

        final overtimeHours =
            totalHours > required ? totalHours - required : 0.0;
        if (overtimeHours > 0) {
          overtimeWageFormula = payWeekdayOtHours(
            overtimeHours: overtimeHours,
            baseWage: baseWage,
            rates: rates,
            outWage: (w) => overtimeWage = w,
          );
        }
        break;

      case WorkDayTypeConstants.scheduledOff:
        overtimeWageFormula = payRestDay(
          totalHours: totalHours,
          hourlyWage: baseWage,
          dailyRate: daily,
          requiredHours: normalHours,
          rates: rates,
          outWage: (w) => overtimeWage = w,
        );
        break;

      case WorkDayTypeConstants.mandatoryOff:
        overtimeWageFormula = payOffDay(
          totalHours: totalHours,
          hourlyWage: baseWage,
          rates: rates,
          outWage: (w) => overtimeWage = w,
        );
        break;

      case WorkDayTypeConstants.publicHoliday:
        // 时薪制公假（MOM）：工时×时薪 + 额外 1×日薪 + 超出 N 的 OT。
        final required = tierHours(normalHours);
        final normalWorkHours =
            totalHours > required ? required : totalHours;
        if (normalWorkHours > 0) {
          normalWage = agreedHourlyWage * normalWorkHours;
          normalWageFormula =
              '${_formatMoney(agreedHourlyWage)} × ${_formatHours(normalWorkHours)}';
        }
        final otParts = <String>[];
        var otWage = 0.0;
        if (totalHours > 0 && rates.holidayExtraDays > 0 && daily > 0) {
          otWage += daily * rates.holidayExtraDays;
          otParts.add(
            '${_tok(rates.holidayExtraDays)} × day (${_formatMoney(daily)})',
          );
        }
        final beyond =
            totalHours > required ? totalHours - required : 0.0;
        if (beyond > 0) {
          otWage += baseWage * rates.holidayBeyondOtRate * beyond;
          otParts.add(
            '${_formatMoney(baseWage)} × ${_tok(rates.holidayBeyondOtRate)} × ${_formatHours(beyond)}',
          );
        }
        overtimeWage = otWage;
        overtimeWageFormula = otParts.join(' + ');
        break;
    }

    final digits =
        RegionFactory.current.moneyFormatPolicy.valueFractionDigits;
    final roundedNormal =
        double.parse(normalWage.toStringAsFixed(digits));
    final roundedOvertime =
        double.parse(overtimeWage.toStringAsFixed(digits));
    return {
      'normalWage': roundedNormal,
      'overtimeWage': roundedOvertime,
      'totalWage': double.parse(
          (roundedNormal + roundedOvertime).toStringAsFixed(digits)),
      'normalWageFormula': normalWageFormula,
      'overtimeWageFormula': overtimeWageFormula,
      'lateNightWage': 0.0,
    };
  }

  static String payWeekdayOtHours({
    required double overtimeHours,
    required double baseWage,
    required SgOvertimeRates rates,
    required void Function(double wage) outWage,
  }) {
    if (overtimeHours <= 0) {
      outWage(0);
      return '';
    }
    final wage = baseWage * rates.weekdayOtRate * overtimeHours;
    outWage(wage);
    return '${_formatMoney(baseWage)} × ${_tok(rates.weekdayOtRate)} × ${_formatHours(overtimeHours)}';
  }

  static String payOffDay({
    required double totalHours,
    required double hourlyWage,
    required SgOvertimeRates rates,
    required void Function(double wage) outWage,
  }) {
    if (totalHours <= 0) {
      outWage(0);
      return '';
    }
    final wage = hourlyWage * rates.offDayOtRate * totalHours;
    outWage(wage);
    return '${_formatMoney(hourlyWage)} × ${_tok(rates.offDayOtRate)} × ${_formatHours(totalHours)}';
  }

  static String payRestDay({
    required double totalHours,
    required double hourlyWage,
    required double dailyRate,
    required double requiredHours,
    required SgOvertimeRates rates,
    required void Function(double wage) outWage,
  }) {
    if (totalHours <= 0) {
      outWage(0);
      return '';
    }
    final n = tierHours(requiredHours);
    final half = n / 2.0;
    final parts = <String>[];
    var wage = 0.0;

    final dayMult = totalHours <= half
        ? rates.restUpToHalfDays
        : rates.restMoreThanHalfDays;
    wage += dailyRate * dayMult;
    parts.add(
      '${_tok(dayMult)} × day (${_formatMoney(dailyRate)})',
    );

    final beyond = totalHours > n ? totalHours - n : 0.0;
    if (beyond > 0) {
      wage += hourlyWage * rates.restBeyondOtRate * beyond;
      parts.add(
        '${_formatMoney(hourlyWage)} × ${_tok(rates.restBeyondOtRate)} × ${_formatHours(beyond)}',
      );
    }
    outWage(wage);
    return parts.join(' + ');
  }

  /// 月薪路径：额外日薪 + 超出 OT（不含当天工时底薪）。
  static String payPublicHolidayExtra({
    required double totalHours,
    required double hourlyWage,
    required double dailyRate,
    required double requiredHours,
    required SgOvertimeRates rates,
    required void Function(double wage) outWage,
  }) {
    if (totalHours <= 0) {
      outWage(0);
      return '';
    }
    final n = tierHours(requiredHours);
    final parts = <String>[];
    var wage = 0.0;

    wage += dailyRate * rates.holidayExtraDays;
    parts.add(
      '${_tok(rates.holidayExtraDays)} × day (${_formatMoney(dailyRate)})',
    );

    final beyond = totalHours > n ? totalHours - n : 0.0;
    if (beyond > 0) {
      wage += hourlyWage * rates.holidayBeyondOtRate * beyond;
      parts.add(
        '${_formatMoney(hourlyWage)} × ${_tok(rates.holidayBeyondOtRate)} × ${_formatHours(beyond)}',
      );
    }

    outWage(wage);
    return parts.join(' + ');
  }
}
