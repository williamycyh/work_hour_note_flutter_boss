import '../region/region_factory.dart';

class WorkHoursHelper {
  /// 是否为日历上的工作日：非周末且非法定假日
  static bool isCalendarWorkDay(DateTime date) {
    final weekday = date.weekday;
    if (weekday == DateTime.saturday || weekday == DateTime.sunday) {
      return false;
    }
    return !RegionFactory.current.isHoliday(date);
  }

  /// 统计自然月内的工作日天数（排除周末与法定假日）
  static int countWorkDaysInMonth(int year, int month) {
    final daysInMonth = DateTime(year, month + 1, 0).day;
    var count = 0;
    for (var day = 1; day <= daysInMonth; day++) {
      if (isCalendarWorkDay(DateTime(year, month, day))) {
        count++;
      }
    }
    return count;
  }

  /// 统计自然年内的工作日天数（排除周末与法定假日）
  static int countWorkDaysInYear(int year) {
    var count = 0;
    for (var month = 1; month <= 12; month++) {
      count += countWorkDaysInMonth(year, month);
    }
    return count;
  }

  /// 月平均标准工时 = 当年工作日 × 每日标准工时 ÷ 12（日本基本时薪推算用）
  static double calculateYearlyAverageMonthlyStandardHours(int year) {
    return countWorkDaysInYear(year) *
        RegionFactory.current.standardHoursPerDay /
        12.0;
  }

  /// 基本时薪 = 基本月薪 ÷ 月平均标准工时
  static double? calculateHourlySalaryFromMonthlySalary(
    double monthlySalary, {
    int? year,
  }) {
    if (monthlySalary <= 0) return null;
    final avgHours =
        calculateYearlyAverageMonthlyStandardHours(year ?? DateTime.now().year);
    if (avgHours <= 0) return null;
    return monthlySalary / avgHours;
  }

  /// 月度默认规定工时 = 当月工作日 × 每日标准工时
  static double calculateDefaultMonthlyStandardHours(int year, int month) {
    return countWorkDaysInMonth(year, month) *
        RegionFactory.current.standardHoursPerDay;
  }

  /// 按指定星期几列表计算（不含法定假日），保留供旧逻辑参考
  static double calculateMonthlyStandardHours(
      int year, int month, List<int> workDays) {
    final daysInMonth = DateTime(year, month + 1, 0).day;
    var workingDaysCount = 0;

    for (var day = 1; day <= daysInMonth; day++) {
      final date = DateTime(year, month, day);
      if (workDays.contains(date.weekday)) {
        workingDaysCount++;
      }
    }

    return workingDaysCount * RegionFactory.current.standardHoursPerDay;
  }
}
