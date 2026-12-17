import 'package:flutter/material.dart';

import 'ko_salary_basic_section.dart';
import 'salary_common_section_ko.dart';
import '../../widgets/salary_settings/salary_settings_scaffold.dart';

class KoSalarySettingsPage extends StatefulWidget {
  const KoSalarySettingsPage({
    super.key,
    this.isNewJob = false,
    this.showOvertimeRates = true,
  });

  final bool isNewJob;
  final bool showOvertimeRates;

  @override
  State<KoSalarySettingsPage> createState() => _KoSalarySettingsPageState();
}

class _KoSalarySettingsPageState extends State<KoSalarySettingsPage> {
  final _basicKey = GlobalKey<KoSalaryBasicSectionState>();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _isLoading = false);
    });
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
        KoSalaryBasicSection(key: _basicKey, isNewJob: widget.isNewJob),
      ],
      rateSection:
          widget.showOvertimeRates ? const KoSalaryCommonSection() : null,
    );
  }
}
