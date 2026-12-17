import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';

import '../../db/pref_helper.dart';
import '../region_module.dart';
import '../overtime_overview_row.dart';
import '../../models/work_record.dart';
import '../../utils/holiday_calendar_helper.dart';
import '../../utils/work_day_type_constants.dart';
import '../../utils/work_system_constants.dart';
import '../../utils/salary_config.dart';
import '../../utils/money_format_helper.dart';
import 'hourly_wage_cal_th.dart';
import 'monthly_wage_cal_th.dart';
import 'salary_settings_page_th.dart';
import 'salary_common_section_th.dart';
import 'th_default_salary_items.dart';
import 'th_job_overtime_rates_editor.dart';
import 'th_labels.dart';
import 'th_overtime_rates.dart';

class ThRegionModule extends RegionModule {
  final HolidayCalendarHelper _holidays =
      HolidayCalendarHelper(assetPath: HolidayAssets.th);

  ThOvertimeRates _globalRates = ThOvertimeRates.legalDefaults;
  ThOvertimeRates? _ratesOverride;
  final Map<String, ThOvertimeRates> _jobRatesById = {};
  final Map<String, ThOvertimeRates> _jobRatesByName = {};

  ThOvertimeRates get _rates => _ratesOverride ?? _globalRates;

  static const _moneyFormatPolicy = MoneyFormatPolicy(
    locale: 'th_TH',
    currencyCode: 'THB',
    currencySymbol: '฿',
    fractionDigits: 2,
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
      ThDefaultSalaryItems.defaultDeductionItems
          .map((item) => Map<String, dynamic>.from(item))
          .toList();

  @override
  List<Map<String, dynamic>> get defaultAllowanceItems =>
      ThDefaultSalaryItems.defaultAllowanceItems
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
    _globalRates = await ThOvertimeRates.load();
    await _reloadJobRatesCache();
  }

  @override
  Future<void> onCountryLeaving() async {
    await ThOvertimeRates.clearPersisted();
  }

  Future<void> _reloadJobRatesCache() async {
    final jobs = await PrefHelper().getHourlyWageJobs();
    _jobRatesById.clear();
    _jobRatesByName.clear();
    for (final job in jobs) {
      final rates =
          ThOvertimeRates.fromJobMap(job, fallback: _globalRates);
      final id = (job['id'] as String?)?.trim();
      final name = (job['name'] as String?)?.trim();
      if (id != null && id.isNotEmpty) _jobRatesById[id] = rates;
      if (name != null && name.isNotEmpty) _jobRatesByName[name] = rates;
    }
  }

  ThOvertimeRates _ratesForJob({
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
  Map<String, dynamic> defaultJobOvertimeRatesFields() =>
      _globalRates.toJobFields();

  @override
  Widget? buildJobOvertimeRatesEditor({
    required Map<String, dynamic> jobRatesFields,
    required ValueChanged<Map<String, dynamic>> onChanged,
  }) {
    final rates = ThOvertimeRates.fromJobMap(
      jobRatesFields,
      fallback: _globalRates,
    );
    return ThJobOvertimeRatesEditor(
      rates: rates,
      onChanged: (next) => onChanged(next.toJobFields()),
    );
  }

  @override
  bool get jobOvertimeRatesEditorHasOwnSection => true;

  @override
  Future<({List<Map<String, dynamic>> jobs, bool changed})>
      ensureJobOvertimeRates(List<Map<String, dynamic>> jobs) async {
    final global = await ThOvertimeRates.load();
    var changed = false;
    final out = <Map<String, dynamic>>[];
    for (final job in jobs) {
      final copy = Map<String, dynamic>.from(job);
      if (ThOvertimeRates.fromMap(copy) == null) {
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
        fn: () => HourlyWageCalTH.calculateHourlyWageAndOvertime(
          workDayType: workDayType,
          totalHours: totalHours,
          agreedHourlyWage: agreedHourlyWage,
          overtimeBaseHourlyWage: overtimeBaseHourlyWage,
          normalHours: normalHours,
          lateNightHours: lateNightHours,
          rates: _rates,
        ),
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
      MonthlyWageCalTH.calculateMonthlyWageAndOvertime(
        workDayType: workDayType,
        totalHours: totalHours,
        hourlySalary: hourlySalary,
        normalHours: normalHours,
        lateNightHours: lateNightHours,
        rates: _globalRates,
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
    return ThLabels.monthlyFormula(workDayType, rates: _globalRates);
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
    final type = ThLabels.normalizeWorkDayType(workDayType);
    if (type == WorkDayTypeConstants.scheduledOff ||
        type == WorkDayTypeConstants.publicHoliday) {
      return durationMinutes;
    }
    final normalMinutes = (normalHours * 60).round();
    return (durationMinutes - normalMinutes).clamp(0, durationMinutes);
  }

  @override
  String getHourlyOvertimeRuleDescription(
    BuildContext context,
    int workDayType, {
    String? jobId,
    String? jobName,
  }) {
    final rates = _ratesForJob(jobId: jobId, jobName: jobName);
    return ThLabels.hourlyRule(workDayType, rates: rates);
  }

  @override
  bool get supportsLateNightOvertime =>
      _globalRates.night.enabled ||
      _jobRatesById.values.any((r) => r.night.enabled) ||
      _jobRatesByName.values.any((r) => r.night.enabled);

  @override
  bool isLateNightOvertimeEnabled({String? jobId, String? jobName}) =>
      _ratesForJob(jobId: jobId, jobName: jobName).night.enabled;

  @override
  String get lateNightWorkFieldLabel => ThLabels.nightFieldLabel;

  @override
  String getLateNightWorkFieldLabel(BuildContext context) =>
      ThLabels.nightFieldLabel;

  @override
  ({int startMinutes, int endMinutes}) get lateNightWindowMinutes => (
        startMinutes: _globalRates.night.startMinutes,
        endMinutes: _globalRates.night.endMinutes,
      );

  @override
  ({int startMinutes, int endMinutes}) lateNightWindowMinutesFor({
    String? jobId,
    String? jobName,
  }) {
    final night = _ratesForJob(jobId: jobId, jobName: jobName).night;
    return (startMinutes: night.startMinutes, endMinutes: night.endMinutes);
  }

  @override
  String getLateNightOvertimeRuleDescription(BuildContext context) {
    if (!_globalRates.night.enabled &&
        !_jobRatesById.values.any((r) => r.night.enabled) &&
        !_jobRatesByName.values.any((r) => r.night.enabled)) {
      return '';
    }
    return ThLabels.nightRuleHint;
  }

  @override
  int calculateBreakMinutes(int totalMinutes) {
    if (totalMinutes >= 300) return 60;
    return 0;
  }

  @override
  bool get supportsEmergencyAttendance => false;

  @override
  List<WorkDayTypeDef> get workDayTypeDefs => const [
        WorkDayTypeDef(
          value: WorkDayTypeConstants.normalDay,
          label: ThLabels.dayTypeNormal,
          overtimeLabel: ThLabels.overtimeLabelNormal,
          helpText: ThLabels.dayTypeHelpNormal,
        ),
        WorkDayTypeDef(
          value: WorkDayTypeConstants.scheduledOff,
          label: ThLabels.dayTypeRest,
          overtimeLabel: ThLabels.overtimeLabelRest,
          helpText: ThLabels.dayTypeHelpRest,
        ),
        WorkDayTypeDef(
          value: WorkDayTypeConstants.publicHoliday,
          label: ThLabels.dayTypeHoliday,
          overtimeLabel: ThLabels.overtimeLabelHoliday,
          helpText: ThLabels.dayTypeHelpHoliday,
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
      ThSalarySettingsPage(
        isNewJob: isNewJob,
        showOvertimeRates: showOvertimeRates,
      );

  @override
  Widget buildSalaryCommonSection(BuildContext context) =>
      const ThSalaryCommonSection();

  @override
  List<OvertimeOverviewRow> buildOvertimeOverview(
    BuildContext context, {
    required List<WorkRecord> records,
    required int systemType,
  }) {
    final buckets = <int, _ThOverviewBucket>{};
    final nightBucket = _ThOverviewBucket();

    for (final r in records) {
      if (r.isDeleted != 0) continue;
      if (r.leaveType != null && (r.leaveDuration ?? 0) > 0) continue;

      final lnHours = (r.lateNightDuration ?? 0) / 60.0;
      final lnIncome = r.lateNightWage ?? 0.0;
      if (lnHours > 0 || lnIncome > 0) {
        nightBucket.add(lnHours, lnIncome);
      }

      // overtimeWage 已含深夜；日类型桶扣掉深夜，避免与深夜行重复。
      final otHours = (r.overtimeDuration ?? 0) / 60.0;
      final dayOtIncome =
          ((r.overtimeWage ?? 0.0) - lnIncome).clamp(0.0, double.infinity);
      if (otHours <= 0 && dayOtIncome <= 0) continue;

      final type = ThLabels.normalizeWorkDayType(
        r.workDayType ?? WorkDayTypeConstants.normalDay,
      );
      buckets.putIfAbsent(type, _ThOverviewBucket.new).add(otHours, dayOtIncome);
    }

    final rows = <OvertimeOverviewRow>[];
    for (final def in workDayTypeDefs) {
      final bucket = buckets[def.value];
      if (bucket == null) continue;
      if (bucket.hours <= 0 && bucket.income <= 0) continue;
      rows.add(OvertimeOverviewRow(
        label: getOvertimeLabel(context, def.value),
        hours: bucket.hours,
        income: bucket.income,
      ));
    }
    if (nightBucket.hours > 0 || nightBucket.income > 0) {
      rows.add(OvertimeOverviewRow(
        label: ThLabels.overtimeLabelNight,
        hours: nightBucket.hours,
        income: nightBucket.income,
      ));
    }
    return rows;
  }

  @override
  String getWorkSystemDescription(BuildContext context, int workSystemType) {
    final l10n = AppLocalizations.of(context)!;
    switch (workSystemType) {
      case WorkSystemConstants.monthlySalaryOvertimeOnly:
        return l10n.workSystemDescription0Th;
      case WorkSystemConstants.fullTimeRecord:
        return l10n.workSystemDescription2Th;
      case WorkSystemConstants.hourlyWage:
        return l10n.workSystemDescription1Th;
      default:
        return l10n.workSystemDescription0Th;
    }
  }
}

class _ThOverviewBucket {
  double hours = 0;
  double income = 0;

  void add(double h, double i) {
    hours += h;
    income += i;
  }
}
