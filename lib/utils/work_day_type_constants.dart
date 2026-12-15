/// 工作日类型常量
/// 数值存入数据库，不可更改。名称描述结构职责，与国家无关。
/// 各国的具体标签和计算规则由 RegionModule 实现。
class WorkDayTypeConstants {
  /// 正常工作日（TW: 平日 / JP: 平日）
  static const int normalDay = 1;

  /// 合同约定的休息日（TW: 休息日 / JP: 所定休日）
  static const int scheduledOff = 2;

  /// 政府公告的法定假日（TW: 国定假日 / JP: 祝日）
  static const int publicHoliday = 3;

  /// 劳动法强制规定的每周必休日（TW: 例假日 / JP: 法定休日）
  static const int mandatoryOff = 4;

  WorkDayTypeConstants._();
}

/// 某个国家的一种日类型完整定义。
/// 所有"叫什么、怎么显示"的文案统一放在这里，由各国 RegionModule 初始化一次。
class WorkDayTypeDef {
  final int value;

  /// 日历/记录列表中显示的名称（如 平日、所定休日）
  final String label;

  /// 加班统计标签（如 平日加班、時間外労働）
  final String overtimeLabel;

  /// 当日类型说明（与 [label] 同语言；记工「？」弹窗用）
  final String helpText;

  /// 是否可以在周排班 UI 中手动指定。
  /// publicHoliday 由节假日 JSON 自动识别，不出现在手动排班选项里。
  final bool isWeeklyAssignable;

  const WorkDayTypeDef({
    required this.value,
    required this.label,
    required this.overtimeLabel,
    this.helpText = '',
    this.isWeeklyAssignable = true,
  });
}

/// 记工弹窗「当日类型」说明条目。
class WorkDayTypeHelpItem {
  final String label;
  final String helpText;

  const WorkDayTypeHelpItem({
    required this.label,
    required this.helpText,
  });
}
