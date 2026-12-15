import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';

import '../app/app_key_node_handler.dart';
import '../db/pref_helper.dart';
import '../models/work_record.dart';
import '../utils/work_system_constants.dart';
import '../utils/number_format_helper.dart';
import '../utils/app_colors.dart';
import '../region/region_factory.dart';
import 'add_work_dialog_utils.dart';

class HourlyDayDetailHelper {
  static String _formatAmount(double value) =>
      NumberFormatHelper.formatAmount(value);

  /// 统一的“时薪制：点击某一天”的处理逻辑（供日历和明细页面复用）
  static Future<void> showForDate({
    required BuildContext context,
    required PrefHelper prefHelper,
    required DateTime date,
    required List<WorkRecord> sourceRecords,
    required Future<void> Function() onDataChanged,
  }) async {
    final dayRecords = sourceRecords
        .where((r) =>
            r.systemType == WorkSystemConstants.hourlyWage &&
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
        builder: (context) => RegionFactory.current.buildAddWorkDialog(workSystemType: WorkSystemConstants.hourlyWage,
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
    await _showHourlyDayDetailSheet(
      context: context,
      prefHelper: prefHelper,
      date: date,
      dayRecords: dayRecords,
      onDataChanged: onDataChanged,
    );
  }

  static Future<void> _showHourlyDayDetailSheet({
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
                    child: dayRecords.isEmpty
                        ? Center(
                            child: Text(
                              l10n.emptyTodayRecords,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 14,
                              ),
                            ),
                          )
                        : SingleChildScrollView(
                            child: Column(
                              children: [
                                for (final r in dayRecords) ...[
                                  _buildHourlyDayRecordRow(context, l10n, r,
                                      prefHelper, onDataChanged),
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
                        Navigator.of(context).pop(); // 先关闭详情弹窗
                        final result = await showModalBottomSheet<WorkRecord>(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (context) => RegionFactory.current.buildAddWorkDialog(workSystemType: WorkSystemConstants.hourlyWage,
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

  static Widget _buildHourlyDayRecordRow(
    BuildContext context,
    AppLocalizations l10n,
    WorkRecord r,
    PrefHelper prefHelper,
    Future<void> Function() onDataChanged,
  ) {
    final normalAmount = r.normalWage ?? 0.0;
    final overtimeAmount = r.overtimeWage ?? 0.0;
    final tipAmount = r.tip ?? 0.0;
    final totalMinutes = r.duration.toDouble();
    final overtimeMinutes = (r.overtimeDuration ?? 0).toDouble();
    final normalMinutes = totalMinutes - overtimeMinutes;
    final workHours = normalMinutes / 60.0;
    final overtimeHours = overtimeMinutes / 60.0;

    final normalAmountText = _formatAmount(normalAmount);
    final overtimeAmountText = _formatAmount(overtimeAmount);
    final tipAmountText = _formatAmount(tipAmount);

    return InkWell(
      onTap: () async {
        Navigator.of(context).pop(); // 先关闭详情弹窗
        final result = await showModalBottomSheet<WorkRecord>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => RegionFactory.current.buildAddWorkDialog(workSystemType: WorkSystemConstants.hourlyWage,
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
            Expanded(
              flex: 2,
              child: Text(
                r.jobname ?? l10n.labelJobName,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text.rich(
                    TextSpan(
                      text: l10n.hourlyWorkHoursWage(
                          workHours.toStringAsFixed(1)),
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                      children: [
                        TextSpan(
                          text: normalAmountText,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.right,
                  ),
                  const SizedBox(height: 4),
                  Text.rich(
                    TextSpan(
                      text: l10n.hourlyOvertimeHoursFee(
                          overtimeHours.toStringAsFixed(1)),
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                      children: [
                        TextSpan(
                          text: overtimeAmountText,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.right,
                  ),
                  if (tipAmount > 0) ...[
                    const SizedBox(height: 4),
                    Text.rich(
                      TextSpan(
                        text: '${l10n.labelTip} ',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w500,
                        ),
                        children: [
                          TextSpan(
                            text: tipAmountText,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.primary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      textAlign: TextAlign.right,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.chevron_right,
              color: Colors.grey[400],
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

