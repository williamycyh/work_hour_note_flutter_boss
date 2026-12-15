import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// App 颜色：文案 / 画布尽量用 Cupertino 语义色，跟着系统亮暗走。
/// 品牌色（primary 等）仍用产品色。
class AppColors {
  AppColors._(); // 私有构造函数，防止实例化

  // ========== 主色调 ==========
  /// 主色调 - 紫色
  static const Color primary = Color(0xFF636AE8);

  /// 旧主色调 - 蓝色（用于兼容旧代码，逐步迁移到 primary）
  static const Color primaryOld = Color(0xFF2196F3);

  /// Pro / 专业版强调色（金色皇冠）
  static const Color proGold = Color(0xFFD4A017);

  // ========== 文本颜色（Cupertino 语义色 = iOS label 系）==========
  /// 主文案 — `UIColor.label`
  static const Color textPrimary = CupertinoColors.label;

  /// 次要文案 — `UIColor.secondaryLabel`
  static const Color textSecondary = CupertinoColors.secondaryLabel;

  /// 辅助文案 — `UIColor.tertiaryLabel`
  static const Color textTertiary = CupertinoColors.tertiaryLabel;

  /// 白色文本
  static const Color textWhite = Colors.white;

  // ========== 背景颜色 ==========
  /// 主背景 / 卡片白底 — `systemBackground`
  static const Color backgroundWhite = CupertinoColors.systemBackground;

  /// 页面画布（首页 / 设置等统一浅灰，白卡片做分层）
  static const Color backgroundLight = Color(0xFFF7F8FA);

  /// 同 [backgroundLight]，兼容旧命名
  static const Color backgroundCanvas = backgroundLight;

  /// 卡片背景 — 分组里的第二层
  static const Color backgroundCard =
      CupertinoColors.secondarySystemGroupedBackground;

  /// 顶部背景色（旧版兼容）
  static const Color backgroundTop = backgroundLight;

  // ========== 边框和分割线 ==========
  /// 边框颜色（偏淡，配浅画布）
  static const Color border = Color(0x1A171A1F);

  /// 分割线颜色
  static const Color divider = Color(0x1A171A1F);

  /// 导航 / 顶底栏分割线（与首页顶栏一致）
  static const Color dividerNav = Color(0xFFE0E0E0);

  /// 弹窗分割线颜色
  static const Color dividerDialog = Color(0x1A171A1F);

  /// 主色浅描边（入口方块等，跟着品牌 tint）
  static Color get borderPrimarySoft =>
      primary.withValues(alpha: 0.16);

  // ========== 按钮颜色 ==========
  /// 主要按钮背景色 - 使用主色调
  static const Color buttonPrimary = primary;
  
  /// 主要按钮文字颜色 - 白色
  static const Color buttonPrimaryText = Colors.white;
  
  /// 次要按钮背景色 - 浅蓝色
  static const Color buttonSecondary = Color(0xFFEDF6FF);
  
  /// 次要按钮文字颜色 - 蓝色
  static const Color buttonSecondaryText = primaryOld;
  
  /// 危险按钮背景色 - 浅红色
  static const Color buttonDanger = Color(0xFFFFEBEE);
  
  /// 危险按钮文字颜色 - 红色
  static const Color buttonDangerText = Color(0xFFE53935);

  // ========== 图标颜色 ==========
  /// 图标颜色
  static const Color icon = CupertinoColors.secondaryLabel;

  /// 图标颜色 - 更弱
  static const Color iconLight = CupertinoColors.tertiaryLabel;

  /// 选中图标颜色 - 使用主色调
  static const Color iconSelected = primary;

  /// 未选中图标颜色
  static const Color iconUnselected = CupertinoColors.secondaryLabel;

  // ========== 特殊用途颜色 ==========
  /// 金额显示颜色 - 使用主色调
  static const Color amount = primary;

  /// 标签选中颜色 - 使用主色调
  static const Color tabSelected = primary;

  /// 标签未选中颜色
  static const Color tabUnselected = CupertinoColors.secondaryLabel;

  /// 日历图标颜色 - 使用主色调
  static const Color calendarIcon = primary;

  /// 浅紫色 - 用于卡片内的标签文字
  static const Color labelLight = Color(0xFFB8BCFF);

  /// 按钮图标颜色 - 蓝色（旧版，逐步迁移）
  static const Color buttonIconOld = primaryOld;

  // ========== 弹窗Item颜色 ==========
  /// 弹窗Item标题颜色 - 左边title
  static const Color dialogItemTitle = textPrimary;

  /// 弹窗Item值颜色 - 右边选择的项目
  static const Color dialogItemValue = textPrimary;
}
