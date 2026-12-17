import 'package:flutter/material.dart';

import 'id_labels.dart';
import '../../widgets/salary_settings/salary_basic_section.dart';
import '../../widgets/salary_settings/salary_common_section.dart';
import '../../widgets/salary_settings/salary_settings_scaffold.dart';
import '../../utils/number_format_helper.dart';

class IdSalarySettingsPage extends StatefulWidget {
  const IdSalarySettingsPage({
    super.key,
    this.isNewJob = false,
    this.showOvertimeRates = true,
  });

  final bool isNewJob;
  final bool showOvertimeRates;

  @override
  State<IdSalarySettingsPage> createState() => _IdSalarySettingsPageState();
}

class _IdSalarySettingsPageState extends State<IdSalarySettingsPage> {
  final _basicKey = GlobalKey<SalaryBasicSectionState>();
  bool _isLoading = true;

  /// PP 35/2021：月薪 ÷ 173 = 时薪。
  static const _monthlyToHourlyDivisor = 173.0;
  static const _defaultMonthlySalary = 5000000.0;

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
    // IDR 无辅币：÷173 后按整数卢比写入时薪。
    final hourly =
        (monthlySalary / _monthlyToHourlyDivisor).roundToDouble();
    _basicKey.currentState!.hourlySalaryController.text =
        NumberFormatHelper.formatAmountDisplayField(hourly);
  }

  String? _hourlyAutoCalcHint(double? monthlySalary) {
    if (monthlySalary == null || monthlySalary <= 0) return null;
    final hourly =
        (monthlySalary / _monthlyToHourlyDivisor).roundToDouble();
    return IdLabels.hourlySalaryAutoCalcHint(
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
