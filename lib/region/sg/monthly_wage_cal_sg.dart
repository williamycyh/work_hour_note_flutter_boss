import '../../utils/work_day_type_constants.dart';
import '../region_factory.dart';
import 'hourly_wage_cal_sg.dart';
import 'sg_labels.dart';
import 'sg_overtime_rates.dart';

/// 新加坡月薪制加班费（只计加给，不含底薪）。
class MonthlyWageCalSG {
  static Map<String, dynamic> calculateMonthlyWageAndOvertime({
    required int workDayType,
    required double totalHours,
    required double hourlySalary,
    double normalHours = 8.0,
    double dailyRate = 0.0,
    SgOvertimeRates rates = SgOvertimeRates.legalDefaults,
  }) {
    workDayType = SgLabels.normalizeWorkDayType(workDayType);
    final daily = HourlyWageCalSG.resolveDailyRate(
      dailyRate: dailyRate,
      hourlyWage: hourlySalary,
    );
    double overtimeWage = 0.0;
    String overtimeWageFormula = '';

    switch (workDayType) {
      case WorkDayTypeConstants.normalDay:
        final required = HourlyWageCalSG.tierHours(normalHours);
        final overtimeHours =
            totalHours > required ? totalHours - required : 0.0;
        if (overtimeHours > 0) {
          overtimeWageFormula = HourlyWageCalSG.payWeekdayOtHours(
            overtimeHours: overtimeHours,
            baseWage: hourlySalary,
            rates: rates,
            outWage: (w) => overtimeWage = w,
          );
        }
        break;

      case WorkDayTypeConstants.scheduledOff:
        overtimeWageFormula = HourlyWageCalSG.payRestDay(
          totalHours: totalHours,
          hourlyWage: hourlySalary,
          dailyRate: daily,
          requiredHours: normalHours,
          rates: rates,
          outWage: (w) => overtimeWage = w,
        );
        break;

      case WorkDayTypeConstants.mandatoryOff:
        overtimeWageFormula = HourlyWageCalSG.payOffDay(
          totalHours: totalHours,
          hourlyWage: hourlySalary,
          rates: rates,
          outWage: (w) => overtimeWage = w,
        );
        break;

      case WorkDayTypeConstants.publicHoliday:
        // 月薪已含假日底薪：只计额外日薪 + 超出 OT。
        overtimeWageFormula = HourlyWageCalSG.payPublicHolidayExtra(
          totalHours: totalHours,
          hourlyWage: hourlySalary,
          dailyRate: daily,
          requiredHours: normalHours,
          rates: rates,
          outWage: (w) => overtimeWage = w,
        );
        break;
    }

    final digits =
        RegionFactory.current.moneyFormatPolicy.valueFractionDigits;
    final roundedOvertime =
        double.parse(overtimeWage.toStringAsFixed(digits));
    return {
      'normalWage': 0.0,
      'overtimeWage': roundedOvertime,
      'totalWage': roundedOvertime,
      'normalWageFormula': '',
      'overtimeWageFormula': overtimeWageFormula,
      'hasCompensatoryLeave': false,
      'lateNightWage': 0.0,
    };
  }
}
