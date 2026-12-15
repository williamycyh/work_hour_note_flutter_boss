import 'package:intl/intl.dart';

/// 各国金额规则（展示 + 输入/存储取整）。
///
/// 新增国家/地区：在对应 [RegionModule.moneyFormatPolicy] 里配置即可。
/// - [fractionDigits]：仅影响 [MoneyFormatHelper.format] 展示
/// - [valueFractionDigits]：输入框、存值与算薪结果取整（IDR=0；多数国家=2）
class MoneyFormatPolicy {
  /// BCP 47 locale（如 `ja_JP`、`zh_TW`、`de_DE`），驱动千分位与小数点符号。
  final String locale;

  final String currencyCode;
  final String currencySymbol;

  /// 展示用小数位。
  final int fractionDigits;

  /// 输入 / 存储 / 算薪结果小数位。默认 2；印尼卢比等为 0。
  ///
  /// 可与 [fractionDigits] 不同（如 JPY 展示取整，但存值仍可保留小数）。
  final int valueFractionDigits;

  final bool stripTrailingZeros;

  const MoneyFormatPolicy({
    required this.locale,
    required this.currencyCode,
    required this.currencySymbol,
    required this.fractionDigits,
    this.valueFractionDigits = 2,
    this.stripTrailingZeros = false,
  });
}

class MoneyFormatHelper {
  static String format(
    double amount,
    MoneyFormatPolicy policy, {
    bool includeSymbol = true,
  }) {
    final numeric = _formatNumeric(amount, policy);
    if (!includeSymbol) return numeric;
    return '${policy.currencySymbol}$numeric';
  }

  static String _formatNumeric(double amount, MoneyFormatPolicy policy) {
    if (policy.fractionDigits <= 0) {
      return NumberFormat('#,##0', policy.locale).format(amount.round());
    }

    final rounded = (amount * 100).round() / 100;
    if (policy.stripTrailingZeros) {
      return NumberFormat('#,##0.##', policy.locale).format(rounded);
    }
    return NumberFormat('#,##0.00', policy.locale).format(rounded);
  }

  /// 按政策取整金额（输入、存储、算薪共用）。
  static double roundAmount(
    double amount, {
    MoneyFormatPolicy? policy,
  }) {
    final digits = (policy?.valueFractionDigits ?? 2).clamp(0, 6);
    return double.parse(amount.toStringAsFixed(digits));
  }

  /// 输入/存储用：纯数字，无千分位、无符号；小数位由 [policy.valueFractionDigits] 决定。
  static String formatForInput(
    double amount, {
    MoneyFormatPolicy? policy,
  }) {
    final digits = (policy?.valueFractionDigits ?? 2).clamp(0, 6);
    final rounded = roundAmount(amount, policy: policy);
    if (digits <= 0 || rounded == rounded.truncateToDouble()) {
      return '${rounded.toInt()}';
    }
    var s = rounded.toStringAsFixed(digits);
    s = s.replaceFirst(RegExp(r'0+$'), '');
    if (s.endsWith('.')) {
      s = s.substring(0, s.length - 1);
    }
    return s;
  }

  /// 解析金额文本（容错货币符号、空格；若提供 [policy] 则按 locale 解析分隔符）。
  ///
  /// 注意：`id_ID` 等 locale 用 `.` 作千分位（如 `29.086` = 29086）。
  /// 不能把展示态千分位点当成小数点。
  static double? parseInput(String? text, {MoneyFormatPolicy? policy}) {
    if (text == null) return null;
    var s = text.trim();
    if (s.isEmpty) return null;

    s = s.replaceAll('NT\$', '');
    s = s.replaceAll('S\$', '');
    s = s.replaceAll('SGD', '');
    s = s.replaceAll('¥', '');
    s = s.replaceAll('\$', '');
    s = s.replaceAll('￥', '');
    s = s.replaceAll('€', '');
    s = s.replaceAll('£', '');
    s = s.replaceAll('円', '');
    s = s.replaceAll('元', '');
    s = s.replaceAll('Rp', '');
    s = s.replaceAll(' ', '');
    s = s.replaceAll('\u00A0', '');
    s = s.replaceAll('\u3000', '');

    if (policy != null) {
      final symbols = NumberFormat.decimalPattern(policy.locale).symbols;
      final groupSep = symbols.GROUP_SEP;
      final decimalSep = symbols.DECIMAL_SEP;

      // 1) 欧陆式：`18.405,38`（小数点不是 `.`）
      final hasLocaleDecimal = decimalSep.isNotEmpty &&
          decimalSep != '.' &&
          s.contains(decimalSep);
      // 2) 千分位分组：`29.086` / `1.234.567`（id_ID 的点是千分位）
      final looksGrouped = _looksLikeGroupedThousands(s, groupSep);
      // 3) 英美/台湾式：`1,000.50`（逗号千分位 + 点小数）
      final enStyleGroupedDecimal = groupSep.isNotEmpty &&
          groupSep != '.' &&
          s.contains(groupSep) &&
          s.contains('.');

      if (hasLocaleDecimal || looksGrouped || enStyleGroupedDecimal) {
        return _finishParse(
          _normalizeLocaleNumber(s, groupSep, decimalSep),
          policy,
        );
      }
    }

    // 通用存值/输入：`18405.38`、`300000`（点只表示小数）
    if (RegExp(r'^\d+\.?\d*$').hasMatch(s)) {
      return _finishParse(s, policy);
    }

    if (policy != null) {
      final symbols = NumberFormat.decimalPattern(policy.locale).symbols;
      s = _normalizeLocaleNumber(s, symbols.GROUP_SEP, symbols.DECIMAL_SEP);
    } else {
      s = s.replaceAll(',', '');
    }
    return _finishParse(s, policy);
  }

  /// `29.086`、`1.234.567`：分隔后每段恰好 3 位 → 视为千分位，而非小数。
  static bool _looksLikeGroupedThousands(String s, String groupSep) {
    if (groupSep.isEmpty || !s.contains(groupSep)) return false;
    final g = RegExp.escape(groupSep);
    return RegExp('^\\d{1,3}($g\\d{3})+\$').hasMatch(s);
  }

  static String _normalizeLocaleNumber(
    String s,
    String groupSep,
    String decimalSep,
  ) {
    var out = s;
    if (groupSep.isNotEmpty) {
      out = out.replaceAll(groupSep, '');
    }
    if (decimalSep.isNotEmpty && decimalSep != '.') {
      out = out.replaceAll(decimalSep, '.');
    }
    return out;
  }

  static double? _finishParse(String s, MoneyFormatPolicy? policy) {
    if (s.isEmpty) return null;
    final parsed = double.tryParse(s);
    if (parsed == null) return null;
    return policy != null ? roundAmount(parsed, policy: policy) : parsed;
  }
}
