import 'package:flutter/material.dart';
import 'app_colors.dart';

/// 通用的 Toast 工具类
/// 提供统一的 Toast 显示方法，使用主题色背景
class ToastHelper {
  ToastHelper._(); // 私有构造函数，防止实例化

  /// 从 [context] 向上找 Overlay；若找不到（例如根 [Navigator] 的 context 在 Overlay 之上），
  /// 则退回 [Navigator.overlay]，避免 `Overlay.of` 抛错或返回 null。
  static OverlayState? _resolveOverlayState(BuildContext context) {
    final direct = Overlay.maybeOf(context, rootOverlay: true);
    if (direct != null) return direct;
    final nav = Navigator.maybeOf(context, rootNavigator: true) ??
        Navigator.maybeOf(context);
    final fromNav = nav?.overlay;
    if (fromNav != null) return fromNav;
    return Overlay.maybeOf(context);
  }

  static MediaQueryData _resolveMediaQuery(BuildContext context, OverlayState overlayState) {
    final fromContext = MediaQuery.maybeOf(context);
    if (fromContext != null) return fromContext;
    final fromOverlay = MediaQuery.maybeOf(overlayState.context);
    if (fromOverlay != null) return fromOverlay;
    final views = WidgetsBinding.instance.platformDispatcher.views;
    if (views.isNotEmpty) {
      return MediaQueryData.fromView(views.first);
    }
    return const MediaQueryData();
  }

  /// 显示 Toast 消息（Android 风格）
  ///
  /// [context] BuildContext
  /// [message] 要显示的消息文本
  /// [duration] 显示时长，默认 2 秒
  /// [backgroundColor] 背景颜色，默认使用主题色
  /// [textColor] 文字颜色，默认白色
  static void show(
    BuildContext context,
    String message, {
    Duration duration = const Duration(seconds: 2),
    Color? backgroundColor,
    Color? textColor,
  }) {
    final textStyle = TextStyle(
      color: textColor ?? AppColors.textWhite,
      fontSize: 14,
      fontWeight: FontWeight.normal,
    );

    final overlayState = _resolveOverlayState(context);
    if (overlayState == null) {
      debugPrint('ToastHelper.show: no Overlay available for message: $message');
      return;
    }

    final mq = _resolveMediaQuery(context, overlayState);
    final screenWidth = mq.size.width;
    final maxWidth = screenWidth * 0.8;
    final bottomOffset = mq.viewInsets.bottom + 50;

    final overlayEntry = OverlayEntry(
      builder: (ctx) => Positioned(
        bottom: bottomOffset,
        left: 0,
        right: 0,
        child: Material(
          color: Colors.transparent,
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: maxWidth,
              ),
              child: IntrinsicWidth(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: backgroundColor ?? AppColors.primary,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    message,
                    textAlign: TextAlign.center,
                    style: textStyle,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    overlayState.insert(overlayEntry);

    // 在指定时间后移除 Toast
    Future.delayed(duration, () {
      overlayEntry.remove();
    });
  }

  /// 显示成功 Toast（使用主题色）
  static void showSuccess(
    BuildContext context,
    String message, {
    Duration duration = const Duration(seconds: 2),
  }) {
    show(
      context,
      message,
      duration: duration,
      backgroundColor: AppColors.primary,
    );
  }

  /// 显示错误 Toast
  static void showError(
    BuildContext context,
    String message, {
    Duration duration = const Duration(seconds: 3),
  }) {
    show(
      context,
      message,
      duration: duration,
      backgroundColor: AppColors.buttonDangerText,
    );
  }

  /// 显示警告 Toast
  static void showWarning(
    BuildContext context,
    String message, {
    Duration duration = const Duration(seconds: 2),
  }) {
    show(
      context,
      message,
      duration: duration,
      backgroundColor: Colors.orange,
    );
  }

  /// 显示信息 Toast
  static void showInfo(
    BuildContext context,
    String message, {
    Duration duration = const Duration(seconds: 2),
  }) {
    show(
      context,
      message,
      duration: duration,
      backgroundColor: AppColors.primary,
    );
  }
}
