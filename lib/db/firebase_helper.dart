import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../l10n/app_localizations.dart';
import '../models/allowance_item.dart';
import '../models/leave_ledger_entry.dart';
import '../models/work_record.dart';
import '../models/salary_history.dart';
import '../utils/app_config.dart';
import '../utils/toast_helper.dart';
import '../pro/auto_backup_entitlement.dart';
import '../utils/backup_status_notifier.dart';
import 'database_helper.dart';

class FirebaseHelper {
  static final FirebaseHelper instance = FirebaseHelper._internal();

  FirebaseHelper._internal();

  FirebaseAuth? get _auth => FirebaseAuth.instance;
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  String? get _uid => _auth?.currentUser?.uid;

  /// 老板版：云端备份按员工隔离。
  /// 员工空间 → users/{uid}/boss_employees/{employeeId}
  /// 门店层级 → users/{uid}/boss_store/root
  DocumentReference<Map<String, dynamic>> _bossScopeDoc(String uid) {
    final userDoc = _firestore.collection('users').doc(uid);
    final file = DatabaseHelper.currentDatabaseFileName;
    const prefix = 'boss_employee_';
    if (file.startsWith(prefix) && file.endsWith('.db')) {
      final employeeId = file.substring(prefix.length, file.length - 3);
      return userDoc.collection('boss_employees').doc(employeeId);
    }
    return userDoc.collection('boss_store').doc('root');
  }

  /// 手动上传未同步记录。登录门禁由 [ManualCloudBackup] 统一处理。
  Future<int> syncUnsyncedRecordsManual({BuildContext? context}) async {
    final toastContext = context;

    if (_uid == null) {
      debugPrint('FirebaseHelper: No user logged in, skipping sync.');
      return 0;
    }

    List<WorkRecord> records;
    try {
      records = await DatabaseHelper.instance.getUnsyncedRecords();
    } catch (e, st) {
      debugPrint('FirebaseHelper: Failed to load unsynced records: $e\n$st');
      final c = toastContext;
      if (c != null && c.mounted) {
        final l10n = AppLocalizations.of(c);
        if (l10n != null) {
          ToastHelper.showError(c, l10n.msgBackupFailed(e.toString()));
        }
      }
      return 0;
    }

    final pendingCount =
        await DatabaseHelper.instance.getUnsyncedRecordsCount();
    if (pendingCount == 0) {
      final c = toastContext;
      if (c != null && c.mounted) {
        final l10n = AppLocalizations.of(c);
        if (l10n != null) {
          ToastHelper.show(c, l10n.msgBackupNothingPending);
        }
      }
      return 0;
    }
    if (toastContext != null && !toastContext.mounted) {
      return 0;
    }
    return _syncUnsyncedRecords(context: toastContext, records: records);
  }

  /// 增删改后的后台自动上传。
  ///
  /// - 专业版且「自动云端同步」开启：立即上传未同步记录
  /// - 非专业版：直接跳过（仅「立即云端备份」走 [syncUnsyncedRecordsManual]）
  Future<int> syncUnsyncedRecordsBackgroundAuto({BuildContext? context}) async {
    final toastContext = context;

    if (_uid == null) {
      debugPrint('FirebaseHelper: No user logged in, skipping sync.');
      return 0;
    }

    if (!AutoBackupEntitlement.isAllowedSync) {
      debugPrint('FirebaseHelper: auto backup gated (Pro required).');
      return 0;
    }

    final prefs = await SharedPreferences.getInstance();
    // Pro 默认开启；用户可在「自动云端同步」里关掉
    final enabled = prefs.getBool(AppConfig.autoBackupEnabled) ?? true;
    if (!enabled) {
      debugPrint('FirebaseHelper: auto backup preference off.');
      return 0;
    }

    List<WorkRecord> records;
    try {
      records = await DatabaseHelper.instance.getUnsyncedRecords();
    } catch (e, st) {
      debugPrint('FirebaseHelper: Failed to load unsynced records: $e\n$st');
      final c = toastContext;
      if (c != null && c.mounted) {
        final l10n = AppLocalizations.of(c);
        if (l10n != null) {
          ToastHelper.showError(c, l10n.msgBackupFailed(e.toString()));
        }
      }
      return 0;
    }

    final pendingCount =
        await DatabaseHelper.instance.getUnsyncedRecordsCount();
    if (pendingCount == 0) {
      return 0;
    }

    if (toastContext != null && !toastContext.mounted) {
      return 0;
    }
    return _syncUnsyncedRecords(context: toastContext, records: records);
  }

  /// 将本地 `sync_status = 0` 的记录上传到 Firestore。
  ///
  /// 返回成功上传并完成本地标记的条数（以 work_records 为主计数）。
  /// 单条失败不中断后续；其余用户表以 best-effort 顺带上传。
  ///
  /// 若传入 [context] 且仍 `mounted`：读库失败或循环内任一次上传失败时，
  /// 会用 Toast 提示；循环中多次失败时**只提示最后一次**的异常。
  Future<int> _syncUnsyncedRecords({
    BuildContext? context,
    required List<WorkRecord> records,
  }) async {
    debugPrint(
        'FirebaseHelper: Syncing ${records.length} work records to Firestore...');

    var successCount = 0;
    Object? lastUploadError;

    for (final record in records) {
      try {
        await _uploadRecord(record);
        successCount++;
      } catch (e) {
        lastUploadError = e;
        debugPrint(
            'FirebaseHelper: Failed to upload record ${record.id}: $e');
      }
    }

    if (lastUploadError != null) {
      final c = context;
      if (c != null && c.mounted) {
        final l10n = AppLocalizations.of(c);
        if (l10n != null) {
          ToastHelper.showError(
            c,
            l10n.msgBackupFailed(lastUploadError.toString()),
          );
        }
      }
    }

    // 业务主数据备份后，顺带备份其余用户表（即使 work_records 为空也会跑到这里）。
    await _backupUnsyncedAllowanceItemsBestEffort();
    await _backupUnsyncedSalaryHistoryBestEffort();
    await _backupUnsyncedLeaveLedgerBestEffort();

    BackupStatusNotifier.notifyChanged();

    return successCount;
  }

  Future<void> _backupUnsyncedAllowanceItemsBestEffort() async {
    if (_uid == null) return;

    List<AllowanceItem> items;
    try {
      items = await DatabaseHelper.instance.getUnsyncedAllowanceItems();
    } catch (e) {
      debugPrint('FirebaseHelper: Failed to load unsynced allowance items: $e');
      return;
    }

    if (items.isEmpty) return;

    final userDoc = _bossScopeDoc(_uid!);
    final allowanceCollection = userDoc.collection('allowance_items');

    for (final item in items) {
      try {
        final data = <String, dynamic>{
          ...item.toMap(),
          'sync_status': 1,
        };
        await allowanceCollection.doc(item.id).set(data, SetOptions(merge: true));
        await DatabaseHelper.instance.markAllowanceItemAsSynced(item.id);
      } catch (e) {
        // 这个流程不影响主业务备份结果，仅提供额外备份时机。
        debugPrint(
            'FirebaseHelper: Failed to backup allowance item ${item.id}: $e');
      }
    }
  }

  Future<void> _backupUnsyncedSalaryHistoryBestEffort() async {
    if (_uid == null) return;

    List<SalaryHistory> items;
    try {
      items = await DatabaseHelper.instance.getUnsyncedSalaryHistory();
    } catch (e) {
      debugPrint('FirebaseHelper: Failed to load unsynced salary history: $e');
      return;
    }
    if (items.isEmpty) return;

    final userDoc = _bossScopeDoc(_uid!);
    final collection = userDoc.collection('salary_history');

    for (final item in items) {
      try {
        final data = <String, dynamic>{
          ...item.toMap(),
          'sync_status': 1,
        };
        await collection.doc(item.id).set(data, SetOptions(merge: true));
        await DatabaseHelper.instance.markSalaryHistoryAsSynced(item.id);
      } catch (e) {
        debugPrint(
            'FirebaseHelper: Failed to backup salary history ${item.id}: $e');
      }
    }
  }

  Future<void> _backupUnsyncedLeaveLedgerBestEffort() async {
    if (_uid == null) return;

    List<LeaveLedgerEntry> items;
    try {
      items = await DatabaseHelper.instance.getUnsyncedLeaveLedgerEntries();
    } catch (e) {
      debugPrint('FirebaseHelper: Failed to load unsynced leave_ledger: $e');
      return;
    }
    if (items.isEmpty) return;

    final userDoc = _bossScopeDoc(_uid!);
    final collection = userDoc.collection('leave_ledger');

    for (final item in items) {
      try {
        final data = <String, dynamic>{
          ...item.toMap(),
          'sync_status': 1,
        };
        await collection.doc(item.id).set(data, SetOptions(merge: true));
        await DatabaseHelper.instance.markLeaveLedgerAsSynced(item.id);
      } catch (e) {
        debugPrint(
            'FirebaseHelper: Failed to backup leave_ledger ${item.id}: $e');
      }
    }
  }

  Future<void> _uploadRecord(WorkRecord record) async {
    if (_uid == null) return;

    // Path: users/{uid}/work_records/{record_id}
    final userDoc = _bossScopeDoc(_uid!);
    final recordsCollection = userDoc.collection('work_records');

    debugPrint('[FIRESTORE_OP_UPLOAD] Uploading record ${record.id}');

    // Keep cloud payload aligned with local WorkRecord schema.
    final data = <String, dynamic>{
      ...record.toMap(),
      'sync_status': 1, // Mark as synced in cloud
    };

    try {
      // 删除和修改都走 upsert，同步状态字段由 payload 控制。
      await recordsCollection.doc(record.id).set(data, SetOptions(merge: true));

      // Mark as synced locally only after successful upload
      await DatabaseHelper.instance.markAsSynced(record.id);
    } catch (e) {
      debugPrint('Error uploading to Firestore: $e');
      rethrow;
    }
  }

  /// 从云端拉取并写入本地。登录 / Pro 门禁由 [CloudRestore] 统一处理。
  Future<Map<String, int>> restoreFromCloudManual({
    BuildContext? context,
    void Function(double progress)? onProgress,
  }) async {
    onProgress?.call(0);

    if (_uid == null) {
      debugPrint('FirebaseHelper: No user logged in, skipping restore.');
      return {
        'workRecords': 0,
        'allowanceItems': 0,
        'salaryHistory': 0,
        'leaveLedger': 0,
      };
    }

    var restoredWorkRecords = 0;
    var restoredAllowanceItems = 0;
    var restoredSalaryHistory = 0;
    var restoredLeaveLedger = 0;

    try {
      final userDoc = _bossScopeDoc(_uid!);

      final workRecordsSnapshot =
          await userDoc.collection('work_records').get();
      final allowanceItemsSnapshot =
          await userDoc.collection('allowance_items').get();
      final salaryHistorySnapshot =
          await userDoc.collection('salary_history').get();
      final leaveLedgerSnapshot =
          await userDoc.collection('leave_ledger').get();
      final totalItems = workRecordsSnapshot.docs.length +
          allowanceItemsSnapshot.docs.length +
          salaryHistorySnapshot.docs.length +
          leaveLedgerSnapshot.docs.length;
      var processedItems = 0;

      void updateProgress() {
        if (totalItems <= 0) {
          onProgress?.call(1);
          return;
        }
        final value = processedItems / totalItems;
        onProgress?.call(value.clamp(0, 1));
      }

      if (totalItems == 0) {
        onProgress?.call(1);
      }

      for (final doc in workRecordsSnapshot.docs) {
        try {
          final map = doc.data();
          map['id'] ??= doc.id;
          map['sync_status'] = 1;
          final record = WorkRecord.fromMap(map);
          final localRecord =
              await DatabaseHelper.instance.getRecordById(record.id);
          if (localRecord == null || localRecord.syncStatus == 1) {
            await DatabaseHelper.instance.insertOrReplaceRecord(record);
            restoredWorkRecords++;
          }
        } catch (e) {
          debugPrint(
              'FirebaseHelper: Failed to restore work record ${doc.id}: $e');
        } finally {
          processedItems++;
          updateProgress();
        }
      }
      for (final doc in allowanceItemsSnapshot.docs) {
        try {
          final map = doc.data();
          map['id'] ??= doc.id;
          map['sync_status'] = 1;
          final item = AllowanceItem.fromMap(map);
          final localItem =
              await DatabaseHelper.instance.getAllowanceItemById(item.id);
          if (localItem == null || localItem.syncStatus == 1) {
            await DatabaseHelper.instance.insertOrReplaceAllowanceItem(item);
            restoredAllowanceItems++;
          }
        } catch (e) {
          debugPrint(
              'FirebaseHelper: Failed to restore allowance item ${doc.id}: $e');
        } finally {
          processedItems++;
          updateProgress();
        }
      }
      for (final doc in salaryHistorySnapshot.docs) {
        try {
          final map = doc.data();
          map['id'] ??= doc.id;
          map['sync_status'] = 1;
          final item = SalaryHistory.fromMap(map);
          final localItem =
              await DatabaseHelper.instance.getSalaryHistoryById(item.id);
          if (localItem == null || localItem.syncStatus == 1) {
            await DatabaseHelper.instance.insertOrReplaceSalaryHistory(item);
            restoredSalaryHistory++;
          }
        } catch (e) {
          debugPrint(
              'FirebaseHelper: Failed to restore salary history ${doc.id}: $e');
        } finally {
          processedItems++;
          updateProgress();
        }
      }
      for (final doc in leaveLedgerSnapshot.docs) {
        try {
          final map = doc.data();
          map['id'] ??= doc.id;
          map['sync_status'] = 1;
          final item = LeaveLedgerEntry.fromMap(map);
          final localItem =
              await DatabaseHelper.instance.getLeaveLedgerById(item.id);
          if (localItem == null || localItem.syncStatus == 1) {
            await DatabaseHelper.instance
                .insertOrReplaceLeaveLedgerEntry(item);
            restoredLeaveLedger++;
          }
        } catch (e) {
          debugPrint(
              'FirebaseHelper: Failed to restore leave_ledger ${doc.id}: $e');
        } finally {
          processedItems++;
          updateProgress();
        }
      }
      onProgress?.call(1);
    } catch (e) {
      final c = context;
      if (c != null && c.mounted) {
        final l10n = AppLocalizations.of(c);
        if (l10n != null) {
          ToastHelper.showError(c, l10n.msgBackupFailed(e.toString()));
        }
      }
      rethrow;
    }

    return {
      'workRecords': restoredWorkRecords,
      'allowanceItems': restoredAllowanceItems,
      'salaryHistory': restoredSalaryHistory,
      'leaveLedger': restoredLeaveLedger,
    };
  }

  /// 删除用户云端数据（各业务子集合及 users 文档）。
  Future<void> deleteUserCloudData(String uid) async {
    final userDoc = _firestore.collection('users').doc(uid);
    // 老板版：删除所有员工及门店范围的云端备份
    final employeeDocs = await userDoc.collection('boss_employees').get();
    for (final e in employeeDocs.docs) {
      await _deleteCollection(e.reference.collection('work_records'));
      await _deleteCollection(e.reference.collection('allowance_items'));
      await _deleteCollection(e.reference.collection('salary_history'));
      await _deleteCollection(e.reference.collection('leave_ledger'));
      await e.reference.delete();
    }
    final storeDoc = userDoc.collection('boss_store').doc('root');
    await _deleteCollection(storeDoc.collection('work_records'));
    await _deleteCollection(storeDoc.collection('allowance_items'));
    await _deleteCollection(storeDoc.collection('salary_history'));
    await _deleteCollection(storeDoc.collection('leave_ledger'));
    await storeDoc.delete();
    await _deleteCollection(userDoc.collection('work_records'));
    await _deleteCollection(userDoc.collection('allowance_items'));
    await _deleteCollection(userDoc.collection('salary_history'));
    await _deleteCollection(userDoc.collection('leave_ledger'));
    await userDoc.delete();
  }

  Future<void> _deleteCollection(CollectionReference collection) async {
    const batchSize = 100;
    while (true) {
      final snapshot = await collection.limit(batchSize).get();
      if (snapshot.docs.isEmpty) break;

      final batch = _firestore.batch();
      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    }
  }
}
