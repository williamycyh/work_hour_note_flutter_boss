import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';

import '../db/firebase_helper.dart';
import '../utils/auth_helper.dart';
import '../utils/toast_helper.dart';
import '../widgets/sync_cloud_confirm_dialog.dart';
import 'auto_backup_entitlement.dart';
import 'paywall_page.dart';

/// 「还原云端记录」门禁结果（我的页 / 设置页共用）。
enum CloudRestoreResult {
  /// 已进入同步流程（或用户在确认框取消）
  ran,

  /// 未登录，已提示
  needsLogin,

  /// 无 Pro 权益，已打开购买页
  needsPro,
}

/// 「还原云端记录」：我的页 / 设置页共用。
///
/// 流程与设置页一致：① 登录 → ② 专业版 → ③ 确认并还原。
class CloudRestore {
  CloudRestore._();

  static Future<CloudRestoreResult> run(
    BuildContext context, {
    required String paywallSource,
  }) async {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) return CloudRestoreResult.ran;

    // 1. 登录
    if (AuthHelper.instance.currentUser == null) {
      ToastHelper.show(context, l10n.msgLoginRequiredBackup);
      return CloudRestoreResult.needsLogin;
    }

    // 2. 仅专业版
    if (!AutoBackupEntitlement.isAllowedSync) {
      if (!context.mounted) return CloudRestoreResult.needsPro;
      ToastHelper.show(context, l10n.proCloudRestoreNeedsPro);
      await PaywallPage.open(context, source: paywallSource);
      return CloudRestoreResult.needsPro;
    }

    if (!context.mounted) return CloudRestoreResult.ran;

    // 3. 确认并还原
    await runSyncCloudWithProgressDialog(
      context,
      onSync: (onProgress) => FirebaseHelper.instance.restoreFromCloudManual(
        context: context,
        onProgress: onProgress,
      ),
    );
    return CloudRestoreResult.ran;
  }
}
