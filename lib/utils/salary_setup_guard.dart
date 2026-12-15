import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';

import '../db/pref_helper.dart';
import '../pages/settings/hourly_wage_list_page.dart';
import '../region/region_factory.dart';
import 'salary_config.dart';
import 'toast_helper.dart';
import 'work_system_constants.dart';

/// 记工时 / 打卡前：与首页弹窗一致的薪资与工作项目前置检查。
class SalarySetupGuard {
  SalarySetupGuard._();

  /// 返回 true 表示可以继续；false 表示已 toast 并引导去设置页。
  static Future<bool> ensureReady({
    required BuildContext context,
    required PrefHelper prefHelper,
    int? systemType,
    Future<void> Function()? onReturnedFromSettings,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final type = systemType ?? await prefHelper.getWorkSystemType();

    if (type == WorkSystemConstants.hourlyWage) {
      final jobs = await prefHelper.getHourlyWageJobs();
      if (jobs.isEmpty) {
        if (!context.mounted) return false;
        ToastHelper.showWarning(context, l10n.msgPleaseAddJobFirst);
        await Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const HourlyWageListPage()));
        if (onReturnedFromSettings != null) {
          await onReturnedFromSettings();
        }
        return false;
      }
    } else {
      final config = await SalaryConfig.load();
      final salary = SalaryConfig.getMonthlySalary(config);
      if (salary <= 0) {
        if (!context.mounted) return false;
        ToastHelper.showWarning(context, l10n.msgPleaseSetSalary);
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => RegionFactory.current.buildSalarySettingsPage(),
          ),
        );
        if (onReturnedFromSettings != null) {
          await onReturnedFromSettings();
        }
        return false;
      }
    }
    return true;
  }
}
