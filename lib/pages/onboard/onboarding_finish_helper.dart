import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../home_page.dart';
import '../../region/region_factory.dart';
import '../../utils/country_provider.dart';
import '../../utils/dialog_field_config.dart';
import '../../utils/onboarding_config.dart';

/// 引导结束进入首页的唯一入口：先根据用户在引导中的**最终选择**写入弹窗相关默认值，
/// 再标记引导完成并导航到首页（避免在第一页中途写 prefs、用户返回改选后状态错乱）。
class OnboardingFinishHelper {
  OnboardingFinishHelper._();

  /// `onboarding_page1_index`：1-based
  /// - 1 = 月薪固定工时
  /// - 2 = 月薪排班
  /// - 3 = 时薪（终态）
  /// - 4 = 月次精算（终态，JP）
  ///
  /// `onboarding_page2_index`：1-based，仅月薪走完第二页后有值。
  static Future<void> applyDialogDefaultsFromOnboarding(SharedPreferences prefs) async {
    final int? p1 = prefs.getInt(OnboardingConfig.page1Index);
    final int? p2 = prefs.getInt(OnboardingConfig.page2Index);

    // 时薪：不采用第二页；日期类型默认跟地区（美国等与日期类型无关 → false）
    if (p1 == 3) {
      await prefs.remove(OnboardingConfig.page2Index);
      await prefs.setBool(DialogFieldConfig.showRequiredHours, false);
      await prefs.setBool(DialogFieldConfig.showStartEndTime, false);
      await prefs.setBool(
        DialogFieldConfig.showWorkDayType,
        RegionFactory.current.defaultShowWorkDayType,
      );
      await prefs.setBool(
        DialogFieldConfig.showTip,
        RegionFactory.current.defaultShowTip,
      );
      return;
    }

    // 月次精算：默认显示上下班时间；日期类型跟地区
    if (p1 == 4) {
      await prefs.remove(OnboardingConfig.page2Index);
      await prefs.setBool(DialogFieldConfig.showRequiredHours, false);
      await prefs.setBool(DialogFieldConfig.showStartEndTime, true);
      await prefs.setBool(
        DialogFieldConfig.showWorkDayType,
        RegionFactory.current.defaultShowWorkDayType,
      );
      return;
    }

    // 未记录第一页选择（例如首屏直接跳过）：不改弹窗项，避免覆盖用户已有设置
    if (p1 != 1 && p1 != 2) {
      return;
    }

    // 月薪排班（p1 == 2）→ 记工时弹窗默认显示「应上班时数」
    await prefs.setBool(DialogFieldConfig.showRequiredHours, p1 == 2);
    await prefs.setBool(
      DialogFieldConfig.showWorkDayType,
      RegionFactory.current.defaultShowWorkDayType,
    );

    // 第二页选了「上下班时间」（optionIndex 1 → 存为 2）→ 默认显示上下班时间
    final bool completedSecondPage = p2 != null;
    if (completedSecondPage) {
      await prefs.setBool(DialogFieldConfig.showStartEndTime, p2 == 2);
    } else {
      await prefs.setBool(DialogFieldConfig.showStartEndTime, false);
    }
  }

  /// 写入弹窗默认值、`onboarding_completed`，并 `pushAndRemoveUntil` 到首页。
  static Future<void> completeOnboardingAndGoHome(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await applyDialogDefaultsFromOnboarding(prefs);
    await prefs.setBool(OnboardingConfig.completed, true);
    await CountryProvider.instance.enterHome();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (context) => const HomePage()),
      (route) => false,
    );
  }
}
