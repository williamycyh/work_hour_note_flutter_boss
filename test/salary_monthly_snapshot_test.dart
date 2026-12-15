import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_note_app/models/work_record.dart';
import 'package:flutter_note_app/utils/salary_config.dart';
import 'package:flutter_note_app/utils/work_system_constants.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  Map<String, dynamic> configWithSalary(double salary) => {
        SalaryConfig.monthlySalary: salary.toString(),
      };

  WorkRecord recordOn(DateTime date, double? salary) => WorkRecord(
        date: date,
        duration: 480,
        systemType: WorkSystemConstants.monthlySalaryOvertimeOnly,
        monthlySalary: salary,
      );

  test('falls back to config when records have no salary snapshot', () {
    final records = [
      recordOn(DateTime(2026, 1, 5), null),
      recordOn(DateTime(2026, 1, 6), 0),
    ];
    expect(
      SalaryConfig.resolveMonthlySalaryForRecords(
        records,
        configWithSalary(300000),
      ),
      300000,
    );
  });

  test('uses stored snapshot instead of current config', () {
    final records = [
      recordOn(DateTime(2026, 1, 5), 250000),
      recordOn(DateTime(2026, 1, 10), 250000),
    ];
    expect(
      SalaryConfig.resolveMonthlySalaryForRecords(
        records,
        configWithSalary(320000),
      ),
      250000,
    );
  });

  test('prefers majority when mid-cycle salary changed', () {
    final records = [
      recordOn(DateTime(2026, 1, 2), 200000),
      recordOn(DateTime(2026, 1, 3), 200000),
      recordOn(DateTime(2026, 1, 20), 280000),
    ];
    expect(
      SalaryConfig.resolveMonthlySalaryForRecords(
        records,
        configWithSalary(280000),
      ),
      200000,
    );
  });
}
