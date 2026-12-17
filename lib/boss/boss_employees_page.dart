import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../utils/app_colors.dart';
import '../utils/app_text.dart';
import '../utils/number_format_helper.dart';
import 'boss_attendance.dart';
import 'boss_employee.dart';
import 'boss_employee_detail_page.dart';
import 'boss_salary_nav.dart';
import 'boss_strings.dart';
import 'boss_ui_bits.dart';
import 'boss_workspace.dart';

/// 老板版员工管理：列表看本周概况；本月细节进档案再看。
class BossEmployeesPage extends StatefulWidget {
  const BossEmployeesPage({super.key, this.refreshTick});

  final ValueNotifier<int>? refreshTick;

  @override
  State<BossEmployeesPage> createState() => _BossEmployeesPageState();
}

class _BossEmployeesPageState extends State<BossEmployeesPage> {
  final _workspace = BossWorkspace.instance;
  List<BossEmployeeOverview> _overviews = [];
  List<BossEmployeeOverview> _archived = [];
  bool _loading = true;
  bool _showArchived = false;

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
    final all = await loadBossOverviews(includeArchived: true);
    if (!mounted) return;
    setState(() {
      _overviews = all.where((o) => !o.employee.archived).toList();
      _archived = all.where((o) => o.employee.archived).toList();
      _loading = false;
    });
  }

  Future<void> _openEmployee(BossEmployee e) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BossEmployeeDetailPage(employeeId: e.id),
      ),
    );
    await _reload();
  }

  Future<void> _addEmployee() async {
    final created = await addBossEmployeeAndOpenSalary(context);
    if (created == null || !mounted) return;
    await _openEmployee(created);
  }

  @override
  Widget build(BuildContext context) {
    final s = BossStrings.of(context);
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
                    child: Text(s.employeesTitle,
                        style: AppText.pageTitle.copyWith(fontSize: 20)),
                  ),
                  Text(s.employeeCount(_overviews.length),
                      style: AppText.bodySecondary),
                ],
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : RefreshIndicator(
                      onRefresh: _reload,
                      child: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          if (_overviews.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 48, horizontal: 12),
                              child: Column(
                                children: [
                                  Icon(Icons.groups_outlined,
                                      size: 56,
                                      color: AppColors.primary
                                          .withValues(alpha: 0.6)),
                                  const SizedBox(height: 12),
                                  Text(s.emptyTitle,
                                      style: AppText.pageTitle
                                          .copyWith(fontSize: 18)),
                                  const SizedBox(height: 8),
                                  Text(s.emptyHint,
                                      textAlign: TextAlign.center,
                                      style: AppText.bodySecondary),
                                ],
                              ),
                            ),
                          for (final o in _overviews) _employeeCard(o, s),
                          const SizedBox(height: 8),
                          SizedBox(
                            height: 54,
                            child: ElevatedButton.icon(
                              onPressed: _addEmployee,
                              icon: const Icon(Icons.person_add_alt_1),
                              label: Text(
                                s.addEmployee,
                                style: const TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.w600),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                            ),
                          ),
                          if (_archived.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            TextButton(
                              onPressed: () => setState(
                                  () => _showArchived = !_showArchived),
                              child: Text(s.archivedCount(_archived.length)),
                            ),
                            if (_showArchived)
                              for (final o in _archived) _employeeCard(o, s),
                          ],
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _employeeCard(BossEmployeeOverview o, BossStrings s) {
    final e = o.employee;
    final st = o.monthStats;
    final fmtH = NumberFormatHelper.formatDisplayHours;
    final weekDays = o.weekAttendDayCount;
    final weekH = fmtH(o.weekWorkHours);

    return BossCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _openEmployee(e),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
          child: Row(
            children: [
              BossAvatar(e, radius: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            e.name.isEmpty ? '—' : e.name,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.listTitle.copyWith(fontSize: 17),
                          ),
                        ),
                        if (e.archived)
                          Text(s.archived,
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.grey)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${s.weekAttendDays(weekDays)} · ${s.weekHours(weekH)}',
                      style: AppText.bodySecondary.copyWith(fontSize: 13),
                    ),
                    if (!e.archived &&
                        (!st.salarySet ||
                            e.bindStatus == BossBindStatus.invited)) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          if (!st.salarySet)
                            BossStatusChip(
                              label: s.salaryNotSet,
                              color: const Color(0xFFE67E22),
                            ),
                          if (e.bindStatus == BossBindStatus.invited)
                            BossStatusChip(
                              label: s.bindStatusInvited,
                              color: AppColors.primary,
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}
