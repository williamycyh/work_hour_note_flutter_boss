import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import '../region_factory.dart';
import '../../utils/app_colors.dart';
import 'jp_labels.dart';
import 'jp_overtime_rates.dart';

class JpOvertimeStandardSection extends StatefulWidget {
  const JpOvertimeStandardSection({super.key});

  @override
  State<JpOvertimeStandardSection> createState() =>
      _JpOvertimeStandardSectionState();
}

class _JpOvertimeStandardSectionState
    extends State<JpOvertimeStandardSection> {
  JpOvertimeRates _rates = const JpOvertimeRates();

  @override
  void initState() {
    super.initState();
    _loadRates();
  }

  Future<void> _loadRates() async {
    final rates = await JpOvertimeRates.load();
    if (mounted) setState(() => _rates = rates);
  }

  Future<void> _editRate({
    required String label,
    required double current,
    required Future<void> Function(double) onSave,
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
              if (v != null && v > 0) Navigator.pop(ctx, v);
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
        const SizedBox(height: 24),
        _buildSectionTitle(JpLabels.rateSectionTitle),
        _buildEditableRow(
          label: JpLabels.rateWithinStatutory,
          value: _rates.withinStatutoryDaily,
          onTap: () => _editRate(
            label: JpLabels.rateWithinStatutory,
            current: _rates.withinStatutoryDaily,
            onSave: JpOvertimeRates.saveWithinStatutoryDaily,
          ),
        ),
        const SizedBox(height: 12),
        _buildEditableRow(
          label: JpLabels.rateOvertimeUnder60h,
          value: _rates.weekdayUnder60h,
          onTap: () => _editRate(
            label: JpLabels.rateOvertimeUnder60h,
            current: _rates.weekdayUnder60h,
            onSave: JpOvertimeRates.saveWeekdayUnder60h,
          ),
        ),
        const SizedBox(height: 12),
        _buildEditableRow(
          label: JpLabels.rateOvertimeOver60h,
          value: _rates.weekdayOver60h,
          onTap: () => _editRate(
            label: JpLabels.rateOvertimeOver60h,
            current: _rates.weekdayOver60h,
            onSave: JpOvertimeRates.saveWeekdayOver60h,
          ),
        ),
        const SizedBox(height: 12),
        _buildEditableRow(
          label: JpLabels.rateMandatoryOff,
          value: _rates.legalHoliday,
          onTap: () => _editRate(
            label: JpLabels.rateMandatoryOff,
            current: _rates.legalHoliday,
            onSave: JpOvertimeRates.saveLegalHoliday,
          ),
        ),
        const SizedBox(height: 12),
        _buildEditableRow(
          label: JpLabels.rateLateNight,
          value: _rates.lateNight,
          onTap: () => _editRate(
            label: JpLabels.rateLateNight,
            current: _rates.lateNight,
            onSave: JpOvertimeRates.saveLateNight,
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
