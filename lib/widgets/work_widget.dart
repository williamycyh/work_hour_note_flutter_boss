import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import '../pages/settings/settings_page.dart';
import '../pages/calendar/calendar_page.dart';
import '../pages/schedule/schedule_page.dart';
import '../pages/statistics/statistics_page.dart';
import 'work_record_list.dart';
import 'today_records_empty_view.dart';
import '../models/work_record.dart';
import '../app/app_key_node_handler.dart';
import '../db/pref_helper.dart';
import '../utils/work_system_title_helper.dart';
import '../utils/work_system_constants.dart';
import '../utils/number_format_helper.dart';
import '../utils/app_colors.dart';
import '../utils/app_nav.dart';
import '../utils/app_text.dart';
import '../utils/app_theme.dart';
import 'ui/pressable_scale.dart';
import '../region/region_factory.dart';
import '../pages/export_page.dart';
import '../utils/toast_helper.dart';
import '../utils/net_income_helper.dart';
import '../utils/salary_config.dart';
import '../utils/salary_setup_guard.dart';
import '../utils/pay_period_config.dart';
import '../utils/pay_period_helper.dart';
import '../utils/overtime_period_resolver.dart';
import '../utils/record_cycle_stats_helper.dart';
import '../utils/work_records_cache.dart';
import '../pro/pro_config.dart';
import '../pro/pro_entry_button.dart';
import 'required_hours_picker.dart';
class WorkWidget extends StatefulWidget {
  const WorkWidget({
    super.key,
    required this.homeRefreshTick,
    this.employeeName,
    this.onBack,
  });

  /// 父组件在需要刷新首页数据时执行 `value++`（如点击底部「首页」）
  final ValueNotifier<int> homeRefreshTick;

  /// 老板版：当前员工姓名（显示为标题）
  final String? employeeName;

  /// 老板版：返回员工详情
  final VoidCallback? onBack;

  @override
  State<WorkWidget> createState() => _WorkWidgetState();
}

class _WorkWidgetState extends State<WorkWidget> {
  final PrefHelper _prefHelper = PrefHelper();
  List<WorkRecord> _todayRecords = [];
  double _totalDurationInCycle = 0.0;
  double _totalNetIncomeInCycle = 0.0;
  double _pureWorkIncomeInCycle = 0.0;
  double _overtimeDurationInCycle = 0.0;
  // 月薪制（記加班 / 工時全紀錄）用於首頁卡片展示的加班匯總
  double _monthlyOvertimeHoursInCycle = 0.0; // 加班時長（小時）
  double _monthlyOvertimeIncomeInCycle = 0.0; // 加班收入
  // 月度加班计算：周期总工时 & 规定工时合计（用于首页卡片）
  double _monthlyThresholdTotalWorkHoursInCycle = 0.0;
  double _monthlyThresholdQuotaInCycle = 0.0;
  String _cycleRangeText = '';
  bool _isLoading = true;
  int _currentSystemType = WorkSystemConstants.monthlySalaryOvertimeOnly;

  String _formatAmount(double value) => NumberFormatHelper.formatAmount(value);

  String get _appBarTitle {
    return WorkSystemTitleHelper.getShortTitle(context, _currentSystemType);
  }

  // 核心修改：去掉“添加”前缀，直接返回业务名词
  String get _addButtonText {
    if (_currentSystemType == WorkSystemConstants.monthlySalaryOvertimeOnly) {
      return AppLocalizations.of(context)!.btnAddOvertime;
    }
    if (_currentSystemType == WorkSystemConstants.hourlyWage) {
      return AppLocalizations.of(context)!.btnAddRecord;
    }
    return AppLocalizations.of(context)!.btnAddHours;
  }

  @override
  void initState() {
    super.initState();
    widget.homeRefreshTick.addListener(_onHomeRefreshTick);
    _loadData(showLoading: true);
  }

  @override
  void dispose() {
    widget.homeRefreshTick.removeListener(_onHomeRefreshTick);
    super.dispose();
  }

  @override
  void didUpdateWidget(WorkWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.homeRefreshTick != widget.homeRefreshTick) {
      oldWidget.homeRefreshTick.removeListener(_onHomeRefreshTick);
      widget.homeRefreshTick.addListener(_onHomeRefreshTick);
    }
  }

  void _onHomeRefreshTick() {
    _loadData(showLoading: false);
  }

  Future<void> _loadData({bool showLoading = false}) async {
    if (showLoading) {
      setState(() => _isLoading = true);
    }

    _currentSystemType = await _prefHelper.getWorkSystemType();

    final allRecords = await _prefHelper.getRecords();
    WorkRecordsCache.instance.set(allRecords);
    final salaryConfig = await SalaryConfig.load();
    final payPeriodConfig = await PayPeriodConfig.load();

    final now = DateTime.now();
    final cycleRange = PayPeriodHelper.containing(payPeriodConfig, now);
    final cycleStart = cycleRange.start;
    final cycleEnd = cycleRange.end;
    final otRange = OvertimePeriodResolver.resolve(salaryConfig, cycleRange);
    final useSeparateOtFilter =
        OvertimePeriodResolver.isDistinctFromSalary(salaryConfig, cycleRange);

    // 获取当月标准工时
    // double? standardHours = await DatabaseHelper.instance
    //     .getMonthlyStandardHours(
    //         cycleEnd.year, cycleEnd.month, _currentSystemType);
    //
    // if (standardHours == null) {
    //   if (_currentSystemType == 2) {
    // List<int> workDays =
    //     List<int>.from(salaryConfig['workDays'] ?? [1, 2, 3, 4, 5]);
    // standardHours = WorkHoursHelper.calculateMonthlyStandardHours(
    //     cycleEnd.year, cycleEnd.month, workDays);
    // } else {
    // standardHours = 168.0;
    // }
    // }

    if (!mounted) return;

    if (!mounted) return;

    final netResult = await NetIncomeHelper.calculateNetIncomeByCycle(
      systemType: _currentSystemType,
      cycleStart: cycleStart,
      cycleEnd: cycleEnd,
    );

    final periodRecords = PayPeriodHelper.filterRecords(allRecords, cycleRange);
    final otPeriodRecords = useSeparateOtFilter
        ? PayPeriodHelper.filterRecords(allRecords, otRange)
        : periodRecords;

    double overtimeIncome = 0;
    double monthlyOvertimeIncome = 0;
    double monthlyOvertimeHours = 0;
    double monthlyThresholdTotalWorkHours = 0;
    double monthlyThresholdQuota = 0;

    for (var r in otPeriodRecords) {
      if (_currentSystemType == WorkSystemConstants.hourlyWage) {
        continue;
      } else if (_currentSystemType !=
          WorkSystemConstants.monthlyThresholdOvertime) {
        monthlyOvertimeIncome += r.recordedWorkIncome;
        if (r.overtimeDuration != null) {
          monthlyOvertimeHours += r.overtimeDuration! / 60.0;
        }
      }
    }

    if (_currentSystemType == WorkSystemConstants.hourlyWage) {
      final stats = RecordCycleStatsHelper.calculateCycleStats(
        periodRecords: periodRecords,
        systemType: WorkSystemConstants.hourlyWage,
      );
      overtimeIncome = stats.workIncome;
      monthlyOvertimeHours = stats.overtimeHours;
      monthlyOvertimeIncome = stats.overtimeIncome;
    } else if (_currentSystemType ==
        WorkSystemConstants.monthlyThresholdOvertime) {
      final stats = RegionFactory.current.calculateThresholdCycleStats(
        periodRecords: periodRecords,
        salaryConfig: salaryConfig,
      );
      monthlyOvertimeHours = stats.overtimeHours;
      monthlyOvertimeIncome = stats.overtimeIncome;
      monthlyThresholdTotalWorkHours = stats.totalWorkHours;
      monthlyThresholdQuota = stats.monthlyStandardHours;
    }

    final hourlyOvertimeHours = _currentSystemType == WorkSystemConstants.hourlyWage
        ? monthlyOvertimeHours
        : 0.0;

    if (_currentSystemType != WorkSystemConstants.hourlyWage) {
      monthlyOvertimeIncome = RegionFactory.current.displayCycleOvertimeIncome(
        periodRecords: otPeriodRecords,
        systemType: _currentSystemType,
        premiumOvertimeIncome: monthlyOvertimeIncome,
      );
    }

    setState(() {
      _cycleRangeText = PayPeriodHelper.formatRangeLabelHome(cycleRange);
      _todayRecords = allRecords
          .where((r) =>
              r.date.year == now.year &&
              r.date.month == now.month &&
              r.date.day == now.day)
          .toList();

      // duration 現在以「分鐘」為單位存儲，這裡換算為小時方便顯示
      _totalDurationInCycle = PayPeriodHelper.filterRecords(allRecords, cycleRange)
          .fold(0.0, (sum, r) {
        return sum + r.duration / 60.0;
      });

      if (_currentSystemType ==
          WorkSystemConstants.monthlySalaryOvertimeOnly) {
        _overtimeDurationInCycle = useSeparateOtFilter
            ? monthlyOvertimeHours
            : _totalDurationInCycle;
      } else if (_currentSystemType == WorkSystemConstants.hourlyWage) {
        _overtimeDurationInCycle = hourlyOvertimeHours;
      } else if (_currentSystemType !=
          WorkSystemConstants.monthlyThresholdOvertime) {
        _overtimeDurationInCycle = _totalDurationInCycle;
        if (_overtimeDurationInCycle < 0) _overtimeDurationInCycle = 0;
      }

      if (_currentSystemType == WorkSystemConstants.monthlyThresholdOvertime) {
        _monthlyThresholdTotalWorkHoursInCycle = monthlyThresholdTotalWorkHours;
        _monthlyThresholdQuotaInCycle = monthlyThresholdQuota;
      } else {
        _monthlyThresholdTotalWorkHoursInCycle = 0.0;
        _monthlyThresholdQuotaInCycle = 0.0;
      }

      double overtimeIncomeDisplay = overtimeIncome;
      double monthlyOvertimeIncomeDisplay = monthlyOvertimeIncome;
      double monthlyOvertimeHoursDisplay = monthlyOvertimeHours;

      _totalNetIncomeInCycle = netResult.netIncome;

      _monthlyOvertimeHoursInCycle = monthlyOvertimeHoursDisplay;
      _monthlyOvertimeIncomeInCycle = monthlyOvertimeIncomeDisplay;

      _pureWorkIncomeInCycle =
          _currentSystemType == WorkSystemConstants.hourlyWage
              ? overtimeIncomeDisplay
              : 0.0;
      _isLoading = false;
    });

    // 调试：打印数据库原始数据
    // await DatabaseHelper.instance.debugPrintAllRecords();
  }

  /// 检查薪资是否已设置，未设置则 toast 提示并跳转设置页，返回 false 表示拦截。
  Future<bool> _checkSalarySet() async {
    return SalarySetupGuard.ensureReady(
      context: context,
      prefHelper: _prefHelper,
      systemType: _currentSystemType,
      onReturnedFromSettings: _loadData,
    );
  }

  Future<void> _openOvertimeStats() async {
    await AppNav.push(context, const StatisticsPage(initialTabIndex: 0));
    _loadData();
  }

  /// 预留两行高度，多列 title 换行时占位一致；单行时竖直居中，离数字更近。
  static const double _homeCardStatLabelHeight = 34; // 13 × 1.3 × 2

  Widget _homeCardStatLabel(String text) {
    return SizedBox(
      height: _homeCardStatLabelHeight,
      width: double.infinity,
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          text,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppColors.labelLight,
            fontSize: 13,
            height: 1.3,
          ),
        ),
      ),
    );
  }

  Widget _homeCardStatValue(String text, {TextAlign align = TextAlign.start}) {
    return Text(
      text,
      textAlign: align,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      ),
    );
  }

  Widget _buildMonthlyThresholdHomeCardStats() {
    final l10n = AppLocalizations.of(context)!;
    final totalText =
        '${NumberFormatHelper.formatDisplayHours(_monthlyThresholdTotalWorkHoursInCycle)}h';
    final overtimeText =
        '${NumberFormatHelper.formatDisplayHours(_monthlyOvertimeHoursInCycle)}h';
    final incomeText = NumberFormatHelper.formatAmount(
        _monthlyOvertimeIncomeInCycle);
    final quotaText = _monthlyThresholdQuotaInCycle > 0
        ? '/ ${formatRequiredHours(_monthlyThresholdQuotaInCycle)}h'
        : null;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 1,
          child: GestureDetector(
            onTap: _openOvertimeStats,
            behavior: HitTestBehavior.opaque,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _homeCardStatLabel(l10n.calendarTotalHours),
                const SizedBox(height: 2),
                _homeCardStatValue(totalText),
                if (quotaText != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    quotaText,
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        Expanded(
          flex: 1,
          child: GestureDetector(
            onTap: _openOvertimeStats,
            behavior: HitTestBehavior.opaque,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _homeCardStatLabel(l10n.labelMonthlyQuotaExcess),
                const SizedBox(height: 2),
                _homeCardStatValue(overtimeText),
              ],
            ),
          ),
        ),
        Expanded(
          flex: 1,
          child: GestureDetector(
            onTap: _openOvertimeStats,
            behavior: HitTestBehavior.opaque,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _homeCardStatLabel(l10n.labelOvertimeIncome),
                const SizedBox(height: 2),
                _homeCardStatValue(incomeText),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDefaultMonthlyHomeCardStats() {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 1,
          child: GestureDetector(
            onTap: _openOvertimeStats,
            behavior: HitTestBehavior.opaque,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _homeCardStatLabel(l10n.labelDurationOvertime),
                const SizedBox(height: 2),
                _homeCardStatValue(
                    '${NumberFormatHelper.formatDisplayHours(_monthlyOvertimeHoursInCycle)}h'),
              ],
            ),
          ),
        ),
        Expanded(
          flex: 1,
          child: GestureDetector(
            onTap: _openOvertimeStats,
            behavior: HitTestBehavior.opaque,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _homeCardStatLabel(l10n.labelOvertimeIncome),
                const SizedBox(height: 2),
                _homeCardStatValue(NumberFormatHelper.formatAmount(
                    _monthlyOvertimeIncomeInCycle)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// 综合工时：工作时长 + 加班时长 + 加班收入
  Widget _buildFullTimeHomeCardStats() {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 1,
          child: GestureDetector(
            onTap: _openOvertimeStats,
            behavior: HitTestBehavior.opaque,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _homeCardStatLabel(l10n.labelDurationWork),
                const SizedBox(height: 2),
                _homeCardStatValue(
                    '${NumberFormatHelper.formatDisplayHours(_totalDurationInCycle)}h'),
              ],
            ),
          ),
        ),
        Expanded(
          flex: 1,
          child: GestureDetector(
            onTap: _openOvertimeStats,
            behavior: HitTestBehavior.opaque,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _homeCardStatLabel(l10n.labelDurationOvertime),
                const SizedBox(height: 2),
                _homeCardStatValue(
                    '${NumberFormatHelper.formatDisplayHours(_monthlyOvertimeHoursInCycle)}h'),
              ],
            ),
          ),
        ),
        Expanded(
          flex: 1,
          child: GestureDetector(
            onTap: _openOvertimeStats,
            behavior: HitTestBehavior.opaque,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _homeCardStatLabel(l10n.labelOvertimeIncome),
                const SizedBox(height: 2),
                _homeCardStatValue(NumberFormatHelper.formatAmount(
                    _monthlyOvertimeIncomeInCycle)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHourlyHomeCardStats() {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 1,
          child: GestureDetector(
            onTap: _openOvertimeStats,
            behavior: HitTestBehavior.opaque,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _homeCardStatLabel(l10n.labelWorkHours),
                const SizedBox(height: 2),
                _homeCardStatValue(
                  '${NumberFormatHelper.formatDisplayHours(_totalDurationInCycle)}h',
                ),
              ],
            ),
          ),
        ),
        Expanded(
          flex: 1,
          child: GestureDetector(
            onTap: _openOvertimeStats,
            behavior: HitTestBehavior.opaque,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _homeCardStatLabel(l10n.labelDurationOvertime),
                const SizedBox(height: 2),
                _homeCardStatValue(
                  '${NumberFormatHelper.formatDisplayHours(_monthlyOvertimeHoursInCycle)}h',
                ),
              ],
            ),
          ),
        ),
        Expanded(
          flex: 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _homeCardStatLabel(l10n.labelWorkIncome),
              const SizedBox(height: 2),
              _homeCardStatValue(_formatAmount(_pureWorkIncomeInCycle)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHomeCardBottomStats() {
    if (_currentSystemType == WorkSystemConstants.hourlyWage) {
      return _buildHourlyHomeCardStats();
    }
    if (_currentSystemType == WorkSystemConstants.monthlyThresholdOvertime) {
      return _buildMonthlyThresholdHomeCardStats();
    }
    if (_currentSystemType == WorkSystemConstants.fullTimeRecord) {
      return _buildFullTimeHomeCardStats();
    }
    return _buildDefaultMonthlyHomeCardStats();
  }

  Future<void> _showAddDialog(BuildContext context,
      {WorkRecord? recordToEdit}) async {
    // 新增记录时检查是否已设置薪资
    if (recordToEdit == null) {
      final ok = await _checkSalarySet();
      if (!ok || !mounted) return;
    }

    // 根据工作系统类型选择不同的对话框
    final systemType = recordToEdit?.systemType ?? _currentSystemType;

    final result = await showModalBottomSheet<WorkRecord>(
      // ignore: use_build_context_synchronously
      context: this.context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => RegionFactory.current.buildAddWorkDialog(
        workSystemType: systemType,
        initialDate: recordToEdit?.date ?? DateTime.now(),
        record: recordToEdit,
      ),
    );

    if (result != null) {
      try {
        await _prefHelper.saveRecord(result, source: RecordSaveSource.homeDialog);
        await _loadData();
      } catch (e) {
        if (mounted) {
          final l10n = AppLocalizations.of(context)!;
          ToastHelper.showError(context, l10n.msgSaveFailed(e.toString()));
        }
      }
    } else {
      // result == null 表示记录被删除，需要刷新页面
      await _loadData();
    }
  }

  void _handleDelete(WorkRecord record) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.backgroundWhite,
        title: Text(AppLocalizations.of(context)!.dialogDeleteTitle),
        content: Text(AppLocalizations.of(context)!.dialogDeleteContent),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(AppLocalizations.of(context)!.btnCancel)),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppLocalizations.of(context)!.btnDelete,
                style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await _prefHelper.deleteRecord(record.id);
      _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Column(
        children: [
          // 白色顶部区域（固定高度 80，距顶部 50，左右 padding 20，上下 padding 0）
          Container(
            height: 70,
            margin: const EdgeInsets.only(top: 30),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            color: Colors.white,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // 老板版：固定全记录模式，不再提供切换工时模式；标题显示员工姓名。
                Flexible(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.onBack != null)
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: const Icon(Icons.arrow_back_ios_new,
                              size: 20, color: AppColors.textPrimary),
                          onPressed: widget.onBack,
                        ),
                      if (widget.onBack != null) const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          widget.employeeName ?? _appBarTitle,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.pageTitle.copyWith(fontSize: 20),
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (ProConfig.iapEnabled) ...[
                      ProEntryButton(
                        source: 'home',
                        onClosed: () {
                          if (mounted) setState(() {});
                        },
                      ),
                      const SizedBox(width: 4),
                    ],
                    IconButton(
                      icon: const Icon(Icons.settings_outlined,
                          color: AppColors.textPrimary),
                      onPressed: () async {
                        await AppNav.push(context, const SettingsPage());
                        _loadData();
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(
            height: 1,
            thickness: 1,
            color: AppColors.dividerNav,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                PressableScale(
                  onTap: () async {
                    await AppNav.push(
                      context,
                      const StatisticsPage(initialTabIndex: 1),
                    );
                    _loadData();
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 22),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                      boxShadow: AppTheme.elevationMid,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                                '${AppLocalizations.of(context)!.labelNetSalary} ($_cycleRangeText)',
                                style: const TextStyle(
                                    color: Colors.white70, fontSize: 14)),
                            const Icon(Icons.chevron_right,
                                color: Colors.white, size: 20),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                            NumberFormatHelper.formatAmount(
                                _totalNetIncomeInCycle),
                            style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w600,
                                color: Colors.white)),
                        // 调整间距，避免小屏设备出现轻微溢出
                        const SizedBox(height: 14),
                        const Divider(
                          color: Colors.white24,
                          height: 1,
                          thickness: 0.5,
                        ),
                        const SizedBox(height: 10),
                        _buildHomeCardBottomStats(),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: () => _showAddDialog(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_box_rounded,
                            size: MediaQuery.textScalerOf(context).scale(24),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _addButtonText,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              height: 1.0,
                              leadingDistribution: TextLeadingDistribution.even,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _buildCalendarActionItem(
                          AppLocalizations.of(context)!.actionCalendar,
                          onTap: () async {
                        await AppNav.push(context, const CalendarPage());
                        _loadData();
                      }),
                    ),
                    Expanded(
                      child: _buildScheduleActionItem(
                          AppLocalizations.of(context)!.schedulePageTitle,
                          onTap: () {
                        AppNav.push(context, const SchedulePage());
                      }),
                    ),
                    Expanded(
                      child: _buildExportActionItem(
                          AppLocalizations.of(context)!.actionExport,
                          onTap: () async {
                        await AppNav.push(
                          context,
                          ExportPage(systemType: _currentSystemType),
                        );
                      }),
                    ),
                    Expanded(
                      child: _buildStatisticsActionItem(
                          AppLocalizations.of(context)!.actionStatistics,
                          onTap: () async {
                        await AppNav.push(context, const StatisticsPage());
                        _loadData();
                      }),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: Color(0xFFE0E0E0),
                ),
                const SizedBox(height: 10),
                Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Text(
                        AppLocalizations.of(context)!.sectionTodayRecords,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w500))),
                if (_isLoading)
                  const Center(child: CircularProgressIndicator())
                else if (_todayRecords.isEmpty)
                  TodayRecordsEmptyView(
                    title: AppLocalizations.of(context)!.emptyTodayRecordsTitle,
                    hint: AppLocalizations.of(context)!.emptyTodayRecordsHint,
                    onTap: () => _showAddDialog(context),
                  )
                else
                  WorkRecordList(
                      records: _todayRecords,
                      selectedDate: now,
                      onDelete: _handleDelete,
                      onEdit: (record) =>
                          _showAddDialog(context, recordToEdit: record)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarActionItem(String label, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(
                color: AppColors.borderPrimarySoft,
                width: 1,
              ),
            ),
            child: const Icon(
              Icons.calendar_today_outlined,
              color: AppColors.primary,
              size: 24,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelLarge,
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleActionItem(String label, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(
                color: AppColors.borderPrimarySoft,
                width: 1,
              ),
            ),
            child: const Icon(
              Icons.event_repeat_outlined,
              color: AppColors.primary,
              size: 24,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelLarge,
          ),
        ],
      ),
    );
  }

  Widget _buildStatisticsActionItem(String label, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(
                color: AppColors.borderPrimarySoft,
                width: 1,
              ),
            ),
            child: const Icon(
              Icons.bar_chart_outlined,
              color: AppColors.primary,
              size: 24,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelLarge,
          ),
        ],
      ),
    );
  }

  Widget _buildExportActionItem(String label, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(
                color: AppColors.borderPrimarySoft,
                width: 1,
              ),
            ),
            child: const Icon(
              Icons.table_view_outlined,
              color: AppColors.primary,
              size: 24,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelLarge,
          ),
        ],
      ),
    );
  }
}
