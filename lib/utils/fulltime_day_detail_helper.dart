import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';

import '../app/app_key_node_handler.dart';
import '../db/pref_helper.dart';
import '../models/work_record.dart';
import '../utils/constants.dart';
import '../utils/work_system_constants.dart';
import '../utils/number_format_helper.dart';
import '../utils/app_colors.dart';
import '../region/region_factory.dart';
import 'add_work_dialog_utils.dart';

class FullTimeDayDetailHelper {
  static String _formatAmount(double value) =>
      NumberFormatHelper.formatAmount(value);

  /// 综合工时：点击某一天的统一处理逻辑
  static Future<void> showForDate({
    required BuildContext context,
    required PrefHelper prefHelper,
    required DateTime date,
    required List<WorkRecord> sourceRecords,
    required Future<void> Function() onDataChanged,
  }) async {
    final dayRecords = sourceRecords
        .where((r) =>
            r.systemType == WorkSystemConstants.fullTimeRecord &&
            r.date.year == date.year &&
            r.date.month == date.month &&
            r.date.day == date.day)
        .toList();

    // 0 条记录：直接进入新增弹窗
    if (dayRecords.isEmpty) {
      final result = await showModalBottomSheet<WorkRecord>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => RegionFactory.current.buildAddWorkDialog(workSystemType: WorkSystemConstants.fullTimeRecord,
          initialDate: date,
        ),
      );
      if (result != null) {
        await prefHelper.saveRecord(result, source: RecordSaveSource.calendar);
        await onDataChanged();
      }
      return;
    }

    // ≥1 条记录：统一用明细弹窗，让用户查看所有记录，并通过底部按钮添加
    await _showFullTimeDayDetailSheet(
      context: context,
      prefHelper: prefHelper,
      date: date,
      dayRecords: dayRecords,
      onDataChanged: onDataChanged,
    );
  }

  static Future<void> _showFullTimeDayDetailSheet({
    required BuildContext context,
    required PrefHelper prefHelper,
    required DateTime date,
    required List<WorkRecord> dayRecords,
    required Future<void> Function() onDataChanged,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final dateHeader = AddWorkDialogUtils.formatMonthDayWeekday(context, date);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.backgroundWhite,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          padding:
              const EdgeInsets.only(left: 16, right: 16, top: 12, bottom: 16),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        dateHeader,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: AppColors.icon),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Divider(
                    height: 1,
                    thickness: 0.5,
                    color: AppColors.dividerDialog,
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 160,
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          for (final r in dayRecords) ...[
                            _buildFullTimeDayRecordRow(
                                context, l10n, r, prefHelper, onDataChanged),
                            const Divider(
                              height: 1,
                              thickness: 0.5,
                              indent: 16,
                              color: AppColors.dividerDialog,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      icon: const Icon(Icons.add, size: 22),
                      onPressed: () async {
                        Navigator.of(context).pop();
                        final result = await showModalBottomSheet<WorkRecord>(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (context) => RegionFactory.current.buildAddWorkDialog(workSystemType: WorkSystemConstants.fullTimeRecord,
                            initialDate: date,
                          ),
                        );
                        if (result != null) {
                          await prefHelper.saveRecord(result, source: RecordSaveSource.calendar);
                        }
                        await onDataChanged();
                      },
                      label: Text(
                        l10n.btnAddHours,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  static Widget _buildFullTimeDayRecordRow(
    BuildContext context,
    AppLocalizations l10n,
    WorkRecord r,
    PrefHelper prefHelper,
    Future<void> Function() onDataChanged,
  ) {
    // 判断是否为请假记录
    final bool isLeave =
        r.leaveType != null && (r.leaveDuration ?? 0) > 0;

    // 左边：类型文本
    String typeText;
    // 中间：时长
    double hours;
    // 右边：金额
    double amount;
    String amountText;

    if (isLeave) {
      // 请假类型显示
      typeText = Constants.leaveTypeName(l10n, r.leaveType);
      if (typeText.isEmpty) typeText = l10n.sectionLeave;
      hours = (r.leaveDuration ?? 0) / 60.0;
      amount = r.leaveDeductionAmount ?? 0.0;
      // 请假金额前面增加一个负号
      amountText = '-${_formatAmount(amount)}';
    } else {
      typeText = RegionFactory.current.getOvertimeLabel(context, r.workDayType);
      if (typeText.isEmpty) {
        typeText = l10n.workSystemComprehensive;
      }
      // 综合工时：显示加班时长，金额显示加班费（如果有加班费，否则显示总工资）
      final overtimeMinutes = (r.overtimeDuration ?? 0).toDouble();
      if (overtimeMinutes > 0) {
        hours = overtimeMinutes / 60.0;
        amount = r.recordedWorkIncome;
      } else {
        // 如果没有加班时长，显示总工作时长和总工资（含小费）
        hours = r.duration / 60.0;
        amount = r.recordedWorkIncome;
      }
      amountText = _formatAmount(amount);
    }

    return InkWell(
      onTap: () async {
        Navigator.of(context).pop();
        final result = await showModalBottomSheet<WorkRecord>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => RegionFactory.current.buildAddWorkDialog(workSystemType: WorkSystemConstants.fullTimeRecord,
            initialDate: r.date,
            record: r,
          ),
        );
        if (result != null) {
          await prefHelper.saveRecord(result, source: RecordSaveSource.calendar);
        }
        await onDataChanged();
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // 左边：类型
            Expanded(
              flex: 2,
              child: Text(
                typeText,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 12),
            // 中间：时长
            Expanded(
              flex: 1,
              child: Text(
                '${hours.toStringAsFixed(1)}h',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(width: 12),
            // 右边：金额
            Expanded(
              flex: 2,
              child: Text(
                amountText,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: isLeave ? AppColors.buttonDangerText : AppColors.primary,
                ),
                textAlign: TextAlign.right,
              ),
            ),
            const SizedBox(width: 8),
            // 最右边：> 符号
            const Icon(
              Icons.chevron_right,
              color: AppColors.iconLight,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

