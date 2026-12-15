import 'package:flutter/material.dart';

import 'overtime_rates_section_us.dart';
import 'us_overtime_rates.dart';

class UsJobOvertimeRatesEditor extends StatelessWidget {
  const UsJobOvertimeRatesEditor({
    super.key,
    required this.rates,
    required this.onChanged,
  });

  final UsOvertimeRates rates;
  final ValueChanged<UsOvertimeRates> onChanged;

  @override
  Widget build(BuildContext context) {
    return UsOvertimeRatesSection(
      rates: rates,
      onChanged: onChanged,
    );
  }
}
