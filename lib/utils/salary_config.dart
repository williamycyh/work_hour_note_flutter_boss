import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../db/database_helper.dart';
import '../models/work_record.dart';
import '../region/region_factory.dart';
import 'money_format_helper.dart';
import 'pay_period_config.dart';
import 'overtime_period_resolver.dart';
import 'salary_history_helper.dart';
import 'work_hours_helper.dart';

class SalaryConfig {
  static const String companyName = 'salary_company_name';
  static const String monthlySalary = 'salary_monthly_salary';
  static const String hourlySalary = 'salary_hourly_salary';
  static const String salaryEffectiveFrom = 'salary_effective_from';

  /// 当前月薪「工作」身份；换工作会换成新 id，改名／调薪不变。
  static const String monthlyJobId = 'salary_monthly_job_id';
  static const String _monthlyJobIdBackfilledKey =
      'salary_monthly_job_id_backfilled_v1';
  static const String attendanceDay = 'salary_attendance_day';
  static const String payPeriodType = 'pay_period_type';
  static const String payPeriodWeekStart = 'pay_period_week_start';
  static const String payPeriodBiweeklyAnchor = 'pay_period_biweekly_anchor';
  static const String overtimePayPeriodSplit = 'overtime_pay_period_split';
  static const String overtimePayPeriodStartDay =
      'overtime_pay_period_start_day';
  static const String overtimePayPeriodWeekStart =
      'overtime_pay_period_week_start';
  static const String overtimePayPeriodBiweeklyAnchor =
      'overtime_pay_period_biweekly_anchor';
  static const String overtimePeriodMode = 'overtime_period_mode';
  static const String weekdayTypeMap = 'salary_weekday_type_map';
  static const String monthlyStandardHours = 'salary_monthly_standard_hours';
  static const String monthlyStandardHoursByMonth =
      'salary_monthly_standard_hours_by_month';

  static const double defaultMonthlyStandardHours = 168.0;

  // ── Typed reads from in-memory config map ──

  /// 当前公司名（与薪资设定页一致）。
  static String getCompanyName(Map<String, dynamic> config) =>
      (config[companyName] ?? '').toString().trim();

  /// 当前月薪工作 id（prefs）；空表示尚未在薪资设定保存过（不自动生成）。
  static String getMonthlyJobId(Map<String, dynamic> config) =>
      (config[monthlyJobId] ?? '').toString().trim();

  /// 当前月薪工作 id（不发 id、不回填）。
  ///
  /// prefs 为空（换机／重装）时沿用云端同步回来的履历里最近一份工作的 id。
  static Future<String> loadMonthlyJobId() async {
    final prefs = await SharedPreferences.getInstance();
    final id = (prefs.getString(monthlyJobId) ?? '').trim();
    if (id.isNotEmpty) return id;
    return DatabaseHelper.instance.getLatestMonthlyJobIdInHistory();
  }

  static double getMonthlySalary(Map<String, dynamic> config) =>
      MoneyFormatHelper.parseInput(
        config[monthlySalary]?.toString(),
        policy: RegionFactory.current.moneyFormatPolicy,
      ) ??
      0.0;

  /// 结算周期内的基本給：优先用工时记录里保存的 `monthly_salary` 快照，
  /// 避免改当前设置后把历史月份一并改掉。
  ///
  /// 规则：取周期内非 0 快照的众数；并列时取首次出现日期更早的那个。
  /// 若记录都没有有效快照，再回退到当前 [config]。
  static double resolveMonthlySalaryForRecords(
    Iterable<WorkRecord> records,
    Map<String, dynamic> config,
  ) {
    final counts = <String, int>{};
    final values = <String, double>{};
    final earliest = <String, DateTime>{};

    for (final r in records) {
      final v = r.monthlySalary;
      if (v == null || v <= 0) continue;
      final key = v.toStringAsFixed(2);
      counts[key] = (counts[key] ?? 0) + 1;
      values[key] = v;
      final day = DateTime(r.date.year, r.date.month, r.date.day);
      final prev = earliest[key];
      if (prev == null || day.isBefore(prev)) {
        earliest[key] = day;
      }
    }

    if (counts.isEmpty) return getMonthlySalary(config);

    String? bestKey;
    for (final entry in counts.entries) {
      if (bestKey == null) {
        bestKey = entry.key;
        continue;
      }
      final bestCount = counts[bestKey]!;
      if (entry.value > bestCount) {
        bestKey = entry.key;
      } else if (entry.value == bestCount &&
          earliest[entry.key]!.isBefore(earliest[bestKey]!)) {
        bestKey = entry.key;
      }
    }
    return values[bestKey]!;
  }

  /// 结算周期基本給：优先 `salary_history`（周期末日生效额），
  /// 再回退记录快照众数 / 当前设置。
  static Future<double> resolveMonthlySalaryForCycle({
    required DateTime asOf,
    required Iterable<WorkRecord> records,
    required Map<String, dynamic> config,
  }) async {
    final fromHistory = await SalaryHistoryHelper.monthlySalaryAsOf(asOf);
    if (fromHistory != null && fromHistory > 0) return fromHistory;
    return resolveMonthlySalaryForRecords(records, config);
  }

  static double getHourlySalary(Map<String, dynamic> config) =>
      MoneyFormatHelper.parseInput(
        config[hourlySalary]?.toString(),
        policy: RegionFactory.current.moneyFormatPolicy,
      ) ??
      0.0;

  /// 设置页上次保存的生效日；无则今天。
  /// 与 [SalaryHistoryHelper.loadCurrentMonthlyJobFromSettings] 同源。
  static DateTime getEffectiveFrom(Map<String, dynamic> config) {
    final raw = (config[salaryEffectiveFrom] ?? '').toString().trim();
    if (raw.isNotEmpty) {
      final parts = raw.split('-');
      if (parts.length == 3) {
        final y = int.tryParse(parts[0]);
        final m = int.tryParse(parts[1]);
        final d = int.tryParse(parts[2]);
        if (y != null && m != null && d != null) {
          return DateTime(y, m, d);
        }
      }
    }
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  static Future<DateTime> loadEffectiveFrom() async {
    final config = await load();
    return getEffectiveFrom(config);
  }

  static Future<void> saveEffectiveFrom(DateTime date) async {
    final prefs = await SharedPreferences.getInstance();
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    await prefs.setString(salaryEffectiveFrom, '$y-$m-$d');
  }

  static int getAttendanceDay(Map<String, dynamic> config) {
    final day = int.tryParse(config[attendanceDay]?.toString() ?? '1') ?? 1;
    return day.clamp(1, 28);
  }

  static PayPeriodType getPayPeriodType(Map<String, dynamic> config) {
    final raw = config[payPeriodType]?.toString();
    if (raw == null || raw.isEmpty) return PayPeriodType.monthly;
    for (final type in PayPeriodType.values) {
      if (type.name == raw) return type;
    }
    return PayPeriodType.monthly;
  }

  static int getPayPeriodWeekStart(Map<String, dynamic> config) {
    final raw = config[payPeriodWeekStart];
    if (raw is int) {
      return raw.clamp(DateTime.monday, DateTime.sunday);
    }
    final parsed = int.tryParse(raw?.toString() ?? '');
    if (parsed != null &&
        parsed >= DateTime.monday &&
        parsed <= DateTime.sunday) {
      return parsed;
    }
    return DateTime.monday;
  }

  /// 是否已在设置中保存过「周起始日」（区别于默认 fallback）。
  static bool hasSavedPayPeriodWeekStart(Map<String, dynamic> config) {
    return config[payPeriodWeekStart] != null;
  }

  static bool getOvertimePayPeriodSplit(Map<String, dynamic> config) =>
      getOvertimePeriodMode(config) != OvertimePeriodMode.same;

  static OvertimePeriodMode getOvertimePeriodMode(Map<String, dynamic> config) {
    final raw = config[overtimePeriodMode]?.toString();
    if (raw != null && raw.isNotEmpty) {
      if (raw == 'customMonthly') return OvertimePeriodMode.custom;
      for (final mode in OvertimePeriodMode.values) {
        if (mode.name == raw) return mode;
      }
    }
    if (config[overtimePayPeriodSplit] == true) {
      return OvertimePeriodMode.custom;
    }
    return OvertimePeriodMode.same;
  }

  static int getOvertimePayPeriodStartDay(Map<String, dynamic> config) =>
      getOvertimeCustomMonthlyStartDay(config);

  static int getOvertimeCustomMonthlyStartDay(Map<String, dynamic> config) {
    final day =
        int.tryParse(config[overtimePayPeriodStartDay]?.toString() ?? '26') ??
            26;
    return day.clamp(1, 28);
  }

  static int getOvertimePayPeriodWeekStart(Map<String, dynamic> config) {
    final raw = config[overtimePayPeriodWeekStart];
    if (raw is int) {
      return raw.clamp(DateTime.monday, DateTime.sunday);
    }
    final parsed = int.tryParse(raw?.toString() ?? '');
    if (parsed != null &&
        parsed >= DateTime.monday &&
        parsed <= DateTime.sunday) {
      return parsed;
    }
    return getPayPeriodWeekStart(config);
  }

  static DateTime? getOvertimePayPeriodBiweeklyAnchor(
    Map<String, dynamic> config,
  ) {
    final ot = _parseStoredDate(config[overtimePayPeriodBiweeklyAnchor]);
    if (ot != null) return ot;
    return getPayPeriodBiweeklyAnchor(config);
  }

  static DateTime? getPayPeriodBiweeklyAnchor(Map<String, dynamic> config) {
    return _parseStoredDate(config[payPeriodBiweeklyAnchor]);
  }

  static DateTime? _parseStoredDate(Object? raw) {
    final value = raw?.toString();
    if (value == null || value.isEmpty) return null;
    final parts = value.split('-');
    if (parts.length != 3) return null;
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final day = int.tryParse(parts[2]);
    if (year == null || month == null || day == null) return null;
    return DateTime(year, month, day);
  }

  static Map<int, int> getWeekdayTypeMap(
          Map<String, dynamic> config, Map<int, int> defaultMap) =>
      (config[weekdayTypeMap] as Map?)
          ?.map((k, v) => MapEntry(k as int, v as int)) ??
      defaultMap;

  static double getMonthlyStandardHours(Map<String, dynamic> config) =>
      double.tryParse(config[monthlyStandardHours]?.toString() ?? '') ??
      defaultMonthlyStandardHours;

  static String monthKey(int year, int month) => '$year-$month';

  static Map<String, double> parseMonthlyStandardHoursMap(
      Map<String, dynamic> config) {
    final raw = config[monthlyStandardHoursByMonth];
    if (raw is Map) {
      return raw.map(
        (k, v) => MapEntry(k.toString(), (v as num).toDouble()),
      );
    }
    return {};
  }

  static double getMonthlyStandardHoursForMonth(
    Map<String, dynamic> config,
    int year,
    int month,
  ) {
    final map = parseMonthlyStandardHoursMap(config);
    final key = monthKey(year, month);
    if (map.containsKey(key)) {
      return map[key]!;
    }
    return WorkHoursHelper.calculateDefaultMonthlyStandardHours(year, month);
  }

  /// 是否已手动保存该月的规定工时
  static bool hasCustomMonthlyStandardHoursForMonth(
    Map<String, dynamic> config,
    int year,
    int month,
  ) {
    return parseMonthlyStandardHoursMap(config)
        .containsKey(monthKey(year, month));
  }

  // ── Persistence: load ──

  static Future<Map<String, dynamic>> load() async {
    final prefs = await SharedPreferences.getInstance();
    return <String, dynamic>{
      companyName: prefs.getString(companyName) ?? '',
      monthlySalary: prefs.getString(monthlySalary) ?? '0',
      hourlySalary: prefs.getString(hourlySalary) ?? '0',
      salaryEffectiveFrom: prefs.getString(salaryEffectiveFrom) ?? '',
      monthlyJobId: prefs.getString(monthlyJobId) ?? '',
      attendanceDay: prefs.getInt(attendanceDay) ?? 1,
      payPeriodType: prefs.getString(payPeriodType),
      payPeriodWeekStart: prefs.getInt(payPeriodWeekStart),
      payPeriodBiweeklyAnchor: prefs.getString(payPeriodBiweeklyAnchor),
      overtimePayPeriodSplit: prefs.getBool(overtimePayPeriodSplit),
      overtimePayPeriodStartDay: prefs.getInt(overtimePayPeriodStartDay) ?? 26,
      overtimePayPeriodWeekStart: prefs.getInt(overtimePayPeriodWeekStart),
      overtimePayPeriodBiweeklyAnchor:
          prefs.getString(overtimePayPeriodBiweeklyAnchor),
      overtimePeriodMode: () {
        final stored = prefs.getString(overtimePeriodMode);
        if (stored != null && stored.isNotEmpty) return stored;
        if (prefs.getBool(overtimePayPeriodSplit) ?? false) {
          return OvertimePeriodMode.custom.name;
        }
        return OvertimePeriodMode.same.name;
      }(),
      weekdayTypeMap: () {
        final jsonStr = prefs.getString(weekdayTypeMap);
        if (jsonStr == null) return RegionFactory.current.defaultWeekdayTypeMap;
        final decoded = jsonDecode(jsonStr) as Map<String, dynamic>;
        return decoded.map((k, v) => MapEntry(int.parse(k), v as int));
      }(),
      monthlyStandardHours: prefs.getDouble(monthlyStandardHours)?.toString() ??
          defaultMonthlyStandardHours.toString(),
      monthlyStandardHoursByMonth: () {
        final jsonStr = prefs.getString(monthlyStandardHoursByMonth);
        if (jsonStr == null || jsonStr.isEmpty) return <String, double>{};
        final decoded = jsonDecode(jsonStr) as Map<String, dynamic>;
        return decoded.map(
          (k, v) => MapEntry(k.toString(), (v as num).toDouble()),
        );
      }(),
    };
  }

  // ── Persistence: save ──

  static Future<void> saveCompanyName(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(companyName, value);
  }

  static Future<void> saveMonthlyJobId(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(monthlyJobId, value.trim());
  }

  /// 普通薪资保存：确保有工作 id，并给无 id 的老月薪履历补 id（只跑一次）。
  ///
  /// 仅在设定页保存时调用；首页只读 [loadMonthlyJobId]，不自动发 id。
  static Future<String> ensureMonthlyJobIdOnSave() async {
    final prefs = await SharedPreferences.getInstance();
    var id = await loadMonthlyJobId();
    if (id.isEmpty) id = const Uuid().v4();
    await prefs.setString(monthlyJobId, id);
    if (prefs.getBool(_monthlyJobIdBackfilledKey) != true) {
      final entries = await DatabaseHelper.instance.getSalaryHistoryEntries(
        monthlyOnly: true,
      );
      await DatabaseHelper.instance.setSalaryHistoryJobIds(
        SalaryHistoryHelper.legacyMonthlyJobIds(
          entries: entries,
          currentJobId: id,
        ),
      );
      await prefs.setBool(_monthlyJobIdBackfilledKey, true);
    }
    return id;
  }

  /// 「换工作」保存：发新 id，老履历不归到新工作。
  ///
  /// 若从未回填过，先 [ensureMonthlyJobIdOnSave]（老履历挂旧 id），再换成新 id。
  static Future<String> beginNewMonthlyJob() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_monthlyJobIdBackfilledKey) != true) {
      await ensureMonthlyJobIdOnSave();
    }
    final id = const Uuid().v4();
    await saveMonthlyJobId(id);
    return id;
  }

  /// 是否已有可「换工作」的现有设定（有公司名或月薪）。
  static Future<bool> hasExistingMonthlyJobSetup() async {
    final config = await load();
    if (getCompanyName(config).isNotEmpty) return true;
    if (getMonthlySalary(config) > 0) return true;
    return getMonthlyJobId(config).isNotEmpty;
  }

  static Future<bool> saveMonthlySalary(String value) async {
    final prefs = await SharedPreferences.getInstance();
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      await prefs.setString(monthlySalary, '');
      return true;
    }
    final parsed = MoneyFormatHelper.parseInput(
      trimmed,
      policy: RegionFactory.current.moneyFormatPolicy,
    );
    if (parsed == null) return false;
    await prefs.setString(
      monthlySalary,
      RegionFactory.current.formatMoneyForInput(parsed),
    );
    return true;
  }

  static Future<bool> saveHourlySalary(String value) async {
    final prefs = await SharedPreferences.getInstance();
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      await prefs.setString(hourlySalary, '');
      return true;
    }
    final parsed = MoneyFormatHelper.parseInput(
      trimmed,
      policy: RegionFactory.current.moneyFormatPolicy,
    );
    if (parsed == null) return false;
    await prefs.setString(
      hourlySalary,
      RegionFactory.current.formatMoneyForInput(parsed),
    );
    return true;
  }

  static Future<void> saveAttendanceDay(int day) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(attendanceDay, day.clamp(1, 28));
  }

  static Future<void> savePayPeriodType(PayPeriodType type) async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(payPeriodType);
    PayPeriodType previous = PayPeriodType.monthly;
    if (stored != null && stored.isNotEmpty) {
      for (final t in PayPeriodType.values) {
        if (t.name == stored) {
          previous = t;
          break;
        }
      }
    }
    await prefs.setString(payPeriodType, type.name);
    if (previous != type) {
      await saveOvertimePeriodMode(OvertimePeriodMode.same);
    }
  }

  static Future<void> savePayPeriodWeekStart(int weekday) async {
    final prefs = await SharedPreferences.getInstance();
    final clamped = weekday.clamp(DateTime.monday, DateTime.sunday);
    await prefs.setInt(payPeriodWeekStart, clamped);
  }

  static Future<void> savePayPeriodBiweeklyAnchor(DateTime date) async {
    final prefs = await SharedPreferences.getInstance();
    final value =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    await prefs.setString(payPeriodBiweeklyAnchor, value);
  }

  static Future<void> saveOvertimePeriodMode(OvertimePeriodMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(overtimePeriodMode, mode.name);
    await prefs.setBool(
      overtimePayPeriodSplit,
      mode != OvertimePeriodMode.same,
    );
  }

  static Future<void> saveOvertimePayPeriodSplit(bool enabled) async {
    await saveOvertimePeriodMode(
      enabled ? OvertimePeriodMode.custom : OvertimePeriodMode.same,
    );
  }

  static Future<void> saveOvertimePayPeriodStartDay(int day) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(overtimePayPeriodStartDay, day.clamp(1, 28));
  }

  static Future<void> saveOvertimePayPeriodWeekStart(int weekday) async {
    final prefs = await SharedPreferences.getInstance();
    final clamped = weekday.clamp(DateTime.monday, DateTime.sunday);
    await prefs.setInt(overtimePayPeriodWeekStart, clamped);
  }

  static Future<void> saveOvertimePayPeriodBiweeklyAnchor(DateTime date) async {
    final prefs = await SharedPreferences.getInstance();
    final value =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    await prefs.setString(overtimePayPeriodBiweeklyAnchor, value);
  }

  static Future<void> saveWeekdayTypeMap(Map<int, int> map) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = jsonEncode(map.map((k, v) => MapEntry(k.toString(), v)));
    await prefs.setString(weekdayTypeMap, jsonStr);
  }

  /// 切换国家后：用当前地区 [RegionFactory.current.defaultWeekdayTypeMap] 覆盖旧配置。
  static Future<void> resetWeekdayTypeMapToRegionDefault() async {
    await saveWeekdayTypeMap(RegionFactory.current.defaultWeekdayTypeMap);
  }

  static Future<void> saveMonthlyStandardHours(double hours) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(monthlyStandardHours, hours < 0 ? 0 : hours);
  }

  static Future<void> saveMonthlyStandardHoursForMonth(
    int year,
    int month,
    double hours,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(monthlyStandardHoursByMonth);
    final Map<String, dynamic> map = jsonStr == null || jsonStr.isEmpty
        ? {}
        : Map<String, dynamic>.from(jsonDecode(jsonStr) as Map);
    map[monthKey(year, month)] = hours < 0 ? 0 : hours;
    await prefs.setString(monthlyStandardHoursByMonth, jsonEncode(map));
  }

  static Future<Map<int, double>> loadMonthlyStandardHoursForYear(
    int year,
  ) async {
    final config = await load();
    final result = <int, double>{};
    for (var month = 1; month <= 12; month++) {
      result[month] = getMonthlyStandardHoursForMonth(config, year, month);
    }
    return result;
  }

  SalaryConfig._();
}
