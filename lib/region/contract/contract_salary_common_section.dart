import 'package:flutter/material.dart';

import '../region_factory.dart';
import 'contract_overtime_rates.dart';
import 'contract_overtime_rates_section.dart';
import 'contract_region_profile.dart';

/// 合约制：月薪 / 时薪共用的加班费率区（写入全局 prefs）。
class ContractSalaryCommonSection extends StatefulWidget {
  final ContractRegionProfile profile;

  const ContractSalaryCommonSection({super.key, required this.profile});

  @override
  State<ContractSalaryCommonSection> createState() =>
      _ContractSalaryCommonSectionState();
}

class _ContractSalaryCommonSectionState
    extends State<ContractSalaryCommonSection> {
  late ContractOvertimeRates _rates =
      ContractOvertimeRates.defaults(widget.profile.prefsPrefix);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final rates = await _rates.load();
    if (mounted) setState(() => _rates = rates);
  }

  Future<void> _onRatesChanged(ContractOvertimeRates next) async {
    if (next.weekdayRate != _rates.weekdayRate) {
      await next.saveWeekdayRate(next.weekdayRate);
    }
    if (next.restDayRate != _rates.restDayRate) {
      await next.saveRestDayRate(next.restDayRate);
    }
    if (next.holidayRate != _rates.holidayRate) {
      await next.saveHolidayRate(next.holidayRate);
    }
    if (next.nightRate != _rates.nightRate) {
      await next.saveNightRate(next.nightRate);
    }
    if (next.nightPremiumEnabled != _rates.nightPremiumEnabled) {
      await next.saveNightPremiumEnabled(next.nightPremiumEnabled);
    }
    if (next.nightStartMinutes != _rates.nightStartMinutes) {
      await next.saveNightStartMinutes(next.nightStartMinutes);
    }
    if (next.nightEndMinutes != _rates.nightEndMinutes) {
      await next.saveNightEndMinutes(next.nightEndMinutes);
    }
    await RegionFactory.current.refreshRuntimeSettings();
    if (mounted) setState(() => _rates = next);
  }

  @override
  Widget build(BuildContext context) {
    return ContractOvertimeRatesSection(
      profile: widget.profile,
      rates: _rates,
      onChanged: _onRatesChanged,
    );
  }
}
