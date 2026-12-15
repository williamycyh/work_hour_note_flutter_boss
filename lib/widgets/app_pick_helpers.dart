import 'package:flutter/material.dart';

import '../utils/app_colors.dart';

/// 日期选择器专用：略暖的浅底 + 柔和中间色，避免「死白」和「发冷发闷的灰」。
const Color _kDatePickerSurface = Color(0xFFF4F6FB);
const Color _kDatePickerInk = Color(0xFF3D4350);
const Color _kDatePickerMuted = Color(0xFF7B8194);
const Color _kDatePickerDisabled = Color(0xFFC5CAD6);

/// 时间选择器：圆形表盘底、时/分框默认底（替代系统默认的冷灰 onSurface@12%）
const Color _kTimeDialBackground = Color(0xFFE4E7FA);
const Color _kTimeHourMinuteIdle = Color(0xFFE8EBF7);

ButtonStyle _pickerActionButtonStyle({
  required Color foreground,
  FontWeight fontWeight = FontWeight.w600,
}) {
  return TextButton.styleFrom(
    foregroundColor: foreground,
    minimumSize: const Size(80, 48),
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
    tapTargetSize: MaterialTapTargetSize.padded,
    textStyle: TextStyle(
      fontSize: 16,
      fontWeight: fontWeight,
    ),
  );
}

/// 应用内统一的日期选择（主题紫 + 白底），避免各处 `showDatePicker` 样式不一致。
Future<DateTime?> showAppDatePicker({
  required BuildContext context,
  required DateTime initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
}) {
  return showDatePicker(
    context: context,
    initialDate: initialDate,
    firstDate: firstDate,
    lastDate: lastDate,
    builder: (context, child) {
      final base = Theme.of(context);
      return Theme(
        data: base.copyWith(
          colorScheme: base.colorScheme.copyWith(
            primary: AppColors.primary,
            onPrimary: Colors.white,
            surface: _kDatePickerSurface,
            onSurface: _kDatePickerInk,
            surfaceTint: Colors.transparent,
          ),
          dialogTheme: DialogThemeData(
            backgroundColor: _kDatePickerSurface,
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          datePickerTheme: DatePickerThemeData(
            backgroundColor: _kDatePickerSurface,
            surfaceTintColor: Colors.transparent,
            // 顶部标题区：与 App 主色一致，文字白色
            headerBackgroundColor: AppColors.primary,
            headerForegroundColor: Colors.white,
            headerHeadlineStyle: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w400,
            ),
            headerHelpStyle: const TextStyle(
              color: Color(0xE6FFFFFF),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            // 周标题（柔和蓝灰，避免 #666 那种闷灰）
            weekdayStyle: const TextStyle(
              color: _kDatePickerMuted,
              fontWeight: FontWeight.w500,
              fontSize: 12,
            ),
            // 日期数字
            dayStyle: const TextStyle(
              color: _kDatePickerInk,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            dayForegroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return Colors.white;
              }
              if (states.contains(WidgetState.disabled)) {
                return _kDatePickerDisabled;
              }
              return _kDatePickerInk;
            }),
            dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return AppColors.primary;
              }
              return null;
            }),
            // 今天：主色描边 + 主色字，选中后与白字一致
            todayForegroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return Colors.white;
              }
              return AppColors.primary;
            }),
            todayBackgroundColor:
                WidgetStateProperty.all<Color?>(Colors.transparent),
            todayBorder: BorderSide(
              color: AppColors.primary.withValues(alpha: 0.38),
              width: 1,
            ),
            // 年份选择列表
            yearStyle: const TextStyle(
              color: _kDatePickerInk,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            yearForegroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return Colors.white;
              }
              if (states.contains(WidgetState.disabled)) {
                return _kDatePickerDisabled;
              }
              return _kDatePickerMuted;
            }),
            yearBackgroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return AppColors.primary;
              }
              return null;
            }),
            cancelButtonStyle: _pickerActionButtonStyle(
              foreground: _kDatePickerMuted,
            ),
            confirmButtonStyle: _pickerActionButtonStyle(
              foreground: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        child: child!,
      );
    },
  );
}

/// 应用内统一的时间选择（24 小时制，与界面 HH:mm 展示一致）。
Future<TimeOfDay?> showAppTimePicker({
  required BuildContext context,
  required TimeOfDay initialTime,
  String? helpText,
  String? cancelText,
  String? confirmText,
}) {
  return showTimePicker(
    context: context,
    initialTime: initialTime,
    helpText: helpText,
    cancelText: cancelText,
    confirmText: confirmText,
    builder: (context, child) {
      final base = Theme.of(context);
      // 与应用内 HH:mm 展示一致，避免 12 小时制「上午12点」被存成 00:00 造成误解
      return MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: Theme(
          data: base.copyWith(
            colorScheme: base.colorScheme.copyWith(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: _kDatePickerSurface,
              onSurface: _kDatePickerInk,
              surfaceTint: Colors.transparent,
            ),
            dialogTheme: const DialogThemeData(
              backgroundColor: _kDatePickerSurface,
              surfaceTintColor: Colors.transparent,
            ),
            timePickerTheme: TimePickerThemeData(
              backgroundColor: _kDatePickerSurface,
              // 中间圆盘：浅紫灰，避免默认那种发闷的中灰
              dialBackgroundColor: _kTimeDialBackground,
              dialHandColor: AppColors.primary,
              // 顶部「时 / 分」输入框背景：未选中浅紫灰；选中时主色浅填充
              hourMinuteColor: WidgetStateColor.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return AppColors.primary.withValues(alpha: 0.22);
                }
                return _kTimeHourMinuteIdle;
              }),
              hourMinuteTextColor: AppColors.primary,
              dayPeriodTextColor: AppColors.primary,
              helpTextStyle: const TextStyle(
                color: _kDatePickerMuted,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
              entryModeIconColor: _kDatePickerMuted,
              cancelButtonStyle: _pickerActionButtonStyle(
                foreground: _kDatePickerMuted,
              ),
              confirmButtonStyle: _pickerActionButtonStyle(
                foreground: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          child: child!,
        ),
      );
    },
  );
}
