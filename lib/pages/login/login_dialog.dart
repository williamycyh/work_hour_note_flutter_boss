import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../utils/auth_helper.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import '../../utils/app_colors.dart';
import '../../utils/toast_helper.dart';
import 'email_auth_dialog.dart';

class LoginDialog extends StatefulWidget {
  const LoginDialog({super.key});

  @override
  State<LoginDialog> createState() => _LoginDialogState();
}

class _LoginDialogState extends State<LoginDialog> {
  final _termsRecognizer = TapGestureRecognizer();
  final _privacyRecognizer = TapGestureRecognizer();

  @override
  void initState() {
    super.initState();
    _termsRecognizer.onTap = () =>
        _openUrl('https://easysalary.app/terms/');
    _privacyRecognizer.onTap = () =>
        _openUrl('https://easysalary.app/privacy/');
  }

  @override
  void dispose() {
    _termsRecognizer.dispose();
    _privacyRecognizer.dispose();
    super.dispose();
  }

  static Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF000000).withValues(alpha: 0.12),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildHeader(),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                  child: _buildSelection(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Header ──────────────────────────────────────────────────────────────

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                color: Color(0xFFF3F4F6),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, size: 20, color: Color(0xFF6B7280)),
            ),
          ),
        ],
      ),
    );
  }

  // ── Selection ────────────────────────────────────────────────────────────

  Widget _buildSelection() {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 4),
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Image.asset('assets/icon/launcher_mini.png', width: 40, height: 40),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          l10n.labelWelcomeBack,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: Color(0xFF111827),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.labelLoginMethod,
          style: const TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
        _buildSocialButton(
          icon: Icons.g_translate,
          label: l10n.btnLoginGoogle,
          backgroundColor: Colors.white,
          textColor: AppColors.primary,
          iconColor: AppColors.primary,
          outlined: true,
          onTap: () => _handleSocialLogin(AuthHelper.instance.signInWithGoogle),
        ),
        if (Platform.isIOS) ...[
          const SizedBox(height: 12),
          _buildSocialButton(
            icon: Icons.apple,
            label: l10n.btnLoginApple,
            backgroundColor: Colors.white,
            textColor: const Color(0xFF111827),
            iconColor: const Color(0xFF111827),
            outlined: true,
            onTap: () => _handleSocialLogin(AuthHelper.instance.signInWithApple),
          ),
        ],
        const SizedBox(height: 12),
        _buildSocialButton(
          icon: Icons.email_outlined,
          label: l10n.btnLoginEmail,
          backgroundColor: Colors.white,
          textColor: AppColors.primary,
          iconColor: AppColors.primary,
          outlined: true,
          onTap: _openEmailAuthDialog,
        ),
        const SizedBox(height: 20),
        _buildAgreeText(),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildAgreeText() {
    final l10n = AppLocalizations.of(context)!;
    const linkStyle = TextStyle(
      color: AppColors.primary,
      fontSize: 12,
      decoration: TextDecoration.underline,
      decorationColor: AppColors.primary,
    );
    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        style: const TextStyle(fontSize: 12, color: Color(0xFF9CA3AF)),
        children: [
          TextSpan(text: '${l10n.loginAgreePrefix} '),
          TextSpan(text: l10n.menuTerms, style: linkStyle, recognizer: _termsRecognizer),
          TextSpan(text: ' ${l10n.loginAgreeAnd} '),
          TextSpan(text: l10n.menuPrivacy, style: linkStyle, recognizer: _privacyRecognizer),
        ],
      ),
    );
  }

  Widget _buildSocialButton({
    required IconData icon,
    required String label,
    required Color backgroundColor,
    required Color textColor,
    required Color iconColor,
    bool outlined = false,
    required VoidCallback onTap,
  }) {
    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          decoration: outlined
              ? BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.16),
                    width: 1,
                  ),
                  color: Colors.white,
                )
              : null,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Icon(icon, color: iconColor, size: 22),
              const SizedBox(width: 12),
              Text(
                label,
                style: TextStyle(
                  color: textColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Actions ──────────────────────────────────────────────────────────────

  void _openEmailAuthDialog() {
    // 先 pop 当前弹窗，再弹出邮箱登录弹窗
    // 用 overlay context 保证 pop 后 context 仍有效
    final overlay = Overlay.of(context, rootOverlay: true);
    Navigator.of(context).pop();
    showDialog(
      context: overlay.context,
      builder: (_) => const EmailAuthDialog(),
    );
  }

  Future<void> _handleSocialLogin(Future<dynamic> Function() loginMethod) async {
    // 须在 pop 登录弹窗前保存：弹窗 dispose 后，弹窗的 Overlay.context 无法再用于 Toast 的 Overlay.of
    final navigatorState = Navigator.of(context, rootNavigator: true);
    final rootContext = navigatorState.context;

    final overlayState = Overlay.of(context, rootOverlay: true);

    final overlayEntry = OverlayEntry(
      builder: (_) => Material(
        color: Colors.black.withValues(alpha: 0.25),
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(strokeWidth: 3),
                ),
                const SizedBox(height: 12),
                Text(
                  AppLocalizations.of(context)!.msgLoggingInPleaseWait,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF374151),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    Navigator.pop(context);
    overlayState.insert(overlayEntry);
    try {
      await loginMethod();
    } catch (e) {
      debugPrint('Social login error: $e');
      if (rootContext.mounted) {
        final l10n = AppLocalizations.of(rootContext);
        if (l10n != null) {
          ToastHelper.showError(
            rootContext,
            l10n.msgOperationFailed(e.toString()),
          );
        }
      }
    } finally {
      overlayEntry.remove();
    }
  }
}
