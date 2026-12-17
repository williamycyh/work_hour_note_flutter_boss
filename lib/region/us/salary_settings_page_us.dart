import 'package:flutter/material.dart';

import '../../utils/number_format_helper.dart';
import '../../widgets/salary_settings/salary_basic_section.dart';
import '../../widgets/salary_settings/salary_common_section.dart';
import '../../widgets/salary_settings/salary_settings_scaffold.dart';
import 'us_labels.dart';
import 'us_overtime_rates.dart';

class UsSalarySettingsPage extends StatefulWidget {
  const UsSalarySettingsPage({
    super.key,
    this.isNewJob = false,
    this.showOvertimeRates = true,
  });

  final bool isNewJob;
  final bool showOvertimeRates;

  @override
  State<UsSalarySettingsPage> createState() => _UsSalarySettingsPageState();
}

class _UsSalarySettingsPageState extends State<UsSalarySettingsPage> {
  final _basicKey = GlobalKey<SalaryBasicSectionState>();
  bool _isLoading = true;

  static const _defaultMonthlySalary = 4000.0;
  static const _weeklyHours = 40.0;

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
    final hourly = UsOvertimeRates.monthlyToHourly(
      monthlySalary: monthlySalary,
      weeklyHours: _weeklyHours,
    );
    _basicKey.currentState!.hourlySalaryController.text =
        NumberFormatHelper.formatAmountDisplayField(hourly);
  }

  String? _hourlyAutoCalcHint(double? monthlySalary) {
    if (monthlySalary == null || monthlySalary <= 0) return null;
    final hourly = UsOvertimeRates.monthlyToHourly(
      monthlySalary: monthlySalary,
      weeklyHours: _weeklyHours,
    );
    return UsLabels.hourlySalaryAutoCalcHint(
      monthly: NumberFormatHelper.formatAmount(monthlySalary),
      hourly: NumberFormatHelper.formatAmount(hourly),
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
