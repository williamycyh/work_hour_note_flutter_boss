import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import 'boss_employee.dart';
import 'boss_strings.dart';
import 'boss_workspace.dart';

/// 新增 / 编辑员工。新增成功时返回新员工。
Future<BossEmployee?> showBossEmployeeEditSheet(
  BuildContext context, {
  BossEmployee? employee,
}) {
  return showModalBottomSheet<BossEmployee>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _BossEmployeeEditSheet(employee: employee),
  );
}

class _BossEmployeeEditSheet extends StatefulWidget {
  const _BossEmployeeEditSheet({this.employee});
  final BossEmployee? employee;

  @override
  State<_BossEmployeeEditSheet> createState() => _BossEmployeeEditSheetState();
}

class _BossEmployeeEditSheetState extends State<_BossEmployeeEditSheet> {
  late final TextEditingController _name =
      TextEditingController(text: widget.employee?.name ?? '');
  late final TextEditingController _role =
      TextEditingController(text: widget.employee?.role ?? '');
  late final TextEditingController _note =
      TextEditingController(text: widget.employee?.note ?? '');
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _role.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final s = BossStrings.of(context);
    if (_name.text.trim().isEmpty) {
      setState(() => _error = s.nameRequired);
      return;
    }
    final ws = BossWorkspace.instance;
    final existing = widget.employee;
    if (existing == null) {
      final created = await ws.addEmployee(
        name: _name.text,
        role: _role.text,
        note: _note.text,
      );
      if (mounted) Navigator.pop(context, created);
    } else {
      existing
        ..name = _name.text.trim()
        ..role = _role.text.trim()
        ..note = _note.text.trim();
      await ws.updateEmployee(existing);
      if (mounted) Navigator.pop(context, existing);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = BossStrings.of(context);
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.employee == null ? s.addEmployee : s.editEmployee,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _name,
              autofocus: widget.employee == null,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: s.employeeName,
                errorText: _error,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _role,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: s.employeeRole,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _note,
              decoration: InputDecoration(
                labelText: s.employeeNote,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(s.save, style: const TextStyle(fontSize: 17)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
