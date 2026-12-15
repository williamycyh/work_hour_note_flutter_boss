import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';

import '../../utils/app_colors.dart';
import 'ko_labels.dart';
import 'ko_overtime_rates.dart';

/// 时薪工作详情：编辑该工作自己的加班费率（内存，保存时写入 job）。
class KoJobOvertimeRatesEditor extends StatelessWidget {
  final KoOvertimeRates rates;
  final ValueChanged<KoOvertimeRates> onChanged;

  const KoJobOvertimeRatesEditor({
    super.key,
    required this.rates,
    required this.onChanged,
  });

  Future<void> _editRate(
    BuildContext context, {
    required String label,
    required double current,
    required void Function(double) apply,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController(text: current.toStringAsFixed(2));
    final result = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(label),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          autofocus: true,
          decoration: InputDecoration(suffixText: l10n.suffixMultiplier),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppLocalizations.of(context)!.btnCancel),
          ),
          TextButton(
            onPressed: () {
              final v = double.tryParse(controller.text);
              if (v != null && v >= 0) Navigator.pop(ctx, v);
            },
            child: Text(AppLocalizations.of(context)!.btnSave),
          ),
        ],
      ),
    );
    if (result != null) apply(result);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final underFive = !rates.fiveOrMoreEmployees;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: SwitchListTile(
            title: const Text(
              KoLabels.underFiveEmployeesTitle,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
            ),
            subtitle: const Text(
              KoLabels.underFiveEmployeesHint,
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            value: underFive,
            activeThumbColor: AppColors.primary,
            onChanged: (v) => onChanged(rates.applyEmployeeCountDefaults(!v)),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFE0E1FA),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, color: AppColors.primary, size: 20),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  KoLabels.rateSectionHint,
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _rateRow(
          context,
          l10n: l10n,
          label: KoLabels.rateGeneralOvertime,
          value: rates.generalOvertime,
          onApply: (v) => onChanged(rates.copyWith(generalOvertime: v)),
        ),
        const SizedBox(height: 12),
        _rateRow(
          context,
          l10n: l10n,
          label: KoLabels.rateOvertime,
          value: rates.overtimeRate,
          onApply: (v) => onChanged(rates.copyWith(overtimeRate: v)),
        ),
        const SizedBox(height: 12),
        _rateRow(
          context,
          l10n: l10n,
          label: KoLabels.rateHolidayWithin8h,
          value: rates.holidayWithin8h,
          onApply: (v) => onChanged(rates.copyWith(holidayWithin8h: v)),
        ),
        const SizedBox(height: 12),
        _rateRow(
          context,
          l10n: l10n,
          label: KoLabels.rateHolidayOver8h,
          value: rates.holidayOver8h,
          onApply: (v) => onChanged(rates.copyWith(holidayOver8h: v)),
        ),
        const SizedBox(height: 12),
        _rateRow(
          context,
          l10n: l10n,
          label: KoLabels.rateNightWork,
          value: rates.nightWork,
          onApply: (v) => onChanged(rates.copyWith(nightWork: v)),
        ),
      ],
    );
  }

  Widget _rateRow(
    BuildContext context, {
    required AppLocalizations l10n,
    required String label,
    required double value,
    required void Function(double) onApply,
  }) {
    return GestureDetector(
      onTap: () => _editRate(
        context,
        label: label,
        current: value,
        apply: onApply,
      ),
      child: Container(
        width: double.infinity,
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFE5E7EB)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontSize: 14, color: Color(0xFF585E6A)),
              ),
            ),
            Text(
              '${value.toStringAsFixed(2)} ${l10n.suffixMultiplier}',
              style: const TextStyle(fontSize: 14, color: Color(0xFF585E6A)),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right, size: 16, color: Color(0xFF9CA3AF)),
          ],
        ),
      ),
    );
  }
}
