import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_note_app/db/pref_helper.dart';
import 'package:flutter_note_app/models/work_record.dart';
import 'package:flutter_note_app/region/ko/ko_fixed_overtime_config.dart';
import 'package:flutter_note_app/region/ko/ko_work_record_salary_snapshot.dart';
import 'package:flutter_note_app/region/ko/ko_labels.dart';
import 'package:flutter_note_app/region/ko/ko_overtime_rates.dart';
import 'package:flutter_note_app/region/ko/ko_region_module.dart';
import 'package:flutter_note_app/region/ko/ko_weekly_holiday_allowance_calculator.dart';
import 'package:flutter_note_app/region/ko/ko_weekly_holiday_allowance_config.dart';
import 'package:flutter_note_app/utils/work_day_type_constants.dart';
import 'package:flutter_note_app/utils/work_records_cache.dart';
import 'package:flutter_note_app/region/ko/ko_monthly_threshold_helper.dart';
import 'package:flutter_note_app/region/ko/ko_monthly_threshold_cycle_stats.dart';
import 'package:flutter_note_app/utils/salary_config.dart';
import 'package:flutter_note_app/utils/work_system_constants.dart';

/// 韩国区域测试：加班计算、用户场景、5人以下、周休津贴。
class KoTestHarness {
  static const scenarioRate = 239.0;
  static final weekStart = DateTime(2026, 5, 11);
  static final saturday = DateTime(2026, 5, 16);
  static final sunday = DateTime(2026, 5, 17);

  late KoRegionModule module;

  Future<void> init({bool fivePlus = true, bool fixedOvertime = false}) async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    WorkRecordsCache.instance.set([]);
    module = KoRegionModule();
    await module.initialize();
    if (fixedOvertime) {
      await KoFixedOvertimeConfig.save(
        enabled: true,
        payAmount: 500000,
        hours: 10,
      );
    }
    if (fivePlus) {
      await KoOvertimeRates.saveFiveOrMoreEmployees(true);
      await KoOvertimeRates.applyFivePlusDefaults();
    } else {
      await KoOvertimeRates.saveFiveOrMoreEmployees(false);
      await KoOvertimeRates.applyUnderFiveDefaults();
    }
    await module.refreshRuntimeSettings();
  }

  void clearCache() => WorkRecordsCache.instance.set([]);

  double totalWage(Map<String, dynamic> r) =>
      (r['normalWage'] as double) + (r['overtimeWage'] as double);

  Map<String, dynamic> scenarioHourly({
    required DateTime date,
    required double totalHours,
    double normalHours = 8,
    double lateNightHours = 0,
    int workDayType = WorkDayTypeConstants.normalDay,
  }) =>
      module.calculateHourlyWage(
        workDayType: workDayType,
        totalHours: totalHours,
        agreedHourlyWage: scenarioRate,
        normalHours: normalHours,
        lateNightHours: lateNightHours,
        date: date,
      );

  WorkRecord weekdayRecord({
    required DateTime date,
    required int durationMinutes,
    int? requiredHoursMinutes,
  }) =>
      WorkRecord(
        date: date,
        duration: durationMinutes,
        systemType: WorkSystemConstants.hourlyWage,
        workDayType: WorkDayTypeConstants.normalDay,
        requiredHours: requiredHoursMinutes,
      );

  WorkRecord scenarioCacheRecord({
    required DateTime date,
    required double hours,
    double normalHours = 8,
    int workDayType = WorkDayTypeConstants.normalDay,
  }) =>
      WorkRecord(
        date: date,
        duration: (hours * 60).round(),
        systemType: WorkSystemConstants.hourlyWage,
        workDayType: workDayType,
        requiredHours: (normalHours * 60).round(),
      );

  void seedWeekdayHours(double totalHours) {
    const days = 5;
    final minutesPerDay = ((totalHours / days) * 60).round();
    WorkRecordsCache.instance.set(
      List.generate(
        days,
        (i) => weekdayRecord(
          date: DateTime(2026, 5, 11 + i),
          durationMinutes: minutesPerDay,
        ),
      ),
    );
  }

  DateTime mon([int offset = 0]) => weekStart.add(Duration(days: offset));
}

void main() {
  final h = KoTestHarness();

  setUp(() async => h.init());
  tearDown(h.clearCache);

  group('KoRegionModule', () {
    group('平日 法定内 + 日8h', () {
      test('合同7h、总8h：普通加班1h×1.0，无延长劳动', () {
        final result = h.module.calculateMonthlyOvertime(
          workDayType: WorkDayTypeConstants.normalDay,
          totalHours: 8,
          hourlySalary: 1000,
          normalHours: 7,
        );

        expect(result['overtimeWage'], 1000.0);
        expect(result['overtimeWageFormula'], contains('× 1.0'));
        expect(result['overtimeWageFormula'], isNot(contains('× 1.5')));
      });

      test('应上班6h、总10h：法定内2h×1.0 + 法定外2h×1.5', () {
        final result = h.module.calculateMonthlyOvertime(
          workDayType: WorkDayTypeConstants.normalDay,
          totalHours: 10,
          hourlySalary: 1000,
          normalHours: 6,
        );

        expect(result['overtimeWage'], 5000.0);
        expect(result['overtimeWageFormula'], contains('× 1.0'));
        expect(result['overtimeWageFormula'], contains('× 1.5'));
      });

      test('应上班8h、总10h：全部×1.5', () {
        final result = h.module.calculateMonthlyOvertime(
          workDayType: WorkDayTypeConstants.normalDay,
          totalHours: 10,
          hourlySalary: 1000,
          normalHours: 8,
        );

        expect(result['overtimeWage'], 3000.0);
        expect(result['overtimeWageFormula'], isNot(contains('× 1.0')));
      });
    });

    group('应上班 > 8h', () {
      test('应上班10h、总10h：全部普通工资，无延长', () {
        final result = h.module.calculateHourlyWage(
          workDayType: WorkDayTypeConstants.normalDay,
          totalHours: 10,
          agreedHourlyWage: KoTestHarness.scenarioRate,
          normalHours: 10,
          date: h.mon(),
        );

        expect(result['normalWage'], 10 * KoTestHarness.scenarioRate);
        expect(result['overtimeWage'], 0.0);
      });

      test('应上班10h、总11h：10h普通 + 1h×1.5', () {
        final result = h.module.calculateHourlyWage(
          workDayType: WorkDayTypeConstants.normalDay,
          totalHours: 11,
          agreedHourlyWage: KoTestHarness.scenarioRate,
          normalHours: 10,
          date: h.mon(),
        );

        expect(result['normalWage'], 10 * KoTestHarness.scenarioRate);
        expect(result['overtimeWage'], KoTestHarness.scenarioRate * 1.5);
      });

      test('应上班10h、总12h：10h普通 + 2h×1.5', () {
        final result = h.module.calculateHourlyWage(
          workDayType: WorkDayTypeConstants.normalDay,
          totalHours: 12,
          agreedHourlyWage: KoTestHarness.scenarioRate,
          normalHours: 10,
          date: h.mon(),
        );

        expect(result['normalWage'], 10 * KoTestHarness.scenarioRate);
        expect(result['overtimeWage'], 2 * KoTestHarness.scenarioRate * 1.5);
      });

      test('应上班9h、总9h：全部普通工资', () {
        final result = h.module.calculateHourlyWage(
          workDayType: WorkDayTypeConstants.normalDay,
          totalHours: 9,
          agreedHourlyWage: KoTestHarness.scenarioRate,
          normalHours: 9,
          date: h.mon(),
        );

        expect(result['normalWage'], 9 * KoTestHarness.scenarioRate);
        expect(result['overtimeWage'], 0.0);
      });
    });

    group('应上班按日类型默认', () {
      test('getRequiredHours：平日 null→8，休息日 null→0', () {
        expect(
          h.module.getRequiredHours(
            workDayType: WorkDayTypeConstants.normalDay,
            hours: null,
          ),
          8.0,
        );
        expect(
          h.module.getRequiredHours(
            workDayType: WorkDayTypeConstants.scheduledOff,
            hours: null,
          ),
          0.0,
        );
        expect(
          h.module.getRequiredHours(
            workDayType: WorkDayTypeConstants.publicHoliday,
            hours: null,
          ),
          0.0,
        );
      });

      test('休息日 总5h、应上班默认0：加班时长5h', () {
        expect(
          h.module.calculateOvertimeHoursFromTotal(
            workDayType: WorkDayTypeConstants.scheduledOff,
            totalWorkHours: 5,
            normalHours: 0,
          ),
          5.0,
        );
        expect(
          h.module.calculateHourlyOvertimeMinutes(
            workDayType: WorkDayTypeConstants.scheduledOff,
            durationMinutes: 300,
            normalHours: 0,
          ),
          300,
        );
      });

      test('休息日 总9h、应上班4h：加班时长5h', () {
        expect(
          h.module.calculateOvertimeHoursFromTotal(
            workDayType: WorkDayTypeConstants.scheduledOff,
            totalWorkHours: 9,
            normalHours: 4,
          ),
          5.0,
        );
      });

      test('getRequiredHours 显式覆盖默认', () {
        expect(
          h.module.getRequiredHours(
            workDayType: WorkDayTypeConstants.scheduledOff,
            hours: 4,
          ),
          4.0,
        );
      });
    });

    group('平日 周40h', () {
      test('本周33h、周五8h：应上班满 8h 全普通', () {
        WorkRecordsCache.instance.set([
          ...List.generate(
            4,
            (i) => h.weekdayRecord(
              date: DateTime(2026, 5, 11 + i),
              durationMinutes: 8 * 60,
            ),
          ),
          h.weekdayRecord(
            date: DateTime(2026, 5, 15),
            durationMinutes: 60,
          ),
        ]);

        final result = h.module.calculateMonthlyOvertime(
          workDayType: WorkDayTypeConstants.normalDay,
          totalHours: 8,
          hourlySalary: 1000,
          normalHours: 8,
          date: DateTime(2026, 5, 15),
        );

        expect(result['overtimeWage'], 0.0);
      });

      test('本周33h、周五8h时薪：应上班满 8h 全普通', () {
        WorkRecordsCache.instance.set([
          ...List.generate(
            4,
            (i) => h.weekdayRecord(
              date: DateTime(2026, 5, 11 + i),
              durationMinutes: 8 * 60,
            ),
          ),
          h.weekdayRecord(
            date: DateTime(2026, 5, 15),
            durationMinutes: 60,
          ),
        ]);

        final result = h.module.calculateHourlyWage(
          workDayType: WorkDayTypeConstants.normalDay,
          totalHours: 8,
          agreedHourlyWage: 1000,
          normalHours: 8,
          date: DateTime(2026, 5, 15),
        );

        expect(result['normalWage'], 8000.0);
        expect(result['overtimeWage'], 0.0);
      });

      test('日8h超出与周40h超出不重复计两次', () {
        h.seedWeekdayHours(38);

        final result = h.module.calculateMonthlyOvertime(
          workDayType: WorkDayTypeConstants.normalDay,
          totalHours: 10,
          hourlySalary: 1000,
          normalHours: 8,
          date: DateTime(2026, 5, 15),
        );

        // 仅日超 8h 的 2h ×1.5；不因周池再叠一段（普通 8h 已锁定）
        expect(result['overtimeWage'], 3000.0);
      });

      test('周一至周四各10h + 周五8h：日延长不计入周池，周五无周延长', () {
        final cache = <WorkRecord>[];
        var sum = 0.0;
        for (var i = 0; i < 4; i++) {
          final d = DateTime(2026, 5, 11 + i);
          final r = h.module.calculateHourlyWage(
            workDayType: WorkDayTypeConstants.normalDay,
            totalHours: 10,
            agreedHourlyWage: KoTestHarness.scenarioRate,
            date: d,
          );
          sum += h.totalWage(r);
          cache.add(h.weekdayRecord(date: d, durationMinutes: 10 * 60));
          WorkRecordsCache.instance.set(List.from(cache));
        }
        final fri = h.module.calculateHourlyWage(
          workDayType: WorkDayTypeConstants.normalDay,
          totalHours: 8,
          agreedHourlyWage: KoTestHarness.scenarioRate,
          date: DateTime(2026, 5, 15),
        );
        sum += h.totalWage(fri);

        expect(fri['normalWage'], 8 * KoTestHarness.scenarioRate);
        expect(fri['overtimeWage'], 0.0);
        expect(sum, closeTo(12428.0, 0.01));
      });

      test('周一至周四各10h应上班10h + 周五10h应上班8h：周五8h普通+2h延长', () {
        final cache = <WorkRecord>[];
        for (var i = 0; i < 4; i++) {
          final d = DateTime(2026, 5, 11 + i);
          h.module.calculateHourlyWage(
            workDayType: WorkDayTypeConstants.normalDay,
            totalHours: 10,
            agreedHourlyWage: KoTestHarness.scenarioRate,
            normalHours: 10,
            date: d,
          );
          cache.add(h.weekdayRecord(
            date: d,
            durationMinutes: 10 * 60,
            requiredHoursMinutes: 600,
          ));
          WorkRecordsCache.instance.set(List.from(cache));
        }
        final fri = h.module.calculateHourlyWage(
          workDayType: WorkDayTypeConstants.normalDay,
          totalHours: 10,
          agreedHourlyWage: KoTestHarness.scenarioRate,
          normalHours: 8,
          date: DateTime(2026, 5, 15),
        );

        expect(fri['normalWage'], 8 * KoTestHarness.scenarioRate);
        expect(fri['overtimeWage'], closeTo(2 * KoTestHarness.scenarioRate * 1.5, 0.01));
      });
    });

    group('休息日 日8h + 周40h', () {
      test('本周20h、周六10h：法定内8h + 法定外2h', () {
        h.seedWeekdayHours(20);

        final result = h.module.calculateMonthlyOvertime(
          workDayType: WorkDayTypeConstants.scheduledOff,
          totalHours: 10,
          hourlySalary: 1000,
          date: KoTestHarness.saturday,
        );

        expect(result['overtimeWage'], 11000.0);
        expect(result['overtimeWageFormula'], contains('× 1.0'));
        expect(result['overtimeWageFormula'], contains('× 1.5'));
      });

      test('本周40h、周六8h：全部×1.5', () {
        h.seedWeekdayHours(40);

        final result = h.module.calculateMonthlyOvertime(
          workDayType: WorkDayTypeConstants.scheduledOff,
          totalHours: 8,
          hourlySalary: 1000,
          date: KoTestHarness.saturday,
        );

        expect(result['overtimeWage'], 12000.0);
        expect(result['overtimeWageFormula'], isNot(contains('× 1.0')));
      });

      test('本周38h、周六6h：2h×1.0 + 4h×1.5', () {
        h.seedWeekdayHours(38);

        final result = h.module.calculateMonthlyOvertime(
          workDayType: WorkDayTypeConstants.scheduledOff,
          totalHours: 6,
          hourlySalary: 1000,
          date: KoTestHarness.saturday,
        );

        expect(result['overtimeWage'], 8000.0);
      });

      test('不同工作不占用同一周40h池：按 jobId 隔离', () {
        WorkRecordsCache.instance.set([
          ...List.generate(
            5,
            (i) => WorkRecord(
              date: DateTime(2026, 5, 11 + i),
              duration: 8 * 60,
              systemType: WorkSystemConstants.hourlyWage,
              workDayType: WorkDayTypeConstants.normalDay,
              jobname: 'A旧名',
              jobId: 'job-a',
            ),
          ),
        ]);

        final forB = h.module.calculateMonthlyOvertime(
          workDayType: WorkDayTypeConstants.scheduledOff,
          totalHours: 8,
          hourlySalary: 1000,
          date: KoTestHarness.saturday,
          jobId: 'job-b',
          jobName: 'B店',
        );
        expect(forB['overtimeWage'], 8000.0);
        expect(forB['overtimeWageFormula'], contains('× 1.0'));
        expect(forB['overtimeWageFormula'], isNot(contains('× 1.5')));

        // A 改名后仍靠 jobId 命中同一池
        final forA = h.module.calculateMonthlyOvertime(
          workDayType: WorkDayTypeConstants.scheduledOff,
          totalHours: 8,
          hourlySalary: 1000,
          date: KoTestHarness.saturday,
          jobId: 'job-a',
          jobName: 'A新名',
        );
        expect(forA['overtimeWage'], 12000.0);
        expect(forA['overtimeWageFormula'], isNot(contains('× 1.0')));
      });

      test('编辑中换工作：池跟随显式 jobId，而非旧 record.jobId', () {
        WorkRecordsCache.instance.set([
          ...List.generate(
            5,
            (i) => WorkRecord(
              date: DateTime(2026, 5, 11 + i),
              duration: 8 * 60,
              systemType: WorkSystemConstants.hourlyWage,
              workDayType: WorkDayTypeConstants.normalDay,
              jobname: 'A店',
              jobId: 'job-a',
            ),
          ),
        ]);
        final editingB = WorkRecord(
          id: 'sat-edit',
          date: KoTestHarness.saturday,
          duration: 8 * 60,
          systemType: WorkSystemConstants.hourlyWage,
          workDayType: WorkDayTypeConstants.scheduledOff,
          jobname: 'A店',
          jobId: 'job-a',
        );

        // 用户把该条改到 B：应看 B 的空池，而不是沿用 A 的 40h
        final result = h.module.calculateMonthlyOvertime(
          workDayType: WorkDayTypeConstants.scheduledOff,
          totalHours: 8,
          hourlySalary: 1000,
          date: KoTestHarness.saturday,
          record: editingB,
          jobId: 'job-b',
          jobName: 'B店',
        );
        expect(result['overtimeWage'], 8000.0);
        expect(result['overtimeWageFormula'], contains('× 1.0'));
      });
    });

    group('公休日 vs 休息日', () {
      test('公休日8h：全部×1.5（假日两段式前段）', () {
        final holiday = h.module.calculateMonthlyOvertime(
          workDayType: WorkDayTypeConstants.publicHoliday,
          totalHours: 8,
          hourlySalary: 1000,
          date: KoTestHarness.saturday,
        );

        expect(holiday['overtimeWage'], 12000.0);
        expect(holiday['overtimeWageFormula'], contains('× 1.5'));
      });

      test('休息日本周空、8h：全部×1.0', () {
        final scheduled = h.module.calculateMonthlyOvertime(
          workDayType: WorkDayTypeConstants.scheduledOff,
          totalHours: 8,
          hourlySalary: 1000,
          date: KoTestHarness.saturday,
        );

        expect(scheduled['overtimeWage'], 8000.0);
        expect(scheduled['overtimeWageFormula'], contains('× 1.0'));
        expect(scheduled['overtimeWageFormula'], isNot(contains('× 1.5')));
      });

      test('公休日超8h：前8h×1.5 + 超出×2.0', () {
        final result = h.module.calculateMonthlyOvertime(
          workDayType: WorkDayTypeConstants.publicHoliday,
          totalHours: 10,
          hourlySalary: 1000,
          date: KoTestHarness.saturday,
        );

        expect(result['overtimeWage'], 16000.0);
        expect(result['overtimeWageFormula'], contains('× 1.5'));
        expect(result['overtimeWageFormula'], contains('× 2.0'));
      });

      test('周休日8h：与公休日相同，全部×1.5', () {
        final mandatory = h.module.calculateMonthlyOvertime(
          workDayType: WorkDayTypeConstants.mandatoryOff,
          totalHours: 8,
          hourlySalary: 1000,
          date: KoTestHarness.sunday,
        );

        expect(mandatory['overtimeWage'], 12000.0);
        expect(mandatory['overtimeWageFormula'], contains('× 1.5'));
        expect(mandatory['overtimeWageFormula'], isNot(contains('× 1.0')));
      });

      test('周休日超8h：与公休日相同，前8h×1.5 + 超出×2.0', () {
        final result = h.module.calculateMonthlyOvertime(
          workDayType: WorkDayTypeConstants.mandatoryOff,
          totalHours: 10,
          hourlySalary: 1000,
          date: KoTestHarness.sunday,
        );

        expect(result['overtimeWage'], 16000.0);
        expect(result['overtimeWageFormula'], contains('× 1.5'));
        expect(result['overtimeWageFormula'], contains('× 2.0'));
      });

      test('周休日不受周40h池影响：本周40h、周日8h仍全部×1.5', () {
        h.seedWeekdayHours(40);

        final result = h.module.calculateMonthlyOvertime(
          workDayType: WorkDayTypeConstants.mandatoryOff,
          totalHours: 8,
          hourlySalary: 1000,
          date: KoTestHarness.sunday,
        );

        expect(result['overtimeWage'], 12000.0);
        expect(result['overtimeWageFormula'], isNot(contains('× 1.0')));
      });
    });

    group('时薪制 休息日', () {
      test('本周20h、周六10h：全部在加班费字段（8h×1.0 + 2h×1.5）', () {
        h.seedWeekdayHours(20);

        final result = h.module.calculateHourlyWage(
          workDayType: WorkDayTypeConstants.scheduledOff,
          totalHours: 10,
          agreedHourlyWage: 1000,
          date: KoTestHarness.saturday,
        );

        expect(result['normalWage'], 0.0);
        expect(result['overtimeWage'], 11000.0);
        expect(result['overtimeWageFormula'], contains('× 1.0'));
        expect(result['overtimeWageFormula'], contains('× 1.5'));
      });
    });

    group('buildOvertimeOverview', () {
      testWidgets('平日应上班6h、加班4h：소정초과2h + 연장2h', (tester) async {
        final record = WorkRecord(
          date: DateTime(2026, 5, 11),
          duration: 600,
          systemType: WorkSystemConstants.monthlySalaryOvertimeOnly,
          workDayType: WorkDayTypeConstants.normalDay,
          overtimeDuration: 240,
          overtimeWage: 5000,
          hourlyWage: 1000,
          overtimeHourlyWage: 1000,
          requiredHours: 360,
        );

        late List rows;
        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (context) {
                rows = h.module.buildOvertimeOverview(
                  context,
                  records: [record],
                  systemType: WorkSystemConstants.monthlySalaryOvertimeOnly,
                );
                return const SizedBox();
              },
            ),
          ),
        );

        expect(rows.length, 2);
        expect(rows[0].label, KoLabels.overtimeGeneralOvertime);
        expect(rows[0].hours, 2.0);
        expect(rows[0].income, 2000.0);
        expect(rows[1].label, KoLabels.overtimeExtended);
        expect(rows[1].hours, 2.0);
        expect(rows[1].income, 3000.0);
      });

      testWidgets('公休日10h：휴일8h内 + 8h超 分行', (tester) async {
        final record = WorkRecord(
          date: KoTestHarness.saturday,
          duration: 600,
          systemType: WorkSystemConstants.hourlyWage,
          workDayType: WorkDayTypeConstants.publicHoliday,
          overtimeDuration: 600,
          overtimeWage: 16000,
          hourlyWage: 1000,
          overtimeHourlyWage: 1000,
        );

        late List rows;
        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (context) {
                rows = h.module.buildOvertimeOverview(
                  context,
                  records: [record],
                  systemType: WorkSystemConstants.hourlyWage,
                );
                return const SizedBox();
              },
            ),
          ),
        );

        final withinRow = rows.firstWhere(
          (r) => r.label == KoLabels.overtimeHolidayWithin8h,
        );
        expect(withinRow.hours, 8.0);
        expect(withinRow.income, 12000.0);
        final overRow = rows.firstWhere(
          (r) => r.label == KoLabels.overtimeHolidayOver8h,
        );
        expect(overRow.hours, 2.0);
        expect(overRow.income, 4000.0);
      });

      testWidgets('휴무일10h：소정초과8h + 연장2h', (tester) async {
        h.seedWeekdayHours(20);
        final record = WorkRecord(
          date: KoTestHarness.saturday,
          duration: 600,
          systemType: WorkSystemConstants.hourlyWage,
          workDayType: WorkDayTypeConstants.scheduledOff,
          overtimeDuration: 600,
          overtimeWage: 11000,
          hourlyWage: 1000,
          overtimeHourlyWage: 1000,
        );

        late List rows;
        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (context) {
                rows = h.module.buildOvertimeOverview(
                  context,
                  records: [record],
                  systemType: WorkSystemConstants.hourlyWage,
                );
                return const SizedBox();
              },
            ),
          ),
        );

        expect(rows[0].hours, 8.0);
        expect(rows[0].income, 8000.0);
        expect(rows[1].hours, 2.0);
        expect(rows[1].income, 3000.0);
      });
    });

    group('5人以下企业', () {
      setUp(() async => h.init(fivePlus: false));

      test('平日超应上班：仅×1.0，无1.5', () {
        final result = h.module.calculateMonthlyOvertime(
          workDayType: WorkDayTypeConstants.normalDay,
          totalHours: 10,
          hourlySalary: 1000,
          normalHours: 8,
          lateNightHours: 2,
        );

        expect(result['overtimeWage'], 2000.0);
        expect(result['overtimeWageFormula'], contains('× 1.0'));
        expect(result['overtimeWageFormula'], isNot(contains('× 1.5')));
        expect(result['lateNightWage'], 0.0);
      });

      test('公休日8h：全部×1.0', () {
        final result = h.module.calculateMonthlyOvertime(
          workDayType: WorkDayTypeConstants.publicHoliday,
          totalHours: 8,
          hourlySalary: 1000,
          lateNightHours: 3,
        );

        expect(result['overtimeWage'], 8000.0);
        expect(result['overtimeWageFormula'], isNot(contains('× 1.5')));
        expect(result['lateNightWage'], 0.0);
      });

      test('休息日本周40h、周六8h：仍全部×1.0', () {
        h.seedWeekdayHours(40);

        final result = h.module.calculateMonthlyOvertime(
          workDayType: WorkDayTypeConstants.scheduledOff,
          totalHours: 8,
          hourlySalary: 1000,
          date: KoTestHarness.saturday,
        );

        expect(result['overtimeWage'], 8000.0);
        expect(result['overtimeWageFormula'], isNot(contains('× 1.5')));
      });

      test('录入页公式说明与5人以上相同结构、费率为1.0', () async {
        final rates = await KoOvertimeRates.load();
        expect(
          h.module.getMonthlyOvertimeRuleDescription(
            _FakeBuildContext(),
            WorkDayTypeConstants.normalDay,
          ),
          KoLabels.formulaWeekday(rates),
        );
        expect(rates.overtimeRate, 1.0);
        expect(rates.nightWork, 0.0);
      });

      testWidgets('buildOvertimeOverview 无 lateNightWage 时不估算夜间加给',
          (tester) async {
        final record = WorkRecord(
          date: DateTime(2026, 5, 11),
          duration: 600,
          systemType: WorkSystemConstants.monthlySalaryOvertimeOnly,
          workDayType: WorkDayTypeConstants.normalDay,
          overtimeDuration: 120,
          overtimeWage: 2000,
          hourlyWage: 1000,
          overtimeHourlyWage: 1000,
          lateNightDuration: 120,
        );

        late List rows;
        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (context) {
                rows = h.module.buildOvertimeOverview(
                  context,
                  records: [record],
                  systemType: WorkSystemConstants.monthlySalaryOvertimeOnly,
                );
                return const SizedBox();
              },
            ),
          ),
        );

        expect(rows.length, 2);
        final extendedRow =
            rows.firstWhere((r) => r.label == KoLabels.overtimeExtended);
        expect(extendedRow.hours, 2.0);
        expect(extendedRow.income, 2000.0);
        final nightRow =
            rows.firstWhere((r) => r.label == KoLabels.overtimeNightWork);
        expect(nightRow.hours, 2.0);
        expect(nightRow.income, 0.0);
      });
    });

    group('用户场景 5人以上（时薪239）', () {
      group('1-5 平日', () {
        test('1 周一8h', () {
          expect(h.totalWage(h.scenarioHourly(date: h.mon(), totalHours: 8)),
              1912.0);
        });

        test('2 周一10h', () {
          expect(h.totalWage(h.scenarioHourly(date: h.mon(), totalHours: 10)),
              2629.0);
        });

        test('3 合同7h 周一8h', () {
          expect(
            h.totalWage(
              h.scenarioHourly(date: h.mon(), totalHours: 8, normalHours: 7),
            ),
            1912.0,
          );
        });

        test('4 合同7h 周一9h', () {
          expect(
            h.totalWage(
              h.scenarioHourly(date: h.mon(), totalHours: 9, normalHours: 7),
            ),
            2270.5,
          );
        });

        test('5 周一到周五各8h', () {
          var sum = 0.0;
          final cache = <WorkRecord>[];
          for (var i = 0; i < 5; i++) {
            final d = h.mon(i);
            sum += h.totalWage(h.scenarioHourly(date: d, totalHours: 8));
            cache.add(h.scenarioCacheRecord(date: d, hours: 8));
            WorkRecordsCache.instance.set(List.from(cache));
          }
          expect(sum, 9560.0);
        });
      });

      group('6-9 周40h', () {
        test('6 周一至周四各10h + 周五8h', () {
          final cache = <WorkRecord>[];
          var sum = 0.0;
          for (var i = 0; i < 4; i++) {
            final d = h.mon(i);
            sum += h.totalWage(h.scenarioHourly(date: d, totalHours: 10));
            cache.add(h.scenarioCacheRecord(date: d, hours: 10));
            WorkRecordsCache.instance.set(List.from(cache));
          }
          sum += h.totalWage(h.scenarioHourly(date: h.mon(4), totalHours: 8));
          expect(sum, closeTo(12428.0, 0.01));
        });

        test('7 周一至周五各7h + 周六5h', () {
          final cache = <WorkRecord>[];
          var sum = 0.0;
          for (var i = 0; i < 5; i++) {
            final d = h.mon(i);
            sum += h.totalWage(
              h.scenarioHourly(date: d, totalHours: 7, normalHours: 7),
            );
            cache.add(
              h.scenarioCacheRecord(date: d, hours: 7, normalHours: 7),
            );
            WorkRecordsCache.instance.set(List.from(cache));
          }
          sum += h.totalWage(
            h.scenarioHourly(
              date: h.mon(5),
              totalHours: 5,
              workDayType: WorkDayTypeConstants.scheduledOff,
            ),
          );
          expect(sum, closeTo(9560.0, 0.01));
        });

        test('8 周一至周五各7h + 周六8h', () {
          final cache = <WorkRecord>[];
          var sum = 0.0;
          for (var i = 0; i < 5; i++) {
            final d = h.mon(i);
            sum += h.totalWage(
              h.scenarioHourly(date: d, totalHours: 7, normalHours: 7),
            );
            cache.add(
              h.scenarioCacheRecord(date: d, hours: 7, normalHours: 7),
            );
            WorkRecordsCache.instance.set(List.from(cache));
          }
          sum += h.totalWage(
            h.scenarioHourly(
              date: h.mon(5),
              totalHours: 8,
              workDayType: WorkDayTypeConstants.scheduledOff,
            ),
          );
          expect(sum, closeTo(10635.5, 0.01));
        });

        test('9 周一至周五各6h + 周六10h', () {
          final cache = <WorkRecord>[];
          var sum = 0.0;
          for (var i = 0; i < 5; i++) {
            final d = h.mon(i);
            sum += h.totalWage(
              h.scenarioHourly(date: d, totalHours: 6, normalHours: 6),
            );
            cache.add(
              h.scenarioCacheRecord(date: d, hours: 6, normalHours: 6),
            );
            WorkRecordsCache.instance.set(List.from(cache));
          }
          sum += h.totalWage(
            h.scenarioHourly(
              date: h.mon(5),
              totalHours: 10,
              workDayType: WorkDayTypeConstants.scheduledOff,
            ),
          );
          expect(sum, closeTo(9799.0, 0.01));
        });
      });

      group('10-11 夜间平日', () {
        test('10 周一8h全夜间', () {
          expect(
            h.totalWage(
              h.scenarioHourly(
                date: h.mon(),
                totalHours: 8,
                lateNightHours: 8,
              ),
            ),
            closeTo(2868.0, 0.01),
          );
        });

        test('11 周一10h 分段夜间', () {
          final r = h.scenarioHourly(
            date: h.mon(),
            totalHours: 10,
            lateNightHours: 6,
          );
          expect(h.totalWage(r), closeTo(3346.0, 0.01));
        });
      });

      group('12-18 公休/周休', () {
        test('12 公休日8h', () {
          expect(
            h.totalWage(
              h.scenarioHourly(
                date: h.mon(),
                totalHours: 8,
                workDayType: WorkDayTypeConstants.publicHoliday,
              ),
            ),
            2868.0,
          );
        });

        test('13 公休日10h', () {
          expect(
            h.totalWage(
              h.scenarioHourly(
                date: h.mon(),
                totalHours: 10,
                workDayType: WorkDayTypeConstants.publicHoliday,
              ),
            ),
            3824.0,
          );
        });

        test('14 公休日8h全夜间', () {
          expect(
            h.totalWage(
              h.scenarioHourly(
                date: h.mon(),
                totalHours: 8,
                lateNightHours: 8,
                workDayType: WorkDayTypeConstants.publicHoliday,
              ),
            ),
            3824.0,
          );
        });

        test('15 公休日10h 分段夜间', () {
          final r = h.scenarioHourly(
            date: h.mon(),
            totalHours: 10,
            lateNightHours: 8,
            workDayType: WorkDayTypeConstants.publicHoliday,
          );
          expect(h.totalWage(r), closeTo(4780.0, 0.01));
        });

        test('16 周日8h', () {
          expect(
            h.totalWage(
              h.scenarioHourly(
                date: h.mon(6),
                totalHours: 8,
                workDayType: WorkDayTypeConstants.mandatoryOff,
              ),
            ),
            2868.0,
          );
        });

        test('17 周日10h', () {
          expect(
            h.totalWage(
              h.scenarioHourly(
                date: h.mon(6),
                totalHours: 10,
                workDayType: WorkDayTypeConstants.mandatoryOff,
              ),
            ),
            3824.0,
          );
        });

        test('18 周日8h全夜间', () {
          expect(
            h.totalWage(
              h.scenarioHourly(
                date: h.mon(6),
                totalHours: 8,
                lateNightHours: 8,
                workDayType: WorkDayTypeConstants.mandatoryOff,
              ),
            ),
            3824.0,
          );
        });
      });

      group('19-20', () {
        test('19 周一至周五各8h + 周六8h', () {
          final cache = <WorkRecord>[];
          var sum = 0.0;
          for (var i = 0; i < 5; i++) {
            final d = h.mon(i);
            sum += h.totalWage(h.scenarioHourly(date: d, totalHours: 8));
            cache.add(h.scenarioCacheRecord(date: d, hours: 8));
            WorkRecordsCache.instance.set(List.from(cache));
          }
          sum += h.totalWage(
            h.scenarioHourly(
              date: h.mon(5),
              totalHours: 8,
              workDayType: WorkDayTypeConstants.scheduledOff,
            ),
          );
          expect(sum, closeTo(12428.0, 0.01));
        });

        test('20 5人以下 周一10h', () async {
          await KoOvertimeRates.saveFiveOrMoreEmployees(false);
          await KoOvertimeRates.applyUnderFiveDefaults();
          await h.module.refreshRuntimeSettings();
          expect(
            h.totalWage(h.scenarioHourly(date: h.mon(), totalHours: 10)),
            2390.0,
          );
        });
      });
    });

    group('用户场景 5人以下（时薪239）', () {
      setUp(() async => h.init(fivePlus: false));

      group('默认无加成 1-8', () {
        test('1 周一10h', () {
          expect(
            h.totalWage(h.scenarioHourly(date: h.mon(), totalHours: 10)),
            2390.0,
          );
        });

        test('2 周一8h全夜间', () {
          expect(
            h.totalWage(
              h.scenarioHourly(
                date: h.mon(),
                totalHours: 8,
                lateNightHours: 8,
              ),
            ),
            1912.0,
          );
        });

        test('3 公休日8h', () {
          expect(
            h.totalWage(
              h.scenarioHourly(
                date: h.mon(),
                totalHours: 8,
                workDayType: WorkDayTypeConstants.publicHoliday,
              ),
            ),
            1912.0,
          );
        });

        test('4 公休日10h', () {
          expect(
            h.totalWage(
              h.scenarioHourly(
                date: h.mon(),
                totalHours: 10,
                workDayType: WorkDayTypeConstants.publicHoliday,
              ),
            ),
            2390.0,
          );
        });

        test('5 公休日10h 分段夜间', () {
          expect(
            h.totalWage(
              h.scenarioHourly(
                date: h.mon(),
                totalHours: 10,
                lateNightHours: 8,
                workDayType: WorkDayTypeConstants.publicHoliday,
              ),
            ),
            2390.0,
          );
        });

        test('6 周一至周四各10h + 周五8h', () {
          final cache = <WorkRecord>[];
          var sum = 0.0;
          for (var i = 0; i < 4; i++) {
            final d = h.mon(i);
            sum += h.totalWage(h.scenarioHourly(date: d, totalHours: 10));
            cache.add(h.scenarioCacheRecord(date: d, hours: 10));
            WorkRecordsCache.instance.set(List.from(cache));
          }
          sum += h.totalWage(h.scenarioHourly(date: h.mon(4), totalHours: 8));
          expect(sum, closeTo(11472.0, 0.01));
        });

        test('7 周一至周五各8h + 周六8h', () {
          final cache = <WorkRecord>[];
          var sum = 0.0;
          for (var i = 0; i < 5; i++) {
            final d = h.mon(i);
            sum += h.totalWage(h.scenarioHourly(date: d, totalHours: 8));
            cache.add(h.scenarioCacheRecord(date: d, hours: 8));
            WorkRecordsCache.instance.set(List.from(cache));
          }
          sum += h.totalWage(
            h.scenarioHourly(
              date: h.mon(5),
              totalHours: 8,
              workDayType: WorkDayTypeConstants.scheduledOff,
            ),
          );
          expect(sum, closeTo(11472.0, 0.01));
        });

        test('8 周一10h 分段夜间', () {
          expect(
            h.totalWage(
              h.scenarioHourly(
                date: h.mon(),
                totalHours: 10,
                lateNightHours: 6,
              ),
            ),
            2390.0,
          );
        });
      });

      group('合同覆盖法律 9-10', () {
        test('9 周一10h 合同연장1.5', () async {
          await KoOvertimeRates.saveOvertimeRate(1.5);
          await h.module.refreshRuntimeSettings();
          expect(
            h.totalWage(h.scenarioHourly(date: h.mon(), totalHours: 10)),
            2629.0,
          );
        });

        test('10 周一8h全夜间 合同야간+0.5', () async {
          await KoOvertimeRates.saveNightWork(0.5);
          await h.module.refreshRuntimeSettings();
          expect(
            h.totalWage(
              h.scenarioHourly(
                date: h.mon(),
                totalHours: 8,
                lateNightHours: 8,
              ),
            ),
            2868.0,
          );
        });
      });
    });

    group('时薪工作加班费率', () {
      test('fromMap 不把无费率工作当成默认费率', () {
        expect(
          KoOvertimeRates.fromMap({
            'id': 'x',
            'name': '카페',
            'agreedHourlyWage': 10000.0,
          }),
          isNull,
        );
        expect(
          KoOvertimeRates.fromMap(KoOvertimeRates.legalDefaults.toMap()),
          isNotNull,
        );
      });

      test('两份工作各自费率互不影响', () async {
        await PrefHelper().saveHourlyWageJobs([
          {
            'id': 'job-a',
            'name': 'A',
            'agreedHourlyWage': 1000.0,
            ...KoOvertimeRates.legalDefaults.toJobFields(),
          },
          {
            'id': 'job-b',
            'name': 'B',
            'agreedHourlyWage': 1000.0,
            ...KoOvertimeRates.legalDefaults
                .copyWith(overtimeRate: 2.0)
                .toJobFields(),
          },
        ]);
        await h.module.refreshRuntimeSettings();

        final a = h.module.calculateHourlyWage(
          workDayType: WorkDayTypeConstants.normalDay,
          totalHours: 10,
          agreedHourlyWage: 1000,
          normalHours: 8,
          jobId: 'job-a',
        );
        final b = h.module.calculateHourlyWage(
          workDayType: WorkDayTypeConstants.normalDay,
          totalHours: 10,
          agreedHourlyWage: 1000,
          normalHours: 8,
          jobId: 'job-b',
        );
        expect(a['overtimeWage'], 3000.0);
        expect(b['overtimeWage'], 4000.0);
      });

      test('缺少 overtimeRates 时从全局补全', () async {
        await KoOvertimeRates.saveOvertimeRate(1.8);
        final migration = await h.module.ensureJobOvertimeRates([
          {
            'id': 'old',
            'name': 'Old',
            'agreedHourlyWage': 1000.0,
          },
        ]);
        expect(migration.changed, isTrue);
        expect(migration.jobs.single['overtimeRates'], isA<Map>());
        expect(
          KoOvertimeRates.fromJobMap(migration.jobs.single).overtimeRate,
          1.8,
        );
      });
    });
  });

  group('KoWeeklyHolidayAllowanceCalculator', () {
    Map<String, dynamic> hourlyJob({
      required String name,
      required double wage,
      bool enabled = true,
      int workDays = 5,
      double hoursPerWeek = 40,
    }) =>
        {
          'name': name,
          'agreedHourlyWage': wage,
          KoWeeklyHolidayAllowanceConfig.jobKeyEnabled: enabled,
          KoWeeklyHolidayAllowanceConfig.jobKeyWorkDays: workDays,
          KoWeeklyHolidayAllowanceConfig.jobKeyHours: hoursPerWeek,
        };

    final jobs = [
      hourlyJob(name: '카페', wage: 10000.0),
    ];

    WorkRecord dayRecord({
      required DateTime date,
      int durationMinutes = 8 * 60,
      String job = '카페',
    }) =>
        WorkRecord(
          date: date,
          duration: durationMinutes,
          systemType: WorkSystemConstants.hourlyWage,
          workDayType: WorkDayTypeConstants.normalDay,
          jobname: job,
          hourlyWage: 10000,
        );

    test('5日出勤：주휴수당 = 8h × 时薪', () {
      final records = List.generate(
        5,
        (i) => dayRecord(date: DateTime(2026, 5, 11 + i)),
      );

      final result = KoWeeklyHolidayAllowanceCalculator.calculateForCycle(
        periodRecords: records,
        hourlyJobs: jobs,
        cycleStart: DateTime(2026, 5, 11),
        cycleEnd: DateTime(2026, 5, 17),
      );

      expect(result.eligibleWeekCount, 1);
      expect(result.totalHours, 8.0);
      expect(result.totalIncome, 80000.0);
      expect(result.byJob.length, 1);
      expect(result.byJob.first.jobName, '카페');
    });

    test('仅4日出勤：不符合全勤，无津贴', () {
      final records = List.generate(
        4,
        (i) => dayRecord(date: DateTime(2026, 5, 11 + i)),
      );

      final result = KoWeeklyHolidayAllowanceCalculator.calculateForCycle(
        periodRecords: records,
        hourlyJobs: jobs,
        cycleStart: DateTime(2026, 5, 11),
        cycleEnd: DateTime(2026, 5, 17),
      );

      expect(result.totalIncome, 0.0);
      expect(result.eligibleWeekCount, 0);
    });

    test('所定工作日遇公休日无打卡：仍算出勤并给津贴', () {
      // 2026-05-04(一)～05-10(日)；05-05(二) 어린이날
      // 打卡：周一、三、四、五（缺周二公休）
      final records = [
        dayRecord(date: DateTime(2026, 5, 4)),
        dayRecord(date: DateTime(2026, 5, 6)),
        dayRecord(date: DateTime(2026, 5, 7)),
        dayRecord(date: DateTime(2026, 5, 8)),
      ];
      bool isHoliday(DateTime d) =>
          d.year == 2026 && d.month == 5 && d.day == 5;

      final withoutHoliday =
          KoWeeklyHolidayAllowanceCalculator.calculateForCycle(
        periodRecords: records,
        hourlyJobs: jobs,
        cycleStart: DateTime(2026, 5, 4),
        cycleEnd: DateTime(2026, 5, 10),
      );
      expect(withoutHoliday.eligibleWeekCount, 0);

      final withHoliday = KoWeeklyHolidayAllowanceCalculator.calculateForCycle(
        periodRecords: records,
        hourlyJobs: jobs,
        cycleStart: DateTime(2026, 5, 4),
        cycleEnd: DateTime(2026, 5, 10),
        isHoliday: isHoliday,
      );
      expect(withHoliday.eligibleWeekCount, 1);
      expect(withHoliday.totalIncome, 80000.0);

      final detail = KoWeeklyHolidayAllowanceCalculator.calculateJobDetail(
        periodRecords: records,
        hourlyJobs: jobs,
        cycleStart: DateTime(2026, 5, 4),
        cycleEnd: DateTime(2026, 5, 10),
        jobName: '카페',
        isHoliday: isHoliday,
      );
      expect(detail!.weeks.first.attendanceDays, 5);
    });

    test('公休日有打卡：不重复计入出勤', () {
      // 周一～周五都打卡，其中周二为公休
      final records = List.generate(
        5,
        (i) => dayRecord(date: DateTime(2026, 5, 4 + i)),
      );
      bool isHoliday(DateTime d) =>
          d.year == 2026 && d.month == 5 && d.day == 5;

      final detail = KoWeeklyHolidayAllowanceCalculator.calculateJobDetail(
        periodRecords: records,
        hourlyJobs: jobs,
        cycleStart: DateTime(2026, 5, 4),
        cycleEnd: DateTime(2026, 5, 10),
        jobName: '카페',
        isHoliday: isHoliday,
      );
      expect(detail!.weeks.first.attendanceDays, 5);
      expect(detail.totalIncome, 80000.0);
    });

    test('整周零实际出勤：不发（全靠公休补全或仅请假）', () {
      bool isHoliday(DateTime d) =>
          d.year == 2026 && d.month == 9 && d.day >= 14 && d.day <= 18;

      // 추석 连假 Mon~Fri 全公休；周一仅年假、无工时
      final leaveOnly = [
        WorkRecord(
          date: DateTime(2026, 9, 14),
          duration: 0,
          leaveDuration: 8 * 60,
          systemType: WorkSystemConstants.hourlyWage,
          workDayType: WorkDayTypeConstants.normalDay,
          jobname: '카페',
        ),
      ];

      final withLeave = KoWeeklyHolidayAllowanceCalculator.calculateForCycle(
        periodRecords: leaveOnly,
        hourlyJobs: jobs,
        cycleStart: DateTime(2026, 9, 14),
        cycleEnd: DateTime(2026, 9, 20),
        isHoliday: isHoliday,
      );
      expect(withLeave.eligibleWeekCount, 0);
      expect(withLeave.totalIncome, 0.0);

      final withHoliday = KoWeeklyHolidayAllowanceCalculator.calculateForCycle(
        periodRecords: const [],
        hourlyJobs: jobs,
        cycleStart: DateTime(2026, 9, 14),
        cycleEnd: DateTime(2026, 9, 20),
        isHoliday: isHoliday,
      );
      expect(withHoliday.eligibleWeekCount, 0);
    });

    test('每周所定工时 < 15：配置无效，无津贴', () {
      final shortWeekJobs = [
        hourlyJob(name: '카페', wage: 10000.0, hoursPerWeek: 10),
      ];
      final records = List.generate(
        5,
        (i) => dayRecord(date: DateTime(2026, 5, 11 + i)),
      );

      final result = KoWeeklyHolidayAllowanceCalculator.calculateForCycle(
        periodRecords: records,
        hourlyJobs: shortWeekJobs,
        cycleStart: DateTime(2026, 5, 11),
        cycleEnd: DateTime(2026, 5, 17),
      );

      expect(result.totalIncome, 0.0);
    });

    test('20h/5日：等效4h × 时薪', () {
      final partTimeJobs = [
        hourlyJob(name: '카페', wage: 10000.0, hoursPerWeek: 20),
      ];
      final records = List.generate(
        5,
        (i) => dayRecord(date: DateTime(2026, 5, 11 + i)),
      );

      final result = KoWeeklyHolidayAllowanceCalculator.calculateForCycle(
        periodRecords: records,
        hourlyJobs: partTimeJobs,
        cycleStart: DateTime(2026, 5, 11),
        cycleEnd: DateTime(2026, 5, 17),
      );

      expect(result.totalHours, 4.0);
      expect(result.totalIncome, 40000.0);
    });

    test('周期含两周且均全勤：计两次', () {
      final week1 = List.generate(
        5,
        (i) => dayRecord(date: DateTime(2026, 5, 4 + i)),
      );
      final week2 = List.generate(
        5,
        (i) => dayRecord(date: DateTime(2026, 5, 11 + i)),
      );

      final result = KoWeeklyHolidayAllowanceCalculator.calculateForCycle(
        periodRecords: [...week1, ...week2],
        hourlyJobs: jobs,
        cycleStart: DateTime(2026, 5, 1),
        cycleEnd: DateTime(2026, 5, 31),
      );

      expect(result.eligibleWeekCount, 2);
      expect(result.totalIncome, 160000.0);
    });

    test('所定5日但出勤6日：多出勤仍符合全勤', () {
      final records = [
        ...List.generate(
          6,
          (i) => dayRecord(date: DateTime(2026, 5, 11 + i)),
        ),
      ];

      final result = KoWeeklyHolidayAllowanceCalculator.calculateForCycle(
        periodRecords: records,
        hourlyJobs: jobs,
        cycleStart: DateTime(2026, 5, 11),
        cycleEnd: DateTime(2026, 5, 17),
      );

      expect(result.eligibleWeekCount, 1);
      expect(result.totalIncome, 80000.0);
    });

    test('多份工作：各自独立计算，不合并工时', () {
      final multiJobs = [
        hourlyJob(name: '카페', wage: 10000.0, workDays: 5, hoursPerWeek: 40),
        hourlyJob(name: '편의점', wage: 300.0, workDays: 3, hoursPerWeek: 18),
      ];
      final cafeRecords = List.generate(
        5,
        (i) => dayRecord(date: DateTime(2026, 5, 11 + i), job: '카페'),
      );
      final storeRecords = List.generate(
        3,
        (i) => dayRecord(
          date: DateTime(2026, 5, 11 + i),
          durationMinutes: 6 * 60,
          job: '편의점',
        ),
      );

      final result = KoWeeklyHolidayAllowanceCalculator.calculateForCycle(
        periodRecords: [...cafeRecords, ...storeRecords],
        hourlyJobs: multiJobs,
        cycleStart: DateTime(2026, 5, 11),
        cycleEnd: DateTime(2026, 5, 17),
      );

      expect(result.byJob.length, 2);
      expect(result.byJob[0].jobName, '카페');
      expect(result.byJob[0].income, 80000.0);
      expect(result.byJob[1].jobName, '편의점');
      expect(result.byJob[1].income, 6 * 300.0);
      expect(result.totalIncome, 80000.0 + 1800.0);
    });

    test('多份工作：A 缺勤 B 全勤，仅 B 有津贴', () {
      final multiJobs = [
        hourlyJob(name: '카페', wage: 10000.0),
        hourlyJob(name: '편의점', wage: 300.0, workDays: 3, hoursPerWeek: 18),
      ];
      final cafeRecords = List.generate(
        4,
        (i) => dayRecord(date: DateTime(2026, 5, 11 + i), job: '카페'),
      );
      final storeRecords = List.generate(
        3,
        (i) => dayRecord(date: DateTime(2026, 5, 11 + i), job: '편의점'),
      );

      final result = KoWeeklyHolidayAllowanceCalculator.calculateForCycle(
        periodRecords: [...cafeRecords, ...storeRecords],
        hourlyJobs: multiJobs,
        cycleStart: DateTime(2026, 5, 11),
        cycleEnd: DateTime(2026, 5, 17),
      );

      expect(result.byJob.length, 1);
      expect(result.byJob.first.jobName, '편의점');
      expect(result.totalIncome, 6 * 300.0);
    });

    test('calculateJobDetail 返回单工作周明细', () {
      final records = List.generate(
        5,
        (i) => dayRecord(date: DateTime(2026, 5, 11 + i)),
      );
      final detail = KoWeeklyHolidayAllowanceCalculator.calculateJobDetail(
        periodRecords: records,
        hourlyJobs: jobs,
        cycleStart: DateTime(2026, 5, 11),
        cycleEnd: DateTime(2026, 5, 17),
        jobName: '카페',
      );

      expect(detail, isNotNull);
      expect(detail!.weeks.length, 1);
      expect(detail.weeks.first.attendanceDays, 5);
      expect(detail.weeks.first.requiredDays, 5);
      expect(detail.totalIncome, 80000.0);
      expect(detail.perWeekAllowance, 80000.0);
    });

    test('按 jobId：改名后历史 jobname 不更新仍算同一工作', () {
      final jobsWithId = [
        {
          'id': 'job-cafe',
          'name': '新店名',
          'agreedHourlyWage': 10000.0,
          KoWeeklyHolidayAllowanceConfig.jobKeyEnabled: true,
          KoWeeklyHolidayAllowanceConfig.jobKeyWorkDays: 5,
          KoWeeklyHolidayAllowanceConfig.jobKeyHours: 40.0,
        },
      ];
      final records = List.generate(
        5,
        (i) => WorkRecord(
          date: DateTime(2026, 5, 11 + i),
          duration: 8 * 60,
          systemType: WorkSystemConstants.hourlyWage,
          workDayType: WorkDayTypeConstants.normalDay,
          jobname: '旧店名',
          jobId: 'job-cafe',
          hourlyWage: 10000,
        ),
      );

      final result = KoWeeklyHolidayAllowanceCalculator.calculateForCycle(
        periodRecords: records,
        hourlyJobs: jobsWithId,
        cycleStart: DateTime(2026, 5, 11),
        cycleEnd: DateTime(2026, 5, 17),
        jobIdFilter: 'job-cafe',
      );
      expect(result.eligibleWeekCount, 1);
      expect(result.totalIncome, 80000.0);
      expect(result.byJob.single.jobId, 'job-cafe');
      expect(result.byJob.single.jobName, '新店名');
    });

    group('用户场景（时薪239）', () {
      const rate = 239.0;

      KoWeeklyHolidayAllowanceCycleResult calc({
        required int workDays,
        required double hoursPerWeek,
        required List<WorkRecord> records,
      }) =>
          KoWeeklyHolidayAllowanceCalculator.calculateForCycle(
            periodRecords: records,
            hourlyJobs: [
              hourlyJob(
                name: '工作',
                wage: rate,
                workDays: workDays,
                hoursPerWeek: hoursPerWeek,
              ),
            ],
            cycleStart: DateTime(2026, 5, 11),
            cycleEnd: DateTime(2026, 5, 17),
            jobNameFilter: '工作',
          );

      WorkRecord workDay({
        required DateTime date,
        required int hours,
      }) =>
          WorkRecord(
            date: date,
            duration: hours * 60,
            systemType: WorkSystemConstants.hourlyWage,
            workDayType: WorkDayTypeConstants.normalDay,
            jobname: '工作',
            hourlyWage: rate,
          );

      test('1 满额40h全勤：8×239=1912', () {
        final records = List.generate(
          5,
          (i) => workDay(date: DateTime(2026, 5, 11 + i), hours: 8),
        );
        final r = calc(workDays: 5, hoursPerWeek: 40, records: records);
        expect(r.eligibleWeekCount, 1);
        expect(r.totalIncome, 1912.0);
      });

      test('2 所定30h全勤：30÷40×8×239=1434', () {
        final records = List.generate(
          5,
          (i) => workDay(date: DateTime(2026, 5, 11 + i), hours: 6),
        );
        final r = calc(workDays: 5, hoursPerWeek: 30, records: records);
        expect(r.eligibleWeekCount, 1);
        expect(r.totalIncome, closeTo(1434.0, 0.01));
      });

      test('3 所定15h全勤：15÷40×8×239=717', () {
        final records = List.generate(
          5,
          (i) => workDay(date: DateTime(2026, 5, 11 + i), hours: 3),
        );
        final r = calc(workDays: 5, hoursPerWeek: 15, records: records);
        expect(r.eligibleWeekCount, 1);
        expect(r.totalIncome, closeTo(717.0, 0.01));
      });

      test('4 所定14h全勤：低于15h门槛，津贴0', () {
        final records = [
          workDay(date: DateTime(2026, 5, 11), hours: 4),
          workDay(date: DateTime(2026, 5, 12), hours: 3),
          workDay(date: DateTime(2026, 5, 13), hours: 3),
          workDay(date: DateTime(2026, 5, 14), hours: 2),
          workDay(date: DateTime(2026, 5, 15), hours: 2),
        ];
        final r = calc(workDays: 5, hoursPerWeek: 14, records: records);
        expect(r.eligibleWeekCount, 0);
        expect(r.totalIncome, 0.0);
      });

      test('5 满40h但缺勤1天：津贴0', () {
        final records = List.generate(
          4,
          (i) => workDay(date: DateTime(2026, 5, 11 + i), hours: 10),
        );
        final r = calc(workDays: 5, hoursPerWeek: 40, records: records);
        expect(r.eligibleWeekCount, 0);
        expect(r.totalIncome, 0.0);
      });

      test('6 有加班仍按所定40h计：Mon-Thu10h+Fri8h，津贴1912', () {
        final records = [
          ...List.generate(
            4,
            (i) => workDay(date: DateTime(2026, 5, 11 + i), hours: 10),
          ),
          workDay(date: DateTime(2026, 5, 15), hours: 8),
        ];
        final r = calc(workDays: 5, hoursPerWeek: 40, records: records);
        expect(r.eligibleWeekCount, 1);
        expect(r.totalIncome, 1912.0);
      });
    });

    group('선택적 근로시간제 (mode 4)', () {
      setUp(() async => h.init());
      tearDown(h.clearCache);

      WorkRecord thresholdRecord({
        required DateTime date,
        required int durationMinutes,
        int workDayType = WorkDayTypeConstants.normalDay,
        int lateNightMinutes = 0,
      }) =>
          WorkRecord(
            date: date,
            duration: durationMinutes,
            systemType: WorkSystemConstants.monthlyThresholdOvertime,
            workDayType: workDayType,
            lateNightDuration: lateNightMinutes,
          );

      test('supportedWorkSystemTypes 含 mode 4', () {
        expect(
          h.module.supportedWorkSystemTypes,
          contains(WorkSystemConstants.monthlyThresholdOvertime),
        );
      });

      test('月加班时数 = 总工时 − 月规定工时', () {
        expect(
          KoMonthlyThresholdHelper.calculateOvertimeHours(
            totalWorkHours: 170,
            monthlyStandardHours: 160,
          ),
          10.0,
        );
        expect(
          KoMonthlyThresholdHelper.calculateOvertimeHours(
            totalWorkHours: 150,
            monthlyStandardHours: 160,
          ),
          0.0,
        );
      });

      test('纯平日超月规定：연장근로 1.5x', () {
        final records = [
          ...List.generate(
            20,
            (i) => thresholdRecord(
              date: DateTime(2026, 5, 1 + i),
              durationMinutes: 480,
            ),
          ),
          thresholdRecord(
            date: DateTime(2026, 5, 21),
            durationMinutes: 600,
          ),
        ];

        final result = h.module.calculateMonthlyThresholdOvertime(
          year: 2026,
          month: 5,
          overtimeHours: 10,
          hourlySalary: 10000,
          monthRecords: records,
          contractHours: 160,
        );

        expect(result['overtimeWage'], 150000.0);
        expect(result['bExtendedHours'], 10.0);
      });

      test('公休日10h + 月超10h：휴일加给与月结 연장 分行', () {
        final records = [
          thresholdRecord(
            date: DateTime(2026, 5, 5),
            durationMinutes: 600,
            workDayType: WorkDayTypeConstants.publicHoliday,
          ),
          ...List.generate(
            20,
            (i) => thresholdRecord(
              date: DateTime(2026, 5, 6 + i),
              durationMinutes: 480,
            ),
          ),
        ];

        final result = h.module.calculateMonthlyThresholdOvertime(
          year: 2026,
          month: 5,
          overtimeHours: 10,
          hourlySalary: 10000,
          monthRecords: records,
          contractHours: 160,
        );

        expect(result['bHolidayWithin8hHours'], 8.0);
        expect(result['bHolidayOver8hHours'], 2.0);
        expect(result['bExtendedHours'], 0.0);
        expect(result['overtimeWage'], greaterThan(0.0));
      });

      test('휴무일11h×2 + 月未超规定：无加给', () {
        final records = [
          ...List.generate(
            20,
            (i) => thresholdRecord(
              date: DateTime(2026, 5, 1 + i),
              durationMinutes: 480,
            ),
          ),
          thresholdRecord(
            date: DateTime(2026, 5, 21),
            durationMinutes: 90,
          ),
          thresholdRecord(
            date: DateTime(2026, 5, 9),
            durationMinutes: 660,
            workDayType: WorkDayTypeConstants.scheduledOff,
          ),
          thresholdRecord(
            date: DateTime(2026, 5, 23),
            durationMinutes: 660,
            workDayType: WorkDayTypeConstants.scheduledOff,
          ),
        ];

        final result = h.module.calculateMonthlyThresholdOvertime(
          year: 2026,
          month: 5,
          overtimeHours: 0,
          hourlySalary: 10000,
          monthRecords: records,
          contractHours: 184,
        );

        expect(result['bGeneralHours'], 0.0);
        expect(result['bExtendedHours'], 0.0);
        expect(result['bHolidayWithin8hHours'], 0.0);
        expect(result['overtimeWage'], 0.0);
      });

      test('휴무일22h + 月超22h：全部进月结 연장근로', () {
        final records = [
          ...List.generate(
            20,
            (i) => thresholdRecord(
              date: DateTime(2026, 5, 1 + i),
              durationMinutes: 480,
            ),
          ),
          thresholdRecord(
            date: DateTime(2026, 5, 9),
            durationMinutes: 660,
            workDayType: WorkDayTypeConstants.scheduledOff,
          ),
          thresholdRecord(
            date: DateTime(2026, 5, 23),
            durationMinutes: 660,
            workDayType: WorkDayTypeConstants.scheduledOff,
          ),
        ];

        final result = h.module.calculateMonthlyThresholdOvertime(
          year: 2026,
          month: 5,
          overtimeHours: 22,
          hourlySalary: 10000,
          monthRecords: records,
          contractHours: 160,
        );

        expect(result['bGeneralHours'], 0.0);
        expect(result['bExtendedHours'], 22.0);
        expect(result['overtimeWage'], 330000.0);
      });

      test('buildThresholdOvertimeOverview 隐藏空行', () {
        const stats = KoMonthlyThresholdCycleStats(
          totalWorkHours: 170,
          monthlyStandardHours: 160,
          overtimeHours: 10,
          overtimeIncome: 150000,
          bExtendedHours: 10,
          bExtendedPay: 150000,
        );

        final rows = h.module.buildThresholdOvertimeOverview(stats);
        expect(rows.length, 1);
        expect(rows.first.label, KoLabels.overtimeExtended);
      });

      test('calculateCycleStats 忽略其他制度记录', () {
        final records = [
          thresholdRecord(
            date: DateTime(2026, 5, 10),
            durationMinutes: 480,
          ),
          WorkRecord(
            date: DateTime(2026, 5, 11),
            duration: 600,
            systemType: WorkSystemConstants.fullTimeRecord,
          ),
        ];

        final stats = KoMonthlyThresholdHelper.calculateCycleStats(
          periodRecords: records,
          salaryConfig: {
            SalaryConfig.monthlyStandardHoursByMonth: {'2026-5': 8.0},
            SalaryConfig.hourlySalary: '10000',
          },
        );

        expect(stats.totalWorkHours, 8.0);
        expect(stats.overtimeHours, 0.0);
      });
    });

    group('고정연장근로', () {
      setUp(() async => h.init(fixedOvertime: true));
      tearDown(h.clearCache);

      test('Mode0：固定10h内 연장근로 割増0', () {
        final result = h.module.calculateMonthlyOvertime(
          workDayType: WorkDayTypeConstants.normalDay,
          totalHours: 18,
          hourlySalary: 10000,
          normalHours: 8,
          date: DateTime(2026, 5, 11),
        );

        expect(result['overtimeWage'], 0.0);
      });

      test('月累计池优先读 overtimeDuration', () {
        WorkRecordsCache.instance.set([
          WorkRecord(
            id: '1',
            date: DateTime(2026, 5, 10),
            duration: 8 * 60,
            systemType: WorkSystemConstants.monthlySalaryOvertimeOnly,
            workDayType: WorkDayTypeConstants.normalDay,
            overtimeDuration: 10 * 60,
            requiredHours: 8 * 60,
            fixedOvertimePay: 500000,
            fixedOvertimeHours: 10,
          ),
        ]);

        final result = h.module.calculateMonthlyOvertime(
          workDayType: WorkDayTypeConstants.normalDay,
          totalHours: 13,
          hourlySalary: 10000,
          normalHours: 8,
          date: DateTime(2026, 5, 11),
        );

        expect(result['overtimeWage'], 75000.0);
      });

      test('Mode0：月累计10h后本次5h 연장 전부割増', () {
        WorkRecordsCache.instance.set([
          WorkRecord(
            id: '1',
            date: DateTime(2026, 5, 10),
            duration: 18 * 60,
            systemType: WorkSystemConstants.monthlySalaryOvertimeOnly,
            workDayType: WorkDayTypeConstants.normalDay,
            overtimeDuration: 10 * 60,
            requiredHours: 8 * 60,
            fixedOvertimePay: 500000,
            fixedOvertimeHours: 10,
          ),
        ]);

        final result = h.module.calculateMonthlyOvertime(
          workDayType: WorkDayTypeConstants.normalDay,
          totalHours: 13,
          hourlySalary: 10000,
          normalHours: 8,
          date: DateTime(2026, 5, 11),
        );

        expect(result['overtimeWage'], 75000.0);
      });

      test('时薪制不适用固定연장', () {
        final monthly = h.module.calculateMonthlyOvertime(
          workDayType: WorkDayTypeConstants.normalDay,
          totalHours: 18,
          hourlySalary: 10000,
          normalHours: 8,
          date: DateTime(2026, 5, 11),
        );
        expect(monthly['overtimeWage'], 0.0);

        final hourly = h.module.calculateHourlyWage(
          workDayType: WorkDayTypeConstants.normalDay,
          totalHours: 18,
          agreedHourlyWage: 10000,
          normalHours: 8,
          date: DateTime(2026, 5, 11),
        );
        expect(hourly['overtimeWage'], 150000.0);
      });

      test('Mode4：固定10h内月结연장割増0', () {
        final records = [
          WorkRecord(
            date: DateTime(2026, 5, 10),
            duration: 240 * 60,
            systemType: WorkSystemConstants.monthlyThresholdOvertime,
            fixedOvertimePay: 500000,
            fixedOvertimeHours: 10,
          ),
        ];

        final result = h.module.calculateMonthlyThresholdOvertime(
          year: 2026,
          month: 5,
          overtimeHours: 8,
          hourlySalary: 10000,
          monthRecords: records,
          contractHours: 160,
        );

        expect(result['bExtendedHours'], 0.0);
        expect(result['bExtendedPay'], 0.0);
      });

      test('Mode4：月结연장14h固定10h仅付4h割増', () {
        final records = [
          WorkRecord(
            date: DateTime(2026, 5, 10),
            duration: 240 * 60,
            systemType: WorkSystemConstants.monthlyThresholdOvertime,
            fixedOvertimePay: 500000,
            fixedOvertimeHours: 10,
          ),
        ];

        final result = h.module.calculateMonthlyThresholdOvertime(
          year: 2026,
          month: 5,
          overtimeHours: 14,
          hourlySalary: 10000,
          monthRecords: records,
          contractHours: 160,
        );

        expect(result['bExtendedHours'], 4.0);
        expect(result['bExtendedPay'], 60000.0);
      });

      test('buildThresholdOvertimeOverview 含固定연장行', () {
        const stats = KoMonthlyThresholdCycleStats(
          totalWorkHours: 174,
          monthlyStandardHours: 160,
          overtimeHours: 14,
          overtimeIncome: 60000,
          bExtendedHours: 4,
          bExtendedPay: 60000,
          fixedOvertimePay: 500000,
          fixedOvertimeHours: 10,
        );

        final rows = h.module.buildThresholdOvertimeOverview(stats);
        expect(rows.first.label, KoLabels.fixedOvertimeAllowance);
        expect(rows.first.income, 500000);
      });

      test('displayOvertimeIncome 含固定연장手当', () {
        final income = KoWorkRecordSalarySnapshot.displayOvertimeIncome(
          periodRecords: const [],
          systemType: WorkSystemConstants.monthlySalaryOvertimeOnly,
          premiumOvertimeIncome: 75000,
          settingsFallback: const KoFixedOvertimeConfig(
            enabled: true,
            payAmount: 500000,
            hours: 10,
          ),
        );
        expect(income, 575000);
      });

      test('Mode2：固定10h后统计总览与首页加班收入一致', () {
        const hourly = 2392.0;
        const fixedPay = 500000.0;
        const fixedHours = 10.0;

        final daySpecs = <({DateTime date, double hours, int workDayType})>[
          (date: DateTime(2026, 5, 11), hours: 10, workDayType: WorkDayTypeConstants.normalDay),
          (date: DateTime(2026, 5, 12), hours: 7.5, workDayType: WorkDayTypeConstants.normalDay),
          (date: DateTime(2026, 5, 13), hours: 8, workDayType: WorkDayTypeConstants.normalDay),
          (date: DateTime(2026, 5, 14), hours: 10, workDayType: WorkDayTypeConstants.normalDay),
          (date: DateTime(2026, 5, 15), hours: 10, workDayType: WorkDayTypeConstants.normalDay),
          (date: DateTime(2026, 5, 16), hours: 8, workDayType: WorkDayTypeConstants.scheduledOff),
        ];

        final records = <WorkRecord>[];
        WorkRecordsCache.instance.set([]);

        for (var i = 0; i < daySpecs.length; i++) {
          final spec = daySpecs[i];
          final normalHours = spec.workDayType == WorkDayTypeConstants.normalDay
              ? 8.0
              : 0.0;
          final otHours = (spec.hours - normalHours).clamp(0.0, double.infinity);

          final result = h.module.calculateMonthlyOvertime(
            workDayType: spec.workDayType,
            totalHours: spec.hours,
            hourlySalary: hourly,
            normalHours: normalHours,
            date: spec.date,
          );

          final record = WorkRecord(
            id: '${i + 1}',
            date: spec.date,
            duration: (spec.hours * 60).round(),
            systemType: WorkSystemConstants.fullTimeRecord,
            workDayType: spec.workDayType,
            requiredHours: normalHours > 0 ? (normalHours * 60).round() : null,
            overtimeDuration: otHours > 0 ? (otHours * 60).round() : null,
            overtimeWage: result['overtimeWage'] as double?,
            hourlyWage: hourly,
            overtimeHourlyWage: hourly,
            fixedOvertimePay: fixedPay,
            fixedOvertimeHours: fixedHours,
          );
          records.add(record);
          WorkRecordsCache.instance.set(List.from(records));
        }

        var premiumIncome = 0.0;
        var overtimeHours = 0.0;
        for (final r in records) {
          premiumIncome += r.overtimeWage ?? 0.0;
          overtimeHours += (r.overtimeDuration ?? 0) / 60.0;
        }

        expect(overtimeHours, 14.0);
        expect(premiumIncome, closeTo(13754, 1));

        final displayIncome =
            KoWorkRecordSalarySnapshot.displayOvertimeIncome(
          periodRecords: records,
          systemType: WorkSystemConstants.fullTimeRecord,
          premiumOvertimeIncome: premiumIncome,
        );
        expect(displayIncome, closeTo(513754, 1));

        final rows = h.module.buildOvertimeOverview(
          _FakeBuildContext(),
          records: records,
          systemType: WorkSystemConstants.fullTimeRecord,
        );

        final overviewTotal =
            rows.fold<double>(0, (sum, row) => sum + row.income);
        expect(overviewTotal, closeTo(displayIncome, 1));

        final fixedRow = rows.firstWhere(
          (r) => r.label == KoLabels.fixedOvertimeAllowance,
        );
        expect(fixedRow.income, fixedPay);
        expect(fixedRow.hours, fixedHours);

        final generalRow = rows.firstWhere(
          (r) => r.label == KoLabels.overtimeGeneralOvertime,
        );
        expect(generalRow.hours, closeTo(0.5, 0.01));
        expect(generalRow.income, closeTo(1196, 1));

        final extendedRow = rows.firstWhere(
          (r) => r.label == KoLabels.overtimeExtended,
        );
        expect(extendedRow.hours, closeTo(13.5, 0.01));
        expect(extendedRow.income, closeTo(12558, 1));
      });
    });
  });
}

class _FakeBuildContext implements BuildContext {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}
