import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import '../models/work_record.dart';
import '../utils/constants.dart';
import '../utils/work_system_constants.dart';
import '../utils/work_day_type_constants.dart';
import '../region/region_factory.dart';
import '../utils/number_format_helper.dart';
import '../utils/app_colors.dart';
import '../utils/app_text.dart';
import '../utils/app_theme.dart';
import '../utils/salary_config.dart';
import '../utils/leave_deduction_config.dart';
import '../utils/add_work_dialog_utils.dart';
import 'ui/animated_list_item.dart';
import 'ui/app_surface_card.dart';

class WorkRecordList extends StatelessWidget {
  final List<WorkRecord> records;
  final DateTime selectedDate;
  final Function(WorkRecord) onDelete;
  final Function(WorkRecord) onEdit;

  const WorkRecordList({
    super.key,
    required this.records,
    required this.selectedDate,
    required this.onDelete,
    required this.onEdit,
  });

  String _formatAmount(double value) => NumberFormatHelper.formatAmount(value);

  String _formatClockTime(TimeOfDay time) =>
      '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

  String? _formatWorkTimeRange(WorkRecord record) {
    if (AddWorkDialogUtils.hasMeaningfulClockTimes(
      record.startTime,
      record.endTime,
    )) {
      return '${_formatClockTime(record.startTime)}～${_formatClockTime(record.endTime)}';
    }
    final shift = record.shiftText?.trim();
    if (shift != null && shift.isNotEmpty) {
      return shift;
    }
    return null;
  }

  String _formatDisplayDate(BuildContext context, DateTime date) {
    return AddWorkDialogUtils.formatMonthDayWeekday(context, date);
  }

  @override
  Widget build(BuildContext context) {
    if (records.isEmpty) {
      return _buildEmptyView(context);
    }

    return ListView.builder(
      // 关键修复点：
      shrinkWrap: true, // 使列表高度根据内容自适应
      physics: const NeverScrollableScrollPhysics(), // 禁用内部滚动，由外层 ListView 统一处理
      padding: EdgeInsets.zero, // 移除内部默认边距，由外层统一控制
      itemCount: records.length,
      itemBuilder: (context, index) {
        final record = records[index];
        return AnimatedListItem(
          index: index,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Slidable(
              key: ValueKey(record.id),
              endActionPane: ActionPane(
                motion: const ScrollMotion(),
                extentRatio: 0.5,
                children: [
                  SlidableAction(
                    onPressed: (_) => onEdit(record),
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    icon: Icons.edit,
                    label: AppLocalizations.of(context)!.actionEdit,
                    borderRadius: const BorderRadius.horizontal(
                      left: Radius.circular(12),
                    ),
                  ),
                  SlidableAction(
                    onPressed: (_) => onDelete(record),
                    backgroundColor: const Color(0xFFFF5252),
                    foregroundColor: Colors.white,
                    icon: Icons.delete,
                    label: AppLocalizations.of(context)!.actionDelete,
                    borderRadius: const BorderRadius.horizontal(
                      right: Radius.circular(12),
                    ),
                  ),
                ],
              ),
              child: _buildRecordItem(context, record),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyView(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(height: 20),
        Text(
          _formatDisplayDate(context, selectedDate),
          style: TextStyle(color: Colors.grey[600], fontSize: 16),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.circle, size: 8, color: Colors.grey[400]),
            const SizedBox(width: 8),
            Text(
              AppLocalizations.of(context)!.msgNoDataToday,
              style: TextStyle(color: Colors.grey[400]),
            ),
          ],
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildRecordItem(BuildContext context, WorkRecord record) {
    final bool isOvertimeOnly =
        record.systemType == WorkSystemConstants.monthlySalaryOvertimeOnly;

    // 获取日期信息
    final recordDate = record.date;
    final dayNumber = recordDate.day;
    final monthWeekdayText = AddWorkDialogUtils.formatRecordMonthWeekday(
      context,
      recordDate,
    );

    // 判断是否为请假记录
    final bool isLeave =
        record.leaveType != null || record.leaveDuration != null;

    // 中间：工作类型文本
    String workTypeText;
    if (isLeave) {
      // 请假类型显示
      final l10n = AppLocalizations.of(context)!;
      workTypeText = Constants.leaveTypeName(l10n, record.leaveType);
      if (workTypeText.isEmpty) workTypeText = l10n.sectionLeave;
    } else if (record.systemType == WorkSystemConstants.hourlyWage &&
        record.jobname != null &&
        record.jobname!.isNotEmpty) {
      workTypeText = record.jobname!;
    } else if (isOvertimeOnly) {
      // 加班類型顯示：平日加班 / 休息日加班 / 休假日加班 / 例假日加班
      workTypeText = RegionFactory.current.getOvertimeLabel(
        context,
        record.workDayType,
      );
    } else if (record.systemType == WorkSystemConstants.fullTimeRecord) {
      // 標準月薪制：時長左側顯示當天日期類型
      workTypeText = RegionFactory.current.getWorkDayTypeLabel(
        context,
        record.workDayType ?? WorkDayTypeConstants.normalDay,
      );
    } else if (record.systemType ==
        WorkSystemConstants.monthlyThresholdOvertime) {
      workTypeText = RegionFactory.current.getWorkDayTypeLabel(
        context,
        record.workDayType ?? WorkDayTypeConstants.normalDay,
      );
    } else {
      workTypeText = AppLocalizations.of(context)!.workSystemHourly;
    }

    // 中间：显示时长
    String durationText;
    if (isLeave) {
      // 请假时长
      final leaveMinutes = record.leaveDuration ?? 0;
      durationText =
          '${NumberFormatHelper.formatDisplayHoursFromMinutes(leaveMinutes)}h';
    } else {
      // 记加班列表显示加班时长（overtime_duration）
      final durationMinutes = isOvertimeOnly
          ? (record.overtimeDuration ?? 0).toDouble()
          : record.duration.toDouble();
      durationText =
          '${NumberFormatHelper.formatDisplayHoursFromMinutes(durationMinutes)}h';
    }

    // 右边：显示金额
    String? totalAmountText;
    if (isLeave) {
      // 请假扣减金额：优先使用数据库中存储的值（正数），显示为负数
      if (record.leaveDeductionAmount != null) {
        totalAmountText = '-${_formatAmount(record.leaveDeductionAmount!)}';
      } else {
        totalAmountText = null; // 将在 FutureBuilder 中计算
      }
    } else if (record.systemType == WorkSystemConstants.hourlyWage) {
      // 時薪制：正常 + 加班 + 小费
      totalAmountText = _formatAmount(record.recordedWorkIncome);
    } else if (isOvertimeOnly ||
        record.systemType == WorkSystemConstants.fullTimeRecord) {
      // 加班類型/綜合工時：加班費 + 小费
      totalAmountText = _formatAmount(record.recordedWorkIncome);
    } else if (record.systemType ==
        WorkSystemConstants.monthlyThresholdOvertime) {
      totalAmountText = null;
    }

    final timeRangeText = _formatWorkTimeRange(record);

    return AppSurfaceCard(
      onTap: () => onEdit(record),
      padding: const EdgeInsets.all(16),
      radius: AppTheme.radiusMd,
      child: Stack(
          clipBehavior: Clip.none,
          children: [
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 左侧：日期
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              dayNumber.toString().padLeft(2, '0'),
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                                height: 1.0,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              monthWeekdayText,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.normal,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Container(width: 1, color: const Color(0xFFE0E0E0)),
                    ],
                  ),
                  const SizedBox(width: 16),
                  // 右侧三列：工作类型（+时间）/ 时长 / 金额 = 2:1:2
                  Expanded(
                    flex: 2,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            workTypeText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.normal,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          if (timeRangeText != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              timeRangeText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.normal,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Center(
                      child: Text(
                        durationText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.body.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Center(
                      child: isLeave
                          ? (totalAmountText != null
                                ? Text(
                                    totalAmountText,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.primary,
                                    ),
                                  )
                                : FutureBuilder<String>(
                                    key: ValueKey(
                                      'leave_deduction_${record.id}',
                                    ),
                                    future: _calculateLeaveDeduction(record),
                                    builder: (context, snapshot) {
                                      if (snapshot.connectionState ==
                                          ConnectionState.waiting) {
                                        return const SizedBox(
                                          width: 12,
                                          height: 12,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        );
                                      }
                                      if (snapshot.hasError) {
                                        print(
                                          'Error in FutureBuilder: ${snapshot.error}',
                                        );
                                        return Text(
                                          '-${_formatAmount(0.0)}',
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.primary,
                                          ),
                                        );
                                      }
                                      final amount =
                                          snapshot.data ??
                                          '-${_formatAmount(0.0)}';
                                      return Text(
                                        amount,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.primary,
                                        ),
                                      );
                                    },
                                  ))
                          : Text(
                              totalAmountText ?? '0.0',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: AppColors.primary,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
            // 右上角编辑图标
            Positioned(
              top: -15,
              right: -15,
              child: Icon(
                Icons.edit_outlined,
                size: 18,
                color: Colors.grey[400],
              ),
            ),
          ],
        ),
    );
  }

  // 计算请假扣减金额
  Future<String> _calculateLeaveDeduction(WorkRecord record) async {
    try {
      if (record.leaveType == null || record.leaveDuration == null) {
        return _formatAmount(0.0);
      }
      if (Constants.isPaidLeaveType(record.leaveType)) {
        return _formatAmount(0.0);
      }
      if (record.leaveDeductionAmount != null) {
        return '-${_formatAmount(record.leaveDeductionAmount!)}';
      }
      final salaryConfig = await SalaryConfig.load();
      final hourlySalary = SalaryConfig.getHourlySalary(salaryConfig);
      final config = await LeaveDeductionConfig.load(record.leaveType!);
      final amountPerHour = LeaveDeductionConfig.calcAmountPerHour(
        config,
        hourlySalary,
      );
      final leaveHours = (record.leaveDuration ?? 0) / 60.0;
      return '-${_formatAmount(amountPerHour * leaveHours)}';
    } catch (e) {
      print('Error calculating leave deduction: $e');
      return _formatAmount(0.0);
    }
  }
}
