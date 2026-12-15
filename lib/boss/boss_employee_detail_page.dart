import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../app/app_key_node_handler.dart';
import '../db/pref_helper.dart';
import '../models/work_record.dart';
import '../pages/export_page.dart';
import '../pages/schedule/schedule_page.dart';
import '../pages/statistics/statistics_page.dart';
import '../region/region_factory.dart';
import '../utils/app_colors.dart';
import '../utils/number_format_helper.dart';
import '../utils/work_system_constants.dart';
import '../widgets/work_system_page.dart';
import 'boss_attendance.dart';
import 'boss_employee.dart';
import 'boss_employee_edit_sheet.dart';
import 'boss_strings.dart';
import 'boss_ui_bits.dart';
import 'boss_workspace.dart';

/// 老板版员工档案：资料与薪资规则、月汇总、出勤纪录（可补登 / 修改）、班表。
/// 不再进入个人版的上下班纪录首页。
class BossEmployeeDetailPage extends StatefulWidget {
  const BossEmployeeDetailPage({super.key, required this.employeeId});

  final String employeeId;

  @override
  State<BossEmployeeDetailPage> createState() => _BossEmployeeDetailPageState();
}

class _BossEmployeeDetailPageState extends State<BossEmployeeDetailPage> {
  final _workspace = BossWorkspace.instance;
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  BossEmployeeOverview? _overview;
  bool _loading = true;

  BossEmployee? get _employee => _workspace.byId(widget.employeeId);

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final o = await loadBossOverviewFor(widget.employeeId, month: _month);
    if (!mounted) return;
    setState(() {
      _overview = o;
      _loading = false;
    });
  }

  void _shiftMonth(int delta) {
    setState(() {
      _month = DateTime(_month.year, _month.month + delta);
      _loading = true;
    });
    _reload();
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

  /// 补登（record == null）或修改一笔纪录：复用现有的全记录模式录入弹窗，
  /// 加班费等仍按原有逻辑计算。
  Future<void> _editRecord({WorkRecord? record, DateTime? date}) async {
    await _workspace.beginHeldScope(widget.employeeId);
    if (!mounted) {
      await _workspace.endHeldScope();
      return;
    }
    try {
      // 未設定薪資也可以先記錄工時；加班費在設定薪資後補算。
      final result = await showModalBottomSheet<WorkRecord>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => RegionFactory.current.buildAddWorkDialog(
          workSystemType: WorkSystemConstants.fullTimeRecord,
          initialDate: record?.date ?? date ?? DateTime.now(),
          record: record,
        ),
      );
      if (result != null) {
        await PrefHelper()
            .saveRecord(result, source: RecordSaveSource.homeDialog);
      }
    } finally {
      await _workspace.persistActive();
      await _workspace.endHeldScope();
    }
    await _reload();
  }

  Future<void> _pickDateAndAdd() async {
    final now = DateTime.now();
    final initial = (_month.year == now.year && _month.month == now.month)
        ? now
        : DateTime(_month.year, _month.month, 1);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year - 3),
      lastDate: DateTime(now.year + 1, 12, 31),
    );
    if (picked == null) return;
    await _editRecord(date: picked);
  }

  @override
  Widget build(BuildContext context) {
    final s = BossStrings.of(context);
    final e = _employee;
    if (e == null) {
      return Scaffold(appBar: AppBar(), body: const SizedBox.shrink());
    }
    final o = _overview;
    return Scaffold(
      backgroundColor: AppColors.backgroundCanvas,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: Text(s.profileTitle),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: s.editEmployee,
            onPressed: () async {
              await showBossEmployeeEditSheet(context, employee: e);
              if (mounted) setState(() {});
            },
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
                  _headerCard(e, o, s),
                  BossSectionTitle(s.sectionInfo),
                  _infoSection(e, o, s),
                  _monthSwitcher(s),
                  _summarySection(o, s),
                  BossSectionTitle(
                    s.sectionAttendance,
                    trailing: TextButton.icon(
                      onPressed: _pickDateAndAdd,
                      icon: const Icon(Icons.add, size: 18),
                      label: Text(s.addMissingRecord),
                    ),
                  ),
                  _attendanceSection(o, s),
                  BossSectionTitle(
                    s.sectionSchedule,
                    trailing: TextButton(
                      onPressed: () =>
                          _openInEmployeeScope(const SchedulePage()),
                      child: Text(s.editSchedule),
                    ),
                  ),
                  _scheduleSection(o, s),
                  const SizedBox(height: 18),
                  _bindSection(e, s),
                  const SizedBox(height: 12),
                  _manageSection(e, s),
                ],
              ),
            ),
    );
  }

  Widget _headerCard(BossEmployee e, BossEmployeeOverview? o, BossStrings s) {
    final st = o?.monthStats;
    final salary = st == null || !st.salarySet
        ? s.salaryNotSet
        : ((st.monthlySalary ?? 0) > 0
            ? s.monthlySalary(
                NumberFormatHelper.formatAmount(st.monthlySalary!))
            : s.hourlySalary(
                NumberFormatHelper.formatAmount(st.hourlySalary ?? 0)));
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: Colors.white.withValues(alpha: 0.2),
            child: Text(
              e.name.isEmpty ? '?' : e.name.characters.first,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 22),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  e.name,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  [
                    if (e.role.isNotEmpty) e.role,
                    salary,
                    if (e.archived) s.archived,
                  ].join(' · '),
                  style: const TextStyle(color: Colors.white70),
                ),
                if (e.note.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(e.note,
                        style: const TextStyle(color: Colors.white70)),
                  ),
              ],
            ),
          ),
          if (o != null && !e.archived)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: BossTodayChip(status: o.todayStatus),
            ),
        ],
      ),
    );
  }

  Widget _infoSection(BossEmployee e, BossEmployeeOverview? o, BossStrings s) {
    return BossCard(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        children: [
          _tile(Icons.badge_outlined, s.basicInfo,
              subtitle: [e.name, if (e.role.isNotEmpty) e.role].join(' · '),
              onTap: () async {
            await showBossEmployeeEditSheet(context, employee: e);
            if (mounted) setState(() {});
          }),
          const Divider(height: 1, indent: 56),
          _tile(Icons.payments_outlined, s.payRules,
              subtitle: s.salarySubtitle,
              onTap: () => _openInEmployeeScope(const WorkSystemPage())),
          const Divider(height: 1, indent: 56),
          _tile(Icons.bar_chart_outlined, s.allowanceStats,
              onTap: () => _openInEmployeeScope(const StatisticsPage())),
          const Divider(height: 1, indent: 56),
          _tile(Icons.table_view_outlined, s.exportEmployee,
              onTap: () => _openInEmployeeScope(const ExportPage(
                  systemType: WorkSystemConstants.fullTimeRecord))),
        ],
      ),
    );
  }

  Widget _monthSwitcher(BossStrings s) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            tooltip: s.prevMonth,
            onPressed: () => _shiftMonth(-1),
            icon: const Icon(Icons.chevron_left),
          ),
          Text(
            _month.year.toString() +
                '/' +
                _month.month.toString().padLeft(2, '0'),
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
          IconButton(
            tooltip: s.nextMonth,
            onPressed: () => _shiftMonth(1),
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }

  Widget _summarySection(BossEmployeeOverview? o, BossStrings s) {
    final st = o?.monthStats;
    final fmtH = NumberFormatHelper.formatDisplayHours;
    final fmtA = NumberFormatHelper.formatAmount;
    final days = o == null
        ? 0
        : o.monthRecords
            .where((r) => !BossEmployeeOverview.isLeave(r))
            .map((r) => r.date.day)
            .toSet()
            .length;
    Widget cell(String label, String value) => Expanded(
          child: Column(
            children: [
              Text(label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: TextStyle(
                      fontSize: 12, color: AppColors.textSecondary)),
              const SizedBox(height: 4),
              FittedBox(
                child: Text(value,
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        );
    return BossCard(
      child: Column(
        children: [
          Row(
            children: [
              cell(s.hours, st == null ? '-' : fmtH(st.workHours) + 'h'),
              cell(s.overtime,
                  st == null ? '-' : fmtH(st.overtimeHours) + 'h'),
              cell(s.workDays, s.daysValue(days)),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              cell(s.overtimePay, st == null ? '-' : fmtA(st.overtimePay)),
              cell(s.leaveDeduction,
                  st == null ? '-' : fmtA(st.leaveDeduction)),
              cell(s.estimatedPay,
                  st == null ? '-' : fmtA(bossEstimatedPay(st))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _attendanceSection(BossEmployeeOverview? o, BossStrings s) {
    if (o == null) return const SizedBox.shrink();
    final missingDays = o
        .issuesInMonth()
        .where((i) => i.kind == BossIssueKind.missingRecord)
        .map((i) => i.date)
        .toList();
    final records = List<WorkRecord>.from(o.monthRecords)
      ..sort((a, b) {
        final c = b.date.compareTo(a.date);
        if (c != 0) return c;
        return (b.startTime.hour * 60 + b.startTime.minute)
            .compareTo(a.startTime.hour * 60 + a.startTime.minute);
      });
    if (records.isEmpty && missingDays.isEmpty) {
      return BossCard(
        child: Text(s.noRecordsThisMonth, style: TextStyle(color: AppColors.textSecondary)),
      );
    }
    final rows = <({DateTime date, WorkRecord? record})>[
      for (final r in records) (date: r.date, record: r),
      for (final d in missingDays) (date: d, record: null),
    ]..sort((a, b) => b.date.compareTo(a.date));
    return BossCard(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(height: 1, indent: 16),
            rows[i].record == null
                ? _missingRow(rows[i].date, s)
                : _recordRow(rows[i].record!, s),
          ],
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(s.tapToEdit,
                  style: TextStyle(
                      fontSize: 11, color: AppColors.textSecondary)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _missingRow(DateTime date, BossStrings s) {
    return ListTile(
      dense: true,
      leading: SizedBox(
        width: 48,
        child: Text(bossMonthDay(date),
            style: const TextStyle(fontWeight: FontWeight.w600)),
      ),
      title: Text(s.issueMissingRecord,
          style: const TextStyle(color: Color(0xFFE67E22))),
      trailing: TextButton(
        onPressed: () => _editRecord(date: date),
        child: Text(s.addMissingRecord),
      ),
    );
  }

  Widget _recordRow(WorkRecord r, BossStrings s) {
    final fmtH = NumberFormatHelper.formatDisplayHours;
    final isLeave = BossEmployeeOverview.isLeave(r);
    final incomplete = BossEmployeeOverview.isIncomplete(r);
    String title;
    String trailing;
    if (isLeave) {
      title = s.leaveHours + ' ' + fmtH((r.leaveDuration ?? 0) / 60.0) + 'h';
      trailing = '-' + fmt2(r.leaveDeductionAmount ?? 0);
    } else if (BossEmployeeOverview.isOpenPunch(r)) {
      title = bossTimeText(r.startTime) + ' – ' + s.notClockedOut;
      trailing = '';
    } else if (incomplete) {
      title = s.issueIncomplete;
      trailing = '';
    } else {
      title = bossTimeText(r.startTime) + ' – ' + bossTimeText(r.endTime);
      trailing = fmtH(r.duration / 60.0) + 'h';
    }
    final ot = (r.overtimeDuration ?? 0) / 60.0;
    final sub = <String>[
      if ((r.shiftText ?? '').isNotEmpty) r.shiftText!,
      if (!isLeave && ot > 0)
        s.overtime +
            ' ' +
            fmtH(ot) +
            'h · ' +
            s.overtimePay +
            ' ' +
            fmt2(r.overtimeWage ?? 0),
      if (r.remark.isNotEmpty) r.remark,
    ].join(' · ');
    return ListTile(
      dense: true,
      leading: SizedBox(
        width: 48,
        child: Text(bossMonthDay(r.date),
            style: const TextStyle(fontWeight: FontWeight.w600)),
      ),
      title: Text(title,
          style: TextStyle(
              color: incomplete ? const Color(0xFFE67E22) : null)),
      subtitle: sub.isEmpty
          ? null
          : Text(sub, style: const TextStyle(fontSize: 12)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(trailing, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 4),
          const Icon(Icons.edit_outlined, size: 16, color: Colors.grey),
        ],
      ),
      onTap: () => _editRecord(record: r),
    );
  }

  String fmt2(double v) => NumberFormatHelper.formatAmount(v);

  Widget _scheduleSection(BossEmployeeOverview? o, BossStrings s) {
    if (o == null) return const SizedBox.shrink();
    if (!o.schedule.hasRule) {
      return BossCard(
        child: Text(s.noSchedule,
            style: TextStyle(color: AppColors.textSecondary)),
      );
    }
    final days = DateTime(_month.year, _month.month + 1, 0).day;
    var work = 0, rest = 0;
    final cells = <Widget>[];
    for (var d = 1; d <= days; d++) {
      final date = DateTime(_month.year, _month.month, d);
      final plan = o.schedule.resolve(date);
      if (!plan.scheduled) continue;
      if (plan.rest) {
        rest++;
      } else {
        work++;
      }
      final hasRecord = o.recordsOn(date).isNotEmpty;
      final past = !date.isAfter(o.today);
      final missing = !plan.rest && !hasRecord && past;
      final color = plan.rest
          ? Colors.grey
          : (missing ? const Color(0xFFE67E22) : AppColors.primary);
      cells.add(Container(
        width: 62,
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(bossMonthDay(date),
                style: const TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            Text(
              plan.rest
                  ? s.scheduledRest
                  : (hasRecord
                      ? s.recordedMark
                      : (missing ? s.missingMark : s.scheduledWork)),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, color: color),
            ),
          ],
        ),
      ));
    }
    return BossCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.scheduledDays(work, rest),
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: cells),
        ],
      ),
    );
  }

  Widget _manageSection(BossEmployee e, BossStrings s) {
    return BossCard(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        children: [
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

  Widget _bindSection(BossEmployee e, BossStrings s) {
    final status = switch (e.bindStatus) {
      BossBindStatus.none => s.bindStatusNone,
      BossBindStatus.invited => s.bindStatusInvited,
      BossBindStatus.bound => s.bindStatusBound,
    };
    return BossCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(s.inviteCode, style: const TextStyle(fontSize: 16)),
              ),
              Text(status,
                  style: TextStyle(
                    color: e.bindStatus == BossBindStatus.bound
                        ? Colors.green
                        : AppColors.textSecondary,
                  )),
            ],
          ),
          const SizedBox(height: 10),
          if (e.inviteCode.isEmpty)
            OutlinedButton.icon(
              onPressed: () async {
                await _workspace.generateInviteCode(e);
                if (mounted) setState(() {});
              },
              icon: const Icon(Icons.qr_code_2),
              label: Text(s.generateCode),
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
                    await Clipboard.setData(ClipboardData(text: e.inviteCode));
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
                    if (mounted) setState(() {});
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
      ),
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
