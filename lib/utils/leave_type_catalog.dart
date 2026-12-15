import 'package:flutter_note_app/l10n/app_localizations.dart';

import '../db/pref_helper.dart';
import '../models/custom_leave_type.dart';
import '../region/region_factory.dart';
import 'constants.dart';

/// 假别条目（内置或自建）。
class LeaveTypeDef {
  final int id;
  final bool isBuiltIn;
  final bool isPaid;
  final String? customName;

  const LeaveTypeDef({
    required this.id,
    required this.isBuiltIn,
    required this.isPaid,
    this.customName,
  });

  String label(AppLocalizations l10n) {
    if (!isBuiltIn) {
      final n = customName?.trim() ?? '';
      return n;
    }
    return RegionFactory.current.leaveTypeLabel(l10n, id);
  }
}

/// 假别统一入口：内置（代码）+ 自建（prefs）。
///
/// 记假选择、扣薪设定、展示名称都通过这里取，避免各处写死 2/3/4。
class LeaveTypeCatalog {
  LeaveTypeCatalog._();

  static const int customIdStart = CustomLeaveType.idStart;

  static final PrefHelper _prefs = PrefHelper();
  static List<CustomLeaveType> _all = const [];
  static bool _loaded = false;

  static List<CustomLeaveType> get _active =>
      _all.where((e) => !e.deleted).toList();

  static Future<void> ensureLoaded() async {
    if (_loaded) return;
    await reload();
  }

  static Future<void> reload() async {
    _all = await _prefs.getCustomLeaveTypes(includeDeleted: true);
    _loaded = true;
  }

  /// 记假可选：预置（与现网一致）+ 自建未删
  static Future<List<LeaveTypeDef>> all() async {
    await ensureLoaded();
    return allSync();
  }

  static List<LeaveTypeDef> allSync() {
    final list = <LeaveTypeDef>[];
    for (final id in Constants.selectableLeaveTypes()) {
      list.add(LeaveTypeDef(
        id: id,
        isBuiltIn: true,
        isPaid: _isBuiltInPaid(id),
      ));
    }
    final customs = [..._active]
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    for (final c in customs) {
      list.add(LeaveTypeDef(
        id: c.id,
        isBuiltIn: false,
        isPaid: c.paid,
        customName: c.name,
      ));
    }
    return list;
  }

  /// 可配置按小时扣薪的假别（无薪）
  static Future<List<LeaveTypeDef>> deductible() async {
    final list = await all();
    return list.where((e) => !e.isPaid).toList();
  }

  static List<LeaveTypeDef> deductibleSync() =>
      allSync().where((e) => !e.isPaid).toList();

  static String label(AppLocalizations l10n, int? leaveType) {
    if (leaveType == null) return '';
    if (leaveType >= customIdStart) {
      for (final c in _all) {
        if (c.id == leaveType) return c.name;
      }
      return '';
    }
    return RegionFactory.current.leaveTypeLabel(l10n, leaveType);
  }

  static bool _isBuiltInPaid(int? leaveType) =>
      leaveType == Constants.leavePaid ||
      leaveType == Constants.leaveSpecial ||
      leaveType == Constants.leaveCompensatory;

  static bool isPaid(int? leaveType) {
    if (leaveType == null) return false;
    if (_isBuiltInPaid(leaveType)) return true;
    if (leaveType >= customIdStart) {
      // 缓存未加载时宁可先当有薪，避免把自建有薪误扣成无薪
      if (!_loaded) return true;
      for (final c in _all) {
        if (c.id == leaveType) return c.paid;
      }
    }
    return false;
  }

  static bool isCustom(int leaveType) => leaveType >= customIdStart;

  static Future<int> add({
    required String name,
    bool isPaid = false,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) throw ArgumentError('empty name');
    await ensureLoaded();
    for (final c in _active) {
      if (c.name == trimmed) throw StateError('duplicate');
    }
    final now = DateTime.now().millisecondsSinceEpoch;
    var maxId = customIdStart - 1;
    for (final c in _all) {
      if (c.id > maxId) maxId = c.id;
    }
    final nextId = maxId < customIdStart ? customIdStart : maxId + 1;
    final created = CustomLeaveType(
      id: nextId,
      name: trimmed,
      isPaid: isPaid ? 1 : 0,
      sortOrder: _active.length,
      createdAt: now,
      updatedAt: now,
    );
    final next = [..._all, created];
    await _prefs.saveCustomLeaveTypes(next);
    _all = next;
    _loaded = true;
    return nextId;
  }

  static Future<void> delete(int id) async {
    if (!isCustom(id)) throw ArgumentError('not custom');
    await ensureLoaded();
    final now = DateTime.now().millisecondsSinceEpoch;
    final next = _all
        .map((c) =>
            c.id == id ? c.copyWith(isDeleted: 1, updatedAt: now) : c)
        .toList();
    await _prefs.saveCustomLeaveTypes(next);
    _all = next;
    _loaded = true;
  }
}
