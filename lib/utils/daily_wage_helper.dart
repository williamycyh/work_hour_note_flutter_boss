import 'number_format_helper.dart';
import 'work_day_type_constants.dart';

/// 日薪工种（dailyWage + standardHoursPerDay）的共用逻辑。
/// 平日用日薪覆盖正班；休息日/假日交给地区算法（钱在 overtimeWage）。
class DailyWageHelper {
  static double? dailyWageOf(Map<String, dynamic>? job) {
    if (job == null) return null;
    final v = (job['dailyWage'] as num?)?.toDouble();
    return (v != null && v > 0) ? v : null;
  }

  static double? standardHoursOf(Map<String, dynamic>? job) {
    if (job == null) return null;
    final v = (job['standardHoursPerDay'] as num?)?.toDouble();
    return (v != null && v > 0) ? v : null;
  }

  static bool isDailyJob(Map<String, dynamic>? job) =>
      dailyWageOf(job) != null && standardHoursOf(job) != null;

  /// 日薪工种优先用工种标准工时作为应上班提示值。
  static double? requiredHoursHint({
    required Map<String, dynamic>? job,
    double? fallback,
  }) {
    if (isDailyJob(job)) return standardHoursOf(job);
    return fallback;
  }

  /// 将地区算法结果中的正班金额替换为日薪规则（仅平日）。
  static Map<String, dynamic> applyNormalOverride({
    required Map<String, dynamic> wageResult,
    required int workDayType,
    required double totalHours,
    required double? dailyWage,
    required double? standardHours,
  }) {
    if (dailyWage == null ||
        dailyWage <= 0 ||
        standardHours == null ||
        standardHours <= 0 ||
        workDayType != WorkDayTypeConstants.normalDay) {
      return wageResult;
    }

    final double normal;
    if (totalHours <= 0) {
      normal = 0.0;
    } else if (totalHours >= standardHours) {
      normal = dailyWage;
    } else {
      normal = NumberFormatHelper.roundAmount(
        (totalHours / standardHours) * dailyWage,
      );
    }

    return {
      ...wageResult,
      'normalWage': normal,
      'normalWageFormula': NumberFormatHelper.formatAmount(normal),
    };
  }
}
