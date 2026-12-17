import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../db/database_helper.dart';
import '../models/work_record.dart';
import '../region/region_factory.dart';
import '../utils/schedule_store.dart';
import '../db/pref_helper.dart';
import '../utils/app_sound.dart';
import '../utils/break_deduction_config.dart';
import '../utils/leave_type_catalog.dart';
import '../utils/money_format_helper.dart';
import '../utils/salary_config.dart';
import '../utils/work_records_cache.dart';
import '../utils/work_system_constants.dart';
import 'boss_company_config.dart';
import 'boss_employee.dart';
import 'boss_employee_store.dart';

/// 老板版：员工列表 + 按员工隔离的数据空间。
///
/// 设计：个人版所有「某个员工自己的」数据都存在 SharedPreferences（薪资、加班倍率、
/// 班次、请假规则……）和本地数据库里，而且都是全局单份。为了完整复用个人版的
/// 全记录模式和加班费计算，这里给每名员工一份独立数据库，并把「员工专属」的
/// prefs 键在切换员工时保存到该员工的快照文件、再载入目标员工的快照。
/// 语言、国家、Pro 内购、评分等「整个 App 共用」的键不参与切换。
class BossWorkspace extends ChangeNotifier {
  BossWorkspace._();
  static final BossWorkspace instance = BossWorkspace._();

  static const String _keyEmployees = 'boss_employees_v1';
  static const String _keyStoreName = 'boss_store_name';
  static const String _keyActiveEmployee = 'boss_active_employee_id';
  static const String storeDatabaseFile = 'boss_store.db';

  /// 整个老板 App 共用、不随员工切换的键（精确匹配）。
  static const Set<String> _globalExactKeys = {
    'app_language',
    'app_language_manually_set',
    'app_country',
    'app_first_launch_ms',
    'coin_sound_enabled',
    'calendar_week_start',
    'auto_backup_enabled',
    'export_selected_fields',
    'auto_prefill_last_record_toast_shown',
    // 提醒是设备级通知，统一按 App 设置
    'clock_in_reminder_enabled',
    'clock_out_reminder_enabled',
    'clock_in_reminder_time',
    'clock_out_reminder_time',
    'work_hours_reminder_enabled',
    'work_hours_reminder_time',
    'attendance_reminder_last_refresh_date',
  };

  /// 整个老板 App 共用的键（前缀匹配）。
  static const List<String> _globalPrefixes = [
    'boss_',
    'onboarding_',
    'rating_dialog_',
    'pro_',
    'ai_',
    'dialog_',
    // 门店共用班次模板（早/中/晚及上下班时间），不按员工隔离。
    'shift_',
  ];

  static bool isGlobalKey(String key) {
    if (_globalExactKeys.contains(key)) return true;
    for (final prefix in _globalPrefixes) {
      if (key.startsWith(prefix)) return true;
    }
    return false;
  }

  List<BossEmployee> _employees = [];
  bool _loaded = false;
  Future<void> _lock = Future.value();

  List<BossEmployee> get employees => List.unmodifiable(_employees);
  List<BossEmployee> get activeEmployees =>
      _employees.where((e) => !e.archived).toList();

  BossEmployee? byId(String id) {
    for (final e in _employees) {
      if (e.id == id) return e;
    }
    return null;
  }

  Future<T> _synchronized<T>(Future<T> Function() action) {
    final completer = Completer<T>();
    _lock = _lock.then((_) async {
      try {
        completer.complete(await action());
      } catch (e, st) {
        completer.completeError(e, st);
      }
    });
    return completer.future;
  }

  Future<void> ensureLoaded() async {
    if (_loaded) return;
    // 旧版名单：SharedPreferences 里的 JSON，只在 employees 表尚未迁移时使用。
    final legacy = <BossEmployee>[];
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyEmployees);
    if (raw != null && raw.isNotEmpty) {
      try {
        final list = jsonDecode(raw) as List;
        legacy.addAll(list
            .map((e) => BossEmployee.fromJson(Map<String, dynamic>.from(e as Map))));
      } catch (e) {
        debugPrint('BossWorkspace: failed to parse employees: $e');
      }
    }
    try {
      _employees = await BossEmployeeStore.load(legacy: legacy);
    } catch (e) {
      // 数据库暂时打不开时退回旧的 prefs 名单，不让名单看起来被清空。
      debugPrint('BossWorkspace: failed to load employees table: $e');
      _employees = legacy;
    }
    _loaded = true;
  }

  Future<void> _saveEmployees() async {
    await BossEmployeeStore.saveAll(_employees);
    // 同步一份到旧的 prefs 键，回退到旧版本时名单仍在。
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _keyEmployees,
      jsonEncode(_employees.map((e) => e.toJson()).toList()),
    );
    notifyListeners();
  }

  Future<String> storeName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyStoreName) ?? '';
  }

  Future<void> setStoreName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyStoreName, name.trim());
    notifyListeners();
  }

  // ─── 员工增删改 ───────────────────────────────────────────────

  Future<BossEmployee> addEmployee({
    required String name,
    String role = '',
    String note = '',
  }) async {
    await ensureLoaded();
    final employee = BossEmployee(
      id: const Uuid().v4(),
      name: name.trim(),
      role: role.trim(),
      note: note.trim(),
    );
    _employees.add(employee);
    await _saveEmployees();
    await _seedEmployeeFromCompanyDefaults(employee.id);
    return employee;
  }

  /// 新员工继承公司计薪制度与加班倍率；底薪在个人版薪资页单独填写。
  Future<void> _seedEmployeeFromCompanyDefaults(String employeeId) async {
    final file = await _snapshotFile(employeeId);
    if (await file.exists()) return;
    final data = await BossCompanyConfig.employeeSeedSnapshot();
    if (data.isEmpty) return;
    final tmp = File('${file.path}.tmp');
    await tmp.writeAsString(jsonEncode(data), flush: true);
    await tmp.rename(file.path);
  }

  Future<void> updateEmployee(BossEmployee employee) async {
    employee.updatedAt = DateTime.now().millisecondsSinceEpoch;
    await _saveEmployees();
  }

  Future<String> generateInviteCode(BossEmployee employee) async {
    var code = BossEmployee.generateInviteCode();
    final used = _employees.map((e) => e.inviteCode).toSet();
    while (used.contains(code)) {
      code = BossEmployee.generateInviteCode();
    }
    employee.inviteCode = code;
    if (employee.bindStatus == BossBindStatus.none) {
      employee.bindStatus = BossBindStatus.invited;
    }
    await updateEmployee(employee);
    return code;
  }

  Future<void> setArchived(BossEmployee employee, bool archived) async {
    employee.archived = archived;
    await updateEmployee(employee);
  }

  /// 删除员工及其全部本地数据（数据库 + 设置快照）。
  Future<void> deleteEmployee(BossEmployee employee) async {
    await _synchronized(() async {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getString(_keyActiveEmployee) == employee.id) {
        await _deactivateLocked();
      }
      _employees.removeWhere((e) => e.id == employee.id);
      await _saveEmployees();
      final file = await _snapshotFile(employee.id);
      if (await file.exists()) await file.delete();
      final dbPath = p.join(await getDatabasesPath(), databaseFileFor(employee.id));
      await deleteDatabase(dbPath);
    });
  }

  static String databaseFileFor(String employeeId) =>
      'boss_employee_$employeeId.db';

  // ─── 员工数据空间切换 ─────────────────────────────────────────

  Future<String?> activeEmployeeId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyActiveEmployee);
  }

  /// 进入某员工的数据空间（之后个人版页面读写的就是这名员工的数据）。
  Future<void> activate(String employeeId) =>
      _synchronized(() => _activateLocked(employeeId));

  /// 正在某个页面 / 弹窗里编辑员工数据的层数。大于 0 时，首页等刷新不会切回门店层级，
  /// 否则（例如录入弹窗打开时 App 进入后台再回来）保存会写进门店数据库。
  int _scopeHolds = 0;

  /// 进入某员工的数据空间，并占用它直到 [endHeldScope]。
  Future<void> beginHeldScope(String employeeId) => _synchronized(() async {
        _scopeHolds++;
        await _activateLocked(employeeId);
      });

  /// 结束一次占用；没有其他占用时回到门店层级。
  Future<void> endHeldScope() => _synchronized(() async {
        if (_scopeHolds > 0) _scopeHolds--;
        if (_scopeHolds == 0) await _deactivateLocked();
      });

  /// 刷新概览前调用：没有页面占用员工空间时才回到门店层级。
  Future<void> deactivateIfIdle() => _synchronized(() async {
        if (_scopeHolds == 0) await _deactivateLocked();
      });

  /// 离开员工空间，回到门店（老板）层级。
  Future<void> deactivate() => _synchronized(_deactivateLocked);

  /// App 启动时调用：回到门店层级，并固定为全记录模式。
  Future<void> initializeForBoss() async {
    await ensureLoaded();
    await deactivate();
    // 老板版不要记工金币音效
    await AppSound.setCoinSoundEnabled(false);
  }

  Future<void> _activateLocked(String employeeId) async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getString(_keyActiveEmployee);
    if (current == employeeId) {
      await _forceFullRecordMode();
      return;
    }
    if (current != null) {
      await _saveSnapshot(current);
    }
    await _clearScopedPrefs(prefs);
    await _loadSnapshot(employeeId);
    await DatabaseHelper.instance.switchDatabaseFile(
      databaseFileFor(employeeId),
    );
    await prefs.setString(_keyActiveEmployee, employeeId);
    await _forceFullRecordMode();
    await _reloadCaches();
  }

  Future<void> _deactivateLocked() async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getString(_keyActiveEmployee);
    if (current != null) {
      await _saveSnapshot(current);
      await _clearScopedPrefs(prefs);
      await prefs.remove(_keyActiveEmployee);
    }
    await DatabaseHelper.instance.switchDatabaseFile(storeDatabaseFile);
    await _reloadCaches();
  }

  /// 套用公司默认工时制度；尚未完成公司设定时仍默认全记录。
  Future<void> _forceFullRecordMode() async {
    final setupDone = await BossCompanyConfig.isSetupDone();
    final type = setupDone
        ? await BossCompanyConfig.resolvedWorkSystemType()
        : WorkSystemConstants.fullTimeRecord;
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getInt('work_system_type') != type) {
      await PrefHelper().setWorkSystemType(type);
    }
  }

  Future<void> _reloadCaches() async {
    WorkRecordsCache.instance.set(const []);
    BreakDeductionConfig.resetCacheForEmployeeSwitch();
    await BreakDeductionConfig.ensureLoaded();
    await LeaveTypeCatalog.reload();
  }

  Future<Directory> _snapshotDir() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'boss_employee_prefs'));
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  Future<File> _snapshotFile(String employeeId) async {
    final dir = await _snapshotDir();
    return File(p.join(dir.path, '$employeeId.json'));
  }

  /// 把当前 prefs 里所有员工专属键保存为快照。
  Future<void> _saveSnapshot(String employeeId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    final data = <String, dynamic>{};
    for (final key in prefs.getKeys()) {
      if (isGlobalKey(key)) continue;
      final value = prefs.get(key);
      if (value is bool) {
        data[key] = {'t': 'b', 'v': value};
      } else if (value is int) {
        data[key] = {'t': 'i', 'v': value};
      } else if (value is double) {
        data[key] = {'t': 'd', 'v': value};
      } else if (value is String) {
        data[key] = {'t': 's', 'v': value};
      } else if (value is List) {
        data[key] = {'t': 'l', 'v': value.map((e) => e.toString()).toList()};
      }
    }
    final file = await _snapshotFile(employeeId);
    final tmp = File('${file.path}.tmp');
    await tmp.writeAsString(jsonEncode(data), flush: true);
    await tmp.rename(file.path);
  }

  Future<void> _clearScopedPrefs(SharedPreferences prefs) async {
    for (final key in prefs.getKeys().toList()) {
      if (!isGlobalKey(key)) {
        await prefs.remove(key);
      }
    }
  }

  Future<void> _loadSnapshot(String employeeId) async {
    final file = await _snapshotFile(employeeId);
    if (!await file.exists()) return;
    final prefs = await SharedPreferences.getInstance();
    try {
      final data = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      for (final entry in data.entries) {
        if (isGlobalKey(entry.key)) continue;
        final item = Map<String, dynamic>.from(entry.value as Map);
        final v = item['v'];
        switch (item['t']) {
          case 'b':
            await prefs.setBool(entry.key, v as bool);
            break;
          case 'i':
            await prefs.setInt(entry.key, (v as num).toInt());
            break;
          case 'd':
            await prefs.setDouble(entry.key, (v as num).toDouble());
            break;
          case 's':
            await prefs.setString(entry.key, v as String);
            break;
          case 'l':
            await prefs.setStringList(
              entry.key,
              (v as List).map((e) => e.toString()).toList(),
            );
            break;
        }
      }
    } catch (e) {
      debugPrint('BossWorkspace: failed to load snapshot $employeeId: $e');
    }
  }

  // ─── 门店汇总 ─────────────────────────────────────────────────

  /// 读取某员工在 [start, end]（含）内的出勤汇总，不按制度过滤，不切换当前空间。
  Future<BossEmployeePeriodStats> statsFor(
    BossEmployee employee,
    DateTime start,
    DateTime end,
  ) async {
    return _synchronized(() async {
      final prefs = await SharedPreferences.getInstance();
      final active = prefs.getString(_keyActiveEmployee);
      if (active != null && active != employee.id) {
        await _saveSnapshot(active);
      }
      final path = p.join(
        await getDatabasesPath(),
        databaseFileFor(employee.id),
      );
      if (!await databaseExists(path)) {
        return _statsFromSalarySnapshot(employee, const []);
      }
      final db = await openDatabase(path, readOnly: true);
      try {
        final rows = await db.query(
          'work_records',
          where: 'is_deleted = 0 AND date >= ? AND date <= ?',
          whereArgs: [_dateKey(start), _dateKey(end)],
        );
        return _statsFromSalarySnapshot(employee, rows);
      } finally {
        await db.close();
      }
    });
  }

  Future<BossEmployeePeriodStats> _statsFromSalarySnapshot(
    BossEmployee employee,
    List<Map<String, Object?>> rows,
  ) async {
    double workMinutes = 0;
    double overtimeMinutes = 0;
    double overtimePay = 0;
    double leaveDeduction = 0;
    double normalWagePay = 0;
    for (final r in rows) {
      workMinutes += (r['duration'] as num?)?.toDouble() ?? 0;
      overtimeMinutes += (r['overtime_duration'] as num?)?.toDouble() ?? 0;
      overtimePay += (r['overtime_wage'] as num?)?.toDouble() ?? 0;
      leaveDeduction += (r['leave_deduction_amount'] as num?)?.toDouble() ?? 0;
      normalWagePay += (r['normal_wage'] as num?)?.toDouble() ?? 0;
    }

    // 薪资：若该员工空间当前激活，读实时 prefs；否则读快照。
    // 时薪制看 hourly_wage_jobs；月薪制看 salary_monthly / salary_hourly。
    final prefs = await SharedPreferences.getInstance();
    final active = prefs.getString(_keyActiveEmployee);
    double? monthly;
    double? hourly;
    double? jobHourlyWage;
    double? jobDailyWage;
    var hasHourlyJobs = false;
    Map<String, dynamic>? snapshotData;
    if (active == employee.id) {
      monthly = _toDouble(prefs.get('salary_monthly_salary'));
      hourly = _toDouble(prefs.get('salary_hourly_salary'));
      final jobsRaw = prefs.get('hourly_wage_jobs');
      hasHourlyJobs = _hourlyJobsConfigured(jobsRaw);
      final jobWage = _firstJobWages(jobsRaw);
      jobHourlyWage = jobWage.hourly;
      jobDailyWage = jobWage.daily;
    } else {
      final file = await _snapshotFile(employee.id);
      if (await file.exists()) {
        try {
          snapshotData =
              jsonDecode(await file.readAsString()) as Map<String, dynamic>;
          monthly = _snapshotDouble(snapshotData['salary_monthly_salary']);
          hourly = _snapshotDouble(snapshotData['salary_hourly_salary']);
          final jobsEntry = snapshotData['hourly_wage_jobs'];
          if (jobsEntry is Map) {
            hasHourlyJobs = _hourlyJobsConfigured(jobsEntry['v']);
            final jobWage = _firstJobWages(jobsEntry['v']);
            jobHourlyWage = jobWage.hourly;
            jobDailyWage = jobWage.daily;
          }
        } catch (_) {}
      }
    }
    // 时薪写在 job 上时，覆盖 prefs 里可能残留的 salary_hourly_salary。
    if ((jobHourlyWage ?? 0) > 0) hourly = jobHourlyWage;

    final systemType = await BossCompanyConfig.resolvedWorkSystemType();
    // 月度门槛：加班不在单日行上，按周期算法回填加班工时/费。
    if (systemType == WorkSystemConstants.monthlyThresholdOvertime &&
        rows.isNotEmpty) {
      final records = rows
          .map((r) => WorkRecord.fromMap(Map<String, dynamic>.from(r)))
          .toList();
      final salaryConfig = active == employee.id
          ? await SalaryConfig.load()
          : _salaryConfigFromSnapshot(snapshotData);
      final th = RegionFactory.current.calculateThresholdCycleStats(
        periodRecords: records,
        salaryConfig: salaryConfig,
      );
      overtimeMinutes = th.overtimeHours * 60.0;
      overtimePay = th.overtimeIncome;
    }

    final payType = await BossCompanyConfig.payType();
    final estimatedPay = _estimatePayForSystem(
      systemType: systemType,
      monthlySalary: monthly ?? 0,
      normalWagePay: normalWagePay,
      overtimePay: overtimePay,
      leaveDeduction: leaveDeduction,
    );

    return BossEmployeePeriodStats(
      recordCount: rows.length,
      workHours: workMinutes / 60.0,
      overtimeHours: overtimeMinutes / 60.0,
      overtimePay: overtimePay,
      leaveDeduction: leaveDeduction,
      normalWagePay: normalWagePay,
      monthlySalary: monthly,
      hourlySalary: hourly,
      dailyWage: jobDailyWage,
      hasHourlyJobs: hasHourlyJobs,
      estimatedPay: estimatedPay,
      payType: payType,
    );
  }

  static ({double? hourly, double? daily}) _firstJobWages(Object? raw) {
    if (raw == null) return (hourly: null, daily: null);
    try {
      final list = raw is String
          ? (jsonDecode(raw) as List?)
          : (raw is List ? raw : null);
      if (list == null || list.isEmpty) return (hourly: null, daily: null);
      for (final item in list) {
        if (item is! Map) continue;
        final wage = (item['agreedHourlyWage'] as num?)?.toDouble() ?? 0;
        final daily = (item['dailyWage'] as num?)?.toDouble() ?? 0;
        if (wage > 0 || daily > 0) {
          return (
            hourly: wage > 0 ? wage : null,
            daily: daily > 0 ? daily : null,
          );
        }
      }
    } catch (_) {}
    return (hourly: null, daily: null);
  }

  /// 从员工 prefs 快照拼出 SalaryConfig 用的 map（键 → 原始值）。
  static Map<String, dynamic> _salaryConfigFromSnapshot(
    Map<String, dynamic>? data,
  ) {
    if (data == null) return {};
    final config = <String, dynamic>{};
    for (final entry in data.entries) {
      final item = entry.value;
      if (item is Map && item.containsKey('v')) {
        config[entry.key] = item['v'];
      }
    }
    return config;
  }

  static double _estimatePayForSystem({
    required int systemType,
    required double monthlySalary,
    required double normalWagePay,
    required double overtimePay,
    required double leaveDeduction,
  }) {
    switch (systemType) {
      case WorkSystemConstants.hourlyWage:
        // 时薪/日薪：正常工资 + 加班费 − 请假扣款（不含月薪底薪）。
        return normalWagePay + overtimePay - leaveDeduction;
      case WorkSystemConstants.monthlyThresholdOvertime:
      case WorkSystemConstants.fullTimeRecord:
      case WorkSystemConstants.monthlySalaryOvertimeOnly:
      default:
        return monthlySalary + overtimePay - leaveDeduction;
    }
  }

  static bool _hourlyJobsConfigured(Object? raw) {
    if (raw == null) return false;
    try {
      final list = raw is String
          ? (jsonDecode(raw) as List?)
          : (raw is List ? raw : null);
      if (list == null || list.isEmpty) return false;
      for (final item in list) {
        if (item is! Map) continue;
        final wage = (item['agreedHourlyWage'] as num?)?.toDouble() ?? 0;
        final daily = (item['dailyWage'] as num?)?.toDouble() ?? 0;
        if (wage > 0 || daily > 0) return true;
      }
    } catch (_) {}
    return false;
  }

  /// 老板版：读取某员工在 [start, end]（含）内的出勤纪录，不按制度过滤，不切换当前空间。
  Future<List<WorkRecord>> recordsFor(
    BossEmployee employee,
    DateTime start,
    DateTime end,
  ) async {
    return _synchronized(() async {
      final path = p.join(
        await getDatabasesPath(),
        databaseFileFor(employee.id),
      );
      if (!await databaseExists(path)) return <WorkRecord>[];
      final db = await openDatabase(path, readOnly: true);
      try {
        final rows = await db.query(
          'work_records',
          where: 'is_deleted = 0 AND date >= ? AND date <= ?',
          whereArgs: [_dateKey(start), _dateKey(end)],
          orderBy: 'date ASC, start_time ASC',
        );
        return rows
            .map((r) => WorkRecord.fromMap(Map<String, dynamic>.from(r)))
            .toList();
      } finally {
        await db.close();
      }
    });
  }

  /// 老板版：读取某员工的排班表（不切换当前空间）。没有排班时返回空排班。
  Future<ScheduleRoster> scheduleFor(BossEmployee employee) async {
    return _synchronized(() async {
      final raw = await _scheduleRawFor(employee.id);
      if (raw == null || raw.isEmpty) return ScheduleRoster.empty;
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          return ScheduleRoster.fromJson(decoded);
        }
      } catch (_) {}
      return ScheduleRoster.empty;
    });
  }

  /// 老板版：写入某员工排班（不切换当前空间）。用于门店周表点格改班。
  Future<void> saveScheduleFor(
    BossEmployee employee,
    ScheduleRoster roster,
  ) async {
    await _synchronized(() async {
      final encoded = jsonEncode(roster.toJson());
      final prefs = await SharedPreferences.getInstance();
      final active = prefs.getString(_keyActiveEmployee);
      if (active == employee.id) {
        await ScheduleStore.save(roster);
        await _saveSnapshot(employee.id);
        return;
      }
      final file = await _snapshotFile(employee.id);
      Map<String, dynamic> data = {};
      if (await file.exists()) {
        try {
          final decoded = jsonDecode(await file.readAsString());
          if (decoded is Map<String, dynamic>) data = decoded;
        } catch (_) {}
      }
      data['schedule_roster_v1'] = {'t': 's', 'v': encoded};
      final tmp = File('${file.path}.tmp');
      await tmp.writeAsString(jsonEncode(data), flush: true);
      await tmp.rename(file.path);
    });
  }

  Future<String?> _scheduleRawFor(String employeeId) async {
    final prefs = await SharedPreferences.getInstance();
    final active = prefs.getString(_keyActiveEmployee);
    if (active == employeeId) {
      await prefs.reload();
      return prefs.getString('schedule_roster_v1');
    }
    final file = await _snapshotFile(employeeId);
    if (!await file.exists()) return null;
    try {
      final data =
          jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      final item = data['schedule_roster_v1'];
      if (item is Map && item['v'] is String) return item['v'] as String;
    } catch (_) {}
    return null;
  }

  /// 保存当前激活员工的设置快照（例如 App 进入后台时）。
  Future<void> persistActive() => _synchronized(() async {
        final prefs = await SharedPreferences.getInstance();
        final current = prefs.getString(_keyActiveEmployee);
        if (current != null) await _saveSnapshot(current);
      });

  static double? _snapshotDouble(dynamic item) {
    if (item is! Map) return null;
    return _toDouble(item['v']);
  }

  static double? _toDouble(dynamic v) {
    if (v == null) return null;
    if (v is num) return v.toDouble();
    if (v is String) {
      final raw = v.trim();
      if (raw.isEmpty) return null;
      return MoneyFormatHelper.parseInput(
            raw,
            policy: RegionFactory.current.moneyFormatPolicy,
          ) ??
          double.tryParse(raw);
    }
    return null;
  }

  static String _dateKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

class BossEmployeePeriodStats {
  const BossEmployeePeriodStats({
    required this.recordCount,
    required this.workHours,
    required this.overtimeHours,
    required this.overtimePay,
    required this.leaveDeduction,
    this.normalWagePay = 0,
    this.monthlySalary,
    this.hourlySalary,
    this.dailyWage,
    this.hasHourlyJobs = false,
    this.estimatedPay = 0,
    this.payType = BossPayType.monthly,
  });

  final int recordCount;
  final double workHours;
  final double overtimeHours;
  final double overtimePay;
  final double leaveDeduction;

  /// 时薪/日薪纪录上的正常工资合计。
  final double normalWagePay;
  final double? monthlySalary;
  final double? hourlySalary;
  final double? dailyWage;
  final bool hasHourlyJobs;

  /// 已按公司计薪制度算好的预估应付。
  final double estimatedPay;

  /// 公司计薪方式，用于摘要展示（月薪公司只看月薪，不被旧时薪数据干扰）。
  final BossPayType payType;

  bool get salarySet {
    switch (payType) {
      case BossPayType.monthly:
      case BossPayType.monthlyThreshold:
        return (monthlySalary ?? 0) > 0;
      case BossPayType.hourly:
        return (hourlySalary ?? 0) > 0 || hasHourlyJobs;
      case BossPayType.daily:
        return (dailyWage ?? 0) > 0 || hasHourlyJobs;
    }
  }
}
