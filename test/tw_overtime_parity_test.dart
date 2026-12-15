import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_note_app/region/tw/tw_region_module.dart';
import 'package:flutter_note_app/region/tw/tw_overtime_rates.dart';
import 'package:flutter_note_app/region/tw/hourly_wage_cal_tw.dart';
import 'package:flutter_note_app/region/tw/monthly_wage_cal_tw.dart';
import 'package:flutter_note_app/utils/country_provider.dart';
import 'package:flutter_note_app/utils/work_day_type_constants.dart';

/// 对比「纯 legalDefaults」与「空 SP → seed → module.load」是否完全一致。
void main() {
  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await CountryProvider.instance.commitCountrySelection(AppCountry.taiwan);
  });

  test('module after initialize matches legalDefaults for all day types', () async {
    final module = TwRegionModule();
    await module.initialize();

    const rate = 187.5;
    final cases = <(int, double, bool)>[
      (WorkDayTypeConstants.normalDay, 10, false),
      (WorkDayTypeConstants.normalDay, 12, false),
      (WorkDayTypeConstants.scheduledOff, 6, false),
      (WorkDayTypeConstants.scheduledOff, 10, false),
      (WorkDayTypeConstants.publicHoliday, 5, false),
      (WorkDayTypeConstants.publicHoliday, 10, false),
      (WorkDayTypeConstants.mandatoryOff, 5, false),
      (WorkDayTypeConstants.mandatoryOff, 10, false),
      (WorkDayTypeConstants.normalDay, 10, true),
      (WorkDayTypeConstants.publicHoliday, 10, true),
      (WorkDayTypeConstants.mandatoryOff, 10, true),
      (WorkDayTypeConstants.scheduledOff, 10, true),
    ];

    for (final c in cases) {
      final type = c.$1;
      final hours = c.$2;
      final emergency = c.$3;

      final viaModule = module.calculateMonthlyOvertime(
        workDayType: type,
        totalHours: hours,
        hourlySalary: rate,
        isEmergency: emergency,
      );
      final viaDefaults = emergency
          ? MonthlyWageCalTW.calculateEmergencyAttendanceOvertime(
              workDayType: type,
              totalHours: hours,
              hourlySalary: rate,
              rates: TwOvertimeRates.legalDefaults,
            )
          : MonthlyWageCalTW.calculateMonthlyWageAndOvertime(
              workDayType: type,
              totalHours: hours,
              hourlySalary: rate,
              rates: TwOvertimeRates.legalDefaults,
            );
      expect(viaModule['overtimeWage'], viaDefaults['overtimeWage'],
          reason: 'monthly type=$type h=$hours em=$emergency wage');
      expect(viaModule['overtimeWageFormula'], viaDefaults['overtimeWageFormula'],
          reason: 'monthly type=$type h=$hours em=$emergency formula');
    }

    for (final type in [
      WorkDayTypeConstants.normalDay,
      WorkDayTypeConstants.scheduledOff,
      WorkDayTypeConstants.publicHoliday,
      WorkDayTypeConstants.mandatoryOff,
    ]) {
      for (final hours in [5.0, 8.0, 10.0, 12.0]) {
        final viaModule = module.calculateHourlyWage(
          workDayType: type,
          totalHours: hours,
          agreedHourlyWage: rate,
        );
        final viaDefaults = HourlyWageCalTW.calculateHourlyWageAndOvertime(
          workDayType: type,
          totalHours: hours,
          agreedHourlyWage: rate,
          rates: TwOvertimeRates.legalDefaults,
        );
        expect(viaModule['normalWage'], viaDefaults['normalWage'],
            reason: 'hourly type=$type h=$hours normal');
        expect(viaModule['overtimeWage'], viaDefaults['overtimeWage'],
            reason: 'hourly type=$type h=$hours ot');
        expect(viaModule['overtimeWageFormula'], viaDefaults['overtimeWageFormula'],
            reason: 'hourly type=$type h=$hours formula');
      }
    }
  });
}
