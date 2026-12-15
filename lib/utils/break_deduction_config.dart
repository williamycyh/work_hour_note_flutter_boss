import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'country_provider.dart';

/// 休息扣减模式。
enum BreakDeductionMode {
  none,
  custom,
}

/// 单条规则：工作总时长满 [hours] 小时，扣除 [minutes] 分钟。
class BreakDeductionRule {
  final double hours;
  final int minutes;

  const BreakDeductionRule({
    required this.hours,
    required this.minutes,
  });

  BreakDeductionRule copyWith({double? hours, int? minutes}) =>
      BreakDeductionRule(
        hours: hours ?? this.hours,
        minutes: minutes ?? this.minutes,
      );

  Map<String, dynamic> toJson() => {
        'hours': hours,
        'minutes': minutes,
      };

  static BreakDeductionRule? fromJson(dynamic json) {
    if (json is! Map) return null;
    final h = (json['hours'] as num?)?.toDouble();
    final m = json['minutes'] as num?;
    if (h == null || m == null) return null;
    return BreakDeductionRule(hours: h, minutes: m.toInt());
  }
}

/// 用户可配置的休息扣减（打卡/记工弹窗由上下班推算工时时使用）。
class BreakDeductionConfig {
  BreakDeductionConfig._();

  static const String _keyMode = 'break_deduction_mode';
  static const String _keyRules = 'break_deduction_rules';
  static const String _keyInitialized = 'break_deduction_initialized';

  static const int maxRules = 3;

  static BreakDeductionMode _mode = BreakDeductionMode.custom;
  static List<BreakDeductionRule> _rules = [];
  static bool _loaded = false;

  static BreakDeductionMode get mode => _mode;
  static List<BreakDeductionRule> get rules => List.unmodifiable(_rules);

  /// 各国法定默认（自订模式预填）；香港默认不扣。
  static List<BreakDeductionRule> legalDefaultsFor(AppCountry country) {
    switch (country) {
      case AppCountry.japan:
        return const [
          BreakDeductionRule(hours: 6, minutes: 45),
          BreakDeductionRule(hours: 8, minutes: 60),
        ];
      case AppCountry.thailand:
        return const [
          BreakDeductionRule(hours: 5, minutes: 60),
        ];
      case AppCountry.indonesia:
        return const [
          BreakDeductionRule(hours: 4, minutes: 30),
        ];
      case AppCountry.singapore:
        return const [
          BreakDeductionRule(hours: 6, minutes: 45),
        ];
      case AppCountry.usa:
        return const [
          BreakDeductionRule(hours: 6, minutes: 30),
        ];
      case AppCountry.hongkong:
        return const [];
      case AppCountry.taiwan:
      case AppCountry.korea:
        return const [
          BreakDeductionRule(hours: 4, minutes: 30),
          BreakDeductionRule(hours: 8, minutes: 60),
        ];
    }
  }

  static BreakDeductionMode defaultModeFor(AppCountry country) =>
      country == AppCountry.hongkong
          ? BreakDeductionMode.none
          : BreakDeductionMode.custom;

  static Future<void> ensureLoaded() async {
    if (_loaded) return;
    await _loadFromPrefs();
  }

  /// 老板版：切换员工后丢弃内存缓存，下次 [ensureLoaded] 重新读取该员工的设置。
  static void resetCacheForEmployeeSwitch() {
    _loaded = false;
  }

  @visibleForTesting
  static void resetCacheForTesting() {
    _loaded = false;
    _mode = BreakDeductionMode.custom;
    _rules = [];
  }

  static Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey(_keyInitialized)) {
      await _seedDefaults(prefs);
    }

    final modeStr = prefs.getString(_keyMode);
    _mode = modeStr == 'none'
        ? BreakDeductionMode.none
        : BreakDeductionMode.custom;

    final raw = prefs.getString(_keyRules);
    _rules = _parseRulesJson(raw);
    if (_mode == BreakDeductionMode.custom && _rules.isEmpty) {
      _rules = legalDefaultsFor(CountryProvider.instance.country);
    }
    _loaded = true;
  }

  static Future<void> _seedDefaults(SharedPreferences prefs) async {
    final country = CountryProvider.instance.country;
    final mode = defaultModeFor(country);
    final rules = legalDefaultsFor(country);
    await prefs.setString(
      _keyMode,
      mode == BreakDeductionMode.none ? 'none' : 'custom',
    );
    await prefs.setString(_keyRules, jsonEncode(rules.map((r) => r.toJson()).toList()));
    await prefs.setBool(_keyInitialized, true);
    _mode = mode;
    _rules = List.from(rules);
  }

  static List<BreakDeductionRule> _parseRulesJson(String? raw) {
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      final out = <BreakDeductionRule>[];
      for (final item in list) {
        final rule = BreakDeductionRule.fromJson(item);
        if (rule != null && rule.hours > 0 && rule.minutes >= 0) {
          out.add(rule);
        }
      }
      out.sort((a, b) => a.hours.compareTo(b.hours));
      return out;
    } catch (_) {
      return [];
    }
  }

  /// 按规则计算应扣休息分钟（同步；需先 [ensureLoaded]）。
  static int deductMinutes(int grossWorkMinutes) {
    if (_mode == BreakDeductionMode.none || _rules.isEmpty) return 0;
    var deduct = 0;
    final thresholdMinutes = grossWorkMinutes;
    for (final rule in _rules) {
      if (thresholdMinutes >= (rule.hours * 60).round()) {
        deduct = rule.minutes;
      }
    }
    return deduct;
  }

  static Future<void> save({
    required BreakDeductionMode mode,
    required List<BreakDeductionRule> rules,
  }) async {
    final sorted = List<BreakDeductionRule>.from(rules)
      ..sort((a, b) => a.hours.compareTo(b.hours));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _keyMode,
      mode == BreakDeductionMode.none ? 'none' : 'custom',
    );
    await prefs.setString(
      _keyRules,
      jsonEncode(sorted.map((r) => r.toJson()).toList()),
    );
    await prefs.setBool(_keyInitialized, true);
    _mode = mode;
    _rules = sorted;
    _loaded = true;
  }

  /// 恢复为当前国家法定默认（自订模式）。
  static Future<void> resetToLegalDefaults() async {
    final rules = legalDefaultsFor(CountryProvider.instance.country);
    final mode = defaultModeFor(CountryProvider.instance.country);
    await save(mode: mode, rules: rules);
  }

  /// 供设置页展示摘要。
  static String summaryLabel({
    required String noneLabel,
    required String customLabel,
    required String hoursSuffix,
    required String minutesSuffix,
  }) {
    if (_mode == BreakDeductionMode.none) return noneLabel;
    if (_rules.isEmpty) return customLabel;
    final last = _rules.last;
    final h = _formatHours(last.hours);
    return '$customLabel · $h$hoursSuffix −${last.minutes}$minutesSuffix';
  }

  static String _formatHours(double hours) {
    if (hours == hours.roundToDouble()) return hours.toInt().toString();
    return hours.toString();
  }
}
