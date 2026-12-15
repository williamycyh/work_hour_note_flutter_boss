import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../utils/app_colors.dart';
import '../utils/toast_helper.dart';
import '../utils/work_records_cache.dart';
import 'app_rating_guide.dart';

/// 评分引导自定义弹窗（文案见 l10n [dialogRatingTitle] 等）。
///
/// 弹出时机：由 [AppKeyNodeHandler.onRecordAdd] 在首页新增 / 打卡页新记录落库后触发。
/// 弹出条件：
/// - 记录数 >= 3
/// - 距上次弹出 > 15 天（从未弹出过则满足）
/// - 终身自动弹出不超过 [maxPopupCount] 次
/// - 未点击过「很好用」
class AppRatingDialog {
  AppRatingDialog._();

  static const String _prefFirstLaunchMs = 'app_first_launch_ms';
  static const String _prefLastPopupMs = 'rating_dialog_last_popup_ms';
  static const String _prefClickedRate = 'rating_dialog_clicked_rate';
  static const String _prefPopupCount = 'rating_dialog_popup_count';

  static const int minRecordCountToShow = 3;
  static const int minDaysSinceLastPopup = 15;
  static const int maxPopupCount = 3;

  static const String _feedbackEmail = 'easysalary03@gmail.com';

  /// 首次启动时写入安装时间（仅写一次）。
  static Future<void> ensureInstallTimeRecorded() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey(_prefFirstLaunchMs)) {
      await prefs.setInt(
        _prefFirstLaunchMs,
        DateTime.now().millisecondsSinceEpoch,
      );
    }
  }

  /// 用户是否点击过「很好用」（已触发应用内评分）。
  static Future<bool> hasClickedRate() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_prefClickedRate) ?? false;
  }

  /// 是否满足弹出条件。
  static Future<bool> isShow() async {
    if (await hasClickedRate()) return false;

    final count = WorkRecordsCache.instance.records.length;
    if (count < minRecordCountToShow) return false;

    final prefs = await SharedPreferences.getInstance();
    final popupCount = prefs.getInt(_prefPopupCount) ?? 0;
    if (popupCount >= maxPopupCount) return false;

    final lastPopupMs = prefs.getInt(_prefLastPopupMs);
    if (lastPopupMs != null) {
      final daysSinceLastPopup = DateTime.now()
          .difference(DateTime.fromMillisecondsSinceEpoch(lastPopupMs))
          .inDays;
      if (daysSinceLastPopup <= minDaysSinceLastPopup) return false;
    }

    return true;
  }

  static Future<void> _recordPopupTime(SharedPreferences prefs) async {
    await prefs.setInt(
      _prefLastPopupMs,
      DateTime.now().millisecondsSinceEpoch,
    );
  }

  static Future<void> _recordPopupShown(SharedPreferences prefs) async {
    final count = prefs.getInt(_prefPopupCount) ?? 0;
    await prefs.setInt(_prefPopupCount, count + 1);
  }

  /// 条件满足时展示评分引导弹窗。
  static Future<void> show(BuildContext context) async {
    if (!await isShow()) return;
    if (!context.mounted) return;

    final prefs = await SharedPreferences.getInstance();
    await _recordPopupShown(prefs);
    final l10n = AppLocalizations.of(context)!;

    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return PopScope(
          onPopInvokedWithResult: (didPop, _) async {
            if (!didPop) return;
            // 点遮罩关闭视为「稍后再说」，记冷却。
            await _recordPopupTime(prefs);
          },
          child: _RatingDialogBody(
            prefs: prefs,
            title: l10n.dialogRatingTitle,
            message: l10n.dialogRatingMessage,
            laterLabel: l10n.btnRatingLater,
            rateLabel: l10n.btnRatingRate,
            feedbackLabel: l10n.btnRatingFeedback,
          ),
        );
      },
    );
  }
}

class _RatingDialogBody extends StatefulWidget {
  const _RatingDialogBody({
    required this.prefs,
    required this.title,
    required this.message,
    required this.laterLabel,
    required this.rateLabel,
    required this.feedbackLabel,
  });

  final SharedPreferences prefs;
  final String title;
  final String message;
  final String laterLabel;
  final String rateLabel;
  final String feedbackLabel;

  @override
  State<_RatingDialogBody> createState() => _RatingDialogBodyState();
}

class _RatingDialogBodyState extends State<_RatingDialogBody> {
  Future<void> _onLater() async {
    await AppRatingDialog._recordPopupTime(widget.prefs);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _onRate() async {
    await AppRatingDialog._recordPopupTime(widget.prefs);
    await widget.prefs.setBool(AppRatingDialog._prefClickedRate, true);
    if (!mounted) return;
    Navigator.of(context).pop();
    // 应用内系统评分，不跳转 App Store / Play 商店页。
    await AppRatingGuide.instance.requestReview();
  }

  /// 问题反馈：记冷却，但不永久关闭评分引导；再打开邮件。
  Future<void> _onFeedback() async {
    await AppRatingDialog._recordPopupTime(widget.prefs);
    if (!mounted) return;
    Navigator.of(context).pop();

    final emailLaunchUri = Uri(
      scheme: 'mailto',
      path: AppRatingDialog._feedbackEmail,
      queryParameters: const {'subject': 'App Feedback'},
    );
    try {
      final ok = await launchUrl(
        emailLaunchUri,
        mode: LaunchMode.externalApplication,
      );
      if (!ok && mounted) {
        ToastHelper.showError(
          context,
          AppLocalizations.of(context)!.msgUrlLaunchFailed(
            emailLaunchUri.toString(),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ToastHelper.showError(
          context,
          AppLocalizations.of(context)!.msgUrlLaunchFailed(
            emailLaunchUri.toString(),
          ),
        );
      }
    }
  }

  BoxConstraints _dialogConstraints(BuildContext context) {
    final screenW = MediaQuery.sizeOf(context).width;
    final dialogW = (screenW - 82).clamp(300.0, 420.0);
    return BoxConstraints(minWidth: dialogW, maxWidth: dialogW);
  }

  @override
  Widget build(BuildContext context) {
    // 样式对齐同步云端 / 退出登录等确认弹窗（AlertDialog）。
    return AlertDialog(
      backgroundColor: AppColors.backgroundWhite,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      constraints: _dialogConstraints(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      titlePadding: const EdgeInsets.fromLTRB(28, 24, 28, 12),
      contentPadding: const EdgeInsets.fromLTRB(28, 0, 28, 8),
      actionsPadding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      title: SizedBox(
        width: double.infinity,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Image.asset(
                  'assets/icon/launcher_mini.png',
                  width: 48,
                  height: 48,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              widget.title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Color(0xFF111827),
              ),
            ),
          ],
        ),
      ),
      content: SizedBox(
        width: double.infinity,
        child: Text(
          widget.message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 14.5,
            color: Color(0xFF6B7280),
            height: 1.45,
          ),
        ),
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: _onRate,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      minimumSize: const Size(0, 44),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        widget.rateLabel,
                        maxLines: 1,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: _onFeedback,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF6B7280),
                      side: BorderSide(
                        color: Colors.grey.withValues(alpha: 0.35),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      minimumSize: const Size(0, 44),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        widget.feedbackLabel,
                        maxLines: 1,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            TextButton(
              onPressed: _onLater,
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF6B7280),
                minimumSize: const Size(0, 40),
              ),
              child: Text(
                widget.laterLabel,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
