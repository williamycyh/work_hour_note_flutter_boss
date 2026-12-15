import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import 'package:flutter_note_app/region/region_factory.dart';
import 'package:flutter_note_app/utils/work_system_constants.dart';

/// 工时制度标题工具类
/// 提供完整标题和简称的统一管理（使用 l10n）
class WorkSystemTitleHelper {
  /// 获取完整标题（用于切換工時制度置中彈窗等）
  static String getFullTitle(BuildContext context, int workSystemType) {
    final l10n = AppLocalizations.of(context)!;
    switch (workSystemType) {
      case WorkSystemConstants.monthlySalaryOvertimeOnly:
        return l10n.workSystemFullTitle0;
      case WorkSystemConstants.fullTimeRecord:
        return l10n.workSystemFullTitle2;
      case WorkSystemConstants.hourlyWage:
        return l10n.workSystemFullTitle1;
      case WorkSystemConstants.monthlyThresholdOvertime:
        return l10n.workSystemFullTitle3;
      default:
        return l10n.workSystemFullTitle0;
    }
  }

  /// 获取简称（用于 WorkSystemPageTW、首页等其他地方）
  static String getShortTitle(BuildContext context, int workSystemType) {
    final l10n = AppLocalizations.of(context)!;
    switch (workSystemType) {
      case WorkSystemConstants.monthlySalaryOvertimeOnly:
        return l10n.workSystemOvertime;
      case WorkSystemConstants.fullTimeRecord:
        return l10n.workSystemComprehensive;
      case WorkSystemConstants.hourlyWage:
        return l10n.workSystemHourly;
      case WorkSystemConstants.monthlyThresholdOvertime:
        return l10n.workSystemMonthlyThreshold;
      default:
        return l10n.workSystemOvertime;
    }
  }

  /// 获取公式说明
  static String getFormula(BuildContext context, int workSystemType) {
    return '';
  }

  /// 获取一句话说明（委托当前 [RegionModule]）
  static String getDescription(BuildContext context, int workSystemType) {
    return RegionFactory.current.getWorkSystemDescription(context, workSystemType);
  }
}
