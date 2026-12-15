import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_note_app/utils/overtime_by_end_time_helper.dart';
import 'package:flutter_note_app/utils/attendance_config.dart';
import 'package:flutter_note_app/utils/work_day_type_constants.dart';
import 'package:flutter_note_app/region/region_factory.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    RegionFactory.invalidateCache();
  });

  group('OvertimeByEndTimeHelper', () {
    test('13:00-20:00 with normal end 17:00 yields 3h OT', () {
      final ot = OvertimeByEndTimeHelper.overtimeHoursAfterScheduleEnd(
        startTime: const TimeOfDay(hour: 13, minute: 0),
        endTime: const TimeOfDay(hour: 20, minute: 0),
        scheduleEndTimeStr: '17:00',
      );
      expect(ot, 3.0);
    });

    test('end before schedule end yields 0 OT', () {
      final ot = OvertimeByEndTimeHelper.overtimeHoursAfterScheduleEnd(
        startTime: const TimeOfDay(hour: 9, minute: 0),
        endTime: const TimeOfDay(hour: 16, minute: 0),
        scheduleEndTimeStr: '17:00',
      );
      expect(ot, 0.0);
    });

    test('overnight 18:00-02:00 with schedule 17:00 yields 8h OT', () {
      // 两段：18:00–24:00（6h）+ 00:00–02:00（2h），均在 17:00 之后
      final ot = OvertimeByEndTimeHelper.overtimeHoursAfterScheduleEnd(
        startTime: const TimeOfDay(hour: 18, minute: 0),
        endTime: const TimeOfDay(hour: 2, minute: 0),
        scheduleEndTimeStr: '17:00',
      );
      expect(ot, 8.0);
    });

    test('overnight 18:00-02:00 with schedule 22:00 yields 4h OT', () {
      final ot = OvertimeByEndTimeHelper.overtimeHoursAfterScheduleEnd(
        startTime: const TimeOfDay(hour: 18, minute: 0),
        endTime: const TimeOfDay(hour: 2, minute: 0),
        scheduleEndTimeStr: '22:00',
      );
      expect(ot, 4.0);
    });

    test('overnight 18:00-02:00 with schedule 02:00 yields 0 OT', () {
      final ot = OvertimeByEndTimeHelper.overtimeHoursAfterScheduleEnd(
        startTime: const TimeOfDay(hour: 18, minute: 0),
        endTime: const TimeOfDay(hour: 2, minute: 0),
        scheduleEndTimeStr: '02:00',
      );
      expect(ot, 0.0);
    });

    test('same-day early leave without start still yields 0', () {
      final ot = OvertimeByEndTimeHelper.overtimeHoursAfterScheduleEnd(
        endTime: const TimeOfDay(hour: 16, minute: 0),
        scheduleEndTimeStr: '17:00',
      );
      expect(ot, 0.0);
    });

    test('tryOvertimeHoursByEndTime returns null when disabled', () {
      final config = {
        AttendanceConfig.overtimeByEndTimeEnabled: false,
        AttendanceConfig.clockOutTime: '17:00',
      };
      expect(
        OvertimeByEndTimeHelper.tryOvertimeHoursByEndTime(
          attendanceConfig: config,
          workDayType: WorkDayTypeConstants.normalDay,
          endTime: const TimeOfDay(hour: 20, minute: 0),
          regionSupports: true,
        ),
        isNull,
      );
    });

    test('tryOvertimeHoursByEndTime returns null when region unsupported', () {
      final config = {
        AttendanceConfig.overtimeByEndTimeEnabled: true,
        AttendanceConfig.clockOutTime: '17:00',
      };
      expect(
        OvertimeByEndTimeHelper.tryOvertimeHoursByEndTime(
          attendanceConfig: config,
          workDayType: WorkDayTypeConstants.normalDay,
          endTime: const TimeOfDay(hour: 20, minute: 0),
          regionSupports: false,
        ),
        isNull,
      );
    });

    test('tryOvertimeHoursByEndTime applies when enabled on normal day', () {
      final config = {
        AttendanceConfig.overtimeByEndTimeEnabled: true,
        AttendanceConfig.clockOutTime: '17:00',
      };
      expect(
        OvertimeByEndTimeHelper.tryOvertimeHoursByEndTime(
          attendanceConfig: config,
          workDayType: WorkDayTypeConstants.normalDay,
          endTime: const TimeOfDay(hour: 20, minute: 0),
          regionSupports: true,
        ),
        3.0,
      );
    });
    test('resolveTotalHoursForWage uses OT back-calc when end-time mode on', () {
      final config = {
        AttendanceConfig.overtimeByEndTimeEnabled: true,
        AttendanceConfig.clockOutTime: '17:00',
      };
      // Without RegionFactory wage rules, back-calc is overtime + normal.
      // We only assert the branch picks OT path (not raw clock hours 7.0).
      final hours = OvertimeByEndTimeHelper.resolveTotalHoursForWage(
        attendanceConfig: config,
        workDayType: WorkDayTypeConstants.normalDay,
        normalHours: 8.0,
        overtimeHours: 3.0,
        clockWorkHours: 7.0,
        endTime: const TimeOfDay(hour: 20, minute: 0),
        regionSupports: true,
      );
      expect(hours, isNot(7.0));
      expect(hours, greaterThanOrEqualTo(3.0));
    });

    test('resolveTotalHoursForWage keeps clock hours when end-time mode off', () {
      final config = {
        AttendanceConfig.overtimeByEndTimeEnabled: false,
        AttendanceConfig.clockOutTime: '17:00',
      };
      expect(
        OvertimeByEndTimeHelper.resolveTotalHoursForWage(
          attendanceConfig: config,
          workDayType: WorkDayTypeConstants.normalDay,
          normalHours: 8.0,
          overtimeHours: 3.0,
          clockWorkHours: 7.0,
          endTime: const TimeOfDay(hour: 20, minute: 0),
          regionSupports: true,
        ),
        7.0,
      );
    });
  });
}
