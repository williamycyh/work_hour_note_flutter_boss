import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';

import '../../utils/app_colors.dart';
import '../../widgets/app_pick_helpers.dart';
import '../night_premium_config.dart';
import 'id_labels.dart';
import 'id_overtime_rates.dart';

/// 印尼加班倍率编辑区（PP 35/2021 默认 + 可改；含可选夜班）。
class IdOvertimeRatesSection extends StatelessWidget {
  const IdOvertimeRatesSection({
    super.key,
    required this.rates,
    required this.onChanged,
  });

  final IdOvertimeRates rates;
  final ValueChanged<IdOvertimeRates> onChanged;

  Future<void> _editRate(
    BuildContext context, {
    required String label,
    required double current,
    required void Function(double) apply,
    String? hintText,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController(
      text: IdOvertimeRates.displayToken(current),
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
            suffixText: IdLabels.rateMultiplierUnit,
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

  Future<void> _editClock(
    BuildContext context, {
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
                  IdLabels.rateSectionHint,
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
        const Text(
          IdLabels.rateSectionTitle,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Color(0xFF333333),
          ),
        ),
        const SizedBox(height: 16),
        _sectionTitle(
          IdLabels.rateWeekdayTitle,
          subtitle: IdLabels.rateWeekdaySubtitle,
        ),
        _hintBox(IdLabels.rateWeekdayHint),
        const SizedBox(height: 12),
        _editableRow(
          context,
          label: IdLabels.rateWeekdayFirst,
          value: rates.weekdayFirstHour,
          onApply: (v) => onChanged(rates.copyWith(weekdayFirstHour: v)),
        ),
        const SizedBox(height: 10),
        _editableRow(
          context,
          label: IdLabels.rateWeekdayAfter,
          value: rates.weekdayAfterFirst,
          onApply: (v) => onChanged(rates.copyWith(weekdayAfterFirst: v)),
        ),
        const SizedBox(height: 20),
        _sectionTitle(
          IdLabels.rateRestTitle,
          subtitle: IdLabels.rateRestSubtitle,
        ),
        const SizedBox(height: 12),
        _editableRow(
          context,
          label: IdLabels.rateWithinN,
          value: rates.restWithinN,
          onApply: (v) => onChanged(rates.copyWith(restWithinN: v)),
        ),
        const SizedBox(height: 10),
        _editableRow(
          context,
          label: IdLabels.rateHourNPlus1,
          value: rates.restHourNPlus1,
          onApply: (v) => onChanged(rates.copyWith(restHourNPlus1: v)),
        ),
        const SizedBox(height: 10),
        _editableRow(
          context,
          label: IdLabels.rateAfterNPlus1,
          value: rates.restAfterNPlus1,
          onApply: (v) => onChanged(rates.copyWith(restAfterNPlus1: v)),
        ),
        const SizedBox(height: 20),
        _sectionTitle(
          IdLabels.rateHolidayTitle,
          subtitle: IdLabels.rateHolidaySubtitle,
        ),
        const SizedBox(height: 12),
        _editableRow(
          context,
          label: IdLabels.rateWithinN,
          value: rates.holidayWithinN,
          onApply: (v) => onChanged(rates.copyWith(holidayWithinN: v)),
        ),
        const SizedBox(height: 10),
        _editableRow(
          context,
          label: IdLabels.rateHourNPlus1,
          value: rates.holidayHourNPlus1,
          onApply: (v) => onChanged(rates.copyWith(holidayHourNPlus1: v)),
        ),
        const SizedBox(height: 10),
        _editableRow(
          context,
          label: IdLabels.rateAfterNPlus1,
          value: rates.holidayAfterNPlus1,
          onApply: (v) => onChanged(rates.copyWith(holidayAfterNPlus1: v)),
        ),
        const SizedBox(height: 20),
        _sectionTitle(IdLabels.nightPremiumSectionTitle),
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
                  IdLabels.nightPremiumEnable,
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
                onChanged: (enabled) {
                  var next = night.copyWith(enabled: enabled);
                  // 首次打开且倍率未设时落到法定默认 +50%。
                  if (enabled && next.rate <= 0) {
                    next = next.copyWith(rate: 0.5);
                  }
                  onChanged(rates.copyWith(night: next));
                },
              ),
            ],
          ),
          if (night.enabled) ...[
            const SizedBox(height: 8),
            _editableRow(
              context,
              label: IdLabels.nightRateLabel,
              value: night.rate,
              hintText: IdLabels.nightRateHint,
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
                IdLabels.nightRuleHint,
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF6B7280),
                  height: 1.4,
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              IdLabels.nightWindowTitle,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xFF374151),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              IdLabels.nightWindowHint,
              style: TextStyle(
                fontSize: 13,
                color: Color(0xFF6B7280),
                height: 1.45,
              ),
            ),
            const SizedBox(height: 10),
            _clockRow(
              context,
              label: IdLabels.nightStart,
              minutes: night.startMinutes,
              onApply: (v) => onChanged(
                rates.copyWith(night: night.copyWith(startMinutes: v)),
              ),
            ),
            const SizedBox(height: 8),
            _clockRow(
              context,
              label: IdLabels.nightEnd,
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

  Widget _clockRow(
    BuildContext context, {
    required String label,
    required int minutes,
    required void Function(int) onApply,
  }) {
    return InkWell(
      onTap: () => _editClock(
        context,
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

  Widget _hintBox(String text, {String? footer}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            text,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF6B7280),
              height: 1.45,
            ),
          ),
          if (footer != null) ...[
            const SizedBox(height: 10),
            Text(
              footer,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Color(0xFF374151),
                height: 1.45,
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
              '${IdOvertimeRates.displayToken(value)} ${IdLabels.rateMultiplierUnit}',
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
