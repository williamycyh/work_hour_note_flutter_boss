import 'package:flutter/material.dart';

import '../../region/region_factory.dart';

/// 时薪制 / 月薪制共用的薪资规则区（加班费率等，各国由 RegionModule 提供）。
class SalaryCommonSection extends StatelessWidget {
  const SalaryCommonSection({super.key});

  @override
  Widget build(BuildContext context) {
    return RegionFactory.current.buildSalaryCommonSection(context);
  }
}
