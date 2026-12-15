import 'package:flutter/material.dart';

import 'contract_overtime_rates.dart';
import 'contract_overtime_rates_section.dart';
import 'contract_region_profile.dart';

/// 时薪工作详情：编辑该工作自己的加班费率。
class ContractJobOvertimeRatesEditor extends StatelessWidget {
  final ContractRegionProfile profile;
  final ContractOvertimeRates rates;
  final ValueChanged<ContractOvertimeRates> onChanged;

  const ContractJobOvertimeRatesEditor({
    super.key,
    required this.profile,
    required this.rates,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ContractOvertimeRatesSection(
      profile: profile,
      rates: rates,
      onChanged: onChanged,
    );
  }
}
