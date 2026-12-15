import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';

import '../../utils/app_colors.dart';
import '../../widgets/app_pick_helpers.dart';
import 'contract_l10n.dart';
import 'contract_overtime_rates.dart';
import 'contract_region_profile.dart';

/// 合约制加班费率编辑区（月薪设定 / 时薪工作详情共用）。
class ContractOvertimeRatesSection extends StatelessWidget {
  final ContractRegionProfile profile;
  final ContractOvertimeRates rates;
  final ValueChanged<ContractOvertimeRates> onChanged;

  const ContractOvertimeRatesSection({
    super.key,
    required this.profile,
    required this.rates,
    required this.onChanged,
  });

  static const _borderColor = Color(0xFFE5E7EB);
  static const _labelColor = Color(0xFF585E6A);
  static const _hintColor = Color(0xFF6B7280);

  /// 费率展示：去掉多余尾零（`1.5` 而非 `1.50`；`0` 而非 `0.00`）。
  static String formatRate(double value) {
    if (value == value.roundToDouble()) return value.toInt().toString();
    final s = value.toStringAsFixed(2);
    return s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }

  Future<void> _editRate(
    BuildContext context, {
    required String label,
    required double current,
    required String unit,
    required void Function(double) apply,
    String? hintText,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    // 未设置（0）时空框，避免默认塞「0.00」还要先删；已有值则全选方便改写。
    final controller = TextEditingController(
      text: current > 0 ? formatRate(current) : '',
    );
    if (controller.text.isNotEmpty) {
      controller.selection = TextSelection(
        baseOffset: 0,
        extentOffset: controller.text.length,
      );
    }
    final result = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(label),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          autofocus: true,
          decoration: InputDecoration(
            hintText: hintText ?? l10n.contractRateInputHint,
            suffixText: unit,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.btnCancel),
          ),
          TextButton(
            onPressed: () {
              final raw = controller.text.trim();
              if (raw.isEmpty) {
                Navigator.pop(ctx, 0.0);
                return;
              }
              final v = double.tryParse(raw);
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
    required String label,
    required int currentMinutes,
    required void Function(int) apply,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final initial = TimeOfDay(
      hour: (currentMinutes ~/ 60) % 24,
      minute: currentMinutes % 60,
    );
    final picked = await showAppTimePicker(
      context: context,
      initialTime: initial,
      helpText: label,
      cancelText: l10n.btnCancel,
      confirmText: l10n.btnSave,
    );
    if (picked != null) {
      apply(picked.hour * 60 + picked.minute);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final area = l10n.contractAreaName(profile.country);
    final unit = l10n.contractRateMultiplierUnit;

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
                  l10n.contractRateSectionHint(area),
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
        Text(
          l10n.contractRateSectionTitle,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Color(0xFF333333),
          ),
        ),
        const SizedBox(height: 12),
        _rateRow(
          context,
          label: l10n.contractRateWeekday,
          value: rates.weekdayRate,
          unit: unit,
          onApply: (v) => onChanged(rates.copyWith(weekdayRate: v)),
        ),
        const SizedBox(height: 12),
        _rateRow(
          context,
          label: l10n.contractRateRestDay,
          value: rates.restDayRate,
          unit: unit,
          onApply: (v) => onChanged(rates.copyWith(restDayRate: v)),
        ),
        const SizedBox(height: 12),
        _rateRow(
          context,
          label: l10n.contractRateHoliday,
          value: rates.holidayRate,
          unit: unit,
          onApply: (v) => onChanged(rates.copyWith(holidayRate: v)),
        ),
        const SizedBox(height: 24),
        _buildNightPremiumCard(context, l10n, unit),
      ],
    );
  }

  Widget _buildNightPremiumCard(
    BuildContext context,
    AppLocalizations l10n,
    String unit,
  ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        16,
        14,
        rates.nightPremiumEnabled ? 12 : 8,
        rates.nightPremiumEnabled ? 16 : 14,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  l10n.contractNightPremiumEnable,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF111827),
                  ),
                ),
              ),
              Switch(
                value: rates.nightPremiumEnabled,
                activeThumbColor: AppColors.primary,
                activeTrackColor: AppColors.primary.withValues(alpha: 0.5),
                onChanged: (enabled) =>
                    onChanged(rates.copyWith(nightPremiumEnabled: enabled)),
              ),
            ],
          ),
          if (rates.nightPremiumEnabled) ...[
            const SizedBox(height: 4),
            _groupedFieldBox(
              children: [
                _groupedRateRow(
                  context,
                  label: l10n.contractRateNight,
                  value: rates.nightRate,
                  unit: unit,
                  isPremium: true,
                  hintText: l10n.contractRateNightHint,
                  onApply: (v) => onChanged(rates.copyWith(nightRate: v)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _ruleHint(l10n.contractNightRule),
            const SizedBox(height: 16),
            Text(
              l10n.contractNightWindowTitle,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xFF374151),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.contractNightWindowHint,
              style: const TextStyle(
                fontSize: 13,
                color: _hintColor,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 10),
            _groupedFieldBox(
              children: [
                _groupedClockRow(
                  context,
                  label: l10n.contractNightStart,
                  minutes: rates.nightStartMinutes,
                  onApply: (v) =>
                      onChanged(rates.copyWith(nightStartMinutes: v)),
                ),
                const Divider(height: 1, thickness: 1, color: _borderColor),
                _groupedClockRow(
                  context,
                  label: l10n.contractNightEnd,
                  minutes: rates.nightEndMinutes,
                  onApply: (v) => onChanged(rates.copyWith(nightEndMinutes: v)),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _ruleHint(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.calculate_outlined, size: 16, color: _hintColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13,
                color: _hintColor,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _groupedFieldBox({required List<Widget> children}) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _borderColor),
      ),
      child: Column(children: children),
    );
  }

  Widget _rateRow(
    BuildContext context, {
    required String label,
    required double value,
    required String unit,
    required void Function(double) onApply,
  }) {
    return GestureDetector(
      onTap: () => _editRate(
        context,
        label: label,
        current: value,
        unit: unit,
        apply: onApply,
      ),
      child: Container(
        width: double.infinity,
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: _borderColor),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontSize: 14, color: _labelColor),
              ),
            ),
            Text(
              '${formatRate(value)} $unit',
              style: const TextStyle(fontSize: 14, color: _labelColor),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right, size: 16, color: Color(0xFF9CA3AF)),
          ],
        ),
      ),
    );
  }

  Widget _groupedRateRow(
    BuildContext context, {
    required String label,
    required double value,
    required String unit,
    required void Function(double) onApply,
    bool isPremium = false,
    String? hintText,
  }) {
    final display = isPremium && value > 0
        ? '+${formatRate(value)} $unit'
        : '${formatRate(value)} $unit';
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _editRate(
          context,
          label: label,
          current: value,
          unit: unit,
          hintText: hintText,
          apply: onApply,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(fontSize: 14, color: _labelColor),
                ),
              ),
              Text(
                display,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF111827),
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right, size: 16, color: Color(0xFF9CA3AF)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _groupedClockRow(
    BuildContext context, {
    required String label,
    required int minutes,
    required void Function(int) onApply,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _editClock(
          context,
          label: label,
          currentMinutes: minutes,
          apply: onApply,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(fontSize: 14, color: _labelColor),
                ),
              ),
              Text(
                ContractOvertimeRates.formatClockMinutes(minutes),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF111827),
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right, size: 16, color: Color(0xFF9CA3AF)),
            ],
          ),
        ),
      ),
    );
  }
}
