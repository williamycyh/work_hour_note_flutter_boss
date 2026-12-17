import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';

import '../../widgets/salary_settings/salary_basic_section.dart';
import '../../widgets/salary_settings/salary_settings_scaffold.dart';
import '../../utils/number_format_helper.dart';
import 'contract_region_profile.dart';
import 'contract_salary_common_section.dart';

class ContractSalarySettingsPage extends StatefulWidget {
  final ContractRegionProfile profile;
  final bool isNewJob;
  final bool showOvertimeRates;

  const ContractSalarySettingsPage({
    super.key,
    required this.profile,
    this.isNewJob = false,
    this.showOvertimeRates = true,
  });

  @override
  State<ContractSalarySettingsPage> createState() =>
      _ContractSalarySettingsPageState();
}

class _ContractSalarySettingsPageState extends State<ContractSalarySettingsPage> {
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
    final hourly = monthlySalary / widget.profile.monthlyToHourlyDivisor;
    _basicKey.currentState!.hourlySalaryController.text =
        NumberFormatHelper.formatAmountDisplayField(hourly);
  }

  String? _hourlyAutoCalcHint(double? monthlySalary) {
    if (monthlySalary == null || monthlySalary <= 0) return null;
    final hourly = monthlySalary / widget.profile.monthlyToHourlyDivisor;
    final l10n = AppLocalizations.of(context)!;
    return l10n.contractHourlyAutoCalcHint(
      NumberFormatHelper.formatAmount(monthlySalary),
      widget.profile.monthlyToHourlyDivisor.toStringAsFixed(0),
      NumberFormatHelper.formatAmount(hourly),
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
          defaultMonthlySalary: widget.profile.defaultMonthlySalary,
          onMonthlySalaryChanged: _calculateHourlySalary,
          hourlyAutoCalcHintBuilder: _hourlyAutoCalcHint,
        ),
      ],
      rateSection: widget.showOvertimeRates
          ? ContractSalaryCommonSection(profile: widget.profile)
          : null,
    );
  }
}
