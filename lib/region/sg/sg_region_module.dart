import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';

import '../../db/pref_helper.dart';
import '../../models/work_record.dart';
import '../../utils/holiday_calendar_helper.dart';
import '../../utils/money_format_helper.dart';
import '../../utils/salary_config.dart';
import '../../utils/work_day_type_constants.dart';
import '../../utils/work_system_constants.dart';
import '../overtime_overview_row.dart';
import '../region_module.dart';
import 'hourly_wage_cal_sg.dart';
import 'monthly_wage_cal_sg.dart';
import 'salary_common_section_sg.dart';
import 'salary_settings_page_sg.dart';
import 'sg_default_salary_items.dart';
import 'sg_job_overtime_rates_editor.dart';
import 'sg_labels.dart';
import 'sg_overtime_rates.dart';
import 'sg_salary_params.dart';

class SgRegionModule extends RegionModule {
  final HolidayCalendarHelper _holidays =
      HolidayCalendarHelper(assetPath: HolidayAssets.sg);

  SgOvertimeRates _globalRates = SgOvertimeRates.legalDefaults;
  SgOvertimeRates? _ratesOverride;
  final Map<String, SgOvertimeRates> _jobRatesById = {};
  final Map<String, SgOvertimeRates> _jobRatesByName = {};
  final Map<String, double> _jobDailyById = {};
  final Map<String, double> _jobDailyByName = {};
  double _dailyRate = 0.0;

  SgOvertimeRates get _rates => _ratesOverride ?? _globalRates;
  double get dailyRate => _dailyRate;

  static const _moneyFormatPolicy = MoneyFormatPolicy(
    locale: 'en_SG',
    currencyCode: 'SGD',
    currencySymbol: 'S\$',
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
      SgDefaultSalaryItems.defaultDeductionItems
          .map((item) => Map<String, dynamic>.from(item))
          .toList();

  @override
  List<Map<String, dynamic>> get defaultAllowanceItems =>
      SgDefaultSalaryItems.defaultAllowanceItems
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
    _globalRates = await SgOvertimeRates.load();
    await _reloadJobRatesCache();
    await _reloadDailyRate();
  }

  Future<void> _reloadDailyRate() async {
    final config = await SalaryConfig.load();
    final monthly = SalaryConfig.getMonthlySalary(config);
    final hourly = SalaryConfig.getHourlySalary(config);
    _dailyRate = await SgSalaryParams.resolveDailySalary(
      monthlySalary: monthly,
      hourlySalary: hourly,
    );
  }

  @override
  Future<void> onCountryLeaving() async {
    await SgOvertimeRates.clearPersisted();
    await SgSalaryParams.clearPersisted();
  }

  Future<void> _reloadJobRatesCache() async {
    final jobs = await PrefHelper().getHourlyWageJobs();
    _jobRatesById.clear();
    _jobRatesByName.clear();
    _jobDailyById.clear();
    _jobDailyByName.clear();
    for (final job in jobs) {
      final rates =
          SgOvertimeRates.fromJobMap(job, fallback: _globalRates);
      final id = (job['id'] as String?)?.trim();
      final name = (job['name'] as String?)?.trim();
      if (id != null && id.isNotEmpty) _jobRatesById[id] = rates;
      if (name != null && name.isNotEmpty) _jobRatesByName[name] = rates;

      final daily = (job['dailyBasicRate'] as num?)?.toDouble() ?? 0.0;
      if (daily > 0) {
        if (id != null && id.isNotEmpty) _jobDailyById[id] = daily;
        if (name != null && name.isNotEmpty) _jobDailyByName[name] = daily;
      }
    }
  }

  double _dailyForJob({
    String? jobId,
    String? jobName,
    WorkRecord? record,
  }) {
    final id = (jobId ?? record?.jobId)?.trim();
    final name = (jobName ?? record?.jobname)?.trim();
    if (id != null && id.isNotEmpty) {
      final byId = _jobDailyById[id];
      if (byId != null && byId > 0) return byId;
    }
    if (name != null && name.isNotEmpty) {
      final byName = _jobDailyByName[name];
      if (byName != null && byName > 0) return byName;
    }
    return _dailyRate;
  }

  SgOvertimeRates _ratesForJob({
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
    final rates = SgOvertimeRates.fromJobMap(
      jobRatesFields,
      fallback: _globalRates,
    );
    return SgJobOvertimeRatesEditor(
      rates: rates,
      onChanged: (next) => onChanged(next.toJobFields()),
    );
  }

  @override
  bool get jobOvertimeRatesEditorHasOwnSection => true;

  @override
  Future<({List<Map<String, dynamic>> jobs, bool changed})>
      ensureJobOvertimeRates(List<Map<String, dynamic>> jobs) async {
    final global = await SgOvertimeRates.load();
    var changed = false;
    final out = <Map<String, dynamic>>[];
    for (final job in jobs) {
      final copy = Map<String, dynamic>.from(job);
      if (SgOvertimeRates.fromMap(copy) == null) {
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
        fn: () => HourlyWageCalSG.calculateHourlyWageAndOvertime(
          workDayType: workDayType,
          totalHours: totalHours,
          agreedHourlyWage: agreedHourlyWage,
          overtimeBaseHourlyWage: overtimeBaseHourlyWage,
          normalHours: normalHours,
          dailyRate: _dailyForJob(
            jobId: jobId,
            jobName: jobName,
            record: record,
          ),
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
      _withJobRates(
        jobId: jobId,
        jobName: jobName,
        record: record,
        fn: () => MonthlyWageCalSG.calculateMonthlyWageAndOvertime(
          workDayType: workDayType,
          totalHours: totalHours,
          hourlySalary: hourlySalary,
          normalHours: normalHours,
          dailyRate: _dailyForJob(
            jobId: jobId,
            jobName: jobName,
            record: record,
          ),
          rates: _rates,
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
    return SgLabels.monthlyFormula(workDayType, rates: _globalRates);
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
    final type = SgLabels.normalizeWorkDayType(workDayType);
    // Rest / Off：整日加给 → 全部工时计入「加班时长」。
    if (type == WorkDayTypeConstants.scheduledOff ||
        type == WorkDayTypeConstants.mandatoryOff) {
      return durationMinutes;
    }
    // 平日 / 公假：加班时长 = 超出应工时；公假额外日薪是金额、不计入分钟。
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
    return SgLabels.hourlyRule(
      workDayType,
      rates: _ratesForJob(jobId: jobId, jobName: jobName),
    );
  }

  @override
  bool get supportsLateNightOvertime => false;

  @override
  int calculateBreakMinutes(int totalMinutes) {
    // MOM：连续工作一般不超过 6 小时须休息；综合记录按 ≥6h 扣 45 分。
    if (totalMinutes >= 360) return 45;
    return 0;
  }

  @override
  bool get supportsEmergencyAttendance => false;

  @override
  List<WorkDayTypeDef> get workDayTypeDefs => const [
        WorkDayTypeDef(
          value: WorkDayTypeConstants.normalDay,
          label: SgLabels.dayTypeNormal,
          overtimeLabel: SgLabels.overtimeLabelNormal,
          helpText: SgLabels.dayTypeHelpNormal,
        ),
        WorkDayTypeDef(
          value: WorkDayTypeConstants.mandatoryOff,
          label: SgLabels.dayTypeOff,
          overtimeLabel: SgLabels.overtimeLabelOff,
          helpText: SgLabels.dayTypeHelpOff,
        ),
        WorkDayTypeDef(
          value: WorkDayTypeConstants.scheduledOff,
          label: SgLabels.dayTypeRest,
          overtimeLabel: SgLabels.overtimeLabelRest,
          helpText: SgLabels.dayTypeHelpRest,
        ),
        WorkDayTypeDef(
          value: WorkDayTypeConstants.publicHoliday,
          label: SgLabels.dayTypeHoliday,
          overtimeLabel: SgLabels.overtimeLabelHoliday,
          helpText: SgLabels.dayTypeHelpHoliday,
          isWeeklyAssignable: false,
        ),
      ];

  @override
  Map<int, int> get defaultWeekdayTypeMap => const {
        // 五天制：一～五工作；周六 Off day（非法定 rest）；周日 Rest day。
        1: WorkDayTypeConstants.normalDay,
        2: WorkDayTypeConstants.normalDay,
        3: WorkDayTypeConstants.normalDay,
        4: WorkDayTypeConstants.normalDay,
        5: WorkDayTypeConstants.normalDay,
        6: WorkDayTypeConstants.mandatoryOff,
        7: WorkDayTypeConstants.scheduledOff,
      };

  @override
  Widget buildSalarySettingsPage({
    bool isNewJob = false,
    bool showOvertimeRates = true,
  }) =>
      SgSalarySettingsPage(
        isNewJob: isNewJob,
        showOvertimeRates: showOvertimeRates,
      );

  @override
  Widget buildSalaryCommonSection(BuildContext context) =>
      const SgSalaryCommonSection();

  @override
  List<OvertimeOverviewRow> buildOvertimeOverview(
    BuildContext context, {
    required List<WorkRecord> records,
    required int systemType,
  }) {
    final buckets = <int, _SgOverviewBucket>{};

    for (final r in records) {
      if (r.isDeleted != 0) continue;
      if (r.leaveType != null && (r.leaveDuration ?? 0) > 0) continue;

      final otHours = (r.overtimeDuration ?? 0) / 60.0;
      final dayOtIncome = (r.overtimeWage ?? 0.0).clamp(0.0, double.infinity);
      if (otHours <= 0 && dayOtIncome <= 0) continue;

      // 概览按标签分桶；不 normalize 折叠 Off / Rest。
      final type = r.workDayType ?? WorkDayTypeConstants.normalDay;
      buckets.putIfAbsent(type, _SgOverviewBucket.new).add(otHours, dayOtIncome);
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
    return rows;
  }

  @override
  String getWorkSystemDescription(BuildContext context, int workSystemType) {
    final l10n = AppLocalizations.of(context)!;
    switch (workSystemType) {
      case WorkSystemConstants.monthlySalaryOvertimeOnly:
        return l10n.workSystemDescription0Sg;
      case WorkSystemConstants.fullTimeRecord:
        return l10n.workSystemDescription2Sg;
      case WorkSystemConstants.hourlyWage:
        return l10n.workSystemDescription1Sg;
      default:
        return l10n.workSystemDescription0Sg;
    }
  }
}

class _SgOverviewBucket {
  double hours = 0;
  double income = 0;

  void add(double h, double i) {
    hours += h;
    income += i;
  }
}
