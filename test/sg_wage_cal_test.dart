import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_note_app/utils/country_provider.dart';
import 'package:flutter_note_app/utils/work_day_type_constants.dart';
import 'package:flutter_note_app/region/region_factory.dart';
import 'package:flutter_note_app/region/sg/hourly_wage_cal_sg.dart';
import 'package:flutter_note_app/region/sg/monthly_wage_cal_sg.dart';
import 'package:flutter_note_app/region/sg/sg_labels.dart';
import 'package:flutter_note_app/region/sg/sg_overtime_rates.dart';
import 'package:flutter_note_app/region/sg/sg_salary_params.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await CountryProvider.instance
        .commitCountrySelection(AppCountry.singapore);
  });

  group('SgSalaryParams formulas', () {
    test('hourly and daily from monthly 2600 / 5 days', () {
      expect(
        SgSalaryParams.monthlyToHourly(2600),
        closeTo(13.63636, 0.001),
      );
      expect(SgSalaryParams.monthlyToDaily(2600, 5), 120.0);
      // hourly×8 ≠ daily (5-day)
      expect(SgSalaryParams.monthlyToHourly(2600) * 8, isNot(120.0));
    });
  });

  group('HourlyWageCalSG weekday', () {
    test('N=8 H=10 → normal 8 + OT 2×1.5', () {
      final r = HourlyWageCalSG.calculateHourlyWageAndOvertime(
        workDayType: WorkDayTypeConstants.normalDay,
        totalHours: 10,
        agreedHourlyWage: 10,
        dailyRate: 120,
        normalHours: 8,
      );
      expect(r['normalWage'], 80.0);
      expect(r['overtimeWage'], 30.0);
    });
  });

  group('HourlyWageCalSG rest day uses dailyRate not hourly×N', () {
    test('H=4 → 1 × daily 120 (not 80)', () {
      final r = HourlyWageCalSG.calculateHourlyWageAndOvertime(
        workDayType: WorkDayTypeConstants.scheduledOff,
        totalHours: 4,
        agreedHourlyWage: 10,
        dailyRate: 120,
        normalHours: 8,
      );
      expect(r['overtimeWage'], 120.0);
    });

    test('H=5 → 2 × daily 120', () {
      final r = HourlyWageCalSG.calculateHourlyWageAndOvertime(
        workDayType: WorkDayTypeConstants.scheduledOff,
        totalHours: 5,
        agreedHourlyWage: 10,
        dailyRate: 120,
        normalHours: 8,
      );
      expect(r['overtimeWage'], 240.0);
    });

    test('H=10 → 2×daily + 2h×1.5×hourly', () {
      final r = HourlyWageCalSG.calculateHourlyWageAndOvertime(
        workDayType: WorkDayTypeConstants.scheduledOff,
        totalHours: 10,
        agreedHourlyWage: 10,
        dailyRate: 120,
        normalHours: 8,
      );
      // 240 + 30
      expect(r['overtimeWage'], 270.0);
    });
  });

  group('HourlyWageCalSG off day', () {
    test('H=5 → all hours ×1.5×hourly (not rest day 2×daily)', () {
      final r = HourlyWageCalSG.calculateHourlyWageAndOvertime(
        workDayType: WorkDayTypeConstants.mandatoryOff,
        totalHours: 5,
        agreedHourlyWage: 10,
        dailyRate: 120,
        normalHours: 8,
      );
      expect(r['normalWage'], 0.0);
      expect(r['overtimeWage'], 75.0); // 10×1.5×5
    });
  });

  group('HourlyWageCalSG public holiday (hourly mode)', () {
    test('hours + extra day + OT beyond N', () {
      final r = HourlyWageCalSG.calculateHourlyWageAndOvertime(
        workDayType: WorkDayTypeConstants.publicHoliday,
        totalHours: 10,
        agreedHourlyWage: 10,
        dailyRate: 120,
        normalHours: 8,
      );
      // normal 8×10=80; OT = 1×120 + 2×1.5×10 = 150
      expect(r['normalWage'], 80.0);
      expect(r['overtimeWage'], 150.0);
      expect(r['totalWage'], 230.0);
    });

    test('exactly N hours: hours pay + extra day, no hour OT', () {
      final r = HourlyWageCalSG.calculateHourlyWageAndOvertime(
        workDayType: WorkDayTypeConstants.publicHoliday,
        totalHours: 8,
        agreedHourlyWage: 10,
        dailyRate: 120,
        normalHours: 8,
      );
      expect(r['normalWage'], 80.0);
      expect(r['overtimeWage'], 120.0);
      expect(r['totalWage'], 200.0);
    });
  });

  group('MonthlyWageCalSG public holiday', () {
    test('extra daily + OT beyond N', () {
      final r = MonthlyWageCalSG.calculateMonthlyWageAndOvertime(
        workDayType: WorkDayTypeConstants.publicHoliday,
        totalHours: 10,
        hourlySalary: 10,
        dailyRate: 120,
        normalHours: 8,
      );
      expect(r['normalWage'], 0.0);
      // 120 + 30
      expect(r['overtimeWage'], 150.0);
    });
  });

  group('SgRegionModule defaults', () {
    test('Sat Off day; Sun Rest day', () {
      final map = RegionFactory.current.defaultWeekdayTypeMap;
      expect(map[6], WorkDayTypeConstants.mandatoryOff);
      expect(map[7], WorkDayTypeConstants.scheduledOff);
      for (var d = 1; d <= 5; d++) {
        expect(map[d], WorkDayTypeConstants.normalDay);
      }
    });

    test('has Off day in workDayTypeDefs', () {
      final defs = RegionFactory.current.workDayTypeDefs;
      expect(
        defs.any((d) => d.value == WorkDayTypeConstants.mandatoryOff),
        isTrue,
      );
      expect(
        defs.any((d) => d.value == WorkDayTypeConstants.scheduledOff),
        isTrue,
      );
    });
  });

  group('SgLabels', () {
    test('formula follows rates', () {
      const rates = SgOvertimeRates(weekdayOtRate: 2.0);
      final text = SgLabels.monthlyFormula(
        WorkDayTypeConstants.normalDay,
        rates: rates,
      );
      expect(text.contains('2'), isTrue);
    });
  });
}
