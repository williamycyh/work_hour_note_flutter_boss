import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';

import '../../utils/app_colors.dart';
import 'jp_labels.dart';
import 'jp_overtime_rates.dart';

/// 时薪工作详情：编辑该工作自己的加班费率（内存，保存时写入 job）。
class JpJobOvertimeRatesEditor extends StatelessWidget {
  final JpOvertimeRates rates;
  final ValueChanged<JpOvertimeRates> onChanged;

  const JpJobOvertimeRatesEditor({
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
    final controller = TextEditingController(text: current.toStringAsFixed(2));
    final result = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(label),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          autofocus: true,
          decoration: InputDecoration(suffixText: JpLabels.rateMultiplierUnit),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
                  JpLabels.rateSectionHint,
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
          label: JpLabels.rateWithinStatutory,
          value: rates.withinStatutoryDaily,
          onApply: (v) => onChanged(rates.copyWith(withinStatutoryDaily: v)),
        ),
        const SizedBox(height: 12),
        _rateRow(
          context,
          label: JpLabels.rateOvertimeUnder60h,
          value: rates.weekdayUnder60h,
          onApply: (v) => onChanged(rates.copyWith(weekdayUnder60h: v)),
        ),
        const SizedBox(height: 12),
        _rateRow(
          context,
          label: JpLabels.rateOvertimeOver60h,
          value: rates.weekdayOver60h,
          onApply: (v) => onChanged(rates.copyWith(weekdayOver60h: v)),
        ),
        const SizedBox(height: 12),
        _rateRow(
          context,
          label: JpLabels.rateMandatoryOff,
          value: rates.legalHoliday,
          onApply: (v) => onChanged(rates.copyWith(legalHoliday: v)),
        ),
        const SizedBox(height: 12),
        _rateRow(
          context,
          label: JpLabels.rateLateNight,
          value: rates.lateNight,
          onApply: (v) => onChanged(rates.copyWith(lateNight: v)),
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: SwitchListTile(
            title: const Text(
              JpLabels.flexibleSpecialIndustry,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
            ),
            subtitle: const Text(
              JpLabels.flexibleSpecialIndustryHint,
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            value: rates.flexibleSpecialIndustry,
            activeThumbColor: AppColors.primary,
            onChanged: (v) =>
                onChanged(rates.copyWith(flexibleSpecialIndustry: v)),
          ),
        ),
      ],
    );
  }

  Widget _rateRow(
    BuildContext context, {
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
              '${value.toStringAsFixed(2)} ${JpLabels.rateMultiplierUnit}',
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
