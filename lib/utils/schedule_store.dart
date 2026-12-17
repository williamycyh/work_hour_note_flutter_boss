import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../region/region_factory.dart';
import 'shift_store.dart';

/// 排班规则和某一天的例外。不写入工时记录。
class ScheduleStore {
  ScheduleStore._();

  static const _key = 'schedule_roster_v1';

  static Future<ScheduleRoster> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return ScheduleRoster.empty;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return ScheduleRoster.empty;
      return ScheduleRoster.fromJson(decoded);
    } catch (_) {
      return ScheduleRoster.empty;
    }
  }

  static Future<void> save(ScheduleRoster roster) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(roster.toJson()));
  }

  /// 新建记工时用。没排班返回 null。两班只取第一班，时数是这段的应上班时数。
  static Future<ScheduleDayPrefill?> prefillFor(DateTime day) async {
    final plan = (await load()).resolve(day);
    if (!plan.scheduled) return null;
    return ScheduleDayPrefill(
      rest: plan.rest,
      shiftId: plan.rest ? null : plan.shiftId,
      minutes: plan.rest ? 0 : plan.minutes,
    );
  }
}

enum ScheduleMode { none, cycle, weekdays }

class ScheduleDayPrefill {
  const ScheduleDayPrefill({
    required this.rest,
    required this.minutes,
    this.shiftId,
  });

  final bool rest;
  final String? shiftId;
  final int minutes;
}

/// 某一天相对规则的改动。
/// [kind]：`work` 上班，`rest` 休息，`clear` 这天不排。
class ScheduleException {
  const ScheduleException({
    required this.kind,
    this.minutes,
    this.shiftId,
    this.shiftId2,
    this.startTime,
    this.endTime,
  });

  final String kind;
  final int? minutes;
  final String? shiftId;
  final String? shiftId2;

  /// 写入时的上下班时间快照 `HH:mm`；改班次模板不会改已写入的例外。
  final String? startTime;
  final String? endTime;

  Map<String, dynamic> toJson() => {
        'kind': kind,
        if (minutes != null) 'minutes': minutes,
        if (shiftId != null) 'shiftId': shiftId,
        if (shiftId2 != null) 'shiftId2': shiftId2,
        if (startTime != null) 'startTime': startTime,
        if (endTime != null) 'endTime': endTime,
      };

  static ScheduleException? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final kind = raw['kind'];
    if (kind is! String) return null;
    if (kind != 'work' && kind != 'rest' && kind != 'clear') return null;
    final minutes = raw['minutes'];
    final shiftId = raw['shiftId'];
    final shiftId2 = raw['shiftId2'];
    final startTime = raw['startTime'];
    final endTime = raw['endTime'];
    return ScheduleException(
      kind: kind,
      minutes: minutes is int ? minutes : null,
      shiftId: shiftId is String && shiftId.isNotEmpty ? shiftId : null,
      shiftId2: shiftId2 is String && shiftId2.isNotEmpty ? shiftId2 : null,
      startTime: startTime is String && startTime.isNotEmpty ? startTime : null,
      endTime: endTime is String && endTime.isNotEmpty ? endTime : null,
    );
  }
}

class DaySchedule {
  const DaySchedule({
    required this.scheduled,
    required this.rest,
    required this.minutes,
    required this.shiftId,
    this.shiftId2,
    this.startTime,
    this.endTime,
    required this.fromException,
  });

  final bool scheduled;
  final bool rest;
  final int minutes;
  final String? shiftId;
  final String? shiftId2;
  final String? startTime;
  final String? endTime;
  final bool fromException;

  static const none = DaySchedule(
    scheduled: false,
    rest: false,
    minutes: 0,
    shiftId: null,
    fromException: false,
  );
}

/// 周期里的一天：上班并指定班别，或休息。
class ScheduleSlot {
  const ScheduleSlot({required this.rest, this.shiftId, this.shiftId2});

  final bool rest;
  final String? shiftId;
  final String? shiftId2;

  Map<String, dynamic> toJson() => {
        'rest': rest,
        if (!rest && shiftId != null) 'shiftId': shiftId,
        if (!rest && shiftId2 != null) 'shiftId2': shiftId2,
      };

  static ScheduleSlot fromJson(Object? raw) {
    if (raw is! Map) return const ScheduleSlot(rest: true);
    if (raw['rest'] == true) return const ScheduleSlot(rest: true);
    final shiftId = raw['shiftId'];
    if (shiftId is String && shiftId.isNotEmpty) {
      final shiftId2 = raw['shiftId2'];
      return ScheduleSlot(
        rest: false,
        shiftId: shiftId,
        shiftId2: shiftId2 is String && shiftId2.isNotEmpty ? shiftId2 : null,
      );
    }
    return const ScheduleSlot(rest: true);
  }

  static List<ScheduleSlot> workThenRest({
    required int workDays,
    required int restDays,
    required String shiftId,
  }) {
    return [
      for (var i = 0; i < workDays; i++) ScheduleSlot(rest: false, shiftId: shiftId),
      for (var i = 0; i < restDays; i++) const ScheduleSlot(rest: true),
    ];
  }
}

/// 一段排班。结束日为空表示从开始日一直重复。
class ScheduleSegment {
  const ScheduleSegment({
    required this.id,
    required this.mode,
    required this.start,
    required this.end,
    required this.cycle,
    required this.weekdayShifts,
    this.weekdayShifts2 = const {},
    required this.plannedMinutes,
    this.skipHolidays = false,
  });

  final String id;
  final ScheduleMode mode;
  final DateTime start;
  final DateTime? end;
  final List<ScheduleSlot> cycle;
  final Map<int, String> weekdayShifts;
  final Map<int, String> weekdayShifts2;
  final int plannedMinutes;

  /// 做几休几：法定假日不占周期里的一天，后面的班顺延。每周几不用。
  final bool skipHolidays;

  int get workDays => cycle.where((slot) => !slot.rest).length;

  int get restDays => cycle.where((slot) => slot.rest).length;

  String get defaultShiftId {
    for (final slot in cycle) {
      if (!slot.rest && slot.shiftId != null) return slot.shiftId!;
    }
    for (final shiftId in weekdayShifts.values) {
      return shiftId;
    }
    return ShiftStore.idMorning;
  }

  bool covers(DateTime day) {
    final date = _dateOnly(day);
    if (date.isBefore(_dateOnly(start))) return false;
    if (end == null) return true;
    return !date.isAfter(_dateOnly(end!));
  }

  DaySchedule resolve(DateTime day) {
    final date = _dateOnly(day);
    if (mode == ScheduleMode.cycle && cycle.isNotEmpty) {
      if (skipHolidays && _isPublicHoliday(date)) {
        return const DaySchedule(
          scheduled: true,
          rest: true,
          minutes: 0,
          shiftId: null,
          fromException: false,
        );
      }
      final index = skipHolidays ? _cycleIndexSkippingHolidays(date) : _cycleIndex(date);
      final slot = cycle[index];
      if (slot.rest) {
        return const DaySchedule(
          scheduled: true,
          rest: true,
          minutes: 0,
          shiftId: null,
          fromException: false,
        );
      }
      return DaySchedule(
        scheduled: true,
        rest: false,
        minutes: plannedMinutes,
        shiftId: slot.shiftId ?? defaultShiftId,
        shiftId2: slot.shiftId2,
        fromException: false,
      );
    }
    if (mode == ScheduleMode.weekdays) {
      if (_isPublicHoliday(date)) {
        return const DaySchedule(
          scheduled: true,
          rest: true,
          minutes: 0,
          shiftId: null,
          fromException: false,
        );
      }
      final shiftId = weekdayShifts[date.weekday];
      if (shiftId != null) {
        final second = weekdayShifts2[date.weekday];
        return DaySchedule(
          scheduled: true,
          rest: false,
          minutes: plannedMinutes,
          shiftId: shiftId,
          shiftId2: second != null && second.isNotEmpty ? second : null,
          fromException: false,
        );
      }
      return const DaySchedule(
        scheduled: true,
        rest: true,
        minutes: 0,
        shiftId: null,
        fromException: false,
      );
    }
    return DaySchedule.none;
  }

  int _cycleIndex(DateTime date) {
    final diff = date.difference(_dateOnly(start)).inDays;
    return ((diff % cycle.length) + cycle.length) % cycle.length;
  }

  /// 只数开始日到这一天之前的非法定假日。这一天本身不是假日。
  int _cycleIndexSkippingHolidays(DateTime date) {
    var count = 0;
    var cursor = _dateOnly(start);
    final end = _dateOnly(date);
    while (cursor.isBefore(end)) {
      if (!_isPublicHoliday(cursor)) count++;
      cursor = cursor.add(const Duration(days: 1));
    }
    return count % cycle.length;
  }

  bool _isPublicHoliday(DateTime date) => RegionFactory.current.isHoliday(date);

  Map<String, dynamic> toJson() => {
        'id': id,
        'mode': mode.name,
        'start': _dateKey(start),
        if (end != null) 'end': _dateKey(end!),
        'cycle': cycle.map((slot) => slot.toJson()).toList(),
        'weekdayShifts': weekdayShifts.map((day, shiftId) => MapEntry('$day', shiftId)),
        if (weekdayShifts2.isNotEmpty)
          'weekdayShifts2': weekdayShifts2.map((day, shiftId) => MapEntry('$day', shiftId)),
        'minutes': plannedMinutes,
        if (skipHolidays) 'skipHolidays': true,
      };

  static ScheduleSegment? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final json = Map<String, dynamic>.from(raw);
    final mode = ScheduleMode.values.firstWhere(
      (item) => item.name == json['mode'],
      orElse: () => ScheduleMode.none,
    );
    final start = _parseDate(json['start']);
    if (start == null || mode == ScheduleMode.none) return null;
    final legacyShift = json['shiftId'] is String && (json['shiftId'] as String).isNotEmpty
        ? json['shiftId'] as String
        : ShiftStore.idMorning;
    final minutes = json['minutes'];
    return ScheduleSegment(
      id: json['id'] is String && (json['id'] as String).isNotEmpty
          ? json['id'] as String
          : 'segment-${start.millisecondsSinceEpoch}',
      mode: mode,
      start: start,
      end: _parseDate(json['end']),
      cycle: _cycleFromJson(json, legacyShift),
      weekdayShifts: _weekdayShiftsFromJson(json, legacyShift),
      weekdayShifts2: _weekdayShifts2FromJson(json),
      plannedMinutes: minutes is int && minutes > 0 ? minutes : 10 * 60,
      skipHolidays: json['skipHolidays'] == true,
    );
  }
}

class ScheduleRoster {
  const ScheduleRoster({
    required this.segments,
    required this.exceptions,
  });

  final List<ScheduleSegment> segments;
  final Map<String, ScheduleException> exceptions;

  static const empty = ScheduleRoster(segments: [], exceptions: {});

  static const defaultCycle = [
    ScheduleSlot(rest: false, shiftId: ShiftStore.idMorning),
    ScheduleSlot(rest: false, shiftId: ShiftStore.idMorning),
    ScheduleSlot(rest: false, shiftId: ShiftStore.idMorning),
    ScheduleSlot(rest: false, shiftId: ShiftStore.idMorning),
    ScheduleSlot(rest: true),
    ScheduleSlot(rest: true),
  ];

  static const defaultWeekdays = {
    DateTime.monday: ShiftStore.idMorning,
    DateTime.tuesday: ShiftStore.idMorning,
    DateTime.wednesday: ShiftStore.idMorning,
    DateTime.thursday: ShiftStore.idMorning,
    DateTime.friday: ShiftStore.idMorning,
  };

  bool get hasRule => segments.isNotEmpty;

  List<ScheduleSegment> get sortedSegments {
    final next = List<ScheduleSegment>.from(segments);
    next.sort((a, b) => a.start.compareTo(b.start));
    return next;
  }

  /// 同一天有多段时，开始日更晚的优先；开始日相同则范围更短的优先。
  ScheduleSegment? segmentOn(DateTime day) {
    final matches = segments.where((segment) => segment.covers(day)).toList();
    if (matches.isEmpty) return null;
    matches.sort((a, b) {
      final startCompare = _dateOnly(b.start).compareTo(_dateOnly(a.start));
      if (startCompare != 0) return startCompare;
      return _rangeDays(a).compareTo(_rangeDays(b));
    });
    return matches.first;
  }

  String defaultShiftIdOn(DateTime day) => segmentOn(day)?.defaultShiftId ?? ShiftStore.idMorning;

  int plannedMinutesOn(DateTime day) => segmentOn(day)?.plannedMinutes ?? 10 * 60;

  DaySchedule resolve(DateTime day) {
    final date = _dateOnly(day);
    final exception = exceptions[_dateKey(date)];
    final segment = segmentOn(date);
    if (exception != null) {
      if (exception.kind == 'clear') {
        return const DaySchedule(
          scheduled: false,
          rest: false,
          minutes: 0,
          shiftId: null,
          fromException: true,
        );
      }
      if (exception.kind == 'rest') {
        return const DaySchedule(
          scheduled: true,
          rest: true,
          minutes: 0,
          shiftId: null,
          fromException: true,
        );
      }
      return DaySchedule(
        scheduled: true,
        rest: false,
        minutes: exception.minutes ?? segment?.plannedMinutes ?? 10 * 60,
        shiftId: exception.shiftId ?? segment?.defaultShiftId ?? ShiftStore.idMorning,
        shiftId2: exception.shiftId2,
        startTime: exception.startTime,
        endTime: exception.endTime,
        fromException: true,
      );
    }
    return segment?.resolve(date) ?? DaySchedule.none;
  }

  ScheduleRoster upsert(ScheduleSegment segment) {
    final next = List<ScheduleSegment>.from(segments);
    final index = next.indexWhere((item) => item.id == segment.id);
    if (index >= 0) {
      next[index] = segment;
    } else {
      next.add(segment);
    }
    return ScheduleRoster(segments: next, exceptions: exceptions);
  }

  ScheduleRoster removeSegment(String id) {
    return ScheduleRoster(
      segments: segments.where((segment) => segment.id != id).toList(),
      exceptions: exceptions,
    );
  }

  ScheduleRoster withException(DateTime date, ScheduleException? exception) {
    final next = Map<String, ScheduleException>.from(exceptions);
    final key = _dateKey(date);
    if (exception == null) {
      next.remove(key);
    } else {
      next[key] = exception;
    }
    return ScheduleRoster(segments: segments, exceptions: next);
  }

  Map<String, dynamic> toJson() => {
        'segments': segments.map((segment) => segment.toJson()).toList(),
        'exceptions': exceptions.map((key, value) => MapEntry(key, value.toJson())),
      };

  static ScheduleRoster fromJson(Map<String, dynamic> json) {
    final exceptions = _exceptionsFromJson(json['exceptions']);
    final rawSegments = json['segments'];
    if (rawSegments is List) {
      return ScheduleRoster(
        segments: rawSegments.map(ScheduleSegment.fromJson).whereType<ScheduleSegment>().toList(),
        exceptions: exceptions,
      );
    }
    final legacy = ScheduleSegment.fromJson(json);
    if (legacy == null) return ScheduleRoster(segments: const [], exceptions: exceptions);
    return ScheduleRoster(segments: [legacy], exceptions: exceptions);
  }
}

int _rangeDays(ScheduleSegment segment) {
  if (segment.end == null) return 1 << 30;
  return _dateOnly(segment.end!).difference(_dateOnly(segment.start)).inDays;
}

Map<String, ScheduleException> _exceptionsFromJson(Object? raw) {
  final exceptions = <String, ScheduleException>{};
  if (raw is! Map) return exceptions;
  for (final entry in raw.entries) {
    final parsed = ScheduleException.fromJson(entry.value);
    if (parsed != null) exceptions['${entry.key}'] = parsed;
  }
  return exceptions;
}

List<ScheduleSlot> _cycleFromJson(Map<String, dynamic> json, String legacyShift) {
  final raw = json['cycle'];
  if (raw is List && raw.isNotEmpty) {
    return raw.map(ScheduleSlot.fromJson).toList();
  }
  final workDays = json['workDays'];
  final restDays = json['restDays'];
  return ScheduleSlot.workThenRest(
    workDays: workDays is int && workDays > 0 ? workDays : 4,
    restDays: restDays is int && restDays > 0 ? restDays : 2,
    shiftId: legacyShift,
  );
}

Map<int, String> _weekdayShiftsFromJson(Map<String, dynamic> json, String legacyShift) {
  final raw = json['weekdayShifts'];
  if (raw is Map) {
    if (raw.isEmpty) return {};
    final shifts = <int, String>{};
    for (final entry in raw.entries) {
      final day = int.tryParse('${entry.key}');
      final shiftId = entry.value;
      if (day == null || day < DateTime.monday || day > DateTime.sunday) continue;
      if (shiftId is String && shiftId.isNotEmpty) shifts[day] = shiftId;
    }
    if (shifts.isNotEmpty) return shifts;
  }
  final weekdaysRaw = json['weekdays'];
  if (weekdaysRaw is List) {
    final shifts = <int, String>{};
    for (final item in weekdaysRaw) {
      if (item is int && item >= DateTime.monday && item <= DateTime.sunday) {
        shifts[item] = legacyShift;
      }
    }
    if (shifts.isNotEmpty) return shifts;
  }
  return Map<int, String>.from(ScheduleRoster.defaultWeekdays);
}

Map<int, String> _weekdayShifts2FromJson(Map<String, dynamic> json) {
  final raw = json['weekdayShifts2'];
  if (raw is! Map) return const {};
  final shifts = <int, String>{};
  for (final entry in raw.entries) {
    final day = int.tryParse('${entry.key}');
    final shiftId = entry.value;
    if (day == null || day < DateTime.monday || day > DateTime.sunday) continue;
    if (shiftId is String && shiftId.isNotEmpty) shifts[day] = shiftId;
  }
  return shifts;
}

DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

String _dateKey(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

DateTime? _parseDate(Object? raw) {
  if (raw is! String || raw.length < 10) return null;
  final parts = raw.split('-');
  if (parts.length != 3) return null;
  final year = int.tryParse(parts[0]);
  final month = int.tryParse(parts[1]);
  final day = int.tryParse(parts[2]);
  if (year == null || month == null || day == null) return null;
  return DateTime(year, month, day);
}
