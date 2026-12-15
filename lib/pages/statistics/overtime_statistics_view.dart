import 'package:flutter/material.dart';
import '../../models/work_record.dart';
import '../../region/overtime_overview_row.dart';
import '../../region/region_factory.dart';
import '../../region/threshold_cycle_stats.dart';
import '../../utils/app_colors.dart';
import '../../utils/work_system_constants.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import 'cards/top_stats_card.dart';
import 'cards/bar_chart_card.dart';
import 'cards/summary_breakdown_card.dart';
import 'cards/work_hours_bar_chart_card.dart';

class OvertimeStatisticsView extends StatelessWidget {
  final int mode;
  final double totalIncome;
  final int days;
  final double totalHours;
  final List<OvertimeOverviewRow> overviewRows;
  final List<OvertimeOverviewRow> rateOverviewRows;
  final List<WorkRecord> periodRecords;
  final Map<String, DateTime> cycleRange;
  final String? overtimeCycleHint;
  final ThresholdCycleStats? thresholdStats;

  const OvertimeStatisticsView({
    super.key,
    required this.mode,
    required this.totalIncome,
    required this.days,
    required this.totalHours,
    required this.overviewRows,
    this.rateOverviewRows = const [],
    required this.periodRecords,
    required this.cycleRange,
    this.overtimeCycleHint,
    this.thresholdStats,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (overtimeCycleHint != null) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF4F5FF),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.2),
              ),
            ),
            child: Text(
              AppLocalizations.of(context)!
                  .overtimePayPeriodStatsHint(overtimeCycleHint!),
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        ..._buildCards(context),
      ],
    );
  }

  List<Widget> _buildCards(BuildContext context) {
    const gap = SizedBox(height: 16);

    if (mode == WorkSystemConstants.monthlyThresholdOvertime) {
      return [
        RegionFactory.current.buildThresholdStatisticsCard(
          context,
          stats: thresholdStats!,
          overviewRows: overviewRows,
        ),
        gap,
        WorkHoursBarChartCard(periodRecords: periodRecords, cycleRange: cycleRange),
      ];
    }

    return [
      TopStatsCard(totalIncome: totalIncome, days: days, totalHours: totalHours),
      gap,
      BarChartCard(periodRecords: periodRecords, cycleRange: cycleRange),
      gap,
      SummaryBreakdownCard(
        overviewRows: overviewRows,
        rateOverviewRows: rateOverviewRows,
      ),
    ];
  }
}
