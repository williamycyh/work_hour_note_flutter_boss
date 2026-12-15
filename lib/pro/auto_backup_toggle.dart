import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';

import '../utils/app_config.dart';
import '../utils/auth_helper.dart';
import '../utils/toast_helper.dart';
import 'auto_backup_entitlement.dart';
import 'paywall_page.dart';

/// 「自动云端同步」开关：我的页 / 设置页共用。
///
/// 开启顺序：① 专业版 → 否则进购买页；② 已登录 → 否则提示登录。
class AutoBackupToggle {
  AutoBackupToggle._();

  /// 处理开关变更。
  ///
  /// 返回最终应展示的开关值；若被门禁拦截则返回 `null`（UI 保持原值）。
  static Future<bool?> apply({
    required BuildContext context,
    required bool enable,
    required String paywallSource,
  }) async {
    if (!enable) {
      await AppConfig.saveAutoBackupEnabled(false);
      return false;
    }

    final l10n = AppLocalizations.of(context);
    if (l10n == null) return null;

    // 1. 仅专业版可开
    if (!AutoBackupEntitlement.isAllowedSync) {
      if (!context.mounted) return null;
      ToastHelper.show(context, l10n.proAutoBackupNeedsPro);
      await PaywallPage.open(context, source: paywallSource);
      return null;
    }

    // 2. 再检查登录
    if (AuthHelper.instance.currentUser == null) {
      if (!context.mounted) return null;
      ToastHelper.show(context, l10n.msgLoginRequiredBackup);
      return null;
    }

    await AppConfig.saveAutoBackupEnabled(true);
    return true;
  }
}
