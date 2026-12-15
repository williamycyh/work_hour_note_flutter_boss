import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';

import '../../db/pref_helper.dart';
import '../../models/work_record.dart';
import '../../pages/settings/hourly_wage_edit_page.dart';
import '../../utils/app_colors.dart';
import '../../utils/number_format_helper.dart';
import '../../utils/work_system_constants.dart';
import '../region_factory.dart';
import 'ko_weekly_holiday_allowance_calculator.dart';

/// 薪资明细中 주휴수당 项的计算明细页。
class KoWeeklyHolidayAllowanceDetailPage extends StatefulWidget {
  final String jobName;
  final String? jobId;
  final DateTime cycleStart;
  final DateTime cycleEnd;
  final List<WorkRecord> periodRecords;

  const KoWeeklyHolidayAllowanceDetailPage({
    super.key,
    required this.jobName,
    this.jobId,
    required this.cycleStart,
    required this.cycleEnd,
    required this.periodRecords,
  });

  @override
  State<KoWeeklyHolidayAllowanceDetailPage> createState() =>
      _KoWeeklyHolidayAllowanceDetailPageState();
}

class _KoWeeklyHolidayAllowanceDetailPageState
    extends State<KoWeeklyHolidayAllowanceDetailPage> {
  KoWeeklyHolidayAllowanceJobDetailResult? _detail;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    final jobs = await PrefHelper().getHourlyWageJobs();
    final hourlyRecords = widget.periodRecords
        .where((r) => r.systemType == WorkSystemConstants.hourlyWage)
        .toList();
    final detail = KoWeeklyHolidayAllowanceCalculator.calculateJobDetail(
      periodRecords: hourlyRecords,
      hourlyJobs: jobs,
      cycleStart: widget.cycleStart,
      cycleEnd: widget.cycleEnd,
      jobId: widget.jobId,
      jobName: widget.jobName,
      isHoliday: RegionFactory.current.isHoliday,
    );
    if (!mounted) return;
    setState(() {
      _detail = detail;
      _loading = false;
    });
  }

  Future<void> _openJobSettings() async {
    final prefHelper = PrefHelper();
    final jobs = await prefHelper.getHourlyWageJobs();
    final jobId = (widget.jobId ?? '').trim();
    final index = jobs.indexWhere((job) {
      if (jobId.isNotEmpty) {
        return (job['id']?.toString() ?? '') == jobId;
      }
      return (job['name'] as String?) == widget.jobName;
    });
    if (index < 0 || !mounted) return;

    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => HourlyWageEditPage(
          job: Map<String, dynamic>.from(jobs[index]),
          listIndex: index,
          existingJobCount: jobs.length,
        ),
      ),
    );
    if (result == null || !mounted) return;

    jobs[index] = result;
    await prefHelper.saveHourlyWageJobs(jobs);
    setState(() => _loading = true);
    await _loadDetail();
  }

  String _formatAmount(double value) => NumberFormatHelper.formatAmount(value);

  String _formatHourNumber(double value) =>
      value % 1 == 0 ? value.toInt().toString() : value.toStringAsFixed(1);

  String _formatHourlyWage(double value) => NumberFormatHelper.formatRate(value);

  String _formatWeekRange(DateTime weekStart, DateTime weekEnd) =>
      '${weekStart.month}/${weekStart.day}–${weekEnd.month}/${weekEnd.day}';

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionCard({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final detail = _detail;
    final allowanceName = l10n.weeklyHolidayAllowanceName;

    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          l10n.weeklyHolidayAllowanceDetailTitle(
            allowanceName,
            detail?.jobName ?? widget.jobName,
          ),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white, size: 22),
            onPressed: _openJobSettings,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : detail == null
              ? const Center(
                  child: Text(
                    '-',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.textTertiary,
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _sectionCard(
                      title: l10n.labelCalculationMethod,
                      children: [
                        _infoRow(
                          l10n.weeklyHolidayAllowanceWorkDaysLabel,
                          '${detail.config.contractedWorkDaysPerWeek}${l10n.suffixWorkDayUnit}',
                        ),
                        _infoRow(
                          l10n.weeklyHolidayAllowanceHoursLabel,
                          '${_formatHourNumber(detail.config.contractedHoursPerWeek)}${l10n.suffixHour}',
                        ),
                        _infoRow(
                          l10n.labelHourlyWage,
                          _formatHourlyWage(detail.hourlyWage),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.backgroundLight,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            l10n.weeklyHolidayAllowanceFormulaLine(
                              allowanceName,
                              _formatHourNumber(
                                  detail.config.contractedHoursPerWeek),
                              detail.config.contractedWorkDaysPerWeek,
                              _formatHourlyWage(detail.hourlyWage),
                              _formatHourNumber(detail.equivalentHoursPerDay),
                              _formatAmount(detail.perWeekAllowance),
                            ),
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF585E6A),
                              height: 1.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        _infoRow(
                          l10n.labelEligibleWeekCount,
                          '${detail.weeks.length}${l10n.suffixWeekUnit}',
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _sectionCard(
                      title: l10n.labelWeeklyBreakdown,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 3,
                                child: Text(
                                  l10n.labelWeekPeriod,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  l10n.labelAttendanceDays,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 3,
                                child: Text(
                                  allowanceName,
                                  textAlign: TextAlign.end,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        ...detail.weeks.map((week) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: Text(
                                    _formatWeekRange(
                                      week.weekStart,
                                      week.weekEnd,
                                    ),
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: Text(
                                    l10n.weeklyHolidayAllowanceAttendanceDays(
                                      week.attendanceDays,
                                      week.requiredDays,
                                    ),
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  flex: 3,
                                  child: Text(
                                    _formatAmount(week.allowance),
                                    textAlign: TextAlign.end,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: AppColors.textPrimary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                        const Divider(height: 24),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                l10n.labelTotalAmount,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            Text(
                              _formatAmount(detail.totalIncome),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
    );
  }
}
