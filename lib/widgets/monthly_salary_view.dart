import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import '../pages/statistics/items_management_page.dart';
import '../db/pref_helper.dart';
import '../db/database_helper.dart';
import '../models/work_record.dart';
import '../models/allowance_item.dart';
import '../utils/work_system_constants.dart';
import '../utils/record_cycle_stats_helper.dart';
import '../utils/number_format_helper.dart';
import '../pages/statistics/allowance_amount_setting_page.dart';
import '../pages/statistics/leave_deduction_records_page.dart';
import '../region/ko/ko_weekly_holiday_allowance_config.dart';
import '../region/ko/ko_weekly_holiday_allowance_detail_page.dart';
import '../utils/toast_helper.dart';
import '../utils/app_colors.dart';
import '../utils/app_text.dart';
import '../utils/net_income_helper.dart';
import '../utils/salary_config.dart';
import '../utils/salary_history_helper.dart';
import '../utils/pay_period_config.dart';
import '../utils/pay_period_helper.dart';
import '../utils/overtime_period_resolver.dart';
import '../utils/pay_period_labels.dart';
import '../utils/constants.dart';
import '../utils/leave_type_catalog.dart';
import '../region/region_factory.dart';
import 'package:intl/intl.dart';

class MonthlySalaryView extends StatefulWidget {
  final Map<String, DateTime> cycleRange;
  final Map<String, dynamic> salaryConfig;
  final int systemType;
  final bool customViewRange;

  const MonthlySalaryView({
    super.key,
    required this.cycleRange,
    required this.salaryConfig,
    required this.systemType,
    this.customViewRange = false,
  });

  @override
  State<MonthlySalaryView> createState() => _MonthlySalaryViewState();
}

class _MonthlySalaryViewState extends State<MonthlySalaryView> {
  List<Map<String, dynamic>> _deductionItems = [];
  List<Map<String, dynamic>> _allowanceItems = [];
  List<WorkRecord> _records = [];
  bool _isLoading = true;
  int _loadGeneration = 0;

  double _itemAmount(Map<String, dynamic> item) {
    final raw = item['amount'];
    if (raw is num) return raw.toDouble();
    return NumberFormatHelper.parseAmountInput(raw?.toString() ?? '') ?? 0.0;
  }

  String _allowanceDedupKey(Map<String, dynamic> item) {
    if (item['autoAllowanceType'] ==
        KoWeeklyHolidayAllowanceConfig.autoAllowanceType) {
      final jobId = (item['jobId'] as String?)?.trim();
      if (jobId != null && jobId.isNotEmpty) {
        return '${item['autoAllowanceType']}::id:$jobId';
      }
      return '${item['autoAllowanceType']}::${item['jobName']}';
    }
    return item['name'] as String;
  }

  String _allowanceItemDisplayName(Map<String, dynamic> item) {
    final l10n = _l10n ?? AppLocalizations.of(context)!;
    if (item['autoAllowanceType'] ==
        KoWeeklyHolidayAllowanceConfig.autoAllowanceType) {
      final jobName = item['jobName'] as String? ?? '';
      return l10n.weeklyHolidayAllowanceDetailTitle(
        l10n.weeklyHolidayAllowanceName,
        jobName,
      );
    }
    return item['name'] as String;
  }

  double _baseSalary = 0;
  double _overtimeSalary = 0;
  MidCycleMonthlySalaryTip? _midCycleSalaryTip;

  bool _isBaseExpanded = false;
  bool _isAllowanceExpanded = true; // 默认展开
  bool _isDeductionExpanded = true; // 默认展开
  bool _isWorkHourIncomeExpanded = false;

  // 按job统计的工时收入数据：{jobName: {totalHours: double, totalWage: double, hourlyWage: double}}
  Map<String, Map<String, double>> _workHourIncomeByJob = {};
  NetIncomeResult? _netIncomeResult;

  AppLocalizations? _l10n;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _l10n = AppLocalizations.of(context);
  }

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void didUpdateWidget(MonthlySalaryView oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 如果周期或配置发生变化，重新加载数据
    if (widget.cycleRange != oldWidget.cycleRange ||
        widget.salaryConfig != oldWidget.salaryConfig ||
        widget.customViewRange != oldWidget.customViewRange) {
      _loadData();
    }
  }

  Future<void> _loadData() async {
    final gen = ++_loadGeneration;
    try {
      final pref = PrefHelper();
      final records = await pref.getRecords();
      if (!_isCurrentLoad(gen)) return;
      _records = records;

      final baseOk = await _calculateBaseSalary(gen);
      if (!baseOk || !_isCurrentLoad(gen)) return;
      _calculateWorkHourIncomeByJob();

      final periodRecords = _records.where((r) {
        final start = widget.cycleRange['start']!;
        final end = widget.cycleRange['end']!;
        final rd = DateTime(r.date.year, r.date.month, r.date.day);
        final s = DateTime(start.year, start.month, start.day);
        final e = DateTime(end.year, end.month, end.day);
        return (rd.isAtSameMomentAs(s) || rd.isAfter(s)) &&
            (rd.isAtSameMomentAs(e) || rd.isBefore(e));
      }).toList();

      if (widget.systemType != WorkSystemConstants.hourlyWage) {
        final salaryRange = PayPeriodRange(
          start: widget.cycleRange['start']!,
          end: widget.cycleRange['end']!,
        );
        final otRange = _overtimeRangeForSalary(salaryRange);
        final otStart = otRange.startDate;
        final otEnd = otRange.endDate;
        final otPeriodRecords =
            widget.systemType == WorkSystemConstants.monthlyThresholdOvertime
            ? periodRecords
            : _records.where((r) {
                final rd = DateTime(r.date.year, r.date.month, r.date.day);
                return (rd.isAtSameMomentAs(otStart) || rd.isAfter(otStart)) &&
                    (rd.isAtSameMomentAs(otEnd) || rd.isBefore(otEnd));
              }).toList();
        _overtimeSalary = RegionFactory.current.displayCycleOvertimeIncome(
          periodRecords: otPeriodRecords,
          systemType: widget.systemType,
          premiumOvertimeIncome: _overtimeSalary,
        );
      }

      // 加班金额确定后再加载补贴/扣款（按比例扣款依赖应发）
      if (!widget.customViewRange) {
        final allowanceOk = await _loadAllowanceAmounts(gen);
        if (!allowanceOk || !_isCurrentLoad(gen)) return;
      } else {
        _allowanceItems = [];
        _deductionItems = [];
      }

      final NetIncomeResult netIncomeResult;
      if (widget.customViewRange) {
        final workIncome = widget.systemType == WorkSystemConstants.hourlyWage
            ? _sumWorkHourIncome()
            : _baseSalary + _overtimeSalary;
        netIncomeResult = NetIncomeResult(
          workIncome: workIncome,
          payableAmount: workIncome,
          totalDeduction: 0,
          netIncome: workIncome,
        );
      } else {
        netIncomeResult = await NetIncomeHelper.calculateNetIncomeByCycle(
          systemType: widget.systemType,
          cycleStart: widget.cycleRange['start']!,
          cycleEnd: widget.cycleRange['end']!,
        );
        if (!_isCurrentLoad(gen)) return;
      }

      if (!mounted || !_isCurrentLoad(gen)) return;
      setState(() {
        _netIncomeResult = netIncomeResult;
        _isLoading = false;
      });
    } catch (e, st) {
      debugPrint('MonthlySalaryView._loadData failed: $e\n$st');
      if (mounted && _isCurrentLoad(gen)) {
        setState(() {
          _isLoading = false;
          // 避免 _netIncomeResult == null 时 build 继续转圈
          _netIncomeResult ??= const NetIncomeResult(
            workIncome: 0,
            payableAmount: 0,
            totalDeduction: 0,
            netIncome: 0,
          );
        });
      }
    }
  }

  bool _isCurrentLoad(int gen) => gen == _loadGeneration;

  // 获取上一个月的周期月份（YYYY-MM格式）
  String _storageKeyForWidgetCycle(PayPeriodConfig config) {
    final range = PayPeriodRange(
      start: widget.cycleRange['start']!,
      end: widget.cycleRange['end']!,
    );
    return PayPeriodHelper.storageKey(config, range);
  }

  String _previousStorageKey(PayPeriodConfig config) {
    final range = PayPeriodRange(
      start: widget.cycleRange['start']!,
      end: widget.cycleRange['end']!,
    );
    return PayPeriodHelper.previousStorageKey(config, range);
  }

  // 导入上一结算周期配置
  Future<void> _importLastMonthConfig() async {
    try {
      final payPeriodConfig = PayPeriodConfig.fromSalaryConfig(
        widget.salaryConfig,
      );
      final currentCycleMonth = _storageKeyForWidgetCycle(payPeriodConfig);
      final previousCycleMonth = _previousStorageKey(payPeriodConfig);

      // 从数据库获取上一周期的所有项目（补贴和扣款）
      final previousItems = await DatabaseHelper.instance
          .getAllowanceItemsForCycle(previousCycleMonth);

      if (previousItems.isEmpty) {
        // 如果上一周期没有数据，提示用户
        if (mounted) {
          ToastHelper.show(
            context,
            AppLocalizations.of(context)!.msgImportLastMonthNoData,
          );
        }
        return;
      }

      // 获取当前周期的所有项目，用于检查是否已存在
      final currentItems = await DatabaseHelper.instance
          .getAllowanceItemsForCycle(currentCycleMonth);

      // 创建当前周期项目的唯一标识集合（itemType + name）
      final Set<String> currentItemKeys = {};
      for (var item in currentItems) {
        final key = '${item.itemType}_${item.name}';
        currentItemKeys.add(key);
      }

      // 将上一周期的项目复制到当前周期（只导入当前周期不存在的项目）
      int importedCount = 0;
      int skippedCount = 0;
      for (var item in previousItems) {
        final key = '${item.itemType}_${item.name}';

        // 如果当前周期已存在该项目，跳过不覆盖
        if (currentItemKeys.contains(key)) {
          skippedCount++;
          continue;
        }

        // 创建新项目，更新 cycleMonth 为当前周期
        final newItem = AllowanceItem(
          itemType: item.itemType,
          name: item.name,
          isMonthly: item.isMonthly,
          amount: item.amount,
          autoDays: item.autoDays,
          inputDays: item.inputDays,
          calcMode: item.calcMode,
          percent: item.percent,
          baseType: item.baseType,
          customBase: item.customBase,
          hoursSource: item.hoursSource,
          customHours: item.customHours,
          conditionEnabled: item.conditionEnabled,
          conditionSource: item.conditionSource,
          thresholdHours: item.thresholdHours,
          thresholdDays: item.thresholdDays,
          dayTypeFilter: item.dayTypeFilter,
          tierRulesJson: item.tierRulesJson,
          cycleMonth: currentCycleMonth,
        );

        // 插入到数据库（因为已检查不存在，所以直接插入）
        await DatabaseHelper.instance.insertOrUpdateAllowanceItem(newItem);
        importedCount++;
      }

      // 显示成功提示
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        final String message;
        if (importedCount > 0 && skippedCount > 0) {
          message = l10n.msgImportLastMonthPartial(importedCount, skippedCount);
        } else if (importedCount > 0) {
          message = l10n.msgImportLastMonthSuccess(importedCount);
        } else {
          message = l10n.msgImportLastMonthAllExists;
        }

        ToastHelper.show(context, message);

        // 重新加载数据以显示导入的项目
        await _loadData();
      }
    } catch (e) {
      // 显示错误提示
      if (mounted) {
        ToastHelper.showError(
          context,
          AppLocalizations.of(context)!.msgImportLastMonthFailed(e),
        );
      }
    }
  }

  // 计算该周期内的工作天数（去重后的唯一工作日期数量）
  int _calculateWorkDaysInCycle() {
    final start = widget.cycleRange['start']!;
    final end = widget.cycleRange['end']!;

    // 使用 Set 来存储唯一的日期（只比较年月日）
    final Set<String> uniqueDates = {};

    for (var record in _records) {
      final recordDate = DateTime(
        record.date.year,
        record.date.month,
        record.date.day,
      );
      final cycleStart = DateTime(start.year, start.month, start.day);
      final cycleEnd = DateTime(end.year, end.month, end.day);

      // 检查记录是否在周期内
      if ((recordDate.isAtSameMomentAs(cycleStart) ||
              recordDate.isAfter(cycleStart)) &&
          (recordDate.isAtSameMomentAs(cycleEnd) ||
              recordDate.isBefore(cycleEnd))) {
        // 使用 YYYY-MM-DD 格式作为唯一标识
        final dateKey =
            '${recordDate.year}-${recordDate.month.toString().padLeft(2, '0')}-${recordDate.day.toString().padLeft(2, '0')}';
        uniqueDates.add(dateKey);
      }
    }

    return uniqueDates.length;
  }

  // 计算补贴/扣款项目的最终金额（按比例/按小时用当前周期数据实时计算）
  double _calculateDailyItemAmount(
    AllowanceItem item,
    int workDays, {
    double basicSalary = 0,
    double payableAmount = 0,
    double overtimeHours = 0,
    double lateNightHours = 0,
    double totalHours = 0,
    List<WorkRecord>? periodRecords,
  }) {
    return item.calculateFinalAmount(
      workDays: workDays,
      basicSalary: basicSalary,
      payableAmount: payableAmount,
      overtimeHours: overtimeHours,
      lateNightHours: lateNightHours,
      totalHours: totalHours,
      periodRecords: periodRecords,
    );
  }

  // 从数据库和 SharedPreferences 加载补贴和扣款项目（合并显示）
  /// 返回 false 表示加载已被更新的周期请求取代。
  Future<bool> _loadAllowanceAmounts(int gen) async {
    final payPeriodConfig = PayPeriodConfig.fromSalaryConfig(
      widget.salaryConfig,
    );
    final cycleMonth = _storageKeyForWidgetCycle(payPeriodConfig);

    final pref = PrefHelper();
    final l10n = _l10n!;

    // 计算该周期的工作天数（用于按天发放的项目）
    final workDays = _calculateWorkDaysInCycle();

    final periodRecordsForHours = _records.where((r) {
      final start = widget.cycleRange['start']!;
      final end = widget.cycleRange['end']!;
      final rd = DateTime(r.date.year, r.date.month, r.date.day);
      final s = DateTime(start.year, start.month, start.day);
      final e = DateTime(end.year, end.month, end.day);
      return (rd.isAtSameMomentAs(s) || rd.isAfter(s)) &&
          (rd.isAtSameMomentAs(e) || rd.isBefore(e));
    }).toList();

    // 按小时津贴时数与加班收入同口径（单独加班周期时用 OT 范围）
    final salaryRange = PayPeriodRange(
      start: widget.cycleRange['start']!,
      end: widget.cycleRange['end']!,
    );
    final useSeparateOtFilter =
        widget.systemType != WorkSystemConstants.monthlyThresholdOvertime &&
        widget.systemType != WorkSystemConstants.hourlyWage &&
        OvertimePeriodResolver.isDistinctFromSalary(
          widget.salaryConfig,
          salaryRange,
        );
    final List<WorkRecord> otPeriodRecordsForHours;
    if (useSeparateOtFilter) {
      final otRange = _overtimeRangeForSalary(salaryRange);
      final otStart = otRange.startDate;
      final otEnd = otRange.endDate;
      otPeriodRecordsForHours = _records.where((r) {
        final rd = DateTime(r.date.year, r.date.month, r.date.day);
        return (rd.isAtSameMomentAs(otStart) || rd.isAfter(otStart)) &&
            (rd.isAtSameMomentAs(otEnd) || rd.isBefore(otEnd));
      }).toList();
    } else {
      otPeriodRecordsForHours = periodRecordsForHours;
    }

    final overtimeHours = AllowanceItem.sumCycleHours(
      otPeriodRecordsForHours,
      AllowanceHoursSource.overtime,
    );
    final lateNightHours = AllowanceItem.sumCycleHours(
      otPeriodRecordsForHours,
      AllowanceHoursSource.lateNight,
    );
    final totalHours = AllowanceItem.sumCycleHours(
      otPeriodRecordsForHours,
      AllowanceHoursSource.total,
    );

    // 1. 从数据库获取该周期的所有补贴项目（item_type = 0）
    final dbAllowanceItems = await DatabaseHelper.instance
        .getAllowanceItemsForCycle(cycleMonth, itemType: 0);
    if (!_isCurrentLoad(gen)) return false;

    // 2. 从 SharedPreferences 获取选中的补贴项目
    final spAllowanceItems = await pref.getSelectedAllowanceItems();
    if (!_isCurrentLoad(gen)) return false;

    // 3. 合并补贴项目：数据库中的项目 + SharedPreferences 中选中的项目（去重）
    final Set<String> allowanceNames = {};
    final List<Map<String, dynamic>> mergedAllowances = [];

    // 先添加数据库中的项目
    for (var dbItem in dbAllowanceItems) {
      if (!allowanceNames.contains(dbItem.name)) {
        allowanceNames.add(dbItem.name);
        final finalAmount = _calculateDailyItemAmount(
          dbItem,
          workDays,
          overtimeHours: overtimeHours,
          lateNightHours: lateNightHours,
          totalHours: totalHours,
          periodRecords: dbItem.isHourlyPayout
              ? otPeriodRecordsForHours
              : periodRecordsForHours,
        );

        // 计算实际使用的天数（用于显示）
        double? displayDays;
        if (dbItem.usesDailyCondition) {
          if (dbItem.usesDailyTierRules) {
            final minThreshold = dbItem.dailyTierRules.first.thresholdHours;
            displayDays = AllowanceItem.countConditionDays(
              periodRecordsForHours,
              conditionSource: dbItem.conditionSource,
              thresholdHours: minThreshold,
              dayTypeFilter: dbItem.dayTypeFilter,
            ).toDouble();
          } else {
            final threshold = dbItem.thresholdHours ?? 0;
            displayDays = threshold > 0
                ? AllowanceItem.countConditionDays(
                    periodRecordsForHours,
                    conditionSource: dbItem.conditionSource,
                    thresholdHours: threshold,
                    dayTypeFilter: dbItem.dayTypeFilter,
                  ).toDouble()
                : 0;
          }
        } else if (dbItem.isDailyPayout) {
          if (dbItem.autoDays == 1) {
            displayDays = workDays.toDouble();
          } else {
            displayDays = dbItem.inputDays;
          }
        }

        final resolvedHours = dbItem.isHourlyPayout
            ? dbItem.resolveHours(
                overtimeHours: overtimeHours,
                lateNightHours: lateNightHours,
                totalHours: totalHours,
                periodRecords: otPeriodRecordsForHours,
              )
            : null;
        final hasCondition =
            dbItem.usesDailyCondition ||
            dbItem.usesMonthlyCondition ||
            dbItem.usesHourlyCondition;
        final conditionMet =
            !dbItem.usesHourlyCondition ||
            ((dbItem.thresholdHours ?? 0) > 0 &&
                (resolvedHours ?? 0) >= dbItem.thresholdHours!);

        List<Map<String, dynamic>>? conditionDayDetails;
        String? conditionDetailKind;
        if (dbItem.usesDailyTierRules) {
          conditionDetailKind = 'tier';
          conditionDayDetails =
              AllowanceItem.listDailyTierExclusiveDetails(
                    periodRecordsForHours,
                    tiers: dbItem.dailyTierRules,
                    conditionSource: dbItem.conditionSource,
                    dayTypeFilter: dbItem.dayTypeFilter,
                  )
                  .map(
                    (e) => {
                      'date': e.date,
                      'hours': e.hours,
                      'thresholdHours': e.thresholdHours,
                      'amount': e.amount,
                    },
                  )
                  .toList();
        } else if (dbItem.usesDailyCondition) {
          conditionDetailKind = 'daily';
          final threshold = dbItem.thresholdHours ?? 0;
          conditionDayDetails =
              AllowanceItem.listDailyConditionDayDetails(
                    periodRecordsForHours,
                    conditionSource: dbItem.conditionSource,
                    thresholdHours: threshold,
                    amount: dbItem.amount,
                    dayTypeFilter: dbItem.dayTypeFilter,
                  )
                  .map(
                    (e) => {
                      'date': e.date,
                      'hours': e.hours,
                      'thresholdHours': e.thresholdHours,
                      'amount': e.amount,
                    },
                  )
                  .toList();
        } else if (dbItem.usesHourlyCondition) {
          conditionDetailKind = 'hourly';
          final recordsForHourly = otPeriodRecordsForHours;
          conditionDayDetails = AllowanceItem.listHourlyDayHoursDetails(
            recordsForHourly,
            hoursSource: dbItem.hoursSource,
            dayTypeFilter: dbItem.dayTypeFilter,
          ).map((e) => {'date': e.date, 'hours': e.hours}).toList();
        }

        mergedAllowances.add({
          'name': dbItem.name,
          'amount': NumberFormatHelper.formatAmountForInput(finalAmount),
          'isMonthly': dbItem.isMonthlyPayout,
          'isHourly': dbItem.isHourlyPayout,
          'dailyAmount': dbItem.usesDailyTierRules ? null : dbItem.amount,
          'days': displayDays,
          'hours': resolvedHours,
          'hasCondition': hasCondition,
          'conditionMet': conditionMet,
          'thresholdHours': dbItem.thresholdHours,
          'isTierLadder': dbItem.usesDailyTierRules,
          'showConditionDetail': conditionDetailKind != null,
          'conditionDetailKind': conditionDetailKind,
          'conditionDayDetails': conditionDayDetails,
          // 兼容旧字段
          'tierDayDetails': conditionDetailKind == 'tier'
              ? conditionDayDetails
              : null,
        });
      }
    }

    // 再添加 SharedPreferences 中选中的项目（如果不在数据库中）
    for (var spItem in spAllowanceItems) {
      final itemName = spItem['name'] as String;
      if (!allowanceNames.contains(itemName)) {
        allowanceNames.add(itemName);
        // 如果数据库中不存在，金额为 0.0
        mergedAllowances.add({
          'name': itemName,
          'amount': NumberFormatHelper.formatAmountForInput(0),
        });
      }
    }

    final periodRecords = periodRecordsForHours;
    final autoAllowances = await RegionFactory.current
        .buildAutoAllowanceItemsForCycle(
          periodRecords: periodRecords,
          systemType: widget.systemType,
          cycleStart: widget.cycleRange['start']!,
          cycleEnd: widget.cycleRange['end']!,
        );
    if (!_isCurrentLoad(gen)) return false;
    for (final item in autoAllowances.reversed) {
      final key = _allowanceDedupKey(item);
      if (!allowanceNames.contains(key)) {
        allowanceNames.add(key);
        mergedAllowances.insert(0, item);
      }
    }

    final workIncome = widget.systemType == WorkSystemConstants.hourlyWage
        ? _sumWorkHourIncome()
        : _baseSalary + _overtimeSalary;
    final totalAllowance = NetIncomeHelper.sumAmountItems(mergedAllowances);
    final payableAmount = workIncome + totalAllowance;
    final basicSalary = _baseSalary;

    // 1. 从数据库获取该周期的所有扣款项目（item_type = 1）
    final dbDeductionItems = await DatabaseHelper.instance
        .getAllowanceItemsForCycle(cycleMonth, itemType: 1);
    if (!_isCurrentLoad(gen)) return false;

    // 2. 从 SharedPreferences 获取选中的扣款项目
    final spDeductionItems = await pref.getSelectedDeductionItems();
    if (!_isCurrentLoad(gen)) return false;

    await LeaveTypeCatalog.ensureLoaded();
    final leaveNames = Constants.leaveTypeNames(l10n);
    final Set<String> selectedLeaveNames = spDeductionItems
        .map((e) => e['name'] as String)
        .where((name) => leaveNames.contains(name))
        .toSet();

    // 3. 合并扣款项目：数据库中的项目 + SharedPreferences 中选中的项目（去重）
    final Set<String> deductionNames = {};
    final List<Map<String, dynamic>> mergedDeductions = [];

    // 先添加数据库中的项目（排除假期扣款，假期在后面统一处理）
    for (var dbItem in dbDeductionItems) {
      if (leaveNames.contains(dbItem.name)) {
        continue;
      }
      if (!deductionNames.contains(dbItem.name)) {
        deductionNames.add(dbItem.name);
        final finalAmount = _calculateDailyItemAmount(
          dbItem,
          workDays,
          basicSalary: basicSalary,
          payableAmount: payableAmount,
        );

        // 计算实际使用的天数（用于显示）
        double? displayDays;
        if (dbItem.isDailyPayout) {
          // 按天发放：显示天数
          if (dbItem.autoDays == 1) {
            // 自动获取天数：显示工作天数
            displayDays = workDays.toDouble();
          } else {
            // 手动输入天数：显示用户输入的天数
            displayDays = dbItem.inputDays;
          }
        }

        mergedDeductions.add({
          'name': dbItem.name,
          'amount': NumberFormatHelper.formatAmountForInput(finalAmount),
          'isMonthly': dbItem.isMonthlyPayout,
          'dailyAmount': dbItem.amount, // 每天金额
          'days': displayDays, // 天数
          'calcMode': dbItem.calcMode,
          'percent': dbItem.percent,
          'baseType': dbItem.baseType,
          'percentBase': dbItem.resolvePercentBase(
            basicSalary: basicSalary,
            payableAmount: payableAmount,
          ),
        });
      }
    }

    // 再添加 SharedPreferences 中选中的项目（如果不在数据库中，且不是假期扣款）
    for (var spItem in spDeductionItems) {
      final itemName = spItem['name'] as String;
      if (leaveNames.contains(itemName)) {
        // 假期扣款项目后面统一由 _calculateLeaveDeductions 控制是否展示
        continue;
      }
      if (!deductionNames.contains(itemName)) {
        deductionNames.add(itemName);
        // 如果数据库中不存在，金额为 0.0
        mergedDeductions.add({
          'name': itemName,
          'amount': NumberFormatHelper.formatAmountForInput(0),
        });
      }
    }

    // 添加假期扣款项目：事假、病假、其他假
    final leaveDeductions = await _calculateLeaveDeductions(
      selectedLeaveNames: selectedLeaveNames,
      l10n: l10n,
    );
    if (!_isCurrentLoad(gen)) return false;
    for (var leaveItem in leaveDeductions) {
      mergedDeductions.add(leaveItem);
    }

    // 更新状态
    if (!mounted || !_isCurrentLoad(gen)) return false;
    setState(() {
      _allowanceItems = mergedAllowances;
      _deductionItems = mergedDeductions;
    });
    return true;
  }

  // 计算假期扣款（内置无薪 + 自建无薪）
  // selectedLeaveNames：用户在"管理扣款"中勾选的假期项目名称（可以在没有请假记录时强制显示）
  Future<List<Map<String, dynamic>>> _calculateLeaveDeductions({
    Set<String>? selectedLeaveNames,
    required AppLocalizations l10n,
  }) async {
    selectedLeaveNames ??= {};
    final start = widget.cycleRange['start']!;
    final end = widget.cycleRange['end']!;
    await LeaveTypeCatalog.ensureLoaded();

    final amounts = <int, double>{};
    final minutes = <int, int>{};

    for (var record in _records) {
      final recordDate = DateTime(
        record.date.year,
        record.date.month,
        record.date.day,
      );
      final cycleStart = DateTime(start.year, start.month, start.day);
      final cycleEnd = DateTime(end.year, end.month, end.day);

      if ((recordDate.isAtSameMomentAs(cycleStart) ||
              recordDate.isAfter(cycleStart)) &&
          (recordDate.isAtSameMomentAs(cycleEnd) ||
              recordDate.isBefore(cycleEnd))) {
        if (record.leaveType == null || record.leaveDuration == null) continue;
        final leaveType = record.leaveType!;
        if (Constants.isPaidLeaveType(leaveType)) continue;
        minutes[leaveType] = (minutes[leaveType] ?? 0) + record.leaveDuration!;
        amounts[leaveType] =
            (amounts[leaveType] ?? 0.0) + (record.leaveDeductionAmount ?? 0.0);
      }
    }

    final leaveDeductions = <Map<String, dynamic>>[];
    final shown = <int>{};
    for (final def in LeaveTypeCatalog.deductibleSync()) {
      final name = def.label(l10n);
      final mins = minutes[def.id] ?? 0;
      final amt = amounts[def.id] ?? 0.0;
      if (mins <= 0 && !selectedLeaveNames.contains(name)) continue;
      shown.add(def.id);
      leaveDeductions.add({
        'name': name,
        'leaveType': def.id,
        'amount': NumberFormatHelper.formatAmountForInput(amt),
        'hours': mins / 60.0,
      });
    }

    for (final id in minutes.keys) {
      if (shown.contains(id)) continue;
      final mins = minutes[id] ?? 0;
      if (mins <= 0) continue;
      final name = Constants.leaveTypeName(l10n, id);
      leaveDeductions.add({
        'name': name.isEmpty ? l10n.sectionLeave : name,
        'leaveType': id,
        'amount': NumberFormatHelper.formatAmountForInput(amounts[id] ?? 0.0),
        'hours': mins / 60.0,
      });
    }

    return leaveDeductions;
  }

  PayPeriodRange _overtimeRangeForSalary(PayPeriodRange salaryRange) {
    if (widget.customViewRange) return salaryRange;
    if (widget.systemType == WorkSystemConstants.monthlyThresholdOvertime) {
      return salaryRange;
    }
    return OvertimePeriodResolver.resolve(widget.salaryConfig, salaryRange);
  }

  /// 返回 false 表示加载已被更新的周期请求取代。
  Future<bool> _calculateBaseSalary(int gen) async {
    final config = widget.salaryConfig;

    final start = widget.cycleRange['start']!;
    final end = widget.cycleRange['end']!;
    final salaryRange = PayPeriodRange(start: start, end: end);
    final otRange = _overtimeRangeForSalary(salaryRange);
    final otStart = otRange.startDate;
    final otEnd = otRange.endDate;

    final salaryPeriodRecords = _records.where((r) {
      final rd = DateTime(r.date.year, r.date.month, r.date.day);
      final s = DateTime(start.year, start.month, start.day);
      final e = DateTime(end.year, end.month, end.day);
      return (rd.isAtSameMomentAs(s) || rd.isAfter(s)) &&
          (rd.isAtSameMomentAs(e) || rd.isBefore(e));
    }).toList();
    final baseSalary = await SalaryConfig.resolveMonthlySalaryForCycle(
      asOf: DateTime(end.year, end.month, end.day),
      records: salaryPeriodRecords,
      config: config,
    );
    if (!_isCurrentLoad(gen)) return false;
    final midCycleTip = await SalaryHistoryHelper.midCycleMonthlySalaryTip(
      cycleStart: DateTime(start.year, start.month, start.day),
      cycleEnd: DateTime(end.year, end.month, end.day),
      periodRecords: salaryPeriodRecords,
    );
    if (!_isCurrentLoad(gen)) return false;

    _baseSalary = baseSalary;
    _midCycleSalaryTip = midCycleTip;

    _overtimeSalary = 0;
    List<WorkRecord> periodRecords = [];
    if (widget.systemType == WorkSystemConstants.monthlyThresholdOvertime) {
      periodRecords = salaryPeriodRecords;
      _overtimeSalary = RegionFactory.current
          .calculateThresholdCycleStats(
            periodRecords: periodRecords,
            salaryConfig: widget.salaryConfig,
          )
          .overtimeIncome;
    } else if (widget.systemType != WorkSystemConstants.hourlyWage) {
      periodRecords = _records.where((r) {
        final rd = DateTime(r.date.year, r.date.month, r.date.day);
        return (rd.isAtSameMomentAs(otStart) || rd.isAfter(otStart)) &&
            (rd.isAtSameMomentAs(otEnd) || rd.isBefore(otEnd));
      }).toList();
      _overtimeSalary = RecordCycleStatsHelper.calculateCycleStats(
        periodRecords: periodRecords,
        systemType: widget.systemType,
      ).overtimeIncome;
    }
    return true;
  }

  double _sumWorkHourIncome() {
    var total = 0.0;
    for (final entry in _workHourIncomeByJob.values) {
      total += entry['totalWage'] ?? 0.0;
    }
    return total;
  }

  void _calculateWorkHourIncomeByJob() {
    _workHourIncomeByJob.clear();

    final start = widget.cycleRange['start']!;
    final end = widget.cycleRange['end']!;

    for (var r in _records) {
      // 只统计时薪制度的记录
      if (r.systemType != WorkSystemConstants.hourlyWage) continue;

      final rd = DateTime(r.date.year, r.date.month, r.date.day);
      final s = DateTime(start.year, start.month, start.day);
      final e = DateTime(end.year, end.month, end.day);

      if ((rd.isAtSameMomentAs(s) || rd.isAfter(s)) &&
          (rd.isAtSameMomentAs(e) || rd.isBefore(e))) {
        final jobName = r.jobname ?? 'Job';

        // 计算正常工作时长和加班时长
        final normalMinutes = (r.duration) - (r.overtimeDuration ?? 0);
        final overtimeMinutes = r.overtimeDuration ?? 0;

        // 总工作时长和总工资（含小费）
        final totalHours = (normalMinutes + overtimeMinutes) / 60.0;
        final totalWage = r.recordedWorkIncome;

        // 计算时薪：优先使用记录的时薪，否则用总工资/总时长
        double hourlyWage = r.hourlyWage ?? 0.0;
        if (hourlyWage == 0.0 && totalHours > 0) {
          hourlyWage = totalWage / totalHours;
        }

        if (!_workHourIncomeByJob.containsKey(jobName)) {
          _workHourIncomeByJob[jobName] = {
            'totalHours': 0.0,
            'totalWage': 0.0,
            'hourlyWage': 0.0,
          };
        }

        _workHourIncomeByJob[jobName]!['totalHours'] =
            (_workHourIncomeByJob[jobName]!['totalHours'] ?? 0.0) + totalHours;
        _workHourIncomeByJob[jobName]!['totalWage'] =
            (_workHourIncomeByJob[jobName]!['totalWage'] ?? 0.0) + totalWage;

        // 计算加权平均时薪：总工资 / 总时长
        final finalTotalHours =
            _workHourIncomeByJob[jobName]!['totalHours'] ?? 0.0;
        final finalTotalWage =
            _workHourIncomeByJob[jobName]!['totalWage'] ?? 0.0;
        if (finalTotalHours > 0) {
          _workHourIncomeByJob[jobName]!['hourlyWage'] =
              finalTotalWage / finalTotalHours;
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading || _netIncomeResult == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final result = _netIncomeResult!;
    final totalDeduction = result.totalDeduction;
    final totalAllowance = NetIncomeHelper.sumAmountItems(_allowanceItems);
    final workHourIncome = result.workIncome;
    final payableAmount = result.payableAmount;
    final netIncome = result.netIncome;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (widget.customViewRange) ...[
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
                    AppLocalizations.of(context)!.viewRangeCustomHint,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              _buildEnhancedIncomeCard(
                netIncome,
                payableAmount,
                totalDeduction,
              ),
              const SizedBox(height: 20),
              // 时薪制度：显示工时收入；其他制度：显示基本项目
              if (widget.systemType == WorkSystemConstants.hourlyWage) ...[
                _buildWorkHourIncomeSection(workHourIncome),
                const SizedBox(height: 12),
              ] else ...[
                _buildSection(
                  icon: Icons.monetization_on,
                  iconColor: Colors.blue,
                  title: AppLocalizations.of(context)!.labelBasicItems,
                  total: NumberFormatHelper.formatAmount(workHourIncome),
                  items: [
                    _buildItem(
                      AppLocalizations.of(context)!.labelBasicSalary,
                      NumberFormatHelper.formatAmount(_baseSalary),
                    ),
                    _buildItem(
                      AppLocalizations.of(context)!.labelOvertimeSalary,
                      NumberFormatHelper.formatAmount(_overtimeSalary),
                    ),
                  ],
                  isExpanded: _isBaseExpanded,
                  onToggle: () =>
                      setState(() => _isBaseExpanded = !_isBaseExpanded),
                ),
                if (_midCycleSalaryTip != null) ...[
                  const SizedBox(height: 8),
                  _buildMidCycleSalaryTip(context, _midCycleSalaryTip!),
                ],
                const SizedBox(height: 12),
              ],
              if (!widget.customViewRange) ...[
                _buildSection(
                  icon: Icons.add_circle,
                  iconColor: Colors.orange,
                  title: AppLocalizations.of(context)!.labelSubsidyItems,
                  total: totalAllowance > 0
                      ? '+${NumberFormatHelper.formatAmount(totalAllowance)}'
                      : NumberFormatHelper.formatAmount(0),
                  items: _allowanceItems
                      .map(
                        (item) => item['isAutoCalculated'] == true
                            ? _buildAutoAllowanceClickableItem(
                                _allowanceItemDisplayName(item),
                                '+${NumberFormatHelper.formatAmount(_itemAmount(item))}',
                                item,
                              )
                            : _buildClickableItem(
                                _allowanceItemDisplayName(item),
                                '+${NumberFormatHelper.formatAmount(_itemAmount(item))}',
                                item,
                                ItemType.allowance,
                              ),
                      )
                      .toList(),
                  footer: _buildTextButton(
                    context,
                    AppLocalizations.of(context)!.btnManageSubsidies,
                    ItemType.allowance,
                    AppLocalizations.of(context)!.labelSubsidyItems,
                  ),
                  isExpanded: _isAllowanceExpanded,
                  onToggle: () => setState(
                    () => _isAllowanceExpanded = !_isAllowanceExpanded,
                  ),
                ),
                const SizedBox(height: 12),
                _buildSection(
                  icon: Icons.remove_circle,
                  iconColor: Colors.redAccent,
                  title: AppLocalizations.of(context)!.labelDeductionItems,
                  total: totalDeduction > 0
                      ? '-${NumberFormatHelper.formatAmount(totalDeduction)}'
                      : NumberFormatHelper.formatAmount(0),
                  items: _deductionItems
                      .map(
                        (item) => _buildClickableItem(
                          item['name'],
                          '-${NumberFormatHelper.formatAmount(_itemAmount(item))}',
                          item,
                          ItemType.deduction,
                        ),
                      )
                      .toList(),
                  footer: _buildTextButton(
                    context,
                    AppLocalizations.of(context)!.btnManageDeductions,
                    ItemType.deduction,
                    AppLocalizations.of(context)!.labelDeductionItems,
                  ),
                  isExpanded: _isDeductionExpanded,
                  onToggle: () => setState(
                    () => _isDeductionExpanded = !_isDeductionExpanded,
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ],
          ),
        ),
        if (!widget.customViewRange) _buildBottomButton(),
      ],
    );
  }

  Widget _buildMidCycleSalaryTip(
    BuildContext context,
    MidCycleMonthlySalaryTip tip,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final dateStr = DateFormat('yyyy/M/d').format(tip.effectiveFrom);
    final salaryStr = NumberFormatHelper.formatAmount(tip.newSalary);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E8),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE8D4A8)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, size: 18, color: Color(0xFFB8860B)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n.hintMidCycleMonthlySalary(dateStr, salaryStr),
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF6B5A2E),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedIncomeCard(
    double netIncome,
    double payableAmount,
    double totalDeduction,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.backgroundWhite,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.customViewRange
                ? AppLocalizations.of(context)!.labelTotalIncome
                : PayPeriodLabels.netIncomeLabel(
                    AppLocalizations.of(context)!,
                    PayPeriodConfig.fromSalaryConfig(widget.salaryConfig).type,
                  ),
            style: const TextStyle(
              fontSize: 16,
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            NumberFormatHelper.formatAmount(netIncome),
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w600,
              color: AppColors.amount,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildIncomeMetaItem(
                  label: AppLocalizations.of(context)!.labelPayableAmount,
                  amount: NumberFormatHelper.formatAmount(payableAmount),
                  alignEnd: false,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildIncomeMetaItem(
                  label: AppLocalizations.of(context)!.labelTotalDeduction,
                  amount: '-${NumberFormatHelper.formatAmount(totalDeduction)}',
                  alignEnd: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 标签可省略，金额不截断。
  Widget _buildIncomeMetaItem({
    required String label,
    required String amount,
    required bool alignEnd,
  }) {
    return Row(
      mainAxisAlignment: alignEnd
          ? MainAxisAlignment.end
          : MainAxisAlignment.start,
      children: [
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: alignEnd ? TextAlign.end : TextAlign.start,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          amount,
          maxLines: 1,
          style: const TextStyle(
            fontSize: 14,
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildSection({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String total,
    required List<Widget> items,
    required bool isExpanded,
    required VoidCallback onToggle,
    Widget? footer,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.backgroundWhite,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Icon(icon, color: iconColor, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    total,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: Colors.grey,
                    size: 18,
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded) ...[
            const Divider(height: 1, indent: 16, endIndent: 16),
            ...items,
            if (footer != null) footer,
          ],
        ],
      ),
    );
  }

  Widget _buildWorkHourIncomeSection(double totalWorkHourIncome) {
    // 计算所有job的总收入
    double totalAllJobsIncome = 0.0;
    for (var entry in _workHourIncomeByJob.values) {
      totalAllJobsIncome += entry['totalWage'] ?? 0.0;
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(
              () => _isWorkHourIncomeExpanded = !_isWorkHourIncomeExpanded,
            ),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  // 蓝色圆形图标
                  Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Text(
                        '¥',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    AppLocalizations.of(context)!.labelHourlyWorkIncome,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    NumberFormatHelper.formatAmount(totalAllJobsIncome),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    _isWorkHourIncomeExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: Colors.grey,
                    size: 18,
                  ),
                ],
              ),
            ),
          ),
          if (_isWorkHourIncomeExpanded) ...[
            const Divider(height: 1, indent: 16, endIndent: 16),
            ..._workHourIncomeByJob.entries.map((entry) {
              final jobName = entry.key;
              final data = entry.value;
              final totalWage = data['totalWage'] ?? 0.0;

              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 28),
                    Expanded(
                      child: Text(
                        jobName,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    Text(
                      NumberFormatHelper.formatAmount(totalWage),
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  Widget _buildItem(String label, String value, {bool hasArrow = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          const SizedBox(width: 28),
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (hasArrow) ...[
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right, color: Colors.grey, size: 18),
          ],
        ],
      ),
    );
  }

  Widget _buildAutoAllowanceClickableItem(
    String label,
    String value,
    Map<String, dynamic> item,
  ) {
    return InkWell(
      onTap: () async {
        if (item['autoAllowanceType'] !=
            KoWeeklyHolidayAllowanceConfig.autoAllowanceType) {
          return;
        }
        final jobName = item['jobName'] as String?;
        final jobId = item['jobId'] as String?;
        if ((jobName == null || jobName.isEmpty) &&
            (jobId == null || jobId.isEmpty)) {
          return;
        }

        final start = widget.cycleRange['start']!;
        final end = widget.cycleRange['end']!;
        final cycleStart = DateTime(start.year, start.month, start.day);
        final cycleEnd = DateTime(end.year, end.month, end.day);
        final periodRecords = _records.where((r) {
          final rd = DateTime(r.date.year, r.date.month, r.date.day);
          return (rd.isAtSameMomentAs(cycleStart) || rd.isAfter(cycleStart)) &&
              (rd.isAtSameMomentAs(cycleEnd) || rd.isBefore(cycleEnd));
        }).toList();

        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => KoWeeklyHolidayAllowanceDetailPage(
              jobName: jobName ?? '',
              jobId: jobId,
              cycleStart: cycleStart,
              cycleEnd: cycleEnd,
              periodRecords: periodRecords,
            ),
          ),
        );
        if (mounted) {
          await _loadData();
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            const SizedBox(width: 28),
            Text(
              label,
              style: AppText.bodySecondary.copyWith(fontSize: 14),
            ),
            const Spacer(),
            Text(
              value,
              style: AppText.bodySecondary.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right, color: AppColors.textTertiary, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _buildClickableItem(
    String label,
    String value,
    Map<String, dynamic> item,
    ItemType itemType,
  ) {
    // 如果是按天发放，显示 "每天金额 x 天数 = 总金额"
    final bool isMonthly = item['isMonthly'] ?? true;
    final bool isHourly = item['isHourly'] == true;
    final double? dailyAmount = item['dailyAmount'];
    final double? days = item['days'];
    final double? hours = (item['hours'] as num?)?.toDouble();
    final bool showConditionDetail = item['showConditionDetail'] == true;
    // 有发放条件的按日/按小时：只显示金额 + ⓘ；无条件才显示短公式
    final bool showDailyFormula =
        !showConditionDetail &&
        !isMonthly &&
        !isHourly &&
        dailyAmount != null &&
        days != null &&
        days > 0;
    final bool showHourlyFormula =
        !showConditionDetail &&
        isHourly &&
        dailyAmount != null &&
        hours != null &&
        item['conditionMet'] != false;
    final bool isPercent =
        isMonthly &&
        !isHourly &&
        (item['calcMode'] as int? ?? AllowanceCalcMode.fixed) ==
            AllowanceCalcMode.percent &&
        (item['percent'] as num?) != null;

    // 构建显示文本
    String displayValue = value;
    if (showDailyFormula) {
      // 按天发放：显示 "15x3 = +45" 格式。单价保留小数，天数不是金额。
      final dailyAmountStr = NumberFormatHelper.formatAmountForInput(
        dailyAmount,
      );
      final daysStr = days == days.roundToDouble()
          ? days.toInt().toString()
          : days.toStringAsFixed(1);
      displayValue = '$dailyAmountStr×$daysStr = $value';
    } else if (showHourlyFormula) {
      final rateStr = NumberFormatHelper.formatAmountForInput(dailyAmount);
      final hoursStr = hours == hours.roundToDouble()
          ? hours.toInt().toString()
          : hours.toStringAsFixed(1);
      displayValue = '$rateStr×$hoursStr = $value';
    } else if (isPercent) {
      final percent = (item['percent'] as num).toDouble();
      final percentStr = percent == percent.roundToDouble()
          ? percent.toInt().toString()
          : percent.toString();
      final percentBase = (item['percentBase'] as num?)?.toDouble();
      if (percentBase != null) {
        final baseStr = NumberFormatHelper.formatAmountForInput(percentBase);
        displayValue = '$percentStr%×$baseStr = $value';
      } else {
        displayValue = '$percentStr% = $value';
      }
    }

    return InkWell(
      onTap: () async {
        // 生成周期键（用于兼容，实际不再使用）
        final endDate = widget.cycleRange['end']!;
        final cycleKey =
            '${endDate.year}-${endDate.month.toString().padLeft(2, '0')}';

        // 假期扣款（事假/病假/其他假）跳转到明細頁
        final leaveType = item['leaveType'] as int?;
        if (itemType == ItemType.deduction && leaveType != null) {
          // 過濾出當前週期內、對應假期類型的所有請假記錄
          final start = widget.cycleRange['start']!;
          final end = widget.cycleRange['end']!;
          final cycleStart = DateTime(start.year, start.month, start.day);
          final cycleEnd = DateTime(end.year, end.month, end.day);

          final List<WorkRecord> leaveRecords = _records.where((r) {
            if (r.leaveType != leaveType || r.leaveDuration == null) {
              return false;
            }
            final rd = DateTime(r.date.year, r.date.month, r.date.day);
            return (rd.isAtSameMomentAs(cycleStart) ||
                    rd.isAfter(cycleStart)) &&
                (rd.isAtSameMomentAs(cycleEnd) || rd.isBefore(cycleEnd));
          }).toList();

          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => LeaveDeductionRecordsPage(
                leaveType: leaveType,
                records: leaveRecords,
              ),
            ),
          );
          return;
        }

        // 其他项目仍然使用原有的金额设定页面
        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AllowanceAmountSettingPage(
              itemName: label,
              itemType: itemType,
              cycleKey: cycleKey,
              cycleRange: widget.cycleRange,
            ),
          ),
        );
        if (result == true) {
          await _loadData();
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            const SizedBox(width: 28),
            Expanded(
              child: Text(
                label,
                style: AppText.bodySecondary.copyWith(fontSize: 14),
              ),
            ),
            if (showConditionDetail) ...[
              GestureDetector(
                onTap: () => _showConditionDetailsDialog(label, item),
                behavior: HitTestBehavior.opaque,
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  child: Icon(
                    Icons.info_outline,
                    size: 18,
                    color: AppColors.textTertiary,
                  ),
                ),
              ),
            ],
            Text(
              displayValue,
              style: AppText.bodySecondary.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right, color: AppColors.textTertiary, size: 18),
          ],
        ),
      ),
    );
  }

  String _formatHoursPlain(double hours) {
    return hours == hours.roundToDouble()
        ? hours.toInt().toString()
        : hours.toStringAsFixed(1);
  }

  void _showConditionDetailsDialog(String title, Map<String, dynamic> item) {
    final l10n = AppLocalizations.of(context)!;
    final kind = item['conditionDetailKind'] as String? ?? 'tier';
    final details =
        (item['conditionDayDetails'] as List?)?.cast<Map<String, dynamic>>() ??
        const [];
    final totalText = item['amount']?.toString() ?? '';
    final threshold = (item['thresholdHours'] as num?)?.toDouble();
    final rate = (item['dailyAmount'] as num?)?.toDouble();
    final totalHours = (item['hours'] as num?)?.toDouble();
    final conditionMet = item['conditionMet'] != false;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.backgroundWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          l10n.allowanceTierDetailTitle(title),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: _buildConditionDetailContent(
            l10n: l10n,
            kind: kind,
            details: details,
            totalText: totalText,
            threshold: threshold,
            rate: rate,
            totalHours: totalHours,
            conditionMet: conditionMet,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.btnConfirm),
          ),
        ],
      ),
    );
  }

  Widget _buildConditionDetailContent({
    required AppLocalizations l10n,
    required String kind,
    required List<Map<String, dynamic>> details,
    required String totalText,
    double? threshold,
    double? rate,
    double? totalHours,
    required bool conditionMet,
  }) {
    if (kind == 'hourly') {
      final summary = !conditionMet && threshold != null && totalHours != null
          ? l10n.allowanceHourlyDetailNotMet(
              _formatHoursPlain(totalHours),
              _formatHoursPlain(threshold),
            )
          : (rate != null && totalHours != null
                ? l10n.allowanceHourlyDetailSummary(
                    NumberFormatHelper.formatAmountForInput(rate),
                    _formatHoursPlain(totalHours),
                  )
                : null);

      if (details.isEmpty && summary == null) {
        return Text(
          l10n.allowanceTierDetailEmpty,
          style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
        );
      }

      return ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.5,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (summary != null) ...[
              Text(
                summary,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (details.isNotEmpty)
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: details.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final row = details[index];
                    final date = row['date'] as DateTime;
                    final hours = (row['hours'] as num).toDouble();
                    final dateStr =
                        '${date.month}/${date.day.toString().padLeft(2, '0')}';
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 48,
                            child: Text(
                              dateStr,
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              l10n.allowanceHourlyDetailDayHours(
                                _formatHoursPlain(hours),
                              ),
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                children: [
                  Text(
                    l10n.allowanceTierDetailTotal,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    totalText,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // daily / tier
    if (details.isEmpty) {
      return Text(
        l10n.allowanceTierDetailEmpty,
        style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
      );
    }

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.5,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: details.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final row = details[index];
                final date = row['date'] as DateTime;
                final hours = (row['hours'] as num).toDouble();
                final thresholdHours = (row['thresholdHours'] as num)
                    .toDouble();
                final amount = (row['amount'] as num).toDouble();
                final dateStr =
                    '${date.month}/${date.day.toString().padLeft(2, '0')}';
                final amountStr = NumberFormatHelper.formatAmountPlain(amount);
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 48,
                        child: Text(
                          dateStr,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          l10n.allowanceTierDetailRow(
                            _formatHoursPlain(hours),
                            _formatHoursPlain(thresholdHours),
                          ),
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            height: 1.35,
                          ),
                        ),
                      ),
                      Text(
                        amountStr,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Row(
              children: [
                Text(
                  l10n.allowanceTierDetailTotal,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                Text(
                  totalText,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextButton(
    BuildContext context,
    String text,
    ItemType type,
    String title,
  ) {
    return GestureDetector(
      onTap: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ItemsManagementPage(type: type, title: title),
          ),
        );
        if (result == true) _loadData();
      },
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Center(
          child: Text(
            text,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomButton() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundWhite,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: _importLastMonthConfig,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.buttonPrimary,
          foregroundColor: AppColors.buttonPrimaryText,
          minimumSize: const Size(double.infinity, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        child: Text(
          AppLocalizations.of(context)!.btnImportLastMonthConfig,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}
