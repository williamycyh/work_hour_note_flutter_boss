import 'package:flutter/foundation.dart';

/// 本地待云端备份数量可能变化时 +1（增删改 / 标记已同步后）。
/// 「我的」与设置页监听后刷新「立即云端备份」旁的未备份文案。
class BackupStatusNotifier {
  BackupStatusNotifier._();

  static final ValueNotifier<int> revision = ValueNotifier<int>(0);

  static void notifyChanged() {
    revision.value++;
  }
}
