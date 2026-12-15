import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_localizations.dart';
import 'app_colors.dart';

class ShiftStore {
  ShiftStore._();

  static const String _keyAllShiftIds = 'shift_all_ids';
  static const String _keyEnabledShiftIds = 'shift_enabled_ids';
  static const String _keyCustomShiftNamesJson = 'shift_custom_names_json';
  static const String _keyShiftColorsJson = 'shift_colors_json';
  static const String _keyShiftDefaultStartJson = 'shift_default_start_json';
  static const String _keyShiftDefaultEndJson = 'shift_default_end_json';

  /// Exposed for AI tools matching free-text shift names without BuildContext.
  static String get customShiftNamesPrefsKey => _keyCustomShiftNamesJson;

  // legacy keys (label list)
  static const String _legacyKeyAll = 'shift_all_list';
  static const String _legacyKeyEnabled = 'shift_enabled_list';

  static const String idMorning = 'morning';
  static const String idMid = 'mid';
  static const String idNight = 'night';
  static const String idOvernight = 'overnight';
  static const String idRest = 'rest';
  static const String idDay = 'day';

  static const List<String> builtinIds = [
    idMorning,
    idMid,
    idNight,
    idOvernight,
    idRest,
    idDay,
  ];

  static const Map<String, int> _builtinColorValues = {
    // AppColors.primary = 0xFF636AE8
    idMorning: 0xFF636AE8,
    idMid: 0xFF64B5F6,
    // 晚班：更深偏黄
    idNight: 0xFFF59E0B,
    // 夜班：更深偏红
    idOvernight: 0xFFDC2626,
    idRest: 0xFF22C3AA,
    idDay: 0xFF0EA5E9,
  };

  static Future<ShiftConfig> load(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final l10n = AppLocalizations.of(context)!;

    await _migrateIfNeeded(prefs: prefs, l10n: l10n);

    final allIds = prefs.getStringList(_keyAllShiftIds) ?? <String>[];
    final enabledIds = prefs.getStringList(_keyEnabledShiftIds) ?? <String>[];

    final customNames = _decodeStringMap(prefs.getString(_keyCustomShiftNamesJson));
    final colors = _decodeIntMap(prefs.getString(_keyShiftColorsJson));
    final defaultStarts =
        _decodeStringMap(prefs.getString(_keyShiftDefaultStartJson));
    final defaultEnds =
        _decodeStringMap(prefs.getString(_keyShiftDefaultEndJson));

    final normalized = _ensureDefaults(
      l10n: l10n,
      allIds: allIds,
      enabledIds: enabledIds,
      customNames: customNames,
      colors: colors,
      defaultStarts: defaultStarts,
      defaultEnds: defaultEnds,
    );

    // persist any normalization so other pages see it immediately
    await save(prefs, normalized);
    return normalized;
  }

  static Future<void> save(SharedPreferences prefs, ShiftConfig config) async {
    await prefs.setStringList(_keyAllShiftIds, config.allShiftIds);
    await prefs.setStringList(_keyEnabledShiftIds, config.enabledShiftIds);
    await prefs.setString(_keyCustomShiftNamesJson, jsonEncode(config.customShiftNames));
    await prefs.setString(_keyShiftColorsJson, jsonEncode(config.shiftColorValues));
    await prefs.setString(
      _keyShiftDefaultStartJson,
      jsonEncode(config.shiftDefaultStartTimes),
    );
    await prefs.setString(
      _keyShiftDefaultEndJson,
      jsonEncode(config.shiftDefaultEndTimes),
    );
  }

  static String labelForId(AppLocalizations l10n, ShiftConfig config, String id) {
    switch (id) {
      case idMorning:
        return l10n.shiftMorning;
      case idMid:
        return l10n.shiftMid;
      case idNight:
        return l10n.shiftNight;
      case idOvernight:
        return l10n.shiftOvernight;
      case idRest:
        return l10n.shiftRest;
      case idDay:
        return l10n.shiftDay;
      default:
        return config.customShiftNames[id] ?? id;
    }
  }

  static Color colorForId(ShiftConfig config, String id) {
    final value = config.shiftColorValues[id];
    if (value != null) return Color(value);
    return AppColors.primary;
  }

  /// 班别默认上班时间；未设置返回 null。
  static TimeOfDay? defaultStartTimeForId(ShiftConfig config, String id) {
    return parseTimeOfDay(config.shiftDefaultStartTimes[id]);
  }

  /// 班别默认下班时间；未设置返回 null。
  static TimeOfDay? defaultEndTimeForId(ShiftConfig config, String id) {
    return parseTimeOfDay(config.shiftDefaultEndTimes[id]);
  }

  static TimeOfDay? parseTimeOfDay(String? raw) {
    final s = (raw ?? '').trim();
    if (s.isEmpty) return null;
    final parts = s.split(':');
    if (parts.length != 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null) return null;
    if (h < 0 || h > 23 || m < 0 || m > 59) return null;
    return TimeOfDay(hour: h, minute: m);
  }

  static String formatTimeOfDay(TimeOfDay time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  /// 排班管理中已勾选（启用）的班别，顺序与 [ShiftConfig.allShiftIds] 一致。
  static List<String> enabledIdsInOrder(ShiftConfig config) {
    final enabled = config.enabledShiftIds.toSet();
    return config.allShiftIds.where(enabled.contains).toList();
  }

  static ShiftConfig _ensureDefaults({
    required AppLocalizations l10n,
    required List<String> allIds,
    required List<String> enabledIds,
    required Map<String, String> customNames,
    required Map<String, int> colors,
    Map<String, String> defaultStarts = const {},
    Map<String, String> defaultEnds = const {},
  }) {
    final List<String> normalizedAll = [
      ...builtinIds,
      ...allIds.where((e) => !builtinIds.contains(e)),
    ].toSet().toList();

    // keep order: builtin first, then others
    final List<String> orderedAll = [
      ...builtinIds.where(normalizedAll.contains),
      ...normalizedAll.where((e) => !builtinIds.contains(e)),
    ];

    // default enabled: first 6
    final Set<String> enabledSet = enabledIds.isEmpty
        ? orderedAll.take(6).toSet()
        : enabledIds.where(orderedAll.contains).toSet();

    // ensure builtin colors always exist
    final Map<String, int> normalizedColors = Map<String, int>.from(colors);
    for (final entry in _builtinColorValues.entries) {
      normalizedColors[entry.key] = entry.value;
    }
    // ensure custom shifts have a stable auto color
    for (final id in orderedAll) {
      normalizedColors.putIfAbsent(id, () => _autoColorValueForId(id));
    }

    // drop names for builtin ids (they come from l10n)
    final Map<String, String> normalizedNames = Map<String, String>.from(customNames)
      ..removeWhere((key, _) => builtinIds.contains(key));

    final known = orderedAll.toSet();
    final Map<String, String> normalizedStarts = {
      for (final e in defaultStarts.entries)
        if (known.contains(e.key) && parseTimeOfDay(e.value) != null)
          e.key: formatTimeOfDay(parseTimeOfDay(e.value)!),
    };
    final Map<String, String> normalizedEnds = {
      for (final e in defaultEnds.entries)
        if (known.contains(e.key) && parseTimeOfDay(e.value) != null)
          e.key: formatTimeOfDay(parseTimeOfDay(e.value)!),
    };

    return ShiftConfig(
      allShiftIds: orderedAll,
      enabledShiftIds: enabledSet.toList(),
      customShiftNames: normalizedNames,
      shiftColorValues: normalizedColors,
      shiftDefaultStartTimes: normalizedStarts,
      shiftDefaultEndTimes: normalizedEnds,
    );
  }

  static int _autoColorValueForId(String id) {
    final int hash = id.hashCode & 0x7fffffff;
    final double hue = (hash % 360).toDouble();
    final hsv = HSVColor.fromAHSV(1, hue, 0.55, 0.85);
    return hsv.toColor().value;
  }

  static Map<String, String> _decodeStringMap(String? jsonString) {
    if (jsonString == null || jsonString.trim().isEmpty) return {};
    try {
      final raw = jsonDecode(jsonString);
      if (raw is Map) {
        return raw.map((k, v) => MapEntry(k.toString(), v.toString()));
      }
    } catch (_) {}
    return {};
  }

  static Map<String, int> _decodeIntMap(String? jsonString) {
    if (jsonString == null || jsonString.trim().isEmpty) return {};
    try {
      final raw = jsonDecode(jsonString);
      if (raw is Map) {
        return raw.map((k, v) => MapEntry(k.toString(), (v as num).toInt()));
      }
    } catch (_) {}
    return {};
  }

  static Future<void> _migrateIfNeeded({
    required SharedPreferences prefs,
    required AppLocalizations l10n,
  }) async {
    // If new keys already exist, skip migration.
    if (prefs.containsKey(_keyAllShiftIds) || prefs.containsKey(_keyEnabledShiftIds)) {
      return;
    }

    final legacyAll = prefs.getStringList(_legacyKeyAll);
    final legacyEnabled = prefs.getStringList(_legacyKeyEnabled);

    if (legacyAll == null && legacyEnabled == null) {
      // initialize defaults
      final config = _ensureDefaults(
        l10n: l10n,
        allIds: const [],
        enabledIds: const [],
        customNames: const {},
        colors: const {},
      );
      await save(prefs, config);
      return;
    }

    // Map legacy labels -> ids. Builtins recognized by current locale labels.
    final builtinLabelToId = <String, String>{
      l10n.shiftMorning: idMorning,
      l10n.shiftMid: idMid,
      l10n.shiftNight: idNight,
      l10n.shiftOvernight: idOvernight,
      l10n.shiftRest: idRest,
      l10n.shiftDay: idDay,
    };

    final allLabels = legacyAll ?? <String>[];
    final enabledLabels = legacyEnabled ?? <String>[];

    final List<String> allIds = [];
    final Map<String, String> customNames = {};

    int customIndex = 0;
    String newCustomId() => 'custom_${DateTime.now().millisecondsSinceEpoch}_${customIndex++}';

    for (final label in allLabels) {
      final builtinId = builtinLabelToId[label];
      if (builtinId != null) {
        allIds.add(builtinId);
      } else {
        final id = newCustomId();
        allIds.add(id);
        customNames[id] = label;
      }
    }

    final List<String> enabledIds = enabledLabels.map((label) {
      final builtinId = builtinLabelToId[label];
      if (builtinId != null) return builtinId;
      // best-effort: find custom id by label
      final entry = customNames.entries.firstWhere(
        (e) => e.value == label,
        orElse: () => const MapEntry('', ''),
      );
      return entry.key.isEmpty ? '' : entry.key;
    }).where((id) => id.isNotEmpty).toList();

    final config = _ensureDefaults(
      l10n: l10n,
      allIds: allIds,
      enabledIds: enabledIds,
      customNames: customNames,
      colors: const {},
    );
    await save(prefs, config);
  }
}

class ShiftConfig {
  final List<String> allShiftIds;
  final List<String> enabledShiftIds;
  final Map<String, String> customShiftNames;
  final Map<String, int> shiftColorValues;
  /// 班别默认上班时间，值格式 `HH:mm`；未设置的班别不在 map 里。
  final Map<String, String> shiftDefaultStartTimes;
  /// 班别默认下班时间，值格式 `HH:mm`；未设置的班别不在 map 里。
  final Map<String, String> shiftDefaultEndTimes;

  const ShiftConfig({
    required this.allShiftIds,
    required this.enabledShiftIds,
    required this.customShiftNames,
    required this.shiftColorValues,
    this.shiftDefaultStartTimes = const {},
    this.shiftDefaultEndTimes = const {},
  });

  ShiftConfig copyWith({
    List<String>? allShiftIds,
    List<String>? enabledShiftIds,
    Map<String, String>? customShiftNames,
    Map<String, int>? shiftColorValues,
    Map<String, String>? shiftDefaultStartTimes,
    Map<String, String>? shiftDefaultEndTimes,
  }) {
    return ShiftConfig(
      allShiftIds: allShiftIds ?? this.allShiftIds,
      enabledShiftIds: enabledShiftIds ?? this.enabledShiftIds,
      customShiftNames: customShiftNames ?? this.customShiftNames,
      shiftColorValues: shiftColorValues ?? this.shiftColorValues,
      shiftDefaultStartTimes:
          shiftDefaultStartTimes ?? this.shiftDefaultStartTimes,
      shiftDefaultEndTimes: shiftDefaultEndTimes ?? this.shiftDefaultEndTimes,
    );
  }
}

