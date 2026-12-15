import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../db/pref_helper.dart';
import '../../region/region_factory.dart';
import '../../utils/attendance_config.dart';
import 'dialog_item_settings_page.dart';
import 'language_settings_page.dart';
import 'pay_period_settings_page.dart';
import '../../utils/language_provider.dart';
import '../../utils/language_display_names.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_config.dart';
import '../../utils/app_nav.dart';
import '../../utils/app_sound.dart';
import '../../utils/app_text.dart';
import '../../utils/auth_helper.dart';
import '../../utils/pay_period_config.dart';
import '../../utils/salary_config.dart';
import '../../utils/toast_helper.dart';
import '../../utils/work_system_constants.dart';
import '../../utils/notification_helper.dart';
import '../../widgets/app_pick_helpers.dart';
import '../../widgets/pay_period_settings_picker.dart';
import '../../widgets/ui/pressable_scale.dart';
import 'about_app_page.dart';
import 'country_select_page.dart';
import '../../utils/country_provider.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _workHoursReminderEnabled = false;
  String _workHoursReminderTime = '21:00';
  bool _coinSoundEnabled = true;
  int _weekStart = DateTime.sunday;

  final PrefHelper _prefHelper = PrefHelper();
  int _workSystemType = WorkSystemConstants.monthlySalaryOvertimeOnly;
  String _payPeriodTrailing = '';

  @override
  void initState() {
    super.initState();
    // 监听语言变化
    LanguageProvider.instance.addListener(_updateState);
    _loadReminderSettings();
    _loadCoinSoundSetting();
    _loadWeekStartSetting();
    _loadSalaryRelatedSummaries();
  }

  @override
  void dispose() {
    LanguageProvider.instance.removeListener(_updateState);
    super.dispose();
  }

  void _updateState() {
    if (mounted) {
      setState(() {});
      _loadSalaryRelatedSummaries();
    }
  }

  Future<void> _loadSalaryRelatedSummaries() async {
    final type = await _prefHelper.getWorkSystemType();
    final config = await SalaryConfig.load();
    if (!mounted) return;

    final l10n = AppLocalizations.of(context)!;
    final payPeriod = PayPeriodConfig.fromSalaryConfig(config);

    setState(() {
      _workSystemType = type;
      _payPeriodTrailing = payPeriodSummaryLabel(l10n, payPeriod);
    });
  }

  Future<void> _openWorkSystemPage() async {
    await AppNav.push(context, RegionFactory.current.buildWorkSystemPage());
    await _loadSalaryRelatedSummaries();
  }

  Future<void> _openPayPeriodSettings() async {
    await AppNav.push(
      context,
      PayPeriodSettingsPage(workSystemType: _workSystemType),
    );
    await _loadSalaryRelatedSummaries();
  }

  Future<void> _loadReminderSettings() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _workHoursReminderEnabled =
          prefs.getBool(AttendanceConfig.workHoursReminderEnabled) ?? false;
      _workHoursReminderTime =
          prefs.getString(AttendanceConfig.workHoursReminderTime) ?? '21:00';
    });
  }

  Future<void> _loadCoinSoundSetting() async {
    final enabled = await AppConfig.isCoinSoundEnabled();
    if (!mounted) return;
    setState(() => _coinSoundEnabled = enabled);
  }

  Future<void> _saveCoinSoundEnabled(bool value) async {
    await AppSound.setCoinSoundEnabled(value);
    if (!mounted) return;
    setState(() => _coinSoundEnabled = value);
  }

  Future<void> _loadWeekStartSetting() async {
    final weekStart = await AppConfig.getCalendarWeekStart();
    if (!mounted) return;
    setState(() => _weekStart = weekStart);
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
            onTap: () => Navigator.of(ctx).pop(weekday),
          );
        }

        return Container(
          decoration: const BoxDecoration(
            color: AppColors.backgroundWhite,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          padding: EdgeInsets.only(
            top: 8,
            bottom: MediaQuery.of(ctx).padding.bottom + 12,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE5E7EB),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 12),
              Text(l10n.settingsWeekStart, style: AppText.pageTitle),
              const SizedBox(height: 8),
              option(DateTime.sunday),
              option(DateTime.monday),
            ],
          ),
        );
      },
    );
    if (picked == null || picked == _weekStart) return;
    await AppConfig.saveCalendarWeekStart(picked);
    if (!mounted) return;
    setState(() => _weekStart = picked);
  }

  TimeOfDay _parseTime(String timeStr) {
    final parts = timeStr.split(':');
    return TimeOfDay(
      hour: int.tryParse(parts[0]) ?? 21,
      minute: int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0,
    );
  }

  Future<void> _saveWorkHoursReminderEnabled(bool value) async {
    await AttendanceConfig.saveWorkHoursReminderEnabled(value);
    setState(() {
      _workHoursReminderEnabled = value;
    });
    if (value) {
      await NotificationHelper().requestPermissions();
      await _scheduleWorkHoursReminderNotification();
    } else {
      await NotificationHelper().cancelNotification(
          NotificationHelper.workHoursReminderNotificationId);
    }
  }

  Future<void> _saveWorkHoursReminderTime(String time) async {
    await AttendanceConfig.saveWorkHoursReminderTime(time);
    setState(() {
      _workHoursReminderTime = time;
    });
    if (_workHoursReminderEnabled) {
      await _scheduleWorkHoursReminderNotification();
    }
  }

  Future<void> _scheduleWorkHoursReminderNotification() async {
    final reminderTime = _parseTime(_workHoursReminderTime);
    await NotificationHelper().scheduleDailyFixedTimeNotification(
      id: NotificationHelper.workHoursReminderNotificationId,
      title: AppLocalizations.of(context)!.notificationWorkHoursTitle,
      body: AppLocalizations.of(context)!.notificationWorkHoursBody,
      reminderTime: reminderTime,
    );
  }

  Future<void> _pickWorkHoursReminderTime() async {
    final picked = await showAppTimePicker(
      context: context,
      initialTime: _parseTime(_workHoursReminderTime),
      helpText: AppLocalizations.of(context)!.dialogSelectWorkHoursReminderTime,
    );
    if (picked == null) return;
    final value =
        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    await _saveWorkHoursReminderTime(value);
  }

  // 获取当前语言的显示名称
  String _getCurrentLanguageName() {
    return LanguageDisplayNames.forLocale(LanguageProvider.instance.locale);
  }


  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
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
          // 第一組：國家/地區 + 語言設定
          _buildSection([
            _buildSettingItem(
              title: l10n.menuCountry,
              leadingIcon: Icons.public,
              leadingIconColor: AppColors.primary,
              trailingText: CountryProvider.instance.country.nativeName,
              onTap: () async {
                await AppNav.push(context, const CountrySelectPage());
                if (mounted) setState(() {});
              },
            ),
            _buildDivider(),
            _buildSettingItem(
              title: l10n.menuLanguage,
              leadingIcon: Icons.language,
              leadingIconColor: AppColors.primary,
              trailingText: _getCurrentLanguageName(),
              onTap: () async {
                await AppNav.push(context, const LanguageSettingsPage());
                if (mounted) {
                  setState(() {});
                }
              },
            ),
          ]),
          const SizedBox(height: 12),
          // 第二組：工時模式 / 薪資相關 / 結算週期
          _buildSection([
            _buildSettingItem(
              title: l10n.settingsSalaryRelated,
              leadingIcon: Icons.payments_outlined,
              leadingIconColor: AppColors.primary,
              onTap: _openWorkSystemPage,
            ),
            _buildDivider(),
            _buildSettingItem(
              title: l10n.settingAttendanceCycle,
              leadingIcon: Icons.date_range_outlined,
              leadingIconColor: AppColors.primary,
              trailingText: _payPeriodTrailing,
              onTap: _openPayPeriodSettings,
            ),
            _buildDivider(),
            _buildSettingItem(
              title: l10n.settingsWeekStart,
              leadingIcon: Icons.calendar_view_week_outlined,
              leadingIconColor: AppColors.primary,
              trailingText: _weekStartLabel(l10n, _weekStart),
              onTap: _pickWeekStart,
            ),
          ]),
          const SizedBox(height: 12),
          // 第三組：記錄與提醒
          _buildSection([
            _buildSettingItem(
              title: l10n.dialogSettingsTitle,
              leadingIcon: Icons.tune,
              leadingIconColor: AppColors.primary,
              onTap: () {
                AppNav.push(context, const DialogItemSettingsPage());
              },
            ),
            _buildDivider(),
            _buildSettingItem(
              title: l10n.attendanceWorkHoursReminder,
              leadingIcon: Icons.alarm_outlined,
              leadingIconColor: AppColors.primary,
              showChevron: false,
              trailing: Switch(
                value: _workHoursReminderEnabled,
                onChanged: _saveWorkHoursReminderEnabled,
                activeThumbColor: AppColors.primary,
              ),
            ),
            if (_workHoursReminderEnabled) ...[
              _buildDivider(),
              _buildSettingItem(
                title: l10n.attendanceWorkHoursReminderTime,
                leadingIcon: Icons.schedule_outlined,
                leadingIconColor: AppColors.primary,
                trailingText: _workHoursReminderTime,
                onTap: _pickWorkHoursReminderTime,
              ),
            ],
            _buildDivider(),
            _buildSettingItem(
              title: l10n.settingsCoinSound,
              leadingIcon: Icons.volume_up_outlined,
              leadingIconColor: AppColors.primary,
              showChevron: false,
              trailing: Switch(
                value: _coinSoundEnabled,
                onChanged: _saveCoinSoundEnabled,
                activeThumbColor: AppColors.primary,
              ),
            ),
          ]),
          const SizedBox(height: 12),
          // 關於 / 刪除帳號（備份入口只保留在「我的」）
          _buildSection([
            _buildSettingItem(
              title: l10n.menuAbout,
              leadingIcon: Icons.info_outline,
              leadingIconColor: AppColors.primary,
              onTap: () {
                AppNav.push(context, const AboutAppPage());
              },
            ),
            _buildDivider(),
            _buildSettingItem(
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

  Future<void> _handleDeleteAccount() async {
    final l10n = AppLocalizations.of(context)!;

    if (AuthHelper.instance.currentUser == null) {
      ToastHelper.show(context, l10n.msgLoginRequired);
      return;
    }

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
            l10n.dialogDeleteAccountTitle,
            style: AppText.pageTitle.copyWith(fontSize: 20),
          ),
          content: Text(
            l10n.dialogDeleteAccountContent,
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
                backgroundColor: const Color(0xFFE53935),
                foregroundColor: Colors.white,
                textStyle: AppText.button,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                minimumSize: const Size(112, 48),
                padding:
                    const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
              ),
              child: Text(l10n.btnDeleteAccountConfirm),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !mounted) return;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const Center(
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

  Widget _buildSettingItem({
    required String title,
    String? trailingText,
    Widget? trailing,
    Widget? titleAccessory,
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
            ? Icon(leadingIcon, color: leadingIconColor, size: 28)
            : null,
        title: Row(
          children: [
            Flexible(
              child: Text(
                title,
                style: titleColor == null
                    ? AppText.listTitle
                    : AppText.listTitle.copyWith(color: titleColor),
              ),
            ),
            if (titleAccessory != null) titleAccessory,
          ],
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
        // 点击由 PressableScale 处理，避免与缩放手势抢事件
        onTap: null,
      ),
    );
  }

  Widget _buildSection(List<Widget> children) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 0),
      decoration: const BoxDecoration(
        color: Colors.white,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: children,
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(
      height: 1,
      thickness: 0.5,
      indent: 20,
      endIndent: 0,
      color: Color(0xFFEEEEEE),
    );
  }
}
