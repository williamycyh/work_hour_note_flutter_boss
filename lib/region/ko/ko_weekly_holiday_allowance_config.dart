import 'package:shared_preferences/shared_preferences.dart';

/// 韩国时薪制「周休津贴（주휴수당）」——按每份时薪工作单独配置。
class KoWeeklyHolidayAllowanceConfig {
  static const String jobKeyEnabled = 'weeklyHolidayEnabled';
  static const String jobKeyWorkDays = 'contractedWorkDaysPerWeek';
  static const String jobKeyHours = 'contractedHoursPerWeek';

  static const String _legacyKeyEnabled = 'ko_weekly_holiday_allowance_enabled';
  static const String _legacyKeyWorkDays = 'ko_weekly_holiday_work_days';
  static const String _legacyKeyHours = 'ko_weekly_holiday_hours_per_week';

  /// 薪资明细自动补贴项类型（用于点击跳转明细页）。
  static const autoAllowanceType = 'ko_weekly_holiday';

  /// 法定最低门槛：每周所定工时必须 ≥ 15 小时才有周休津贴资格。
  static const double minEligibleHoursPerWeek = 15.0;

  final bool enabled;
  final int contractedWorkDaysPerWeek;
  final double contractedHoursPerWeek;

  const KoWeeklyHolidayAllowanceConfig({
    this.enabled = false,
    this.contractedWorkDaysPerWeek = 5,
    this.contractedHoursPerWeek = 40,
  });

  bool get isConfigured =>
      enabled &&
      contractedWorkDaysPerWeek > 0 &&
      contractedHoursPerWeek > 0 &&
      contractedHoursPerWeek >= minEligibleHoursPerWeek;

  /// 周休津贴 =（每周所定工时 ÷ 每周所定工作天数）× 时薪
  double allowanceForHourlyWage(double hourlyWage) {
    if (!isConfigured || hourlyWage <= 0) return 0.0;
    return (contractedHoursPerWeek / contractedWorkDaysPerWeek) * hourlyWage;
  }

  /// 展示用等效时数（每日平均所定工时）。
  double get equivalentHoursPerWeek =>
      contractedWorkDaysPerWeek > 0
          ? contractedHoursPerWeek / contractedWorkDaysPerWeek
          : 0.0;

  static KoWeeklyHolidayAllowanceConfig fromJobMap(Map<String, dynamic> job) {
    return KoWeeklyHolidayAllowanceConfig(
      enabled: job[jobKeyEnabled] == true,
      contractedWorkDaysPerWeek:
          (job[jobKeyWorkDays] as num?)?.toInt().clamp(1, 7) ?? 5,
      contractedHoursPerWeek:
          (job[jobKeyHours] as num?)?.toDouble() ?? 40.0,
    );
  }

  Map<String, dynamic> toJobFields() => {
        jobKeyEnabled: enabled,
        jobKeyWorkDays: contractedWorkDaysPerWeek,
        jobKeyHours: contractedHoursPerWeek,
      };

  static bool anyJobConfigured(Iterable<Map<String, dynamic>> jobs) =>
      jobs.any((job) => fromJobMap(job).isConfigured);

  static int countEnabledJobs(Iterable<Map<String, dynamic>> jobs) =>
      jobs.where((job) => fromJobMap(job).enabled).length;

  /// 旧版全局设置迁移到各时薪工作；缺失字段的工作写入默认值。
  static Future<({List<Map<String, dynamic>> jobs, bool changed})>
      ensureJobFields(List<Map<String, dynamic>> jobs) async {
    if (jobs.isEmpty) return (jobs: jobs, changed: false);

    final legacy = await _loadLegacyGlobal();
    var changed = false;

    for (final job in jobs) {
      if (job.containsKey(jobKeyEnabled)) continue;
      changed = true;
      if (legacy?.enabled == true) {
        job[jobKeyEnabled] = true;
        job[jobKeyWorkDays] = legacy!.contractedWorkDaysPerWeek;
        job[jobKeyHours] = legacy.contractedHoursPerWeek;
      } else {
        job[jobKeyEnabled] = false;
        job[jobKeyWorkDays] = 5;
        job[jobKeyHours] = 40.0;
      }
    }

    if (changed && legacy != null) {
      await clearPersistedLegacy();
    }
    return (jobs: jobs, changed: changed);
  }

  static Future<KoWeeklyHolidayAllowanceConfig?> _loadLegacyGlobal() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey(_legacyKeyEnabled)) return null;
    return KoWeeklyHolidayAllowanceConfig(
      enabled: prefs.getBool(_legacyKeyEnabled) ?? false,
      contractedWorkDaysPerWeek: prefs.getInt(_legacyKeyWorkDays) ?? 5,
      contractedHoursPerWeek: prefs.getDouble(_legacyKeyHours) ?? 40.0,
    );
  }

  static Future<void> clearPersistedLegacy() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_legacyKeyEnabled);
    await prefs.remove(_legacyKeyWorkDays);
    await prefs.remove(_legacyKeyHours);
  }

  /// 离开韩国区时，从时薪工作数据中移除 주휴수당 字段。
  static bool stripFieldsFromJob(Map<String, dynamic> job) {
    var changed = false;
    for (final key in [jobKeyEnabled, jobKeyWorkDays, jobKeyHours]) {
      if (job.remove(key) != null) changed = true;
    }
    return changed;
  }
}
