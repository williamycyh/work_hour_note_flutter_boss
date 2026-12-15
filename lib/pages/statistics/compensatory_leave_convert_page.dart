import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';

import '../../models/work_record.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_text.dart';
import '../../utils/compensatory_leave_bank.dart';
import '../../utils/toast_helper.dart';

/// 从加班纪录兑换补休（按月浏览；已兑换的仍显示并标识）。
class CompensatoryLeaveConvertPage extends StatefulWidget {
  const CompensatoryLeaveConvertPage({super.key});

  @override
  State<CompensatoryLeaveConvertPage> createState() =>
      _CompensatoryLeaveConvertPageState();
}

class _CompensatoryLeaveConvertPageState
    extends State<CompensatoryLeaveConvertPage> {
  late DateTime _month; // day=1
  bool _loading = true;
  List<WorkRecord> _records = [];
  final Map<String, int> _availableMinutes = {};
  final Map<String, int> _convertedMinutes = {};

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = DateTime(now.year, now.month);
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final records = await CompensatoryLeaveBank.loadConvertibleOvertimeRecords(
      year: _month.year,
      month: _month.month,
    );
    final converted = await CompensatoryLeaveBank.convertedMinutesByOvertimeIds(
      records.map((r) => r.id),
    );
    final avail = <String, int>{};
    for (final r in records) {
      final ot = r.overtimeDuration ?? 0;
      final used = converted[r.id] ?? 0;
      final left = ot - used;
      avail[r.id] = left > 0 ? left : 0;
    }
    if (!mounted) return;
    setState(() {
      _records = records;
      _availableMinutes
        ..clear()
        ..addAll(avail);
      _convertedMinutes
        ..clear()
        ..addAll(converted);
      _loading = false;
    });
  }

  void _shiftMonth(int delta) {
    setState(() {
      _month = DateTime(_month.year, _month.month + delta);
    });
    _load();
  }

  String _formatDate(DateTime date) {
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '${date.year}/$m/$d';
  }

  Future<void> _convert(WorkRecord record) async {
    final l10n = AppLocalizations.of(context)!;
    final available = _availableMinutes[record.id] ?? 0;
    if (available <= 0) return;

    final availableHours = available / 60.0;
    final controller = TextEditingController(
      text: CompensatoryLeaveBank.formatHours(availableHours),
    );

    final hours = await showDialog<double>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.backgroundWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(l10n.titleConvertOvertimeToCompensatory),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.labelConvertibleOvertimeHours(
                CompensatoryLeaveBank.formatHours(availableHours),
              ),
              style: const TextStyle(fontSize: 14, color: Color(0xFF585E6A)),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
              ],
              decoration: InputDecoration(
                hintText: l10n.hintConvertCompensatoryHours,
              ),
              autofocus: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.btnCancel),
          ),
          TextButton(
            onPressed: () {
              final v = double.tryParse(controller.text.trim());
              if (v == null || v <= 0) return;
              Navigator.pop(ctx, v);
            },
            child: Text(
              l10n.btnConfirm,
              style: const TextStyle(color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
    if (hours == null || !mounted) return;

    if (!CompensatoryLeaveBank.isValidConvertHours(hours)) {
      ToastHelper.show(context, l10n.msgCompensatoryConvertMinHalfHour);
      return;
    }
    final minutes = (hours * 60).round();
    if (minutes > available) {
      ToastHelper.show(context, l10n.msgCompensatoryConvertExceed);
      return;
    }

    try {
      await CompensatoryLeaveBank.convertFromOvertime(
        overtimeRecord: record,
        minutes: minutes,
      );
    } catch (_) {
      if (!mounted) return;
      ToastHelper.show(context, l10n.msgCompensatoryConvertExceed);
      return;
    }
    if (!mounted) return;

    final deductPay = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.backgroundWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsets.fromLTRB(24, 28, 24, 12),
        content: Text(
          l10n.msgConfirmDeductOvertimePayAfterConvert,
          style: AppText.body.copyWith(
            color: AppColors.textPrimary,
            height: 1.45,
          ),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              l10n.btnCancel,
              style: AppText.button.copyWith(color: const Color(0xFF585E6A)),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              l10n.btnConfirm,
              style: AppText.button.copyWith(color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
    if (!mounted) return;

    if (deductPay == true) {
      await CompensatoryLeaveBank.applyPayableOvertimeWage(record);
      if (!mounted) return;
    }
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context, true),
        ),
        title: Text(
          l10n.titleConvertOvertimeToCompensatory,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: () => _shiftMonth(-1),
                  icon: const Icon(Icons.chevron_left, color: Color(0xFF585E6A)),
                ),
                Text(
                  l10n.labelCompensatoryConvertMonth(
                    _month.year.toString(),
                    _month.month.toString(),
                  ),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF333333),
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: () => _shiftMonth(1),
                  icon:
                      const Icon(Icons.chevron_right, color: Color(0xFF585E6A)),
                ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _records.isEmpty
                    ? Center(
                        child: Text(
                          l10n.emptyConvertibleOvertime,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF999999),
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        itemCount: _records.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final r = _records[index];
                          final avail = _availableMinutes[r.id] ?? 0;
                          final converted = _convertedMinutes[r.id] ?? 0;
                          final fullyConverted = avail <= 0 && converted > 0;
                          return _OvertimeConvertTile(
                            dateLabel: _formatDate(r.date),
                            subtitle: fullyConverted
                                ? l10n.labelCompensatoryLeaveHoursValue(
                                    CompensatoryLeaveBank.formatHours(
                                      converted / 60.0,
                                    ),
                                  )
                                : l10n.labelConvertibleOvertimeHours(
                                    CompensatoryLeaveBank.formatHours(
                                      avail / 60.0,
                                    ),
                                  ),
                            badgeLabel: fullyConverted
                                ? l10n.labelCompensatoryLeaveConverted
                                : null,
                            enabled: !fullyConverted,
                            onTap: () => _convert(r),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

class _OvertimeConvertTile extends StatelessWidget {
  const _OvertimeConvertTile({
    required this.dateLabel,
    required this.subtitle,
    required this.enabled,
    required this.onTap,
    this.badgeLabel,
  });

  final String dateLabel;
  final String subtitle;
  final String? badgeLabel;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final titleColor =
        enabled ? const Color(0xFF333333) : const Color(0xFF98A2B3);
    final subColor =
        enabled ? const Color(0xFF585E6A) : const Color(0xFFB0B7C3);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: enabled ? onTap : null,
        child: Container(
          constraints: const BoxConstraints(minHeight: 60),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dateLabel,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: titleColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(fontSize: 13, color: subColor),
                    ),
                  ],
                ),
              ),
              if (badgeLabel != null) ...[
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF2F4F7),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    badgeLabel!,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF667085),
                    ),
                  ),
                ),
              ] else
                const Icon(Icons.chevron_right, color: Color(0xFFD0D5DD)),
            ],
          ),
        ),
      ),
    );
  }
}
