import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';

import '../../db/pref_helper.dart';
import '../../models/work_record.dart';
import '../../utils/holiday_calendar_helper.dart';
import '../../utils/money_format_helper.dart';
import '../../utils/salary_config.dart';
import '../../utils/work_day_type_constants.dart';
import '../../utils/work_records_cache.dart';
import '../../utils/work_system_constants.dart';
import '../overtime_overview_row.dart';
import '../region_module.dart';
import '../threshold_cycle_stats.dart';
import 'ko_default_salary_items.dart';
import 'ko_job_overtime_rates_editor.dart';
import 'ko_labels.dart';
import 'ko_monthly_threshold_day_detail_helper.dart';
import 'ko_monthly_threshold_helper.dart';
import 'ko_monthly_threshold_cycle_stats.dart';
import 'ko_overtime_rates.dart';
import 'ko_threshold_detail_card.dart';
import 'ko_weekly_holiday_allowance_calculator.dart';
import 'ko_weekly_holiday_allowance_config.dart';
import 'ko_fixed_overtime_config.dart';
import 'ko_work_record_salary_snapshot.dart';
import 'salary_common_section_ko.dart';
import 'salary_settings_page_ko.dart';

class KoRegionModule extends RegionModule {
  final HolidayCalendarHelper _koHolidays =
      HolidayCalendarHelper(assetPath: HolidayAssets.ko);

  /// 月薪加班制用的全局费率。
  KoOvertimeRates _globalRates = const KoOvertimeRates();
  /// 时薪计算时临时覆盖为该工作费率。
  KoOvertimeRates? _ratesOverride;
  final Map<String, KoOvertimeRates> _jobRatesById = {};
  final Map<String, KoOvertimeRates> _jobRatesByName = {};
  KoFixedOvertimeConfig _fixedOvertime = const KoFixedOvertimeConfig();

  KoOvertimeRates get _rates => _ratesOverride ?? _globalRates;

  // === 基础信息 ===

  static const _moneyFormatPolicy = MoneyFormatPolicy(
    locale: 'ko_KR',
    currencyCode: 'KRW',
    currencySymbol: '₩',
    fractionDigits: 0,
  );

  @override
  MoneyFormatPolicy get moneyFormatPolicy => _moneyFormatPolicy;

  @override
  bool isHoliday(DateTime date) => _koHolidays.isHoliday(date);

  // === 日类型定义（韩国劳动基准法术语）===

  @override
  List<WorkDayTypeDef> get workDayTypeDefs => const [
        WorkDayTypeDef(
          value: WorkDayTypeConstants.normalDay,
          label: KoLabels.dayTypeNormal,
          overtimeLabel: KoLabels.overtimeLabelWeekday,
          helpText: KoLabels.dayTypeHelpNormal,
        ),
        WorkDayTypeDef(
          value: WorkDayTypeConstants.scheduledOff,
          label: KoLabels.dayTypeScheduledOff,
          overtimeLabel: KoLabels.overtimeLabelScheduledOff,
          helpText: KoLabels.dayTypeHelpScheduledOff,
        ),
        WorkDayTypeDef(
          value: WorkDayTypeConstants.publicHoliday,
          label: KoLabels.dayTypePublicHoliday,
          overtimeLabel: KoLabels.overtimeLabelPublicHoliday,
          helpText: KoLabels.dayTypeHelpPublicHoliday,
          isWeeklyAssignable: false,
        ),
        WorkDayTypeDef(
          value: WorkDayTypeConstants.mandatoryOff,
          label: KoLabels.dayTypeMandatoryOff,
          overtimeLabel: KoLabels.overtimeLabelMandatoryOff,
          helpText: KoLabels.dayTypeHelpMandatoryOff,
        ),
      ];

  // === 工作日类型检测 ===

  @override
  Future<int> detectWorkDayType(
      DateTime date, Map<String, dynamic> salaryConfig) async {
    if (_koHolidays.isHoliday(date)) {
      return WorkDayTypeConstants.publicHoliday;
    }
    final weekdayTypeMap =
        SalaryConfig.getWeekdayTypeMap(salaryConfig, defaultWeekdayTypeMap);
    return weekdayTypeMap[date.weekday] ?? WorkDayTypeConstants.normalDay;
  }

  /// 默认：月～金 = 평일，토 = 휴무일，일 = 주휴일
  @override
  Map<int, int> get defaultWeekdayTypeMap => const {
        1: WorkDayTypeConstants.normalDay,
        2: WorkDayTypeConstants.normalDay,
        3: WorkDayTypeConstants.normalDay,
        4: WorkDayTypeConstants.normalDay,
        5: WorkDayTypeConstants.normalDay,
        6: WorkDayTypeConstants.scheduledOff,
        7: WorkDayTypeConstants.mandatoryOff,
      };

  // === 基本属性 ===

  @override
  double get standardHoursPerDay => 8.0;

  static const double _standardHoursPerWeek = 40.0;

  @override
  List<int> get supportedWorkSystemTypes => const [
        WorkSystemConstants.monthlySalaryOvertimeOnly,
        WorkSystemConstants.fullTimeRecord,
        WorkSystemConstants.hourlyWage,
        WorkSystemConstants.monthlyThresholdOvertime,
      ];

  /// 韩国劳基法第54条：4시간 이상 → 30분, 8시간 이상 → 60분（중간 6h→45min은 일본법 조항）
  @override
  int calculateBreakMinutes(int totalMinutes) {
    if (totalMinutes >= 480) return 60;
    if (totalMinutes >= 240) return 30;
    return 0;
  }

  @override
  bool get supportsEmergencyAttendance => false;

  @override
  bool get supportsLateNightOvertime => true;

  @override
  String get lateNightWorkFieldLabel => KoLabels.nightWorkField;

  // === 薪资设置页 ===

  @override
  Widget buildSalarySettingsPage({
    bool isNewJob = false,
    bool showOvertimeRates = true,
  }) =>
      KoSalarySettingsPage(
        isNewJob: isNewJob,
        showOvertimeRates: showOvertimeRates,
      );

  @override
  Widget buildSalaryCommonSection(BuildContext context) =>
      const KoSalaryCommonSection();

  @override
  Map<String, dynamic> defaultJobOvertimeRatesFields() =>
      KoOvertimeRates.legalDefaults.toJobFields();

  @override
  Widget? buildJobOvertimeRatesEditor({
    required Map<String, dynamic> jobRatesFields,
    required ValueChanged<Map<String, dynamic>> onChanged,
  }) {
    final rates = KoOvertimeRates.fromJobMap(
      jobRatesFields,
      fallback: KoOvertimeRates.legalDefaults,
    );
    return KoJobOvertimeRatesEditor(
      rates: rates,
      onChanged: (next) => onChanged(next.toJobFields()),
    );
  }

  @override
  Future<({List<Map<String, dynamic>> jobs, bool changed})>
      ensureJobOvertimeRates(List<Map<String, dynamic>> jobs) async {
    final global = await KoOvertimeRates.load();
    var changed = false;
    final out = <Map<String, dynamic>>[];
    for (final job in jobs) {
      final copy = Map<String, dynamic>.from(job);
      if (KoOvertimeRates.fromMap(copy) == null) {
        copy.addAll(global.toJobFields());
        changed = true;
      }
      out.add(copy);
    }
    return (jobs: out, changed: changed);
  }

  // === 初始化 ===

  @override
  Future<void> initialize() async {
    await _koHolidays.initialize();
    await refreshRuntimeSettings();
  }

  @override
  Future<void> refreshRuntimeSettings() async {
    _globalRates = await KoOvertimeRates.load();
    _fixedOvertime = await KoFixedOvertimeConfig.load();
    await _reloadJobRatesCache();
  }

  @override
  Future<void> onCountryLeaving() async {
    await KoOvertimeRates.clearPersisted();
    await KoFixedOvertimeConfig.clearPersisted();
    await KoWeeklyHolidayAllowanceConfig.clearPersistedLegacy();

    final pref = PrefHelper();
    final jobs = await pref.readHourlyWageJobsRaw();
    var changed = false;
    for (final job in jobs) {
      if (KoWeeklyHolidayAllowanceConfig.stripFieldsFromJob(job)) {
        changed = true;
      }
    }
    if (changed) {
      await pref.saveHourlyWageJobs(jobs);
    }
  }

  Future<void> _reloadJobRatesCache() async {
    final jobs = await PrefHelper().getHourlyWageJobs();
    _jobRatesById.clear();
    _jobRatesByName.clear();
    for (final job in jobs) {
      final rates =
          KoOvertimeRates.fromJobMap(job, fallback: _globalRates);
      final id = (job['id'] as String?)?.trim();
      final name = (job['name'] as String?)?.trim();
      if (id != null && id.isNotEmpty) _jobRatesById[id] = rates;
      if (name != null && name.isNotEmpty) _jobRatesByName[name] = rates;
    }
  }

  KoOvertimeRates _ratesForJob({
    String? jobId,
    String? jobName,
    WorkRecord? record,
  }) {
    final id = (jobId ?? record?.jobId)?.trim();
    final name = (jobName ?? record?.jobname)?.trim();
    if (id != null && id.isNotEmpty) {
      final byId = _jobRatesById[id];
      if (byId != null) return byId;
    }
    if (name != null && name.isNotEmpty) {
      final byName = _jobRatesByName[name];
      if (byName != null) return byName;
    }
    return _globalRates;
  }

  T _withJobRates<T>({
    String? jobId,
    String? jobName,
    WorkRecord? record,
    required T Function() fn,
  }) {
    final prev = _ratesOverride;
    _ratesOverride =
        _ratesForJob(jobId: jobId, jobName: jobName, record: record);
    try {
      return fn();
    } finally {
      _ratesOverride = prev;
    }
  }

  @override
  String get hourlyCycleSupplementOverviewLabel =>
      KoLabels.weeklyHolidayAllowanceOverview;

  @override
  Future<({double income, double hours})> calculateHourlyCycleSupplement({
    required List<WorkRecord> periodRecords,
    required DateTime cycleStart,
    required DateTime cycleEnd,
    String? jobIdFilter,
    String? jobNameFilter,
  }) async {
    final jobs = await PrefHelper().getHourlyWageJobs();
    final result = KoWeeklyHolidayAllowanceCalculator.calculateForCycle(
      periodRecords: periodRecords,
      hourlyJobs: jobs,
      cycleStart: cycleStart,
      cycleEnd: cycleEnd,
      jobIdFilter: jobIdFilter,
      jobNameFilter: jobNameFilter,
      isHoliday: _koHolidays.isHoliday,
    );
    return (income: result.totalIncome, hours: result.totalHours);
  }

  @override
  Future<List<Map<String, dynamic>>> buildAutoAllowanceItemsForCycle({
    required List<WorkRecord> periodRecords,
    required int systemType,
    required DateTime cycleStart,
    required DateTime cycleEnd,
  }) async {
    if (systemType != WorkSystemConstants.hourlyWage) {
      return const [];
    }
    final jobs = await PrefHelper().getHourlyWageJobs();
    if (!KoWeeklyHolidayAllowanceConfig.anyJobConfigured(jobs)) {
      return const [];
    }
    final filtered =
        periodRecords.where((r) => r.systemType == systemType).toList();
    final result = KoWeeklyHolidayAllowanceCalculator.calculateForCycle(
      periodRecords: filtered,
      hourlyJobs: jobs,
      cycleStart: cycleStart,
      cycleEnd: cycleEnd,
      isHoliday: _koHolidays.isHoliday,
    );
    if (result.byJob.isEmpty) return const [];
    return result.byJob
        .where((item) => item.income > 0)
        .map(
          (item) => {
            'name':
                '${KoWeeklyHolidayAllowanceConfig.autoAllowanceType}::${item.jobId ?? item.jobName}',
            'amount': item.income.toStringAsFixed(2),
            'isAutoCalculated': true,
            'autoAllowanceType':
                KoWeeklyHolidayAllowanceConfig.autoAllowanceType,
            'jobId': item.jobId,
            'jobName': item.jobName,
          },
        )
        .toList();
  }

  // === 薪资计算 ===

  @override
  Map<String, dynamic> calculateMonthlyOvertime({
    required int workDayType,
    required double totalHours,
    required double hourlySalary,
    double normalHours = 8.0,
    bool isEmergency = false,
    double lateNightHours = 0.0,
    WorkRecord? record,
    DateTime? date,
    String? jobId,
    String? jobName,
  }) =>
      _calculateMonthlyOvertime(
        workDayType: workDayType,
        totalHours: totalHours,
        hourlySalary: hourlySalary,
        normalHours: normalHours,
        isEmergency: isEmergency,
        lateNightHours: lateNightHours,
        record: record,
        date: date,
        jobId: jobId,
        jobName: jobName,
        applyFixedOvertime: true,
      );

  Map<String, dynamic> _calculateMonthlyOvertime({
    required int workDayType,
    required double totalHours,
    required double hourlySalary,
    double normalHours = 8.0,
    bool isEmergency = false,
    double lateNightHours = 0.0,
    WorkRecord? record,
    DateTime? date,
    String? jobId,
    String? jobName,
    bool applyFixedOvertime = true,
  }) {
    if (hourlySalary <= 0 || (totalHours <= 0 && lateNightHours <= 0)) {
      return {'overtimeWage': 0.0, 'overtimeWageFormula': '', 'lateNightWage': 0.0};
    }

    final hs = formatRate(hourlySalary);

    final effectiveDate = _effectiveDate(record, date);

    // 공휴일 / 주휴일：假日劳动两段式（不受周40h池影响）
    if (workDayType == WorkDayTypeConstants.publicHoliday ||
        workDayType == WorkDayTypeConstants.mandatoryOff) {
      return _calcHolidayOvertime(
        totalHours: totalHours,
        hourlySalary: hourlySalary,
        lateNightHours: lateNightHours,
        hs: hs,
      );
    }

    // 휴무일：日8h + 周40h 内 1.0，超出 1.5
    if (workDayType == WorkDayTypeConstants.scheduledOff) {
      return _calcRestDayExtension(
        totalHours: totalHours,
        hourlySalary: hourlySalary,
        lateNightHours: lateNightHours,
        hs: hs,
        effectiveDate: effectiveDate,
        record: record,
        jobId: jobId,
        jobName: jobName,
        applyFixedOvertime: applyFixedOvertime,
      );
    }

    // 평일：法定内 1.0 + 日8h/周40h 超出 1.5
    return _calcWeekdayOvertime(
      totalHours: totalHours,
      hourlySalary: hourlySalary,
      normalHours: normalHours,
      lateNightHours: lateNightHours,
      hs: hs,
      effectiveDate: effectiveDate,
      record: record,
      jobId: jobId,
      jobName: jobName,
      applyFixedOvertime: applyFixedOvertime,
    );
  }

  KoFixedOvertimeConfig _fixedOvertimeForRecord(WorkRecord? record) {
    if (record != null && (record.fixedOvertimeHours ?? 0) > 0) {
      return KoFixedOvertimeConfig(
        enabled: true,
        payAmount: record.fixedOvertimePay ?? 0,
        hours: record.fixedOvertimeHours!,
      );
    }
    return _fixedOvertime;
  }

  KoFixedOvertimeConfig _fixedOvertimeSnapshotOnly(WorkRecord r) {
    if ((r.fixedOvertimeHours ?? 0) > 0) {
      return KoFixedOvertimeConfig(
        enabled: true,
        payAmount: r.fixedOvertimePay ?? 0,
        hours: r.fixedOvertimeHours!,
      );
    }
    return const KoFixedOvertimeConfig();
  }

  KoFixedOvertimeConfig _fixedOvertimeForMonthRecords(
    List<WorkRecord> monthRecords,
  ) {
    final snapshot = KoWorkRecordSalarySnapshot.resolveFixedOvertime(
      monthRecords.where((r) => r.isDeleted == 0).toList(),
      settingsFallback: _fixedOvertime,
    );
    if (snapshot.hours > 0) {
      return KoFixedOvertimeConfig(
        enabled: true,
        payAmount: snapshot.pay,
        hours: snapshot.hours,
      );
    }
    return _fixedOvertime;
  }

  /// 固定 OT 月累计：优先读 [WorkRecord.overtimeDuration]（与日本一致），
  /// 无快照时再按 duration 重算。
  double _extensionHoursForMonthlyPool(WorkRecord r) {
    final type = r.workDayType ?? WorkDayTypeConstants.normalDay;
    if (type == WorkDayTypeConstants.publicHoliday ||
        type == WorkDayTypeConstants.mandatoryOff) {
      return 0.0;
    }

    final otH = _overviewOvertimeHours(r);
    if (otH > 0) {
      final generalH = _generalOvertimeHoursWithinStoredOt(r);
      return (otH - generalH).clamp(0.0, double.infinity);
    }

    return _extensionHoursFromDuration(r);
  }

  /// 已存 overtimeDuration 中属于 ×1.0（소정근로 초과 / 周40h 内）的部分。
  double _generalOvertimeHoursWithinStoredOt(WorkRecord r) {
    final otH = _overviewOvertimeHours(r);
    if (otH <= 0) return 0.0;

    if (r.workDayType == WorkDayTypeConstants.normalDay) {
      final normalH = _normalHoursForRecord(r);
      final cap =
          (standardHoursPerDay - normalH).clamp(0.0, double.infinity);
      return min(otH, cap);
    }

    if (r.workDayType == WorkDayTypeConstants.scheduledOff) {
      final poolRemaining = (_standardHoursPerWeek - _weeklyHoursUsed(r.date, r))
          .clamp(0.0, double.infinity);
      return min(otH, min(poolRemaining, standardHoursPerDay));
    }

    return 0.0;
  }

  double _extensionHoursFromDuration(WorkRecord r) {
    final prev = _ratesOverride;
    _ratesOverride = _ratesForJob(record: r);
    try {
      return _overviewBreakdownFromDuration(r).extensionHours;
    } finally {
      _ratesOverride = prev;
    }
  }

  double _monthlyExtensionHoursUsed(
    DateTime date,
    WorkRecord? record, {
    String? jobId,
    String? jobName,
  }) {
    final scope = _resolvePoolScope(record, jobId: jobId, jobName: jobName);
    double used = 0.0;
    for (final r in WorkRecordsCache.instance.records) {
      if (r.isDeleted != 0) continue;
      if (r.date.year != date.year || r.date.month != date.month) continue;
      if (r.leaveType != null && (r.leaveDuration ?? 0) > 0) continue;
      if (!_isSameJobScope(
        scopeJobId: scope.jobId,
        scopeJobName: scope.jobName,
        r: r,
      )) {
        continue;
      }
      if (r.id == record?.id) continue;
      used += _extensionHoursForMonthlyPool(r);
    }
    return used;
  }

  double _monthlyExtensionUsedExcludingPeriod(
    int year,
    int month,
    Set<String> excludeIds, {
    String? jobId,
    String? jobName,
  }) {
    double used = 0.0;
    for (final r in WorkRecordsCache.instance.records) {
      if (r.isDeleted != 0) continue;
      if (excludeIds.contains(r.id)) continue;
      if (r.date.year != year || r.date.month != month) continue;
      if (r.leaveType != null && (r.leaveDuration ?? 0) > 0) continue;
      if (!_isSameJobScope(
        scopeJobId: jobId,
        scopeJobName: jobName,
        r: r,
      )) {
        continue;
      }
      used += _extensionHoursForMonthlyPool(r);
    }
    return used;
  }

  int _recordChronologicalOrder(WorkRecord a, WorkRecord b) {
    final da = DateTime(a.date.year, a.date.month, a.date.day);
    final db = DateTime(b.date.year, b.date.month, b.date.day);
    final byDate = da.compareTo(db);
    if (byDate != 0) return byDate;
    return a.id.compareTo(b.id);
  }

  ({
    double hoursNoPay,
    double hoursPayable,
  }) _splitExtensionWithFixedOvertime({
    required double extensionHours,
    required DateTime effectiveDate,
    WorkRecord? record,
    String? jobId,
    String? jobName,
    bool applyFixedOvertime = true,
  }) {
    if (extensionHours <= 0 || !applyFixedOvertime) {
      return (hoursNoPay: 0.0, hoursPayable: extensionHours);
    }
    final fixed = _fixedOvertimeForRecord(record);
    if (!fixed.isActive) {
      return (hoursNoPay: 0.0, hoursPayable: extensionHours);
    }
    final usedBefore = _monthlyExtensionHoursUsed(
      effectiveDate,
      record,
      jobId: jobId,
      jobName: jobName,
    );
    final fixedRemaining =
        (fixed.hours - usedBefore).clamp(0.0, double.infinity);
    final hoursNoPay = min(extensionHours, fixedRemaining);
    return (
      hoursNoPay: hoursNoPay,
      hoursPayable: extensionHours - hoursNoPay,
    );
  }

  DateTime _effectiveDate(WorkRecord? record, DateTime? date) =>
      record?.date ?? date ?? DateTime.now();

  /// 周池按同一时薪工作累计（优先 jobId，否则 jobname）。
  /// 显式传入的 jobId/jobName 优先于 record（编辑时用户换工作后，池应跟当前选择走）。
  static ({String? jobId, String? jobName}) _resolvePoolScope(
    WorkRecord? record, {
    String? jobId,
    String? jobName,
  }) =>
      (
        jobId: (jobId != null && jobId.trim().isNotEmpty)
            ? jobId
            : record?.jobId,
        jobName: (jobName != null && jobName.trim().isNotEmpty)
            ? jobName
            : record?.jobname,
      );

  static bool _isSameJobScope({
    required String? scopeJobId,
    required String? scopeJobName,
    required WorkRecord r,
  }) {
    final sid = (scopeJobId ?? '').trim();
    final rid = (r.jobId ?? '').trim();
    if (sid.isNotEmpty && rid.isNotEmpty) return sid == rid;
    return (scopeJobName ?? '') == (r.jobname ?? '');
  }

  /// 本周已用工时（Mon~Sun），编辑中记录排除后由调用方传入 totalHours 再加算。
  double _weeklyHoursUsed(
    DateTime date,
    WorkRecord? record, {
    String? jobId,
    String? jobName,
  }) {
    final scope = _resolvePoolScope(record, jobId: jobId, jobName: jobName);
    final weekStart = date.subtract(Duration(days: date.weekday - 1));
    final weekEnd = weekStart.add(const Duration(days: 6));
    double used = 0.0;
    for (final r in WorkRecordsCache.instance.records) {
      if (r.isDeleted != 0) continue;
      if (r.leaveType != null && (r.leaveDuration ?? 0) > 0) continue;
      if (!_isSameJobScope(
        scopeJobId: scope.jobId,
        scopeJobName: scope.jobName,
        r: r,
      )) {
        continue;
      }
      final d = DateTime(r.date.year, r.date.month, r.date.day);
      final ws = DateTime(weekStart.year, weekStart.month, weekStart.day);
      final we = DateTime(weekEnd.year, weekEnd.month, weekEnd.day);
      if (d.isBefore(ws) || d.isAfter(we)) continue;
      if (r.id == record?.id) continue;
      used += _recordHoursForWeeklyPool(r);
    }
    return used;
  }

  /// 计入周40h池的工时：日8h延长劳动不再参与周池（与日超8h不重复计算）。
  /// 공휴일/주휴일（휴일근로）은 연장근로 주40시간 풀과 분리되므로 0으로 처리.
  double _recordHoursForWeeklyPool(WorkRecord r) {
    final durH = r.duration / 60.0;
    final otH = (r.overtimeDuration ?? 0) / 60.0;
    if (durH == 0 && otH == 0) return 0.0;

    // 휴일근로는 연장근로 주40시간 풀에 포함하지 않음（劳基法 제56조, 互不影响）
    if (r.workDayType == WorkDayTypeConstants.publicHoliday ||
        r.workDayType == WorkDayTypeConstants.mandatoryOff) {
      return 0.0;
    }

    if (r.workDayType == WorkDayTypeConstants.normalDay) {
      // 周40h 法定池：平日最多计 8h；合同应上班 >8h 的超额普通工时不占池
      if (durH > 0) {
        return min(durH, standardHoursPerDay);
      }
      final normalH = getRequiredHours(
        workDayType: WorkDayTypeConstants.normalDay,
        hours: r.requiredHours != null ? r.requiredHours! / 60.0 : null,
      );
      return min(normalH + otH, standardHoursPerDay);
    }
    if (r.workDayType == WorkDayTypeConstants.scheduledOff) {
      final hours = durH > 0 ? durH : otH;
      return min(hours, standardHoursPerDay);
    }
    return durH > 0 ? durH : otH;
  }

  /// 假日劳动：前8h × holidayWithin8h，超8h × holidayOver8h，夜间额外 +nightWork
  Map<String, dynamic> _calcHolidayOvertime({
    required double totalHours,
    required double hourlySalary,
    required double lateNightHours,
    required String hs,
  }) {
    final hoursWithin8 = min(totalHours, standardHoursPerDay);
    final hoursOver8 =
        (totalHours - standardHoursPerDay).clamp(0.0, double.infinity);

    final payWithin8 = hourlySalary * hoursWithin8 * _rates.holidayWithin8h;
    final payOver8 = hourlySalary * hoursOver8 * _rates.holidayOver8h;
    final nightPay = hourlySalary * lateNightHours * _rates.nightWork;
    final total = payWithin8 + payOver8 + nightPay;

    if (total <= 0) {
      return {'overtimeWage': 0.0, 'overtimeWageFormula': '', 'lateNightWage': 0.0};
    }

    final parts = <String>[];
    if (hoursWithin8 > 0) {
      parts.add(_wageFormulaPart(hs, hoursWithin8, _rates.holidayWithin8h));
    }
    if (hoursOver8 > 0) {
      parts.add(_wageFormulaPart(hs, hoursOver8, _rates.holidayOver8h));
    }
    if (lateNightHours > 0) {
      parts.add(_wageFormulaPart(hs, lateNightHours, _rates.nightWork));
    }

    return {
      'overtimeWage': total,
      'overtimeWageFormula': parts.join(' + '),
      'lateNightWage': nightPay,
    };
  }

  /// 普通休息日（휴무일）：日8h 与 周40h 并行，范围内 1.0，超出 overtimeRate
  Map<String, dynamic> _calcRestDayExtension({
    required double totalHours,
    required double hourlySalary,
    required double lateNightHours,
    required String hs,
    required DateTime effectiveDate,
    WorkRecord? record,
    String? jobId,
    String? jobName,
    bool applyFixedOvertime = true,
  }) {
    if (totalHours <= 0 && lateNightHours <= 0) {
      return {'overtimeWage': 0.0, 'overtimeWageFormula': '', 'lateNightWage': 0.0};
    }

    final weekUsedBefore = _weeklyHoursUsed(
      effectiveDate,
      record,
      jobId: jobId,
      jobName: jobName,
    );
    final poolRemaining =
        (_standardHoursPerWeek - weekUsedBefore).clamp(0.0, double.infinity);
    final hoursWithinLimits = min(
      totalHours,
      min(standardHoursPerDay, poolRemaining),
    );
    final statutoryOvertimeHours =
        (totalHours - hoursWithinLimits).clamp(0.0, double.infinity);

    return _buildExtensionPayResult(
      hourlySalary: hourlySalary,
      hoursWithinLimits: hoursWithinLimits,
      statutoryOvertimeHours: statutoryOvertimeHours,
      lateNightHours: lateNightHours,
      hs: hs,
      effectiveDate: effectiveDate,
      record: record,
      jobId: jobId,
      jobName: jobName,
      applyFixedOvertime: applyFixedOvertime,
    );
  }

  /// 平日工时拆分：소정근로 / 소정근로 초과 / 연장근로（日8h·周40h 不重复计两次）
  ///
  /// 与日本类似：先锁定合同普通工时 min(总, 应上班)，再在超出部分套用日 8h / 周 40h。
  ({
    double normalWageHours,
    double generalOvertimeHours,
    double statutoryOvertimeHours,
  }) _weekdayHourBreakdown({
    required double totalHours,
    required double normalHours,
    required DateTime effectiveDate,
    WorkRecord? record,
    String? jobId,
    String? jobName,
  }) {
    final normalWageHours = min(totalHours, normalHours);

    if (totalHours <= normalWageHours) {
      return (
        normalWageHours: normalWageHours,
        generalOvertimeHours: 0.0,
        statutoryOvertimeHours: 0.0,
      );
    }

    // 应上班 > 法定 8h：超出应上班部分为 연장근로
    if (normalHours > standardHoursPerDay) {
      return (
        normalWageHours: normalWageHours,
        generalOvertimeHours: 0.0,
        statutoryOvertimeHours:
            (totalHours - normalHours).clamp(0.0, double.infinity),
      );
    }

    // 소정근로 초과（应上班～日 8h）×1.0
    final hoursUpToDailyCap = min(totalHours, standardHoursPerDay);
    var generalOvertimeHours =
        (hoursUpToDailyCap - normalWageHours).clamp(0.0, double.infinity);

    // 日 8h 超出 ×1.5
    var statutoryOvertimeHours =
        (totalHours - standardHoursPerDay).clamp(0.0, double.infinity);

    // 周 40h：仅将「日 8h 内、应上班以上」中超出本周池的部分升为 연장（不削减普通工资）
    if (statutoryOvertimeHours <= 0 && generalOvertimeHours > 0) {
      final weekUsedBefore = _weeklyHoursUsed(
        effectiveDate,
        record,
        jobId: jobId,
        jobName: jobName,
      );
      final poolRemaining =
          (_standardHoursPerWeek - weekUsedBefore).clamp(0.0, double.infinity);
      final weeklyOverflow =
          (generalOvertimeHours - poolRemaining).clamp(0.0, double.infinity);
      if (weeklyOverflow > 0) {
        statutoryOvertimeHours = weeklyOverflow;
        generalOvertimeHours -= weeklyOverflow;
      }
    }

    return (
      normalWageHours: normalWageHours,
      generalOvertimeHours: generalOvertimeHours,
      statutoryOvertimeHours: statutoryOvertimeHours,
    );
  }

  /// 平日延长劳动：소정근로 초과(1.0) + 연장근로(1.5)，不与正常工资字段重复
  Map<String, dynamic> _calcWeekdayOvertime({
    required double totalHours,
    required double hourlySalary,
    required double normalHours,
    required double lateNightHours,
    required String hs,
    required DateTime effectiveDate,
    WorkRecord? record,
    String? jobId,
    String? jobName,
    bool applyFixedOvertime = true,
  }) {
    final breakdown = _weekdayHourBreakdown(
      totalHours: totalHours,
      normalHours: normalHours,
      effectiveDate: effectiveDate,
      record: record,
      jobId: jobId,
      jobName: jobName,
    );

    if (breakdown.generalOvertimeHours <= 0 &&
        breakdown.statutoryOvertimeHours <= 0 &&
        lateNightHours <= 0) {
      return {'overtimeWage': 0.0, 'overtimeWageFormula': '', 'lateNightWage': 0.0};
    }

    return _buildExtensionPayResult(
      hourlySalary: hourlySalary,
      hoursWithinLimits: breakdown.generalOvertimeHours,
      statutoryOvertimeHours: breakdown.statutoryOvertimeHours,
      lateNightHours: lateNightHours,
      hs: hs,
      effectiveDate: effectiveDate,
      record: record,
      jobId: jobId,
      jobName: jobName,
      applyFixedOvertime: applyFixedOvertime,
    );
  }

  Map<String, dynamic> _buildExtensionPayResult({
    required double hourlySalary,
    required double hoursWithinLimits,
    required double statutoryOvertimeHours,
    required double lateNightHours,
    required String hs,
    required DateTime effectiveDate,
    WorkRecord? record,
    String? jobId,
    String? jobName,
    bool applyFixedOvertime = true,
  }) {
    final split = _splitExtensionWithFixedOvertime(
      extensionHours: statutoryOvertimeHours,
      effectiveDate: effectiveDate,
      record: record,
      jobId: jobId,
      jobName: jobName,
      applyFixedOvertime: applyFixedOvertime,
    );
    final payableExtension = split.hoursPayable;

    final payWithinLimits =
        hourlySalary * hoursWithinLimits * _rates.generalOvertime;
    final payOvertime =
        hourlySalary * payableExtension * _rates.overtimeRate;
    final nightPay = hourlySalary * lateNightHours * _rates.nightWork;
    final total = payWithinLimits + payOvertime + nightPay;

    if (total <= 0) {
      return {'overtimeWage': 0.0, 'overtimeWageFormula': '', 'lateNightWage': 0.0};
    }

    final parts = <String>[];
    if (hoursWithinLimits > 0) {
      parts.add(
          _wageFormulaPart(hs, hoursWithinLimits, _rates.generalOvertime));
    }
    if (payableExtension > 0) {
      parts.add(
          _wageFormulaPart(hs, payableExtension, _rates.overtimeRate));
    }
    if (lateNightHours > 0) {
      parts.add(_wageFormulaPart(hs, lateNightHours, _rates.nightWork));
    }

    return {
      'overtimeWage': total,
      'overtimeWageFormula': parts.join(' + '),
      'lateNightWage': nightPay,
    };
  }

  /// 選択적 근로시간제：月末总工时超出部分为 연장근로；주휴일·공휴일为 휴일근로 独立计；
  /// 휴무일·평일超日8/周40不算日연장，仅计入结算期总池（고용노동부 유연근로시간제 가이드）。
  @override
  Map<String, dynamic> calculateMonthlyThresholdOvertime({
    required int year,
    required int month,
    required double overtimeHours,
    required double hourlySalary,
    required List<WorkRecord> monthRecords,
    double contractHours = 0.0,
  }) {
    if (hourlySalary <= 0) {
      return _emptyThresholdResult();
    }

    final hs = formatRate(hourlySalary);
    double bExtendedH = 0, bExtendedP = 0;
    double bHolidayWithin8hH = 0, bHolidayWithin8hP = 0;
    double bHolidayOver8hH = 0, bHolidayOver8hP = 0;
    double bNightH = 0, bNightP = 0;

    /// 주휴일·공휴일工时：휴일근로单独计价，不参与月结 연장근로（중복时不双计，임금근로시간과-70）
    double holidayTypedHours = 0;

    for (final r in monthRecords) {
      if (r.isDeleted != 0) continue;
      if (r.leaveType != null && (r.leaveDuration ?? 0) > 0) continue;

      final totalH = r.duration / 60.0;
      final lnH = (r.lateNightDuration ?? 0) / 60.0;
      if (totalH <= 0 && lnH <= 0) continue;

      final type = r.workDayType ?? WorkDayTypeConstants.normalDay;

      if (type == WorkDayTypeConstants.publicHoliday ||
          type == WorkDayTypeConstants.mandatoryOff) {
        holidayTypedHours += totalH;
        final h8 = min(totalH, standardHoursPerDay);
        final hOver =
            (totalH - standardHoursPerDay).clamp(0.0, double.infinity);
        if (h8 > 0) {
          bHolidayWithin8hH += h8;
          bHolidayWithin8hP += hourlySalary * h8 * _rates.holidayWithin8h;
        }
        if (hOver > 0) {
          bHolidayOver8hH += hOver;
          bHolidayOver8hP += hourlySalary * hOver * _rates.holidayOver8h;
        }
        if (lnH > 0) {
          bNightH += lnH;
          bNightP += hourlySalary * lnH * _rates.nightWork;
        }
      } else if (lnH > 0) {
        // 평일·휴무일：仅야간근로单独计；其余工时进总池，月末再算 연장근로
        bNightH += lnH;
        bNightP += hourlySalary * lnH * _rates.nightWork;
      }
    }

    final monthlyExtended =
        (overtimeHours - holidayTypedHours).clamp(0.0, double.infinity);
    var payableExtended = monthlyExtended;
    final fixedConfig = _fixedOvertimeForMonthRecords(monthRecords);
    if (fixedConfig.isActive && monthlyExtended > 0) {
      final hoursNoPay = min(monthlyExtended, fixedConfig.hours);
      payableExtended = monthlyExtended - hoursNoPay;
    }
    if (payableExtended > 0) {
      bExtendedH += payableExtended;
      bExtendedP += hourlySalary * payableExtended * _rates.overtimeRate;
    }

    final total = bExtendedP + bHolidayWithin8hP + bHolidayOver8hP + bNightP;

    if (total <= 0) {
      return _emptyThresholdResult();
    }

    final parts = <String>[];
    if (bExtendedH > 0) {
      parts.add(_wageFormulaPart(hs, bExtendedH, _rates.overtimeRate));
    }
    if (bHolidayWithin8hH > 0) {
      parts.add(
          _wageFormulaPart(hs, bHolidayWithin8hH, _rates.holidayWithin8h));
    }
    if (bHolidayOver8hH > 0) {
      parts.add(_wageFormulaPart(hs, bHolidayOver8hH, _rates.holidayOver8h));
    }
    if (bNightH > 0) {
      parts.add(_wageFormulaPart(hs, bNightH, _rates.nightWork));
    }

    return {
      'overtimeWage': total,
      'overtimeWageFormula': parts.join(' + '),
      'bGeneralHours': 0.0,
      'bGeneralPay': 0.0,
      'bExtendedHours': bExtendedH,
      'bExtendedPay': bExtendedP,
      'bHolidayWithin8hHours': bHolidayWithin8hH,
      'bHolidayWithin8hPay': bHolidayWithin8hP,
      'bHolidayOver8hHours': bHolidayOver8hH,
      'bHolidayOver8hPay': bHolidayOver8hP,
      'bNightHours': bNightH,
      'bNightPay': bNightP,
    };
  }

  Map<String, dynamic> _emptyThresholdResult() => {
        'overtimeWage': 0.0,
        'overtimeWageFormula': '',
        'bGeneralHours': 0.0,
        'bGeneralPay': 0.0,
        'bExtendedHours': 0.0,
        'bExtendedPay': 0.0,
        'bHolidayWithin8hHours': 0.0,
        'bHolidayWithin8hPay': 0.0,
        'bHolidayOver8hHours': 0.0,
        'bHolidayOver8hPay': 0.0,
        'bNightHours': 0.0,
        'bNightPay': 0.0,
      };

  // === 时薪制 ===

  @override
  Map<String, dynamic> calculateHourlyWage({
    required int workDayType,
    required double totalHours,
    required double agreedHourlyWage,
    double? overtimeBaseHourlyWage,
    double normalHours = 8.0,
    double lateNightHours = 0.0,
    WorkRecord? record,
    DateTime? date,
    String? jobId,
    String? jobName,
  }) {
    return _withJobRates(
      jobId: jobId,
      jobName: jobName,
      record: record,
      fn: () {
        if (agreedHourlyWage <= 0) {
          return {
            'normalWage': 0.0,
            'overtimeWage': 0.0,
            'normalWageFormula': '',
            'overtimeWageFormula': '',
          };
        }
        final hs = formatRate(agreedHourlyWage);
        final effectiveOtBase = overtimeBaseHourlyWage ?? agreedHourlyWage;

        // 休息日/公休日：全部走加班费字段（含 1.0 倍部分），与 JP 时薪制一致
        final isFullOvertimeDay =
            workDayType == WorkDayTypeConstants.scheduledOff ||
            workDayType == WorkDayTypeConstants.publicHoliday ||
            workDayType == WorkDayTypeConstants.mandatoryOff;
        final effectiveDate = _effectiveDate(record, date);
        final normalHoursWorked = isFullOvertimeDay
            ? 0.0
            : _weekdayHourBreakdown(
                totalHours: totalHours,
                normalHours: normalHours,
                effectiveDate: effectiveDate,
                record: record,
                jobId: jobId,
                jobName: jobName,
              ).normalWageHours;
        final normalWage = agreedHourlyWage * normalHoursWorked;
        final normalWageFormula =
            normalHoursWorked > 0 ? '$hs × ${_fmtH(normalHoursWorked)}h' : '';

        final overtimeResult = _calculateMonthlyOvertime(
          workDayType: workDayType,
          totalHours: totalHours,
          hourlySalary: effectiveOtBase,
          normalHours: normalHours,
          lateNightHours: lateNightHours,
          record: record,
          date: date,
          jobId: jobId,
          jobName: jobName,
          applyFixedOvertime: false,
        );

        return {
          'normalWage': normalWage,
          'normalWageFormula': normalWageFormula,
          'overtimeWage': overtimeResult['overtimeWage'] ?? 0.0,
          'overtimeWageFormula': overtimeResult['overtimeWageFormula'] ?? '',
          'lateNightWage': overtimeResult['lateNightWage'] ?? 0.0,
        };
      },
    );
  }

  // === 规则说明 ===

  @override
  String getHourlyOvertimeRuleDescription(
    BuildContext context,
    int workDayType, {
    String? jobId,
    String? jobName,
  }) {
    final rates = _ratesForJob(jobId: jobId, jobName: jobName);
    switch (workDayType) {
      case WorkDayTypeConstants.scheduledOff:
        return KoLabels.formulaScheduledOff(rates);
      case WorkDayTypeConstants.publicHoliday:
        return KoLabels.formulaHoliday(rates);
      case WorkDayTypeConstants.mandatoryOff:
        return KoLabels.formulaMandatoryOff(rates);
      case WorkDayTypeConstants.normalDay:
      default:
        return KoLabels.formulaWeekday(rates);
    }
  }

  @override
  String getMonthlyOvertimeRuleDescription(
    BuildContext context,
    int workDayType, {
    bool isEmergency = false,
  }) {
    switch (workDayType) {
      case WorkDayTypeConstants.scheduledOff:
        return KoLabels.formulaScheduledOff(_rates);
      case WorkDayTypeConstants.publicHoliday:
        return KoLabels.formulaHoliday(_rates);
      case WorkDayTypeConstants.mandatoryOff:
        return KoLabels.formulaMandatoryOff(_rates);
      default:
        return KoLabels.formulaWeekday(_rates);
    }
  }

  // === 加班总览 ===

  double _overviewOvertimeHours(WorkRecord r) =>
      (r.overtimeDuration ?? 0) / 60.0;

  double _overviewTotalHours(WorkRecord r) {
    final durH = r.duration / 60.0;
    final otH = _overviewOvertimeHours(r);
    if (durH <= 0 && otH <= 0) return 0.0;

    if (r.workDayType == WorkDayTypeConstants.normalDay) {
      if (durH > otH && durH > 0) return durH;
      final normalH = getRequiredHours(
        workDayType: WorkDayTypeConstants.normalDay,
        hours: r.requiredHours != null
            ? r.requiredHours! / 60.0
            : null,
      );
      return normalH + otH;
    }
    return durH > 0 ? durH : otH;
  }

  double _normalHoursForRecord(WorkRecord r) {
    final type = r.workDayType ?? WorkDayTypeConstants.normalDay;
    return getRequiredHours(
      workDayType: type,
      hours: r.requiredHours != null ? r.requiredHours! / 60.0 : null,
    );
  }

  /// 无 overtimeDuration 时，按 duration 重算 general / extension（旧记录兜底）。
  ({
    double generalHours,
    double extensionHours,
  }) _overviewBreakdownFromDuration(WorkRecord r) {
    final type = r.workDayType ?? WorkDayTypeConstants.normalDay;
    final totalH = _overviewTotalHours(r);

    if (type == WorkDayTypeConstants.normalDay) {
      final breakdown = _weekdayHourBreakdown(
        totalHours: totalH,
        normalHours: _normalHoursForRecord(r),
        effectiveDate: r.date,
        record: r,
      );
      return (
        generalHours: breakdown.generalOvertimeHours,
        extensionHours: breakdown.statutoryOvertimeHours,
      );
    }

    if (type == WorkDayTypeConstants.scheduledOff) {
      final weekUsedBefore = _weeklyHoursUsed(r.date, r);
      final poolRemaining =
          (_standardHoursPerWeek - weekUsedBefore).clamp(0.0, double.infinity);
      final generalH = min(totalH, min(standardHoursPerDay, poolRemaining));
      return (
        generalHours: generalH,
        extensionHours: (totalH - generalH).clamp(0.0, double.infinity),
      );
    }

    return (generalHours: 0.0, extensionHours: 0.0);
  }

  /// 按已入库 [overtimeWage] 拆分收入（固定연장已在录入时扣减，不再用公式重估）。
  ({
    double incomeA,
    double incomeB,
  }) _splitStoredOvertimeIncome({
    required double otIncome,
    required double hoursA,
    required double hoursB,
    required double rateA,
    required double rateB,
    required double hourly,
  }) {
    if (otIncome <= 0 || hoursA + hoursB <= 0) {
      return (incomeA: 0.0, incomeB: 0.0);
    }
    var incomeA = hourly > 0 ? hoursA * hourly * rateA : 0.0;
    if (hoursB <= 0) {
      incomeA = otIncome;
    } else {
      incomeA = min(incomeA, otIncome);
    }
    final incomeB = (otIncome - incomeA).clamp(0.0, double.infinity);
    return (incomeA: incomeA, incomeB: incomeB);
  }

  ({
    double generalHours,
    double generalIncome,
    double extensionHours,
    double extensionIncome,
    double holidayWithinHours,
    double holidayWithinIncome,
    double holidayOverHours,
    double holidayOverIncome,
  }) _overviewBreakdown(WorkRecord r) {
    final lnI = r.lateNightWage ?? _calcLateNightIncome(r);
    final otIncome = ((r.overtimeWage ?? 0.0) - lnI).clamp(0.0, double.infinity);
    final hourly = r.overtimeHourlyWage ?? r.hourlyWage ?? 0.0;

    final type = r.workDayType ?? WorkDayTypeConstants.normalDay;

    if (type == WorkDayTypeConstants.publicHoliday ||
        type == WorkDayTypeConstants.mandatoryOff) {
      final totalH = _overviewTotalHours(r);
      final within8 = min(totalH, standardHoursPerDay);
      final over8 =
          (totalH - standardHoursPerDay).clamp(0.0, double.infinity);
      final holidayIncome = _splitStoredOvertimeIncome(
        otIncome: otIncome,
        hoursA: within8,
        hoursB: over8,
        rateA: _rates.holidayWithin8h,
        rateB: _rates.holidayOver8h,
        hourly: hourly,
      );
      final withinI = holidayIncome.incomeA;
      final overI = holidayIncome.incomeB;
      return (
        generalHours: 0.0,
        generalIncome: 0.0,
        extensionHours: 0.0,
        extensionIncome: 0.0,
        holidayWithinHours: within8,
        holidayWithinIncome: withinI,
        holidayOverHours: over8,
        holidayOverIncome: overI,
      );
    }

    final totalH = _overviewTotalHours(r);
    double generalH;
    double extensionH;

    final otH = _overviewOvertimeHours(r);
    if (otH > 0 &&
        (type == WorkDayTypeConstants.normalDay ||
            type == WorkDayTypeConstants.scheduledOff)) {
      generalH = _generalOvertimeHoursWithinStoredOt(r);
      extensionH = (otH - generalH).clamp(0.0, double.infinity);
    } else if (type == WorkDayTypeConstants.normalDay) {
      final breakdown = _overviewBreakdownFromDuration(r);
      generalH = breakdown.generalHours;
      extensionH = breakdown.extensionHours;
    } else if (type == WorkDayTypeConstants.scheduledOff) {
      final weekUsedBefore = _weeklyHoursUsed(r.date, r);
      final poolRemaining =
          (_standardHoursPerWeek - weekUsedBefore).clamp(0.0, double.infinity);
      generalH = min(totalH, min(standardHoursPerDay, poolRemaining));
      extensionH = (totalH - generalH).clamp(0.0, double.infinity);
    } else {
      return (
        generalHours: 0.0,
        generalIncome: 0.0,
        extensionHours: 0.0,
        extensionIncome: 0.0,
        holidayWithinHours: 0.0,
        holidayWithinIncome: 0.0,
        holidayOverHours: 0.0,
        holidayOverIncome: 0.0,
      );
    }

    final weekdayIncome = _splitStoredOvertimeIncome(
      otIncome: otIncome,
      hoursA: generalH,
      hoursB: extensionH,
      rateA: _rates.generalOvertime,
      rateB: _rates.overtimeRate,
      hourly: hourly,
    );
    final generalI = weekdayIncome.incomeA;
    final extensionI = weekdayIncome.incomeB;

    return (
      generalHours: generalH,
      generalIncome: generalI,
      extensionHours: extensionH,
      extensionIncome: extensionI,
      holidayWithinHours: 0.0,
      holidayWithinIncome: 0.0,
      holidayOverHours: 0.0,
      holidayOverIncome: 0.0,
    );
  }

  @override
  List<OvertimeOverviewRow> buildOvertimeOverview(
    BuildContext context, {
    required List<WorkRecord> records,
    required int systemType,
  }) {
    final general = _MutableRow();
    final extended = _MutableRow();
    final holidayWithin = _MutableRow();
    final holidayOver = _MutableRow();
    final nightWork = _MutableRow();

    final periodIds = records.map((r) => r.id).toSet();
    final sorted = records.where((r) => r.isDeleted == 0).toList()
      ..sort(_recordChronologicalOrder);
    final monthFixedUsed = <String, double>{};

    for (final r in sorted) {
      if (r.leaveType != null && (r.leaveDuration ?? 0) > 0) continue;

      _withJobRates(
        record: r,
        fn: () {
          final lnH = (r.lateNightDuration ?? 0) / 60.0;
          final lnI = r.lateNightWage ?? _calcLateNightIncome(r);
          if (lnH > 0 || lnI > 0) nightWork.add(lnH, lnI);

          final b = _overviewBreakdown(r);
          if (b.generalHours > 0 || b.generalIncome > 0) {
            general.add(b.generalHours, b.generalIncome);
          }

          final type = r.workDayType ?? WorkDayTypeConstants.normalDay;
          if (type == WorkDayTypeConstants.publicHoliday ||
              type == WorkDayTypeConstants.mandatoryOff) {
            if (b.holidayWithinHours > 0 || b.holidayWithinIncome > 0) {
              holidayWithin.add(b.holidayWithinHours, b.holidayWithinIncome);
            }
            if (b.holidayOverHours > 0 || b.holidayOverIncome > 0) {
              holidayOver.add(b.holidayOverHours, b.holidayOverIncome);
            }
            return;
          }

          if (b.extensionHours <= 0 && b.extensionIncome <= 0) return;

          final jobKey = (r.jobId != null && r.jobId!.trim().isNotEmpty)
              ? r.jobId!.trim()
              : (r.jobname ?? '');
          final monthKey = '${r.date.year}-${r.date.month}-$jobKey';

          monthFixedUsed.putIfAbsent(
            monthKey,
            () => _monthlyExtensionUsedExcludingPeriod(
              r.date.year,
              r.date.month,
              periodIds,
              jobId: r.jobId,
              jobName: r.jobname,
            ),
          );

          final extensionH = b.extensionHours;
          final fixedConfig = _fixedOvertimeSnapshotOnly(r);
          var hoursNoPay = 0.0;
          if (fixedConfig.isActive) {
            final fixedRemaining =
                (fixedConfig.hours - monthFixedUsed[monthKey]!)
                    .clamp(0.0, double.infinity);
            hoursNoPay = min(extensionH, fixedRemaining);
            monthFixedUsed[monthKey] = monthFixedUsed[monthKey]! + hoursNoPay;
          }

          final hoursPayable = extensionH - hoursNoPay;
          if (hoursNoPay > 0) {
            extended.add(hoursNoPay, 0.0);
          }
          if (hoursPayable > 0) {
            extended.add(hoursPayable, b.extensionIncome);
          } else if (b.extensionIncome > 0 && hoursNoPay <= 0) {
            extended.add(0, b.extensionIncome);
          }
        },
      );
    }

    final fixedSnapshot = KoWorkRecordSalarySnapshot.resolveFixedOvertime(
      sorted,
      settingsFallback: _fixedOvertime,
    );

    return <OvertimeOverviewRow>[
      if (fixedSnapshot.hours > 0 && fixedSnapshot.pay > 0)
        OvertimeOverviewRow(
          label: KoLabels.fixedOvertimeAllowance,
          hours: fixedSnapshot.hours,
          income: fixedSnapshot.pay,
        ),
      OvertimeOverviewRow(
        label: KoLabels.overtimeGeneralOvertime,
        hours: general.hours,
        income: general.income,
      ),
      OvertimeOverviewRow(
        label: KoLabels.overtimeExtended,
        hours: extended.hours,
        income: extended.income,
      ),
      OvertimeOverviewRow(
        label: KoLabels.overtimeHolidayWithin8h,
        hours: holidayWithin.hours,
        income: holidayWithin.income,
      ),
      OvertimeOverviewRow(
        label: KoLabels.overtimeHolidayOver8h,
        hours: holidayOver.hours,
        income: holidayOver.income,
      ),
      OvertimeOverviewRow(
        label: KoLabels.overtimeNightWork,
        hours: nightWork.hours,
        income: nightWork.income,
      ),
    ].where((r) => r.hours > 0 || r.income > 0).toList();
  }

  double _calcLateNightIncome(WorkRecord r) {
    final lnDuration = r.lateNightDuration;
    if (lnDuration == null || lnDuration <= 0) return 0.0;
    final hourly = r.overtimeHourlyWage ?? r.hourlyWage ?? 0.0;
    if (hourly <= 0) return 0.0;
    return hourly * (lnDuration / 60.0) * _rates.nightWork;
  }

  // === 默认薪资项 ===

  @override
  List<Map<String, dynamic>> get defaultDeductionItems =>
      KoDefaultSalaryItems.defaultDeductionItems
          .map((item) => Map<String, dynamic>.from(item))
          .toList();

  @override
  List<Map<String, dynamic>> get defaultAllowanceItems =>
      KoDefaultSalaryItems.defaultAllowanceItems
          .map((item) => Map<String, dynamic>.from(item))
          .toList();

  // === 辅助 ===

  @override
  List<OvertimeOverviewRow> buildThresholdOvertimeOverview(
    ThresholdCycleStats stats,
  ) {
    final koStats = stats as KoMonthlyThresholdCycleStats;
    return <OvertimeOverviewRow>[
      if (koStats.fixedOvertimeHours > 0 && koStats.fixedOvertimePay > 0)
        OvertimeOverviewRow(
          label: KoLabels.fixedOvertimeAllowance,
          hours: koStats.fixedOvertimeHours,
          income: koStats.fixedOvertimePay,
        ),
      OvertimeOverviewRow(
        label: KoLabels.overtimeExtended,
        hours: koStats.bExtendedHours,
        income: koStats.bExtendedPay,
      ),
      OvertimeOverviewRow(
        label: KoLabels.overtimeHolidayWithin8h,
        hours: koStats.bHolidayWithin8hHours,
        income: koStats.bHolidayWithin8hPay,
      ),
      OvertimeOverviewRow(
        label: KoLabels.overtimeHolidayOver8h,
        hours: koStats.bHolidayOver8hHours,
        income: koStats.bHolidayOver8hPay,
      ),
      OvertimeOverviewRow(
        label: KoLabels.overtimeNightWork,
        hours: koStats.bNightHours,
        income: koStats.bNightPay,
      ),
    ].where((r) => r.hours > 0 || r.income > 0).toList();
  }

  @override
  Widget buildThresholdStatisticsCard(
    BuildContext context, {
    required ThresholdCycleStats stats,
    required List<OvertimeOverviewRow> overviewRows,
  }) {
    return KoThresholdDetailCard(
      stats: stats as KoMonthlyThresholdCycleStats,
      overviewRows: overviewRows,
    );
  }

  @override
  ThresholdCycleStats calculateThresholdCycleStats({
    required List<WorkRecord> periodRecords,
    required Map<String, dynamic> salaryConfig,
  }) {
    final stats = KoMonthlyThresholdHelper.calculateCycleStats(
      periodRecords: periodRecords,
      salaryConfig: salaryConfig,
    );
    if (stats.fixedOvertimePay > 0) return stats;
    if (!_fixedOvertime.isActive) return stats;
    return stats.copyWith(
      fixedOvertimePay: _fixedOvertime.payAmount,
      fixedOvertimeHours: _fixedOvertime.hours,
    );
  }

  @override
  double displayCycleOvertimeIncome({
    required List<WorkRecord> periodRecords,
    required int systemType,
    required double premiumOvertimeIncome,
  }) =>
      KoWorkRecordSalarySnapshot.displayOvertimeIncome(
        periodRecords: periodRecords,
        systemType: systemType,
        premiumOvertimeIncome: premiumOvertimeIncome,
        settingsFallback: _fixedOvertime,
      );

  @override
  Future<double> displayCycleOvertimeIncomeAsync({
    required List<WorkRecord> periodRecords,
    required int systemType,
    required double premiumOvertimeIncome,
  }) =>
      KoWorkRecordSalarySnapshot.displayOvertimeIncomeForCycle(
        periodRecords: periodRecords,
        systemType: systemType,
        premiumOvertimeIncome: premiumOvertimeIncome,
      );

  @override
  Future<void> stampSalarySnapshotOnRecord(WorkRecord record) async {
    await KoWorkRecordSalarySnapshot.stampFixedOvertimeFromPrefs(record);
  }

  @override
  Future<void> showThresholdDayDetailForDate({
    required BuildContext context,
    required PrefHelper prefHelper,
    required DateTime date,
    required List<WorkRecord> sourceRecords,
    required Future<void> Function() onDataChanged,
  }) =>
      KoMonthlyThresholdDayDetailHelper.showForDate(
        context: context,
        prefHelper: prefHelper,
        date: date,
        sourceRecords: sourceRecords,
        onDataChanged: onDataChanged,
      );

  @override
  String getWorkSystemDescription(BuildContext context, int workSystemType) {
    final l10n = AppLocalizations.of(context)!;
    switch (workSystemType) {
      case WorkSystemConstants.monthlySalaryOvertimeOnly:
        return l10n.workSystemDescription0Ko;
      case WorkSystemConstants.fullTimeRecord:
        return l10n.workSystemDescription2Ko;
      case WorkSystemConstants.hourlyWage:
        return l10n.workSystemDescription1Ko;
      case WorkSystemConstants.monthlyThresholdOvertime:
        return l10n.workSystemDescription3Ko;
      default:
        return l10n.workSystemDescription0Ko;
    }
  }

  String _fmtH(double h) =>
      h % 1 == 0 ? h.toInt().toString() : h.toStringAsFixed(1);

  String _wageFormulaPart(
          String hourlySalaryFormatted, double hours, double rate) =>
      '$hourlySalaryFormatted × ${_fmtH(hours)}h × $rate';
}

class _MutableRow {
  double hours = 0;
  double income = 0;

  void add(double h, double i) {
    hours += h;
    income += i;
  }
}
