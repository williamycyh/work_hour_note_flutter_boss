/// Mode 4 周期统计的共享摘要（各国 [RegionModule.calculateThresholdCycleStats] 返回）。
class ThresholdCycleStats {
  final double totalWorkHours;
  final double monthlyStandardHours;
  final double overtimeHours;
  final double overtimeIncome;

  const ThresholdCycleStats({
    required this.totalWorkHours,
    required this.monthlyStandardHours,
    required this.overtimeHours,
    required this.overtimeIncome,
  });

  static const empty = ThresholdCycleStats(
    totalWorkHours: 0,
    monthlyStandardHours: 0,
    overtimeHours: 0,
    overtimeIncome: 0,
  );
}
