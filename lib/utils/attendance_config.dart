import 'package:shared_preferences/shared_preferences.dart';

class AttendanceConfig {
  static const String clockInReminderEnabled = 'clock_in_reminder_enabled';
  static const String clockOutReminderEnabled = 'clock_out_reminder_enabled';
  static const String clockInReminderTime = 'clock_in_reminder_time';
  static const String clockOutReminderTime = 'clock_out_reminder_time';
  static const String clockInTime = 'clock_in_time';
  static const String clockOutTime = 'clock_out_time';
  static const String autoCalculateDuration = 'auto_calculate_duration';
  static const String requiredHours = 'required_hours';
  static const String lastRefreshDate = 'attendance_reminder_last_refresh_date';
  static const String workHoursReminderEnabled = 'work_hours_reminder_enabled';
  static const String workHoursReminderTime = 'work_hours_reminder_time';
  static const String overtimeByEndTimeEnabled = 'overtime_by_end_time_enabled';
  static const String workScheduleClockIn = 'work_schedule_clock_in';
  static const String workScheduleClockOut = 'work_schedule_clock_out';
  static const String workScheduleConfiguredKey = 'work_schedule_configured';

  // ── Typed reads from in-memory config map ──

  static bool getClockInReminderEnabled(Map<String, dynamic> c) =>
      c[clockInReminderEnabled] as bool? ?? false;
  static bool getClockOutReminderEnabled(Map<String, dynamic> c) =>
      c[clockOutReminderEnabled] as bool? ?? false;
  static int getClockInReminderTime(Map<String, dynamic> c) =>
      c[clockInReminderTime] as int? ?? 5;
  static int getClockOutReminderTime(Map<String, dynamic> c) =>
      c[clockOutReminderTime] as int? ?? 5;
  static String getClockInTime(Map<String, dynamic> c) =>
      c[clockInTime] as String? ?? '09:00';
  static String getClockOutTime(Map<String, dynamic> c) =>
      c[clockOutTime] as String? ?? '18:00';
  static bool getAutoCalculateDuration(Map<String, dynamic> c) =>
      c[autoCalculateDuration] as bool? ?? true;
  static double getRequiredHours(Map<String, dynamic> c) =>
      (c[requiredHours] as num?)?.toDouble() ?? 8.0;
  static String? getLastRefreshDate(Map<String, dynamic> c) =>
      c[lastRefreshDate] as String?;
  static bool getWorkHoursReminderEnabled(Map<String, dynamic> c) =>
      c[workHoursReminderEnabled] as bool? ?? false;
  static String getWorkHoursReminderTime(Map<String, dynamic> c) =>
      c[workHoursReminderTime] as String? ?? '21:00';
  static bool getOvertimeByEndTimeEnabled(Map<String, dynamic> c) =>
      c[overtimeByEndTimeEnabled] as bool? ?? false;
  static String getWorkScheduleClockIn(Map<String, dynamic> c) =>
      getClockInTime(c);
  static String getWorkScheduleClockOut(Map<String, dynamic> c) =>
      getClockOutTime(c);
  static bool getWorkScheduleConfigured(Map<String, dynamic> c) =>
      c[workScheduleConfiguredKey] as bool? ?? false;

  // ── Persistence: load ──

  static Future<Map<String, dynamic>> load() async {
    final prefs = await SharedPreferences.getInstance();

    // Prefer original clock_in_time / clock_out_time; only fall back to legacy
    // work-schedule keys when the original keys were never saved.
    final storedClockIn = prefs.getString(clockInTime);
    final storedClockOut = prefs.getString(clockOutTime);
    final legacyIn = prefs.getString(workScheduleClockIn);
    final legacyOut = prefs.getString(workScheduleClockOut);

    final clockIn = storedClockIn ?? legacyIn ?? '09:00';
    final clockOut = storedClockOut ?? legacyOut ?? '18:00';

    if (storedClockIn == null && legacyIn != null && legacyIn.isNotEmpty) {
      await prefs.setString(clockInTime, clockIn);
    }
    if (storedClockOut == null && legacyOut != null && legacyOut.isNotEmpty) {
      await prefs.setString(clockOutTime, clockOut);
    }

    final configured = storedClockIn != null ||
        storedClockOut != null ||
        (legacyIn != null && legacyIn.isNotEmpty) ||
        (legacyOut != null && legacyOut.isNotEmpty);

    return {
      clockInReminderEnabled: prefs.getBool(clockInReminderEnabled) ?? false,
      clockOutReminderEnabled: prefs.getBool(clockOutReminderEnabled) ?? false,
      clockInReminderTime: prefs.getInt(clockInReminderTime) ?? 5,
      clockOutReminderTime: prefs.getInt(clockOutReminderTime) ?? 5,
      clockInTime: clockIn,
      clockOutTime: clockOut,
      autoCalculateDuration: prefs.getBool(autoCalculateDuration) ?? true,
      requiredHours: prefs.getDouble(requiredHours) ?? 8.0,
      lastRefreshDate: prefs.getString(lastRefreshDate),
      workHoursReminderEnabled:
          prefs.getBool(workHoursReminderEnabled) ?? false,
      workHoursReminderTime:
          prefs.getString(workHoursReminderTime) ?? '21:00',
      overtimeByEndTimeEnabled:
          prefs.getBool(overtimeByEndTimeEnabled) ?? false,
      workScheduleConfiguredKey: configured,
    };
  }

  // ── Persistence: save ──

  static Future<void> saveClockInReminderEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(clockInReminderEnabled, value);
  }

  static Future<void> saveClockOutReminderEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(clockOutReminderEnabled, value);
  }

  static Future<void> saveClockInReminderTime(int minutes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(clockInReminderTime, minutes);
  }

  static Future<void> saveClockOutReminderTime(int minutes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(clockOutReminderTime, minutes);
  }

  static Future<void> saveClockInTime(String time) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(clockInTime, time);
  }

  static Future<void> saveClockOutTime(String time) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(clockOutTime, time);
  }

  static Future<void> saveAutoCalculateDuration(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(autoCalculateDuration, value);
  }

  static Future<void> saveRequiredHours(double hours) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(requiredHours, hours);
  }

  static Future<void> saveLastRefreshDate(String date) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(lastRefreshDate, date);
  }

  static Future<void> saveWorkHoursReminderEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(workHoursReminderEnabled, value);
  }

  static Future<void> saveWorkHoursReminderTime(String time) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(workHoursReminderTime, time);
  }

  static Future<void> saveOvertimeByEndTimeEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(overtimeByEndTimeEnabled, value);
  }

  AttendanceConfig._();
}
