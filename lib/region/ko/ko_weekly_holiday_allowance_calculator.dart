import '../../models/work_record.dart';
import '../../utils/holiday_calendar_helper.dart';
import 'ko_weekly_holiday_allowance_config.dart';

class KoWeeklyHolidayAllowanceJobBreakdown {
  final String jobName;
  final String? jobId;
  final double income;
  final double hours;
  final int eligibleWeekCount;

  const KoWeeklyHolidayAllowanceJobBreakdown({
    required this.jobName,
    this.jobId,
    this.income = 0,
    this.hours = 0,
    this.eligibleWeekCount = 0,
  });
}

class KoWeeklyHolidayAllowanceWeekBreakdown {
  final DateTime weekStart;
  final DateTime weekEnd;
  final int attendanceDays;
  final int requiredDays;
  final double hourlyWage;
  final double allowance;

  const KoWeeklyHolidayAllowanceWeekBreakdown({
    required this.weekStart,
    required this.weekEnd,
    required this.attendanceDays,
    required this.requiredDays,
    required this.hourlyWage,
    required this.allowance,
  });
}

class KoWeeklyHolidayAllowanceJobDetailResult {
  final String jobName;
  final String? jobId;
  final KoWeeklyHolidayAllowanceConfig config;
  final double hourlyWage;
  final List<KoWeeklyHolidayAllowanceWeekBreakdown> weeks;
  final double totalIncome;

  const KoWeeklyHolidayAllowanceJobDetailResult({
    required this.jobName,
    this.jobId,
    required this.config,
    required this.hourlyWage,
    required this.weeks,
    required this.totalIncome,
  });

  double get equivalentHoursPerDay => config.equivalentHoursPerWeek;

  double get perWeekAllowance =>
      config.allowanceForHourlyWage(hourlyWage);
}

class KoWeeklyHolidayAllowanceCycleResult {
  final double totalIncome;
  final double totalHours;
  final int eligibleWeekCount;
  final List<KoWeeklyHolidayAllowanceJobBreakdown> byJob;

  const KoWeeklyHolidayAllowanceCycleResult({
    this.totalIncome = 0,
    this.totalHours = 0,
    this.eligibleWeekCount = 0,
    this.byJob = const [],
  });

  static const empty = KoWeeklyHolidayAllowanceCycleResult();
}

class _JobScope {
  final String? jobId;
  final String jobName;

  const _JobScope({this.jobId, required this.jobName});

  String get key {
    final id = (jobId ?? '').trim();
    if (id.isNotEmpty) return 'id:$id';
    return 'name:$jobName';
  }
}

/// 按 ISO 周（Mon~Sun）与打卡记录计算周期内周休津贴。
///
/// 出勤天数 = 有实际工时的打卡日 + 所定工作日上的法定公休日。
/// 该周须至少有一天实际出勤（不能全靠公休补全）；请假不计入出勤。
class KoWeeklyHolidayAllowanceCalculator {
  static KoWeeklyHolidayAllowanceCycleResult calculateForCycle({
    required List<WorkRecord> periodRecords,
    required List<Map<String, dynamic>> hourlyJobs,
    required DateTime cycleStart,
    required DateTime cycleEnd,
    String? jobIdFilter,
    /// 仅兜底（记录/工作尚无 id 时）；有 [jobIdFilter] 时忽略。
    String? jobNameFilter,
    bool Function(DateTime date)? isHoliday,
  }) {
    if (periodRecords.isEmpty ||
        !KoWeeklyHolidayAllowanceConfig.anyJobConfigured(hourlyJobs)) {
      return KoWeeklyHolidayAllowanceCycleResult.empty;
    }

    final filterScope = _resolveFilterScope(
      hourlyJobs: hourlyJobs,
      jobIdFilter: jobIdFilter,
      jobNameFilter: jobNameFilter,
    );

    final filtered = periodRecords.where((r) {
      if (r.isDeleted != 0) return false;
      if (filterScope == null) return true;
      return _recordMatchesScope(r, filterScope);
    }).toList();

    if (filtered.isEmpty) return KoWeeklyHolidayAllowanceCycleResult.empty;

    final rangeStart = _dateOnly(cycleStart);
    final rangeEnd = _dateOnly(cycleEnd);
    final jobsInScope = _groupJobScopes(filtered, hourlyJobs, filterScope);
    final breakdownByJob = <String, KoWeeklyHolidayAllowanceJobBreakdown>{};

    var weekStart = _weekStartMonday(rangeStart);
    while (!weekStart.isAfter(rangeEnd)) {
      final weekEnd = weekStart.add(const Duration(days: 6));
      if (_weekOverlapsRange(weekStart, weekEnd, rangeStart, rangeEnd)) {
        for (final scope in jobsInScope) {
          final jobMap = _findHourlyJob(hourlyJobs, scope);
          if (jobMap == null) continue;
          final weeks = _eligibleWeeksForJob(
            filtered: filtered,
            scope: scope,
            jobMap: jobMap,
            weekStart: weekStart,
            weekEnd: weekEnd,
            isHoliday: isHoliday,
          );
          if (weeks.isEmpty) continue;
          final config = KoWeeklyHolidayAllowanceConfig.fromJobMap(jobMap);
          for (final week in weeks) {
            final existing = breakdownByJob[scope.key];
            breakdownByJob[scope.key] = KoWeeklyHolidayAllowanceJobBreakdown(
              jobName: scope.jobName,
              jobId: scope.jobId,
              income: (existing?.income ?? 0) + week.allowance,
              hours: (existing?.hours ?? 0) + config.equivalentHoursPerWeek,
              eligibleWeekCount: (existing?.eligibleWeekCount ?? 0) + 1,
            );
          }
        }
      }
      weekStart = weekStart.add(const Duration(days: 7));
    }

    final byJob = breakdownByJob.values.toList()
      ..sort((a, b) => a.jobName.compareTo(b.jobName));
    var totalIncome = 0.0;
    var totalHours = 0.0;
    var eligibleWeekCount = 0;
    for (final item in byJob) {
      totalIncome += item.income;
      totalHours += item.hours;
      eligibleWeekCount += item.eligibleWeekCount;
    }

    return KoWeeklyHolidayAllowanceCycleResult(
      totalIncome: totalIncome,
      totalHours: totalHours,
      eligibleWeekCount: eligibleWeekCount,
      byJob: byJob,
    );
  }

  /// 单份工作在周期内的周休津贴明细（薪资明细页跳转用）。
  static KoWeeklyHolidayAllowanceJobDetailResult? calculateJobDetail({
    required List<WorkRecord> periodRecords,
    required List<Map<String, dynamic>> hourlyJobs,
    required DateTime cycleStart,
    required DateTime cycleEnd,
    String? jobId,
    String? jobName,
    bool Function(DateTime date)? isHoliday,
  }) {
    final scope = _resolveFilterScope(
      hourlyJobs: hourlyJobs,
      jobIdFilter: jobId,
      jobNameFilter: jobName,
    );
    if (scope == null) return null;

    final jobMap = _findHourlyJob(hourlyJobs, scope);
    if (jobMap == null) return null;

    final config = KoWeeklyHolidayAllowanceConfig.fromJobMap(jobMap);
    if (!config.isConfigured) return null;

    final displayName =
        (jobMap['name'] as String?)?.trim().isNotEmpty == true
            ? (jobMap['name'] as String).trim()
            : scope.jobName;
    final resolvedScope = _JobScope(jobId: scope.jobId, jobName: displayName);

    final filtered = periodRecords.where((r) {
      if (r.isDeleted != 0) return false;
      return _recordMatchesScope(r, resolvedScope);
    }).toList();

    final rangeStart = _dateOnly(cycleStart);
    final rangeEnd = _dateOnly(cycleEnd);
    final weeks = <KoWeeklyHolidayAllowanceWeekBreakdown>[];
    var totalIncome = 0.0;

    var weekStart = _weekStartMonday(rangeStart);
    while (!weekStart.isAfter(rangeEnd)) {
      final weekEnd = weekStart.add(const Duration(days: 6));
      if (_weekOverlapsRange(weekStart, weekEnd, rangeStart, rangeEnd)) {
        weeks.addAll(
          _eligibleWeeksForJob(
            filtered: filtered,
            scope: resolvedScope,
            jobMap: jobMap,
            weekStart: weekStart,
            weekEnd: weekEnd,
            isHoliday: isHoliday,
          ),
        );
      }
      weekStart = weekStart.add(const Duration(days: 7));
    }

    if (weeks.isEmpty) return null;

    for (final week in weeks) {
      totalIncome += week.allowance;
    }

    final hourlyWage = weeks.first.hourlyWage;

    return KoWeeklyHolidayAllowanceJobDetailResult(
      jobName: displayName,
      jobId: resolvedScope.jobId,
      config: config,
      hourlyWage: hourlyWage,
      weeks: weeks,
      totalIncome: totalIncome,
    );
  }

  static List<KoWeeklyHolidayAllowanceWeekBreakdown> _eligibleWeeksForJob({
    required List<WorkRecord> filtered,
    required _JobScope scope,
    required Map<String, dynamic>? jobMap,
    required DateTime weekStart,
    required DateTime weekEnd,
    bool Function(DateTime date)? isHoliday,
  }) {
    if (jobMap == null) return const [];

    final config = KoWeeklyHolidayAllowanceConfig.fromJobMap(jobMap);
    if (!config.isConfigured) return const [];

    final weekRecords = filtered.where((r) {
      final d = _dateOnly(r.date);
      return _recordMatchesScope(r, scope) &&
          !d.isBefore(weekStart) &&
          !d.isAfter(weekEnd);
    }).toList();

    // 该周须至少有一天实际出勤；不能全靠法定公休补全。
    if (!_hasActualWorkInWeek(weekRecords)) return const [];

    final attendanceDays = _countAttendanceDays(
      weekRecords,
      weekStart: weekStart,
      contractedWorkDays: config.contractedWorkDaysPerWeek,
      isHoliday: isHoliday,
    );
    if (attendanceDays < config.contractedWorkDaysPerWeek) return const [];

    final hourly = _resolveHourlyWage(jobMap, weekRecords);
    if (hourly <= 0) return const [];

    final allowance = config.allowanceForHourlyWage(hourly);
    if (allowance <= 0) return const [];

    return [
      KoWeeklyHolidayAllowanceWeekBreakdown(
        weekStart: weekStart,
        weekEnd: weekEnd,
        attendanceDays: attendanceDays,
        requiredDays: config.contractedWorkDaysPerWeek,
        hourlyWage: hourly,
        allowance: allowance,
      ),
    ];
  }

  static _JobScope? _resolveFilterScope({
    required List<Map<String, dynamic>> hourlyJobs,
    String? jobIdFilter,
    String? jobNameFilter,
  }) {
    final id = (jobIdFilter ?? '').trim();
    if (id.isNotEmpty) {
      final job = _findHourlyJobById(hourlyJobs, id);
      final name = (job?['name'] as String?)?.trim();
      return _JobScope(
        jobId: id,
        jobName: (name != null && name.isNotEmpty) ? name : id,
      );
    }
    final name = (jobNameFilter ?? '').trim();
    if (name.isEmpty) return null;
    final job = _findHourlyJobByName(hourlyJobs, name);
    final jobId = (job?['id']?.toString() ?? '').trim();
    return _JobScope(
      jobId: (jobId.isNotEmpty) ? jobId : null,
      jobName: name,
    );
  }

  static bool _recordMatchesScope(WorkRecord r, _JobScope scope) {
    final rid = (r.jobId ?? '').trim();
    final sid = (scope.jobId ?? '').trim();
    if (sid.isNotEmpty) {
      if (rid.isNotEmpty) return rid == sid;
      // 尚无 job_id 的旧记录：暂时按当时名称兜底
      return (r.jobname ?? '') == scope.jobName;
    }
    return (r.jobname ?? '') == scope.jobName;
  }

  static Map<String, dynamic>? _findHourlyJob(
    List<Map<String, dynamic>> hourlyJobs,
    _JobScope scope,
  ) {
    final id = (scope.jobId ?? '').trim();
    if (id.isNotEmpty) {
      final byId = _findHourlyJobById(hourlyJobs, id);
      if (byId != null) return byId;
    }
    return _findHourlyJobByName(hourlyJobs, scope.jobName);
  }

  static Map<String, dynamic>? _findHourlyJobById(
    List<Map<String, dynamic>> hourlyJobs,
    String jobId,
  ) {
    for (final job in hourlyJobs) {
      if ((job['id']?.toString() ?? '') == jobId) return job;
    }
    return null;
  }

  static Map<String, dynamic>? _findHourlyJobByName(
    List<Map<String, dynamic>> hourlyJobs,
    String jobName,
  ) {
    for (final job in hourlyJobs) {
      if ((job['name'] as String?) == jobName) return job;
    }
    return null;
  }

  static List<_JobScope> _groupJobScopes(
    List<WorkRecord> records,
    List<Map<String, dynamic>> hourlyJobs,
    _JobScope? filterScope,
  ) {
    if (filterScope != null) return [filterScope];

    final scopes = <String, _JobScope>{};
    for (final r in records) {
      final id = (r.jobId ?? '').trim();
      if (id.isNotEmpty) {
        final job = _findHourlyJobById(hourlyJobs, id);
        final name = (job?['name'] as String?)?.trim();
        final display = (name != null && name.isNotEmpty)
            ? name
            : ((r.jobname ?? '').isNotEmpty ? r.jobname! : id);
        scopes.putIfAbsent(id, () => _JobScope(jobId: id, jobName: display));
        continue;
      }
      final name = (r.jobname ?? '').trim();
      if (name.isEmpty) continue;
      final job = _findHourlyJobByName(hourlyJobs, name);
      final jobId = (job?['id']?.toString() ?? '').trim();
      if (jobId.isNotEmpty) {
        scopes.putIfAbsent(
          jobId,
          () => _JobScope(jobId: jobId, jobName: name),
        );
      } else {
        scopes.putIfAbsent(name, () => _JobScope(jobName: name));
      }
    }
    final list = scopes.values.toList()
      ..sort((a, b) => a.jobName.compareTo(b.jobName));
    return list;
  }

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static DateTime _weekStartMonday(DateTime date) {
    final d = _dateOnly(date);
    return d.subtract(Duration(days: d.weekday - 1));
  }

  static bool _weekOverlapsRange(
    DateTime weekStart,
    DateTime weekEnd,
    DateTime rangeStart,
    DateTime rangeEnd,
  ) {
    return !weekEnd.isBefore(rangeStart) && !weekStart.isAfter(rangeEnd);
  }

  /// 该周是否有实际出勤（有工时或加班时长的记录）。
  static bool _hasActualWorkInWeek(List<WorkRecord> records) {
    for (final r in records) {
      if (r.isDeleted != 0) continue;
      if (r.duration > 0 || (r.overtimeDuration ?? 0) > 0) return true;
    }
    return false;
  }

  /// 出勤天数：有实际工时的打卡日 + 所定工作日（周一到周 N）上的法定公休日。
  ///
  /// 所定 N 天默认周一到周 N（N=5 ⇒ Mon–Fri）。公休日落在所定日仍算出勤。
  static int _countAttendanceDays(
    List<WorkRecord> records, {
    required DateTime weekStart,
    required int contractedWorkDays,
    bool Function(DateTime date)? isHoliday,
  }) {
    final days = <String>{};
    for (final r in records) {
      if (r.isDeleted != 0) continue;
      final workedMin = r.duration;
      if (workedMin <= 0 && (r.overtimeDuration ?? 0) <= 0) continue;
      days.add(_dayKey(r.date));
    }

    if (isHoliday != null && contractedWorkDays > 0) {
      final n = contractedWorkDays.clamp(1, 7);
      for (var i = 0; i < n; i++) {
        final day = weekStart.add(Duration(days: i));
        if (isHoliday(day)) {
          days.add(_dayKey(day));
        }
      }
    }
    return days.length;
  }

  static String _dayKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  static double _resolveHourlyWage(
    Map<String, dynamic> jobMap,
    List<WorkRecord> weekRecords,
  ) {
    final wage = jobMap['agreedHourlyWage'];
    if (wage is num && wage > 0) return wage.toDouble();
    for (final r in weekRecords) {
      final recordWage = r.hourlyWage ?? r.overtimeHourlyWage;
      if (recordWage != null && recordWage > 0) return recordWage;
    }
    return 0;
  }
}
