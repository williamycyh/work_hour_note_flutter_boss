import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_note_app/region/th/hourly_wage_cal_th.dart';
import 'package:flutter_note_app/region/th/monthly_wage_cal_th.dart';
import 'package:flutter_note_app/utils/country_provider.dart';
import 'package:flutter_note_app/utils/work_day_type_constants.dart';

/// 泰国加班费场景用例（时薪 50、默认应工时 8、夜班关闭）。
void main() {
  const wage = 50.0;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await CountryProvider.instance.commitCountrySelection(AppCountry.thailand);
  });

  double hourlyTotal({
    required int dayType,
    required double hours,
    double normalHours = 8.0,
  }) {
    final r = HourlyWageCalTH.calculateHourlyWageAndOvertime(
      workDayType: dayType,
      totalHours: hours,
      agreedHourlyWage: wage,
      normalHours: normalHours,
    );
    return (r['totalWage'] as num).toDouble();
  }

  double monthlyOt({
    required int dayType,
    required double hours,
    double normalHours = 8.0,
  }) {
    final r = MonthlyWageCalTH.calculateMonthlyWageAndOvertime(
      workDayType: dayType,
      totalHours: hours,
      hourlySalary: wage,
      normalHours: normalHours,
    );
    return (r['overtimeWage'] as num).toDouble();
  }

  group('Hourly · Normal Workday', () {
    test('8h → 400', () {
      expect(
        hourlyTotal(dayType: WorkDayTypeConstants.normalDay, hours: 8),
        400.0,
      );
    });

    test('10h → 550 (8 normal + 2×1.5)', () {
      expect(
        hourlyTotal(dayType: WorkDayTypeConstants.normalDay, hours: 10),
        550.0,
      );
    });

    test('normalHours=7, work 8h → 425', () {
      expect(
        hourlyTotal(
          dayType: WorkDayTypeConstants.normalDay,
          hours: 8,
          normalHours: 7,
        ),
        425.0,
      );
    });

    test('normalHours=7, work 9h → 500', () {
      expect(
        hourlyTotal(
          dayType: WorkDayTypeConstants.normalDay,
          hours: 9,
          normalHours: 7,
        ),
        500.0,
      );
    });

    test('Mon–Fri 8h×5 → 2000 (sum of daily)', () {
      var sum = 0.0;
      for (var i = 0; i < 5; i++) {
        sum += hourlyTotal(dayType: WorkDayTypeConstants.normalDay, hours: 8);
      }
      expect(sum, 2000.0);
    });

    test('Mon–Thu 10h + Fri 8h → 2600 (sum of daily)', () {
      var sum = 0.0;
      for (var i = 0; i < 4; i++) {
        sum += hourlyTotal(dayType: WorkDayTypeConstants.normalDay, hours: 10);
      }
      sum += hourlyTotal(dayType: WorkDayTypeConstants.normalDay, hours: 8);
      expect(sum, 2600.0);
    });

    test('6h → 300', () {
      expect(
        hourlyTotal(dayType: WorkDayTypeConstants.normalDay, hours: 6),
        300.0,
      );
    });

    test('12h → 700', () {
      expect(
        hourlyTotal(dayType: WorkDayTypeConstants.normalDay, hours: 12),
        700.0,
      );
    });
  });

  group('Hourly · Rest Day', () {
    test('8h → 800 (all ×2)', () {
      expect(
        hourlyTotal(dayType: WorkDayTypeConstants.scheduledOff, hours: 8),
        800.0,
      );
    });

    test('10h → 1100 (8×2 + 2×3)', () {
      expect(
        hourlyTotal(dayType: WorkDayTypeConstants.scheduledOff, hours: 10),
        1100.0,
      );
    });

    test('12h → 1400 (8×2 + 4×3)', () {
      expect(
        hourlyTotal(dayType: WorkDayTypeConstants.scheduledOff, hours: 12),
        1400.0,
      );
    });

    test('night shift 8h, night premium off → still 800', () {
      // 22:00–06:00 = 8h；默认关闭夜班加给，不算额外倍率
      expect(
        hourlyTotal(dayType: WorkDayTypeConstants.scheduledOff, hours: 8),
        800.0,
      );
    });

    test('18:00–04:00 = 10h → 1100', () {
      expect(
        hourlyTotal(dayType: WorkDayTypeConstants.scheduledOff, hours: 10),
        1100.0,
      );
    });
  });

  group('Hourly · Public Holiday', () {
    test('8h → 800', () {
      expect(
        hourlyTotal(dayType: WorkDayTypeConstants.publicHoliday, hours: 8),
        800.0,
      );
    });

    test('10h → 1100', () {
      expect(
        hourlyTotal(dayType: WorkDayTypeConstants.publicHoliday, hours: 10),
        1100.0,
      );
    });

    test('12h → 1400', () {
      expect(
        hourlyTotal(dayType: WorkDayTypeConstants.publicHoliday, hours: 12),
        1400.0,
      );
    });

    test('night 8h, night premium off → 800', () {
      expect(
        hourlyTotal(dayType: WorkDayTypeConstants.publicHoliday, hours: 8),
        800.0,
      );
    });
  });

  group('Monthly', () {
    test('weekday 8h → OT 0', () {
      expect(monthlyOt(dayType: WorkDayTypeConstants.normalDay, hours: 8), 0.0);
    });

    test('weekday 10h → OT 150', () {
      expect(
        monthlyOt(dayType: WorkDayTypeConstants.normalDay, hours: 10),
        150.0,
      );
    });

    test('rest 8h → OT 400 (extra ×1)', () {
      expect(
        monthlyOt(dayType: WorkDayTypeConstants.scheduledOff, hours: 8),
        400.0,
      );
    });

    test('rest 10h → OT 700 (8×1 + 2×3)', () {
      expect(
        monthlyOt(dayType: WorkDayTypeConstants.scheduledOff, hours: 10),
        700.0,
      );
    });

    test('holiday 8h → OT 400', () {
      expect(
        monthlyOt(dayType: WorkDayTypeConstants.publicHoliday, hours: 8),
        400.0,
      );
    });

    test('holiday 10h → OT 700', () {
      expect(
        monthlyOt(dayType: WorkDayTypeConstants.publicHoliday, hours: 10),
        700.0,
      );
    });
  });

  group('Boundary', () {
    test('exactly 8h → 400, no OT', () {
      expect(
        hourlyTotal(dayType: WorkDayTypeConstants.normalDay, hours: 8),
        400.0,
      );
    });

    test('8h 1min → ≈401.25', () {
      final hours = 8 + 1 / 60.0;
      final total = hourlyTotal(
        dayType: WorkDayTypeConstants.normalDay,
        hours: hours,
      );
      expect(total, closeTo(401.25, 0.01));
    });

    test('normalHours=6, work 10h → 600', () {
      expect(
        hourlyTotal(
          dayType: WorkDayTypeConstants.normalDay,
          hours: 10,
          normalHours: 6,
        ),
        600.0,
      );
    });
  });

  /// 记加班模式：休息日应工时默认为 0，输入的加班小时=当天总工时=当天加班时数。
  group('先算加班时数再套倍率', () {
    test('平日：总10h 应上8 → 加班2h ×1.5', () {
      // 记加班输入2 → totalHours=10
      expect(
        monthlyOt(
          dayType: WorkDayTypeConstants.normalDay,
          hours: 10,
          normalHours: 8,
        ),
        150.0,
      );
    });

    test('休息日：输入加班2h（应上排班0）→ 加班2h 全在应上8以内 ×1（月薪额外）', () {
      final totalHours = 2.0; // overtimeHoursToTotalHours(rest)=2
      final requiredFromDialog = 0.0; // getRequiredHours(rest)=0
      expect(
        monthlyOt(
          dayType: WorkDayTypeConstants.scheduledOff,
          hours: totalHours,
          normalHours: requiredFromDialog,
        ),
        100.0, // 2 × 50 × 1，绝不是 ×3
      );
    });

    test('休息日：输入加班10h（应上排班0）→ 8×1 + 2×3', () {
      expect(
        monthlyOt(
          dayType: WorkDayTypeConstants.scheduledOff,
          hours: 10,
          normalHours: 0,
        ),
        700.0,
      );
    });

    test('时薪休息日：加班2h → ×2', () {
      expect(
        hourlyTotal(
          dayType: WorkDayTypeConstants.scheduledOff,
          hours: 2,
          normalHours: 0,
        ),
        200.0,
      );
    });
  });
}
