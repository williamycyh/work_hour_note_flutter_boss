/// 工作系统类型常量
/// 用于统一管理工作系统类型的数值，避免魔法值
class WorkSystemConstants {
  /// 月薪制：只記加班（记加班）
  static const int monthlySalaryOvertimeOnly = 1;

  /// 工時全紀錄：專業對帳（总工时）
  static const int fullTimeRecord = 2;

  /// 時薪制：打工兼職（时薪制）
  static const int hourlyWage = 3;

  /// 月度加班计算：记录每日总工时，月底按月度规定工时结算加班
  static const int monthlyThresholdOvertime = 4;

  // 私有构造函数，防止实例化
  WorkSystemConstants._();
}
