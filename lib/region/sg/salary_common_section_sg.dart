import 'package:flutter/material.dart';

import '../region_factory.dart';
import 'overtime_rates_section_sg.dart';
import 'sg_overtime_rates.dart';

class SgSalaryCommonSection extends StatefulWidget {
  const SgSalaryCommonSection({super.key});

  @override
  State<SgSalaryCommonSection> createState() => _SgSalaryCommonSectionState();
}

class _SgSalaryCommonSectionState extends State<SgSalaryCommonSection> {
  SgOvertimeRates _rates = SgOvertimeRates.legalDefaults;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final rates = await SgOvertimeRates.load();
    if (mounted) setState(() => _rates = rates);
  }

  Future<void> _onChanged(SgOvertimeRates next) async {
    await SgOvertimeRates.saveAll(next);
    await RegionFactory.current.refreshRuntimeSettings();
    if (mounted) setState(() => _rates = next);
  }

  @override
  Widget build(BuildContext context) {
    return SgOvertimeRatesSection(
      rates: _rates,
      onChanged: _onChanged,
    );
  }
}
