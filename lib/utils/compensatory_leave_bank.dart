import 'package:uuid/uuid.dart';

import '../app/app_key_node_handler.dart';
import '../db/database_helper.dart';
import '../db/pref_helper.dart';
import '../models/leave_ledger_entry.dart';
import '../models/work_record.dart';
import '../region/region_factory.dart';
import 'constants.dart';
import 'salary_config.dart';
import 'work_day_type_constants.dart';
import 'work_system_constants.dart';

/// 一笔「加班 → 补休」兑换（来自 leave_ledger）。
class CompensatoryConvertRecord {
  final String id;
  final String overtimeRecordId;
  final DateTime overtimeDate;
  final int minutes;
  final int createdAt;

  const CompensatoryConvertRecord({
    required this.id,
    required this.overtimeRecordId,
    required this.overtimeDate,
    required this.minutes,
    required this.createdAt,
  });

  factory CompensatoryConvertRecord.fromLedger(LeaveLedgerEntry e) {
    DateTime date;
    try {
      date = DateTime.parse(e.entryDate);
    } catch (_) {
      date = DateTime.fromMillisecondsSinceEpoch(e.createdAt);
    }
    return CompensatoryConvertRecord(
      id: e.id,
      overtimeRecordId: e.refRecordId ?? '',
      overtimeDate: date,
      minutes: e.minutes,
      createdAt: e.createdAt,
    );
  }
}

/// 加班换补休：兑换进 leave_ledger；使用来自 leaveType=补休 的请假纪录。
class CompensatoryLeaveBank {
  CompensatoryLeaveBank._();

  static const double minConvertHours = 0.5;
  static const double minUseHours = 1.0;

  static bool isValidConvertHours(double hours) {
    if (hours + 1e-9 < minConvertHours) return false;
    final steps = hours / minConvertHours;
    return (steps - steps.roundToDouble()).abs() < 1e-6;
  }

  static bool isValidUseHours(double hours) {
    if (hours + 1e-9 < minUseHours) return false;
    final steps = hours / minUseHours;
    return (steps - steps.roundToDouble()).abs() < 1e-6;
  }

  static String formatHours(double hours) {
    if ((hours - hours.roundToDouble()).abs() < 1e-6) {
      return hours.round().toString();
    }
    return hours.toStringAsFixed(1);
  }

  static Future<List<CompensatoryConvertRecord>> loadConverts() async {
    final rows = await DatabaseHelper.instance.getLeaveLedgerEntries(
      entryType: LeaveLedgerEntry.typeCompConvert,
    );
    return rows.map(CompensatoryConvertRecord.fromLedger).toList();
  }

  static Future<int> convertedMinutesForOvertimeRecord(
      String overtimeRecordId) async {
    final rows = await DatabaseHelper.instance.getLeaveLedgerEntries(
      entryType: LeaveLedgerEntry.typeCompConvert,
      refRecordId: overtimeRecordId,
    );
    var total = 0;
    for (final e in rows) {
      total += e.minutes;
    }
    return total;
  }

  static Future<int> availableConvertMinutes(WorkRecord overtimeRecord) async {
    final ot = overtimeRecord.overtimeDuration ?? 0;
    if (ot <= 0) return 0;
    final used = await convertedMinutesForOvertimeRecord(overtimeRecord.id);
    final left = ot - used;
    return left > 0 ? left : 0;
  }

  static Future<CompensatoryConvertRecord> convertFromOvertime({
    required WorkRecord overtimeRecord,
    required int minutes,
  }) async {
    if (minutes <= 0) {
      throw ArgumentError('minutes must be positive');
    }
    final available = await availableConvertMinutes(overtimeRecord);
    if (minutes > available) {
      throw StateError('exceeds available overtime minutes');
    }
    final hours = minutes / 60.0;
    if (!isValidConvertHours(hours)) {
      throw ArgumentError('invalid convert step');
    }

    final entry = LeaveLedgerEntry(
      id: const Uuid().v4(),
      entryType: LeaveLedgerEntry.typeCompConvert,
      minutes: minutes,
      entryDate: LeaveLedgerEntry.formatDate(overtimeRecord.date),
      refRecordId: overtimeRecord.id,
    );
    await DatabaseHelper.instance.insertLeaveLedgerEntry(entry);
    return CompensatoryConvertRecord.fromLedger(entry);
  }

  static Future<void> deleteConvert(String convertId) async {
    await DatabaseHelper.instance.softDeleteLeaveLedgerEntry(convertId);
  }

  /// 按「加班时长 − 已兑换」重算加班费；[WorkRecord.overtimeDuration] 不动。
  static Future<void> applyPayableOvertimeWage(WorkRecord record) async {
    final ot = record.overtimeDuration ?? 0;
    if (ot <= 0) return;

    final converted = await convertedMinutesForOvertimeRecord(record.id);
    final payableOtMin = ot - converted;
    final payableOtHours = (payableOtMin > 0 ? payableOtMin : 0) / 60.0;
    final deductedMin = ot - (payableOtMin > 0 ? payableOtMin : 0);

    final workDayType =
        record.workDayType ?? WorkDayTypeConstants.normalDay;
    final normalHours = RegionFactory.current.getRequiredHours(
      workDayType: workDayType,
      hours: record.requiredHours != null
          ? record.requiredHours! / 60.0
          : null,
    );

    var hourly = record.overtimeHourlyWage ?? record.hourlyWage ?? 0.0;
    if (hourly <= 0) {
      final cfg = await SalaryConfig.load();
      hourly = SalaryConfig.getHourlySalary(cfg);
    }

    final lateNightHours = (record.lateNightDuration ?? 0) / 60.0;
    final isEmergency = record.isEmergency == 1;

    if (hourly <= 0) {
      if (payableOtHours <= 0) {
        record.overtimeWage = 0;
        record.overtimeWageFormula = '';
        record.updatedAt = DateTime.now().millisecondsSinceEpoch;
        record.syncStatus = 0;
        await PrefHelper().saveRecord(
          record,
          source: RecordSaveSource.calendar,
        );
      }
      return;
    }

    final Map<String, dynamic> result;
    if (record.systemType == WorkSystemConstants.hourlyWage) {
      final calcTotalHours =
          ((record.duration - deductedMin).clamp(0, record.duration)) / 60.0;
      result = RegionFactory.current.calculateHourlyWage(
        workDayType: workDayType,
        totalHours: calcTotalHours,
        agreedHourlyWage: record.hourlyWage ?? hourly,
        overtimeBaseHourlyWage: record.overtimeHourlyWage,
        normalHours: normalHours,
        lateNightHours: lateNightHours,
        record: record,
        date: record.date,
        jobId: record.jobId,
        jobName: record.jobname,
      );
    } else {
      final totalHours = RegionFactory.current.overtimeHoursToTotalHours(
        workDayType: workDayType,
        overtimeHours: payableOtHours,
        normalHours: normalHours,
      );
      result = RegionFactory.current.calculateMonthlyOvertime(
        workDayType: workDayType,
        totalHours: totalHours,
        hourlySalary: hourly,
        normalHours: normalHours,
        isEmergency: isEmergency,
        lateNightHours: lateNightHours,
        record: record,
        date: record.date,
        jobId: record.jobId,
        jobName: record.jobname,
      );
    }

    record.overtimeWage = (result['overtimeWage'] as num?)?.toDouble() ?? 0;
    record.overtimeWageFormula = result['overtimeWageFormula'] as String?;
    final lateNightWage = (result['lateNightWage'] as num?)?.toDouble();
    if (lateNightWage != null) {
      record.lateNightWage = lateNightWage > 0 ? lateNightWage : null;
    }
    record.updatedAt = DateTime.now().millisecondsSinceEpoch;
    record.syncStatus = 0;
    await PrefHelper().saveRecord(
      record,
      source: RecordSaveSource.calendar,
    );
  }

  static Future<List<WorkRecord>> loadUseRecords() async {
    final pref = PrefHelper();
    final types = RegionFactory.current.supportedWorkSystemTypes;
    final all = <WorkRecord>[];
    for (final t in types) {
      all.addAll(await pref.getRecordsByType(t));
    }
    final filtered = all
        .where((r) =>
            r.leaveType == Constants.leaveCompensatory &&
            (r.leaveDuration ?? 0) > 0)
        .toList();
    filtered.sort((a, b) => b.date.compareTo(a.date));
    return filtered;
  }

  static Future<({int convertedMinutes, int usedMinutes, int remainingMinutes})>
      summary() async {
    final converts = await loadConverts();
    var converted = 0;
    for (final c in converts) {
      converted += c.minutes;
    }
    final uses = await loadUseRecords();
    var used = 0;
    for (final r in uses) {
      used += r.leaveDuration ?? 0;
    }
    return (
      convertedMinutes: converted,
      usedMinutes: used,
      remainingMinutes: converted - used,
    );
  }

  /// 当月（或指定年月）有加班时数的纪录；含已全部兑换的。
  static Future<List<WorkRecord>> loadConvertibleOvertimeRecords({
    int? year,
    int? month,
  }) async {
    final pref = PrefHelper();
    final types = RegionFactory.current.supportedWorkSystemTypes;
    final all = <WorkRecord>[];
    for (final t in types) {
      all.addAll(await pref.getRecordsByType(t));
    }
    final result = <WorkRecord>[];
    for (final r in all) {
      if (year != null && r.date.year != year) continue;
      if (month != null && r.date.month != month) continue;
      if (r.leaveType != null && (r.leaveDuration ?? 0) > 0) continue;
      final ot = r.overtimeDuration ?? 0;
      if (ot <= 0) continue;
      result.add(r);
    }
    result.sort((a, b) => b.date.compareTo(a.date));
    return result;
  }

  /// 批量：加班纪录 id → 已兑换分钟数。
  static Future<Map<String, int>> convertedMinutesByOvertimeIds(
    Iterable<String> overtimeRecordIds,
  ) async {
    final ids = overtimeRecordIds.toSet();
    if (ids.isEmpty) return {};
    final converts = await loadConverts();
    final map = <String, int>{};
    for (final c in converts) {
      if (!ids.contains(c.overtimeRecordId)) continue;
      map[c.overtimeRecordId] =
          (map[c.overtimeRecordId] ?? 0) + c.minutes;
    }
    return map;
  }
}
