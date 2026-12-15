import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';

import '../models/work_record.dart';
import '../region/overtime_overview_row.dart';
import '../utils/number_format_helper.dart';
import '../utils/work_system_constants.dart';
import '../utils/app_colors.dart';
import '../utils/app_text.dart';
import '../pages/statistics/cards/summary_breakdown_card.dart';

class HourlyWorkDetailView extends StatelessWidget {
  final List<WorkRecord> periodRecords;
  final Map<String, DateTime> cycleRange;
  final double totalHours;
  final double totalIncome;
  final List<OvertimeOverviewRow> overviewRows;
  final List<OvertimeOverviewRow> rateOverviewRows;

  /// 是否展示小费行（总收入仍含小费）
  final bool showTip;

  /// 工作周起始 weekday（`DateTime.monday`…`DateTime.sunday`）
  final int weekStartWeekday;

  const HourlyWorkDetailView({
    super.key,
    required this.periodRecords,
    required this.cycleRange,
    required this.totalHours,
    required this.totalIncome,
    required this.overviewRows,
    this.rateOverviewRows = const [],
    this.showTip = false,
    this.weekStartWeekday = DateTime.monday,
  });

  String _formatAmount(double value) => NumberFormatHelper.formatAmount(value);

  String _formatHours(double value) =>
      value.toStringAsFixed(value % 1 == 0 ? 0 : 1);

  /// 将分钟转换为"X.0时"格式（与首页保持一致）
  String _formatMinutesToHours(int minutes) {
    final hours = minutes / 60.0;
    return _formatHours(hours);
  }

  DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  DateTime _weekStartOf(DateTime date) {
    final d = _dateOnly(date);
    var diff = (d.weekday - weekStartWeekday) % 7;
    if (diff < 0) diff += 7;
    return d.subtract(Duration(days: diff));
  }

  String _formatWeekRange(DateTime weekStart) {
    final weekEnd = weekStart.add(const Duration(days: 6));
    return '${weekStart.month}/${weekStart.day}–${weekEnd.month}/${weekEnd.day}';
  }

  Widget _buildSummaryItem(
    String label,
    String value, {
    bool isDimmed = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 13,
            color: isDimmed ? AppColors.textTertiary : AppColors.textSecondary,
            fontWeight: FontWeight.w500,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            maxLines: 1,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: isDimmed ? AppColors.textSecondary : AppColors.amount,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWeekHeader({
    required String rangeLabel,
    required int minutes,
    required double income,
    required double tip,
    required bool showTip,
    required AppLocalizations l10n,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 8, bottom: 4),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.backgroundLight,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              rangeLabel,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${_formatMinutesToHours(minutes)}${l10n.suffixHour}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _formatAmount(income),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.amount,
                    ),
                  ),
                  if (showTip) ...[
                    const SizedBox(width: 8),
                    Text(
                      '${l10n.labelTip} ${_formatAmount(tip)}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDayRow({
    required DateTime date,
    required int minutes,
    required double income,
    required double tip,
    required bool showTip,
    required AppLocalizations l10n,
  }) {
    final dateStr = DateFormat('MM.dd').format(date);
    final weekdayNames = [
      l10n.weekdayMon,
      l10n.weekdayTue,
      l10n.weekdayWed,
      l10n.weekdayThu,
      l10n.weekdayFri,
      l10n.weekdaySat,
      l10n.weekdaySun,
    ];
    final weekdayLabel = weekdayNames[date.weekday - 1];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  '$dateStr $weekdayLabel',
                  style: AppText.listTitle.copyWith(fontSize: 16),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${_formatMinutesToHours(minutes)}${l10n.suffixHour}',
                    style: AppText.listTitle.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _formatAmount(income),
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (showTip) ...[
                        const SizedBox(width: 8),
                        Text(
                          '${l10n.labelTip} ${_formatAmount(tip)}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
        const Divider(height: 1),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // 计算总工作时长、加班时长、总收入、加班收入
    int totalWorkMinutes = 0;
    int totalOvertimeMinutes = 0;
    double totalNormalIncome = 0.0;
    double totalOvertimeIncome = 0.0;
    double totalTipIncome = 0.0;

    for (final r in periodRecords) {
      if (r.systemType != WorkSystemConstants.hourlyWage) continue;
      totalWorkMinutes += r.duration;
      totalOvertimeMinutes += r.overtimeDuration ?? 0;
      totalNormalIncome += r.normalWage ?? 0.0;
      totalOvertimeIncome += r.overtimeWage ?? 0.0;
      totalTipIncome += r.tip ?? 0.0;
    }

    final totalWorkHours = totalWorkMinutes / 60.0;
    final totalOvertimeHours = totalOvertimeMinutes / 60.0;
    final totalIncome =
        totalNormalIncome + totalOvertimeIncome + totalTipIncome;

    // 按天聚合记录
    final dayMap = <String, Map<String, dynamic>>{};

    for (final r in periodRecords) {
      if (r.systemType != WorkSystemConstants.hourlyWage) continue;
      final d = _dateOnly(r.date);
      final key = DateFormat('yyyy-MM-dd').format(d);

      dayMap.putIfAbsent(key, () {
        return {
          'date': d,
          'minutes': 0,
          'income': 0.0,
          'tip': 0.0,
        };
      });

      final entry = dayMap[key]!;
      entry['minutes'] = (entry['minutes'] as int) + r.duration;
      final tip = r.tip ?? 0.0;
      // 工资收入不含 tip；展示时开 tip 用此值，关 tip 再加 tip
      entry['income'] =
          (entry['income'] as double) + (r.recordedWorkIncome - tip);
      entry['tip'] = (entry['tip'] as double) + tip;
    }

    // 按工作周分组；周倒序，周内日期正序
    final weekMap = <DateTime, List<Map<String, dynamic>>>{};
    for (final day in dayMap.values) {
      final date = day['date'] as DateTime;
      final ws = _weekStartOf(date);
      weekMap.putIfAbsent(ws, () => []).add(day);
    }
    final weekStarts = weekMap.keys.toList()
      ..sort((a, b) => b.compareTo(a));
    for (final ws in weekStarts) {
      weekMap[ws]!.sort((a, b) =>
          (a['date'] as DateTime).compareTo(b['date'] as DateTime));
    }

    final weekSections = <Widget>[];
    for (final ws in weekStarts) {
      final daysInWeek = weekMap[ws]!;
      var weekMinutes = 0;
      var weekWageIncome = 0.0;
      var weekTip = 0.0;
      for (final day in daysInWeek) {
        weekMinutes += day['minutes'] as int;
        weekWageIncome += day['income'] as double;
        weekTip += day['tip'] as double;
      }
      weekSections.add(
        _buildWeekHeader(
          rangeLabel: _formatWeekRange(ws),
          minutes: weekMinutes,
          income: showTip ? weekWageIncome : weekWageIncome + weekTip,
          tip: weekTip,
          showTip: showTip,
          l10n: l10n,
        ),
      );
      for (final day in daysInWeek) {
        final wageIncome = day['income'] as double;
        final tip = day['tip'] as double;
        weekSections.add(
          _buildDayRow(
            date: day['date'] as DateTime,
            minutes: day['minutes'] as int,
            income: showTip ? wageIncome : wageIncome + tip,
            tip: tip,
            showTip: showTip,
            l10n: l10n,
          ),
        );
      }
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // 左：金额（总收入 / 加班收入 / Tip）；右：工时（工作时长 / 加班时长）
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSummaryItem(
                      l10n.labelTotalIncome,
                      _formatAmount(totalIncome),
                    ),
                    const SizedBox(height: 14),
                    _buildSummaryItem(
                      l10n.labelOvertimeIncome,
                      _formatAmount(totalOvertimeIncome),
                      isDimmed: true,
                    ),
                    if (showTip) ...[
                      const SizedBox(height: 14),
                      _buildSummaryItem(
                        l10n.labelTip,
                        _formatAmount(totalTipIncome),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSummaryItem(
                      l10n.labelDurationWork,
                      '${_formatHours(totalWorkHours)}${l10n.suffixHour}',
                    ),
                    const SizedBox(height: 14),
                    _buildSummaryItem(
                      l10n.labelOvertimeDuration,
                      '${_formatHours(totalOvertimeHours)}${l10n.suffixHour}',
                      isDimmed: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SummaryBreakdownCard(
          overviewRows: overviewRows,
          rateOverviewRows: rateOverviewRows,
        ),
        const SizedBox(height: 8),
        // 按周分组的每日明细
        ...weekSections,
      ],
    );
  }
}
