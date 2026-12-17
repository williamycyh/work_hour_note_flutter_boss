import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';

import '../pages/settings/about_app_page.dart';
import '../pages/settings/country_select_page.dart';
import '../pages/settings/language_settings_page.dart';
import '../utils/app_colors.dart';
import '../utils/app_config.dart';
import '../utils/app_nav.dart';
import '../utils/app_text.dart';
import '../utils/auth_helper.dart';
import '../utils/country_provider.dart';
import '../utils/language_display_names.dart';
import '../utils/language_provider.dart';
import '../utils/toast_helper.dart';
import '../widgets/ui/pressable_scale.dart';
import 'boss_company_settings_page.dart';
import 'boss_store_schedule_page.dart';
import 'boss_strings.dart';
import 'boss_workspace.dart';

/// 老板版设置页：公司制度 + 通用项（对齐个人版设置结构）。
class BossSettingsPage extends StatefulWidget {
  const BossSettingsPage({super.key});

  @override
  State<BossSettingsPage> createState() => _BossSettingsPageState();
}

class _BossSettingsPageState extends State<BossSettingsPage> {
  int _weekStart = DateTime.sunday;
  String _storeName = '';

  @override
  void initState() {
    super.initState();
    LanguageProvider.instance.addListener(_onLanguage);
    CountryProvider.instance.addListener(_onLanguage);
    _load();
  }

  @override
  void dispose() {
    LanguageProvider.instance.removeListener(_onLanguage);
    CountryProvider.instance.removeListener(_onLanguage);
    super.dispose();
  }

  void _onLanguage() {
    if (mounted) setState(() {});
  }

  Future<void> _load() async {
    final week = await AppConfig.getCalendarWeekStart();
    final name = await BossWorkspace.instance.storeName();
    if (!mounted) return;
    setState(() {
      _weekStart = week;
      _storeName = name;
    });
  }

  Future<void> _openCompanySettings() async {
    await AppNav.push(context, const BossCompanySettingsPage());
    if (!mounted) return;
    final name = await BossWorkspace.instance.storeName();
    if (mounted) setState(() => _storeName = name);
  }

  String _weekStartLabel(AppLocalizations l10n, int weekday) {
    return weekday == DateTime.monday
        ? l10n.settingsWeekStartMonday
        : l10n.settingsWeekStartSunday;
  }

  Future<void> _pickWeekStart() async {
    final l10n = AppLocalizations.of(context)!;
    final picked = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        Widget option(int weekday) {
          final selected = weekday == _weekStart;
          return ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 24),
            title: Text(
              _weekStartLabel(l10n, weekday),
              style: selected
                  ? AppText.listTitle.copyWith(color: AppColors.primary)
                  : AppText.listTitle,
            ),
            trailing: selected
                ? const Icon(Icons.check, color: AppColors.primary)
                : null,
            onTap: () => Navigator.pop(ctx, weekday),
          );
        }

        return SafeArea(
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 8),
                option(DateTime.sunday),
                option(DateTime.monday),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
    if (picked == null) return;
    await AppConfig.saveCalendarWeekStart(picked);
    if (mounted) setState(() => _weekStart = picked);
  }

  Future<void> _handleDeleteAccount() async {
    final l10n = AppLocalizations.of(context)!;
    if (AuthHelper.instance.currentUser == null) {
      ToastHelper.show(context, l10n.msgLoginRequired);
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.dialogDeleteAccountTitle),
        content: Text(l10n.dialogDeleteAccountContent),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.btnCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(l10n.btnDeleteAccountConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      ),
    );
    try {
      await AuthHelper.instance.deleteAccount();
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
      ToastHelper.show(context, l10n.msgDeleteAccountSuccess);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
      if (e.code == 'requires-recent-login') {
        ToastHelper.showError(context, l10n.msgDeleteAccountReauthRequired);
      } else {
        ToastHelper.showError(
          context,
          l10n.msgDeleteAccountFailed(e.message ?? e.code),
        );
      }
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
      ToastHelper.showError(context, l10n.msgDeleteAccountFailed(e.toString()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final s = BossStrings.of(context);

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: Text(
          l10n.menuSettings,
          style: AppText.pageTitle.copyWith(color: Colors.white),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 12),
        children: [
          _section([
            _item(
              title: s.companySettingsTitle,
              leadingIcon: Icons.storefront_outlined,
              trailingText: _storeName.isEmpty ? null : _storeName,
              onTap: _openCompanySettings,
            ),
            _divider(),
            _item(
              title: s.storeScheduleTitle,
              leadingIcon: Icons.calendar_month_outlined,
              onTap: () => AppNav.push(context, const BossStoreSchedulePage()),
            ),
          ]),
          const SizedBox(height: 12),
          _section([
            _item(
              title: l10n.menuCountry,
              leadingIcon: Icons.public,
              trailingText: CountryProvider.instance.country.nativeName,
              onTap: () async {
                await AppNav.push(context, const CountrySelectPage());
                if (mounted) setState(() {});
              },
            ),
            _divider(),
            _item(
              title: l10n.menuLanguage,
              leadingIcon: Icons.language,
              trailingText: LanguageDisplayNames.forLocale(
                LanguageProvider.instance.locale,
              ),
              onTap: () async {
                await AppNav.push(context, const LanguageSettingsPage());
                if (mounted) setState(() {});
              },
            ),
          ]),
          const SizedBox(height: 12),
          _section([
            _item(
              title: l10n.settingsWeekStart,
              leadingIcon: Icons.calendar_view_week_outlined,
              trailingText: _weekStartLabel(l10n, _weekStart),
              onTap: _pickWeekStart,
            ),
          ]),
          const SizedBox(height: 12),
          _section([
            _item(
              title: l10n.menuAbout,
              leadingIcon: Icons.info_outline,
              onTap: () => AppNav.push(context, const AboutAppPage()),
            ),
            _divider(),
            _item(
              title: l10n.menuDeleteAccount,
              leadingIcon: Icons.person_remove_outlined,
              leadingIconColor: const Color(0xFFE53935),
              titleColor: const Color(0xFFE53935),
              onTap: _handleDeleteAccount,
            ),
          ]),
        ],
      ),
    );
  }

  Widget _item({
    required String title,
    String? trailingText,
    Widget? trailing,
    IconData? leadingIcon,
    Color? leadingIconColor,
    Color? titleColor,
    bool showChevron = true,
    VoidCallback? onTap,
  }) {
    final rowTap = onTap ?? (trailing == null ? () {} : null);
    return PressableScale(
      enabled: rowTap != null,
      onTap: rowTap,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        leading: leadingIcon != null
            ? Icon(
                leadingIcon,
                color: leadingIconColor ?? AppColors.primary,
                size: 28,
              )
            : null,
        title: Text(
          title,
          style: titleColor == null
              ? AppText.listTitle
              : AppText.listTitle.copyWith(color: titleColor),
        ),
        trailing: trailing ??
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (trailingText != null)
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.sizeOf(context).width * 0.38,
                    ),
                    child: Text(
                      trailingText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                      style: AppText.listValue,
                    ),
                  ),
                if (showChevron)
                  const Icon(Icons.chevron_right, color: Colors.grey),
              ],
            ),
        onTap: null,
      ),
    );
  }

  Widget _section(List<Widget> children) {
    return Container(
      color: Colors.white,
      child: Column(mainAxisSize: MainAxisSize.min, children: children),
    );
  }

  Widget _divider() {
    return const Divider(
      height: 1,
      thickness: 0.5,
      indent: 20,
      endIndent: 0,
      color: Color(0xFFEEEEEE),
    );
  }
}
