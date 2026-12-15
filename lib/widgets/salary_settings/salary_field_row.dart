import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';
import '../money_amount_text_field.dart';

/// 薪资设置页通用输入行：图标 + 标签 + 输入框。
///
/// 金额行（带 [suffix]）：聚焦时纯数字便于编辑，失焦后按 Region 格式化千分位。
class SalaryFieldRow extends StatelessWidget {
  const SalaryFieldRow({
    super.key,
    required this.icon,
    required this.label,
    required this.controller,
    this.hintText,
    this.suffix,
    this.onChanged,
  });

  final IconData icon;
  final String label;
  final TextEditingController controller;
  final String? hintText;
  final String? suffix;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        final double fieldWidth = maxWidth >= 360 ? 220 : maxWidth * 0.55;
        final isAmountField = suffix != null;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(
                      color: AppColors.backgroundLight,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, size: 18, color: AppColors.primary),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF111827),
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: fieldWidth,
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: isAmountField
                          ? MoneyAmountTextField(
                              controller: controller,
                              onChanged: onChanged,
                              style: const TextStyle(
                                fontSize: 16,
                                color: Color(0xFF111827),
                              ),
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                hintText: hintText,
                                hintStyle: const TextStyle(
                                  color: Color(0xFF9CA3AF),
                                  fontSize: 16,
                                ),
                              ),
                            )
                          : TextField(
                              controller: controller,
                              style: const TextStyle(
                                fontSize: 16,
                                color: Color(0xFF111827),
                              ),
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                hintText: hintText,
                                hintStyle: const TextStyle(
                                  color: Color(0xFF9CA3AF),
                                  fontSize: 16,
                                ),
                              ),
                              keyboardType: TextInputType.text,
                              onChanged: onChanged,
                            ),
                    ),
                    if (suffix != null)
                      Padding(
                        padding: const EdgeInsets.only(right: 16),
                        child: Text(
                          suffix!,
                          style: const TextStyle(
                            color: Color(0xFF585E6A),
                            fontSize: 16,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
