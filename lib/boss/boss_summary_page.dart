import 'dart:convert';
import 'dart:io';

import 'package:csv/csv.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../utils/app_colors.dart';
import '../utils/app_text.dart';
import '../utils/number_format_helper.dart';
import 'boss_attendance.dart';
import 'boss_employee_detail_page.dart';
import 'boss_strings.dart';
import 'boss_workspace.dart';

/// 门店汇总：按月列出每名员工的工时、加班、加班费与预估应付。
class BossSummaryPage extends StatefulWidget {
  const BossSummaryPage({super.key, this.refreshTick});

  final ValueNotifier<int>? refreshTick;

  @override
  State<BossSummaryPage> createState() => _BossSummaryPageState();
}

class _BossSummaryPageState extends State<BossSummaryPage> {
  final _workspace = BossWorkspace.instance;
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  final Map<String, BossEmployeePeriodStats> _stats = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    widget.refreshTick?.addListener(_reload);
    _reload();
  }

  @override
  void dispose() {
    widget.refreshTick?.removeListener(_reload);
    super.dispose();
  }

  Future<void> _reload() async {
    await _workspace.ensureLoaded();
    await _workspace.deactivateIfIdle();
    final start = DateTime(_month.year, _month.month, 1);
    final end = DateTime(_month.year, _month.month + 1, 0);
    _stats.clear();
    for (final e in _workspace.activeEmployees) {
      _stats[e.id] = await _workspace.statsFor(e, start, end);
    }
    if (!mounted) return;
    setState(() => _loading = false);
  }

  void _shiftMonth(int delta) {
    setState(() {
      _month = DateTime(_month.year, _month.month + delta);
      _loading = true;
    });
    _reload();
  }

  double _estimate(BossEmployeePeriodStats st) => bossEstimatedPay(st);

  /// 匯出門店月統計 CSV（員工、工時、加班、加班費、預估應付）。
  Future<void> _export() async {
    final s = BossStrings.of(context);
    final fmtH = NumberFormatHelper.formatDisplayHours;
    final rows = <List<dynamic>>[
      [
        _month.year.toString() + '/' + _month.month.toString().padLeft(2, '0'),
      ],
      [s.employee, s.hours, s.overtime, s.overtimePay, s.estimatedPay],
    ];
    for (final e in _workspace.activeEmployees) {
      final st = _stats[e.id];
      if (st == null) continue;
      rows.add([
        e.name,
        fmtH(st.workHours),
        fmtH(st.overtimeHours),
        st.overtimePay.toStringAsFixed(2),
        _estimate(st).toStringAsFixed(2),
      ]);
    }
    final csv = const ListToCsvConverter().convert(rows);
    final dir = await getTemporaryDirectory();
    final name = 'store_summary_' +
        _month.year.toString() +
        _month.month.toString().padLeft(2, '0') +
        '.csv';
    final file = File(dir.path + '/' + name);
    await file.writeAsBytes([0xEF, 0xBB, 0xBF, ...utf8.encode(csv)], flush: true);
    await Share.shareXFiles([XFile(file.path)]);
  }

  @override
  Widget build(BuildContext context) {
    final s = BossStrings.of(context);
    final employees = _workspace.activeEmployees;
    double hours = 0, ot = 0, otPay = 0, est = 0;
    for (final e in employees) {
      final st = _stats[e.id];
      if (st == null) continue;
      hours += st.workHours;
      ot += st.overtimeHours;
      otPay += st.overtimePay;
      est += _estimate(st);
    }
    final fmtH = NumberFormatHelper.formatDisplayHours;
    final fmtA = NumberFormatHelper.formatAmount;

    return Scaffold(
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
                  child: Text(s.summaryTitle,
                      style: AppText.pageTitle.copyWith(fontSize: 20)),
                ),
                IconButton(
                  tooltip: s.exportSummary,
                  onPressed: _workspace.activeEmployees.isEmpty ? null : _export,
                  icon: const Icon(Icons.ios_share, color: AppColors.primary),
                ),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 1, color: AppColors.dividerNav),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                tooltip: s.prevMonth,
                onPressed: () => _shiftMonth(-1),
                icon: const Icon(Icons.chevron_left),
              ),
              Text(
                '${_month.year}/${_month.month.toString().padLeft(2, '0')}',
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
              ),
              IconButton(
                tooltip: s.nextMonth,
                onPressed: () => _shiftMonth(1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : employees.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(s.noEmployeesForSummary,
                              style: AppText.bodySecondary),
                        ),
                      )
                    : ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              children: [
                                _metric(s.totalWorkHours, '${fmtH(hours)}h'),
                                _metric(s.totalOvertimeHours, '${fmtH(ot)}h'),
                                _metric(s.totalOvertimePay, fmtA(otPay)),
                                _metric(s.estimatedPay, fmtA(est)),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              children: [
                                _row(s.employee, s.hours, s.overtime,
                                    s.overtimePay, s.estimatedPay,
                                    header: true),
                                for (final e in employees)
                                  if (_stats[e.id] != null)
                                    InkWell(
                                      onTap: () async {
                                        await Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                BossEmployeeDetailPage(
                                                    employeeId: e.id),
                                          ),
                                        );
                                        await _reload();
                                      },
                                      child: _row(
                                        e.name,
                                        fmtH(_stats[e.id]!.workHours),
                                        fmtH(_stats[e.id]!.overtimeHours),
                                        fmtA(_stats[e.id]!.overtimePay),
                                        fmtA(_estimate(_stats[e.id]!)),
                                      ),
                                    ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(s.summaryNote,
                              style: AppText.bodySecondary
                                  .copyWith(fontSize: 12, height: 1.4)),
                        ],
                      ),
          ),
        ],
      ),
    );
  }

  Widget _metric(String label, String value) => Expanded(
        child: Column(
          children: [
            Text(label,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: const TextStyle(color: Colors.white70, fontSize: 12)),
            const SizedBox(height: 6),
            FittedBox(
              child: Text(value,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      );

  Widget _row(String a, String b, String c, String d, String e,
      {bool header = false}) {
    final style = TextStyle(
      fontSize: header ? 12 : 14,
      color: header ? AppColors.textSecondary : AppColors.textPrimary,
      fontWeight: header ? FontWeight.w500 : FontWeight.w400,
    );
    Widget cell(String t, int flex, {TextAlign align = TextAlign.right}) =>
        Expanded(
          flex: flex,
          child: Text(t,
              textAlign: align,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style),
        );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF0F0F0))),
      ),
      child: Row(
        children: [
          cell(a, 3, align: TextAlign.left),
          cell(b, 2),
          cell(c, 2),
          cell(d, 3),
          cell(e, 3),
        ],
      ),
    );
  }
}
