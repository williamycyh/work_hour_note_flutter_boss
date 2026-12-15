import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';

import '../../db/database_helper.dart';
import '../../db/pref_helper.dart';
import '../../region/region_factory.dart';
import '../../utils/number_format_helper.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_text.dart';
import '../../utils/job_color_helper.dart';
import '../../utils/salary_history_helper.dart';
import '../../widgets/record_color_picker.dart';
import 'hourly_wage_edit_page.dart';

class HourlyWageListPage extends StatefulWidget {
  const HourlyWageListPage({super.key});

  @override
  State<HourlyWageListPage> createState() => _HourlyWageListPageState();
}

class _HourlyWageListPageState extends State<HourlyWageListPage> {
  final PrefHelper _prefHelper = PrefHelper();
  List<Map<String, dynamic>> _hourlyWageJobs = [];
  bool _isLoading = true;

  String _formatAmount(double value) => NumberFormatHelper.formatRate(value);

  Future<void> _pickJobColor(int index) async {
    final job = Map<String, dynamic>.from(_hourlyWageJobs[index]);
    final current = JobColorHelper.getColorForJobMap(job, index);
    final picked = await showRecordColorPickerDialog(
      context,
      currentColor: current,
    );
    if (picked == null || !mounted) return;
    setState(() {
      job['recordColor'] = picked.value;
      _hourlyWageJobs[index] = job;
    });
    await _saveHourlyWageJobs();
    await _loadHourlyWageJobs();
  }

  @override
  void initState() {
    super.initState();
    _loadHourlyWageJobs();
  }

  Future<void> _loadHourlyWageJobs() async {
    final jobs = await _prefHelper.getHourlyWageJobs();
    if (!mounted) return;
    setState(() {
      _hourlyWageJobs = jobs;
      _isLoading = false;
    });
  }

  Future<void> _saveHourlyWageJobs() async {
    await _prefHelper.saveHourlyWageJobs(_hourlyWageJobs);
  }

  Future<void> _onReorder(int oldIndex, int newIndex) async {
    if (newIndex > oldIndex) newIndex -= 1;
    if (oldIndex == newIndex) return;
    setState(() {
      final item = _hourlyWageJobs.removeAt(oldIndex);
      _hourlyWageJobs.insert(newIndex, item);
    });
    await _saveHourlyWageJobs();
  }

  Key _jobKey(Map<String, dynamic> job, int index) {
    final id = job['id']?.toString();
    if (id != null && id.isNotEmpty) return ValueKey('job_$id');
    final name = (job['name'] as String?) ?? '';
    return ValueKey('job_${index}_$name');
  }

  Future<void> _openEditPage({Map<String, dynamic>? job, int? index}) async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => HourlyWageEditPage(
          job: job,
          listIndex: index,
          existingJobCount: _hourlyWageJobs.length,
        ),
      ),
    );
    if (result == null || !mounted) return;

    final oldName = job?['name'] as String?;
    final jobId = result['id']?.toString();
    final newName = result['name'] as String? ?? '';

    setState(() {
      if (index != null) {
        _hourlyWageJobs[index] = result;
      } else {
        _hourlyWageJobs.insert(0, result);
      }
    });
    await _saveHourlyWageJobs();
    await RegionFactory.current.refreshRuntimeSettings();
    await SalaryHistoryHelper.recordHourlyJob(job: result);
    if (jobId != null && jobId.isNotEmpty) {
      // 仅给无 job_id 的历史记录补 id；不改写历史 jobname
      await DatabaseHelper.instance.syncHourlyJobIdentity(
        jobId: jobId,
        newName: newName,
        oldName: oldName,
      );
    }
    await _loadHourlyWageJobs();
  }

  void _showDeleteDialog(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.backgroundWhite,
        title: Text(AppLocalizations.of(context)!.dialogDeleteTitle),
        content: Text(AppLocalizations.of(context)!.dialogDeleteContent),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context)!.btnCancel,
                style: AppText.button.copyWith(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () async {
              _hourlyWageJobs.removeAt(index);
              await _saveHourlyWageJobs();
              await _loadHourlyWageJobs();
              if (!mounted) return;
              Navigator.pop(context);
            },
            child: Text(AppLocalizations.of(context)!.btnDelete,
                style: AppText.button.copyWith(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.work_outline, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              AppLocalizations.of(context)!.emptyHourlyWageJobs,
              textAlign: TextAlign.center,
              style: AppText.listTitle.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _openEditPage(),
              icon: const Icon(Icons.add),
              label: Text(AppLocalizations.of(context)!.btnAdd),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildJobTile(
    BuildContext context, {
    required Map<String, dynamic> job,
    required int index,
    required Key key,
  }) {
    final showDivider = index < _hourlyWageJobs.length - 1;
    return Container(
      key: key,
      color: AppColors.backgroundWhite,
      child: Column(
        children: [
          ReorderableDelayedDragStartListener(
            index: index,
            child: Slidable(
              key: ValueKey('slidable_${job['id'] ?? index}'),
              endActionPane: ActionPane(
                motion: const ScrollMotion(),
                extentRatio: 0.5,
                children: [
                  SlidableAction(
                    onPressed: (_) => _openEditPage(job: job, index: index),
                    backgroundColor: const Color(0xFF2196F3),
                    foregroundColor: Colors.white,
                    icon: Icons.edit,
                    label: AppLocalizations.of(context)!.actionEdit,
                    borderRadius: const BorderRadius.horizontal(
                        left: Radius.circular(12)),
                  ),
                  SlidableAction(
                    onPressed: (_) => _showDeleteDialog(index),
                    backgroundColor: const Color(0xFFFF5252),
                    foregroundColor: Colors.white,
                    icon: Icons.delete,
                    label: AppLocalizations.of(context)!.actionDelete,
                    borderRadius: const BorderRadius.horizontal(
                        right: Radius.circular(12)),
                  ),
                ],
              ),
              child: ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                title: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        job['name'] ?? '',
                        overflow: TextOverflow.ellipsis,
                        style: AppText.listTitle.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Builder(
                      builder: (context) {
                        final base =
                            JobColorHelper.getColorForJobMap(job, index);
                        return GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => _pickJobColor(index),
                          child: Container(
                            width: 18,
                            height: 18,
                            decoration: BoxDecoration(
                              color: base,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Builder(builder: (context) {
                      final l10n = AppLocalizations.of(context)!;
                      final dailyWage =
                          (job['dailyWage'] as num?)?.toDouble();
                      final stdHours =
                          (job['standardHoursPerDay'] as num?)?.toDouble();
                      final isDailyMode =
                          (dailyWage ?? 0) > 0 && (stdHours ?? 0) > 0;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            isDailyMode
                                ? '${l10n.labelDailyWage}：${_formatAmount(dailyWage!)}'
                                : '${l10n.labelAgreedHourlyWage}：${_formatAmount(((job['wage'] ?? 0.0) as num).toDouble())}',
                            style: AppText.body.copyWith(
                              fontSize: 15,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          if (isDailyMode)
                            Text(
                              '${l10n.labelStandardHoursPerDay}：${stdHours!.toStringAsFixed(stdHours % 1 == 0 ? 0 : 1)}${l10n.suffixHour}',
                              style: AppText.bodySecondary.copyWith(
                                color: AppColors.primary,
                              ),
                            )
                          else if ((job['overtimeBaseHourlyWage'] as double?) !=
                              null)
                            Text(
                              '${l10n.labelOvertimeBaseHourlyWage}：${_formatAmount(job['overtimeBaseHourlyWage'] as double)}',
                              style: AppText.bodySecondary.copyWith(
                                color: AppColors.primary,
                              ),
                            ),
                        ],
                      );
                    }),
                    const SizedBox(width: 4),
                    ReorderableDragStartListener(
                      index: index,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4),
                        child: Icon(
                          Icons.drag_handle,
                          color: AppColors.iconLight,
                          size: 22,
                        ),
                      ),
                    ),
                  ],
                ),
                onTap: () => _openEditPage(job: job, index: index),
              ),
            ),
          ),
          if (showDivider)
            const Divider(
              height: 1,
              thickness: 1,
              indent: 16,
              color: AppColors.border,
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: AppColors.backgroundWhite,
        body: Center(child: CircularProgressIndicator()),
      );
    }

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
          AppLocalizations.of(context)!.labelJobName,
          style: AppText.pageTitle.copyWith(color: Colors.white),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Colors.white),
            onPressed: () => _openEditPage(),
            tooltip: AppLocalizations.of(context)!.btnAdd,
          ),
        ],
      ),
      body: _hourlyWageJobs.isEmpty
          ? _buildEmptyState(context)
          : Column(
              children: [
                if (_hourlyWageJobs.length > 1)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        AppLocalizations.of(context)!.hourlyJobReorderHint,
                        style: AppText.bodySecondary,
                      ),
                    ),
                  ),
                Expanded(
                  child: ReorderableListView.builder(
                    buildDefaultDragHandles: false,
                    padding: const EdgeInsets.only(bottom: 24),
                    itemCount: _hourlyWageJobs.length,
                    onReorder: _onReorder,
                    proxyDecorator: (child, index, animation) {
                      return Material(
                        elevation: 2,
                        color: AppColors.backgroundWhite,
                        child: child,
                      );
                    },
                    itemBuilder: (context, index) {
                      final job = _hourlyWageJobs[index];
                      return _buildJobTile(
                        context,
                        job: job,
                        index: index,
                        key: _jobKey(job, index),
                      );
                    },
                  ),
                ),
              ],
            ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(
          16,
          12,
          16,
          12 + MediaQuery.paddingOf(context).bottom,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton.icon(
            onPressed: () => _openEditPage(),
            icon: const Icon(Icons.add, size: 22),
            label: Text(
              AppLocalizations.of(context)!.btnAdd,
              style: AppText.button,
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
