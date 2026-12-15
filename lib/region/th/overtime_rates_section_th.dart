import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';

import '../../utils/app_colors.dart';
import '../../widgets/app_pick_helpers.dart';
import '../night_premium_config.dart';
import 'th_labels.dart';
import 'th_overtime_rates.dart';

/// 月薪设定：只编辑月薪算薪用的倍率。
/// 时薪工作：只编辑该工作时薪算薪用的倍率。
enum ThOvertimeRatesSectionMode {
  monthly,
  hourlyJob,
}

/// 泰国加班倍率编辑区。
class ThOvertimeRatesSection extends StatelessWidget {
  final ThOvertimeRates rates;
  final ValueChanged<ThOvertimeRates> onChanged;
  final ThOvertimeRatesSectionMode mode;

  const ThOvertimeRatesSection({
    super.key,
    required this.rates,
    required this.onChanged,
    required this.mode,
  });

  Future<void> _editRate(
    BuildContext context, {
    required String label,
    required double current,
    required void Function(double) apply,
    String? hintText,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController(
      text: ThOvertimeRates.displayToken(current),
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
            suffixText: ThLabels.rateMultiplierUnit,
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
    final hint = mode == ThOvertimeRatesSectionMode.hourlyJob
        ? ThLabels.rateSectionHintHourlyJob
        : ThLabels.rateSectionHintMonthly;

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
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.info_outline, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  hint,
                  style: const TextStyle(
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
        const Text(
          ThLabels.rateSectionTitle,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Color(0xFF333333),
          ),
        ),
        const SizedBox(height: 16),
        _sectionTitle(ThLabels.rateTypeWeekday),
        _editableRow(
          context,
          label: ThLabels.rateWeekdayAfter8Short,
          value: rates.weekdayOt,
          onApply: (v) => onChanged(rates.copyWith(weekdayOt: v)),
        ),
        const SizedBox(height: 20),
        _sectionTitle(ThLabels.rateTypeRest),
        if (mode == ThOvertimeRatesSectionMode.monthly) ...[
          _editableRow(
            context,
            label: ThLabels.rateWithin8Short,
            value: rates.monthlyRestWithin8,
            onApply: (v) => onChanged(rates.copyWith(monthlyRestWithin8: v)),
          ),
          const SizedBox(height: 10),
          _editableRow(
            context,
            label: ThLabels.rateAfter8Short,
            value: rates.monthlyRestAfter8,
            onApply: (v) => onChanged(rates.copyWith(monthlyRestAfter8: v)),
          ),
        ] else ...[
          _editableRow(
            context,
            label: ThLabels.rateWithin8Short,
            value: rates.hourlyRestWithin8,
            onApply: (v) => onChanged(rates.copyWith(hourlyRestWithin8: v)),
          ),
          const SizedBox(height: 10),
          _editableRow(
            context,
            label: ThLabels.rateAfter8Short,
            value: rates.hourlyRestAfter8,
            onApply: (v) => onChanged(rates.copyWith(hourlyRestAfter8: v)),
          ),
        ],
        const SizedBox(height: 20),
        _sectionTitle(ThLabels.rateTypeHoliday),
        if (mode == ThOvertimeRatesSectionMode.monthly) ...[
          _editableRow(
            context,
            label: ThLabels.rateWithin8Short,
            value: rates.monthlyHolidayWithin8,
            onApply: (v) => onChanged(rates.copyWith(monthlyHolidayWithin8: v)),
          ),
          const SizedBox(height: 10),
          _editableRow(
            context,
            label: ThLabels.rateAfter8Short,
            value: rates.monthlyHolidayAfter8,
            onApply: (v) => onChanged(rates.copyWith(monthlyHolidayAfter8: v)),
          ),
        ] else ...[
          _editableRow(
            context,
            label: ThLabels.rateWithin8Short,
            value: rates.hourlyHolidayWithin8,
            onApply: (v) => onChanged(rates.copyWith(hourlyHolidayWithin8: v)),
          ),
          const SizedBox(height: 10),
          _editableRow(
            context,
            label: ThLabels.rateAfter8Short,
            value: rates.hourlyHolidayAfter8,
            onApply: (v) => onChanged(rates.copyWith(hourlyHolidayAfter8: v)),
          ),
        ],
        const SizedBox(height: 20),
        _buildNightPremiumCard(context),
      ],
    );
  }

  Widget _buildNightPremiumCard(BuildContext context) {
    final night = rates.night;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        14,
        12,
        night.enabled ? 12 : 8,
        night.enabled ? 14 : 12,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8E8EE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  ThLabels.nightPremiumEnable,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF111827),
                  ),
                ),
              ),
              Switch(
                value: night.enabled,
                activeThumbColor: AppColors.primary,
                activeTrackColor: AppColors.primary.withValues(alpha: 0.5),
                onChanged: (enabled) => onChanged(
                  rates.copyWith(night: night.copyWith(enabled: enabled)),
                ),
              ),
            ],
          ),
          if (night.enabled) ...[
            const SizedBox(height: 8),
            _editableRow(
              context,
              label: ThLabels.nightRateLabel,
              value: night.rate,
              hintText: ThLabels.nightRateHint,
              onApply: (v) => onChanged(
                rates.copyWith(night: night.copyWith(rate: v)),
              ),
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                ThLabels.nightRuleHint,
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF6B7280),
                  height: 1.4,
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              ThLabels.nightWindowTitle,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xFF374151),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              ThLabels.nightWindowHint,
              style: TextStyle(
                fontSize: 13,
                color: Color(0xFF6B7280),
                height: 1.45,
              ),
            ),
            const SizedBox(height: 10),
            _clockRow(
              context,
              label: ThLabels.nightStart,
              minutes: night.startMinutes,
              onApply: (v) => onChanged(
                rates.copyWith(night: night.copyWith(startMinutes: v)),
              ),
            ),
            const SizedBox(height: 8),
            _clockRow(
              context,
              label: ThLabels.nightEnd,
              minutes: night.endMinutes,
              onApply: (v) => onChanged(
                rates.copyWith(night: night.copyWith(endMinutes: v)),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _editClock(
    BuildContext context, {
    required String label,
    required int minutes,
    required void Function(int) apply,
  }) async {
    final tod = TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
    final picked = await showAppTimePicker(
      context: context,
      initialTime: tod,
    );
    if (picked != null) {
      apply(picked.hour * 60 + picked.minute);
    }
  }

  Widget _clockRow(
    BuildContext context, {
    required String label,
    required int minutes,
    required void Function(int) onApply,
  }) {
    return InkWell(
      onTap: () => _editClock(
        context,
        label: label,
        minutes: minutes,
        apply: onApply,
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
              NightPremiumConfig.formatClockMinutes(minutes),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.schedule, size: 16, color: Color(0xFF9CA3AF)),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: AppColors.primary,
        ),
      ),
    );
  }

  Widget _editableRow(
    BuildContext context, {
    required String label,
    required double value,
    required void Function(double) onApply,
    String? hintText,
  }) {
    return InkWell(
      onTap: () => _editRate(
        context,
        label: label,
        current: value,
        apply: onApply,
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
              '${ThOvertimeRates.displayToken(value)} ${ThLabels.rateMultiplierUnit}',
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
