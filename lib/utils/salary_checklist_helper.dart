import '../region/region_factory.dart';

/// 扣项 / 津贴清单：判断是否为内置项目（不可删除）。
class SalaryChecklistHelper {
  SalaryChecklistHelper._();

  static Set<String> _builtinAllowanceNames() =>
      RegionFactory.current.defaultAllowanceItems
          .map((e) => e['name'] as String)
          .toSet();

  static Set<String> _builtinDeductionNames() =>
      RegionFactory.current.defaultDeductionItems
          .map((e) => e['name'] as String)
          .toSet();

  /// 自订津貼：不在地区预设名单内。
  static bool isCustomAllowanceName(String name) =>
      !_builtinAllowanceNames().contains(name);

  /// 自订扣款：不在地区预设且非系统请假扣款名。
  static bool isCustomDeductionName(
    String name, {
    required Set<String> leaveDeductionNames,
  }) =>
      !_builtinDeductionNames().contains(name) &&
      !leaveDeductionNames.contains(name);

  /// 扣项错字迁移（1.1.6 前为「圍保」）。
  static const String legacyGroupInsuranceTypo = '圍保';
  static const String groupInsuranceCorrect = '團保';
}
