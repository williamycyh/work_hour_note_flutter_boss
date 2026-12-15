import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../db/pref_helper.dart';
import '../models/work_record.dart';
import 'toast_helper.dart';

/// 新增工时时「自动带入上一条记录」的查询与提示。
class WorkRecordPrefillHelper {
  WorkRecordPrefillHelper._();

  static const String prefKeyEnabled = 'dialog_auto_prefill_last_record';
  static const String prefKeyToastShown = 'auto_prefill_last_record_toast_shown';
  static const String prefKeyCopySuccessToastShown =
      'copy_last_record_success_toast_shown';
  static const int maxDays = 14;

  static Future<bool> isEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(prefKeyEnabled) ?? false;
  }

  /// 自动带入成功时的提示（全局仅展示一次）。
  static Future<void> maybeShowPrefillToast(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(prefKeyToastShown) ?? false) return;
    if (!context.mounted) return;

    ToastHelper.show(
      context,
      AppLocalizations.of(context)!.autoPrefillLastRecordToast,
    );
    await prefs.setBool(prefKeyToastShown, true);
  }

  /// 手动「复制」成功时的提示（全局仅展示一次）。
  static Future<void> maybeShowCopyLastRecordSuccessToast(
    BuildContext context,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(prefKeyCopySuccessToastShown) ?? false) return;
    if (!context.mounted) return;

    ToastHelper.show(
      context,
      AppLocalizations.of(context)!.copyLastRecordSuccessToast,
    );
    await prefs.setBool(prefKeyCopySuccessToastShown, true);
  }

  /// 是否为请假记录（自动带入时跳过）。
  static bool isLeaveRecord(WorkRecord record) {
    return record.leaveType != null && (record.leaveDuration ?? 0) > 0;
  }

  /// 是否含有可带入的工时内容（与弹窗带入逻辑一致）。
  static bool hasPrefillableContent(WorkRecord record) {
    if (record.duration > 0) return true;
    if ((record.overtimeDuration ?? 0) > 0) return true;
    final start = record.startTime;
    final end = record.endTime;
    if (start.hour != 0 || start.minute != 0) return true;
    if (end.hour != 0 || end.minute != 0) return true;
    return false;
  }

  static bool _isEligiblePrefillRecord(WorkRecord record) {
    return !isLeaveRecord(record) && hasPrefillableContent(record);
  }

  /// 从全部记录中筛出 14 天内、可带入的候选池（弹窗内按工作匹配）。
  static List<WorkRecord> buildRecentPrefillPool(List<WorkRecord> records) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return records.where((r) {
      if (!_isEligiblePrefillRecord(r)) return false;
      final d = DateTime(r.date.year, r.date.month, r.date.day);
      return today.difference(d).inDays <= maxDays;
    }).toList();
  }

  /// 弹窗打开时查询：开关关闭返回 null，否则返回 14 天内可带入候选池。
  static Future<List<WorkRecord>?> loadRecentPrefillPool(
    PrefHelper prefHelper, {
    bool requireEnabled = true,
  }) async {
    if (requireEnabled && !await isEnabled()) return null;
    final records = await prefHelper.getRecords();
    return buildRecentPrefillPool(records);
  }

  /// 在 [records] 中查找最近一条可带入的记录（默认 14 天内，不含请假与空记录）。
  /// [jobName] 不为空时仅匹配该工作名称（时薪多工作场景）。
  static WorkRecord? findRecentRecord(
    List<WorkRecord> records, {
    String? jobName,
  }) {
    Iterable<WorkRecord> candidates =
        records.where(_isEligiblePrefillRecord);
    if (jobName != null && jobName.trim().isNotEmpty) {
      final name = jobName.trim();
      candidates =
          candidates.where((r) => (r.jobname ?? '').trim() == name);
    }

    final list = candidates.toList();
    if (list.isEmpty) return null;

    list.sort((a, b) {
      final byDate = b.date.compareTo(a.date);
      if (byDate != 0) return byDate;
      return b.updatedAt.compareTo(a.updatedAt);
    });

    final latest = list.first;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final latestDate =
        DateTime(latest.date.year, latest.date.month, latest.date.day);
    if (today.difference(latestDate).inDays > maxDays) return null;
    return latest;
  }

  static Future<WorkRecord?> findRecentForSystemType(
    PrefHelper prefHelper, {
    String? jobName,
    bool requireEnabled = true,
  }) async {
    if (requireEnabled && !await isEnabled()) return null;
    final records = await prefHelper.getRecords();
    return findRecentRecord(records, jobName: jobName);
  }
}
