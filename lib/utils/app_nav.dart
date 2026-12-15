import 'package:flutter/cupertino.dart';

/// 二级页统一推入：Cupertino 侧滑 + 边缘返回手势。
abstract final class AppNav {
  static Future<T?> push<T extends Object?>(
    BuildContext context,
    Widget page, {
    bool rootNavigator = false,
    String? title,
  }) {
    return Navigator.of(context, rootNavigator: rootNavigator).push<T>(
      CupertinoPageRoute<T>(
        builder: (_) => page,
        title: title,
      ),
    );
  }

  static Future<T?> pushBuilder<T extends Object?>(
    BuildContext context,
    WidgetBuilder builder, {
    bool rootNavigator = false,
    String? title,
  }) {
    return Navigator.of(context, rootNavigator: rootNavigator).push<T>(
      CupertinoPageRoute<T>(
        builder: builder,
        title: title,
      ),
    );
  }
}
