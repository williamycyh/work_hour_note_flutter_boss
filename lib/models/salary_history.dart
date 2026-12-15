import 'package:uuid/uuid.dart';

/// 薪资履历：记录某日起生效的公司名 / 月薪 / 时薪（含时薪工作）。
class SalaryHistory {
  /// 设置页保存（公司名 + 月薪 + 全局时薪）。
  static const String entryTypeMonthly = 'monthly';

  /// 时薪店保存（店 + 时薪）。
  static const String entryTypeHourlyJob = 'hourly_job';

  final String id;
  final String entryType;
  final String? companyName;
  final double? monthlySalary;
  final double? hourlyWage;
  final String? jobId;
  final String? jobName;
  /// `yyyy-MM-dd`
  final String effectiveFrom;
  final int createdAt;
  final int updatedAt;
  final int isDeleted;
  final int syncStatus;

  SalaryHistory({
    String? id,
    String? entryType,
    this.companyName,
    this.monthlySalary,
    this.hourlyWage,
    this.jobId,
    this.jobName,
    required this.effectiveFrom,
    int? createdAt,
    int? updatedAt,
    this.isDeleted = 0,
    this.syncStatus = 0,
  })  : id = id ?? const Uuid().v4(),
        entryType = entryType ??
            inferEntryType(jobId: jobId, jobName: jobName),
        createdAt = createdAt ?? DateTime.now().millisecondsSinceEpoch,
        updatedAt = updatedAt ?? DateTime.now().millisecondsSinceEpoch;

  bool get isHourlyJobEntry => entryType == entryTypeHourlyJob;

  bool get isMonthlyEntry => entryType == entryTypeMonthly;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'entry_type': entryType,
      'company_name': companyName,
      'monthly_salary': monthlySalary,
      'hourly_wage': hourlyWage,
      'job_id': jobId,
      'job_name': jobName,
      'effective_from': effectiveFrom,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'is_deleted': isDeleted,
      'sync_status': syncStatus,
    };
  }

  factory SalaryHistory.fromMap(Map<String, dynamic> map) {
    final jobId = map['job_id']?.toString();
    final jobName = map['job_name']?.toString();
    return SalaryHistory(
      id: map['id']?.toString(),
      entryType: resolveEntryType(
        raw: map['entry_type']?.toString(),
        jobId: jobId,
        jobName: jobName,
      ),
      companyName: map['company_name']?.toString(),
      monthlySalary: _toDouble(map['monthly_salary']),
      hourlyWage: _toDouble(map['hourly_wage']),
      jobId: jobId,
      jobName: jobName,
      effectiveFrom: map['effective_from']?.toString() ?? '',
      createdAt: _toInt(map['created_at']),
      updatedAt: _toInt(map['updated_at']),
      isDeleted: _toInt(map['is_deleted']) ?? 0,
      syncStatus: _toInt(map['sync_status']) ?? 0,
    );
  }

  /// 旧数据无 `entry_type`：有店 id/店名 → 时薪店，否则 → 月薪。
  static String inferEntryType({String? jobId, String? jobName}) {
    final id = (jobId ?? '').trim();
    final name = (jobName ?? '').trim();
    if (id.isNotEmpty || name.isNotEmpty) return entryTypeHourlyJob;
    return entryTypeMonthly;
  }

  static String resolveEntryType({
    String? raw,
    String? jobId,
    String? jobName,
  }) {
    final t = (raw ?? '').trim();
    if (t == entryTypeMonthly || t == entryTypeHourlyJob) return t;
    return inferEntryType(jobId: jobId, jobName: jobName);
  }

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString());
  }

  /// 在 [entries] 中取 `effective_from <= asOf` 且未删除的最新一条。
  ///
  /// [jobId] 为 null：只看月薪履历。
  /// [jobId] 非空：只看该时薪工作。
  static SalaryHistory? findApplicable({
    required List<SalaryHistory> entries,
    required DateTime asOf,
    String? jobId,
  }) {
    final asOfKey = formatEffectiveDate(asOf);
    final wantJob = (jobId ?? '').trim();

    SalaryHistory? best;
    for (final e in entries) {
      if (e.isDeleted == 1) continue;
      if (e.effectiveFrom.isEmpty || e.effectiveFrom.compareTo(asOfKey) > 0) {
        continue;
      }
      if (wantJob.isEmpty) {
        if (!e.isMonthlyEntry) continue;
      } else {
        if (!e.isHourlyJobEntry) continue;
        if ((e.jobId ?? '').trim() != wantJob) continue;
      }
      if (best == null) {
        best = e;
        continue;
      }
      final cmp = e.effectiveFrom.compareTo(best.effectiveFrom);
      if (cmp > 0 || (cmp == 0 && e.createdAt >= best.createdAt)) {
        best = e;
      }
    }
    return best;
  }

  static String formatEffectiveDate(DateTime date) {
    final d = DateTime(date.year, date.month, date.day);
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  static DateTime? parseEffectiveDate(String raw) {
    final parts = raw.split('-');
    if (parts.length != 3) return null;
    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final d = int.tryParse(parts[2]);
    if (y == null || m == null || d == null) return null;
    return DateTime(y, m, d);
  }
}
