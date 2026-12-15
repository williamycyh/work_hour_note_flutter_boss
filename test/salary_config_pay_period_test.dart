import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_note_app/utils/overtime_period_resolver.dart';
import 'package:flutter_note_app/utils/pay_period_config.dart';
import 'package:flutter_note_app/utils/salary_config.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  test('savePayPeriodType persists across load', () async {
    await SalaryConfig.savePayPeriodType(PayPeriodType.weekly);

    final config = await SalaryConfig.load();
    expect(SalaryConfig.getPayPeriodType(config), PayPeriodType.weekly);

    final payPeriod = await PayPeriodConfig.load();
    expect(payPeriod.type, PayPeriodType.weekly);
  });

  test('default pay period type is monthly when unset', () async {
    final config = await SalaryConfig.load();
    expect(SalaryConfig.getPayPeriodType(config), PayPeriodType.monthly);
  });

  test('changing pay period type resets overtime mode to same', () async {
    await SalaryConfig.savePayPeriodType(PayPeriodType.weekly);
    await SalaryConfig.saveOvertimePeriodMode(OvertimePeriodMode.custom);

    await SalaryConfig.savePayPeriodType(PayPeriodType.monthly);

    final config = await SalaryConfig.load();
    expect(SalaryConfig.getPayPeriodType(config), PayPeriodType.monthly);
    expect(
      SalaryConfig.getOvertimePeriodMode(config),
      OvertimePeriodMode.same,
    );
  });
}
