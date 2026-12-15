import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../pages/calendar/calendar_page.dart';
import '../pages/export_page.dart';
import '../pages/schedule/schedule_page.dart';
import '../pages/statistics/statistics_page.dart';
import '../utils/app_colors.dart';
import '../utils/number_format_helper.dart';
import '../utils/work_system_constants.dart';
import '../widgets/work_system_page.dart';
import 'boss_employee.dart';
import 'boss_employee_edit_sheet.dart';
import 'boss_employee_records_page.dart';
import 'boss_strings.dart';
import 'boss_workspace.dart';

/// 单个员工：工时纪录、薪资设置、邀请码绑定、离职/删除。
class BossEmployeeDetailPage extends StatefulWidget {
  const BossEmployeeDetailPage({super.key, required this.employeeId});

  final String employeeId;

  @override
  State<BossEmployeeDetailPage> createState() => _BossEmployeeDetailPageState();
}

class _BossEmployeeDetailPageState extends State<BossEmployeeDetailPage> {
  final _workspace = BossWorkspace.instance;
  BossEmployeePeriodStats? _stats;

  BossEmployee? get _employee => _workspace.byId(widget.employeeId);

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    await _workspace.ensureLoaded();
    final e = _employee;
    if (e == null) return;
    final now = DateTime.now();
    final st = await _workspace.statsFor(
      e,
      DateTime(now.year, now.month, 1),
      DateTime(now.year, now.month + 1, 0),
    );
    if (!mounted) return;
    setState(() => _stats = st);
  }

  /// 进入该员工的数据空间后打开个人版页面，返回后保存快照。
  Future<void> _openInEmployeeScope(Widget page) async {
    await _workspace.activate(widget.employeeId);
    if (!mounted) return;
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
    await _workspace.persistActive();
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    final s = BossStrings.of(context);
    final e = _employee;
    if (e == null) {
      return Scaffold(appBar: AppBar(), body: const SizedBox.shrink());
    }
    final st = _stats;
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: Text(e.name),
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
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 12),
        children: [
          _headerCard(e, st, s),
          const SizedBox(height: 12),
          _sectionLabel(s.sectionWork),
          _section([
            _tile(
              Icons.schedule,
              s.recordsTitle,
              subtitle: s.recordsSubtitle,
              onTap: () => _openInEmployeeScope(
                BossEmployeeRecordsPage(employeeName: e.name),
              ),
            ),
            _tile(
              Icons.payments_outlined,
              s.salaryTitle,
              subtitle: s.salarySubtitle,
              onTap: () => _openInEmployeeScope(const WorkSystemPage()),
            ),
            _tile(Icons.calendar_today_outlined, s.calendarTitle,
                onTap: () => _openInEmployeeScope(const CalendarPage())),
            _tile(Icons.bar_chart_outlined, s.statisticsTitle,
                onTap: () => _openInEmployeeScope(const StatisticsPage())),
            _tile(Icons.event_repeat_outlined, s.scheduleTitle,
                onTap: () => _openInEmployeeScope(const SchedulePage())),
            _tile(
              Icons.table_view_outlined,
              s.exportTitle,
              onTap: () => _openInEmployeeScope(
                const ExportPage(
                    systemType: WorkSystemConstants.fullTimeRecord),
              ),
            ),
          ]),
          const SizedBox(height: 12),
          _sectionLabel(s.sectionBind),
          _bindSection(e, s),
          const SizedBox(height: 12),
          _sectionLabel(s.sectionManage),
          _section([
            _tile(
              e.archived ? Icons.undo : Icons.person_off_outlined,
              e.archived ? s.unarchive : s.archive,
              onTap: () async {
                await _workspace.setArchived(e, !e.archived);
                if (mounted) setState(() {});
              },
            ),
            _tile(
              Icons.delete_outline,
              s.deleteEmployee,
              color: const Color(0xFFE53935),
              onTap: () => _confirmDelete(e, s),
            ),
          ]),
          const SizedBox(height: 24),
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

  Widget _headerCard(
      BossEmployee e, BossEmployeePeriodStats? st, BossStrings s) {
    final salary = st == null || !st.salarySet
        ? s.salaryNotSet
        : ((st.monthlySalary ?? 0) > 0
            ? s.monthlySalary(
                NumberFormatHelper.formatAmount(st.monthlySalary!))
            : s.hourlySalary(
                NumberFormatHelper.formatAmount(st.hourlySalary ?? 0)));
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            [e.name, if (e.role.isNotEmpty) e.role, if (e.archived) s.archived]
                .join(' · '),
            style: const TextStyle(
                color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Text(salary, style: const TextStyle(color: Colors.white70)),
          if (e.note.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child:
                  Text(e.note, style: const TextStyle(color: Colors.white70)),
            ),
          const SizedBox(height: 10),
          if (st != null)
            Text(
              '${s.monthHours(NumberFormatHelper.formatDisplayHours(st.workHours))}\n'
              '${s.monthOvertime(NumberFormatHelper.formatDisplayHours(st.overtimeHours), NumberFormatHelper.formatAmount(st.overtimePay))}',
              style: const TextStyle(color: Colors.white, height: 1.5),
            ),
        ],
      ),
    );
  }

  Widget _bindSection(BossEmployee e, BossStrings s) {
    final status = switch (e.bindStatus) {
      BossBindStatus.none => s.bindStatusNone,
      BossBindStatus.invited => s.bindStatusInvited,
      BossBindStatus.bound => s.bindStatusBound,
    };
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(s.inviteCode,
                    style: const TextStyle(fontSize: 16)),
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
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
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
                ),
              ],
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

  Widget _sectionLabel(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 6),
        child: Text(text,
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
      );

  Widget _section(List<Widget> tiles) {
    final children = <Widget>[];
    for (var i = 0; i < tiles.length; i++) {
      if (i > 0) {
        children.add(const Divider(height: 1, indent: 56));
      }
      children.add(tiles[i]);
    }
    return Container(
      color: Colors.white,
      child: Column(children: children),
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
