import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../utils/app_colors.dart';
import '../utils/app_text.dart';
import '../utils/number_format_helper.dart';
import 'boss_attendance.dart';
import 'boss_employee_detail_page.dart';
import 'boss_employee_edit_sheet.dart';
import 'boss_kiosk_page.dart';
import 'boss_record_page.dart';
import 'boss_strings.dart';
import 'boss_ui_bits.dart';
import 'boss_workspace.dart';

/// 老板版首页：今日出勤、待处理异常、本月工时与预估应付、今日员工状态。
class BossHomePage extends StatefulWidget {
  const BossHomePage({super.key, this.refreshTick, this.onOpenEmployees, this.onOpenStats});

  final ValueNotifier<int>? refreshTick;
  final VoidCallback? onOpenEmployees;
  final VoidCallback? onOpenStats;

  @override
  State<BossHomePage> createState() => _BossHomePageState();
}

class _BossHomePageState extends State<BossHomePage> {
  final _workspace = BossWorkspace.instance;
  List<BossEmployeeOverview> _overviews = [];
  String _storeName = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    widget.refreshTick?.addListener(_reload);
    _workspace.addListener(_reload);
    _reload();
  }

  @override
  void dispose() {
    widget.refreshTick?.removeListener(_reload);
    _workspace.removeListener(_reload);
    super.dispose();
  }

  Future<void> _reload() async {
    final list = await loadBossOverviews();
    final store = await _workspace.storeName();
    if (!mounted) return;
    setState(() {
      _overviews = list;
      _storeName = store;
      _loading = false;
    });
  }

  Future<void> _openEmployee(String id) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => BossEmployeeDetailPage(employeeId: id)),
    );
    await _reload();
  }

  Future<void> _openPage(Widget page) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
    await _reload();
  }

  Widget _recordActions(BossStrings s) => Row(
        children: [
          Expanded(
            child: _actionButton(
              icon: Icons.edit_calendar_outlined,
              title: s.recordHoursTitle,
              subtitle: s.recordHoursSubtitle,
              filled: true,
              onTap: () => _openPage(const BossRecordPage()),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _actionButton(
              icon: Icons.touch_app_outlined,
              title: s.kioskTitle,
              subtitle: s.kioskSubtitle,
              filled: false,
              onTap: () => _openPage(const BossKioskPage()),
            ),
          ),
        ],
      );

  Widget _actionButton({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool filled,
    required VoidCallback onTap,
  }) {
    final fg = filled ? Colors.white : AppColors.primary;
    return Material(
      color: filled ? AppColors.primary : Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: filled ? null : Border.all(color: AppColors.primary),
          ),
          child: Row(
            children: [
              Icon(icon, color: fg, size: 26),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            color: fg,
                            fontSize: 16,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            color: filled ? Colors.white70 : AppColors.textSecondary,
                            fontSize: 11)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _addEmployee() async {
    final created = await showBossEmployeeEditSheet(context);
    if (created != null && mounted) {
      await _openEmployee(created.id);
    }
  }

  Future<void> _editStoreName() async {
    final s = BossStrings.of(context);
    final controller = TextEditingController(text: _storeName);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.editStoreName),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(hintText: s.storeNameHint),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(s.cancel)),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: Text(s.save),
          ),
        ],
      ),
    );
    if (result != null) {
      await _workspace.setStoreName(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = BossStrings.of(context);
    final now = DateTime.now();
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.backgroundCanvas,
        body: Column(
          children: [
            BossTopBar(
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: _editStoreName,
                      child: Row(
                        children: [
                          Flexible(
                            child: Text(
                              _storeName.isEmpty ? s.storeNameHint : _storeName,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.pageTitle.copyWith(fontSize: 20),
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.edit_outlined,
                              size: 18, color: AppColors.textSecondary),
                        ],
                      ),
                    ),
                  ),
                  Text(
                    now.year.toString() + '/' + bossMonthDay(now),
                    style: AppText.bodySecondary,
                  ),
                ],
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : RefreshIndicator(
                      onRefresh: _reload,
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                        children: _overviews.isEmpty
                            ? _empty(s)
                            : _dashboard(s),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _empty(BossStrings s) => [
        const SizedBox(height: 48),
        Icon(Icons.groups_outlined,
            size: 56, color: AppColors.primary.withValues(alpha: 0.6)),
        const SizedBox(height: 12),
        Text(s.emptyTitle,
            textAlign: TextAlign.center,
            style: AppText.pageTitle.copyWith(fontSize: 18)),
        const SizedBox(height: 8),
        Text(s.emptyHint, textAlign: TextAlign.center, style: AppText.bodySecondary),
        const SizedBox(height: 20),
        _addButton(s),
      ];

  Widget _addButton(BossStrings s) => SizedBox(
        height: 50,
        child: ElevatedButton.icon(
          onPressed: _addEmployee,
          icon: const Icon(Icons.person_add_alt_1),
          label: Text(s.addEmployee,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
      );

  List<Widget> _dashboard(BossStrings s) {
    final counts = <BossTodayStatus, int>{};
    for (final o in _overviews) {
      counts[o.todayStatus] = (counts[o.todayStatus] ?? 0) + 1;
    }
    final issues = <BossAttendanceIssue>[
      for (final o in _overviews) ...o.issuesInMonth(),
    ]..sort((a, b) => b.date.compareTo(a.date));
    final noSalary =
        _overviews.where((o) => !o.monthStats.salarySet).toList();

    double hours = 0, ot = 0, est = 0;
    for (final o in _overviews) {
      hours += o.monthStats.workHours;
      ot += o.monthStats.overtimeHours;
      est += bossEstimatedPay(o.monthStats);
    }
    final fmtH = NumberFormatHelper.formatDisplayHours;
    final fmtA = NumberFormatHelper.formatAmount;

    return [
      _recordActions(s),
      const SizedBox(height: 12),
      // 今日出勤
      BossCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(s.todayAttendance,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w600)),
                ),
                Text(s.employeeCount(_overviews.length),
                    style: AppText.bodySecondary.copyWith(fontSize: 12)),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                _countCell(s.statusRecorded, counts[BossTodayStatus.recorded] ?? 0,
                    const Color(0xFF2E9E5B)),
                _countCell(s.statusMissing, counts[BossTodayStatus.missing] ?? 0,
                    const Color(0xFFE67E22)),
                _countCell(s.statusLeave, counts[BossTodayStatus.leave] ?? 0,
                    const Color(0xFF3B82F6)),
                _countCell(
                    s.statusOther,
                    (counts[BossTodayStatus.rest] ?? 0) +
                        (counts[BossTodayStatus.noRecord] ?? 0),
                    Colors.grey),
              ],
            ),
          ],
        ),
      ),

      // 本月
      const SizedBox(height: 12),
      InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: widget.onOpenStats,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(s.monthOverview,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w600)),
                  ),
                  Text(s.viewStats,
                      style: const TextStyle(color: Colors.white70, fontSize: 12)),
                  const Icon(Icons.chevron_right, color: Colors.white70, size: 18),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _metric(s.totalWorkHours, fmtH(hours) + 'h'),
                  _metric(s.totalOvertimeHours, fmtH(ot) + 'h'),
                  _metric(s.estimatedPay, fmtA(est)),
                ],
              ),
            ],
          ),
        ),
      ),

      // 待处理
      BossSectionTitle(
        s.pendingTitle,
        trailing: issues.isEmpty
            ? null
            : BossStatusChip(
                label: s.pendingCount(issues.length),
                color: const Color(0xFFE67E22)),
      ),
      BossCard(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          children: [
            if (issues.isEmpty && noSalary.isEmpty)
              Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle_outline,
                        color: Color(0xFF2E9E5B), size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                        child: Text(s.pendingNone, style: AppText.bodySecondary)),
                  ],
                ),
              ),
            for (final issue in issues.take(8))
              ListTile(
                dense: true,
                leading: Icon(
                  issue.kind == BossIssueKind.missingRecord
                      ? Icons.event_busy_outlined
                      : Icons.timer_off_outlined,
                  color: const Color(0xFFE67E22),
                ),
                title: Text(
                  issue.employee.name + ' · ' + bossMonthDay(issue.date),
                  style: AppText.listTitle,
                ),
                subtitle: Text(
                  issue.kind == BossIssueKind.missingRecord
                      ? s.issueMissingRecord
                      : s.issueIncomplete,
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                onTap: () => _openEmployee(issue.employee.id),
              ),
            for (final o in noSalary)
              ListTile(
                dense: true,
                leading: const Icon(Icons.payments_outlined,
                    color: Color(0xFFE67E22)),
                title: Text(o.employee.name, style: AppText.listTitle),
                subtitle:
                    Text(s.salaryNotSet, style: const TextStyle(fontSize: 12)),
                trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                onTap: () => _openEmployee(o.employee.id),
              ),
            if (issues.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                child: Text(s.pendingHint,
                    style: AppText.bodySecondary.copyWith(fontSize: 11)),
              ),
          ],
        ),
      ),

      // 今日员工状态
      BossSectionTitle(
        s.todayStaff,
        trailing: TextButton(
          onPressed: widget.onOpenEmployees,
          child: Text(s.viewAll),
        ),
      ),
      BossCard(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          children: [
            for (final o in _overviews) _todayRow(o, s),
          ],
        ),
      ),
      const SizedBox(height: 16),
      _addButton(s),
    ];
  }

  Widget _todayRow(BossEmployeeOverview o, BossStrings s) {
    final recs = o.todayRecords.where((r) => !BossEmployeeOverview.isLeave(r));
    String detail;
    if (recs.isNotEmpty) {
      detail = recs
          .map((r) => BossEmployeeOverview.isOpenPunch(r)
              ? bossTimeText(r.startTime) + '–' + s.notClockedOut
              : bossTimeText(r.startTime) + '–' + bossTimeText(r.endTime))
          .join('  ');
    } else if (o.todayRecords.isNotEmpty) {
      detail = s.statusLeave;
    } else {
      detail = s.monthHours(
          NumberFormatHelper.formatDisplayHours(o.monthStats.workHours));
    }
    return ListTile(
      leading: BossAvatar(o.employee),
      title: Text(o.employee.name,
          overflow: TextOverflow.ellipsis, style: AppText.listTitle),
      subtitle: Text(detail, style: AppText.bodySecondary.copyWith(fontSize: 12)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          BossTodayChip(status: o.todayStatus),
          const Icon(Icons.chevron_right, color: Colors.grey),
        ],
      ),
      onTap: () => _openEmployee(o.employee.id),
    );
  }

  Widget _countCell(String label, int value, Color color) => Expanded(
        child: Column(
          children: [
            Text(value.toString(),
                style: TextStyle(
                    fontSize: 24, fontWeight: FontWeight.w700, color: color)),
            const SizedBox(height: 2),
            Text(label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.bodySecondary.copyWith(fontSize: 12)),
          ],
        ),
      );

  Widget _metric(String label, String value) => Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white70, fontSize: 12)),
            const SizedBox(height: 4),
            FittedBox(
              child: Text(value,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      );
}
