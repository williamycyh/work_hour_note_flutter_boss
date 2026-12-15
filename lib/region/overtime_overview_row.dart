/// 加班总览单行（仅用于 Statistics 展示，文案由各国 Region 提供）。
class OvertimeOverviewRow {
  final String label;
  final double hours;
  final double income;

  const OvertimeOverviewRow({
    required this.label,
    required this.hours,
    required this.income,
  });
}
