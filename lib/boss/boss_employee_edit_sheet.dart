import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import 'boss_employee.dart';
import 'boss_strings.dart';
import 'boss_workspace.dart';

/// 编辑员工姓名（新增请走 [addBossEmployeeAndOpenSalary]，直接进薪资页）。
Future<BossEmployee?> showBossEmployeeEditSheet(
  BuildContext context, {
  required BossEmployee employee,
}) {
  return showModalBottomSheet<BossEmployee>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _BossEmployeeEditSheet(employee: employee),
  );
}

class _BossEmployeeEditSheet extends StatefulWidget {
  const _BossEmployeeEditSheet({required this.employee});
  final BossEmployee employee;

  @override
  State<_BossEmployeeEditSheet> createState() => _BossEmployeeEditSheetState();
}

class _BossEmployeeEditSheetState extends State<_BossEmployeeEditSheet> {
  late final TextEditingController _name =
      TextEditingController(text: widget.employee.name);
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final s = BossStrings.of(context);
    if (_name.text.trim().isEmpty) {
      setState(() => _error = s.nameRequired);
      return;
    }
    final existing = widget.employee;
    existing.name = _name.text.trim();
    await BossWorkspace.instance.updateEmployee(existing);
    if (mounted) Navigator.pop(context, existing);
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
              s.editEmployee,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _name,
              autofocus: true,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: s.employeeName,
                errorText: _error,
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
