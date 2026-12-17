import 'package:flutter/material.dart';

import '../app/app_key_node_handler.dart';
import '../db/pref_helper.dart';
import '../models/work_record.dart';
import '../region/region_factory.dart';
import '../utils/work_system_constants.dart';
import 'boss_company_config.dart';
import 'boss_workspace.dart';

/// 老板版：在某员工的数据空间里记录 / 修改工时。
/// 未设定薪资也可以记录：工时与上下班时间照常保存，加班费暂时为 0。
/// 写入的 [WorkRecord.systemType] 跟随公司计薪制度，不写死全记录。
class BossRecordActions {
  BossRecordActions._();

  static final BossWorkspace _ws = BossWorkspace.instance;

  /// 公司当前计薪对应的工时制度（月薪=全记录、时薪/日薪=时薪、门槛=月度门槛）。
  static Future<int> companyWorkSystemType() =>
      BossCompanyConfig.resolvedWorkSystemType();

  /// 打开与公司制度匹配的录入弹窗（新增或修改），结束后回到门店层级。
  /// 编辑已有纪录时优先用该纪录自己的 systemType，避免改制度后打不开旧数据。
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
      final workSystemType =
          record?.systemType ?? await companyWorkSystemType();
      // 时薪开班纪录若还没工种：仅有一个已设工种时自动带上，方便下班补全。
      final editRecord = record == null
          ? null
          : await _withDefaultHourlyJobIfNeeded(record, workSystemType);
      final result = await showModalBottomSheet<WorkRecord>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => RegionFactory.current.buildAddWorkDialog(
          workSystemType: workSystemType,
          initialDate: editRecord?.date ?? date ?? DateTime.now(),
          record: editRecord,
          initialEndTime: initialEndTime,
        ),
      );
      if (result != null) {
        // 新建时弹窗已按制度写入 systemType；再兜底一次对齐公司制度。
        if (record == null) {
          result.systemType = await companyWorkSystemType();
        }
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

  /// 门店打卡：上班。写入一条只有上班时间的纪录，systemType 跟公司制度。
  /// 时薪/日薪且员工只配了一个工种时，一并写入 job，避免下班存成 0 元。
  static Future<void> punchIn(String employeeId, {DateTime? now}) async {
    final t = now ?? DateTime.now();
    await _ws.beginHeldScope(employeeId);
    try {
      final systemType = await companyWorkSystemType();
      final job = systemType == WorkSystemConstants.hourlyWage
          ? await _singleConfiguredHourlyJob()
          : null;
      final record = WorkRecord(
        date: DateTime(t.year, t.month, t.day),
        startTime: TimeOfDay(hour: t.hour, minute: t.minute),
        endTime: const TimeOfDay(hour: 0, minute: 0),
        duration: 0,
        systemType: systemType,
        jobId: job?['id']?.toString(),
        jobname: job == null
            ? null
            : (job['name'] ?? job['jobName'] ?? job['jobname'])?.toString(),
      );
      await PrefHelper().saveRecord(record, source: RecordSaveSource.clockIn);
    } finally {
      await _ws.persistActive();
      await _ws.endHeldScope();
    }
  }

  /// 已配置（时薪或日薪 > 0）的工种；恰好一个时返回，否则 null（需用户自选）。
  static Future<Map<String, dynamic>?> _singleConfiguredHourlyJob() async {
    final jobs = await PrefHelper().getHourlyWageJobs();
    final configured = <Map<String, dynamic>>[];
    for (final raw in jobs) {
      final wage = (raw['agreedHourlyWage'] as num?)?.toDouble() ?? 0;
      final daily = (raw['dailyWage'] as num?)?.toDouble() ?? 0;
      if (wage > 0 || daily > 0) configured.add(raw);
    }
    if (configured.length == 1) return configured.first;
    return null;
  }

  static Future<WorkRecord> _withDefaultHourlyJobIfNeeded(
    WorkRecord record,
    int workSystemType,
  ) async {
    if (workSystemType != WorkSystemConstants.hourlyWage) return record;
    final hasJob = (record.jobId ?? '').trim().isNotEmpty ||
        (record.jobname ?? '').trim().isNotEmpty;
    if (hasJob) return record;
    final job = await _singleConfiguredHourlyJob();
    if (job == null) return record;
    record.jobId = job['id']?.toString();
    record.jobname =
        (job['name'] ?? job['jobName'] ?? job['jobname'])?.toString();
    return record;
  }
}
