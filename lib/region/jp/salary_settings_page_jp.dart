import 'package:flutter/material.dart';

import 'jp_salary_basic_section.dart';
import 'salary_common_section_jp.dart';
import '../../widgets/salary_settings/salary_settings_scaffold.dart';

class JpSalarySettingsPage extends StatefulWidget {
  const JpSalarySettingsPage({
    super.key,
    this.isNewJob = false,
    this.showOvertimeRates = true,
  });

  final bool isNewJob;
  final bool showOvertimeRates;

  @override
  State<JpSalarySettingsPage> createState() => _JpSalarySettingsPageState();
}

class _JpSalarySettingsPageState extends State<JpSalarySettingsPage> {
  final _basicKey = GlobalKey<JpSalaryBasicSectionState>();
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
        JpSalaryBasicSection(key: _basicKey, isNewJob: widget.isNewJob),
      ],
      rateSection:
          widget.showOvertimeRates ? const JpSalaryCommonSection() : null,
    );
  }
}
