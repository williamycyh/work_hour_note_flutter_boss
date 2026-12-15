import 'salary_config.dart';
import 'pay_period_helper.dart';
import 'overtime_period_resolver.dart';

/// 工资 / 出勤结算周期类型。
enum PayPeriodType {
  weekly,
  biweekly,
  semiMonthly,
  monthly,
}

class PayPeriodConfig {
  final PayPeriodType type;
  final int monthlyStartDay;
  final int weekStartWeekday;
  final DateTime? biweeklyAnchor;

  const PayPeriodConfig({
    this.type = PayPeriodType.monthly,
    this.monthlyStartDay = 1,
    this.weekStartWeekday = DateTime.monday,
    this.biweeklyAnchor,
  });

  static Future<PayPeriodConfig> load() async {
    final config = await SalaryConfig.load();
    return fromSalaryConfig(config);
  }

  static Future<PayPeriodConfig> loadOvertime() async {
    final config = await SalaryConfig.load();
    if (SalaryConfig.getOvertimePeriodMode(config) ==
        OvertimePeriodMode.custom) {
      return overtimeCustomFromSalaryConfig(config);
    }
    return fromSalaryConfig(config);
  }

  /// 当前结算周期（与 [ref] 同口径，供各页面统一调用）。
  static Future<PayPeriodRange> currentRange([DateTime? ref]) async {
    final cfg = await load();
    return PayPeriodHelper.containing(cfg, ref ?? DateTime.now());
  }

  static PayPeriodConfig fromSalaryConfig(Map<String, dynamic> config) {
    return PayPeriodConfig(
      type: SalaryConfig.getPayPeriodType(config),
      monthlyStartDay: SalaryConfig.getAttendanceDay(config),
      weekStartWeekday: SalaryConfig.getPayPeriodWeekStart(config),
      biweeklyAnchor: SalaryConfig.getPayPeriodBiweeklyAnchor(config),
    );
  }

  /// 加班统计周期；未开启独立周期时与 [fromSalaryConfig] 相同。
  @Deprecated('Use OvertimePeriodResolver.resolve')
  static PayPeriodConfig overtimeFromSalaryConfig(Map<String, dynamic> config) {
    if (SalaryConfig.getOvertimePeriodMode(config) !=
        OvertimePeriodMode.custom) {
      return fromSalaryConfig(config);
    }
    return overtimeCustomFromSalaryConfig(config);
  }

  /// 自定义加班周期：与薪水同 type，参数取自加班专用配置项。
  static PayPeriodConfig overtimeCustomFromSalaryConfig(
    Map<String, dynamic> config,
  ) {
    final type = SalaryConfig.getPayPeriodType(config);
    switch (type) {
      case PayPeriodType.monthly:
        return PayPeriodConfig(
          type: PayPeriodType.monthly,
          monthlyStartDay: SalaryConfig.getOvertimeCustomMonthlyStartDay(config),
        );
      case PayPeriodType.weekly:
        return PayPeriodConfig(
          type: PayPeriodType.weekly,
          weekStartWeekday: SalaryConfig.getOvertimePayPeriodWeekStart(config),
        );
      case PayPeriodType.biweekly:
        return PayPeriodConfig(
          type: PayPeriodType.biweekly,
          biweeklyAnchor: SalaryConfig.getOvertimePayPeriodBiweeklyAnchor(config),
          monthlyStartDay: SalaryConfig.getAttendanceDay(config),
        );
      case PayPeriodType.semiMonthly:
        return const PayPeriodConfig(type: PayPeriodType.semiMonthly);
    }
  }
}

class PayPeriodRange {
  final DateTime start;
  final DateTime end;

  const PayPeriodRange({required this.start, required this.end});

  Map<String, DateTime> toMap() => {'start': start, 'end': end};

  DateTime get startDate =>
      DateTime(start.year, start.month, start.day);

  DateTime get endDate => DateTime(end.year, end.month, end.day);
}
