import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';

import 'package:flutter_note_app/models/work_record.dart';

import '../region_module.dart';
import '../overtime_overview_row.dart';
import '../../utils/work_records_cache.dart';
import 'work_record_salary_snapshot.dart';
import '../../utils/holiday_calendar_helper.dart';
import '../../utils/work_day_type_constants.dart';
import '../../utils/work_system_constants.dart';
import '../../db/pref_helper.dart';
import '../threshold_cycle_stats.dart';
import '../../utils/salary_config.dart';
import '../../utils/money_format_helper.dart';
import 'jp_fixed_overtime_config.dart';
import 'jp_default_salary_items.dart';
import 'jp_labels.dart';
import 'jp_monthly_threshold_day_detail_helper.dart';
import 'jp_monthly_threshold_helper.dart';
import 'jp_threshold_detail_card.dart';
import 'jp_job_overtime_rates_editor.dart';
import 'jp_overtime_rates.dart';
import 'salary_settings_page_jp.dart';
import 'salary_common_section_jp.dart';

class JpRegionModule extends RegionModule {
  final HolidayCalendarHelper _jpHolidays =
      HolidayCalendarHelper(assetPath: HolidayAssets.jp);

  /// 月薪加班制用的全局费率。
  JpOvertimeRates _globalRates = const JpOvertimeRates();
  /// 时薪计算时临时覆盖为该工作费率。
  JpOvertimeRates? _ratesOverride;
  final Map<String, JpOvertimeRates> _jobRatesById = {};
  final Map<String, JpOvertimeRates> _jobRatesByName = {};

  JpOvertimeRates get _rates => _ratesOverride ?? _globalRates;
  JpFixedOvertimeConfig _fixedOvertime = const JpFixedOvertimeConfig();

  // === 基础信息 ===

  static const _moneyFormatPolicy = MoneyFormatPolicy(
    locale: 'ja_JP',
    currencyCode: 'JPY',
    currencySymbol: '¥',
    fractionDigits: 0,
  );

  @override
  MoneyFormatPolicy get moneyFormatPolicy => _moneyFormatPolicy;

  @override
  bool isHoliday(DateTime date) => _jpHolidays.isHoliday(date);

  // === 日类型定义（日本法律术语）===

  @override
  List<WorkDayTypeDef> get workDayTypeDefs => const [
        WorkDayTypeDef(
          value: WorkDayTypeConstants.normalDay,
          label: '平日',
          overtimeLabel: '時間外労働',
          helpText: '通常の勤務日',
        ),
        WorkDayTypeDef(
          value: WorkDayTypeConstants.scheduledOff,
          label: '所定休日',
          overtimeLabel: '所定休日労働',
          helpText: '就業規則などで会社が定めた休日',
        ),
        WorkDayTypeDef(
          value: WorkDayTypeConstants.publicHoliday,
          label: '祝日',
          overtimeLabel: '祝日労働',
          helpText: '国民の祝日など',
          isWeeklyAssignable: false,
        ),
        WorkDayTypeDef(
          value: WorkDayTypeConstants.mandatoryOff,
          label: '法定休日',
          overtimeLabel: '法定休日労働',
          helpText: '法律上の週1回の休日（多くは日曜）',
        ),
      ];

  // === 工作日类型检测 ===

  @override
  Future<int> detectWorkDayType(
      DateTime date, Map<String, dynamic> salaryConfig) async {
    if (_jpHolidays.isHoliday(date)) {
      return WorkDayTypeConstants.publicHoliday;
    }
    final weekdayTypeMap =
        SalaryConfig.getWeekdayTypeMap(salaryConfig, defaultWeekdayTypeMap);
    return weekdayTypeMap[date.weekday] ?? WorkDayTypeConstants.normalDay;
  }

  /// 默认：月～金 = 平日，土 = 所定休日，日 = 法定休日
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

  @override
  List<int> get supportedWorkSystemTypes => const [
        WorkSystemConstants.monthlySalaryOvertimeOnly,
        WorkSystemConstants.fullTimeRecord,
        WorkSystemConstants.hourlyWage,
        WorkSystemConstants.monthlyThresholdOvertime,
      ];

  /// JP 労基法：未満6h不扣，6h以上未満8h扣45min，8h以上扣60min
  @override
  int calculateBreakMinutes(int totalMinutes) {
    if (totalMinutes >= 480) return 60;
    if (totalMinutes >= 360) return 45;
    return 0;
  }

  @override
  bool get supportsEmergencyAttendance => false;

  @override
  bool get supportsLateNightOvertime => true;

  @override
  String get lateNightWorkFieldLabel => JpLabels.lateNightWorkField;

  // === 薪资设置页 ===

  @override
  Widget buildSalarySettingsPage({
    bool isNewJob = false,
    bool showOvertimeRates = true,
  }) =>
      JpSalarySettingsPage(
        isNewJob: isNewJob,
        showOvertimeRates: showOvertimeRates,
      );

  @override
  Widget buildSalaryCommonSection(BuildContext context) =>
      const JpSalaryCommonSection();

  @override
  Map<String, dynamic> defaultJobOvertimeRatesFields() =>
      JpOvertimeRates.legalDefaults.toJobFields();

  @override
  Widget? buildJobOvertimeRatesEditor({
    required Map<String, dynamic> jobRatesFields,
    required ValueChanged<Map<String, dynamic>> onChanged,
  }) {
    final rates = JpOvertimeRates.fromJobMap(
      jobRatesFields,
      fallback: JpOvertimeRates.legalDefaults,
    );
    return JpJobOvertimeRatesEditor(
      rates: rates,
      onChanged: (next) => onChanged(next.toJobFields()),
    );
  }

  @override
  Future<({List<Map<String, dynamic>> jobs, bool changed})>
      ensureJobOvertimeRates(List<Map<String, dynamic>> jobs) async {
    final global = await JpOvertimeRates.load();
    var changed = false;
    final out = <Map<String, dynamic>>[];
    for (final job in jobs) {
      final copy = Map<String, dynamic>.from(job);
      if (JpOvertimeRates.fromMap(copy) == null) {
        copy.addAll(global.toJobFields());
        changed = true;
      }
      out.add(copy);
    }
    return (jobs: out, changed: changed);
  }

  // === 初始化（加载假日数据 + 加班倍率）===

  @override
  Future<void> initialize() async {
    await _jpHolidays.initialize();
    await refreshRuntimeSettings();
  }

  @override
  Future<void> refreshRuntimeSettings() async {
    _globalRates = await JpOvertimeRates.load();
    _fixedOvertime = await JpFixedOvertimeConfig.load();
    await _reloadJobRatesCache();
  }

  @override
  Future<void> onCountryLeaving() async {
    await JpOvertimeRates.clearPersisted();
    await JpFixedOvertimeConfig.clearPersisted();
  }

  Future<void> _reloadJobRatesCache() async {
    final jobs = await PrefHelper().getHourlyWageJobs();
    _jobRatesById.clear();
    _jobRatesByName.clear();
    for (final job in jobs) {
      final rates =
          JpOvertimeRates.fromJobMap(job, fallback: _globalRates);
      final id = (job['id'] as String?)?.trim();
      final name = (job['name'] as String?)?.trim();
      if (id != null && id.isNotEmpty) _jobRatesById[id] = rates;
      if (name != null && name.isNotEmpty) _jobRatesByName[name] = rates;
    }
  }

  JpOvertimeRates _ratesForJob({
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

  // === 薪资计算 ===

  /// 周池 / 月60h 池均按同一时薪工作累计（优先 jobId，否则 jobname）。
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

  double _weeklyNormalHoursUsed(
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
      if (r.workDayType == WorkDayTypeConstants.mandatoryOff) continue;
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
      double hours;
      if (r.workDayType == WorkDayTypeConstants.normalDay) {
        final durH = r.duration / 60.0;
        final otH = (r.overtimeDuration ?? 0) / 60.0;
        if (durH == 0 && otH == 0) continue;
        hours = (durH > otH && durH > 0) ? durH : 8.0;
      } else {
        hours = r.duration / 60.0;
      }
      if (r.id == record?.id) continue;
      used += hours;
    }
    return used;
  }

  /// 月60h累計：与 [buildOvertimeOverview] 一致，记加班（mode-0）等一律用
  /// [WorkRecord.overtimeDuration]，不用 duration。
  double _monthlyOvertimeHoursUsed(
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
      if (r.workDayType == WorkDayTypeConstants.mandatoryOff) continue;
      if (r.leaveType != null && (r.leaveDuration ?? 0) > 0) continue;
      if (!_isSameJobScope(
        scopeJobId: scope.jobId,
        scopeJobName: scope.jobName,
        r: r,
      )) {
        continue;
      }
      if (r.id == record?.id) continue; // 編集中レコードは除外、新規計算で再加算
      used += _statutoryOtHoursForMonthlyPool(r);
    }
    return used;
  }

  /// 法定外残業の割増賃金：固定残業時間内は月60h累計に含めるが割増なし。
  ({
    double hoursAt125,
    double hoursAt150,
    double pay125,
    double pay150,
  }) _calcStatutoryOvertimePay({
    required double statutoryOvertimeHours,
    required double hourlySalary,
    required DateTime effectiveDate,
    required WorkRecord? record,
    String? jobId,
    String? jobName,
    bool applyFixedOvertime = true,
  }) {
    if (statutoryOvertimeHours <= 0) {
      return (
        hoursAt125: 0.0,
        hoursAt150: 0.0,
        pay125: 0.0,
        pay150: 0.0,
      );
    }

    final usedInPoolBefore = _monthlyOvertimeHoursUsed(
      effectiveDate,
      record,
      jobId: jobId,
      jobName: jobName,
    );
    final fixedOvertime = _fixedOvertimeForRecord(record);
    var hoursNoPay = 0.0;
    if (applyFixedOvertime && fixedOvertime.isActive) {
      final fixedRemaining =
          (fixedOvertime.hours - usedInPoolBefore).clamp(0.0, double.infinity);
      hoursNoPay = min(statutoryOvertimeHours, fixedRemaining);
    }

    final hoursPayable = statutoryOvertimeHours - hoursNoPay;
    final remainingTo60h =
        (60.0 - usedInPoolBefore - hoursNoPay).clamp(0.0, double.infinity);
    final hoursAt125 = min(hoursPayable, remainingTo60h);
    final hoursAt150 =
        (hoursPayable - hoursAt125).clamp(0.0, double.infinity);

    final pay125 = hourlySalary * hoursAt125 * _rates.weekdayUnder60h;
    final pay150 = hourlySalary * hoursAt150 * _rates.weekdayOver60h;

    return (
      hoursAt125: hoursAt125,
      hoursAt150: hoursAt150,
      pay125: pay125,
      pay150: pay150,
    );
  }

  JpFixedOvertimeConfig _fixedOvertimeForRecord(WorkRecord? record) {
    if (record != null && (record.fixedOvertimeHours ?? 0) > 0) {
      return JpFixedOvertimeConfig(
        enabled: true,
        payAmount: record.fixedOvertimePay ?? 0,
        hours: record.fixedOvertimeHours!,
      );
    }
    return _fixedOvertime;
  }

  /// 统计明细：仅认记录快照，不用 prefs 对无快照旧记录套固定配额。
  JpFixedOvertimeConfig _fixedOvertimeSnapshotOnly(WorkRecord r) {
    if ((r.fixedOvertimeHours ?? 0) > 0) {
      return JpFixedOvertimeConfig(
        enabled: true,
        payAmount: r.fixedOvertimePay ?? 0,
        hours: r.fixedOvertimeHours!,
      );
    }
    return const JpFixedOvertimeConfig();
  }

  JpFixedOvertimeConfig _fixedOvertimeForMonthRecords(
    List<WorkRecord> monthRecords,
  ) {
    final snapshot = WorkRecordSalarySnapshot.resolveFixedOvertime(
      monthRecords.where((r) => r.isDeleted == 0).toList(),
      settingsFallback: _fixedOvertime,
    );
    if (snapshot.hours > 0) {
      return JpFixedOvertimeConfig(
        enabled: true,
        payAmount: snapshot.pay,
        hours: snapshot.hours,
      );
    }
    return _fixedOvertime;
  }

  /// 法定内残業时数：平日/所定休日/祝日；总览时数基于 overtimeDuration。
  double _withinStatutoryHoursForRecord(WorkRecord r) {
    final otH = _overviewOvertimeHours(r);
    if (otH <= 0) return 0.0;

    if (r.workDayType == WorkDayTypeConstants.normalDay) {
      final normalH =
          (r.requiredHours ?? (standardHoursPerDay * 60).round()) / 60.0;
      final cap = (standardHoursPerDay - normalH).clamp(0.0, double.infinity);
      return min(otH, cap);
    }

    if (r.workDayType == WorkDayTypeConstants.scheduledOff ||
        r.workDayType == WorkDayTypeConstants.publicHoliday) {
      final weeklyPool = _rates.flexibleSpecialIndustry ? 44.0 : 40.0;
      final poolRemaining =
          (weeklyPool - _weeklyNormalHoursUsed(r.date, r)).clamp(0.0, double.infinity);
      return min(otH, min(poolRemaining, standardHoursPerDay));
    }

    return 0.0;
  }

  /// 记加班 / 总工时等：加班时数一律读 [WorkRecord.overtimeDuration]（分钟），
  /// 不用 duration（记加班 mode-0 无打卡时 duration 仅等于 OT 分钟，不能当总工时）。
  double _overviewOvertimeHours(WorkRecord r) =>
      (r.overtimeDuration ?? 0) / 60.0;

  /// 单条记录拆分：与旧 RecordCycleStatsHelper + computeWithinStatutory 对齐。
  ({
    double wsHours,
    double wsIncome,
    double statutoryOtHours,
    double statutoryOtIncome,
    double lateNightHours,
    double lateNightIncome,
  }) _overviewBreakdown(WorkRecord r) {
    final otIncome = r.overtimeWage ?? 0.0;
    final otH = _overviewOvertimeHours(r);
    final lnH = (r.lateNightDuration ?? 0) / 60.0;
    final lnI = _lateNightIncome(r);
    final hourly = r.overtimeHourlyWage ?? r.hourlyWage ?? 0.0;

    final wsH = _withinStatutoryHoursForRecord(r);
    var wsI = 0.0;
    if (wsH > 0 && hourly > 0) {
      wsI = wsH * hourly * _rates.withinStatutoryDaily;
    }

    final statutoryOtH = (otH - wsH).clamp(0.0, double.infinity);
    if (otIncome > 0) {
      final remainingAfterLn = (otIncome - lnI).clamp(0.0, double.infinity);
      if (statutoryOtH <= 0) {
        wsI = remainingAfterLn;
      } else {
        wsI = min(wsI, remainingAfterLn);
      }
    }
    final statutoryOtI =
        (otIncome - wsI - lnI).clamp(0.0, double.infinity);

    return (
      wsHours: wsH,
      wsIncome: wsI,
      statutoryOtHours: statutoryOtH,
      statutoryOtIncome: statutoryOtI,
      lateNightHours: lnH,
      lateNightIncome: lnI,
    );
  }

  double _lateNightIncome(WorkRecord r) {
    if (r.lateNightWage != null) return r.lateNightWage!;
    final lnDuration = r.lateNightDuration;
    if (lnDuration == null || lnDuration <= 0) return 0.0;
    final hourly = r.overtimeHourlyWage ?? r.hourlyWage ?? 0.0;
    if (hourly <= 0) return 0.0;
    return hourly * (lnDuration / 60.0) * _rates.lateNight;
  }

  /// 计入月 60h 池的法定外时数（法定休日除外；所定休日/祝日计入 ②/③）。
  double _statutoryOtHoursForMonthlyPool(WorkRecord r) {
    if (r.workDayType == WorkDayTypeConstants.mandatoryOff) return 0.0;
    if (r.workDayType == WorkDayTypeConstants.normalDay ||
        r.workDayType == WorkDayTypeConstants.scheduledOff ||
        r.workDayType == WorkDayTypeConstants.publicHoliday) {
      return _overviewBreakdown(r).statutoryOtHours;
    }
    return 0.0;
  }

  double _monthlyStatutoryOtUsedExcludingMonth(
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
      if (r.workDayType == WorkDayTypeConstants.mandatoryOff) continue;
      if (r.leaveType != null && (r.leaveDuration ?? 0) > 0) continue;
      if (!_isSameJobScope(
        scopeJobId: jobId,
        scopeJobName: jobName,
        r: r,
      )) {
        continue;
      }
      used += _statutoryOtHoursForMonthlyPool(r);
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

  double _mandatoryOffHours(WorkRecord r) =>
      ((r.overtimeDuration ?? r.duration) / 60.0);

  @override
  List<OvertimeOverviewRow> buildOvertimeOverview(
    BuildContext context, {
    required List<WorkRecord> records,
    required int systemType,
  }) {
    final within = _MutableRow();
    final under60 = _MutableRow();
    final over60 = _MutableRow();
    final mandatoryOff = _MutableRow();
    final lateNight = _MutableRow();

    final periodIds = records.map((r) => r.id).toSet();
    final sorted = records.where((r) => r.isDeleted == 0).toList()
      ..sort(_recordChronologicalOrder);

    final monthPoolUsed = <String, double>{};
    final monthFixedUsed = <String, double>{};

    for (final r in sorted) {
      _withJobRates(
        record: r,
        fn: () {
          final type = r.workDayType ?? WorkDayTypeConstants.normalDay;

          final lnH = (r.lateNightDuration ?? 0) / 60.0;
          final lnI = _lateNightIncome(r);
          if (lnH > 0 || lnI > 0) lateNight.add(lnH, lnI);

          // 法定休日：仅计入 ④，不进 ①/②/③
          if (type == WorkDayTypeConstants.mandatoryOff) {
            final h = _mandatoryOffHours(r);
            final income =
                ((r.overtimeWage ?? 0.0) - lnI).clamp(0.0, double.infinity);
            if (h > 0 || income > 0) mandatoryOff.add(h, income);
            return;
          }

          // 平日 / 所定休日 / 祝日 → ① 法定内 + ②/③ 法定外（所定休日无法定休日行）
          if (type != WorkDayTypeConstants.normalDay &&
              type != WorkDayTypeConstants.scheduledOff &&
              type != WorkDayTypeConstants.publicHoliday) {
            return;
          }

          final b = _overviewBreakdown(r);
          if (b.wsHours <= 0 &&
              b.wsIncome <= 0 &&
              b.statutoryOtHours <= 0 &&
              b.statutoryOtIncome <= 0) {
            return;
          }

          if (b.wsHours > 0 || b.wsIncome > 0) {
            within.add(b.wsHours, b.wsIncome);
          }

          if (b.statutoryOtHours <= 0 && b.statutoryOtIncome <= 0) return;

          // 时薪新记录必有 jobId；月薪无 jobId，用 jobname。
          final jobKey = (r.jobId != null && r.jobId!.trim().isNotEmpty)
              ? r.jobId!.trim()
              : (r.jobname ?? '');
          final monthKey = '${r.date.year}-${r.date.month}-$jobKey';

          monthPoolUsed.putIfAbsent(
            monthKey,
            () => _monthlyStatutoryOtUsedExcludingMonth(
              r.date.year,
              r.date.month,
              periodIds,
              jobId: r.jobId,
              jobName: r.jobname,
            ),
          );
          monthFixedUsed.putIfAbsent(monthKey, () => 0.0);

          final statutoryOtH = b.statutoryOtHours;
          final fixedConfig = _fixedOvertimeSnapshotOnly(r);
          var hoursNoPay = 0.0;
          if (fixedConfig.isActive) {
            final fixedRemaining =
                (fixedConfig.hours - monthFixedUsed[monthKey]!)
                    .clamp(0.0, double.infinity);
            hoursNoPay = min(statutoryOtH, fixedRemaining);
            monthFixedUsed[monthKey] = monthFixedUsed[monthKey]! + hoursNoPay;
          }

          final hoursPayable = statutoryOtH - hoursNoPay;
          final remaining60 = (60.0 - monthPoolUsed[monthKey]! - hoursNoPay)
              .clamp(0.0, double.infinity);
          final hUnder = min(hoursPayable, remaining60);
          final hOver = hoursPayable - hUnder;
          monthPoolUsed[monthKey] = monthPoolUsed[monthKey]! + statutoryOtH;

          if (statutoryOtH > 0) {
            if (hoursNoPay > 0) {
              under60.add(hoursNoPay, 0.0);
            }
            if (hoursPayable > 0) {
              final payableIncome = b.statutoryOtIncome;
              final iUnder = payableIncome * (hUnder / hoursPayable);
              final iOver = payableIncome * (hOver / hoursPayable);
              if (hUnder > 0 || iUnder > 0) under60.add(hUnder, iUnder);
              if (hOver > 0 || iOver > 0) over60.add(hOver, iOver);
            } else if (b.statutoryOtIncome > 0) {
              under60.add(0, b.statutoryOtIncome);
            }
          } else if (b.statutoryOtIncome > 0) {
            under60.add(0, b.statutoryOtIncome);
          }
        },
      );
    }

    final fixedSnapshot =
        WorkRecordSalarySnapshot.resolveFixedOvertime(
      sorted,
      settingsFallback: _fixedOvertime,
    );

    return <OvertimeOverviewRow>[
      if (fixedSnapshot.hours > 0 && fixedSnapshot.pay > 0)
        OvertimeOverviewRow(
          label: JpLabels.fixedOvertimeAllowance,
          hours: fixedSnapshot.hours,
          income: fixedSnapshot.pay,
        ),
      OvertimeOverviewRow(
        label: JpLabels.overtimeWithinStatutory,
        hours: within.hours,
        income: within.income,
      ),
      OvertimeOverviewRow(
        label: JpLabels.overtimeUnder60h,
        hours: under60.hours,
        income: under60.income,
      ),
      OvertimeOverviewRow(
        label: JpLabels.overtimeOver60h,
        hours: over60.hours,
        income: over60.income,
      ),
      OvertimeOverviewRow(
        label: JpLabels.overtimeMandatoryOff,
        hours: mandatoryOff.hours,
        income: mandatoryOff.income,
      ),
      OvertimeOverviewRow(
        label: JpLabels.overtimeLateNight,
        hours: lateNight.hours,
        income: lateNight.income,
      ),
    ];
  }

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
    final effectiveDate = record?.date ?? date ?? DateTime.now();

    if (workDayType == WorkDayTypeConstants.scheduledOff ||
        workDayType == WorkDayTypeConstants.publicHoliday) {
      // 所定休日・祝日：周40h池 与 日8h 并行 → 法定内残業；其余法定外→月60h分段
      final weeklyPool = _rates.flexibleSpecialIndustry ? 44.0 : 40.0;
      final remainingToPool = (weeklyPool -
              _weeklyNormalHoursUsed(
                effectiveDate,
                record,
                jobId: jobId,
                jobName: jobName,
              ))
          .clamp(0.0, double.infinity);
      final hoursWithinStatutory = min(
        totalHours,
        min(remainingToPool, standardHoursPerDay),
      );
      final statutoryOvertimeHours =
          (totalHours - hoursWithinStatutory).clamp(0.0, double.infinity);

      final statutoryPay = _calcStatutoryOvertimePay(
        statutoryOvertimeHours: statutoryOvertimeHours,
        hourlySalary: hourlySalary,
        effectiveDate: effectiveDate,
        record: record,
        jobId: jobId,
        jobName: jobName,
        applyFixedOvertime: applyFixedOvertime,
      );

      final payWithinStatutory =
          hourlySalary * hoursWithinStatutory * _rates.withinStatutoryDaily;
      final pay125 = statutoryPay.pay125;
      final pay150 = statutoryPay.pay150;
      final lateNightPay = hourlySalary * lateNightHours * _rates.lateNight;
      final total = payWithinStatutory + pay125 + pay150 + lateNightPay;

      if (total <= 0) return {'overtimeWage': 0.0, 'overtimeWageFormula': '', 'lateNightWage': 0.0};

      final parts = <String>[];
      if (hoursWithinStatutory > 0) {
        parts.add(_wageFormulaPart(hs, hoursWithinStatutory, _rates.withinStatutoryDaily));
      }
      if (statutoryPay.hoursAt125 > 0) {
        parts.add(_wageFormulaPart(hs, statutoryPay.hoursAt125, _rates.weekdayUnder60h));
      }
      if (statutoryPay.hoursAt150 > 0) {
        parts.add(_wageFormulaPart(hs, statutoryPay.hoursAt150, _rates.weekdayOver60h));
      }
      if (lateNightHours > 0) {
        parts.add(_wageFormulaPart(hs, lateNightHours, _rates.lateNight));
      }
      return {
        'overtimeWage': total,
        'overtimeWageFormula': parts.join(' + '),
        'lateNightWage': lateNightPay,
      };
    }

    if (workDayType == WorkDayTypeConstants.mandatoryOff) {
      // 法定休日：全時間 × 1.35（60h累積に含まれない）
      final overtimePay = hourlySalary * totalHours * _rates.legalHoliday;
      final lateNightPay = hourlySalary * lateNightHours * _rates.lateNight;
      final total = overtimePay + lateNightPay;

      if (total <= 0) return {'overtimeWage': 0.0, 'overtimeWageFormula': '', 'lateNightWage': 0.0};

      final parts = <String>[];
      if (totalHours > 0) {
        parts.add(_wageFormulaPart(hs, totalHours, _rates.legalHoliday));
      }
      if (lateNightHours > 0) {
        parts.add(_wageFormulaPart(hs, lateNightHours, _rates.lateNight));
      }
      return {
        'overtimeWage': total,
        'overtimeWageFormula': parts.join(' + '),
        'lateNightWage': lateNightPay,
      };
    }

    // 平日：所定超→日8h内为法定内残業，超出日8h为法定外→再按月60h分段
    final overtimeHours =
        (totalHours - normalHours).clamp(0.0, double.infinity);

    if (overtimeHours <= 0 && lateNightHours <= 0) {
      return {'overtimeWage': 0.0, 'overtimeWageFormula': '', 'lateNightWage': 0.0};
    }

    final withinStatutoryCap =
        (standardHoursPerDay - normalHours).clamp(0.0, double.infinity);
    final hoursWithinStatutory = min(overtimeHours, withinStatutoryCap);
    final statutoryOvertimeHours =
        (overtimeHours - hoursWithinStatutory).clamp(0.0, double.infinity);

    final statutoryPay = _calcStatutoryOvertimePay(
      statutoryOvertimeHours: statutoryOvertimeHours,
      hourlySalary: hourlySalary,
      effectiveDate: effectiveDate,
      record: record,
      jobId: jobId,
      jobName: jobName,
      applyFixedOvertime: applyFixedOvertime,
    );

    final payWithinStatutory =
        hourlySalary * hoursWithinStatutory * _rates.withinStatutoryDaily;
    final pay125 = statutoryPay.pay125;
    final pay150 = statutoryPay.pay150;
    final lateNightPay = hourlySalary * lateNightHours * _rates.lateNight;
    final total = payWithinStatutory + pay125 + pay150 + lateNightPay;

    final parts = <String>[];
    if (hoursWithinStatutory > 0) {
      parts.add(_wageFormulaPart(hs, hoursWithinStatutory, _rates.withinStatutoryDaily));
    }
    if (statutoryPay.hoursAt125 > 0) {
      parts.add(_wageFormulaPart(hs, statutoryPay.hoursAt125, _rates.weekdayUnder60h));
    }
    if (statutoryPay.hoursAt150 > 0) {
      parts.add(_wageFormulaPart(hs, statutoryPay.hoursAt150, _rates.weekdayOver60h));
    }
    if (lateNightHours > 0) {
      parts.add(_wageFormulaPart(hs, lateNightHours, _rates.lateNight));
    }
    return {
      'overtimeWage': total,
      'overtimeWageFormula': parts.join(' + '),
      'lateNightWage': lateNightPay,
    };
  }

  /// 国家法定总框红线查询表（労基法32条）。
  /// 历日数 × 行业类型 → 月法定工时上限（変形労働時間制・1ヶ月単位）。
  static double getNationalThreshold({
    required int year,
    required int month,
    required bool isSpecialIndustry,
  }) {
    final days = DateTime(year, month + 1, 0).day;
    if (isSpecialIndustry) {
      // 特定特例行業（9人以下の小売・サービス）：週44h制
      switch (days) {
        case 31:
          return 194.8;
        case 30:
          return 188.5;
        case 29:
          return 182.2;
        default:
          return 176.0;
      }
    } else {
      // 普通行業：週40h制
      switch (days) {
        case 31:
          return 177.1;
        case 30:
          return 171.4;
        case 29:
          return 165.7;
        default:
          return 160.0;
      }
    }
  }

  /// 記綜合工時（月度汇总）：漏斗式分段计算。
  ///
  /// [contractHours] 当月合同约定工时（月度规定工时）。传入时启用国家红线漏斗：
  ///   - 合同工时 → 国家红线：法定内残業 × withinStatutoryDaily
  ///   - 超过红线前 60h：× weekdayUnder60h
  ///   - 超过红线后 60h 以上：× weekdayOver60h
  /// 法定休日（1.35）独立计算，不参与红线漏斗；深夜補足独立加算。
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
      return {'overtimeWage': 0.0, 'overtimeWageFormula': ''};
    }

    // 先提取法定休日和深夜时数（法定休日独立计算，不受 overtimeHours 限制）
    double mandatoryOffHours = 0.0;
    double mandatoryOffLateNightHours = 0.0;
    double regularLateNightHours = 0.0;
    for (final r in monthRecords) {
      if (r.isDeleted != 0) continue;
      if (r.workDayType == WorkDayTypeConstants.mandatoryOff) {
        mandatoryOffHours +=
            (r.overtimeDuration ?? r.duration) / 60.0;
        mandatoryOffLateNightHours +=
            (r.lateNightDuration ?? 0) / 60.0;
      } else {
        regularLateNightHours +=
            (r.lateNightDuration ?? 0) / 60.0;
      }
    }

    // helper 的 overtimeHours = (非法定休日工时 + 法定休日工时) − 合同工时
    // 故：非法定休日加班 = overtimeHours − 法定休日工时
    final regularOt =
        (overtimeHours - mandatoryOffHours).clamp(0.0, double.infinity);

    // 没有任何应付项则直接返回
    if (mandatoryOffHours <= 0 && mandatoryOffLateNightHours <= 0 &&
        regularLateNightHours <= 0 && regularOt <= 0) {
      return {'overtimeWage': 0.0, 'overtimeWageFormula': ''};
    }

    // 法定休日 × 1.35（独立，不参与红线漏斗）
    final mandatoryOffPay =
        hourlySalary * mandatoryOffHours * _rates.legalHoliday;
    final mandatoryOffLateNightPay =
        hourlySalary * mandatoryOffLateNightHours * _rates.lateNight;

    // 一般加班漏斗（需要合同工时）
    var hours10x = 0.0;
    var hours125x = 0.0;
    var hours150x = 0.0;

    if (contractHours > 0 && regularOt > 0) {
      final totalNonMandatory = contractHours + regularOt;
      final nationalThreshold = getNationalThreshold(
        year: year,
        month: month,
        isSpecialIndustry: _rates.flexibleSpecialIndustry,
      );

      if (totalNonMandatory <= nationalThreshold) {
        // 未超红线：全部为法定内残業
        hours10x = regularOt;
      } else {
        // 超红线：拆分法定内 / 法定外(<60) / 法定外(>60)
        hours10x =
            (nationalThreshold - contractHours).clamp(0.0, double.infinity);
        final beyondThreshold = totalNonMandatory - nationalThreshold;
        hours125x = min(beyondThreshold, 60.0);
        hours150x =
            (beyondThreshold - 60.0).clamp(0.0, double.infinity);
      }
    }

    var pay10x = hourlySalary * hours10x * _rates.withinStatutoryDaily;
    var pay125x = hourlySalary * hours125x * _rates.weekdayUnder60h;
    var pay150x = hourlySalary * hours150x * _rates.weekdayOver60h;

    final fixedConfig = _fixedOvertimeForMonthRecords(monthRecords);
    if (fixedConfig.isActive) {
      final premiumHours = hours125x + hours150x;
      if (premiumHours > 0) {
        final hoursNoPay = min(premiumHours, fixedConfig.hours);
        final hoursPayable = premiumHours - hoursNoPay;
        final remainingTo60h =
            (60.0 - hoursNoPay).clamp(0.0, double.infinity);
        hours125x = min(hoursPayable, remainingTo60h);
        hours150x =
            (hoursPayable - hours125x).clamp(0.0, double.infinity);
        pay125x = hourlySalary * hours125x * _rates.weekdayUnder60h;
        pay150x = hourlySalary * hours150x * _rates.weekdayOver60h;
      }
    }

    final lateNightPay =
        hourlySalary * regularLateNightHours * _rates.lateNight;

    final total = mandatoryOffPay + mandatoryOffLateNightPay +
        pay10x + pay125x + pay150x + lateNightPay;

    final hs = formatRate(hourlySalary);
    final parts = <String>[];
    if (hours10x > 0) {
      parts.add(_wageFormulaPart(hs, hours10x, _rates.withinStatutoryDaily));
    }
    if (hours125x > 0) {
      parts.add(_wageFormulaPart(hs, hours125x, _rates.weekdayUnder60h));
    }
    if (hours150x > 0) {
      parts.add(_wageFormulaPart(hs, hours150x, _rates.weekdayOver60h));
    }
    if (mandatoryOffHours > 0) {
      parts.add(_wageFormulaPart(hs, mandatoryOffHours, _rates.legalHoliday));
    }
    if (mandatoryOffLateNightHours > 0) {
      parts.add(_wageFormulaPart(hs, mandatoryOffLateNightHours, _rates.lateNight));
    }
    if (regularLateNightHours > 0) {
      parts.add(_wageFormulaPart(hs, regularLateNightHours, _rates.lateNight));
    }

    return {
      'overtimeWage': total,
      'overtimeWageFormula': parts.join(' + '),
      'bHours10x': hours10x,
      'bPay10x': pay10x,
      'bHours125x': hours125x,
      'bPay125x': pay125x,
      'bHours150x': hours150x,
      'bPay150x': pay150x,
      'bMandatoryOffHours': mandatoryOffHours,
      'bMandatoryOffPay': mandatoryOffPay,
      'bMandatoryOffLateNightHours': mandatoryOffLateNightHours,
      'bMandatoryOffLateNightPay': mandatoryOffLateNightPay,
      'bLateNightHours': regularLateNightHours,
      'bLateNightPay': lateNightPay,
    };
  }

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

        // 所定休日・祝日・法定休日は全時間を加班費として扱う（normalWage = 0）
        final isFullOvertimeDay =
            workDayType == WorkDayTypeConstants.scheduledOff ||
            workDayType == WorkDayTypeConstants.publicHoliday ||
            workDayType == WorkDayTypeConstants.mandatoryOff;
        final normalHoursWorked =
            isFullOvertimeDay ? 0.0 : min(totalHours, normalHours);
        final normalWage = agreedHourlyWage * normalHoursWorked;
        final normalWageFormula =
            normalHoursWorked > 0 ? '$hs × ${_fmtH(normalHoursWorked)}h' : '';

        // 加班費 + 深夜：委托 _calculateMonthlyOvertime（时薪制不适用固定残業）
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

  // === 规则说明（未实现）===

  @override
  String getHourlyOvertimeRuleDescription(
    BuildContext context,
    int workDayType, {
    String? jobId,
    String? jobName,
  }) =>
      getMonthlyOvertimeRuleDescription(context, workDayType);

  @override
  String getMonthlyOvertimeRuleDescription(
    BuildContext context,
    int workDayType, {
    bool isEmergency = false,
  }) {
    switch (workDayType) {
      case WorkDayTypeConstants.scheduledOff:
        return JpLabels.formulaScheduledOff(_rates);
      case WorkDayTypeConstants.publicHoliday:
        return JpLabels.formulaPublicHoliday(_rates);
      case WorkDayTypeConstants.mandatoryOff:
        return JpLabels.formulaMandatoryOff(_rates);
      default:
        return JpLabels.formulaWeekday(_rates);
    }
  }

  @override
  List<OvertimeOverviewRow> buildThresholdOvertimeOverview(
    ThresholdCycleStats stats,
  ) {
    final jpStats = stats as JpMonthlyThresholdCycleStats;
    final lateNightHours =
        jpStats.bMandatoryOffLateNightHours + jpStats.bLateNightHours;
    final lateNightIncome =
        jpStats.bMandatoryOffLateNightPay + jpStats.bLateNightPay;

    return <OvertimeOverviewRow>[
      if (jpStats.fixedOvertimeHours > 0 && jpStats.fixedOvertimePay > 0)
        OvertimeOverviewRow(
          label: JpLabels.fixedOvertimeAllowance,
          hours: jpStats.fixedOvertimeHours,
          income: jpStats.fixedOvertimePay,
        ),
      OvertimeOverviewRow(
        label: JpLabels.overtimeWithinStatutory,
        hours: jpStats.bHours10x,
        income: jpStats.bPay10x,
      ),
      OvertimeOverviewRow(
        label: JpLabels.overtimeUnder60h,
        hours: jpStats.bHours125x,
        income: jpStats.bPay125x,
      ),
      OvertimeOverviewRow(
        label: JpLabels.overtimeOver60h,
        hours: jpStats.bHours150x,
        income: jpStats.bPay150x,
      ),
      OvertimeOverviewRow(
        label: JpLabels.overtimeMandatoryOff,
        hours: jpStats.bMandatoryOffHours,
        income: jpStats.bMandatoryOffPay,
      ),
      OvertimeOverviewRow(
        label: JpLabels.overtimeLateNight,
        hours: lateNightHours,
        income: lateNightIncome,
      ),
    ];
  }

  @override
  Widget buildThresholdStatisticsCard(
    BuildContext context, {
    required ThresholdCycleStats stats,
    required List<OvertimeOverviewRow> overviewRows,
  }) {
    return JpThresholdDetailCard(
      stats: stats as JpMonthlyThresholdCycleStats,
      overviewRows: overviewRows,
    );
  }

  // === 默认薪资项 ===

  @override
  List<Map<String, dynamic>> get defaultDeductionItems =>
      JpDefaultSalaryItems.defaultDeductionItems
          .map((item) => Map<String, dynamic>.from(item))
          .toList();

  @override
  List<Map<String, dynamic>> get defaultAllowanceItems =>
      JpDefaultSalaryItems.defaultAllowanceItems
          .map((item) => Map<String, dynamic>.from(item))
          .toList();

  // === 辅助 ===

  @override
  String getWorkSystemDescription(BuildContext context, int workSystemType) {
    final l10n = AppLocalizations.of(context)!;
    switch (workSystemType) {
      case WorkSystemConstants.monthlySalaryOvertimeOnly:
        return l10n.workSystemDescription0Jp;
      case WorkSystemConstants.fullTimeRecord:
        return l10n.workSystemDescription2Jp;
      case WorkSystemConstants.hourlyWage:
        return l10n.workSystemDescription1Jp;
      case WorkSystemConstants.monthlyThresholdOvertime:
        return l10n.workSystemDescription3Jp;
      default:
        return l10n.workSystemDescription0Jp;
    }
  }

  String _fmtH(double h) =>
      h % 1 == 0 ? h.toInt().toString() : h.toStringAsFixed(1);

  String _wageFormulaPart(String hourlySalaryFormatted, double hours, double rate) =>
      '$hourlySalaryFormatted × ${_fmtH(hours)}h × $rate';

  @override
  double displayCycleOvertimeIncome({
    required List<WorkRecord> periodRecords,
    required int systemType,
    required double premiumOvertimeIncome,
  }) {
    if (systemType == WorkSystemConstants.hourlyWage) {
      return premiumOvertimeIncome;
    }
    return WorkRecordSalarySnapshot.displayOvertimeIncome(
      periodRecords: periodRecords,
      systemType: systemType,
      premiumOvertimeIncome: premiumOvertimeIncome,
      settingsFallback: _fixedOvertime,
    );
  }

  @override
  Future<double> displayCycleOvertimeIncomeAsync({
    required List<WorkRecord> periodRecords,
    required int systemType,
    required double premiumOvertimeIncome,
  }) =>
      WorkRecordSalarySnapshot.displayOvertimeIncomeForCycle(
        periodRecords: periodRecords,
        systemType: systemType,
        premiumOvertimeIncome: premiumOvertimeIncome,
      );

  @override
  ThresholdCycleStats calculateThresholdCycleStats({
    required List<WorkRecord> periodRecords,
    required Map<String, dynamic> salaryConfig,
  }) {
    final stats = JpMonthlyThresholdHelper.calculateCycleStats(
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
  Future<void> showThresholdDayDetailForDate({
    required BuildContext context,
    required PrefHelper prefHelper,
    required DateTime date,
    required List<WorkRecord> sourceRecords,
    required Future<void> Function() onDataChanged,
  }) =>
      JpMonthlyThresholdDayDetailHelper.showForDate(
        context: context,
        prefHelper: prefHelper,
        date: date,
        sourceRecords: sourceRecords,
        onDataChanged: onDataChanged,
      );

  @override
  Future<void> stampSalarySnapshotOnRecord(WorkRecord record) async {
    await WorkRecordSalarySnapshot.stampFixedOvertimeFromPrefs(record);
  }
}

class _MutableRow {
  double hours = 0;
  double income = 0;

  void add(double h, double i) {
    hours += h;
    income += i;
  }
}
