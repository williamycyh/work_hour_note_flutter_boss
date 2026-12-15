import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_note_app/models/work_record.dart';
import 'package:flutter_note_app/region/region_factory.dart';
import 'package:flutter_note_app/region/us/us_default_salary_items.dart';
import 'package:flutter_note_app/region/us/us_labels.dart';
import 'package:flutter_note_app/region/us/us_overtime_rates.dart';
import 'package:flutter_note_app/region/us/us_wage_cal.dart';
import 'package:flutter_note_app/utils/country_provider.dart';
import 'package:flutter_note_app/utils/work_records_cache.dart';
import 'package:flutter_note_app/utils/work_system_constants.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await CountryProvider.instance.commitCountrySelection(AppCountry.usa);
  });
  group('UsOvertimeRates.monthlyToHourly', () {
    test('DIR formula monthly × 12 ÷ 52 ÷ 40', () {
      final h = UsOvertimeRates.monthlyToHourly(monthlySalary: 4000);
      expect(h, closeTo(4000 * 12 / 52 / 40, 0.01));
      expect(h, closeTo(23.08, 0.01));
    });
  });

  group('UsWageCal Federal', () {
    const rates = UsOvertimeRates(rule: UsOtRule.federal);
    const r = 20.0;

    test('50h week on one day → 40@1.0 + 10@1.5', () {
      final result = UsWageCal.calculateDay(
        date: DateTime(2026, 3, 2), // Monday
        totalHours: 50,
        hourlyRate: r,
        otherDaysInWeek: const [],
        rates: rates,
      );
      expect(result['normalWage'], closeTo(800, 0.01));
      expect(result['overtimeWage'], closeTo(300, 0.01));
      expect(result['overtimeHours'], closeTo(10, 0.01));
    });

    test('12h day with prior 24h → all straight (36 < 40)', () {
      final result = UsWageCal.calculateDay(
        date: DateTime(2026, 3, 4),
        totalHours: 12,
        hourlyRate: r,
        otherDaysInWeek: [
          UsWeekDayHours(date: DateTime(2026, 3, 2), hours: 12),
          UsWeekDayHours(date: DateTime(2026, 3, 3), hours: 12),
        ],
        rates: rates,
      );
      expect(result['normalWage'], closeTo(240, 0.01));
      expect(result['overtimeWage'], closeTo(0, 0.01));
    });

    test('10h day with prior 35h → 5 regular + 5 OT', () {
      final result = UsWageCal.calculateDay(
        date: DateTime(2026, 3, 6),
        totalHours: 10,
        hourlyRate: r,
        otherDaysInWeek: [
          UsWeekDayHours(date: DateTime(2026, 3, 2), hours: 35),
        ],
        rates: rates,
      );
      expect(result['normalWage'], closeTo(100, 0.01));
      expect(result['overtimeWage'], closeTo(150, 0.01));
    });

    test('same-day other hours count toward weekly prior', () {
      // Prior days 38h + 3h earlier today → remain 0 → new 2h all OT
      final result = UsWageCal.calculateDay(
        date: DateTime(2026, 3, 6),
        totalHours: 2,
        hourlyRate: r,
        otherDaysInWeek: [
          UsWeekDayHours(date: DateTime(2026, 3, 2), hours: 38),
        ],
        sameDayOtherHours: 3,
        rates: rates,
      );
      expect(result['normalWage'], 0.0);
      expect(result['overtimeHours'], closeTo(2, 0.01));
      expect(result['overtimeWage'], closeTo(60, 0.01));
    });
  });

  group('UsWageCal California', () {
    const rates = UsOvertimeRates(rule: UsOtRule.california);
    const r = 20.0;

    test('13h single day → 8@1 + 4@1.5 + 1@2', () {
      final result = UsWageCal.calculateDay(
        date: DateTime(2026, 3, 2),
        totalHours: 13,
        hourlyRate: r,
        otherDaysInWeek: const [],
        rates: rates,
      );
      expect(result['normalWage'], closeTo(160, 0.01));
      expect(result['overtimeWage'], closeTo(4 * 20 * 1.5 + 1 * 20 * 2, 0.01));
      expect(result['overtimeHours'], closeTo(5, 0.01));
    });

    test('7th consecutive day: first 8 at 1.5, rest at 2', () {
      final prior = List.generate(
        6,
        (i) => UsWeekDayHours(
          date: DateTime(2026, 3, 1).add(Duration(days: i)),
          hours: 8,
        ),
      );
      // workweek starts Sunday 2026-03-01
      final result = UsWageCal.calculateDay(
        date: DateTime(2026, 3, 7),
        totalHours: 10,
        hourlyRate: r,
        otherDaysInWeek: prior,
        rates: rates,
      );
      expect(result['normalWage'], closeTo(0, 0.01));
      expect(result['overtimeWage'], closeTo(8 * 20 * 1.5 + 2 * 20 * 2, 0.01));
    });

    test('calendar gap resets consecutive (not treated as later day in streak)', () {
      // Sun–Tue work, Wed off, Thu work → Thu is day 1 after reset, not day 4.
      final prior = [
        UsWeekDayHours(date: DateTime(2026, 3, 1), hours: 8), // Sun
        UsWeekDayHours(date: DateTime(2026, 3, 2), hours: 8), // Mon
        UsWeekDayHours(date: DateTime(2026, 3, 3), hours: 8), // Tue
        // Wed 3/4 off
      ];
      final result = UsWageCal.calculateDay(
        date: DateTime(2026, 3, 5), // Thu
        totalHours: 8,
        hourlyRate: r,
        otherDaysInWeek: prior,
        rates: rates,
      );
      expect(result['normalWage'], closeTo(160, 0.01));
      expect(result['overtimeHours'], 0.0);
      expect(result['overtimeWage'], 0.0);
    });

    test('same-day second record gets marginal OT only', () {
      // First 7h all straight; second 3h → 1h straight + 2h daily OT
      final result = UsWageCal.calculateDay(
        date: DateTime(2026, 3, 2),
        totalHours: 3,
        hourlyRate: r,
        otherDaysInWeek: const [],
        sameDayOtherHours: 7,
        rates: rates,
      );
      expect(result['normalWage'], closeTo(20, 0.01));
      expect(result['overtimeHours'], closeTo(2, 0.01));
      expect(result['overtimeWage'], closeTo(60, 0.01));
    });

    test('weekly upgrade uses weeklyOtRate not dailyOtRate', () {
      const custom = UsOvertimeRates(
        rule: UsOtRule.california,
        weeklyThresholdHours: 40,
        weeklyOtRate: 1.5,
        dailyOtAfterHours: 8,
        dailyOtRate: 1.75,
        dailyDoubleAfterHours: 12,
        dailyDoubleRate: 2.0,
        seventhDayOtRate: 1.5,
        seventhDayDoubleRate: 2.0,
        workweekStartWeekday: DateTime.sunday,
      );
      // 5×8=40 already in week; today 8h all weekly upgrade @1.5 (not 1.75)
      final prior = List.generate(
        5,
        (i) => UsWeekDayHours(
          date: DateTime(2026, 3, 1).add(Duration(days: i)),
          hours: 8,
        ),
      );
      final result = UsWageCal.calculateDay(
        date: DateTime(2026, 3, 6),
        totalHours: 8,
        hourlyRate: r,
        otherDaysInWeek: prior,
        rates: custom,
      );
      expect(result['normalWage'], 0.0);
      expect(result['overtimeHours'], closeTo(8, 0.01));
      expect(result['overtimeWage'], closeTo(240, 0.01)); // 20*1.5*8
      expect(result['overtimeWageFormula'], contains('1.5'));
      expect(result['overtimeWageFormula'], isNot(contains('1.75')));
    });
  });

  group('workweekBounds', () {
    test('Sunday-start week containing Monday', () {
      final b = UsWageCal.workweekBounds(
        DateTime(2026, 3, 2),
        workweekStartWeekday: DateTime.sunday,
      );
      expect(b.start, DateTime(2026, 3, 1));
      expect(b.end, DateTime(2026, 3, 7));
    });
  });

  group('UsRegionModule.calculateHourlyOvertimeMinutes', () {
    test('uses record date week pool, not DateTime.now', () async {
      // 写入「该周」其他天 35h，再算当天 10h → OT 应为 5h。
      final module = RegionFactory.moduleFor(AppCountry.usa);
      await module.refreshRuntimeSettings();

      final day = DateTime(2026, 3, 6); // Friday in Sun-start week Mar 1–7
      WorkRecordsCache.instance.set([
        WorkRecord(
          id: 'prior',
          date: DateTime(2026, 3, 2),
          duration: 35 * 60,
          systemType: WorkSystemConstants.hourlyWage,
        ),
      ]);

      final minutes = module.calculateHourlyOvertimeMinutes(
        workDayType: 1,
        durationMinutes: 10 * 60,
        date: day,
        jobName: null,
      );
      expect(minutes, 5 * 60);
    });

    test('same-day other records count toward weekly prior', () async {
      final module = RegionFactory.moduleFor(AppCountry.usa);
      await module.refreshRuntimeSettings();

      final day = DateTime(2026, 3, 6);
      WorkRecordsCache.instance.set([
        WorkRecord(
          id: 'earlier-week',
          date: DateTime(2026, 3, 2),
          duration: 38 * 60,
          systemType: WorkSystemConstants.hourlyWage,
        ),
        WorkRecord(
          id: 'earlier-today',
          date: day,
          duration: 3 * 60,
          systemType: WorkSystemConstants.hourlyWage,
        ),
      ]);

      final minutes = module.calculateHourlyOvertimeMinutes(
        workDayType: 1,
        durationMinutes: 2 * 60,
        date: day,
        jobName: null,
      );
      expect(minutes, 2 * 60);
    });
  });

  group('UsRegionModule.calculateOvertimeHoursFromTotal (monthly)', () {
    test('weekly pool, not daily total-minus-8', () async {
      // 本周已 35h，今天 10h：日切会得到 2h，周规则应为 5h。
      final module = RegionFactory.moduleFor(AppCountry.usa);
      await module.refreshRuntimeSettings();

      final day = DateTime(2026, 3, 6);
      WorkRecordsCache.instance.set([
        WorkRecord(
          id: 'prior',
          date: DateTime(2026, 3, 2),
          duration: 35 * 60,
          systemType: WorkSystemConstants.fullTimeRecord,
        ),
      ]);

      final otHours = module.calculateOvertimeHoursFromTotal(
        workDayType: 1,
        totalWorkHours: 10,
        normalHours: 8,
        date: day,
      );
      expect(otHours, closeTo(5, 0.01));
    });
  });

  group('UsWageCal OT rate buckets', () {
    test('Federal weekly OT lands in 1.5× bucket', () {
      final rates = const UsOvertimeRates(rule: UsOtRule.federal);
      final result = UsWageCal.calculateDay(
        date: DateTime(2026, 3, 6),
        totalHours: 10,
        hourlyRate: 20,
        otherDaysInWeek: [
          UsWeekDayHours(date: DateTime(2026, 3, 2), hours: 35),
        ],
        rates: rates,
      );
      expect(result['otHours15'], closeTo(5, 0.01));
      expect(result['otHours2'], 0);
      expect(result['otIncome15'], closeTo(20 * 1.5 * 5, 0.01));
    });

    test('California daily double lands in 2.0× bucket', () {
      final rates = const UsOvertimeRates(rule: UsOtRule.california);
      final result = UsWageCal.calculateDay(
        date: DateTime(2026, 3, 2),
        totalHours: 13,
        hourlyRate: 20,
        otherDaysInWeek: const [],
        rates: rates,
      );
      expect(result['otHours15'], closeTo(4, 0.01)); // 8–12
      expect(result['otHours2'], closeTo(1, 0.01)); // after 12
      expect(result['otIncome2'], closeTo(20 * 2.0 * 1, 0.01));
    });
  });

  group('UsRegionModule leave labels', () {
    test('US uses PTO / Unpaid / Sick wording', () {
      final module = RegionFactory.moduleFor(AppCountry.usa);
      // AppLocalizations not needed for US override (ignores l10n strings)
      // Use a minimal fake via looking at UsLabels through module API with null-safe:
      // leaveTypeLabel still needs AppLocalizations — skip widget pump; assert UsLabels directly.
      expect(UsLabels.leavePto, 'PTO');
      expect(UsLabels.leaveUnpaid, 'Unpaid Leave');
      expect(UsLabels.leaveSick, 'Sick Leave');
      expect(module.supportsTipField, isTrue);
      expect(module.defaultShowTip, isTrue);
    });
  });

  group('WorkRecord tip income', () {
    test('hourly recordedWorkIncome includes tip', () {
      final r = WorkRecord(
        id: 't1',
        date: DateTime(2026, 3, 2),
        duration: 8 * 60,
        systemType: WorkSystemConstants.hourlyWage,
        normalWage: 100,
        overtimeWage: 30,
        tip: 20,
      );
      expect(r.recordedWorkIncome, closeTo(150, 0.01));
    });

    test('overtime-only recordedWorkIncome is OT + tip', () {
      final r = WorkRecord(
        id: 't2',
        date: DateTime(2026, 3, 2),
        duration: 2 * 60,
        systemType: WorkSystemConstants.monthlySalaryOvertimeOnly,
        overtimeWage: 45,
        tip: 10,
      );
      expect(r.recordedWorkIncome, closeTo(55, 0.01));
    });
  });

  group('UsDefaultSalaryItems', () {
    test('seeds use US paystub names and tip adjustment allowance', () {
      final deductions =
          UsDefaultSalaryItems.defaultDeductionItems.map((e) => e['name']);
      expect(deductions, contains('Federal Income Tax'));
      expect(deductions, contains('Social Security'));
      expect(deductions, contains('401(k)'));

      final allowances =
          UsDefaultSalaryItems.defaultAllowanceItems.map((e) => e['name']);
      expect(allowances, contains('Bonus'));
      expect(allowances, contains('Tips (paycheck adjustment)'));
      expect(allowances, isNot(contains('Tips')));
    });
  });
}
