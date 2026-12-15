import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';
import '../../utils/app_theme.dart';

/// Elevated surface used for lists, clock tiles, and summary blocks.
class AppSurfaceCard extends StatelessWidget {
  const AppSurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.radius = AppTheme.radiusMd,
    this.backgroundColor = AppColors.backgroundWhite,
    this.onTap,
    this.shadows = AppTheme.elevationLow,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double radius;
  final Color backgroundColor;
  final VoidCallback? onTap;
  final List<BoxShadow> shadows;

  @override
  Widget build(BuildContext context) {
    final decoration = BoxDecoration(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(radius),
      boxShadow: shadows,
      border: Border.all(color: const Color(0x0A171A1F)),
    );

    final content = Padding(padding: padding, child: child);

    Widget card = DecoratedBox(decoration: decoration, child: content);

    if (onTap != null) {
      card = Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(radius),
          splashColor: AppColors.primary.withValues(alpha: 0.06),
          highlightColor: AppColors.primary.withValues(alpha: 0.03),
          child: card,
        ),
      );
    }

    if (margin != null) {
      card = Padding(padding: margin!, child: card);
    }

    return card;
  }
}
