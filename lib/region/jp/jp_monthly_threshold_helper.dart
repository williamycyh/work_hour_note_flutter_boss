import '../../models/work_record.dart';
import '../region_factory.dart';
import '../threshold_cycle_stats.dart';
import '../../widgets/required_hours_picker.dart';
import '../../utils/salary_config.dart';
import '../../utils/work_system_constants.dart';

/// 日本変形労働時間制（Mode 4）周期统计明细。
class JpMonthlyThresholdCycleStats extends ThresholdCycleStats {
  final String? overtimeFormula;

  // 加班費分档明細（各月累計）
  final double bHours10x;
  final double bPay10x;
  final double bHours125x;
  final double bPay125x;
  final double bHours150x;
  final double bPay150x;
  final double bMandatoryOffHours;
  final double bMandatoryOffPay;
  final double bMandatoryOffLateNightHours;
  final double bMandatoryOffLateNightPay;
  final double bLateNightHours;
  final double bLateNightPay;
  final double fixedOvertimePay;
  final double fixedOvertimeHours;

  const JpMonthlyThresholdCycleStats({
    required super.totalWorkHours,
    required super.monthlyStandardHours,
    required super.overtimeHours,
    required super.overtimeIncome,
    this.overtimeFormula,
    this.bHours10x = 0.0,
    this.bPay10x = 0.0,
    this.bHours125x = 0.0,
    this.bPay125x = 0.0,
    this.bHours150x = 0.0,
    this.bPay150x = 0.0,
    this.bMandatoryOffHours = 0.0,
    this.bMandatoryOffPay = 0.0,
    this.bMandatoryOffLateNightHours = 0.0,
    this.bMandatoryOffLateNightPay = 0.0,
    this.bLateNightHours = 0.0,
    this.bLateNightPay = 0.0,
    this.fixedOvertimePay = 0.0,
    this.fixedOvertimeHours = 0.0,
  });

  JpMonthlyThresholdCycleStats copyWith({
    double? totalWorkHours,
    double? monthlyStandardHours,
    double? overtimeHours,
    double? overtimeIncome,
    String? overtimeFormula,
    double? bHours10x,
    double? bPay10x,
    double? bHours125x,
    double? bPay125x,
    double? bHours150x,
    double? bPay150x,
    double? bMandatoryOffHours,
    double? bMandatoryOffPay,
    double? bMandatoryOffLateNightHours,
    double? bMandatoryOffLateNightPay,
    double? bLateNightHours,
    double? bLateNightPay,
    double? fixedOvertimePay,
    double? fixedOvertimeHours,
  }) =>
      JpMonthlyThresholdCycleStats(
        totalWorkHours: totalWorkHours ?? this.totalWorkHours,
        monthlyStandardHours:
            monthlyStandardHours ?? this.monthlyStandardHours,
        overtimeHours: overtimeHours ?? this.overtimeHours,
        overtimeIncome: overtimeIncome ?? this.overtimeIncome,
        overtimeFormula: overtimeFormula ?? this.overtimeFormula,
        bHours10x: bHours10x ?? this.bHours10x,
        bPay10x: bPay10x ?? this.bPay10x,
        bHours125x: bHours125x ?? this.bHours125x,
        bPay125x: bPay125x ?? this.bPay125x,
        bHours150x: bHours150x ?? this.bHours150x,
        bPay150x: bPay150x ?? this.bPay150x,
        bMandatoryOffHours: bMandatoryOffHours ?? this.bMandatoryOffHours,
        bMandatoryOffPay: bMandatoryOffPay ?? this.bMandatoryOffPay,
        bMandatoryOffLateNightHours:
            bMandatoryOffLateNightHours ?? this.bMandatoryOffLateNightHours,
        bMandatoryOffLateNightPay:
            bMandatoryOffLateNightPay ?? this.bMandatoryOffLateNightPay,
        bLateNightHours: bLateNightHours ?? this.bLateNightHours,
        bLateNightPay: bLateNightPay ?? this.bLateNightPay,
        fixedOvertimePay: fixedOvertimePay ?? this.fixedOvertimePay,
        fixedOvertimeHours: fixedOvertimeHours ?? this.fixedOvertimeHours,
      );
}

/// 日本変形労働時間制：周期内按自然月汇总加班时数与分档收入。
class JpMonthlyThresholdHelper {
  JpMonthlyThresholdHelper._();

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

  /// 单个自然月：总工时、规定工时、加班时数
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
  static JpMonthlyThresholdCycleStats calculateCycleStats({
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

    double bHours10x = 0, bPay10x = 0;
    double bHours125x = 0, bPay125x = 0;
    double bHours150x = 0, bPay150x = 0;
    double bMandatoryOffHours = 0, bMandatoryOffPay = 0;
    double bMandatoryOffLateNightHours = 0, bMandatoryOffLateNightPay = 0;
    double bLateNightHours = 0, bLateNightPay = 0;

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

        bHours10x += result['bHours10x'] as double? ?? 0.0;
        bPay10x += result['bPay10x'] as double? ?? 0.0;
        bHours125x += result['bHours125x'] as double? ?? 0.0;
        bPay125x += result['bPay125x'] as double? ?? 0.0;
        bHours150x += result['bHours150x'] as double? ?? 0.0;
        bPay150x += result['bPay150x'] as double? ?? 0.0;
        bMandatoryOffHours += result['bMandatoryOffHours'] as double? ?? 0.0;
        bMandatoryOffPay += result['bMandatoryOffPay'] as double? ?? 0.0;
        bMandatoryOffLateNightHours +=
            result['bMandatoryOffLateNightHours'] as double? ?? 0.0;
        bMandatoryOffLateNightPay +=
            result['bMandatoryOffLateNightPay'] as double? ?? 0.0;
        bLateNightHours += result['bLateNightHours'] as double? ?? 0.0;
        bLateNightPay += result['bLateNightPay'] as double? ?? 0.0;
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

    return JpMonthlyThresholdCycleStats(
      totalWorkHours: roundRequiredHours(totalWorkHours),
      monthlyStandardHours: roundRequiredHours(thresholdSum),
      overtimeHours: roundRequiredHours(totalOvertimeHours),
      overtimeIncome: overtimeIncome,
      overtimeFormula: overtimeFormula,
      bHours10x: bHours10x,
      bPay10x: bPay10x,
      bHours125x: bHours125x,
      bPay125x: bPay125x,
      bHours150x: bHours150x,
      bPay150x: bPay150x,
      bMandatoryOffHours: bMandatoryOffHours,
      bMandatoryOffPay: bMandatoryOffPay,
      bMandatoryOffLateNightHours: bMandatoryOffLateNightHours,
      bMandatoryOffLateNightPay: bMandatoryOffLateNightPay,
      bLateNightHours: bLateNightHours,
      bLateNightPay: bLateNightPay,
      fixedOvertimePay: fixedOvertimePay,
      fixedOvertimeHours: fixedOvertimeHours,
    );
  }
}
