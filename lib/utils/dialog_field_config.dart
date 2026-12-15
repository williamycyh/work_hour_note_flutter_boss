import 'package:shared_preferences/shared_preferences.dart';

import 'schedule_store.dart';
import 'work_system_constants.dart';

class DialogFieldConfig {
  static const String showWorkDayType = 'dialog_show_work_day_type';
  static const String showStartEndTime = 'dialog_show_start_end_time';
  static const String showStartTime = 'dialog_show_start_time';
  static const String showEndTime = 'dialog_show_end_time';
  static const String showDuration = 'dialog_show_duration';
  static const String showOvertimeWage = 'dialog_show_overtime_wage';
  static const String showRemark = 'dialog_show_remark';
  static const String showTip = 'dialog_show_tip';
  static const String showShift = 'dialog_show_shift';
  static const String showRequiredHours = 'dialog_show_required_hours';
  static const String showJobName = 'dialog_show_job_name';
  static const String autoPrefillLastRecord = 'dialog_auto_prefill_last_record';

  // ── Typed reads from in-memory config map ──

  static bool? getShowWorkDayType(Map<String, dynamic> c) =>
      c[showWorkDayType] as bool?;
  static bool? getShowStartEndTime(Map<String, dynamic> c) =>
      c[showStartEndTime] as bool?;
  static bool getShowStartTime(Map<String, dynamic> c) =>
      c[showStartTime] as bool? ?? false;
  static bool getShowEndTime(Map<String, dynamic> c) =>
      c[showEndTime] as bool? ?? false;
  static bool? getShowDuration(Map<String, dynamic> c) =>
      c[showDuration] as bool?;
  static bool? getShowOvertimeWage(Map<String, dynamic> c) =>
      c[showOvertimeWage] as bool?;
  static bool? getShowRemark(Map<String, dynamic> c) =>
      c[showRemark] as bool?;
  static bool? getShowTip(Map<String, dynamic> c) => c[showTip] as bool?;
  static bool? getShowShift(Map<String, dynamic> c) =>
      c[showShift] as bool?;
  static bool getShowRequiredHours(Map<String, dynamic> c) =>
      c[showRequiredHours] as bool? ?? false;
  static bool? getShowJobName(Map<String, dynamic> c) =>
      c[showJobName] as bool?;
  static bool getAutoPrefillLastRecord(Map<String, dynamic> c) =>
      c[autoPrefillLastRecord] as bool? ?? false;

  // ── Persistence: load ──

  static Future<Map<String, dynamic>> load() async {
    final prefs = await SharedPreferences.getInstance();
    // 还没手动设过，排班管理里排了班，就把「选择排班」写成打开。
    if (prefs.getBool(showShift) == null &&
        (await ScheduleStore.load()).hasRule) {
      await prefs.setBool(showShift, true);
    }
    return {
      showWorkDayType: prefs.getBool(showWorkDayType),
      showStartEndTime: prefs.getBool(showStartEndTime),
      showStartTime: prefs.getBool(showStartTime) ?? false,
      showEndTime: prefs.getBool(showEndTime) ?? false,
      showDuration: prefs.getBool(showDuration),
      showOvertimeWage: prefs.getBool(showOvertimeWage),
      showRemark: prefs.getBool(showRemark),
      showTip: prefs.getBool(showTip),
      showShift: prefs.getBool(showShift),
      showRequiredHours: prefs.getBool(showRequiredHours) ?? false,
      showJobName: prefs.getBool(showJobName),
      autoPrefillLastRecord: prefs.getBool(autoPrefillLastRecord) ?? false,
    };
  }

  // ── Persistence: save ──

  static Future<void> saveShowWorkDayType(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(showWorkDayType, value);
  }

  static Future<void> saveShowStartEndTime(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(showStartEndTime, value);
  }

  static Future<void> saveShowDuration(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(showDuration, value);
  }

  static Future<void> saveShowOvertimeWage(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(showOvertimeWage, value);
  }

  static Future<void> saveShowRemark(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(showRemark, value);
  }

  static Future<void> saveShowTip(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(showTip, value);
  }

  static Future<void> saveShowShift(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(showShift, value);
  }

  static Future<void> saveShowRequiredHours(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(showRequiredHours, value);
  }

  static Future<void> saveShowJobName(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(showJobName, value);
  }

  static Future<void> saveAutoPrefillLastRecord(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(autoPrefillLastRecord, value);
  }

  /// 切换国家后：按新区工时制度重写「跟地区相关」的弹窗默认项。
  ///
  /// 目前仅 [showWorkDayType]、[showTip] 因地区而异；其余用户自订开关不覆盖。
  static Future<void> applyRegionDefaultsOnCountryChange({
    required int workSystemType,
    required bool defaultShowWorkDayType,
    required bool defaultShowTip,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final isHourly = workSystemType == WorkSystemConstants.hourlyWage;
    await prefs.setBool(showWorkDayType, defaultShowWorkDayType);
    await prefs.setBool(
      showTip,
      isHourly ? defaultShowTip : false,
    );
  }

  DialogFieldConfig._();
}
