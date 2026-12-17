import 'package:flutter/material.dart';

import '../db/database_helper.dart';
import '../db/pref_helper.dart';
import '../pages/settings/hourly_wage_edit_page.dart';
import '../region/region_factory.dart';
import '../utils/salary_history_helper.dart';
import '../utils/work_system_constants.dart';
import '../widgets/salary_settings/salary_settings_scaffold.dart';
import '../utils/app_colors.dart';
import 'boss_company_config.dart';
import 'boss_company_settings_page.dart';
import 'boss_employee.dart';
import 'boss_strings.dart';
import 'boss_workspace.dart';

/// 新增员工：不弹窗，直接进个人版薪资页；姓名在薪资页填写。
Future<BossEmployee?> addBossEmployeeAndOpenSalary(BuildContext context) async {
  final created = await BossWorkspace.instance.addEmployee(name: '');
  if (!context.mounted) return created;
  await openBossEmployeeSalarySettings(context, created.id);
  final emp = BossWorkspace.instance.byId(created.id);
  if (emp == null) return null;
  // 没填姓名就退出 → 当作取消，删掉空壳员工
  if (emp.name.trim().isEmpty) {
    await BossWorkspace.instance.deleteEmployee(emp);
    return null;
  }
  return emp;
}

/// 老板版：在员工数据空间打开薪资设定。
///
/// 月薪 / 月度阈值 → 各国个人版薪资页（月薪推时薪），顶部填员工姓名；
/// 时薪 / 日薪 → 直接进编辑页（姓名即工作名）。
Future<void> openBossEmployeeSalarySettings(
  BuildContext context,
  String employeeId,
) async {
  final ws = BossWorkspace.instance;
  await ws.beginHeldScope(employeeId);
  if (!context.mounted) {
    await ws.endHeldScope();
    return;
  }

  final employee = ws.byId(employeeId);
  final nameCtrl = TextEditingController(text: employee?.name ?? '');
  final roleCtrl = TextEditingController(text: employee?.role ?? '');
  final noteCtrl = TextEditingController(text: employee?.note ?? '');

  try {
    final type = await PrefHelper().getWorkSystemType();
    if (!context.mounted) return;

    if (type == WorkSystemConstants.hourlyWage) {
      await _openHourlyOrDailyEditor(
        context,
        employeeId,
        nameCtrl: nameCtrl,
        roleCtrl: roleCtrl,
        noteCtrl: noteCtrl,
      );
    } else {
      final s = BossStrings.of(context);
      BossSalarySettingsHook.leading = _employeeIdentityFields(
        nameCtrl: nameCtrl,
        roleCtrl: roleCtrl,
        s: s,
      );
      BossSalarySettingsHook.trailing = _bossNoteAndOvertime(
        context,
        employeeId: employeeId,
        noteCtrl: noteCtrl,
        s: s,
      );
      BossSalarySettingsHook.hideCompanyName = true;
      BossSalarySettingsHook.title = s.employeeSalaryTitle;
      try {
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => RegionFactory.current.buildSalarySettingsPage(
              showOvertimeRates: false,
            ),
          ),
        );
      } finally {
        BossSalarySettingsHook.leading = null;
        BossSalarySettingsHook.trailing = null;
        BossSalarySettingsHook.hideCompanyName = false;
        BossSalarySettingsHook.title = null;
      }
    }

    await _syncEmployeeProfile(
      employeeId,
      name: nameCtrl.text,
      role: roleCtrl.text,
      note: noteCtrl.text,
    );
  } finally {
    nameCtrl.dispose();
    roleCtrl.dispose();
    noteCtrl.dispose();
    await ws.persistActive();
    await ws.endHeldScope();
  }
}

/// 姓名 + 职务（顶部）；备注单独放在加班倍率上方。
Widget _employeeIdentityFields({
  required TextEditingController nameCtrl,
  required TextEditingController roleCtrl,
  required BossStrings s,
  bool showName = true,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (showName) ...[
        TextField(
          controller: nameCtrl,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: s.employeeName,
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 14),
      ],
      TextField(
        controller: roleCtrl,
        textInputAction: TextInputAction.next,
        decoration: InputDecoration(
          labelText: s.employeeRole,
          hintText: s.employeeRoleHint,
          border: const OutlineInputBorder(),
        ),
      ),
    ],
  );
}

Widget _employeeNoteField(
  TextEditingController noteCtrl,
  BossStrings s,
) {
  return TextField(
    controller: noteCtrl,
    minLines: 2,
    maxLines: 4,
    decoration: InputDecoration(
      labelText: s.employeeNote,
      hintText: s.employeeNoteHint,
      border: const OutlineInputBorder(),
      alignLabelWithHint: true,
      filled: true,
      fillColor: Colors.white,
    ),
  );
}

Widget _bossNoteAndOvertime(
  BuildContext context, {
  required String employeeId,
  required TextEditingController noteCtrl,
  required BossStrings s,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _employeeNoteField(noteCtrl, s),
      const SizedBox(height: 16),
      _companyOvertimeLink(
        context,
        employeeId: employeeId,
        s: s,
      ),
    ],
  );
}

Widget _companyOvertimeLink(
  BuildContext context, {
  required String employeeId,
  required BossStrings s,
}) {
  return Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(12),
    child: InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => openBossCompanyOvertimeEditor(context, employeeId),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Row(
          children: [
            const Icon(Icons.tune, color: AppColors.primary, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.openCompanyOvertimeRates,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    s.openCompanyOvertimeRatesHint,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF9CA3AF),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Color(0xFF9CA3AF)),
          ],
        ),
      ),
    ),
  );
}

/// 暂回门店层编辑公司加班倍率，再回到员工空间并套用最新种子。
Future<void> openBossCompanyOvertimeEditor(
  BuildContext context,
  String employeeId,
) async {
  final ws = BossWorkspace.instance;
  await ws.persistActive();
  await ws.endHeldScope();
  if (!context.mounted) {
    await ws.beginHeldScope(employeeId);
    return;
  }
  await Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => const BossCompanySettingsPage()),
  );
  await BossCompanyConfig.capturePrefsSeed();
  await ws.beginHeldScope(employeeId);
  await BossCompanyConfig.applyOtSeedToActivePrefs();
}

Future<void> _syncEmployeeProfile(
  String employeeId, {
  required String name,
  required String role,
  required String note,
}) async {
  final emp = BossWorkspace.instance.byId(employeeId);
  if (emp == null) return;
  final n = name.trim();
  final r = role.trim();
  final noteText = note.trim();
  var changed = false;
  if (n.isNotEmpty && emp.name != n) {
    emp.name = n;
    changed = true;
  }
  if (emp.role != r) {
    emp.role = r;
    changed = true;
  }
  if (emp.note != noteText) {
    emp.note = noteText;
    changed = true;
  }
  if (changed) await BossWorkspace.instance.updateEmployee(emp);
}

Future<void> _openHourlyOrDailyEditor(
  BuildContext context,
  String employeeId, {
  required TextEditingController nameCtrl,
  required TextEditingController roleCtrl,
  required TextEditingController noteCtrl,
}) async {
  final pref = PrefHelper();
  final jobs = await pref.getHourlyWageJobs();
  final employee = BossWorkspace.instance.byId(employeeId);
  final payType = await BossCompanyConfig.payType();
  final preferDaily = payType == BossPayType.daily;

  Map<String, dynamic>? existing;
  int? index;
  if (jobs.isNotEmpty) {
    existing = Map<String, dynamic>.from(jobs.first);
    index = 0;
  }

  final currentName = (employee?.name ?? '').trim();
  final isNew = currentName.isEmpty;
  if (!context.mounted) return;

  final s = BossStrings.of(context);
  final result = await Navigator.of(context).push<Map<String, dynamic>>(
    MaterialPageRoute(
      builder: (_) => HourlyWageEditPage(
        job: existing,
        listIndex: index,
        existingJobCount: jobs.length,
        initialName: isNew ? '' : currentName,
        lockJobName: false,
        nameFieldLabel: s.employeeName,
        forBossEmployee: true,
        bossTitle: s.employeeSalaryTitle,
        bossWageModeHourlyLabel: s.payTypeHourly,
        bossWageModeDailyLabel: s.payTypeDaily,
        bossLeading: _employeeIdentityFields(
          nameCtrl: nameCtrl,
          roleCtrl: roleCtrl,
          s: s,
          showName: false,
        ),
        bossTrailing: _bossNoteAndOvertime(
          context,
          employeeId: employeeId,
          noteCtrl: noteCtrl,
          s: s,
        ),
        initialDailyWageMode: existing == null && preferDaily,
      ),
    ),
  );
  if (result == null) return;

  var newName = (result['name'] as String? ?? '').trim();
  if (newName.isEmpty) newName = currentName;
  if (newName.isNotEmpty) {
    result['name'] = newName;
    nameCtrl.text = newName;
  }

  final oldName = existing?['name'] as String?;
  final jobId = result['id']?.toString();

  final next = List<Map<String, dynamic>>.from(jobs);
  if (index != null) {
    next[index] = result;
  } else {
    next.insert(0, result);
  }
  await pref.saveHourlyWageJobs(next);
  await RegionFactory.current.refreshRuntimeSettings();
  await SalaryHistoryHelper.recordHourlyJob(job: result);
  if (jobId != null && jobId.isNotEmpty) {
    await DatabaseHelper.instance.syncHourlyJobIdentity(
      jobId: jobId,
      newName: newName,
      oldName: oldName,
    );
  }
}
