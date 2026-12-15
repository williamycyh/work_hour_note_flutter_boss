import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../app/app_key_node_handler.dart';
import '../db/database_helper.dart';
import '../db/pref_helper.dart';
import '../models/work_record.dart';
import '../region/region_factory.dart';
import '../utils/add_work_dialog_utils.dart';
import '../utils/attendance_config.dart';
import '../utils/break_deduction_config.dart';
import '../utils/overtime_by_end_time_helper.dart';
import '../utils/clocking_config.dart';
import '../utils/daily_wage_helper.dart';
import '../utils/salary_config.dart';
import '../utils/work_day_type_constants.dart';
import '../utils/work_day_type_helper.dart';
import '../utils/work_system_constants.dart';
import '../widgets/required_hours_picker.dart';

/// 当日打卡状态（SharedPreferences 中的上下班时间）。
class TodayClockState {
  const TodayClockState({
    required this.clockedIn,
    required this.clockedOut,
    required this.clockInTime,
    required this.clockOutTime,
  });

  final bool clockedIn;
  final bool clockedOut;
  final String clockInTime;
  final String clockOutTime;

  static const empty = TodayClockState(
    clockedIn: false,
    clockedOut: false,
    clockInTime: '',
    clockOutTime: '',
  );
}

/// 撤销下班结果：是否成功按时间匹配并删除了库内记录。
class UndoClockOutResult {
  const UndoClockOutResult({
    required this.state,
    required this.deletedRecord,
  });

  final TodayClockState state;
  final bool deletedRecord;
}

/// 下班打卡流程：自动计算 vs 需弹手动填写对话框。
enum ClockOutFlowKind {
  auto,
  manualDialog,
}

class ClockOutFlow {
  const ClockOutFlow({
    required this.kind,
    required this.systemType,
  });

  final ClockOutFlowKind kind;
  final int systemType;
}

/// 自动计算下班打卡的成功结果（文案由 UI 层本地化）。
sealed class AutoClockOutSuccess {
  const AutoClockOutSuccess({
    required this.state,
  });

  final TodayClockState state;
}

class AutoClockOutHourlySuccess extends AutoClockOutSuccess {
  const AutoClockOutHourlySuccess({
    required super.state,
    required this.jobName,
    required this.durationHours,
  });

  final String jobName;
  final double durationHours;
}

class AutoClockOutComprehensiveSuccess extends AutoClockOutSuccess {
  const AutoClockOutComprehensiveSuccess({
    required super.state,
    required this.workHours,
  });

  final double workHours;
}

class AutoClockOutSimpleSuccess extends AutoClockOutSuccess {
  const AutoClockOutSimpleSuccess({required super.state});
}

/// 下班点击后立即落库（手动填写模式：弹窗前先写入 prefs + 数据库）。
class ImmediateClockOutResult {
  const ImmediateClockOutResult({
    required this.state,
    required this.record,
  });

  final TodayClockState state;
  final WorkRecord record;
}

/// 打卡业务错误（UI 层映射为 toast / snackbar）。
enum ClockingError {
  clockInBeforeClockOut,
  updateClockInAfterClockOut,
  pleaseClockInFirst,
  pleaseAddJobFirst,
}

/// 历史某日：有上班 prefs、无下班 prefs（不含今天）。
class IncompletePunch {
  const IncompletePunch({
    required this.date,
    required this.clockInTime,
    this.clockInLocation,
  });

  final DateTime date;
  final String clockInTime;
  final String? clockInLocation;
}

class ClockingFailure implements Exception {
  const ClockingFailure(this.error, [this.cause]);

  final ClockingError error;
  final Object? cause;
}

/// 打卡读写、自动计算工时与保存工作记录（无 UI 依赖）。
class ClockingService {
  ClockingService({PrefHelper? prefHelper})
      : _prefHelper = prefHelper ?? PrefHelper();

  final PrefHelper _prefHelper;

  static String buildDateKey(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  static String formatClockTime(DateTime dateTime) {
    return '${dateTime.hour.toString().padLeft(2, '0')}:'
        '${dateTime.minute.toString().padLeft(2, '0')}:'
        '${dateTime.second.toString().padLeft(2, '0')}';
  }

  static String formatClockTimeShort(DateTime dateTime) {
    return formatClockTime(dateTime).substring(0, 5);
  }

  static String formatTimeOfDayShort(TimeOfDay time) {
    return '${time.hour.toString().padLeft(2, '0')}:'
        '${time.minute.toString().padLeft(2, '0')}';
  }

  static TimeOfDay parseTime(String time) {
    final parts = time.split(':');
    final h = int.tryParse(parts[0]) ?? 0;
    final m = int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0;
    return TimeOfDay(hour: h, minute: m);
  }

  /// 下班工时（分钟）。
  ///
  /// - 同日：沿用 [AddWorkDialogUtils.calcWorkMinutesFromTime]（含当日跨夜启发式）
  /// - 跨日（如大夜班次日点「立即下班」）：按上班日+时间 到 [clockOutAt] 的绝对时长，
  ///   避免只比钟点把「昨 20:00 → 今 21:00」算成 1 小时。
  static int workMinutesForClockOut({
    required DateTime punchDate,
    required TimeOfDay startTime,
    required DateTime clockOutAt,
  }) {
    final punchDay = DateTime(punchDate.year, punchDate.month, punchDate.day);
    final outDay =
        DateTime(clockOutAt.year, clockOutAt.month, clockOutAt.day);
    final endTod =
        TimeOfDay(hour: clockOutAt.hour, minute: clockOutAt.minute);

    if (punchDay == outDay) {
      return AddWorkDialogUtils.calcWorkMinutesFromTime(startTime, endTod);
    }

    final startAt = DateTime(
      punchDay.year,
      punchDay.month,
      punchDay.day,
      startTime.hour,
      startTime.minute,
    );
    var totalMinutes = clockOutAt.difference(startAt).inMinutes;
    if (totalMinutes < 0) totalMinutes = 0;
    final breakMinutes = BreakDeductionConfig.deductMinutes(totalMinutes);
    final effective = totalMinutes - breakMinutes;
    return effective < 0 ? 0 : effective;
  }

  Future<TodayClockState> loadTodayRecord([DateTime? date]) async {
    final target = date ?? DateTime.now();
    final prefs = await SharedPreferences.getInstance();
    final dateKey = buildDateKey(target);
    final clockIn = prefs.getString(ClockingConfig.clockInKey(dateKey)) ?? '';
    final clockOut = prefs.getString(ClockingConfig.clockOutKey(dateKey)) ?? '';

    return TodayClockState(
      clockInTime: clockIn,
      clockOutTime: clockOut,
      clockedIn: clockIn.isNotEmpty,
      clockedOut: clockOut.isNotEmpty,
    );
  }

  Future<int> getWorkSystemType() => _prefHelper.getWorkSystemType();

  Future<bool> isAutoCalculateEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(AttendanceConfig.autoCalculateDuration) ?? true;
  }

  /// 查找最近 [maxLookbackDays] 天内（不含今天）首个「有上班、无下班」的 prefs 记录。
  Future<IncompletePunch?> findIncompletePunch({int maxLookbackDays = 7}) async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);

    for (var i = 1; i <= maxLookbackDays; i++) {
      final day = todayDate.subtract(Duration(days: i));
      final dateKey = buildDateKey(day);
      final clockIn = prefs.getString(ClockingConfig.clockInKey(dateKey)) ?? '';
      final clockOut = prefs.getString(ClockingConfig.clockOutKey(dateKey)) ?? '';
      if (clockIn.isNotEmpty && clockOut.isEmpty) {
        return IncompletePunch(
          date: day,
          clockInTime: clockIn,
          clockInLocation: prefs.getString(
            ClockingConfig.clockInLocationKey(dateKey),
          ),
        );
      }
    }
    return null;
  }

  /// 放弃某日未完成的上班打卡（清除 prefs，不写库）。
  Future<void> dismissIncompletePunch(DateTime date) async {
    final prefs = await SharedPreferences.getInstance();
    final dateKey = buildDateKey(date);
    await prefs.remove(ClockingConfig.clockInKey(dateKey));
    await prefs.remove(ClockingConfig.clockOutKey(dateKey));
    await prefs.remove(ClockingConfig.clockInLocationKey(dateKey));
  }

  /// 撤销上班打卡（仅在未下班前使用）：清除当日打卡键值。
  Future<TodayClockState> undoClockIn(DateTime date) async {
    await dismissIncompletePunch(date);
    return loadTodayRecord(date);
  }

  /// 撤销下班打卡：仅删除“上下班时间对得上”的当前制度记录，并清除下班 prefs。
  ///
  /// 对不上就不删库（避免误删手动记工）；仍清除下班时间，保留上班时间。
  Future<UndoClockOutResult> undoClockOut(DateTime date) async {
    final prefs = await SharedPreferences.getInstance();
    final dateKey = buildDateKey(date);
    final systemType = await getWorkSystemType();
    final clockIn = _normalizeClockHm(
      prefs.getString(ClockingConfig.clockInKey(dateKey)),
    );
    final clockOut = _normalizeClockHm(
      prefs.getString(ClockingConfig.clockOutKey(dateKey)),
    );

    var deletedRecord = false;
    if (clockIn != null && clockOut != null) {
      final day = DateTime(date.year, date.month, date.day);
      final candidates = await DatabaseHelper.instance.getRecordsByDateRange(
        systemType,
        day,
        day,
      );
      for (final record in candidates) {
        final start = formatTimeOfDayShort(record.startTime);
        final end = formatTimeOfDayShort(record.endTime);
        if (start == clockIn && end == clockOut) {
          await _prefHelper.deleteRecord(record.id);
          deletedRecord = true;
          break;
        }
      }
    }

    await prefs.remove(ClockingConfig.clockOutKey(dateKey));
    return UndoClockOutResult(
      state: await loadTodayRecord(date),
      deletedRecord: deletedRecord,
    );
  }

  static String? _normalizeClockHm(String? raw) {
    final value = raw?.trim() ?? '';
    if (value.isEmpty) return null;
    if (value.length >= 5) return value.substring(0, 5);
    return value;
  }

  /// 根据工作制与设置，决定下班走自动计算还是手动弹窗。
  Future<ClockOutFlow> resolveClockOutFlow() async {
    final systemType = await getWorkSystemType();
    final autoCalculate = await isAutoCalculateEnabled();
    return ClockOutFlow(
      systemType: systemType,
      kind: autoCalculate
          ? ClockOutFlowKind.auto
          : ClockOutFlowKind.manualDialog,
    );
  }

  Future<TodayClockState> clockIn({
    required DateTime date,
    String? location,
  }) async {
    final now = DateTime.now();
    final time = formatClockTimeShort(now);
    final prefs = await SharedPreferences.getInstance();
    final dateKey = buildDateKey(date);
    await prefs.setString(ClockingConfig.clockInKey(dateKey), time);
    if (location != null && location.isNotEmpty) {
      await prefs.setString(
        ClockingConfig.clockInLocationKey(dateKey),
        location,
      );
    }
    return loadTodayRecord(date);
  }

  Future<TodayClockState> updateClockIn(DateTime date) async {
    final current = await loadTodayRecord(date);
    if (current.clockedOut) {
      throw const ClockingFailure(ClockingError.updateClockInAfterClockOut);
    }
    final now = DateTime.now();
    final time = formatClockTimeShort(now);
    final prefs = await SharedPreferences.getInstance();
    final dateKey = buildDateKey(date);
    await prefs.setString(ClockingConfig.clockInKey(dateKey), time);
    return loadTodayRecord(date);
  }

  /// 手动填写模式：下班点击后立即写入 prefs 下班时间并落库基础记录。
  ///
  /// 随后弹窗仅用于补充/确认工时细节；用户取消弹窗时记录仍保留。
  Future<ImmediateClockOutResult> persistClockOutOnClick({
    required DateTime date,
    String? clockOutLocation,
    required String defaultJobName,
  }) async {
    final systemType = await getWorkSystemType();
    final prefs = await SharedPreferences.getInstance();
    final dateKey = buildDateKey(date);
    final clockOutAt = DateTime.now();
    final endTimeStr = formatClockTimeShort(clockOutAt);

    final startTimeStr = prefs.getString(ClockingConfig.clockInKey(dateKey));
    final clockInLocation =
        prefs.getString(ClockingConfig.clockInLocationKey(dateKey));

    final hasClockIn = startTimeStr != null && startTimeStr.isNotEmpty;
    final startTime =
        hasClockIn ? parseTime(startTimeStr) : const TimeOfDay(hour: 0, minute: 0);
    final endTime = parseTime(endTimeStr);
    final durationMinutes = hasClockIn
        ? workMinutesForClockOut(
            punchDate: date,
            startTime: startTime,
            clockOutAt: clockOutAt,
          )
        : 0;

    final existing = await DatabaseHelper.instance.getDailyRecord(
      date,
      systemType,
    );

    final record = await _buildMinimalClockOutRecord(
      date: date,
      systemType: systemType,
      startTime: startTime,
      endTime: endTime,
      durationMinutes: durationMinutes,
      clockInLocation: clockInLocation,
      clockOutLocation: clockOutLocation,
      existing: existing,
      defaultJobName: defaultJobName,
    );

    await _prefHelper.saveRecord(record, source: RecordSaveSource.clockIn);
    await prefs.setString(ClockingConfig.clockOutKey(dateKey), endTimeStr);
    final state = await loadTodayRecord(date);
    return ImmediateClockOutResult(state: state, record: record);
  }

  /// 手动填写对话框确认后：同步 prefs 上下班时间并更新工作记录。
  Future<TodayClockState> saveManualClockOut({
    required DateTime date,
    required WorkRecord record,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final dateKey = buildDateKey(date);
    final start = record.startTime;
    await prefs.setString(
      ClockingConfig.clockInKey(dateKey),
      formatTimeOfDayShort(start),
    );
    await prefs.setString(
      ClockingConfig.clockOutKey(dateKey),
      formatTimeOfDayShort(record.endTime),
    );
    await _prefHelper.saveRecord(record, source: RecordSaveSource.clockIn);
    return loadTodayRecord(date);
  }

  Future<WorkRecord> _buildMinimalClockOutRecord({
    required DateTime date,
    required int systemType,
    required TimeOfDay startTime,
    required TimeOfDay endTime,
    required int durationMinutes,
    String? clockInLocation,
    String? clockOutLocation,
    WorkRecord? existing,
    required String defaultJobName,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final recordDate = DateTime(date.year, date.month, date.day);
    final workDayType = await WorkDayTypeHelper.detectWorkDayType(date);
    final attendanceHours = roundRequiredHours(
      prefs.getDouble(AttendanceConfig.requiredHours) ?? 8.0,
    );
    final requiredHours = getRequiredHours(
      workDayType,
      workDayType == WorkDayTypeConstants.normalDay ? attendanceHours : null,
    );

    if (systemType == WorkSystemConstants.hourlyWage) {
      final jobs = await _prefHelper.getHourlyWageJobs();
      if (jobs.isEmpty) {
        throw const ClockingFailure(ClockingError.pleaseAddJobFirst);
      }

      final savedJobId = prefs.getString(ClockingConfig.selectedJobId);
      Map<String, dynamic> selectedJob;
      if (savedJobId != null &&
          jobs.any((job) => job['id']?.toString() == savedJobId)) {
        selectedJob = jobs.firstWhere(
          (job) => job['id']?.toString() == savedJobId,
        );
      } else {
        selectedJob = jobs[0];
        if (jobs[0]['id'] != null) {
          await prefs.setString(
            ClockingConfig.selectedJobId,
            jobs[0]['id'].toString(),
          );
        }
      }

      final jobName = selectedJob['name'] ?? defaultJobName;
      final jobId = selectedJob['id']?.toString();
      final agreedWage =
          (selectedJob['agreedHourlyWage'] ?? selectedJob['wage'] ?? 0.0)
              .toDouble();
      final overtimeBaseWage =
          (selectedJob['overtimeBaseHourlyWage'] ?? agreedWage).toDouble();
      final requiredHours = getRequiredHours(
        workDayType,
        DailyWageHelper.requiredHoursHint(
          job: selectedJob,
          fallback: workDayType == WorkDayTypeConstants.normalDay
              ? attendanceHours
              : null,
        ),
      );

      if (existing != null) {
        return WorkRecord(
          id: existing.id,
          date: recordDate,
          startTime: startTime,
          endTime: endTime,
          duration: durationMinutes,
          remark: existing.remark,
          systemType: WorkSystemConstants.hourlyWage,
          jobname: jobName,
          jobId: jobId,
          workDayType: workDayType,
          overtimeDuration: existing.overtimeDuration,
          hourlyWage: agreedWage,
          overtimeHourlyWage: overtimeBaseWage,
          normalWageFormula: existing.normalWageFormula,
          normalWage: existing.normalWage,
          overtimeWageFormula: existing.overtimeWageFormula,
          overtimeWage: existing.overtimeWage,
          isEmergency: existing.isEmergency ?? 0,
          requiredHours: saveRequiredHours(workDayType, requiredHours),
          clockInLocation: clockInLocation ?? existing.clockInLocation,
          clockOutLocation: clockOutLocation ?? existing.clockOutLocation,
          createdAt: existing.createdAt,
          updatedAt: DateTime.now().millisecondsSinceEpoch,
        );
      }

      return WorkRecord(
        date: recordDate,
        startTime: startTime,
        endTime: endTime,
        duration: durationMinutes,
        remark: '',
        systemType: WorkSystemConstants.hourlyWage,
        jobname: jobName,
        jobId: jobId,
        workDayType: workDayType,
        hourlyWage: agreedWage,
        overtimeHourlyWage: overtimeBaseWage,
        isEmergency: 0,
        requiredHours: saveRequiredHours(workDayType, requiredHours),
        clockInLocation: clockInLocation,
        clockOutLocation: clockOutLocation,
      );
    }

    final salaryConfig = await SalaryConfig.load();
    final monthlySalary = SalaryConfig.getMonthlySalary(salaryConfig);
    final hourlySalary = SalaryConfig.getHourlySalary(salaryConfig);
    final companyName = salaryConfig[SalaryConfig.companyName] as String?;
    final recordSystemType = systemType;

    if (existing != null) {
      final record = WorkRecord(
        id: existing.id,
        date: recordDate,
        startTime: startTime,
        endTime: endTime,
        duration: durationMinutes,
        remark: existing.remark,
        systemType: recordSystemType,
        jobname: companyName,
        workDayType: workDayType,
        overtimeDuration: existing.overtimeDuration,
        monthlySalary: monthlySalary,
        hourlyWage: hourlySalary,
        overtimeHourlyWage: hourlySalary,
        normalWageFormula: existing.normalWageFormula,
        normalWage: existing.normalWage,
        overtimeWageFormula: existing.overtimeWageFormula,
        overtimeWage: existing.overtimeWage,
        isEmergency: existing.isEmergency ?? 0,
        requiredHours: saveRequiredHours(workDayType, requiredHours),
        clockInLocation: clockInLocation ?? existing.clockInLocation,
        clockOutLocation: clockOutLocation ?? existing.clockOutLocation,
        createdAt: existing.createdAt,
        updatedAt: DateTime.now().millisecondsSinceEpoch,
      );
      record.lateNightDuration = existing.lateNightDuration;
      record.lateNightWage = existing.lateNightWage;
      return record;
    }

    final record = WorkRecord(
      date: recordDate,
      startTime: startTime,
      endTime: endTime,
      duration: durationMinutes,
      remark: '',
      systemType: recordSystemType,
      jobname: companyName,
      workDayType: workDayType,
      monthlySalary: monthlySalary,
      hourlyWage: hourlySalary,
      overtimeHourlyWage: hourlySalary,
      isEmergency: 0,
      requiredHours: saveRequiredHours(workDayType, requiredHours),
      clockInLocation: clockInLocation,
      clockOutLocation: clockOutLocation,
    );
    return record;
  }

  /// 按当前工作制自动计算并保存下班记录。
  Future<AutoClockOutSuccess> autoClockOut({
    required DateTime date,
    String? clockOutLocation,
    bool isUpdate = false,
    required String defaultJobName,
  }) async {
    final systemType = await getWorkSystemType();
    if (systemType == WorkSystemConstants.hourlyWage) {
      return _autoCalculateAndSaveHourly(
        date: date,
        clockOutLocation: clockOutLocation,
        isUpdate: isUpdate,
        defaultJobName: defaultJobName,
      );
    }
    if (systemType == WorkSystemConstants.monthlyThresholdOvertime) {
      return _autoCalculateAndSaveForTotal(
        date: date,
        clockOutLocation: clockOutLocation,
        isUpdate: isUpdate,
        overrideSystemType: WorkSystemConstants.monthlyThresholdOvertime,
      );
    }
    if (systemType == WorkSystemConstants.fullTimeRecord) {
      return _autoCalculateAndSaveForTotal(
        date: date,
        clockOutLocation: clockOutLocation,
        isUpdate: isUpdate,
      );
    }
    return _autoCalculateAndSaveForOvertimeOnly(
      date: date,
      clockOutLocation: clockOutLocation,
      isUpdate: isUpdate,
    );
  }

  Future<AutoClockOutSuccess> _autoCalculateAndSaveHourly({
    required DateTime date,
    String? clockOutLocation,
    bool isUpdate = false,
    required String defaultJobName,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final dateKey = buildDateKey(date);
    final startTimeStr = prefs.getString(ClockingConfig.clockInKey(dateKey));

    if (startTimeStr == null || startTimeStr.isEmpty) {
      throw const ClockingFailure(ClockingError.pleaseClockInFirst);
    }

    final clockOutAt = DateTime.now();
    final endTimeStr = formatClockTimeShort(clockOutAt);
    final clockInLocation =
        prefs.getString(ClockingConfig.clockInLocationKey(dateKey));

    final startTime = parseTime(startTimeStr);
    final endTime = parseTime(endTimeStr);

    final durationMinutes = workMinutesForClockOut(
      punchDate: date,
      startTime: startTime,
      clockOutAt: clockOutAt,
    );
    final actualHours = durationMinutes / 60.0;

    final workDayType = await WorkDayTypeHelper.detectWorkDayType(date);
    final attendanceHours = roundRequiredHours(
      prefs.getDouble(AttendanceConfig.requiredHours) ?? 8.0,
    );

    final jobs = await _prefHelper.getHourlyWageJobs();
    if (jobs.isEmpty) {
      throw const ClockingFailure(ClockingError.pleaseAddJobFirst);
    }

    final savedJobId = prefs.getString(ClockingConfig.selectedJobId);
    Map<String, dynamic> selectedJob;
    if (savedJobId != null &&
        jobs.any((job) => job['id']?.toString() == savedJobId)) {
      selectedJob = jobs.firstWhere(
        (job) => job['id']?.toString() == savedJobId,
      );
    } else {
      selectedJob = jobs[0];
      if (jobs[0]['id'] != null) {
        await prefs.setString(
          ClockingConfig.selectedJobId,
          jobs[0]['id'].toString(),
        );
      }
    }

    final jobDailyWage = DailyWageHelper.dailyWageOf(selectedJob);
    final jobStdHours = DailyWageHelper.standardHoursOf(selectedJob);
    final requiredHours = getRequiredHours(
      workDayType,
      DailyWageHelper.requiredHoursHint(
        job: selectedJob,
        fallback: workDayType == WorkDayTypeConstants.normalDay
            ? attendanceHours
            : null,
      ),
    );

    final jobName = selectedJob['name'] ?? defaultJobName;
    final jobId = selectedJob['id']?.toString();
    final agreedWage =
        (selectedJob['agreedHourlyWage'] ?? selectedJob['wage'] ?? 0.0)
            .toDouble();
    final overtimeBaseWage =
        (selectedJob['overtimeBaseHourlyWage'] ?? agreedWage).toDouble();

    WorkRecord? existingRecord;
    if (isUpdate) {
      existingRecord = await DatabaseHelper.instance.getDailyRecord(
        date,
        WorkSystemConstants.hourlyWage,
      );
    }

    final result = DailyWageHelper.applyNormalOverride(
      wageResult: RegionFactory.current.calculateHourlyWage(
        workDayType: workDayType,
        totalHours: actualHours,
        agreedHourlyWage: agreedWage,
        overtimeBaseHourlyWage: overtimeBaseWage,
        normalHours: requiredHours,
        record: existingRecord,
        date: date,
        jobId: jobId,
        jobName: jobName,
      ),
      workDayType: workDayType,
      totalHours: actualHours,
      dailyWage: jobDailyWage,
      standardHours: jobStdHours,
    );

    final normalWage = result['normalWage'] as double? ?? 0.0;
    final overtimeWage = result['overtimeWage'] as double? ?? 0.0;
    final normalWageFormula = result['normalWageFormula'] as String?;
    final overtimeWageFormula = result['overtimeWageFormula'] as String?;

    final overtimeMinutes = RegionFactory.current.calculateHourlyOvertimeMinutes(
      workDayType: workDayType,
      durationMinutes: durationMinutes,
      normalHours: requiredHours,
      record: existingRecord,
      date: DateTime(date.year, date.month, date.day),
      jobId: jobId,
      jobName: jobName,
    );

    final recordDate = DateTime(date.year, date.month, date.day);
    final WorkRecord record;
    if (isUpdate && existingRecord != null) {
      record = WorkRecord(
        id: existingRecord.id,
        date: recordDate,
        startTime: startTime,
        endTime: endTime,
        duration: durationMinutes,
        remark: existingRecord.remark,
        systemType: WorkSystemConstants.hourlyWage,
        jobname: jobName,
        jobId: jobId,
        workDayType: workDayType,
        overtimeDuration: overtimeMinutes,
        hourlyWage: agreedWage,
        overtimeHourlyWage: overtimeBaseWage,
        normalWageFormula: normalWageFormula,
        normalWage: normalWage,
        overtimeWageFormula: overtimeWageFormula,
        overtimeWage: overtimeWage,
        isEmergency: existingRecord.isEmergency ?? 0,
        requiredHours: saveRequiredHours(workDayType, requiredHours),
        clockInLocation: clockInLocation ?? existingRecord.clockInLocation,
        clockOutLocation: clockOutLocation ?? existingRecord.clockOutLocation,
        createdAt: existingRecord.createdAt,
        updatedAt: DateTime.now().millisecondsSinceEpoch,
      );
    } else if (isUpdate) {
      record = WorkRecord(
        date: recordDate,
        startTime: startTime,
        endTime: endTime,
        duration: durationMinutes,
        remark: '',
        systemType: WorkSystemConstants.hourlyWage,
        jobname: jobName,
        jobId: jobId,
        workDayType: workDayType,
        overtimeDuration: overtimeMinutes,
        hourlyWage: agreedWage,
        overtimeHourlyWage: overtimeBaseWage,
        normalWageFormula: normalWageFormula,
        normalWage: normalWage,
        overtimeWageFormula: overtimeWageFormula,
        overtimeWage: overtimeWage,
        isEmergency: 0,
        requiredHours: saveRequiredHours(workDayType, requiredHours),
        clockInLocation: clockInLocation,
        clockOutLocation: clockOutLocation,
      );
    } else {
      record = WorkRecord(
        date: recordDate,
        startTime: startTime,
        endTime: endTime,
        duration: durationMinutes,
        remark: '',
        systemType: WorkSystemConstants.hourlyWage,
        jobname: jobName,
        jobId: jobId,
        workDayType: workDayType,
        overtimeDuration: overtimeMinutes,
        hourlyWage: agreedWage,
        overtimeHourlyWage: overtimeBaseWage,
        normalWageFormula: normalWageFormula,
        normalWage: normalWage,
        overtimeWageFormula: overtimeWageFormula,
        overtimeWage: overtimeWage,
        isEmergency: 0,
        requiredHours: saveRequiredHours(workDayType, requiredHours),
        clockInLocation: clockInLocation,
        clockOutLocation: clockOutLocation,
      );
    }

    await prefs.setString(ClockingConfig.clockOutKey(dateKey), endTimeStr);
    await _prefHelper.saveRecord(record, source: RecordSaveSource.clockIn);
    final state = await loadTodayRecord(date);

    return AutoClockOutHourlySuccess(
      state: state,
      jobName: jobName,
      durationHours: durationMinutes / 60.0,
    );
  }

  Future<AutoClockOutSuccess> _autoCalculateAndSaveForTotal({
    required DateTime date,
    String? clockOutLocation,
    bool isUpdate = false,
    int? overrideSystemType,
  }) async {
    final recordSystemType =
        overrideSystemType ?? WorkSystemConstants.fullTimeRecord;
    final isMonthlyThreshold =
        recordSystemType == WorkSystemConstants.monthlyThresholdOvertime;

    final prefs = await SharedPreferences.getInstance();
    final dateKey = buildDateKey(date);
    final startTimeStr = prefs.getString(ClockingConfig.clockInKey(dateKey));

    if (startTimeStr == null || startTimeStr.isEmpty) {
      throw const ClockingFailure(ClockingError.pleaseClockInFirst);
    }

    final clockOutAt = DateTime.now();
    final endTimeStr = formatClockTimeShort(clockOutAt);
    final clockInLocation =
        prefs.getString(ClockingConfig.clockInLocationKey(dateKey));

    final startTime = parseTime(startTimeStr);
    final endTime = parseTime(endTimeStr);

    final effectiveMinutes = workMinutesForClockOut(
      punchDate: date,
      startTime: startTime,
      clockOutAt: clockOutAt,
    );
    final workHours = effectiveMinutes / 60.0;
    final lateNightMinutes =
        calculateLateNightMinutes(startTime, effectiveMinutes);

    final workDayType = await WorkDayTypeHelper.detectWorkDayType(date);
    final attendanceHours = roundRequiredHours(
      prefs.getDouble(AttendanceConfig.requiredHours) ?? 8.0,
    );
    final requiredHours = getRequiredHours(
      workDayType,
      workDayType == WorkDayTypeConstants.normalDay ? attendanceHours : null,
    );

    final salaryConfig = await SalaryConfig.load();
    final monthlySalary = SalaryConfig.getMonthlySalary(salaryConfig);
    final hourlySalary = SalaryConfig.getHourlySalary(salaryConfig);
    final companyName = salaryConfig[SalaryConfig.companyName] as String?;
    final attendanceConfig = await AttendanceConfig.load();

    WorkRecord? existingRecord;
    if (isUpdate) {
      existingRecord = await DatabaseHelper.instance.getDailyRecord(
        date,
        recordSystemType,
      );
    }

    final overtimeHoursResolved = isMonthlyThreshold
        ? 0.0
        : OvertimeByEndTimeHelper.resolveOvertimeHours(
            attendanceConfig: attendanceConfig,
            workDayType: workDayType,
            totalWorkHours: workHours,
            normalHours: requiredHours,
            startTime: startTime,
            endTime: endTime,
            record: existingRecord,
            date: date,
            jobName: companyName,
          );
    final overtimeMinutes = (overtimeHoursResolved * 60).round();

    final totalHoursForWage = isMonthlyThreshold
        ? workHours
        : OvertimeByEndTimeHelper.resolveTotalHoursForWage(
            attendanceConfig: attendanceConfig,
            workDayType: workDayType,
            normalHours: requiredHours,
            overtimeHours: overtimeHoursResolved,
            clockWorkHours: workHours,
            endTime: endTime,
          );

    double overtimeWage = 0.0;
    String? overtimeWageFormula;
    double lateNightWage = 0.0;
    if (!isMonthlyThreshold && hourlySalary > 0) {
      final overtimeResult = RegionFactory.current.calculateMonthlyOvertime(
        workDayType: workDayType,
        totalHours: totalHoursForWage,
        hourlySalary: hourlySalary,
        normalHours: requiredHours,
        lateNightHours: lateNightMinutes / 60.0,
        record: existingRecord,
        date: date,
        jobName: companyName,
      );
      overtimeWage = overtimeResult['overtimeWage'] as double? ?? 0.0;
      overtimeWageFormula = overtimeResult['overtimeWageFormula'] as String?;
      lateNightWage = overtimeResult['lateNightWage'] as double? ?? 0.0;
    }

    final recordDate = DateTime(date.year, date.month, date.day);
    final WorkRecord record;
    if (isUpdate && existingRecord != null) {
      record = WorkRecord(
        id: existingRecord.id,
        date: recordDate,
        startTime: startTime,
        endTime: endTime,
        duration: effectiveMinutes,
        remark: existingRecord.remark,
        systemType: recordSystemType,
        jobname: companyName,
        workDayType: workDayType,
        overtimeDuration: isMonthlyThreshold ? null : overtimeMinutes,
        monthlySalary: monthlySalary,
        hourlyWage: hourlySalary,
        overtimeHourlyWage: hourlySalary,
        normalWageFormula: null,
        normalWage: null,
        overtimeWageFormula:
            isMonthlyThreshold ? null : overtimeWageFormula,
        overtimeWage: isMonthlyThreshold ? null : overtimeWage,
        isEmergency: existingRecord.isEmergency ?? 0,
        requiredHours: saveRequiredHours(workDayType, requiredHours),
        clockInLocation: clockInLocation ?? existingRecord.clockInLocation,
        clockOutLocation: clockOutLocation ?? existingRecord.clockOutLocation,
        createdAt: existingRecord.createdAt,
        updatedAt: DateTime.now().millisecondsSinceEpoch,
      );
    } else if (isUpdate) {
      record = WorkRecord(
        date: recordDate,
        startTime: startTime,
        endTime: endTime,
        duration: effectiveMinutes,
        remark: '',
        systemType: recordSystemType,
        jobname: companyName,
        workDayType: workDayType,
        overtimeDuration: isMonthlyThreshold ? null : overtimeMinutes,
        monthlySalary: monthlySalary,
        hourlyWage: hourlySalary,
        overtimeHourlyWage: hourlySalary,
        normalWageFormula: null,
        normalWage: null,
        overtimeWageFormula:
            isMonthlyThreshold ? null : overtimeWageFormula,
        overtimeWage: isMonthlyThreshold ? null : overtimeWage,
        isEmergency: 0,
        requiredHours: saveRequiredHours(workDayType, requiredHours),
        clockInLocation: clockInLocation,
        clockOutLocation: clockOutLocation,
      );
    } else {
      record = WorkRecord(
        date: recordDate,
        startTime: startTime,
        endTime: endTime,
        duration: effectiveMinutes,
        remark: '',
        systemType: recordSystemType,
        jobname: companyName,
        workDayType: workDayType,
        overtimeDuration: isMonthlyThreshold ? null : overtimeMinutes,
        monthlySalary: monthlySalary,
        hourlyWage: hourlySalary,
        overtimeHourlyWage: hourlySalary,
        normalWageFormula: null,
        normalWage: null,
        overtimeWageFormula: isMonthlyThreshold ? null : overtimeWageFormula,
        overtimeWage: isMonthlyThreshold ? null : overtimeWage,
        isEmergency: 0,
        requiredHours: saveRequiredHours(workDayType, requiredHours),
        clockInLocation: clockInLocation,
        clockOutLocation: clockOutLocation,
      );
    }
    record.lateNightDuration = lateNightMinutes > 0 ? lateNightMinutes : null;
    record.lateNightWage =
        (lateNightMinutes > 0 && lateNightWage > 0) ? lateNightWage : null;
    await RegionFactory.current.stampSalarySnapshotOnRecord(record);

    await prefs.setString(ClockingConfig.clockOutKey(dateKey), endTimeStr);
    await _prefHelper.saveRecord(record, source: RecordSaveSource.clockIn);
    final state = await loadTodayRecord(date);

    return AutoClockOutComprehensiveSuccess(
      state: state,
      workHours: workHours,
    );
  }

  Future<AutoClockOutSuccess> _autoCalculateAndSaveForOvertimeOnly({
    required DateTime date,
    String? clockOutLocation,
    bool isUpdate = false,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final dateKey = buildDateKey(date);
    final startTimeStr = prefs.getString(ClockingConfig.clockInKey(dateKey));

    if (startTimeStr == null || startTimeStr.isEmpty) {
      throw const ClockingFailure(ClockingError.pleaseClockInFirst);
    }

    final clockOutAt = DateTime.now();
    final endTimeStr = formatClockTimeShort(clockOutAt);
    final clockInLocation =
        prefs.getString(ClockingConfig.clockInLocationKey(dateKey));

    final startTime = parseTime(startTimeStr);
    final endTime = parseTime(endTimeStr);

    final effectiveMinutes = workMinutesForClockOut(
      punchDate: date,
      startTime: startTime,
      clockOutAt: clockOutAt,
    );
    final workHours = effectiveMinutes / 60.0;
    final lateNightMinutes =
        calculateLateNightMinutes(startTime, effectiveMinutes);

    final workDayType = await WorkDayTypeHelper.detectWorkDayType(date);
    final attendanceHours = roundRequiredHours(
      prefs.getDouble(AttendanceConfig.requiredHours) ?? 8.0,
    );
    final requiredHours = getRequiredHours(
      workDayType,
      workDayType == WorkDayTypeConstants.normalDay ? attendanceHours : null,
    );

    final salaryConfig = await SalaryConfig.load();
    final monthlySalary = SalaryConfig.getMonthlySalary(salaryConfig);
    final hourlySalary = SalaryConfig.getHourlySalary(salaryConfig);
    final companyName = salaryConfig[SalaryConfig.companyName] as String?;
    final attendanceConfig = await AttendanceConfig.load();

    WorkRecord? existingRecord;
    if (isUpdate) {
      existingRecord = await DatabaseHelper.instance.getDailyRecord(
        date,
        WorkSystemConstants.monthlySalaryOvertimeOnly,
      );
    }

    final overtimeHoursResolved = OvertimeByEndTimeHelper.resolveOvertimeHours(
      attendanceConfig: attendanceConfig,
      workDayType: workDayType,
      totalWorkHours: workHours,
      normalHours: requiredHours,
      startTime: startTime,
      endTime: endTime,
      record: existingRecord,
      date: date,
      jobName: companyName,
    );
    final overtimeMinutes = (overtimeHoursResolved * 60).round();

    final totalHoursForWage = OvertimeByEndTimeHelper.resolveTotalHoursForWage(
      attendanceConfig: attendanceConfig,
      workDayType: workDayType,
      normalHours: requiredHours,
      overtimeHours: overtimeHoursResolved,
      clockWorkHours: workHours,
      endTime: endTime,
    );

    double overtimeWage = 0.0;
    String? overtimeWageFormula;
    double lateNightWage = 0.0;
    if (hourlySalary > 0) {
      final overtimeResult = RegionFactory.current.calculateMonthlyOvertime(
        workDayType: workDayType,
        totalHours: totalHoursForWage,
        hourlySalary: hourlySalary,
        normalHours: requiredHours,
        lateNightHours: lateNightMinutes / 60.0,
        record: existingRecord,
        date: date,
        jobName: companyName,
      );
      overtimeWage = overtimeResult['overtimeWage'] as double? ?? 0.0;
      overtimeWageFormula = overtimeResult['overtimeWageFormula'] as String?;
      lateNightWage = overtimeResult['lateNightWage'] as double? ?? 0.0;
    }

    final recordDate = DateTime(date.year, date.month, date.day);
    final WorkRecord record;
    if (isUpdate && existingRecord != null) {
      record = WorkRecord(
        id: existingRecord.id,
        date: recordDate,
        startTime: startTime,
        endTime: endTime,
        duration: effectiveMinutes,
        remark: existingRecord.remark,
        systemType: WorkSystemConstants.monthlySalaryOvertimeOnly,
        jobname: companyName,
        workDayType: workDayType,
        overtimeDuration: overtimeMinutes,
        monthlySalary: monthlySalary,
        hourlyWage: hourlySalary,
        overtimeHourlyWage: hourlySalary,
        normalWageFormula: null,
        normalWage: null,
        overtimeWageFormula: overtimeWageFormula,
        overtimeWage: overtimeWage,
        isEmergency: existingRecord.isEmergency ?? 0,
        requiredHours: saveRequiredHours(workDayType, requiredHours),
        clockInLocation: clockInLocation ?? existingRecord.clockInLocation,
        clockOutLocation: clockOutLocation ?? existingRecord.clockOutLocation,
        createdAt: existingRecord.createdAt,
        updatedAt: DateTime.now().millisecondsSinceEpoch,
      );
    } else if (isUpdate) {
      record = WorkRecord(
        date: recordDate,
        startTime: startTime,
        endTime: endTime,
        duration: effectiveMinutes,
        remark: '',
        systemType: WorkSystemConstants.monthlySalaryOvertimeOnly,
        jobname: companyName,
        workDayType: workDayType,
        overtimeDuration: overtimeMinutes,
        monthlySalary: monthlySalary,
        hourlyWage: hourlySalary,
        overtimeHourlyWage: hourlySalary,
        normalWageFormula: null,
        normalWage: null,
        overtimeWageFormula: overtimeWageFormula,
        overtimeWage: overtimeWage,
        isEmergency: 0,
        requiredHours: saveRequiredHours(workDayType, requiredHours),
        clockInLocation: clockInLocation,
        clockOutLocation: clockOutLocation,
      );
    } else {
      record = WorkRecord(
        date: recordDate,
        startTime: startTime,
        endTime: endTime,
        duration: effectiveMinutes,
        remark: '',
        systemType: WorkSystemConstants.monthlySalaryOvertimeOnly,
        jobname: companyName,
        workDayType: workDayType,
        overtimeDuration: overtimeMinutes,
        monthlySalary: monthlySalary,
        hourlyWage: hourlySalary,
        overtimeHourlyWage: hourlySalary,
        normalWageFormula: null,
        normalWage: null,
        overtimeWageFormula: overtimeWageFormula,
        overtimeWage: overtimeWage,
        isEmergency: 0,
        requiredHours: saveRequiredHours(workDayType, requiredHours),
        clockInLocation: clockInLocation,
        clockOutLocation: clockOutLocation,
      );
    }
    record.lateNightDuration = lateNightMinutes > 0 ? lateNightMinutes : null;
    record.lateNightWage =
        (lateNightMinutes > 0 && lateNightWage > 0) ? lateNightWage : null;
    await RegionFactory.current.stampSalarySnapshotOnRecord(record);

    await prefs.setString(ClockingConfig.clockOutKey(dateKey), endTimeStr);
    await _prefHelper.saveRecord(record, source: RecordSaveSource.clockIn);
    final state = await loadTodayRecord(date);

    return AutoClockOutComprehensiveSuccess(
      state: state,
      workHours: workHours,
    );
  }

  /// 22:00–05:00 深夜带重叠分钟数（0–2879 双日历日刻度）。
  static int calculateLateNightMinutes(TimeOfDay start, int workMinutes) {
    final startMins = start.hour * 60 + start.minute;
    final endMins = startMins + workMinutes;
    var overlap = 0;
    final a0 = startMins.clamp(1320, 1440);
    final a1 = endMins.clamp(1320, 1440);
    overlap += (a1 - a0).clamp(0, 120);
    final b0 = startMins.clamp(1440, 1740);
    final b1 = endMins.clamp(1440, 1740);
    overlap += (b1 - b0).clamp(0, 300);
    return overlap;
  }
}
