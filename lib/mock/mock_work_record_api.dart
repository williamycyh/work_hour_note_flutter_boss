import 'package:flutter/foundation.dart';

import '../db/database_helper.dart';
import '../models/work_record.dart';

/// 将线上下载的 Firestore 样例写入本地 SQLite，便于在 App 内查看展示效果。
class MockWorkRecordApi {
  MockWorkRecordApi._();

  static final MockWorkRecordApi instance = MockWorkRecordApi._();

  /// 你提供的 Firestore 文档（字段与线上一致）。
  static Map<String, dynamic> sampleFirestoreDocument() {
    return Map<String, dynamic>.from(_sample);
  }

  /// 写入本地 `work_records` 表（同 id 会覆盖）。
  Future<void> importSampleToLocal() async {
    final record = WorkRecord.fromMap(sampleFirestoreDocument());
    await DatabaseHelper.instance.insertOrReplaceRecord(record);
    debugPrint('MockWorkRecordApi: imported ${record.id} (${record.date})');
  }

  static const Map<String, dynamic> _sample = {
    'id': 'd17a9a61-125f-48c2-98ff-36201d6c95e8',
    'date': '2026-05-27',
    'start_time': '08:30',
    'end_time': '17:30',
    'duration': 480,
    'remark': '',
    'system_type': 3,
    'jobname': '旭舟科技',
    'work_day_type': null,
    'overtime_duration': 0,
    'monthly_salary': null,
    'hourly_wage': 196.0,
    'overtime_hourly_wage': 196.0,
    'normal_wage_formula': 'NT\$196 × 8',
    'normal_wage': 1568.0,
    'overtime_wage_formula': '',
    'overtime_wage': 0.0,
    'clock_in_location': null,
    'clock_out_location': null,
    'is_emergency': null,
    'shift_text': null,
    'leave_type': null,
    'leave_duration': null,
    'leave_deduction_amount': null,
    'required_hours': 480,
    'color_value': 4284705512,
    'created_at': 1779822889315,
    'updated_at': 1779823005529,
    'is_deleted': 0,
    'sync_status': 1,
  };
}
