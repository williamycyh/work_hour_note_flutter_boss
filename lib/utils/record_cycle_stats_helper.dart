import '../models/work_record.dart';
import '../widgets/required_hours_picker.dart';
import 'work_system_constants.dart';

/// 模式 1 / 2 / 3：基于已入库字段（读库求和）的周期统计结果
class RecordCycleStats {
  final double totalWorkHours;
  final double overtimeHours;
  final double overtimeIncome;
  final double workIncome;
  final Set<String> overtimeDayKeys;

  const RecordCycleStats({
    required this.totalWorkHours,
    required this.overtimeHours,
    required this.overtimeIncome,
    required this.workIncome,
    this.overtimeDayKeys = const {},
  });

  static const empty = RecordCycleStats(
    totalWorkHours: 0,
    overtimeHours: 0,
    overtimeIncome: 0,
    workIncome: 0,
  );
}

/// 模式 1（记加班）/ 2（综合工时）/ 3（时薪）：周期内读库求和（汇总数字；分类总览见 RegionModule.buildOvertimeOverview）
class RecordCycleStatsHelper {
  static List<WorkRecord> filterRecords(
    List<WorkRecord> records,
    int systemType,
  ) {
    return records.where((r) => r.systemType == systemType).toList();
  }

  static RecordCycleStats calculateCycleStats({
    required List<WorkRecord> periodRecords,
    required int systemType,
  }) {
    final records = filterRecords(periodRecords, systemType);
    switch (systemType) {
      case WorkSystemConstants.monthlySalaryOvertimeOnly:
      case WorkSystemConstants.fullTimeRecord:
        return _calculateStoredOvertimeStats(records);
      case WorkSystemConstants.hourlyWage:
        return _calculateHourlyStats(records);
      default:
        return RecordCycleStats.empty;
    }
  }

  static RecordCycleStats _calculateStoredOvertimeStats(
    List<WorkRecord> records,
  ) {
    double totalWorkMinutes = 0;
    double overtimeMinutes = 0;
    double overtimeIncome = 0;
    final overtimeDayKeys = <String>{};

    for (final r in records) {
      totalWorkMinutes += r.duration;
      final otMinutes = (r.overtimeDuration ?? 0).toDouble();
      overtimeMinutes += otMinutes;
      // 含 tip：月薪首页/净收入把「加班收入」当周期劳动收入展示
      overtimeIncome += r.recordedWorkIncome;

      if (otMinutes > 0) {
        overtimeDayKeys.add(_dayKey(r.date));
      }
    }

    return RecordCycleStats(
      totalWorkHours: roundRequiredHours(totalWorkMinutes / 60.0),
      overtimeHours: roundRequiredHours(overtimeMinutes / 60.0),
      overtimeIncome: overtimeIncome,
      workIncome: 0,
      overtimeDayKeys: overtimeDayKeys,
    );
  }

  static RecordCycleStats _calculateHourlyStats(List<WorkRecord> records) {
    double totalWorkMinutes = 0;
    double workIncome = 0;
    double overtimeMinutes = 0;
    double overtimeIncome = 0;
    final overtimeDayKeys = <String>{};

    for (final r in records) {
      totalWorkMinutes += r.duration;
      workIncome += r.recordedWorkIncome;

      final otMinutes = (r.overtimeDuration ?? 0).toDouble();
      overtimeMinutes += otMinutes;
      overtimeIncome += r.overtimeWage ?? 0.0;

      if (otMinutes > 0) {
        overtimeDayKeys.add(_dayKey(r.date));
      }
    }

    return RecordCycleStats(
      totalWorkHours: roundRequiredHours(totalWorkMinutes / 60.0),
      overtimeHours: roundRequiredHours(overtimeMinutes / 60.0),
      overtimeIncome: overtimeIncome,
      workIncome: workIncome,
      overtimeDayKeys: overtimeDayKeys,
    );
  }

  static String _dayKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
