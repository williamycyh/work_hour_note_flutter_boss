import 'package:flutter/cupertino.dart';

import 'app_colors.dart';

/// 字体层级：字号对齐 iOS HIG 默认档；颜色用 Cupertino 语义色跟系统走。
///
/// iOS 默认 Dynamic Type（Large）：
/// - Body 17 Regular + label
/// - 列表右侧值 17 + secondaryLabel
/// - Subheadline 15
/// - Footnote 13
/// - Headline 17 Semibold
///
/// 全应用不要再用 w700 / w800。
abstract final class AppText {
  /// 正文
  static const FontWeight regular = FontWeight.w400;

  /// 次强调、按钮
  static const FontWeight medium = FontWeight.w500;

  /// 页标题、区块标题、关键数字 —— 全应用最重字重（≈ iOS Semibold）
  static const FontWeight semibold = FontWeight.w600;

  /// 导航栏 / 弹窗标题（≈ Headline；着色栏上再 copyWith 白色）
  static const TextStyle pageTitle = TextStyle(
    fontSize: 17,
    fontWeight: semibold,
    color: AppColors.textPrimary,
    height: 22 / 17,
    letterSpacing: -0.41,
  );

  /// 区块标题
  static const TextStyle sectionTitle = TextStyle(
    fontSize: 17,
    fontWeight: semibold,
    color: AppColors.textPrimary,
    height: 22 / 17,
    letterSpacing: -0.41,
  );

  /// 设置 / 我的等列表主文案（与 App 其它列表统一 16）
  static const TextStyle listTitle = TextStyle(
    fontSize: 16,
    fontWeight: regular,
    color: AppColors.textPrimary,
    height: 21 / 16,
    letterSpacing: -0.31,
  );

  /// 设置列表右侧值
  static const TextStyle listValue = TextStyle(
    fontSize: 16,
    fontWeight: regular,
    color: AppColors.textSecondary,
    height: 21 / 16,
    letterSpacing: -0.31,
  );

  /// 正文（≈ Subheadline）
  static const TextStyle body = TextStyle(
    fontSize: 15,
    fontWeight: regular,
    color: AppColors.textPrimary,
    height: 20 / 15,
    letterSpacing: -0.23,
  );

  /// 次要说明
  static const TextStyle bodySecondary = TextStyle(
    fontSize: 15,
    fontWeight: regular,
    color: AppColors.textSecondary,
    height: 20 / 15,
    letterSpacing: -0.23,
  );

  /// 更弱说明 / 角标（≈ Footnote）
  static const TextStyle caption = TextStyle(
    fontSize: 13,
    fontWeight: regular,
    color: AppColors.textTertiary,
    height: 18 / 13,
    letterSpacing: -0.08,
  );

  /// 薪资/金额强调
  static const TextStyle amount = TextStyle(
    fontSize: 28,
    fontWeight: semibold,
    color: AppColors.textPrimary,
    height: 1.15,
    letterSpacing: -0.4,
  );

  static const TextStyle button = TextStyle(
    fontSize: 17,
    fontWeight: medium,
    height: 22 / 17,
    letterSpacing: -0.41,
  );

  /// 在 Material 树里把语义色解析成当前亮暗下的具体色（可选）。
  static Color resolve(Color color, BuildContext context) =>
      CupertinoDynamicColor.resolve(color, context);
}
