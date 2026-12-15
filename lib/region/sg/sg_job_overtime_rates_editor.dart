import 'package:flutter/material.dart';

import 'overtime_rates_section_sg.dart';
import 'sg_overtime_rates.dart';

class SgJobOvertimeRatesEditor extends StatelessWidget {
  const SgJobOvertimeRatesEditor({
    super.key,
    required this.rates,
    required this.onChanged,
  });

  final SgOvertimeRates rates;
  final ValueChanged<SgOvertimeRates> onChanged;

  @override
  Widget build(BuildContext context) {
    return SgOvertimeRatesSection(
      rates: rates,
      onChanged: onChanged,
    );
  }
}
