import 'package:flutter/material.dart';

import '../region_factory.dart';
import 'id_overtime_rates.dart';
import 'overtime_rates_section_id.dart';

class IdSalaryCommonSection extends StatefulWidget {
  const IdSalaryCommonSection({super.key});

  @override
  State<IdSalaryCommonSection> createState() => _IdSalaryCommonSectionState();
}

class _IdSalaryCommonSectionState extends State<IdSalaryCommonSection> {
  IdOvertimeRates _rates = IdOvertimeRates.legalDefaults;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final rates = await IdOvertimeRates.load();
    if (mounted) setState(() => _rates = rates);
  }

  Future<void> _onChanged(IdOvertimeRates next) async {
    await IdOvertimeRates.saveAll(next);
    await RegionFactory.current.refreshRuntimeSettings();
    if (mounted) setState(() => _rates = next);
  }

  @override
  Widget build(BuildContext context) {
    return IdOvertimeRatesSection(
      rates: _rates,
      onChanged: _onChanged,
    );
  }
}
