import 'package:flutter/material.dart';

import 'overtime_rates_section_th.dart';
import 'th_overtime_rates.dart';

/// 时薪工作详情：编辑该工作自己的加班倍率。
class ThJobOvertimeRatesEditor extends StatelessWidget {
  final ThOvertimeRates rates;
  final ValueChanged<ThOvertimeRates> onChanged;

  const ThJobOvertimeRatesEditor({
    super.key,
    required this.rates,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ThOvertimeRatesSection(
      rates: rates,
      onChanged: onChanged,
      mode: ThOvertimeRatesSectionMode.hourlyJob,
    );
  }
}
