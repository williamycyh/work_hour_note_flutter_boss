import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import '../../models/work_record.dart';
import '../../app/app_key_node_handler.dart';
import '../../db/pref_helper.dart';
import '../../utils/work_system_constants.dart';
import '../../utils/work_day_type_constants.dart';
import '../../utils/hourly_day_detail_helper.dart';
import '../../utils/overtime_day_detail_helper.dart';
import '../../utils/fulltime_day_detail_helper.dart';
import '../../region/region_factory.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_config.dart';
import '../../utils/dialog_field_config.dart';
import '../../utils/number_format_helper.dart';
import '../../utils/salary_config.dart';
import '../../utils/schedule_store.dart';
import '../../utils/pay_period_config.dart';
import '../../utils/pay_period_helper.dart';
import '../../utils/overtime_period_resolver.dart';
import '../../utils/pay_period_labels.dart';
import '../../widgets/custom_view_range_sheet.dart';
import '../../widgets/pay_period_app_bar_title.dart';
import '../../boss/boss_strings.dart';
import '../settings/pay_period_settings_page.dart';
import 'calendar_detail_page.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({
    super.key,
    this.employeeName,
    this.recordsSystemType,
  });

  /// 老板版从某员工入口打开时传入，显示在底部统计卡片上。
  final String? employeeName;

  /// 老板版传入公司计薪对应制度：只影响新增弹窗与底栏布局；查询已不按制度过滤。
  final int? recordsSystemType;

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  // 单个日期 item 的固定高度（日期 + 小时数）
  static const double _dayItemHeight = 100.0;
  // 日历行间距
  static const double _dayRowSpacing = 0.0;

  DateTime _focusedDate = DateTime.now();
  late DateTime _selectedDate;
  late PageController _pageController;
  final PrefHelper _prefHelper = PrefHelper();

  List<WorkRecord> _records = [];
  Map<String, dynamic> _salaryConfig = {};
  ScheduleRoster _roster = ScheduleRoster.empty;
  PayPeriodConfig _payPeriodConfig = const PayPeriodConfig();
  int _currentSystemType = WorkSystemConstants.monthlySalaryOvertimeOnly;
  /// 时薪日历底栏是否展示小费统计（美国 + 弹窗设置开启）
  bool _showTipStat = false;
  int _weekStart = DateTime.sunday;

  /// 临时自定义查看区间；null 表示按结算周期。
  DateTimeRange? _customViewRange;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    // 初始化选中日期为今天的凌晨时间，确保精度一致
    _selectedDate = DateTime(now.year, now.month, now.day);
    _pageController = PageController(initialPage: 1200);
    _loadData();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    // 查询不按制度过滤；recordsSystemType / 当前制度只影响录入弹窗与底栏布局。
    final systemType =
        widget.recordsSystemType ?? await _prefHelper.getWorkSystemType();
    final records = await _prefHelper.getRecords();
    final config = await SalaryConfig.load();
    final payPeriodConfig = await PayPeriodConfig.load();
    final dialogConfig = await DialogFieldConfig.load();
    final showTip = RegionFactory.current.supportsTipField &&
        (DialogFieldConfig.getShowTip(dialogConfig) ??
            RegionFactory.current.defaultShowTip);
    final weekStart = await AppConfig.getCalendarWeekStart();
    final roster = await ScheduleStore.load();
    setState(() {
      _records = records;
      _salaryConfig = config;
      _roster = roster;
      _payPeriodConfig = payPeriodConfig;
      _currentSystemType = systemType;
      _showTipStat = showTip;
      _weekStart = weekStart;
    });
  }

  /// 切换考勤周期（上一周期 / 下一周期），同时驱动下方日历翻页
  void _changeCycle(int delta) {
    if (_customViewRange != null) return;
    if (!_pageController.hasClients) return;
    final currentPage = _pageController.page?.round() ?? 1200;
    final targetPage = currentPage + delta;
    _pageController.animateToPage(
      targetPage,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
    );
  }

  /// PageView 页面对应的锚点日期（header / 高度 / 格子必须用同一天）。
  DateTime _referenceDateForPage(int index) {
    final offset = index - 1200;
    if (_payPeriodConfig.type == PayPeriodType.monthly) {
      final now = DateTime.now();
      final year = now.year;
      final month = now.month + offset;
      final lastDay = DateTime(year, month + 1, 0).day;
      final day = now.day.clamp(1, lastDay);
      return DateTime(year, month, day);
    }
    return PayPeriodHelper.shiftReference(
      _payPeriodConfig,
      DateTime.now(),
      offset,
    );
  }

  /// 当前展示区间的开始和结束日期
  DateTimeRange _getCurrentCycleRange(DateTime baseDate) {
    if (_customViewRange != null) {
      return _customViewRange!;
    }
    final range = PayPeriodHelper.containing(_payPeriodConfig, baseDate);
    return DateTimeRange(start: range.startDate, end: range.endDate);
  }

  String _getRangeTitle(DateTime baseDate) {
    if (_customViewRange != null) {
      return PayPeriodHelper.formatCustomRangeLabel(
        _customViewRange!.start,
        _customViewRange!.end,
      );
    }
    return _getPayPeriodRangeTitle(baseDate);
  }

  String _getPayPeriodRangeTitle(DateTime date) {
    final range = PayPeriodHelper.containing(_payPeriodConfig, date);
    final start = range.startDate;
    final end = range.endDate;
    return '${start.year}.${start.month}.${start.day} - ${end.year}.${end.month}.${end.day}';
  }

  Future<void> _pickViewRange() async {
    final payRange =
        PayPeriodHelper.containing(_payPeriodConfig, _focusedDate);
    final result = await showCustomViewRangeSheet(
      context,
      initialStart: _customViewRange?.start ?? payRange.startDate,
      initialEnd: _customViewRange?.end ?? payRange.endDate,
    );
    if (result == null) return;
    setState(() {
      if (result.resetToPayPeriod) {
        _customViewRange = null;
        _focusedDate = DateTime.now();
      } else if (result.range != null) {
        _customViewRange = result.range;
        _focusedDate = DateTime(
          result.range!.start.year,
          result.range!.start.month,
          result.range!.start.day,
        );
      }
    });
  }

  Future<void> _openPayPeriodSettings() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PayPeriodSettingsPage(
          workSystemType: _currentSystemType,
        ),
      ),
    );
    await _loadData();
  }

  /// 根据当前展示区间，生成日历的二维矩阵（按行划分，每行 7 列）。
  /// - null 表示该格子为空（用于前导/尾部空白）
  List<List<DateTime?>> _buildCalendarRows(DateTime baseDate) {
    final range = _getCurrentCycleRange(baseDate);
    final cycleStart =
        DateTime(range.start.year, range.start.month, range.start.day);
    final cycleEnd =
        DateTime(range.end.year, range.end.month, range.end.day + 1);

    final totalDays = cycleEnd.difference(cycleStart).inDays;
    final firstWeekday = (cycleStart.weekday - _weekStart + 7) % 7;

    final List<List<DateTime?>> rows = [];
    var dayOffset = 0;

    var currentRow = List<DateTime?>.filled(7, null);
    for (var i = firstWeekday; i < 7 && dayOffset < totalDays; i++) {
      currentRow[i] = cycleStart.add(Duration(days: dayOffset++));
    }
    rows.add(currentRow);

    while (dayOffset < totalDays) {
      currentRow = List<DateTime?>.filled(7, null);
      for (var i = 0; i < 7 && dayOffset < totalDays; i++) {
        currentRow[i] = cycleStart.add(Duration(days: dayOffset++));
      }
      rows.add(currentRow);
    }

    return rows;
  }

  /// 薪资展示区间 → PayPeriodRange
  PayPeriodRange _salaryPayRange(DateTimeRange range) {
    return PayPeriodHelper.customRange(range.start, range.end);
  }

  /// 加班统计用的周期（开启独立周期时与薪资区间配对）。
  PayPeriodRange _overtimeStatsPayRange(DateTimeRange salaryRange) {
    final salary = _salaryPayRange(salaryRange);
    if (_customViewRange != null) return salary;
    if (_currentSystemType == WorkSystemConstants.monthlyThresholdOvertime ||
        _currentSystemType == WorkSystemConstants.hourlyWage) {
      return salary;
    }
    return OvertimePeriodResolver.resolve(_salaryConfig, salary);
  }

  bool _showOvertimeCycleHint(DateTimeRange salaryRange) {
    if (_customViewRange != null) return false;
    if (_currentSystemType == WorkSystemConstants.monthlyThresholdOvertime ||
        _currentSystemType == WorkSystemConstants.hourlyWage) {
      return false;
    }
    return OvertimePeriodResolver.isDistinctFromSalary(
      _salaryConfig,
      _salaryPayRange(salaryRange),
    );
  }

  /// 计算某个区间内的总工时（小时）和收入
  Map<String, double> _calculateCycleStats(DateTimeRange salaryRange) {
    final salaryPayRange = _salaryPayRange(salaryRange);
    final otPayRange = _overtimeStatsPayRange(salaryRange);
    final useSplitOvertime = otPayRange.startDate != salaryPayRange.startDate ||
        otPayRange.endDate != salaryPayRange.endDate;

    final cycleRecords = PayPeriodHelper.filterRecords(_records, salaryPayRange);
    final otRecords = useSplitOvertime
        ? PayPeriodHelper.filterRecords(_records, otPayRange)
        : cycleRecords;

    double totalMinutes = 0;
    double totalIncome = 0;
    double tipIncome = 0;
    double overtimeMinutes = 0; // 加班工时（分钟）
    double overtimeIncome = 0; // 加班收入
    double totalWorkMinutes = 0; // 总工时（分钟）- 用于综合工时

    for (final r in cycleRecords) {
      final isLeave =
          r.leaveType != null && (r.leaveDuration ?? 0) > 0;
      // 有工时的纪录一律计入总工时（不按制度分桶丢弃）。
      if (!isLeave && r.duration > 0) {
        totalMinutes += r.duration.toDouble();
        totalWorkMinutes += r.duration.toDouble();
      }
      if (r.systemType == WorkSystemConstants.hourlyWage) {
        totalIncome += r.recordedWorkIncome;
        tipIncome += r.tip ?? 0.0;
      } else if (r.systemType == WorkSystemConstants.fullTimeRecord) {
        tipIncome += r.tip ?? 0.0;
      }
    }

    for (final r in otRecords) {
      if (r.systemType == WorkSystemConstants.monthlySalaryOvertimeOnly) {
        overtimeIncome += r.overtimeWage ?? 0.0;
        tipIncome += r.tip ?? 0.0;
        overtimeMinutes += (r.overtimeDuration ?? 0).toDouble();
      } else if (r.systemType == WorkSystemConstants.fullTimeRecord) {
        if (r.overtimeDuration != null) {
          overtimeMinutes += r.overtimeDuration!.toDouble();
        }
        overtimeIncome += r.overtimeWage ?? 0.0;
      }
    }

    if (_currentSystemType == WorkSystemConstants.monthlyThresholdOvertime) {
      final thresholdStats = RegionFactory.current.calculateThresholdCycleStats(
        periodRecords: cycleRecords
            .where((r) =>
                r.systemType == WorkSystemConstants.monthlyThresholdOvertime)
            .toList(),
        salaryConfig: _salaryConfig,
      );
      overtimeMinutes = thresholdStats.overtimeHours * 60;
      overtimeIncome = thresholdStats.overtimeIncome;
    }

    if (_currentSystemType != WorkSystemConstants.hourlyWage) {
      overtimeIncome = RegionFactory.current.displayCycleOvertimeIncome(
        periodRecords: otRecords,
        systemType: _currentSystemType,
        premiumOvertimeIncome: overtimeIncome,
      );
    }

    final overtimeWageOnly = overtimeIncome;
    final overtimeIncomeTotal = overtimeWageOnly + tipIncome;

    return {
      'hours': totalMinutes / 60.0,
      'income': totalIncome,
      'tipIncome': tipIncome,
      // 时薪：开 tip 时收入列用此值（不含 tip）
      'wageIncome': (totalIncome - tipIncome).clamp(0.0, double.infinity),
      'overtimeHours': overtimeMinutes / 60.0,
      // 不含 tip；开 tip 分列时用
      'overtimeWageIncome': overtimeWageOnly,
      // 含 tip；关 tip 时用，避免金额丢失
      'overtimeIncome': overtimeIncomeTotal,
      'totalWorkHours': totalWorkMinutes / 60.0,
    };
  }

  MaterialPageRoute<void> _calendarDetailRoute() {
    return MaterialPageRoute(
      builder: (_) => CalendarDetailPage(
        customViewRange: _customViewRange,
        referenceDate: _focusedDate,
        recordsSystemType: widget.recordsSystemType,
      ),
    );
  }

  /// 左上角「休」。法定节日仍按假日。排到的日子按排班，没排到的按周休设定。
  bool _showsRestMark(DateTime date) {
    if (RegionFactory.current.isHoliday(date)) return true;
    final plan = _roster.resolve(date);
    if (plan.scheduled) return plan.rest;
    final workDayType = _getWorkDayTypeForDate(date);
    return workDayType == WorkDayTypeConstants.scheduledOff ||
        workDayType == WorkDayTypeConstants.publicHoliday ||
        workDayType == WorkDayTypeConstants.mandatoryOff;
  }

  /// 同步判断某一天的工作日类型（逻辑与 WorkDayTypeHelper 一致）
  int _getWorkDayTypeForDate(DateTime date) {
    if (RegionFactory.current.isHoliday(date)) {
      return WorkDayTypeConstants.publicHoliday;
    }

    final weekdayTypeMap = SalaryConfig.getWeekdayTypeMap(_salaryConfig, RegionFactory.current.defaultWeekdayTypeMap);

    return weekdayTypeMap[date.weekday] ?? WorkDayTypeConstants.normalDay;
  }

  /// 通用的「点击某一天」处理逻辑，后续其他工时制度也可以复用。
  Future<void> _onDayTapped(DateTime date) async {
    setState(() {
      _selectedDate = DateTime(date.year, date.month, date.day);
    });

    // 老板版：编辑跟纪录自己的 systemType；新增才用公司制度。
    if (widget.recordsSystemType != null) {
      await _handleBossDayTap(date);
      return;
    }

    // 根据当前系统类型做分支处理
    if (_currentSystemType == WorkSystemConstants.hourlyWage) {
      await _handleHourlySystemDayTap(date);
    } else if (_currentSystemType ==
        WorkSystemConstants.monthlySalaryOvertimeOnly) {
      // 加班类型：弹出 AddWorkDialogOvertimeTW
      await _handleOvertimeSystemDayTap(date);
    } else if (_currentSystemType == WorkSystemConstants.fullTimeRecord) {
      // 综合工时：弹出 AddWorkDialogTotalTW
      await _handleTotalSystemDayTap(date);
    } else if (_currentSystemType ==
        WorkSystemConstants.monthlyThresholdOvertime) {
      await _handleMonthlyThresholdSystemDayTap(date);
    } else {
      // 其他系统类型暂时只更新选中日期，后续可以按需扩展
    }
  }

  Future<void> _handleBossDayTap(DateTime date) async {
    final dayRecords = _records
        .where((r) =>
            r.date.year == date.year &&
            r.date.month == date.month &&
            r.date.day == date.day)
        .toList();
    if (dayRecords.isEmpty) {
      final result = await showModalBottomSheet<WorkRecord>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => RegionFactory.current.buildAddWorkDialog(
          workSystemType: _currentSystemType,
          initialDate: date,
        ),
      );
      if (result != null) {
        try {
          await _prefHelper.saveRecord(result, source: RecordSaveSource.calendar);
        } catch (_) {}
        await _loadData();
      }
      return;
    }
    if (dayRecords.length == 1) {
      await _openRecordDialog(dayRecords.first);
      return;
    }
    await _showBossDayRecordsSheet(date, dayRecords);
  }

  Future<void> _showBossDayRecordsSheet(
    DateTime date,
    List<WorkRecord> dayRecords,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final r in dayRecords)
                ListTile(
                  title: Text(
                    '${_formatTod(r.startTime)} – ${_formatTod(r.endTime)}',
                  ),
                  subtitle: Text(
                    '${NumberFormatHelper.formatDisplayHours(r.duration / 60.0)}h',
                  ),
                  onTap: () async {
                    Navigator.pop(ctx);
                    await _openRecordDialog(r);
                  },
                ),
              TextButton.icon(
                onPressed: () async {
                  Navigator.pop(ctx);
                  final result = await showModalBottomSheet<WorkRecord>(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => RegionFactory.current.buildAddWorkDialog(
                      workSystemType: _currentSystemType,
                      initialDate: date,
                    ),
                  );
                  if (result != null) {
                    try {
                      await _prefHelper.saveRecord(
                        result,
                        source: RecordSaveSource.calendar,
                      );
                    } catch (_) {}
                    await _loadData();
                  }
                },
                icon: const Icon(Icons.add),
                label: Text(AppLocalizations.of(context)!.btnAddRecordShort),
              ),
            ],
          ),
        );
      },
    );
  }

  /// 时薪制：点击某一天时的处理逻辑
  Future<void> _handleHourlySystemDayTap(DateTime date) async {
    await HourlyDayDetailHelper.showForDate(
      context: context,
      prefHelper: _prefHelper,
      date: date,
      sourceRecords: _records,
      onDataChanged: () => _loadData(),
    );
  }

  /// 加班类型：点击某一天时的处理逻辑
  Future<void> _handleOvertimeSystemDayTap(DateTime date) async {
    await OvertimeDayDetailHelper.showForDate(
      context: context,
      prefHelper: _prefHelper,
      date: date,
      sourceRecords: _records,
      onDataChanged: () => _loadData(),
    );
  }

  /// 综合工时：点击某一天时的处理逻辑
  Future<void> _handleTotalSystemDayTap(DateTime date) async {
    await FullTimeDayDetailHelper.showForDate(
      context: context,
      prefHelper: _prefHelper,
      date: date,
      sourceRecords: _records,
      onDataChanged: () => _loadData(),
    );
  }

  /// 月度加班计算：点击某一天时的处理逻辑
  Future<void> _handleMonthlyThresholdSystemDayTap(DateTime date) async {
    await RegionFactory.current.showThresholdDayDetailForDate(
      context: context,
      prefHelper: _prefHelper,
      date: date,
      sourceRecords: _records,
      onDataChanged: () => _loadData(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final List<String> weekDays = [
      if (_weekStart == DateTime.sunday) l10n.shortWeekdaySun,
      l10n.shortWeekdayMon,
      l10n.shortWeekdayTue,
      l10n.shortWeekdayWed,
      l10n.shortWeekdayThu,
      l10n.shortWeekdayFri,
      l10n.shortWeekdaySat,
      if (_weekStart == DateTime.monday) l10n.shortWeekdaySun,
    ];

    final cycleRange = _getCurrentCycleRange(_focusedDate);
    final cycleStats = _calculateCycleStats(cycleRange);
    final showOvertimeCycleHint = _showOvertimeCycleHint(cycleRange);
    final otRangeLabel = showOvertimeCycleHint
        ? PayPeriodHelper.formatRangeLabel(
            _overtimeStatsPayRange(cycleRange),
          )
        : null;
    final calendarRows = _buildCalendarRows(_focusedDate);
    final double calendarHeight = calendarRows.isEmpty
        ? 0
        : calendarRows.length * _dayItemHeight +
            (calendarRows.length - 1) * _dayRowSpacing +
            6;

    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: PayPeriodAppBarTitle(
          cycleText: _getRangeTitle(_focusedDate),
          navigationEnabled: _customViewRange == null,
          titleFontWeight: FontWeight.w500,
          onTapTitle: _pickViewRange,
          onPrevious: () => _changeCycle(-1),
          onNext: () => _changeCycle(1),
        ),
        actions: [
          PayPeriodSettingsAppBarAction(
            tooltip: l10n.payPeriodSettingsPageTitle,
            onPressed: _openPayPeriodSettings,
          ),
        ],
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              color: AppColors.backgroundWhite,
              padding:
                  const EdgeInsets.only(top: 8, bottom: 4, left: 16, right: 16),
              child: Row(
                children: weekDays
                    .map(
                      (day) => Expanded(
                        child: Center(
                          child: Text(
                            day,
                            style: const TextStyle(
                              color: Color(0xFF171A1F),
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            Container(
              color: AppColors.backgroundWhite,
              height: calendarHeight, // 根据当前周期行数动态计算出来（每行固定高度）
              padding: const EdgeInsets.only(bottom: 0),
              child: PageView.builder(
                scrollDirection: Axis.horizontal,
                controller: _pageController,
                physics: _customViewRange != null
                    ? const NeverScrollableScrollPhysics()
                    : null,
                onPageChanged: (index) {
                  if (_customViewRange != null) return;
                  setState(() {
                    _focusedDate = _referenceDateForPage(index);
                  });
                },
                itemCount: _customViewRange != null ? 1 : null,
                itemBuilder: (context, index) {
                  final refDate = _customViewRange != null
                      ? _customViewRange!.start
                      : _referenceDateForPage(index);
                  return _buildCycleCalendarGrid(refDate);
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0x171A1F1F).withOpacity(0.12),
                      blurRadius: 2,
                      offset: const Offset(0, 0),
                    ),
                    BoxShadow(
                      color: const Color(0x171A1F1C).withOpacity(0.11),
                      blurRadius: 9,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    if (widget.employeeName != null &&
                        widget.employeeName!.trim().isNotEmpty) ...[
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          widget.employeeName!.trim() +
                              ' · ' +
                              BossStrings.of(context).monthOverview,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (showOvertimeCycleHint && otRangeLabel != null) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF4F5FF),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Text(
                          l10n.overtimePayPeriodStatsHint(otRangeLabel),
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            height: 1.4,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (_currentSystemType ==
                            WorkSystemConstants.fullTimeRecord ||
                        _currentSystemType ==
                            WorkSystemConstants.monthlyThresholdOvertime) ...[
                      // 综合工时：卡片上半部分显示三块（总工时 / 加班工时 / 加班收入），横向平分
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 1,
                            child: _buildStatColumn(
                              title: AppLocalizations.of(context)!
                                  .calendarTotalHours,
                              value: _buildValueText(
                                cycleStats['totalWorkHours']!
                                    .toStringAsFixed(1),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 1,
                            child: _buildStatColumn(
                              title: AppLocalizations.of(context)!
                                  .calendarOvertimeHours,
                              value: _buildValueText(
                                cycleStats['overtimeHours']!
                                    .toStringAsFixed(1),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: _buildStatColumn(
                              title: AppLocalizations.of(context)!
                                  .calendarOvertimeIncome,
                              value: _buildAmountText(
                                // 综合工时底栏暂无 tip 列：收入始终含 tip
                                cycleStats['overtimeIncome']!,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Divider(
                        height: 1,
                        thickness: 0.5,
                        color: AppColors.dividerDialog,
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: GestureDetector(
                          onTap: () async {
                            await Navigator.of(context).push(_calendarDetailRoute());
                            if (!mounted) return;
                            await _loadData();
                          },
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                AppLocalizations.of(context)!.calendarOvertimeDetail,
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.chevron_right,
                                color: AppColors.primary,
                                size: 16,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ] else ...[
                      // 时薪 / 记加班：等分居中；时薪开小费时三列，否则两列
                      _buildHourlyOrOvertimeOnlyStatsRow(cycleStats),
                      const SizedBox(height: 12),
                      const Divider(
                        height: 1,
                        thickness: 0.5,
                        color: AppColors.dividerDialog,
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: GestureDetector(
                          onTap: () async {
                            await Navigator.of(context).push(_calendarDetailRoute());
                            if (!mounted) return;
                            await _loadData();
                          },
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                AppLocalizations.of(context)!.btnViewDetail,
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.chevron_right,
                                color: AppColors.primary,
                                size: 16,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCycleCalendarGrid(DateTime date) {
    final rows = _buildCalendarRows(date);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
      child: Column(
        children: [
          for (int rowIndex = 0; rowIndex < rows.length; rowIndex++) ...[
            SizedBox(
              height: _dayItemHeight,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (int colIndex = 0; colIndex < 7; colIndex++) ...[
                    Expanded(
                      child: Builder(
                        builder: (context) {
                          final cellDate = rows[rowIndex][colIndex];
                          final bool isSelectedDate = cellDate != null &&
                              cellDate.year == _selectedDate.year &&
                              cellDate.month == _selectedDate.month &&
                              cellDate.day == _selectedDate.day;

                          final baseBorder = Border(
                            right: colIndex < 6
                                ? const BorderSide(
                                    color: Color(0xFFE5E7EB),
                                    width: 1,
                                  )
                                : BorderSide.none,
                            top: rowIndex > 0
                                ? const BorderSide(
                                    color: Color(0xFFE5E7EB),
                                    width: 1,
                                  )
                                : BorderSide.none,
                          );

                          final cellChild = Container(
                            decoration: BoxDecoration(border: baseBorder),
                            child: cellDate == null
                                ? const SizedBox.shrink()
                                : _buildDayItem(cellDate),
                          );

                          if (!isSelectedDate) {
                            return cellChild;
                          }

                          return Stack(
                            fit: StackFit.expand,
                            children: [
                              cellChild,
                              IgnorePointer(
                                child: Container(
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: AppColors.primary,
                                      width: 1.5,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
          Container(
            height: 1,
            color: const Color(0xFFE5E7EB),
          ),
        ],
      ),
    );
  }

  /// 单个日期 item（固定高度，日期 + 当日记录摘要 + 选中效果）
  Widget _buildDayItem(DateTime date) {
    final now = DateTime.now();
    final bool isToday =
        now.year == date.year && now.month == date.month && now.day == date.day;

    // 当天的所有记录（用于在日期下方展示，最多 3 条）
    final dayRecords = _records
        .where((r) =>
            r.date.year == date.year &&
            r.date.month == date.month &&
            r.date.day == date.day)
        .toList();

    final isNonWorkDay = _showsRestMark(date);

    return GestureDetector(
      onTap: () => _onDayTapped(date),
      child: Container(
        color: Colors.transparent,
        child: Stack(
          children: [
            // 日期数字：位于顶部中间
            Positioned(
              top: 8,
              left: 0,
              right: 0,
              child: Center(
                child: Text(
                  '${date.day}',
                  style: TextStyle(
                    color: isToday
                        ? AppColors.primary
                        : (_selectedDate.year == date.year &&
                                _selectedDate.month == date.month &&
                                _selectedDate.day == date.day
                            ? AppColors.primary
                            : const Color(0xFF171A1F)),
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            // 左上角的「休」标记：仅在非上班日显示
            if (isNonWorkDay)
              Positioned(
                top: 2,
                left: 4,
                child: Text(
                  AppLocalizations.of(context)!.calendarShortRest,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFFE53935), // 红色提示
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            // 日期下面显示当日记录摘要（最多 3 行）
            if (dayRecords.isNotEmpty)
              Positioned(
                top: 32,
                left: 2,
                right: 2,
                child: _buildDayRecordSummary(dayRecords),
              ),
          ],
        ),
      ),
    );
  }

  /// 日期格子内的记录摘要区域（每条一行，最多 3 行）
  Widget _buildDayRecordSummary(List<WorkRecord> records) {
    final displayRecords =
        records.length > 3 ? records.sublist(0, 3) : records.toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: displayRecords
          .map(
            (r) => Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: SizedBox(
                width: double.infinity, // 每一行使用相同宽度
                child: Align(
                  alignment: Alignment.center,
                  child: GestureDetector(
                    onTap: () async => _openRecordDialog(r),
                    child: _buildRecordTag(r),
                  ),
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  String _formatTod(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  /// 直接打开某条记录对应的编辑弹窗
  Future<void> _openRecordDialog(WorkRecord record) async {
    WorkRecord? result;

    result = await showModalBottomSheet<WorkRecord>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => RegionFactory.current.buildAddWorkDialog(
        workSystemType: record.systemType,
        initialDate: record.date,
        record: record,
      ),
    );

    // 保存修改并刷新日历
    if (result != null) {
      try {
        await _prefHelper.saveRecord(result, source: RecordSaveSource.calendar);
      } catch (_) {
        // 忽略保存异常，至少刷新视图
      }
    }
    await _loadData();
  }

  /// 单条记录的小标签：
  /// - 请假：显示「假 3.0h」
  /// - 兼职（时薪制）：显示「兼職名稱 3.0h」（名称最多保留 2 个字）
  /// - 其他记录：仅显示「3.0h」
  Widget _buildRecordTag(WorkRecord record) {
    final bool isLeave =
        record.leaveType != null && (record.leaveDuration ?? 0) > 0;
    final bool isHourlyPartTime =
        record.systemType == WorkSystemConstants.hourlyWage;

    // 计算时长（小时）
    double hours;
    if (isLeave && record.leaveDuration != null) {
      hours = record.leaveDuration! / 60.0;
    } else if (record.systemType ==
        WorkSystemConstants.monthlySalaryOvertimeOnly) {
      // 记加班：格子标签显示加班时长
      hours = (record.overtimeDuration ?? 0) / 60.0;
    } else {
      hours = record.duration / 60.0;
    }

    // 前缀文本：優先顯示班次標籤（早班/晚班等），否則才顯示「假」或工作名稱
    String prefix = '';
    if (record.shiftText != null && record.shiftText!.isNotEmpty) {
      // 班次：只顯示第一個字，例如「早班」→「早」、「晚班」→「晚」
      final text = record.shiftText!;
      prefix = text.characters.first;
    } else if (isLeave) {
      prefix = AppLocalizations.of(context)!.labelLeaveShort;
    } else if (isHourlyPartTime) {
      if (record.jobname != null && record.jobname!.isNotEmpty) {
        // 不强行截断为 2 个字，直接使用完整名称，
        // 由布局和可用宽度自然裁剪，适配英文等多语言
        prefix = record.jobname!;
      } else {
        prefix = AppLocalizations.of(context)!.labelPartTime;
      }
    }

    // 每条记录的颜色方案（背景 / 边框 / 文字）
    // 目前使用 3 组默认颜色，后续可以从用户设定中读取并覆盖这里
    final _RecordTagColors colors = _resolveRecordTagColors(
        record: record, isLeave: isLeave, isHourlyPartTime: isHourlyPartTime);

    return Container(
      // 尽量减少 padding，进一步压缩高度（保持字号不变）
      padding: const EdgeInsets.symmetric(horizontal: 1, vertical: 1),
      width: double.infinity, // 让 item 自身尽量充满日期格子可用宽度
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.background,
        // 圆角稍微小一点，避免太“胖”的标签效果
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: colors.border, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (prefix.isNotEmpty) ...[
            Flexible(
              child: Text(
                prefix,
                overflow: TextOverflow.clip, // 不显示省略号，在可用宽度内直接截断
                maxLines: 1,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: colors.text,
                ),
              ),
            ),
            const SizedBox(width: 1),
          ],
          // 小时数始终完整显示
          Text(
            '${hours.toStringAsFixed(1)}h',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: colors.text,
            ),
          ),
        ],
      ),
    );
  }

  /// 根据记录类型解析标签颜色
  ///
  /// 目前默认规则（后续可以改为从用户配置中读取）：
  /// - 请假：青绿色背景 / 边框 / 文字
  /// - 兼职（时薪制）：主题紫色背景 / 边框 / 文字
  /// - 普通工时（其他记录）：主题紫色系背景 / 边框 / 文字
  _RecordTagColors _resolveRecordTagColors({
    required WorkRecord record,
    required bool isLeave,
    required bool isHourlyPartTime,
  }) {
    // 若記錄本身帶有顏色配置，優先使用
    if (record.colorValue != null) {
      final base = Color(record.colorValue!);
      return _RecordTagColors(
        border: base.withOpacity(0.5),
        background: base.withOpacity(0.08),
        text: base,
      );
    }
    if (isLeave) {
      // 請假：使用統一的醒目紅色系
      return const _RecordTagColors(
        border: Color(0x80E57373), // 50% 透明度的紅色邊框
        background: Color(0xFFFFF4F4), // 很淺的紅色背景
        text: Color(0xFFE57373), // 紅色文字
      );
    }

    if (isHourlyPartTime) {
      // 沒有班次時使用主題紫
      return const _RecordTagColors(
        border: Color(0x80636AE8),
        background: Color(0xFFF4F5FF),
        text: AppColors.primary,
      );
    }

    // 普通工时：默认也使用主题色
    return const _RecordTagColors(
      border: Color(0x80636AE8),
      background: Color(0xFFF4F5FF),
      text: AppColors.primary,
    );
  }

  /// 时薪 / 记加班底栏：等分居中；时薪且小费开启时三列（工时 / 收入 / Tip）。
  Widget _buildHourlyOrOvertimeOnlyStatsRow(Map<String, double> cycleStats) {
    final l10n = AppLocalizations.of(context)!;
    final isOvertimeOnly =
        _currentSystemType == WorkSystemConstants.monthlySalaryOvertimeOnly;
    final showTip = _showTipStat;

    final hoursTitle = isOvertimeOnly
        ? l10n.calendarOvertimeHours
        : (_customViewRange != null
            ? l10n.labelWorkHours
            : PayPeriodLabels.periodHoursLabel(l10n, _payPeriodConfig.type));
    final hoursValue = (isOvertimeOnly
            ? cycleStats['overtimeHours']!
            : cycleStats['hours']!)
        .toStringAsFixed(1);

    final incomeTitle = isOvertimeOnly
        ? l10n.calendarOvertimeIncome
        : (_customViewRange != null
            ? l10n.labelWorkIncome
            : PayPeriodLabels.periodIncomeLabel(l10n, _payPeriodConfig.type));
    // 开 tip：收入列不含 tip；关 tip：收入含 tip，避免金额丢失
    final incomeValue = isOvertimeOnly
        ? (showTip
            ? cycleStats['overtimeWageIncome']!
            : cycleStats['overtimeIncome']!)
        : (showTip ? cycleStats['wageIncome']! : cycleStats['income']!);

    final columns = <Widget>[
      _buildStatColumn(
        title: hoursTitle,
        value: _buildValueText(hoursValue),
      ),
      _buildStatColumn(
        title: incomeTitle,
        value: _buildAmountText(incomeValue),
      ),
      if (showTip)
        _buildStatColumn(
          title: l10n.labelTip,
          value: _buildAmountText(cycleStats['tipIncome']!),
        ),
    ];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final column in columns) Expanded(child: column),
      ],
    );
  }

  /// 统计卡片单列：标题固定两行高度，保证下方数字左右对齐。
  Widget _buildStatColumn({
    required String title,
    required Widget value,
    bool alignStart = false,
  }) {
    final align =
        alignStart ? CrossAxisAlignment.start : CrossAxisAlignment.center;
    return Column(
      crossAxisAlignment: align,
      children: [
        SizedBox(
          height: 36, // fontSize 14 × height 1.25 × 2 行
          width: double.infinity,
          child: Align(
            alignment: alignStart ? Alignment.centerLeft : Alignment.center,
            child: Text(
              title,
              textAlign: alignStart ? TextAlign.start : TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
                height: 1.25,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        value,
      ],
    );
  }

  /// 构建数值文本（大字体，粗体）
  Widget _buildValueText(String value) {
    return Text(
      value,
      style: const TextStyle(
        fontSize: 24,
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  /// 构建货币金额文本（货币符号小一些；过长时等比缩小不溢出）
  Widget _buildAmountText(double amount, {bool alignStart = false}) {
    final formattedValue =
        NumberFormatHelper.formatAmountPlain(amount);

    return SizedBox(
      width: double.infinity,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: alignStart ? Alignment.centerLeft : Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              RegionFactory.current.currencySymbol,
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 2),
            Text(
              formattedValue,
              maxLines: 1,
              style: const TextStyle(
                fontSize: 24,
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 日期格子内的小标签颜色方案
class _RecordTagColors {
  final Color border;
  final Color background;
  final Color text;

  const _RecordTagColors({
    required this.border,
    required this.background,
    required this.text,
  });
}
