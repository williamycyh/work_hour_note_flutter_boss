import 'package:flutter/material.dart';

import '../widgets/record_color_picker.dart';

/// 時薪「工作名稱」色塊：每條工作固定持久化一個 `recordColor`。
///
/// 默认分配：
/// - 新建第 `existingCount` 条工作：按色盘顺序取色（从 0 开始，超出循环）。
/// - 旧数据如果缺少 `recordColor`：在 `getHourlyWageJobs()` 读取后按列表下标补全并写回。
///
/// 用户自定义：
/// - 管理页点色块选择后，只更新这条 job 的 `recordColor` 并保存。
class JobColorHelper {
  /// 色盘下标（从 0 起），超出色盘长度则循环。
  static Color colorForListIndex(int index) {
    final i = index < 0 ? 0 : index;
    return kRecordColorPickerPalette[i % kRecordColorPickerPalette.length];
  }

  static int defaultArgbForNewJob(int existingCount) =>
      colorForListIndex(existingCount).value;

  static int defaultArgbAtListIndex(int listIndex) =>
      colorForListIndex(listIndex).value;

  /// 从 job map 解析 `recordColor`（ARGB int），失败则返回 null。
  static int? parseRecordColorArgb(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return null;
  }

  /// 展示用：优先用 job 的 `recordColor`，缺失则回退到 `listIndex` 默认色。
  static Color getColorForJobMap(Map<String, dynamic>? job, int listIndex) {
    if (job == null) return colorForListIndex(0);
    final parsed = parseRecordColorArgb(job['recordColor']);
    return parsed != null ? Color(parsed) : colorForListIndex(listIndex);
  }

  /// 读取偏好设置后补全缺失的 `recordColor`。
  /// - 返回 true 表示需要写回保存。
  static bool fillMissingRecordColors(List<Map<String, dynamic>> jobs) {
    var changed = false;
    for (var i = 0; i < jobs.length; i++) {
      final j = jobs[i];
      final parsed = parseRecordColorArgb(j['recordColor']);
      if (parsed == null) {
        j['recordColor'] = defaultArgbAtListIndex(i);
        changed = true;
      }
    }
    return changed;
  }
}
