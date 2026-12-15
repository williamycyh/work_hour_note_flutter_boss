import 'package:flutter/material.dart';

import '../region_factory.dart';
import '../../utils/app_colors.dart';
import 'jp_labels.dart';
import 'jp_overtime_rates.dart';
import 'overtime_standard_section_jp.dart';

/// 日本：加班费率 + 特定行业弹性工时（时薪制 / 月薪制共用）。
class JpSalaryCommonSection extends StatefulWidget {
  const JpSalaryCommonSection({super.key});

  @override
  State<JpSalaryCommonSection> createState() => _JpSalaryCommonSectionState();
}

class _JpSalaryCommonSectionState extends State<JpSalaryCommonSection> {
  bool _flexibleSpecialIndustry = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final rates = await JpOvertimeRates.load();
    if (mounted) {
      setState(() => _flexibleSpecialIndustry = rates.flexibleSpecialIndustry);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const JpOvertimeStandardSection(),
        const SizedBox(height: 24),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: SwitchListTile(
            title: const Text(
              JpLabels.flexibleSpecialIndustry,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
            ),
            subtitle: const Text(
              JpLabels.flexibleSpecialIndustryHint,
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            value: _flexibleSpecialIndustry,
            activeThumbColor: AppColors.primary,
            onChanged: (v) async {
              await JpOvertimeRates.saveFlexibleSpecialIndustry(v);
              await RegionFactory.current.refreshRuntimeSettings();
              setState(() => _flexibleSpecialIndustry = v);
            },
          ),
        ),
      ],
    );
  }
}
