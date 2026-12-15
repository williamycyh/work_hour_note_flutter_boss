import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';

import '../../app/app_key_node_handler.dart';
import '../../db/pref_helper.dart';
import '../../models/work_record.dart';
import '../../utils/constants.dart';
import '../../utils/work_system_constants.dart';
import '../../utils/work_day_type_constants.dart';
import '../../utils/number_format_helper.dart';
import '../../utils/app_colors.dart';
import '../region_factory.dart';
import '../../utils/add_work_dialog_utils.dart';

/// 韩国 선택적 근로시간제：日历日详情弹窗。
class KoMonthlyThresholdDayDetailHelper {
  KoMonthlyThresholdDayDetailHelper._();

  static String _formatAmount(double value) =>
      NumberFormatHelper.formatAmount(value);

  static Future<void> showForDate({
    required BuildContext context,
    required PrefHelper prefHelper,
    required DateTime date,
    required List<WorkRecord> sourceRecords,
    required Future<void> Function() onDataChanged,
  }) async {
    final dayRecords = sourceRecords
        .where((r) =>
            r.systemType == WorkSystemConstants.monthlyThresholdOvertime &&
            r.date.year == date.year &&
            r.date.month == date.month &&
            r.date.day == date.day)
        .toList();

    if (dayRecords.isEmpty) {
      final result = await showModalBottomSheet<WorkRecord>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => RegionFactory.current.buildAddWorkDialog(
          workSystemType: WorkSystemConstants.monthlyThresholdOvertime,
          initialDate: date,
        ),
      );
      if (result != null) {
        await prefHelper.saveRecord(result, source: RecordSaveSource.calendar);
        await onDataChanged();
      }
      return;
    }

    await _showDayDetailSheet(
      context: context,
      prefHelper: prefHelper,
      date: date,
      dayRecords: dayRecords,
      onDataChanged: onDataChanged,
    );
  }

  static Future<void> _showDayDetailSheet({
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
                            _buildRecordRow(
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
                          builder: (context) =>
                              RegionFactory.current.buildAddWorkDialog(
                            workSystemType:
                                WorkSystemConstants.monthlyThresholdOvertime,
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

  static Widget _buildRecordRow(
    BuildContext context,
    AppLocalizations l10n,
    WorkRecord r,
    PrefHelper prefHelper,
    Future<void> Function() onDataChanged,
  ) {
    final bool isLeave =
        r.leaveType != null && (r.leaveDuration ?? 0) > 0;

    String typeText;
    double hours;
    String amountText;

    if (isLeave) {
      typeText = Constants.leaveTypeName(l10n, r.leaveType);
      if (typeText.isEmpty) typeText = l10n.sectionLeave;
      hours = (r.leaveDuration ?? 0) / 60.0;
      amountText = '-${_formatAmount(r.leaveDeductionAmount ?? 0.0)}';
    } else {
      typeText = RegionFactory.current.getWorkDayTypeLabel(
          context, r.workDayType ?? WorkDayTypeConstants.normalDay);
      hours = r.duration / 60.0;
      amountText = '—';
    }

    return InkWell(
      onTap: () async {
        Navigator.of(context).pop();
        final result = await showModalBottomSheet<WorkRecord>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => RegionFactory.current.buildAddWorkDialog(
            workSystemType: WorkSystemConstants.monthlyThresholdOvertime,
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
                typeText,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 12),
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
            Expanded(
              flex: 2,
              child: Text(
                amountText,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: isLeave
                      ? AppColors.buttonDangerText
                      : AppColors.textSecondary,
                ),
                textAlign: TextAlign.right,
              ),
            ),
            const SizedBox(width: 8),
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
