import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';

import '../utils/app_colors.dart';

/// 考勤 / 计薪周期选项文案（如「每月2号～下月1号」）。
String attendanceCycleOptionLabel(AppLocalizations l10n, int day) {
  final startDay = day.clamp(1, 28);
  if (startDay == 1) return l10n.labelAttendanceCyclePickerDefault;
  return l10n.labelAttendanceCyclePickerOption(startDay, startDay - 1);
}

/// 底部弹窗选择考勤 / 计薪周期起始日（1～28），点选即确认。
Future<int?> showAttendanceDayPicker(
  BuildContext context, {
  required int current,
}) {
  final selected = current.clamp(1, 28);
  final l10n = AppLocalizations.of(context)!;

  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      return DraggableScrollableSheet(
        initialChildSize: 0.55,
        minChildSize: 0.35,
        maxChildSize: 0.85,
        expand: false,
        builder: (context, scrollController) {
          return Container(
            decoration: const BoxDecoration(
              color: AppColors.backgroundWhite,
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Column(
              children: [
                const SizedBox(height: 8),
                Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5E7EB),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 4, 4, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: Text(
                            l10n.dialogSetAttendanceDayTitle,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: AppColors.icon),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      l10n.dialogSetAttendanceDayDesc,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
                const Divider(
                  height: 1,
                  thickness: 0.5,
                  color: AppColors.dividerDialog,
                ),
                Expanded(
                  child: ListView.separated(
                    controller: scrollController,
                    padding: const EdgeInsets.only(bottom: 16),
                    itemCount: 28,
                    separatorBuilder: (_, __) => const Divider(
                      height: 1,
                      thickness: 0.5,
                      indent: 16,
                      endIndent: 16,
                      color: AppColors.dividerDialog,
                    ),
                    itemBuilder: (_, index) {
                      final day = index + 1;
                      final isSelected = day == selected;
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 2,
                        ),
                        title: Text(
                          attendanceCycleOptionLabel(l10n, day),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight:
                                isSelected ? FontWeight.w500 : FontWeight.w400,
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.textPrimary,
                          ),
                        ),
                        trailing: isSelected
                            ? const Icon(
                                Icons.check,
                                color: AppColors.primary,
                                size: 22,
                              )
                            : null,
                        onTap: () => Navigator.of(context).pop(day),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}
