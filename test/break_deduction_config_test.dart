import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_note_app/utils/break_deduction_config.dart';
import 'package:flutter_note_app/utils/country_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> seedCountry(AppCountry country) async {
    BreakDeductionConfig.resetCacheForTesting();
    SharedPreferences.setMockInitialValues({});
    await CountryProvider.instance.commitCountrySelection(country);
  }

  group('BreakDeductionConfig', () {
    test('TW defaults: 4h→30min, 8h→60min', () async {
      await seedCountry(AppCountry.taiwan);
      await BreakDeductionConfig.ensureLoaded();

      expect(BreakDeductionConfig.mode, BreakDeductionMode.custom);
      expect(BreakDeductionConfig.deductMinutes(3 * 60), 0);
      expect(BreakDeductionConfig.deductMinutes(4 * 60), 30);
      expect(BreakDeductionConfig.deductMinutes(6 * 60), 30);
      expect(BreakDeductionConfig.deductMinutes(8 * 60), 60);
      expect(BreakDeductionConfig.deductMinutes(10 * 60), 60);
    });

    test('JP defaults: 6h→45min, 8h→60min', () async {
      await seedCountry(AppCountry.japan);
      await BreakDeductionConfig.ensureLoaded();

      expect(BreakDeductionConfig.deductMinutes(5 * 60 + 59), 0);
      expect(BreakDeductionConfig.deductMinutes(6 * 60), 45);
      expect(BreakDeductionConfig.deductMinutes(7 * 60), 45);
      expect(BreakDeductionConfig.deductMinutes(8 * 60), 60);
    });

    test('TH default: 5h→60min', () async {
      await seedCountry(AppCountry.thailand);
      await BreakDeductionConfig.ensureLoaded();

      expect(BreakDeductionConfig.deductMinutes(4 * 60 + 59), 0);
      expect(BreakDeductionConfig.deductMinutes(5 * 60), 60);
      expect(BreakDeductionConfig.deductMinutes(9 * 60), 60);
    });

    test('HK default mode is none', () async {
      await seedCountry(AppCountry.hongkong);
      await BreakDeductionConfig.ensureLoaded();

      expect(BreakDeductionConfig.mode, BreakDeductionMode.none);
      expect(BreakDeductionConfig.deductMinutes(10 * 60), 0);
    });

    test('none mode deducts zero regardless of rules', () async {
      await seedCountry(AppCountry.taiwan);
      await BreakDeductionConfig.ensureLoaded();
      await BreakDeductionConfig.save(
        mode: BreakDeductionMode.none,
        rules: const [
          BreakDeductionRule(hours: 4, minutes: 30),
        ],
      );

      expect(BreakDeductionConfig.deductMinutes(8 * 60), 0);
    });

    test('custom rules use highest matched threshold', () async {
      await seedCountry(AppCountry.taiwan);
      await BreakDeductionConfig.ensureLoaded();
      await BreakDeductionConfig.save(
        mode: BreakDeductionMode.custom,
        rules: const [
          BreakDeductionRule(hours: 4, minutes: 15),
          BreakDeductionRule(hours: 8, minutes: 45),
        ],
      );

      expect(BreakDeductionConfig.deductMinutes(4 * 60), 15);
      expect(BreakDeductionConfig.deductMinutes(8 * 60), 45);
    });
  });
}
