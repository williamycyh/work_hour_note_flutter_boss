import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_text.dart';

/// 全局主题：颜色 + 圆角/阴影 + 字重层级（最高 semibold，避免黑粗）。
abstract final class AppTheme {
  static const double radiusSm = 10;
  static const double radiusMd = 14;
  static const double radiusLg = 18;
  static const double radiusXl = 22;

  static const List<BoxShadow> elevationLow = [
    BoxShadow(
      color: Color(0x0F171A1F),
      blurRadius: 2,
      offset: Offset(0, 1),
    ),
    BoxShadow(
      color: Color(0x08171A1F),
      blurRadius: 8,
      offset: Offset(0, 2),
    ),
  ];

  static const List<BoxShadow> elevationMid = [
    BoxShadow(
      color: Color(0x14171A1F),
      blurRadius: 4,
      offset: Offset(0, 2),
    ),
    BoxShadow(
      color: Color(0x0C171A1F),
      blurRadius: 16,
      offset: Offset(0, 6),
    ),
  ];

  static ThemeData build() {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.light,
        primary: AppColors.primary,
        surface: AppColors.backgroundWhite,
        onSurface: AppColors.textPrimary,
      ),
      scaffoldBackgroundColor: AppColors.backgroundCanvas,
      canvasColor: AppColors.backgroundCanvas,
      dividerColor: AppColors.divider,
      cupertinoOverrideTheme: const CupertinoThemeData(
        primaryColor: AppColors.primary,
        barBackgroundColor: AppColors.backgroundWhite,
        scaffoldBackgroundColor: AppColors.backgroundCanvas,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
    );

    final text = base.textTheme.apply(
      bodyColor: AppColors.textPrimary,
      displayColor: AppColors.textPrimary,
    );

    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.backgroundWhite,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: AppText.pageTitle,
        iconTheme: IconThemeData(color: AppColors.textPrimary),
      ),
      listTileTheme: const ListTileThemeData(
        titleTextStyle: AppText.listTitle,
        subtitleTextStyle: AppText.bodySecondary,
        iconColor: AppColors.icon,
      ),
      dialogTheme: const DialogThemeData(
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: AppText.semibold,
          color: AppColors.textPrimary,
          height: 1.25,
          letterSpacing: -0.2,
        ),
        contentTextStyle: TextStyle(
          fontSize: 15,
          fontWeight: AppText.regular,
          color: AppColors.textSecondary,
          height: 1.45,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          textStyle: AppText.button,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          textStyle: AppText.button,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          textStyle: AppText.button.copyWith(fontSize: 15),
        ),
      ),
      textTheme: text.copyWith(
        displayLarge: text.displayLarge?.copyWith(fontWeight: AppText.semibold),
        displayMedium:
            text.displayMedium?.copyWith(fontWeight: AppText.semibold),
        displaySmall: text.displaySmall?.copyWith(fontWeight: AppText.semibold),
        headlineLarge:
            text.headlineLarge?.copyWith(fontWeight: AppText.semibold),
        headlineMedium:
            text.headlineMedium?.copyWith(fontWeight: AppText.semibold),
        headlineSmall:
            text.headlineSmall?.copyWith(fontWeight: AppText.medium),
        titleLarge: text.titleLarge?.copyWith(fontWeight: AppText.semibold),
        titleMedium: text.titleMedium?.copyWith(fontWeight: AppText.medium),
        titleSmall: text.titleSmall?.copyWith(fontWeight: AppText.medium),
        bodyLarge: text.bodyLarge?.copyWith(fontWeight: AppText.regular),
        bodyMedium: text.bodyMedium?.copyWith(fontWeight: AppText.regular),
        bodySmall: text.bodySmall?.copyWith(fontWeight: AppText.regular),
        labelLarge: text.labelLarge?.copyWith(fontWeight: AppText.medium),
        labelMedium: text.labelMedium?.copyWith(fontWeight: AppText.medium),
        labelSmall: text.labelSmall?.copyWith(fontWeight: AppText.regular),
      ),
    );
  }
}
