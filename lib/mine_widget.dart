import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
// TODO: 以后再加回来 - 3. Invite Friends
// import 'package:share_plus/share_plus.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import 'pages/settings/settings_page.dart';
import 'utils/auth_helper.dart';
import 'db/database_helper.dart';
import 'pages/login/login_dialog.dart';
import 'utils/app_colors.dart';
import 'utils/app_nav.dart';
import 'utils/app_text.dart';
import 'utils/app_theme.dart';
import 'utils/toast_helper.dart';
import 'widgets/ui/pressable_scale.dart';
import 'utils/app_config.dart';
import 'utils/backup_status_notifier.dart';
import 'app/app_rating_guide.dart';
import 'utils/share_app_helper.dart';
import 'pro/auto_backup_entitlement.dart';
import 'pro/auto_backup_toggle.dart';
import 'pro/cloud_restore.dart';
import 'pro/manual_cloud_backup.dart';
import 'pro/paywall_page.dart';
import 'pro/pro_config.dart';
import 'pro/pro_entry_button.dart';
import 'pro/pro_service.dart';

class MineWidget extends StatefulWidget {
  const MineWidget({super.key, required this.tabActiveTick});

  /// 每次用户切换到「我的」tab 时 +1，用于刷新立即云端备份旁的同步状态文案
  final ValueNotifier<int> tabActiveTick;

  @override
  State<MineWidget> createState() => _MineWidgetState();
}

class _MineWidgetState extends State<MineWidget> {
  bool _isAutoBackupEnabled = false;
  /// 自动备份 / 云端还原是否可用（仅 Pro）。
  bool _cloudBackupEntitled = false;
  User? _currentUser;
  StreamSubscription<User?>? _authSubscription;
  int _unsyncedRecordCount = 0;
  int _localWorkRecordCount = 0;

  void _onMineTabActive() {
    _loadUnsyncedRecordCount();
    _refreshCloudBackupEntitlement();
  }

  void _onBackupStatusChanged() {
    _loadUnsyncedRecordCount();
  }

  @override
  void initState() {
    super.initState();
    _loadPreferences();
    _loadUnsyncedRecordCount();
    _refreshCloudBackupEntitlement();
    _currentUser = AuthHelper.instance.currentUser;
    widget.tabActiveTick.addListener(_onMineTabActive);
    BackupStatusNotifier.revision.addListener(_onBackupStatusChanged);
    ProService.instance.addListener(_onProChanged);

    _authSubscription = AuthHelper.instance.authStateChanges.listen((user) {
      if (mounted) {
        setState(() {
          _currentUser = user;
          // 如果用户退出登录，自动关闭自动备份
          if (user == null) {
            if (_isAutoBackupEnabled) {
              _isAutoBackupEnabled = false;
              _saveAutoBackupPreference(false);
            }
          }
        });
        _refreshCloudBackupEntitlement();
      }
    });
  }

  void _onProChanged() {
    _refreshCloudBackupEntitlement();
    _loadPreferences();
  }

  Future<void> _refreshCloudBackupEntitlement() async {
    final ok = AutoBackupEntitlement.isAllowedSync;
    if (!mounted) return;
    setState(() {
      _cloudBackupEntitled = ok;
      // 非 Pro：开关强制关，并落盘，避免「未开通专业版」仍显示开启
      if (!ok && _isAutoBackupEnabled) {
        _isAutoBackupEnabled = false;
      }
    });
    if (!ok) {
      await AppConfig.saveAutoBackupEnabled(false);
    }
  }

  bool get _showProFeatureBadge =>
      ProConfig.iapEnabled && !_cloudBackupEntitled;

  @override
  void dispose() {
    ProService.instance.removeListener(_onProChanged);
    widget.tabActiveTick.removeListener(_onMineTabActive);
    BackupStatusNotifier.revision.removeListener(_onBackupStatusChanged);
    _authSubscription?.cancel();
    super.dispose();
  }

  /// 已登录：Auth `displayName`，否则 `User_` + UID 前六位。
  String _mineDisplayName(AppLocalizations l10n) {
    final user = _currentUser;
    if (user == null) return l10n.labelNotLoggedIn;
    final name = user.displayName?.trim();
    if (name != null && name.isNotEmpty) return name;
    final uid = user.uid;
    final prefix = uid.length >= 6 ? uid.substring(0, 6) : uid;
    return 'User_$prefix';
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final entitled = AutoBackupEntitlement.isAllowedSync;
    // Pro 默认开；非 Pro 强制关
    final prefOn = prefs.getBool(AppConfig.autoBackupEnabled) ?? entitled;
    if (mounted) {
      setState(() {
        _cloudBackupEntitled = entitled;
        _isAutoBackupEnabled = entitled && prefOn;
      });
    }
    if (!entitled && prefOn) {
      await AppConfig.saveAutoBackupEnabled(false);
    }
  }

  Future<void> _saveAutoBackupPreference(bool value) async {
    await AppConfig.saveAutoBackupEnabled(value);
  }

  Future<void> _loadUnsyncedRecordCount() async {
    final unsynced = await DatabaseHelper.instance.getUnsyncedRecordsCount();
    final local =
        await DatabaseHelper.instance.getLocalActiveWorkRecordsCount();
    if (!mounted) return;
    setState(() {
      _unsyncedRecordCount = unsynced;
      _localWorkRecordCount = local;
    });
  }

  Future<void> _handleFeedback() async {
    final emailLaunchUri = Uri(
      scheme: 'mailto',
      path: 'easysalary03@gmail.com',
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
    } catch (e) {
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

  Future<void> _handleLogin() async {
    if (_currentUser != null) {
      final l10n = AppLocalizations.of(context)!;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) {
          final screenW = MediaQuery.sizeOf(ctx).width;
          final dialogW = (screenW - 82).clamp(300.0, 420.0);
          return AlertDialog(
            backgroundColor: AppColors.backgroundWhite,
            insetPadding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            constraints: BoxConstraints(
              minWidth: dialogW,
              maxWidth: dialogW,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            titlePadding: const EdgeInsets.fromLTRB(28, 28, 28, 12),
            contentPadding: const EdgeInsets.fromLTRB(28, 0, 28, 12),
            actionsPadding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
            title: Text(
              l10n.dialogLogoutTitle,
              style: AppText.pageTitle.copyWith(fontSize: 20),
            ),
            content: Text(
              l10n.dialogLogoutContent,
              style: AppText.bodySecondary.copyWith(fontSize: 15, height: 1.45),
            ),
            actionsAlignment: MainAxisAlignment.end,
            actions: [
              OutlinedButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF6B7280),
                  textStyle: AppText.button,
                  side: BorderSide(
                    color: Colors.grey.withValues(alpha: 0.35),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  minimumSize: const Size(112, 48),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                ),
                child: Text(l10n.btnCancel),
              ),
              const SizedBox(width: 12),
              FilledButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  textStyle: AppText.button,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  minimumSize: const Size(112, 48),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                ),
                child: Text(l10n.btnConfirm),
              ),
            ],
          );
        },
      );
      if (confirmed != true || !mounted) return;

      await AuthHelper.instance.signOut();
      if (mounted) {
        ToastHelper.show(context, l10n.msgLogout);
      }
    } else {
      // 显示登录方式选择弹窗
      showDialog(
        context: context,
        builder: (context) => const LoginDialog(),
      );
    }
  }

  // TODO: 以后再加回来 - 3. Invite Friends
  // void _handleShareInvite() {
  //   if (_currentUser == null) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text(AppLocalizations.of(context)!.msgLoginRequired)),
  //     );
  //     return;
  //   }

  //   // Share Invite Code (UID)
  //   final inviteCode = _currentUser!.uid;
  //   Share.share(AppLocalizations.of(context)!.msgInviteShare(inviteCode));
  // }

  // TODO: 以后再加回来 - 4. Enter Invite Code
  // void _showInviteCodeDialog() {
  //   if (_currentUser == null) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text(AppLocalizations.of(context)!.msgLoginRequired)),
  //     );
  //     return;
  //   }

  //   final controller = TextEditingController();
  //   showDialog(
  //     context: context,
  //     builder: (context) => AlertDialog(
  //       title: Text(AppLocalizations.of(context)!.dialogInviteCodeTitle),
  //       content: TextField(
  //         controller: controller,
  //         decoration: InputDecoration(
  //           hintText: AppLocalizations.of(context)!.inputInviteCodeHint,
  //         ),
  //       ),
  //       actions: [
  //         TextButton(
  //           onPressed: () => Navigator.pop(context),
  //           child: Text(AppLocalizations.of(context)!.btnCancel),
  //         ),
  //         TextButton(
  //           onPressed: () async {
  //             final code = controller.text.trim();
  //             if (code.isEmpty) return;

  //             Navigator.pop(context);
  //             final success = await AuthHelper.instance.redeemInviteCode(code);
  //             if (mounted) {
  //               ScaffoldMessenger.of(context).showSnackBar(
  //                 SnackBar(
  //                     content: Text(success
  //                         ? AppLocalizations.of(context)!.msgInviteCodeSuccess
  //                         : AppLocalizations.of(context)!.msgInviteCodeFailed)),
  //               );
  //               if (success) _loadUserProfile(); // Reload to see updates if any
  //             }
  //           },
  //           child: Text(AppLocalizations.of(context)!.btnConfirm),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Column(
        children: [
          // 顶部弧形背景 + 独立浮层卡片（只覆盖卡片上半部分）
          Container(
            height: 330,
            color: AppColors.backgroundCanvas,
            child: Stack(
              children: [
                ClipPath(
                  clipper: _TopHeaderArcClipper(),
                  child: Container(
                    height: 240,
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                    ),
                    child: const SizedBox.shrink(),
                  ),
                ),
                Positioned(
                  left: 26,
                  right: 20,
                  top: 2,
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Image.asset(
                                'assets/icon/launcher_mini.png',
                                width: 22,
                                height: 22,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            l10n.appTitle,
                            style: AppText.pageTitle.copyWith(
                              color: Colors.white,
                              fontSize: 20,
                            ),
                          ),
                          // const Spacer(),
                          // Container(
                          //   width: 40,
                          //   height: 40,
                          //   decoration: BoxDecoration(
                          //     color: Colors.white.withValues(alpha: 0.2),
                          //     shape: BoxShape.circle,
                          //   ),
                          //   child: IconButton(
                          //     icon: const Icon(
                          //       Icons.settings_outlined,
                          //       color: Colors.white,
                          //       size: 20,
                          //     ),
                          //     onPressed: () {
                          //       Navigator.of(context).push(
                          //         MaterialPageRoute(
                          //           builder: (context) => const SettingsPage(),
                          //         ),
                          //       );
                          //     },
                          //   ),
                          // ),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 20,
                  right: 20,
                  top: 108,
                  child: _buildProfileCard(l10n),
                ),
              ],
            ),
          ),

          Expanded(
            child: Container(
              color: AppColors.backgroundCanvas,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 16),

                    // 菜单列表
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16.0, vertical: 0),
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.backgroundWhite,
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusMd),
                          boxShadow: AppTheme.elevationLow,
                          border: Border.all(color: const Color(0x0A171A1F)),
                        ),
                        child: Column(
                          children: [
                            if (ProConfig.iapEnabled) ...[
                              _buildMenuItem(
                                icon: Icons.diamond_outlined,
                                iconColor: AppColors.proGold,
                                title: AppLocalizations.of(context)!.menuPro(
                                  AppLocalizations.of(context)!.appTitle,
                                ),
                                trailing: Text(
                                  ProService.instance.isPro
                                      ? AppLocalizations.of(context)!
                                          .labelActivated
                                      : AppLocalizations.of(context)!
                                          .labelNotActivated,
                                  style: AppText.caption.copyWith(
                                    color: ProService.instance.isPro
                                        ? Colors.green
                                        : Colors.grey,
                                  ),
                                ),
                                onTap: () async {
                                  await PaywallPage.open(
                                    context,
                                    source: 'mine',
                                    showEvenIfPro: true,
                                  );
                                  if (!mounted) return;
                                  // 购买返回后强制重绘，避免仍显示「未开通」。
                                  setState(() {});
                                },
                              ),
                              _buildDivider(),
                            ],
                            _buildMenuItem(
                              icon: Icons.backup,
                              iconColor: AppColors.primary,
                              title: AppLocalizations.of(context)!.menuAutoBackup,
                              titleAccessory: _showProFeatureBadge
                                  ? const ProFeatureBadge()
                                  : null,
                              trailing: Switch(
                                value: _isAutoBackupEnabled,
                                onChanged: (value) async {
                                  final next = await AutoBackupToggle.apply(
                                    context: context,
                                    enable: value,
                                    paywallSource: 'auto_backup',
                                  );
                                  if (!mounted) return;
                                  if (next == null) {
                                    await _refreshCloudBackupEntitlement();
                                    return;
                                  }
                                  setState(() => _isAutoBackupEnabled = next);
                                },
                                activeThumbColor: AppColors.primary,
                              ),
                            ),
                            _buildDivider(),
                            _buildMenuItem(
                              icon: Icons.cloud_upload_outlined,
                              iconColor: AppColors.primary,
                              title:
                                  AppLocalizations.of(context)!.menuBackupNow,
                              trailing: _localWorkRecordCount == 0
                                  ? null
                                  : Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          _unsyncedRecordCount == 0
                                              ? AppLocalizations.of(context)!
                                                  .labelAllBackedUp
                                              : AppLocalizations.of(context)!
                                                  .labelUnsyncedItems(
                                                      _unsyncedRecordCount),
                                          style: AppText.caption.copyWith(
                                            color: _unsyncedRecordCount == 0
                                                ? AppColors.primary
                                                : const Color(0xFFFF9500),
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        const Icon(Icons.chevron_right,
                                            color: Colors.grey),
                                      ],
                                    ),
                              onTap: () => ManualCloudBackup.run(context),
                            ),
                            _buildDivider(),
                            _buildMenuItem(
                              icon: Icons.cloud_download_outlined,
                              iconColor: AppColors.primary,
                              title: AppLocalizations.of(context)!
                                  .menuRestoreFromCloud,
                              titleAccessory: _showProFeatureBadge
                                  ? const ProFeatureBadge()
                                  : null,
                              onTap: () async {
                                final result = await CloudRestore.run(
                                  context,
                                  paywallSource: 'restore',
                                );
                                if (!mounted) return;
                                if (result == CloudRestoreResult.needsPro) {
                                  await _refreshCloudBackupEntitlement();
                                }
                              },
                            ),
                            // TODO: 以后再加回来 — 邀请好友 / 输入邀请码
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // 设置 / 意见反馈 / 评分 / 分享
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16.0, vertical: 0),
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.backgroundWhite,
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusMd),
                          boxShadow: AppTheme.elevationLow,
                          border: Border.all(color: const Color(0x0A171A1F)),
                        ),
                        child: Column(
                          children: [
                            _buildMenuItem(
                              icon: Icons.settings_outlined,
                              iconColor: AppColors.primary,
                              title: AppLocalizations.of(context)!.menuSettings,
                              onTap: () {
                                AppNav.push(context, const SettingsPage());
                              },
                            ),
                            _buildDivider(),
                            _buildMenuItem(
                              icon: Icons.feedback_outlined,
                              iconColor: AppColors.primary,
                              title: AppLocalizations.of(context)!.menuFeedback,
                              subtitle: 'easysalary03@gmail.com',
                              onTap: _handleFeedback,
                            ),
                            _buildDivider(),
                            _buildMenuItem(
                              icon: Icons.star_outline,
                              iconColor: AppColors.primary,
                              title: AppLocalizations.of(context)!.menuRateApp,
                              onTap: () =>
                                  AppRatingGuide.instance.openStoreListing(),
                            ),
                            _buildDivider(),
                            _buildMenuItem(
                              icon: Icons.ios_share_outlined,
                              iconColor: AppColors.primary,
                              title: AppLocalizations.of(context)!.menuShareApp,
                              onTap: () => ShareAppHelper.share(
                                AppLocalizations.of(context)!.msgShareApp,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileCard(AppLocalizations l10n) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
      decoration: BoxDecoration(
        color: AppColors.backgroundWhite,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        boxShadow: AppTheme.elevationMid,
        border: Border.all(color: const Color(0x0A171A1F)),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 36,
                backgroundColor: const Color(0xFFEEEFFC),
                child: Icon(
                  Icons.person,
                  size: 44,
                  color: AppColors.primary.withValues(alpha: 0.5),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _mineDisplayName(l10n),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.pageTitle.copyWith(fontSize: 20),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      _currentUser != null
                          ? AuthHelper.instance.maskEmail(_currentUser!.email)
                          : l10n.labelClickAvatarLogin,
                      style: AppText.bodySecondary,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: _handleLogin,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                textStyle: AppText.button,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _currentUser != null ? Icons.logout : Icons.login,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _currentUser != null
                        ? l10n.btnLogout
                        : l10n.btnLoginImmediately,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.shield_outlined,
                size: 14,
                color: Colors.grey[400],
              ),
              const SizedBox(width: 5),
              Text(
                l10n.labelDataEncryptionOn,
                style: AppText.caption.copyWith(color: Colors.grey[400]),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required Color iconColor,
    required String title,
    String? subtitle,
    Widget? titleAccessory,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return PressableScale(
      enabled: onTap != null,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          style: AppText.listTitle,
                        ),
                      ),
                      if (titleAccessory != null) titleAccessory,
                    ],
                  ),
                  if (subtitle != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        subtitle,
                        style: AppText.bodySecondary,
                      ),
                    ),
                ],
              ),
            ),
            if (trailing != null)
              trailing
            else
              const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(
        height: 1, thickness: 1, indent: 60, color: AppColors.backgroundLight);
  }
}

class _TopHeaderArcClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    const arcDepth = 64.0;
    final path = Path()
      ..lineTo(0, size.height)
      ..quadraticBezierTo(
        size.width / 2,
        size.height - arcDepth,
        size.width,
        size.height,
      )
      ..lineTo(size.width, 0)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
