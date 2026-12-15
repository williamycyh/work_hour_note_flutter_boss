import 'package:flutter/material.dart';

/// 全局 Navigator，供无 [BuildContext] 的横切逻辑（如评分引导）展示弹窗。
final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();
