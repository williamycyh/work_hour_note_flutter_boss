import 'dart:async';

import 'package:flutter/material.dart';

import '../models/work_record.dart';
import '../utils/add_work_dialog_utils.dart';
import '../utils/app_colors.dart';
import '../utils/app_text.dart';
import '../widgets/ui/pressable_scale.dart';
import 'boss_attendance.dart';
import 'boss_record_actions.dart';
import 'boss_strings.dart';
import 'boss_ui_bits.dart';

/// 老板版：考勤打卡（独立页面，布局类似个人版原来的打卡页）。
///
/// 先选员工，再按中间的大圆按钮上班 / 下班打卡：
/// - 上班：写入一条只有上班时间的纪录（与原来的门店打卡相同）。
/// - 下班：打开原有的记录工时弹窗并带入当前时间，确认保存后按原有逻辑
///   自动计算工时与加班费。
/// 不做定位（老板版已移除定位权限）。
class BossClockInPage extends StatefulWidget {
  const BossClockInPage({super.key, this.initialEmployeeId});

  final String? initialEmployeeId;

  @override
  State<BossClockInPage> createState() => _BossClockInPageState();
}

class _BossClockInPageState extends State<BossClockInPage> {
  List<BossEmployeeOverview> _overviews = [];
  String? _employeeId;
  bool _loading = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _employeeId = widget.initialEmployeeId;
    _reload();
  }

  Future<void> _reload() async {
    final list = await loadBossOverviews();
    if (!mounted) return;
    setState(() {
      _overviews = list;
      if (_employeeId != null &&
          !list.any((o) => o.employee.id == _employeeId)) {
        _employeeId = null;
      }
      if (_employeeId == null && list.length == 1) {
        _employeeId = list.first.employee.id;
      }
      _loading = false;
    });
  }

  BossEmployeeOverview? get _current {
    for (final o in _overviews) {
      if (o.employee.id == _employeeId) return o;
    }
    return null;
  }

  List<WorkRecord> _workRecords(BossEmployeeOverview o) =>
      o.todayRecords.where((r) => !BossEmployeeOverview.isLeave(r)).toList();

  WorkRecord? _openRecord(BossEmployeeOverview o) {
    final open = _workRecords(o).where(BossEmployeeOverview.isOpenPunch).toList();
    return open.isEmpty ? null : open.last;
  }

  /// 今天已完成（有上下班时间）的最后一条纪录。
  WorkRecord? _doneRecord(BossEmployeeOverview o) {
    final done = _workRecords(o)
        .where((r) =>
            !BossEmployeeOverview.isOpenPunch(r) &&
            !BossEmployeeOverview.isIncomplete(r))
        .toList();
    return done.isEmpty ? null : done.last;
  }

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _clockIn(BossEmployeeOverview o) async {
    if (_busy) return;
    _busy = true;
    try {
      final now = DateTime.now();
      await BossRecordActions.punchIn(o.employee.id, now: now);
      if (mounted) {
        final s = BossStrings.of(context);
        _snack(o.employee.name +
            ' ' +
            s.punchIn +
            ' ' +
            bossTimeText(TimeOfDay(hour: now.hour, minute: now.minute)));
      }
      await _reload();
    } finally {
      _busy = false;
    }
  }

  Future<void> _clockOut(BossEmployeeOverview o) async {
    if (_busy) return;
    final open = _openRecord(o);
    if (open == null) {
      _snack(BossStrings.of(context).clockNeedInFirst);
      return;
    }
    _busy = true;
    try {
      final now = DateTime.now();
      await BossRecordActions.openRecordDialog(
        context,
        o.employee.id,
        record: open,
        initialEndTime: TimeOfDay(hour: now.hour, minute: now.minute),
      );
      await _reload();
    } finally {
      _busy = false;
    }
  }

  Future<void> _pickEmployee() async {
    final s = BossStrings.of(context);
    final id = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(s.clockPickEmployee,
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w600)),
            ),
            for (final o in _overviews)
              ListTile(
                leading: BossAvatar(o.employee),
                title: Text(o.employee.name, style: AppText.listTitle),
                subtitle: Text(_statusText(o, s),
                    style: AppText.bodySecondary.copyWith(fontSize: 12)),
                trailing: o.employee.id == _employeeId
                    ? const Icon(Icons.check, color: AppColors.primary)
                    : null,
                onTap: () => Navigator.pop(ctx, o.employee.id),
              ),
          ],
        ),
      ),
    );
    if (id != null && mounted) setState(() => _employeeId = id);
  }

  String _statusText(BossEmployeeOverview o, BossStrings s) {
    final open = _openRecord(o);
    if (open != null) {
      return s.workingSince + ' ' + bossTimeText(open.startTime);
    }
    final done = _doneRecord(o);
    if (done != null) {
      return bossTimeText(done.startTime) + '–' + bossTimeText(done.endTime);
    }
    if (o.todayRecords.any(BossEmployeeOverview.isLeave)) return s.statusLeave;
    return s.notClockedIn;
  }

  @override
  Widget build(BuildContext context) {
    final s = BossStrings.of(context);
    final current = _current;
    return Scaffold(
      backgroundColor: AppColors.backgroundCanvas,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: Text(s.clockInEntry),
        centerTitle: true,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _overviews.isEmpty
              ? Center(child: Text(s.emptyTitle, style: AppText.bodySecondary))
              : current == null
                  ? _employeePickerList(s)
                  : _clockBody(current, s),
    );
  }

  Widget _employeePickerList(BossStrings s) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 12),
            child: Text(s.clockPickEmployee,
                style:
                    const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
          ),
          for (final o in _overviews)
            BossCard(
              margin: const EdgeInsets.only(bottom: 10),
              padding: EdgeInsets.zero,
              child: ListTile(
                leading: BossAvatar(o.employee),
                title: Text(o.employee.name, style: AppText.listTitle),
                subtitle: Text(_statusText(o, s),
                    style: AppText.bodySecondary.copyWith(fontSize: 12)),
                trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                onTap: () => setState(() => _employeeId = o.employee.id),
              ),
            ),
        ],
      );

  Widget _clockBody(BossEmployeeOverview o, BossStrings s) {
    final open = _openRecord(o);
    final done = open == null ? _doneRecord(o) : null;
    final clockedIn = open != null || done != null;
    final clockedOut = done != null;
    final inTime = open != null
        ? bossTimeText(open.startTime)
        : (done != null ? bossTimeText(done.startTime) : '');
    final outTime = done != null ? bossTimeText(done.endTime) : '';
    final finished = clockedIn && clockedOut;

    return Column(
      children: [
        // 员工卡片
        BossCard(
          margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              BossAvatar(o.employee, radius: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(o.employee.name,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w600)),
                    if (o.employee.role.isNotEmpty)
                      Text(o.employee.role,
                          style:
                              AppText.bodySecondary.copyWith(fontSize: 12)),
                  ],
                ),
              ),
              if (_overviews.length > 1)
                TextButton(
                  onPressed: _pickEmployee,
                  child: Text(s.clockChangeEmployee),
                ),
            ],
          ),
        ),

        // 上班 / 下班 状态卡
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: PressableScale(
                    enabled: !clockedIn,
                    onTap: clockedIn ? null : () => _clockIn(o),
                    child: _clockSection(s.punchIn, clockedIn, inTime, s),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: PressableScale(
                    enabled: open != null,
                    onTap: open == null ? null : () => _clockOut(o),
                    child: _clockSection(s.punchOut, clockedOut, outTime, s),
                  ),
                ),
              ],
            ),
          ),
        ),

        // 中间大圆打卡按钮
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                PressableScale(
                  enabled: !finished,
                  onTap: finished
                      ? null
                      : () => open != null ? _clockOut(o) : _clockIn(o),
                  scaleDown: 0.96,
                  child: Container(
                    width: 212,
                    height: 212,
                    decoration: BoxDecoration(
                      color:
                          finished ? AppColors.textTertiary : AppColors.primary,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.24),
                          blurRadius: 28,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          !clockedIn
                              ? s.punchIn
                              : (!clockedOut ? s.punchOut : s.statusRecorded),
                          style: AppText.sectionTitle.copyWith(
                            color: Colors.white,
                            fontSize: 22,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const _ClockTimeDisplay(),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Text(
                    finished ? s.clockDoneToday : s.clockHint,
                    textAlign: TextAlign.center,
                    style:
                        AppText.bodySecondary.copyWith(fontSize: 12, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _clockSection(
      String title, bool isClocked, String time, BossStrings s) {
    return BossCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppText.sectionTitle),
          const SizedBox(height: 8),
          if (isClocked)
            Row(
              children: [
                const Icon(Icons.check_circle,
                    color: Color(0xFF22C55E), size: 16),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(time,
                      style: AppText.bodySecondary.copyWith(height: 1.35)),
                ),
              ],
            )
          else
            Text(s.notClockedIn, style: AppText.bodySecondary),
        ],
      ),
    );
  }
}

class _ClockTimeDisplay extends StatefulWidget {
  const _ClockTimeDisplay();

  @override
  State<_ClockTimeDisplay> createState() => _ClockTimeDisplayState();
}

class _ClockTimeDisplayState extends State<_ClockTimeDisplay> {
  DateTime _now = DateTime.now();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _two(int v) => v.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          AddWorkDialogUtils.formatMonthDayWeekday(context, _now),
          style: const TextStyle(color: Colors.white, fontSize: 16),
        ),
        const SizedBox(height: 4),
        Text(
          _two(_now.hour) + ':' + _two(_now.minute) + ':' + _two(_now.second),
          style: const TextStyle(
              color: Colors.white, fontSize: 18, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}
