import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../pages/schedule/schedule_page.dart';
import '../utils/app_colors.dart';
import '../utils/app_config.dart';
import '../utils/app_text.dart';
import '../utils/number_format_helper.dart';
import '../utils/schedule_store.dart';
import '../utils/shift_store.dart';
import 'boss_employee.dart';
import 'boss_strings.dart';
import 'boss_workspace.dart';

/// 门店月历：按天看在岗人数，点进当天改人；与周表同一套数据。
class BossStoreMonthPage extends StatefulWidget {
  const BossStoreMonthPage({super.key});

  @override
  State<BossStoreMonthPage> createState() => _BossStoreMonthPageState();
}

class _BossStoreMonthPageState extends State<BossStoreMonthPage> {
  final _ws = BossWorkspace.instance;
  bool _loading = true;
  late DateTime _month;
  int _weekStartWd = DateTime.sunday;
  ShiftConfig? _shifts;
  final Map<String, ScheduleRoster> _rosters = {};
  final Map<String, ({double? hourly, double? daily})> _wages = {};

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = DateTime(now.year, now.month);
    _reload();
  }

  List<DateTime> get _monthDays {
    final last = DateTime(_month.year, _month.month + 1, 0).day;
    return List<DateTime>.generate(
      last,
      (i) => DateTime(_month.year, _month.month, i + 1),
    );
  }

  Future<void> _reload() async {
    setState(() => _loading = true);
    await _ws.ensureLoaded();
    await _ws.deactivateIfIdle();
    final weekStartWd = await AppConfig.getCalendarWeekStart();
    ShiftConfig? shifts;
    if (mounted) shifts = await ShiftStore.load(context);

    final map = <String, ScheduleRoster>{};
    final wages = <String, ({double? hourly, double? daily})>{};
    final start = DateTime(_month.year, _month.month, 1);
    final end = DateTime(_month.year, _month.month + 1, 0);
    for (final e in _ws.activeEmployees) {
      map[e.id] = await _ws.scheduleFor(e);
      final st = await _ws.statsFor(e, start, end);
      wages[e.id] = (hourly: st.hourlySalary, daily: st.dailyWage);
    }
    if (!mounted) return;
    setState(() {
      _weekStartWd = weekStartWd;
      _shifts = shifts;
      _rosters
        ..clear()
        ..addAll(map);
      _wages
        ..clear()
        ..addAll(wages);
      _loading = false;
    });
  }

  void _shiftMonth(int delta) {
    setState(() => _month = DateTime(_month.year, _month.month + delta));
    _reload();
  }

  List<String> get _workShiftIds {
    final shifts = _shifts;
    if (shifts == null) {
      return ShiftStore.builtinIds
          .where((id) => id != ShiftStore.idRest)
          .toList();
    }
    return ShiftStore.enabledIdsInOrder(shifts)
        .where((id) => id != ShiftStore.idRest)
        .toList();
  }

  int _workingCountOn(DateTime day) {
    var n = 0;
    for (final e in _ws.activeEmployees) {
      final plan = (_rosters[e.id] ?? ScheduleRoster.empty).resolve(day);
      if (plan.scheduled && !plan.rest) n++;
    }
    return n;
  }

  /// 当天出现的班别颜色（最多 3 个），用来一眼看出有几种班。
  List<Color> _shiftDotsOn(DateTime day) {
    final colors = <Color>[];
    final seen = <String>{};
    for (final e in _ws.activeEmployees) {
      final plan = (_rosters[e.id] ?? ScheduleRoster.empty).resolve(day);
      if (!plan.scheduled || plan.rest || plan.shiftId == null) continue;
      if (!seen.add(plan.shiftId!)) continue;
      colors.add(
        _shifts == null
            ? AppColors.primary
            : ShiftStore.colorForId(_shifts!, plan.shiftId!),
      );
      if (colors.length >= 3) break;
    }
    return colors;
  }

  ({String? startTime, String? endTime, int? minutes}) _snapshotForShift(
    String? shiftId,
  ) {
    if (shiftId == null || _shifts == null) {
      return (startTime: null, endTime: null, minutes: null);
    }
    final start = ShiftStore.defaultStartTimeForId(_shifts!, shiftId);
    final end = ShiftStore.defaultEndTimeForId(_shifts!, shiftId);
    if (start == null || end == null) {
      return (
        startTime: start == null ? null : ShiftStore.formatTimeOfDay(start),
        endTime: end == null ? null : ShiftStore.formatTimeOfDay(end),
        minutes: null,
      );
    }
    var sm = start.hour * 60 + start.minute;
    var em = end.hour * 60 + end.minute;
    if (em <= sm) em += 24 * 60;
    return (
      startTime: ShiftStore.formatTimeOfDay(start),
      endTime: ShiftStore.formatTimeOfDay(end),
      minutes: em - sm,
    );
  }

  int _plannedMinutes(DaySchedule plan) {
    if (!plan.scheduled || plan.rest) return 0;
    if (plan.startTime != null && plan.endTime != null) {
      final start = ShiftStore.parseTimeOfDay(plan.startTime);
      final end = ShiftStore.parseTimeOfDay(plan.endTime);
      if (start != null && end != null) {
        var sm = start.hour * 60 + start.minute;
        var em = end.hour * 60 + end.minute;
        if (em <= sm) em += 24 * 60;
        return em - sm;
      }
    }
    return plan.minutes;
  }

  ({int minutes, double cost, bool hasCost}) _monthLabor() {
    var minutes = 0;
    var cost = 0.0;
    var hasCost = false;
    final days = _monthDays;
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

  String _cellShort(DaySchedule plan, BossStrings s, AppLocalizations l10n) {
    if (!plan.scheduled) return '—';
    if (plan.rest) return s.chipRest;
    if (plan.shiftId == null) return s.chipWork;
    final full = _shifts == null
        ? plan.shiftId!
        : ShiftStore.labelForId(l10n, _shifts!, plan.shiftId!);
    final t = full.trim();
    if (t.isEmpty) return '';
    final first = String.fromCharCode(t.runes.first);
    if (first.codeUnitAt(0) > 0x2E80) return first;
    return t.length <= 3 ? t : t.substring(0, 3);
  }

  Future<void> _exportMonth() async {
    final s = BossStrings.of(context);
    final l10n = AppLocalizations.of(context)!;
    final days = _monthDays;
    final locale = Localizations.localeOf(context).toString();
    final range = DateFormat.yMMMM(locale).format(_month);
    final store = await _ws.storeName();
    final buf = StringBuffer();
    if (store.trim().isNotEmpty) buf.writeln(store.trim());
    buf.writeln('${s.exportMonthSchedule} $range');
    for (final e in _ws.activeEmployees) {
      final name = e.name.trim().isEmpty ? '—' : e.name.trim();
      final roster = _rosters[e.id] ?? ScheduleRoster.empty;
      final cells = [
        for (final day in days) _cellShort(roster.resolve(day), s, l10n),
      ];
      buf.writeln('$name：${cells.join(' ')}');
    }
    final labor = _monthLabor();
    buf.writeln(
      s.plannedHoursShort(
        NumberFormatHelper.formatDisplayHours(labor.minutes / 60.0),
      ),
    );
    if (labor.hasCost) {
      buf.writeln(
        s.roughCostShort(NumberFormatHelper.formatAmount(labor.cost)),
      );
    }
    await Share.share(buf.toString());
  }

  Future<void> _clearMonth() async {
    final s = BossStrings.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.clearMonthSchedule),
        content: Text(s.clearMonthConfirm),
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
    final days = _monthDays;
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
      SnackBar(content: Text(s.clearMonthDone)),
    );
  }

  Future<void> _editCell(BossEmployee e, DateTime day) async {
    final roster = _rosters[e.id] ?? ScheduleRoster.empty;
    final plan = roster.resolve(day);
    final shifts = _shifts;
    final s = BossStrings.of(context);
    final l10n = AppLocalizations.of(context)!;
    final workIds = _workShiftIds;

    final picked = await showModalBottomSheet<_MonthCellPick>(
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
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _chip(
                      label: s.chipRest,
                      color: const Color(0xFF9CA3AF),
                      selected: plan.scheduled && plan.rest,
                      onTap: () =>
                          Navigator.pop(ctx, const _MonthCellPick.rest()),
                    ),
                    for (final id in workIds)
                      _chip(
                        label: shifts == null
                            ? id
                            : ShiftStore.labelForId(l10n, shifts, id),
                        color: shifts == null
                            ? AppColors.primary
                            : ShiftStore.colorForId(shifts, id),
                        selected:
                            plan.scheduled && !plan.rest && plan.shiftId == id,
                        onTap: () =>
                            Navigator.pop(ctx, _MonthCellPick.work(id)),
                      ),
                  ],
                ),
                if (plan.scheduled)
                  TextButton(
                    onPressed: () =>
                        Navigator.pop(ctx, const _MonthCellPick.clear()),
                    child: Text(s.scheduleClearDay),
                  ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _openPersonal(e);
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
      case _MonthCellPickKind.rest:
        next = roster.withException(day, const ScheduleException(kind: 'rest'));
      case _MonthCellPickKind.work:
        final snap = _snapshotForShift(picked.shiftId);
        next = roster.withException(
          day,
          ScheduleException(
            kind: 'work',
            shiftId: picked.shiftId,
            minutes: snap.minutes,
            startTime: snap.startTime,
            endTime: snap.endTime,
          ),
        );
      case _MonthCellPickKind.clear:
        next = roster.hasRule
            ? roster.withException(day, const ScheduleException(kind: 'clear'))
            : roster.withException(day, null);
    }
    await _ws.saveScheduleFor(e, next);
    if (!mounted) return;
    setState(() => _rosters[e.id] = next);
  }

  Future<void> _openPersonal(BossEmployee e) async {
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

  Future<void> _openDaySheet(DateTime day) async {
    final s = BossStrings.of(context);
    final l10n = AppLocalizations.of(context)!;
    final list = _ws.activeEmployees;
    if (list.isEmpty) return;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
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
                  '${day.month}/${day.day} · ${s.monthDayStaffTitle}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  s.dayStaffCount(_workingCountOn(day)),
                  style: AppText.bodySecondary.copyWith(fontSize: 12),
                ),
                const SizedBox(height: 8),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(ctx).size.height * 0.55,
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, i) {
                      final e = list[i];
                      final plan =
                          (_rosters[e.id] ?? ScheduleRoster.empty).resolve(day);
                      final name =
                          e.name.trim().isEmpty ? '—' : e.name.trim();
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(name),
                        trailing: _planChip(plan, s, l10n),
                        onTap: () {
                          Navigator.pop(ctx);
                          _editCell(e, day);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _planChip(DaySchedule plan, BossStrings s, AppLocalizations l10n) {
    if (!plan.scheduled) {
      return Text('—', style: TextStyle(color: AppColors.textTertiary));
    }
    final label = plan.rest
        ? s.chipRest
        : (plan.shiftId == null
            ? s.chipWork
            : (_shifts == null
                ? plan.shiftId!
                : ShiftStore.labelForId(l10n, _shifts!, plan.shiftId!)));
    final color = plan.rest
        ? const Color(0xFF9CA3AF)
        : (_shifts == null || plan.shiftId == null
            ? AppColors.primary
            : ShiftStore.colorForId(_shifts!, plan.shiftId!));
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _chip({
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

  List<DateTime?> _monthCells() {
    final first = DateTime(_month.year, _month.month, 1);
    final count = DateTime(_month.year, _month.month + 1, 0).day;
    final leading = _weekStartWd == DateTime.monday
        ? first.weekday - 1
        : first.weekday % 7;
    final cells = <DateTime?>[
      for (var i = 0; i < leading; i++) null,
      for (var d = 1; d <= count; d++) DateTime(_month.year, _month.month, d),
    ];
    while (cells.length % 7 != 0) {
      cells.add(null);
    }
    return cells;
  }

  @override
  Widget build(BuildContext context) {
    final s = BossStrings.of(context);
    final locale = Localizations.localeOf(context).toString();
    final list = _ws.activeEmployees;
    final headers = [
      for (var i = 0; i < 7; i++)
        s.weekdayShort(
          _weekStartWd == DateTime.monday
              ? (i + 1)
              : (i == 0 ? DateTime.sunday : i),
        ),
    ];
    final cells = _monthCells();
    final today = DateTime.now();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: Text(s.storeMonthTitle),
        centerTitle: true,
        actions: [
          PopupMenuButton<String>(
            onSelected: (v) {
              switch (v) {
                case 'export':
                  _exportMonth();
                case 'clear':
                  _clearMonth();
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'export',
                child: Text(s.exportMonthSchedule),
              ),
              PopupMenuItem(
                value: 'clear',
                child: Text(s.clearMonthSchedule),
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
                            onPressed: () => _shiftMonth(-1),
                            icon: const Icon(Icons.chevron_left),
                          ),
                          Expanded(
                            child: Text(
                              DateFormat.yMMMM(locale).format(_month),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => _shiftMonth(1),
                            icon: const Icon(Icons.chevron_right),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                      child: Text(
                        '${s.monthDayHint} · ${s.monthDotLegend}',
                        style: AppText.bodySecondary.copyWith(fontSize: 11),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: _reload,
                        child: ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
                          children: [
                            Row(
                              children: [
                                for (final h in headers)
                                  Expanded(
                                    child: Center(
                                      child: Text(
                                        h,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: cells.length,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 7,
                                mainAxisSpacing: 6,
                                crossAxisSpacing: 6,
                                childAspectRatio: 0.78,
                              ),
                              itemBuilder: (context, i) {
                                final day = cells[i];
                                if (day == null) {
                                  return const SizedBox.shrink();
                                }
                                final working = _workingCountOn(day);
                                final dots = _shiftDotsOn(day);
                                final isToday = day.year == today.year &&
                                    day.month == today.month &&
                                    day.day == today.day;
                                return Material(
                                  color: working > 0
                                      ? AppColors.primary
                                          .withValues(alpha: 0.06)
                                      : const Color(0xFFF9FAFB),
                                  borderRadius: BorderRadius.circular(10),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(10),
                                    onTap: () => _openDaySheet(day),
                                    child: Container(
                                      padding: const EdgeInsets.fromLTRB(
                                        4,
                                        6,
                                        4,
                                        4,
                                      ),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: isToday
                                              ? AppColors.primary
                                              : const Color(0xFFE5E7EB),
                                          width: isToday ? 1.5 : 1,
                                        ),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${day.day}',
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                              color: isToday
                                                  ? AppColors.primary
                                                  : AppColors.textPrimary,
                                            ),
                                          ),
                                          const Spacer(),
                                          Text(
                                            working > 0
                                                ? s.dayStaffCount(working)
                                                : '—',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: working > 0
                                                  ? AppColors.textPrimary
                                                  : AppColors.textTertiary,
                                            ),
                                          ),
                                          if (dots.isNotEmpty) ...[
                                            const SizedBox(height: 3),
                                            Row(
                                              children: [
                                                for (final c in dots)
                                                  Container(
                                                    width: 6,
                                                    height: 6,
                                                    margin:
                                                        const EdgeInsets.only(
                                                      right: 2,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: c,
                                                      shape: BoxShape.circle,
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                        child: Builder(
                          builder: (_) {
                            final labor = _monthLabor();
                            final hours =
                                NumberFormatHelper.formatDisplayHours(
                              labor.minutes / 60.0,
                            );
                            final parts = <String>[
                              s.plannedHoursShort(hours),
                            ];
                            if (labor.hasCost) {
                              parts.add(
                                s.roughCostShort(
                                  NumberFormatHelper.formatAmount(labor.cost),
                                ),
                              );
                            }
                            return Text(
                              parts.join(' · '),
                              textAlign: TextAlign.center,
                              style: AppText.bodySecondary
                                  .copyWith(fontSize: 12),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }
}

enum _MonthCellPickKind { rest, work, clear }

class _MonthCellPick {
  const _MonthCellPick._(this.kind, [this.shiftId]);
  const _MonthCellPick.rest() : this._(_MonthCellPickKind.rest);
  const _MonthCellPick.work(String id) : this._(_MonthCellPickKind.work, id);
  const _MonthCellPick.clear() : this._(_MonthCellPickKind.clear);

  final _MonthCellPickKind kind;
  final String? shiftId;
}
