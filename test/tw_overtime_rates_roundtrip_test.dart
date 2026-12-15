import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_note_app/region/tw/tw_overtime_rates.dart';
import 'package:flutter_note_app/region/tw/hourly_wage_cal_tw.dart';
import 'package:flutter_note_app/region/tw/monthly_wage_cal_tw.dart';
import 'package:flutter_note_app/utils/work_day_type_constants.dart';
import 'package:flutter_note_app/utils/country_provider.dart';

void main() {
  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await CountryProvider.instance.commitCountrySelection(AppCountry.taiwan);
  });

  test('SP seed keeps exact 4/3 and apply path', () async {
    final loaded = await TwOvertimeRates.load();
    expect(loaded.weekdayOtFirst2, 4 / 3);
    expect(TwOvertimeRates.apply(200, loaded.weekdayOtFirst2), (200 * 4) / 3);
    expect(TwOvertimeRates.formulaToken(loaded.weekdayOtFirst2), '4/3');

    final loaded2 = await TwOvertimeRates.load();
    expect(loaded2.weekdayOtFirst2, 4 / 3);
  });

  test('edit dialog toString round-trip keeps 4/3', () async {
    final loaded = await TwOvertimeRates.load();
    final edited = double.parse(loaded.weekdayOtFirst2.toString());
    await TwOvertimeRates.saveWeekdayOtFirst2(edited);
    final again = await TwOvertimeRates.load();
    expect(again.weekdayOtFirst2, 4 / 3);
    expect(TwOvertimeRates.formulaToken(again.weekdayOtFirst2), '4/3');
  });

  test('parseInput is literal decimal', () {
    expect(TwOvertimeRates.parseInput('1.34'), 1.34);
    expect(TwOvertimeRates.parseInput('1.5'), 1.5);
    expect(TwOvertimeRates.displayToken(4 / 3), '1.34');
  });

  test('default rates match hard-coded legalDefaults calc', () {
    const rate = 200.0;
    final a = HourlyWageCalTW.calculateHourlyWageAndOvertime(
      workDayType: WorkDayTypeConstants.normalDay,
      totalHours: 12,
      agreedHourlyWage: rate,
    );
    final b = HourlyWageCalTW.calculateHourlyWageAndOvertime(
      workDayType: WorkDayTypeConstants.normalDay,
      totalHours: 12,
      agreedHourlyWage: rate,
      rates: TwOvertimeRates.legalDefaults,
    );
    expect(a['overtimeWage'], b['overtimeWage']);
    expect(a['overtimeWageFormula'], b['overtimeWageFormula']);

    final m1 = MonthlyWageCalTW.calculateMonthlyWageAndOvertime(
      workDayType: WorkDayTypeConstants.scheduledOff,
      totalHours: 10,
      hourlySalary: rate,
    );
    final m2 = MonthlyWageCalTW.calculateMonthlyWageAndOvertime(
      workDayType: WorkDayTypeConstants.scheduledOff,
      totalHours: 10,
      hourlySalary: rate,
      rates: const TwOvertimeRates(restDayOtFirst2: 1.5), // custom
    );
    expect(m1['overtimeWage'] != m2['overtimeWage'], true);
  });

  test('custom rate changes result; reload from SP applies', () async {
    await TwOvertimeRates.load();
    await TwOvertimeRates.saveWeekdayOtFirst2(1.5);
    await TwOvertimeRates.saveWeekdayOtAfter2(2.0);
    final rates = await TwOvertimeRates.load();
    final r = HourlyWageCalTW.calculateHourlyWageAndOvertime(
      workDayType: WorkDayTypeConstants.normalDay,
      totalHours: 10,
      agreedHourlyWage: 200,
      rates: rates,
    );
    // 2h * 200 * 1.5 = 600
    expect(r['overtimeWage'], 600.0);
  });
}
