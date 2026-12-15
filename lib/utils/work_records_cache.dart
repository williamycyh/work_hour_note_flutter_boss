import 'package:flutter/foundation.dart';
import '../models/work_record.dart';

class WorkRecordsCache {
  static final instance = WorkRecordsCache._();
  WorkRecordsCache._();

  final notifier = ValueNotifier<List<WorkRecord>>([]);

  List<WorkRecord> get records => notifier.value;

  void set(List<WorkRecord> records) {
    notifier.value = List.unmodifiable(records);
  }

  void upsert(WorkRecord record) {
    final list = List<WorkRecord>.from(notifier.value);
    final idx = list.indexWhere((r) => r.id == record.id);
    if (idx >= 0) {
      list[idx] = record;
    } else {
      list.add(record);
    }
    notifier.value = List.unmodifiable(list);
  }

  void remove(String id) {
    notifier.value = List.unmodifiable(
      notifier.value.where((r) => r.id != id).toList(),
    );
  }
}
