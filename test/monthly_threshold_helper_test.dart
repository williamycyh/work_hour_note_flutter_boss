import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_note_app/region/jp/jp_monthly_threshold_helper.dart';
import 'package:flutter_note_app/models/work_record.dart';
import 'package:flutter_note_app/utils/salary_config.dart';
import 'package:flutter_note_app/utils/work_system_constants.dart';

WorkRecord _thresholdRecord({
  required int durationMinutes,
  required DateTime date,
}) {
  return WorkRecord(
    date: date,
    duration: durationMinutes,
    systemType: WorkSystemConstants.monthlyThresholdOvertime,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('JpMonthlyThresholdHelper', () {
    test('calculateOvertimeHours returns total minus quota', () {
      expect(
        JpMonthlyThresholdHelper.calculateOvertimeHours(
          totalWorkHours: 170,
          monthlyStandardHours: 161.5,
        ),
        8.5,
      );
      expect(
        JpMonthlyThresholdHelper.calculateOvertimeHours(
          totalWorkHours: 160,
          monthlyStandardHours: 161.5,
        ),
        0.0,
      );
    });

    test('calculateCycleStats ignores other system types', () {
      final records = [
        _thresholdRecord(durationMinutes: 480, date: DateTime(2026, 5, 10)),
        WorkRecord(
          date: DateTime(2026, 5, 11),
          duration: 600,
          systemType: WorkSystemConstants.fullTimeRecord,
        ),
      ];

      final stats = JpMonthlyThresholdHelper.calculateCycleStats(
        periodRecords: records,
        salaryConfig: {
          SalaryConfig.monthlyStandardHoursByMonth: {'2026-5': 8.0},
        },
      );

      expect(stats.totalWorkHours, 8.0);
      expect(stats.overtimeHours, 0.0);
    });
  });
}
