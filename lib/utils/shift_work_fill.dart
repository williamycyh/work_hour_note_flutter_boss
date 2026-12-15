import 'package:flutter/material.dart';

import 'add_work_dialog_utils.dart';

/// 选中一个班别后，弹窗要填的上下班和工时。
///
/// 上下班只来自班别。班别没设全上下班，缺的就是空。
/// 工作时数：上下班都有，用它们算；否则用这一天排班的应上班时数。没有应上班时数则为 0。
class ShiftWorkFill {
  const ShiftWorkFill({
    required this.start,
    required this.end,
    required this.workMinutes,
  });

  final TimeOfDay? start;
  final TimeOfDay? end;
  final int workMinutes;

  bool get hasClockSpan => start != null && end != null;
}

ShiftWorkFill resolveShiftWorkFill({
  required TimeOfDay? shiftStart,
  required TimeOfDay? shiftEnd,
  required int? plannedMinutes,
}) {
  if (shiftStart != null && shiftEnd != null) {
    return ShiftWorkFill(
      start: shiftStart,
      end: shiftEnd,
      workMinutes: AddWorkDialogUtils.calcWorkMinutesFromTime(
        shiftStart,
        shiftEnd,
      ),
    );
  }
  final fallback = plannedMinutes != null && plannedMinutes > 0
      ? plannedMinutes
      : 0;
  return ShiftWorkFill(
    start: shiftStart,
    end: shiftEnd,
    workMinutes: fallback,
  );
}
