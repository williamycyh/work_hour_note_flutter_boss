import 'pay_period_config.dart';
import 'pay_period_helper.dart';
import 'salary_config.dart';

/// 加班费统计周期相对薪资周期的取法。
enum OvertimePeriodMode {
  /// 与薪资周期相同（默认，与改造前行为一致）。
  same,

  /// 紧邻的前一个等长周期。
  previous,

  /// 紧邻的后一个等长周期。
  next,

  /// 独立周期：与薪水同 [PayPeriodType]，但起算日/锚点可单独设定。
  custom,
}

/// 给定薪资周期，解析加班费应查询的日期区间。
class OvertimePeriodResolver {
  OvertimePeriodResolver._();

  static OvertimePeriodMode modeFromConfig(Map<String, dynamic> config) =>
      SalaryConfig.getOvertimePeriodMode(config);

  /// 加班费统计用的 [PayPeriodRange]。
  static PayPeriodRange resolve(
    Map<String, dynamic> config,
    PayPeriodRange salaryRange,
  ) {
    switch (modeFromConfig(config)) {
      case OvertimePeriodMode.same:
        return salaryRange;
      case OvertimePeriodMode.previous:
        return _shiftByPeriodCount(config, salaryRange, -1);
      case OvertimePeriodMode.next:
        return _shiftByPeriodCount(config, salaryRange, 1);
      case OvertimePeriodMode.custom:
        return _resolveCustom(config, salaryRange);
    }
  }

  /// 加班周期是否与 [salaryRange] 不同（用于 UI 提示与避免重复 filter）。
  static bool isDistinctFromSalary(
    Map<String, dynamic> config,
    PayPeriodRange salaryRange,
  ) {
    if (modeFromConfig(config) == OvertimePeriodMode.same) return false;
    final ot = resolve(config, salaryRange);
    return ot.startDate != salaryRange.startDate ||
        ot.endDate != salaryRange.endDate;
  }

  static PayPeriodRange _shiftByPeriodCount(
    Map<String, dynamic> config,
    PayPeriodRange salaryRange,
    int direction,
  ) {
    final cfg = PayPeriodConfig.fromSalaryConfig(config);
    final shiftedRef = PayPeriodHelper.shiftReference(
      cfg,
      salaryRange.startDate,
      direction,
    );
    return PayPeriodHelper.containing(cfg, shiftedRef);
  }

  static PayPeriodRange _resolveCustom(
    Map<String, dynamic> config,
    PayPeriodRange salaryRange,
  ) {
    final salaryCfg = PayPeriodConfig.fromSalaryConfig(config);
    final otCfg = PayPeriodConfig.overtimeCustomFromSalaryConfig(config);
    return PayPeriodHelper.overtimeRangeForSalaryRange(
      salaryConfig: salaryCfg,
      overtimeConfig: otCfg,
      salaryRange: salaryRange,
    );
  }
}
