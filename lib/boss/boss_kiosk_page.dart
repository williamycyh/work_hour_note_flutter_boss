import 'dart:async';

import 'package:flutter/material.dart';

import '../models/work_record.dart';
import '../utils/app_colors.dart';
import '../utils/app_text.dart';
import 'boss_attendance.dart';
import 'boss_record_actions.dart';
import 'boss_strings.dart';
import 'boss_ui_bits.dart';

/// 门店打卡：放在店里的共用设备上，员工选自己的名字，按上班或下班。
/// 不做定位。下班时打开原有录入弹窗并带入当前时间，确认后按原有逻辑计算工时与加班费。
class BossKioskPage extends StatefulWidget {
  const BossKioskPage({super.key});

  @override
  State<BossKioskPage> createState() => _BossKioskPageState();
}

class _BossKioskPageState extends State<BossKioskPage> {
  List<BossEmployeeOverview> _overviews = [];
  bool _loading = true;
  DateTime _now = DateTime.now();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _reload();
    _timer = Timer.periodic(const Duration(seconds: 20), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _reload() async {
    final list = await loadBossOverviews();
    if (!mounted) return;
    setState(() {
      _overviews = list;
      _loading = false;
      _now = DateTime.now();
    });
  }

  WorkRecord? _openRecord(BossEmployeeOverview o) {
    final open = o.todayRecords.where(BossEmployeeOverview.isOpenPunch).toList();
    return open.isEmpty ? null : open.last;
  }

  Future<void> _onEmployee(BossEmployeeOverview o) async {
    final s = BossStrings.of(context);
    final open = _openRecord(o);
    final action = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(o.employee.name, textAlign: TextAlign.center),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (open != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  s.clockInAt + ' ' + bossTimeText(open.startTime),
                  textAlign: TextAlign.center,
                  style: AppText.bodySecondary,
                ),
              ),
            SizedBox(
              height: 64,
              child: ElevatedButton(
                onPressed: open == null ? () => Navigator.pop(ctx, 'in') : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E9E5B),
                  foregroundColor: Colors.white,
                ),
                child: Text(s.punchIn, style: const TextStyle(fontSize: 22)),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 64,
              child: ElevatedButton(
                onPressed: open != null ? () => Navigator.pop(ctx, 'out') : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE67E22),
                  foregroundColor: Colors.white,
                ),
                child: Text(s.punchOut, style: const TextStyle(fontSize: 22)),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.pop(ctx, 'manual'),
              child: Text(s.manualRecord),
            ),
          ],
        ),
      ),
    );
    if (action == null || !mounted) return;
    final now = DateTime.now();
    if (action == 'in') {
      await BossRecordActions.punchIn(o.employee.id, now: now);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(o.employee.name +
              ' ' +
              s.punchIn +
              ' ' +
              bossTimeText(TimeOfDay(hour: now.hour, minute: now.minute))),
        ));
      }
    } else if (action == 'out' && open != null) {
      await BossRecordActions.openRecordDialog(
        context,
        o.employee.id,
        record: open,
        initialEndTime: TimeOfDay(hour: now.hour, minute: now.minute),
      );
    } else if (action == 'manual') {
      await BossRecordActions.openRecordDialog(
        context,
        o.employee.id,
        date: DateTime(now.year, now.month, now.day),
      );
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
        title: Text(s.kioskTitle),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(s.kioskPickName, style: AppText.bodySecondary),
                ),
                Text(
                  _now.year.toString() +
                      '/' +
                      bossMonthDay(_now) +
                      '  ' +
                      bossTimeText(
                          TimeOfDay(hour: _now.hour, minute: _now.minute)),
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _overviews.isEmpty
                    ? Center(
                        child: Text(s.emptyTitle, style: AppText.bodySecondary))
                    : GridView.count(
                        padding: const EdgeInsets.all(16),
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 1.25,
                        children: [
                          for (final o in _overviews) _tile(o, s),
                        ],
                      ),
          ),
        ],
      ),
    );
  }

  Widget _tile(BossEmployeeOverview o, BossStrings s) {
    final open = _openRecord(o);
    final done = o.todayRecords.any((r) =>
        !BossEmployeeOverview.isLeave(r) &&
        !BossEmployeeOverview.isOpenPunch(r));
    final String label;
    final Color color;
    if (open != null) {
      label = s.workingSince + ' ' + bossTimeText(open.startTime);
      color = const Color(0xFF2E9E5B);
    } else if (done) {
      label = s.statusRecorded;
      color = AppColors.primary;
    } else if (o.todayRecords.any(BossEmployeeOverview.isLeave)) {
      label = s.statusLeave;
      color = const Color(0xFF3B82F6);
    } else {
      label = s.notClockedIn;
      color = Colors.grey;
    }
    return BossCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _onEmployee(o),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            BossAvatar(o.employee, radius: 28),
            const SizedBox(height: 8),
            Text(o.employee.name,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(fontSize: 13, color: color)),
          ],
        ),
      ),
    );
  }
}
