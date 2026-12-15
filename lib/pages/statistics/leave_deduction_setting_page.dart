import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';

import '../../region/region_factory.dart';
import '../../utils/constants.dart';
import '../../utils/salary_config.dart';
import '../../utils/leave_deduction_config.dart';
import '../../utils/app_colors.dart';
import '../../widgets/money_amount_text_field.dart';
import '../../utils/number_format_helper.dart';
import '../../utils/toast_helper.dart';

/// 请假扣款设定页面
/// 目前支持：事假 / 病假 / 其他假
///
/// - 第一行：设定方式（输入金额 / 按倍数计算）
/// - 第二行：根据设定方式显示：
///   - 按倍数：倍数 × 时薪 = 金额（xx/时），倍数可输入
///   - 输入金额：直接输入每小时扣款金额（xx/时）
class LeaveDeductionSettingPage extends StatefulWidget {
  /// 假期类型：2=事假，3=病假，4=其他假
  final int leaveType;

  const LeaveDeductionSettingPage({
    super.key,
    required this.leaveType,
  });

  @override
  State<LeaveDeductionSettingPage> createState() =>
      _LeaveDeductionSettingPageState();
}

class _LeaveDeductionSettingPageState extends State<LeaveDeductionSettingPage> {
  // true = 输入金额；false = 按百分比（默认使用「依時薪百分比」）
  bool _useDirectAmount = false;

  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _multiplierController = TextEditingController();

  double _hourlySalary = 0.0;
  bool _isLoading = true;

  String get _leaveTitle {
    final l10n = AppLocalizations.of(context)!;
    final name = Constants.leaveTypeName(l10n, widget.leaveType);
    return name.isEmpty ? l10n.sectionLeave : name;
  }

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final salaryConfig = await SalaryConfig.load();
    _hourlySalary = SalaryConfig.getHourlySalary(salaryConfig);

    final config = await LeaveDeductionConfig.load(widget.leaveType);
    final mode = LeaveDeductionConfig.getMode(config);
    final amount = LeaveDeductionConfig.getAmountPerHour(config);
    final multiplier = LeaveDeductionConfig.getMultiplier(config);

    setState(() {
      _useDirectAmount = mode == LeaveDeductionConfig.modeDirectAmount;
      _amountController.text =
          amount > 0 ? NumberFormatHelper.formatAmountDisplayField(amount) : '';
      _multiplierController.text =
          multiplier > 0 ? multiplier.toStringAsFixed(0) : '100';
      _isLoading = false;
    });
  }

  Future<void> _saveData() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final amountText = _amountController.text.trim();
    if (_useDirectAmount &&
        amountText.isNotEmpty &&
        NumberFormatHelper.parseAmountInput(amountText) == null) {
      ToastHelper.showWarning(
        context,
        AppLocalizations.of(context)!.msgInputValidAmount,
      );
      return;
    }
    final amount =
        NumberFormatHelper.parseAmountInput(amountText) ?? 0.0;
    final multiplier =
        double.tryParse(_multiplierController.text.trim()) ?? 0.0;

    await LeaveDeductionConfig.save(
      widget.leaveType,
      mode: _useDirectAmount
          ? LeaveDeductionConfig.modeDirectAmount
          : LeaveDeductionConfig.modePercentage,
      amount: amount,
      multiplier: multiplier,
    );

    if (!mounted) return;
    ToastHelper.showSuccess(
        context, AppLocalizations.of(context)!.msgSaveSuccessShort);
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) Navigator.pop(context, true);
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    _multiplierController.dispose();
    super.dispose();
  }

  double get _calculatedAmountPerHour {
    if (_useDirectAmount) {
      return NumberFormatHelper.parseAmountInput(_amountController.text.trim()) ??
          0.0;
    } else {
      // 百分比轉換為係數：例如 50% -> 0.5
      final percent = double.tryParse(_multiplierController.text.trim()) ?? 0.0;
      final factor = percent / 100.0;
      return _hourlySalary * factor;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          AppLocalizations.of(context)!
              .labelLeaveTypeDeductionSettings(_leaveTitle),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 第一行：设定方式（底部弹窗选择样式）
              InkWell(
                onTap: _showModeSelectBottomSheet,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 0, vertical: 12),
                  child: Row(
                    children: [
                      Text(
                        AppLocalizations.of(context)!
                            .labelLeaveTypeDeductionMode(_leaveTitle),
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.black87,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        _useDirectAmount
                            ? l10n.labelFixedAmount
                            : l10n.labelPercentOfHourly,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF666666),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.chevron_right,
                          size: 18, color: Colors.grey),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 第二行：根据设定方式显示
              if (_useDirectAmount)
                _buildAmountRow(l10n)
              else
                _buildMultiplierRow(l10n),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: _saveData,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: Text(
              AppLocalizations.of(context)!.btnSave,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// 彈窗：選擇扣薪設定方式（固定金額 / 依時薪百分比）
  void _showModeSelectBottomSheet() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.backgroundWhite,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            AppLocalizations.of(context)!.labelSelectDeductionMode,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF111827),
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RadioListTile<bool>(
                title: Text(AppLocalizations.of(context)!.labelFixedAmount),
                value: true,
                groupValue: _useDirectAmount,
                activeColor: AppColors.primary,
                onChanged: (val) {
                  setState(() {
                    _useDirectAmount = true;
                  });
                  Navigator.pop(dialogContext);
                },
              ),
              RadioListTile<bool>(
                title: Text(AppLocalizations.of(context)!.labelPercentOfHourly),
                value: false,
                groupValue: _useDirectAmount,
                activeColor: AppColors.primary,
                onChanged: (val) {
                  setState(() {
                    _useDirectAmount = false;
                  });
                  Navigator.pop(dialogContext);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              style: TextButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              child: Text(
                AppLocalizations.of(context)!.btnCancel,
                style: const TextStyle(
                  color: Color(0xFF585E6A),
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildAmountRow(AppLocalizations l10n) {
    final currencySymbol = RegionFactory.current.currencySymbol;
    // 事假金额  xx / 时（直接输入）
    return Row(
      children: [
        Text(
          l10n.labelLeaveTypeDeductionAmount(_leaveTitle),
          style: const TextStyle(
            fontSize: 16,
            color: Colors.black87,
          ),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 100,
                child: MoneyAmountTextField(
                  controller: _amountController,
                  decoration: InputDecoration(
                    hintText: AppLocalizations.of(context)!.hintInputAmount,
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                  style: const TextStyle(fontSize: 16, color: Colors.black87),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 4),
              Text(
                '$currencySymbol${l10n.suffixPerHour}',
                style: TextStyle(
                  color: Colors.grey.shade700,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMultiplierRow(AppLocalizations l10n) {
    // 百分比 × 时薪 = 金额   xx / 时
    final amountPerHour = _calculatedAmountPerHour;
    final currencySymbol = RegionFactory.current.currencySymbol;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              l10n.labelLeaveTypeDeductionAmount(_leaveTitle),
              style: const TextStyle(
                fontSize: 16,
                color: Colors.black87,
              ),
            ),
            const Spacer(),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 55,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: Colors.grey.shade300, width: 1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: TextField(
                    controller: _multiplierController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    textAlign: TextAlign.right,
                    decoration: const InputDecoration(
                      hintText: '100',
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                      suffixText: '%',
                      suffixStyle: TextStyle(
                        fontSize: 14,
                        color: Colors.black87,
                      ),
                    ),
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black87,
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 4),
                // 演算法說明：顯示「× 時薪金額 =」，但不顯示貨幣符號，避免太長
                Text(
                  '× ${NumberFormatHelper.formatAmountForInput(_hourlySalary)} = ',
                  style: TextStyle(
                    color: Colors.grey.shade700,
                    fontSize: 12,
                  ),
                ),
                Text(
                  '${NumberFormatHelper.formatRate(amountPerHour)}${l10n.suffixPerHour}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black87,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          AppLocalizations.of(context)!.hintDeductionFormula,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF999999),
          ),
        ),
      ],
    );
  }
}
