import 'package:flutter/material.dart';

import '../../utils/app_motion.dart';

/// Subtle press feedback for primary actions (clock-in, save, etc.).
class PressableScale extends StatefulWidget {
  const PressableScale({
    super.key,
    required this.child,
    this.onTap,
    this.enabled = true,
    this.scaleDown = 0.97,
  });

  final Widget child;
  final VoidCallback? onTap;
  final bool enabled;
  final double scaleDown;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (!widget.enabled || widget.onTap == null) return;
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final reduce = AppMotion.reduceMotion(context);
    final target =
        widget.enabled && _pressed && !reduce ? widget.scaleDown : 1.0;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.enabled ? (_) => _setPressed(true) : null,
      onTapUp: widget.enabled
          ? (_) {
              _setPressed(false);
              widget.onTap?.call();
            }
          : null,
      onTapCancel: widget.enabled ? () => _setPressed(false) : null,
      child: AnimatedScale(
        scale: target,
        duration: AppMotion.duration(context, AppMotion.micro),
        curve: AppMotion.standard,
        child: widget.child,
      ),
    );
  }
}
