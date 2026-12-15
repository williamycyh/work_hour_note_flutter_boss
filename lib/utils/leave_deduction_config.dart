import 'package:shared_preferences/shared_preferences.dart';

class LeaveDeductionConfig {
  static const int modeDirectAmount = 0;
  static const int modePercentage = 1;

  static const String _prefixPersonal = 'leave_personal';
  static const String _prefixSick = 'leave_sick';
  static const String _prefixOther = 'leave_other';

  static String prefixForType(int leaveType) {
    switch (leaveType) {
      case 2:
        return _prefixPersonal;
      case 3:
        return _prefixSick;
      case 4:
        return _prefixOther;
      default:
        // 自建假别（≥100）
        return 'leave_type_$leaveType';
    }
  }

  static String modeKey(String prefix) => '${prefix}_mode';
  static String amountPerHourKey(String prefix) => '${prefix}_amount_per_hour';
  static String multiplierKey(String prefix) => '${prefix}_multiplier';

  static int getMode(Map<String, dynamic> config) =>
      config['mode'] as int? ?? modePercentage;

  static double getAmountPerHour(Map<String, dynamic> config) =>
      (config['amount_per_hour'] as num?)?.toDouble() ?? 0.0;

  static double getMultiplier(Map<String, dynamic> config) =>
      (config['multiplier'] as num?)?.toDouble() ?? 100.0;

  static double calcAmountPerHour(
    Map<String, dynamic> config,
    double hourlySalary,
  ) {
    if (getMode(config) == modeDirectAmount) {
      return getAmountPerHour(config);
    }
    return hourlySalary * (getMultiplier(config) / 100.0);
  }

  static Future<Map<String, dynamic>> load(int leaveType) async {
    final prefs = await SharedPreferences.getInstance();
    final prefix = prefixForType(leaveType);
    return {
      'mode': prefs.getInt(modeKey(prefix)) ?? modePercentage,
      'amount_per_hour': prefs.getDouble(amountPerHourKey(prefix)) ?? 0.0,
      'multiplier': prefs.getDouble(multiplierKey(prefix)) ?? 100.0,
    };
  }

  static Future<void> save(
    int leaveType, {
    required int mode,
    required double amount,
    required double multiplier,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final prefix = prefixForType(leaveType);
    await prefs.setInt(modeKey(prefix), mode);
    await prefs.setDouble(amountPerHourKey(prefix), amount);
    await prefs.setDouble(multiplierKey(prefix), multiplier);
  }

  LeaveDeductionConfig._();
}
