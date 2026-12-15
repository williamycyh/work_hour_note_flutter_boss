import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

import '../utils/app_colors.dart';
import 'app_pick_helpers.dart';

/// [resetToPayPeriod] 为 true 时表示恢复按结算周期查看。
class ViewRangePickerResult {
  final bool resetToPayPeriod;
  final DateTimeRange? range;

  const ViewRangePickerResult.custom(DateTimeRange this.range)
      : resetToPayPeriod = false;

  const ViewRangePickerResult.reset()
      : resetToPayPeriod = true,
        range = null;
}

/// 选择临时查看区间（不影响结算周期设置）。
Future<ViewRangePickerResult?> showCustomViewRangeSheet(
  BuildContext context, {
  required DateTime initialStart,
  required DateTime initialEnd,
}) {
  final l10n = AppLocalizations.of(context)!;
  var start = DateTime(
    initialStart.year,
    initialStart.month,
    initialStart.day,
  );
  var end = DateTime(
    initialEnd.year,
    initialEnd.month,
    initialEnd.day,
  );
  if (start.isAfter(end)) {
    final tmp = start;
    start = end;
    end = tmp;
  }

  return showModalBottomSheet<ViewRangePickerResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (context, setSheetState) {
          Future<void> pickDate({required bool isStart}) async {
            final picked = await showAppDatePicker(
              context: context,
              initialDate: isStart ? start : end,
              firstDate: DateTime(2000),
              lastDate: DateTime(2100),
            );
            if (picked == null) return;
            setSheetState(() {
              if (isStart) {
                start = DateTime(picked.year, picked.month, picked.day);
                if (start.isAfter(end)) end = start;
              } else {
                end = DateTime(picked.year, picked.month, picked.day);
                if (end.isBefore(start)) start = end;
              }
            });
          }

          String fmt(DateTime d) => DateFormat('yyyy/M/d').format(d);

          return Container(
            decoration: const BoxDecoration(
              color: AppColors.backgroundWhite,
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 8,
              bottom: MediaQuery.of(context).padding.bottom + 16,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5E7EB),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.viewRangePickerTitle,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),
                _DateRow(
                  label: l10n.labelStartDate,
                  value: fmt(start),
                  onTap: () => pickDate(isStart: true),
                ),
                const SizedBox(height: 8),
                _DateRow(
                  label: l10n.labelEndDate,
                  value: fmt(end),
                  onTap: () => pickDate(isStart: false),
                ),
                const SizedBox(height: 20),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop(
                      const ViewRangePickerResult.reset(),
                    );
                  },
                  style: TextButton.styleFrom(
                    minimumSize: const Size(double.infinity, 44),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  child: Text(
                    l10n.viewRangeResetPayPeriod,
                    style: const TextStyle(
                      fontSize: 15,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.textPrimary,
                          side: const BorderSide(color: AppColors.border),
                          minimumSize: const Size(double.infinity, 50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          l10n.btnCancel,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pop(
                            ViewRangePickerResult.custom(
                              DateTimeRange(start: start, end: end),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.buttonPrimary,
                          foregroundColor: AppColors.buttonPrimaryText,
                          minimumSize: const Size(double.infinity, 50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          l10n.btnConfirm,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

class _DateRow extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;

  const _DateRow({
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.backgroundLight,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 15,
                  color: AppColors.textSecondary,
                ),
              ),
              const Spacer(),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.chevron_right,
                color: Color(0xFFD0D5DD),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
