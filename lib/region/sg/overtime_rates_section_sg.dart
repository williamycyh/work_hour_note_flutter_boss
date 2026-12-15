import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';

import '../../utils/app_colors.dart';
import 'sg_labels.dart';
import 'sg_overtime_rates.dart';

/// 新加坡加班规则编辑区（短文案；细则见 计算方法说明.md）。
class SgOvertimeRatesSection extends StatelessWidget {
  const SgOvertimeRatesSection({
    super.key,
    required this.rates,
    required this.onChanged,
  });

  final SgOvertimeRates rates;
  final ValueChanged<SgOvertimeRates> onChanged;

  Future<void> _editRate(
    BuildContext context, {
    required String label,
    required double current,
    required void Function(double) apply,
    required String unit,
    String? hintText,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController(
      text: SgOvertimeRates.displayToken(current),
    );
    controller.selection = TextSelection(
      baseOffset: 0,
      extentOffset: controller.text.length,
    );
    final result = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.backgroundWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(label),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          autofocus: true,
          decoration: InputDecoration(
            hintText: hintText,
            suffixText: unit,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.primary),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.btnCancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              final v = double.tryParse(controller.text.trim());
              if (v != null && v >= 0) Navigator.pop(ctx, v);
            },
            child: Text(l10n.btnSave),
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
        _infoBanner(SgLabels.rateSectionHint),
        const SizedBox(height: 16),
        const Text(
          SgLabels.rateSectionTitle,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Color(0xFF333333),
          ),
        ),
        const SizedBox(height: 16),
        _sectionTitle(
          SgLabels.rateWeekdayTitle,
          subtitle: SgLabels.rateWeekdaySubtitle,
        ),
        _editableRow(
          context,
          label: SgLabels.rateWeekdayOt,
          value: rates.weekdayOtRate,
          unit: SgLabels.rateMultiplierUnit,
          onApply: (v) => onChanged(rates.copyWith(weekdayOtRate: v)),
        ),
        const SizedBox(height: 20),
        _sectionTitle(
          SgLabels.rateOffTitle,
          subtitle: SgLabels.rateOffSubtitle,
        ),
        _editableRow(
          context,
          label: SgLabels.rateOffOt,
          value: rates.offDayOtRate,
          unit: SgLabels.rateMultiplierUnit,
          onApply: (v) => onChanged(rates.copyWith(offDayOtRate: v)),
        ),
        const SizedBox(height: 20),
        _sectionTitle(
          SgLabels.rateRestTitle,
          subtitle: SgLabels.rateRestSubtitle,
        ),
        _editableRow(
          context,
          label: SgLabels.rateRestUpToHalf,
          value: rates.restUpToHalfDays,
          unit: SgLabels.rateDaysUnit,
          onApply: (v) => onChanged(rates.copyWith(restUpToHalfDays: v)),
        ),
        const SizedBox(height: 10),
        _editableRow(
          context,
          label: SgLabels.rateRestMoreThanHalf,
          value: rates.restMoreThanHalfDays,
          unit: SgLabels.rateDaysUnit,
          onApply: (v) => onChanged(rates.copyWith(restMoreThanHalfDays: v)),
        ),
        const SizedBox(height: 10),
        _editableRow(
          context,
          label: SgLabels.rateRestBeyond,
          value: rates.restBeyondOtRate,
          unit: SgLabels.rateMultiplierUnit,
          onApply: (v) => onChanged(rates.copyWith(restBeyondOtRate: v)),
        ),
        const SizedBox(height: 20),
        _sectionTitle(
          SgLabels.rateHolidayTitle,
          subtitle: SgLabels.rateHolidaySubtitle,
        ),
        _editableRow(
          context,
          label: SgLabels.rateHolidayExtra,
          value: rates.holidayExtraDays,
          unit: SgLabels.rateDaysUnit,
          onApply: (v) => onChanged(rates.copyWith(holidayExtraDays: v)),
        ),
        const SizedBox(height: 10),
        _editableRow(
          context,
          label: SgLabels.rateHolidayBeyond,
          value: rates.holidayBeyondOtRate,
          unit: SgLabels.rateMultiplierUnit,
          onApply: (v) => onChanged(rates.copyWith(holidayBeyondOtRate: v)),
        ),
      ],
    );
  }

  Widget _infoBanner(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFE0E1FA),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: AppColors.primary, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, {String? subtitle}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: AppColors.primary,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF6B7280),
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _editableRow(
    BuildContext context, {
    required String label,
    required double value,
    required String unit,
    required void Function(double) onApply,
    String? hintText,
  }) {
    return InkWell(
      onTap: () => _editRate(
        context,
        label: label,
        current: value,
        apply: onApply,
        unit: unit,
        hintText: hintText,
      ),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFF7F7F9),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE8E8EE)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontSize: 14, color: Color(0xFF444444)),
              ),
            ),
            Text(
              '${SgOvertimeRates.displayToken(value)} $unit',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.edit_outlined, size: 16, color: Color(0xFF9CA3AF)),
          ],
        ),
      ),
    );
  }
}
