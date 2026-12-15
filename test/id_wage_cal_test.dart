import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_note_app/utils/country_provider.dart';
import 'package:flutter_note_app/utils/work_day_type_constants.dart';
import 'package:flutter_note_app/region/id/hourly_wage_cal_id.dart';
import 'package:flutter_note_app/region/id/monthly_wage_cal_id.dart';
import 'package:flutter_note_app/region/id/id_labels.dart';
import 'package:flutter_note_app/region/id/id_overtime_rates.dart';
import 'package:flutter_note_app/region/night_premium_config.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await CountryProvider.instance
        .commitCountrySelection(AppCountry.indonesia);
  });

  group('HourlyWageCalID weekday', () {
    test('N=8 H=11 → normal 8 + OT 1×1.5 + 2×2', () {
      final r = HourlyWageCalID.calculateHourlyWageAndOvertime(
        workDayType: WorkDayTypeConstants.normalDay,
        totalHours: 11,
        agreedHourlyWage: 100,
        normalHours: 8,
      );
      expect(r['normalWage'], 800.0);
      expect(r['overtimeWage'], 550.0);
      expect(r['totalWage'], 1350.0);
    });

    test('N=7 H=10 → OT 3h = 1.5+2+2', () {
      final r = HourlyWageCalID.calculateHourlyWageAndOvertime(
        workDayType: WorkDayTypeConstants.normalDay,
        totalHours: 10,
        agreedHourlyWage: 100,
        normalHours: 7,
      );
      expect(r['normalWage'], 700.0);
      expect(r['overtimeWage'], 550.0);
    });
  });

  group('HourlyWageCalID rest/holiday', () {
    test('5-day style N=8 H=10 → 8×2 + 1×3 + 1×4', () {
      final r = HourlyWageCalID.calculateHourlyWageAndOvertime(
        workDayType: WorkDayTypeConstants.scheduledOff,
        totalHours: 10,
        agreedHourlyWage: 100,
        normalHours: 8,
      );
      expect(r['normalWage'], 0.0);
      expect(r['overtimeWage'], 2300.0);
    });

    test('6-day style N=7 H=10 → 7×2 + 1×3 + 2×4', () {
      final r = HourlyWageCalID.calculateHourlyWageAndOvertime(
        workDayType: WorkDayTypeConstants.publicHoliday,
        totalHours: 10,
        agreedHourlyWage: 100,
        normalHours: 7,
      );
      expect(r['overtimeWage'], 2500.0);
    });

    test('short day N=5 H=8 → 5×2 + 1×3 + 2×4', () {
      final r = HourlyWageCalID.calculateHourlyWageAndOvertime(
        workDayType: WorkDayTypeConstants.scheduledOff,
        totalHours: 8,
        agreedHourlyWage: 100,
        normalHours: 5,
      );
      expect(r['overtimeWage'], 2100.0);
    });

    test('requiredHours=0 falls back to N=8', () {
      final r = HourlyWageCalID.calculateHourlyWageAndOvertime(
        workDayType: WorkDayTypeConstants.scheduledOff,
        totalHours: 9,
        agreedHourlyWage: 100,
        normalHours: 0,
      );
      expect(r['overtimeWage'], 1900.0);
    });
  });

  group('MonthlyWageCalID', () {
    test('weekday OT only, no normal wage', () {
      final r = MonthlyWageCalID.calculateMonthlyWageAndOvertime(
        workDayType: WorkDayTypeConstants.normalDay,
        totalHours: 10,
        hourlySalary: 100,
        normalHours: 8,
      );
      expect(r['normalWage'], 0.0);
      expect(r['overtimeWage'], 350.0);
    });
  });

  group('IdOvertimeRates', () {
    test('persist and load', () async {
      final withNight = IdOvertimeRates.legalDefaults.copyWith(
        night: const NightPremiumConfig(enabled: true, rate: 0.5),
      );
      await IdOvertimeRates.saveAll(withNight);
      final loaded = await IdOvertimeRates.load();
      expect(loaded.weekdayFirstHour, 1.5);
      expect(loaded.weekdayAfterFirst, 2.0);
      expect(loaded.night.enabled, isTrue);
      expect(loaded.night.rate, 0.5);
    });

    test('load defaults night rate to 0.5 when unset', () async {
      SharedPreferences.setMockInitialValues({});
      final loaded = await IdOvertimeRates.load();
      expect(loaded.night.enabled, isFalse);
      expect(loaded.night.rate, 0.5);
    });

    test('custom multipliers persist', () async {
      final custom = IdOvertimeRates.legalDefaults.copyWith(
        weekdayFirstHour: 1.75,
        restWithinN: 2.5,
        holidayWithinN: 2.25,
      );
      await IdOvertimeRates.saveAll(custom);
      final loaded = await IdOvertimeRates.load();
      expect(loaded.weekdayFirstHour, 1.75);
      expect(loaded.restWithinN, 2.5);
      expect(loaded.holidayWithinN, 2.25);
    });
  });

  group('rest vs holiday rates', () {
    test('different tiers yield different pay', () {
      final rates = IdOvertimeRates.legalDefaults.copyWith(
        restWithinN: 2.0,
        holidayWithinN: 3.0,
      );
      final rest = HourlyWageCalID.calculateHourlyWageAndOvertime(
        workDayType: WorkDayTypeConstants.scheduledOff,
        totalHours: 8,
        agreedHourlyWage: 100,
        normalHours: 8,
        rates: rates,
      );
      final ph = HourlyWageCalID.calculateHourlyWageAndOvertime(
        workDayType: WorkDayTypeConstants.publicHoliday,
        totalHours: 8,
        agreedHourlyWage: 100,
        normalHours: 8,
        rates: rates,
      );
      expect(rest['overtimeWage'], 1600.0); // 8×2×100
      expect(ph['overtimeWage'], 2400.0); // 8×3×100
    });
  });

  group('night premium', () {
    test('weekday OT + night add-on', () {
      final rates = IdOvertimeRates.legalDefaults.copyWith(
        night: const NightPremiumConfig(enabled: true, rate: 0.5),
      );
      final r = HourlyWageCalID.calculateHourlyWageAndOvertime(
        workDayType: WorkDayTypeConstants.normalDay,
        totalHours: 9,
        agreedHourlyWage: 100,
        normalHours: 8,
        lateNightHours: 2,
        rates: rates,
      );
      // OT 1h × 1.5 × 100 = 150; night 2 × 100 × 0.5 = 100（并入 overtimeWage）
      expect(r['lateNightWage'], 100.0);
      expect(r['overtimeWage'], 250.0);
      expect(r['totalWage'], 800.0 + 250.0);
    });

    test('÷173 fractional hourly + night stays integer IDR', () {
      final rates = IdOvertimeRates.legalDefaults.copyWith(
        night: const NightPremiumConfig(enabled: true, rate: 0.5),
      );
      final hourly = 5000000 / 173; // ≈ 28901.734...
      final r = HourlyWageCalID.calculateHourlyWageAndOvertime(
        workDayType: WorkDayTypeConstants.normalDay,
        totalHours: 9,
        agreedHourlyWage: hourly,
        normalHours: 8,
        lateNightHours: 2,
        rates: rates,
      );
      for (final key in [
        'normalWage',
        'overtimeWage',
        'lateNightWage',
        'totalWage',
      ]) {
        final v = (r[key] as num).toDouble();
        expect(v, v.roundToDouble(), reason: '$key must be whole Rupiah');
      }
    });
  });

  group('IdLabels rates', () {
    test('formula uses live rates', () {
      final rates = IdOvertimeRates.legalDefaults.copyWith(
        weekdayFirstHour: 1.75,
        weekdayAfterFirst: 2.25,
      );
      final text = IdLabels.monthlyFormula(
        WorkDayTypeConstants.normalDay,
        rates: rates,
      );
      expect(text.contains('1.75'), isTrue);
      expect(text.contains('2.25'), isTrue);
    });
  });
}
