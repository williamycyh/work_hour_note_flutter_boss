import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/app_localizations.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_text.dart';
import '../../utils/notification_helper.dart';
import '../../utils/shift_reminder_config.dart';
import '../../utils/shift_reminder_scheduler.dart';
import '../../widgets/app_pick_helpers.dart';

class ShiftReminderDetailPage extends StatefulWidget {
  final String shiftId;
  final String shiftName;

  const ShiftReminderDetailPage({
    super.key,
    required this.shiftId,
    required this.shiftName,
  });

  @override
  State<ShiftReminderDetailPage> createState() =>
      _ShiftReminderDetailPageState();
}

class _ShiftReminderDetailPageState extends State<ShiftReminderDetailPage> {
  bool _loading = true;
  bool _reminderEnabled = false;
  Set<int> _weekdays = {};
  String _clockInTime = '09:00';
  String _clockOutTime = '18:00';
  int _clockInReminderMinutes = 5;
  int _clockOutReminderMinutes = 5;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final setting = await ShiftReminderConfig.loadForShift(widget.shiftId);
    if (!mounted) return;
    setState(() {
      _reminderEnabled = setting.reminderEnabled;
      _weekdays = setting.weekdays.toSet();
      _clockInTime = setting.clockInTime;
      _clockOutTime = setting.clockOutTime;
      _clockInReminderMinutes = setting.clockInReminderMinutes;
      _clockOutReminderMinutes = setting.clockOutReminderMinutes;
      _loading = false;
    });
  }

  Future<void> _persistAndReschedule() async {
    await ShiftReminderConfig.saveForShift(
      widget.shiftId,
      ShiftReminderSetting(
        reminderEnabled: _reminderEnabled,
        weekdays: _weekdays.toList()..sort(),
        clockInTime: _clockInTime,
        clockOutTime: _clockOutTime,
        clockInReminderMinutes: _clockInReminderMinutes,
        clockOutReminderMinutes: _clockOutReminderMinutes,
      ),
    );
    if (_reminderEnabled) {
      await NotificationHelper().requestPermissions();
    }
    await ShiftReminderScheduler.reschedule(context);
  }

  TimeOfDay _parseTime(String timeStr) {
    final parts = timeStr.split(':');
    return TimeOfDay(
      hour: int.parse(parts[0]),
      minute: int.parse(parts[1]),
    );
  }

  String _formatTime(TimeOfDay time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  String _reminderLabel(int minutes, {required bool isClockIn}) {
    final l10n = AppLocalizations.of(context)!;
    switch (minutes) {
      case 0:
        return isClockIn
            ? l10n.reminderBefore5Min
            : l10n.reminderAtClockOutTime;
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
        return isClockIn ? l10n.reminderBefore5Min : l10n.reminderAfter5Min;
    }
  }

  void _showReminderMinutesDialog({required bool isClockIn}) {
    final l10n = AppLocalizations.of(context)!;
    final options = isClockIn
        ? const [5, 10, 15, 30, 60]
        : const [0, 5, 10, 15, 30, 60];
    final current =
        isClockIn ? _clockInReminderMinutes : _clockOutReminderMinutes;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.backgroundWhite,
        title: Text(l10n.dialogSelectReminderTime),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: options.map((minutes) {
            return RadioListTile<int>(
              title: Text(_reminderLabel(minutes, isClockIn: isClockIn)),
              value: minutes,
              groupValue: current,
              onChanged: (value) {
                if (value == null) return;
                setState(() {
                  if (isClockIn) {
                    _clockInReminderMinutes = value;
                  } else {
                    _clockOutReminderMinutes = value;
                  }
                });
                _persistAndReschedule();
                Navigator.pop(context);
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  Future<void> _pickTime({required bool isClockIn}) async {
    final initial = _parseTime(isClockIn ? _clockInTime : _clockOutTime);
    final picked = await showAppTimePicker(
      context: context,
      initialTime: initial,
      helpText: isClockIn
          ? AppLocalizations.of(context)!.dialogSelectClockInTime
          : AppLocalizations.of(context)!.dialogSelectClockOutTime,
    );
    if (picked == null) return;
    final value = _formatTime(picked);
    setState(() {
      if (isClockIn) {
        _clockInTime = value;
      } else {
        _clockOutTime = value;
      }
    });
    await _persistAndReschedule();
  }

  List<String> _weekdayLabels(AppLocalizations l10n) => [
        l10n.weekdayMon,
        l10n.weekdayTue,
        l10n.weekdayWed,
        l10n.weekdayThu,
        l10n.weekdayFri,
        l10n.weekdaySat,
        l10n.weekdaySun,
      ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final weekdayLabels = _weekdayLabels(l10n);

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
            widget.shiftName,
            style: AppText.pageTitle.copyWith(color: Colors.white),
          ),
          centerTitle: true,
          elevation: 0,
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.symmetric(vertical: 12),
                children: [
                  _section(
                    child: SwitchListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 4,
                      ),
                      title: Text(
                        l10n.shiftReminderEnabled,
                        style: AppText.listTitle,
                      ),
                      value: _reminderEnabled,
                      activeColor: AppColors.primary,
                      onChanged: (v) async {
                        setState(() => _reminderEnabled = v);
                        await _persistAndReschedule();
                      },
                    ),
                  ),
                  if (_reminderEnabled) ...[
                    const SizedBox(height: 12),
                    _section(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.shiftReminderWeekdays,
                              style: AppText.listTitle,
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: List.generate(7, (index) {
                                final weekday = index + 1;
                                final selected = _weekdays.contains(weekday);
                                return FilterChip(
                                  label: Text(weekdayLabels[index]),
                                  selected: selected,
                                  onSelected: (v) async {
                                    setState(() {
                                      if (v) {
                                        _weekdays.add(weekday);
                                      } else {
                                        _weekdays.remove(weekday);
                                      }
                                    });
                                    await _persistAndReschedule();
                                  },
                                  selectedColor:
                                      AppColors.primary.withValues(alpha: 0.15),
                                  checkmarkColor: AppColors.primary,
                                );
                              }),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _section(
                      child: Column(
                        children: [
                          ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 4,
                            ),
                            leading: const Icon(
                              Icons.login_rounded,
                              color: AppColors.primary,
                            ),
                            title: Text(
                              l10n.labelClockInTime,
                              style: AppText.listTitle,
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _clockInTime,
                                  style: AppText.listTitle.copyWith(
                                    color: const Color(0xFF565D6D),
                                  ),
                                ),
                                const Icon(Icons.chevron_right, size: 28),
                              ],
                            ),
                            onTap: () => _pickTime(isClockIn: true),
                          ),
                          const Divider(
                            height: 1,
                            indent: 20,
                            color: Color(0xFFEEEEEE),
                          ),
                          ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 4,
                            ),
                            leading: const Icon(
                              Icons.logout_rounded,
                              color: AppColors.primary,
                            ),
                            title: Text(
                              l10n.labelClockOutTime,
                              style: AppText.listTitle,
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _clockOutTime,
                                  style: AppText.listTitle.copyWith(
                                    color: const Color(0xFF565D6D),
                                  ),
                                ),
                                const Icon(Icons.chevron_right, size: 28),
                              ],
                            ),
                            onTap: () => _pickTime(isClockIn: false),
                          ),
                          const Divider(
                            height: 1,
                            indent: 20,
                            color: Color(0xFFEEEEEE),
                          ),
                          ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 4,
                            ),
                            leading: const Icon(
                              Icons.notifications_active_outlined,
                              color: AppColors.primary,
                            ),
                            title: Text(
                              l10n.attendanceClockInReminder,
                              style: AppText.listTitle,
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _reminderLabel(
                                    _clockInReminderMinutes,
                                    isClockIn: true,
                                  ),
                                  style: AppText.listTitle.copyWith(
                                    color: const Color(0xFF565D6D),
                                  ),
                                ),
                                const Icon(Icons.chevron_right, size: 28),
                              ],
                            ),
                            onTap: () =>
                                _showReminderMinutesDialog(isClockIn: true),
                          ),
                          const Divider(
                            height: 1,
                            indent: 20,
                            color: Color(0xFFEEEEEE),
                          ),
                          ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 4,
                            ),
                            leading: const Icon(
                              Icons.notifications_active_outlined,
                              color: AppColors.primary,
                            ),
                            title: Text(
                              l10n.attendanceClockOutReminder,
                              style: AppText.listTitle,
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _reminderLabel(
                                    _clockOutReminderMinutes,
                                    isClockIn: false,
                                  ),
                                  style: AppText.listTitle.copyWith(
                                    color: const Color(0xFF565D6D),
                                  ),
                                ),
                                const Icon(Icons.chevron_right, size: 28),
                              ],
                            ),
                            onTap: () =>
                                _showReminderMinutesDialog(isClockIn: false),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
      ),
    );
  }

  Widget _section({required Widget child}) {
    return Container(
      color: Colors.white,
      child: child,
    );
  }
}
