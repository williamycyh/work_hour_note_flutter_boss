import 'package:flutter/material.dart';

import 'th_labels.dart';
import '../../widgets/salary_settings/salary_basic_section.dart';
import '../../widgets/salary_settings/salary_common_section.dart';
import '../../widgets/salary_settings/salary_settings_scaffold.dart';
import '../../utils/number_format_helper.dart';

class ThSalarySettingsPage extends StatefulWidget {
  const ThSalarySettingsPage({
    super.key,
    this.isNewJob = false,
    this.showOvertimeRates = true,
  });

  final bool isNewJob;
  final bool showOvertimeRates;

  @override
  State<ThSalarySettingsPage> createState() => _ThSalarySettingsPageState();
}

class _ThSalarySettingsPageState extends State<ThSalarySettingsPage> {
  final _basicKey = GlobalKey<SalaryBasicSectionState>();
  bool _isLoading = true;

  static const _monthlyToHourlyDivisor = 240.0;
  static const _defaultMonthlySalary = 15000.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _isLoading = false);
    });
  }

  void _calculateHourlySalary(String monthlyText) {
    final monthlySalary =
        NumberFormatHelper.parseAmountInput(monthlyText) ?? 0.0;
    if (monthlySalary <= 0) return;
    // 日薪 ≈ 月薪/30，时薪 ≈ 日薪/8 → 月薪/240
    _basicKey.currentState!.hourlySalaryController.text =
        NumberFormatHelper.formatAmountDisplayField(
            monthlySalary / _monthlyToHourlyDivisor);
  }

  String? _hourlyAutoCalcHint(double? monthlySalary) {
    if (monthlySalary == null || monthlySalary <= 0) return null;
    return ThLabels.hourlySalaryAutoCalcHint(
      monthly: NumberFormatHelper.formatAmount(monthlySalary),
      hourly: NumberFormatHelper.formatAmount(
          monthlySalary / _monthlyToHourlyDivisor),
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
          defaultMonthlySalary: _defaultMonthlySalary,
          onMonthlySalaryChanged: _calculateHourlySalary,
          hourlyAutoCalcHintBuilder: _hourlyAutoCalcHint,
        ),
      ],
      rateSection:
          widget.showOvertimeRates ? const SalaryCommonSection() : null,
    );
  }
}
