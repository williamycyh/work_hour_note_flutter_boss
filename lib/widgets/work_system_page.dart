import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import '../pages/settings/hourly_wage_list_page.dart';
import '../pages/settings/break_deduction_settings_page.dart';
import '../pages/settings/shift_reminder_settings_page.dart';
import '../pages/settings/work_schedule_settings_page.dart';
import '../pages/schedule/schedule_page.dart';
import '../pages/statistics/leave_deduction_overview_page.dart';
import '../pages/monthly_standard_hours_page.dart';
import '../db/pref_helper.dart';
import '../utils/country_provider.dart';
import '../region/region_factory.dart';
import '../utils/work_system_title_helper.dart';
import '../utils/work_system_constants.dart';
import '../utils/work_day_type_constants.dart';
import '../utils/app_colors.dart';
import '../utils/app_text.dart';
import 'work_system_info_card.dart';
import '../utils/salary_config.dart';
import '../utils/work_pattern.dart';
import '../utils/pay_period_config.dart';
import '../utils/break_deduction_config.dart';
import '../utils/number_format_helper.dart';
import 'required_hours_picker.dart';
import '../pages/settings/pay_period_settings_page.dart';
import 'pay_period_settings_picker.dart';

class WorkSystemPage extends StatefulWidget {
  const WorkSystemPage({super.key});

  @override
  State<WorkSystemPage> createState() => _WorkSystemPageState();
}

class _WorkSystemPageState extends State<WorkSystemPage> {
  final PrefHelper _prefHelper = PrefHelper();

  Map<String, dynamic> _salaryConfig = {};
  int _workSystemType = WorkSystemConstants.monthlySalaryOvertimeOnly;
  bool _isLoading = true;
  List<Map<String, dynamic>> _hourlyWageJobs = [];
  String _breakDeductionSummary = '';
  bool _rosterMode = false;

  @override
  void initState() {
    super.initState();
    _loadData();
    CountryProvider.instance.addListener(_updateState);
  }

  @override
  void dispose() {
    CountryProvider.instance.removeListener(_updateState);
    super.dispose();
  }

  void _updateState() {
    if (mounted) setState(() {});
  }

  List<String> _getWeekdays() {
    return [
      AppLocalizations.of(context)!.weekdayMon,
      AppLocalizations.of(context)!.weekdayTue,
      AppLocalizations.of(context)!.weekdayWed,
      AppLocalizations.of(context)!.weekdayThu,
      AppLocalizations.of(context)!.weekdayFri,
      AppLocalizations.of(context)!.weekdaySat,
      AppLocalizations.of(context)!.weekdaySun,
    ];
  }

  Future<void> _loadData() async {
    final type = await _prefHelper.getWorkSystemType();
    final config = await SalaryConfig.load();
    List<Map<String, dynamic>> jobs = [];

    if (type == WorkSystemConstants.hourlyWage) {
      jobs = await _prefHelper.getHourlyWageJobs();
    }

    await BreakDeductionConfig.ensureLoaded();
    final rosterMode = await WorkPattern.isRoster();
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    final breakSummary = BreakDeductionConfig.summaryLabel(
      noneLabel: l10n.attendanceRestNoDeduct,
      customLabel: l10n.breakDeductionCustomRules,
      hoursSuffix: l10n.suffixHours,
      minutesSuffix: l10n.suffixMinute,
    );

    setState(() {
      _workSystemType = type;
      _salaryConfig = config;
      _hourlyWageJobs = jobs;
      _breakDeductionSummary = breakSummary;
      _rosterMode = rosterMode;
      _isLoading = false;
    });
  }

  Future<void> _setRosterMode(bool roster) async {
    await WorkPattern.saveRoster(roster);
    if (!mounted) return;
    setState(() => _rosterMode = roster);
  }

  Future<void> _updateWeekdayTypeMap(Map<int, int> map) async {
    _salaryConfig[SalaryConfig.weekdayTypeMap] = map;
    await SalaryConfig.saveWeekdayTypeMap(map);
    setState(() {});
  }

  void _showPayPeriodSettings() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => PayPeriodSettingsPage(
          workSystemType: _workSystemType,
        ),
      ),
    );
    await _loadData();
  }

  void _showWorkDayTypeSettingsDialog() {
    final Map<int, int> weekdayTypeMap = Map<int, int>.from(
      SalaryConfig.getWeekdayTypeMap(
        _salaryConfig,
        RegionFactory.current.defaultWeekdayTypeMap,
      ),
    );

    final dayTypeOptions =
        RegionFactory.current.getWeeklyDayTypeOptions(context);

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: AppColors.backgroundWhite,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              title: Text(
                AppLocalizations.of(context)!.settingWorkDays,
                style: AppText.pageTitle.copyWith(
                  color: const Color(0xFF111827),
                ),
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: 7,
                  itemBuilder: (context, index) {
                    final dayValue = index + 1;
                    final dayName = _getWeekdays()[index];
                    final currentType = weekdayTypeMap[dayValue] ??
                        WorkDayTypeConstants.normalDay;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: const Color(0xFFE5E7EB)),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 4),
                        title: Text(
                          dayName,
                          style: AppText.listTitle.copyWith(
                            fontSize: 15,
                            color: const Color(0xFF111827),
                          ),
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.backgroundLight,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: DropdownButton<int>(
                            value: currentType,
                            underline: Container(),
                            isDense: true,
                            icon: const Icon(Icons.arrow_drop_down,
                                color: Color(0xFF585E6A), size: 20),
                            style: AppText.body.copyWith(
                              color: const Color(0xFF111827),
                            ),
                            items: dayTypeOptions
                                .map((option) => DropdownMenuItem<int>(
                                      value: option['value'] as int,
                                      child: Text(option['label'] as String),
                                    ))
                                .toList(),
                            onChanged: (int? newValue) {
                              if (newValue == null) return;
                              setDialogState(() {
                                weekdayTypeMap[dayValue] = newValue;
                              });
                            },
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12)),
                  child: Text(
                    AppLocalizations.of(context)!.btnCancel,
                    style: AppText.button.copyWith(
                      color: const Color(0xFF585E6A),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    _updateWeekdayTypeMap(weekdayTypeMap);
                    Navigator.pop(context);
                  },
                  style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12)),
                  child: Text(
                    AppLocalizations.of(context)!.btnConfirm,
                    style: AppText.button.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
          body: Center(child: CircularProgressIndicator()));
    }

    final Map<int, int> weekdayTypeMap = Map<int, int>.from(
      (_salaryConfig[SalaryConfig.weekdayTypeMap] as Map?)
              ?.map((k, v) => MapEntry(k as int, v as int)) ??
          RegionFactory.current.defaultWeekdayTypeMap,
    );

    final payPeriodConfig = PayPeriodConfig.fromSalaryConfig(_salaryConfig);
    final attendanceText =
        payPeriodSummaryLabel(AppLocalizations.of(context)!, payPeriodConfig);

    final weekdays = _getWeekdays();
    final workDayNames = [
      for (var i = 1; i <= 7; i++)
        if (weekdayTypeMap[i] == WorkDayTypeConstants.normalDay) weekdays[i - 1]
    ];
    String workDayTypeSettingsText =
        '${AppLocalizations.of(context)!.labelWeekday}: ${workDayNames.join(AppLocalizations.of(context)!.separatorComma)}';


    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context)),
        title: Text(
          AppLocalizations.of(context)!.appBarTitleWorkSystem,
          style: AppText.pageTitle.copyWith(color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            _buildSectionHeader(
                AppLocalizations.of(context)!.sectionCurrentWorkSystem,
                // 老板版：固定全记录模式，隐藏切换工时模式按钮
                ),
            const SizedBox(height: 16),
            _buildStandardWorkCard(),
            const SizedBox(height: 24),
            _buildSectionHeader(
                AppLocalizations.of(context)!.sectionRelatedSettings),
            _buildSettingsCard(
              children: [
                  _buildSettingTile(
                    AppLocalizations.of(context)!.settingSalarySettings,
                    trailing: Expanded(child: _buildSalarySettingsTrailing()),
                    onTap: () async {
                      if (_workSystemType == WorkSystemConstants.hourlyWage) {
                        await Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) =>
                                    const HourlyWageListPage()));
                      } else {
                        await Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => RegionFactory.current
                                    .buildSalarySettingsPage()));
                      }
                      _loadData();
                    },
                  ),
                  _buildDivider(),
                  _buildSettingTile(
                    AppLocalizations.of(context)!.settingAttendanceCycle,
                    trailing: Expanded(
                        child: Text(attendanceText,
                            textAlign: TextAlign.end,
                            style: const TextStyle(
                                color: Color(0xFF585E6A), fontSize: 14))),
                    onTap: _showPayPeriodSettings,
                  ),
                  _buildDivider(),
                  if (_workSystemType ==
                      WorkSystemConstants.monthlyThresholdOvertime) ...[
                    _buildSettingTile(
                      AppLocalizations.of(context)!.labelMonthlyStandardHours,
                      trailing: Expanded(
                        child: Text(
                          '${formatRequiredHours(SalaryConfig.getMonthlyStandardHoursForMonth(_salaryConfig, DateTime.now().year, DateTime.now().month))}h',
                          textAlign: TextAlign.end,
                          style: const TextStyle(
                              color: Color(0xFF585E6A), fontSize: 14),
                        ),
                      ),
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const MonthlyStandardHoursPage(),
                          ),
                        );
                        _loadData();
                      },
                    ),
                    _buildDivider(),
                  ],
                  _buildSettingTile(
                    AppLocalizations.of(context)!.labelLeaveManagement,
                    trailing: const Expanded(child: SizedBox()),
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (ctx) =>
                              const LeaveDeductionOverviewPage(),
                        ),
                      );
                    },
                  ),
                  _buildDivider(),
                  _buildSettingTile(
                    AppLocalizations.of(context)!.breakDeductionTitle,
                    trailing: Expanded(
                      child: Text(
                        _breakDeductionSummary,
                        textAlign: TextAlign.end,
                        style: const TextStyle(
                            color: Color(0xFF585E6A), fontSize: 14),
                      ),
                    ),
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const BreakDeductionSettingsPage(),
                        ),
                      );
                      await BreakDeductionConfig.ensureLoaded();
                      if (!mounted) return;
                      final l10n = AppLocalizations.of(context)!;
                      setState(() {
                        _breakDeductionSummary =
                            BreakDeductionConfig.summaryLabel(
                          noneLabel: l10n.attendanceRestNoDeduct,
                          customLabel: l10n.breakDeductionCustomRules,
                          hoursSuffix: l10n.suffixHours,
                          minutesSuffix: l10n.suffixMinute,
                        );
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: SizedBox(
                width: double.infinity,
                child: SegmentedButton<bool>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment<bool>(
                      value: false,
                      label: Text(
                        AppLocalizations.of(context)!.workPatternFixed,
                      ),
                    ),
                    ButtonSegment<bool>(
                      value: true,
                      label: Text(
                        AppLocalizations.of(context)!.workPatternRoster,
                      ),
                    ),
                  ],
                  selected: {_rosterMode},
                  onSelectionChanged: (selected) {
                    if (selected.isEmpty) return;
                    _setRosterMode(selected.first);
                  },
                  style: SegmentedButton.styleFrom(
                    selectedBackgroundColor: AppColors.primary,
                    selectedForegroundColor: Colors.white,
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF585E6A),
                    side: const BorderSide(color: Color(0xFFE5E7EB)),
                    textStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: AppText.medium,
                    ),
                  ),
                ),
              ),
            ),
            _buildSettingsCard(
              children: [
                if (!_rosterMode) ...[
                  _buildSettingTile(
                    AppLocalizations.of(context)!.settingWorkDays,
                    trailing: Expanded(
                      child: Text(
                        workDayTypeSettingsText,
                        textAlign: TextAlign.end,
                        softWrap: true,
                        maxLines: 2,
                        style: const TextStyle(
                            color: Color(0xFF585E6A), fontSize: 14, height: 1.4),
                      ),
                    ),
                    onTap: _showWorkDayTypeSettingsDialog,
                  ),
                  if (_workSystemType != WorkSystemConstants.hourlyWage &&
                      _workSystemType !=
                          WorkSystemConstants.monthlyThresholdOvertime) ...[
                    _buildDivider(),
                    _buildSettingTile(
                      AppLocalizations.of(context)!.workScheduleTitle,
                      trailing: const Expanded(child: SizedBox()),
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const WorkScheduleSettingsPage(),
                          ),
                        );
                      },
                    ),
                  ],
                ] else ...[
                  _buildSettingTile(
                    AppLocalizations.of(context)!.scheduleManagementTitle,
                    trailing: const Expanded(child: SizedBox()),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SchedulePage(),
                        ),
                      );
                    },
                  ),
                  _buildDivider(),
                  _buildSettingTile(
                    AppLocalizations.of(context)!.shiftReminderSettingsEntry,
                    trailing: const Expanded(child: SizedBox()),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ShiftReminderSettingsPage(),
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, {Widget? trailing}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
              width: 4,
              height: 16,
              decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(2))),
          const SizedBox(width: 8),
          Expanded(
              child: Text(title,
                  style: AppText.sectionTitle.copyWith(
                    color: const Color(0xFF333333),
                  ))),
          if (trailing != null) trailing,
        ],
      ),
    );
  }

  Widget _buildStandardWorkCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: WorkSystemInfoCard(
        title: WorkSystemTitleHelper.getFullTitle(context, _workSystemType),
        formula: WorkSystemTitleHelper.getFormula(context, _workSystemType),
        description:
            WorkSystemTitleHelper.getDescription(context, _workSystemType),
        selected: true,
      ),
    );
  }

  Widget _buildSettingsCard({required List<Widget> children}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F000000),
            offset: Offset(0, 2),
            blurRadius: 4,
          ),
          BoxShadow(
            color: Color(0x00171A1F),
            offset: Offset(0, 0),
            blurRadius: 0,
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildSettingTile(String title,
      {required Widget trailing, VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        child: Row(
          children: [
            Text(title,
                style: AppText.listTitle.copyWith(
                  fontSize: 15,
                  color: const Color(0xFF111827),
                )),
            const SizedBox(width: 16),
            trailing,
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right,
                color: Color(0xFFD0D5DD), size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(
        height: 1,
        thickness: 0.5,
        indent: 16,
        endIndent: 16,
        color: Color(0xFFE5E7EB));
  }

  Widget _buildSalarySettingsTrailing() {
    if (_workSystemType == WorkSystemConstants.hourlyWage) {
      if (_hourlyWageJobs.isEmpty) {
        return Text(AppLocalizations.of(context)!.labelNoWorkRecords,
            textAlign: TextAlign.end,
            style: const TextStyle(color: Color(0xFF585E6A), fontSize: 14));
      }
      final firstJob = _hourlyWageJobs[0];
      final jobName = firstJob['name'] ?? '';
      final hourlyWage = (firstJob['agreedHourlyWage'] ?? 0.0) as num;
      return Text(
          '$jobName/${RegionFactory.current.currencySymbol}${NumberFormatHelper.formatAmountForInput(hourlyWage.toDouble())}/h',
          textAlign: TextAlign.end,
          style:
              const TextStyle(color: Color(0xFF585E6A), fontSize: 14));
    } else {
      final monthlySalary =
          SalaryConfig.getMonthlySalary(_salaryConfig);
      final hourlySalary = SalaryConfig.getHourlySalary(_salaryConfig);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
              AppLocalizations.of(context)!.displayMonthlySalary(
                RegionFactory.current.currencySymbol,
                NumberFormatHelper.formatAmountPlain(monthlySalary),
              ),
              style: const TextStyle(
                  color: Color(0xFF585E6A), fontSize: 14)),
          const SizedBox(height: 2),
          Text(
              AppLocalizations.of(context)!.displayHourlySalary(
                RegionFactory.current.currencySymbol,
                NumberFormatHelper.formatAmountForInput(hourlySalary),
              ),
              style: const TextStyle(
                  color: Color(0xFF585E6A), fontSize: 14)),
        ],
      );
    }
  }
}
