import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../pages/schedule/schedule_page.dart';
import '../pages/settings/shift_management_page.dart';
import '../utils/app_colors.dart';
import '../utils/app_config.dart';
import '../utils/app_text.dart';
import '../utils/number_format_helper.dart';
import '../utils/schedule_store.dart';
import '../utils/shift_store.dart';
import 'boss_attendance.dart';
import 'boss_employee.dart';
import 'boss_store_month_page.dart';
import 'boss_strings.dart';
import 'boss_workspace.dart';

/// 门店排班：员工 × 本周总表。月历见独立页。
class BossStoreSchedulePage extends StatefulWidget {
  const BossStoreSchedulePage({
    super.key,
    this.focusEmployeeId,
    this.refreshTick,
  });

  final String? focusEmployeeId;
  final ValueNotifier<int>? refreshTick;

  @override
  State<BossStoreSchedulePage> createState() => _BossStoreSchedulePageState();
}

class _BossStoreSchedulePageState extends State<BossStoreSchedulePage> {
  static const _guideShownKey = 'boss_store_schedule_stamp_guide_shown';

  final _ws = BossWorkspace.instance;
  final _nameWidth = 44.0;
  bool _loading = true;
  late DateTime _weekStart;
  ShiftConfig? _shifts;
  final Map<String, ScheduleRoster> _rosters = {};
  final Map<String, GlobalKey> _rowKeys = {};

  /// 员工 id → 时薪 / 日薪（用于粗估；月薪不参与金额）。
  final Map<String, ({double? hourly, double? daily})> _wages = {};

  /// null = 点格弹选择；`rest` = 盖休息；其它 = 班次 id 盖章。
  String? _stampId;
  bool _guideChecked = false;
  bool _showStampGuide = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _weekStart = DateTime(now.year, now.month, now.day);
    widget.refreshTick?.addListener(_reload);
    _reload();
  }

  @override
  void dispose() {
    widget.refreshTick?.removeListener(_reload);
    super.dispose();
  }

  List<DateTime> get _weekDays => List<DateTime>.generate(
    7,
    (i) => DateTime(_weekStart.year, _weekStart.month, _weekStart.day + i),
  );

  Future<void> _reload() async {
    setState(() => _loading = true);
    await _ws.ensureLoaded();
    await _ws.deactivateIfIdle();
    final weekStartWd = await AppConfig.getCalendarWeekStart();
    final today = DateTime.now();
    final firstLoad = _rosters.isEmpty;
    final weekStart = firstLoad
        ? bossWeekStart(
            DateTime(today.year, today.month, today.day),
            weekStartWd,
          )
        : bossWeekStart(_weekStart, weekStartWd);

    ShiftConfig? shifts;
    if (mounted) {
      shifts = await ShiftStore.load(context);
    }

    final map = <String, ScheduleRoster>{};
    final wages = <String, ({double? hourly, double? daily})>{};
    final weekEnd = DateTime(
      weekStart.year,
      weekStart.month,
      weekStart.day + 6,
    );
    for (final e in _ws.activeEmployees) {
      map[e.id] = await _ws.scheduleFor(e);
      _rowKeys.putIfAbsent(e.id, GlobalKey.new);
      final st = await _ws.statsFor(e, weekStart, weekEnd);
      wages[e.id] = (hourly: st.hourlySalary, daily: st.dailyWage);
    }
    if (!mounted) return;
    setState(() {
      _weekStart = weekStart;
      _shifts = shifts;
      _rosters
        ..clear()
        ..addAll(map);
      _wages
        ..clear()
        ..addAll(wages);
      _loading = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToFocus();
      _maybeShowStampGuide();
    });
  }

  Future<void> _maybeShowStampGuide() async {
    if (_guideChecked || !mounted) return;
    _guideChecked = true;
    if (_ws.activeEmployees.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_guideShownKey) == true) return;
    if (!mounted) return;
    setState(() => _showStampGuide = true);
  }

  Future<void> _dismissStampGuide() async {
    if (!_showStampGuide) return;
    setState(() => _showStampGuide = false);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_guideShownKey, true);
  }

  Widget _stampGuideBubble(BossStrings s) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 20),
            child: CustomPaint(
              size: const Size(12, 6),
              painter: _BubbleArrowPainter(AppColors.primary),
            ),
          ),
          Material(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      s.stampGuideBody,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _dismissStampGuide,
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      s.stampGuideGotIt,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _scrollToFocus() {
    final id = widget.focusEmployeeId;
    if (id == null) return;
    final ctx = _rowKeys[id]?.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 280),
        alignment: 0.2,
      );
    }
  }

  void _shiftWeek(int delta) {
    setState(() {
      _weekStart = DateTime(
        _weekStart.year,
        _weekStart.month,
        _weekStart.day + delta * 7,
      );
    });
  }

  Future<void> _openMonthPage() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const BossStoreMonthPage()),
    );
    if (mounted) await _reload();
  }

  List<String> get _workShiftIds {
    final shifts = _shifts;
    if (shifts == null) {
      return ShiftStore.builtinIds
          .where((id) => id != ShiftStore.idRest)
          .toList();
    }
    return ShiftStore.enabledIdsInOrder(
      shifts,
    ).where((id) => id != ShiftStore.idRest).toList();
  }

  Future<void> _applyWeekPattern() async {
    final s = BossStrings.of(context);
    final l10n = AppLocalizations.of(context)!;
    final list = _ws.activeEmployees;
    if (list.isEmpty) return;
    final workIds = _workShiftIds;
    final fallback = workIds.isEmpty ? ShiftStore.idMorning : workIds.first;
    final weekdays = _weekDays.map((d) => d.weekday).toList();

    final result = await showModalBottomSheet<_WeekPattern>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        final selected = {for (final e in list) e.id};
        final days = <int, String?>{
          for (final wd in weekdays)
            wd: wd <= DateTime.friday ? fallback : null,
        };
        return StatefulBuilder(
          builder: (ctx, setSheet) {
            void presetWeekdays() {
              setSheet(() {
                for (final wd in weekdays) {
                  days[wd] = wd <= DateTime.friday ? fallback : null;
                }
              });
            }

            void presetEveryDay() {
              setSheet(() {
                for (final wd in weekdays) {
                  days[wd] = fallback;
                }
              });
            }

            Widget dayRow(int wd) {
              final current = days[wd];
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 28,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          s.weekdayShort(wd),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          _pickChip(
                            label: s.chipRest,
                            color: const Color(0xFF9CA3AF),
                            selected: current == null,
                            onTap: () => setSheet(() => days[wd] = null),
                          ),
                          for (final id in workIds)
                            _pickChip(
                              label: _shifts == null
                                  ? id
                                  : ShiftStore.labelForId(l10n, _shifts!, id),
                              color: _shifts == null
                                  ? AppColors.primary
                                  : ShiftStore.colorForId(_shifts!, id),
                              selected: current == id,
                              onTap: () => setSheet(() => days[wd] = id),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }

            return SafeArea(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(ctx).height * 0.86,
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        s.applyWeekPattern,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        s.applyWeekPatternHint,
                        style: AppText.bodySecondary.copyWith(fontSize: 12),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        children: [
                          ActionChip(
                            label: Text(s.presetWeekdays),
                            onPressed: presetWeekdays,
                          ),
                          ActionChip(
                            label: Text(s.presetEveryDay),
                            onPressed: presetEveryDay,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      for (final wd in weekdays) dayRow(wd),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            s.applyTo,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: () => setSheet(() {
                              if (selected.length == list.length) {
                                selected.clear();
                              } else {
                                selected
                                  ..clear()
                                  ..addAll(list.map((e) => e.id));
                              }
                            }),
                            child: Text(s.selectAll),
                          ),
                        ],
                      ),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final e in list)
                            FilterChip(
                              label: Text(
                                e.name.trim().isEmpty ? '—' : e.name.trim(),
                              ),
                              selected: selected.contains(e.id),
                              onSelected: (on) => setSheet(() {
                                if (on) {
                                  selected.add(e.id);
                                } else {
                                  selected.remove(e.id);
                                }
                              }),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: selected.isEmpty
                            ? null
                            : () => Navigator.pop(
                                ctx,
                                _WeekPattern(
                                  employeeIds: Set<String>.from(selected),
                                  days: Map<int, String?>.from(days),
                                ),
                              ),
                        child: Text(s.confirmAction),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
    if (result == null || !mounted) return;

    setState(() => _loading = true);
    final nextMap = Map<String, ScheduleRoster>.from(_rosters);
    for (final e in list) {
      if (!result.employeeIds.contains(e.id)) continue;
      final roster = _rosters[e.id] ?? ScheduleRoster.empty;
      final next = _withWeekdayRule(roster, result.days);
      await _ws.saveScheduleFor(e, next);
      nextMap[e.id] = next;
    }
    if (!mounted) return;
    setState(() {
      _rosters
        ..clear()
        ..addAll(nextMap);
      _loading = false;
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(s.applyWeekPatternDone)));
  }

  /// 从本周起按星期重复。清掉本周及之后的单日例外，避免盖住新规则。
  ScheduleRoster _withWeekdayRule(
    ScheduleRoster roster,
    Map<int, String?> byWeekday,
  ) {
    final shifts = <int, String>{};
    for (final entry in byWeekday.entries) {
      final id = entry.value;
      if (id != null && id.isNotEmpty) shifts[entry.key] = id;
    }
    final segment = ScheduleSegment(
      id: 'boss-weekdays',
      mode: ScheduleMode.weekdays,
      start: _weekStart,
      end: null,
      cycle: const [],
      weekdayShifts: shifts,
      plannedMinutes: roster.plannedMinutesOn(_weekStart),
    );
    var next = roster.upsert(segment);
    for (final key in roster.exceptions.keys.toList()) {
      final parsed = DateTime.tryParse(key);
      if (parsed == null) continue;
      final day = DateTime(parsed.year, parsed.month, parsed.day);
      if (!day.isBefore(_weekStart)) {
        next = next.withException(day, null);
      }
    }
    return next;
  }

  DateTime get _prevWeekStart =>
      DateTime(_weekStart.year, _weekStart.month, _weekStart.day - 7);

  /// 把 [fromWeekStart] 那一周的「实际班次」写到 [toWeekStart] 对应日（例外覆盖）。
  ScheduleRoster _copyWeekAssignments(
    ScheduleRoster roster, {
    required DateTime fromWeekStart,
    required DateTime toWeekStart,
  }) {
    var next = roster;
    for (var i = 0; i < 7; i++) {
      final src = DateTime(
        fromWeekStart.year,
        fromWeekStart.month,
        fromWeekStart.day + i,
      );
      final dst = DateTime(
        toWeekStart.year,
        toWeekStart.month,
        toWeekStart.day + i,
      );
      final plan = roster.resolve(src);
      if (!plan.scheduled) {
        next = roster.hasRule
            ? next.withException(dst, const ScheduleException(kind: 'clear'))
            : next.withException(dst, null);
      } else if (plan.rest) {
        next = next.withException(dst, const ScheduleException(kind: 'rest'));
      } else {
        final snap = _snapshotForShift(plan.shiftId);
        next = next.withException(
          dst,
          ScheduleException(
            kind: 'work',
            shiftId: plan.shiftId,
            shiftId2: plan.shiftId2,
            minutes: plan.minutes > 0 ? plan.minutes : snap.minutes,
            startTime: plan.startTime ?? snap.startTime,
            endTime: plan.endTime ?? snap.endTime,
          ),
        );
      }
    }
    return next;
  }

  bool _weekHasAnyAssignment(ScheduleRoster roster, DateTime weekStart) {
    for (var i = 0; i < 7; i++) {
      final day = DateTime(weekStart.year, weekStart.month, weekStart.day + i);
      if (roster.resolve(day).scheduled) return true;
    }
    return false;
  }

  Future<void> _copyPrevWeek() async {
    final s = BossStrings.of(context);
    final list = _ws.activeEmployees;
    if (list.isEmpty) return;

    final prev = _prevWeekStart;
    var hasSource = false;
    for (final e in list) {
      final roster = _rosters[e.id] ?? ScheduleRoster.empty;
      if (_weekHasAnyAssignment(roster, prev)) {
        hasSource = true;
        break;
      }
    }
    if (!hasSource) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(s.copyPrevWeekEmpty)));
      return;
    }

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.copyPrevWeek),
        content: Text(s.copyPrevWeekConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(s.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(s.confirmAction),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    setState(() => _loading = true);
    final nextMap = <String, ScheduleRoster>{};
    for (final e in list) {
      final roster = _rosters[e.id] ?? ScheduleRoster.empty;
      final next = _copyWeekAssignments(
        roster,
        fromWeekStart: prev,
        toWeekStart: _weekStart,
      );
      await _ws.saveScheduleFor(e, next);
      nextMap[e.id] = next;
    }
    if (!mounted) return;
    setState(() {
      _rosters
        ..clear()
        ..addAll(nextMap);
      _loading = false;
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(s.copyPrevWeekDone)));
  }

  Future<void> _openRules(BossEmployee e) async {
    await _ws.beginHeldScope(e.id);
    if (!mounted) {
      await _ws.endHeldScope();
      return;
    }
    try {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => SchedulePage(bossMode: true, employeeName: e.name),
        ),
      );
    } finally {
      await _ws.persistActive();
      await _ws.endHeldScope();
    }
    if (!mounted) return;
    final roster = await _ws.scheduleFor(e);
    setState(() => _rosters[e.id] = roster);
  }

  Future<void> _onCellTap(BossEmployee e, DateTime day) async {
    final stamp = _stampId;
    if (stamp == null) {
      await _editCell(e, day);
      return;
    }
    await _paintCell(e, day, stamp);
  }

  Future<void> _paintCell(BossEmployee e, DateTime day, String stamp) async {
    final roster = _rosters[e.id] ?? ScheduleRoster.empty;
    final ScheduleRoster next;
    if (stamp == 'rest') {
      next = roster.withException(day, const ScheduleException(kind: 'rest'));
    } else {
      final snap = _snapshotForShift(stamp);
      next = roster.withException(
        day,
        ScheduleException(
          kind: 'work',
          shiftId: stamp,
          minutes: snap.minutes,
          startTime: snap.startTime,
          endTime: snap.endTime,
        ),
      );
    }
    await _ws.saveScheduleFor(e, next);
    if (!mounted) return;
    setState(() => _rosters[e.id] = next);
  }

  Future<void> _editCell(BossEmployee e, DateTime day) async {
    final roster = _rosters[e.id] ?? ScheduleRoster.empty;
    final plan = roster.resolve(day);
    final shifts = _shifts;
    final s = BossStrings.of(context);
    final l10n = AppLocalizations.of(context)!;

    final workIds = shifts == null
        ? ShiftStore.builtinIds.where((id) => id != ShiftStore.idRest).toList()
        : ShiftStore.enabledIdsInOrder(
            shifts,
          ).where((id) => id != ShiftStore.idRest).toList();

    final picked = await showModalBottomSheet<_CellPick>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '${e.name.trim().isEmpty ? '—' : e.name.trim()} · '
                  '${day.month}/${day.day}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  s.schedulePickTitle,
                  style: AppText.bodySecondary.copyWith(fontSize: 12),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _pickChip(
                      label: s.chipRest,
                      color: const Color(0xFF9CA3AF),
                      selected: plan.scheduled && plan.rest,
                      onTap: () => Navigator.pop(ctx, const _CellPick.rest()),
                    ),
                    for (final id in workIds)
                      _pickChip(
                        label: _shiftChipLabel(l10n, id),
                        color: shifts == null
                            ? AppColors.primary
                            : ShiftStore.colorForId(shifts, id),
                        selected:
                            plan.scheduled && !plan.rest && plan.shiftId == id,
                        onTap: () => Navigator.pop(ctx, _CellPick.work(id)),
                      ),
                  ],
                ),
                if (roster.hasRule) ...[
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () =>
                        Navigator.pop(ctx, const _CellPick.follow()),
                    child: Text(s.scheduleFollowRule),
                  ),
                ],
                if (!roster.hasRule && plan.scheduled)
                  TextButton(
                    onPressed: () =>
                        Navigator.pop(ctx, const _CellPick.clear()),
                    child: Text(s.scheduleClearDay),
                  ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _openRules(e);
                  },
                  child: Text(s.personalScheduleEntry),
                ),
              ],
            ),
          ),
        );
      },
    );
    if (picked == null || !mounted) return;

    ScheduleRoster next;
    switch (picked.kind) {
      case _CellPickKind.rest:
        next = _sameAsRule(roster, day, rest: true)
            ? roster.withException(day, null)
            : roster.withException(day, const ScheduleException(kind: 'rest'));
      case _CellPickKind.work:
        final id = picked.shiftId!;
        final snap = _snapshotForShift(id);
        // 点格写入时固化上下班时间，之后改班次模板不会回头改这一天。
        next = roster.withException(
          day,
          ScheduleException(
            kind: 'work',
            shiftId: id,
            minutes: snap.minutes,
            startTime: snap.startTime,
            endTime: snap.endTime,
          ),
        );
      case _CellPickKind.follow:
        next = roster.withException(day, null);
      case _CellPickKind.clear:
        next = roster.hasRule
            ? roster.withException(day, const ScheduleException(kind: 'clear'))
            : roster.withException(day, null);
    }

    await _ws.saveScheduleFor(e, next);
    if (!mounted) return;
    setState(() => _rosters[e.id] = next);
  }

  bool _sameAsRule(
    ScheduleRoster roster,
    DateTime day, {
    required bool rest,
    String? shiftId,
  }) {
    final segment = roster.segmentOn(day);
    if (segment == null) return false;
    final rule = segment.resolve(day);
    if (rest) return rule.rest;
    if (rule.rest || !rule.scheduled) return false;
    return rule.shiftId == shiftId && rule.shiftId2 == null;
  }

  ({String? startTime, String? endTime, int? minutes}) _snapshotForShift(
    String? shiftId,
  ) {
    if (shiftId == null || _shifts == null) {
      return (startTime: null, endTime: null, minutes: null);
    }
    final start = ShiftStore.defaultStartTimeForId(_shifts!, shiftId);
    final end = ShiftStore.defaultEndTimeForId(_shifts!, shiftId);
    return (
      startTime: start == null ? null : ShiftStore.formatTimeOfDay(start),
      endTime: end == null ? null : ShiftStore.formatTimeOfDay(end),
      minutes: _minutesBetween(start, end),
    );
  }

  int? _minutesBetween(TimeOfDay? start, TimeOfDay? end) {
    if (start == null || end == null) return null;
    var sm = start.hour * 60 + start.minute;
    var em = end.hour * 60 + end.minute;
    if (em <= sm) em += 24 * 60;
    return em - sm;
  }

  int _plannedMinutes(DaySchedule plan) {
    if (!plan.scheduled || plan.rest) return 0;
    if (plan.startTime != null && plan.endTime != null) {
      final start = ShiftStore.parseTimeOfDay(plan.startTime);
      final end = ShiftStore.parseTimeOfDay(plan.endTime);
      return _minutesBetween(start, end) ?? plan.minutes;
    }
    if (_shifts != null && plan.shiftId != null) {
      final start = ShiftStore.defaultStartTimeForId(_shifts!, plan.shiftId!);
      final end = ShiftStore.defaultEndTimeForId(_shifts!, plan.shiftId!);
      return _minutesBetween(start, end) ?? plan.minutes;
    }
    return plan.minutes;
  }

  String _cellShort(DaySchedule plan, BossStrings s, AppLocalizations l10n) {
    if (!plan.scheduled) return '·';
    if (plan.rest) return s.chipRest;
    if (plan.shiftId == null) return s.chipWork;
    final full = _shifts == null
        ? plan.shiftId!
        : ShiftStore.labelForId(l10n, _shifts!, plan.shiftId!);
    return _shortLabel(full);
  }

  ({int minutes, double cost, bool hasCost}) _weekLabor() {
    var minutes = 0;
    var cost = 0.0;
    var hasCost = false;
    final days = _weekDays;
    for (final e in _ws.activeEmployees) {
      final roster = _rosters[e.id] ?? ScheduleRoster.empty;
      final wage = _wages[e.id];
      var empMinutes = 0;
      var workDays = 0;
      for (final day in days) {
        final plan = roster.resolve(day);
        final m = _plannedMinutes(plan);
        if (m > 0) {
          empMinutes += m;
          workDays++;
        }
      }
      minutes += empMinutes;
      final hourly = wage?.hourly ?? 0;
      final daily = wage?.daily ?? 0;
      if (hourly > 0) {
        cost += (empMinutes / 60.0) * hourly;
        hasCost = true;
      } else if (daily > 0) {
        cost += workDays * daily;
        hasCost = true;
      }
    }
    return (minutes: minutes, cost: cost, hasCost: hasCost);
  }

  /// 导出门店本周总表（老板自用 / 存档）。
  Future<void> _exportWeek() async {
    final s = BossStrings.of(context);
    final l10n = AppLocalizations.of(context)!;
    final days = _weekDays;
    final locale = Localizations.localeOf(context).toString();
    final range =
        '${DateFormat.Md(locale).format(days.first)} – ${DateFormat.Md(locale).format(days.last)}';
    final store = await _ws.storeName();
    final buf = StringBuffer();
    if (store.trim().isNotEmpty) buf.writeln(store.trim());
    buf.writeln('${s.exportWeekSchedule} $range');
    buf.writeln(days.map((d) => s.weekdayShort(d.weekday)).join(' '));
    for (final e in _ws.activeEmployees) {
      final name = e.name.trim().isEmpty ? '—' : e.name.trim();
      final roster = _rosters[e.id] ?? ScheduleRoster.empty;
      final cells = [
        for (final day in days) _cellShort(roster.resolve(day), s, l10n),
      ];
      buf.writeln('$name：${cells.join(' ')}');
    }
    final labor = _weekLabor();
    final hours = NumberFormatHelper.formatDisplayHours(labor.minutes / 60.0);
    buf.writeln(s.plannedHoursShort(hours));
    if (labor.hasCost) {
      buf.writeln(
        s.roughCostShort(NumberFormatHelper.formatAmount(labor.cost)),
      );
      buf.writeln(s.roughCostHourlyOnlyHint);
    }
    await Share.share(buf.toString());
  }

  Future<void> _shareEmployee(BossEmployee e) async {
    final s = BossStrings.of(context);
    final l10n = AppLocalizations.of(context)!;
    final days = _weekDays;
    final locale = Localizations.localeOf(context).toString();
    final range =
        '${DateFormat.Md(locale).format(days.first)} – ${DateFormat.Md(locale).format(days.last)}';
    final name = e.name.trim().isEmpty ? '—' : e.name.trim();
    final roster = _rosters[e.id] ?? ScheduleRoster.empty;
    final cells = [
      for (final day in days) _cellShort(roster.resolve(day), s, l10n),
    ];
    final buf = StringBuffer()
      ..writeln(s.shareEmployeeWeek(name))
      ..writeln(range)
      ..writeln(days.map((d) => s.weekdayShort(d.weekday)).join(' '))
      ..writeln('$name：${cells.join(' ')}');
    await Share.share(buf.toString());
  }

  Future<void> _clearWeek() async {
    final s = BossStrings.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.clearWeekSchedule),
        content: Text(s.clearWeekConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(s.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(s.confirmAction),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    setState(() => _loading = true);
    final days = _weekDays;
    final nextMap = <String, ScheduleRoster>{};
    for (final e in _ws.activeEmployees) {
      var roster = _rosters[e.id] ?? ScheduleRoster.empty;
      for (final day in days) {
        roster = roster.hasRule
            ? roster.withException(day, const ScheduleException(kind: 'clear'))
            : roster.withException(day, null);
      }
      await _ws.saveScheduleFor(e, roster);
      nextMap[e.id] = roster;
    }
    if (!mounted) return;
    setState(() {
      _rosters
        ..clear()
        ..addAll(nextMap);
      _loading = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(s.clearWeekDone)),
    );
  }

  Future<void> _stampEntireDay(DateTime day) async {
    final stamp = _stampId;
    if (stamp == null) return;
    setState(() => _loading = true);
    final nextMap = <String, ScheduleRoster>{};
    for (final e in _ws.activeEmployees) {
      final roster = _rosters[e.id] ?? ScheduleRoster.empty;
      final ScheduleRoster next;
      if (stamp == 'rest') {
        next = roster.withException(day, const ScheduleException(kind: 'rest'));
      } else {
        final snap = _snapshotForShift(stamp);
        next = roster.withException(
          day,
          ScheduleException(
            kind: 'work',
            shiftId: stamp,
            minutes: snap.minutes,
            startTime: snap.startTime,
            endTime: snap.endTime,
          ),
        );
      }
      await _ws.saveScheduleFor(e, next);
      nextMap[e.id] = next;
    }
    if (!mounted) return;
    setState(() {
      _rosters
        ..clear()
        ..addAll(nextMap);
      _loading = false;
    });
  }

  String _shiftChipLabel(AppLocalizations l10n, String id) {
    final name = _shifts == null
        ? id
        : ShiftStore.labelForId(l10n, _shifts!, id);
    if (_shifts == null) return name;
    final start = ShiftStore.defaultStartTimeForId(_shifts!, id);
    final end = ShiftStore.defaultEndTimeForId(_shifts!, id);
    if (start == null || end == null) return name;
    return '$name ${ShiftStore.formatTimeOfDay(start)}–${ShiftStore.formatTimeOfDay(end)}';
  }

  Future<void> _openShiftTemplates() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const ShiftManagementPage()));
    if (!mounted) return;
    final shifts = await ShiftStore.load(context);
    if (!mounted) return;
    setState(() => _shifts = shifts);
  }

  Widget _stampBar(BossStrings s, AppLocalizations l10n) {
    final workIds = _workShiftIds;
    Widget stamp({
      required String id,
      required String label,
      required Color color,
    }) {
      final selected = _stampId == id;
      return Padding(
        padding: const EdgeInsets.only(right: 6),
        child: Material(
          color: selected ? color : color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              setState(() {
                _stampId = selected ? null : id;
              });
              if (_showStampGuide) _dismissStampGuide();
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : color,
                ),
              ),
            ),
          ),
        ),
      );
    }

    String workLabel(String id) {
      final name = _shifts == null
          ? id
          : ShiftStore.labelForId(l10n, _shifts!, id);
      if (_shifts == null) return name;
      final start = ShiftStore.defaultStartTimeForId(_shifts!, id);
      final end = ShiftStore.defaultEndTimeForId(_shifts!, id);
      if (start == null || end == null) return name;
      return '$name ${ShiftStore.formatTimeOfDay(start)}–${ShiftStore.formatTimeOfDay(end)}';
    }

    return SizedBox(
      height: 36,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          stamp(id: 'rest', label: s.chipRest, color: const Color(0xFF9CA3AF)),
          for (final id in workIds)
            stamp(
              id: id,
              label: workLabel(id),
              color: _shifts == null
                  ? AppColors.primary
                  : ShiftStore.colorForId(_shifts!, id),
            ),
        ],
      ),
    );
  }

  Widget _pickChip({
    required String label,
    required Color color,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: selected ? color.withValues(alpha: 0.18) : const Color(0xFFF3F4F6),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: selected ? color : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = BossStrings.of(context);
    final l10n = AppLocalizations.of(context)!;
    final list = _ws.activeEmployees;
    final days = _weekDays;
    final locale = Localizations.localeOf(context).toString();
    final rangeLabel =
        '${DateFormat.Md(locale).format(days.first)} – ${DateFormat.Md(locale).format(days.last)}';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: Text(s.scheduleTitle),
        centerTitle: false,
        actions: [
          TextButton(
            onPressed: _loading ? null : _openMonthPage,
            child: Text(
              s.viewMonthSchedule,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: _loading ? null : _openShiftTemplates,
            child: Text(
              s.shiftTemplates,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (v) {
              switch (v) {
                case 'export':
                  _exportWeek();
                case 'clear':
                  _clearWeek();
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'export',
                child: Text(s.exportWeekSchedule),
              ),
              PopupMenuItem(
                value: 'clear',
                child: Text(s.clearWeekSchedule),
              ),
            ],
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : list.isEmpty
          ? Center(
              child: Text(
                s.emptyTitle,
                style: TextStyle(color: AppColors.textSecondary),
              ),
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 8, 4, 4),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => _shiftWeek(-1),
                        icon: const Icon(Icons.chevron_left),
                      ),
                      Expanded(
                        child: Text(
                          rangeLabel,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => _shiftWeek(1),
                        icon: const Icon(Icons.chevron_right),
                      ),
                    ],
                  ),
                ),
                _stampBar(s, l10n),
                if (_showStampGuide) _stampGuideBubble(s),
                if (_stampId != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                    child: Text(
                      s.batchDayHint,
                      style: AppText.bodySecondary.copyWith(fontSize: 11),
                    ),
                  ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: _headerRow(days, s),
                ),
                const Divider(height: 1),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _reload,
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(8, 4, 8, 16),
                      itemCount: list.length,
                      itemBuilder: (context, i) {
                        final e = list[i];
                        return KeyedSubtree(
                          key: _rowKeys[e.id],
                          child: _employeeRow(e, days, s, l10n),
                        );
                      },
                    ),
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Builder(
                          builder: (_) {
                            final labor = _weekLabor();
                            final hours = NumberFormatHelper.formatDisplayHours(
                              labor.minutes / 60.0,
                            );
                            final parts = <String>[s.plannedHoursShort(hours)];
                            if (labor.hasCost) {
                              parts.add(
                                s.roughCostShort(
                                  NumberFormatHelper.formatAmount(labor.cost),
                                ),
                              );
                            }
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Text(
                                parts.join(' · '),
                                textAlign: TextAlign.center,
                                style: AppText.bodySecondary.copyWith(
                                  fontSize: 12,
                                ),
                              ),
                            );
                          },
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: _applyWeekPattern,
                                child: Text(s.applyWeekPattern),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: FilledButton.tonal(
                                onPressed: _copyPrevWeek,
                                child: Text(s.copyPrevWeek),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _headerRow(List<DateTime> days, BossStrings s) {
    return Row(
      children: [
        SizedBox(width: _nameWidth),
        for (final day in days)
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onLongPress: _stampId == null ? null : () => _stampEntireDay(day),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  children: [
                    Text(
                      s.weekdayShort(day.weekday),
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${day.day}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _employeeRow(
    BossEmployee e,
    List<DateTime> days,
    BossStrings s,
    AppLocalizations l10n,
  ) {
    final focused = e.id == widget.focusEmployeeId;
    final name = e.name.trim().isEmpty ? '—' : e.name.trim();
    final roster = _rosters[e.id] ?? ScheduleRoster.empty;
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: focused
            ? AppColors.primary.withValues(alpha: 0.05)
            : Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          SizedBox(
            width: _nameWidth,
            child: InkWell(
              onTap: () => _openRules(e),
              onLongPress: () => _shareEmployee(e),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 8),
                child: Text(
                  name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
          for (final day in days)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: _cell(e, day, roster.resolve(day), s, l10n),
              ),
            ),
        ],
      ),
    );
  }

  Widget _cell(
    BossEmployee e,
    DateTime day,
    DaySchedule plan,
    BossStrings s,
    AppLocalizations l10n,
  ) {
    final shifts = _shifts;
    String label = '';
    Color color = const Color(0xFFD1D5DB);
    var filled = false;

    if (plan.scheduled && plan.rest) {
      label = s.chipRest;
      color = const Color(0xFF9CA3AF);
      filled = true;
    } else if (plan.scheduled && !plan.rest && plan.shiftId != null) {
      final full = shifts == null
          ? plan.shiftId!
          : ShiftStore.labelForId(l10n, shifts, plan.shiftId!);
      label = _shortLabel(full);
      color = shifts == null
          ? AppColors.primary
          : ShiftStore.colorForId(shifts, plan.shiftId!);
      filled = true;
    }

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => _onCellTap(e, day),
        child: Container(
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: filled ? color : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: filled
                ? null
                : Border.all(
                    color: _stampId != null
                        ? AppColors.primary.withValues(alpha: 0.55)
                        : const Color(0xFFE5E7EB),
                    width: _stampId != null ? 1.5 : 1,
                  ),
          ),
          child: filled
              ? Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                )
              : (_stampId != null
                    ? Icon(
                        Icons.add,
                        size: 16,
                        color: AppColors.primary.withValues(alpha: 0.45),
                      )
                    : null),
        ),
      ),
    );
  }

  String _shortLabel(String full) {
    final t = full.trim();
    if (t.isEmpty) return '';
    final first = String.fromCharCode(t.runes.first);
    if (first.codeUnitAt(0) > 0x2E80) return first;
    return t.length <= 3 ? t : t.substring(0, 3);
  }
}

class _WeekPattern {
  const _WeekPattern({required this.employeeIds, required this.days});

  final Set<String> employeeIds;

  /// weekday → 班次；null 表示休息。
  final Map<int, String?> days;
}

class _BubbleArrowPainter extends CustomPainter {
  _BubbleArrowPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, size.height)
      ..lineTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _BubbleArrowPainter oldDelegate) =>
      oldDelegate.color != color;
}

enum _CellPickKind { rest, work, follow, clear }

class _CellPick {
  const _CellPick._(this.kind, [this.shiftId]);
  const _CellPick.rest() : this._(_CellPickKind.rest);
  const _CellPick.work(String id) : this._(_CellPickKind.work, id);
  const _CellPick.follow() : this._(_CellPickKind.follow);
  const _CellPick.clear() : this._(_CellPickKind.clear);

  final _CellPickKind kind;
  final String? shiftId;
}
