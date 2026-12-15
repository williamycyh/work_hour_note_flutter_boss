import 'package:flutter/material.dart';

/// AppBar 居中：◀ 周期区间 ▶
class PayPeriodAppBarTitle extends StatelessWidget {
  const PayPeriodAppBarTitle({
    super.key,
    required this.cycleText,
    required this.onTapTitle,
    this.navigationEnabled = true,
    this.onPrevious,
    this.onNext,
    this.titleFontWeight = FontWeight.w600,
  });

  final String cycleText;
  final VoidCallback onTapTitle;
  final bool navigationEnabled;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final FontWeight titleFontWeight;

  @override
  Widget build(BuildContext context) {
    final navColor = navigationEnabled ? Colors.white : Colors.white38;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: Icon(Icons.chevron_left, size: 24, color: navColor),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          onPressed: navigationEnabled ? onPrevious : null,
        ),
        Flexible(
          child: GestureDetector(
            onTap: onTapTitle,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                cycleText,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: titleFontWeight,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
        IconButton(
          icon: Icon(Icons.chevron_right, size: 24, color: navColor),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          onPressed: navigationEnabled ? onNext : null,
        ),
      ],
    );
  }
}

/// AppBar 右上角：进入结算周期设置（与首页全局 ⚙️ 区分，用日历区间图标）。
class PayPeriodSettingsAppBarAction extends StatelessWidget {
  const PayPeriodSettingsAppBarAction({
    super.key,
    required this.tooltip,
    required this.onPressed,
  });

  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.date_range_outlined, color: Colors.white),
      tooltip: tooltip,
      onPressed: onPressed,
    );
  }
}
