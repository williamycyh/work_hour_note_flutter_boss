import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';

import '../../utils/app_colors.dart';
import '../region_factory.dart';
import 'tw_labels.dart';
import 'tw_overtime_rates.dart';

/// 台湾加班倍率设置。
///
/// - 无 [rates]/[onChanged]：读/写全局 SharedPreferences（月薪设定）
/// - 有 [rates]/[onChanged]：受控编辑（时薪工作自己的倍率）
class TwOvertimeStandardSection extends StatefulWidget {
  final TwOvertimeRates? rates;
  final ValueChanged<TwOvertimeRates>? onChanged;
  final String hint;

  const TwOvertimeStandardSection({
    super.key,
    this.rates,
    this.onChanged,
    this.hint = TwLabels.rateSectionHint,
  });

  bool get isControlled => rates != null && onChanged != null;

  @override
  State<TwOvertimeStandardSection> createState() =>
      _TwOvertimeStandardSectionState();
}

class _TwOvertimeStandardSectionState extends State<TwOvertimeStandardSection> {
  TwOvertimeRates _localRates = TwOvertimeRates.legalDefaults;

  TwOvertimeRates get _rates => widget.isControlled ? widget.rates! : _localRates;

  @override
  void initState() {
    super.initState();
    if (!widget.isControlled) {
      _loadRates();
    }
  }

  Future<void> _loadRates() async {
    final rates = await TwOvertimeRates.load();
    if (mounted) setState(() => _localRates = rates);
  }

  Future<void> _editRate({
    required String label,
    required double current,
    required TwOvertimeRates Function(double v) apply,
    Future<void> Function(double v)? persist,
  }) async {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    final result = await showDialog<double>(
      context: context,
      builder: (ctx) => _TwRateEditDialog(
        title: label,
        initialText: TwOvertimeRates.displayToken(current),
        cancelLabel: l10n.btnCancel,
        saveLabel: l10n.btnSave,
      ),
    );
    if (!mounted || result == null) return;

    if (widget.isControlled) {
      widget.onChanged!(apply(result));
      return;
    }

    if (persist != null) {
      await persist(result);
      await RegionFactory.current.refreshRuntimeSettings();
      if (mounted) await _loadRates();
    }
  }

  @override
  Widget build(BuildContext context) {
    final rates = _rates;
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
                  widget.hint,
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
        const SizedBox(height: 24),
        _buildSectionTitle(TwLabels.rateTypeWeekday),
        _buildEditableRow(
          label: TwLabels.rateNormalWithin2,
          value: rates.weekdayOtFirst2,
          onTap: () => _editRate(
            label: TwLabels.rateNormalWithin2,
            current: rates.weekdayOtFirst2,
            apply: (v) => rates.copyWith(weekdayOtFirst2: v),
            persist: TwOvertimeRates.saveWeekdayOtFirst2,
          ),
        ),
        const SizedBox(height: 12),
        _buildEditableRow(
          label: TwLabels.rateNormal3to4,
          value: rates.weekdayOtAfter2,
          onTap: () => _editRate(
            label: TwLabels.rateNormal3to4,
            current: rates.weekdayOtAfter2,
            apply: (v) => rates.copyWith(weekdayOtAfter2: v),
            persist: TwOvertimeRates.saveWeekdayOtAfter2,
          ),
        ),
        const SizedBox(height: 24),
        _buildSectionTitle(TwLabels.rateTypeRestDay),
        _buildEditableRow(
          label: TwLabels.rateRest1to2,
          value: rates.restDayOtFirst2,
          onTap: () => _editRate(
            label: TwLabels.rateRest1to2,
            current: rates.restDayOtFirst2,
            apply: (v) => rates.copyWith(restDayOtFirst2: v),
            persist: TwOvertimeRates.saveRestDayOtFirst2,
          ),
        ),
        const SizedBox(height: 12),
        _buildEditableRow(
          label: TwLabels.rateRest3to8,
          value: rates.restDayOt3to8,
          onTap: () => _editRate(
            label: TwLabels.rateRest3to8,
            current: rates.restDayOt3to8,
            apply: (v) => rates.copyWith(restDayOt3to8: v),
            persist: TwOvertimeRates.saveRestDayOt3to8,
          ),
        ),
        const SizedBox(height: 12),
        _buildEditableRow(
          label: TwLabels.rateRest9to12,
          value: rates.restDayOtAfter8,
          onTap: () => _editRate(
            label: TwLabels.rateRest9to12,
            current: rates.restDayOtAfter8,
            apply: (v) => rates.copyWith(restDayOtAfter8: v),
            persist: TwOvertimeRates.saveRestDayOtAfter8,
          ),
        ),
        const SizedBox(height: 24),
        _buildSectionTitle(TwLabels.rateTypeHoliday),
        _buildInfoRow(TwLabels.rateHolidayWithin8h),
        _buildEditableRow(
          label: TwLabels.rateHoliday9to10,
          value: rates.holidayOtFirst2,
          onTap: () => _editRate(
            label: TwLabels.rateHoliday9to10,
            current: rates.holidayOtFirst2,
            apply: (v) => rates.copyWith(holidayOtFirst2: v),
            persist: TwOvertimeRates.saveHolidayOtFirst2,
          ),
        ),
        const SizedBox(height: 12),
        _buildEditableRow(
          label: TwLabels.rateHoliday11to12,
          value: rates.holidayOtAfter2,
          onTap: () => _editRate(
            label: TwLabels.rateHoliday11to12,
            current: rates.holidayOtAfter2,
            apply: (v) => rates.copyWith(holidayOtAfter2: v),
            persist: TwOvertimeRates.saveHolidayOtAfter2,
          ),
        ),
        const SizedBox(height: 24),
        _buildSectionTitle(TwLabels.rateTypeStatutory),
        _buildInfoRow(TwLabels.rateStatutoryWithin8h),
        _buildEditableRow(
          label: TwLabels.rateStatutory9to10,
          value: rates.statutoryOtFirst2,
          onTap: () => _editRate(
            label: TwLabels.rateStatutory9to10,
            current: rates.statutoryOtFirst2,
            apply: (v) => rates.copyWith(statutoryOtFirst2: v),
            persist: TwOvertimeRates.saveStatutoryOtFirst2,
          ),
        ),
        const SizedBox(height: 12),
        _buildEditableRow(
          label: TwLabels.rateStatutory11to12,
          value: rates.statutoryOtAfter2,
          onTap: () => _editRate(
            label: TwLabels.rateStatutory11to12,
            current: rates.statutoryOtAfter2,
            apply: (v) => rates.copyWith(statutoryOtAfter2: v),
            persist: TwOvertimeRates.saveStatutoryOtAfter2,
          ),
        ),
        const SizedBox(height: 12),
        _buildEditableRow(
          label: TwLabels.rateHourlyStatutoryAfter8,
          value: rates.hourlyStatutoryOt,
          onTap: () => _editRate(
            label: TwLabels.rateHourlyStatutoryAfter8,
            current: rates.hourlyStatutoryOt,
            apply: (v) => rates.copyWith(hourlyStatutoryOt: v),
            persist: TwOvertimeRates.saveHourlyStatutoryOt,
          ),
        ),
        const SizedBox(height: 24),
        _buildSectionTitle(TwLabels.rateTypeEmergency),
        _buildEditableRow(
          label: TwLabels.rateEmergencyWeekday,
          value: rates.emergencyWeekdayOt,
          onTap: () => _editRate(
            label: TwLabels.rateEmergencyWeekday,
            current: rates.emergencyWeekdayOt,
            apply: (v) => rates.copyWith(emergencyWeekdayOt: v),
            persist: TwOvertimeRates.saveEmergencyWeekdayOt,
          ),
        ),
        const SizedBox(height: 12),
        _buildEditableRow(
          label: TwLabels.rateEmergencyHolidayAfter8,
          value: rates.emergencyHolidayOtAfter8,
          onTap: () => _editRate(
            label: TwLabels.rateEmergencyHolidayAfter8,
            current: rates.emergencyHolidayOtAfter8,
            apply: (v) => rates.copyWith(emergencyHolidayOtAfter8: v),
            persist: TwOvertimeRates.saveEmergencyHolidayOtAfter8,
          ),
        ),
        const SizedBox(height: 12),
        _buildEditableRow(
          label: TwLabels.rateEmergencyStatutoryAfter8,
          value: rates.emergencyStatutoryOtAfter8,
          onTap: () => _editRate(
            label: TwLabels.rateEmergencyStatutoryAfter8,
            current: rates.emergencyStatutoryOtAfter8,
            apply: (v) => rates.copyWith(emergencyStatutoryOtAfter8: v),
            persist: TwOvertimeRates.saveEmergencyStatutoryOtAfter8,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 16,
            decoration: const BoxDecoration(
              color: Color(0xFFE53935),
              borderRadius: BorderRadius.all(Radius.circular(2)),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: Color(0xFF111827),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditableRow({
    required String label,
    required double value,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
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
              '${TwOvertimeRates.displayToken(value)} ${TwLabels.rateMultiplierUnit}',
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right, size: 20, color: Color(0xFF9CA3AF)),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        width: double.infinity,
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFE5E7EB)),
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.centerLeft,
        child: Text(
          label,
          style: const TextStyle(fontSize: 14, color: Color(0xFF585E6A)),
        ),
      ),
    );
  }
}

/// 独立持有 [TextEditingController]，随弹窗 State 生命周期 dispose，避免 Overlay 卸载断言。
class _TwRateEditDialog extends StatefulWidget {
  final String title;
  final String initialText;
  final String cancelLabel;
  final String saveLabel;

  const _TwRateEditDialog({
    required this.title,
    required this.initialText,
    required this.cancelLabel,
    required this.saveLabel,
  });

  @override
  State<_TwRateEditDialog> createState() => _TwRateEditDialogState();
}

class _TwRateEditDialogState extends State<_TwRateEditDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialText);
    if (_controller.text.isNotEmpty) {
      _controller.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _controller.text.length,
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.backgroundWhite,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(
        widget.title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: Color(0xFF111827),
        ),
      ),
      content: TextField(
        controller: _controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        autofocus: true,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: Color(0xFF111827),
        ),
        decoration: InputDecoration(
          suffixText: TwLabels.rateMultiplierUnit,
          suffixStyle: const TextStyle(
            fontSize: 14,
            color: Color(0xFF585E6A),
          ),
          filled: true,
          fillColor: const Color(0xFFF8F9FB),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
          ),
        ),
        onSubmitted: (_) => _trySave(),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      actions: [
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.buttonSecondary,
                    foregroundColor: AppColors.primary,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    widget.cancelLabel,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: _trySave,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    widget.saveLabel,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _trySave() {
    final text = _controller.text.trim();
    if (text == widget.initialText.trim()) {
      Navigator.pop(context);
      return;
    }
    final v = double.tryParse(text);
    if (v != null && v >= 0) Navigator.pop(context, v);
  }
}
