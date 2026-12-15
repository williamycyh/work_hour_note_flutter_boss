import 'package:flutter_note_app/boss/boss_employee.dart';
import 'package:flutter_note_app/boss/boss_workspace.dart';
import 'package:flutter_note_app/db/pref_helper.dart';
import 'package:flutter_note_app/utils/work_system_constants.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('boss version is forced to full-record mode', () async {
    final prefs = await SharedPreferences.getInstance();
    for (final t in [
      WorkSystemConstants.monthlySalaryOvertimeOnly,
      WorkSystemConstants.hourlyWage,
      WorkSystemConstants.monthlyThresholdOvertime,
    ]) {
      await prefs.setInt('work_system_type', t);
      expect(await PrefHelper().getWorkSystemType(),
          WorkSystemConstants.fullTimeRecord);
    }
  });

  test('global keys are not swapped per employee', () {
    expect(BossWorkspace.isGlobalKey('app_language'), isTrue);
    expect(BossWorkspace.isGlobalKey('app_country'), isTrue);
    expect(BossWorkspace.isGlobalKey('boss_employees_v1'), isTrue);
    expect(BossWorkspace.isGlobalKey('pro_iap_owned_product_ids'), isTrue);
    expect(BossWorkspace.isGlobalKey('salary_monthly_salary'), isFalse);
    expect(BossWorkspace.isGlobalKey('salary_hourly_salary'), isFalse);
    expect(BossWorkspace.isGlobalKey('today_clock_in_2026-12-15'), isFalse);
    expect(BossWorkspace.isGlobalKey('work_system_type'), isFalse);
  });

  test('invite code is 6 chars without ambiguous characters', () {
    for (var i = 0; i < 200; i++) {
      final code = BossEmployee.generateInviteCode();
      expect(code.length, 6);
      expect(RegExp(r'^[A-HJ-NP-Z2-9]{6}$').hasMatch(code), isTrue);
    }
  });

  test('employee json roundtrip', () {
    final e = BossEmployee(id: 'x', name: 'Amy', role: '工讀生')
      ..inviteCode = 'ABC234'
      ..bindStatus = BossBindStatus.invited;
    final back = BossEmployee.fromJson(e.toJson());
    expect(back.name, 'Amy');
    expect(back.role, '工讀生');
    expect(back.inviteCode, 'ABC234');
    expect(back.bindStatus, BossBindStatus.invited);
  });
}
