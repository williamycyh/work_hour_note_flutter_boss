import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';

import '../../utils/app_colors.dart';
import 'us_labels.dart';
import 'us_overtime_rates.dart';

/// 美国加班规则编辑区（Federal / California）。
class UsOvertimeRatesSection extends StatelessWidget {
  const UsOvertimeRatesSection({
    super.key,
    required this.rates,
    required this.onChanged,
  });

  final UsOvertimeRates rates;
  final ValueChanged<UsOvertimeRates> onChanged;

  Future<void> _editRate(
    BuildContext context, {
    required String label,
    required double current,
    required void Function(double) apply,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController(
      text: UsOvertimeRates.displayToken(current),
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
            suffixText: UsLabels.rateMultiplierUnit,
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

  Widget _rateTile(
    BuildContext context, {
    required String label,
    required double value,
    required void Function(double) apply,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label, style: const TextStyle(fontSize: 14)),
      trailing: Text(
        '${UsOvertimeRates.displayToken(value)} ${UsLabels.rateMultiplierUnit}',
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: AppColors.primary,
        ),
      ),
      onTap: () => _editRate(
        context,
        label: label,
        current: value,
        apply: apply,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isCa = rates.rule == UsOtRule.california;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          UsLabels.rateSectionTitle,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 6),
        Text(
          UsLabels.rateSectionHint,
          style: TextStyle(
            fontSize: 13,
            height: 1.4,
            color: Colors.grey.shade600,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          UsLabels.ruleTitle,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        SegmentedButton<UsOtRule>(
          segments: const [
            ButtonSegment(
              value: UsOtRule.federal,
              label: Text(UsLabels.ruleFederal),
            ),
            ButtonSegment(
              value: UsOtRule.california,
              label: Text(UsLabels.ruleCalifornia),
            ),
          ],
          selected: {rates.rule},
          onSelectionChanged: (s) {
            if (s.isEmpty) return;
            onChanged(rates.copyWith(rule: s.first));
          },
        ),
        const SizedBox(height: 12),
        Text(
          UsLabels.ruleHint(rates),
          style: TextStyle(
            fontSize: 13,
            height: 1.4,
            color: Colors.grey.shade700,
          ),
        ),
        const SizedBox(height: 8),
        _rateTile(
          context,
          label: UsLabels.rateWeeklyOt,
          value: rates.weeklyOtRate,
          apply: (v) => onChanged(rates.copyWith(weeklyOtRate: v)),
        ),
        if (isCa) ...[
          _rateTile(
            context,
            label: UsLabels.rateDailyOt,
            value: rates.dailyOtRate,
            apply: (v) => onChanged(rates.copyWith(dailyOtRate: v)),
          ),
          _rateTile(
            context,
            label: UsLabels.rateDailyDouble,
            value: rates.dailyDoubleRate,
            apply: (v) => onChanged(rates.copyWith(dailyDoubleRate: v)),
          ),
          _rateTile(
            context,
            label: UsLabels.rateSeventhOt,
            value: rates.seventhDayOtRate,
            apply: (v) => onChanged(rates.copyWith(seventhDayOtRate: v)),
          ),
          _rateTile(
            context,
            label: UsLabels.rateSeventhDouble,
            value: rates.seventhDayDoubleRate,
            apply: (v) => onChanged(rates.copyWith(seventhDayDoubleRate: v)),
          ),
        ],
        const SizedBox(height: 8),
        SegmentedButton<int>(
          segments: const [
            ButtonSegment(
              value: DateTime.sunday,
              label: Text(UsLabels.workweekSunday),
            ),
            ButtonSegment(
              value: DateTime.monday,
              label: Text(UsLabels.workweekMonday),
            ),
          ],
          selected: {rates.workweekStartWeekday},
          onSelectionChanged: (s) {
            if (s.isEmpty) return;
            onChanged(rates.copyWith(workweekStartWeekday: s.first));
          },
        ),
      ],
    );
  }
}
