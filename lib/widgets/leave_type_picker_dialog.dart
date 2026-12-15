import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';

import '../pages/statistics/leave_deduction_overview_page.dart';
import '../utils/app_colors.dart';
import '../utils/constants.dart';
import '../utils/compensatory_leave_bank.dart';
import '../utils/leave_type_catalog.dart';
import '../utils/special_leave_quota.dart';

/// 假别选择弹窗：与记工弹窗内其他 AlertDialog 一致（白底 + 独立选项卡）。
class LeaveTypePickerDialog {
  LeaveTypePickerDialog._();

  static String _formatDays(double hours) {
    final days = SpecialLeaveQuota.hoursToDays(hours);
    if ((days - days.roundToDouble()).abs() < 1e-6) {
      return days.round().toString();
    }
    return days.toStringAsFixed(1);
  }

  static Future<int?> show({
    required BuildContext context,
    required int? currentType,
    required Map<int, String?> deductionTexts,

    /// 按记假所选日期的年份汇总特休剩余（默认今年）
    int? forYear,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final leaveTypes = await LeaveTypeCatalog.all();
    final parentContext = context;
    final maxListHeight = MediaQuery.sizeOf(context).height * 0.55;
    final year = forYear ?? DateTime.now().year;

    // 特休 / 补休仅展示剩余，不拦截选择（余额为 0 仍可选）
    String? specialRemainingText;
    if (leaveTypes.any((e) => e.id == Constants.leaveSpecial)) {
      final summary = await SpecialLeaveQuota.summaryForYear(year);
      specialRemainingText = l10n.labelSpecialLeaveRemainingShort(
        _formatDays(summary.remainingHours),
      );
    }
    String? compensatoryRemainingText;
    if (leaveTypes.any((e) => e.id == Constants.leaveCompensatory)) {
      final summary = await CompensatoryLeaveBank.summary();
      compensatoryRemainingText = l10n.labelCompensatoryLeaveRemainingShort(
        CompensatoryLeaveBank.formatHours(summary.remainingMinutes / 60.0),
      );
    }

    if (!context.mounted) return null;

    return showDialog<int>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.backgroundWhite,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 28,
            vertical: 24,
          ),
          titlePadding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
          contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          actionsPadding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
          title: Text(
            l10n.labelLeaveType,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF111827),
            ),
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxListHeight),
              child: ListView.separated(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                itemCount: leaveTypes.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final def = leaveTypes[index];
                  final typeValue = def.id;
                  final typeLabel = def.label(l10n);
                  final isSelected = currentType == typeValue;
                  final String? subtitle;
                  if (typeValue == Constants.leaveSpecial) {
                    subtitle = specialRemainingText;
                  } else if (typeValue == Constants.leaveCompensatory) {
                    subtitle = compensatoryRemainingText;
                  } else if (def.isPaid) {
                    subtitle = l10n.labelPaidLeaveShort;
                  } else {
                    subtitle = deductionTexts[typeValue];
                  }

                  return Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => Navigator.pop(dialogContext, typeValue),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 60),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primary
                                : const Color(0xFFE5E7EB),
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    typeLabel,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
                                      color: isSelected
                                          ? AppColors.primary
                                          : const Color(0xFF111827),
                                    ),
                                  ),
                                  if (subtitle != null) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      subtitle,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        color: Color(0xFF585E6A),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            if (isSelected)
                              const Icon(
                                Icons.check,
                                color: AppColors.primary,
                                size: 20,
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                Navigator.pop(dialogContext);
                await Navigator.of(parentContext).push(
                  MaterialPageRoute(
                    builder: (_) => const LeaveDeductionOverviewPage(),
                  ),
                );
              },
              child: Text(
                l10n.labelLeaveManagement,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                l10n.btnCancel,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
