import 'package:shared_preferences/shared_preferences.dart';

/// 韩国「고정연장근로수당（포괄임금）」：月薪内约定的固定延长劳动津贴·时间。
class KoFixedOvertimeConfig {
  static const String _keyEnabled = 'ko_fixed_overtime_enabled';
  static const String _keyPayAmount = 'ko_fixed_overtime_pay';
  static const String _keyHours = 'ko_fixed_overtime_hours';

  final bool enabled;
  final double payAmount;
  final double hours;

  const KoFixedOvertimeConfig({
    this.enabled = false,
    this.payAmount = 0,
    this.hours = 0,
  });

  bool get isActive => enabled && hours > 0;

  static Future<KoFixedOvertimeConfig> load() async {
    final prefs = await SharedPreferences.getInstance();
    return KoFixedOvertimeConfig(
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

  static Future<void> clearPersisted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyEnabled);
    await prefs.remove(_keyPayAmount);
    await prefs.remove(_keyHours);
  }
}
