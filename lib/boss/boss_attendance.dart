import 'package:flutter/material.dart';

import '../models/work_record.dart';
import '../utils/app_config.dart';
import '../utils/schedule_store.dart';
import 'boss_employee.dart';
import 'boss_workspace.dart';

/// 老板版：某员工今天的出勤状态。
enum BossTodayStatus {
  /// 今天有上班纪录
  recorded,

  /// 今天请假
  leave,

  /// 今天排班为上班，但还没有纪录
  missing,

  /// 今天排班为休息
  rest,

  /// 今天没有纪录，也没有排班
  noRecord,
}

/// 老板版：待处理的出勤异常。
enum BossIssueKind {
  /// 排班为上班，但当天没有任何纪录（缺纪录 / 未打卡）
  missingRecord,

  /// 有上班纪录，但上下班时间都是 00:00 且工时为 0（时间不完整）
  incompleteTime,
}

class BossAttendanceIssue {
  const BossAttendanceIssue({
    required this.employee,
    required this.date,
    required this.kind,
  });

  final BossEmployee employee;
  final DateTime date;
  final BossIssueKind kind;
}

class BossEmployeeOverview {
  BossEmployeeOverview({
    required this.employee,
    required this.monthStats,
    required this.monthRecords,
    this.weekRecords = const [],
    required this.schedule,
    required this.today,
    required this.month,
    DateTime? weekStart,
  }) : weekStart = weekStart ?? today;

  final BossEmployee employee;
  final BossEmployeePeriodStats monthStats;
  final List<WorkRecord> monthRecords;

  /// 本周（含今天）出勤纪录，供员工列表等轻量展示。
  final List<WorkRecord> weekRecords;
  final ScheduleRoster schedule;
  final DateTime today;

  /// 概览所属月份（该月 1 日）
  final DateTime month;

  /// 本周起始日（按设定：周日或周一）
  final DateTime weekStart;

  List<WorkRecord> recordsOn(DateTime day) =>
      monthRecords.where((r) => sameDay(r.date, day)).toList();

  List<WorkRecord> weekRecordsOn(DateTime day) =>
      weekRecords.where((r) => sameDay(r.date, day)).toList();

  List<WorkRecord> get todayRecords => recordsOn(today);

  /// 本周七天（含 weekStart）。
  List<DateTime> get weekDays => List<DateTime>.generate(
        7,
        (i) => DateTime(weekStart.year, weekStart.month, weekStart.day + i),
      );

  DateTime get weekEnd => weekDays.last;

  /// 本周有出勤纪录的天数（请假也算一天；未完成打卡也算）。
  int get weekAttendDayCount {
    final days = <String>{};
    for (final r in weekRecords) {
      if (isLeave(r) ||
          r.duration > 0 ||
          isOpenPunch(r) ||
          isIncomplete(r)) {
        days.add('${r.date.year}-${r.date.month}-${r.date.day}');
      }
    }
    return days.length;
  }

  double get weekWorkHours {
    var minutes = 0.0;
    for (final r in weekRecords) {
      if (isLeave(r)) continue;
      minutes += r.duration;
    }
    return minutes / 60.0;
  }

  /// 某天的出勤状态（未来日不标缺勤）。
  BossTodayStatus statusOn(DateTime day) {
    final d = DateTime(day.year, day.month, day.day);
    final recs = weekRecordsOn(d);
    if (recs.any(isLeave)) return BossTodayStatus.leave;
    if (recs.any((r) => !isLeave(r))) return BossTodayStatus.recorded;
    if (d.isAfter(today)) return BossTodayStatus.noRecord;
    final plan = schedule.resolve(d);
    if (plan.scheduled && plan.rest) return BossTodayStatus.rest;
    if (plan.scheduled && !plan.rest) return BossTodayStatus.missing;
    return BossTodayStatus.noRecord;
  }

  BossTodayStatus get todayStatus => statusOn(today);

  /// 本月截至今天的异常。查看的不是本月时，按该月最后一天截止。
  List<BossAttendanceIssue> issuesInMonth() {
    final issues = <BossAttendanceIssue>[];
    if (monthRecords.isEmpty && !schedule.hasRule) return issues;
    final monthStart = DateTime(month.year, month.month, 1);
    final monthEnd = DateTime(month.year, month.month + 1, 0);
    final last = monthEnd.isBefore(today) ? monthEnd : today;
    for (final r in monthRecords) {
      if (isIncomplete(r) && !r.date.isAfter(today)) {
        issues.add(BossAttendanceIssue(
          employee: employee,
          date: r.date,
          kind: BossIssueKind.incompleteTime,
        ));
      }
    }
    if (schedule.hasRule && !last.isBefore(monthStart)) {
      for (var d = monthStart;
          !d.isAfter(last);
          d = DateTime(d.year, d.month, d.day + 1)) {
        final plan = schedule.resolve(d);
        if (plan.scheduled && !plan.rest && recordsOn(d).isEmpty) {
          issues.add(BossAttendanceIssue(
            employee: employee,
            date: d,
            kind: BossIssueKind.missingRecord,
          ));
        }
      }
    }
    issues.sort((a, b) => b.date.compareTo(a.date));
    return issues;
  }

  static bool isLeave(WorkRecord r) =>
      r.leaveType != null && (r.leaveDuration ?? 0) > 0;

  static bool _isZero(TimeOfDay t) => t.hour == 0 && t.minute == 0;

  /// 只有上班時間、還沒有下班時間（門店打卡上班後）。
  static bool isOpenPunch(WorkRecord r) =>
      !isLeave(r) &&
      r.duration == 0 &&
      !_isZero(r.startTime) &&
      _isZero(r.endTime);

  static bool isIncomplete(WorkRecord r) =>
      isOpenPunch(r) ||
      (!isLeave(r) &&
          r.duration == 0 &&
          _isZero(r.startTime) &&
          _isZero(r.endTime));

  static bool sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

/// 老板版：预估应付（已在 [BossEmployeePeriodStats] 内按公司计薪制度算好）。
double bossEstimatedPay(BossEmployeePeriodStats st) => st.estimatedPay;

String _two(int v) => v.toString().padLeft(2, '0');

String bossTimeText(TimeOfDay t) => _two(t.hour) + ':' + _two(t.minute);

String bossMonthDay(DateTime d) => d.month.toString() + '/' + d.day.toString();

DateTime bossWeekStart(DateTime day, int weekStartWeekday) {
  final d = DateTime(day.year, day.month, day.day);
  final diff = (d.weekday - weekStartWeekday + 7) % 7;
  return d.subtract(Duration(days: diff));
}

/// 读取员工某月的概览（统计、纪录、排班）。会回到门店层级。
Future<List<BossEmployeeOverview>> loadBossOverviews({
  DateTime? month,
  bool includeArchived = false,
}) async {
  final ws = BossWorkspace.instance;
  await ws.ensureLoaded();
  await ws.deactivateIfIdle();
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final m = month ?? today;
  final start = DateTime(m.year, m.month, 1);
  final end = DateTime(m.year, m.month + 1, 0);
  final weekStartWeekday = await AppConfig.getCalendarWeekStart();
  final weekStart = bossWeekStart(today, weekStartWeekday);
  final weekEnd = weekStart.add(const Duration(days: 6));
  final list = includeArchived ? ws.employees : ws.activeEmployees;
  final result = <BossEmployeeOverview>[];
  for (final e in list) {
    result.add(BossEmployeeOverview(
      employee: e,
      monthStats: await ws.statsFor(e, start, end),
      monthRecords: await ws.recordsFor(e, start, end),
      weekRecords: await ws.recordsFor(e, weekStart, weekEnd),
      schedule: await ws.scheduleFor(e),
      today: today,
      month: start,
      weekStart: weekStart,
    ));
  }
  return result;
}

Future<BossEmployeeOverview?> loadBossOverviewFor(
  String employeeId, {
  DateTime? month,
}) async {
  final all = await loadBossOverviews(month: month, includeArchived: true);
  for (final o in all) {
    if (o.employee.id == employeeId) return o;
  }
  return null;
}
