import 'package:flutter/material.dart';

import '../app/app_key_node_handler.dart';
import '../db/pref_helper.dart';
import '../models/work_record.dart';
import '../region/region_factory.dart';
import '../utils/work_system_constants.dart';
import 'boss_workspace.dart';

/// 老板版：在某员工的数据空间里记录 / 修改工时。
/// 未设定薪资也可以记录：工时与上下班时间照常保存，加班费暂时为 0。
class BossRecordActions {
  BossRecordActions._();

  static final BossWorkspace _ws = BossWorkspace.instance;

  /// 打开现有的全记录模式录入弹窗（新增或修改），结束后回到门店层级。
  /// 返回是否保存了纪录。
  static Future<bool> openRecordDialog(
    BuildContext context,
    String employeeId, {
    WorkRecord? record,
    DateTime? date,
    TimeOfDay? initialEndTime,
  }) async {
    await _ws.beginHeldScope(employeeId);
    if (!context.mounted) {
      await _ws.persistActive();
      await _ws.endHeldScope();
      return false;
    }
    var saved = false;
    try {
      final result = await showModalBottomSheet<WorkRecord>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => RegionFactory.current.buildAddWorkDialog(
          workSystemType: WorkSystemConstants.fullTimeRecord,
          initialDate: record?.date ?? date ?? DateTime.now(),
          record: record,
          initialEndTime: initialEndTime,
        ),
      );
      if (result != null) {
        await PrefHelper()
            .saveRecord(result, source: RecordSaveSource.homeDialog);
        saved = true;
      }
    } finally {
      await _ws.persistActive();
      await _ws.endHeldScope();
    }
    return saved;
  }

  /// 门店打卡：上班。写入一条只有上班时间的纪录。
  static Future<void> punchIn(String employeeId, {DateTime? now}) async {
    final t = now ?? DateTime.now();
    await _ws.beginHeldScope(employeeId);
    try {
      final record = WorkRecord(
        date: DateTime(t.year, t.month, t.day),
        startTime: TimeOfDay(hour: t.hour, minute: t.minute),
        endTime: const TimeOfDay(hour: 0, minute: 0),
        duration: 0,
        systemType: WorkSystemConstants.fullTimeRecord,
      );
      await PrefHelper().saveRecord(record, source: RecordSaveSource.clockIn);
    } finally {
      await _ws.persistActive();
      await _ws.endHeldScope();
    }
  }
}
