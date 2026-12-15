import 'package:flutter/material.dart';

import '../models/work_record.dart';
import 'add_work_dialog_total.dart';

/// 月度加班计算：基于综合工时弹窗，仅记录每日总工时，不在单日计算加班费。
class AddWorkDialogMonthlyThreshold extends StatelessWidget {
  final DateTime? initialDate;
  final WorkRecord? record;
  final TimeOfDay? initialEndTime;
  final bool loadClockInFromPrefs;

  const AddWorkDialogMonthlyThreshold({
    super.key,
    this.initialDate,
    this.record,
    this.initialEndTime,
    this.loadClockInFromPrefs = false,
  });

  @override
  Widget build(BuildContext context) {
    return AddWorkDialogTotal(
      monthlyThresholdMode: true,
      initialDate: initialDate,
      record: record,
      initialEndTime: initialEndTime,
      loadClockInFromPrefs: loadClockInFromPrefs,
    );
  }
}
