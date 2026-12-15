import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import '../utils/app_theme.dart';

/// 首页「今日记录」无数据时的占位展示。
class TodayRecordsEmptyView extends StatelessWidget {
  const TodayRecordsEmptyView({
    super.key,
    required this.title,
    required this.hint,
    this.onTap,
  });

  final String title;
  final String hint;
  final VoidCallback? onTap;

  static final _iconBg = AppColors.primary.withValues(alpha: 0.08);

  @override
  Widget build(BuildContext context) {
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: _iconBg,
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          ),
          child: const Icon(
            Icons.add_circle_outline,
            color: AppColors.primary,
            size: 28,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 14,
            height: 1.35,
            color: AppColors.textPrimary,
            fontWeight: FontWeight.normal,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          hint,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 12,
            height: 1.35,
            color: AppColors.textTertiary,
          ),
        ),
      ],
    );

    final body = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: content,
    );

    if (onTap == null) {
      return body;
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        splashColor: AppColors.primary.withValues(alpha: 0.08),
        highlightColor: AppColors.primary.withValues(alpha: 0.04),
        child: body,
      ),
    );
  }
}
