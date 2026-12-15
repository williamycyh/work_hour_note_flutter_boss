import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_note_app/region/jp/jp_fixed_overtime_config.dart';
import 'package:flutter_note_app/region/jp/work_record_salary_snapshot.dart';
import 'package:flutter_note_app/models/work_record.dart';
import 'package:flutter_note_app/utils/work_system_constants.dart';

void main() {
  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
  });

  test('resolveFixedOvertime 取周期内最近一条记录快照', () {
    final records = [
      WorkRecord(
        id: '1',
        date: DateTime(2026, 3, 15),
        duration: 480,
        systemType: WorkSystemConstants.monthlySalaryOvertimeOnly,
        fixedOvertimePay: 50000,
        fixedOvertimeHours: 10,
      ),
      WorkRecord(
        id: '2',
        date: DateTime(2026, 3, 20),
        duration: 480,
        systemType: WorkSystemConstants.monthlySalaryOvertimeOnly,
        fixedOvertimePay: 60000,
        fixedOvertimeHours: 12,
      ),
    ];

    final snapshot = WorkRecordSalarySnapshot.resolveFixedOvertime(records);
    expect(snapshot.pay, 60000.0);
    expect(snapshot.hours, 12.0);
  });

  test('displayOvertimeIncome 非时薪加固定残業代', () {
    final records = [
      WorkRecord(
        id: '1',
        date: DateTime(2026, 3, 20),
        duration: 480,
        systemType: WorkSystemConstants.monthlySalaryOvertimeOnly,
        fixedOvertimePay: 50000,
        fixedOvertimeHours: 10,
      ),
    ];

    expect(
      WorkRecordSalarySnapshot.displayOvertimeIncome(
        periodRecords: records,
        systemType: WorkSystemConstants.monthlySalaryOvertimeOnly,
        premiumOvertimeIncome: 6250,
      ),
      56250.0,
    );
    expect(
      WorkRecordSalarySnapshot.displayOvertimeIncome(
        periodRecords: records,
        systemType: WorkSystemConstants.hourlyWage,
        premiumOvertimeIncome: 6250,
      ),
      6250.0,
    );
  });

  test('resolveFixedOvertime 周期无记录时回退 prefs 设置', () {
    const fallback = JpFixedOvertimeConfig(
      enabled: true,
      payAmount: 50000,
      hours: 10,
    );

    final snapshot = WorkRecordSalarySnapshot.resolveFixedOvertime(
      [],
      settingsFallback: fallback,
    );
    expect(snapshot.pay, 50000.0);
    expect(snapshot.hours, 10.0);
  });

  test('displayOvertimeIncomeForCycle 无记录时含固定残業', () async {
    SharedPreferences.setMockInitialValues({
      'jp_fixed_overtime_enabled': true,
      'jp_fixed_overtime_pay': 50000.0,
      'jp_fixed_overtime_hours': 10.0,
    });

    final income =
        await WorkRecordSalarySnapshot.displayOvertimeIncomeForCycle(
      periodRecords: [],
      systemType: WorkSystemConstants.monthlySalaryOvertimeOnly,
      premiumOvertimeIncome: 0,
    );
    expect(income, 50000.0);
  });
}
