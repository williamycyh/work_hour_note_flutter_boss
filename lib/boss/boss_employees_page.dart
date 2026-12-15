import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../utils/app_colors.dart';
import '../utils/app_text.dart';
import '../utils/number_format_helper.dart';
import 'boss_employee.dart';
import 'boss_employee_detail_page.dart';
import 'boss_employee_edit_sheet.dart';
import 'boss_strings.dart';
import 'boss_workspace.dart';

/// 老板版首页：员工列表。
class BossEmployeesPage extends StatefulWidget {
  const BossEmployeesPage({super.key, this.refreshTick});

  final ValueNotifier<int>? refreshTick;

  @override
  State<BossEmployeesPage> createState() => _BossEmployeesPageState();
}

class _BossEmployeesPageState extends State<BossEmployeesPage> {
  final _workspace = BossWorkspace.instance;
  Map<String, BossEmployeePeriodStats> _stats = {};
  String _storeName = '';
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
    await _workspace.ensureLoaded();
    await _workspace.deactivate();
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, 1);
    final end = DateTime(now.year, now.month + 1, 0);
    final stats = <String, BossEmployeePeriodStats>{};
    for (final e in _workspace.employees) {
      stats[e.id] = await _workspace.statsFor(e, start, end);
    }
    final store = await _workspace.storeName();
    if (!mounted) return;
    setState(() {
      _stats = stats;
      _storeName = store;
      _loading = false;
    });
  }

  Future<void> _addEmployee() async {
    final created = await showBossEmployeeEditSheet(context);
    if (created != null && mounted) {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => BossEmployeeDetailPage(employeeId: created.id),
        ),
      );
      await _reload();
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
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(s.cancel),
          ),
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
    final active = _workspace.activeEmployees;
    final archived = _workspace.employees.where((e) => e.archived).toList();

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
            Container(
              height: 70,
              margin: const EdgeInsets.only(top: 30),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              color: Colors.white,
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: _editStoreName,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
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
                    s.tabEmployees,
                    style: AppText.bodySecondary,
                  ),
                ],
              ),
            ),
            const Divider(height: 1, thickness: 1, color: AppColors.dividerNav),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : RefreshIndicator(
                      onRefresh: _reload,
                      child: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          if (active.isEmpty)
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
                                  Text(
                                    s.emptyHint,
                                    textAlign: TextAlign.center,
                                    style: AppText.bodySecondary,
                                  ),
                                ],
                              ),
                            ),
                          for (final e in active) _employeeCard(e, s),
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
                          if (archived.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            TextButton(
                              onPressed: () => setState(
                                  () => _showArchived = !_showArchived),
                              child: Text(s.archivedCount(archived.length)),
                            ),
                            if (_showArchived)
                              for (final e in archived) _employeeCard(e, s),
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

  Widget _employeeCard(BossEmployee e, BossStrings s) {
    final st = _stats[e.id];
    final salaryText = st == null || !st.salarySet
        ? s.salaryNotSet
        : ((st.monthlySalary ?? 0) > 0
            ? s.monthlySalary(
                NumberFormatHelper.formatAmount(st.monthlySalary!))
            : s.hourlySalary(
                NumberFormatHelper.formatAmount(st.hourlySalary ?? 0)));
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: AppColors.primary.withValues(alpha: 0.12),
          child: Text(
            e.name.isEmpty ? '?' : e.name.characters.first,
            style: const TextStyle(
                color: AppColors.primary, fontWeight: FontWeight.w700),
          ),
        ),
        title: Row(
          children: [
            Flexible(
              child: Text(
                e.name,
                overflow: TextOverflow.ellipsis,
                style: AppText.listTitle,
              ),
            ),
            if (e.role.isNotEmpty) ...[
              const SizedBox(width: 6),
              Text(e.role, style: AppText.bodySecondary.copyWith(fontSize: 12)),
            ],
            if (e.archived) ...[
              const SizedBox(width: 6),
              Text(s.archived,
                  style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ],
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              salaryText,
              style: TextStyle(
                fontSize: 13,
                color: st != null && st.salarySet
                    ? AppColors.textSecondary
                    : const Color(0xFFE67E22),
              ),
            ),
            if (st != null)
              Text(
                '${s.monthHours(NumberFormatHelper.formatDisplayHours(st.workHours))} · '
                '${s.monthOvertime(NumberFormatHelper.formatDisplayHours(st.overtimeHours), NumberFormatHelper.formatAmount(st.overtimePay))}',
                style: AppText.bodySecondary.copyWith(fontSize: 12),
              ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
        onTap: () async {
          await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => BossEmployeeDetailPage(employeeId: e.id),
            ),
          );
          await _reload();
        },
      ),
    );
  }
}
