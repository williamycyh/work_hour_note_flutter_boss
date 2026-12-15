import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../app/app_key_node_handler.dart';
import '../db/database_helper.dart';
import '../db/pref_helper.dart';
import '../models/work_record.dart';
import '../region/region_factory.dart';
import '../utils/add_work_dialog_utils.dart';
import '../utils/attendance_config.dart';
import '../utils/compensatory_leave_bank.dart';
import '../utils/constants.dart';
import '../utils/country_provider.dart';
import '../utils/daily_wage_helper.dart';
import '../utils/overtime_by_end_time_helper.dart';
import '../utils/salary_config.dart';
import '../utils/shift_store.dart';
import '../utils/special_leave_quota.dart';
import '../utils/work_day_type_constants.dart';
import '../utils/work_day_type_helper.dart';
import '../utils/work_system_constants.dart';
import 'ai_labor_rules.dart';
import '../widgets/required_hours_picker.dart';

/// Local tool implementations for Gemini function calling.
class AiWorkTools {
  AiWorkTools._();

  static final PrefHelper _pref = PrefHelper();
  static final DateFormat _dateFmt = DateFormat('yyyy-MM-dd');

  static Future<Map<String, Object?>> getAppContext(
    Map<String, Object?> args,
  ) async {
    final systemType = await _pref.getWorkSystemType();
    final attendanceCfg = await AttendanceConfig.load();
    final now = DateTime.now();
    final otByEnd = OvertimeByEndTimeHelper.isActive(attendanceCfg);
    final writeMin = systemType == WorkSystemConstants.monthlySalaryOvertimeOnly
        ? (otByEnd
            ? 'OT hours, or OT-until end_time (uses schedule clock-out as OT start)'
            : 'OT hours (overtime_minutes)')
        : 'work duration_minutes, OR start_time+end_time';
    return {
      'today': _dateFmt.format(now),
      'country': CountryProvider.instance.country.code,
      'work_system_type': systemType,
      'work_system_label': _systemLabel(systemType),
      'overtime_by_end_time': otByEnd,
      'write_minimum': writeMin,
      'currency': _currencyHint(),
    };
  }

  /// Prefer local curated docs; model may add brief tips only if missing.
  static Future<Map<String, Object?>> getLaborRules(
    Map<String, Object?> args,
  ) async {
    final raw = (args['country'] as String?)?.trim();
    final code = _normalizeCountryCode(
      (raw == null || raw.isEmpty)
          ? CountryProvider.instance.country.code
          : raw,
    );
    final content = await AiLaborRules.loadOvertimeRules(code);
    if (content == null || content.isEmpty) {
      return {
        'found': false,
        'country': code,
        'message':
            'No local rule doc for this country. Give only brief general tips and ask user to verify official law / company policy.',
      };
    }
    return {
      'found': true,
      'country': code,
      'source': 'local_doc',
      'content': content,
      'instruction':
          'Explain using this content. Prefer the official legal wording and statute cites in the doc. '
          'Then optionally map to App defaults. Plain text only: use ×4/3 or 1.5×; never Markdown or LaTeX.',
    };
  }

  static Future<Map<String, Object?>> getTodayRecord(
    Map<String, Object?> args,
  ) async {
    final date = _parseDate(args['date']) ?? DateTime.now();
    final systemType = await _pref.getWorkSystemType();
    final records = await DatabaseHelper.instance.getRecordsByDateRange(
      systemType,
      date,
      date,
    );
    if (records.isEmpty) {
      return {
        'found': false,
        'date': _dateFmt.format(date),
        'count': 0,
        'message': 'No work record for this date.',
      };
    }
    // Ascending start time so the model sees shift order clearly.
    final ordered = List<WorkRecord>.from(records)
      ..sort((a, b) {
        final am = a.startTime.hour * 60 + a.startTime.minute;
        final bm = b.startTime.hour * 60 + b.startTime.minute;
        return am.compareTo(bm);
      });
    return {
      'found': true,
      'date': _dateFmt.format(date),
      'count': ordered.length,
      'records': ordered.map(_recordSummary).toList(),
      // Keep singular for older in-flight prompts.
      'record': _recordSummary(ordered.first),
    };
  }

  static Future<Map<String, Object?>> queryRecords(
    Map<String, Object?> args,
  ) async {
    final start = _parseDate(args['start_date']);
    final end = _parseDate(args['end_date']);
    if (start == null || end == null) {
      return {'error': 'start_date and end_date are required (YYYY-MM-DD).'};
    }
    if (end.isBefore(start)) {
      return {'error': 'end_date must be on or after start_date.'};
    }
    final days = end.difference(start).inDays;
    if (days > 31) {
      return {'error': 'Date range too large; max 31 days. Use summarize_period for totals.'};
    }

    final systemType = await _pref.getWorkSystemType();
    final records = await DatabaseHelper.instance.getRecordsByDateRange(
      systemType,
      start,
      end,
    );
    // Cap payload size for cost.
    final limited = records.length > 40 ? records.sublist(0, 40) : records;
    return {
      'count': records.length,
      'returned': limited.length,
      'truncated': records.length > limited.length,
      'records': limited.map(_recordSummary).toList(),
    };
  }

  /// Aggregates local hours/wages for a period (preferred for OT / month totals).
  /// Custom range capped at 366 days; use query_records only for short day lists.
  static Future<Map<String, Object?>> summarizePeriod(
    Map<String, Object?> args,
  ) async {
    final period = ((args['period'] as String?) ?? 'this_month').trim().toLowerCase();
    final now = DateTime.now();
    late DateTime start;
    late DateTime end;
    if (period == 'this_week') {
      final weekday = now.weekday; // Mon=1
      start = DateTime(now.year, now.month, now.day)
          .subtract(Duration(days: weekday - 1));
      end = start.add(const Duration(days: 6));
    } else if (period == 'custom') {
      final s = _parseDate(args['start_date']);
      final e = _parseDate(args['end_date']);
      if (s == null || e == null) {
        return {'error': 'custom period needs start_date and end_date.'};
      }
      if (e.isBefore(s)) return {'error': 'end_date before start_date'};
      if (e.difference(s).inDays > 366) {
        return {'error': 'custom range max 366 days (~1 year). Narrow the dates.'};
      }
      start = DateTime(s.year, s.month, s.day);
      end = DateTime(e.year, e.month, e.day);
    } else {
      // this_month default
      start = DateTime(now.year, now.month, 1);
      end = DateTime(now.year, now.month + 1, 0);
    }

    final systemType = await _pref.getWorkSystemType();
    final records = await DatabaseHelper.instance.getRecordsByDateRange(
      systemType,
      start,
      end,
    );

    var totalMinutes = 0;
    var overtimeMinutes = 0;
    var lateNightMinutes = 0;
    var normalWage = 0.0;
    var overtimeWage = 0.0;
    var lateNightWage = 0.0;
    var daysWithWork = 0;

    for (final r in records) {
      if (r.isDeleted != 0) continue;
      if (r.leaveType != null) continue;
      daysWithWork++;
      totalMinutes += r.duration;
      overtimeMinutes += r.overtimeDuration ?? 0;
      lateNightMinutes += r.lateNightDuration ?? 0;
      normalWage += r.normalWage ?? 0;
      overtimeWage += r.overtimeWage ?? 0;
      lateNightWage += r.lateNightWage ?? 0;
    }

    return {
      'period': period,
      'start_date': _dateFmt.format(start),
      'end_date': _dateFmt.format(end),
      'work_days': daysWithWork,
      'total_hours': _h(totalMinutes),
      'overtime_hours': _h(overtimeMinutes),
      'late_night_hours': _h(lateNightMinutes),
      'normal_wage_sum': _money(normalWage),
      'overtime_wage_sum': _money(overtimeWage),
      'late_night_wage_sum': _money(lateNightWage),
      'note':
          'Totals from saved local records. Wage sums are 0 if pay was not calculated when saving.',
    };
  }

  /// Create or update a day's work hours (start/end or duration).
  ///
  /// Also applies optional user-stated fields: remark / shift / leave /
  /// late-night / emergency. Leave-only days need leave_type + duration.
  /// Never invent clocks. Clear args → save immediately.
  static Future<Map<String, Object?>> upsertWorkRecord(
    Map<String, Object?> args,
  ) async {
    final date = _parseDate(args['date']) ?? DateTime.now();
    final day = DateTime(date.year, date.month, date.day);
    final systemType = await _pref.getWorkSystemType();
    final attendanceCfg = await AttendanceConfig.load();

    final start = _parseTime(args['start_time']);
    final end = _parseTime(args['end_time']);
    final durationArg = _asInt(args['duration_minutes']);
    final overtimeArg = _asInt(args['overtime_minutes']);
    final remarkArg = (args['remark'] as String?)?.trim();
    final shiftArg = (args['shift'] as String?)?.trim();
    final leaveTypeArg = _asInt(args['leave_type']);
    final leaveDurationArg = _asInt(args['leave_duration_minutes']);
    final lateNightArg = _asInt(args['late_night_minutes']);
    final emergencyArg = args['is_emergency'];
    final workDayTypeArg = _asInt(args['work_day_type']);

    final region = RegionFactory.current;
    final maxLeaveType = region.supportsCompensatoryLeave
        ? 6
        : (region.supportsSpecialLeave ? 5 : 4);
    final hasLeave = leaveTypeArg != null &&
        leaveTypeArg >= 1 &&
        leaveTypeArg <= maxLeaveType &&
        leaveDurationArg != null &&
        leaveDurationArg > 0;
    if (hasLeave) {
      final leaveErr = _leaveDurationRuleError(
        leaveType: leaveTypeArg!,
        leaveDurationMinutes: leaveDurationArg!,
      );
      if (leaveErr != null) return leaveErr;
    }
    final hasWorkCore = start != null ||
        end != null ||
        durationArg != null ||
        overtimeArg != null;
    final hasExtras = (remarkArg != null && remarkArg.isNotEmpty) ||
        (shiftArg != null && shiftArg.isNotEmpty) ||
        lateNightArg != null ||
        emergencyArg != null ||
        workDayTypeArg != null;

    final dayRecords = await DatabaseHelper.instance.getRecordsByDateRange(
      systemType,
      day,
      day,
    );
    final pick = _pickExistingForUpsert(
      dayRecords: dayRecords,
      start: start,
      hasWorkCore: hasWorkCore,
      extrasOnly: !hasWorkCore && !hasLeave && hasExtras,
    );
    if (pick.ambiguous) {
      return {
        'needs_clarification': true,
        'ask':
            'This day already has ${dayRecords.length} records. '
            'Ask which shift to update (give start_time), or confirm adding a new one.',
        'records': dayRecords.map(_recordSummary).toList(),
      };
    }
    final existing = pick.record;

    if (!hasWorkCore && !hasLeave) {
      if (existing != null && hasExtras) {
        return _patchOptionalFields(
          existing: existing,
          systemType: systemType,
          attendanceCfg: attendanceCfg,
          remarkArg: remarkArg,
          shiftArg: shiftArg,
          leaveTypeArg: leaveTypeArg,
          leaveDurationArg: leaveDurationArg,
          lateNightArg: lateNightArg,
          emergencyArg: emergencyArg,
          workDayTypeArg: workDayTypeArg,
        );
      }
      final ask = systemType == WorkSystemConstants.monthlySalaryOvertimeOnly
          ? 'Need OT hours (or leave). Ask one short question.'
          : 'Need work duration, clock-in/out, or leave. Ask one short question.';
      return {'needs_clarification': true, 'ask': ask};
    }

    final workDayType = workDayTypeArg ??
        existing?.workDayType ??
        await WorkDayTypeHelper.detectWorkDayType(day);

    String? jobName = existing?.jobname;
    String? jobId = existing?.jobId;
    double? hourlyWage = existing?.hourlyWage;
    double? overtimeHourlyWage = existing?.overtimeHourlyWage;
    double? monthlySalary = existing?.monthlySalary;
    Map<String, dynamic>? hourlyJob;

    if (systemType == WorkSystemConstants.hourlyWage) {
      final jobs = await _pref.getHourlyWageJobs();
      if (jobId != null && jobId.isNotEmpty) {
        for (final job in jobs) {
          if (job['id']?.toString() == jobId) {
            hourlyJob = job;
            break;
          }
        }
      }
      if (hourlyJob == null && jobs.isNotEmpty) {
        hourlyJob = jobs.first;
        jobId = hourlyJob['id']?.toString();
        jobName = hourlyJob['name']?.toString();
        hourlyWage =
            _asDouble(hourlyJob['agreedHourlyWage'] ?? hourlyJob['wage']);
        overtimeHourlyWage =
            _asDouble(hourlyJob['overtimeBaseHourlyWage']) ?? hourlyWage;
      } else if (hourlyJob != null) {
        jobName ??= hourlyJob['name']?.toString();
        hourlyWage ??=
            _asDouble(hourlyJob['agreedHourlyWage'] ?? hourlyJob['wage']);
        overtimeHourlyWage ??=
            _asDouble(hourlyJob['overtimeBaseHourlyWage']) ?? hourlyWage;
      }
    }

    final salaryCfg = await SalaryConfig.load();
    final defaultRequired = AttendanceConfig.getRequiredHours(attendanceCfg);
    final hoursHint = existing?.requiredHours != null
        ? requiredHoursFromMinutes(existing!.requiredHours!)
        : DailyWageHelper.requiredHoursHint(
            job: hourlyJob,
            fallback: defaultRequired,
          );
    final requiredHoursMinutes = existing?.requiredHours ??
        requiredHoursToMinutes(hoursHint ?? defaultRequired);
    final normalHours = getRequiredHours(workDayType, hoursHint);

    TimeOfDay startTime;
    TimeOfDay endTime;
    int durationMinutes;
    int? overtimeMinutes;

    if (hasWorkCore) {
      final resolved = _resolveTimesAndHours(
        systemType: systemType,
        attendanceCfg: attendanceCfg,
        existing: existing,
        start: start,
        end: end,
        durationArg: durationArg,
        overtimeArg: overtimeArg,
        workDayType: workDayType,
        normalHours: normalHours,
        day: day,
      );
      if (resolved.containsKey('needs_clarification')) {
        return resolved;
      }
      startTime = resolved['start_time'] as TimeOfDay;
      endTime = resolved['end_time'] as TimeOfDay;
      durationMinutes = resolved['duration_minutes'] as int;
      overtimeMinutes = resolved['overtime_minutes'] as int?;
    } else {
      // Leave-only day.
      const unset = TimeOfDay(hour: 0, minute: 0);
      startTime = (existing != null && !_isUnsetClock(existing.startTime))
          ? existing.startTime
          : unset;
      endTime = (existing != null && !_isUnsetClock(existing.endTime))
          ? existing.endTime
          : unset;
      durationMinutes = existing?.duration ?? 0;
      overtimeMinutes = existing?.overtimeDuration;
    }

    if (monthlySalary == null || monthlySalary <= 0) {
      final m = SalaryConfig.getMonthlySalary(salaryCfg);
      if (m > 0) monthlySalary = m;
    }
    final cfgHourly = SalaryConfig.getHourlySalary(salaryCfg);

    final remark = (remarkArg != null && remarkArg.isNotEmpty)
        ? remarkArg
        : (existing?.remark ?? '');
    final shiftText = await _resolveShiftText(shiftArg) ?? existing?.shiftText;

    final leaveType = hasLeave ? leaveTypeArg : existing?.leaveType;
    final leaveDuration =
        hasLeave ? leaveDurationArg : existing?.leaveDuration;
    double? leaveDeduction = existing?.leaveDeductionAmount;
    if (hasLeave) {
      leaveDeduction = await AddWorkDialogUtils.calculateLeaveDeductionAmount(
        leaveType,
        (leaveDuration ?? 0) / 60.0,
        _pref,
      );
    }

    final lateNightDuration = lateNightArg ?? existing?.lateNightDuration;
    int? isEmergency = existing?.isEmergency;
    if (emergencyArg is bool) {
      isEmergency = emergencyArg ? 1 : 0;
    } else if (emergencyArg is num) {
      isEmergency = emergencyArg.toInt() == 0 ? 0 : 1;
    }

    var record = WorkRecord(
      id: existing?.id,
      date: day,
      startTime: startTime,
      endTime: endTime,
      duration: durationMinutes,
      remark: remark,
      systemType: systemType,
      jobname: jobName,
      jobId: jobId,
      workDayType: workDayType,
      overtimeDuration: overtimeMinutes,
      monthlySalary: monthlySalary,
      fixedOvertimePay: existing?.fixedOvertimePay,
      fixedOvertimeHours: existing?.fixedOvertimeHours,
      hourlyWage: hourlyWage,
      overtimeHourlyWage: overtimeHourlyWage,
      normalWageFormula: existing?.normalWageFormula,
      normalWage: existing?.normalWage,
      overtimeWageFormula: existing?.overtimeWageFormula,
      overtimeWage: existing?.overtimeWage,
      tip: existing?.tip,
      shiftText: shiftText,
      requiredHours: requiredHoursMinutes,
      colorValue: existing?.colorValue,
      lateNightDuration: lateNightDuration,
      lateNightWage: existing?.lateNightWage,
      clockInLocation: existing?.clockInLocation,
      clockOutLocation: existing?.clockOutLocation,
      isEmergency: isEmergency,
      leaveType: leaveType,
      leaveDuration: leaveDuration,
      leaveDeductionAmount: leaveDeduction,
      createdAt: existing?.createdAt,
      isDeleted: existing?.isDeleted ?? 0,
      syncStatus: existing?.syncStatus ?? 0,
    );

    if (hasWorkCore) {
      record = _applyWages(
        record,
        systemType: systemType,
        normalHours: normalHours,
        cfgHourly: cfgHourly,
        attendanceCfg: attendanceCfg,
        hourlyJob: hourlyJob,
      );
    }

    await _pref.saveRecord(record, source: RecordSaveSource.aiAssistant);

    final feedback = _saveFeedback(
      updated: existing != null,
      record: record,
    );

    return {
      'ok': true,
      'updated': existing != null,
      'feedback': feedback,
      'instruction':
          'Tell the user this was saved (translate feedback). Do not ask to confirm again.',
      'record': _recordSummary(record),
    };
  }

  /// Update remark / shift / leave / etc. on an existing day without touching hours.
  static Future<Map<String, Object?>> _patchOptionalFields({
    required WorkRecord existing,
    required int systemType,
    required Map<String, dynamic> attendanceCfg,
    required String? remarkArg,
    required String? shiftArg,
    required int? leaveTypeArg,
    required int? leaveDurationArg,
    required int? lateNightArg,
    required Object? emergencyArg,
    required int? workDayTypeArg,
  }) async {
    final remark = (remarkArg != null && remarkArg.isNotEmpty)
        ? remarkArg
        : existing.remark;
    final shiftText = await _resolveShiftText(shiftArg) ?? existing.shiftText;
    final region = RegionFactory.current;
    final maxLeaveType = region.supportsCompensatoryLeave
        ? 6
        : (region.supportsSpecialLeave ? 5 : 4);
    final hasLeave = leaveTypeArg != null &&
        leaveTypeArg >= 1 &&
        leaveTypeArg <= maxLeaveType &&
        leaveDurationArg != null &&
        leaveDurationArg > 0;
    if (hasLeave) {
      final leaveErr = _leaveDurationRuleError(
        leaveType: leaveTypeArg!,
        leaveDurationMinutes: leaveDurationArg!,
      );
      if (leaveErr != null) return leaveErr;
    }
    final leaveType = hasLeave ? leaveTypeArg : existing.leaveType;
    final leaveDuration =
        hasLeave ? leaveDurationArg : existing.leaveDuration;
    var leaveDeduction = existing.leaveDeductionAmount;
    if (hasLeave) {
      leaveDeduction = await AddWorkDialogUtils.calculateLeaveDeductionAmount(
        leaveType,
        (leaveDuration ?? 0) / 60.0,
        _pref,
      );
    }
    int? isEmergency = existing.isEmergency;
    if (emergencyArg is bool) {
      isEmergency = emergencyArg ? 1 : 0;
    } else if (emergencyArg is num) {
      isEmergency = emergencyArg.toInt() == 0 ? 0 : 1;
    }

    final record = WorkRecord(
      id: existing.id,
      date: existing.date,
      startTime: existing.startTime,
      endTime: existing.endTime,
      duration: existing.duration,
      remark: remark,
      systemType: systemType,
      jobname: existing.jobname,
      jobId: existing.jobId,
      workDayType: workDayTypeArg ?? existing.workDayType,
      overtimeDuration: existing.overtimeDuration,
      monthlySalary: existing.monthlySalary,
      fixedOvertimePay: existing.fixedOvertimePay,
      fixedOvertimeHours: existing.fixedOvertimeHours,
      hourlyWage: existing.hourlyWage,
      overtimeHourlyWage: existing.overtimeHourlyWage,
      normalWageFormula: existing.normalWageFormula,
      normalWage: existing.normalWage,
      overtimeWageFormula: existing.overtimeWageFormula,
      overtimeWage: existing.overtimeWage,
      tip: existing.tip,
      shiftText: shiftText,
      requiredHours: existing.requiredHours,
      colorValue: existing.colorValue,
      lateNightDuration: lateNightArg ?? existing.lateNightDuration,
      lateNightWage: existing.lateNightWage,
      clockInLocation: existing.clockInLocation,
      clockOutLocation: existing.clockOutLocation,
      isEmergency: isEmergency,
      leaveType: leaveType,
      leaveDuration: leaveDuration,
      leaveDeductionAmount: leaveDeduction,
      createdAt: existing.createdAt,
      isDeleted: existing.isDeleted,
      syncStatus: 0,
    );

    await _pref.saveRecord(record, source: RecordSaveSource.aiAssistant);
    final feedback = _saveFeedback(updated: true, record: record);
    return {
      'ok': true,
      'updated': true,
      'feedback': feedback,
      'instruction':
          'Tell the user this was saved (translate feedback). Do not ask to confirm again.',
      'record': _recordSummary(record),
    };
  }

  /// Match user shift text to a stored shift label (builtin synonyms + custom names).
  static Future<String?> _resolveShiftText(String? raw) async {
    if (raw == null) return null;
    final q = raw.trim();
    if (q.isEmpty) return null;

    final prefs = await SharedPreferences.getInstance();
    final customRaw = prefs.getString(ShiftStore.customShiftNamesPrefsKey);
    Map<String, String> custom = {};
    if (customRaw != null && customRaw.isNotEmpty) {
      try {
        final decoded = jsonDecode(customRaw);
        if (decoded is Map) {
          custom = decoded.map((k, v) => MapEntry(k.toString(), v.toString()));
        }
      } catch (_) {}
    }

    final lower = q.toLowerCase();
    for (final e in custom.entries) {
      if (e.value == q || e.value.toLowerCase() == lower) return e.value;
    }

    const builtins = <String, List<String>>{
      '早班': ['早班', 'morning', '早'],
      '中班': ['中班', 'mid', 'middle', '午班'],
      '晚班': ['晚班', 'night', '晚'],
      '夜班': ['夜班', 'overnight', '通宵', '大夜'],
      '休息': ['休息', 'rest', '休'],
      '日班': ['日班', 'day', '白天'],
    };
    for (final e in builtins.entries) {
      for (final syn in e.value) {
        if (lower == syn.toLowerCase() || q == syn) return e.key;
      }
      if (q.contains(e.key)) return e.key;
    }
    // Free-text shift the user named — store as-is.
    return q;
  }

  /// Resolves fields by current work mode. Minimum to save:
  /// - OT-only: overtime length (or end-time when「按下班时间算加班」is on)
  /// - Full-time / hourly / monthly-threshold: work duration OR clock-in+out
  /// Never invent clocks the user did not say (except OT-by-end-time anchor).
  /// Optional stated fields (times, remark, etc.) are kept when extractable.
  static Map<String, Object?> _resolveTimesAndHours({
    required int systemType,
    required Map<String, dynamic> attendanceCfg,
    required WorkRecord? existing,
    required TimeOfDay? start,
    required TimeOfDay? end,
    required int? durationArg,
    required int? overtimeArg,
    required int workDayType,
    required double normalHours,
    required DateTime day,
  }) {
    if (systemType == WorkSystemConstants.monthlySalaryOvertimeOnly) {
      return _resolveOtOnlyMode(
        attendanceCfg: attendanceCfg,
        existing: existing,
        start: start,
        end: end,
        durationArg: durationArg,
        overtimeArg: overtimeArg,
        day: day,
      );
    }
    return _resolveFullRecordMode(
      systemType: systemType,
      attendanceCfg: attendanceCfg,
      existing: existing,
      start: start,
      end: end,
      durationArg: durationArg,
      overtimeArg: overtimeArg,
      workDayType: workDayType,
      normalHours: normalHours,
      day: day,
    );
  }

  /// 记加班：最少要有加班时长；有说上下班就一并记；没说就不编。
  static Map<String, Object?> _resolveOtOnlyMode({
    required Map<String, dynamic> attendanceCfg,
    required WorkRecord? existing,
    required TimeOfDay? start,
    required TimeOfDay? end,
    required int? durationArg,
    required int? overtimeArg,
    required DateTime day,
  }) {
    final scheduleStart = OvertimeByEndTimeHelper.parseScheduleTime(
      AttendanceConfig.getClockInTime(attendanceCfg),
    );
    final scheduleEndStr = AttendanceConfig.getClockOutTime(attendanceCfg);
    final scheduleEnd =
        OvertimeByEndTimeHelper.parseScheduleTime(scheduleEndStr);
    final existingStart =
        (existing != null && !_isUnsetClock(existing.startTime))
            ? existing.startTime
            : null;
    final existingEnd = (existing != null && !_isUnsetClock(existing.endTime))
        ? existing.endTime
        : null;
    const unset = TimeOfDay(hour: 0, minute: 0);

    TimeOfDay clockOrExisting(TimeOfDay? user, TimeOfDay? kept) =>
        user ?? kept ?? unset;

    // Explicit OT minutes, or duration treated as OT in this mode.
    final otFromArgs = overtimeArg ?? durationArg;
    if (otFromArgs != null) {
      final otMin = otFromArgs.clamp(0, 12 * 60);
      // User gave start+OT (no end): optionally extend from by-end-time anchor.
      if (start != null && end == null && overtimeArg != null && durationArg == null) {
        if (OvertimeByEndTimeHelper.isActive(attendanceCfg)) {
          final base = scheduleEnd;
          final resolvedEnd = _addMinutes(base, otMin);
          final resolvedStart =
              (start.hour * 60 + start.minute) > (base.hour * 60 + base.minute)
                  ? start
                  : base;
          return _packTimes(
            startTime: resolvedStart,
            endTime: resolvedEnd,
            durationMinutes: otMin,
            overtimeMinutes: otMin,
          );
        }
        return _packTimes(
          startTime: start,
          endTime: unset,
          durationMinutes: otMin,
          overtimeMinutes: otMin,
        );
      }
      // User gave end+OT (no start): back-calc start from end + OT length.
      if (end != null && start == null) {
        if (OvertimeByEndTimeHelper.isActive(attendanceCfg) &&
            overtimeArg != null &&
            durationArg == null) {
          return _packTimes(
            startTime: scheduleEnd,
            endTime: end,
            durationMinutes: otMin,
            overtimeMinutes: otMin,
          );
        }
        final s = _addMinutes(end, -otMin);
        return _packTimes(
          startTime: s,
          endTime: end,
          durationMinutes: otMin,
          overtimeMinutes: otMin,
        );
      }
      // Both clocks from user → OT span = clock diff if no explicit OT? Prefer args.
      if (start != null && end != null) {
        final span = AddWorkDialogUtils.calcWorkMinutesFromTime(start, end);
        final otMin2 = (overtimeArg ?? durationArg ?? span).clamp(0, 12 * 60);
        return _packTimes(
          startTime: start,
          endTime: end,
          durationMinutes: otMin2,
          overtimeMinutes: otMin2,
        );
      }
      return _packTimes(
        startTime: clockOrExisting(start, existingStart),
        endTime: clockOrExisting(end, existingEnd),
        durationMinutes: otMin,
        overtimeMinutes: otMin,
      );
    }

    // Only end_time: 「加班到 HH:mm」+ 按下班时间算加班.
    if (end != null && start == null) {
      if (OvertimeByEndTimeHelper.isActive(attendanceCfg)) {
        final otMin = (OvertimeByEndTimeHelper.overtimeHoursAfterScheduleEnd(
                  endTime: end,
                  scheduleEndTimeStr: scheduleEndStr,
                  startTime: scheduleStart,
                ) *
                60)
            .round()
            .clamp(0, 12 * 60);
        return _packTimes(
          startTime: scheduleEnd,
          endTime: end,
          durationMinutes: otMin,
          overtimeMinutes: otMin,
        );
      }
      if (existingStart != null) {
        final otMin =
            AddWorkDialogUtils.calcWorkMinutesFromTime(existingStart, end);
        return _packTimes(
          startTime: existingStart,
          endTime: end,
          durationMinutes: otMin,
          overtimeMinutes: otMin,
        );
      }
      return {
        'needs_clarification': true,
        'ask':
            'OT-only mode: need OT hours, or enable by-end-time / give clock-in. '
            'Ask briefly how many OT hours.',
        'got': {
          'date': _dateFmt.format(day),
          'end_time': _fmtTod(end),
        },
      };
    }

    // Both clocks, no duration args → OT = span.
    if (start != null && end != null) {
      final otMin = AddWorkDialogUtils.calcWorkMinutesFromTime(start, end)
          .clamp(0, 12 * 60);
      return _packTimes(
        startTime: start,
        endTime: end,
        durationMinutes: otMin,
        overtimeMinutes: otMin,
      );
    }

    // Only start — not enough for OT-only.
    return {
      'needs_clarification': true,
      'ask':
          'OT-only mode needs OT hours (or clock-out / OT-until). Ask briefly.',
      'got': {
        'date': _dateFmt.format(day),
        if (start != null) 'start_time': _fmtTod(start),
        if (end != null) 'end_time': _fmtTod(end),
      },
    };
  }

  /// 综合记录 / 时薪 / 月度门槛：最少工作时长，或上下班时间。
  static Map<String, Object?> _resolveFullRecordMode({
    required int systemType,
    required Map<String, dynamic> attendanceCfg,
    required WorkRecord? existing,
    required TimeOfDay? start,
    required TimeOfDay? end,
    required int? durationArg,
    required int? overtimeArg,
    required int workDayType,
    required double normalHours,
    required DateTime day,
  }) {
    final existingStart =
        (existing != null && !_isUnsetClock(existing.startTime))
            ? existing.startTime
            : null;
    final existingEnd = (existing != null && !_isUnsetClock(existing.endTime))
        ? existing.endTime
        : null;
    const unset = TimeOfDay(hour: 0, minute: 0);

    // Prefer user-stated clocks; else keep existing; never invent schedule.
    var resolvedStart = start ?? existingStart;
    var resolvedEnd = end ?? existingEnd;

    // Both clocks → duration from span unless user also gave duration.
    if (start != null && end != null) {
      final span = AddWorkDialogUtils.calcWorkMinutesFromTime(start, end);
      final mins = (durationArg ?? span).clamp(0, 24 * 60);
      return _packTimes(
        startTime: start,
        endTime: end,
        durationMinutes: mins,
        overtimeMinutes: _deriveOvertimeMinutes(
          systemType: systemType,
          attendanceCfg: attendanceCfg,
          workDayType: workDayType,
          normalHours: normalHours,
          durationMinutes: mins,
          startTime: start,
          endTime: end,
          overtimeArg: overtimeArg,
          existing: existing,
          day: day,
        ),
      );
    }

    // Duration only — enough for this mode; do not invent clocks.
    if (durationArg != null && start == null && end == null) {
      final mins = durationArg.clamp(0, 24 * 60);
      final keepStart = existingStart ?? unset;
      final keepEnd = existingEnd ?? unset;
      return _packTimes(
        startTime: keepStart,
        endTime: keepEnd,
        durationMinutes: mins,
        overtimeMinutes: _deriveOvertimeMinutes(
          systemType: systemType,
          attendanceCfg: attendanceCfg,
          workDayType: workDayType,
          normalHours: normalHours,
          durationMinutes: mins,
          startTime: keepStart,
          endTime: keepEnd,
          overtimeArg: overtimeArg,
          existing: existing,
          day: day,
        ),
      );
    }

    // Start + duration → compute end (math from stated facts).
    if (start != null && end == null && durationArg != null) {
      final mins = durationArg.clamp(0, 24 * 60);
      final e = _addMinutes(start, mins);
      return _packTimes(
        startTime: start,
        endTime: e,
        durationMinutes: mins,
        overtimeMinutes: _deriveOvertimeMinutes(
          systemType: systemType,
          attendanceCfg: attendanceCfg,
          workDayType: workDayType,
          normalHours: normalHours,
          durationMinutes: mins,
          startTime: start,
          endTime: e,
          overtimeArg: overtimeArg,
          existing: existing,
          day: day,
        ),
      );
    }

    // End + duration → compute start.
    if (end != null && start == null && durationArg != null) {
      final mins = durationArg.clamp(0, 24 * 60);
      final s = _addMinutes(end, -mins);
      return _packTimes(
        startTime: s,
        endTime: end,
        durationMinutes: mins,
        overtimeMinutes: _deriveOvertimeMinutes(
          systemType: systemType,
          attendanceCfg: attendanceCfg,
          workDayType: workDayType,
          normalHours: normalHours,
          durationMinutes: mins,
          startTime: s,
          endTime: end,
          overtimeArg: overtimeArg,
          existing: existing,
          day: day,
        ),
      );
    }

    // Start + existing end, or end + existing start.
    if (start != null && end == null && existingEnd != null) {
      final mins = AddWorkDialogUtils.calcWorkMinutesFromTime(start, existingEnd);
      return _packTimes(
        startTime: start,
        endTime: existingEnd,
        durationMinutes: mins,
        overtimeMinutes: _deriveOvertimeMinutes(
          systemType: systemType,
          attendanceCfg: attendanceCfg,
          workDayType: workDayType,
          normalHours: normalHours,
          durationMinutes: mins,
          startTime: start,
          endTime: existingEnd,
          overtimeArg: overtimeArg,
          existing: existing,
          day: day,
        ),
      );
    }
    if (end != null && start == null && existingStart != null) {
      final mins = AddWorkDialogUtils.calcWorkMinutesFromTime(existingStart, end);
      return _packTimes(
        startTime: existingStart,
        endTime: end,
        durationMinutes: mins,
        overtimeMinutes: _deriveOvertimeMinutes(
          systemType: systemType,
          attendanceCfg: attendanceCfg,
          workDayType: workDayType,
          normalHours: normalHours,
          durationMinutes: mins,
          startTime: existingStart,
          endTime: end,
          overtimeArg: overtimeArg,
          existing: existing,
          day: day,
        ),
      );
    }

    // OT-only without work duration/times — not enough for full-record modes.
    if (overtimeArg != null &&
        durationArg == null &&
        start == null &&
        end == null) {
      return {
        'needs_clarification': true,
        'ask':
            'Full-record mode needs work duration or clock-in/out (OT alone is not enough). Ask briefly.',
        'got': {
          'date': _dateFmt.format(day),
          'overtime_minutes': overtimeArg,
        },
      };
    }

    // Only one clock, no duration.
    if ((start != null) ^ (end != null)) {
      return {
        'needs_clarification': true,
        'ask': start != null
            ? 'Got clock-in ${_fmtTod(start)} but no clock-out or work duration. Ask briefly.'
            : 'Got clock-out ${_fmtTod(end!)} but no clock-in or work duration. Ask briefly.',
        'got': {
          'date': _dateFmt.format(day),
          if (start != null) 'start_time': _fmtTod(start),
          if (end != null) 'end_time': _fmtTod(end),
        },
      };
    }

    // Existing both clocks + optional OT update.
    if (resolvedStart != null && resolvedEnd != null) {
      final mins = (durationArg ??
              AddWorkDialogUtils.calcWorkMinutesFromTime(
                resolvedStart,
                resolvedEnd,
              ))
          .clamp(0, 24 * 60);
      return _packTimes(
        startTime: resolvedStart,
        endTime: resolvedEnd,
        durationMinutes: mins,
        overtimeMinutes: _deriveOvertimeMinutes(
          systemType: systemType,
          attendanceCfg: attendanceCfg,
          workDayType: workDayType,
          normalHours: normalHours,
          durationMinutes: mins,
          startTime: resolvedStart,
          endTime: resolvedEnd,
          overtimeArg: overtimeArg,
          existing: existing,
          day: day,
        ),
      );
    }

    return {
      'needs_clarification': true,
      'ask':
          'Need work duration or clock-in and clock-out. Ask one short question.',
      'got': {
        'date': _dateFmt.format(day),
        if (start != null) 'start_time': _fmtTod(start),
        if (end != null) 'end_time': _fmtTod(end),
        if (durationArg != null) 'duration_minutes': durationArg,
        if (overtimeArg != null) 'overtime_minutes': overtimeArg,
      },
    };
  }

  static Map<String, Object?> _packTimes({
    required TimeOfDay startTime,
    required TimeOfDay endTime,
    required int durationMinutes,
    required int? overtimeMinutes,
  }) {
    return {
      'start_time': startTime,
      'end_time': endTime,
      'duration_minutes': durationMinutes,
      'overtime_minutes': overtimeMinutes,
    };
  }

  static int? _deriveOvertimeMinutes({
    required int systemType,
    required Map<String, dynamic> attendanceCfg,
    required int workDayType,
    required double normalHours,
    required int durationMinutes,
    required TimeOfDay startTime,
    required TimeOfDay endTime,
    required int? overtimeArg,
    required WorkRecord? existing,
    required DateTime day,
  }) {
    if (overtimeArg != null) return overtimeArg.clamp(0, 24 * 60);

    if (systemType == WorkSystemConstants.monthlySalaryOvertimeOnly) {
      return durationMinutes.clamp(0, 24 * 60);
    }

    // Unset clocks (00:00) must not trigger “by end time” OT math.
    final effectiveStart = _isUnsetClock(startTime) ? null : startTime;
    final effectiveEnd = _isUnsetClock(endTime) ? null : endTime;

    // Align with dialogs: by-end-time helper, else total − required.
    final otH = OvertimeByEndTimeHelper.resolveOvertimeHours(
      attendanceConfig: attendanceCfg,
      workDayType: workDayType,
      totalWorkHours: durationMinutes / 60.0,
      normalHours: normalHours,
      startTime: effectiveStart,
      endTime: effectiveEnd,
      record: existing,
      date: day,
      jobName: existing?.jobname,
    );
    return (otH * 60).round().clamp(0, 24 * 60);
  }

  static String _saveFeedback({
    required bool updated,
    required WorkRecord record,
  }) {
    final action = updated ? 'Updated' : 'Saved';
    final date = _dateFmt.format(record.date);
    final ot = record.overtimeDuration ?? 0;
    final parts = <String>['$action $date'];
    final hasClock = !_isUnsetClock(record.startTime) ||
        !_isUnsetClock(record.endTime);
    if (hasClock) {
      parts.add('${_fmtTod(record.startTime)}–${_fmtTod(record.endTime)}');
    }
    if (record.duration > 0) {
      parts.add('work ${_h(record.duration)}h');
    }
    if (ot > 0) parts.add('OT ${_h(ot)}h');
    if (record.overtimeWage != null && record.overtimeWage! > 0) {
      parts.add('OT pay ${record.overtimeWage!.toStringAsFixed(0)}');
    }
    if (record.leaveType != null && (record.leaveDuration ?? 0) > 0) {
      parts.add('leave ${_h(record.leaveDuration!)}h (type ${record.leaveType})');
    }
    if (record.shiftText != null && record.shiftText!.trim().isNotEmpty) {
      parts.add('shift ${record.shiftText}');
    }
    if (record.remark.trim().isNotEmpty) {
      parts.add('note ${record.remark.trim()}');
    }
    return parts.join(' · ');
  }

  static bool _isUnsetClock(TimeOfDay t) => t.hour == 0 && t.minute == 0;

  /// Choose which same-day row to update, or null to insert a new one.
  ///
  /// - Matching [start] → update that shift.
  /// - Distinct [start] when work facts are present → insert (do not clobber).
  /// - Single row + no distinct start → update that row.
  /// - Multiple rows without a resolvable target → [ambiguous].
  static ({WorkRecord? record, bool ambiguous}) _pickExistingForUpsert({
    required List<WorkRecord> dayRecords,
    required TimeOfDay? start,
    required bool hasWorkCore,
    required bool extrasOnly,
  }) {
    if (dayRecords.isEmpty) {
      return (record: null, ambiguous: false);
    }

    if (start != null && !_isUnsetClock(start)) {
      for (final r in dayRecords) {
        if (!_isUnsetClock(r.startTime) &&
            r.startTime.hour == start.hour &&
            r.startTime.minute == start.minute) {
          return (record: r, ambiguous: false);
        }
      }
      // New clock-in for this day → insert another row.
      if (hasWorkCore) {
        return (record: null, ambiguous: false);
      }
    }

    if (dayRecords.length == 1) {
      return (record: dayRecords.first, ambiguous: false);
    }

    // Multiple shifts and no start_time to disambiguate.
    if (hasWorkCore || extrasOnly) {
      return (record: null, ambiguous: true);
    }
    // Leave-only on a multi-record day: still ask rather than guess.
    return (record: null, ambiguous: true);
  }

  static WorkRecord _applyWages(
    WorkRecord record, {
    required int systemType,
    required double normalHours,
    required double cfgHourly,
    required Map<String, dynamic> attendanceCfg,
    Map<String, dynamic>? hourlyJob,
  }) {
    // Month-end settlement modes: do not write daily OT wage.
    if (systemType == WorkSystemConstants.monthlyThresholdOvertime) {
      return record;
    }

    final region = RegionFactory.current;
    final lateNightHours = (record.lateNightDuration ?? 0) / 60.0;
    final workDayType =
        record.workDayType ?? WorkDayTypeConstants.normalDay;

    try {
      if (systemType == WorkSystemConstants.hourlyWage) {
        final agreed = record.hourlyWage ?? 0;
        if (agreed <= 0) return record;
        final totalHours = record.duration / 60.0;
        final result = DailyWageHelper.applyNormalOverride(
          wageResult: region.calculateHourlyWage(
            workDayType: workDayType,
            totalHours: totalHours,
            agreedHourlyWage: agreed,
            overtimeBaseHourlyWage: record.overtimeHourlyWage ?? agreed,
            normalHours: normalHours,
            lateNightHours: lateNightHours,
            record: record,
            date: record.date,
            jobId: record.jobId,
            jobName: record.jobname,
          ),
          workDayType: workDayType,
          totalHours: totalHours,
          dailyWage: DailyWageHelper.dailyWageOf(hourlyJob),
          standardHours: DailyWageHelper.standardHoursOf(hourlyJob),
        );
        return _copyWages(record, result);
      }

      final hourly = record.overtimeHourlyWage ??
          record.hourlyWage ??
          (cfgHourly > 0 ? cfgHourly : 0);
      if (hourly <= 0) return record;

      final overtimeHours = (record.overtimeDuration ?? 0) / 60.0;
      final totalHours = OvertimeByEndTimeHelper.resolveTotalHoursForWage(
        attendanceConfig: attendanceCfg,
        workDayType: workDayType,
        normalHours: normalHours,
        overtimeHours: overtimeHours,
        clockWorkHours: systemType ==
                WorkSystemConstants.monthlySalaryOvertimeOnly
            ? null
            : record.duration / 60.0,
        endTime: record.endTime,
      );

      final result = region.calculateMonthlyOvertime(
        workDayType: workDayType,
        totalHours: totalHours,
        hourlySalary: hourly,
        normalHours: normalHours,
        lateNightHours: lateNightHours,
        isEmergency: record.isEmergency == 1,
        record: record,
        date: record.date,
        jobId: record.jobId,
        jobName: record.jobname,
      );
      return _copyWages(record, result);
    } catch (_) {
      return record;
    }
  }

  static WorkRecord _copyWages(WorkRecord record, Map<String, dynamic> result) {
    return WorkRecord(
      id: record.id,
      date: record.date,
      startTime: record.startTime,
      endTime: record.endTime,
      duration: record.duration,
      remark: record.remark,
      systemType: record.systemType,
      jobname: record.jobname,
      jobId: record.jobId,
      workDayType: record.workDayType,
      overtimeDuration: record.overtimeDuration,
      monthlySalary: record.monthlySalary,
      fixedOvertimePay: record.fixedOvertimePay,
      fixedOvertimeHours: record.fixedOvertimeHours,
      hourlyWage: record.hourlyWage,
      overtimeHourlyWage: record.overtimeHourlyWage,
      normalWageFormula:
          (result['normalWageFormula'] as String?) ?? record.normalWageFormula,
      normalWage: (result['normalWage'] as num?)?.toDouble() ?? record.normalWage,
      overtimeWageFormula: (result['overtimeWageFormula'] as String?) ??
          record.overtimeWageFormula,
      overtimeWage:
          (result['overtimeWage'] as num?)?.toDouble() ?? record.overtimeWage,
      tip: record.tip,
      shiftText: record.shiftText,
      requiredHours: record.requiredHours,
      colorValue: record.colorValue,
      lateNightDuration: record.lateNightDuration,
      lateNightWage:
          (result['lateNightWage'] as num?)?.toDouble() ?? record.lateNightWage,
      clockInLocation: record.clockInLocation,
      clockOutLocation: record.clockOutLocation,
      isEmergency: record.isEmergency,
      leaveType: record.leaveType,
      leaveDuration: record.leaveDuration,
      leaveDeductionAmount: record.leaveDeductionAmount,
      createdAt: record.createdAt,
      updatedAt: record.updatedAt,
      isDeleted: record.isDeleted,
      syncStatus: record.syncStatus,
    );
  }

  static Map<String, Object?> _recordSummary(WorkRecord r) {
    return {
      'id': r.id,
      'date': _dateFmt.format(r.date),
      'start_time': _fmtTod(r.startTime),
      'end_time': _fmtTod(r.endTime),
      'duration_hours': _h(r.duration),
      'overtime_hours': _h(r.overtimeDuration ?? 0),
      'remark': r.remark.isEmpty ? null : r.remark,
      'shift': r.shiftText,
      'leave_type': r.leaveType,
      'leave_hours': r.leaveDuration != null ? _h(r.leaveDuration!) : null,
      'late_night_hours':
          r.lateNightDuration != null ? _h(r.lateNightDuration!) : null,
      'is_emergency': r.isEmergency == 1,
      'job': r.jobname,
      'normal_wage': r.normalWage,
      'overtime_wage': r.overtimeWage,
    };
  }

  static String _normalizeCountryCode(String raw) {
    final code = raw.trim().toUpperCase();
    if (code == 'KR' || code == 'KOR') return 'KO';
    if (code == 'JP' || code == 'JPN') return 'JP';
    if (code == 'TW' || code == 'TWN') return 'TW';
    return code;
  }

  static String _h(int minutes) => (minutes / 60.0).toStringAsFixed(2);

  static double _money(double v) => double.parse(v.toStringAsFixed(2));

  static String _systemLabel(int type) {
    switch (type) {
      case WorkSystemConstants.monthlySalaryOvertimeOnly:
        return 'monthly_salary_overtime_only';
      case WorkSystemConstants.fullTimeRecord:
        return 'full_time_record';
      case WorkSystemConstants.hourlyWage:
        return 'hourly_wage';
      case WorkSystemConstants.monthlyThresholdOvertime:
        return 'monthly_threshold_overtime';
      default:
        return 'unknown_$type';
    }
  }

  static String _currencyHint() {
    switch (CountryProvider.instance.country) {
      case AppCountry.taiwan:
        return 'TWD';
      case AppCountry.hongkong:
        return 'HKD';
      case AppCountry.japan:
        return 'JPY';
      case AppCountry.korea:
        return 'KRW';
      case AppCountry.thailand:
        return 'THB';
      case AppCountry.indonesia:
        return 'IDR';
      case AppCountry.singapore:
        return 'SGD';
      case AppCountry.usa:
        return 'USD';
    }
  }

  /// Same duration rules as the leave dialogs; returns an error map to reject.
  static Map<String, Object?>? _leaveDurationRuleError({
    required int leaveType,
    required int leaveDurationMinutes,
  }) {
    final hours = leaveDurationMinutes / 60.0;
    if (leaveType == Constants.leaveSpecial &&
        !SpecialLeaveQuota.isValidLeaveHours(hours)) {
      return {
        'error':
            'Special leave (leave_type 5) must be at least 0.5 day and in '
            '0.5-day steps (e.g. 240 / 480 minutes for an 8h day).',
      };
    }
    if (leaveType == Constants.leaveCompensatory &&
        !CompensatoryLeaveBank.isValidUseHours(hours)) {
      return {
        'error':
            'Compensatory leave (leave_type 6) must be whole hours, '
            'at least 60 minutes.',
      };
    }
    return null;
  }

  static DateTime? _parseDate(Object? raw) {
    if (raw is! String || raw.trim().isEmpty) return null;
    try {
      return _dateFmt.parseStrict(raw.trim());
    } catch (_) {
      return null;
    }
  }

  static TimeOfDay? _parseTime(Object? raw) {
    if (raw is! String || raw.trim().isEmpty) return null;
    final parts = raw.trim().split(':');
    if (parts.length < 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null || h < 0 || h > 23 || m < 0 || m > 59) {
      return null;
    }
    return TimeOfDay(hour: h, minute: m);
  }

  static int? _asInt(Object? raw) {
    if (raw is int) return raw;
    if (raw is num) return raw.round();
    if (raw is String) return int.tryParse(raw);
    return null;
  }

  static double? _asDouble(Object? raw) {
    if (raw is double) return raw;
    if (raw is num) return raw.toDouble();
    if (raw is String) return double.tryParse(raw);
    return null;
  }

  static String _fmtTod(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  static TimeOfDay _addMinutes(TimeOfDay t, int delta) {
    final total = (t.hour * 60 + t.minute + delta) % (24 * 60);
    final normalized = total < 0 ? total + 24 * 60 : total;
    return TimeOfDay(hour: normalized ~/ 60, minute: normalized % 60);
  }
}
