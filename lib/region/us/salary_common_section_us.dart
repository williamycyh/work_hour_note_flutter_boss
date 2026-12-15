import 'package:flutter/material.dart';

import '../region_factory.dart';
import 'overtime_rates_section_us.dart';
import 'us_overtime_rates.dart';

class UsSalaryCommonSection extends StatefulWidget {
  const UsSalaryCommonSection({super.key});

  @override
  State<UsSalaryCommonSection> createState() => _UsSalaryCommonSectionState();
}

class _UsSalaryCommonSectionState extends State<UsSalaryCommonSection> {
  UsOvertimeRates _rates = UsOvertimeRates.legalDefaults;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final rates = await UsOvertimeRates.load();
    if (mounted) setState(() => _rates = rates);
  }

  Future<void> _onChanged(UsOvertimeRates next) async {
    await UsOvertimeRates.saveAll(next);
    await RegionFactory.current.refreshRuntimeSettings();
    if (mounted) setState(() => _rates = next);
  }

  @override
  Widget build(BuildContext context) {
    return UsOvertimeRatesSection(
      rates: _rates,
      onChanged: _onChanged,
    );
  }
}
