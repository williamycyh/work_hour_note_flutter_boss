import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';

import '../../region/region_factory.dart';
import '../../utils/number_format_helper.dart';
import '../../utils/salary_config.dart';
import '../../utils/leave_deduction_config.dart';
import '../../utils/leave_type_catalog.dart';
import '../../utils/app_colors.dart';
import '../../utils/compensatory_leave_bank.dart';
import '../../utils/special_leave_quota.dart';
import '../../utils/toast_helper.dart';
import 'compensatory_leave_page.dart';
import 'leave_deduction_setting_page.dart';
import 'special_leave_page.dart';

/// 假期入口页。
/// - 台湾：特别休假 / 补休 + 扣薪假别
/// - 其他地区：仅扣薪假别
/// - 自建假别：prefs 增删
class LeaveDeductionOverviewPage extends StatefulWidget {
  const LeaveDeductionOverviewPage({super.key});

  @override
  State<LeaveDeductionOverviewPage> createState() =>
      _LeaveDeductionOverviewPageState();
}

class _LeaveDeductionOverviewPageState
    extends State<LeaveDeductionOverviewPage> {
  bool _isLoading = true;
  double _hourlySalary = 0.0;

  final Map<int, double> _amountPerHourMap = {};
  List<LeaveTypeDef> _deductibleTypes = const [];
  List<LeaveTypeDef> _customTypes = const [];

  double _specialRemainingDays = 0;
  bool _hasSpecialQuota = false;
  double _compensatoryRemainingHours = 0;
  bool _hasCompensatoryBalance = false;

  bool get _showSpecialLeave => RegionFactory.current.supportsSpecialLeave;
  bool get _showCompensatoryLeave =>
      RegionFactory.current.supportsCompensatoryLeave;
  bool get _showLeaveBanks => _showSpecialLeave || _showCompensatoryLeave;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    final salaryConfig = await SalaryConfig.load();
    _hourlySalary = SalaryConfig.getHourlySalary(salaryConfig);

    await LeaveTypeCatalog.reload();
    _deductibleTypes = LeaveTypeCatalog.deductibleSync();
    _customTypes =
        LeaveTypeCatalog.allSync().where((e) => !e.isBuiltIn).toList();

    _amountPerHourMap.clear();
    for (final def in _deductibleTypes) {
      final config = await LeaveDeductionConfig.load(def.id);
      _amountPerHourMap[def.id] =
          LeaveDeductionConfig.calcAmountPerHour(config, _hourlySalary);
    }

    if (_showSpecialLeave) {
      final year = DateTime.now().year;
      final summary = await SpecialLeaveQuota.summaryForYear(year);
      _hasSpecialQuota = summary.quotaHours > 0 || summary.usedHours > 0;
      _specialRemainingDays =
          SpecialLeaveQuota.hoursToDays(summary.remainingHours);
    }

    if (_showCompensatoryLeave) {
      final summary = await CompensatoryLeaveBank.summary();
      _hasCompensatoryBalance =
          summary.convertedMinutes > 0 || summary.usedMinutes > 0;
      _compensatoryRemainingHours = summary.remainingMinutes / 60.0;
    }

    if (!mounted) return;
    setState(() => _isLoading = false);
  }

  String _formatDays(double days) {
    if ((days - days.roundToDouble()).abs() < 1e-6) {
      return days.round().toString();
    }
    return days.toStringAsFixed(1);
  }

  Widget _buildCard(List<Widget> children) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F000000),
            offset: Offset(0, 2),
            blurRadius: 4,
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _divider() => const Divider(
        height: 1,
        thickness: 0.5,
        indent: 16,
        endIndent: 16,
        color: Color(0xFFE5E7EB),
      );

  Widget _buildBankRow({
    required String title,
    required String trailing,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  color: Color(0xFF333333),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              trailing,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 15,
                color: Color(0xFF585E6A),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right,
                color: Color(0xFFD0D5DD), size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildDeductionRow(BuildContext context, LeaveTypeDef def) {
    final l10n = AppLocalizations.of(context)!;
    final title = def.label(l10n);
    final perHourStr =
        NumberFormatHelper.formatRate(_amountPerHourMap[def.id] ?? 0.0);

    return InkWell(
      onTap: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (ctx) => LeaveDeductionSettingPage(leaveType: def.id),
          ),
        );
        if (result == true) await _loadData();
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title.isEmpty ? l10n.sectionLeave : title,
                style: const TextStyle(
                  fontSize: 16,
                  color: Color(0xFF333333),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '-$perHourStr${l10n.suffixPerHour}',
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 15,
                color: Color(0xFF333333),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right,
                color: Color(0xFFD0D5DD), size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomRow(BuildContext context, LeaveTypeDef def) {
    final l10n = AppLocalizations.of(context)!;
    final title = def.label(l10n);
    final trailing = def.isPaid
        ? l10n.labelPaidLeaveShort
        : '-${NumberFormatHelper.formatRate(_amountPerHourMap[def.id] ?? 0.0)}${l10n.suffixPerHour}';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () async {
                if (def.isPaid) return;
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (ctx) =>
                        LeaveDeductionSettingPage(leaveType: def.id),
                  ),
                );
                if (result == true) await _loadData();
              },
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontSize: 16,
                              color: Color(0xFF333333),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            def.isPaid
                                ? l10n.labelPaidLeaveShort
                                : l10n.labelUnpaidLeaveShort,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF585E6A),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      trailing,
                      style: const TextStyle(
                        fontSize: 15,
                        color: Color(0xFF333333),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Color(0xFFD0D5DD)),
            onPressed: () => _confirmDelete(def),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddDialog() async {
    final l10n = AppLocalizations.of(context)!;
    final result = await showDialog<_AddCustomLeaveResult>(
      context: context,
      builder: (ctx) => const _AddCustomLeaveDialog(),
    );
    if (result == null || !mounted) return;
    if (result.name.isEmpty) {
      ToastHelper.showError(context, l10n.msgCustomLeaveTypeNameEmpty);
      return;
    }
    try {
      await LeaveTypeCatalog.add(name: result.name, isPaid: result.isPaid);
      if (!mounted) return;
      ToastHelper.showSuccess(context, l10n.msgCustomLeaveTypeAdded);
      await _loadData();
    } on StateError {
      if (!mounted) return;
      ToastHelper.showError(context, l10n.msgCustomLeaveTypeDuplicate);
    }
  }

  Future<void> _confirmDelete(LeaveTypeDef def) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.backgroundWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(l10n.dialogDeleteTitle),
        content: Text(l10n.dialogDeleteCustomLeaveType(def.label(l10n))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.btnCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.btnDelete, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await LeaveTypeCatalog.delete(def.id);
    if (!mounted) return;
    ToastHelper.showSuccess(context, l10n.msgCustomLeaveTypeDeleted);
    await _loadData();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final builtInDeductible =
        _deductibleTypes.where((e) => e.isBuiltIn).toList();

    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          l10n.labelLeaveManagement,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
        centerTitle: true,
      ),
      body: ListView(
        children: [
          const SizedBox(height: 16),
          if (_showLeaveBanks) ...[
            _buildCard([
              if (_showSpecialLeave)
                _buildBankRow(
                  title: l10n.leaveSpecial,
                  trailing: _hasSpecialQuota
                      ? l10n.labelSpecialLeaveRemainingShort(
                          _formatDays(_specialRemainingDays),
                        )
                      : l10n.labelClickToEdit,
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SpecialLeavePage(),
                      ),
                    );
                    await _loadData();
                  },
                ),
              if (_showSpecialLeave && _showCompensatoryLeave) _divider(),
              if (_showCompensatoryLeave)
                _buildBankRow(
                  title: l10n.leaveCompensatory,
                  trailing: _hasCompensatoryBalance
                      ? l10n.labelCompensatoryLeaveRemainingShort(
                          CompensatoryLeaveBank.formatHours(
                            _compensatoryRemainingHours,
                          ),
                        )
                      : l10n.labelClickToEdit,
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CompensatoryLeavePage(),
                      ),
                    );
                    await _loadData();
                  },
                ),
            ]),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
              child: Text(
                l10n.labelLeaveDeductionSettings,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF585E6A),
                ),
              ),
            ),
          ],
          if (builtInDeductible.isNotEmpty)
            _buildCard([
              for (var i = 0; i < builtInDeductible.length; i++) ...[
                if (i > 0) _divider(),
                _buildDeductionRow(context, builtInDeductible[i]),
              ],
            ]),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.labelCustomLeaveTypes,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF585E6A),
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: _showAddDialog,
                  icon: const Icon(Icons.add, size: 18),
                  label: Text(l10n.btnAddCustomLeaveType),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          if (_customTypes.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                l10n.hintCustomLeaveTypesEmpty,
                style: const TextStyle(fontSize: 13, color: Color(0xFF999999)),
              ),
            )
          else
            _buildCard([
              for (var i = 0; i < _customTypes.length; i++) ...[
                if (i > 0) _divider(),
                _buildCustomRow(context, _customTypes[i]),
              ],
            ]),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              l10n.hintDeductionPerHour,
              style: const TextStyle(fontSize: 12, color: Color(0xFF999999)),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _AddCustomLeaveResult {
  final String name;
  final bool isPaid;

  const _AddCustomLeaveResult({required this.name, required this.isPaid});
}

class _AddCustomLeaveDialog extends StatefulWidget {
  const _AddCustomLeaveDialog();

  @override
  State<_AddCustomLeaveDialog> createState() => _AddCustomLeaveDialogState();
}

class _AddCustomLeaveDialogState extends State<_AddCustomLeaveDialog> {
  late final TextEditingController _nameController;
  bool _isPaid = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      backgroundColor: AppColors.backgroundWhite,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(l10n.dialogAddCustomLeaveTypeTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              autofocus: true,
              decoration: InputDecoration(
                labelText: l10n.labelLeaveTypeName,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.labelCustomLeavePaid),
              value: _isPaid,
              activeThumbColor: AppColors.primary,
              onChanged: (v) => setState(() => _isPaid = v),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.btnCancel),
        ),
        TextButton(
          onPressed: () {
            Navigator.pop(
              context,
              _AddCustomLeaveResult(
                name: _nameController.text.trim(),
                isPaid: _isPaid,
              ),
            );
          },
          child: Text(l10n.btnSave),
        ),
      ],
    );
  }
}
