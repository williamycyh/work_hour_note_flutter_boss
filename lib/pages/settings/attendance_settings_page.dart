import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_text.dart';
import '../../utils/attendance_config.dart';
import '../../utils/break_deduction_config.dart';
import '../../utils/clock_shortcut_helper.dart';
import '../../utils/toast_helper.dart';
import '../../services/clocking_service.dart';
import 'break_deduction_settings_page.dart';
import 'shift_reminder_settings_page.dart';
import 'work_schedule_settings_page.dart';
import '../../widgets/required_hours_picker.dart';

class AttendanceSettingsPage extends StatefulWidget {
  const AttendanceSettingsPage({super.key});

  @override
  State<AttendanceSettingsPage> createState() => _AttendanceSettingsPageState();
}

class _AttendanceSettingsPageState extends State<AttendanceSettingsPage> {
  bool _autoCalculateDuration = true;
  double _requiredHours = 8.0;
  String _breakDeductionSummary = '';
  bool _shortcutSupported = false;
  bool _shortcutEnabled = false;
  String _shortcutNextLabel = '';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final config = await AttendanceConfig.load();
    await BreakDeductionConfig.ensureLoaded();
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _autoCalculateDuration = AttendanceConfig.getAutoCalculateDuration(
        config,
      );
      _requiredHours = roundRequiredHours(
        AttendanceConfig.getRequiredHours(config),
      );
      _breakDeductionSummary = BreakDeductionConfig.summaryLabel(
        noneLabel: l10n.attendanceRestNoDeduct,
        customLabel: l10n.breakDeductionCustomRules,
        hoursSuffix: l10n.suffixHours,
        minutesSuffix: l10n.suffixMinute,
      );
    });

    await _loadShortcutStatus();
  }

  Future<void> _loadShortcutStatus() async {
    final l10n = AppLocalizations.of(context)!;
    final supported = await ClockShortcutHelper.isSupported();
    final enabled = supported && await ClockShortcutHelper.isEnabled();
    final clockState = await ClockingService().loadTodayRecord();
    final labels = ClockShortcutHelper.labelsForState(
      l10n,
      clockedIn: clockState.clockedIn,
      clockedOut: clockState.clockedOut,
    );
    if (!mounted) return;
    setState(() {
      _shortcutSupported = supported;
      _shortcutEnabled = enabled;
      _shortcutNextLabel = labels.shortLabel;
    });
  }

  Future<void> _createClockShortcut() async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await ClockShortcutHelper.createShortcut(l10n);
    if (!mounted) return;
    if (ok) {
      if (Platform.isAndroid) {
        ToastHelper.showInfo(context, l10n.attendanceShortcutPinRequested);
      } else {
        ToastHelper.showSuccess(
          context,
          l10n.attendanceShortcutIosQuickActionEnabled,
        );
      }
    } else {
      ToastHelper.showError(context, l10n.attendanceShortcutPinFailed);
    }
    await _loadShortcutStatus();
  }

  Future<void> _refreshShortcutLabel() async {
    final l10n = AppLocalizations.of(context)!;
    final clockState = await ClockingService().loadTodayRecord();
    if (!mounted) return;
    await ClockShortcutHelper.syncShortcutLabel(
      l10n,
      clockedIn: clockState.clockedIn,
      clockedOut: clockState.clockedOut,
    );
    if (!mounted) return;
    ToastHelper.showSuccess(context, l10n.attendanceShortcutLabelUpdated);
    await _loadShortcutStatus();
  }

  Future<void> _openIosShortcutsApp() async {
    final l10n = AppLocalizations.of(context)!;
    final opened = await ClockShortcutHelper.openShortcutsApp();
    if (!mounted) return;
    if (!opened) {
      ToastHelper.showError(
        context,
        l10n.attendanceShortcutIosOpenShortcutsFailed,
      );
    }
  }

  Future<void> _saveAutoCalculateDuration(bool value) async {
    await AttendanceConfig.saveAutoCalculateDuration(value);
    setState(() => _autoCalculateDuration = value);
  }

  Future<void> _saveRequiredHours(double hours) async {
    await AttendanceConfig.saveRequiredHours(roundRequiredHours(hours));
    setState(() => _requiredHours = roundRequiredHours(hours));
  }

  Future<void> _openWorkScheduleSettings() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const WorkScheduleSettingsPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.backgroundLight,
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            AppLocalizations.of(context)!.attendanceTitle,
            style: AppText.pageTitle.copyWith(color: Colors.white),
          ),
          centerTitle: true,
          elevation: 0,
        ),
        body: Column(
          children: [
            const Divider(height: 1, thickness: 1, color: AppColors.dividerNav),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 24),
                children: [
                  _buildSectionHeader(
                    title: AppLocalizations.of(
                      context,
                    )!.attendanceFixedReminderSection,
                    hint: AppLocalizations.of(
                      context,
                    )!.attendanceFixedReminderHint,
                  ),
                  _buildSectionContainer(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      leading: const Icon(
                        Icons.access_time,
                        color: AppColors.primary,
                        size: 28,
                      ),
                      title: Text(
                        AppLocalizations.of(
                          context,
                        )!.attendanceWorkScheduleEntry,
                        style: AppText.listTitle,
                      ),
                      trailing: const Icon(
                        Icons.chevron_right,
                        color: Colors.black,
                        size: 28,
                      ),
                      onTap: _openWorkScheduleSettings,
                    ),
                  ),
                  _buildSectionHeader(
                    title: AppLocalizations.of(
                      context,
                    )!.attendanceShiftReminderSection,
                    hint: AppLocalizations.of(
                      context,
                    )!.attendanceShiftReminderHint,
                  ),
                  _buildSectionContainer(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      leading: const Icon(
                        Icons.event_repeat_outlined,
                        color: AppColors.primary,
                        size: 28,
                      ),
                      title: Text(
                        AppLocalizations.of(
                          context,
                        )!.shiftReminderSettingsEntry,
                        style: AppText.listTitle,
                      ),
                      trailing: const Icon(
                        Icons.chevron_right,
                        color: Colors.black,
                        size: 28,
                      ),
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ShiftReminderSettingsPage(),
                          ),
                        );
                      },
                    ),
                  ),
                  _buildSectionHeader(
                    title: AppLocalizations.of(
                      context,
                    )!.attendanceHoursCalcSection,
                  ),
                  _buildSectionContainer(
                    child: _buildAutoCalculateCard(isGrouped: true),
                  ),
                  _buildSectionHeader(
                    title: AppLocalizations.of(
                      context,
                    )!.attendanceShortcutSection,
                    hint: Platform.isIOS
                        ? (ClockShortcutHelper.supportsIosHomeAppShortcuts
                              ? AppLocalizations.of(
                                  context,
                                )!.attendanceShortcutIosSectionHint
                              : AppLocalizations.of(
                                  context,
                                )!.attendanceShortcutIosSectionHintLongPressOnly)
                        : AppLocalizations.of(context)!.attendanceShortcutHint,
                  ),
                  _buildSectionContainer(child: _buildShortcutCard()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShortcutCard() {
    if (Platform.isIOS) {
      return _buildIosShortcutCard();
    }
    return _buildAndroidShortcutCard();
  }

  Widget _buildAndroidShortcutCard() {
    final l10n = AppLocalizations.of(context)!;
    final statusText = !_shortcutSupported
        ? l10n.attendanceShortcutNotSupported
        : _shortcutEnabled
        ? l10n.attendanceShortcutPinned
        : l10n.attendanceShortcutNotPinned;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.shortcut_outlined,
                color: AppColors.primary,
                size: 28,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(statusText, style: AppText.listTitle),
                    if (_shortcutEnabled) ...[
                      const SizedBox(height: 4),
                      Text(
                        l10n.attendanceShortcutCurrentAction(
                          _shortcutNextLabel,
                        ),
                        style: AppText.bodySecondary.copyWith(
                          color: const Color(0xFF888888),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (_shortcutSupported && !_shortcutEnabled) ...[
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _createClockShortcut,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(l10n.attendanceShortcutCreate),
              ),
            ),
          ],
          if (_shortcutSupported && _shortcutEnabled) ...[
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: _refreshShortcutLabel,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(l10n.attendanceShortcutUpdateLabel),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildIosShortcutCard() {
    final l10n = AppLocalizations.of(context)!;
    final showHomeShortcuts = ClockShortcutHelper.supportsIosHomeAppShortcuts;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildIosMethodBlock(
            title: showHomeShortcuts
                ? l10n.attendanceShortcutIosMethod1Title
                : l10n.attendanceShortcutIosLongPressTitle,
            body: l10n.attendanceShortcutIosMethod1Body(l10n.appTitle),
            primaryLabel: _shortcutEnabled
                ? null
                : l10n.attendanceShortcutIosEnableQuickAction,
            onPrimary: _shortcutEnabled ? null : _createClockShortcut,
            primaryOutlined: false,
          ),
          if (showHomeShortcuts) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Divider(
                height: 1,
                thickness: 0.5,
                color: Color(0xFFEEEEEE),
              ),
            ),
            _buildIosMethodBlock(
              title: l10n.attendanceShortcutIosMethod2Title,
              body: l10n.attendanceShortcutIosMethod2Body(l10n.appTitle),
              primaryLabel: l10n.attendanceShortcutIosCreateHome,
              onPrimary: _openIosShortcutsApp,
              primaryOutlined: false,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildIosMethodBlock({
    required String title,
    required String body,
    String? status,
    String? statusDetail,
    String? primaryLabel,
    VoidCallback? onPrimary,
    required bool primaryOutlined,
  }) {
    final showPrimary = primaryLabel != null && onPrimary != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppText.listTitle),
        const SizedBox(height: 6),
        Text(
          body,
          style: AppText.bodySecondary.copyWith(
            color: const Color(0xFF888888),
            height: 1.4,
          ),
        ),
        if (status != null) ...[
          const SizedBox(height: 8),
          Text(status, style: AppText.body),
        ],
        if (statusDetail != null) ...[
          const SizedBox(height: 4),
          Text(
            statusDetail,
            style: AppText.bodySecondary.copyWith(
              color: const Color(0xFF888888),
            ),
          ),
        ],
        if (showPrimary) ...[
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: primaryOutlined
                ? OutlinedButton(
                    onPressed: onPrimary,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(primaryLabel),
                  )
                : ElevatedButton(
                    onPressed: onPrimary,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(primaryLabel),
                  ),
          ),
        ],
      ],
    );
  }

  Widget _buildAutoCalculateCard({bool isGrouped = false}) {
    return Container(
      padding: EdgeInsets.zero,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(isGrouped ? 0 : 12),
        boxShadow: isGrouped
            ? []
            : [
                BoxShadow(
                  color: const Color(0xFF171A1F).withOpacity(0.05),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 4,
            ),
            leading: const Icon(
              Icons.calculate_outlined,
              color: AppColors.primary,
              size: 28,
            ),
            title: Text(
              AppLocalizations.of(context)!.attendanceAutoCalc,
              style: AppText.listTitle,
            ),
            trailing: Switch(
              value: _autoCalculateDuration,
              onChanged: _saveAutoCalculateDuration,
              activeColor: AppColors.primary,
            ),
          ),
          if (_autoCalculateDuration) ...[
            _buildInnerDivider(),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 4,
              ),
              leading: const Icon(
                Icons.work_history_outlined,
                color: AppColors.primary,
                size: 28,
              ),
              title: Text(
                AppLocalizations.of(context)!.labelRequiredHours,
                style: AppText.listTitle,
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${formatRequiredHours(_requiredHours)} h',
                    style: AppText.listTitle.copyWith(
                      color: const Color(0xFF565D6D),
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right,
                    color: Colors.black,
                    size: 28,
                  ),
                ],
              ),
              onTap: () async {
                final picked = await showRequiredHoursPicker(
                  context,
                  current: _requiredHours,
                );
                if (picked != null) {
                  await _saveRequiredHours(picked);
                }
              },
            ),
          ],
          _buildInnerDivider(),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 4,
            ),
            leading: const Icon(
              Icons.free_breakfast_outlined,
              color: AppColors.primary,
              size: 28,
            ),
            title: Text(
              AppLocalizations.of(context)!.breakDeductionTitle,
              style: AppText.listTitle,
            ),
            subtitle: Text(
              _breakDeductionSummary,
              style: AppText.bodySecondary.copyWith(
                color: const Color(0xFF888888),
              ),
            ),
            trailing: const Icon(
              Icons.chevron_right,
              color: Colors.black,
              size: 28,
            ),
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const BreakDeductionSettingsPage(),
                ),
              );
              await BreakDeductionConfig.ensureLoaded();
              if (!mounted) return;
              final l10n = AppLocalizations.of(context)!;
              setState(() {
                _breakDeductionSummary = BreakDeductionConfig.summaryLabel(
                  noneLabel: l10n.attendanceRestNoDeduct,
                  customLabel: l10n.breakDeductionCustomRules,
                  hoursSuffix: l10n.suffixHours,
                  minutesSuffix: l10n.suffixMinute,
                );
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader({required String title, String? hint}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppText.bodySecondary.copyWith(
              color: AppColors.textSecondary,
              letterSpacing: 0.2,
            ),
          ),
          if (hint != null && hint.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              hint,
              style: AppText.caption.copyWith(
                color: const Color(0xFF999999),
                height: 1.35,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSectionContainer({required Widget child}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 0),
      decoration: const BoxDecoration(color: Colors.white),
      child: child,
    );
  }

  Widget _buildInnerDivider() {
    return const Divider(
      height: 1,
      thickness: 0.5,
      color: Color(0xFFEEEEEE),
      indent: 20,
      endIndent: 0,
    );
  }
}
