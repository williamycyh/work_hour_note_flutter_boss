import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';

import '../utils/app_colors.dart';
import '../utils/app_text.dart';
import '../utils/salary_config.dart';
import '../utils/work_hours_helper.dart';
import '../widgets/required_hours_picker.dart';

/// 月度加班计算模式：按自然月设置所定労働時間（规定工时）
class MonthlyStandardHoursPage extends StatefulWidget {
  const MonthlyStandardHoursPage({super.key});

  @override
  State<MonthlyStandardHoursPage> createState() =>
      _MonthlyStandardHoursPageState();
}

class _MonthlyStandardHoursPageState extends State<MonthlyStandardHoursPage> {
  int _currentYear = DateTime.now().year;
  Map<int, double> _monthlyHours = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadYearData();
  }

  Future<void> _loadYearData() async {
    setState(() => _isLoading = true);
    final hours = await SalaryConfig.loadMonthlyStandardHoursForYear(_currentYear);
    if (!mounted) return;
    setState(() {
      _monthlyHours = hours;
      _isLoading = false;
    });
  }

  void _changeYear(int offset) {
    setState(() {
      _currentYear += offset;
    });
    _loadYearData();
  }

  String _getMonthName(BuildContext context, int monthIndex) {
    final l10n = AppLocalizations.of(context)!;
    switch (monthIndex) {
      case 0:
        return l10n.monthJan;
      case 1:
        return l10n.monthFeb;
      case 2:
        return l10n.monthMar;
      case 3:
        return l10n.monthApr;
      case 4:
        return l10n.monthMay;
      case 5:
        return l10n.monthJun;
      case 6:
        return l10n.monthJul;
      case 7:
        return l10n.monthAug;
      case 8:
        return l10n.monthSep;
      case 9:
        return l10n.monthOct;
      case 10:
        return l10n.monthNov;
      case 11:
        return l10n.monthDec;
      default:
        return '';
    }
  }

  void _showSetHoursDialog(int month) {
    final defaultHours = WorkHoursHelper.calculateDefaultMonthlyStandardHours(
      _currentYear,
      month,
    );
    final workDays =
        WorkHoursHelper.countWorkDaysInMonth(_currentYear, month);
    final controller = TextEditingController(
      text: formatRequiredHours(_monthlyHours[month] ?? defaultHours),
    );
    final l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.backgroundWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          '${_getMonthName(context, month - 1)} ${l10n.titleStandardHoursSetting}',
          style: AppText.pageTitle,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.hintMonthlyStandardHoursAuto(workDays),
              style: AppText.bodySecondary,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              autofocus: true,
              decoration: InputDecoration(
                suffixText: 'h',
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.btnCancel),
          ),
          TextButton(
            onPressed: () async {
              final val = double.tryParse(controller.text);
              if (val == null) return;
              await SalaryConfig.saveMonthlyStandardHoursForMonth(
                _currentYear,
                month,
                val,
              );
              if (!context.mounted) return;
              Navigator.pop(context);
              await _loadYearData();
            },
            child: Text(l10n.btnConfirm),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          l10n.labelMonthlyStandardHours,
          style: AppText.pageTitle.copyWith(color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: () => _changeYear(-1),
                  icon: const Icon(Icons.chevron_left, color: AppColors.textPrimary),
                ),
                Text(
                  '$_currentYear',
                  style: AppText.pageTitle,
                ),
                IconButton(
                  onPressed: () => _changeYear(1),
                  icon: const Icon(Icons.chevron_right, color: AppColors.textPrimary),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Text(
              l10n.hintMonthlyStandardHoursGrid,
              style: AppText.bodySecondary.copyWith(height: 1.4),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    child: GridView.builder(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        childAspectRatio: 0.85,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                      ),
                      itemCount: 12,
                      itemBuilder: (context, index) {
                        final month = index + 1;
                        final isCurrentMonth =
                            DateTime.now().year == _currentYear &&
                                DateTime.now().month == month;
                        return _buildMonthCard(month, isCurrentMonth);
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthCard(int month, bool highlight) {
    final hours = _monthlyHours[month] ??
        WorkHoursHelper.calculateDefaultMonthlyStandardHours(_currentYear, month);
    final l10n = AppLocalizations.of(context)!;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _showSetHoursDialog(month),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _getMonthName(context, month - 1),
                      style: AppText.pageTitle.copyWith(
                        color: highlight
                            ? AppColors.primary
                            : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 4),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.dividerDialog),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Text(
                        l10n.actionSet,
                        style: AppText.caption.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: highlight
                      ? AppColors.primary
                      : const Color(0xFFFBFBFB),
                ),
                child: Text(
                  '${formatRequiredHours(hours)}h',
                  textAlign: TextAlign.center,
                  style: AppText.bodySecondary.copyWith(
                    fontWeight: AppText.medium,
                    color: highlight ? Colors.white : AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
