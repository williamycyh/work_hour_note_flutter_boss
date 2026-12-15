import 'package:flutter/material.dart';

import 'overtime_standard_section_tw.dart';
import 'tw_labels.dart';
import 'tw_overtime_rates.dart';

/// 时薪工作详情：编辑该工作自己的加班倍率。
class TwJobOvertimeRatesEditor extends StatelessWidget {
  final TwOvertimeRates rates;
  final ValueChanged<TwOvertimeRates> onChanged;

  const TwJobOvertimeRatesEditor({
    super.key,
    required this.rates,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TwOvertimeStandardSection(
      rates: rates,
      onChanged: onChanged,
      hint: TwLabels.rateSectionHintHourlyJob,
    );
  }
}
