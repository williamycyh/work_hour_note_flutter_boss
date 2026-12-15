import 'dart:async';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/custom_leave_type.dart';
import '../models/work_record.dart';
import 'database_helper.dart';
import 'firebase_helper.dart';
import '../app/app_key_node_handler.dart';
import '../firebase/firebase_analytics_service.dart';
import '../region/region_factory.dart';
import '../utils/job_color_helper.dart';
import '../utils/work_system_constants.dart';
import '../utils/work_records_cache.dart';

class PrefHelper {
  static final PrefHelper _instance = PrefHelper._internal();
  static const String _keyWorkSystemType = 'work_system_type';
  static const String _keyDeductionItem = 'selected_deduction_item';
  static const String _keyAllowanceItem = 'selected_allowance_item';
  static const String _keyHourlyWageJobs = 'hourly_wage_jobs';
  static const String _keyCycleAllowances = 'cycle_allowances';
  static const String _keyCustomLeaveTypes = 'custom_leave_types';

  static const List<String> _allItemTypeKeys = [
    'overtime',
    'comprehensive',
    'monthly_threshold',
    'hourly',
  ];

  /// 老板版固定使用全记录模式（工時全紀錄）。
  static const bool bossForceFullRecordMode = true;

  factory PrefHelper() => _instance;

  PrefHelper._internal();

  static String _storageTypeKey(int type) {
    switch (type) {
      case WorkSystemConstants.monthlySalaryOvertimeOnly:
        return 'overtime';
      case WorkSystemConstants.fullTimeRecord:
        return 'comprehensive';
      case WorkSystemConstants.monthlyThresholdOvertime:
        return 'monthly_threshold';
      case WorkSystemConstants.hourlyWage:
      default:
        return 'hourly';
    }
  }

  Future<int> getWorkSystemType() async {
    // 老板版：只有全记录模式。
    if (bossForceFullRecordMode) {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getInt(_keyWorkSystemType) !=
          WorkSystemConstants.fullTimeRecord) {
        await prefs.setInt(
          _keyWorkSystemType,
          WorkSystemConstants.fullTimeRecord,
        );
      }
      return WorkSystemConstants.fullTimeRecord;
    }
    final prefs = await SharedPreferences.getInstance();
    final raw =
        prefs.getInt(_keyWorkSystemType) ??
        WorkSystemConstants.monthlySalaryOvertimeOnly;
    final normalized = RegionFactory.current.normalizeWorkSystemType(raw);
    if (normalized != raw) {
      await prefs.setInt(_keyWorkSystemType, normalized);
    }
    return normalized;
  }

  Future<void> setWorkSystemType(int type) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(
      _keyWorkSystemType,
      RegionFactory.current.normalizeWorkSystemType(type),
    );
  }

  /// 切换国家/地区后，若当前工时制度在新地区不可用则回退到默认值。
  Future<void> remigrateWorkSystemForRegion() async {
    final prefs = await SharedPreferences.getInstance();
    final raw =
        prefs.getInt(_keyWorkSystemType) ??
        WorkSystemConstants.monthlySalaryOvertimeOnly;
    final normalized = RegionFactory.current.normalizeWorkSystemType(raw);
    if (normalized != raw) {
      await prefs.setInt(_keyWorkSystemType, normalized);
    }
  }

  Future<List<WorkRecord>> getRecords() async {
    final int currentType = await getWorkSystemType();
    return getRecordsByType(currentType);
  }

  Future<List<WorkRecord>> getRecordsByType(int type) async {
    return DatabaseHelper.instance.getRecords(type);
  }

  Future<void> saveRecord(
    WorkRecord record, {
    required RecordSaveSource source,
  }) async {
    try {
      final exists = await DatabaseHelper.instance.recordExists(record.id);
      final previous = exists
          ? await DatabaseHelper.instance.getRecordById(record.id)
          : null;
      await DatabaseHelper.instance.insertOrUpdateRecord(record);
      WorkRecordsCache.instance.upsert(record);
      if (exists) {
        await AppKeyNodeHandler.instance.onRecordModify(
          record,
          source: source,
          previousRecord: previous,
        );
      } else {
        await AppKeyNodeHandler.instance.onRecordAdd(record, source: source);
      }
    } catch (e) {
      print('Error saving record: $e');
      rethrow;
    }
  }

  Future<void> deleteRecord(String id) async {
    final existing = await DatabaseHelper.instance.getRecordById(id);
    await DatabaseHelper.instance.deleteRecord(id);
    WorkRecordsCache.instance.remove(id);
    FirebaseAnalyticsService.instance.logWorkRecordDelete(
      systemType: existing?.systemType,
    );
    unawaited(FirebaseHelper.instance.syncUnsyncedRecordsBackgroundAuto());
  }

  List<Map<String, dynamic>> _copyItems(List<Map<String, dynamic>> items) =>
      items.map((e) => Map<String, dynamic>.from(e)).toList();

  List<Map<String, dynamic>>? _parseSavedItemList(dynamic raw) {
    if (raw is! List) return null;
    return raw.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<Map<String, dynamic>> _readItemStore(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(key);
    if (jsonStr == null) return {};

    try {
      final decoded = jsonDecode(jsonStr);
      if (decoded is Map<String, dynamic>) {
        return Map<String, dynamic>.from(decoded);
      }
      if (decoded is List) {
        final saved = _parseSavedItemList(decoded);
        if (saved == null) return {};
        final type = await getWorkSystemType();
        return {_storageTypeKey(type): saved};
      }
    } catch (_) {}
    return {};
  }

  Future<void> _writeItemStore(String key, Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(data));
  }

  Map<String, dynamic> _defaultsForAllWorkSystems(
    List<Map<String, dynamic>> defaultItems,
  ) => {
    for (final typeKey in _allItemTypeKeys) typeKey: _copyItems(defaultItems),
  };

  /// 首次进入：prefs 尚无扣项/津贴数据时，写入 [defaults]（不按国家合并）。
  Future<void> initSalaryChecklistsIfEmpty({
    required List<Map<String, dynamic>> allowanceDefaults,
    required List<Map<String, dynamic>> deductionDefaults,
  }) async {
    final allowanceData = await _readItemStore(_keyAllowanceItem);
    if (allowanceData.isEmpty) {
      await _writeItemStore(
        _keyAllowanceItem,
        _defaultsForAllWorkSystems(allowanceDefaults),
      );
    }

    final deductionData = await _readItemStore(_keyDeductionItem);
    if (deductionData.isEmpty) {
      await _writeItemStore(
        _keyDeductionItem,
        _defaultsForAllWorkSystems(deductionDefaults),
      );
    }
  }

  /// 切换国家：整表替换为当前地区默认扣项/津贴（不合并旧数据）。
  Future<void> resetSalaryChecklistsToDefaults({
    required List<Map<String, dynamic>> allowanceDefaults,
    required List<Map<String, dynamic>> deductionDefaults,
  }) async {
    await _writeItemStore(
      _keyAllowanceItem,
      _defaultsForAllWorkSystems(allowanceDefaults),
    );
    await _writeItemStore(
      _keyDeductionItem,
      _defaultsForAllWorkSystems(deductionDefaults),
    );
  }

  Future<void> clearCycleAllowances() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyCycleAllowances);
  }

  Future<List<Map<String, dynamic>>> _getAllItems(
    String key,
    List<Map<String, dynamic>> defaultItems,
  ) async {
    final int type = await getWorkSystemType();
    final typeKey = _storageTypeKey(type);
    final defaults = _copyItems(defaultItems);
    final data = await _readItemStore(key);

    if (data.isEmpty) {
      return defaults;
    }

    final saved = _parseSavedItemList(data[typeKey]);
    if (saved == null || saved.isEmpty) {
      return defaults;
    }
    return _copyItems(saved);
  }

  Future<void> _saveAllItems(
    String key,
    List<Map<String, dynamic>> items,
  ) async {
    final int type = await getWorkSystemType();
    final data = await _readItemStore(key);
    data[_storageTypeKey(type)] = items;
    await _writeItemStore(key, data);
  }

  // Deduction Items
  Future<List<Map<String, dynamic>>> getAllDeductionItems({
    required List<String> leaveDeductionNames,
  }) async {
    final defaultItems = RegionFactory.current.defaultDeductionItems;

    final savedItems = await _getAllItems(_keyDeductionItem, defaultItems);

    final savedNames = savedItems.map((item) => item['name'] as String).toSet();

    final List<Map<String, dynamic>> result = [];

    for (var item in savedItems) {
      result.add(Map<String, dynamic>.from(item));
    }

    for (var leaveName in leaveDeductionNames) {
      if (!savedNames.contains(leaveName)) {
        result.add({'name': leaveName, 'amount': '0.0', 'selected': false});
      }
    }

    return result;
  }

  Future<void> saveAllDeductionItems(List<Map<String, dynamic>> items) async {
    await _saveAllItems(_keyDeductionItem, items);
  }

  Future<List<Map<String, dynamic>>> getSelectedDeductionItems() async {
    final defaultItems = RegionFactory.current.defaultDeductionItems;
    final allItems = await _getAllItems(_keyDeductionItem, defaultItems);
    return allItems.where((item) => item['selected'] == true).toList();
  }

  // Allowance Items
  Future<List<Map<String, dynamic>>> getAllAllowanceItems() async {
    final defaultItems = RegionFactory.current.defaultAllowanceItems;
    return _getAllItems(_keyAllowanceItem, defaultItems);
  }

  Future<void> saveAllAllowanceItems(List<Map<String, dynamic>> items) async {
    await _saveAllItems(_keyAllowanceItem, items);
  }

  Future<List<Map<String, dynamic>>> getSelectedAllowanceItems() async {
    final allItems = await getAllAllowanceItems();
    return allItems.where((item) => item['selected'] == true).toList();
  }

  /// 读取 prefs 中的时薪工作列表（不跑地区迁移）。
  Future<List<Map<String, dynamic>>> readHourlyWageJobsRaw() async {
    final prefs = await SharedPreferences.getInstance();
    final String? jsonStr = prefs.getString(_keyHourlyWageJobs);
    if (jsonStr == null) return [];
    try {
      final List<dynamic> data = jsonDecode(jsonStr);
      return data.map((e) => Map<String, dynamic>.from(e)).toList();
    } catch (e) {
      return [];
    }
  }

  // Hourly Wage Jobs
  Future<List<Map<String, dynamic>>> getHourlyWageJobs() async {
    var jobs = await readHourlyWageJobsRaw();
    var changed = false;

    if (JobColorHelper.fillMissingRecordColors(jobs)) {
      changed = true;
    }

    final ratesMigration = await RegionFactory.current.ensureJobOvertimeRates(
      jobs,
    );
    jobs = ratesMigration.jobs;
    if (ratesMigration.changed) {
      changed = true;
    }

    if (changed) {
      await saveHourlyWageJobs(jobs);
    }
    return jobs;
  }

  Future<void> saveHourlyWageJobs(List<Map<String, dynamic>> jobs) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyHourlyWageJobs, jsonEncode(jobs));
  }

  // Cycle Allowances (按周期存储补贴金额)
  Future<Map<String, Map<String, dynamic>>> getCycleAllowances() async {
    final prefs = await SharedPreferences.getInstance();
    final String? jsonStr = prefs.getString(_keyCycleAllowances);
    if (jsonStr == null) return {};
    try {
      final Map<String, dynamic> data = jsonDecode(jsonStr);
      return data.map(
        (key, value) => MapEntry(key, Map<String, dynamic>.from(value as Map)),
      );
    } catch (e) {
      return {};
    }
  }

  Future<void> saveCycleAllowances(
    Map<String, Map<String, dynamic>> allowances,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyCycleAllowances, jsonEncode(allowances));
  }

  Future<Map<String, dynamic>> getCycleAllowanceConfig(String cycleKey) async {
    final allAllowances = await getCycleAllowances();
    return allAllowances[cycleKey] ?? {};
  }

  Future<void> saveCycleAllowanceConfig(
    String cycleKey,
    Map<String, dynamic> config,
  ) async {
    final allAllowances = await getCycleAllowances();
    allAllowances[cycleKey] = config;
    await saveCycleAllowances(allAllowances);
  }

  Future<double> getAllowanceAmountForCycle(
    String allowanceName,
    String cycleKey,
  ) async {
    final config = await getCycleAllowanceConfig(cycleKey);
    final allowanceData = config[allowanceName];
    if (allowanceData == null) return 0.0;
    final amount = allowanceData['amount'] ?? 0.0;
    final days = allowanceData['days'] ?? 0.0;
    return (amount is num ? amount.toDouble() : 0.0) *
        (days is num ? days.toDouble() : 0.0);
  }

  /// 自建假别（仅用户新增；内置假别不在此）
  Future<List<CustomLeaveType>> getCustomLeaveTypes({
    bool includeDeleted = false,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyCustomLeaveTypes);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = (jsonDecode(raw) as List<dynamic>)
          .map((e) => CustomLeaveType.fromMap(Map<String, dynamic>.from(e)))
          .toList();
      if (includeDeleted) return list;
      return list.where((e) => !e.deleted).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveCustomLeaveTypes(List<CustomLeaveType> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _keyCustomLeaveTypes,
      jsonEncode(items.map((e) => e.toMap()).toList()),
    );
  }
}
