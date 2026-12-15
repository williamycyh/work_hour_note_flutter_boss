import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';

import '../../models/work_record.dart';
import '../../utils/app_colors.dart';
import '../../utils/compensatory_leave_bank.dart';
import 'compensatory_leave_convert_page.dart';

/// 补休管理：余额、兑换纪录、使用纪录。
class CompensatoryLeavePage extends StatefulWidget {
  const CompensatoryLeavePage({super.key});

  @override
  State<CompensatoryLeavePage> createState() => _CompensatoryLeavePageState();
}

class _CompensatoryLeavePageState extends State<CompensatoryLeavePage> {
  static const double _hPad = 16;
  static const double _rowMinHeight = 52;
  static const double _trailingSlot = 20;

  bool _loading = true;
  int _convertedMinutes = 0;
  int _usedMinutes = 0;
  List<CompensatoryConvertRecord> _converts = [];
  List<WorkRecord> _uses = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final summary = await CompensatoryLeaveBank.summary();
    final converts = await CompensatoryLeaveBank.loadConverts();
    final uses = await CompensatoryLeaveBank.loadUseRecords();
    if (!mounted) return;
    setState(() {
      _convertedMinutes = summary.convertedMinutes;
      _usedMinutes = summary.usedMinutes;
      _converts = converts;
      _uses = uses;
      _loading = false;
    });
  }

  String _formatDate(DateTime date) {
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '${date.year}/$m/$d';
  }

  Future<void> _openConvert() async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const CompensatoryLeaveConvertPage()),
    );
    if (changed == true) await _load();
  }

  Future<void> _deleteConvert(CompensatoryConvertRecord record) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.backgroundWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Text(l10n.msgConfirmDeleteCompensatoryConvert),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.btnCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              l10n.actionDelete,
              style: const TextStyle(color: Color(0xFFE11D48)),
            ),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await CompensatoryLeaveBank.deleteConvert(record.id);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final remaining = _convertedMinutes - _usedMinutes;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          l10n.leaveCompensatory,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
        centerTitle: true,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(_hPad, 16, _hPad, 24),
              children: [
                _buildCard(
                  child: Column(
                    children: [
                      _summaryRow(
                        l10n.labelCompensatoryLeaveBalance,
                        l10n.labelCompensatoryLeaveHoursValue(
                          CompensatoryLeaveBank.formatHours(remaining / 60.0),
                        ),
                        valueColor: remaining < 0
                            ? const Color(0xFFE11D48)
                            : AppColors.primary,
                      ),
                      _thinDivider(),
                      _summaryRow(
                        l10n.labelCompensatoryLeaveConverted,
                        l10n.labelCompensatoryLeaveHoursValue(
                          CompensatoryLeaveBank.formatHours(
                            _convertedMinutes / 60.0,
                          ),
                        ),
                      ),
                      _thinDivider(),
                      _summaryRow(
                        l10n.labelCompensatoryLeaveUsed,
                        l10n.labelCompensatoryLeaveHoursValue(
                          CompensatoryLeaveBank.formatHours(_usedMinutes / 60.0),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _openConvert,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      l10n.btnConvertOvertimeToCompensatory,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(0, 20, 0, 8),
                  child: Text(
                    l10n.labelCompensatoryConvertRecords,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF585E6A),
                    ),
                  ),
                ),
                if (_converts.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      l10n.emptyCompensatoryConvertRecords,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 14, color: Color(0xFF999999)),
                    ),
                  )
                else
                  _buildCard(
                    child: Column(
                      children: [
                        for (var i = 0; i < _converts.length; i++) ...[
                          if (i > 0) _thinDivider(),
                          InkWell(
                            onLongPress: () => _deleteConvert(_converts[i]),
                            child: _summaryRow(
                              l10n.labelCompensatoryConvertFromDate(
                                _formatDate(_converts[i].overtimeDate),
                              ),
                              l10n.labelCompensatoryLeaveHoursValue(
                                CompensatoryLeaveBank.formatHours(
                                  _converts[i].minutes / 60.0,
                                ),
                              ),
                              labelColor: const Color(0xFF333333),
                              labelWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(0, 20, 0, 8),
                  child: Text(
                    l10n.labelCompensatoryUseRecords,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF585E6A),
                    ),
                  ),
                ),
                if (_uses.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      l10n.emptyCompensatoryUseRecords,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 14, color: Color(0xFF999999)),
                    ),
                  )
                else
                  _buildCard(
                    child: Column(
                      children: [
                        for (var i = 0; i < _uses.length; i++) ...[
                          if (i > 0) _thinDivider(),
                          _summaryRow(
                            _formatDate(_uses[i].date),
                            l10n.labelCompensatoryLeaveHoursValue(
                              CompensatoryLeaveBank.formatHours(
                                (_uses[i].leaveDuration ?? 0) / 60.0,
                              ),
                            ),
                            labelColor: const Color(0xFF333333),
                            labelWeight: FontWeight.w500,
                          ),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            offset: Offset(0, 2),
            blurRadius: 6,
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }

  Widget _thinDivider() => const Divider(
        height: 1,
        thickness: 0.5,
        indent: 16,
        endIndent: 16,
        color: Color(0xFFE5E7EB),
      );

  Widget _summaryRow(
    String label,
    String value, {
    Color? valueColor,
    Color labelColor = const Color(0xFF585E6A),
    FontWeight labelWeight = FontWeight.w400,
  }) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _rowMinHeight),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: labelWeight,
                  color: labelColor,
                ),
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: valueColor ?? const Color(0xFF333333),
              ),
            ),
            const SizedBox(width: _trailingSlot),
          ],
        ),
      ),
    );
  }
}
