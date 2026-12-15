import 'package:shared_preferences/shared_preferences.dart';

class OnboardingConfig {
  static const String page1Index = 'onboarding_page1_index';
  static const String page2Index = 'onboarding_page2_index';
  static const String completed = 'onboarding_completed';

  static Future<void> savePage1Index(int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(page1Index, value);
  }

  static Future<void> savePage2Index(int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(page2Index, value);
  }

  static Future<void> saveCompleted(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(completed, value);
  }

  static Future<void> removePage2Index() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(page2Index);
  }

  OnboardingConfig._();
}
