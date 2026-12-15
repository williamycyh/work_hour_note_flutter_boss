import 'package:flutter/services.dart';

import '../region/region_factory.dart';
import 'money_format_helper.dart';

/// 金额输入：仅数字；小数位由当前 Region [MoneyFormatPolicy.valueFractionDigits] 限制。
class _DecimalTextInputFormatter extends TextInputFormatter {
  const _DecimalTextInputFormatter({this.maxFractionDigits = 2});

  final int maxFractionDigits;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    if (text.isEmpty) return newValue;
    if (maxFractionDigits <= 0) {
      if (!RegExp(r'^\d*$').hasMatch(text)) return oldValue;
      return newValue;
    }
    if (!RegExp(r'^\d*\.?\d*$').hasMatch(text)) return oldValue;
    final dotIndex = text.indexOf('.');
    if (dotIndex >= 0 && text.length - dotIndex - 1 > maxFractionDigits) {
      return oldValue;
    }
    return newValue;
  }
}

class NumberFormatHelper {
  static MoneyFormatPolicy get _policy =>
      RegionFactory.current.moneyFormatPolicy;

  /// 金额展示（带货币符号，规则由当前 Region 决定）。
  static String formatAmount(double value) =>
      RegionFactory.current.formatMoney(value);

  /// 时薪等费率：带货币符号，保留输入精度（如 270.8），不按展示规则取整。
  static String formatRate(double value) {
    final region = RegionFactory.current;
    return '${region.currencySymbol}${region.formatMoneyForInput(value)}';
  }

  /// 金额数值部分（不含货币符号）。
  static String formatAmountPlain(double value) =>
      RegionFactory.current.formatMoney(value, includeSymbol: false);

  /// 输入框用（无千分位、无符号；小数位跟随当前 Region）。
  static String formatAmountForInput(double value) =>
      MoneyFormatHelper.formatForInput(value, policy: _policy);

  /// 按当前 Region 对金额取整（输入/存储/算薪）。
  static double roundAmount(double value) =>
      MoneyFormatHelper.roundAmount(value, policy: _policy);

  /// 金额输入框失焦/初始展示：保留小数（如时薪 270.83），同时保留千分位。
  static String formatAmountDisplayField(double value) {
    final policy = _policy;
    if (policy.fractionDigits > 0 || policy.valueFractionDigits <= 0) {
      return formatAmountPlain(value);
    }
    return MoneyFormatHelper.format(
      value,
      MoneyFormatPolicy(
        locale: policy.locale,
        currencyCode: policy.currencyCode,
        currencySymbol: policy.currencySymbol,
        fractionDigits: policy.valueFractionDigits,
        valueFractionDigits: policy.valueFractionDigits,
        stripTrailingZeros: true,
      ),
      includeSymbol: false,
    );
  }

  /// 解析输入框/存储中的金额文本（容错千分位、符号；按当前 Region locale 解析分隔符）。
  static double? parseAmountInput(String? text) =>
      MoneyFormatHelper.parseInput(text, policy: _policy);

  /// 金额输入框：纯数字；IDR 等 [valueFractionDigits]=0 时禁止小数点。
  static List<TextInputFormatter> get amountInputFormatters => [
        _DecimalTextInputFormatter(
          maxFractionDigits: _policy.valueFractionDigits,
        ),
      ];

  /// 工时等非金额数字：始终允许最多两位小数。
  static List<TextInputFormatter> get hoursInputFormatters => const [
        _DecimalTextInputFormatter(maxFractionDigits: 2),
      ];

  /// 是否允许金额输入小数（键盘 decimal 开关）。
  static bool get amountAllowsDecimal => _policy.valueFractionDigits > 0;

  /// 将输入规范化为可存储的纯数字字符串（无千分位/符号）。
  static String serializeAmountInput(String? text) {
    if (text == null || text.trim().isEmpty) return '0';
    final parsed = parseAmountInput(text);
    if (parsed == null) return '0';
    return formatAmountForInput(parsed);
  }

  /// 时长（小时）四舍五入到两位小数。
  static double roundHours(double hours) => (hours * 100).round() / 100;

  /// 时长显示：最多两位小数，去掉尾零（25.0→25，25.10→25.1，7.25→7.25）。
  static String formatDisplayHours(double hours) {
    final rounded = roundHours(hours);
    if (rounded == rounded.truncateToDouble()) {
      return '${rounded.toInt()}';
    }
    var s = rounded.toStringAsFixed(2);
    s = s.replaceFirst(RegExp(r'0+$'), '');
    if (s.endsWith('.')) {
      s = s.substring(0, s.length - 1);
    }
    return s;
  }

  /// 分钟 → 时长显示字符串（不含后缀）。
  static String formatDisplayHoursFromMinutes(num minutes) =>
      formatDisplayHours(minutes / 60.0);
}
