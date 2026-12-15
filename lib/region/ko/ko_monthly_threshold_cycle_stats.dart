import '../threshold_cycle_stats.dart';

/// 韩国 선택적 근로시간제（Mode 4）周期统计明细。
class KoMonthlyThresholdCycleStats extends ThresholdCycleStats {
  final String? overtimeFormula;

  final double bGeneralHours;
  final double bGeneralPay;
  final double bExtendedHours;
  final double bExtendedPay;
  final double bHolidayWithin8hHours;
  final double bHolidayWithin8hPay;
  final double bHolidayOver8hHours;
  final double bHolidayOver8hPay;
  final double bNightHours;
  final double bNightPay;
  final double fixedOvertimePay;
  final double fixedOvertimeHours;

  const KoMonthlyThresholdCycleStats({
    required super.totalWorkHours,
    required super.monthlyStandardHours,
    required super.overtimeHours,
    required super.overtimeIncome,
    this.overtimeFormula,
    this.bGeneralHours = 0.0,
    this.bGeneralPay = 0.0,
    this.bExtendedHours = 0.0,
    this.bExtendedPay = 0.0,
    this.bHolidayWithin8hHours = 0.0,
    this.bHolidayWithin8hPay = 0.0,
    this.bHolidayOver8hHours = 0.0,
    this.bHolidayOver8hPay = 0.0,
    this.bNightHours = 0.0,
    this.bNightPay = 0.0,
    this.fixedOvertimePay = 0.0,
    this.fixedOvertimeHours = 0.0,
  });

  KoMonthlyThresholdCycleStats copyWith({
    double? fixedOvertimePay,
    double? fixedOvertimeHours,
  }) =>
      KoMonthlyThresholdCycleStats(
        totalWorkHours: totalWorkHours,
        monthlyStandardHours: monthlyStandardHours,
        overtimeHours: overtimeHours,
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
        fixedOvertimePay: fixedOvertimePay ?? this.fixedOvertimePay,
        fixedOvertimeHours: fixedOvertimeHours ?? this.fixedOvertimeHours,
      );
}
