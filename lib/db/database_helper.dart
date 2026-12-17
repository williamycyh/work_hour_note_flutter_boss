import 'dart:async';

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/work_record.dart';
import '../models/allowance_item.dart';
import '../models/leave_ledger_entry.dart';
import '../models/salary_history.dart';
import '../utils/backup_status_notifier.dart';
import '../utils/work_records_cache.dart';
import 'firebase_helper.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  /// 老板版：当前打开的数据库文件名。每名员工一个独立文件，
  /// 门店层级使用 [storeDatabaseFileName]。
  static String _databaseFileName = storeDatabaseFileName;
  static const String storeDatabaseFileName = 'boss_store.db';
  static Future<void> _switchLock = Future.value();

  DatabaseHelper._init();

  /// 老板版：当前数据库文件名。
  static String get currentDatabaseFileName => _databaseFileName;

  /// 老板版：切换到另一个数据库文件（关闭当前连接，下次访问时打开新文件）。
  Future<void> switchDatabaseFile(String fileName) {
    final completer = Completer<void>();
    _switchLock = _switchLock.then((_) async {
      try {
        if (fileName != _databaseFileName) {
          final db = _database;
          _database = null;
          if (db != null && db.isOpen) {
            await db.close();
          }
          _databaseFileName = fileName;
        }
        completer.complete();
      } catch (e, st) {
        completer.completeError(e, st);
      }
    });
    return completer.future;
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB(_databaseFileName);
    return _database!;
  }

  static Database? _storeDatabase;

  /// 老板版：门店数据库 boss_store.db。当前就在门店层级时直接用当前连接；
  /// 在某员工空间里时，另开一个门店数据库连接（用同样的版本号和建表逻辑，
  /// 避免先打开时建出缺表的空库）。
  Future<Database> get storeDatabase async {
    if (_databaseFileName == storeDatabaseFileName) return database;
    final cached = _storeDatabase;
    if (cached != null && cached.isOpen) return cached;
    final db = await _initDB(storeDatabaseFileName);
    _storeDatabase = db;
    return db;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version:
          29, // 版本29：allowance 按月按假别扣除（monthly_condition_mode / leave_deduct_rules_json）
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
      onOpen: (db) async {
        // 每次打开都核对列，避免版本已升但缺列（热重载/中途加字段）
        await _ensureWorkRecordsTable(db);
        await _ensureAllowanceItemsTable(db);
        await _ensureSalaryHistoryTable(db);
        await _ensureLeaveLedgerTable(db);
      },
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
CREATE TABLE work_records ( 
  id TEXT PRIMARY KEY, 
  date TEXT NOT NULL,
  start_time TEXT NOT NULL,
  end_time TEXT NOT NULL,
  duration INTEGER NOT NULL,
  overtime_duration INTEGER,
  remark TEXT NOT NULL,
      system_type INTEGER NOT NULL,
      jobname TEXT,
      job_id TEXT,
      work_day_type INTEGER,
      monthly_salary REAL,
      fixed_overtime_pay REAL,
      fixed_overtime_hours REAL,
      hourly_wage REAL,
      overtime_hourly_wage REAL,
      normal_wage_formula TEXT,
      normal_wage REAL,
      overtime_wage_formula TEXT,
      overtime_wage REAL,
      clock_in_location TEXT,
      clock_out_location TEXT,
      is_emergency INTEGER,
      shift_text TEXT,
      leave_type INTEGER,
      leave_duration INTEGER,
      leave_deduction_amount REAL,
      color_value INTEGER,
      required_hours INTEGER,
      late_night_duration INTEGER,
      late_night_wage REAL,
      tip REAL,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  is_deleted INTEGER NOT NULL DEFAULT 0,
  sync_status INTEGER NOT NULL DEFAULT 0
  )
''');

    // 新增：补贴和扣款项目表（统一存储）
    await db.execute('''
CREATE TABLE allowance_items (
  id TEXT PRIMARY KEY,
  item_type INTEGER NOT NULL,
  name TEXT NOT NULL,
  is_monthly INTEGER NOT NULL DEFAULT 1,
  amount REAL NOT NULL,
  auto_days INTEGER NOT NULL DEFAULT 0,
  input_days REAL DEFAULT NULL,
  calc_mode INTEGER NOT NULL DEFAULT 0,
  percent REAL DEFAULT NULL,
  base_type INTEGER NOT NULL DEFAULT 1,
  custom_base REAL DEFAULT NULL,
  hours_source INTEGER NOT NULL DEFAULT 0,
  custom_hours REAL DEFAULT NULL,
  condition_enabled INTEGER NOT NULL DEFAULT 0,
  condition_source INTEGER NOT NULL DEFAULT 0,
  threshold_hours REAL DEFAULT NULL,
  threshold_days REAL DEFAULT NULL,
  day_type_filter INTEGER NOT NULL DEFAULT 0,
  tier_rules_json TEXT DEFAULT NULL,
  monthly_condition_mode INTEGER NOT NULL DEFAULT 0,
  leave_deduct_rules_json TEXT DEFAULT NULL,
  cycle_month TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  is_deleted INTEGER NOT NULL DEFAULT 0,
  sync_status INTEGER NOT NULL DEFAULT 0,
  UNIQUE(item_type, name, cycle_month)
)
''');

    // 创建索引
    await db.execute('''
CREATE INDEX idx_allowance_month ON allowance_items(cycle_month)
''');
    await db.execute('''
CREATE INDEX idx_allowance_name ON allowance_items(name)
''');
    await db.execute('''
CREATE INDEX idx_allowance_deleted ON allowance_items(is_deleted)
''');

    await _ensureSalaryHistoryTable(db);
    await _ensureLeaveLedgerTable(db);
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // 统一处理：确保所有表结构都是最新的
    await _ensureWorkRecordsTable(db);
    await _ensureAllowanceItemsTable(db);
    await _ensureSalaryHistoryTable(db);
    await _ensureLeaveLedgerTable(db);
  }

  Future<void> _ensureLeaveLedgerTable(Database db) async {
    await db.execute('''
CREATE TABLE IF NOT EXISTS leave_ledger (
  id TEXT PRIMARY KEY,
  entry_type TEXT NOT NULL,
  minutes INTEGER NOT NULL,
  entry_date TEXT NOT NULL,
  year INTEGER,
  ref_record_id TEXT,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  is_deleted INTEGER NOT NULL DEFAULT 0,
  sync_status INTEGER NOT NULL DEFAULT 0
)
''');
    await db.execute('''
CREATE INDEX IF NOT EXISTS idx_leave_ledger_type
  ON leave_ledger(entry_type)
''');
    await db.execute('''
CREATE INDEX IF NOT EXISTS idx_leave_ledger_ref
  ON leave_ledger(ref_record_id)
''');
    await db.execute('''
CREATE INDEX IF NOT EXISTS idx_leave_ledger_year
  ON leave_ledger(year)
''');
    await db.execute('''
CREATE INDEX IF NOT EXISTS idx_leave_ledger_deleted
  ON leave_ledger(is_deleted)
''');
  }

  Future<void> _ensureSalaryHistoryTable(Database db) async {
    await db.execute('''
CREATE TABLE IF NOT EXISTS salary_history (
  id TEXT PRIMARY KEY,
  entry_type TEXT NOT NULL DEFAULT 'monthly',
  company_name TEXT,
  monthly_salary REAL,
  hourly_wage REAL,
  job_id TEXT,
  job_name TEXT,
  effective_from TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  is_deleted INTEGER NOT NULL DEFAULT 0,
  sync_status INTEGER NOT NULL DEFAULT 0
)
''');
    await db.execute('''
CREATE INDEX IF NOT EXISTS idx_salary_history_effective
  ON salary_history(effective_from)
''');
    await db.execute('''
CREATE INDEX IF NOT EXISTS idx_salary_history_job
  ON salary_history(job_id)
''');
    await db.execute('''
CREATE INDEX IF NOT EXISTS idx_salary_history_deleted
  ON salary_history(is_deleted)
''');
    await db.execute('''
CREATE INDEX IF NOT EXISTS idx_salary_history_entry_type
  ON salary_history(entry_type)
''');

    final tableInfo = await db.rawQuery('PRAGMA table_info(salary_history)');
    final existingColumns = tableInfo
        .map((col) => col['name'] as String)
        .toSet();
    final columnsToAdd = <String, String>{
      'entry_type': "TEXT NOT NULL DEFAULT 'monthly'",
      'company_name': 'TEXT',
      'monthly_salary': 'REAL',
      'hourly_wage': 'REAL',
      'job_id': 'TEXT',
      'job_name': 'TEXT',
      'effective_from': 'TEXT',
      'created_at': 'INTEGER',
      'updated_at': 'INTEGER',
      'is_deleted': 'INTEGER NOT NULL DEFAULT 0',
      'sync_status': 'INTEGER NOT NULL DEFAULT 0',
    };
    for (final entry in columnsToAdd.entries) {
      if (!existingColumns.contains(entry.key)) {
        try {
          await db.execute(
            'ALTER TABLE salary_history ADD COLUMN ${entry.key} ${entry.value}',
          );
        } catch (e) {
          print('Warning: Failed to add column ${entry.key}: $e');
        }
      }
    }
    // 旧行补类型：有店 id/店名 → hourly_job，其余空类型 → monthly
    // ALTER 默认 monthly 会把旧时薪店行标错，故有店信息时强制改回 hourly_job
    await db.execute('''
UPDATE salary_history
SET entry_type = 'hourly_job'
WHERE (
    (job_id IS NOT NULL AND TRIM(job_id) != '')
    OR (job_name IS NOT NULL AND TRIM(job_name) != '')
  )
  AND entry_type != 'hourly_job'
''');
    await db.execute('''
UPDATE salary_history
SET entry_type = 'monthly'
WHERE entry_type IS NULL OR entry_type = ''
''');
  }

  /// 统一确保 work_records 表存在且结构完整
  /// 1. 如果表不存在，创建完整表结构
  /// 2. 如果表存在，检查并添加缺失的字段
  Future<void> _ensureWorkRecordsTable(Database db) async {
    // 先确保表存在
    await db.execute('''
CREATE TABLE IF NOT EXISTS work_records ( 
  id TEXT PRIMARY KEY, 
  date TEXT NOT NULL,
  start_time TEXT NOT NULL,
  end_time TEXT NOT NULL,
  duration INTEGER NOT NULL,
  overtime_duration INTEGER,
  remark TEXT NOT NULL,
  system_type INTEGER NOT NULL,
  jobname TEXT,
  work_day_type INTEGER,
  monthly_salary REAL,
  hourly_wage REAL,
  overtime_hourly_wage REAL,
  normal_wage_formula TEXT,
  normal_wage REAL,
  overtime_wage_formula TEXT,
  overtime_wage REAL,
      clock_in_location TEXT,
      clock_out_location TEXT,
      is_emergency INTEGER,
      shift_text TEXT,
      leave_type INTEGER,
      leave_duration INTEGER,
      leave_deduction_amount REAL,
      late_night_duration INTEGER,
  late_night_wage REAL,
  created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL,
      is_deleted INTEGER NOT NULL DEFAULT 0,
      sync_status INTEGER NOT NULL DEFAULT 0
)
''');

    // 获取当前表结构
    final tableInfo = await db.rawQuery('PRAGMA table_info(work_records)');
    final existingColumns = tableInfo
        .map((col) => col['name'] as String)
        .toSet();

    // 如果存在旧的 overtime_type 字段，执行一次性迁移：重建表并复制数据（不包含该字段）
    if (existingColumns.contains('overtime_type')) {
      await db.execute('ALTER TABLE work_records RENAME TO work_records_old');
      await db.execute('''
CREATE TABLE work_records ( 
  id TEXT PRIMARY KEY, 
  date TEXT NOT NULL,
  start_time TEXT NOT NULL,
  end_time TEXT NOT NULL,
  duration INTEGER NOT NULL,
  overtime_duration INTEGER,
  remark TEXT NOT NULL,
  system_type INTEGER NOT NULL,
  jobname TEXT,
  work_day_type INTEGER,
  monthly_salary REAL,
  hourly_wage REAL,
  overtime_hourly_wage REAL,
  normal_wage_formula TEXT,
  normal_wage REAL,
  overtime_wage_formula TEXT,
  overtime_wage REAL,
  clock_in_location TEXT,
  clock_out_location TEXT,
  is_emergency INTEGER,
  shift_text TEXT,
  leave_type INTEGER,
  leave_duration INTEGER,
  leave_deduction_amount REAL,
  color_value INTEGER,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  is_deleted INTEGER NOT NULL DEFAULT 0,
  sync_status INTEGER NOT NULL DEFAULT 0
)
''');
      await db.execute('''
INSERT INTO work_records (
  id,
  date,
  start_time,
  end_time,
  duration,
  overtime_duration,
  remark,
  system_type,
  jobname,
  work_day_type,
  monthly_salary,
  hourly_wage,
  overtime_hourly_wage,
  normal_wage_formula,
  normal_wage,
  overtime_wage_formula,
  overtime_wage,
  clock_in_location,
  clock_out_location,
  is_emergency,
  shift_text,
  leave_type,
  leave_duration,
  leave_deduction_amount,
  color_value,
  created_at,
  updated_at,
  is_deleted,
  sync_status
)
SELECT
  id,
  date,
  start_time,
  end_time,
  duration,
  overtime_duration,
  remark,
  system_type,
  jobname,
  work_day_type,
  monthly_salary,
  hourly_wage,
  overtime_hourly_wage,
  normal_wage_formula,
  normal_wage,
  overtime_wage_formula,
  overtime_wage,
  clock_in_location,
  clock_out_location,
  is_emergency,
  shift_text,
  leave_type,
  leave_duration,
  leave_deduction_amount,
  color_value,
  created_at,
  updated_at,
  is_deleted,
  sync_status
FROM work_records_old
''');
      await db.execute('DROP TABLE work_records_old');

      // 重新获取表结构
      final newTableInfo = await db.rawQuery('PRAGMA table_info(work_records)');
      existingColumns
        ..clear()
        ..addAll(newTableInfo.map((col) => col['name'] as String));
    }

    // 定义所有应该存在的字段
    final allColumns = [
      'clock_in_location',
      'clock_out_location',
      'monthly_salary',
      'fixed_overtime_pay',
      'fixed_overtime_hours',
      'is_emergency',
      'shift_text',
      'leave_type',
      'leave_duration',
      'leave_deduction_amount',
      'color_value',
      'required_hours',
      'late_night_duration',
      'late_night_wage',
      'job_id',
      'tip',
    ];

    // 添加缺失的字段
    for (final columnName in allColumns) {
      if (!existingColumns.contains(columnName)) {
        try {
          // 根据字段名确定类型
          String columnType;
          switch (columnName) {
            case 'clock_in_location':
            case 'clock_out_location':
            case 'shift_text':
            case 'job_id':
              columnType = 'TEXT';
              break;
            case 'monthly_salary':
            case 'fixed_overtime_pay':
            case 'fixed_overtime_hours':
              columnType = 'REAL';
              break;
            case 'is_emergency':
            case 'leave_type':
            case 'leave_duration':
              columnType = 'INTEGER';
              break;
            case 'leave_deduction_amount':
              columnType = 'REAL';
              break;
            case 'color_value':
            case 'required_hours':
            case 'late_night_duration':
              columnType = 'INTEGER';
              break;
            case 'late_night_wage':
            case 'tip':
              columnType = 'REAL';
              break;
            default:
              continue;
          }
          await db.execute('''
ALTER TABLE work_records ADD COLUMN $columnName $columnType
''');
        } catch (e) {
          print('Warning: Failed to add column $columnName: $e');
        }
      }
    }
  }

  /// 确保补贴和扣款项目表存在
  Future<void> _ensureAllowanceItemsTable(Database db) async {
    await db.execute('''
CREATE TABLE IF NOT EXISTS allowance_items (
  id TEXT PRIMARY KEY,
  item_type INTEGER NOT NULL,
  name TEXT NOT NULL,
  is_monthly INTEGER NOT NULL DEFAULT 1,
  amount REAL NOT NULL,
  auto_days INTEGER NOT NULL DEFAULT 0,
  input_days REAL DEFAULT NULL,
  calc_mode INTEGER NOT NULL DEFAULT 0,
  percent REAL DEFAULT NULL,
  base_type INTEGER NOT NULL DEFAULT 1,
  custom_base REAL DEFAULT NULL,
  hours_source INTEGER NOT NULL DEFAULT 0,
  custom_hours REAL DEFAULT NULL,
  condition_enabled INTEGER NOT NULL DEFAULT 0,
  condition_source INTEGER NOT NULL DEFAULT 0,
  threshold_hours REAL DEFAULT NULL,
  threshold_days REAL DEFAULT NULL,
  day_type_filter INTEGER NOT NULL DEFAULT 0,
  tier_rules_json TEXT DEFAULT NULL,
  monthly_condition_mode INTEGER NOT NULL DEFAULT 0,
  leave_deduct_rules_json TEXT DEFAULT NULL,
  cycle_month TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  is_deleted INTEGER NOT NULL DEFAULT 0,
  sync_status INTEGER NOT NULL DEFAULT 0,
  UNIQUE(item_type, name, cycle_month)
)
''');

    await db.execute('''
CREATE INDEX IF NOT EXISTS idx_allowance_month ON allowance_items(cycle_month)
''');
    await db.execute('''
CREATE INDEX IF NOT EXISTS idx_allowance_type ON allowance_items(item_type)
''');
    await db.execute('''
CREATE INDEX IF NOT EXISTS idx_allowance_name ON allowance_items(name)
''');
    await db.execute('''
CREATE INDEX IF NOT EXISTS idx_allowance_deleted ON allowance_items(is_deleted)
''');

    final tableInfo = await db.rawQuery('PRAGMA table_info(allowance_items)');
    final existingColumns = tableInfo
        .map((col) => col['name'] as String)
        .toSet();
    final columnsToAdd = <String, String>{
      'calc_mode': 'INTEGER NOT NULL DEFAULT 0',
      'percent': 'REAL DEFAULT NULL',
      'base_type': 'INTEGER NOT NULL DEFAULT 1',
      'custom_base': 'REAL DEFAULT NULL',
      'hours_source': 'INTEGER NOT NULL DEFAULT 0',
      'custom_hours': 'REAL DEFAULT NULL',
      'condition_enabled': 'INTEGER NOT NULL DEFAULT 0',
      'condition_source': 'INTEGER NOT NULL DEFAULT 0',
      'threshold_hours': 'REAL DEFAULT NULL',
      'threshold_days': 'REAL DEFAULT NULL',
      'day_type_filter': 'INTEGER NOT NULL DEFAULT 0',
      'tier_rules_json': 'TEXT DEFAULT NULL',
      'monthly_condition_mode': 'INTEGER NOT NULL DEFAULT 0',
      'leave_deduct_rules_json': 'TEXT DEFAULT NULL',
    };
    for (final entry in columnsToAdd.entries) {
      if (!existingColumns.contains(entry.key)) {
        try {
          await db.execute(
            'ALTER TABLE allowance_items ADD COLUMN ${entry.key} ${entry.value}',
          );
        } catch (e) {
          print('Warning: Failed to add column ${entry.key}: $e');
        }
      }
    }
  }

  /// 时薪工作保存后：只给「尚无 job_id、且 jobname 匹配」的历史记录补上 job_id。
  ///
  /// **故意不改写历史 jobname**：池/周休/统计按 job_id 关联，改名不影响归属。
  Future<void> syncHourlyJobIdentity({
    required String jobId,
    required String newName,
    String? oldName,
  }) async {
    if (jobId.isEmpty) return;
    final names = <String>{
      if (oldName != null && oldName.trim().isNotEmpty) oldName.trim(),
      if (newName.trim().isNotEmpty) newName.trim(),
    };
    if (names.isEmpty) return;

    final db = await database;
    final now = DateTime.now().millisecondsSinceEpoch;
    final values = <String, Object?>{
      'job_id': jobId,
      'updated_at': now,
      'sync_status': 0,
    };

    for (final name in names) {
      await db.update(
        'work_records',
        values,
        where:
            "is_deleted = 0 AND (job_id IS NULL OR job_id = '') AND jobname = ?",
        whereArgs: [name],
      );
    }

    final cached = WorkRecordsCache.instance.records;
    if (cached.isNotEmpty) {
      var changed = false;
      for (final r in cached) {
        final hasId = (r.jobId ?? '').isNotEmpty;
        if (hasId) continue;
        if (!names.contains(r.jobname ?? '')) continue;
        r.jobId = jobId;
        changed = true;
      }
      if (changed) {
        WorkRecordsCache.instance.set(List<WorkRecord>.from(cached));
      }
    }
    BackupStatusNotifier.notifyChanged();
    unawaited(FirebaseHelper.instance.syncUnsyncedRecordsBackgroundAuto());
  }

  Future<void> insertRecord(WorkRecord record) async {
    try {
      final db = await database;
      final now = DateTime.now().millisecondsSinceEpoch;
      final recordMap = record.toMap();
      // 新增由数据层统一维护时间戳和同步状态
      recordMap['created_at'] = now;
      recordMap['updated_at'] = now;
      recordMap['sync_status'] = 0;
      await db.insert(
        'work_records',
        recordMap,
        conflictAlgorithm: ConflictAlgorithm.abort,
      );
      BackupStatusNotifier.notifyChanged();
      // Pro（自动备份开）：立即后台上传；非 Pro：门禁直接跳过
      unawaited(FirebaseHelper.instance.syncUnsyncedRecordsBackgroundAuto());
    } catch (e) {
      print('Error inserting record: $e');
      rethrow; // 重新抛出异常，让调用者处理
    }
  }

  Future<void> updateRecord(WorkRecord record) async {
    final db = await instance.database;
    final now = DateTime.now().millisecondsSinceEpoch;
    final existing = await db.query(
      'work_records',
      columns: ['created_at'],
      where: 'id = ?',
      whereArgs: [record.id],
      limit: 1,
    );
    if (existing.isEmpty) {
      throw StateError('Record not found: ${record.id}');
    }
    final recordMap = record.toMap();
    // 更新时保留原 created_at，刷新 updated_at，并标记待同步
    recordMap['created_at'] = existing.first['created_at'];
    recordMap['updated_at'] = now;
    recordMap['sync_status'] = 0;
    await db.update(
      'work_records',
      recordMap,
      where: 'id = ?',
      whereArgs: [record.id],
    );
    BackupStatusNotifier.notifyChanged();
    unawaited(FirebaseHelper.instance.syncUnsyncedRecordsBackgroundAuto());
  }

  Future<bool> recordExists(String id) async {
    final db = await database;
    final existing = await db.query(
      'work_records',
      columns: ['id'],
      where: 'id = ? AND is_deleted = 0',
      whereArgs: [id],
      limit: 1,
    );
    return existing.isNotEmpty;
  }

  Future<void> insertOrUpdateRecord(WorkRecord record) async {
    final db = await database;
    final existing = await db.query(
      'work_records',
      columns: ['id'],
      where: 'id = ?',
      whereArgs: [record.id],
      limit: 1,
    );
    if (existing.isEmpty) {
      await insertRecord(record);
      return;
    }
    await updateRecord(record);
  }

  Future<void> insertOrReplaceRecord(WorkRecord record) async {
    final db = await database;
    await db.insert(
      'work_records',
      record.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteRecord(String id) async {
    final db = await instance.database;
    await db.update(
      'work_records',
      {
        'is_deleted': 1,
        'updated_at': DateTime.now().millisecondsSinceEpoch,
        'sync_status': 0,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
    BackupStatusNotifier.notifyChanged();
  }

  /// 未删除的全部出勤纪录（不按工时制度过滤）。
  Future<List<WorkRecord>> getAllRecords() async {
    final db = await instance.database;
    final result = await db.query(
      'work_records',
      where: 'is_deleted = 0',
      orderBy: 'date DESC, start_time DESC',
    );
    return result.map((json) => WorkRecord.fromMap(json)).toList();
  }

  /// 按制度读取；仅在明确需要单制度数据时使用。
  Future<List<WorkRecord>> getRecords(int systemType) async {
    final db = await instance.database;
    final result = await db.query(
      'work_records',
      where: 'system_type = ? AND is_deleted = 0',
      whereArgs: [systemType],
      orderBy: 'date DESC, start_time DESC',
    );

    return result.map((json) => WorkRecord.fromMap(json)).toList();
  }

  /// 日期范围内全部出勤纪录（不按工时制度过滤）。
  Future<List<WorkRecord>> getAllRecordsByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    final db = await instance.database;
    final startStr = start.toIso8601String().split('T')[0];
    final endStr = end.toIso8601String().split('T')[0];

    final result = await db.query(
      'work_records',
      where: 'is_deleted = 0 AND date >= ? AND date <= ?',
      whereArgs: [startStr, endStr],
      orderBy: 'date DESC, start_time DESC',
    );

    return result.map((json) => WorkRecord.fromMap(json)).toList();
  }

  Future<List<WorkRecord>> getRecordsByDateRange(
    int systemType,
    DateTime start,
    DateTime end,
  ) async {
    final db = await instance.database;
    final startStr = start.toIso8601String().split('T')[0];
    final endStr = end.toIso8601String().split('T')[0];

    final result = await db.query(
      'work_records',
      where: 'system_type = ? AND is_deleted = 0 AND date >= ? AND date <= ?',
      whereArgs: [systemType, startStr, endStr],
      orderBy: 'date DESC, start_time DESC',
    );

    return result.map((json) => WorkRecord.fromMap(json)).toList();
  }

  Future<List<WorkRecord>> getUnsyncedRecords() async {
    final db = await instance.database;
    final result = await db.query('work_records', where: 'sync_status = 0');
    return result.map((json) => WorkRecord.fromMap(json)).toList();
  }

  /// 所有用户表合计未同步条数（work / allowance / salary / leave_ledger）。
  Future<int> getUnsyncedRecordsCount() async {
    final db = await instance.database;
    final result = await db.rawQuery('''
SELECT
  (SELECT COUNT(*) FROM work_records WHERE sync_status = 0) +
  (SELECT COUNT(*) FROM allowance_items WHERE sync_status = 0) +
  (SELECT COUNT(*) FROM salary_history WHERE sync_status = 0) +
  (SELECT COUNT(*) FROM leave_ledger WHERE sync_status = 0)
  AS count
''');
    return (result.first['count'] as int?) ?? 0;
  }

  /// 本地未删除的工时记录总数（用于区分「无数据」与「已全部备份」）
  Future<int> getLocalActiveWorkRecordsCount() async {
    final db = await instance.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM work_records WHERE is_deleted = 0',
    );
    return (result.first['count'] as int?) ?? 0;
  }

  Future<void> markAsSynced(String id) async {
    final db = await instance.database;
    await db.update(
      'work_records',
      {'sync_status': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
    // 批量上传结束后由 FirebaseHelper 统一 notify，避免每条都刷 UI
  }

  Future<WorkRecord?> getRecordById(String id) async {
    final db = await instance.database;
    final result = await db.query(
      'work_records',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (result.isEmpty) return null;
    return WorkRecord.fromMap(result.first);
  }

  /// 获取某一天当前工时制度下的第一条工作记录（用于打卡自动写入）
  Future<WorkRecord?> getDailyRecord(DateTime date, int systemType) async {
    final db = await instance.database;
    final dateKey = date.toIso8601String().split('T')[0];
    final result = await db.query(
      'work_records',
      where: 'date = ? AND system_type = ? AND is_deleted = 0',
      whereArgs: [dateKey, systemType],
      orderBy: 'start_time ASC',
      limit: 1,
    );
    if (result.isEmpty) return null;
    return WorkRecord.fromMap(result.first);
  }

  /// 调试方法：查询并打印所有原始数据
  Future<void> debugPrintAllRecords() async {
    final db = await instance.database;
    final result = await db.query('work_records', orderBy: 'created_at DESC');

    print('========== 数据库原始数据 ==========');
    print('总记录数: ${result.length}');
    print('');

    for (var i = 0; i < result.length; i++) {
      final record = result[i];
      print('--- 记录 ${i + 1} ---');
      print('id: ${record['id']}');
      print('date: ${record['date']}');
      print('start_time: ${record['start_time']}');
      print('end_time: ${record['end_time']}');
      print(
        'duration: ${record['duration']} (类型: ${record['duration'].runtimeType})',
      );
      print(
        'overtime_duration: ${record['overtime_duration']} (类型: ${record['overtime_duration']?.runtimeType})',
      );
      print('remark: ${record['remark']}');
      print('system_type: ${record['system_type']}');
      print('jobname: ${record['jobname']}');
      print('work_day_type: ${record['work_day_type']}');
      print('hourly_wage: ${record['hourly_wage']}');
      print('overtime_hourly_wage: ${record['overtime_hourly_wage']}');
      print('normal_wage_formula: ${record['normal_wage_formula']}');
      print('normal_wage: ${record['normal_wage']}');
      print('overtime_wage_formula: ${record['overtime_wage_formula']}');
      print('overtime_wage: ${record['overtime_wage']}');
      print('created_at: ${record['created_at']}');
      print('updated_at: ${record['updated_at']}');
      print('is_deleted: ${record['is_deleted']}');
      print('sync_status: ${record['sync_status']}');
      print('');
    }
    print('===================================');
  }

  // ========== Allowance Items Methods ==========

  /// 插入或更新项目（补贴或扣款，如果已存在则更新）
  Future<void> insertOrUpdateAllowanceItem(AllowanceItem item) async {
    final db = await instance.database;

    // 检查是否已存在
    final existing = await db.query(
      'allowance_items',
      where:
          'item_type = ? AND name = ? AND cycle_month = ? AND is_deleted = 0',
      whereArgs: [item.itemType, item.name, item.cycleMonth],
    );

    if (existing.isNotEmpty) {
      // 更新
      await db.update(
        'allowance_items',
        {
          'is_monthly': item.isMonthly,
          'amount': item.amount,
          'auto_days': item.autoDays,
          'input_days': item.inputDays,
          'calc_mode': item.calcMode,
          'percent': item.percent,
          'base_type': item.baseType,
          'custom_base': item.customBase,
          'hours_source': item.hoursSource,
          'custom_hours': item.customHours,
          'condition_enabled': item.conditionEnabled,
          'condition_source': item.conditionSource,
          'threshold_hours': item.thresholdHours,
          'threshold_days': item.thresholdDays,
          'day_type_filter': item.dayTypeFilter,
          'tier_rules_json': item.tierRulesJson,
          'monthly_condition_mode': item.monthlyConditionMode,
          'leave_deduct_rules_json': item.leaveDeductRulesJson,
          'updated_at': DateTime.now().millisecondsSinceEpoch,
          'is_deleted': 0,
          'sync_status': 0,
        },
        where: 'item_type = ? AND name = ? AND cycle_month = ?',
        whereArgs: [item.itemType, item.name, item.cycleMonth],
      );
    } else {
      // 插入
      await db.insert(
        'allowance_items',
        item.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  Future<void> insertOrReplaceAllowanceItem(AllowanceItem item) async {
    final db = await instance.database;
    await db.insert(
      'allowance_items',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// 获取待同步的补贴/扣款项目（sync_status = 0）
  Future<List<AllowanceItem>> getUnsyncedAllowanceItems() async {
    final db = await instance.database;
    final result = await db.query('allowance_items', where: 'sync_status = 0');
    return result.map((map) => AllowanceItem.fromMap(map)).toList();
  }

  /// 标记补贴/扣款项目为已同步
  Future<void> markAllowanceItemAsSynced(String id) async {
    final db = await instance.database;
    await db.update(
      'allowance_items',
      {'sync_status': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<AllowanceItem?> getAllowanceItemById(String id) async {
    final db = await instance.database;
    final result = await db.query(
      'allowance_items',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (result.isEmpty) return null;
    return AllowanceItem.fromMap(result.first);
  }

  /// 获取某个周期内的所有项目（按月份和类型）
  Future<List<AllowanceItem>> getAllowanceItemsForCycle(
    String cycleMonth, {
    int? itemType, // 0=补贴，1=扣款，null=全部
  }) async {
    final db = await instance.database;
    String whereClause = 'cycle_month = ? AND is_deleted = 0';
    List<dynamic> whereArgs = [cycleMonth];

    if (itemType != null) {
      whereClause += ' AND item_type = ?';
      whereArgs.add(itemType);
    }

    final result = await db.query(
      'allowance_items',
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: 'item_type ASC, name ASC',
    );
    return result.map((map) => AllowanceItem.fromMap(map)).toList();
  }

  /// 按月份获取所有项目（用于快速查询）
  Future<List<AllowanceItem>> getAllowanceItemsByMonth(
    String cycleMonth, {
    int? itemType, // 0=补贴，1=扣款，null=全部
  }) async {
    final db = await instance.database;
    String whereClause = 'cycle_month = ? AND is_deleted = 0';
    List<dynamic> whereArgs = [cycleMonth];

    if (itemType != null) {
      whereClause += ' AND item_type = ?';
      whereArgs.add(itemType);
    }

    final result = await db.query(
      'allowance_items',
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: 'item_type ASC, name ASC',
    );
    return result.map((map) => AllowanceItem.fromMap(map)).toList();
  }

  /// 获取某个日期所在的周期内的所有项目（按月份）
  Future<List<AllowanceItem>> getAllowanceItemsForDate(
    DateTime date, {
    int? itemType, // 0=补贴，1=扣款，null=全部
  }) async {
    final db = await instance.database;
    final cycleMonth = '${date.year}-${date.month.toString().padLeft(2, '0')}';
    String whereClause = 'cycle_month = ? AND is_deleted = 0';
    List<dynamic> whereArgs = [cycleMonth];

    if (itemType != null) {
      whereClause += ' AND item_type = ?';
      whereArgs.add(itemType);
    }

    final result = await db.query(
      'allowance_items',
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: 'item_type ASC, name ASC',
    );
    return result.map((map) => AllowanceItem.fromMap(map)).toList();
  }

  /// 获取指定类型、名称和月份的项目
  Future<AllowanceItem?> getAllowanceItem(
    int itemType, // 0=补贴，1=扣款
    String name,
    String cycleMonth,
  ) async {
    final db = await instance.database;
    final result = await db.query(
      'allowance_items',
      where:
          'item_type = ? AND name = ? AND cycle_month = ? AND is_deleted = 0',
      whereArgs: [itemType, name, cycleMonth],
      limit: 1,
    );
    if (result.isEmpty) return null;
    return AllowanceItem.fromMap(result.first);
  }

  /// 删除补贴项目（软删除）
  Future<void> deleteAllowanceItem(String id) async {
    final db = await instance.database;
    await db.update(
      'allowance_items',
      {
        'is_deleted': 1,
        'updated_at': DateTime.now().millisecondsSinceEpoch,
        'sync_status': 0,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// 删除指定类型、名称和月份的项目
  Future<void> deleteAllowanceItemByCycle(
    int itemType, // 0=补贴，1=扣款
    String name,
    String cycleMonth,
  ) async {
    final db = await instance.database;
    await db.update(
      'allowance_items',
      {
        'is_deleted': 1,
        'updated_at': DateTime.now().millisecondsSinceEpoch,
        'sync_status': 0,
      },
      where: 'item_type = ? AND name = ? AND cycle_month = ?',
      whereArgs: [itemType, name, cycleMonth],
    );
  }

  /// 软删除某名称在所有周期的津贴／扣款设定（自订项目从清单移除时用）。
  Future<void> deleteAllowanceItemsByName({
    required int itemType,
    required String name,
  }) async {
    final db = await instance.database;
    await db.update(
      'allowance_items',
      {
        'is_deleted': 1,
        'updated_at': DateTime.now().millisecondsSinceEpoch,
        'sync_status': 0,
      },
      where: 'item_type = ? AND name = ? AND is_deleted = 0',
      whereArgs: [itemType, name],
    );
  }

  // ── salary_history ──

  Future<void> insertSalaryHistory(
    SalaryHistory entry, {
    bool triggerSync = true,
  }) async {
    final db = await database;
    final now = DateTime.now().millisecondsSinceEpoch;
    final map = entry.toMap();
    map['created_at'] = entry.createdAt == 0 ? now : entry.createdAt;
    map['updated_at'] = now;
    map['sync_status'] = 0;
    await db.insert(
      'salary_history',
      map,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    if (triggerSync) {
      unawaited(FirebaseHelper.instance.syncUnsyncedRecordsBackgroundAuto());
    }
  }

  Future<void> insertOrReplaceSalaryHistory(SalaryHistory entry) async {
    final db = await database;
    await db.insert(
      'salary_history',
      entry.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> getSalaryHistoryCount({bool includeDeleted = false}) async {
    final db = await database;
    final result = await db.rawQuery(
      includeDeleted
          ? 'SELECT COUNT(*) AS c FROM salary_history'
          : 'SELECT COUNT(*) AS c FROM salary_history WHERE is_deleted = 0',
    );
    return (result.first['c'] as int?) ?? 0;
  }

  Future<List<SalaryHistory>> getSalaryHistoryEntries({
    bool includeDeleted = false,
    bool monthlyOnly = false,
    String? jobId,
  }) async {
    final db = await database;
    final where = <String>[];
    final args = <Object?>[];

    if (!includeDeleted) {
      where.add('is_deleted = 0');
    }
    if (monthlyOnly) {
      where.add("entry_type = '${SalaryHistory.entryTypeMonthly}'");
    } else if (jobId != null) {
      where.add(
        "entry_type = '${SalaryHistory.entryTypeHourlyJob}' AND job_id = ?",
      );
      args.add(jobId);
    }

    final result = await db.query(
      'salary_history',
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'effective_from DESC, created_at DESC',
    );
    return result.map(SalaryHistory.fromMap).toList();
  }

  /// [entryType] 月薪： [jobId] 空=任意月薪最近一条；非空=仅该工作。
  /// [entryType] 时薪： [jobId] 必填。
  Future<SalaryHistory?> getLatestSalaryHistory({
    String? jobId,
    String entryType = SalaryHistory.entryTypeMonthly,
  }) async {
    final db = await database;
    final wantJob = (jobId ?? '').trim();
    final List<Map<String, Object?>> result;
    if (entryType == SalaryHistory.entryTypeHourlyJob) {
      if (wantJob.isEmpty) return null;
      result = await db.query(
        'salary_history',
        where:
            "is_deleted = 0 AND entry_type = '${SalaryHistory.entryTypeHourlyJob}' AND job_id = ?",
        whereArgs: [wantJob],
        orderBy: 'effective_from DESC, created_at DESC',
        limit: 1,
      );
    } else if (wantJob.isNotEmpty) {
      result = await db.query(
        'salary_history',
        where:
            '''
is_deleted = 0
AND entry_type = '${SalaryHistory.entryTypeMonthly}'
AND job_id = ?
''',
        whereArgs: [wantJob],
        orderBy: 'effective_from DESC, created_at DESC',
        limit: 1,
      );
    } else {
      result = await db.query(
        'salary_history',
        where:
            "is_deleted = 0 AND entry_type = '${SalaryHistory.entryTypeMonthly}'",
        orderBy: 'effective_from DESC, created_at DESC',
        limit: 1,
      );
    }
    if (result.isEmpty) return null;
    return SalaryHistory.fromMap(result.first);
  }

  /// 最近保存的月薪履历上的工作 id；无则空串。
  Future<String> getLatestMonthlyJobIdInHistory() async {
    final db = await database;
    final result = await db.query(
      'salary_history',
      columns: ['job_id'],
      where:
          '''
is_deleted = 0
AND entry_type = '${SalaryHistory.entryTypeMonthly}'
AND job_id IS NOT NULL AND TRIM(job_id) != ''
''',
      orderBy: 'created_at DESC',
      limit: 1,
    );
    if (result.isEmpty) return '';
    return (result.first['job_id'] ?? '').toString().trim();
  }

  /// 按「履历 id → 工作 id」批量写 job_id。
  Future<void> setSalaryHistoryJobIds(
    Map<String, String> jobIdByEntryId,
  ) async {
    if (jobIdByEntryId.isEmpty) return;
    final db = await database;
    final now = DateTime.now().millisecondsSinceEpoch;
    final batch = db.batch();
    jobIdByEntryId.forEach((entryId, jobId) {
      batch.update(
        'salary_history',
        {'job_id': jobId, 'updated_at': now, 'sync_status': 0},
        where: 'id = ?',
        whereArgs: [entryId],
      );
    });
    await batch.commit(noResult: true);
    unawaited(FirebaseHelper.instance.syncUnsyncedRecordsBackgroundAuto());
  }

  Future<List<SalaryHistory>> getUnsyncedSalaryHistory() async {
    final db = await database;
    final result = await db.query('salary_history', where: 'sync_status = 0');
    return result.map(SalaryHistory.fromMap).toList();
  }

  Future<void> markSalaryHistoryAsSynced(String id) async {
    final db = await database;
    await db.update(
      'salary_history',
      {'sync_status': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<SalaryHistory?> getSalaryHistoryById(String id) async {
    final db = await database;
    final result = await db.query(
      'salary_history',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (result.isEmpty) return null;
    return SalaryHistory.fromMap(result.first);
  }

  /// 软删除薪资履历，并标记待同步。
  Future<void> softDeleteSalaryHistory(String id) async {
    final db = await database;
    await db.update(
      'salary_history',
      {
        'is_deleted': 1,
        'updated_at': DateTime.now().millisecondsSinceEpoch,
        'sync_status': 0,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
    unawaited(FirebaseHelper.instance.syncUnsyncedRecordsBackgroundAuto());
  }

  /// 修正履历生效日（同薪改日期），并标记待同步。
  Future<void> updateSalaryHistoryEffectiveFrom(
    String id,
    String effectiveFrom,
  ) async {
    final db = await database;
    await db.update(
      'salary_history',
      {
        'effective_from': effectiveFrom,
        'updated_at': DateTime.now().millisecondsSinceEpoch,
        'sync_status': 0,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
    unawaited(FirebaseHelper.instance.syncUnsyncedRecordsBackgroundAuto());
  }

  /// 月薪履历：改公司名／时薪但不新开档时，原地同步展示字段。
  Future<void> updateSalaryHistoryMonthlyDisplay({
    required String id,
    String? companyName,
    double? hourlyWage,
    String? effectiveFrom,
  }) async {
    final db = await database;
    final values = <String, Object?>{
      'company_name': companyName,
      'hourly_wage': hourlyWage,
      'updated_at': DateTime.now().millisecondsSinceEpoch,
      'sync_status': 0,
    };
    if (effectiveFrom != null && effectiveFrom.isNotEmpty) {
      values['effective_from'] = effectiveFrom;
    }
    await db.update('salary_history', values, where: 'id = ?', whereArgs: [id]);
    unawaited(FirebaseHelper.instance.syncUnsyncedRecordsBackgroundAuto());
  }

  /// 未删除、且生效日晚于 [effectiveFrom] 的月薪履历条数。
  Future<int> countMonthlySalaryHistoryAfter(
    String effectiveFrom, {
    String? jobId,
  }) async {
    final db = await database;
    final wantJob = (jobId ?? '').trim();
    final result = wantJob.isEmpty
        ? await db.rawQuery(
            '''
SELECT COUNT(*) AS c FROM salary_history
WHERE is_deleted = 0
  AND entry_type = '${SalaryHistory.entryTypeMonthly}'
  AND effective_from > ?
''',
            [effectiveFrom],
          )
        : await db.rawQuery(
            '''
SELECT COUNT(*) AS c FROM salary_history
WHERE is_deleted = 0
  AND entry_type = '${SalaryHistory.entryTypeMonthly}'
  AND effective_from > ?
  AND job_id = ?
''',
            [effectiveFrom, wantJob],
          );
    return (result.first['c'] as int?) ?? 0;
  }

  /// 软删除生效日晚于 [effectiveFrom] 的月薪履历（可限定同一工作 id）。
  Future<int> softDeleteMonthlySalaryHistoryAfter(
    String effectiveFrom, {
    String? jobId,
  }) async {
    final db = await database;
    final now = DateTime.now().millisecondsSinceEpoch;
    final wantJob = (jobId ?? '').trim();
    final count = wantJob.isEmpty
        ? await db.update(
            'salary_history',
            {'is_deleted': 1, 'updated_at': now, 'sync_status': 0},
            where:
                "is_deleted = 0 AND entry_type = '${SalaryHistory.entryTypeMonthly}' AND effective_from > ?",
            whereArgs: [effectiveFrom],
          )
        : await db.update(
            'salary_history',
            {'is_deleted': 1, 'updated_at': now, 'sync_status': 0},
            where:
                '''
is_deleted = 0
AND entry_type = '${SalaryHistory.entryTypeMonthly}'
AND effective_from > ?
AND job_id = ?
''',
            whereArgs: [effectiveFrom, wantJob],
          );
    if (count > 0) {
      unawaited(FirebaseHelper.instance.syncUnsyncedRecordsBackgroundAuto());
    }
    return count;
  }

  // ── leave_ledger ──

  Future<void> insertLeaveLedgerEntry(
    LeaveLedgerEntry entry, {
    bool triggerSync = true,
  }) async {
    final db = await database;
    final now = DateTime.now().millisecondsSinceEpoch;
    final map = entry.toMap();
    map['created_at'] = entry.createdAt == 0 ? now : entry.createdAt;
    map['updated_at'] = now;
    map['sync_status'] = 0;
    await db.insert(
      'leave_ledger',
      map,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    BackupStatusNotifier.notifyChanged();
    if (triggerSync) {
      unawaited(FirebaseHelper.instance.syncUnsyncedRecordsBackgroundAuto());
    }
  }

  Future<List<LeaveLedgerEntry>> getLeaveLedgerEntries({
    String? entryType,
    int? year,
    String? refRecordId,
    bool includeDeleted = false,
  }) async {
    final db = await database;
    final where = <String>[];
    final args = <Object?>[];
    if (!includeDeleted) {
      where.add('is_deleted = 0');
    }
    if (entryType != null) {
      where.add('entry_type = ?');
      args.add(entryType);
    }
    if (year != null) {
      where.add('year = ?');
      args.add(year);
    }
    if (refRecordId != null) {
      where.add('ref_record_id = ?');
      args.add(refRecordId);
    }
    final rows = await db.query(
      'leave_ledger',
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'created_at DESC',
    );
    return rows.map(LeaveLedgerEntry.fromMap).toList();
  }

  Future<void> softDeleteLeaveLedgerEntry(String id) async {
    final db = await database;
    await db.update(
      'leave_ledger',
      {
        'is_deleted': 1,
        'updated_at': DateTime.now().millisecondsSinceEpoch,
        'sync_status': 0,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
    BackupStatusNotifier.notifyChanged();
    unawaited(FirebaseHelper.instance.syncUnsyncedRecordsBackgroundAuto());
  }

  /// 将指定类型+年度的未删除行软删（特休额度覆盖前用）。
  Future<void> softDeleteLeaveLedgerByTypeYear({
    required String entryType,
    required int year,
  }) async {
    final db = await database;
    final count = await db.update(
      'leave_ledger',
      {
        'is_deleted': 1,
        'updated_at': DateTime.now().millisecondsSinceEpoch,
        'sync_status': 0,
      },
      where: 'entry_type = ? AND year = ? AND is_deleted = 0',
      whereArgs: [entryType, year],
    );
    if (count > 0) {
      BackupStatusNotifier.notifyChanged();
      unawaited(FirebaseHelper.instance.syncUnsyncedRecordsBackgroundAuto());
    }
  }

  Future<List<LeaveLedgerEntry>> getUnsyncedLeaveLedgerEntries() async {
    final db = await database;
    final result = await db.query('leave_ledger', where: 'sync_status = 0');
    return result.map(LeaveLedgerEntry.fromMap).toList();
  }

  Future<void> markLeaveLedgerAsSynced(String id) async {
    final db = await database;
    await db.update(
      'leave_ledger',
      {'sync_status': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<LeaveLedgerEntry?> getLeaveLedgerById(String id) async {
    final db = await database;
    final result = await db.query(
      'leave_ledger',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (result.isEmpty) return null;
    return LeaveLedgerEntry.fromMap(result.first);
  }

  Future<void> insertOrReplaceLeaveLedgerEntry(LeaveLedgerEntry entry) async {
    final db = await database;
    await db.insert(
      'leave_ledger',
      entry.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
