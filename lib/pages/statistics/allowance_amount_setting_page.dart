import 'package:flutter/material.dart';
import '../../db/database_helper.dart';
import '../../models/allowance_item.dart';
import 'items_management_page.dart';
import '../../widgets/money_amount_text_field.dart';
import '../../utils/number_format_helper.dart';
import '../../utils/toast_helper.dart';
import '../../utils/app_colors.dart';
import '../../utils/pay_period_config.dart';
import '../../utils/pay_period_helper.dart';
import '../../utils/salary_config.dart';
import '../../region/region_factory.dart';
import '../../utils/constants.dart';
import '../../utils/leave_type_catalog.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';

// 项目类型常量：与 ItemType 对应
const int _itemTypeAllowance = 0; // 补贴
const int _itemTypeDeduction = 1; // 扣款

class AllowanceAmountSettingPage extends StatefulWidget {
  final String itemName;
  final ItemType itemType; // 项目类型：allowance, deduction
  final String cycleKey; // 格式: "YYYY-MM"
  final Map<String, DateTime> cycleRange;

  const AllowanceAmountSettingPage({
    super.key,
    required this.itemName,
    required this.itemType,
    required this.cycleKey,
    required this.cycleRange,
  });

  @override
  State<AllowanceAmountSettingPage> createState() =>
      _AllowanceAmountSettingPageState();
}

class _AllowanceAmountSettingPageState
    extends State<AllowanceAmountSettingPage> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _percentController = TextEditingController();
  final TextEditingController _customBaseController = TextEditingController();
  final TextEditingController _customHoursController = TextEditingController();
  final TextEditingController _thresholdController = TextEditingController();
  final TextEditingController _thresholdDaysController =
      TextEditingController();

  /// 按日阶梯（就高择一）
  bool _useTierLadder = false;
  final List<TextEditingController> _tierHoursControllers = [];
  final List<TextEditingController> _tierAmountControllers = [];

  /// 发放方式：见 [AllowancePayoutType]
  int _payoutType = AllowancePayoutType.monthly;
  bool _autoDays = false;
  double _days = 0.0;
  int _calcMode = AllowanceCalcMode.fixed;
  int _baseType = AllowancePercentBase.payable;
  int _hoursSource = AllowanceHoursSource.overtime;
  bool _conditionEnabled = false;
  int _conditionSource = AllowanceHoursSource.overtime;
  int _dayTypeFilter = AllowanceDayTypeFilter.all;

  /// 按月条件互斥：出勤天数 / 按假别扣除
  int _monthlyConditionMode = AllowanceMonthlyConditionMode.attendanceDays;
  final Map<int, TextEditingController> _leaveDeductControllers = {};

  bool get _isDeduction => widget.itemType == ItemType.deduction;

  bool get _isMonthly => _payoutType == AllowancePayoutType.monthly;

  bool get _isDaily => _payoutType == AllowancePayoutType.daily;

  bool get _isHourly => _payoutType == AllowancePayoutType.hourly;

  /// 津贴：三种发放方式均可设条件（语义不同）
  bool get _canUseCondition =>
      !_isDeduction && (_isDaily || _isMonthly || _isHourly);

  bool get _showConditionSettings => _canUseCondition && _conditionEnabled;

  /// 仅按日：选「按哪种时数判断当天是否达标」
  bool get _showConditionHoursSource => _showConditionSettings && _isDaily;

  /// 按日 / 按小时：时数门槛
  bool get _showConditionHoursThreshold =>
      _showConditionSettings && (_isDaily || _isHourly);

  /// 仅按月 + 出勤满 N 天
  bool get _showConditionMinDays =>
      _showConditionSettings &&
      _isMonthly &&
      _monthlyConditionMode == AllowanceMonthlyConditionMode.attendanceDays;

  /// 仅按月 + 按假别扣除
  bool get _showLeaveDeductRules =>
      _showConditionSettings &&
      _isMonthly &&
      _monthlyConditionMode == AllowanceMonthlyConditionMode.leaveDeduct;

  /// 仅按日：按当前地区日类型筛选（各国名称不同）
  bool get _showConditionDayType => _showConditionSettings && _isDaily;

  /// 按日 + 条件：可切换「单一门槛 / 阶梯择一」
  bool get _showDailyTierMode =>
      !_isDeduction && _isDaily && _showConditionSettings;

  bool get _showPercentSettings =>
      _isDeduction && _isMonthly && _calcMode == AllowanceCalcMode.percent;

  void _clearTierControllers() {
    for (final c in _tierHoursControllers) {
      c.dispose();
    }
    for (final c in _tierAmountControllers) {
      c.dispose();
    }
    _tierHoursControllers.clear();
    _tierAmountControllers.clear();
  }

  TextEditingController _leaveDeductControllerFor(int leaveType) {
    return _leaveDeductControllers.putIfAbsent(
      leaveType,
      () => TextEditingController(),
    );
  }

  void _clearLeaveDeductControllers() {
    for (final c in _leaveDeductControllers.values) {
      c.dispose();
    }
    _leaveDeductControllers.clear();
  }

  List<int> _leaveTypeIdsForDeduct() =>
      LeaveTypeCatalog.allSync().map((e) => e.id).toList();

  void _loadLeaveDeductControllers(List<AllowanceLeaveDeductRule> rules) {
    _clearLeaveDeductControllers();
    final byType = <int, double>{for (final r in rules) r.leaveType: r.amount};
    for (final type in _leaveTypeIdsForDeduct()) {
      final amount = byType[type];
      _leaveDeductControllerFor(type).text = amount != null && amount > 0
          ? NumberFormatHelper.formatAmountDisplayField(amount)
          : '';
    }
  }

  List<AllowanceLeaveDeductRule> _collectLeaveDeductRules() {
    final rules = <AllowanceLeaveDeductRule>[];
    for (final type in _leaveTypeIdsForDeduct()) {
      final text = _leaveDeductControllerFor(type).text.trim();
      if (text.isEmpty) continue;
      final amount = NumberFormatHelper.parseAmountInput(text);
      if (amount == null || amount <= 0) continue;
      rules.add(AllowanceLeaveDeductRule(leaveType: type, amount: amount));
    }
    return rules;
  }

  void _setTierControllersFromRules(List<AllowanceDailyTierRule> rules) {
    _clearTierControllers();
    final source = rules.isEmpty
        ? [
            const AllowanceDailyTierRule(thresholdHours: 2, amount: 50),
            const AllowanceDailyTierRule(thresholdHours: 3, amount: 100),
          ]
        : rules;
    for (final rule in source) {
      _tierHoursControllers.add(
        TextEditingController(
          text: rule.thresholdHours > 0
              ? _formatHoursForField(rule.thresholdHours)
              : '',
        ),
      );
      _tierAmountControllers.add(
        TextEditingController(
          text: rule.amount > 0
              ? NumberFormatHelper.formatAmountDisplayField(rule.amount)
              : '',
        ),
      );
    }
  }

  void _addTierRow() {
    setState(() {
      _tierHoursControllers.add(TextEditingController());
      _tierAmountControllers.add(TextEditingController());
    });
  }

  void _removeTierRow(int index) {
    if (_tierHoursControllers.length <= 1) return;
    setState(() {
      _tierHoursControllers.removeAt(index).dispose();
      _tierAmountControllers.removeAt(index).dispose();
    });
  }

  List<AllowanceDailyTierRule>? _parseTierInputs(AppLocalizations l10n) {
    final rules = <AllowanceDailyTierRule>[];
    final seenHours = <String>{};
    for (var i = 0; i < _tierHoursControllers.length; i++) {
      final hours = double.tryParse(
        _tierHoursControllers[i].text.trim().replaceAll(',', '.'),
      );
      final amount = NumberFormatHelper.parseAmountInput(
        _tierAmountControllers[i].text.trim(),
      );
      if (hours == null || hours <= 0 || amount == null || amount <= 0) {
        ToastHelper.showWarning(context, l10n.allowanceMsgInputValidTier);
        return null;
      }
      final key = hours.toStringAsFixed(4);
      if (!seenHours.add(key)) {
        ToastHelper.showWarning(context, l10n.allowanceMsgDuplicateTierHours);
        return null;
      }
      rules.add(AllowanceDailyTierRule(thresholdHours: hours, amount: amount));
    }
    if (rules.isEmpty) {
      ToastHelper.showWarning(context, l10n.allowanceMsgInputValidTier);
      return null;
    }
    rules.sort((a, b) => a.thresholdHours.compareTo(b.thresholdHours));
    return rules;
  }

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<String> _cycleStorageKey() async {
    final config = await SalaryConfig.load();
    final payPeriodConfig = PayPeriodConfig.fromSalaryConfig(config);
    final range = PayPeriodRange(
      start: widget.cycleRange['start']!,
      end: widget.cycleRange['end']!,
    );
    return PayPeriodHelper.storageKey(payPeriodConfig, range);
  }

  Future<void> _loadData() async {
    await LeaveTypeCatalog.ensureLoaded();
    final cycleMonth = await _cycleStorageKey();

    final itemType = widget.itemType == ItemType.allowance
        ? _itemTypeAllowance
        : _itemTypeDeduction;

    final item = await DatabaseHelper.instance.getAllowanceItem(
      itemType,
      widget.itemName,
      cycleMonth,
    );

    if (item != null) {
      setState(() {
        // 扣款不支持按小时：若历史异常数据则回退按月
        if (_isDeduction && item.isHourlyPayout) {
          _payoutType = AllowancePayoutType.monthly;
        } else {
          _payoutType = item.isMonthly;
        }
        _autoDays = item.autoDays == 1;
        _days = item.inputDays ?? 0.0;
        _calcMode = _isDeduction && _payoutType == AllowancePayoutType.monthly
            ? item.calcMode
            : AllowanceCalcMode.fixed;
        _baseType = item.baseType;
        // 按小时已取消「自定义时数」，历史数据回退到加班时数
        if (item.isHourlyPayout &&
            item.hoursSource == AllowanceHoursSource.custom) {
          _hoursSource = AllowanceHoursSource.overtime;
        } else {
          _hoursSource = item.hoursSource;
        }
        _conditionEnabled =
            !_isDeduction &&
            (item.isDailyPayout ||
                item.isMonthlyPayout ||
                item.isHourlyPayout) &&
            item.conditionEnabled == 1;
        _conditionSource = item.conditionSource;
        _dayTypeFilter = item.dayTypeFilter;
        _sanitizeDayTypeFilterForRegion();
        _monthlyConditionMode = item.monthlyConditionMode;
        if (_conditionEnabled &&
            item.isMonthlyPayout &&
            item.leaveDeductRules.isNotEmpty) {
          _monthlyConditionMode = AllowanceMonthlyConditionMode.leaveDeduct;
        }
        _amountController.text = item.amount > 0
            ? NumberFormatHelper.formatAmountDisplayField(item.amount)
            : '';
        _percentController.text = item.percent != null && item.percent! > 0
            ? _formatPercentForField(item.percent!)
            : '';
        _customBaseController.text =
            item.customBase != null && item.customBase! > 0
            ? NumberFormatHelper.formatAmountDisplayField(item.customBase!)
            : '';
        _customHoursController.text = '';
        _thresholdController.text =
            item.thresholdHours != null && item.thresholdHours! > 0
            ? _formatHoursForField(item.thresholdHours!)
            : '';
        _thresholdDaysController.text =
            item.thresholdDays != null && item.thresholdDays! > 0
            ? _formatHoursForField(item.thresholdDays!)
            : '';
        final tiers = item.dailyTierRules;
        _useTierLadder = item.isDailyPayout && tiers.isNotEmpty;
        if (_useTierLadder) {
          _setTierControllersFromRules(tiers);
        } else {
          _clearTierControllers();
        }
        if (item.isMonthlyPayout) {
          _loadLeaveDeductControllers(item.leaveDeductRules);
        } else {
          _clearLeaveDeductControllers();
        }
      });
    } else {
      setState(() {
        _amountController.text = '';
        _percentController.text = '';
        _customBaseController.text = '';
        _customHoursController.text = '';
        _thresholdController.text = '';
        _thresholdDaysController.text = '';
        _payoutType = AllowancePayoutType.monthly;
        _autoDays = false;
        _days = 0.0;
        _calcMode = AllowanceCalcMode.fixed;
        _baseType = AllowancePercentBase.payable;
        _hoursSource = AllowanceHoursSource.overtime;
        _conditionEnabled = false;
        _conditionSource = AllowanceHoursSource.overtime;
        _dayTypeFilter = AllowanceDayTypeFilter.all;
        _monthlyConditionMode = AllowanceMonthlyConditionMode.attendanceDays;
        _useTierLadder = false;
        _clearTierControllers();
        _clearLeaveDeductControllers();
      });
    }
  }

  /// 日类型取值必须属于当前地区；换区后无效值回退「全部」。
  void _sanitizeDayTypeFilterForRegion() {
    if (_dayTypeFilter == AllowanceDayTypeFilter.all) return;
    final ok = RegionFactory.current.workDayTypeDefs.any(
      (d) => d.value == _dayTypeFilter,
    );
    if (!ok) {
      _dayTypeFilter = AllowanceDayTypeFilter.all;
    }
  }

  /// 比例输入框展示：保留小数，不做货币取整。
  static String _formatPercentForField(double percent) {
    if (percent == percent.roundToDouble()) {
      return percent.toInt().toString();
    }
    var s = percent.toString();
    if (s.contains('e') || s.contains('E')) {
      s = percent.toStringAsFixed(6);
    }
    if (s.contains('.')) {
      s = s.replaceFirst(RegExp(r'0+$'), '');
      if (s.endsWith('.')) s = s.substring(0, s.length - 1);
    }
    return s;
  }

  static String _formatHoursForField(double hours) =>
      _formatPercentForField(hours);

  Future<void> _saveData() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final l10n = AppLocalizations.of(context)!;
    final amountText = _amountController.text.trim();
    final percentText = _percentController.text.trim();
    final customBaseText = _customBaseController.text.trim();

    final usePercent = _showPercentSettings;
    final useHourly = !_isDeduction && _isHourly;
    final useCondition = _showConditionSettings;
    final useDailyCondition = useCondition && _isDaily;
    final useTierLadder = useDailyCondition && _useTierLadder && !_isDeduction;

    List<AllowanceDailyTierRule>? tierRules;
    if (useTierLadder) {
      tierRules = _parseTierInputs(l10n);
      if (tierRules == null) return;
    }

    if (!usePercent &&
        !useTierLadder &&
        amountText.isNotEmpty &&
        NumberFormatHelper.parseAmountInput(amountText) == null) {
      ToastHelper.showWarning(context, l10n.msgInputValidAmount);
      return;
    }

    if (usePercent) {
      final percent = double.tryParse(percentText.replaceAll(',', '.'));
      if (percent == null || percent <= 0) {
        ToastHelper.showWarning(context, l10n.allowanceMsgInputValidPercent);
        return;
      }
      if (_baseType == AllowancePercentBase.custom) {
        if (customBaseText.isEmpty ||
            NumberFormatHelper.parseAmountInput(customBaseText) == null) {
          ToastHelper.showWarning(context, l10n.msgInputValidAmount);
          return;
        }
      }
    }

    double? thresholdHours;
    double? thresholdDays;
    List<AllowanceLeaveDeductRule>? leaveDeductRules;
    if (useCondition) {
      if (_isMonthly) {
        if (_monthlyConditionMode ==
            AllowanceMonthlyConditionMode.leaveDeduct) {
          leaveDeductRules = _collectLeaveDeductRules();
          if (leaveDeductRules.isEmpty) {
            ToastHelper.showWarning(
              context,
              l10n.allowanceMsgInputLeaveDeductRule,
            );
            return;
          }
        } else {
          thresholdDays = double.tryParse(
            _thresholdDaysController.text.trim().replaceAll(',', '.'),
          );
          if (thresholdDays == null || thresholdDays <= 0) {
            ToastHelper.showWarning(
              context,
              l10n.allowanceMsgInputValidMinDays,
            );
            return;
          }
        }
      } else if (!useTierLadder) {
        thresholdHours = double.tryParse(
          _thresholdController.text.trim().replaceAll(',', '.'),
        );
        if (thresholdHours == null || thresholdHours <= 0) {
          ToastHelper.showWarning(
            context,
            l10n.allowanceMsgInputValidThreshold,
          );
          return;
        }
      }
    }

    final amount = useTierLadder
        ? (tierRules!.last.amount)
        : (NumberFormatHelper.parseAmountInput(amountText) ?? 0.0);
    final percent = double.tryParse(percentText.replaceAll(',', '.'));
    final customBase = NumberFormatHelper.parseAmountInput(customBaseText);
    final cycleMonth = await _cycleStorageKey();

    final itemType = widget.itemType == ItemType.allowance
        ? _itemTypeAllowance
        : _itemTypeDeduction;

    final shouldSave = usePercent
        ? (percent != null && percent > 0)
        : useTierLadder
        ? true
        : amount > 0;

    if (shouldSave) {
      final payoutType = _isDeduction && useHourly
          ? AllowancePayoutType.monthly
          : _payoutType;

      // 按小时不再支持自定义时数
      final hoursSource = useHourly
          ? (_hoursSource == AllowanceHoursSource.custom
                ? AllowanceHoursSource.overtime
                : _hoursSource)
          : AllowanceHoursSource.overtime;

      _sanitizeDayTypeFilterForRegion();
      final dayTypeFilter = useCondition && _isDaily
          ? _dayTypeFilter
          : AllowanceDayTypeFilter.all;

      final item = AllowanceItem(
        itemType: itemType,
        name: widget.itemName,
        isMonthly: payoutType,
        amount: usePercent ? 0 : amount,
        autoDays: usePercent || useHourly
            ? 0
            : (useDailyCondition ? 1 : (_autoDays ? 1 : 0)),
        inputDays: usePercent || useHourly || useDailyCondition || _autoDays
            ? null
            : _days,
        calcMode: usePercent
            ? AllowanceCalcMode.percent
            : AllowanceCalcMode.fixed,
        percent: usePercent ? percent : null,
        baseType: usePercent ? _baseType : AllowancePercentBase.payable,
        customBase: usePercent && _baseType == AllowancePercentBase.custom
            ? customBase
            : null,
        hoursSource: hoursSource,
        customHours: null,
        conditionEnabled: useCondition ? 1 : 0,
        conditionSource: useCondition
            ? (useHourly ? hoursSource : _conditionSource)
            : AllowanceHoursSource.overtime,
        thresholdHours: useTierLadder
            ? tierRules!.first.thresholdHours
            : (useCondition && !_isMonthly ? thresholdHours : null),
        thresholdDays:
            useCondition &&
                _isMonthly &&
                _monthlyConditionMode ==
                    AllowanceMonthlyConditionMode.attendanceDays
            ? thresholdDays
            : null,
        dayTypeFilter: dayTypeFilter,
        tierRulesJson: useTierLadder
            ? AllowanceItem.encodeDailyTierRules(tierRules!)
            : null,
        monthlyConditionMode: useCondition && _isMonthly
            ? _monthlyConditionMode
            : AllowanceMonthlyConditionMode.attendanceDays,
        leaveDeductRulesJson:
            useCondition &&
                _isMonthly &&
                _monthlyConditionMode ==
                    AllowanceMonthlyConditionMode.leaveDeduct
            ? AllowanceItem.encodeLeaveDeductRules(leaveDeductRules ?? const [])
            : null,
        cycleMonth: cycleMonth,
      );

      await DatabaseHelper.instance.insertOrUpdateAllowanceItem(item);
    } else {
      await DatabaseHelper.instance.deleteAllowanceItemByCycle(
        itemType,
        widget.itemName,
        cycleMonth,
      );
    }

    if (mounted) {
      ToastHelper.showSuccess(context, l10n.allowanceSaveSuccess);
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) {
          Navigator.pop(context, true);
        }
      });
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _percentController.dispose();
    _customBaseController.dispose();
    _customHoursController.dispose();
    _thresholdController.dispose();
    _thresholdDaysController.dispose();
    _clearTierControllers();
    _clearLeaveDeductControllers();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: AppColors.backgroundWhite,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          l10n.allowanceTitleEdit(widget.itemName),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          TextButton(
            onPressed: _saveData,
            child: Text(
              l10n.btnSave,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildPayoutTypeRow(l10n),
                  const SizedBox(height: 8),
                  Text(
                    _payoutHint(l10n),
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 扣款 + 按月：计算方式（固定金额 / 按比例）
                  if (_isDeduction && _isMonthly) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.allowanceCalcMode,
                          style: const TextStyle(
                            fontSize: 16,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SegmentedButton<int>(
                          segments: [
                            ButtonSegment<int>(
                              value: AllowanceCalcMode.fixed,
                              label: Text(l10n.allowanceCalcFixed),
                            ),
                            ButtonSegment<int>(
                              value: AllowanceCalcMode.percent,
                              label: Text(l10n.allowanceCalcPercent),
                            ),
                          ],
                          selected: {_calcMode},
                          onSelectionChanged: (Set<int> newSelection) {
                            setState(() {
                              _calcMode = newSelection.first;
                            });
                          },
                          style: SegmentedButton.styleFrom(
                            selectedBackgroundColor: AppColors.primary,
                            selectedForegroundColor: Colors.white,
                            backgroundColor: AppColors.backgroundLight,
                            foregroundColor: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],

                  if (_showPercentSettings) ...[
                    _buildPercentInputRow(l10n),
                    const SizedBox(height: 24),
                    Text(
                      l10n.allowancePercentBase,
                      style: const TextStyle(
                        fontSize: 16,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildBaseTypeSelector(l10n),
                    if (_baseType == AllowancePercentBase.custom) ...[
                      const SizedBox(height: 24),
                      _buildInputRow(
                        l10n.allowanceBaseCustom,
                        _customBaseController,
                      ),
                    ],
                  ] else if (!(_showDailyTierMode && _useTierLadder)) ...[
                    // 多档就高时金额在各档内填写；其余情况金额仍在上方
                    _buildInputRow(
                      widget.itemName,
                      _amountController,
                      suffix: _amountSuffix(l10n),
                    ),
                  ],

                  // 按小时：时数来源（仅加班 / 夜班 / 工作时数）
                  if (!_isDeduction && _isHourly) ...[
                    const SizedBox(height: 24),
                    Text(
                      l10n.allowanceHoursSource,
                      style: const TextStyle(
                        fontSize: 16,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildHoursSourceSelector(l10n),
                  ],

                  // 发放条件（三种方式语义不同）
                  if (_canUseCondition) ...[
                    const SizedBox(height: 24),
                    Text(
                      l10n.allowanceConditionTitle,
                      style: const TextStyle(
                        fontSize: 16,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildConditionEnabledSelector(l10n),
                    if (_showConditionSettings) ...[
                      if (_showConditionHoursSource) ...[
                        const SizedBox(height: 16),
                        Text(
                          l10n.allowanceConditionHoursSource,
                          style: const TextStyle(
                            fontSize: 15,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        _buildConditionSourceSelector(l10n),
                      ],
                      // 按日：单一门槛 / 多档就高，集中在同一区块
                      if (_showDailyTierMode) ...[
                        const SizedBox(height: 16),
                        Text(
                          l10n.allowanceTierModeTitle,
                          style: const TextStyle(
                            fontSize: 15,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _buildTierModeSelector(l10n),
                        const SizedBox(height: 12),
                        if (_useTierLadder) ...[
                          Text(
                            l10n.allowanceTierModeHint,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _buildTierRulesEditor(l10n),
                        ] else ...[
                          _buildThresholdInputRow(l10n),
                        ],
                      ],
                      // 按小时等：仍用单一「当天至少」
                      if (_showConditionHoursThreshold &&
                          !_showDailyTierMode) ...[
                        const SizedBox(height: 16),
                        _buildThresholdInputRow(l10n),
                      ],
                      if (_showConditionMinDays) ...[
                        const SizedBox(height: 16),
                        _buildMinDaysInputRow(l10n),
                        const SizedBox(height: 8),
                        Text(
                          l10n.allowanceConditionMinDaysHint,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            height: 1.35,
                          ),
                        ),
                      ],
                      if (_showLeaveDeductRules) ...[
                        const SizedBox(height: 12),
                        Text(
                          l10n.allowanceConditionMonthlyLeaveDeductHint,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildLeaveDeductRulesEditor(l10n),
                      ],
                      if (_showConditionDayType) ...[
                        const SizedBox(height: 16),
                        Text(
                          l10n.allowanceConditionDayType,
                          style: const TextStyle(
                            fontSize: 15,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.allowanceConditionDayTypeHint,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 4),
                        _buildDayTypeFilterSelector(l10n),
                      ],
                    ],
                  ],

                  // 按日且无条件：自动/手动天数
                  if (_isDaily && !_showConditionSettings) ...[
                    const SizedBox(height: 24),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            l10n.allowanceAutoDays(widget.itemName),
                            style: const TextStyle(
                              fontSize: 16,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        Switch(
                          value: _autoDays,
                          onChanged: (value) {
                            setState(() {
                              _autoDays = value;
                              if (value) {
                                _days = 0.0;
                              }
                            });
                          },
                          activeThumbColor: AppColors.primary,
                        ),
                      ],
                    ),
                    if (!_autoDays) ...[
                      const SizedBox(height: 24),
                      _buildDaysInputRow(),
                    ],
                  ],
                ],
              ),
            ),
          ),
          Material(
            color: AppColors.backgroundWhite,
            elevation: 8,
            shadowColor: Colors.black26,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _saveData,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.buttonPrimary,
                    foregroundColor: AppColors.buttonPrimaryText,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    l10n.btnSave,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _amountSuffix(AppLocalizations l10n) {
    if (_isHourly) return l10n.allowanceSuffixHourly;
    if (_isMonthly) return l10n.allowanceSuffixMonthly;
    return l10n.allowanceSuffixDaily;
  }

  String _payoutHint(AppLocalizations l10n) {
    if (_isDeduction) {
      if (_isMonthly) return l10n.allowancePayoutHintDeductionMonthly;
      return l10n.allowancePayoutHintDeductionDaily;
    }
    if (_isMonthly) return l10n.allowancePayoutHintMonthly;
    if (_isHourly) return l10n.allowancePayoutHintHourly;
    return l10n.allowancePayoutHintDaily;
  }

  String _conditionEnabledLabel(AppLocalizations l10n) {
    if (_isMonthly) return l10n.allowanceConditionMonthlyEnabled;
    if (_isHourly) return l10n.allowanceConditionHourlyEnabled;
    return l10n.allowanceConditionDailyEnabled;
  }

  Widget _buildPayoutTypeRow(AppLocalizations l10n) {
    final options = <({int value, String label})>[
      (value: AllowancePayoutType.monthly, label: l10n.allowanceMonthly),
      (value: AllowancePayoutType.daily, label: l10n.allowanceDaily),
      if (!_isDeduction)
        (value: AllowancePayoutType.hourly, label: l10n.allowanceHourly),
    ];

    final title = widget.itemType == ItemType.allowance
        ? l10n.allowancePayoutTypeAllowance
        : l10n.allowancePayoutTypeDeduction;
    const titleStyle = TextStyle(fontSize: 16, color: AppColors.textPrimary);

    return LayoutBuilder(
      builder: (context, constraints) {
        final titleWidth = _singleLineWidth(title, titleStyle);
        final controlWidth = _payoutControlWidth(options);
        final fitsOnOneLine =
            titleWidth + 12 + controlWidth <= constraints.maxWidth;
        if (fitsOnOneLine) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: titleStyle),
              _buildPayoutSegmentedControl(options, expand: false),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: titleStyle),
            const SizedBox(height: 8),
            _buildPayoutSegmentedControl(options, expand: true),
          ],
        );
      },
    );
  }

  double _singleLineWidth(String text, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    return painter.width;
  }

  /// 未拉满时，分段按钮按文案宽度占位（含选中勾）。
  double _payoutControlWidth(List<({int value, String label})> options) {
    const style = TextStyle(
      fontSize: 14,
      height: 1.2,
      fontWeight: FontWeight.w500,
    );
    var width = 0.0;
    for (final option in options) {
      final selected = _payoutType == option.value;
      width += 32 + _singleLineWidth(option.label, style);
      if (selected) width += 26;
    }
    if (options.length > 1) width += options.length - 1;
    return width;
  }

  void _selectPayoutType(int value) {
    setState(() {
      _payoutType = value;
      if (_isMonthly) {
        _autoDays = false;
        _days = 0.0;
        _useTierLadder = false;
      } else if (_isDaily) {
        _calcMode = AllowanceCalcMode.fixed;
        _sanitizeDayTypeFilterForRegion();
      } else if (_isHourly) {
        _calcMode = AllowanceCalcMode.fixed;
        _autoDays = false;
        _days = 0.0;
        _useTierLadder = false;
        if (_hoursSource == AllowanceHoursSource.custom) {
          _hoursSource = AllowanceHoursSource.overtime;
        }
      }
    });
  }

  Widget _buildPayoutSegmentedControl(
    List<({int value, String label})> options, {
    required bool expand,
  }) {
    final outline = Theme.of(context).colorScheme.outline;
    final row = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < options.length; i++) ...[
          if (i > 0) VerticalDivider(width: 1, thickness: 1, color: outline),
          if (expand)
            Expanded(
              child: _buildPayoutSegment(
                value: options[i].value,
                label: options[i].label,
                expand: true,
              ),
            )
          else
            _buildPayoutSegment(
              value: options[i].value,
              label: options[i].label,
              expand: false,
            ),
        ],
      ],
    );
    return Material(
      color: AppColors.backgroundLight,
      shape: StadiumBorder(side: BorderSide(color: outline)),
      clipBehavior: Clip.antiAlias,
      child: expand
          ? SizedBox(height: 44, width: double.infinity, child: row)
          : IntrinsicHeight(child: row),
    );
  }

  Widget _buildPayoutSegment({
    required int value,
    required String label,
    required bool expand,
  }) {
    final selected = _payoutType == value;
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (selected) ...[
          const Icon(Icons.check, size: 18, color: Colors.white),
          const SizedBox(width: 8),
        ],
        Text(
          label,
          maxLines: 1,
          style: TextStyle(
            fontSize: 14,
            height: 1.2,
            fontWeight: FontWeight.w500,
            color: selected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ],
    );
    return InkWell(
      onTap: () => _selectPayoutType(value),
      child: ColoredBox(
        color: selected ? AppColors.primary : Colors.transparent,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: expand ? 8 : 16,
              vertical: expand ? 0 : 12,
            ),
            child: expand
                ? Center(
                    child: FittedBox(fit: BoxFit.scaleDown, child: content),
                  )
                : content,
          ),
        ),
      ),
    );
  }

  Widget _buildTierModeSelector(AppLocalizations l10n) {
    return Column(
      children: [
        RadioListTile<bool>(
          value: false,
          groupValue: _useTierLadder,
          onChanged: (v) {
            if (v == null) return;
            setState(() => _useTierLadder = false);
          },
          title: Text(
            l10n.allowanceTierModeSingle,
            style: const TextStyle(fontSize: 15, color: AppColors.textPrimary),
          ),
          activeColor: AppColors.primary,
          contentPadding: EdgeInsets.zero,
          dense: true,
          visualDensity: VisualDensity.compact,
        ),
        RadioListTile<bool>(
          value: true,
          groupValue: _useTierLadder,
          onChanged: (v) {
            if (v == null) return;
            setState(() {
              _useTierLadder = true;
              if (_tierHoursControllers.isEmpty) {
                _setTierControllersFromRules(const []);
              }
            });
          },
          title: Text(
            l10n.allowanceTierModeLadder,
            style: const TextStyle(fontSize: 15, color: AppColors.textPrimary),
          ),
          activeColor: AppColors.primary,
          contentPadding: EdgeInsets.zero,
          dense: true,
          visualDensity: VisualDensity.compact,
        ),
      ],
    );
  }

  Widget _buildTierRulesEditor(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < _tierHoursControllers.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          Row(
            children: [
              Text(
                l10n.allowanceTierHoursLabel,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.backgroundLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _tierHoursControllers[i],
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            hintText: l10n.allowanceHintHours,
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                          style: const TextStyle(
                            fontSize: 15,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      Text(
                        l10n.allowanceUnitHour,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                l10n.allowanceTierAmountLabel,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: MoneyAmountTextField(
                  controller: _tierAmountControllers[i],
                  decoration: InputDecoration(
                    hintText: l10n.allowanceHintAmount,
                    filled: true,
                    fillColor: AppColors.backgroundLight,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                  ),
                ),
              ),
              if (_tierHoursControllers.length > 1)
                IconButton(
                  onPressed: () => _removeTierRow(i),
                  icon: const Icon(
                    Icons.remove_circle_outline,
                    color: Colors.redAccent,
                    size: 22,
                  ),
                ),
            ],
          ),
        ],
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: _addTierRow,
            icon: const Icon(Icons.add, size: 18),
            label: Text(l10n.allowanceTierAdd),
          ),
        ),
      ],
    );
  }

  Widget _buildConditionEnabledSelector(AppLocalizations l10n) {
    if (_isMonthly) {
      // 无条件 / 出勤满 N 天 / 按假别扣除 — 三选一
      final selected = !_conditionEnabled ? -1 : _monthlyConditionMode;
      return Column(
        children: [
          RadioListTile<int>(
            value: -1,
            groupValue: selected,
            onChanged: (_) {
              setState(() => _conditionEnabled = false);
            },
            title: Text(
              l10n.allowanceConditionNone,
              style: const TextStyle(
                fontSize: 15,
                color: AppColors.textPrimary,
              ),
            ),
            activeColor: AppColors.primary,
            contentPadding: EdgeInsets.zero,
            dense: true,
            visualDensity: VisualDensity.compact,
          ),
          RadioListTile<int>(
            value: AllowanceMonthlyConditionMode.attendanceDays,
            groupValue: selected,
            onChanged: (_) {
              setState(() {
                _conditionEnabled = true;
                _monthlyConditionMode =
                    AllowanceMonthlyConditionMode.attendanceDays;
                _autoDays = true;
                _days = 0.0;
              });
            },
            title: Text(
              l10n.allowanceConditionMonthlyEnabled,
              style: const TextStyle(
                fontSize: 15,
                color: AppColors.textPrimary,
              ),
            ),
            activeColor: AppColors.primary,
            contentPadding: EdgeInsets.zero,
            dense: true,
            visualDensity: VisualDensity.compact,
          ),
          RadioListTile<int>(
            value: AllowanceMonthlyConditionMode.leaveDeduct,
            groupValue: selected,
            onChanged: (_) {
              setState(() {
                _conditionEnabled = true;
                _monthlyConditionMode =
                    AllowanceMonthlyConditionMode.leaveDeduct;
                _autoDays = true;
                _days = 0.0;
                if (_leaveDeductControllers.isEmpty) {
                  _loadLeaveDeductControllers(const []);
                }
              });
            },
            title: Text(
              l10n.allowanceConditionMonthlyLeaveDeduct,
              style: const TextStyle(
                fontSize: 15,
                color: AppColors.textPrimary,
              ),
            ),
            activeColor: AppColors.primary,
            contentPadding: EdgeInsets.zero,
            dense: true,
            visualDensity: VisualDensity.compact,
          ),
        ],
      );
    }

    return Column(
      children: [
        RadioListTile<bool>(
          value: false,
          groupValue: _conditionEnabled,
          onChanged: (v) {
            if (v == null) return;
            setState(() => _conditionEnabled = false);
          },
          title: Text(
            l10n.allowanceConditionNone,
            style: const TextStyle(fontSize: 15, color: AppColors.textPrimary),
          ),
          activeColor: AppColors.primary,
          contentPadding: EdgeInsets.zero,
          dense: true,
          visualDensity: VisualDensity.compact,
        ),
        RadioListTile<bool>(
          value: true,
          groupValue: _conditionEnabled,
          onChanged: (v) {
            if (v == null) return;
            setState(() {
              _conditionEnabled = true;
              _autoDays = true;
              _days = 0.0;
            });
          },
          title: Text(
            _conditionEnabledLabel(l10n),
            style: const TextStyle(fontSize: 15, color: AppColors.textPrimary),
          ),
          activeColor: AppColors.primary,
          contentPadding: EdgeInsets.zero,
          dense: true,
          visualDensity: VisualDensity.compact,
        ),
      ],
    );
  }

  Widget _buildLeaveDeductRulesEditor(AppLocalizations l10n) {
    final types = LeaveTypeCatalog.allSync();
    return Column(
      children: [
        for (final def in types) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    def.label(l10n),
                    style: const TextStyle(
                      fontSize: 15,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Container(
                  width: 140,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.backgroundLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: MoneyAmountTextField(
                    controller: _leaveDeductControllerFor(def.id),
                    decoration: InputDecoration(
                      hintText: l10n.allowanceLeaveDeductAmountHint,
                      hintStyle: const TextStyle(
                        color: AppColors.textSecondary,
                      ),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                    style: const TextStyle(
                      fontSize: 15,
                      color: AppColors.textPrimary,
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildConditionSourceSelector(AppLocalizations l10n) {
    return Column(
      children: [
        _buildSimpleIntRadio(
          value: AllowanceHoursSource.overtime,
          groupValue: _conditionSource,
          label: l10n.allowanceHoursOvertime,
          onChanged: (v) => setState(() => _conditionSource = v),
        ),
        _buildSimpleIntRadio(
          value: AllowanceHoursSource.lateNight,
          groupValue: _conditionSource,
          label: l10n.allowanceHoursLateNight,
          onChanged: (v) => setState(() => _conditionSource = v),
        ),
        _buildSimpleIntRadio(
          value: AllowanceHoursSource.total,
          groupValue: _conditionSource,
          label: l10n.allowanceHoursTotal,
          onChanged: (v) => setState(() => _conditionSource = v),
        ),
      ],
    );
  }

  Widget _buildDayTypeFilterSelector(AppLocalizations l10n) {
    // 严格使用当前地区定义的日类型（台湾/日本/韩国等名称与集合都不同）
    final defs = RegionFactory.current.workDayTypeDefs;
    return Column(
      children: [
        _buildSimpleIntRadio(
          value: AllowanceDayTypeFilter.all,
          groupValue: _dayTypeFilter,
          label: l10n.allowanceConditionDayTypeAll,
          onChanged: (v) => setState(() => _dayTypeFilter = v),
        ),
        for (final d in defs)
          _buildSimpleIntRadio(
            value: d.value,
            groupValue: _dayTypeFilter,
            label: d.label,
            onChanged: (v) => setState(() => _dayTypeFilter = v),
          ),
      ],
    );
  }

  Widget _buildSimpleIntRadio({
    required int value,
    required int groupValue,
    required String label,
    required ValueChanged<int> onChanged,
  }) {
    return RadioListTile<int>(
      value: value,
      groupValue: groupValue,
      onChanged: (v) {
        if (v == null) return;
        onChanged(v);
      },
      title: Text(
        label,
        style: const TextStyle(fontSize: 15, color: AppColors.textPrimary),
      ),
      activeColor: AppColors.primary,
      contentPadding: EdgeInsets.zero,
      dense: true,
      visualDensity: VisualDensity.compact,
    );
  }

  Widget _buildThresholdInputRow(AppLocalizations l10n) {
    return Row(
      children: [
        Text(
          l10n.allowanceConditionThreshold,
          style: const TextStyle(fontSize: 16, color: AppColors.textPrimary),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.backgroundLight,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                '≥',
                style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 80,
                child: TextField(
                  controller: _thresholdController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  textInputAction: TextInputAction.done,
                  onTapOutside: (_) =>
                      FocusManager.instance.primaryFocus?.unfocus(),
                  textAlign: TextAlign.left,
                  decoration: InputDecoration(
                    hintText: l10n.allowanceHintHours,
                    hintStyle: const TextStyle(color: AppColors.textSecondary),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppColors.textPrimary,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                l10n.allowanceUnitHour,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMinDaysInputRow(AppLocalizations l10n) {
    return Row(
      children: [
        Text(
          l10n.allowanceConditionMinDays,
          style: const TextStyle(fontSize: 16, color: AppColors.textPrimary),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.backgroundLight,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                '≥',
                style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 80,
                child: TextField(
                  controller: _thresholdDaysController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  textInputAction: TextInputAction.done,
                  onTapOutside: (_) =>
                      FocusManager.instance.primaryFocus?.unfocus(),
                  textAlign: TextAlign.left,
                  decoration: InputDecoration(
                    hintText: l10n.allowanceHintDays,
                    hintStyle: const TextStyle(color: AppColors.textSecondary),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppColors.textPrimary,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                l10n.allowanceUnitDay,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHoursSourceSelector(AppLocalizations l10n) {
    return Column(
      children: [
        _buildHoursSourceOption(
          value: AllowanceHoursSource.overtime,
          label: l10n.allowanceHoursOvertime,
        ),
        _buildHoursSourceOption(
          value: AllowanceHoursSource.lateNight,
          label: l10n.allowanceHoursLateNight,
        ),
        _buildHoursSourceOption(
          value: AllowanceHoursSource.total,
          label: l10n.allowanceHoursTotal,
        ),
      ],
    );
  }

  Widget _buildHoursSourceOption({required int value, required String label}) {
    return RadioListTile<int>(
      value: value,
      groupValue: _hoursSource,
      onChanged: (v) {
        if (v == null) return;
        setState(() => _hoursSource = v);
      },
      title: Text(
        label,
        style: const TextStyle(fontSize: 15, color: AppColors.textPrimary),
      ),
      activeColor: AppColors.primary,
      contentPadding: EdgeInsets.zero,
      dense: true,
      visualDensity: VisualDensity.compact,
    );
  }

  Widget _buildBaseTypeSelector(AppLocalizations l10n) {
    return Column(
      children: [
        _buildBaseTypeOption(
          value: AllowancePercentBase.basicSalary,
          label: l10n.allowanceBaseBasicSalary,
        ),
        _buildBaseTypeOption(
          value: AllowancePercentBase.payable,
          label: l10n.allowanceBasePayable,
        ),
        _buildBaseTypeOption(
          value: AllowancePercentBase.custom,
          label: l10n.allowanceBaseCustom,
        ),
      ],
    );
  }

  Widget _buildBaseTypeOption({required int value, required String label}) {
    return RadioListTile<int>(
      value: value,
      groupValue: _baseType,
      onChanged: (v) {
        if (v == null) return;
        setState(() => _baseType = v);
      },
      title: Text(
        label,
        style: const TextStyle(fontSize: 15, color: AppColors.textPrimary),
      ),
      activeColor: AppColors.primary,
      contentPadding: EdgeInsets.zero,
      dense: true,
      visualDensity: VisualDensity.compact,
    );
  }

  Widget _buildPercentInputRow(AppLocalizations l10n) {
    return Row(
      children: [
        Text(
          l10n.allowancePercentLabel,
          style: const TextStyle(fontSize: 16, color: AppColors.textPrimary),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.backgroundLight,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 120,
                child: TextField(
                  controller: _percentController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  textInputAction: TextInputAction.done,
                  onTapOutside: (_) =>
                      FocusManager.instance.primaryFocus?.unfocus(),
                  textAlign: TextAlign.left,
                  decoration: InputDecoration(
                    hintText: l10n.allowanceHintPercent,
                    hintStyle: const TextStyle(color: AppColors.textSecondary),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppColors.textPrimary,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                l10n.allowanceSuffixPercent,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInputRow(
    String label,
    TextEditingController controller, {
    String? suffix,
  }) {
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 16, color: AppColors.textPrimary),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.backgroundLight,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 120,
                child: MoneyAmountTextField(
                  controller: controller,
                  textInputAction: TextInputAction.done,
                  textAlign: TextAlign.left,
                  decoration: InputDecoration(
                    hintText: AppLocalizations.of(context)!.allowanceHintAmount,
                    hintStyle: const TextStyle(color: AppColors.textSecondary),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppColors.textPrimary,
                  ),
                  onChanged: (value) {
                    setState(() {});
                  },
                ),
              ),
              const SizedBox(width: 8),
              Text(
                suffix ?? '',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDaysInputRow() {
    final daysController = TextEditingController(
      text: _days > 0 ? _days.toStringAsFixed(1) : '',
    );

    return Row(
      children: [
        Text(
          AppLocalizations.of(context)!.allowanceDaysTitle(widget.itemName),
          style: const TextStyle(fontSize: 16, color: AppColors.textPrimary),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.backgroundLight,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 120,
                child: TextField(
                  controller: daysController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  textInputAction: TextInputAction.done,
                  onTapOutside: (_) =>
                      FocusManager.instance.primaryFocus?.unfocus(),
                  textAlign: TextAlign.left,
                  decoration: InputDecoration(
                    hintText: AppLocalizations.of(context)!.allowanceHintDays,
                    hintStyle: const TextStyle(color: AppColors.textSecondary),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppColors.textPrimary,
                  ),
                  onChanged: (value) {
                    final days = double.tryParse(value) ?? 0.0;
                    setState(() {
                      _days = days;
                    });
                  },
                ),
              ),
              const SizedBox(width: 8),
              Text(
                AppLocalizations.of(context)!.allowanceUnitDay,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
