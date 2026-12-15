import 'package:shared_preferences/shared_preferences.dart';

import '../../utils/money_format_helper.dart';
import '../region_factory.dart';

/// 新加坡日薪 / 每周工作天数（与全局 [SalaryConfig] 时薪分离存储）。
///
/// - Hourly basic: (12 × monthly) / (52 × 44)
/// - Daily basic:  (12 × monthly) / (52 × weeklyWorkingDays)
class SgSalaryParams {
  SgSalaryParams._();

  static const String keyDailySalary = 'sg_daily_salary';
  static const String keyWeeklyWorkingDays = 'sg_weekly_working_days';

  static const double defaultWeeklyWorkingDays = 5.0;
  static const double weeklyHoursForHourly = 44.0;

  static double monthlyToHourly(double monthly) =>
      (12.0 * monthly) / (52.0 * weeklyHoursForHourly);

  /// 默认按 5 天工作周推日薪（UI 不提供改天数）。
  static double monthlyToDaily(
    double monthly, [
    double weeklyWorkingDays = defaultWeeklyWorkingDays,
  ]) {
    final days =
        weeklyWorkingDays > 0 ? weeklyWorkingDays : defaultWeeklyWorkingDays;
    return (12.0 * monthly) / (52.0 * days);
  }

  static Future<double> loadWeeklyWorkingDays() async =>
      defaultWeeklyWorkingDays;

  /// 已保存日薪；≤0 表示未设置。
  static Future<double> loadDailySalary() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(keyDailySalary);
    if (raw == null || raw.trim().isEmpty) return 0.0;
    return MoneyFormatHelper.parseInput(
          raw,
          policy: RegionFactory.current.moneyFormatPolicy,
        ) ??
        0.0;
  }

  static Future<bool> saveDailySalary(String value) async {
    final prefs = await SharedPreferences.getInstance();
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      await prefs.setString(keyDailySalary, '');
      return true;
    }
    final parsed = MoneyFormatHelper.parseInput(
      trimmed,
      policy: RegionFactory.current.moneyFormatPolicy,
    );
    if (parsed == null) return false;
    await prefs.setString(
      keyDailySalary,
      RegionFactory.current.formatMoneyForInput(parsed),
    );
    return true;
  }

  /// 运行时日薪：优先已存日薪；否则月薪÷5 天制；再否则 hourly×8。
  static Future<double> resolveDailySalary({
    required double monthlySalary,
    required double hourlySalary,
  }) async {
    final saved = await loadDailySalary();
    if (saved > 0) return saved;
    if (monthlySalary > 0) {
      return monthlyToDaily(monthlySalary);
    }
    if (hourlySalary > 0) {
      return hourlySalary * 8.0;
    }
    return 0.0;
  }

  static Future<void> clearPersisted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(keyDailySalary);
    await prefs.remove(keyWeeklyWorkingDays);
  }
}
