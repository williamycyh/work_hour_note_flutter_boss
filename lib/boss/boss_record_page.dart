import 'package:flutter/material.dart';

import '../models/work_record.dart';
import '../utils/app_colors.dart';
import '../utils/app_text.dart';
import '../utils/number_format_helper.dart';
import '../widgets/work_system_page.dart';
import 'boss_attendance.dart';
import 'boss_record_actions.dart';
import 'boss_strings.dart';
import 'boss_ui_bits.dart';
import 'boss_workspace.dart';

/// 老板版：记录工时。选日期 → 选员工 → 打开录入弹窗（上班、下班、工时、请假）。
class BossRecordPage extends StatefulWidget {
  const BossRecordPage({super.key});

  @override
  State<BossRecordPage> createState() => _BossRecordPageState();
}

class _BossRecordPageState extends State<BossRecordPage> {
  DateTime _date = _today();
  List<BossEmployeeOverview> _overviews = [];
  bool _loading = true;

  static DateTime _today() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final list = await loadBossOverviews(
      month: DateTime(_date.year, _date.month, 1),
    );
    if (!mounted) return;
    setState(() {
      _overviews = list;
      _loading = false;
    });
  }

  void _shiftDay(int delta) {
    setState(() {
      _date = DateTime(_date.year, _date.month, _date.day + delta);
      _loading = true;
    });
    _reload();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      _date = DateTime(picked.year, picked.month, picked.day);
      _loading = true;
    });
    _reload();
  }

  Future<void> _onEmployee(BossEmployeeOverview o) async {
    final recs = o.recordsOn(_date);
    if (recs.isEmpty) {
      await BossRecordActions.openRecordDialog(
        context,
        o.employee.id,
        date: _date,
      );
    } else if (recs.length == 1 && !BossEmployeeOverview.isOpenPunch(recs.first)) {
      await _chooseExisting(o, recs);
      return;
    } else {
      final open = recs.where(BossEmployeeOverview.isOpenPunch).toList();
      if (open.length == 1 && recs.length == 1) {
        await _finishOpen(o, open.first);
        return;
      }
      await _chooseExisting(o, recs);
      return;
    }
    await _reload();
  }

  Future<void> _finishOpen(BossEmployeeOverview o, WorkRecord r) async {
    await BossRecordActions.openRecordDialog(
      context,
      o.employee.id,
      record: r,
    );
    await _reload();
  }

  Future<void> _chooseExisting(
      BossEmployeeOverview o, List<WorkRecord> recs) async {
    final s = BossStrings.of(context);
    final choice = await showModalBottomSheet<Object>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                o.employee.name + ' · ' + bossMonthDay(_date),
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
              ),
            ),
            for (final r in recs)
              ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: Text(s.editRecord + '  ' + _recordText(r, s)),
                onTap: () => Navigator.pop(ctx, r),
              ),
            ListTile(
              leading: const Icon(Icons.add),
              title: Text(s.addAnotherRecord),
              onTap: () => Navigator.pop(ctx, 'new'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (choice == null || !mounted) return;
    if (choice == 'new') {
      await BossRecordActions.openRecordDialog(
        context,
        o.employee.id,
        date: _date,
      );
    } else if (choice is WorkRecord) {
      await BossRecordActions.openRecordDialog(
        context,
        o.employee.id,
        record: choice,
      );
    }
    await _reload();
  }

  String _recordText(WorkRecord r, BossStrings s) {
    if (BossEmployeeOverview.isLeave(r)) return s.leaveHours;
    if (BossEmployeeOverview.isOpenPunch(r)) {
      return bossTimeText(r.startTime) + ' – ' + s.notClockedOut;
    }
    return bossTimeText(r.startTime) +
        ' – ' +
        bossTimeText(r.endTime) +
        '  ' +
        NumberFormatHelper.formatDisplayHours(r.duration / 60.0) +
        'h';
  }

  Future<void> _openSalary(BossEmployeeOverview o) async {
    await BossWorkspace.instance.beginHeldScope(o.employee.id);
    if (!mounted) {
      await BossWorkspace.instance.endHeldScope();
      return;
    }
    try {
      await Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => const WorkSystemPage()));
    } finally {
      await BossWorkspace.instance.persistActive();
      await BossWorkspace.instance.endHeldScope();
    }
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    final s = BossStrings.of(context);
    return Scaffold(
      backgroundColor: AppColors.backgroundCanvas,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: Text(s.recordHoursTitle),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: () => _shiftDay(-1),
                  icon: const Icon(Icons.chevron_left),
                ),
                TextButton(
                  onPressed: _pickDate,
                  child: Text(
                    _date.year.toString() + '/' + bossMonthDay(_date),
                    style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary),
                  ),
                ),
                IconButton(
                  onPressed: () => _shiftDay(1),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(s.recordPickEmployee, style: AppText.bodySecondary),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _overviews.isEmpty
                    ? Center(
                        child: Text(s.emptyTitle, style: AppText.bodySecondary))
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        children: [
                          for (final o in _overviews) _row(o, s),
                          const SizedBox(height: 8),
                          Text(s.recordSalaryHint,
                              style: AppText.bodySecondary
                                  .copyWith(fontSize: 12, height: 1.4)),
                        ],
                      ),
          ),
        ],
      ),
    );
  }

  Widget _row(BossEmployeeOverview o, BossStrings s) {
    final recs = o.recordsOn(_date);
    final salarySet = o.monthStats.salarySet;
    String status;
    Color color;
    if (recs.isEmpty) {
      status = s.tapToRecord;
      color = AppColors.primary;
    } else {
      status = recs.map((r) => _recordText(r, s)).join('，');
      color = recs.any(BossEmployeeOverview.isOpenPunch)
          ? const Color(0xFFE67E22)
          : const Color(0xFF2E9E5B);
    }
    return BossCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: EdgeInsets.zero,
      child: ListTile(
        leading: BossAvatar(o.employee),
        title: Text(o.employee.name, style: AppText.listTitle),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(status, style: TextStyle(fontSize: 13, color: color)),
            if (!salarySet)
              GestureDetector(
                onTap: () => _openSalary(o),
                child: Text(
                  s.salaryNotSet + ' · ' + s.goSetSalary,
                  style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFFE67E22),
                      decoration: TextDecoration.underline),
                ),
              ),
          ],
        ),
        trailing: Icon(
          recs.isEmpty ? Icons.add_circle_outline : Icons.edit_outlined,
          color: AppColors.primary,
        ),
        onTap: () => _onEmployee(o),
      ),
    );
  }
}
