import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_note_app/region/night_premium_config.dart';
import 'package:flutter_note_app/region/th/hourly_wage_cal_th.dart';
import 'package:flutter_note_app/region/th/monthly_wage_cal_th.dart';
import 'package:flutter_note_app/region/th/th_overtime_rates.dart';
import 'package:flutter_note_app/region/th/th_region_module.dart';
import 'package:flutter_note_app/utils/country_provider.dart';
import 'package:flutter_note_app/utils/work_day_type_constants.dart';

void main() {
  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await CountryProvider.instance.commitCountrySelection(AppCountry.thailand);
  });

  group('MonthlyWageCalTH', () {
    test('weekday: OT after 8h at 1.5x', () {
      final r = MonthlyWageCalTH.calculateMonthlyWageAndOvertime(
        workDayType: WorkDayTypeConstants.normalDay,
        totalHours: 10,
        hourlySalary: 100,
      );
      expect(r['overtimeWage'], 300.0);
    });

    test('rest day monthly: 1.0 within 8 + 3.0 after', () {
      final r = MonthlyWageCalTH.calculateMonthlyWageAndOvertime(
        workDayType: WorkDayTypeConstants.scheduledOff,
        totalHours: 10,
        hourlySalary: 100,
      );
      expect(r['overtimeWage'], 1400.0);
    });

    test('rest day monthly: tier split follows normalHours', () {
      final r = MonthlyWageCalTH.calculateMonthlyWageAndOvertime(
        workDayType: WorkDayTypeConstants.scheduledOff,
        totalHours: 10,
        hourlySalary: 100,
        normalHours: 7,
      );
      // 7*100*1.0 + 3*100*3.0 = 700 + 900 = 1600
      expect(r['overtimeWage'], 1600.0);
    });

    test('public holiday monthly uses own rates', () {
      final hol = MonthlyWageCalTH.calculateMonthlyWageAndOvertime(
        workDayType: WorkDayTypeConstants.publicHoliday,
        totalHours: 10,
        hourlySalary: 100,
      );
      expect(hol['overtimeWage'], 1400.0);
    });

    test('custom monthly rest rates', () {
      final r = MonthlyWageCalTH.calculateMonthlyWageAndOvertime(
        workDayType: WorkDayTypeConstants.scheduledOff,
        totalHours: 10,
        hourlySalary: 100,
        rates: const ThOvertimeRates(
          monthlyRestWithin8: 1.5,
          monthlyRestAfter8: 2.0,
        ),
      );
      // 8*100*1.5 + 2*100*2 = 1200 + 400 = 1600
      expect(r['overtimeWage'], 1600.0);
    });

    test('legacy mandatoryOff is treated as rest day', () {
      final rest = MonthlyWageCalTH.calculateMonthlyWageAndOvertime(
        workDayType: WorkDayTypeConstants.scheduledOff,
        totalHours: 10,
        hourlySalary: 100,
      );
      final legacy = MonthlyWageCalTH.calculateMonthlyWageAndOvertime(
        workDayType: WorkDayTypeConstants.mandatoryOff,
        totalHours: 10,
        hourlySalary: 100,
      );
      expect(legacy['overtimeWage'], rest['overtimeWage']);
    });
  });

  group('HourlyWageCalTH', () {
    test('weekday: normal 1.0 + OT 1.5', () {
      final r = HourlyWageCalTH.calculateHourlyWageAndOvertime(
        workDayType: WorkDayTypeConstants.normalDay,
        totalHours: 10,
        agreedHourlyWage: 100,
      );
      expect(r['normalWage'], 800.0);
      expect(r['overtimeWage'], 300.0);
      expect(r['totalWage'], 1100.0);
    });

    test('rest day hourly: 2.0 within 8 + 3.0 after', () {
      final r = HourlyWageCalTH.calculateHourlyWageAndOvertime(
        workDayType: WorkDayTypeConstants.scheduledOff,
        totalHours: 10,
        agreedHourlyWage: 100,
      );
      expect(r['normalWage'], 0.0);
      expect(r['overtimeWage'], 2200.0);
    });

    test('rest day hourly: tier split follows normalHours', () {
      final r = HourlyWageCalTH.calculateHourlyWageAndOvertime(
        workDayType: WorkDayTypeConstants.scheduledOff,
        totalHours: 10,
        agreedHourlyWage: 100,
        normalHours: 7,
      );
      // 7*100*2.0 + 3*100*3.0 = 1400 + 900 = 2300
      expect(r['normalWage'], 0.0);
      expect(r['overtimeWage'], 2300.0);
    });

    test('holiday hourly uses own rates', () {
      final hol = HourlyWageCalTH.calculateHourlyWageAndOvertime(
        workDayType: WorkDayTypeConstants.publicHoliday,
        totalHours: 5,
        agreedHourlyWage: 50,
      );
      expect(hol['overtimeWage'], 500.0);
    });

    test('per-job custom hourly rates', () {
      final r = HourlyWageCalTH.calculateHourlyWageAndOvertime(
        workDayType: WorkDayTypeConstants.scheduledOff,
        totalHours: 8,
        agreedHourlyWage: 100,
        rates: const ThOvertimeRates(hourlyRestWithin8: 2.5),
      );
      expect(r['overtimeWage'], 2000.0); // 8*100*2.5
    });

    test('legacy mandatoryOff is treated as rest day', () {
      final rest = HourlyWageCalTH.calculateHourlyWageAndOvertime(
        workDayType: WorkDayTypeConstants.scheduledOff,
        totalHours: 10,
        agreedHourlyWage: 100,
      );
      final legacy = HourlyWageCalTH.calculateHourlyWageAndOvertime(
        workDayType: WorkDayTypeConstants.mandatoryOff,
        totalHours: 10,
        agreedHourlyWage: 100,
      );
      expect(legacy['overtimeWage'], rest['overtimeWage']);
      expect(legacy['normalWage'], rest['normalWage']);
    });

    test('night premium when enabled', () {
      final r = HourlyWageCalTH.calculateHourlyWageAndOvertime(
        workDayType: WorkDayTypeConstants.normalDay,
        totalHours: 8,
        agreedHourlyWage: 100,
        lateNightHours: 2,
        rates: const ThOvertimeRates(
          night: NightPremiumConfig(enabled: true, rate: 0.5),
        ),
      );
      expect(r['normalWage'], 800.0);
      expect(r['lateNightWage'], 100.0);
      expect(r['overtimeWage'], 100.0);
      expect(r['totalWage'], 900.0);
    });

    test('night premium ignored when disabled', () {
      final r = HourlyWageCalTH.calculateHourlyWageAndOvertime(
        workDayType: WorkDayTypeConstants.normalDay,
        totalHours: 8,
        agreedHourlyWage: 100,
        lateNightHours: 2,
        rates: const ThOvertimeRates(
          night: NightPremiumConfig(enabled: false, rate: 0.5),
        ),
      );
      expect(r['lateNightWage'], 0.0);
      expect(r['overtimeWage'], 0.0);
      expect(r['totalWage'], 800.0);
    });
  });

  group('ThOvertimeRates persistence', () {
    test('saveAll / load roundtrip', () async {
      const custom = ThOvertimeRates(
        weekdayOt: 1.8,
        hourlyRestWithin8: 2.2,
        monthlyHolidayAfter8: 3.5,
      );
      await ThOvertimeRates.saveAll(custom);
      final loaded = await ThOvertimeRates.load();
      expect(loaded.weekdayOt, 1.8);
      expect(loaded.hourlyRestWithin8, 2.2);
      expect(loaded.monthlyHolidayAfter8, 3.5);
      expect(loaded.hourlyHolidayWithin8, 2.0); // default
    });

    test('job map roundtrip', () {
      const rates = ThOvertimeRates(weekdayOt: 1.7, hourlyHolidayAfter8: 4.0);
      final job = <String, dynamic>{'id': 'j1', 'name': 'A'};
      job.addAll(rates.toJobFields());
      final parsed = ThOvertimeRates.fromJobMap(job);
      expect(parsed.weekdayOt, 1.7);
      expect(parsed.hourlyHolidayAfter8, 4.0);
    });

    test('module uses global rates after refresh', () async {
      await ThOvertimeRates.saveAll(const ThOvertimeRates(weekdayOt: 2.0));
      final module = ThRegionModule();
      await module.refreshRuntimeSettings();
      final r = module.calculateMonthlyOvertime(
        workDayType: WorkDayTypeConstants.normalDay,
        totalHours: 9,
        hourlySalary: 100,
      );
      expect(r['overtimeWage'], 200.0); // 1h * 100 * 2.0
    });

    test('mandatoryOff overtime minutes match rest day', () {
      final module = ThRegionModule();
      final rest = module.calculateHourlyOvertimeMinutes(
        workDayType: WorkDayTypeConstants.scheduledOff,
        durationMinutes: 600,
      );
      final legacy = module.calculateHourlyOvertimeMinutes(
        workDayType: WorkDayTypeConstants.mandatoryOff,
        durationMinutes: 600,
      );
      expect(legacy, rest);
      expect(legacy, 600);
    });
  });
}
