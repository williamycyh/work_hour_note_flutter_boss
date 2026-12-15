import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_note_app/models/work_record.dart';
import 'package:flutter_note_app/region/tw/tw_default_salary_items.dart';
import 'package:flutter_note_app/region/tw/tw_region_module.dart';
import 'package:flutter_note_app/utils/country_provider.dart';
import 'package:flutter_note_app/utils/work_day_type_constants.dart';
import 'package:flutter_note_app/utils/work_system_constants.dart';

/// 台湾区域测试：时薪/月薪加班、休息日分段、天灾出勤、模块配置。
class TwTestHarness {
  static const rate = 200.0;
  static final saturday = DateTime(2026, 5, 16);

  late TwRegionModule module;

  Future<void> init() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await CountryProvider.instance.commitCountrySelection(AppCountry.taiwan);
    module = TwRegionModule();
    await module.initialize();
  }

  double totalWage(Map<String, dynamic> r) =>
      (r['normalWage'] as double) + (r['overtimeWage'] as double);

  Map<String, dynamic> hourly({
    required int workDayType,
    required double totalHours,
    double normalHours = 8,
  }) =>
      module.calculateHourlyWage(
        workDayType: workDayType,
        totalHours: totalHours,
        agreedHourlyWage: rate,
        normalHours: normalHours,
      );

  Map<String, dynamic> monthly({
    required int workDayType,
    required double totalHours,
    double normalHours = 8,
    bool isEmergency = false,
  }) =>
      module.calculateMonthlyOvertime(
        workDayType: workDayType,
        totalHours: totalHours,
        hourlySalary: rate,
        normalHours: normalHours,
        isEmergency: isEmergency,
      );
}

void main() {
  final h = TwTestHarness();

  setUp(() async => h.init());

  group('TwRegionModule', () {
    group('时薪制', () {
      test('平日8h：正常工资8×时薪', () {
        final r = h.hourly(
          workDayType: WorkDayTypeConstants.normalDay,
          totalHours: 8,
        );
        expect(r['normalWage'], 1600.0);
        expect(r['overtimeWage'], 0.0);
        expect(h.totalWage(r), 1600.0);
      });

      test('平日10h：前8h正常 + 后2h×4/3', () {
        final r = h.hourly(
          workDayType: WorkDayTypeConstants.normalDay,
          totalHours: 10,
        );
        expect(r['normalWage'], 1600.0);
        expect(r['overtimeWage'], closeTo(533.33, 0.01));
        expect(h.totalWage(r), closeTo(2133.33, 0.01));
      });

      test('平日12h：后2h×4/3 + 后2h×5/3', () {
        final r = h.hourly(
          workDayType: WorkDayTypeConstants.normalDay,
          totalHours: 12,
        );
        expect(r['normalWage'], 1600.0);
        expect(r['overtimeWage'], closeTo(1200.0, 0.01));
      });

      test('合同6h、总8h：正常6h + 加班2h×4/3', () {
        final r = h.hourly(
          workDayType: WorkDayTypeConstants.normalDay,
          totalHours: 8,
          normalHours: 6,
        );
        expect(r['normalWage'], 1200.0);
        expect(r['overtimeWage'], closeTo(533.33, 0.01));
      });

      test('休息日6h：全部加班费 2h×4/3 + 4h×5/3', () {
        final r = h.hourly(
          workDayType: WorkDayTypeConstants.scheduledOff,
          totalHours: 6,
        );
        expect(r['normalWage'], 0.0);
        expect(r['overtimeWage'], closeTo(1866.67, 0.01));
      });

      test('休息日10h：2h×4/3 + 6h×5/3 + 2h×8/3', () {
        final r = h.hourly(
          workDayType: WorkDayTypeConstants.scheduledOff,
          totalHours: 10,
        );
        expect(r['normalWage'], 0.0);
        expect(r['overtimeWage'], closeTo(3600.0, 0.01));
      });

      test('休假日5h：正常5h + 加班费5h', () {
        final r = h.hourly(
          workDayType: WorkDayTypeConstants.publicHoliday,
          totalHours: 5,
        );
        expect(r['normalWage'], 1000.0);
        expect(r['overtimeWage'], 1000.0);
        expect(h.totalWage(r), 2000.0);
      });

      test('休假日10h：正常8h + 加班费8h + 2h×4/3', () {
        final r = h.hourly(
          workDayType: WorkDayTypeConstants.publicHoliday,
          totalHours: 10,
        );
        expect(r['normalWage'], 1600.0);
        expect(r['overtimeWage'], closeTo(2133.33, 0.01));
        expect(h.totalWage(r), closeTo(3733.33, 0.01));
      });

      test('例假日10h：正常8h + 加班费8h + 2h×2', () {
        final r = h.hourly(
          workDayType: WorkDayTypeConstants.mandatoryOff,
          totalHours: 10,
        );
        expect(r['normalWage'], 1600.0);
        expect(r['overtimeWage'], 2400.0);
        expect(h.totalWage(r), 4000.0);
      });
    });

    group('月薪制', () {
      test('平日10h：仅加班费2h×4/3', () {
        final r = h.monthly(
          workDayType: WorkDayTypeConstants.normalDay,
          totalHours: 10,
        );
        expect(r['normalWage'], 0.0);
        expect(r['overtimeWage'], closeTo(533.33, 0.01));
      });

      test('休假日5h：固定8×时薪', () {
        final r = h.monthly(
          workDayType: WorkDayTypeConstants.publicHoliday,
          totalHours: 5,
        );
        expect(r['normalWage'], 0.0);
        expect(r['overtimeWage'], 1600.0);
      });

      test('例假日5h：固定8×时薪 + 补假标记', () {
        final r = h.monthly(
          workDayType: WorkDayTypeConstants.mandatoryOff,
          totalHours: 5,
        );
        expect(r['overtimeWage'], 1600.0);
        expect(r['hasCompensatoryLeave'], isTrue);
      });

      test('休息日6h：2h×4/3 + 4h×5/3', () {
        final r = h.monthly(
          workDayType: WorkDayTypeConstants.scheduledOff,
          totalHours: 6,
        );
        expect(r['overtimeWage'], closeTo(1866.67, 0.01));
      });
    });

    group('天灾出勤', () {
      test('平日10h：加班2h×2', () {
        final r = h.monthly(
          workDayType: WorkDayTypeConstants.normalDay,
          totalHours: 10,
          isEmergency: true,
        );
        expect(r['overtimeWage'], 800.0);
      });

      test('休假日10h：8×时薪 + 2h×2', () {
        final r = h.monthly(
          workDayType: WorkDayTypeConstants.publicHoliday,
          totalHours: 10,
          isEmergency: true,
        );
        expect(r['overtimeWage'], 2400.0);
      });
    });

    group('模块配置', () {
      test('休息时间：4h→30min、8h→60min', () {
        expect(h.module.calculateBreakMinutes(239), 0);
        expect(h.module.calculateBreakMinutes(240), 30);
        expect(h.module.calculateBreakMinutes(479), 30);
        expect(h.module.calculateBreakMinutes(480), 60);
      });

      test('supportsEmergencyAttendance', () {
        expect(h.module.supportsEmergencyAttendance, isTrue);
      });

      test('defaultRequiredHoursFor 平日8、休息日/公休/例假0', () {
        expect(
          h.module.defaultRequiredHoursFor(WorkDayTypeConstants.normalDay),
          8.0,
        );
        expect(
          h.module.defaultRequiredHoursFor(WorkDayTypeConstants.scheduledOff),
          0.0,
        );
        expect(
          h.module.defaultRequiredHoursFor(WorkDayTypeConstants.publicHoliday),
          0.0,
        );
      });

      test('calculateHourlyOvertimeMinutes 休息日默认应上班0：6h全为加班', () {
        final normal = h.module.getRequiredHours(
          workDayType: WorkDayTypeConstants.scheduledOff,
          hours: null,
        );
        expect(normal, 0.0);
        expect(
          h.module.calculateHourlyOvertimeMinutes(
            workDayType: WorkDayTypeConstants.scheduledOff,
            durationMinutes: 360,
            normalHours: normal,
          ),
          360,
        );
      });

      test('calculateHourlyOvertimeMinutes 休息日应上班8：仍全算加班', () {
        expect(
          h.module.calculateHourlyOvertimeMinutes(
            workDayType: WorkDayTypeConstants.scheduledOff,
            durationMinutes: 600,
            normalHours: 8,
          ),
          600,
        );
      });

      test('calculateHourlyOvertimeMinutes 休假日默认应上班0：8h工时加班0', () {
        final normal = h.module.getRequiredHours(
          workDayType: WorkDayTypeConstants.publicHoliday,
          hours: null,
        );
        expect(normal, 0.0);
        expect(
          h.module.calculateHourlyOvertimeMinutes(
            workDayType: WorkDayTypeConstants.publicHoliday,
            durationMinutes: 480,
            normalHours: normal,
          ),
          0,
        );
      });

      test('calculateHourlyOvertimeMinutes 休假日默认应上班0：10h工时为2h加班', () {
        final normal = h.module.getRequiredHours(
          workDayType: WorkDayTypeConstants.publicHoliday,
          hours: null,
        );
        expect(
          h.module.calculateHourlyOvertimeMinutes(
            workDayType: WorkDayTypeConstants.publicHoliday,
            durationMinutes: 600,
            normalHours: normal,
          ),
          120,
        );
      });

      test('calculateHourlyOvertimeMinutes 例假日默认应上班0：8h工时加班0', () {
        final normal = h.module.getRequiredHours(
          workDayType: WorkDayTypeConstants.mandatoryOff,
          hours: null,
        );
        expect(normal, 0.0);
        expect(
          h.module.calculateHourlyOvertimeMinutes(
            workDayType: WorkDayTypeConstants.mandatoryOff,
            durationMinutes: 480,
            normalHours: normal,
          ),
          0,
        );
      });

      test('defaultWeekdayTypeMap 周六休、周日例', () {
        final map = h.module.defaultWeekdayTypeMap;
        expect(map[6], WorkDayTypeConstants.scheduledOff);
        expect(map[7], WorkDayTypeConstants.mandatoryOff);
      });
    });

    group('buildOvertimeOverview', () {
      testWidgets('按工作日类型分行汇总', (tester) async {
        final records = [
          WorkRecord(
            date: DateTime(2026, 5, 11),
            duration: 600,
            systemType: WorkSystemConstants.hourlyWage,
            workDayType: WorkDayTypeConstants.normalDay,
            overtimeDuration: 120,
            overtimeWage: 533.33,
          ),
          WorkRecord(
            date: TwTestHarness.saturday,
            duration: 360,
            systemType: WorkSystemConstants.hourlyWage,
            workDayType: WorkDayTypeConstants.scheduledOff,
            overtimeDuration: 360,
            overtimeWage: 1866.67,
          ),
        ];

        late List rows;
        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (context) {
                rows = h.module.buildOvertimeOverview(
                  context,
                  records: records,
                  systemType: WorkSystemConstants.hourlyWage,
                );
                return const SizedBox();
              },
            ),
          ),
        );

        expect(rows.length, 2);
        expect(rows[0].hours, 2.0);
        expect(rows[1].hours, 6.0);
      });
    });
  });

  group('TwDefaultSalaryItems', () {
    test('默认加项含选中标记', () {
      expect(TwDefaultSalaryItems.defaultAllowanceItems, isNotEmpty);
      final selected = TwDefaultSalaryItems.defaultAllowanceItems
          .where((item) => item['selected'] == true)
          .toList();
      expect(selected, isNotEmpty);
    });

    test('TwRegionModule 暴露默认加项', () {
      final module = TwRegionModule();
      expect(module.defaultAllowanceItems, isNotEmpty);
      expect(
        module.defaultAllowanceItems.first['name'],
        TwDefaultSalaryItems.defaultAllowanceItems.first['name'],
      );
    });
  });
}
