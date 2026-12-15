import 'package:shared_preferences/shared_preferences.dart';

/// 相关设定里「固定班 / 排班」只决定显示哪几行，不改已经填过的上班日和排班。
class WorkPattern {
  static const String prefKey = 'work_pattern_mode';
  static const String fixed = 'fixed';
  static const String roster = 'roster';

  static Future<bool> isRoster() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(prefKey) == roster;
  }

  static Future<void> saveRoster(bool rosterMode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(prefKey, rosterMode ? roster : fixed);
  }
}
