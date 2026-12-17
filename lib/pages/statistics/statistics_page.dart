import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/work_record.dart';
import '../../db/pref_helper.dart';
import 'overtime_statistics_view.dart';
import '../../widgets/monthly_salary_view.dart';
import '../../widgets/hourly_work_detail_view.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import '../../utils/app_colors.dart';
import '../../utils/work_system_constants.dart';
import '../../utils/salary_config.dart';
import '../../utils/pay_period_config.dart';
import '../../utils/pay_period_helper.dart';
import '../../utils/overtime_period_resolver.dart';
import '../../region/threshold_cycle_stats.dart';
import '../../utils/record_cycle_stats_helper.dart';
import '../../utils/work_records_cache.dart';
import '../../region/region_factory.dart';
import '../../region/overtime_overview_row.dart';
import '../../utils/dialog_field_config.dart';
import '../../utils/country_provider.dart';
import '../../region/us/us_overtime_rates.dart';
import '../../widgets/custom_view_range_sheet.dart';
import '../../widgets/pay_period_app_bar_title.dart';
import '../settings/pay_period_settings_page.dart';

class StatisticsPage extends StatefulWidget {
  final int? initialTabIndex;

  const StatisticsPage({super.key, this.initialTabIndex});

  @override
  State<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends State<StatisticsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final PrefHelper _prefHelper = PrefHelper();

  DateTime _currentDate = DateTime.now();
  int _activeSystemType =
      WorkSystemConstants.monthlySalaryOvertimeOnly; // 记录用户设置的工时制度类型

  // 各制度下的原始记录
  List<WorkRecord> _overtimeRecords = [];
  List<WorkRecord> _hourlyRecords = [];
  List<WorkRecord> _comprehensiveRecords = [];
  List<WorkRecord> _monthlyThresholdRecords = [];

  // 各制度下的配置
  Map<String, dynamic> _overtimeConfig = {};
  Map<String, dynamic> _hourlyConfig = {};
  Map<String, dynamic> _comprehensiveConfig = {};
  Map<String, dynamic> _monthlyThresholdConfig = {};

  bool _isLoading = true;

  // 统计结果（基于当前制度）
  double _totalIncome = 0;
  int _activeDays = 0;
  double _totalHours = 0;
  List<OvertimeOverviewRow> _overtimeOverviewRows = [];
  List<OvertimeOverviewRow> _overtimeRateOverviewRows = [];
  List<WorkRecord> _periodRecords = [];
  List<WorkRecord> _overtimePeriodRecords = [];

  // 変形労働時間制（mode 4）完整统计结果
  ThresholdCycleStats? _thresholdStats;

  // 时薪制：当前周期内存在的工作（按 id，兼容无 id 的旧数据）
  List<_HourlyJobFilterOption> _hourlyJobsForCurrentCycle = [];

  /// null = 全部；`id:xxx` / `name:yyy`
  String? _selectedHourlyJobKey;

  /// 时薪统计是否展示小费明细
  bool _showTipStat = false;

  PayPeriodConfig _payPeriodConfig = const PayPeriodConfig();

  /// 时薪明细页内「按周分组」用的周起始日（与结算周期边界分离）。
  int _hourlyDetailWeekStartWeekday = DateTime.monday;

  /// 临时自定义查看区间；null 表示按结算周期。
  DateTimeRange? _customViewRange;

  PayPeriodRange _effectiveRange() {
    if (_customViewRange != null) {
      return PayPeriodHelper.customRange(
        _customViewRange!.start,
        _customViewRange!.end,
      );
    }
    return PayPeriodHelper.containing(_payPeriodConfig, _currentDate);
  }

  PayPeriodRange _effectiveOvertimeRange(
    PayPeriodRange salaryRange,
    Map<String, dynamic> config,
  ) {
    if (_customViewRange != null) return salaryRange;
    if (_activeSystemType == WorkSystemConstants.monthlyThresholdOvertime) {
      return salaryRange;
    }
    return OvertimePeriodResolver.resolve(config, salaryRange);
  }

  Future<void> _pickViewRange() async {
    final payRange = PayPeriodHelper.containing(_payPeriodConfig, _currentDate);
    final result = await showCustomViewRangeSheet(
      context,
      initialStart: _customViewRange?.start ?? payRange.startDate,
      initialEnd: _customViewRange?.end ?? payRange.endDate,
    );
    if (result == null) return;
    setState(() {
      if (result.resetToPayPeriod) {
        _customViewRange = null;
      } else if (result.range != null) {
        _customViewRange = result.range;
      }
    });
    await _calculateAllStats();
  }

  Future<void> _openPayPeriodSettings() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PayPeriodSettingsPage(
          workSystemType: _activeSystemType,
        ),
      ),
    );
    await _loadAllData();
  }

  @override
  void initState() {
    super.initState();
    final initialIndex = widget.initialTabIndex ?? 0;
    _tabController =
        TabController(length: 2, vsync: this, initialIndex: initialIndex);
    _loadAllData();
  }

  Future<void> _loadAllData() async {
    setState(() => _isLoading = true);

    // 1. 当前制度只影响「算/展示侧重」；纪录一次查出、再按类型分桶。
    _activeSystemType = await _prefHelper.getWorkSystemType();
    final allRecords = await _prefHelper.getRecords();
    _overtimeRecords = allRecords
        .where((r) =>
            r.systemType == WorkSystemConstants.monthlySalaryOvertimeOnly)
        .toList();
    _overtimeConfig = await SalaryConfig.load();

    _hourlyRecords = allRecords
        .where((r) => r.systemType == WorkSystemConstants.hourlyWage)
        .toList();
    _hourlyConfig = await SalaryConfig.load();

    _comprehensiveRecords = allRecords
        .where((r) => r.systemType == WorkSystemConstants.fullTimeRecord)
        .toList();
    _comprehensiveConfig = await SalaryConfig.load();

    _monthlyThresholdRecords = allRecords
        .where((r) =>
            r.systemType == WorkSystemConstants.monthlyThresholdOvertime)
        .toList();
    _monthlyThresholdConfig = await SalaryConfig.load();

    final dialogConfig = await DialogFieldConfig.load();
    _showTipStat = RegionFactory.current.supportsTipField &&
        (DialogFieldConfig.getShowTip(dialogConfig) ??
            RegionFactory.current.defaultShowTip);

    _payPeriodConfig = await PayPeriodConfig.load();
    _hourlyDetailWeekStartWeekday =
        await _loadHourlyDetailWeekStartWeekday(_payPeriodConfig);
    await _calculateAllStats();
    if (!mounted) return;
    setState(() => _isLoading = false);
  }

  /// 周/双周结算：分组与周期边界一致；月结等：美国用户沿用 FLSA 工作周，其余用周期设置。
  Future<int> _loadHourlyDetailWeekStartWeekday(
      PayPeriodConfig config) async {
    if (config.type == PayPeriodType.weekly ||
        config.type == PayPeriodType.biweekly) {
      return config.weekStartWeekday;
    }
    if (CountryProvider.instance.country == AppCountry.usa) {
      final rates = await UsOvertimeRates.load();
      return rates.workweekStartWeekday;
    }
    return config.weekStartWeekday;
  }

  Future<void> _calculateAllStats() async {
    // 核心修正：严格使用用户设置的工时制度，不再使用 Tab 索引
    int type = _activeSystemType;

    Map<String, dynamic> currentConfig;
    List<WorkRecord> sourceRecords;

    if (type == WorkSystemConstants.monthlySalaryOvertimeOnly) {
      currentConfig = _overtimeConfig;
      sourceRecords = _overtimeRecords;
    } else if (type == WorkSystemConstants.hourlyWage) {
      currentConfig = _hourlyConfig;
      sourceRecords = _hourlyRecords;
    } else if (type == WorkSystemConstants.monthlyThresholdOvertime) {
      currentConfig = _monthlyThresholdConfig;
      sourceRecords = _monthlyThresholdRecords;
    } else {
      currentConfig = _comprehensiveConfig;
      sourceRecords = _comprehensiveRecords;
    }

    // 获取展示区间（结算周期或临时自定义）
    final salaryRange = _effectiveRange();
    final otRange = _effectiveOvertimeRange(salaryRange, currentConfig);

    // 过滤记录（薪资周期用于月薪/津贴；加班统计可用独立周期）
    _periodRecords = PayPeriodHelper.filterRecords(sourceRecords, salaryRange);
    _overtimePeriodRecords =
        PayPeriodHelper.filterRecords(sourceRecords, otRange);

    // 周40h 池与保存时 calculateMonthlyOvertime 共用 WorkRecordsCache
    WorkRecordsCache.instance.set(sourceRecords);

    // 执行统计
    _totalHours = 0;
    _totalIncome = 0;
    _overtimeOverviewRows = [];
    _overtimeRateOverviewRows = [];
    Set<String> uniqueDays = {};

    if (type == WorkSystemConstants.monthlySalaryOvertimeOnly ||
        type == WorkSystemConstants.fullTimeRecord) {
      final stats = RecordCycleStatsHelper.calculateCycleStats(
        periodRecords: _overtimePeriodRecords,
        systemType: type,
      );
      _totalHours = stats.overtimeHours;
      uniqueDays = stats.overtimeDayKeys;
      _overtimeOverviewRows = RegionFactory.current.buildOvertimeOverview(
        context,
        records: _overtimePeriodRecords,
        systemType: type,
      );
      _overtimeRateOverviewRows =
          RegionFactory.current.buildOvertimeRateOverview(
        context,
        records: _overtimePeriodRecords,
        systemType: type,
      );
      _totalIncome = RegionFactory.current.displayCycleOvertimeIncome(
        periodRecords: _overtimePeriodRecords,
        systemType: type,
        premiumOvertimeIncome: stats.overtimeIncome,
      );
    } else if (type == WorkSystemConstants.monthlyThresholdOvertime) {
      final stats = RegionFactory.current.calculateThresholdCycleStats(
        periodRecords: _periodRecords,
        salaryConfig: currentConfig,
      );
      _thresholdStats = stats;
      _totalHours = stats.overtimeHours;
      _overtimeOverviewRows =
          RegionFactory.current.buildThresholdOvertimeOverview(stats);
      _totalIncome = _overtimeOverviewRows.fold<double>(
        0,
        (sum, row) => sum + row.income,
      );
      for (var r in _periodRecords) {
        if (r.leaveType != null && (r.leaveDuration ?? 0) > 0) continue;
        if (r.duration > 0) {
          uniqueDays.add(DateFormat('yyyy-MM-dd').format(r.date));
        }
      }
    } else if (type == WorkSystemConstants.hourlyWage) {
      final hourlyJobs = await _prefHelper.getHourlyWageJobs();
      _hourlyJobsForCurrentCycle =
          _buildHourlyJobFilters(_periodRecords, hourlyJobs);

      // 如果当前选中的工作已不存在于本周期，重置为「全部」
      if (_selectedHourlyJobKey != null &&
          !_hourlyJobsForCurrentCycle
              .any((j) => j.valueKey == _selectedHourlyJobKey)) {
        _selectedHourlyJobKey = null;
      }

      _HourlyJobFilterOption? selected;
      if (_selectedHourlyJobKey != null) {
        for (final job in _hourlyJobsForCurrentCycle) {
          if (job.valueKey == _selectedHourlyJobKey) {
            selected = job;
            break;
          }
        }
      }

      // 按 jobId 过滤（旧记录尚无 id 时回退名称）
      final effectiveRecords = selected == null
          ? _periodRecords
          : _periodRecords.where(selected.matchesRecord).toList();

      _periodRecords = effectiveRecords;

      final stats = RecordCycleStatsHelper.calculateCycleStats(
        periodRecords: effectiveRecords,
        systemType: WorkSystemConstants.hourlyWage,
      );
      _totalHours = stats.totalWorkHours;
      _totalIncome = stats.workIncome;
      for (final r in effectiveRecords) {
        uniqueDays.add(DateFormat('yyyy-MM-dd').format(r.date));
      }

      _overtimeOverviewRows = RegionFactory.current.buildOvertimeOverview(
        context,
        records: effectiveRecords,
        systemType: WorkSystemConstants.hourlyWage,
      );
      _overtimeRateOverviewRows =
          RegionFactory.current.buildOvertimeRateOverview(
        context,
        records: effectiveRecords,
        systemType: WorkSystemConstants.hourlyWage,
      );
    }

    _activeDays = uniqueDays.length;

    setState(() {});
  }

  PayPeriodRange _getCurrentCycleRange() => _effectiveRange();

  void _changeCycle(int offset) {
    if (_customViewRange != null) return;
    setState(() {
      _currentDate =
          PayPeriodHelper.shiftReference(_payPeriodConfig, _currentDate, offset);
    });
    _calculateAllStats();
  }

  String _getCycleText() {
    if (_customViewRange != null) {
      return PayPeriodHelper.formatCustomRangeLabel(
        _customViewRange!.start,
        _customViewRange!.end,
      );
    }
    return PayPeriodHelper.formatRangeLabel(_getCurrentCycleRange());
  }

  Map<String, dynamic> _configForSystemType(int type) {
    if (type == WorkSystemConstants.monthlySalaryOvertimeOnly) {
      return _overtimeConfig;
    }
    if (type == WorkSystemConstants.hourlyWage) {
      return _hourlyConfig;
    }
    if (type == WorkSystemConstants.monthlyThresholdOvertime) {
      return _monthlyThresholdConfig;
    }
    return _comprehensiveConfig;
  }

  @override
  Widget build(BuildContext context) {
    final type = _activeSystemType;
    final isHourly = type == WorkSystemConstants.hourlyWage;
    final currentConfig = _configForSystemType(type);
    final salaryCycleRange = _getCurrentCycleRange().toMap();
    final otCycleRange =
        _effectiveOvertimeRange(_getCurrentCycleRange(), currentConfig).toMap();
    final showOvertimeCycleHint = _customViewRange == null &&
        type != WorkSystemConstants.monthlyThresholdOvertime &&
        OvertimePeriodResolver.isDistinctFromSalary(
          currentConfig,
          _getCurrentCycleRange(),
        );

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: PayPeriodAppBarTitle(
          cycleText: _getCycleText(),
          navigationEnabled: _customViewRange == null,
          onTapTitle: _pickViewRange,
          onPrevious: () => _changeCycle(-1),
          onNext: () => _changeCycle(1),
        ),
        actions: [
          PayPeriodSettingsAppBarAction(
            tooltip:
                AppLocalizations.of(context)!.payPeriodSettingsPageTitle,
            onPressed: _openPayPeriodSettings,
          ),
        ],
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          indicatorSize: TabBarIndicatorSize.label,
          labelStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          unselectedLabelStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          tabs: [
            Tab(
              text: isHourly
                  ? AppLocalizations.of(context)!.labelWorkHours
                  : AppLocalizations.of(context)!.tabOvertimeStats,
            ),
            Tab(text: AppLocalizations.of(context)!.tabMonthlySalary),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                // 时薪制：显示工时明细（支持按工作过滤）；其他制度：显示加班统计
                if (isHourly)
                  Column(
                    children: [
                      if (_hourlyJobsForCurrentCycle.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                          child: Row(
                            children: [
                              Text(
                                AppLocalizations.of(context)!.labelJobFilter,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(width: 8),
                              DropdownButton<String>(
                                value: _selectedHourlyJobKey,
                                hint: Text(
                                  AppLocalizations.of(context)!.labelAllJobs,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textPrimary,
                                ),
                                iconSize: 20,
                                underline: const SizedBox.shrink(),
                                items: [
                                  DropdownMenuItem<String>(
                                    value: null,
                                    child: Text(
                                      AppLocalizations.of(context)!
                                          .labelAllJobs,
                                    ),
                                  ),
                                  ..._hourlyJobsForCurrentCycle.map(
                                    (job) => DropdownMenuItem<String>(
                                      value: job.valueKey,
                                      child: Text(
                                        job.displayName,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ),
                                ],
                                onChanged: (value) {
                                  setState(() {
                                    _selectedHourlyJobKey = value;
                                  });
                                  _calculateAllStats();
                                },
                              ),
                            ],
                          ),
                        ),
                      Expanded(
                        child: HourlyWorkDetailView(
                          periodRecords: _periodRecords,
                          cycleRange: salaryCycleRange,
                          totalHours: _totalHours,
                          totalIncome: _totalIncome,
                          overviewRows: _overtimeOverviewRows,
                          rateOverviewRows: _overtimeRateOverviewRows,
                          showTip: _showTipStat,
                          weekStartWeekday: _hourlyDetailWeekStartWeekday,
                        ),
                      ),
                    ],
                  )
                else
                  OvertimeStatisticsView(
                    mode: type,
                    totalIncome: _totalIncome,
                    days: _activeDays,
                    totalHours: _totalHours,
                    overviewRows: _overtimeOverviewRows,
                    rateOverviewRows: _overtimeRateOverviewRows,
                    periodRecords: _overtimePeriodRecords,
                    cycleRange: otCycleRange,
                    overtimeCycleHint: showOvertimeCycleHint
                        ? PayPeriodHelper.formatRangeLabel(
                            PayPeriodRange(
                              start: otCycleRange['start']!,
                              end: otCycleRange['end']!,
                            ),
                          )
                        : null,
                    thresholdStats: _thresholdStats,
                  ),
                MonthlySalaryView(
                  cycleRange: salaryCycleRange,
                  salaryConfig: currentConfig,
                  systemType: type,
                  customViewRange: _customViewRange != null,
                ),
              ],
            ),
    );
  }

  List<_HourlyJobFilterOption> _buildHourlyJobFilters(
    List<WorkRecord> records,
    List<Map<String, dynamic>> hourlyJobs,
  ) {
    final byKey = <String, _HourlyJobFilterOption>{};
    for (final r in records) {
      final id = (r.jobId ?? '').trim();
      if (id.isNotEmpty) {
        final jobName = _displayNameForJobId(id, hourlyJobs, r.jobname);
        byKey.putIfAbsent(
          'id:$id',
          () => _HourlyJobFilterOption(jobId: id, displayName: jobName),
        );
        continue;
      }
      final name = (r.jobname ?? '').trim();
      if (name.isEmpty) continue;
      // 工作列表已有 id：提升到按 id 过滤
      String? jobId;
      for (final job in hourlyJobs) {
        if ((job['name'] as String?) == name) {
          jobId = job['id']?.toString();
          break;
        }
      }
      if (jobId != null && jobId.isNotEmpty) {
        byKey.putIfAbsent(
          'id:$jobId',
          () => _HourlyJobFilterOption(jobId: jobId, displayName: name),
        );
      } else {
        byKey.putIfAbsent(
          'name:$name',
          () => _HourlyJobFilterOption(displayName: name),
        );
      }
    }
    final list = byKey.values.toList()
      ..sort((a, b) => a.displayName.compareTo(b.displayName));
    return list;
  }

  String _displayNameForJobId(
    String jobId,
    List<Map<String, dynamic>> hourlyJobs,
    String? fallbackName,
  ) {
    for (final job in hourlyJobs) {
      if ((job['id']?.toString() ?? '') == jobId) {
        final name = (job['name'] as String?)?.trim();
        if (name != null && name.isNotEmpty) return name;
      }
    }
    final fb = (fallbackName ?? '').trim();
    return fb.isNotEmpty ? fb : jobId;
  }
}

class _HourlyJobFilterOption {
  final String? jobId;
  final String displayName;

  const _HourlyJobFilterOption({
    this.jobId,
    required this.displayName,
  });

  String get valueKey {
    final id = (jobId ?? '').trim();
    if (id.isNotEmpty) return 'id:$id';
    return 'name:$displayName';
  }

  bool matchesRecord(WorkRecord r) {
    final rid = (r.jobId ?? '').trim();
    final id = (jobId ?? '').trim();
    if (id.isNotEmpty) {
      if (rid.isNotEmpty) return rid == id;
      return (r.jobname ?? '') == displayName;
    }
    return (r.jobname ?? '') == displayName;
  }
}
