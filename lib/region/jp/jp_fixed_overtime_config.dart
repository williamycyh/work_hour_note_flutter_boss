import 'package:shared_preferences/shared_preferences.dart';

/// 日本「固定残業」：月給に含まれる固定残業代・時間。
class JpFixedOvertimeConfig {
  static const String _keyEnabled = 'jp_fixed_overtime_enabled';
  static const String _keyPayAmount = 'jp_fixed_overtime_pay';
  static const String _keyHours = 'jp_fixed_overtime_hours';

  final bool enabled;
  final double payAmount;
  final double hours;

  const JpFixedOvertimeConfig({
    this.enabled = false,
    this.payAmount = 0,
    this.hours = 0,
  });

  bool get isActive => enabled && hours > 0;

  static Future<JpFixedOvertimeConfig> load() async {
    final prefs = await SharedPreferences.getInstance();
    return JpFixedOvertimeConfig(
      enabled: prefs.getBool(_keyEnabled) ?? false,
      payAmount: prefs.getDouble(_keyPayAmount) ?? 0,
      hours: prefs.getDouble(_keyHours) ?? 0,
    );
  }

  static Future<void> save({
    required bool enabled,
    required double payAmount,
    required double hours,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyEnabled, enabled);
    await prefs.setDouble(_keyPayAmount, payAmount);
    await prefs.setDouble(_keyHours, hours);
  }

  /// 离开日本地区时清除 prefs。
  static Future<void> clearPersisted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyEnabled);
    await prefs.remove(_keyPayAmount);
    await prefs.remove(_keyHours);
  }
}
