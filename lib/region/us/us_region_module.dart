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
import 'salary_common_section_us.dart';
import 'salary_settings_page_us.dart';
import 'us_default_salary_items.dart';
import 'us_job_overtime_rates_editor.dart';
import 'us_labels.dart';
import 'us_overtime_rates.dart';
import 'us_wage_cal.dart';

class UsRegionModule extends RegionModule {
  final HolidayCalendarHelper _holidays =
      HolidayCalendarHelper(assetPath: HolidayAssets.us);

  UsOvertimeRates _globalRates = UsOvertimeRates.legalDefaults;
  UsOvertimeRates? _ratesOverride;
  final Map<String, UsOvertimeRates> _jobRatesById = {};
  final Map<String, UsOvertimeRates> _jobRatesByName = {};

  UsOvertimeRates get _rates => _ratesOverride ?? _globalRates;

  static const _moneyFormatPolicy = MoneyFormatPolicy(
    locale: 'en_US',
    currencyCode: 'USD',
    currencySymbol: '\$',
    fractionDigits: 2,
    valueFractionDigits: 2,
  );

  @override
  MoneyFormatPolicy get moneyFormatPolicy => _moneyFormatPolicy;

  @override
  double get standardHoursPerDay => 8.0;

  @override
  List<int> get supportedWorkSystemTypes => const [
        WorkSystemConstants.monthlySalaryOvertimeOnly,
        WorkSystemConstants.fullTimeRecord,
        WorkSystemConstants.hourlyWage,
      ];

  @override
  bool isHoliday(DateTime date) => _holidays.isHoliday(date);

  @override
  List<Map<String, dynamic>> get defaultDeductionItems =>
      UsDefaultSalaryItems.defaultDeductionItems
          .map((item) => Map<String, dynamic>.from(item))
          .toList();

  @override
  List<Map<String, dynamic>> get defaultAllowanceItems =>
      UsDefaultSalaryItems.defaultAllowanceItems
          .map((item) => Map<String, dynamic>.from(item))
          .toList();

  @override
  Future<int> detectWorkDayType(
      DateTime date, Map<String, dynamic> salaryConfig) async {
    if (_holidays.isHoliday(date)) {
      return WorkDayTypeConstants.publicHoliday;
    }
    final weekdayTypeMap =
        SalaryConfig.getWeekdayTypeMap(salaryConfig, defaultWeekdayTypeMap);
    return weekdayTypeMap[date.weekday] ?? WorkDayTypeConstants.normalDay;
  }

  @override
  Future<void> initialize() async {
    await _holidays.initialize();
    await refreshRuntimeSettings();
  }

  @override
  Future<void> refreshRuntimeSettings() async {
    _globalRates = await UsOvertimeRates.load();
    await _reloadJobRatesCache();
  }

  @override
  Future<void> onCountryLeaving() async {
    await UsOvertimeRates.clearPersisted();
  }

  Future<void> _reloadJobRatesCache() async {
    final jobs = await PrefHelper().getHourlyWageJobs();
    _jobRatesById.clear();
    _jobRatesByName.clear();
    for (final job in jobs) {
      final rates = UsOvertimeRates.fromJobMap(job, fallback: _globalRates);
      final id = (job['id'] as String?)?.trim();
      final name = (job['name'] as String?)?.trim();
      if (id != null && id.isNotEmpty) _jobRatesById[id] = rates;
      if (name != null && name.isNotEmpty) _jobRatesByName[name] = rates;
    }
  }

  UsOvertimeRates _ratesForJob({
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

  double _recordHours(WorkRecord r) {
    if (r.leaveType != null && (r.leaveDuration ?? 0) > 0) return 0.0;
    return r.duration / 60.0;
  }

  /// 返回 (其他天聚合列表, 本日其他记录工时)。
  ({List<UsWeekDayHours> otherDays, double sameDayOtherHours})
      _weekContextExcludingRecord({
    required DateTime date,
    required UsOvertimeRates rates,
    WorkRecord? record,
    String? jobId,
    String? jobName,
  }) {
    final bounds = UsWageCal.workweekBounds(
      date,
      workweekStartWeekday: rates.workweekStartWeekday,
    );
    final scopeId = (jobId ?? record?.jobId)?.trim();
    final scopeName = (jobName ?? record?.jobname)?.trim();
    final day = DateTime(date.year, date.month, date.day);
    final byDay = <DateTime, double>{};

    for (final r in WorkRecordsCache.instance.records) {
      if (r.isDeleted != 0) continue;
      if (r.id == record?.id) continue;
      if (!_isSameJobScope(
        scopeJobId: scopeId,
        scopeJobName: scopeName,
        r: r,
      )) {
        continue;
      }
      final d = DateTime(r.date.year, r.date.month, r.date.day);
      if (d.isBefore(bounds.start) || d.isAfter(bounds.end)) continue;
      final h = _recordHours(r);
      if (h <= 0) continue;
      byDay[d] = (byDay[d] ?? 0) + h;
    }

    var sameDayOther = 0.0;
    final otherDays = <UsWeekDayHours>[];
    for (final e in byDay.entries) {
      if (e.key.year == day.year &&
          e.key.month == day.month &&
          e.key.day == day.day) {
        sameDayOther = e.value;
      } else {
        otherDays.add(UsWeekDayHours(date: e.key, hours: e.value));
      }
    }
    return (otherDays: otherDays, sameDayOtherHours: sameDayOther);
  }

  Map<String, dynamic> _calc({
    required double totalHours,
    required double hourlyRate,
    required bool overtimeOnly,
    WorkRecord? record,
    DateTime? date,
    String? jobId,
    String? jobName,
  }) {
    final effectiveDate = date ?? record?.date ?? DateTime.now();
    final ctx = _weekContextExcludingRecord(
      date: effectiveDate,
      rates: _rates,
      record: record,
      jobId: jobId,
      jobName: jobName,
    );
    return UsWageCal.calculateDay(
      date: effectiveDate,
      totalHours: totalHours,
      hourlyRate: hourlyRate,
      otherDaysInWeek: ctx.otherDays,
      sameDayOtherHours: ctx.sameDayOtherHours,
      rates: _rates,
      overtimeOnly: overtimeOnly,
    );
  }

  @override
  Map<String, dynamic> defaultJobOvertimeRatesFields() =>
      _globalRates.toJobFields();

  @override
  Widget? buildJobOvertimeRatesEditor({
    required Map<String, dynamic> jobRatesFields,
    required ValueChanged<Map<String, dynamic>> onChanged,
  }) {
    final rates = UsOvertimeRates.fromJobMap(
      jobRatesFields,
      fallback: _globalRates,
    );
    return UsJobOvertimeRatesEditor(
      rates: rates,
      onChanged: (next) => onChanged(next.toJobFields()),
    );
  }

  @override
  bool get jobOvertimeRatesEditorHasOwnSection => true;

  @override
  Future<({List<Map<String, dynamic>> jobs, bool changed})>
      ensureJobOvertimeRates(List<Map<String, dynamic>> jobs) async {
    final global = await UsOvertimeRates.load();
    var changed = false;
    final out = <Map<String, dynamic>>[];
    for (final job in jobs) {
      final copy = Map<String, dynamic>.from(job);
      if (UsOvertimeRates.fromMap(copy) == null) {
        copy.addAll(global.toJobFields());
        changed = true;
      }
      out.add(copy);
    }
    return (jobs: out, changed: changed);
  }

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
  }) =>
      _withJobRates(
        jobId: jobId,
        jobName: jobName,
        record: record,
        fn: () {
          final otBase = overtimeBaseHourlyWage ?? agreedHourlyWage;
          final forNormal = _calc(
            totalHours: totalHours,
            hourlyRate: agreedHourlyWage,
            overtimeOnly: false,
            record: record,
            date: date,
            jobId: jobId,
            jobName: jobName,
          );
          if (otBase == agreedHourlyWage) return forNormal;
          final forOt = _calc(
            totalHours: totalHours,
            hourlyRate: otBase,
            overtimeOnly: false,
            record: record,
            date: date,
            jobId: jobId,
            jobName: jobName,
          );
          return {
            'normalWage': forNormal['normalWage'],
            'normalWageFormula': forNormal['normalWageFormula'],
            'overtimeWage': forOt['overtimeWage'],
            'overtimeWageFormula': forOt['overtimeWageFormula'],
            'overtimeHours': forOt['overtimeHours'],
          };
        },
      );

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
      _withJobRates(
        jobId: jobId,
        jobName: jobName,
        record: record,
        fn: () => _calc(
          totalHours: totalHours,
          hourlyRate: hourlySalary,
          overtimeOnly: true,
          record: record,
          date: date,
          jobId: jobId,
          jobName: jobName,
        ),
      );

  @override
  Map<String, dynamic> calculateMonthlyThresholdOvertime({
    required int year,
    required int month,
    required double overtimeHours,
    required double hourlySalary,
    required List<WorkRecord> monthRecords,
    double contractHours = 0.0,
  }) {
    return {
      'overtimeWage': 0.0,
      'overtimeWageFormula': '',
    };
  }

  @override
  String getMonthlyOvertimeRuleDescription(
      BuildContext context, int workDayType,
      {bool isEmergency = false}) {
    return UsLabels.monthlyFormula(_globalRates);
  }

  @override
  int calculateHourlyOvertimeMinutes({
    required int workDayType,
    required int durationMinutes,
    double normalHours = 8.0,
    WorkRecord? record,
    DateTime? date,
    String? jobId,
    String? jobName,
  }) {
    // 与 calculateHourlyWage 同一套周池 / 加州日规则，保证时长与金额一致。
    final hours = durationMinutes / 60.0;
    if (hours <= 0) return 0;
    final result = _withJobRates(
      jobId: jobId,
      jobName: jobName,
      record: record,
      fn: () => _calc(
        totalHours: hours,
        hourlyRate: 1.0,
        overtimeOnly: false,
        record: record,
        date: date ?? record?.date,
        jobId: jobId,
        jobName: jobName,
      ),
    );
    final otH = (result['overtimeHours'] as num?)?.toDouble() ?? 0.0;
    return (otH * 60).round().clamp(0, durationMinutes);
  }

  /// 月薪综合工时 / 只记加班：加班时长与金额同一套周池规则（不能再用日切 总−应上班）。
  @override
  double calculateOvertimeHoursFromTotal({
    required int workDayType,
    required double totalWorkHours,
    double normalHours = 8.0,
    WorkRecord? record,
    DateTime? date,
    String? jobId,
    String? jobName,
  }) {
    if (totalWorkHours <= 0) return 0.0;
    final minutes = calculateHourlyOvertimeMinutes(
      workDayType: workDayType,
      durationMinutes: (totalWorkHours * 60).round(),
      normalHours: normalHours,
      record: record,
      date: date,
      jobId: jobId,
      jobName: jobName,
    );
    return minutes / 60.0;
  }

  @override
  String getHourlyOvertimeRuleDescription(
    BuildContext context,
    int workDayType, {
    String? jobId,
    String? jobName,
  }) {
    return UsLabels.hourlyRule(
      _ratesForJob(jobId: jobId, jobName: jobName),
    );
  }

  @override
  int calculateBreakMinutes(int totalMinutes) {
    // 常见美式：满 6h 休息约 30 分（各州/公司不同，可改休息设置）。
    if (totalMinutes >= 360) return 30;
    return 0;
  }

  @override
  bool get supportsEmergencyAttendance => false;

  /// 美国加班不看日期类型，薪资弹窗不展示「Calculation Rule」。
  @override
  bool get wageDialogShowsWorkDayType => false;

  /// 记工弹窗默认也不展示日期类型（用户可在设置里打开）。
  @override
  bool get defaultShowWorkDayType => false;

  @override
  bool get supportsTipField => true;

  @override
  bool get supportsOvertimeByEndTime => false;

  /// 美国时薪制默认展示小费输入。
  @override
  bool get defaultShowTip => true;

  @override
  String leaveTypeLabel(AppLocalizations l10n, int? leaveType) {
    switch (leaveType) {
      case 1:
        return UsLabels.leavePto;
      case 2:
        return UsLabels.leaveUnpaid;
      case 3:
        return UsLabels.leaveSick;
      case 4:
        return UsLabels.leaveOther;
      default:
        return '';
    }
  }

  @override
  List<WorkDayTypeDef> get workDayTypeDefs => const [
        WorkDayTypeDef(
          value: WorkDayTypeConstants.normalDay,
          label: UsLabels.dayTypeNormal,
          overtimeLabel: UsLabels.overtimeLabelNormal,
          helpText: UsLabels.dayTypeHelpNormal,
        ),
        WorkDayTypeDef(
          value: WorkDayTypeConstants.scheduledOff,
          label: UsLabels.dayTypeRest,
          overtimeLabel: UsLabels.overtimeLabelRest,
          helpText: UsLabels.dayTypeHelpRest,
        ),
        WorkDayTypeDef(
          value: WorkDayTypeConstants.publicHoliday,
          label: UsLabels.dayTypeHoliday,
          overtimeLabel: UsLabels.overtimeLabelHoliday,
          helpText: UsLabels.dayTypeHelpHoliday,
          isWeeklyAssignable: false,
        ),
      ];

  @override
  Map<int, int> get defaultWeekdayTypeMap => const {
        1: WorkDayTypeConstants.normalDay,
        2: WorkDayTypeConstants.normalDay,
        3: WorkDayTypeConstants.normalDay,
        4: WorkDayTypeConstants.normalDay,
        5: WorkDayTypeConstants.normalDay,
        6: WorkDayTypeConstants.scheduledOff,
        7: WorkDayTypeConstants.scheduledOff,
      };

  @override
  Widget buildSalarySettingsPage({
    bool isNewJob = false,
    bool showOvertimeRates = true,
  }) =>
      UsSalarySettingsPage(
        isNewJob: isNewJob,
        showOvertimeRates: showOvertimeRates,
      );

  @override
  Widget buildSalaryCommonSection(BuildContext context) =>
      const UsSalaryCommonSection();

  @override
  List<OvertimeOverviewRow> buildOvertimeOverview(
    BuildContext context, {
    required List<WorkRecord> records,
    required int systemType,
  }) {
    // rate -> (hours, income)；周升级单独 key
    final byRate = <double, ({double hours, double income})>{};
    var weeklyHours = 0.0;
    var weeklyIncome = 0.0;

    final overtimeOnly =
        systemType == WorkSystemConstants.monthlySalaryOvertimeOnly;

    for (final r in records) {
      if (r.isDeleted != 0) continue;
      if (r.leaveType != null && (r.leaveDuration ?? 0) > 0) continue;
      final totalHours = r.duration / 60.0;
      if (totalHours <= 0) continue;

      final result = _withJobRates(
        record: r,
        fn: () => _calc(
          totalHours: totalHours,
          // 用 1.0 拿倍率拆分，再用实际 overtimeWage 比例还原金额
          hourlyRate: 1.0,
          overtimeOnly: overtimeOnly,
          record: r,
          date: r.date,
        ),
      );

      final h15 = (result['otHours15'] as num?)?.toDouble() ?? 0.0;
      final h2 = (result['otHours2'] as num?)?.toDouble() ?? 0.0;
      final hWeekly = (result['otHoursWeekly'] as num?)?.toDouble() ?? 0.0;
      final rate15 = (result['otRate15'] as num?)?.toDouble() ?? 1.5;
      final rate2 = (result['otRate2'] as num?)?.toDouble() ?? 2.0;
      final unitOt = (result['overtimeWage'] as num?)?.toDouble() ?? 0.0;
      final actualOt = r.overtimeWage ?? 0.0;
      final scale = unitOt > 0 ? actualOt / unitOt : 0.0;

      if (h15 > 0) {
        final prev = byRate[rate15] ?? (hours: 0.0, income: 0.0);
        byRate[rate15] = (
          hours: prev.hours + h15,
          income: prev.income + scale * rate15 * h15,
        );
      }
      if (h2 > 0) {
        final prev = byRate[rate2] ?? (hours: 0.0, income: 0.0);
        byRate[rate2] = (
          hours: prev.hours + h2,
          income: prev.income + scale * rate2 * h2,
        );
      }
      if (hWeekly > 0) {
        final weeklyRate =
            (result['otRateWeekly'] as num?)?.toDouble() ?? 1.5;
        weeklyHours += hWeekly;
        weeklyIncome += scale * weeklyRate * hWeekly;
      }
    }

    final rows = <OvertimeOverviewRow>[];
    final rates = byRate.keys.toList()..sort();
    for (final rate in rates) {
      final bucket = byRate[rate]!;
      if (bucket.hours <= 0 && bucket.income <= 0) continue;
      rows.add(OvertimeOverviewRow(
        label: UsLabels.overtimeAtRate(rate),
        hours: bucket.hours,
        income: bucket.income,
      ));
    }
    if (weeklyHours > 0 || weeklyIncome > 0) {
      rows.add(OvertimeOverviewRow(
        label: UsLabels.overtimeWeeklyUpgrade,
        hours: weeklyHours,
        income: weeklyIncome,
      ));
    }

    // 无法拆分时退回合计一行
    if (rows.isEmpty) {
      double hours = 0;
      double income = 0;
      for (final r in records) {
        if (r.isDeleted != 0) continue;
        if (r.leaveType != null && (r.leaveDuration ?? 0) > 0) continue;
        hours += (r.overtimeDuration ?? 0) / 60.0;
        income += r.overtimeWage ?? 0.0;
      }
      if (hours <= 0 && income <= 0) return const [];
      return [
        OvertimeOverviewRow(
          label: UsLabels.overtimeLabelNormal,
          hours: hours,
          income: income,
        ),
      ];
    }
    return rows;
  }

  @override
  String getWorkSystemDescription(BuildContext context, int workSystemType) {
    final l10n = AppLocalizations.of(context)!;
    switch (workSystemType) {
      case WorkSystemConstants.monthlySalaryOvertimeOnly:
        return l10n.workSystemDescription0Us;
      case WorkSystemConstants.fullTimeRecord:
        return l10n.workSystemDescription2Us;
      case WorkSystemConstants.hourlyWage:
        return l10n.workSystemDescription1Us;
      default:
        return l10n.workSystemDescription0Us;
    }
  }
}
