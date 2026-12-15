import 'package:shared_preferences/shared_preferences.dart';

class ClockingConfig {
  static const String selectedJobId = 'selected_job_id';

  static String clockInKey(String dateKey) => 'today_clock_in_$dateKey';
  static String clockOutKey(String dateKey) => 'today_clock_out_$dateKey';
  static String clockInLocationKey(String dateKey) => 'today_clock_in_location_$dateKey';

  static Future<void> saveSelectedJobId(String jobId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(selectedJobId, jobId);
  }

  ClockingConfig._();
}
