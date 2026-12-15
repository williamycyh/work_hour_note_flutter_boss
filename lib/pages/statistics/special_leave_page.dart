import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';

import '../../models/work_record.dart';
import '../../utils/app_colors.dart';
import '../../utils/special_leave_quota.dart';

/// 特别休假（特休）管理：年度额度、已用、剩余，以及使用纪录。
class SpecialLeavePage extends StatefulWidget {
  const SpecialLeavePage({super.key});

  @override
  State<SpecialLeavePage> createState() => _SpecialLeavePageState();
}

class _SpecialLeavePageState extends State<SpecialLeavePage> {
  static const double _hPad = 16;
  static const double _rowMinHeight = 52;
  static const double _chevronSlot = 20;

  late int _year;
  bool _loading = true;
  double _quotaHours = 0;
  double _usedHours = 0;
  List<WorkRecord> _records = [];

  @override
  void initState() {
    super.initState();
    _year = DateTime.now().year;
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final summary = await SpecialLeaveQuota.summaryForYear(_year);
    final records = await SpecialLeaveQuota.loadRecordsForYear(_year);
    if (!mounted) return;
    setState(() {
      _quotaHours = summary.quotaHours;
      _usedHours = summary.usedHours;
      _records = records;
      _loading = false;
    });
  }

  String _formatDays(double hours) {
    final days = SpecialLeaveQuota.hoursToDays(hours);
    if ((days - days.roundToDouble()).abs() < 1e-6) {
      return days.round().toString();
    }
    return days.toStringAsFixed(1);
  }

  String _formatDate(DateTime date) {
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '${date.year}/$m/$d';
  }

  Future<void> _editQuota() async {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController(
      text: _formatDays(_quotaHours),
    );
    final result = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.backgroundWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(l10n.labelSpecialLeaveQuota),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
          ],
          decoration: InputDecoration(
            hintText: l10n.hintSpecialLeaveQuotaDays,
            suffixText: l10n.allowanceUnitDay,
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.btnCancel),
          ),
          TextButton(
            onPressed: () {
              final v = double.tryParse(controller.text.trim());
              if (v == null || v < 0) return;
              Navigator.pop(ctx, v);
            },
            child: Text(
              l10n.btnSave,
              style: const TextStyle(color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
    if (result == null) return;
    await SpecialLeaveQuota.setQuotaDays(_year, result);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final remaining = _quotaHours - _usedHours;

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
          l10n.leaveSpecial,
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
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildYearSwitcher(l10n),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: _hPad),
                  child: _buildCard(
                    child: Column(
                      children: [
                        InkWell(
                          onTap: _editQuota,
                          child: _summaryRow(
                            l10n.labelSpecialLeaveQuota,
                            l10n.labelSpecialLeaveDaysValue(
                              _formatDays(_quotaHours),
                            ),
                            showChevron: true,
                          ),
                        ),
                        _thinDivider(),
                        _summaryRow(
                          l10n.labelSpecialLeaveUsed,
                          l10n.labelSpecialLeaveDaysValue(
                            _formatDays(_usedHours),
                          ),
                        ),
                        _thinDivider(),
                        _summaryRow(
                          l10n.labelSpecialLeaveRemaining,
                          l10n.labelSpecialLeaveDaysValue(
                            _formatDays(remaining),
                          ),
                          valueColor: remaining < 0
                              ? const Color(0xFFE11D48)
                              : AppColors.primary,
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(_hPad, 20, _hPad, 8),
                  child: Text(
                    l10n.labelSpecialLeaveRecords,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF585E6A),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(_hPad, 0, _hPad, 24),
                    children: [
                      if (_records.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 24),
                          child: Center(
                            child: Text(
                              l10n.emptySpecialLeaveRecords,
                              style: const TextStyle(
                                fontSize: 14,
                                color: Color(0xFF999999),
                              ),
                            ),
                          ),
                        )
                      else
                        _buildCard(
                          child: Column(
                            children: [
                              for (var i = 0; i < _records.length; i++) ...[
                                if (i > 0) _thinDivider(),
                                _summaryRow(
                                  _formatDate(_records[i].date),
                                  l10n.labelSpecialLeaveDaysValue(
                                    _formatDays(
                                      (_records[i].leaveDuration ?? 0) / 60.0,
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
                ),
              ],
            ),
    );
  }

  Widget _buildYearSwitcher(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(_hPad, 12, _hPad, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: () {
              setState(() => _year -= 1);
              _load();
            },
            icon: const Icon(Icons.chevron_left, color: Color(0xFF585E6A)),
          ),
          Text(
            l10n.labelSpecialLeaveYear(_year.toString()),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Color(0xFF333333),
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: () {
              setState(() => _year += 1);
              _load();
            },
            icon: const Icon(Icons.chevron_right, color: Color(0xFF585E6A)),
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

  /// 左右文案对齐：右侧数值列固定对齐，chevron 占独立槽位不挤开数字。
  Widget _summaryRow(
    String label,
    String value, {
    Color? valueColor,
    Color labelColor = const Color(0xFF585E6A),
    FontWeight labelWeight = FontWeight.w400,
    bool showChevron = false,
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
            SizedBox(
              width: _chevronSlot,
              child: showChevron
                  ? const Icon(
                      Icons.chevron_right,
                      color: Color(0xFFD0D5DD),
                      size: 20,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
