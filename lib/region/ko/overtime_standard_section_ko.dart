import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import '../region_factory.dart';
import '../../utils/app_colors.dart';
import 'ko_labels.dart';
import 'ko_overtime_rates.dart';

class KoOvertimeStandardSection extends StatefulWidget {
  const KoOvertimeStandardSection({super.key});

  @override
  State<KoOvertimeStandardSection> createState() =>
      _KoOvertimeStandardSectionState();
}

class _KoOvertimeStandardSectionState
    extends State<KoOvertimeStandardSection> {
  KoOvertimeRates _rates = const KoOvertimeRates();

  @override
  void initState() {
    super.initState();
    _loadRates();
  }

  Future<void> _loadRates() async {
    final rates = await KoOvertimeRates.load();
    if (mounted) setState(() => _rates = rates);
  }

  Future<void> _onUnderFiveChanged(bool underFive) async {
    await KoOvertimeRates.saveFiveOrMoreEmployees(!underFive);
    if (underFive) {
      await KoOvertimeRates.applyUnderFiveDefaults();
    } else {
      await KoOvertimeRates.applyFivePlusDefaults();
    }
    await RegionFactory.current.refreshRuntimeSettings();
    await _loadRates();
  }

  Future<void> _editRate({
    required String label,
    required double current,
    required Future<void> Function(double) onSave,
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
    if (result != null) {
      await onSave(result);
      await RegionFactory.current.refreshRuntimeSettings();
      _loadRates();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final underFive = !_rates.fiveOrMoreEmployees;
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
        const SizedBox(height: 24),
        _buildSectionTitle(KoLabels.rateSectionTitle),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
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
          onChanged: _onUnderFiveChanged,
        ),
        const SizedBox(height: 12),
        _buildEditableRow(
          l10n: l10n,
          label: KoLabels.rateGeneralOvertime,
          value: _rates.generalOvertime,
          onTap: () => _editRate(
            label: KoLabels.rateGeneralOvertime,
            current: _rates.generalOvertime,
            onSave: KoOvertimeRates.saveGeneralOvertime,
          ),
        ),
        const SizedBox(height: 12),
        _buildEditableRow(
          l10n: l10n,
          label: KoLabels.rateOvertime,
          value: _rates.overtimeRate,
          onTap: () => _editRate(
            label: KoLabels.rateOvertime,
            current: _rates.overtimeRate,
            onSave: KoOvertimeRates.saveOvertimeRate,
          ),
        ),
        const SizedBox(height: 12),
        _buildEditableRow(
          l10n: l10n,
          label: KoLabels.rateHolidayWithin8h,
          value: _rates.holidayWithin8h,
          onTap: () => _editRate(
            label: KoLabels.rateHolidayWithin8h,
            current: _rates.holidayWithin8h,
            onSave: KoOvertimeRates.saveHolidayWithin8h,
          ),
        ),
        const SizedBox(height: 12),
        _buildEditableRow(
          l10n: l10n,
          label: KoLabels.rateHolidayOver8h,
          value: _rates.holidayOver8h,
          onTap: () => _editRate(
            label: KoLabels.rateHolidayOver8h,
            current: _rates.holidayOver8h,
            onSave: KoOvertimeRates.saveHolidayOver8h,
          ),
        ),
        const SizedBox(height: 12),
        _buildEditableRow(
          l10n: l10n,
          label: KoLabels.rateNightWork,
          value: _rates.nightWork,
          onTap: () => _editRate(
            label: KoLabels.rateNightWork,
            current: _rates.nightWork,
            onSave: KoOvertimeRates.saveNightWork,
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
    required AppLocalizations l10n,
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
                style:
                    const TextStyle(fontSize: 14, color: Color(0xFF585E6A)),
              ),
            ),
            Text(
              '${value.toStringAsFixed(2)} ${l10n.suffixMultiplier}',
              style:
                  const TextStyle(fontSize: 14, color: Color(0xFF585E6A)),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right,
                size: 16, color: Color(0xFF9CA3AF)),
          ],
        ),
      ),
    );
  }
}
