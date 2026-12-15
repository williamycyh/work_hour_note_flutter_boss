import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';

import '../utils/app_colors.dart';

BoxConstraints _syncDialogConstraints(BuildContext context) {
  final screenW = MediaQuery.sizeOf(context).width;
  final dialogW = (screenW - 82).clamp(300.0, 420.0);
  return BoxConstraints(minWidth: dialogW, maxWidth: dialogW);
}

Future<bool> showSyncCloudConfirmDialog(BuildContext context) async {
  final shouldSync = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final l10n = AppLocalizations.of(dialogContext)!;
      return AlertDialog(
        backgroundColor: AppColors.backgroundWhite,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        constraints: _syncDialogConstraints(dialogContext),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        titlePadding: const EdgeInsets.fromLTRB(28, 28, 28, 12),
        contentPadding: const EdgeInsets.fromLTRB(28, 0, 28, 12),
        actionsPadding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
        title: Text(
          l10n.dialogSyncCloudTitle,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Color(0xFF111827),
          ),
        ),
        content: Text(
          l10n.dialogSyncCloudDesc,
          style: const TextStyle(
            fontSize: 16,
            color: Color(0xFF6B7280),
            height: 1.45,
          ),
        ),
        actionsAlignment: MainAxisAlignment.end,
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF6B7280),
              side: BorderSide(
                color: Colors.grey.withValues(alpha: 0.35),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              minimumSize: const Size(112, 48),
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
            ),
            child: Text(
              l10n.btnCancel,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ),
          const SizedBox(width: 12),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              minimumSize: const Size(112, 48),
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
            ),
            child: Text(
              l10n.btnSyncNow,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      );
    },
  );
  return shouldSync == true;
}

typedef SyncCloudExecutor = Future<Map<String, int>> Function(
  void Function(double progress) onProgress,
);

enum _SyncDialogStage { syncing, success, failed }

Future<Map<String, int>?> runSyncCloudWithProgressDialog(
  BuildContext context, {
  required SyncCloudExecutor onSync,
}) async {
  final shouldSync = await showSyncCloudConfirmDialog(context);
  if (!shouldSync) return null;
  if (!context.mounted) return null;

  final l10n = AppLocalizations.of(context)!;
  final progressNotifier = ValueNotifier<double>(0);
  final stageNotifier = ValueNotifier<_SyncDialogStage>(_SyncDialogStage.syncing);
  final resultNotifier = ValueNotifier<Map<String, int>?>(null);
  final errorNotifier = ValueNotifier<String?>(null);

  unawaited(() async {
    try {
      final result = await onSync((value) {
        progressNotifier.value = value.clamp(0, 1);
      });
      progressNotifier.value = 1;
      resultNotifier.value = result;
      stageNotifier.value = _SyncDialogStage.success;
    } catch (e) {
      errorNotifier.value = l10n.msgSyncFailed(e.toString());
      stageNotifier.value = _SyncDialogStage.failed;
    }
  }());

  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      return PopScope(
        canPop: false,
        child: AlertDialog(
          backgroundColor: AppColors.backgroundWhite,
          insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          constraints: _syncDialogConstraints(dialogContext),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          titlePadding: const EdgeInsets.fromLTRB(28, 28, 28, 12),
          contentPadding: const EdgeInsets.fromLTRB(28, 0, 28, 12),
          actionsPadding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
          title: Text(
            l10n.dialogSyncCloudTitle,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Color(0xFF111827),
            ),
          ),
          content: ValueListenableBuilder<_SyncDialogStage>(
            valueListenable: stageNotifier,
            builder: (_, stage, __) {
              if (stage == _SyncDialogStage.syncing) {
                return ValueListenableBuilder<double>(
                  valueListenable: progressNotifier,
                  builder: (_, progress, __) {
                    final percent =
                        (progress * 100).clamp(0, 100).toStringAsFixed(0);
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${l10n.labelSyncProgress}: $percent%',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF374151),
                          ),
                        ),
                        const SizedBox(height: 14),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: progress.clamp(0, 1),
                            minHeight: 8,
                            backgroundColor:
                                AppColors.primary.withValues(alpha: 0.12),
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    );
                  },
                );
              }

              if (stage == _SyncDialogStage.success) {
                final result = resultNotifier.value;
                final workRecords = result?['workRecords'] ?? 0;
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.msgSyncCompleted,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF111827),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      l10n.msgSyncCompletedWithCounts(workRecords),
                      style: const TextStyle(
                        fontSize: 15,
                        color: Color(0xFF6B7280),
                        height: 1.45,
                      ),
                    ),
                  ],
                );
              }

              return Text(
                errorNotifier.value ?? l10n.msgSyncFailed('unknown'),
                style: const TextStyle(
                  fontSize: 15,
                  color: AppColors.buttonDangerText,
                  height: 1.45,
                ),
              );
            },
          ),
          actionsAlignment: MainAxisAlignment.end,
          actions: [
            ValueListenableBuilder<_SyncDialogStage>(
              valueListenable: stageNotifier,
              builder: (_, stage, __) {
                if (stage == _SyncDialogStage.syncing) {
                  return const SizedBox.shrink();
                }
                return FilledButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    minimumSize: const Size(112, 48),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 12,
                    ),
                  ),
                  child: Text(
                    l10n.btnConfirm,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      );
    },
  );

  final result = resultNotifier.value;
  progressNotifier.dispose();
  stageNotifier.dispose();
  resultNotifier.dispose();
  errorNotifier.dispose();

  return result;
}
