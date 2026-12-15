import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import 'attendance_config.dart';
import 'notification_helper.dart';

/// 全局上下班打卡提醒（与班别提醒完全独立）。
class GlobalAttendanceReminderScheduler {
  GlobalAttendanceReminderScheduler._();

  static TimeOfDay _parseTime(String timeStr) {
    final parts = timeStr.split(':');
    return TimeOfDay(
      hour: int.tryParse(parts[0]) ?? 0,
      minute: int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0,
    );
  }

  static Future<void> reschedule(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final attendance = await AttendanceConfig.load();
    final helper = NotificationHelper();

    final clockInEnabled =
        AttendanceConfig.getClockInReminderEnabled(attendance);
    final clockOutEnabled =
        AttendanceConfig.getClockOutReminderEnabled(attendance);

    if (clockInEnabled) {
      await helper.scheduleDailyWorkdayNotification(
        id: NotificationHelper.clockInNotificationId,
        title: l10n.notificationClockInTitle,
        body: l10n.notificationClockInBody,
        workTime: _parseTime(AttendanceConfig.getClockInTime(attendance)),
        reminderMinutes:
            AttendanceConfig.getClockInReminderTime(attendance),
        isBefore: true,
      );
    } else {
      await helper.cancelNotification(NotificationHelper.clockInNotificationId);
    }

    if (clockOutEnabled) {
      await helper.scheduleDailyWorkdayNotification(
        id: NotificationHelper.clockOutNotificationId,
        title: l10n.notificationClockOutTitle,
        body: l10n.notificationClockOutBody,
        workTime: _parseTime(AttendanceConfig.getClockOutTime(attendance)),
        reminderMinutes:
            AttendanceConfig.getClockOutReminderTime(attendance),
        isBefore: false,
      );
    } else {
      await helper.cancelNotification(NotificationHelper.clockOutNotificationId);
    }
  }
}
