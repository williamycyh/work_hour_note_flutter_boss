import '../../utils/work_day_type_constants.dart';
import '../night_premium_config.dart';
import '../region_factory.dart';
import 'id_labels.dart';
import 'id_overtime_rates.dart';

/// 印尼时薪制（PP 35/2021）。
///
/// - 平日：加班 = max(0, 总工时 − 应上班)；第 1 小时 1.5×，之后 2.0×
/// - 休息日 / 法定假日：整天按应上班 N 分阶梯：1…N / N+1 / 之后（档位可分别配置）
///
/// N 取弹窗「应工作时数」；≤0 时回退标准日工时 8。
class HourlyWageCalID {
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

  static String _tok(double rate) => IdOvertimeRates.formulaToken(rate);

  /// 休息日/假日阶梯边界：有效应上班；≤0 时回退标准日工时。
  static double tierHours(double requiredHours) =>
      requiredHours > 0 ? requiredHours : defaultTierHours;

  static Map<String, dynamic> calculateHourlyWageAndOvertime({
    required int workDayType,
    required double totalHours,
    required double agreedHourlyWage,
    double? overtimeBaseHourlyWage,
    double normalHours = 8.0,
    double lateNightHours = 0.0,
    IdOvertimeRates rates = IdOvertimeRates.legalDefaults,
  }) {
    workDayType = IdLabels.normalizeWorkDayType(workDayType);
    final baseWage = overtimeBaseHourlyWage ?? agreedHourlyWage;
    double normalWage = 0.0;
    double overtimeWage = 0.0;
    String normalWageFormula = '';
    String overtimeWageFormula = '';

    switch (workDayType) {
      case WorkDayTypeConstants.normalDay:
        final required = normalHours > 0 ? normalHours : defaultTierHours;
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
        overtimeWageFormula = payTieredHours(
          totalHours: totalHours,
          baseWage: baseWage,
          requiredHours: normalHours,
          withinRate: rates.restWithinN,
          nPlus1Rate: rates.restHourNPlus1,
          afterRate: rates.restAfterNPlus1,
          outWage: (w) => overtimeWage = w,
        );
        break;

      case WorkDayTypeConstants.publicHoliday:
        overtimeWageFormula = payTieredHours(
          totalHours: totalHours,
          baseWage: baseWage,
          requiredHours: normalHours,
          withinRate: rates.holidayWithinN,
          nPlus1Rate: rates.holidayHourNPlus1,
          afterRate: rates.holidayAfterNPlus1,
          outWage: (w) => overtimeWage = w,
        );
        break;
    }

    final digits =
        RegionFactory.current.moneyFormatPolicy.valueFractionDigits;
    final roundedNormal =
        double.parse(normalWage.toStringAsFixed(digits));
    final roundedOvertime =
        double.parse(overtimeWage.toStringAsFixed(digits));
    final base = <String, dynamic>{
      'normalWage': roundedNormal,
      'overtimeWage': roundedOvertime,
      'totalWage': double.parse(
          (roundedNormal + roundedOvertime).toStringAsFixed(digits)),
      'normalWageFormula': normalWageFormula,
      'overtimeWageFormula': overtimeWageFormula,
      'lateNightWage': 0.0,
    };
    return NightPremiumConfig.mergeIntoWageResult(
      base: base,
      hourlyBase: baseWage,
      lateNightHours: lateNightHours,
      config: rates.night,
      formatMoney: _formatMoney,
      formatHours: _formatHours,
      formatRate: _tok,
      fractionDigits: digits,
    );
  }

  /// 平日加班时数：第 1 小时 1.5×，之后 2.0×。
  static String payWeekdayOtHours({
    required double overtimeHours,
    required double baseWage,
    required IdOvertimeRates rates,
    required void Function(double wage) outWage,
  }) {
    final first =
        overtimeHours > 1.0 ? 1.0 : overtimeHours;
    final after =
        overtimeHours > 1.0 ? overtimeHours - 1.0 : 0.0;
    var wage = 0.0;
    final parts = <String>[];
    if (first > 0) {
      wage += baseWage * rates.weekdayFirstHour * first;
      parts.add(
        '${_formatMoney(baseWage)} × ${_tok(rates.weekdayFirstHour)} × ${_formatHours(first)}',
      );
    }
    if (after > 0) {
      wage += baseWage * rates.weekdayAfterFirst * after;
      parts.add(
        '${_formatMoney(baseWage)} × ${_tok(rates.weekdayAfterFirst)} × ${_formatHours(after)}',
      );
    }
    outWage(wage);
    return parts.join(' + ');
  }

  /// 休息日/假日整天阶梯：1…N、N+1、之后。
  static String payTieredHours({
    required double totalHours,
    required double baseWage,
    required double requiredHours,
    required double withinRate,
    required double nPlus1Rate,
    required double afterRate,
    required void Function(double wage) outWage,
  }) {
    final n = tierHours(requiredHours);
    final within = totalHours > n ? n : totalHours;
    final remain = totalHours > n ? totalHours - n : 0.0;
    final hourNPlus1 = remain > 1.0 ? 1.0 : remain;
    final after = remain > 1.0 ? remain - 1.0 : 0.0;

    var wage = 0.0;
    final parts = <String>[];
    if (within > 0) {
      wage += baseWage * withinRate * within;
      parts.add(
        '${_formatMoney(baseWage)} × ${_tok(withinRate)} × ${_formatHours(within)}',
      );
    }
    if (hourNPlus1 > 0) {
      wage += baseWage * nPlus1Rate * hourNPlus1;
      parts.add(
        '${_formatMoney(baseWage)} × ${_tok(nPlus1Rate)} × ${_formatHours(hourNPlus1)}',
      );
    }
    if (after > 0) {
      wage += baseWage * afterRate * after;
      parts.add(
        '${_formatMoney(baseWage)} × ${_tok(afterRate)} × ${_formatHours(after)}',
      );
    }
    outWage(wage);
    return parts.join(' + ');
  }
}
