import '../../utils/work_day_type_constants.dart';
import '../night_premium_config.dart';
import '../region_factory.dart';
import 'hourly_wage_cal_id.dart';
import 'id_labels.dart';
import 'id_overtime_rates.dart';

/// 印尼月薪制加班费（记加班 / 综合工时）：只计加班加给，不含底薪。
///
/// 规则与 [HourlyWageCalID] 的加班段相同（PP 35/2021）。
class MonthlyWageCalID {
  static Map<String, dynamic> calculateMonthlyWageAndOvertime({
    required int workDayType,
    required double totalHours,
    required double hourlySalary,
    double normalHours = 8.0,
    double lateNightHours = 0.0,
    IdOvertimeRates rates = IdOvertimeRates.legalDefaults,
  }) {
    workDayType = IdLabels.normalizeWorkDayType(workDayType);
    double overtimeWage = 0.0;
    String overtimeWageFormula = '';

    switch (workDayType) {
      case WorkDayTypeConstants.normalDay:
        final required =
            normalHours > 0 ? normalHours : HourlyWageCalID.defaultTierHours;
        final overtimeHours =
            totalHours > required ? totalHours - required : 0.0;
        if (overtimeHours > 0) {
          overtimeWageFormula = HourlyWageCalID.payWeekdayOtHours(
            overtimeHours: overtimeHours,
            baseWage: hourlySalary,
            rates: rates,
            outWage: (w) => overtimeWage = w,
          );
        }
        break;

      case WorkDayTypeConstants.scheduledOff:
        overtimeWageFormula = HourlyWageCalID.payTieredHours(
          totalHours: totalHours,
          baseWage: hourlySalary,
          requiredHours: normalHours,
          withinRate: rates.restWithinN,
          nPlus1Rate: rates.restHourNPlus1,
          afterRate: rates.restAfterNPlus1,
          outWage: (w) => overtimeWage = w,
        );
        break;

      case WorkDayTypeConstants.publicHoliday:
        overtimeWageFormula = HourlyWageCalID.payTieredHours(
          totalHours: totalHours,
          baseWage: hourlySalary,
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
    final roundedOvertime =
        double.parse(overtimeWage.toStringAsFixed(digits));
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
      formatMoney: RegionFactory.current.formatMoney,
      formatHours: (hours) {
        final totalMinutes = (hours * 60).round();
        final h = totalMinutes ~/ 60;
        final m = totalMinutes % 60;
        if (m == 0) return '$h';
        if (m == 30) return '$h.5';
        return '$totalMinutes/60';
      },
      formatRate: IdOvertimeRates.formulaToken,
      fractionDigits: digits,
    );
  }
}
