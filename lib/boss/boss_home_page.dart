import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../utils/app_colors.dart';
import '../utils/app_text.dart';
import '../utils/number_format_helper.dart';
import '../pages/calendar/calendar_page.dart';
import 'boss_attendance.dart';
import 'boss_company_config.dart';
import 'boss_employee_detail_page.dart';
import 'boss_clock_in_page.dart';
import 'boss_record_actions.dart';
import 'boss_salary_nav.dart';
import 'boss_settings_page.dart';
import 'boss_strings.dart';
import 'boss_ui_bits.dart';
import 'boss_workspace.dart';

/// 老板版首页：本月统计、今日出勤（列出所有员工，可记录工时 / 进入考勤打卡）。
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

  /// 进入该员工个人版日历（当月工时等）。
  Future<void> _openEmployeeCalendar(BossEmployeeOverview o) async {
    await _workspace.beginHeldScope(o.employee.id);
    if (!mounted) {
      await _workspace.endHeldScope();
      return;
    }
    try {
      final systemType = await BossCompanyConfig.resolvedWorkSystemType();
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => CalendarPage(
            employeeName: o.employee.name,
            recordsSystemType: systemType,
          ),
        ),
      );
    } finally {
      await _workspace.persistActive();
      await _workspace.endHeldScope();
    }
    await _reload();
  }

  /// 方式一：记录工时弹窗（填上下班时间），保存时按原有逻辑自动计算加班费。
  Future<void> _recordHours(BossEmployeeOverview o) async {
    final recs = o.todayRecords;
    final open = recs.where(BossEmployeeOverview.isOpenPunch).toList();
    if (recs.length == 1 && open.length == 1) {
      // 已上班打卡、还没下班：补上下班时间。
      await BossRecordActions.openRecordDialog(
          context, o.employee.id, record: open.first);
    } else {
      await BossRecordActions.openRecordDialog(
          context, o.employee.id, date: o.today);
    }
    await _reload();
  }

  /// 方式二：进入该员工的考勤打卡页。
  Future<void> _openClockIn(BossEmployeeOverview o) async {
    await _openPage(BossClockInPage(initialEmployeeId: o.employee.id));
  }

  Future<void> _openPage(Widget page) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
    await _reload();
  }

  Future<void> _addEmployee() async {
    final created = await addBossEmployeeAndOpenSalary(context);
    if (created == null || !mounted) return;
    await _openEmployee(created.id);
  }

  Future<void> _openSettings() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const BossSettingsPage()),
    );
    if (mounted) await _reload();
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
                  IconButton(
                    tooltip: s.addEmployee,
                    onPressed: _addEmployee,
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.add_circle_outline,
                        color: AppColors.primary, size: 28),
                  ),
                  IconButton(
                    tooltip: s.settingsTitle,
                    onPressed: _openSettings,
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.settings_outlined,
                        color: AppColors.textSecondary, size: 26),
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

  /// 本月统计卡片（无员工时也展示，数字为 0）。
  Widget _monthStatsCard(BossStrings s, double hours, double ot, double est) {
    final fmtH = NumberFormatHelper.formatDisplayHours;
    final fmtA = NumberFormatHelper.formatAmount;
    return InkWell(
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
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 12)),
                const Icon(Icons.chevron_right,
                    color: Colors.white70, size: 18),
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
    );
  }

  List<Widget> _empty(BossStrings s) => [
        _monthStatsCard(s, 0, 0, 0),
        const SizedBox(height: 40),
        Icon(Icons.groups_outlined,
            size: 56, color: AppColors.primary.withValues(alpha: 0.6)),
        const SizedBox(height: 12),
        Text(s.emptyTitle,
            textAlign: TextAlign.center,
            style: AppText.pageTitle.copyWith(fontSize: 18)),
        const SizedBox(height: 8),
        Text(s.emptyHint, textAlign: TextAlign.center, style: AppText.bodySecondary),
        const SizedBox(height: 16),
        Center(
          child: Material(
            color: AppColors.primary,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: _addEmployee,
              child: Tooltip(
                message: s.addEmployee,
                child: const SizedBox(
                  width: 56,
                  height: 56,
                  child: Icon(Icons.add, size: 32, color: Colors.white),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(s.addEmployee,
            textAlign: TextAlign.center,
            style: AppText.bodySecondary.copyWith(fontSize: 12)),
      ];

  List<Widget> _dashboard(BossStrings s) {
    double hours = 0, ot = 0, est = 0;
    var attended = 0, absent = 0, onLeave = 0;
    var todayHours = 0.0;
    for (final o in _overviews) {
      hours += o.monthStats.workHours;
      ot += o.monthStats.overtimeHours;
      est += bossEstimatedPay(o.monthStats);

      final workRecs = o.todayRecords
          .where((r) => !BossEmployeeOverview.isLeave(r))
          .toList();
      if (workRecs.isNotEmpty) {
        attended++;
        for (final r in workRecs) {
          todayHours += r.duration / 60.0;
        }
      } else if (o.todayRecords.any(BossEmployeeOverview.isLeave)) {
        onLeave++;
      } else {
        absent++;
      }
    }
    final fmtH = NumberFormatHelper.formatDisplayHours;

    return [
      _monthStatsCard(s, hours, ot, est),

      // 今日出勤
      const SizedBox(height: 12),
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
                Text(
                  DateTime.now().year.toString() +
                      '/' +
                      bossMonthDay(DateTime.now()),
                  style: AppText.bodySecondary.copyWith(fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                _countCell(s.countAttended, attended.toString(),
                    const Color(0xFF2E9E5B)),
                _countCell(s.countAbsent, absent.toString(),
                    const Color(0xFFE67E22)),
                _countCell(s.statusLeave, onLeave.toString(),
                    const Color(0xFF3B82F6)),
                _countCell(s.totalWorkHours, fmtH(todayHours) + 'h',
                    AppColors.primary),
              ],
            ),
            // 默认显示所有员工
            const SizedBox(height: 8),
            const Divider(height: 17),
            for (final o in _overviews) _todayRow(o, s),
          ],
        ),
      ),
    ];
  }

  Widget _todayRow(BossEmployeeOverview o, BossStrings s) {
    final workRecs = o.todayRecords
        .where((r) => !BossEmployeeOverview.isLeave(r))
        .toList();
    final hasWork = workRecs.isNotEmpty;
    final onlyLeave = !hasWork && o.todayRecords.isNotEmpty;
    final hasOpenPunch =
        workRecs.any(BossEmployeeOverview.isOpenPunch);
    // 未出勤，或只打了上班卡：右侧保留两种记录入口，方便补下班
    final needsActions =
        (!hasWork && !onlyLeave) || hasOpenPunch;
    final fmtH = NumberFormatHelper.formatDisplayHours;

    late final String timeText;
    String? hoursText;
    if (hasWork) {
      // 对齐个人版今日记录：时间与工时分开展示，工时单独放大
      final parts = <String>[];
      var totalMinutes = 0;
      for (final r in workRecs) {
        if (BossEmployeeOverview.isOpenPunch(r)) {
          parts.add(bossTimeText(r.startTime) + '～' + s.notClockedOut);
        } else if (BossEmployeeOverview.isIncomplete(r)) {
          parts.add(s.issueIncomplete);
        } else {
          parts.add(
              bossTimeText(r.startTime) + '～' + bossTimeText(r.endTime));
          totalMinutes += r.duration;
        }
      }
      timeText = parts.join('  ');
      if (totalMinutes > 0) {
        hoursText = fmtH(totalMinutes / 60.0) + 'h';
      }
    } else if (onlyLeave) {
      timeText = s.statusLeave;
    } else {
      timeText = s.notClockedIn;
    }

    return InkWell(
      onTap: () => _openEmployeeCalendar(o),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        child: Row(
          children: [
            // 左侧：小头像 + 下方名字
            SizedBox(
              width: 48,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  BossAvatar(o.employee, radius: 16),
                  const SizedBox(height: 4),
                  Text(
                    o.employee.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            // 中间：上下班时间（主信息）
            Expanded(
              child: Text(
                timeText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            if (hoursText != null) ...[
              Text(
                hoursText,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 4),
            ],
            if (needsActions)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 方式一：弹窗填上下班时间（含补下班）
                  IconButton(
                    tooltip: s.recordHoursTitle,
                    onPressed: () => _recordHours(o),
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.edit_calendar_outlined,
                        color: AppColors.primary),
                  ),
                  // 方式二：进入该员工打卡页
                  IconButton(
                    tooltip: s.clockInEntry,
                    onPressed: () => _openClockIn(o),
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.touch_app_outlined,
                        color: AppColors.primary),
                  ),
                ],
              )
            else
              const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _countCell(String label, String value, Color color) => Expanded(
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value,
                  style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: color)),
            ),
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
