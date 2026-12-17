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
import 'contract_job_overtime_rates_editor.dart';
import 'contract_l10n.dart';
import 'contract_overtime_calculator.dart';
import 'contract_overtime_rates.dart';
import 'contract_region_profile.dart';
import 'contract_salary_common_section.dart';
import 'contract_salary_settings_page.dart';

/// 合约制加班地区通用模块（香港等通过 [ContractRegionProfile] 配置）。
class ContractOvertimeRegionModule extends RegionModule {
  ContractOvertimeRates _globalRates;
  ContractOvertimeRates? _ratesOverride;
  final Map<String, ContractOvertimeRates> _jobRatesById = {};
  final Map<String, ContractOvertimeRates> _jobRatesByName = {};

  ContractOvertimeRegionModule(this.profile)
      : _holidays = profile.holidayAssetPath != null
            ? HolidayCalendarHelper(assetPath: profile.holidayAssetPath!)
            : null,
        _globalRates = ContractOvertimeRates.defaults(profile.prefsPrefix);

  final ContractRegionProfile profile;
  final HolidayCalendarHelper? _holidays;

  ContractOvertimeRates get _rates => _ratesOverride ?? _globalRates;

  @override
  MoneyFormatPolicy get moneyFormatPolicy => profile.moneyFormatPolicy;

  @override
  double get standardHoursPerDay => 8.0;

  @override
  List<int> get supportedWorkSystemTypes => const [
        WorkSystemConstants.monthlySalaryOvertimeOnly,
        WorkSystemConstants.fullTimeRecord,
        WorkSystemConstants.hourlyWage,
      ];

  @override
  List<Map<String, dynamic>> get defaultDeductionItems =>
      profile.defaultDeductionItems
          .map((e) => Map<String, dynamic>.from(e))
          .toList();

  @override
  List<Map<String, dynamic>> get defaultAllowanceItems =>
      profile.defaultAllowanceItems
          .map((e) => Map<String, dynamic>.from(e))
          .toList();

  @override
  bool isHoliday(DateTime date) => _holidays?.isHoliday(date) ?? false;

  @override
  Future<int> detectWorkDayType(
    DateTime date,
    Map<String, dynamic> salaryConfig,
  ) async {
    if (_holidays != null && _holidays.isHoliday(date)) {
      return WorkDayTypeConstants.publicHoliday;
    }
    final weekdayTypeMap =
        SalaryConfig.getWeekdayTypeMap(salaryConfig, defaultWeekdayTypeMap);
    return weekdayTypeMap[date.weekday] ?? WorkDayTypeConstants.normalDay;
  }

  @override
  Future<void> initialize() async {
    await _holidays?.initialize();
    await refreshRuntimeSettings();
  }

  @override
  Future<void> refreshRuntimeSettings() async {
    _globalRates = await ContractOvertimeRates.defaults(profile.prefsPrefix)
        .load();
    await _reloadJobRatesCache();
  }

  @override
  Future<void> onCountryLeaving() async {
    await ContractOvertimeRates.clearPersisted(profile.prefsPrefix);
  }

  Future<void> _reloadJobRatesCache() async {
    final jobs = await PrefHelper().getHourlyWageJobs();
    _jobRatesById.clear();
    _jobRatesByName.clear();
    for (final job in jobs) {
      final rates = ContractOvertimeRates.fromJobMap(
        profile.prefsPrefix,
        job,
        fallback: _globalRates,
      );
      final id = (job['id'] as String?)?.trim();
      final name = (job['name'] as String?)?.trim();
      if (id != null && id.isNotEmpty) _jobRatesById[id] = rates;
      if (name != null && name.isNotEmpty) _jobRatesByName[name] = rates;
    }
  }

  ContractOvertimeRates _ratesForJob({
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
      ContractOvertimeRates.defaults(profile.prefsPrefix).toJobFields();

  @override
  Future<({List<Map<String, dynamic>> jobs, bool changed})>
      ensureJobOvertimeRates(List<Map<String, dynamic>> jobs) async {
    final global =
        await ContractOvertimeRates.defaults(profile.prefsPrefix).load();
    var changed = false;
    final out = <Map<String, dynamic>>[];
    for (final job in jobs) {
      final copy = Map<String, dynamic>.from(job);
      if (ContractOvertimeRates.fromMap(profile.prefsPrefix, copy) == null) {
        copy.addAll(global.toJobFields());
        changed = true;
      }
      out.add(copy);
    }
    return (jobs: out, changed: changed);
  }

  @override
  Widget? buildJobOvertimeRatesEditor({
    required Map<String, dynamic> jobRatesFields,
    required ValueChanged<Map<String, dynamic>> onChanged,
  }) {
    final rates = ContractOvertimeRates.fromJobMap(
          profile.prefsPrefix,
          jobRatesFields,
          fallback: _globalRates,
        );
    return ContractJobOvertimeRatesEditor(
      profile: profile,
      rates: rates,
      onChanged: (next) => onChanged(next.toJobFields()),
    );
  }

  @override
  bool get jobOvertimeRatesEditorHasOwnSection => true;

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
      fn: () => ContractOvertimeCalculator.calculateHourly(
        workDayType: workDayType,
        totalHours: totalHours,
        agreedHourlyWage: agreedHourlyWage,
        overtimeBaseHourlyWage: overtimeBaseHourlyWage,
        normalHours: normalHours,
        lateNightHours: lateNightHours,
        rates: _rates,
        formatMoney: formatMoney,
      ),
    );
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
  }) {
    return _withJobRates(
      jobId: jobId,
      jobName: jobName,
      record: record,
      fn: () => ContractOvertimeCalculator.calculateMonthly(
        workDayType: workDayType,
        totalHours: totalHours,
        hourlySalary: hourlySalary,
        normalHours: normalHours,
        lateNightHours: lateNightHours,
        rates: _rates,
        formatMoney: formatMoney,
      ),
    );
  }

  @override
  Map<String, dynamic> calculateMonthlyThresholdOvertime({
    required int year,
    required int month,
    required double overtimeHours,
    required double hourlySalary,
    required List<WorkRecord> monthRecords,
    double contractHours = 0.0,
  }) =>
      const {
        'overtimeWage': 0.0,
        'overtimeWageFormula': '',
      };

  @override
  String getMonthlyOvertimeRuleDescription(
    BuildContext context,
    int workDayType, {
    bool isEmergency = false,
  }) =>
      AppLocalizations.of(context)!.contractMonthlyRuleFor(workDayType);

  @override
  String getHourlyOvertimeRuleDescription(
    BuildContext context,
    int workDayType, {
    String? jobId,
    String? jobName,
  }) =>
      AppLocalizations.of(context)!.contractHourlyRuleFor(workDayType);

  @override
  String getLateNightOvertimeRuleDescription(BuildContext context) =>
      _globalRates.nightPremiumEnabled
          ? AppLocalizations.of(context)!.contractNightRule
          : '';

  @override
  bool get supportsEmergencyAttendance => false;

  @override
  bool get supportsLateNightOvertime =>
      _globalRates.nightPremiumEnabled ||
      _jobRatesById.values.any((r) => r.nightPremiumEnabled) ||
      _jobRatesByName.values.any((r) => r.nightPremiumEnabled);

  @override
  bool isLateNightOvertimeEnabled({String? jobId, String? jobName}) =>
      _ratesForJob(jobId: jobId, jobName: jobName).nightPremiumEnabled;

  @override
  String getLateNightWorkFieldLabel(BuildContext context) =>
      AppLocalizations.of(context)!.contractLateNightFieldLabel;

  @override
  ({int startMinutes, int endMinutes}) get lateNightWindowMinutes => (
        startMinutes: _rates.nightStartMinutes,
        endMinutes: _rates.nightEndMinutes,
      );

  @override
  ({int startMinutes, int endMinutes}) lateNightWindowMinutesFor({
    String? jobId,
    String? jobName,
  }) {
    final r = _ratesForJob(jobId: jobId, jobName: jobName);
    return (
      startMinutes: r.nightStartMinutes,
      endMinutes: r.nightEndMinutes,
    );
  }

  @override
  int calculateBreakMinutes(int totalMinutes) => 0;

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
    if (workDayType == WorkDayTypeConstants.scheduledOff ||
        workDayType == WorkDayTypeConstants.publicHoliday) {
      return durationMinutes;
    }
    return super.calculateHourlyOvertimeMinutes(
      workDayType: workDayType,
      durationMinutes: durationMinutes,
      normalHours: normalHours,
      record: record,
      date: date,
      jobId: jobId,
      jobName: jobName,
    );
  }

  @override
  List<WorkDayTypeDef> get workDayTypeDefs => const [
        // label / overtimeLabel 仅作结构占位；展示文案走下方 l10n 覆盖方法。
        WorkDayTypeDef(
          value: WorkDayTypeConstants.normalDay,
          label: '',
          overtimeLabel: '',
          helpText: 'A regular working day',
        ),
        WorkDayTypeDef(
          value: WorkDayTypeConstants.scheduledOff,
          label: '',
          overtimeLabel: '',
          helpText: 'A scheduled rest day; work uses rest-day overtime rates',
        ),
        WorkDayTypeDef(
          value: WorkDayTypeConstants.publicHoliday,
          label: '',
          overtimeLabel: '',
          helpText: 'A statutory / public holiday',
          isWeeklyAssignable: false,
        ),
      ];

  @override
  List<WorkDayTypeHelpItem> workDayTypeHelpItems(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final zh = Localizations.localeOf(context).languageCode == 'zh';
    return [
      WorkDayTypeHelpItem(
        label: l10n.contractDayTypeWeekday,
        helpText: zh ? '一般上班日' : 'A regular working day',
      ),
      WorkDayTypeHelpItem(
        label: l10n.contractDayTypeRestDay,
        helpText: zh
            ? '合约约定的休息日；当天出勤按休息日加班费率计算'
            : 'A rest day in your contract; work that day uses rest-day OT rates',
      ),
      WorkDayTypeHelpItem(
        label: l10n.contractDayTypeHoliday,
        helpText: zh
            ? '法定假日等应放假日'
            : 'A public / statutory holiday',
      ),
    ];
  }

  @override
  String getWorkDayTypeLabel(BuildContext context, int type) =>
      AppLocalizations.of(context)!.contractDayTypeLabel(type);

  @override
  String getOvertimeLabel(BuildContext context, int? type) =>
      AppLocalizations.of(context)!
          .contractOvertimeLabel(type ?? WorkDayTypeConstants.normalDay);

  @override
  List<Map<String, dynamic>> getWorkDayTypes(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return workDayTypeDefs
        .map((d) => {
              'value': d.value,
              'label': l10n.contractDayTypeLabel(d.value),
            })
        .toList();
  }

  @override
  List<Map<String, dynamic>> getWeeklyDayTypeOptions(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return workDayTypeDefs
        .where((d) => d.isWeeklyAssignable)
        .map((d) => {
              'value': d.value,
              'label': l10n.contractDayTypeLabel(d.value),
            })
        .toList();
  }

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
      ContractSalarySettingsPage(
        profile: profile,
        isNewJob: isNewJob,
        showOvertimeRates: showOvertimeRates,
      );

  @override
  Widget buildSalaryCommonSection(BuildContext context) =>
      ContractSalaryCommonSection(profile: profile);

  @override
  List<OvertimeOverviewRow> buildOvertimeOverview(
    BuildContext context, {
    required List<WorkRecord> records,
    required int systemType,
  }) {
    final buckets = <int, _ContractOverviewBucket>{};
    final nightBucket = _ContractOverviewBucket();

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
      if (otHours > 0 || dayOtIncome > 0) {
        final type = r.workDayType ?? WorkDayTypeConstants.normalDay;
        buckets
            .putIfAbsent(type, _ContractOverviewBucket.new)
            .add(otHours, dayOtIncome);
      }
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
        label: AppLocalizations.of(context)!.contractOvertimeLabelNight,
        hours: nightBucket.hours,
        income: nightBucket.income,
      ));
    }
    return rows;
  }

  @override
  String getWorkSystemDescription(BuildContext context, int workSystemType) {
    final l10n = AppLocalizations.of(context)!;
    return l10n.workSystemDescriptionForContract(profile.country, workSystemType);
  }
}

class _ContractOverviewBucket {
  double hours = 0;
  double income = 0;

  void add(double h, double i) {
    hours += h;
    income += i;
  }
}
