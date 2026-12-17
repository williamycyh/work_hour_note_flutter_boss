import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import '../region_module.dart';
import '../overtime_overview_row.dart';
import '../../models/work_record.dart';
import '../../db/pref_helper.dart';
import 'tw_default_salary_items.dart';
import '../../utils/holiday_calendar_helper.dart';
import 'hourly_wage_cal_tw.dart';
import 'monthly_wage_cal_tw.dart';
import 'salary_settings_page_tw.dart';
import 'salary_common_section_tw.dart';
import 'tw_job_overtime_rates_editor.dart';
import '../../utils/work_day_type_constants.dart';
import '../../utils/work_system_constants.dart';
import '../../utils/salary_config.dart';
import '../../utils/money_format_helper.dart';
import 'tw_labels.dart';
import 'tw_overtime_rate_breakdown.dart';
import 'tw_overtime_rates.dart';

class TwRegionModule extends RegionModule {
  final HolidayCalendarHelper _holidays =
      HolidayCalendarHelper(assetPath: HolidayAssets.tw);

  TwOvertimeRates _globalRates = TwOvertimeRates.legalDefaults;
  TwOvertimeRates? _ratesOverride;
  final Map<String, TwOvertimeRates> _jobRatesById = {};
  final Map<String, TwOvertimeRates> _jobRatesByName = {};

  TwOvertimeRates get _rates => _ratesOverride ?? _globalRates;

  static const _moneyFormatPolicy = MoneyFormatPolicy(
    locale: 'zh_TW',
    currencyCode: 'TWD',
    currencySymbol: 'NT\$',
    fractionDigits: 0, // 展示取整；计算/存储仍保留小数精度
  );

  @override
  MoneyFormatPolicy get moneyFormatPolicy => _moneyFormatPolicy;

  @override
  double get standardHoursPerDay => 8.0;

  @override
  bool get supportsSpecialLeave => true;

  @override
  bool get supportsCompensatoryLeave => true;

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
      TwDefaultSalaryItems.defaultDeductionItems
          .map((item) => Map<String, dynamic>.from(item))
          .toList();

  @override
  List<Map<String, dynamic>> get defaultAllowanceItems =>
      TwDefaultSalaryItems.defaultAllowanceItems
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
    _globalRates = await TwOvertimeRates.load();
    await _reloadJobRatesCache();
  }

  @override
  Future<void> onCountryLeaving() async {
    await TwOvertimeRates.clearPersisted();
  }

  /// 月薪 / 未指定工作时的全局倍率。
  TwOvertimeRates get overtimeRates => _globalRates;

  Future<void> _reloadJobRatesCache() async {
    final jobs = await PrefHelper().getHourlyWageJobs();
    _jobRatesById.clear();
    _jobRatesByName.clear();
    for (final job in jobs) {
      final rates =
          TwOvertimeRates.fromJobMap(job, fallback: _globalRates);
      final id = (job['id'] as String?)?.trim();
      final name = (job['name'] as String?)?.trim();
      if (id != null && id.isNotEmpty) _jobRatesById[id] = rates;
      if (name != null && name.isNotEmpty) _jobRatesByName[name] = rates;
    }
  }

  TwOvertimeRates _ratesForJob({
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
    final rates = TwOvertimeRates.fromJobMap(
      jobRatesFields,
      fallback: _globalRates,
    );
    return TwJobOvertimeRatesEditor(
      rates: rates,
      onChanged: (next) => onChanged(next.toJobFields()),
    );
  }

  @override
  bool get jobOvertimeRatesEditorHasOwnSection => true;

  @override
  Future<({List<Map<String, dynamic>> jobs, bool changed})>
      ensureJobOvertimeRates(List<Map<String, dynamic>> jobs) async {
    final global = await TwOvertimeRates.load();
    var changed = false;
    final out = <Map<String, dynamic>>[];
    for (final job in jobs) {
      final copy = Map<String, dynamic>.from(job);
      if (TwOvertimeRates.fromMap(copy) == null) {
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
        fn: () => HourlyWageCalTW.calculateHourlyWageAndOvertime(
          workDayType: workDayType,
          totalHours: totalHours,
          agreedHourlyWage: agreedHourlyWage,
          overtimeBaseHourlyWage: overtimeBaseHourlyWage,
          currencySymbol: moneyFormatPolicy.currencySymbol,
          normalHours: normalHours,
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
      isEmergency
          ? MonthlyWageCalTW.calculateEmergencyAttendanceOvertime(
              workDayType: workDayType,
              totalHours: totalHours,
              hourlySalary: hourlySalary,
              normalHours: normalHours,
              rates: _globalRates,
            )
          : MonthlyWageCalTW.calculateMonthlyWageAndOvertime(
              workDayType: workDayType,
              totalHours: totalHours,
              hourlySalary: hourlySalary,
              normalHours: normalHours,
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
    // 台湾暂未开放月度加班计算，加班费暂按 0 处理
    return {
      'overtimeWage': 0.0,
      'overtimeWageFormula': '',
    };
  }

  @override
  String getMonthlyOvertimeRuleDescription(
      BuildContext context, int workDayType,
      {bool isEmergency = false}) {
    return TwLabels.monthlyFormula(
      workDayType,
      rates: _globalRates,
      isEmergency: isEmergency,
    );
  }

  /// 时薪制加班分钟：休息日全算加班；休假日/例假日未填应上班时按 8h 扣减（与旧版弹窗默认一致）。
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
    if (workDayType == WorkDayTypeConstants.scheduledOff) {
      return durationMinutes;
    }
    var effectiveNormal = normalHours;
    if (normalHours <= 0 &&
        (workDayType == WorkDayTypeConstants.publicHoliday ||
            workDayType == WorkDayTypeConstants.mandatoryOff)) {
      effectiveNormal = standardHoursPerDay;
    }
    final normalMinutes = (effectiveNormal * 60).round();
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
    return TwLabels.hourlyRule(workDayType, rates: rates);
  }

  /// TW 劳基法：未满4h不扣，4h以上未满8h扣30min，8h以上扣60min
  @override
  int calculateBreakMinutes(int totalMinutes) {
    if (totalMinutes >= 480) return 60;
    if (totalMinutes >= 240) return 30;
    return 0;
  }

  @override
  bool get supportsEmergencyAttendance => true;

  @override
  List<WorkDayTypeDef> get workDayTypeDefs => const [
        WorkDayTypeDef(
          value: WorkDayTypeConstants.normalDay,
          label: '平日',
          overtimeLabel: '平日加班',
          helpText: '一般上班日',
        ),
        WorkDayTypeDef(
          value: WorkDayTypeConstants.scheduledOff,
          label: '休息日',
          overtimeLabel: '休息日加班',
          helpText: '約定休息日（常見週六）；出勤按休息日加班計',
        ),
        WorkDayTypeDef(
          value: WorkDayTypeConstants.publicHoliday,
          label: '國定假日',
          overtimeLabel: '國定假日加班',
          helpText: '國定假日等應放假日',
          isWeeklyAssignable: false,
        ),
        WorkDayTypeDef(
          value: WorkDayTypeConstants.mandatoryOff,
          label: '例假日',
          overtimeLabel: '例假日加班',
          helpText: '每週強制休息日（常見週日）；原則上不應出勤',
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
        7: WorkDayTypeConstants.mandatoryOff,
      };

  @override
  Widget buildSalarySettingsPage({
    bool isNewJob = false,
    bool showOvertimeRates = true,
  }) =>
      TwSalarySettingsPage(
        isNewJob: isNewJob,
        showOvertimeRates: showOvertimeRates,
      );

  @override
  Widget buildSalaryCommonSection(BuildContext context) =>
      const TwSalaryCommonSection();

  @override
  List<OvertimeOverviewRow> buildOvertimeOverview(
    BuildContext context, {
    required List<WorkRecord> records,
    required int systemType,
  }) {
    final buckets = <int, _TwOverviewBucket>{};

    for (final r in records) {
      if (r.isDeleted != 0) continue;
      if (r.leaveType != null && (r.leaveDuration ?? 0) > 0) continue;

      final otHours = (r.overtimeDuration ?? 0) / 60.0;
      final otIncome = r.overtimeWage ?? 0.0;
      if (otHours <= 0 && otIncome <= 0) continue;

      final type = r.workDayType ?? WorkDayTypeConstants.normalDay;
      buckets.putIfAbsent(type, _TwOverviewBucket.new).add(otHours, otIncome);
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
  List<OvertimeOverviewRow> buildOvertimeRateOverview(
    BuildContext context, {
    required List<WorkRecord> records,
    required int systemType,
  }) {
    return TwOvertimeRateBreakdown.buildRows(
      records: records,
      systemType: systemType,
      ratesForRecord: (r) => _ratesForJob(record: r),
    );
  }

  @override
  String getWorkSystemDescription(BuildContext context, int workSystemType) {
    final l10n = AppLocalizations.of(context)!;
    switch (workSystemType) {
      case WorkSystemConstants.monthlySalaryOvertimeOnly:
        return l10n.workSystemDescription0Tw;
      case WorkSystemConstants.fullTimeRecord:
        return l10n.workSystemDescription2Tw;
      case WorkSystemConstants.hourlyWage:
        return l10n.workSystemDescription1Tw;
      case WorkSystemConstants.monthlyThresholdOvertime:
        return l10n.workSystemDescription3Tw;
      default:
        return l10n.workSystemDescription0Tw;
    }
  }
}

class _TwOverviewBucket {
  double hours = 0;
  double income = 0;

  void add(double h, double i) {
    hours += h;
    income += i;
  }
}
