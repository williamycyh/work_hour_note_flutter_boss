import 'package:uuid/uuid.dart';

/// 假期台账：特休发放、加班兑补休等「进账」流水。
/// 请假使用仍记在 [WorkRecord]（leave_type / leave_duration）。
class LeaveLedgerEntry {
  static const String typeSpecialGrant = 'special_grant';
  static const String typeCompConvert = 'comp_convert';

  final String id;
  final String entryType;
  /// 增加的假时数（分钟，正数）
  final int minutes;
  /// 相关日期 `yyyy-MM-dd`（加班日 / 发放日）
  final String entryDate;
  /// 特休所属年度；补休兑换可为空
  final int? year;
  /// 关联加班 work_records.id（兑换用）
  final String? refRecordId;
  final int createdAt;
  final int updatedAt;
  final int isDeleted;
  final int syncStatus;

  LeaveLedgerEntry({
    String? id,
    required this.entryType,
    required this.minutes,
    required this.entryDate,
    this.year,
    this.refRecordId,
    int? createdAt,
    int? updatedAt,
    this.isDeleted = 0,
    this.syncStatus = 0,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now().millisecondsSinceEpoch,
        updatedAt = updatedAt ?? DateTime.now().millisecondsSinceEpoch;

  Map<String, dynamic> toMap() => {
        'id': id,
        'entry_type': entryType,
        'minutes': minutes,
        'entry_date': entryDate,
        'year': year,
        'ref_record_id': refRecordId,
        'created_at': createdAt,
        'updated_at': updatedAt,
        'is_deleted': isDeleted,
        'sync_status': syncStatus,
      };

  factory LeaveLedgerEntry.fromMap(Map<String, dynamic> map) {
    return LeaveLedgerEntry(
      id: map['id']?.toString(),
      entryType: map['entry_type']?.toString() ?? '',
      minutes: (map['minutes'] as num?)?.toInt() ?? 0,
      entryDate: map['entry_date']?.toString() ?? '',
      year: (map['year'] as num?)?.toInt(),
      refRecordId: map['ref_record_id']?.toString(),
      createdAt: (map['created_at'] as num?)?.toInt() ?? 0,
      updatedAt: (map['updated_at'] as num?)?.toInt() ?? 0,
      isDeleted: (map['is_deleted'] as num?)?.toInt() ?? 0,
      syncStatus: (map['sync_status'] as num?)?.toInt() ?? 0,
    );
  }

  static String formatDate(DateTime date) =>
      date.toIso8601String().split('T').first;
}
