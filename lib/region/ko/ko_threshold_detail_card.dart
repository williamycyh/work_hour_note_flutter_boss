import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';

import '../overtime_overview_row.dart';
import '../../utils/app_colors.dart';
import '../../utils/number_format_helper.dart';
import 'ko_monthly_threshold_cycle_stats.dart';

class KoThresholdDetailCard extends StatelessWidget {
  final KoMonthlyThresholdCycleStats stats;
  final List<OvertimeOverviewRow> overviewRows;

  const KoThresholdDetailCard({
    super.key,
    required this.stats,
    required this.overviewRows,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _buildHoursCell(l10n.labelStandardHours, stats.monthlyStandardHours),
              _buildHoursCell(l10n.labelActualHours, stats.totalWorkHours),
              _buildHoursCell(
                l10n.labelMonthlyQuotaExcess,
                stats.overtimeHours,
                isAccent: true,
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildProgressBar(),
          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 12),
          Text(
            l10n.labelThresholdPremiumBreakdown,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Color(0xFF333333),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.hintThresholdPremiumNote,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey.shade600,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 12),
          if (overviewRows.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text(
                  l10n.labelNoThresholdPremiumData,
                  style: const TextStyle(color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
              ),
            )
          else ...[
            _buildTierHeader(l10n),
            const SizedBox(height: 8),
            ...overviewRows.map(_buildTierRow),
            const Divider(height: 24),
            _buildTotalRow(l10n),
          ],
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    final standard = stats.monthlyStandardHours;
    final actual = stats.totalWorkHours;
    if (standard <= 0 && actual <= 0) return const SizedBox.shrink();

    final maxVal = actual > standard ? actual : standard;
    final actualFrac = (actual / maxVal).clamp(0.0, 1.0);
    final standardFrac = (standard / maxVal).clamp(0.0, 1.0);
    final isOvertime = actual > standard;

    return LayoutBuilder(builder: (context, constraints) {
      final w = constraints.maxWidth;
      return Stack(
        children: [
          Container(
            height: 8,
            width: w,
            decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          Container(
            height: 8,
            width: w * actualFrac,
            decoration: BoxDecoration(
              color: isOvertime
                  ? AppColors.primary
                  : AppColors.primary.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          if (standard > 0)
            Positioned(
              left: w * standardFrac - 1,
              child: Container(width: 2, height: 8, color: Colors.white),
            ),
        ],
      );
    });
  }

  Widget _buildTierHeader(AppLocalizations l10n) {
    const style = TextStyle(fontSize: 12, color: Colors.grey);
    return Row(
      children: [
        Expanded(flex: 4, child: Text(l10n.labelColumnItem, style: style)),
        Expanded(
            flex: 3,
            child: Text(l10n.labelColumnHours,
                style: style, textAlign: TextAlign.center)),
        Expanded(
            flex: 3,
            child: Text(l10n.labelColumnAmount,
                style: style, textAlign: TextAlign.end)),
      ],
    );
  }

  Widget _buildTierRow(OvertimeOverviewRow row) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
              flex: 4,
              child: Text(row.label,
                  style: const TextStyle(
                      fontSize: 13, color: Color(0xFF333333)))),
          Expanded(
              flex: 3,
              child: Text('${_fmtH(row.hours)}h',
                  style: const TextStyle(
                      fontSize: 13, color: Color(0xFF666666)),
                  textAlign: TextAlign.center)),
          Expanded(
              flex: 3,
              child: Text(NumberFormatHelper.formatAmount(row.income),
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF333333)),
                  textAlign: TextAlign.end)),
        ],
      ),
    );
  }

  Widget _buildTotalRow(AppLocalizations l10n) {
    return Row(
      children: [
        Expanded(
            flex: 4,
            child: Text(l10n.labelTotalIncomeSimple,
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF333333)))),
        const Expanded(flex: 3, child: SizedBox()),
        Expanded(
          flex: 3,
          child: Text(
              NumberFormatHelper.formatAmount(overviewRows.fold<double>(
                  0, (sum, row) => sum + row.income)),
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.amount),
              textAlign: TextAlign.end),
        ),
      ],
    );
  }

  Widget _buildHoursCell(String label, double hours, {bool isAccent = false}) {
    return Expanded(
      child: Column(
        children: [
          Text('${_fmtH(hours)}h',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: isAccent
                      ? AppColors.primary
                      : const Color(0xFF333333))),
          const SizedBox(height: 4),
          Text(label,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }

  BoxDecoration _cardDecoration() => BoxDecoration(
        color: AppColors.backgroundWhite,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      );

  String _fmtH(double h) =>
      h % 1 == 0 ? h.toInt().toString() : h.toStringAsFixed(1);
}
