import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import '../../../models/work_record.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/number_format_helper.dart';
import '../../../region/region_factory.dart';

class BarChartCard extends StatefulWidget {
  final List<WorkRecord> periodRecords;
  final Map<String, DateTime> cycleRange;

  const BarChartCard({
    super.key,
    required this.periodRecords,
    required this.cycleRange,
  });

  @override
  State<BarChartCard> createState() => _BarChartCardState();
}

class _BarChartCardState extends State<BarChartCard> {
  int? _selectedBarIndex;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dailyStats = _generateDailyStats(l10n);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 50),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.labelOvertimeDurationDist,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 40),
          SizedBox(height: 160, child: _buildBarChart(dailyStats, l10n)),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _generateDailyStats(AppLocalizations l10n) {
    final weekdayNames = [
      l10n.weekdayMon, l10n.weekdayTue, l10n.weekdayWed,
      l10n.weekdayThu, l10n.weekdayFri, l10n.weekdaySat, l10n.weekdaySun,
    ];

    final start = widget.cycleRange['start']!;
    final end = widget.cycleRange['end']!;
    DateTime cursor = DateTime(start.year, start.month, start.day);
    final last = DateTime(end.year, end.month, end.day);

    final stats = <Map<String, dynamic>>[];
    while (cursor.isBefore(last) || cursor.isAtSameMomentAs(last)) {
      final cur = cursor;
      final dayRecords = widget.periodRecords.where((r) =>
          r.date.year == cur.year &&
          r.date.month == cur.month &&
          r.date.day == cur.day).toList();

      double totalHours = 0;
      double totalIncome = 0;
      String? mainTypeLabel;

      for (final r in dayRecords) {
        final hours = (r.overtimeDuration ?? 0).toDouble() / 60.0;
        if (hours <= 0) continue;
        totalHours += hours;
        totalIncome += r.overtimeWage ?? 0.0;
        mainTypeLabel ??= RegionFactory.current.getOvertimeLabel(context, r.workDayType);
      }

      stats.add({
        'date': cur,
        'label': DateFormat('MM/dd').format(cur),
        'hours': totalHours,
        'income': totalIncome,
        'weekday': weekdayNames[cur.weekday - 1],
        'dayType': mainTypeLabel ?? '',
      });

      cursor = cursor.add(const Duration(days: 1));
    }
    return stats;
  }

  Widget _buildBarChart(List<Map<String, dynamic>> data, AppLocalizations l10n) {
    double maxHeight = data.map((e) => e['hours'] as double).fold(0, max);
    if (maxHeight < 8) maxHeight = 8;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(data.length, (index) {
        final item = data[index];
        final hours = item['hours'] as double;
        final isSelected = _selectedBarIndex == index;

        return Expanded(
          child: GestureDetector(
            onTap: () => setState(() {
              _selectedBarIndex = isSelected ? null : index;
            }),
            behavior: HitTestBehavior.opaque,
            child: Stack(
              alignment: Alignment.bottomCenter,
              clipBehavior: Clip.none,
              children: [
                Container(height: 1, color: Colors.grey.withOpacity(0.1)),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    height: (hours / maxHeight) * 120,
                    width: double.infinity,
                    margin: const EdgeInsets.symmetric(horizontal: 0.5),
                    decoration: BoxDecoration(
                      color: hours <= 0
                          ? Colors.transparent
                          : (isSelected
                              ? AppColors.primary
                              : AppColors.primary.withOpacity(0.4)),
                      borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(2)),
                    ),
                  ),
                ),
                Positioned(
                  bottom: -38,
                  child: RotatedBox(
                    quarterTurns: 3,
                    child: Text(
                      item['label'],
                      style: TextStyle(
                        fontSize: 9,
                        color: isSelected ? AppColors.primary : AppColors.textTertiary,
                        fontWeight: isSelected ? FontWeight.w500 : FontWeight.normal,
                      ),
                    ),
                  ),
                ),
                if (isSelected && hours > 0)
                  Positioned(
                    bottom: (hours / maxHeight) * 120 + 8,
                    child: Container(
                      width: 140,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.85),
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${item['label'] as String? ?? ''} ${item['weekday'] as String? ?? ''}',
                            style: const TextStyle(
                                color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${(item['dayType'] as String? ?? l10n.overtimeTypeShort)} · ${hours.toStringAsFixed(1)}h',
                            style: const TextStyle(color: Colors.white70, fontSize: 11),
                          ),
                          const Divider(color: Colors.white24, height: 12),
                          Text(
                            l10n.displayOvertimeFee(NumberFormatHelper.formatAmount(item['income'] as double)),
                            style: const TextStyle(
                                color: Colors.orangeAccent, fontSize: 11, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      }),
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
