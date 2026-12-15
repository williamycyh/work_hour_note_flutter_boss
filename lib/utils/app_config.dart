import 'package:shared_preferences/shared_preferences.dart';

class AppConfig {
  static const String autoBackupEnabled = 'auto_backup_enabled';
  static const String exportSelectedFields = 'export_selected_fields';
  /// 新增记工落袋音效，默认开。
  static const String coinSoundEnabled = 'coin_sound_enabled';
  /// 日历每周起始日，取值 [DateTime.sunday] 或 [DateTime.monday]，默认周日。
  static const String calendarWeekStart = 'calendar_week_start';

  static Future<int> getCalendarWeekStart() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getInt(calendarWeekStart);
    return value == DateTime.monday ? DateTime.monday : DateTime.sunday;
  }

  static Future<void> saveCalendarWeekStart(int weekday) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(
      calendarWeekStart,
      weekday == DateTime.monday ? DateTime.monday : DateTime.sunday,
    );
  }

  static Future<void> saveAutoBackupEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(autoBackupEnabled, value);
  }

  static Future<bool> isCoinSoundEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(coinSoundEnabled) ?? true;
  }

  static Future<void> saveCoinSoundEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(coinSoundEnabled, value);
  }

  static Future<void> saveExportSelectedFields(List<String> fields) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(exportSelectedFields, fields);
  }

  AppConfig._();
}
