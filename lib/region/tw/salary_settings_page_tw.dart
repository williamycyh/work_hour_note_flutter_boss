import 'package:flutter/material.dart';

import 'tw_labels.dart';
import '../../widgets/salary_settings/salary_basic_section.dart';
import '../../widgets/salary_settings/salary_common_section.dart';
import '../../widgets/salary_settings/salary_settings_scaffold.dart';
import '../../utils/number_format_helper.dart';

class TwSalarySettingsPage extends StatefulWidget {
  const TwSalarySettingsPage({
    super.key,
    this.isNewJob = false,
    this.showOvertimeRates = true,
  });

  final bool isNewJob;
  final bool showOvertimeRates;

  @override
  State<TwSalarySettingsPage> createState() => _TwSalarySettingsPageState();
}

class _TwSalarySettingsPageState extends State<TwSalarySettingsPage> {
  final _basicKey = GlobalKey<SalaryBasicSectionState>();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _isLoading = false);
    });
  }

  void _calculateHourlySalary(String monthlyText) {
    final monthlySalary = NumberFormatHelper.parseAmountInput(monthlyText) ?? 0.0;
    if (monthlySalary <= 0) return;
    // 台湾劳基法：月薪 ÷ 240 小时
    _basicKey.currentState!.hourlySalaryController.text =
        NumberFormatHelper.formatAmountDisplayField(monthlySalary / 240.0);
  }

  String? _hourlyAutoCalcHint(double? monthlySalary) {
    if (monthlySalary == null || monthlySalary <= 0) return null;
    return TwLabels.hourlySalaryAutoCalcHint(
      monthly: NumberFormatHelper.formatAmount(monthlySalary),
      hourly: NumberFormatHelper.formatRate(monthlySalary / 240.0),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SalarySettingsScaffold(
      isLoading: _isLoading,
      isNewJob: widget.isNewJob,
      confirmItems: (ctx) => _basicKey.currentState?.confirmItems(ctx) ?? [],
      onSave: (effectiveFrom) =>
          _basicKey.currentState!.save(effectiveFrom: effectiveFrom),
      children: [
        SalaryBasicSection(
          key: _basicKey,
          isNewJob: widget.isNewJob,
          defaultMonthlySalary: 50000,
          onMonthlySalaryChanged: _calculateHourlySalary,
          hourlyAutoCalcHintBuilder: _hourlyAutoCalcHint,
        ),
      ],
      rateSection:
          widget.showOvertimeRates ? const SalaryCommonSection() : null,
    );
  }
}
