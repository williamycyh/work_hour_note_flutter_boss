import '../l10n/app_localizations.dart';
import '../region/region_factory.dart';
import 'leave_type_catalog.dart';

class Constants {
  // === 请假类型 ===

  static const int leavePaid = 1;
  static const int leavePersonal = 2;
  static const int leaveSick = 3;
  static const int leaveOther = 4;

  /// 特别休假（特休），仅台湾
  static const int leaveSpecial = 5;

  /// 补休（加班兑换），仅台湾
  static const int leaveCompensatory = 6;

  /// 所有会产生扣款的请假类型 ID
  static const List<int> deductibleLeaveTypes = [
    leavePersonal,
    leaveSick,
    leaveOther,
  ];

  /// 带薪、不走扣薪公式的假别（有薪假 / 特休 / 补休 / 自建有薪）
  static bool isPaidLeaveType(int? leaveType) =>
      LeaveTypeCatalog.isPaid(leaveType);

  /// 记假弹窗可选假别（特休/补休仅台湾）
  static List<int> selectableLeaveTypes() {
    final region = RegionFactory.current;
    final list = <int>[leavePaid];
    if (region.supportsSpecialLeave) {
      list.add(leaveSpecial);
    }
    if (region.supportsCompensatoryLeave) {
      list.add(leaveCompensatory);
    }
    list.addAll([leavePersonal, leaveSick, leaveOther]);
    return list;
  }

  /// 扣薪假别名称（内置无薪 + 自建无薪），用于薪资清单勾选等
  static List<String> leaveTypeNames(AppLocalizations l10n) {
    return LeaveTypeCatalog.deductibleSync()
        .map((e) => e.label(l10n))
        .where((n) => n.isNotEmpty)
        .toList();
  }

  static String leaveTypeName(AppLocalizations l10n, int? leaveType) =>
      LeaveTypeCatalog.label(l10n, leaveType);
}
