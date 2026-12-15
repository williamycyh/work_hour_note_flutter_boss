import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_localizations.dart';
import 'attendance_config.dart';
import 'shift_store.dart';

/// 某日打卡提醒计划（班别或全局）。
class DayAttendanceReminderPlan {
  final bool clockInEnabled;
  final bool clockOutEnabled;
  final TimeOfDay clockInTime;
  final TimeOfDay clockOutTime;
  final int clockInReminderMinutes;
  final int clockOutReminderMinutes;

  const DayAttendanceReminderPlan({
    required this.clockInEnabled,
    required this.clockOutEnabled,
    required this.clockInTime,
    required this.clockOutTime,
    required this.clockInReminderMinutes,
    required this.clockOutReminderMinutes,
  });
}

/// 单个班别的打卡提醒规则（按星期几生效）。
class ShiftReminderSetting {
  final bool reminderEnabled;
  final List<int> weekdays; // DateTime.weekday: 1=Mon … 7=Sun
  final String clockInTime;
  final String clockOutTime;
  final int clockInReminderMinutes;
  final int clockOutReminderMinutes;

  const ShiftReminderSetting({
    this.reminderEnabled = false,
    this.weekdays = const [],
    this.clockInTime = '09:00',
    this.clockOutTime = '18:00',
    this.clockInReminderMinutes = 5,
    this.clockOutReminderMinutes = 5,
  });

  ShiftReminderSetting copyWith({
    bool? reminderEnabled,
    List<int>? weekdays,
    String? clockInTime,
    String? clockOutTime,
    int? clockInReminderMinutes,
    int? clockOutReminderMinutes,
  }) {
    return ShiftReminderSetting(
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      weekdays: weekdays ?? List<int>.from(this.weekdays),
      clockInTime: clockInTime ?? this.clockInTime,
      clockOutTime: clockOutTime ?? this.clockOutTime,
      clockInReminderMinutes:
          clockInReminderMinutes ?? this.clockInReminderMinutes,
      clockOutReminderMinutes:
          clockOutReminderMinutes ?? this.clockOutReminderMinutes,
    );
  }

  Map<String, dynamic> toJson() => {
        'reminderEnabled': reminderEnabled,
        'weekdays': weekdays,
        'clockInTime': clockInTime,
        'clockOutTime': clockOutTime,
        'clockInReminderMinutes': clockInReminderMinutes,
        'clockOutReminderMinutes': clockOutReminderMinutes,
      };

  factory ShiftReminderSetting.fromJson(Map<String, dynamic> json) {
    final rawWeekdays = json['weekdays'];
    final weekdays = <int>[];
    if (rawWeekdays is List) {
      for (final v in rawWeekdays) {
        if (v is int && v >= 1 && v <= 7) {
          weekdays.add(v);
        }
      }
    }
    return ShiftReminderSetting(
      reminderEnabled: json['reminderEnabled'] as bool? ?? false,
      weekdays: weekdays,
      clockInTime: json['clockInTime'] as String? ?? '09:00',
      clockOutTime: json['clockOutTime'] as String? ?? '18:00',
      clockInReminderMinutes: json['clockInReminderMinutes'] as int? ?? 5,
      clockOutReminderMinutes: json['clockOutReminderMinutes'] as int? ?? 5,
    );
  }
}

class ShiftReminderConfig {
  ShiftReminderConfig._();

  static const String _prefsKey = 'shift_reminder_settings_json';

  static Future<Map<String, ShiftReminderSetting>> loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_prefsKey);
    if (jsonString == null || jsonString.trim().isEmpty) {
      return {};
    }
    try {
      final raw = jsonDecode(jsonString);
      if (raw is! Map) return {};
      final result = <String, ShiftReminderSetting>{};
      raw.forEach((key, value) {
        if (value is Map<String, dynamic>) {
          result[key.toString()] = ShiftReminderSetting.fromJson(value);
        } else if (value is Map) {
          result[key.toString()] =
              ShiftReminderSetting.fromJson(Map<String, dynamic>.from(value));
        }
      });
      return result;
    } catch (_) {
      return {};
    }
  }

  static Future<void> saveAll(Map<String, ShiftReminderSetting> settings) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = settings.map((k, v) => MapEntry(k, v.toJson()));
    await prefs.setString(_prefsKey, jsonEncode(encoded));
  }

  static Future<ShiftReminderSetting> loadForShift(String shiftId) async {
    final all = await loadAll();
    final existing = all[shiftId];
    if (existing != null) return existing;

    final attendance = await AttendanceConfig.load();
    return ShiftReminderSetting(
      reminderEnabled: false,
      weekdays: const [],
      clockInTime: AttendanceConfig.getClockInTime(attendance),
      clockOutTime: AttendanceConfig.getClockOutTime(attendance),
      clockInReminderMinutes:
          AttendanceConfig.getClockInReminderTime(attendance),
      clockOutReminderMinutes:
          AttendanceConfig.getClockOutReminderTime(attendance),
    );
  }

  static Future<void> saveForShift(
    String shiftId,
    ShiftReminderSetting setting,
  ) async {
    final all = await loadAll();
    all[shiftId] = setting;
    await saveAll(all);
  }

  static Future<void> removeForShift(String shiftId) async {
    final all = await loadAll();
    if (!all.containsKey(shiftId)) return;
    all.remove(shiftId);
    await saveAll(all);
  }

  /// 清掉已不在班别列表中的提醒配置（删除自定义班别后）。
  static Future<void> pruneMissingShifts(Set<String> validShiftIds) async {
    final all = await loadAll();
    final before = all.length;
    all.removeWhere((id, _) => !validShiftIds.contains(id));
    if (all.length != before) {
      await saveAll(all);
    }
  }

  /// 按班别列表顺序，为某一天解析应使用的提醒（仅班别规则，不含全局兜底）。
  static ShiftReminderSetting? resolveForWeekday({
    required int weekday,
    required List<String> shiftOrder,
    required Map<String, ShiftReminderSetting> allSettings,
  }) {
    final matches = resolveAllForWeekday(
      weekday: weekday,
      shiftOrder: shiftOrder,
      allSettings: allSettings,
    );
    return matches.isEmpty ? null : matches.first.value;
  }

  /// 某一天所有已开启且命中星期的班别提醒（顺序与 [shiftOrder] 一致）。
  static List<MapEntry<String, ShiftReminderSetting>> resolveAllForWeekday({
    required int weekday,
    required List<String> shiftOrder,
    required Map<String, ShiftReminderSetting> allSettings,
  }) {
    final result = <MapEntry<String, ShiftReminderSetting>>[];
    for (final shiftId in shiftOrder) {
      if (shiftId == ShiftStore.idRest) continue;
      final setting = allSettings[shiftId];
      if (setting == null) continue;
      if (!setting.reminderEnabled) continue;
      if (!setting.weekdays.contains(weekday)) continue;
      result.add(MapEntry(shiftId, setting));
    }
    return result;
  }

  static String summaryLabel(
    AppLocalizations l10n,
    ShiftReminderSetting? setting,
  ) {
    if (setting == null || !setting.reminderEnabled) {
      return l10n.shiftReminderSummaryOff;
    }
    if (setting.weekdays.isEmpty) {
      return l10n.shiftReminderSummaryNoWeekdays;
    }
    final dayLabels = _weekdayLabels(l10n);
    final days = setting.weekdays.map((d) => dayLabels[d]).join(l10n.shiftReminderWeekdaySep);
    return '$days · ${setting.clockInTime}–${setting.clockOutTime}';
  }

  static List<String> _weekdayLabels(AppLocalizations l10n) => [
        '',
        l10n.weekdayMon,
        l10n.weekdayTue,
        l10n.weekdayWed,
        l10n.weekdayThu,
        l10n.weekdayFri,
        l10n.weekdaySat,
        l10n.weekdaySun,
      ];
}
