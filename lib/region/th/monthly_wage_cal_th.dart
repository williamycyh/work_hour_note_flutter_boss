import '../../utils/work_day_type_constants.dart';
import '../night_premium_config.dart';
import '../region_factory.dart';
import 'th_labels.dart';
import 'th_overtime_rates.dart';
import 'hourly_wage_cal_th.dart';

/// 泰国月薪制加班费（记加班 / 综合工时用）。
///
/// 先算「当天加班时数」，再套倍率（月薪额外支付）：
/// - 平日：加班 = max(0, 总工时 − 应上班)；加班 × 1.5
/// - 休息日/法定假日：全部工时都是加班；
///   ≤ 应上班 → 额外 1.0，超出 → 3.0
///   （时薪制对应 2.0/3.0；月薪已含当日底薪，故档内为 +1）
///
/// 分档「应上班」= 公司正常日工时；休息日排班应上班为 0 时回退 8。
class MonthlyWageCalTH {
  static String _formatHours(double hours) {
    final totalMinutes = (hours * 60).round();
    final h = totalMinutes ~/ 60;
    final m = totalMinutes % 60;
    if (m == 0) return '$h';
    if (m == 30) return '$h.5';
    return '$totalMinutes/60';
  }

  static String _formatSalary(double salary) =>
      RegionFactory.current.formatMoney(salary);

  static String _tok(double rate) => ThOvertimeRates.formulaToken(rate);

  static Map<String, dynamic> calculateMonthlyWageAndOvertime({
    required int workDayType,
    required double totalHours,
    required double hourlySalary,
    double normalHours = 8.0,
    double lateNightHours = 0.0,
    ThOvertimeRates rates = ThOvertimeRates.legalDefaults,
  }) {
    workDayType = ThLabels.normalizeWorkDayType(workDayType);
    double overtimeWage = 0.0;
    String overtimeWageFormula = '';

    switch (workDayType) {
      case WorkDayTypeConstants.normalDay:
        final required =
            normalHours > 0 ? normalHours : HourlyWageCalTH.tierHours(0);
        final overtimeHours =
            totalHours > required ? totalHours - required : 0.0;
        if (overtimeHours > 0) {
          overtimeWage = hourlySalary * rates.weekdayOt * overtimeHours;
          overtimeWageFormula =
              '${_formatSalary(hourlySalary)} × ${_tok(rates.weekdayOt)} × ${_formatHours(overtimeHours)}';
        }
        break;

      case WorkDayTypeConstants.scheduledOff:
      case WorkDayTypeConstants.publicHoliday:
        // 全部是加班时数；记加班模式传入的 totalHours 就是用户填的加班小时
        final withinRate = workDayType == WorkDayTypeConstants.scheduledOff
            ? rates.monthlyRestWithin8
            : rates.monthlyHolidayWithin8;
        final afterRate = workDayType == WorkDayTypeConstants.scheduledOff
            ? rates.monthlyRestAfter8
            : rates.monthlyHolidayAfter8;
        overtimeWageFormula = _payTieredOvertimeHours(
          overtimeHours: totalHours,
          hourlySalary: hourlySalary,
          requiredHours: normalHours,
          withinRate: withinRate,
          afterRate: afterRate,
          outWage: (w) => overtimeWage = w,
        );
        break;
    }

    final roundedOvertime = double.parse(overtimeWage.toStringAsFixed(2));
    final base = <String, dynamic>{
      'normalWage': 0.0,
      'overtimeWage': roundedOvertime,
      'totalWage': roundedOvertime,
      'normalWageFormula': '',
      'overtimeWageFormula': overtimeWageFormula,
      'hasCompensatoryLeave': false,
      'lateNightWage': 0.0,
    };
    return NightPremiumConfig.mergeIntoWageResult(
      base: base,
      hourlyBase: hourlySalary,
      lateNightHours: lateNightHours,
      config: rates.night,
      formatMoney: _formatSalary,
      formatHours: _formatHours,
      formatRate: _tok,
      fractionDigits:
          RegionFactory.current.moneyFormatPolicy.valueFractionDigits,
    );
  }

  static String _payTieredOvertimeHours({
    required double overtimeHours,
    required double hourlySalary,
    required double requiredHours,
    required double withinRate,
    required double afterRate,
    required void Function(double wage) outWage,
  }) {
    final threshold = HourlyWageCalTH.tierHours(requiredHours);
    final within =
        overtimeHours > threshold ? threshold : overtimeHours;
    final after =
        overtimeHours > threshold ? overtimeHours - threshold : 0.0;
    var wage = 0.0;
    final parts = <String>[];
    if (within > 0) {
      wage += hourlySalary * withinRate * within;
      parts.add(
        '${_formatSalary(hourlySalary)} × ${_tok(withinRate)} × ${_formatHours(within)}',
      );
    }
    if (after > 0) {
      wage += hourlySalary * afterRate * after;
      parts.add(
        '${_formatSalary(hourlySalary)} × ${_tok(afterRate)} × ${_formatHours(after)}',
      );
    }
    outWage(wage);
    return parts.join(' + ');
  }
}
