import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_localizations.dart';
import 'notification_helper.dart';
import 'shift_reminder_config.dart';
import 'shift_store.dart';

/// 班别打卡提醒：每个班别独立排期，与全局上下班提醒互不影响。
class ShiftReminderScheduler {
  ShiftReminderScheduler._();

  static const String _scheduledShiftIdsKey =
      'shift_reminder_last_scheduled_ids';

  static TimeOfDay _parseTime(String timeStr) {
    final parts = timeStr.split(':');
    return TimeOfDay(
      hour: int.tryParse(parts[0]) ?? 0,
      minute: int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0,
    );
  }

  static Future<void> cancelForShift(String shiftId) async {
    if (shiftId == ShiftStore.idRest) return;
    final helper = NotificationHelper();
    await helper.cancelShiftReminderNotifications([shiftId]);
    await ShiftReminderConfig.removeForShift(shiftId);

    final prefs = await SharedPreferences.getInstance();
    final tracked = prefs.getStringList(_scheduledShiftIdsKey) ?? <String>[];
    if (tracked.remove(shiftId)) {
      await prefs.setStringList(_scheduledShiftIdsKey, tracked);
    }
  }

  static Future<void> reschedule(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final shiftConfig = await ShiftStore.load(context);
    final helper = NotificationHelper();
    final prefs = await SharedPreferences.getInstance();

    final validIds = shiftConfig.allShiftIds.toSet();
    final shiftSettingsBeforePrune = await ShiftReminderConfig.loadAll();
    await ShiftReminderConfig.pruneMissingShifts(validIds);
    final shiftSettings = await ShiftReminderConfig.loadAll();

    // 取消：当前班别 + 提醒配置里残留的 + 上次排期记录（覆盖已删除班别）
    final previouslyScheduled =
        prefs.getStringList(_scheduledShiftIdsKey) ?? <String>[];
    final cancelIds = <String>{
      ...validIds,
      ...shiftSettingsBeforePrune.keys,
      ...previouslyScheduled,
    };
    await helper.cancelShiftReminderNotifications(cancelIds.toList());

    final scheduledIds = <String>[];
    for (final shiftId in ShiftStore.enabledIdsInOrder(shiftConfig)) {
      if (shiftId == ShiftStore.idRest) continue;

      final setting = shiftSettings[shiftId];
      if (setting == null || !setting.reminderEnabled) continue;
      if (setting.weekdays.isEmpty) continue;

      final weekdays = setting.weekdays.toSet();
      final shiftName = ShiftStore.labelForId(l10n, shiftConfig, shiftId);
      final clockInId = NotificationHelper.shiftClockInNotificationId(shiftId);
      final clockOutId = NotificationHelper.shiftClockOutNotificationId(shiftId);

      await helper.scheduleShiftWeekdayNotification(
        id: clockInId,
        title: l10n.notificationShiftClockInTitle(shiftName),
        body: l10n.notificationClockInBody,
        weekdays: weekdays,
        workTime: _parseTime(setting.clockInTime),
        reminderMinutes: setting.clockInReminderMinutes,
        isBefore: true,
      );

      await helper.scheduleShiftWeekdayNotification(
        id: clockOutId,
        title: l10n.notificationShiftClockOutTitle(shiftName),
        body: l10n.notificationClockOutBody,
        weekdays: weekdays,
        workTime: _parseTime(setting.clockOutTime),
        reminderMinutes: setting.clockOutReminderMinutes,
        isBefore: false,
      );
      scheduledIds.add(shiftId);
    }

    await prefs.setStringList(_scheduledShiftIdsKey, scheduledIds);
  }
}
