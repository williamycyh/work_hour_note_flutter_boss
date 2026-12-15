import 'package:flutter/material.dart';

import 'id_overtime_rates.dart';
import 'overtime_rates_section_id.dart';

class IdJobOvertimeRatesEditor extends StatelessWidget {
  const IdJobOvertimeRatesEditor({
    super.key,
    required this.rates,
    required this.onChanged,
  });

  final IdOvertimeRates rates;
  final ValueChanged<IdOvertimeRates> onChanged;

  @override
  Widget build(BuildContext context) {
    return IdOvertimeRatesSection(
      rates: rates,
      onChanged: onChanged,
    );
  }
}
