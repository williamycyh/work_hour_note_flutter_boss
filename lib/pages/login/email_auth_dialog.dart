import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../utils/auth_helper.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import '../../utils/toast_helper.dart';
import '../../utils/app_colors.dart';

class EmailAuthDialog extends StatefulWidget {
  const EmailAuthDialog({super.key});

  @override
  State<EmailAuthDialog> createState() => _EmailAuthDialogState();
}

class _EmailAuthDialogState extends State<EmailAuthDialog> {
  bool _isSignUp = false;
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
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
                  child: _buildForm(),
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
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Color(0xFF374151)),
            onPressed: () => Navigator.of(context).pop(),
            tooltip: AppLocalizations.of(context)!.tooltipBack,
          ),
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

  // ── Form ─────────────────────────────────────────────────────────────────

  Widget _buildForm() {
    final l10n = AppLocalizations.of(context)!;
    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
    );
    final focusedBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
    );
    const labelStyle = TextStyle(color: Color(0xFF9CA3AF), fontSize: 14);
    const floatingLabelStyle = TextStyle(color: AppColors.primary, fontSize: 12);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.10),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.email_outlined, color: AppColors.primary, size: 28),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          _isSignUp ? l10n.titleCreateAccount : l10n.titleEmailLogin,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: Color(0xFF111827),
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),

        // Email
        TextFormField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            labelText: l10n.labelEmail,
            hintText: l10n.hintEmail,
            prefixIcon: const Icon(Icons.email_outlined, color: AppColors.primary, size: 20),
            filled: true,
            fillColor: AppColors.primary.withValues(alpha: 0.05),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            enabledBorder: inputBorder,
            focusedBorder: focusedBorder,
            labelStyle: labelStyle,
            floatingLabelStyle: floatingLabelStyle,
          ),
        ),
        const SizedBox(height: 16),

        // Password
        TextFormField(
          controller: _passwordController,
          obscureText: _obscurePassword,
          decoration: InputDecoration(
            labelText: l10n.labelPassword,
            prefixIcon: const Icon(Icons.lock_outline, color: AppColors.primary, size: 20),
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword ? Icons.visibility_off : Icons.visibility,
                color: AppColors.primary,
                size: 20,
              ),
              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
            ),
            filled: true,
            fillColor: AppColors.primary.withValues(alpha: 0.05),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            enabledBorder: inputBorder,
            focusedBorder: focusedBorder,
            labelStyle: labelStyle,
            floatingLabelStyle: floatingLabelStyle,
          ),
        ),

        // Forgot password（仅登录模式显示）
        if (!_isSignUp) ...[
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _handleForgotPassword,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                l10n.btnForgotPassword,
                style: const TextStyle(color: AppColors.primary, fontSize: 13),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ] else
          const SizedBox(height: 24),

        // Submit
        if (_isLoading)
          const Center(child: CircularProgressIndicator(color: AppColors.primary))
        else
          FilledButton(
            onPressed: _handleEmailAuth,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(
              _isSignUp ? l10n.btnSignUp : l10n.btnLoginAction,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
          ),

        const SizedBox(height: 16),

        // Toggle login ↔ signup
        TextButton(
          onPressed: () => setState(() => _isSignUp = !_isSignUp),
          child: RichText(
            text: TextSpan(
              style: const TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
              children: [
                TextSpan(text: _isSignUp ? l10n.labelHasAccount : l10n.labelNoAccount),
                TextSpan(
                  text: _isSignUp ? l10n.btnLogin : l10n.btnGoSignUp,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ── Email login / signup ─────────────────────────────────────────────────

  Future<void> _handleEmailAuth() async {
    FocusScope.of(context).unfocus();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final l10n = AppLocalizations.of(context)!;

    if (email.isEmpty || password.isEmpty) {
      ToastHelper.show(context, l10n.msgInputEmailPassword);
      return;
    }

    setState(() => _isLoading = true);

    try {
      if (_isSignUp) {
        await AuthHelper.instance.signUpWithEmail(email, password);
      } else {
        await AuthHelper.instance.signInWithEmail(email, password);
      }
      if (mounted) Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      debugPrint('FirebaseAuthException: code=${e.code}, msg=${e.message}');
      final msg = e.message ?? '';
      if (e.code == 'email-already-in-use') {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: AppColors.backgroundWhite,
            title: Text(AppLocalizations.of(ctx)!.titleEmailRegistered),
            content: Text(AppLocalizations.of(ctx)!.contentEmailRegistered),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(AppLocalizations.of(ctx)!.btnCancel),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  setState(() => _isSignUp = false);
                  _handleEmailAuth();
                },
                child: Text(AppLocalizations.of(ctx)!.btnGoEmailLogin),
              ),
            ],
          ),
        );
      } else if (e.code == 'weak-password') {
        ToastHelper.showError(context, l10n.msgWeakPassword);
      } else if (e.code == 'invalid-email') {
        ToastHelper.showError(context, l10n.msgInvalidEmail);
      } else if (e.code == 'user-not-found' ||
          msg.contains('USER_NOT_FOUND')) {
        ToastHelper.showError(context, l10n.msgUserNotFound,
            duration: const Duration(seconds: 4));
      } else if (e.code == 'wrong-password' ||
          msg.contains('INVALID_PASSWORD')) {
        ToastHelper.showError(context, l10n.msgWrongPassword,
            duration: const Duration(seconds: 4));
      } else if (e.code == 'invalid-credential' ||
          e.code == 'internal-error' ||
          msg.contains('INVALID_LOGIN_CREDENTIALS')) {
        // 新版 Firebase SDK：不区分邮箱/密码错误，统一返回此 code
        ToastHelper.showError(context, l10n.msgLoginError,
            duration: const Duration(seconds: 4));
      } else if (e.code == 'too-many-requests') {
        ToastHelper.showError(context, l10n.msgTooManyRequests,
            duration: const Duration(seconds: 4));
      } else if (e.code == 'user-disabled') {
        ToastHelper.showError(context, l10n.msgUserDisabled,
            duration: const Duration(seconds: 4));
      } else {
        ToastHelper.showError(context, '[${e.code}] $msg',
            duration: const Duration(seconds: 5));
      }
    } catch (e) {
      if (mounted) {
        ToastHelper.showError(
            context, AppLocalizations.of(context)!.msgOperationFailed(e.toString()));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ── Forgot password ──────────────────────────────────────────────────────

  void _handleForgotPassword() {
    final overlay = Overlay.of(context, rootOverlay: true);
    final email = _emailController.text.trim();
    Navigator.of(context).pop();
    showDialog(
      context: overlay.context,
      builder: (_) => _ForgotPasswordDialog(initialEmail: email),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Forgot-password dialog — owns its own controller lifecycle
// ─────────────────────────────────────────────────────────────────────────────

class _ForgotPasswordDialog extends StatefulWidget {
  const _ForgotPasswordDialog({this.initialEmail = ''});

  final String initialEmail;

  @override
  State<_ForgotPasswordDialog> createState() => _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends State<_ForgotPasswordDialog> {
  late final TextEditingController _emailController;
  bool _isLoading = false;
  bool _emailSent = false;
  String _sentToEmail = '';

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _doReset() async {
    FocusScope.of(context).unfocus();
    final email = _emailController.text.trim();
    final l10n = AppLocalizations.of(context)!;

    if (email.isEmpty) {
      ToastHelper.show(context, l10n.msgEnterEmailToReset);
      return;
    }

    setState(() => _isLoading = true);
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      if (mounted) {
        setState(() {
          _emailSent = true;
          _sentToEmail = email;
        });
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        ToastHelper.showError(
            context, l10n.msgOperationFailed(e.message ?? ''));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      child: AnimatedSize(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeInOut,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 360),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF000000).withValues(alpha: 0.10),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
          child: _emailSent
              ? _buildSuccessView(l10n)
              : _buildFormView(l10n),
        ),
      ),
    );
  }

  // ── 发送成功界面 ──────────────────────────────────────────────────────────

  Widget _buildSuccessView(AppLocalizations l10n) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: Color(0xFFDCFCE7),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.mark_email_read_outlined,
              color: Color(0xFF16A34A),
              size: 32,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          l10n.titleEmailSent,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Color(0xFF111827),
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          _sentToEmail,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.primary,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        Text(
          l10n.msgPasswordResetSent,
          style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 28),
        FilledButton(
          onPressed: () => Navigator.pop(context),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
          child: Text(
            l10n.btnConfirm,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  // ── 表单界面 ─────────────────────────────────────────────────────────────

  Widget _buildFormView(AppLocalizations l10n) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.10),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.lock_reset,
                color: AppColors.primary, size: 28),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          l10n.titleForgotPassword,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Color(0xFF111827),
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          l10n.msgForgotPasswordHint,
          style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        TextField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            labelText: l10n.labelEmail,
            prefixIcon: const Icon(Icons.email_outlined,
                color: AppColors.primary, size: 20),
            filled: true,
            fillColor: AppColors.primary.withValues(alpha: 0.05),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: AppColors.primary, width: 1.5),
            ),
            labelStyle:
                const TextStyle(color: Color(0xFF9CA3AF), fontSize: 14),
            floatingLabelStyle:
                const TextStyle(color: AppColors.primary, fontSize: 12),
          ),
        ),
        const SizedBox(height: 20),
        if (_isLoading)
          const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          )
        else
          FilledButton(
            onPressed: _doReset,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(
              l10n.btnResetPassword,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            l10n.btnCancel,
            style: const TextStyle(color: Color(0xFF6B7280)),
          ),
        ),
      ],
    );
  }
}
