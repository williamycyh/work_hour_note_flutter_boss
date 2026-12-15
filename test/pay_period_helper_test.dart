import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_note_app/utils/overtime_period_resolver.dart';
import 'package:flutter_note_app/utils/pay_period_config.dart';
import 'package:flutter_note_app/utils/pay_period_helper.dart';
import 'package:flutter_note_app/utils/salary_config.dart';

PayPeriodRange _legacyMonthlyRange(DateTime ref, int attendanceDay) {
  final day = attendanceDay.clamp(1, 28);
  late DateTime start;
  late DateTime end;

  if (ref.day >= day) {
    start = DateTime(ref.year, ref.month, day);
    end = DateTime(ref.year, ref.month + 1, day)
        .subtract(const Duration(seconds: 1));
  } else {
    start = DateTime(ref.year, ref.month - 1, day);
    end = DateTime(ref.year, ref.month, day)
        .subtract(const Duration(seconds: 1));
  }
  return PayPeriodRange(start: start, end: end);
}

void main() {
  group('PayPeriodHelper monthly default', () {
    const config = PayPeriodConfig(type: PayPeriodType.monthly, monthlyStartDay: 2);

    test('matches legacy range for mid-month ref', () {
      final ref = DateTime(2026, 8, 20);
      final expected = _legacyMonthlyRange(ref, 2);
      final actual = PayPeriodHelper.containing(config, ref);
      expect(actual.start, expected.start);
      expect(actual.end, expected.end);
    });

    test('matches legacy range before start day', () {
      final ref = DateTime(2026, 8, 1);
      final expected = _legacyMonthlyRange(ref, 2);
      final actual = PayPeriodHelper.containing(config, ref);
      expect(actual.start, expected.start);
      expect(actual.end, expected.end);
    });

    test('storage key uses cycle end month like NetIncomeHelper', () {
      final ref = DateTime(2026, 8, 20);
      final range = PayPeriodHelper.containing(config, ref);
      expect(
        PayPeriodHelper.storageKey(config, range),
        '${range.end.year}-${range.end.month.toString().padLeft(2, '0')}',
      );
    });

    test('calendar month default start day 1', () {
      const cfg = PayPeriodConfig();
      final ref = DateTime(2026, 8, 15);
      final range = PayPeriodHelper.containing(cfg, ref);
      expect(range.startDate, DateTime(2026, 8, 1));
      expect(range.endDate.day, 31);
      expect(PayPeriodHelper.storageKey(cfg, range), '2026-08');
    });
  });

  group('PayPeriodHelper weekly', () {
    const config = PayPeriodConfig(
      type: PayPeriodType.weekly,
      weekStartWeekday: DateTime.monday,
    );

    test('contains Monday-start week', () {
      final ref = DateTime(2026, 8, 20); // Thursday
      final range = PayPeriodHelper.containing(config, ref);
      expect(range.startDate, DateTime(2026, 8, 17));
      expect(range.endDate, DateTime(2026, 8, 23));
      expect(PayPeriodHelper.storageKey(config, range), '2026-08-17');
    });
  });

  group('PayPeriodHelper semiMonthly', () {
    const config = PayPeriodConfig(type: PayPeriodType.semiMonthly);

    test('first half of month', () {
      final range = PayPeriodHelper.containing(config, DateTime(2026, 8, 10));
      expect(range.startDate, DateTime(2026, 8, 1));
      expect(range.endDate, DateTime(2026, 8, 15));
    });

    test('second half of month', () {
      final range = PayPeriodHelper.containing(config, DateTime(2026, 8, 20));
      expect(range.startDate, DateTime(2026, 8, 16));
      expect(range.endDate, DateTime(2026, 8, 31));
    });
  });

  group('PayPeriodHelper overtimeRangeForSalaryRange', () {
    test('salary 1-end maps to OT 26-25 for August salary month', () {
      const salaryCfg = PayPeriodConfig(
        type: PayPeriodType.monthly,
        monthlyStartDay: 1,
      );
      const otCfg = PayPeriodConfig(
        type: PayPeriodType.monthly,
        monthlyStartDay: 26,
      );
      final salaryRange = PayPeriodHelper.containing(
        salaryCfg,
        DateTime(2026, 8, 15),
      );
      final otRange = PayPeriodHelper.overtimeRangeForSalaryRange(
        salaryConfig: salaryCfg,
        overtimeConfig: otCfg,
        salaryRange: salaryRange,
      );
      expect(otRange.startDate, DateTime(2026, 7, 26));
      expect(otRange.endDate, DateTime(2026, 8, 25));
    });
  });

  group('OvertimePeriodResolver', () {
    test('same mode returns salary range (default behavior)', () {
      final config = {
        SalaryConfig.attendanceDay: 1,
      };
      final salaryRange = PayPeriodHelper.containing(
        PayPeriodConfig.fromSalaryConfig(config),
        DateTime(2026, 8, 15),
      );
      final otRange =
          OvertimePeriodResolver.resolve(config, salaryRange);
      expect(otRange.start, salaryRange.start);
      expect(otRange.end, salaryRange.end);
      expect(
        OvertimePeriodResolver.isDistinctFromSalary(config, salaryRange),
        isFalse,
      );
    });

    test('migrates legacy split=true to custom', () {
      final config = {
        SalaryConfig.attendanceDay: 1,
        SalaryConfig.overtimePayPeriodSplit: true,
        SalaryConfig.overtimePayPeriodStartDay: 26,
      };
      expect(
        SalaryConfig.getOvertimePeriodMode(config),
        OvertimePeriodMode.custom,
      );
      final salaryRange = PayPeriodHelper.containing(
        PayPeriodConfig.fromSalaryConfig(config),
        DateTime(2026, 8, 15),
      );
      final otRange =
          OvertimePeriodResolver.resolve(config, salaryRange);
      expect(otRange.startDate, DateTime(2026, 7, 26));
      expect(otRange.endDate, DateTime(2026, 8, 25));
    });

    test('previous mode shifts monthly salary range back one period', () {
      final config = {
        SalaryConfig.attendanceDay: 1,
        SalaryConfig.overtimePeriodMode: OvertimePeriodMode.previous.name,
      };
      final salaryCfg = PayPeriodConfig.fromSalaryConfig(config);
      final salaryRange = PayPeriodHelper.containing(
        salaryCfg,
        DateTime(2026, 9, 15),
      );
      // salary 9/1-9/30 → previous should be 8/1-8/31, not 8/2-8/31
      expect(salaryRange.startDate, DateTime(2026, 9, 1));
      expect(salaryRange.endDate, DateTime(2026, 9, 30));
      final otRange = OvertimePeriodResolver.resolve(config, salaryRange);
      expect(otRange.startDate, DateTime(2026, 8, 1));
      expect(otRange.endDate, DateTime(2026, 8, 31));
    });

    test('next mode shifts monthly salary range forward one period', () {
      final config = {
        SalaryConfig.attendanceDay: 1,
        SalaryConfig.overtimePeriodMode: OvertimePeriodMode.next.name,
      };
      final salaryCfg = PayPeriodConfig.fromSalaryConfig(config);
      final salaryRange = PayPeriodHelper.containing(
        salaryCfg,
        DateTime(2026, 8, 15),
      );
      // salary 8/1-8/31 → next should be 9/1-9/30, not 9/1-10/1
      final otRange = OvertimePeriodResolver.resolve(config, salaryRange);
      expect(otRange.startDate, DateTime(2026, 9, 1));
      expect(otRange.endDate, DateTime(2026, 9, 30));
    });

    test('previous mode shifts weekly salary range back one period', () {
      final config = {
        SalaryConfig.payPeriodType: PayPeriodType.weekly.name,
        SalaryConfig.overtimePeriodMode: OvertimePeriodMode.previous.name,
      };
      final salaryCfg = PayPeriodConfig.fromSalaryConfig(config);
      final salaryRange = PayPeriodHelper.containing(
        salaryCfg,
        DateTime(2026, 8, 20),
      );
      final otRange = OvertimePeriodResolver.resolve(config, salaryRange);
      expect(otRange.startDate, DateTime(2026, 8, 10));
      expect(otRange.endDate, DateTime(2026, 8, 16));
    });

    test('previous mode shifts semiMonthly first-half back one period', () {
      final config = {
        SalaryConfig.payPeriodType: PayPeriodType.semiMonthly.name,
        SalaryConfig.overtimePeriodMode: OvertimePeriodMode.previous.name,
      };
      final salaryCfg = PayPeriodConfig.fromSalaryConfig(config);
      final salaryRange = PayPeriodHelper.containing(
        salaryCfg,
        DateTime(2026, 9, 5),
      );
      // salary 9/1-9/15 → previous should be 8/16-8/31, not 8/17-8/31
      expect(salaryRange.startDate, DateTime(2026, 9, 1));
      expect(salaryRange.endDate, DateTime(2026, 9, 15));
      final otRange = OvertimePeriodResolver.resolve(config, salaryRange);
      expect(otRange.startDate, DateTime(2026, 8, 16));
      expect(otRange.endDate, DateTime(2026, 8, 31));
    });

    test('previous mode shifts semiMonthly second-half back one period', () {
      final config = {
        SalaryConfig.payPeriodType: PayPeriodType.semiMonthly.name,
        SalaryConfig.overtimePeriodMode: OvertimePeriodMode.previous.name,
      };
      final salaryCfg = PayPeriodConfig.fromSalaryConfig(config);
      final salaryRange = PayPeriodHelper.containing(
        salaryCfg,
        DateTime(2026, 8, 20),
      );
      // salary 8/16-8/31 → previous should be 8/1-8/15, not 7/31-8/15
      expect(salaryRange.startDate, DateTime(2026, 8, 16));
      expect(salaryRange.endDate, DateTime(2026, 8, 31));
      final otRange = OvertimePeriodResolver.resolve(config, salaryRange);
      expect(otRange.startDate, DateTime(2026, 8, 1));
      expect(otRange.endDate, DateTime(2026, 8, 15));
    });

    test('migrates stored customMonthly name to custom', () {
      final config = {
        SalaryConfig.attendanceDay: 1,
        SalaryConfig.overtimePeriodMode: 'customMonthly',
        SalaryConfig.overtimePayPeriodStartDay: 26,
      };
      expect(
        SalaryConfig.getOvertimePeriodMode(config),
        OvertimePeriodMode.custom,
      );
    });

    test('custom monthly Taiwan case: salary 8/1-8/31, OT 7/26-8/25', () {
      final config = {
        SalaryConfig.attendanceDay: 1,
        SalaryConfig.overtimePeriodMode: OvertimePeriodMode.custom.name,
        SalaryConfig.overtimePayPeriodStartDay: 26,
      };
      final salaryRange = PayPeriodHelper.containing(
        PayPeriodConfig.fromSalaryConfig(config),
        DateTime(2026, 8, 15),
      );
      final otRange =
          OvertimePeriodResolver.resolve(config, salaryRange);
      expect(otRange.startDate, DateTime(2026, 7, 26));
      expect(otRange.endDate, DateTime(2026, 8, 25));
      expect(
        OvertimePeriodResolver.isDistinctFromSalary(config, salaryRange),
        isTrue,
      );
    });

    test('custom weekly: OT week start differs from salary week start', () {
      final config = {
        SalaryConfig.payPeriodType: PayPeriodType.weekly.name,
        SalaryConfig.payPeriodWeekStart: DateTime.monday,
        SalaryConfig.overtimePeriodMode: OvertimePeriodMode.custom.name,
        SalaryConfig.overtimePayPeriodWeekStart: DateTime.sunday,
      };
      final salaryCfg = PayPeriodConfig.fromSalaryConfig(config);
      final salaryRange = PayPeriodHelper.containing(
        salaryCfg,
        DateTime(2026, 8, 15),
      );
      // Mon-start salary week 8/10-8/16
      expect(salaryRange.startDate, DateTime(2026, 8, 10));
      expect(salaryRange.endDate, DateTime(2026, 8, 16));
      final otRange = OvertimePeriodResolver.resolve(config, salaryRange);
      // Sun-start OT week anchored to salary end → 8/16-8/22
      expect(otRange.startDate, DateTime(2026, 8, 16));
      expect(otRange.endDate, DateTime(2026, 8, 22));
    });
  });
}
