import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_note_app/models/work_record.dart';
import 'package:flutter_note_app/utils/record_cycle_stats_helper.dart';
import 'package:flutter_note_app/utils/work_system_constants.dart';

WorkRecord _record({
  required int systemType,
  required int durationMinutes,
  int? overtimeDuration,
  double? overtimeWage,
  double? normalWage,
  int? workDayType,
  DateTime? date,
}) {
  return WorkRecord(
    date: date ?? DateTime(2026, 5, 10),
    duration: durationMinutes,
    systemType: systemType,
    overtimeDuration: overtimeDuration,
    overtimeWage: overtimeWage,
    normalWage: normalWage,
    workDayType: workDayType,
  );
}

void main() {
  group('RecordCycleStatsHelper', () {
    test('mode 1 sums overtimeDuration and overtimeWage only for matching systemType', () {
      final records = [
        _record(
          systemType: WorkSystemConstants.monthlySalaryOvertimeOnly,
          durationMinutes: 480,
          overtimeDuration: 120,
          overtimeWage: 500,
          workDayType: 1,
        ),
        _record(
          systemType: WorkSystemConstants.fullTimeRecord,
          durationMinutes: 600,
          overtimeDuration: 60,
          overtimeWage: 999,
        ),
        _record(
          systemType: WorkSystemConstants.monthlySalaryOvertimeOnly,
          durationMinutes: 0,
          overtimeDuration: 60,
          overtimeWage: 300,
          workDayType: 2,
          date: DateTime(2026, 5, 11),
        ),
      ];

      final stats = RecordCycleStatsHelper.calculateCycleStats(
        periodRecords: records,
        systemType: WorkSystemConstants.monthlySalaryOvertimeOnly,
      );

      expect(stats.overtimeHours, 3.0);
      expect(stats.overtimeIncome, 800.0);
      expect(stats.totalWorkHours, 8.0);
      expect(stats.workIncome, 0.0);
      expect(stats.overtimeDayKeys, {'2026-05-10', '2026-05-11'});
    });

    test('mode 2 sums duration and overtime fields', () {
      final records = [
        _record(
          systemType: WorkSystemConstants.fullTimeRecord,
          durationMinutes: 540,
          overtimeDuration: 60,
          overtimeWage: 400,
        ),
      ];

      final stats = RecordCycleStatsHelper.calculateCycleStats(
        periodRecords: records,
        systemType: WorkSystemConstants.fullTimeRecord,
      );

      expect(stats.totalWorkHours, 9.0);
      expect(stats.overtimeHours, 1.0);
      expect(stats.overtimeIncome, 400.0);
    });

    test('mode 2 treats null overtimeDuration as zero', () {
      final records = [
        _record(
          systemType: WorkSystemConstants.fullTimeRecord,
          durationMinutes: 480,
          overtimeWage: 100,
        ),
      ];

      final stats = RecordCycleStatsHelper.calculateCycleStats(
        periodRecords: records,
        systemType: WorkSystemConstants.fullTimeRecord,
      );

      expect(stats.overtimeHours, 0.0);
      expect(stats.overtimeIncome, 100.0);
    });

    test('mode 3 sums duration and wages', () {
      final records = [
        _record(
          systemType: WorkSystemConstants.hourlyWage,
          durationMinutes: 240,
          normalWage: 800,
          overtimeDuration: 60,
          overtimeWage: 200,
          workDayType: 1,
        ),
        _record(
          systemType: WorkSystemConstants.hourlyWage,
          durationMinutes: 120,
          overtimeDuration: 30,
          overtimeWage: 150,
          workDayType: 2,
          date: DateTime(2026, 5, 11),
        ),
        _record(
          systemType: WorkSystemConstants.monthlySalaryOvertimeOnly,
          durationMinutes: 120,
          overtimeWage: 999,
        ),
      ];

      final stats = RecordCycleStatsHelper.calculateCycleStats(
        periodRecords: records,
        systemType: WorkSystemConstants.hourlyWage,
      );

      expect(stats.totalWorkHours, 6.0);
      expect(stats.workIncome, 1150.0);
      expect(stats.overtimeHours, 1.5);
      expect(stats.overtimeIncome, 350.0);
      expect(stats.overtimeDayKeys, {'2026-05-10', '2026-05-11'});
    });

    test('unknown systemType returns empty stats', () {
      final stats = RecordCycleStatsHelper.calculateCycleStats(
        periodRecords: [
          _record(
            systemType: WorkSystemConstants.monthlyThresholdOvertime,
            durationMinutes: 480,
          ),
        ],
        systemType: WorkSystemConstants.monthlyThresholdOvertime,
      );

      expect(stats, RecordCycleStats.empty);
    });
  });
}
