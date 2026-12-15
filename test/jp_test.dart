import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_note_app/db/pref_helper.dart';
import 'package:flutter_note_app/models/work_record.dart';
import 'package:flutter_note_app/region/jp/jp_default_salary_items.dart';
import 'package:flutter_note_app/region/jp/jp_fixed_overtime_config.dart';
import 'package:flutter_note_app/region/jp/jp_labels.dart';
import 'package:flutter_note_app/region/jp/jp_monthly_threshold_helper.dart';
import 'package:flutter_note_app/region/jp/jp_overtime_rates.dart';
import 'package:flutter_note_app/region/jp/jp_region_module.dart';
import 'package:flutter_note_app/region/jp/work_record_salary_snapshot.dart';
import 'package:flutter_note_app/utils/country_provider.dart';
import 'package:flutter_note_app/utils/work_day_type_constants.dart';
import 'package:flutter_note_app/utils/work_records_cache.dart';
import 'package:flutter_note_app/utils/work_system_constants.dart';

/// 日本区域测试：平日加班、周40h、固定残業、统计页、默认津贴项。
class JpTestHarness {
  static final saturday = DateTime(2026, 5, 16);
  static final sunday = DateTime(2026, 5, 17);

  late JpRegionModule module;

  Future<void> init({bool fixedOvertime = false}) async {
    TestWidgetsFlutterBinding.ensureInitialized();
    if (fixedOvertime) {
      SharedPreferences.setMockInitialValues({
        'jp_fixed_overtime_enabled': true,
        'jp_fixed_overtime_pay': 50000.0,
        'jp_fixed_overtime_hours': 10.0,
      });
      await CountryProvider.instance.commitCountrySelection(AppCountry.japan);
    } else {
      SharedPreferences.setMockInitialValues({});
    }
    WorkRecordsCache.instance.set([]);
    module = JpRegionModule();
    await module.initialize();
  }

  void clearCache() => WorkRecordsCache.instance.set([]);

  WorkRecord weekdayRecord({
    required DateTime date,
    required int durationMinutes,
  }) =>
      WorkRecord(
        date: date,
        duration: durationMinutes,
        systemType: WorkSystemConstants.hourlyWage,
        workDayType: WorkDayTypeConstants.normalDay,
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

  WorkRecord statutoryOtRecord({
    required String id,
    required DateTime date,
    required double statutoryOtHours,
    double normalHours = 8,
  }) =>
      WorkRecord(
        id: id,
        date: date,
        duration: ((normalHours + statutoryOtHours) * 60).round(),
        overtimeDuration: (statutoryOtHours * 60).round(),
        systemType: WorkSystemConstants.monthlySalaryOvertimeOnly,
        workDayType: WorkDayTypeConstants.normalDay,
        requiredHours: (normalHours * 60).round(),
      );

  Future<double> rowSum(
    WidgetTester tester,
    List<WorkRecord> records, {
    Locale locale = const Locale('ja'),
  }) async {
    late List rows;
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            rows = module.buildOvertimeOverview(
              context,
              records: records,
              systemType: WorkSystemConstants.monthlySalaryOvertimeOnly,
            );
            return const SizedBox();
          },
        ),
      ),
    );
    return rows.fold<double>(0, (s, r) => s + r.income);
  }

  Widget materialApp({
    required Locale locale,
    required Widget Function(BuildContext) builder,
  }) =>
      MaterialApp(
        locale: locale,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(builder: builder),
      );
}

void main() {
  final h = JpTestHarness();

  group('JpRegionModule', () {
    setUp(() async => h.init());
    tearDown(h.clearCache);

    group('平日 法定内残業', () {
      test('应上班6h、总10h：法定内2h×1.0 + 法定外2h×1.25', () {
        final result = h.module.calculateMonthlyOvertime(
          workDayType: WorkDayTypeConstants.normalDay,
          totalHours: 10,
          hourlySalary: 1000,
          normalHours: 6,
        );

        expect(result['overtimeWage'], 4500.0);
        expect(result['overtimeWageFormula'], contains('× 1.0'));
        expect(result['overtimeWageFormula'], contains('× 1.25'));
      });

      test('应上班6h、总8h：加班2h全部法定内×1.0', () {
        final result = h.module.calculateMonthlyOvertime(
          workDayType: WorkDayTypeConstants.normalDay,
          totalHours: 8,
          hourlySalary: 1000,
          normalHours: 6,
        );

        expect(result['overtimeWage'], 2000.0);
        expect(result['overtimeWageFormula'], isNot(contains('× 1.25')));
      });

      test('记加班 mode-0 无打卡：月60h池按 overtimeDuration 累计', () {
        final records = List.generate(
          30,
          (i) => WorkRecord(
            date: DateTime(2026, 5, 1 + i),
            duration: 120,
            systemType: WorkSystemConstants.monthlySalaryOvertimeOnly,
            workDayType: WorkDayTypeConstants.normalDay,
            overtimeDuration: 120,
            hourlyWage: 1000,
            overtimeHourlyWage: 1000,
          ),
        );
        WorkRecordsCache.instance.set(records);

        final result = h.module.calculateMonthlyOvertime(
          workDayType: WorkDayTypeConstants.normalDay,
          totalHours: 10,
          hourlySalary: 1000,
          normalHours: 8,
          date: DateTime(2026, 5, 31),
        );

        expect(result['overtimeWage'], 3000.0);
        expect(result['overtimeWageFormula'], contains('× 1.5'));
      });

      test('应上班8h、总10h：无法定内，全部×1.25', () {
        final result = h.module.calculateMonthlyOvertime(
          workDayType: WorkDayTypeConstants.normalDay,
          totalHours: 10,
          hourlySalary: 1000,
          normalHours: 8,
        );

        expect(result['overtimeWage'], 2500.0);
        expect(result['overtimeWageFormula'], isNot(contains('× 1.0')));
      });
    });

    group('周40h + 日8h', () {
      test('本周20h、周六10h：法定内8h + 法定外2h', () {
        h.seedWeekdayHours(20);

        final result = h.module.calculateMonthlyOvertime(
          workDayType: WorkDayTypeConstants.scheduledOff,
          totalHours: 10,
          hourlySalary: 1000,
          date: JpTestHarness.saturday,
        );

        expect(result['overtimeWage'], 10500.0);
        expect(result['overtimeWageFormula'], contains('× 1.0'));
        expect(result['overtimeWageFormula'], contains('× 1.25'));
      });

      test('本周38h、周六10h：法定内2h + 法定外8h', () {
        h.seedWeekdayHours(38);

        final result = h.module.calculateMonthlyOvertime(
          workDayType: WorkDayTypeConstants.scheduledOff,
          totalHours: 10,
          hourlySalary: 1000,
          date: JpTestHarness.saturday,
        );

        expect(result['overtimeWage'], 12000.0);
      });

      test('本周40h、周六8h：全部法定外×1.25', () {
        h.seedWeekdayHours(40);

        final result = h.module.calculateMonthlyOvertime(
          workDayType: WorkDayTypeConstants.scheduledOff,
          totalHours: 8,
          hourlySalary: 1000,
          date: JpTestHarness.saturday,
        );

        expect(result['overtimeWage'], 10000.0);
        expect(result['overtimeWageFormula'], isNot(contains('× 1.0')));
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
          date: JpTestHarness.saturday,
          jobId: 'job-b',
          jobName: 'B店',
        );
        expect(forB['overtimeWage'], 8000.0);
        expect(forB['overtimeWageFormula'], contains('× 1.0'));
        expect(forB['overtimeWageFormula'], isNot(contains('× 1.25')));

        // A 改名后仍靠 jobId 命中同一池
        final forA = h.module.calculateMonthlyOvertime(
          workDayType: WorkDayTypeConstants.scheduledOff,
          totalHours: 8,
          hourlySalary: 1000,
          date: JpTestHarness.saturday,
          jobId: 'job-a',
          jobName: 'A新名',
        );
        expect(forA['overtimeWage'], 10000.0);
        expect(forA['overtimeWageFormula'], isNot(contains('× 1.0')));
      });

      test('编辑 mode-0 平日：周池应完全排除该条（非 duration 相减残留）', () {
        h.seedWeekdayHours(34);
        final fri = WorkRecord(
          id: 'fri-edit',
          date: DateTime(2026, 5, 15),
          duration: 120,
          systemType: WorkSystemConstants.monthlySalaryOvertimeOnly,
          workDayType: WorkDayTypeConstants.normalDay,
          overtimeDuration: 120,
          hourlyWage: 1000,
          overtimeHourlyWage: 1000,
        );
        WorkRecordsCache.instance.set([
          ...WorkRecordsCache.instance.records,
          fri,
        ]);

        final editing = h.module.calculateMonthlyOvertime(
          workDayType: WorkDayTypeConstants.scheduledOff,
          totalHours: 10,
          hourlySalary: 1000,
          date: JpTestHarness.saturday,
          record: fri,
        );

        expect(editing['overtimeWage'], 11000.0);
      });

      test('平日0工时记录不占周40h池', () {
        WorkRecordsCache.instance.set([
          WorkRecord(
            date: DateTime(2026, 5, 11),
            duration: 0,
            systemType: WorkSystemConstants.monthlySalaryOvertimeOnly,
            workDayType: WorkDayTypeConstants.normalDay,
            overtimeDuration: 0,
          ),
          ...List.generate(
            4,
            (i) => h.weekdayRecord(
              date: DateTime(2026, 5, 12 + i),
              durationMinutes: 8 * 60,
            ),
          ),
        ]);

        final result = h.module.calculateMonthlyOvertime(
          workDayType: WorkDayTypeConstants.scheduledOff,
          totalHours: 8,
          hourlySalary: 1000,
          date: JpTestHarness.saturday,
        );

        expect(result['overtimeWage'], 8000.0);
        expect(result['overtimeWageFormula'], isNot(contains('× 1.25')));
      });

      test('全天请假不占周40h池', () {
        WorkRecordsCache.instance.set([
          WorkRecord(
            date: DateTime(2026, 5, 11),
            duration: 0,
            systemType: WorkSystemConstants.monthlySalaryOvertimeOnly,
            workDayType: WorkDayTypeConstants.normalDay,
            leaveType: 2,
            leaveDuration: 8 * 60,
          ),
          ...List.generate(
            4,
            (i) => h.weekdayRecord(
              date: DateTime(2026, 5, 12 + i),
              durationMinutes: 8 * 60,
            ),
          ),
        ]);

        final result = h.module.calculateMonthlyOvertime(
          workDayType: WorkDayTypeConstants.scheduledOff,
          totalHours: 8,
          hourlySalary: 1000,
          date: JpTestHarness.saturday,
        );

        expect(result['overtimeWage'], 8000.0);
        expect(result['overtimeWageFormula'], isNot(contains('× 1.25')));
      });
    });

    group('公休日', () {
      test('祝日与所定休日同规则：本周空、8h全法定内', () {
        final scheduled = h.module.calculateMonthlyOvertime(
          workDayType: WorkDayTypeConstants.scheduledOff,
          totalHours: 8,
          hourlySalary: 1000,
          date: JpTestHarness.saturday,
        );
        final holiday = h.module.calculateMonthlyOvertime(
          workDayType: WorkDayTypeConstants.publicHoliday,
          totalHours: 8,
          hourlySalary: 1000,
          date: JpTestHarness.saturday,
        );

        expect(holiday['overtimeWage'], scheduled['overtimeWage']);
        expect(holiday['overtimeWage'], 8000.0);
        expect(holiday['overtimeWageFormula'], contains('× 1.0'));
      });
    });

    group('时薪制', () {
      test('本周40h、周六8h：传 date 后全部法定外×1.25', () {
        h.seedWeekdayHours(40);

        final result = h.module.calculateHourlyWage(
          workDayType: WorkDayTypeConstants.scheduledOff,
          totalHours: 8,
          agreedHourlyWage: 1000,
          date: JpTestHarness.saturday,
        );

        expect(result['normalWage'], 0.0);
        expect(result['overtimeWage'], 10000.0);
        expect(result['overtimeWageFormula'], isNot(contains('× 1.0')));
      });

      test('本周20h、周六10h：传 date 后法定内8h + 法定外2h', () {
        h.seedWeekdayHours(20);

        final result = h.module.calculateHourlyWage(
          workDayType: WorkDayTypeConstants.scheduledOff,
          totalHours: 10,
          agreedHourlyWage: 1000,
          date: JpTestHarness.saturday,
        );

        expect(result['overtimeWage'], 10500.0);
        expect(result['overtimeWageFormula'], contains('× 1.0'));
        expect(result['overtimeWageFormula'], contains('× 1.25'));
      });
    });

    group('时薪工作加班费率', () {
      test('fromMap 不把无费率工作当成默认费率', () {
        expect(
          JpOvertimeRates.fromMap({
            'id': 'x',
            'name': 'カフェ',
            'agreedHourlyWage': 1000.0,
          }),
          isNull,
        );
        expect(
          JpOvertimeRates.fromMap(JpOvertimeRates.legalDefaults.toMap()),
          isNotNull,
        );
      });

      test('两份工作各自费率互不影响', () async {
        await PrefHelper().saveHourlyWageJobs([
          {
            'id': 'job-a',
            'name': 'A',
            'agreedHourlyWage': 1000.0,
            ...JpOvertimeRates.legalDefaults.toJobFields(),
          },
          {
            'id': 'job-b',
            'name': 'B',
            'agreedHourlyWage': 1000.0,
            ...JpOvertimeRates.legalDefaults
                .copyWith(weekdayUnder60h: 1.5)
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
        expect(a['overtimeWage'], 2500.0);
        expect(b['overtimeWage'], 3000.0);
      });

      test('缺少 overtimeRates 时从全局补全', () async {
        await JpOvertimeRates.saveWeekdayUnder60h(1.3);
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
          JpOvertimeRates.fromJobMap(migration.jobs.single).weekdayUnder60h,
          1.3,
        );
      });
    });

    group('refreshRuntimeSettings', () {
      test('改倍率后立即生效，无需重启', () async {
        final before = h.module.calculateMonthlyOvertime(
          workDayType: WorkDayTypeConstants.normalDay,
          totalHours: 10,
          hourlySalary: 1000,
          normalHours: 8,
        );
        expect(before['overtimeWage'], 2500.0);

        await JpOvertimeRates.saveWeekdayUnder60h(1.30);
        await h.module.refreshRuntimeSettings();

        final after = h.module.calculateMonthlyOvertime(
          workDayType: WorkDayTypeConstants.normalDay,
          totalHours: 10,
          hourlySalary: 1000,
          normalHours: 8,
        );
        expect(after['overtimeWage'], 2600.0);

        await JpOvertimeRates.saveWeekdayUnder60h(1.25);
        await h.module.refreshRuntimeSettings();
      });
    });

    group('formula', () {
      testWidgets('公式说明随倍率配置更新', (tester) async {
        await JpOvertimeRates.saveWeekdayUnder60h(1.30);
        await JpOvertimeRates.saveWeekdayOver60h(1.55);
        await JpOvertimeRates.saveLegalHoliday(1.40);
        await JpOvertimeRates.saveLateNight(0.30);
        await h.module.refreshRuntimeSettings();

        late String weekdayDesc;
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) {
                weekdayDesc = h.module.getMonthlyOvertimeRuleDescription(
                  context,
                  WorkDayTypeConstants.normalDay,
                );
                return const SizedBox.shrink();
              },
            ),
          ),
        );

        expect(weekdayDesc, contains('×1.30'));
        expect(weekdayDesc, contains('×1.55'));
        expect(weekdayDesc, contains('+0.30'));
        expect(weekdayDesc, isNot(contains('×1.25')));

        final rates = await JpOvertimeRates.load();
        expect(
          JpLabels.formulaMandatoryOff(rates),
          contains('×1.40'),
        );

        await JpOvertimeRates.saveWeekdayUnder60h(1.25);
        await JpOvertimeRates.saveWeekdayOver60h(1.50);
        await JpOvertimeRates.saveLegalHoliday(1.35);
        await JpOvertimeRates.saveLateNight(0.25);
        await h.module.refreshRuntimeSettings();
      });
    });

    group('buildOvertimeOverview', () {
      testWidgets('平日应上班6h、加班4h：法定内2h + 法定外2h', (tester) async {
        final record = WorkRecord(
          date: DateTime(2026, 5, 11),
          duration: 600,
          systemType: WorkSystemConstants.monthlySalaryOvertimeOnly,
          workDayType: WorkDayTypeConstants.normalDay,
          overtimeDuration: 240,
          overtimeWage: 4500,
          hourlyWage: 1000,
          overtimeHourlyWage: 1000,
          requiredHours: 360,
        );

        late List rows;
        await tester.pumpWidget(
          h.materialApp(
            locale: const Locale('zh'),
            builder: (context) {
              rows = h.module.buildOvertimeOverview(
                context,
                records: [record],
                systemType: WorkSystemConstants.monthlySalaryOvertimeOnly,
              );
              return const SizedBox();
            },
          ),
        );

        expect(rows.length, 5);
        expect(rows[0].hours, 2.0);
        expect(rows[0].income, 2000.0);
        expect(rows[1].hours, 2.0);
        expect(rows[1].income, 2500.0);
        expect(rows[2].hours, 0.0);
        expect(rows[3].hours, 0.0);
        expect(rows[4].hours, 0.0);
      });

      testWidgets('所定休日10h：计入法定内8h + 法定外2h（无单独所定休日行）',
          (tester) async {
        h.seedWeekdayHours(20);
        final saturdayRecord = WorkRecord(
          date: JpTestHarness.saturday,
          duration: 600,
          systemType: WorkSystemConstants.hourlyWage,
          workDayType: WorkDayTypeConstants.scheduledOff,
          overtimeDuration: 600,
          overtimeWage: 10500,
          hourlyWage: 1000,
          overtimeHourlyWage: 1000,
        );

        late List rows;
        await tester.pumpWidget(
          h.materialApp(
            locale: const Locale('zh'),
            builder: (context) {
              rows = h.module.buildOvertimeOverview(
                context,
                records: [saturdayRecord],
                systemType: WorkSystemConstants.hourlyWage,
              );
              return const SizedBox();
            },
          ),
        );

        expect(rows.length, 5);
        expect(rows[0].hours, 8.0);
        expect(rows[0].income, 8000.0);
        expect(rows[1].hours, 2.0);
        expect(rows[1].income, 2500.0);
        expect(rows[2].hours, 0.0);
        expect(rows[3].hours, 0.0);
        expect(rows[4].hours, 0.0);
      });

      testWidgets('所定休日55h法定外 + 平日10h法定外：②5h + ③5h', (tester) async {
        final scheduledOffRecord = WorkRecord(
          date: DateTime(2026, 5, 3),
          duration: 63 * 60,
          systemType: WorkSystemConstants.monthlySalaryOvertimeOnly,
          workDayType: WorkDayTypeConstants.scheduledOff,
          overtimeDuration: 63 * 60,
          overtimeWage: 63 * 1000 * 1.0,
          hourlyWage: 1000,
          overtimeHourlyWage: 1000,
        );
        final weekdayRecord = WorkRecord(
          date: DateTime(2026, 5, 5),
          duration: 18 * 60,
          systemType: WorkSystemConstants.monthlySalaryOvertimeOnly,
          workDayType: WorkDayTypeConstants.normalDay,
          overtimeDuration: 10 * 60,
          overtimeWage: 10 * 1000 * 1.25,
          hourlyWage: 1000,
          overtimeHourlyWage: 1000,
          requiredHours: 8 * 60,
        );

        late List rows;
        await tester.pumpWidget(
          h.materialApp(
            locale: const Locale('zh'),
            builder: (context) {
              rows = h.module.buildOvertimeOverview(
                context,
                records: [scheduledOffRecord, weekdayRecord],
                systemType: WorkSystemConstants.monthlySalaryOvertimeOnly,
              );
              return const SizedBox();
            },
          ),
        );

        expect(rows.length, 5);
        expect(rows[1].hours, 60.0);
        expect(rows[2].hours, 5.0);
      });

      testWidgets('法定休日8h：计入法定休日行', (tester) async {
        final record = WorkRecord(
          date: JpTestHarness.sunday,
          duration: 480,
          systemType: WorkSystemConstants.monthlySalaryOvertimeOnly,
          workDayType: WorkDayTypeConstants.mandatoryOff,
          overtimeDuration: 480,
          overtimeWage: 10800,
          hourlyWage: 1000,
          overtimeHourlyWage: 1000,
        );

        late List rows;
        await tester.pumpWidget(
          h.materialApp(
            locale: const Locale('zh'),
            builder: (context) {
              rows = h.module.buildOvertimeOverview(
                context,
                records: [record],
                systemType: WorkSystemConstants.monthlySalaryOvertimeOnly,
              );
              return const SizedBox();
            },
          ),
        );

        expect(rows.length, 5);
        expect(rows[0].hours, 0.0);
        expect(rows[1].hours, 0.0);
        expect(rows[2].hours, 0.0);
        expect(rows[3].hours, 8.0);
        expect(rows[3].income, 10800.0);
        expect(rows[4].hours, 0.0);
      });
    });

    group('buildThresholdOvertimeOverview', () {
      test('Flex 统计映射为固定 5 行 OvertimeOverviewRow', () {
        const stats = JpMonthlyThresholdCycleStats(
          totalWorkHours: 180,
          monthlyStandardHours: 171.4,
          overtimeHours: 8.6,
          overtimeIncome: 12000,
          bHours10x: 5,
          bPay10x: 5000,
          bHours125x: 2,
          bPay125x: 2500,
          bHours150x: 1,
          bPay150x: 1500,
          bMandatoryOffHours: 8,
          bMandatoryOffPay: 10800,
          bMandatoryOffLateNightHours: 1,
          bMandatoryOffLateNightPay: 250,
          bLateNightHours: 2,
          bLateNightPay: 500,
        );

        final rows = h.module.buildThresholdOvertimeOverview(stats);

        expect(rows.length, 5);
        expect(rows[0].label, isNotEmpty);
        expect(rows[0].hours, 5.0);
        expect(rows[3].hours, 8.0);
        expect(rows[4].hours, 3.0);
        expect(rows[4].income, 750.0);
      });
    });

    group('固定残業', () {
      setUp(() async => h.init(fixedOvertime: true));
      tearDown(h.clearCache);

      test('月累计8h法定外、本次5h：前2h无割増、后3h×1.25', () {
        WorkRecordsCache.instance.set([
          h.statutoryOtRecord(
            id: '1',
            date: DateTime(2026, 5, 10),
            statutoryOtHours: 8,
          ),
        ]);

        final result = h.module.calculateMonthlyOvertime(
          workDayType: WorkDayTypeConstants.normalDay,
          totalHours: 13,
          hourlySalary: 1000,
          normalHours: 8,
          date: DateTime(2026, 5, 11),
        );

        expect(result['overtimeWage'], 3750.0);
        expect(result['overtimeWageFormula'], contains('× 1.25'));
      });

      test('月累计0h、本次10h法定外：全部在固定时间内，割増0', () {
        final result = h.module.calculateMonthlyOvertime(
          workDayType: WorkDayTypeConstants.normalDay,
          totalHours: 18,
          hourlySalary: 1000,
          normalHours: 8,
          date: DateTime(2026, 5, 11),
        );

        expect(result['overtimeWage'], 0.0);
        expect(result['overtimeWageFormula'], '');
      });

      test('月累计10h、本次5h法定外：全部超出固定时间，5h×1.25', () {
        WorkRecordsCache.instance.set([
          h.statutoryOtRecord(
            id: '1',
            date: DateTime(2026, 5, 10),
            statutoryOtHours: 10,
          ),
        ]);

        final result = h.module.calculateMonthlyOvertime(
          workDayType: WorkDayTypeConstants.normalDay,
          totalHours: 13,
          hourlySalary: 1000,
          normalHours: 8,
          date: DateTime(2026, 5, 11),
        );

        expect(result['overtimeWage'], 6250.0);
      });

      test('固定10h仍计入月60h池：累计55h后本次8h仅5h在60h内', () {
        final records = List.generate(
          11,
          (i) => h.statutoryOtRecord(
            id: '${i + 1}',
            date: DateTime(2026, 5, 1 + i),
            statutoryOtHours: 5,
          ),
        );
        WorkRecordsCache.instance.set(records);

        final result = h.module.calculateMonthlyOvertime(
          workDayType: WorkDayTypeConstants.normalDay,
          totalHours: 16,
          hourlySalary: 1000,
          normalHours: 8,
          date: DateTime(2026, 5, 12),
        );

        expect(result['overtimeWage'], 10750.0);
      });

      test('时薪制不适用固定残業：同样10h法定外仍计割増', () {
        final monthly = h.module.calculateMonthlyOvertime(
          workDayType: WorkDayTypeConstants.normalDay,
          totalHours: 18,
          hourlySalary: 1000,
          normalHours: 8,
          date: DateTime(2026, 5, 11),
        );
        expect(monthly['overtimeWage'], 0.0);

        final hourly = h.module.calculateHourlyWage(
          workDayType: WorkDayTypeConstants.normalDay,
          totalHours: 18,
          agreedHourlyWage: 1000,
          normalHours: 8,
          date: DateTime(2026, 5, 11),
        );
        expect(hourly['overtimeWage'], 12500.0);
      });

      test('关闭固定残業时不影响原有计算', () async {
        await JpFixedOvertimeConfig.save(
          enabled: false,
          payAmount: 0,
          hours: 0,
        );
        await h.module.refreshRuntimeSettings();

        final result = h.module.calculateMonthlyOvertime(
          workDayType: WorkDayTypeConstants.normalDay,
          totalHours: 10,
          hourlySalary: 1000,
          normalHours: 8,
          date: DateTime(2026, 5, 11),
        );

        expect(result['overtimeWage'], 2500.0);
      });

      test('Mode4 法定外割増：固定10h内不付割増', () {
        final records = [
          WorkRecord(
            date: DateTime(2026, 5, 10),
            duration: (240 * 60).round(),
            systemType: WorkSystemConstants.monthlyThresholdOvertime,
            fixedOvertimePay: 50000,
            fixedOvertimeHours: 10,
          ),
        ];

        final result = h.module.calculateMonthlyThresholdOvertime(
          year: 2026,
          month: 5,
          overtimeHours: 80,
          hourlySalary: 1000,
          monthRecords: records,
          contractHours: 160,
        );

        expect(result['bHours125x'], 50.0);
        expect(result['bHours150x'], closeTo(2.9, 0.001));
        expect(result['bPay125x'], 62500.0);
        expect(result['bPay150x'], closeTo(4350.0, 0.01));
      });

      test('Mode4 固定残業代内：法定外割増为0', () {
        final records = [
          WorkRecord(
            date: DateTime(2026, 5, 10),
            duration: (230 * 60).round(),
            systemType: WorkSystemConstants.monthlyThresholdOvertime,
            fixedOvertimePay: 50000,
            fixedOvertimeHours: 100,
          ),
        ];

        final result = h.module.calculateMonthlyThresholdOvertime(
          year: 2026,
          month: 5,
          overtimeHours: 70,
          hourlySalary: 1000,
          monthRecords: records,
          contractHours: 160,
        );

        expect(result['bHours125x'], 0.0);
        expect(result['bHours150x'], 0.0);
        expect(result['bPay125x'], 0.0);
        expect(result['bPay150x'], 0.0);
      });

      testWidgets('buildOvertimeOverview 固定残業内②不付割増', (tester) async {
        final record = WorkRecord(
          date: DateTime(2026, 5, 11),
          duration: 23 * 60,
          systemType: WorkSystemConstants.monthlySalaryOvertimeOnly,
          workDayType: WorkDayTypeConstants.normalDay,
          overtimeDuration: 15 * 60,
          overtimeWage: 6250,
          hourlyWage: 1000,
          overtimeHourlyWage: 1000,
          fixedOvertimePay: 50000,
          fixedOvertimeHours: 10,
          requiredHours: 8 * 60,
        );

        late List rows;
        await tester.pumpWidget(
          h.materialApp(
            locale: const Locale('ja'),
            builder: (context) {
              rows = h.module.buildOvertimeOverview(
                context,
                records: [record],
                systemType: WorkSystemConstants.monthlySalaryOvertimeOnly,
              );
              return const SizedBox();
            },
          ),
        );

        expect(rows.length, 6);
        expect(rows[0].label, JpLabels.fixedOvertimeAllowance);
        expect(rows[0].income, 50000.0);
        expect(rows[2].hours, 15.0);
        expect(rows[2].income, 6250.0);

        final sum = rows.fold<double>(0, (s, r) => s + r.income);
        expect(sum, 56250.0);

        expect(
          WorkRecordSalarySnapshot.displayOvertimeIncome(
            periodRecords: [record],
            systemType: WorkSystemConstants.monthlySalaryOvertimeOnly,
            premiumOvertimeIncome: 6250,
          ),
          sum,
        );
      });
    });

    group('统计页', () {
      setUp(() async => h.init(fixedOvertime: true));
      tearDown(h.clearCache);

      testWidgets('无记录 + 固定残業 prefs', (tester) async {
        WorkRecordsCache.instance.set([]);
        final sum = await h.rowSum(tester, []);
        expect(sum, 50000.0);
      });

      testWidgets('有快照 + 15h 法定外', (tester) async {
        final record = WorkRecord(
          date: DateTime(2026, 5, 11),
          duration: 23 * 60,
          systemType: WorkSystemConstants.monthlySalaryOvertimeOnly,
          workDayType: WorkDayTypeConstants.normalDay,
          overtimeDuration: 15 * 60,
          overtimeWage: 6250,
          hourlyWage: 1000,
          overtimeHourlyWage: 1000,
          fixedOvertimePay: 50000,
          fixedOvertimeHours: 10,
          requiredHours: 8 * 60,
        );
        WorkRecordsCache.instance.set([record]);
        final sum = await h.rowSum(tester, [record]);
        expect(sum, 56250.0);
      });

      testWidgets('无快照旧记录 + prefs 固定残業开启', (tester) async {
        final record = WorkRecord(
          date: DateTime(2026, 5, 12),
          duration: 10 * 60,
          systemType: WorkSystemConstants.monthlySalaryOvertimeOnly,
          workDayType: WorkDayTypeConstants.normalDay,
          overtimeDuration: 4 * 60,
          overtimeWage: 4500,
          hourlyWage: 1000,
          overtimeHourlyWage: 1000,
          requiredHours: 6 * 60,
        );
        WorkRecordsCache.instance.set([record]);
        final sum = await h.rowSum(tester, [record]);
        expect(sum, 54500.0);
      });

      testWidgets('所定休日 + 平日（无记录快照）', (tester) async {
        final records = [
          WorkRecord(
            date: DateTime(2026, 5, 3),
            duration: 63 * 60,
            systemType: WorkSystemConstants.monthlySalaryOvertimeOnly,
            workDayType: WorkDayTypeConstants.scheduledOff,
            overtimeDuration: 63 * 60,
            overtimeWage: 63000,
            hourlyWage: 1000,
            overtimeHourlyWage: 1000,
          ),
          WorkRecord(
            date: DateTime(2026, 5, 5),
            duration: 18 * 60,
            systemType: WorkSystemConstants.monthlySalaryOvertimeOnly,
            workDayType: WorkDayTypeConstants.normalDay,
            overtimeDuration: 10 * 60,
            overtimeWage: 12500,
            hourlyWage: 1000,
            overtimeHourlyWage: 1000,
            requiredHours: 8 * 60,
          ),
        ];
        WorkRecordsCache.instance.set(records);
        final sum = await h.rowSum(tester, records);
        expect(sum, 125500.0);
      });
    });
  });

  group('JpDefaultSalaryItems', () {
    test('JpDefaultSalaryItems has allowance defaults with selected flags', () {
      expect(JpDefaultSalaryItems.defaultAllowanceItems, isNotEmpty);
      final selected = JpDefaultSalaryItems.defaultAllowanceItems
          .where((item) => item['selected'] == true)
          .toList();
      expect(selected.length, 3);
      expect(
        selected.map((e) => e['name']),
        containsAll(['通勤手当', '役職手当', '皆勤手当']),
      );
    });

    test('JpRegionModule exposes allowance defaults like TW', () {
      final module = JpRegionModule();
      expect(module.defaultAllowanceItems, isNotEmpty);
      expect(
        module.defaultAllowanceItems.first['name'],
        JpDefaultSalaryItems.defaultAllowanceItems.first['name'],
      );
    });
  });
}
