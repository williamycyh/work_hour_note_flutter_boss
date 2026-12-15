import '../../models/work_record.dart';
import '../region_factory.dart';
import '../../widgets/required_hours_picker.dart';
import '../../utils/salary_config.dart';
import '../../utils/work_system_constants.dart';
import 'ko_monthly_threshold_cycle_stats.dart';

/// 韩国 선택적 근로시간제：周期内按自然月汇总加班时数与分档收入。
class KoMonthlyThresholdHelper {
  KoMonthlyThresholdHelper._();

  static bool _isCountableWorkRecord(WorkRecord r) {
    if (r.systemType != WorkSystemConstants.monthlyThresholdOvertime) {
      return false;
    }
    if (r.leaveType != null && (r.leaveDuration ?? 0) > 0) {
      return false;
    }
    return true;
  }

  static List<WorkRecord> filterRecords(List<WorkRecord> records) =>
      records.where(_isCountableWorkRecord).toList();

  static double sumWorkHoursMinutes(List<WorkRecord> records) {
    double total = 0;
    for (final r in filterRecords(records)) {
      total += r.duration;
    }
    return total;
  }

  static double sumWorkHours(List<WorkRecord> records) =>
      roundRequiredHours(sumWorkHoursMinutes(records) / 60.0);

  /// 月度加班时数 = 当月总工时 − 当月规定工时（≤0 时按 0）
  static double calculateOvertimeHours({
    required double totalWorkHours,
    required double monthlyStandardHours,
  }) {
    final total = roundRequiredHours(totalWorkHours);
    final quota = roundRequiredHours(monthlyStandardHours);
    if (total <= quota) return 0;
    return roundRequiredHours(total - quota);
  }

  static Map<String, List<WorkRecord>> _groupWorkRecordsByMonth(
      List<WorkRecord> records) {
    final grouped = <String, List<WorkRecord>>{};
    for (final r in filterRecords(records)) {
      final key = SalaryConfig.monthKey(r.date.year, r.date.month);
      grouped.putIfAbsent(key, () => []).add(r);
    }
    return grouped;
  }

  static ({
    double totalWorkHours,
    double monthlyStandardHours,
    double overtimeHours,
  }) calculateMonthStats({
    required int year,
    required int month,
    required List<WorkRecord> monthRecords,
    required Map<String, dynamic> salaryConfig,
  }) {
    final totalWorkHours = sumWorkHours(monthRecords);
    final monthlyStandardHours = roundRequiredHours(
      SalaryConfig.getMonthlyStandardHoursForMonth(salaryConfig, year, month),
    );
    final overtimeHours = calculateOvertimeHours(
      totalWorkHours: totalWorkHours,
      monthlyStandardHours: monthlyStandardHours,
    );
    return (
      totalWorkHours: totalWorkHours,
      monthlyStandardHours: monthlyStandardHours,
      overtimeHours: overtimeHours,
    );
  }

  /// 考勤周期内按自然月汇总：每月加班 = 当月总工时 − 当月规定工时
  static KoMonthlyThresholdCycleStats calculateCycleStats({
    required List<WorkRecord> periodRecords,
    required Map<String, dynamic> salaryConfig,
  }) {
    final grouped = _groupWorkRecordsByMonth(periodRecords);
    double totalWorkHours = 0;
    double totalOvertimeHours = 0;
    double thresholdSum = 0;
    double overtimeIncome = 0;
    String? overtimeFormula;
    final hourlySalary = SalaryConfig.getHourlySalary(salaryConfig);

    double bGeneralHours = 0, bGeneralPay = 0;
    double bExtendedHours = 0, bExtendedPay = 0;
    double bHolidayWithin8hHours = 0, bHolidayWithin8hPay = 0;
    double bHolidayOver8hHours = 0, bHolidayOver8hPay = 0;
    double bNightHours = 0, bNightPay = 0;

    for (final entry in grouped.entries) {
      final parts = entry.key.split('-');
      if (parts.length != 2) continue;
      final year = int.tryParse(parts[0]);
      final month = int.tryParse(parts[1]);
      if (year == null || month == null) continue;

      final monthStats = calculateMonthStats(
        year: year,
        month: month,
        monthRecords: entry.value,
        salaryConfig: salaryConfig,
      );

      totalWorkHours += monthStats.totalWorkHours;
      totalOvertimeHours += monthStats.overtimeHours;
      thresholdSum += monthStats.monthlyStandardHours;

      if (hourlySalary > 0) {
        final result =
            RegionFactory.current.calculateMonthlyThresholdOvertime(
          year: year,
          month: month,
          overtimeHours: monthStats.overtimeHours,
          hourlySalary: hourlySalary,
          monthRecords: entry.value,
          contractHours: monthStats.monthlyStandardHours,
        );
        overtimeIncome += result['overtimeWage'] as double? ?? 0.0;
        overtimeFormula ??= result['overtimeWageFormula'] as String?;

        bGeneralHours += result['bGeneralHours'] as double? ?? 0.0;
        bGeneralPay += result['bGeneralPay'] as double? ?? 0.0;
        bExtendedHours += result['bExtendedHours'] as double? ?? 0.0;
        bExtendedPay += result['bExtendedPay'] as double? ?? 0.0;
        bHolidayWithin8hHours +=
            result['bHolidayWithin8hHours'] as double? ?? 0.0;
        bHolidayWithin8hPay += result['bHolidayWithin8hPay'] as double? ?? 0.0;
        bHolidayOver8hHours += result['bHolidayOver8hHours'] as double? ?? 0.0;
        bHolidayOver8hPay += result['bHolidayOver8hPay'] as double? ?? 0.0;
        bNightHours += result['bNightHours'] as double? ?? 0.0;
        bNightPay += result['bNightPay'] as double? ?? 0.0;
      }
    }

    double fixedOvertimePay = 0;
    double fixedOvertimeHours = 0;
    WorkRecord? latestFixedSnapshot;
    for (final r in filterRecords(periodRecords)) {
      if ((r.fixedOvertimeHours ?? 0) <= 0) continue;
      if (latestFixedSnapshot == null ||
          r.date.isAfter(latestFixedSnapshot.date)) {
        latestFixedSnapshot = r;
      }
    }
    if (latestFixedSnapshot != null) {
      fixedOvertimePay = latestFixedSnapshot.fixedOvertimePay ?? 0.0;
      fixedOvertimeHours = latestFixedSnapshot.fixedOvertimeHours ?? 0.0;
    }

    return KoMonthlyThresholdCycleStats(
      totalWorkHours: roundRequiredHours(totalWorkHours),
      monthlyStandardHours: roundRequiredHours(thresholdSum),
      overtimeHours: roundRequiredHours(totalOvertimeHours),
      overtimeIncome: overtimeIncome,
      overtimeFormula: overtimeFormula,
      bGeneralHours: bGeneralHours,
      bGeneralPay: bGeneralPay,
      bExtendedHours: bExtendedHours,
      bExtendedPay: bExtendedPay,
      bHolidayWithin8hHours: bHolidayWithin8hHours,
      bHolidayWithin8hPay: bHolidayWithin8hPay,
      bHolidayOver8hHours: bHolidayOver8hHours,
      bHolidayOver8hPay: bHolidayOver8hPay,
      bNightHours: bNightHours,
      bNightPay: bNightPay,
      fixedOvertimePay: fixedOvertimePay,
      fixedOvertimeHours: fixedOvertimeHours,
    );
  }
}
