import 'package:sqflite/sqflite.dart';

import '../db/database_helper.dart';
import 'boss_employee.dart';

/// 老板版：专门存放员工信息的表（门店数据库 boss_store.db 里的 employees 表）。
///
/// 以前员工名单存在 SharedPreferences 的 boss_employees_v1（JSON）。
/// 现在以 employees 表为准；旧数据在第一次读取时搬进表里，prefs 里的旧值保留作为备份，
/// 并且之后每次保存仍同步写一份到 prefs，方便回退到旧版本时名单不丢。
///
/// 注意：这里不关闭数据库连接。sqflite 默认 singleInstance，同一个文件返回的是
/// DatabaseHelper 正在使用的同一个连接，关掉会影响其他页面。
class BossEmployeeStore {
  BossEmployeeStore._();

  static const String table = 'employees';

  /// 标记「prefs 旧名单已经搬进 employees 表」，避免删光员工后又从旧 prefs 恢复。
  static const String metaTable = 'boss_meta';
  static const String _migratedKey = 'employees_migrated_from_prefs';

  static Future<Database> _open() async {
    // 必须经由 DatabaseHelper 打开，保证 boss_store.db 的表结构完整。
    final db = await DatabaseHelper.instance.storeDatabase;
    await ensureTables(db);
    return db;
  }

  static Future<void> ensureTables(Database db) async {
    await db.execute('''
CREATE TABLE IF NOT EXISTS $table (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  role TEXT NOT NULL DEFAULT '',
  note TEXT NOT NULL DEFAULT '',
  invite_code TEXT NOT NULL DEFAULT '',
  bind_status TEXT NOT NULL DEFAULT 'none',
  linked_uid TEXT,
  archived INTEGER NOT NULL DEFAULT 0,
  sort_order INTEGER NOT NULL DEFAULT 0,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
)
''');
    await db.execute('''
CREATE TABLE IF NOT EXISTS $metaTable (
  key TEXT PRIMARY KEY,
  value TEXT
)
''');
  }

  static Map<String, Object?> toRow(BossEmployee e, int order) => {
        'id': e.id,
        'name': e.name,
        'role': e.role,
        'note': e.note,
        'invite_code': e.inviteCode,
        'bind_status': e.bindStatus.name,
        'linked_uid': e.linkedUid,
        'archived': e.archived ? 1 : 0,
        'sort_order': order,
        'created_at': e.createdAt,
        'updated_at': e.updatedAt,
      };

  static BossEmployee fromRow(Map<String, Object?> r) => BossEmployee(
        id: r['id'] as String,
        name: (r['name'] ?? '') as String,
        role: (r['role'] ?? '') as String,
        note: (r['note'] ?? '') as String,
        inviteCode: (r['invite_code'] ?? '') as String,
        bindStatus: BossBindStatus.values.firstWhere(
          (s) => s.name == r['bind_status'],
          orElse: () => BossBindStatus.none,
        ),
        linkedUid: r['linked_uid'] as String?,
        archived: ((r['archived'] as num?)?.toInt() ?? 0) == 1,
        createdAt: (r['created_at'] as num?)?.toInt(),
        updatedAt: (r['updated_at'] as num?)?.toInt(),
      );

  /// 读取员工名单。表为空且尚未迁移时，把 [legacy] （prefs 里的旧名单）写入表。
  static Future<List<BossEmployee>> load({
    required List<BossEmployee> legacy,
  }) async {
    final db = await _open();
    final migrated = (await db.query(metaTable,
            where: 'key = ?', whereArgs: [_migratedKey]))
        .isNotEmpty;
    var rows = await db.query(table, orderBy: 'sort_order ASC, created_at ASC');
    if (!migrated) {
      if (rows.isEmpty && legacy.isNotEmpty) {
        await db.transaction((txn) async {
          for (var i = 0; i < legacy.length; i++) {
            await txn.insert(table, toRow(legacy[i], i),
                conflictAlgorithm: ConflictAlgorithm.replace);
          }
        });
        rows = await db.query(table, orderBy: 'sort_order ASC, created_at ASC');
      }
      await db.insert(metaTable, {'key': _migratedKey, 'value': '1'},
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
    return rows.map(fromRow).toList();
  }

  /// 用当前名单整体覆盖 employees 表（员工数量很少，直接重写最简单可靠）。
  static Future<void> saveAll(List<BossEmployee> employees) async {
    final db = await _open();
    await db.transaction((txn) async {
      await txn.delete(table);
      for (var i = 0; i < employees.length; i++) {
        await txn.insert(table, toRow(employees[i], i));
      }
      await txn.insert(metaTable, {'key': _migratedKey, 'value': '1'},
          conflictAlgorithm: ConflictAlgorithm.replace);
    });
  }
}
