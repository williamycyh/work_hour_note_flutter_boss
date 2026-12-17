import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../models/work_record.dart';
import '../pages/calendar/calendar_page.dart';
import '../pages/export_page.dart';
import '../pages/statistics/statistics_page.dart';
import '../utils/app_colors.dart';
import '../utils/app_text.dart';
import '../utils/number_format_helper.dart';
import '../pages/schedule/schedule_page.dart';
import '../utils/schedule_store.dart';
import 'boss_attendance.dart';
import 'boss_company_config.dart';
import 'boss_employee.dart';
import 'boss_record_actions.dart';
import 'boss_salary_nav.dart';
import 'boss_strings.dart';
import 'boss_ui_bits.dart';
import 'boss_workspace.dart';

/// 老板版员工档案：本周考勤、本月统计、规则入口、当日明细；管理项放底部。
class BossEmployeeDetailPage extends StatefulWidget {
  const BossEmployeeDetailPage({super.key, required this.employeeId});

  final String employeeId;

  @override
  State<BossEmployeeDetailPage> createState() => _BossEmployeeDetailPageState();
}

class _BossEmployeeDetailPageState extends State<BossEmployeeDetailPage> {
  final _workspace = BossWorkspace.instance;
  BossEmployeeOverview? _overview;
  bool _loading = true;
  /// 0 = 本週考勤，1 = 本週排班（僅在有排班規則時可切換）
  int _weekTab = 0;
  DateTime _selectedDay = DateTime(
    DateTime.now().year,
    DateTime.now().month,
    DateTime.now().day,
  );

  BossEmployee? get _employee => _workspace.byId(widget.employeeId);

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final o = await loadBossOverviewFor(widget.employeeId);
    if (!mounted) return;
    setState(() {
      _overview = o;
      _loading = false;
      if (o != null) {
        final inWeek = o.weekDays.any((d) => BossEmployeeOverview.sameDay(d, _selectedDay));
        if (!inWeek) _selectedDay = o.today;
        if (!o.schedule.hasRule) _weekTab = 0;
      } else {
        _weekTab = 0;
      }
    });
  }

  Future<void> _openEmployeeSchedule() async {
    final name = _employee?.name;
    await _openInEmployeeScope(
      SchedulePage(bossMode: true, employeeName: name),
    );
  }

  /// 进入该员工的数据空间后打开页面，返回后保存快照并回到门店层级。
  Future<void> _openInEmployeeScope(Widget page) async {
    await _workspace.beginHeldScope(widget.employeeId);
    if (!mounted) {
      await _workspace.endHeldScope();
      return;
    }
    try {
      await Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
    } finally {
      await _workspace.persistActive();
      await _workspace.endHeldScope();
    }
    await _reload();
  }

  /// 补登或修改：弹窗与写入的 systemType 跟随公司计薪制度。
  Future<void> _editRecord({WorkRecord? record, DateTime? date}) async {
    await BossRecordActions.openRecordDialog(
      context,
      widget.employeeId,
      record: record,
      date: date,
    );
    if (mounted) await _reload();
  }

  Future<void> _openCalendar() async {
    final e = _employee;
    final systemType = await BossCompanyConfig.resolvedWorkSystemType();
    await _openInEmployeeScope(
      CalendarPage(
        employeeName: e?.name,
        recordsSystemType: systemType,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = BossStrings.of(context);
    final e = _employee;
    if (e == null) {
      return Scaffold(appBar: AppBar(), body: const SizedBox.shrink());
    }
    final o = _overview;
    final name = e.name.trim();
    return Scaffold(
      backgroundColor: AppColors.backgroundCanvas,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: Text(name.isEmpty ? s.profileTitle : name),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: s.payRules,
            onPressed: () => _openSalarySettings(),
          ),
        ],
      ),
      body: _loading && o == null
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _reload,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                children: [
                  _basicInfoCard(e, o, s),
                  if (e.archived) ...[
                    const SizedBox(height: 12),
                    _statusBanner(s.archived, const Color(0xFF6B7280)),
                  ],
                  const SizedBox(height: 12),
                  _weekSection(o, s),
                  const SizedBox(height: 12),
                  _monthSummarySection(o, s),
                  BossSectionTitle(s.sectionMore),
                  _moreSection(e, s),
                ],
              ),
            ),
    );
  }

  /// 点本周某一天：无纪录→补登；一条→编辑；多条→先选再编辑。
  Future<void> _openWeekDay(DateTime day, BossEmployeeOverview? o) async {
    setState(() => _selectedDay = day);
    final records = List<WorkRecord>.from(o?.weekRecordsOn(day) ?? [])
      ..sort((a, b) =>
          (a.startTime.hour * 60 + a.startTime.minute)
              .compareTo(b.startTime.hour * 60 + b.startTime.minute));
    if (records.isEmpty) {
      await _editRecord(date: day);
      return;
    }
    if (records.length == 1) {
      await _editRecord(record: records.first);
      return;
    }
    if (!mounted) return;
    final s = BossStrings.of(context);
    final picked = await showModalBottomSheet<Object>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        padding: const EdgeInsets.fromLTRB(8, 12, 8, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final r in records)
              ListTile(
                title: Text(
                  '${bossTimeText(r.startTime)} – ${bossTimeText(r.endTime)}',
                ),
                subtitle: Text(
                  '${NumberFormatHelper.formatDisplayHours(r.duration / 60.0)}h',
                ),
                trailing: const Icon(Icons.edit_outlined, size: 18),
                onTap: () => Navigator.pop(ctx, r),
              ),
            TextButton.icon(
              onPressed: () => Navigator.pop(ctx, 'add'),
              icon: const Icon(Icons.add, size: 18),
              label: Text(s.addMissingRecord),
            ),
          ],
        ),
      ),
    );
    if (picked is WorkRecord) {
      await _editRecord(record: picked);
    } else if (picked == 'add') {
      await _editRecord(date: day);
    }
  }

  Future<void> _openSalarySettings() async {
    await openBossEmployeeSalarySettings(context, widget.employeeId);
    if (mounted) await _reload();
  }

  String _salarySummaryLine(BossEmployeeOverview? o, BossStrings s) {
    final st = o?.monthStats;
    if (st == null || !st.salarySet) return s.salaryNotSet;
    final fmt = NumberFormatHelper.formatAmount;
    switch (st.payType) {
      case BossPayType.monthly:
      case BossPayType.monthlyThreshold:
        return s.monthlySalary(fmt(st.monthlySalary ?? 0));
      case BossPayType.daily:
        if ((st.dailyWage ?? 0) > 0) {
          return s.dailySalary(fmt(st.dailyWage!));
        }
        return s.salaryConfigured;
      case BossPayType.hourly:
        if ((st.hourlySalary ?? 0) > 0) {
          return s.hourlySalary(fmt(st.hourlySalary!));
        }
        return s.salaryConfigured;
    }
  }

  Widget _basicInfoCard(
      BossEmployee e, BossEmployeeOverview? o, BossStrings s) {
    final name = e.name.trim();
    final role = e.role.trim();
    final note = e.note.trim();
    final letter = name.isEmpty ? '?' : String.fromCharCode(name.runes.first);
    final meta = <String>[
      if (role.isNotEmpty) role,
      if (note.isNotEmpty) note,
    ].join(' · ');
    final salaryLine = _salarySummaryLine(o, s);
    final salaryUnset = o == null || !o.monthStats.salarySet;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: _openSalarySettings,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                child: Text(
                  letter,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name.isEmpty ? '—' : name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (meta.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        meta,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.bodySecondary.copyWith(fontSize: 13),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                salaryLine,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: salaryUnset
                      ? const Color(0xFFB45309)
                      : AppColors.primary,
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusBanner(String text, Color color) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _weekSection(BossEmployeeOverview? o, BossStrings s) {
    final fmtH = NumberFormatHelper.formatDisplayHours;
    final hasSchedule = o?.schedule.hasRule ?? false;
    final showSchedule = hasSchedule && _weekTab == 1;
    final days = o?.weekDays ??
        List<DateTime>.generate(7, (i) {
          final t = DateTime.now();
          final start = t.subtract(Duration(days: t.weekday % 7));
          return DateTime(start.year, start.month, start.day + i);
        });
    return BossCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasSchedule) ...[
            _weekTabBar(s),
            const SizedBox(height: 10),
          ] else
            Text(
              s.weekOverview,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          if (!showSchedule && o != null) ...[
            if (!hasSchedule) const SizedBox(height: 4),
            Text(
              '${s.weekAttendDays(o.weekAttendDayCount)} · ${s.weekHours(fmtH(o.weekWorkHours))}',
              style: AppText.bodySecondary.copyWith(fontSize: 12),
            ),
          ],
          if (showSchedule)
            Text(
              s.scheduleWeekHint,
              style: AppText.bodySecondary.copyWith(fontSize: 12),
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final day in days)
                Expanded(
                  child: showSchedule
                      ? _weekScheduleCell(day, o, s)
                      : _weekDayCell(day, o, s),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _weekTabBar(BossStrings s) {
    Widget tab(String label, int index) {
      final selected = _weekTab == index;
      return Expanded(
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => setState(() => _weekTab = index),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              color: selected
                  ? AppColors.primary.withValues(alpha: 0.12)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? AppColors.primary : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          tab(s.weekOverview, 0),
          tab(s.weekSchedule, 1),
        ],
      ),
    );
  }

  Widget _weekScheduleCell(
      DateTime day, BossEmployeeOverview? o, BossStrings s) {
    final isToday = o != null && BossEmployeeOverview.sameDay(day, o.today);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: _openEmployeeSchedule,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          padding: const EdgeInsets.fromLTRB(2, 8, 2, 8),
          decoration: BoxDecoration(
            color: isToday
                ? AppColors.primary.withValues(alpha: 0.06)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              Text(
                s.weekdayShort(day.weekday),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: isToday
                      ? AppColors.primary
                      : AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${day.month}/${day.day}',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isToday ? FontWeight.w600 : FontWeight.w400,
                  color: isToday
                      ? AppColors.primary
                      : AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              _scheduleChip(day, o, s),
            ],
          ),
        ),
      ),
    );
  }

  Widget _scheduleChip(
      DateTime day, BossEmployeeOverview? o, BossStrings s) {
    final plan = o?.schedule.resolve(day) ?? DaySchedule.none;
    if (!plan.scheduled) {
      return Container(
        height: 28,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
      );
    }
    final rest = plan.rest;
    final color =
        rest ? const Color(0xFF9CA3AF) : const Color(0xFF636AE8);
    final label = rest ? s.chipRest : s.chipWork;
    return Container(
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }

  Widget _monthSummarySection(BossEmployeeOverview? o, BossStrings s) {
    final st = o?.monthStats;
    final fmtH = NumberFormatHelper.formatDisplayHours;
    final fmtA = NumberFormatHelper.formatAmount;
    final days = o == null
        ? 0
        : o.monthRecords
            .where((r) => !BossEmployeeOverview.isLeave(r))
            .map((r) => '${r.date.year}-${r.date.month}-${r.date.day}')
            .toSet()
            .length;
    Widget cell(String label, String value) => Expanded(
          child: Column(
            children: [
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 4),
              FittedBox(
                child: Text(
                  value,
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        );
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: _openCalendar,
      child: BossCard(
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    s.monthOverview,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ),
                Text(s.openCalendar,
                    style: AppText.bodySecondary.copyWith(fontSize: 12)),
                const Icon(Icons.chevron_right, color: Colors.grey, size: 18),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                cell(s.hours, st == null ? '-' : '${fmtH(st.workHours)}h'),
                cell(s.overtime,
                    st == null ? '-' : '${fmtH(st.overtimeHours)}h'),
                cell(s.workDays, s.daysValue(days)),
                cell(s.estimatedPay,
                    st == null ? '-' : fmtA(bossEstimatedPay(st))),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _weekDayCell(
      DateTime day, BossEmployeeOverview? o, BossStrings s) {
    final isToday = o != null && BossEmployeeOverview.sameDay(day, o.today);
    final status = o?.statusOn(day) ?? BossTodayStatus.noRecord;
    final chip = _weekChip(day, o, s, status);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => _openWeekDay(day, o),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          padding: const EdgeInsets.fromLTRB(2, 8, 2, 8),
          decoration: BoxDecoration(
            color: isToday
                ? AppColors.primary.withValues(alpha: 0.06)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              Text(
                s.weekdayShort(day.weekday),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: isToday
                      ? AppColors.primary
                      : AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${day.month}/${day.day}',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isToday ? FontWeight.w600 : FontWeight.w400,
                  color: isToday
                      ? AppColors.primary
                      : AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              chip,
            ],
          ),
        ),
      ),
    );
  }

  Widget _weekChip(
    DateTime day,
    BossEmployeeOverview? o,
    BossStrings s,
    BossTodayStatus status,
  ) {
    final fmtH = NumberFormatHelper.formatDisplayHours;
    String? label;
    Color color;
    switch (status) {
      case BossTodayStatus.recorded:
        color = const Color(0xFF3B82F6);
        if (o != null) {
          final mins = o
              .weekRecordsOn(day)
              .where((r) => !BossEmployeeOverview.isLeave(r))
              .fold<double>(0, (sum, r) => sum + r.duration);
          if (mins > 0) {
            label = '${fmtH(mins / 60.0)}h';
          } else if (o.weekRecordsOn(day).any(BossEmployeeOverview.isOpenPunch)) {
            label = s.chipOpen;
            color = const Color(0xFF2E9E5B);
          } else {
            label = s.statusRecorded;
          }
        } else {
          label = s.statusRecorded;
        }
      case BossTodayStatus.leave:
        label = s.chipLeave;
        color = const Color(0xFFEC4899);
      case BossTodayStatus.missing:
        label = s.chipMissing;
        color = const Color(0xFFE67E22);
      case BossTodayStatus.rest:
        label = s.chipRest;
        color = const Color(0xFF9CA3AF);
      case BossTodayStatus.noRecord:
        return Container(
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
        );
    }
    return Container(
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }

  Widget _moreSection(BossEmployee e, BossStrings s) {
    final bindStatus = switch (e.bindStatus) {
      BossBindStatus.none => s.bindStatusNone,
      BossBindStatus.invited => s.bindStatusInvited,
      BossBindStatus.bound => s.bindStatusBound,
    };
    return BossCard(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        children: [
          _tile(Icons.qr_code_2, s.inviteCode,
              subtitle: bindStatus, onTap: () => _openBindSheet(e, s)),
          const Divider(height: 1, indent: 56),
          _tile(Icons.bar_chart_outlined, s.allowanceStats,
              onTap: () => _openInEmployeeScope(const StatisticsPage())),
          const Divider(height: 1, indent: 56),
          _tile(Icons.table_view_outlined, s.exportEmployee,
              onTap: () async {
                final type =
                    await BossCompanyConfig.resolvedWorkSystemType();
                if (!mounted) return;
                await _openInEmployeeScope(ExportPage(systemType: type));
              }),
          const Divider(height: 1, indent: 56),
          _tile(
            e.archived ? Icons.undo : Icons.person_off_outlined,
            e.archived ? s.unarchive : s.archive,
            onTap: () async {
              await _workspace.setArchived(e, !e.archived);
              if (mounted) setState(() {});
            },
          ),
          const Divider(height: 1, indent: 56),
          _tile(
            Icons.delete_outline,
            s.deleteEmployee,
            color: const Color(0xFFE53935),
            onTap: () => _confirmDelete(e, s),
          ),
        ],
      ),
    );
  }

  Future<void> _openBindSheet(BossEmployee e, BossStrings s) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: _bindSheetBody(e, s),
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _confirmDelete(BossEmployee e, BossStrings s) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.deleteEmployee),
        content: Text(s.deleteConfirm),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(s.cancel)),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(s.delete, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (ok == true) {
      await _workspace.deleteEmployee(e);
      if (mounted) Navigator.of(context).pop();
    }
  }

  Widget _bindSheetBody(BossEmployee e, BossStrings s) {
    final status = switch (e.bindStatus) {
      BossBindStatus.none => s.bindStatusNone,
      BossBindStatus.invited => s.bindStatusInvited,
      BossBindStatus.bound => s.bindStatusBound,
    };
    return StatefulBuilder(
      builder: (ctx, setSheet) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(s.inviteCode,
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w600)),
            ),
            const SizedBox(height: 8),
            Text(status, style: AppText.bodySecondary),
            const SizedBox(height: 12),
            if (e.inviteCode.isEmpty)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    await _workspace.generateInviteCode(e);
                    setSheet(() {});
                  },
                  icon: const Icon(Icons.qr_code_2),
                  label: Text(s.generateCode),
                ),
              )
            else ...[
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  e.inviteCode,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 26,
                    letterSpacing: 6,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  TextButton.icon(
                    onPressed: () async {
                      await Clipboard.setData(
                          ClipboardData(text: e.inviteCode));
                      if (!mounted) return;
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text(s.copied)));
                    },
                    icon: const Icon(Icons.copy, size: 18),
                    label: Text(s.copyCode),
                  ),
                  TextButton.icon(
                    onPressed: () async {
                      final store = await _workspace.storeName();
                      await Share.share(s.shareText(
                        store.isEmpty ? s.storeNameHint : store,
                        e.name,
                        e.inviteCode,
                      ));
                    },
                    icon: const Icon(Icons.share_outlined, size: 18),
                    label: Text(s.shareCode),
                  ),
                  TextButton.icon(
                    onPressed: () async {
                      await _workspace.generateInviteCode(e);
                      setSheet(() {});
                    },
                    icon: const Icon(Icons.refresh, size: 18),
                    label: Text(s.regenerateCode),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 8),
            Text(
              s.bindExplain,
              style: TextStyle(
                  fontSize: 12, color: AppColors.textSecondary, height: 1.45),
            ),
          ],
        );
      },
    );
  }

  Widget _tile(
    IconData icon,
    String title, {
    String? subtitle,
    Color? color,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: color ?? AppColors.primary),
      title: Text(title, style: TextStyle(color: color)),
      subtitle: subtitle == null
          ? null
          : Text(subtitle, style: const TextStyle(fontSize: 12)),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap,
    );
  }
}
