import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

import '../../pages/settings/salary_history_page.dart';
import '../../region/region_factory.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_text.dart';
import '../../utils/salary_config.dart';
import '../../utils/salary_history_helper.dart';
import '../../utils/toast_helper.dart';
import 'salary_effective_date_field.dart';

/// 老板版打开个人薪资页时注入的额外 UI（避免改各国页面签名）。
class BossSalarySettingsHook {
  static Widget? leading;
  static Widget? trailing;
  static bool hideCompanyName = false;

  /// 非空时覆盖 AppBar 标题，并隐藏换工作／薪资履历。
  static String? title;
}

/// 薪资设置页通用外壳：AppBar + 滚动内容 + 生效日期 + 倍率区 + 底部保存。
class SalarySettingsScaffold extends StatefulWidget {
  const SalarySettingsScaffold({
    super.key,
    required this.isLoading,
    required this.onSave,
    required this.confirmItems,
    required this.children,
    this.rateSection,
    this.showEffectiveDate = true,
    this.isNewJob = false,
  });

  final bool isLoading;

  /// 保存；[effectiveFrom] 为用户选择的生效日（未展示选择器时为今天）。
  final Future<bool> Function(DateTime effectiveFrom) onSave;

  final List<({String label, String value})> Function(BuildContext context)
      confirmItems;
  final List<Widget> children;

  /// 加班倍率等规则区；展示在生效日期下方。
  final Widget? rateSection;

  final bool showEffectiveDate;

  /// 换工作：空白表单 + 新工作 id；隐藏「换工作」入口。
  final bool isNewJob;

  @override
  State<SalarySettingsScaffold> createState() => _SalarySettingsScaffoldState();
}

class _SalarySettingsScaffoldState extends State<SalarySettingsScaffold> {
  late DateTime _effectiveFrom;
  bool _effectiveFromReady = false;
  bool _showChangeJob = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _effectiveFrom = DateTime(now.year, now.month, now.day);
    if (widget.isNewJob) {
      _effectiveFromReady = true;
      _showChangeJob = false;
    } else {
      _loadEffectiveFrom();
      _loadChangeJobVisibility();
    }
  }

  Future<void> _loadEffectiveFrom() async {
    final saved = await SalaryConfig.loadEffectiveFrom();
    if (!mounted) return;
    setState(() {
      _effectiveFrom = saved;
      _effectiveFromReady = true;
    });
  }

  Future<void> _loadChangeJobVisibility() async {
    final show = await SalaryConfig.hasExistingMonthlyJobSetup();
    if (!mounted) return;
    setState(() => _showChangeJob = show);
  }

  Future<void> _openChangeJobPage() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.backgroundWhite,
        title: Text(l10n.dialogChangeJobTitle),
        content: Text(l10n.dialogChangeJobContent),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              l10n.btnCancel,
              style: AppText.button.copyWith(color: Colors.grey),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              l10n.btnConfirm,
              style: AppText.button.copyWith(color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            RegionFactory.current.buildSalarySettingsPage(isNewJob: true),
      ),
    );
    if (saved == true && mounted) {
      // 新工作已保存：关掉旧设定页，避免底下仍显示旧表单
      Navigator.pop(context);
    }
  }

  Future<void> _showConfirmSaveDialog(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final items = List<({String label, String value})>.from(
      widget.confirmItems(context),
    );
    if (widget.showEffectiveDate) {
      items.add((
        label: l10n.labelSalaryEffectiveDate,
        value: DateFormat('yyyy/M/d').format(_effectiveFrom),
      ));
    }

    final willVoidLaterHistory = !widget.isNewJob &&
        widget.showEffectiveDate &&
        await SalaryHistoryHelper.hasMonthlyHistoryAfter(_effectiveFrom);
    if (!context.mounted) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.backgroundWhite,
        title: Text(
          l10n.dialogConfirmSaveTitle,
          style: AppText.sectionTitle.copyWith(fontSize: 20),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ...items.map(
                (item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${item.label}${l10n.symbolColon}',
                        style: AppText.listTitle.copyWith(color: Colors.black54),
                      ),
                      Flexible(
                        child: Text(
                          item.value,
                          textAlign: TextAlign.end,
                          style: AppText.listTitle.copyWith(color: Colors.black87),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (willVoidLaterHistory) ...[
                const SizedBox(height: 12),
                Text(
                  l10n.hintVoidLaterSalaryHistory,
                  style: AppText.bodySecondary.copyWith(
                    color: const Color(0xFF6B7280),
                    height: 1.45,
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              l10n.btnCancel,
              style: AppText.button.copyWith(color: Colors.grey),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              l10n.btnConfirm,
              style: AppText.button.copyWith(color: AppColors.primary),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      final saved = await widget.onSave(_effectiveFrom);
      if (!context.mounted) return;
      if (!saved) {
        ToastHelper.showWarning(context, l10n.msgInputValidAmount);
        return;
      }
      ToastHelper.showSuccess(
        context,
        l10n.msgSaveSuccess,
        duration: const Duration(seconds: 1),
      );
      Navigator.pop(context, widget.isNewJob ? true : null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (widget.isLoading ||
        (widget.showEffectiveDate && !_effectiveFromReady)) {
      return const Scaffold(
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
          BossSalarySettingsHook.title ??
              (widget.isNewJob
                  ? l10n.appBarTitleNewJobSalarySettings
                  : l10n.appBarTitleSalarySettings),
          style: AppText.pageTitle.copyWith(color: Colors.white),
        ),
        centerTitle: true,
        actions: [
          if (BossSalarySettingsHook.title == null &&
              _showChangeJob &&
              !widget.isNewJob)
            IconButton(
              tooltip: l10n.btnChangeJob,
              icon: const Icon(Icons.swap_horiz, color: Colors.white),
              onPressed: () {
                FocusManager.instance.primaryFocus?.unfocus();
                _openChangeJobPage();
              },
            ),
          if (BossSalarySettingsHook.title == null && !widget.isNewJob)
            IconButton(
              tooltip: l10n.appBarTitleSalaryHistory,
              icon: const Icon(Icons.history, color: Colors.white),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SalaryHistoryPage()),
                );
              },
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  child: ConstrainedBox(
                    constraints:
                        BoxConstraints(minHeight: constraints.maxHeight),
                    child: GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onTap: () =>
                          FocusManager.instance.primaryFocus?.unfocus(),
                        child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (BossSalarySettingsHook.leading != null) ...[
                              BossSalarySettingsHook.leading!,
                              const SizedBox(height: 16),
                            ],
                            ...widget.children,
                            if (widget.showEffectiveDate) ...[
                              const SizedBox(height: 24),
                              SalaryEffectiveDateField(
                                value: _effectiveFrom,
                                onChanged: (d) =>
                                    setState(() => _effectiveFrom = d),
                              ),
                            ],
                            if (widget.rateSection != null) ...[
                              const SizedBox(height: 24),
                              widget.rateSection!,
                            ],
                            if (BossSalarySettingsHook.trailing != null) ...[
                              const SizedBox(height: 24),
                              BossSalarySettingsHook.trailing!,
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  FocusManager.instance.primaryFocus?.unfocus();
                  _showConfirmSaveDialog(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  l10n.btnSave,
                  style: AppText.button,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
