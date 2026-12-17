import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../../boss/boss_attendance.dart';
import '../../boss/boss_strings.dart';
import '../../l10n/app_localizations.dart';
import '../../region/region_factory.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_config.dart';
import '../../utils/app_text.dart';
import '../../utils/schedule_store.dart';
import '../../utils/shift_store.dart';
import '../settings/shift_management_page.dart';

/// 排班页：月历、几天一轮 / 按星期排、改某一天、进入班别。
class SchedulePage extends StatefulWidget {
  const SchedulePage({
    super.key,
    this.bossMode = false,
    this.employeeName,
  });

  /// 老板端打开时：班次模板走门店统一入口，可分享该员工班表。
  final bool bossMode;
  final String? employeeName;

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  ScheduleRoster _roster = ScheduleRoster.empty;
  ShiftConfig? _shifts;
  int _weekStart = DateTime.sunday;
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime _selected = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final roster = await ScheduleStore.load();
    if (!mounted) return;
    final shifts = await ShiftStore.load(context);
    if (!mounted) return;
    final weekStart = await AppConfig.getCalendarWeekStart();
    if (!mounted) return;
    setState(() {
      _roster = roster;
      _shifts = shifts;
      _weekStart = weekStart;
      _loading = false;
    });
  }

  Future<void> _save(ScheduleRoster roster) async {
    await ScheduleStore.save(roster);
    if (!mounted) return;
    setState(() => _roster = roster);
  }

  Future<void> _shareEmployeeWeek() async {
    final s = BossStrings.of(context);
    final l10n = AppLocalizations.of(context)!;
    final name = (widget.employeeName ?? '').trim().isEmpty
        ? '—'
        : widget.employeeName!.trim();
    final weekStartWeekday = _weekStart;
    final today = DateTime.now();
    final start = bossWeekStart(
      DateTime(today.year, today.month, today.day),
      weekStartWeekday,
    );
    final days = List<DateTime>.generate(
      7,
      (i) => DateTime(start.year, start.month, start.day + i),
    );
    final locale = Localizations.localeOf(context).toString();
    final range =
        '${DateFormat.Md(locale).format(days.first)} – ${DateFormat.Md(locale).format(days.last)}';
    String short(DaySchedule plan) {
      if (!plan.scheduled) return '·';
      if (plan.rest) return l10n.scheduleRestMark;
      if (plan.shiftId == null) return '班';
      final label = ShiftStore.labelForId(l10n, _shifts ?? _fallbackShifts(), plan.shiftId!);
      final t = label.trim();
      if (t.isEmpty) return '班';
      final first = String.fromCharCode(t.runes.first);
      if (first.codeUnitAt(0) > 0x2E80) return first;
      return t.length <= 3 ? t : t.substring(0, 3);
    }

    final buf = StringBuffer()
      ..writeln(s.shareEmployeeWeek(name))
      ..writeln(range)
      ..writeln(days.map((d) {
        // weekday short via BossStrings
        return s.weekdayShort(d.weekday);
      }).join(' '));
    final cells = [for (final d in days) short(_roster.resolve(d))];
    buf.writeln('$name：${cells.join(' ')}');
    await Share.share(buf.toString());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final s = BossStrings.of(context);
    final title = widget.bossMode &&
            (widget.employeeName ?? '').trim().isNotEmpty
        ? widget.employeeName!.trim()
        : l10n.schedulePageTitle;
    return Scaffold(
      backgroundColor: AppColors.backgroundCanvas,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          title,
          style: AppText.pageTitle.copyWith(color: Colors.white),
        ),
        centerTitle: true,
        actions: [
          if (widget.bossMode)
            IconButton(
              tooltip: s.shareWeekSchedule,
              onPressed: _loading ? null : _shareEmployeeWeek,
              icon: const Icon(Icons.share_outlined, color: Colors.white),
            )
          else
            TextButton(
              onPressed: _openShiftTypes,
              child: Text(
                l10n.scheduleShiftTypes,
                style: AppText.button.copyWith(color: Colors.white, fontSize: 16),
              ),
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                _buildCalendarCard(l10n),
                if (widget.bossMode) ...[
                  const SizedBox(height: 12),
                  Text(
                    BossStrings.of(context).personalScheduleBossHint,
                    style: AppText.bodySecondary,
                    textAlign: TextAlign.center,
                  ),
                ] else ...[
                  const SizedBox(height: 12),
                  _buildRuleCard(l10n),
                ],
              ],
            ),
    );
  }

  Widget _buildRuleCard(AppLocalizations l10n) {
    final segments = _segmentsCoveringMonth(_month);
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (segments.isEmpty)
            Text(l10n.scheduleNoRule, style: AppText.bodySecondary)
          else
            for (var index = 0; index < segments.length; index++) ...[
              InkWell(
                onTap: () => _editSegment(segments[index]),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _rangeLabel(l10n, segments[index]),
                              style: AppText.listTitle.copyWith(fontWeight: AppText.medium),
                            ),
                            const SizedBox(height: 4),
                            Text(_segmentSummary(l10n, segments[index]), style: AppText.bodySecondary),
                            if (segments[index].mode == ScheduleMode.cycle) ...[
                              const SizedBox(height: 2),
                              Text(_cycleSequence(l10n, segments[index]), style: AppText.bodySecondary),
                            ],
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right, color: AppColors.textTertiary),
                    ],
                  ),
                ),
              ),
              if (index != segments.length - 1) const Divider(height: 1),
            ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _ruleButton(
                  label: l10n.scheduleSetCycle,
                  onPressed: _addCycle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ruleButton(
                  label: l10n.scheduleSetWeekdays,
                  onPressed: _addWeekdays,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _ruleButton({
    required String label,
    required VoidCallback onPressed,
  }) {
    final style = AppText.button.copyWith(fontSize: 15);
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        side: const BorderSide(color: AppColors.primary),
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: Text(label, style: style.copyWith(color: AppColors.primary)),
    );
  }

  Widget _buildCalendarCard(AppLocalizations l10n) {
    final locale = Localizations.localeOf(context).toString();
    final monthLabel = DateFormat.yMMMM(locale).format(_month);
    final headers = _weekdayHeaders(l10n);
    final cells = _monthCells();
    return _card(
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => _shiftMonth(-1),
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: Text(monthLabel, textAlign: TextAlign.center, style: AppText.sectionTitle),
              ),
              IconButton(
                onPressed: () => _shiftMonth(1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          Row(
            children: [
              for (final label in headers)
                Expanded(
                  child: Text(label, textAlign: TextAlign.center, style: AppText.caption),
                ),
            ],
          ),
          const SizedBox(height: 8),
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 0.65,
            children: [
              for (final day in cells) day == null ? const SizedBox.shrink() : _dayCell(l10n, day),
            ],
          ),
        ],
      ),
    );
  }

  Widget _dayCell(AppLocalizations l10n, DateTime day) {
    final plan = _roster.resolve(day);
    final selected = _isSameDay(day, _selected);
    final today = _isSameDay(day, DateTime.now());
    final color = _planColor(plan);
    final labels = _cellLabels(l10n, plan);
    final holiday = RegionFactory.current.isHoliday(day);
    return GestureDetector(
      onTap: () {
        setState(() => _selected = day);
        _editDay(day);
      },
      child: Container(
        margin: const EdgeInsets.all(2),
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        decoration: BoxDecoration(
          color: plan.scheduled ? color.withValues(alpha: 0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? AppColors.primary : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            Row(
              children: [
                const Expanded(child: SizedBox.shrink()),
                Container(
                  width: 22,
                  height: 22,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: today ? AppColors.primary : Colors.transparent,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${day.day}',
                    style: AppText.caption.copyWith(
                      color: today ? Colors.white : AppColors.textPrimary,
                      fontWeight: AppText.medium,
                    ),
                  ),
                ),
                Expanded(
                  child: holiday
                      ? Text(
                          l10n.scheduleHolidayMark,
                          textAlign: TextAlign.right,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 9,
                            height: 1,
                            color: Color(0xFFE53935),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
            const SizedBox(height: 2),
            for (final label in labels)
              Text(
                label.text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.caption.copyWith(
                  color: label.color,
                  fontSize: 10,
                  height: 1.15,
                ),
              ),
            const Spacer(),
            SizedBox(
              height: 6,
              child: plan.fromException
                  ? Center(
                      child: Container(
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundWhite,
        borderRadius: BorderRadius.circular(12),
      ),
      child: child,
    );
  }

  Future<void> _openShiftTypes() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ShiftManagementPage()),
    );
    if (!mounted) return;
    final shifts = await ShiftStore.load(context);
    if (!mounted) return;
    setState(() => _shifts = shifts);
  }

  Future<void> _addCycle() {
    final start = DateTime(_month.year, _month.month, 1);
    final end = DateTime(_month.year, _month.month + 1, 0);
    return _editCycle(
      ScheduleSegment(
        id: '',
        mode: ScheduleMode.cycle,
        start: start,
        end: end,
        cycle: ScheduleRoster.defaultCycle,
        weekdayShifts: ScheduleRoster.defaultWeekdays,
        plannedMinutes: 10 * 60,
      ),
    );
  }

  Future<void> _addWeekdays() {
    final start = DateTime(_month.year, _month.month, 1);
    final end = DateTime(_month.year, _month.month + 1, 0);
    return _editWeekdays(
      ScheduleSegment(
        id: '',
        mode: ScheduleMode.weekdays,
        start: start,
        end: end,
        cycle: ScheduleRoster.defaultCycle,
        weekdayShifts: ScheduleRoster.defaultWeekdays,
        plannedMinutes: 10 * 60,
      ),
    );
  }

  List<ScheduleSegment> _segmentsCoveringMonth(DateTime month) {
    final first = DateTime(month.year, month.month, 1);
    final last = DateTime(month.year, month.month + 1, 0);
    return _roster.sortedSegments.where((segment) {
      final start = DateTime(segment.start.year, segment.start.month, segment.start.day);
      if (start.isAfter(last)) return false;
      final end = segment.end;
      if (end == null) return true;
      return !DateTime(end.year, end.month, end.day).isBefore(first);
    }).toList();
  }

  Future<void> _editSegment(ScheduleSegment segment) {
    if (segment.mode == ScheduleMode.weekdays) return _editWeekdays(segment);
    return _editCycle(segment);
  }

  Future<void> _editCycle(ScheduleSegment segment) async {
    final result = await showModalBottomSheet<_SegmentDraft>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.backgroundWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => _CycleSheet(
        start: segment.start,
        end: segment.end,
        slots: segment.cycle,
        minutes: segment.plannedMinutes,
        skipHolidays: segment.skipHolidays,
        shifts: _shifts,
        weekStart: _weekStart,
        canDelete: segment.id.isNotEmpty,
      ),
    );
    if (result == null) return;
    await _applyDraft(segment.id, ScheduleMode.cycle, result);
  }

  Future<void> _editWeekdays(ScheduleSegment segment) async {
    final result = await showModalBottomSheet<_SegmentDraft>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.backgroundWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => _WeekdaySheet(
        start: segment.start,
        end: segment.end,
        weekdayShifts: Map<int, String>.from(segment.weekdayShifts),
        weekdayShifts2: Map<int, String>.from(segment.weekdayShifts2),
        minutes: segment.plannedMinutes,
        shifts: _shifts,
        weekStart: _weekStart,
        canDelete: segment.id.isNotEmpty,
      ),
    );
    if (result == null) return;
    await _applyDraft(segment.id, ScheduleMode.weekdays, result);
  }

  Future<void> _applyDraft(String id, ScheduleMode mode, _SegmentDraft result) async {
    if (result.deleted) {
      if (id.isEmpty) return;
      await _save(_roster.removeSegment(id));
      return;
    }
    final segment = ScheduleSegment(
      id: id.isEmpty ? 'segment-${DateTime.now().microsecondsSinceEpoch}' : id,
      mode: mode,
      start: DateTime(result.start.year, result.start.month, result.start.day),
      end: result.end == null ? null : DateTime(result.end!.year, result.end!.month, result.end!.day),
      cycle: result.slots,
      weekdayShifts: result.weekdayShifts,
      weekdayShifts2: result.weekdayShifts2,
      plannedMinutes: result.minutes,
      skipHolidays: mode == ScheduleMode.cycle && result.skipHolidays,
    );
    await _save(_roster.upsert(segment));
  }

  Future<void> _editDay(DateTime day) async {
    if (widget.bossMode) {
      await _editDayBoss(day);
      return;
    }
    final plan = _roster.resolve(day);
    final result = await showModalBottomSheet<_DayEdit>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.backgroundWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        final fallback = _roster.plannedMinutesOn(day);
        final restDay = plan.scheduled && plan.rest;
        final shiftId = restDay ? '' : _workShiftId(plan.shiftId ?? _roster.defaultShiftIdOn(day));
        final second = restDay ? null : plan.shiftId2;
        final minutes = !restDay && plan.fromException && plan.scheduled ? plan.minutes : fallback;
        return _DaySheet(
          date: day,
          minutes: minutes,
          shiftId: shiftId,
          shiftId2: second,
          shifts: _shifts,
          holidaySkips: _roster.segmentOn(day)?.skipHolidays ?? false,
        );
      },
    );
    if (result == null) return;
    final next = switch (result.kind) {
      _DayEditKind.work => _sameAsRule(
          day,
          rest: false,
          shiftId: result.shiftId,
          shiftId2: result.shiftId2,
          minutes: result.minutes,
        )
          ? _roster.withException(day, null)
          : _roster.withException(
              day,
              ScheduleException(
                kind: 'work',
                minutes: result.minutes,
                shiftId: result.shiftId,
                shiftId2: result.shiftId2,
              ),
            ),
      _DayEditKind.rest => _sameAsRule(day, rest: true)
          ? _roster.withException(day, null)
          : _roster.withException(day, const ScheduleException(kind: 'rest')),
      _DayEditKind.clear => _roster.segmentOn(day) == null
          ? _roster.withException(day, null)
          : _roster.withException(day, const ScheduleException(kind: 'clear')),
      _DayEditKind.follow => _roster.withException(day, null),
    };
    await _save(next);
  }

  /// 老板端：只改当天班别，和门店周表同一套数据，不再走个人「规则」。
  Future<void> _editDayBoss(DateTime day) async {
    final plan = _roster.resolve(day);
    final shifts = _shifts;
    final s = BossStrings.of(context);
    final l10n = AppLocalizations.of(context)!;
    final workIds = shifts == null
        ? ShiftStore.builtinIds.where((id) => id != ShiftStore.idRest).toList()
        : ShiftStore.enabledIdsInOrder(shifts)
            .where((id) => id != ShiftStore.idRest)
            .toList();
    final visible = workIds.isEmpty
        ? ShiftStore.builtinIds.where((id) => id != ShiftStore.idRest).toList()
        : workIds;

    final picked = await showModalBottomSheet<_DayEdit>(
      context: context,
      backgroundColor: AppColors.backgroundWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        final locale = Localizations.localeOf(context).toString();
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  DateFormat.MMMEd(locale).format(day),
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
                    ChoiceChip(
                      label: Text(s.stampRest),
                      selected: plan.scheduled && plan.rest,
                      selectedColor: const Color(0xFF9CA3AF),
                      labelStyle: TextStyle(
                        color: plan.scheduled && plan.rest
                            ? Colors.white
                            : AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (_) => Navigator.pop(
                        ctx,
                        const _DayEdit(_DayEditKind.rest),
                      ),
                    ),
                    for (final id in visible)
                      ChoiceChip(
                        label: Text(
                          shifts == null
                              ? id
                              : ShiftStore.labelForId(l10n, shifts, id),
                        ),
                        selected: plan.scheduled &&
                            !plan.rest &&
                            plan.shiftId == id,
                        selectedColor: shifts == null
                            ? AppColors.primary
                            : ShiftStore.colorForId(shifts, id),
                        labelStyle: TextStyle(
                          color: plan.scheduled &&
                                  !plan.rest &&
                                  plan.shiftId == id
                              ? Colors.white
                              : AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (_) => Navigator.pop(
                          ctx,
                          _DayEdit(_DayEditKind.work, shiftId: id),
                        ),
                      ),
                  ],
                ),
                if (plan.scheduled)
                  TextButton(
                    onPressed: () => Navigator.pop(
                      ctx,
                      const _DayEdit(_DayEditKind.clear),
                    ),
                    child: Text(s.scheduleClearDay),
                  ),
              ],
            ),
          ),
        );
      },
    );
    if (picked == null) return;

    final ScheduleRoster next;
    switch (picked.kind) {
      case _DayEditKind.rest:
        next = _roster.withException(
          day,
          const ScheduleException(kind: 'rest'),
        );
      case _DayEditKind.work:
        final id = picked.shiftId!;
        final snap = _snapshotForShift(id);
        next = _roster.withException(
          day,
          ScheduleException(
            kind: 'work',
            shiftId: id,
            minutes: snap.minutes,
            startTime: snap.startTime,
            endTime: snap.endTime,
          ),
        );
      case _DayEditKind.clear:
        next = _roster.hasRule
            ? _roster.withException(
                day, const ScheduleException(kind: 'clear'))
            : _roster.withException(day, null);
      case _DayEditKind.follow:
        next = _roster.withException(day, null);
    }
    await _save(next);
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

  bool _sameAsRule(
    DateTime day, {
    required bool rest,
    String? shiftId,
    String? shiftId2,
    int? minutes,
  }) {
    final segment = _roster.segmentOn(day);
    if (segment == null) return false;
    final rule = segment.resolve(day);
    if (rest) return rule.rest;
    if (rule.rest || !rule.scheduled || rule.shiftId == null) return false;
    if (shiftId != rule.shiftId) return false;
    final second = shiftId2 == null || shiftId2.isEmpty ? null : shiftId2;
    if (second != rule.shiftId2) return false;
    final expected = segment.plannedMinutes;
    return minutes == expected;
  }

  void _shiftMonth(int delta) {
    setState(() {
      _month = DateTime(_month.year, _month.month + delta);
      final last = DateTime(_month.year, _month.month + 1, 0).day;
      final day = _selected.day.clamp(1, last);
      _selected = DateTime(_month.year, _month.month, day);
    });
  }

  List<DateTime?> _monthCells() {
    final first = DateTime(_month.year, _month.month, 1);
    final count = DateTime(_month.year, _month.month + 1, 0).day;
    final leading = _weekStart == DateTime.monday ? first.weekday - 1 : first.weekday % 7;
    final cells = <DateTime?>[
      for (var i = 0; i < leading; i++) null,
      for (var day = 1; day <= count; day++) DateTime(_month.year, _month.month, day),
    ];
    while (cells.length % 7 != 0) {
      cells.add(null);
    }
    return cells;
  }

  List<String> _weekdayHeaders(AppLocalizations l10n) {
    final labels = [
      l10n.weekdayMon,
      l10n.weekdayTue,
      l10n.weekdayWed,
      l10n.weekdayThu,
      l10n.weekdayFri,
      l10n.weekdaySat,
      l10n.weekdaySun,
    ];
    if (_weekStart == DateTime.sunday) {
      return [labels[6], ...labels.take(6)];
    }
    return labels;
  }

  String _rangeLabel(AppLocalizations l10n, ScheduleSegment segment) {
    final locale = Localizations.localeOf(context).toString();
    final start = DateFormat.yMMMd(locale).format(segment.start);
    if (segment.end == null) return '$start  ${l10n.scheduleNoEnd}';
    final end = DateFormat.yMMMd(locale).format(segment.end!);
    return '$start – $end';
  }

  String _segmentSummary(AppLocalizations l10n, ScheduleSegment segment) {
    final hours = l10n.schedulePlannedHoursValue(_formatHours(segment.plannedMinutes));
    if (segment.mode == ScheduleMode.cycle) {
      final summary = '${l10n.scheduleCycleSummary(segment.workDays, segment.restDays)} · $hours';
      if (!segment.skipHolidays) return summary;
      return '$summary · ${l10n.scheduleSkipHolidays}';
    }
    return '${l10n.scheduleWeekdaySummary} · $hours';
  }

  String _cycleSequence(AppLocalizations l10n, ScheduleSegment segment) {
    final shifts = _shifts;
    return segment.cycle.map((slot) => _slotNames(l10n, shifts, slot)).join(' · ');
  }

  String _slotNames(AppLocalizations l10n, ShiftConfig? shifts, ScheduleSlot slot) {
    if (slot.rest || shifts == null || slot.shiftId == null) return l10n.scheduleRestMark;
    final first = ShiftStore.labelForId(l10n, shifts, slot.shiftId!);
    if (slot.shiftId2 == null) return first;
    return '$first/${ShiftStore.labelForId(l10n, shifts, slot.shiftId2!)}';
  }

  List<({String text, Color color})> _cellLabels(AppLocalizations l10n, DaySchedule plan) {
    final config = _shifts ?? _fallbackShifts();
    if (!plan.scheduled) return const [];
    if (plan.rest || plan.shiftId == null) {
      return [(text: l10n.scheduleRestMark, color: ShiftStore.colorForId(config, ShiftStore.idRest))];
    }
    final labels = <({String text, Color color})>[
      (text: ShiftStore.labelForId(l10n, config, plan.shiftId!), color: ShiftStore.colorForId(config, plan.shiftId!)),
    ];
    final second = plan.shiftId2;
    if (second != null) {
      labels.add((text: ShiftStore.labelForId(l10n, config, second), color: ShiftStore.colorForId(config, second)));
    }
    return labels;
  }

  Color _planColor(DaySchedule plan) {
    if (plan.rest) {
      return ShiftStore.colorForId(_shifts ?? _fallbackShifts(), ShiftStore.idRest);
    }
    final id = plan.shiftId ?? ShiftStore.idMorning;
    return ShiftStore.colorForId(_shifts ?? _fallbackShifts(), id);
  }

  ShiftConfig _fallbackShifts() {
    return const ShiftConfig(
      allShiftIds: ShiftStore.builtinIds,
      enabledShiftIds: ShiftStore.builtinIds,
      customShiftNames: {},
      shiftColorValues: {},
    );
  }

  String _workShiftId(String? preferred) {
    final ids = _workShiftIds();
    if (preferred != null && ids.contains(preferred)) return preferred;
    return ids.isEmpty ? ShiftStore.idMorning : ids.first;
  }

  List<String> _workShiftIds() {
    final shifts = _shifts;
    if (shifts == null) {
      return ShiftStore.builtinIds.where((id) => id != ShiftStore.idRest).toList();
    }
    final enabled = ShiftStore.enabledIdsInOrder(shifts)
        .where((id) => id != ShiftStore.idRest)
        .toList();
    if (enabled.isNotEmpty) return enabled;
    return shifts.allShiftIds.where((id) => id != ShiftStore.idRest).toList();
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

String _formatHours(int minutes) {
  if (minutes % 60 == 0) return '${minutes ~/ 60}';
  return (minutes / 60).toStringAsFixed(1);
}

class _SegmentDraft {
  const _SegmentDraft({
    required this.deleted,
    required this.start,
    required this.end,
    required this.minutes,
    this.slots = const [],
    this.weekdayShifts = const {},
    this.weekdayShifts2 = const {},
    this.skipHolidays = false,
  });

  final bool deleted;
  final DateTime start;
  final DateTime? end;
  final int minutes;
  final List<ScheduleSlot> slots;
  final Map<int, String> weekdayShifts;
  final Map<int, String> weekdayShifts2;
  final bool skipHolidays;
}

class _CycleSheet extends StatefulWidget {
  const _CycleSheet({
    required this.start,
    required this.end,
    required this.slots,
    required this.minutes,
    required this.skipHolidays,
    required this.shifts,
    required this.weekStart,
    this.canDelete = false,
  });

  final DateTime start;
  final DateTime? end;
  final List<ScheduleSlot> slots;
  final int minutes;
  final bool skipHolidays;
  final ShiftConfig? shifts;
  final int weekStart;
  final bool canDelete;

  @override
  State<_CycleSheet> createState() => _CycleSheetState();
}

class _CycleSheetState extends State<_CycleSheet> {
  late DateTime _start;
  late DateTime? _end;
  late List<ScheduleSlot> _slots;
  late int _minutes;
  late bool _skipHolidays;

  @override
  void initState() {
    super.initState();
    _start = widget.start;
    _end = widget.end;
    _slots = List<ScheduleSlot>.from(widget.slots);
    _minutes = widget.minutes;
    _skipHolidays = widget.skipHolidays;
  }

  int get _workDays => _slots.where((slot) => !slot.rest).length;

  int get _restDays => _slots.where((slot) => slot.rest).length;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return _sheet(
      context,
      title: l10n.scheduleSetCycle,
      children: [
        _RangeFields(
          start: _start,
          end: _end,
          weekStart: widget.weekStart,
          onChanged: (start, end) => setState(() {
            _start = start;
            _end = end;
          }),
        ),
        _stepper(
          label: l10n.scheduleWorkDays,
          value: '$_workDays',
          onMinus: _workDays > 1 ? () => _resize(workDelta: -1) : null,
          onPlus: _workDays < 14 ? () => _resize(workDelta: 1) : null,
        ),
        _stepper(
          label: l10n.scheduleRestDays,
          value: '$_restDays',
          onMinus: _restDays > 1 ? () => _resize(restDelta: -1) : null,
          onPlus: _restDays < 14 ? () => _resize(restDelta: 1) : null,
        ),
        _stepper(
          label: l10n.schedulePlannedHours,
          value: '${_formatHours(_minutes)}${l10n.suffixHour}',
          onMinus: _minutes > 60 ? () => setState(() => _minutes -= 30) : null,
          onPlus: _minutes < 16 * 60 ? () => setState(() => _minutes += 30) : null,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.scheduleSkipHolidays, style: AppText.body),
                  const SizedBox(height: 2),
                  Text(l10n.scheduleSkipHolidaysHint, style: AppText.caption),
                ],
              ),
            ),
            Switch(
              value: _skipHolidays,
              onChanged: (value) => setState(() => _skipHolidays = value),
            ),
          ],
        ),
        const SizedBox(height: 4),
        for (var index = 0; index < _slots.length; index++)
          _SlotRow(
            label: l10n.scheduleCycleDay(index + 1),
            slot: _slots[index],
            shifts: widget.shifts,
            onChanged: (slot) => setState(() => _slots[index] = slot),
          ),
        const SizedBox(height: 12),
        _saveButton(l10n, () {
          if (_workDays < 1) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.schedulePickWeekday)),
            );
            return;
          }
          Navigator.pop(
            context,
            _SegmentDraft(
              deleted: false,
              start: _start,
              end: _end,
              minutes: _minutes,
              slots: List<ScheduleSlot>.from(_slots),
              skipHolidays: _skipHolidays,
            ),
          );
        }),
        if (widget.canDelete) ...[
          const SizedBox(height: 8),
          _deleteButton(
            l10n,
            () => Navigator.pop(
              context,
              _SegmentDraft(deleted: true, start: _start, end: _end, minutes: _minutes),
            ),
          ),
        ],
      ],
    );
  }

  void _resize({int workDelta = 0, int restDelta = 0}) {
    final next = List<ScheduleSlot>.from(_slots);
    if (workDelta > 0) {
      String shiftId = ShiftStore.idMorning;
      String? second;
      var insertAt = next.length;
      for (var i = 0; i < next.length; i++) {
        if (!next[i].rest) {
          insertAt = i + 1;
          if (next[i].shiftId != null) shiftId = next[i].shiftId!;
          second = next[i].shiftId2;
        }
      }
      next.insert(insertAt, ScheduleSlot(rest: false, shiftId: shiftId, shiftId2: second));
    } else if (workDelta < 0) {
      final index = next.lastIndexWhere((slot) => !slot.rest);
      if (index >= 0) next.removeAt(index);
    }
    if (restDelta > 0) {
      next.add(const ScheduleSlot(rest: true));
    } else if (restDelta < 0) {
      final index = next.lastIndexWhere((slot) => slot.rest);
      if (index >= 0) next.removeAt(index);
    }
    setState(() => _slots = next);
  }
}

class _WeekdaySheet extends StatefulWidget {
  const _WeekdaySheet({
    required this.start,
    required this.end,
    required this.weekdayShifts,
    required this.weekdayShifts2,
    required this.minutes,
    required this.shifts,
    required this.weekStart,
    this.canDelete = false,
  });

  final DateTime start;
  final DateTime? end;
  final Map<int, String> weekdayShifts;
  final Map<int, String> weekdayShifts2;
  final int minutes;
  final ShiftConfig? shifts;
  final int weekStart;
  final bool canDelete;

  @override
  State<_WeekdaySheet> createState() => _WeekdaySheetState();
}

class _WeekdaySheetState extends State<_WeekdaySheet> {
  late DateTime _start;
  late DateTime? _end;
  late Map<int, String> _weekdayShifts;
  late Map<int, String> _weekdayShifts2;
  late int _minutes;

  @override
  void initState() {
    super.initState();
    _start = widget.start;
    _end = widget.end;
    _weekdayShifts = Map<int, String>.from(widget.weekdayShifts);
    _weekdayShifts2 = Map<int, String>.from(widget.weekdayShifts2);
    _minutes = widget.minutes;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final labels = <int, String>{
      DateTime.monday: l10n.weekdayMon,
      DateTime.tuesday: l10n.weekdayTue,
      DateTime.wednesday: l10n.weekdayWed,
      DateTime.thursday: l10n.weekdayThu,
      DateTime.friday: l10n.weekdayFri,
      DateTime.saturday: l10n.weekdaySat,
      DateTime.sunday: l10n.weekdaySun,
    };
    final order = widget.weekStart == DateTime.sunday
        ? [DateTime.sunday, DateTime.monday, DateTime.tuesday, DateTime.wednesday, DateTime.thursday, DateTime.friday, DateTime.saturday]
        : [DateTime.monday, DateTime.tuesday, DateTime.wednesday, DateTime.thursday, DateTime.friday, DateTime.saturday, DateTime.sunday];
    return _sheet(
      context,
      title: l10n.scheduleSetWeekdays,
      children: [
        _RangeFields(
          start: _start,
          end: _end,
          weekStart: widget.weekStart,
          onChanged: (start, end) => setState(() {
            _start = start;
            _end = end;
          }),
        ),
        _stepper(
          label: l10n.schedulePlannedHours,
          value: '${_formatHours(_minutes)}${l10n.suffixHour}',
          onMinus: _minutes > 60 ? () => setState(() => _minutes -= 30) : null,
          onPlus: _minutes < 16 * 60 ? () => setState(() => _minutes += 30) : null,
        ),
        for (final day in order)
          _SlotRow(
            label: labels[day]!,
            slot: _weekdayShifts[day] == null
                ? const ScheduleSlot(rest: true)
                : ScheduleSlot(
                    rest: false,
                    shiftId: _weekdayShifts[day],
                    shiftId2: _weekdayShifts2[day],
                  ),
            shifts: widget.shifts,
            onChanged: (slot) {
              setState(() {
                if (slot.rest || slot.shiftId == null) {
                  _weekdayShifts.remove(day);
                  _weekdayShifts2.remove(day);
                } else {
                  _weekdayShifts[day] = slot.shiftId!;
                  final second = slot.shiftId2;
                  if (second == null) {
                    _weekdayShifts2.remove(day);
                  } else {
                    _weekdayShifts2[day] = second;
                  }
                }
              });
            },
          ),
        const SizedBox(height: 12),
        _saveButton(l10n, () {
          if (_weekdayShifts.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.schedulePickWeekday)),
            );
            return;
          }
          Navigator.pop(
            context,
            _SegmentDraft(
              deleted: false,
              start: _start,
              end: _end,
              minutes: _minutes,
              weekdayShifts: Map<int, String>.from(_weekdayShifts),
              weekdayShifts2: Map<int, String>.from(_weekdayShifts2),
            ),
          );
        }),
        if (widget.canDelete) ...[
          const SizedBox(height: 8),
          _deleteButton(
            l10n,
            () => Navigator.pop(
              context,
              _SegmentDraft(deleted: true, start: _start, end: _end, minutes: _minutes),
            ),
          ),
        ],
      ],
    );
  }
}

class _RangeFields extends StatelessWidget {
  const _RangeFields({
    required this.start,
    required this.end,
    required this.weekStart,
    required this.onChanged,
  });

  final DateTime start;
  final DateTime? end;
  final int weekStart;
  final void Function(DateTime start, DateTime? end) onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _rangeChip(
              label: l10n.scheduleThisMonth,
              selected: _isMonthRange(start, end),
              onPressed: () {
                final now = DateTime.now();
                onChanged(DateTime(now.year, now.month, 1), DateTime(now.year, now.month + 1, 0));
              },
            ),
            _rangeChip(
              label: l10n.scheduleThisWeek,
              selected: _isWeekRange(start, end, weekStart),
              onPressed: () {
                final first = _weekStartDate(DateTime.now(), weekStart);
                onChanged(first, first.add(const Duration(days: 6)));
              },
            ),
            _rangeChip(
              label: l10n.scheduleNoEnd,
              selected: end == null,
              onPressed: () => onChanged(start, null),
            ),
          ],
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.scheduleStartDate, style: AppText.listTitle),
          trailing: Text(DateFormat.yMMMd(locale).format(start), style: AppText.listValue),
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: start,
              firstDate: DateTime(2020),
              lastDate: DateTime(2100),
            );
            if (picked == null || !context.mounted) return;
            final nextEnd = end != null && end!.isBefore(picked) ? picked : end;
            onChanged(DateTime(picked.year, picked.month, picked.day), nextEnd);
          },
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.scheduleEndDate, style: AppText.listTitle),
          trailing: Text(
            end == null ? l10n.scheduleNoEnd : DateFormat.yMMMd(locale).format(end!),
            style: AppText.listValue,
          ),
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: end ?? start,
              firstDate: start,
              lastDate: DateTime(2100),
            );
            if (picked == null || !context.mounted) return;
            onChanged(start, DateTime(picked.year, picked.month, picked.day));
          },
        ),
      ],
    );
  }
}

DateTime _weekStartDate(DateTime day, int weekStart) {
  final date = DateTime(day.year, day.month, day.day);
  final delta = weekStart == DateTime.sunday ? date.weekday % 7 : date.weekday - DateTime.monday;
  return date.subtract(Duration(days: delta));
}

bool _sameDate(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

bool _isMonthRange(DateTime start, DateTime? end) {
  if (end == null) return false;
  final now = DateTime.now();
  return _sameDate(start, DateTime(now.year, now.month, 1)) &&
      _sameDate(end, DateTime(now.year, now.month + 1, 0));
}

bool _isWeekRange(DateTime start, DateTime? end, int weekStart) {
  if (end == null) return false;
  final first = _weekStartDate(DateTime.now(), weekStart);
  return _sameDate(start, first) && _sameDate(end, first.add(const Duration(days: 6)));
}

Widget _rangeChip({
  required String label,
  required bool selected,
  required VoidCallback onPressed,
}) {
  return ChoiceChip(
    label: Text(label),
    selected: selected,
    showCheckmark: false,
    onSelected: (_) => onPressed(),
    selectedColor: AppColors.primary.withValues(alpha: 0.16),
    labelStyle: AppText.body.copyWith(color: selected ? AppColors.primary : AppColors.textPrimary),
    side: BorderSide(color: selected ? AppColors.primary : const Color(0xFFE5E7EB)),
  );
}

class _SlotRow extends StatelessWidget {
  const _SlotRow({
    required this.label,
    required this.slot,
    required this.shifts,
    required this.onChanged,
  });

  final String label;
  final ScheduleSlot slot;
  final ShiftConfig? shifts;
  final ValueChanged<ScheduleSlot> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final config = shifts;
    final ids = _slotShiftIds(config);
    final secondId = slot.shiftId2;
    final canAdd = !slot.rest && slot.shiftId != null && secondId == null;
    return Column(
      children: [
        SizedBox(
          height: 48,
          child: Row(
            children: [
              Expanded(
                child: _shiftMenu(
                  l10n,
                  config,
                  ids,
                  label: _slotLabel(l10n, config, slot.shiftId, slot.rest),
                  color: _slotColor(config, slot.shiftId, slot.rest),
                  includeRest: true,
                  selectedId: slot.rest ? '' : slot.shiftId,
                  leading: Text(label, style: AppText.listTitle),
                  onSelected: (id) {
                    if (id.isEmpty) {
                      onChanged(const ScheduleSlot(rest: true));
                      return;
                    }
                    onChanged(ScheduleSlot(rest: false, shiftId: id, shiftId2: slot.shiftId2));
                  },
                ),
              ),
              if (canAdd)
                _shiftMenu(
                  l10n,
                  config,
                  ids,
                  label: '',
                  color: AppColors.primary,
                  includeRest: false,
                  icon: Icons.add_circle_outline,
                  tooltip: l10n.scheduleAddShift,
                  onSelected: (id) => onChanged(
                    ScheduleSlot(rest: false, shiftId: slot.shiftId, shiftId2: id),
                  ),
                )
              else if (secondId == null)
                const SizedBox(width: 44),
              if (secondId != null) ...[
                _shiftMenu(
                  l10n,
                  config,
                  ids,
                  label: _slotLabel(l10n, config, secondId, false),
                  color: _slotColor(config, secondId, false),
                  includeRest: false,
                  selectedId: secondId,
                  onSelected: (id) => onChanged(
                    ScheduleSlot(rest: false, shiftId: slot.shiftId, shiftId2: id),
                  ),
                ),
                IconButton(
                  onPressed: () => onChanged(ScheduleSlot(rest: false, shiftId: slot.shiftId)),
                  icon: const Icon(Icons.close, size: 18),
                  color: AppColors.textSecondary,
                  constraints: const BoxConstraints(minWidth: 44, minHeight: 48),
                  tooltip: l10n.scheduleRemoveShift,
                ),
              ],
            ],
          ),
        ),
        const Divider(height: 1, thickness: 0.5, color: AppColors.divider),
      ],
    );
  }

  Widget _shiftMenu(
    AppLocalizations l10n,
    ShiftConfig? config,
    List<String> ids, {
    required String label,
    required Color color,
    required bool includeRest,
    required ValueChanged<String> onSelected,
    String? selectedId,
    Widget? leading,
    IconData icon = Icons.expand_more,
    String? tooltip,
  }) {
    return Builder(
      builder: (buttonContext) {
        return Tooltip(
          message: tooltip ?? '',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _showShiftMenu(
              buttonContext,
              l10n,
              config,
              ids,
              includeRest: includeRest,
              selectedId: selectedId,
              alignEnd: leading != null,
              onSelected: onSelected,
            ),
            child: SizedBox(
              height: 48,
              width: leading == null && label.isEmpty ? 44 : null,
              child: Row(
                mainAxisSize: leading == null ? MainAxisSize.min : MainAxisSize.max,
                children: [
                  if (leading != null) Expanded(child: leading),
                  if (label.isNotEmpty)
                    Text(label, style: AppText.listValue.copyWith(color: color)),
                  Icon(
                    icon,
                    color: label.isEmpty ? AppColors.primary : AppColors.textSecondary,
                    size: label.isEmpty ? 22 : 24,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _showShiftMenu(
    BuildContext buttonContext,
    AppLocalizations l10n,
    ShiftConfig? config,
    List<String> ids, {
    required bool includeRest,
    required bool alignEnd,
    required ValueChanged<String> onSelected,
    String? selectedId,
  }) async {
    final box = buttonContext.findRenderObject() as RenderBox?;
    final overlay = Navigator.of(buttonContext).overlay?.context.findRenderObject() as RenderBox?;
    if (box == null || overlay == null || !box.hasSize) return;
    const menuWidth = 176.0;
    final origin = box.localToGlobal(Offset.zero, ancestor: overlay);
    final maxLeft = overlay.size.width - menuWidth - 8;
    final rawLeft = alignEnd ? origin.dx + box.size.width - menuWidth : origin.dx;
    final left = rawLeft.clamp(8.0, maxLeft);
    final rect = Rect.fromLTWH(left, origin.dy + box.size.height, menuWidth, 0);
    final picked = await showMenu<String>(
      context: buttonContext,
      position: RelativeRect.fromRect(rect, Offset.zero & overlay.size),
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 8,
      shadowColor: const Color(0x33171A1F),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      constraints: const BoxConstraints(minWidth: menuWidth, maxWidth: 220),
      items: [
        for (final id in ids)
          _shiftMenuItem(
            value: id,
            name: config == null ? id : ShiftStore.labelForId(l10n, config, id),
            color: _slotColor(config, id, false),
            selected: selectedId == id,
          ),
        if (includeRest) const PopupMenuDivider(height: 9),
        if (includeRest)
          _shiftMenuItem(
            value: '',
            name: l10n.scheduleRestMark,
            color: _slotColor(config, null, true),
            selected: selectedId == '',
          ),
      ],
    );
    if (picked != null) onSelected(picked);
  }

  PopupMenuItem<String> _shiftMenuItem({
    required String value,
    required String name,
    required Color color,
    required bool selected,
  }) {
    return PopupMenuItem<String>(
      value: value,
      height: 44,
      padding: EdgeInsets.zero,
      child: Container(
        alignment: Alignment.centerLeft,
        color: selected ? color.withValues(alpha: 0.12) : null,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.body.copyWith(color: color)),
            ),
          ],
        ),
      ),
    );
  }

  String _slotLabel(AppLocalizations l10n, ShiftConfig? config, String? shiftId, bool rest) {
    if (rest || shiftId == null) return l10n.scheduleRestMark;
    if (config == null) return shiftId;
    return ShiftStore.labelForId(l10n, config, shiftId);
  }

  Color _slotColor(ShiftConfig? config, String? shiftId, bool rest) {
    const fallback = ShiftConfig(
      allShiftIds: ShiftStore.builtinIds,
      enabledShiftIds: ShiftStore.builtinIds,
      customShiftNames: {},
      shiftColorValues: {},
    );
    if (rest || shiftId == null) {
      return ShiftStore.colorForId(config ?? fallback, ShiftStore.idRest);
    }
    return ShiftStore.colorForId(config ?? fallback, shiftId);
  }
}

List<String> _slotShiftIds(ShiftConfig? config) {
  if (config == null) {
    return ShiftStore.builtinIds.where((id) => id != ShiftStore.idRest).toList();
  }
  final enabled = ShiftStore.enabledIdsInOrder(config).where((id) => id != ShiftStore.idRest).toList();
  if (enabled.isNotEmpty) return enabled;
  return config.allShiftIds.where((id) => id != ShiftStore.idRest).toList();
}

enum _DayEditKind { work, rest, clear, follow }

class _DayEdit {
  const _DayEdit(this.kind, {this.minutes, this.shiftId, this.shiftId2});

  final _DayEditKind kind;
  final int? minutes;
  final String? shiftId;
  final String? shiftId2;
}

class _DaySheet extends StatefulWidget {
  const _DaySheet({
    required this.date,
    required this.minutes,
    required this.shiftId,
    required this.shiftId2,
    required this.shifts,
    this.holidaySkips = false,
  });

  final DateTime date;
  final int minutes;
  final String shiftId;
  final String? shiftId2;
  final ShiftConfig? shifts;
  final bool holidaySkips;

  @override
  State<_DaySheet> createState() => _DaySheetState();
}

class _DaySheetState extends State<_DaySheet> {
  late int _minutes;
  late String _shiftId;
  late String? _shiftId2;
  late bool _pickingSecond;

  @override
  void initState() {
    super.initState();
    _minutes = widget.minutes;
    _shiftId = widget.shiftId;
    _shiftId2 = widget.shiftId2;
    _pickingSecond = widget.shiftId2 != null;
  }

  void _applyShifts(String shiftId, String? shiftId2) {
    setState(() {
      _shiftId = shiftId;
      _shiftId2 = shiftId2;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    return _sheet(
      context,
      title: DateFormat.MMMEd(locale).format(widget.date),
      children: [
        if (RegionFactory.current.isHoliday(widget.date))
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              widget.holidaySkips ? l10n.scheduleHolidaySkipNote : l10n.scheduleHolidayNote,
              style: AppText.caption,
            ),
          ),
        _ShiftPicker(
          shifts: widget.shifts,
          shiftId: _shiftId,
          onChanged: (id) => _applyShifts(id, _shiftId2),
        ),
        if (!_pickingSecond)
          TextButton.icon(
            onPressed: () => setState(() => _pickingSecond = true),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              alignment: Alignment.centerLeft,
            ),
            icon: const Icon(Icons.add_circle_outline, size: 20, color: AppColors.primary),
            label: Text(l10n.scheduleAddShift, style: AppText.body.copyWith(color: AppColors.primary)),
          )
        else ...[
          const SizedBox(height: 12),
          Row(
            children: [
              Text(l10n.scheduleSecondShift, style: AppText.bodySecondary),
              const Spacer(),
              TextButton(
                onPressed: () {
                  setState(() => _pickingSecond = false);
                  _applyShifts(_shiftId, null);
                },
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(l10n.scheduleRemoveShift, style: AppText.body.copyWith(color: AppColors.textSecondary)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _ShiftPicker(
            shifts: widget.shifts,
            shiftId: _shiftId2 ?? '',
            onChanged: (id) => _applyShifts(_shiftId, id),
          ),
        ],
        _stepper(
          label: l10n.schedulePlannedHours,
          value: '${_formatHours(_minutes)}${l10n.suffixHour}',
          onMinus: _shiftId.isEmpty || _minutes <= 30 ? null : () => setState(() => _minutes -= 30),
          onPlus: _shiftId.isEmpty || _minutes >= 24 * 60 ? null : () => setState(() => _minutes += 30),
        ),
        const SizedBox(height: 8),
        _saveButton(
          l10n,
          () => Navigator.pop(
            context,
            _shiftId.isEmpty
                ? const _DayEdit(_DayEditKind.rest)
                : _DayEdit(_DayEditKind.work, minutes: _minutes, shiftId: _shiftId, shiftId2: _shiftId2),
          ),
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: () => Navigator.pop(context, const _DayEdit(_DayEditKind.rest)),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            side: const BorderSide(color: AppColors.primary),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          child: Text(l10n.scheduleMarkRest, style: AppText.button.copyWith(color: AppColors.primary)),
        ),
        SizedBox(
          width: double.infinity,
          child: TextButton(
            onPressed: () => Navigator.pop(context, const _DayEdit(_DayEditKind.clear)),
            child: Text(l10n.scheduleClearDay, style: AppText.body.copyWith(color: AppColors.textSecondary)),
          ),
        ),
        SizedBox(
          width: double.infinity,
          child: TextButton(
            onPressed: () => Navigator.pop(context, const _DayEdit(_DayEditKind.follow)),
            child: Text(l10n.scheduleFollowRule, style: AppText.body.copyWith(color: AppColors.primary)),
          ),
        ),
      ],
    );
  }
}

class _ShiftPicker extends StatelessWidget {
  const _ShiftPicker({
    required this.shifts,
    required this.shiftId,
    required this.onChanged,
  });

  final ShiftConfig? shifts;
  final String shiftId;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final config = shifts;
    final ids = config == null
        ? ShiftStore.builtinIds.where((id) => id != ShiftStore.idRest).toList()
        : ShiftStore.enabledIdsInOrder(config).where((id) => id != ShiftStore.idRest).toList();
    final visible = ids.isEmpty
        ? ShiftStore.builtinIds.where((id) => id != ShiftStore.idRest).toList()
        : ids;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final id in visible)
          ChoiceChip(
            label: Text(config == null ? id : ShiftStore.labelForId(l10n, config, id)),
            selected: id == shiftId,
            selectedColor: ShiftStore.colorForId(
              config ??
                  const ShiftConfig(
                    allShiftIds: ShiftStore.builtinIds,
                    enabledShiftIds: ShiftStore.builtinIds,
                    customShiftNames: {},
                    shiftColorValues: {},
                  ),
              id,
            ).withValues(alpha: 0.18),
            labelStyle: AppText.body,
            onSelected: (_) => onChanged(id),
          ),
      ],
    );
  }
}

Widget _sheet(BuildContext context, {required String title, required List<Widget> children}) {
  final bottom = MediaQuery.paddingOf(context).bottom;
  return ConstrainedBox(
    constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.9),
    child: SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16, 12, 16, 16 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE5E7EB),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: Text(title, style: AppText.sectionTitle)),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, size: 22, color: AppColors.textSecondary),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    ),
  );
}

Widget _stepper({
  required String label,
  required String value,
  required VoidCallback? onMinus,
  required VoidCallback? onPlus,
}) {
  return Row(
    children: [
      Expanded(child: Text(label, style: AppText.listTitle)),
      IconButton(onPressed: onMinus, icon: const Icon(Icons.remove_circle_outline)),
      SizedBox(
        width: 80,
        child: Text(value, textAlign: TextAlign.center, maxLines: 1, style: AppText.listTitle),
      ),
      IconButton(onPressed: onPlus, icon: const Icon(Icons.add_circle_outline)),
    ],
  );
}

Widget _saveButton(AppLocalizations l10n, VoidCallback onPressed) {
  return SizedBox(
    width: double.infinity,
    child: FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: Text(l10n.scheduleSave, style: AppText.button.copyWith(color: Colors.white)),
    ),
  );
}

Widget _deleteButton(AppLocalizations l10n, VoidCallback onPressed) {
  return SizedBox(
    width: double.infinity,
    child: OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        side: const BorderSide(color: Color(0xFFFF5252)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: Text(l10n.scheduleDeleteSegment, style: AppText.button.copyWith(color: const Color(0xFFFF5252))),
    ),
  );
}
