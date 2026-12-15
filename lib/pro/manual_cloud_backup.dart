import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';

import '../db/firebase_helper.dart';
import '../pages/login/login_dialog.dart';
import '../utils/auth_helper.dart';
import '../utils/backup_status_notifier.dart';
import '../utils/toast_helper.dart';

/// 「立即云端备份」：我的页 / 设置页共用。
///
/// 流程：① 检查登录 → ② 上传未同步数据 → ③ 刷新未备份数目。
class ManualCloudBackup {
  ManualCloudBackup._();

  static Future<void> run(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) return;

    // 1. 登录
    if (AuthHelper.instance.currentUser == null) {
      ToastHelper.show(context, l10n.msgLoginRequiredBackupNow);
      await showDialog<void>(
        context: context,
        builder: (_) => const LoginDialog(),
      );
      return;
    }

    ToastHelper.show(context, l10n.msgBackupStarted);

    try {
      final successCount = await FirebaseHelper.instance
          .syncUnsyncedRecordsManual(context: context);
      // 2. 无论成功条数多少，都刷新未备份数目
      BackupStatusNotifier.notifyChanged();
      if (!context.mounted) return;
      if (successCount > 0) {
        ToastHelper.show(
          context,
          l10n.msgManualBackupSuccess(successCount),
        );
      }
    } catch (e) {
      BackupStatusNotifier.notifyChanged();
      if (!context.mounted) return;
      ToastHelper.showError(context, l10n.msgBackupFailed(e.toString()));
    }
  }
}
