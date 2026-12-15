import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:intl/intl.dart';

import '../../models/salary_history.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_text.dart';
import '../../utils/number_format_helper.dart';
import '../../utils/salary_config.dart';
import '../../utils/salary_history_helper.dart';

/// 薪资履历列表：查看 / 删除写错的记录；已作废仍可见。
class SalaryHistoryPage extends StatefulWidget {
  const SalaryHistoryPage({super.key});

  @override
  State<SalaryHistoryPage> createState() => _SalaryHistoryPageState();
}

class _SalaryHistoryPageState extends State<SalaryHistoryPage> {
  List<SalaryHistory> _items = [];
  String _currentCompanyName = '';
  String _currentJobId = '';
  DateTime _currentEffectiveFrom = DateTime.now();
  double _currentMonthlySalary = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final config = await SalaryConfig.load();
    final currentJob =
        await SalaryHistoryHelper.loadCurrentMonthlyJobFromSettings();
    final items = await SalaryHistoryHelper.listForHistoryPage();
    if (!mounted) return;
    setState(() {
      _items = items;
      _currentCompanyName = currentJob.companyName;
      _currentJobId = currentJob.jobId;
      _currentEffectiveFrom = currentJob.effectiveFrom;
      _currentMonthlySalary = SalaryConfig.getMonthlySalary(config);
      _loading = false;
    });
  }

  bool _isCurrent(SalaryHistory item) {
    return SalaryHistoryHelper.isCurrentMonthlyJobEntry(
      item: item,
      currentCompanyName: _currentCompanyName,
      currentEffectiveFrom: _currentEffectiveFrom,
      currentMonthlySalary: _currentMonthlySalary,
      currentJobId: _currentJobId,
    );
  }

  bool _isVoided(SalaryHistory item) => item.isDeleted == 1;

  Future<void> _confirmDelete(SalaryHistory item) async {
    // 目前生效随设定页走，履历里不提供删除，避免 prefs 仍在、履历已空
    if (_isVoided(item) || _isCurrent(item)) return;
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.backgroundWhite,
        title: Text(l10n.dialogDeleteTitle),
        content: Text(l10n.dialogDeleteSalaryHistoryContent),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.btnCancel, style: AppText.button.copyWith(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.btnDelete, style: AppText.button.copyWith(color: Colors.red)),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await SalaryHistoryHelper.delete(item.id);
    await _load();
  }

  String _dateLabel(SalaryHistory item) {
    final d = SalaryHistory.parseEffectiveDate(item.effectiveFrom);
    if (d == null) return item.effectiveFrom;
    return DateFormat('yyyy/M/d').format(d);
  }

  String _title(AppLocalizations l10n, SalaryHistory item) {
    if (item.isHourlyJobEntry) {
      final name = (item.jobName ?? '').trim();
      if (name.isNotEmpty) return name;
      return l10n.labelHourlySalary;
    }
    final company = (item.companyName ?? '').trim();
    if (company.isNotEmpty) return company;
    return l10n.labelMonthlySalary;
  }

  String _subtitle(AppLocalizations l10n, SalaryHistory item) {
    final parts = <String>[];
    parts.add('${l10n.labelSalaryEffectiveDate} ${_dateLabel(item)}');
    if (item.isHourlyJobEntry) {
      final w = item.hourlyWage;
      if (w != null && w > 0) {
        parts.add(
          '${l10n.labelHourlySalary} ${NumberFormatHelper.formatRate(w)}',
        );
      }
    } else {
      final m = item.monthlySalary;
      if (m != null && m > 0) {
        parts.add(
          '${l10n.labelMonthlySalary} ${NumberFormatHelper.formatAmount(m)}',
        );
      }
      final h = item.hourlyWage;
      if (h != null && h > 0) {
        parts.add(
          '${l10n.labelHourlySalary} ${NumberFormatHelper.formatRate(h)}',
        );
      }
    }
    return parts.join(' · ');
  }

  Widget _statusChip(AppLocalizations l10n, SalaryHistory item) {
    final current = _isCurrent(item);
    final voided = _isVoided(item);
    if (!current && !voided) return const SizedBox.shrink();
    final label =
        current ? l10n.labelSalaryHistoryCurrent : l10n.labelSalaryHistoryVoided;
    final bg = current ? const Color(0xFFDCFCE7) : const Color(0xFFF3F4F6);
    final fg = current ? const Color(0xFF166534) : const Color(0xFF6B7280);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: AppText.caption.copyWith(fontSize: 11, color: fg),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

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
          l10n.appBarTitleSalaryHistory,
          style: AppText.pageTitle.copyWith(color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text(
                      l10n.msgSalaryHistoryEmpty,
                      textAlign: TextAlign.center,
                      style: AppText.body.copyWith(
                        fontSize: 15,
                        color: const Color(0xFF9CA3AF),
                        height: 1.5,
                      ),
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: _items.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final item = _items[index];
                    final voided = _isVoided(item);
                    final current = _isCurrent(item);
                    final canDelete = !voided && !current;
                    final titleColor =
                        voided ? const Color(0xFF9CA3AF) : const Color(0xFF111827);
                    final subtitleColor =
                        voided ? const Color(0xFFD1D5DB) : const Color(0xFF6B7280);
                    final tile = ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      title: Row(
                        children: [
                          Expanded(
                            child: Text(
                              _title(l10n, item),
                              style: AppText.listTitle.copyWith(
                                color: titleColor,
                                decoration: voided
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          _statusChip(l10n, item),
                        ],
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          _subtitle(l10n, item),
                          style: AppText.bodySecondary.copyWith(
                            color: subtitleColor,
                          ),
                        ),
                      ),
                      trailing: canDelete
                          ? IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Color(0xFF9CA3AF),
                              ),
                              onPressed: () => _confirmDelete(item),
                            )
                          : null,
                    );
                    if (!canDelete) return tile;
                    return Slidable(
                      key: ValueKey(item.id),
                      endActionPane: ActionPane(
                        motion: const DrawerMotion(),
                        extentRatio: 0.22,
                        children: [
                          SlidableAction(
                            onPressed: (_) => _confirmDelete(item),
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                            icon: Icons.delete_outline,
                            label: l10n.btnDelete,
                          ),
                        ],
                      ),
                      child: tile,
                    );
                  },
                ),
    );
  }
}
