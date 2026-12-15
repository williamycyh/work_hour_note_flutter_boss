import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';

import '../../models/work_record.dart';
import '../../utils/constants.dart';
import '../../utils/number_format_helper.dart';
import 'leave_deduction_setting_page.dart';

/// 假期扣薪明細頁面
/// 顯示某一假期類型在當前結算週期內的所有請假記錄：
/// - 日期
/// - 請假時長（小時）
/// - 扣款金額
class LeaveDeductionRecordsPage extends StatelessWidget {
  /// 假期類型：2=事假，3=病假，4=其他假
  final int leaveType;

  /// 對應週期內的請假記錄（已按 leaveType 和週期過濾）
  final List<WorkRecord> records;

  const LeaveDeductionRecordsPage({
    super.key,
    required this.leaveType,
    required this.records,
  });

  String _getLeaveTitle(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final name = Constants.leaveTypeName(l10n, leaveType);
    return name.isEmpty ? l10n.sectionLeave : name;
  }

  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$month/$day';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final title = _getLeaveTitle(context);

    // 按日期倒序排列，最近的在最上面
    final List<WorkRecord> sortedRecords = List.of(records)
      ..sort((a, b) => b.date.compareTo(a.date));

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          AppLocalizations.of(context)!.labelLeaveTypeDeductionRecords(title),
          style: const TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          // 右上角：跳轉到扣薪設定頁
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.black, size: 22),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => LeaveDeductionSettingPage(
                    leaveType: leaveType,
                  ),
                ),
              );
              if (result == true && context.mounted) {
                Navigator.pop(context, true);
              }
            },
          ),
        ],
      ),
      body: sortedRecords.isEmpty
          ? Center(
              child: Text(
                l10n.emptyTodayRecords,
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF999999),
                ),
              ),
            )
          : Column(
              children: [
                // 表頭（無背景、無分隔線）
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          AppLocalizations.of(context)!.labelDate,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF666666),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Center(
                          child: Text(
                            AppLocalizations.of(context)!.labelLeaveDuration,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF666666),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerRight,
                            child: Text(
                            AppLocalizations.of(context)!.labelLeaveDeductionAmount,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF666666),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // 明細列表
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    itemCount: sortedRecords.length,
                    separatorBuilder: (_, __) =>
                        const Divider(height: 1, thickness: 0.3),
                    itemBuilder: (context, index) {
                      final record = sortedRecords[index];
                      final dateStr = _formatDate(record.date);
                      final leaveMinutes = record.leaveDuration ?? 0;
                      final leaveHours = leaveMinutes / 60.0;
                      final amount = record.leaveDeductionAmount ?? 0.0;

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            // 日期
                            Expanded(
                              child: Text(
                                dateStr,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF333333),
                                ),
                              ),
                            ),
                            // 請假時長
                            Expanded(
                              child: Center(
                                child: Text(
                                  '${leaveHours.toStringAsFixed(1)}h',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Color(0xFF333333),
                                  ),
                                ),
                              ),
                            ),
                            // 扣減金額
                            Expanded(
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  '-${NumberFormatHelper.formatAmount(amount)}',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Color(0xFFE53935),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}

