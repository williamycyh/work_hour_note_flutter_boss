import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';

import '../../utils/app_colors.dart';
import '../../utils/app_text.dart';
import '../../utils/attendance_config.dart';
import '../../utils/dialog_field_config.dart';
import '../../utils/global_attendance_reminder_scheduler.dart';
import '../../utils/notification_helper.dart';
import '../../utils/overtime_by_end_time_helper.dart';
import '../../region/region_factory.dart';
import '../../widgets/app_pick_helpers.dart';

class WorkScheduleSettingsPage extends StatefulWidget {
  const WorkScheduleSettingsPage({super.key});

  @override
  State<WorkScheduleSettingsPage> createState() =>
      _WorkScheduleSettingsPageState();
}

class _WorkScheduleSettingsPageState extends State<WorkScheduleSettingsPage> {
  bool _loading = true;

  bool _overtimeByEndTimeEnabled = false;
  String _clockInTime = '09:00';
  String _clockOutTime = '18:00';

  bool _clockInReminderEnabled = false;
  bool _clockOutReminderEnabled = false;
  int _clockInReminderMinutes = 5;
  int _clockOutReminderMinutes = 5;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final config = await AttendanceConfig.load();
    if (!mounted) return;
    setState(() {
      _overtimeByEndTimeEnabled =
          AttendanceConfig.getOvertimeByEndTimeEnabled(config);
      _clockInTime = AttendanceConfig.getClockInTime(config);
      _clockOutTime = AttendanceConfig.getClockOutTime(config);
      _clockInReminderEnabled =
          AttendanceConfig.getClockInReminderEnabled(config);
      _clockOutReminderEnabled =
          AttendanceConfig.getClockOutReminderEnabled(config);
      _clockInReminderMinutes = AttendanceConfig.getClockInReminderTime(config);
      _clockOutReminderMinutes =
          AttendanceConfig.getClockOutReminderTime(config);
      _loading = false;
    });

    if (_clockInReminderEnabled || _clockOutReminderEnabled) {
      await GlobalAttendanceReminderScheduler.reschedule(context);
    }
  }

  Future<void> _setOvertimeByEndTimeEnabled(bool value) async {
    await AttendanceConfig.saveOvertimeByEndTimeEnabled(value);
    if (value) {
      await DialogFieldConfig.saveShowStartEndTime(true);
    }
    if (!mounted) return;
    setState(() => _overtimeByEndTimeEnabled = value);
  }

  Future<void> _saveClockInTime(String time) async {
    await AttendanceConfig.saveClockInTime(time);
    if (!mounted) return;
    setState(() => _clockInTime = time);
    if (_clockInReminderEnabled) {
      await GlobalAttendanceReminderScheduler.reschedule(context);
    }
  }

  Future<void> _saveClockOutTime(String time) async {
    await AttendanceConfig.saveClockOutTime(time);
    if (!mounted) return;
    setState(() => _clockOutTime = time);
    if (_clockOutReminderEnabled) {
      await GlobalAttendanceReminderScheduler.reschedule(context);
    }
  }

  Future<void> _saveClockInReminderEnabled(bool value) async {
    await AttendanceConfig.saveClockInReminderEnabled(value);
    if (!mounted) return;
    setState(() => _clockInReminderEnabled = value);
    if (value) {
      await NotificationHelper().requestPermissions();
    }
    await GlobalAttendanceReminderScheduler.reschedule(context);
  }

  Future<void> _saveClockOutReminderEnabled(bool value) async {
    await AttendanceConfig.saveClockOutReminderEnabled(value);
    if (!mounted) return;
    setState(() => _clockOutReminderEnabled = value);
    if (value) {
      await NotificationHelper().requestPermissions();
    }
    await GlobalAttendanceReminderScheduler.reschedule(context);
  }

  Future<void> _saveClockInReminderTime(int minutes) async {
    await AttendanceConfig.saveClockInReminderTime(minutes);
    if (!mounted) return;
    setState(() => _clockInReminderMinutes = minutes);
    if (_clockInReminderEnabled) {
      await GlobalAttendanceReminderScheduler.reschedule(context);
    }
  }

  Future<void> _saveClockOutReminderTime(int minutes) async {
    await AttendanceConfig.saveClockOutReminderTime(minutes);
    if (!mounted) return;
    setState(() => _clockOutReminderMinutes = minutes);
    if (_clockOutReminderEnabled) {
      await GlobalAttendanceReminderScheduler.reschedule(context);
    }
  }

  Future<void> _pickScheduleTime({required bool isClockIn}) async {
    final l10n = AppLocalizations.of(context)!;
    final initialStr = isClockIn ? _clockInTime : _clockOutTime;
    final initial = OvertimeByEndTimeHelper.parseScheduleTime(initialStr);
    final picked = await showAppTimePicker(
      context: context,
      initialTime: initial,
      helpText: isClockIn
          ? l10n.dialogSelectClockInTime
          : l10n.dialogSelectClockOutTime,
    );
    if (picked == null) return;
    final value = OvertimeByEndTimeHelper.formatScheduleTime(picked);
    if (isClockIn) {
      await _saveClockInTime(value);
    } else {
      await _saveClockOutTime(value);
    }
  }

  String _getLocalizedReminderText(int minutes, {required bool isClockIn}) {
    final l10n = AppLocalizations.of(context)!;
    switch (minutes) {
      case 0:
        return isClockIn ? l10n.reminderBefore5Min : l10n.reminderAtClockOutTime;
      case 5:
        return isClockIn ? l10n.reminderBefore5Min : l10n.reminderAfter5Min;
      case 10:
        return isClockIn ? l10n.reminderBefore10Min : l10n.reminderAfter10Min;
      case 15:
        return isClockIn ? l10n.reminderBefore15Min : l10n.reminderAfter15Min;
      case 30:
        return isClockIn ? l10n.reminderBefore30Min : l10n.reminderAfter30Min;
      case 60:
        return isClockIn ? l10n.reminderBefore1Hour : l10n.reminderAfter1Hour;
      default:
        return l10n.reminderBefore5Min;
    }
  }

  void _showReminderTimeDialog({required bool isClockIn}) {
    final List<int> timeOptions = isClockIn
        ? const [5, 10, 15, 30, 60]
        : const [0, 5, 10, 15, 30, 60];
    final current =
        isClockIn ? _clockInReminderMinutes : _clockOutReminderMinutes;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.backgroundWhite,
        title: Text(AppLocalizations.of(context)!.dialogSelectReminderTime),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: timeOptions.map((minutes) {
            return RadioListTile<int>(
              title: Text(
                _getLocalizedReminderText(minutes, isClockIn: isClockIn),
              ),
              value: minutes,
              groupValue: current,
              onChanged: (value) {
                if (value != null) {
                  if (isClockIn) {
                    _saveClockInReminderTime(value);
                  } else {
                    _saveClockOutReminderTime(value);
                  }
                  Navigator.pop(context);
                }
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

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
            l10n.workScheduleTitle,
            style: AppText.pageTitle.copyWith(color: Colors.white),
          ),
          centerTitle: true,
          elevation: 0,
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.only(bottom: 24),
                children: [
                  _buildSectionHeader(
                    title: l10n.workScheduleFixedTimesSection,
                    hint: l10n.workScheduleFixedTimesHint,
                  ),
                  _card(
                    child: Column(
                      children: [
                        _buildTimeTile(
                          title: l10n.labelClockInTime,
                          timeValue: _clockInTime,
                          onTap: () => _pickScheduleTime(isClockIn: true),
                        ),
                        const Divider(height: 1, indent: 16, endIndent: 16),
                        _buildTimeTile(
                          title: l10n.labelClockOutTime,
                          timeValue: _clockOutTime,
                          onTap: () => _pickScheduleTime(isClockIn: false),
                        ),
                      ],
                    ),
                  ),
                  _buildSectionHeader(
                    title: l10n.workScheduleReminderSection,
                    hint: l10n.workScheduleReminderHint,
                  ),
                  _card(
                    child: Column(
                      children: [
                        _buildReminderCard(
                          title: l10n.attendanceClockInReminder,
                          enabled: _clockInReminderEnabled,
                          onToggle: _saveClockInReminderEnabled,
                          reminderTime: _getLocalizedReminderText(
                            _clockInReminderMinutes,
                            isClockIn: true,
                          ),
                          onReminderTimeTap: () =>
                              _showReminderTimeDialog(isClockIn: true),
                        ),
                        const Divider(height: 1, indent: 16, endIndent: 16),
                        _buildReminderCard(
                          title: l10n.attendanceClockOutReminder,
                          enabled: _clockOutReminderEnabled,
                          onToggle: _saveClockOutReminderEnabled,
                          reminderTime: _getLocalizedReminderText(
                            _clockOutReminderMinutes,
                            isClockIn: false,
                          ),
                          onReminderTimeTap: () =>
                              _showReminderTimeDialog(isClockIn: false),
                        ),
                      ],
                    ),
                  ),
                  if (RegionFactory.current.supportsOvertimeByEndTime) ...[
                    _buildSectionHeader(
                      title: l10n.workScheduleOvertimeSection,
                      hint: l10n.workScheduleOvertimeByEndTimeHint,
                    ),
                    _card(
                      child: SwitchListTile(
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: 16),
                        title: Text(
                          l10n.workScheduleOvertimeByEndTime,
                          style: AppText.listTitle,
                        ),
                        value: _overtimeByEndTimeEnabled,
                        activeColor: AppColors.primary,
                        onChanged: _setOvertimeByEndTimeEnabled,
                      ),
                    ),
                  ],
                ],
              ),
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

  Widget _buildTimeTile({
    required String title,
    required String timeValue,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      leading: const Icon(
        Icons.access_time,
        color: AppColors.primary,
        size: 28,
      ),
      title: Text(
        title,
        style: AppText.listTitle,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            timeValue,
            style: AppText.listTitle.copyWith(color: const Color(0xFF565D6D)),
          ),
          const Icon(Icons.chevron_right, color: Colors.black, size: 28),
        ],
      ),
      onTap: onTap,
    );
  }

  Widget _buildReminderCard({
    required String title,
    required bool enabled,
    required ValueChanged<bool> onToggle,
    required String reminderTime,
    required VoidCallback onReminderTimeTap,
  }) {
    return Column(
      children: [
        ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
          leading: const Icon(
            Icons.notifications_active_outlined,
            color: AppColors.primary,
            size: 28,
          ),
          title: Text(
            title,
            style: AppText.listTitle,
          ),
          trailing: Switch(
            value: enabled,
            onChanged: onToggle,
            activeColor: AppColors.primary,
          ),
        ),
        if (enabled) ...[
          const Divider(height: 1, indent: 56, endIndent: 16),
          ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            leading: const Icon(
              Icons.schedule_outlined,
              color: AppColors.primary,
              size: 28,
            ),
            title: Text(
              AppLocalizations.of(context)!.labelReminderTime,
              style: AppText.listTitle,
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  reminderTime,
                  style: AppText.listTitle.copyWith(
                    color: const Color(0xFF565D6D),
                  ),
                ),
                const Icon(Icons.chevron_right, color: Colors.black, size: 28),
              ],
            ),
            onTap: onReminderTimeTap,
          ),
        ],
      ],
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}
