import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import '../../models/work_record.dart';
import '../../app/app_key_node_handler.dart';
import '../../db/pref_helper.dart';
import '../../utils/constants.dart';
import '../../utils/work_system_constants.dart';
import '../../utils/number_format_helper.dart';
import '../../utils/hourly_day_detail_helper.dart';
import '../../utils/overtime_day_detail_helper.dart';
import '../../utils/fulltime_day_detail_helper.dart';
import '../../region/region_factory.dart';
import '../../utils/work_day_type_constants.dart';
import '../../utils/work_day_type_helper.dart';
import '../../utils/salary_config.dart';
import '../../utils/pay_period_config.dart';
import '../../utils/pay_period_helper.dart';
import '../../utils/overtime_period_resolver.dart';
import '../../utils/toast_helper.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_text.dart';

class CalendarDetailPage extends StatefulWidget {
  /// 与日历页一致的临时查看区间；null 表示按结算周期。
  final DateTimeRange? customViewRange;

  /// 结算周期模式下的参考日（与日历页当前所看周期一致）。
  final DateTime? referenceDate;

  const CalendarDetailPage({
    super.key,
    this.customViewRange,
    this.referenceDate,
  });

  @override
  State<CalendarDetailPage> createState() => _CalendarDetailPageState();
}

class _CalendarDetailPageState extends State<CalendarDetailPage> {
  final PrefHelper _prefHelper = PrefHelper();

  DateTime _currentDate = DateTime.now();
  int _activeSystemType = WorkSystemConstants.monthlySalaryOvertimeOnly;

  Map<String, dynamic> _currentConfig = {};
  PayPeriodConfig _payPeriodConfig = const PayPeriodConfig();
  List<WorkRecord> _allRecordsOfType = [];
  List<WorkRecord> _periodRecords = [];
  // 缓存每个日期的工作日类型：key 为 "yyyy-MM-dd"，value 为 WorkDayTypeConstants
  Map<String, int> _workDayTypeCache = {};

  bool _isLoading = true;


  @override
  void initState() {
    super.initState();
    _currentDate = widget.referenceDate ?? DateTime.now();
    _loadData();
  }

  PayPeriodRange _effectiveRange() {
    if (widget.customViewRange != null) {
      return PayPeriodHelper.customRange(
        widget.customViewRange!.start,
        widget.customViewRange!.end,
      );
    }
    return PayPeriodHelper.containing(_payPeriodConfig, _currentDate);
  }

  /// 明细列表与记录过滤：记加班 + 独立加班周期时用加班区间。
  PayPeriodRange _recordDisplayRange() {
    final salaryRange = _effectiveRange();
    if (widget.customViewRange != null) return salaryRange;
    if ((_activeSystemType == WorkSystemConstants.monthlySalaryOvertimeOnly ||
            _activeSystemType == WorkSystemConstants.fullTimeRecord) &&
        OvertimePeriodResolver.isDistinctFromSalary(
          _currentConfig,
          salaryRange,
        )) {
      return OvertimePeriodResolver.resolve(_currentConfig, salaryRange);
    }
    return salaryRange;
  }

  bool _showOvertimeCycleHint() {
    if (widget.customViewRange != null) return false;
    if (_activeSystemType != WorkSystemConstants.monthlySalaryOvertimeOnly &&
        _activeSystemType != WorkSystemConstants.fullTimeRecord) {
      return false;
    }
    return OvertimePeriodResolver.isDistinctFromSalary(
      _currentConfig,
      _effectiveRange(),
    );
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    final systemType = await _prefHelper.getWorkSystemType();
    final config = await SalaryConfig.load();
    final records = await _prefHelper.getRecordsByType(systemType);

    _activeSystemType = systemType;
    _currentConfig = config;
    _payPeriodConfig = await PayPeriodConfig.load();
    _allRecordsOfType = records;

    await _recalculateForCurrentCycle();

    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _recalculateForCurrentCycle() async {
    final range = _recordDisplayRange();

    _periodRecords = PayPeriodHelper.filterRecords(_allRecordsOfType, range);

    // 预先计算并缓存周期内所有日期的工作日类型
    _workDayTypeCache.clear();
    final start = range.startDate;
    final end = range.endDate;
    final today = DateTime.now();
    final todayDateOnly = DateTime(today.year, today.month, today.day);

    var cursor = start;
    while (!cursor.isAfter(end) && !cursor.isAfter(todayDateOnly)) {
      final dateKey = '${cursor.year}-${cursor.month.toString().padLeft(2, '0')}-${cursor.day.toString().padLeft(2, '0')}';
      final workDayType = await WorkDayTypeHelper.detectWorkDayType(cursor);
      _workDayTypeCache[dateKey] = workDayType;
      cursor = cursor.add(const Duration(days: 1));
    }
  }

  Future<void> _changeCycle(int offset) async {
    if (widget.customViewRange != null) return;
    setState(() {
      _isLoading = true;
      _currentDate = PayPeriodHelper.shiftReference(
        _payPeriodConfig,
        _currentDate,
        offset,
      );
    });
    await _recalculateForCurrentCycle();
    setState(() {
      _isLoading = false;
    });
  }

  String _getCycleText() {
    if (widget.customViewRange != null) {
      return PayPeriodHelper.formatCustomRangeLabel(
        widget.customViewRange!.start,
        widget.customViewRange!.end,
      );
    }
    return PayPeriodHelper.formatRangeLabel(_effectiveRange());
  }

  /// 将总分钟数格式化为 “X小时Y分钟”
  String _formatMinutesToHM(int minutes) {
    final l10n = AppLocalizations.of(context)!;
    if (minutes <= 0) return l10n.formatZeroHours;
    final h = minutes ~/ 60;
    final m = minutes % 60;
    if (m == 0) return l10n.formatHoursOnly(h.toString());
    return l10n.formatHoursMinutes(h.toString(), m.toString());
  }

  /// 构建没有记录时的 trailing Widget
  Widget _buildTrailingForNoRecord(DateTime date, AppLocalizations l10n) {
    final dateKey = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    final workDayType = _workDayTypeCache[dateKey];

    // 统一的 padding，确保对齐
    const padding = EdgeInsets.symmetric(horizontal: 12, vertical: 6);

    // 如果是休假日/例假日/休息日，显示对应文案（使用相同的 padding 确保对齐）
    String? labelText;
    if (workDayType != null && workDayType != WorkDayTypeConstants.normalDay) {
      final label = RegionFactory.current.getWorkDayTypeLabel(context, workDayType);
      if (label.isNotEmpty) labelText = label;
    }

    if (labelText != null) {
      return Padding(
        padding: padding,
        child: Text(
          labelText,
          style: AppText.caption,
        ),
      );
    }

    // 如果不是特殊日期，显示"補記錄"按钮（带红色边框）
    return OutlinedButton(
      onPressed: () async {
        if (_activeSystemType == WorkSystemConstants.hourlyWage) {
          await HourlyDayDetailHelper.showForDate(
            context: context,
            prefHelper: _prefHelper,
            date: date,
            sourceRecords: _periodRecords,
            onDataChanged: () => _loadData(),
          );
        } else if (_activeSystemType == WorkSystemConstants.monthlySalaryOvertimeOnly) {
          final result = await showModalBottomSheet<WorkRecord>(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (context) => RegionFactory.current.buildAddWorkDialog(
              workSystemType: WorkSystemConstants.monthlySalaryOvertimeOnly,
              initialDate: date,
            ),
          );

          // 如果返回了结果，保存记录
          if (result != null) {
            try {
              await _prefHelper.saveRecord(result, source: RecordSaveSource.calendar);
              await _loadData();
            } catch (e) {
              if (mounted) {
                ToastHelper.showError(context, AppLocalizations.of(context)!.msgSaveFailed(e.toString()));
              }
            }
          }
        } else if (_activeSystemType == WorkSystemConstants.fullTimeRecord) {
          final result = await showModalBottomSheet<WorkRecord>(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (context) => RegionFactory.current.buildAddWorkDialog(
              workSystemType: WorkSystemConstants.fullTimeRecord,
              initialDate: date,
            ),
          );

          // 如果返回了结果，保存记录
          if (result != null) {
            try {
              await _prefHelper.saveRecord(result, source: RecordSaveSource.calendar);
              await _loadData();
            } catch (e) {
              if (mounted) {
                ToastHelper.showError(context, AppLocalizations.of(context)!.msgSaveFailed(e.toString()));
              }
            }
          }
        } else if (_activeSystemType ==
            WorkSystemConstants.monthlyThresholdOvertime) {
          await RegionFactory.current.showThresholdDayDetailForDate(
            context: context,
            prefHelper: _prefHelper,
            date: date,
            sourceRecords: _periodRecords,
            onDataChanged: () => _loadData(),
          );
        }
      },
      style: OutlinedButton.styleFrom(
        padding: padding,
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        side: const BorderSide(color: Colors.red, width: 1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
        ),
      ),
      child: Text(
        AppLocalizations.of(context)!.btnAddRecordShort,
        style: const TextStyle(
          fontSize: 13,
          color: Colors.red,
        ),
      ),
    );
  }

  double _sumIncomeForRecord(WorkRecord r) {
    if (_activeSystemType == WorkSystemConstants.hourlyWage ||
        _activeSystemType == WorkSystemConstants.monthlySalaryOvertimeOnly ||
        _activeSystemType == WorkSystemConstants.fullTimeRecord) {
      return r.recordedWorkIncome;
    } else if (_activeSystemType ==
        WorkSystemConstants.monthlyThresholdOvertime) {
      return 0.0;
    }

    // 兜底：未知制度类型，收入按 0 处理
    return 0.0;
  }

  @override
  Widget build(BuildContext context) {
    final displayRange = _recordDisplayRange().toMap();
    final inCustomView = widget.customViewRange != null;
    final showOvertimeHint = _showOvertimeCycleHint();
    final otRangeLabel = showOvertimeHint
        ? PayPeriodHelper.formatRangeLabel(_recordDisplayRange())
        : null;

    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(
                Icons.chevron_left,
                color: inCustomView ? Colors.white38 : Colors.white,
              ),
              onPressed: inCustomView ? null : () => _changeCycle(-1),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                _getCycleText(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: Icon(
                Icons.chevron_right,
                color: inCustomView ? Colors.white38 : Colors.white,
              ),
              onPressed: inCustomView ? null : () => _changeCycle(1),
            ),
          ],
        ),
        bottom: null,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                if (showOvertimeHint && otRangeLabel != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: Container(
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
                        AppLocalizations.of(context)!
                            .overtimePayPeriodStatsHint(otRangeLabel),
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ),
                Expanded(child: _buildBody(displayRange)),
              ],
            ),
    );
  }

  Widget _buildBody(Map<String, DateTime> cycleRange) {
    final l10n = AppLocalizations.of(context)!;
    final start = DateTime(
      cycleRange['start']!.year,
      cycleRange['start']!.month,
      cycleRange['start']!.day,
    );
    final end = DateTime(
      cycleRange['end']!.year,
      cycleRange['end']!.month,
      cycleRange['end']!.day,
    );

    // 构建日期列表：先按从早到晚，再在展示时倒序（最近的日期在上方）
    // 同时过滤掉“还没有到”的未来日期（只显示今天及之前的）
    final days = <DateTime>[];
    var cursor = start;
    final today = DateTime.now();
    final todayDateOnly = DateTime(today.year, today.month, today.day);
    while (!cursor.isAfter(end)) {
      final dayDateOnly = DateTime(cursor.year, cursor.month, cursor.day);
      if (!dayDateOnly.isAfter(todayDateOnly)) {
        days.add(cursor);
      }
      cursor = cursor.add(const Duration(days: 1));
    }
    final reversedDays = days.reversed.toList();

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      itemCount: reversedDays.length,
      separatorBuilder: (_, __) => const Divider(
        height: 12,
        thickness: 0.5,
        color: Color(0xFFE5E7EB),
        indent: 4,
        endIndent: 4,
      ),
      itemBuilder: (context, index) {
        final date = reversedDays[index];
        final dayRecords = _periodRecords
            .where(
          (r) =>
              r.date.year == date.year &&
              r.date.month == date.month &&
              r.date.day == date.day,
        )
            .toList();

        int totalMinutes = 0;
        double totalIncome = 0.0;

        for (final r in dayRecords) {
          if (_activeSystemType ==
              WorkSystemConstants.monthlySalaryOvertimeOnly) {
            totalMinutes += r.overtimeDuration ?? 0;
          } else {
            // 其他类型：使用 duration（总工作时长，分钟）
            totalMinutes += r.duration;
          }
          totalIncome += _sumIncomeForRecord(r);
        }

        final shiftLabels = dayRecords
            .map((r) => (r.shiftText ?? '').trim())
            .where((s) => s.isNotEmpty)
            .toSet()
            .toList();
        final durationText = _formatMinutesToHM(totalMinutes);
        final durationWithShiftText = shiftLabels.isNotEmpty
            ? '${shiftLabels.join('、')} · $durationText'
            : durationText;
        String trailingAmountText = NumberFormatHelper.formatAmount(totalIncome);
        String trailingSubText = durationWithShiftText;

        // 若当天只有一条且是请假记录：右侧改为「-扣款」+「请假类型 · 请假时长」
        if (dayRecords.length == 1) {
          final only = dayRecords.first;
          final isLeave = only.leaveType != null && (only.leaveDuration ?? 0) > 0;
          if (isLeave) {
            String leaveTypeText;
            leaveTypeText = Constants.leaveTypeName(l10n, only.leaveType);
            if (leaveTypeText.isEmpty) leaveTypeText = l10n.sectionLeave;
            final leaveMinutes = only.leaveDuration ?? 0;
            trailingAmountText =
                '-${NumberFormatHelper.formatAmount(only.leaveDeductionAmount ?? 0.0)}';
            trailingSubText = '$leaveTypeText · ${_formatMinutesToHM(leaveMinutes)}';
          }
        }

        final dateStr = DateFormat('yyyy.MM.dd').format(date);
        final weekdayNames = [
          l10n.weekdayMon,
          l10n.weekdayTue,
          l10n.weekdayWed,
          l10n.weekdayThu,
          l10n.weekdayFri,
          l10n.weekdaySat,
          l10n.weekdaySun,
        ];
        final weekdayLabel = weekdayNames[date.weekday - 1];

        return ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 10,
            ),
            onTap: () async {
              final recordCount = dayRecords.length;
              if (_activeSystemType == WorkSystemConstants.hourlyWage) {
                if (recordCount > 1) {
                  await HourlyDayDetailHelper.showForDate(
                    context: context,
                    prefHelper: _prefHelper,
                    date: date,
                    sourceRecords: _periodRecords,
                    onDataChanged: () => _loadData(),
                  );
                } else {
                  final result = await showModalBottomSheet<WorkRecord>(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (context) => RegionFactory.current.buildAddWorkDialog(
                      workSystemType: WorkSystemConstants.hourlyWage,
                      initialDate: date,
                      record: recordCount == 1 ? dayRecords.first : null,
                    ),
                  );
                  if (result != null) {
                    try {
                      await _prefHelper.saveRecord(result, source: RecordSaveSource.calendar);
                      await _loadData();
                    } catch (e) {
                      if (mounted) {
                        ToastHelper.showError(
                          context,
                          AppLocalizations.of(context)!.msgSaveFailed(e.toString()),
                        );
                      }
                    }
                  }
                }
              } else if (_activeSystemType ==
                  WorkSystemConstants.monthlySalaryOvertimeOnly) {
                if (recordCount > 1) {
                  await OvertimeDayDetailHelper.showForDate(
                    context: context,
                    prefHelper: _prefHelper,
                    date: date,
                    sourceRecords: _periodRecords,
                    onDataChanged: () => _loadData(),
                  );
                } else {
                  final result = await showModalBottomSheet<WorkRecord>(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (context) => RegionFactory.current.buildAddWorkDialog(
                      workSystemType: WorkSystemConstants.monthlySalaryOvertimeOnly,
                      initialDate: date,
                      record: recordCount == 1 ? dayRecords.first : null,
                    ),
                  );
                  if (result != null) {
                    try {
                      await _prefHelper.saveRecord(result, source: RecordSaveSource.calendar);
                      await _loadData();
                    } catch (e) {
                      if (mounted) {
                        ToastHelper.showError(
                          context,
                          AppLocalizations.of(context)!.msgSaveFailed(e.toString()),
                        );
                      }
                    }
                  }
                }
              } else if (_activeSystemType ==
                  WorkSystemConstants.fullTimeRecord) {
                if (recordCount > 1) {
                  await FullTimeDayDetailHelper.showForDate(
                    context: context,
                    prefHelper: _prefHelper,
                    date: date,
                    sourceRecords: _periodRecords,
                    onDataChanged: () => _loadData(),
                  );
                } else {
                  final result = await showModalBottomSheet<WorkRecord>(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (context) => RegionFactory.current.buildAddWorkDialog(
                      workSystemType: WorkSystemConstants.fullTimeRecord,
                      initialDate: date,
                      record: recordCount == 1 ? dayRecords.first : null,
                    ),
                  );
                  if (result != null) {
                    try {
                      await _prefHelper.saveRecord(result, source: RecordSaveSource.calendar);
                      await _loadData();
                    } catch (e) {
                      if (mounted) {
                        ToastHelper.showError(
                          context,
                          AppLocalizations.of(context)!.msgSaveFailed(e.toString()),
                        );
                      }
                    }
                  }
                }
              } else if (_activeSystemType ==
                  WorkSystemConstants.monthlyThresholdOvertime) {
                await RegionFactory.current.showThresholdDayDetailForDate(
                  context: context,
                  prefHelper: _prefHelper,
                  date: date,
                  sourceRecords: _periodRecords,
                  onDataChanged: () => _loadData(),
                );
              }
            },
            title: Row(
              children: [
                Text(
                  dateStr,
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  weekdayLabel,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            subtitle: null,
            trailing: dayRecords.isNotEmpty
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        trailingAmountText,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        trailingSubText,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  )
                : _buildTrailingForNoRecord(date, l10n),
        );
      },
    );
  }
}

