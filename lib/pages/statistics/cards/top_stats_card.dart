import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/app_text.dart';
import '../../../utils/number_format_helper.dart';
import '../../../region/region_factory.dart';

class TopStatsCard extends StatelessWidget {
  final double totalIncome;
  final int days;
  final double totalHours;

  const TopStatsCard({
    super.key,
    required this.totalIncome,
    required this.days,
    required this.totalHours,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currencySymbol = RegionFactory.current.currencySymbol;

    final originalLabel = l10n.labelOvertimeIncome;
    final leftParen = originalLabel.indexOf('(');
    final incomeLabel = leftParen > 0
        ? '${originalLabel.substring(0, leftParen).trimRight()} ($currencySymbol)'
        : '$originalLabel ($currencySymbol)';

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: _cardDecoration(),
      child: Row(
        children: [
          _buildCell(NumberFormatHelper.formatAmountPlain(totalIncome), incomeLabel),
          _buildCell(days.toString(), l10n.labelOvertimeDays),
          _buildCell(totalHours.toStringAsFixed(1), l10n.labelOvertimeDuration),
        ],
      ),
    );
  }

  Widget _buildCell(String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(value,
              style: AppText.amount.copyWith(fontSize: 22)),
          const SizedBox(height: 4),
          Text(label, style: AppText.caption.copyWith(fontSize: 12)),
        ],
      ),
    );
  }

  BoxDecoration _cardDecoration() => BoxDecoration(
        color: AppColors.backgroundWhite,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      );
}
