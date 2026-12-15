import 'package:flutter/material.dart';

import '../region/region_factory.dart';
import '../models/work_record.dart';
import 'attendance_config.dart';
import 'work_day_type_constants.dart';

/// 按「正常下班时间」计算加班时长（下班时间晚于设定时刻的部分计为加班）。
class OvertimeByEndTimeHelper {
  OvertimeByEndTimeHelper._();

  static TimeOfDay parseScheduleTime(String timeStr, {TimeOfDay fallback = const TimeOfDay(hour: 18, minute: 0)}) {
    final parts = timeStr.split(':');
    if (parts.length < 2) return fallback;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return fallback;
    return TimeOfDay(hour: hour.clamp(0, 23), minute: minute.clamp(0, 59));
  }

  static String formatScheduleTime(TimeOfDay time) =>
      '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

  /// 下班时间晚于正常下班时刻的时长（小时）。
  ///
  /// 有 [startTime] 且上班钟点晚于下班钟点时视为跨夜，按两段累计：
  /// 当日（上班→24:00）+ 次日（00:00→下班），只统计落在「设定下班之后」的部分。
  /// 同日且实际下班不晚于设定下班 → 0（提前走不算加班）。
  static double overtimeHoursAfterScheduleEnd({
    required TimeOfDay endTime,
    required String scheduleEndTimeStr,
    TimeOfDay? startTime,
  }) {
    final scheduleEnd = parseScheduleTime(scheduleEndTimeStr);
    final scheduleM = scheduleEnd.hour * 60 + scheduleEnd.minute;
    final endClock = endTime.hour * 60 + endTime.minute;
    final startM =
        startTime == null ? null : startTime.hour * 60 + startTime.minute;
    final overnight = startM != null && startM > endClock;

    if (!overnight) {
      if (endClock <= scheduleM) return 0.0;
      final otStart =
          startM != null && startM > scheduleM ? startM : scheduleM;
      if (endClock <= otStart) return 0.0;
      return (endClock - otStart) / 60.0;
    }

    // 跨夜两段
    var otMinutes = 0;

    // 设定下班落在次日凌晨（钟点 ≤ 实际下班钟点），否则在当日
    final scheduleOnNextDay = scheduleM <= endClock;

    // 第一段：上班 → 24:00
    if (!scheduleOnNextDay) {
      final otStart = startM! > scheduleM ? startM : scheduleM;
      const dayEnd = 24 * 60;
      if (dayEnd > otStart) otMinutes += dayEnd - otStart;
    }

    // 第二段：00:00 → 下班
    if (scheduleOnNextDay) {
      final otStart = scheduleM;
      if (endClock > otStart) otMinutes += endClock - otStart;
    } else {
      // 设定下班在昨日，次日整段都算加班
      otMinutes += endClock;
    }

    return otMinutes / 60.0;
  }

  /// 当前地区是否允许且用户已开启「按下班时间计加班」。
  /// [regionSupports] 仅测试用；正式调用请省略，走当前地区配置。
  static bool isActive(
    Map<String, dynamic> attendanceConfig, {
    bool? regionSupports,
  }) {
    final supported =
        regionSupports ?? RegionFactory.current.supportsOvertimeByEndTime;
    return supported &&
        AttendanceConfig.getOvertimeByEndTimeEnabled(attendanceConfig);
  }

  /// 若已开启按下班时间计加班且记录有下班时间，返回加班小时数；否则返回 null 走原有逻辑。
  static double? tryOvertimeHoursByEndTime({
    required Map<String, dynamic> attendanceConfig,
    required int workDayType,
    required TimeOfDay? endTime,
    TimeOfDay? startTime,
    bool? regionSupports,
  }) {
    if (!isActive(attendanceConfig, regionSupports: regionSupports)) {
      return null;
    }
    if (endTime == null) return null;
    if (workDayType != WorkDayTypeConstants.normalDay) return null;

    final scheduleEnd = AttendanceConfig.getClockOutTime(attendanceConfig);
    return overtimeHoursAfterScheduleEnd(
      endTime: endTime,
      scheduleEndTimeStr: scheduleEnd,
      startTime: startTime,
    );
  }

  /// 供 [RegionFactory.calculateMonthlyOvertime] 的 totalHours 入参，
  /// 与记工弹窗外层展示保持同一套规则。
  ///
  /// [clockWorkHours]：有有效上下班时传入实际总工时；仅有加班时长时传 null。
  static double resolveTotalHoursForWage({
    required Map<String, dynamic> attendanceConfig,
    required int workDayType,
    required double normalHours,
    required double overtimeHours,
    double? clockWorkHours,
    TimeOfDay? endTime,
    bool? regionSupports,
  }) {
    if (isActive(attendanceConfig, regionSupports: regionSupports) &&
        endTime != null &&
        workDayType == WorkDayTypeConstants.normalDay) {
      return RegionFactory.current.overtimeHoursToTotalHours(
        workDayType: workDayType,
        overtimeHours: overtimeHours,
        normalHours: normalHours,
      );
    }
    if (clockWorkHours != null) return clockWorkHours;
    return RegionFactory.current.overtimeHoursToTotalHours(
      workDayType: workDayType,
      overtimeHours: overtimeHours,
      normalHours: normalHours,
    );
  }

  /// 统一加班时长：优先按下班时间，否则按总工时 − 应上班（含地区规则）。
  static double resolveOvertimeHours({
    required Map<String, dynamic> attendanceConfig,
    required int workDayType,
    required double totalWorkHours,
    required double normalHours,
    TimeOfDay? startTime,
    TimeOfDay? endTime,
    WorkRecord? record,
    DateTime? date,
    String? jobName,
  }) {
    final byEndTime = tryOvertimeHoursByEndTime(
      attendanceConfig: attendanceConfig,
      workDayType: workDayType,
      startTime: startTime,
      endTime: endTime,
    );
    if (byEndTime != null) return byEndTime;

    return RegionFactory.current.calculateOvertimeHoursFromTotal(
      workDayType: workDayType,
      totalWorkHours: totalWorkHours,
      normalHours: normalHours,
      record: record,
      date: date,
      jobName: jobName,
    );
  }
}