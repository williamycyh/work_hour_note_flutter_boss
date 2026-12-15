import 'package:flutter/material.dart';

import '../region_factory.dart';
import 'overtime_rates_section_th.dart';
import 'th_overtime_rates.dart';

/// 泰国：月薪设定页的全局加班倍率（写入 SharedPreferences）。
class ThSalaryCommonSection extends StatefulWidget {
  const ThSalaryCommonSection({super.key});

  @override
  State<ThSalaryCommonSection> createState() => _ThSalaryCommonSectionState();
}

class _ThSalaryCommonSectionState extends State<ThSalaryCommonSection> {
  ThOvertimeRates _rates = ThOvertimeRates.legalDefaults;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final rates = await ThOvertimeRates.load();
    if (mounted) setState(() => _rates = rates);
  }

  Future<void> _onChanged(ThOvertimeRates next) async {
    await ThOvertimeRates.saveAll(next);
    await RegionFactory.current.refreshRuntimeSettings();
    if (mounted) setState(() => _rates = next);
  }

  @override
  Widget build(BuildContext context) {
    return ThOvertimeRatesSection(
      rates: _rates,
      onChanged: _onChanged,
      mode: ThOvertimeRatesSectionMode.monthly,
    );
  }
}
