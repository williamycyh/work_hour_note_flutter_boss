import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';

import '../utils/app_colors.dart';

/// 記錄顏色選擇彈窗使用的色盤（唯一來源）。
/// 時薪工作默認色等請引用本列表，勿另建副本。
const List<Color> kRecordColorPickerPalette = <Color>[
  AppColors.primary, // 主題紫
  Color(0xFF5C6BC0), // 靛藍
  Color(0xFF42A5F5), // 藍
  Color(0xFF26C6DA), // 青
  Color(0xFF26A69A), // 青綠
  Color(0xFF66BB6A), // 綠
  Color(0xFF9CCC65), // 黃綠
  Color(0xFFFFB74D), // 橙
  Color(0xFFFF7043), // 橙紅
  Color(0xFFE57373), // 紅
  Color(0xFFAB47BC), // 紫紅
  Color(0xFF7E57C2), // 靛紫
];

/// 统一的记录颜色选择弹窗。
///
/// 返回用户选中的颜色（取消返回 null）。
Future<Color?> showRecordColorPickerDialog(
  BuildContext context, {
  Color? currentColor,
}) {
  const palette = kRecordColorPickerPalette;

  return showDialog<Color>(
    context: context,
    builder: (context) {
      return AlertDialog(
        backgroundColor: AppColors.backgroundWhite,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        insetPadding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        title: Text(
          AppLocalizations.of(context)!.labelSelectColor,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)!.labelRecordColorHint,
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(6, (index) {
                final color = palette[index];
                final isSelected = currentColor == color;
                return GestureDetector(
                  onTap: () => Navigator.of(context).pop(color),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected
                            ? Colors.black.withOpacity(0.3)
                            : Colors.transparent,
                        width: 1.5,
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(6, (i) {
                final index = i + 6;
                final color = palette[index];
                final isSelected = currentColor == color;
                return GestureDetector(
                  onTap: () => Navigator.of(context).pop(color),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected
                            ? Colors.black.withOpacity(0.3)
                            : Colors.transparent,
                        width: 1.5,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      );
    },
  );
}
