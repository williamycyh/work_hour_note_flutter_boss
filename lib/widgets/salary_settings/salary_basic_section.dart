import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';

import '../../region/region_factory.dart';
import '../../utils/salary_config.dart';
import '../../utils/salary_history_helper.dart';
import '../../utils/number_format_helper.dart';
import 'salary_field_row.dart';
import 'salary_settings_scaffold.dart';

/// 公司名 / 月薪 / 时薪 — 各国月薪制设置页共用，字段可按需显示。
class SalaryBasicSection extends StatefulWidget {
  const SalaryBasicSection({
    super.key,
    this.showCompanyName = true,
    this.showMonthlySalary = true,
    this.showHourlySalary = true,
    this.defaultMonthlySalary = 0,
    this.monthlySalaryLabel,
    this.onMonthlySalaryChanged,
    this.onHourlySalaryChanged,
    this.hourlyAutoCalcHintBuilder,
    this.onChanged,
    this.isNewJob = false,
  });

  final bool showCompanyName;
  final bool showMonthlySalary;
  final bool showHourlySalary;

  /// 换工作页：不加载现有公司／薪资，保存时发新工作 id。
  final bool isNewJob;

  /// 未保存过月薪时的占位默认值（仅影响 hint，不写库）
  final double defaultMonthlySalary;

  /// 月薪字段标签（如日本「基礎月給」）
  final String? monthlySalaryLabel;

  /// 月薪变更回调（如台湾自动推算时薪）
  final ValueChanged<String>? onMonthlySalaryChanged;

  /// 时薪变更回调（如新加坡时薪×8 推日薪）
  final ValueChanged<String>? onHourlySalaryChanged;

  /// 基本时薪自动推算说明（由各国设置页提供，固定本国语言）
  final String? Function(double? monthlySalary)? hourlyAutoCalcHintBuilder;

  /// 任意字段变更时通知父级刷新（如确认弹窗）
  final VoidCallback? onChanged;

  @override
  SalaryBasicSectionState createState() => SalaryBasicSectionState();
}

class SalaryBasicSectionState extends State<SalaryBasicSection> {
  final TextEditingController _companyNameController = TextEditingController();
  final TextEditingController _monthlySalaryController =
      TextEditingController();
  final TextEditingController _hourlySalaryController = TextEditingController();

  String _hourlySalaryHint = '0.0';

  TextEditingController get companyNameController => _companyNameController;
  TextEditingController get monthlySalaryController => _monthlySalaryController;
  TextEditingController get hourlySalaryController => _hourlySalaryController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => load());
  }

  Future<void> load() async {
    if (widget.isNewJob) {
      if (mounted) setState(() {});
      return;
    }
    final config = await SalaryConfig.load();
    final companyName = SalaryConfig.getCompanyName(config);
    if (companyName.isNotEmpty) {
      _companyNameController.text = companyName;
    }

    final rawMonthly =
        (config[SalaryConfig.monthlySalary] ?? '').toString().trim();
    if (rawMonthly.isNotEmpty) {
      final parsed = NumberFormatHelper.parseAmountInput(rawMonthly);
      if (parsed != null && parsed > 0) {
        _monthlySalaryController.text =
            NumberFormatHelper.formatAmountDisplayField(parsed);
      }
    }

    final savedHourly = (config[SalaryConfig.hourlySalary] ?? '').toString();
    final savedHourlyVal = NumberFormatHelper.parseAmountInput(savedHourly);
    if (savedHourlyVal != null && savedHourlyVal > 0) {
      final val = NumberFormatHelper.formatAmountDisplayField(savedHourlyVal);
      _hourlySalaryController.text = val;
      _hourlySalaryHint = val;
    } else {
      _hourlySalaryHint = '0';
    }

    final parsedMonthly =
        NumberFormatHelper.parseAmountInput(_monthlySalaryController.text);
    if (widget.onMonthlySalaryChanged != null &&
        parsedMonthly != null &&
        parsedMonthly > 0 &&
        (savedHourlyVal == null || savedHourlyVal <= 0)) {
      widget.onMonthlySalaryChanged!(_monthlySalaryController.text);
    }

    if (mounted) setState(() {});
  }

  Future<bool> save({DateTime? effectiveFrom}) async {
    // 先全部校验，再写盘，避免中途失败造成 SP / 履历不一致
    if (widget.showMonthlySalary &&
        !_isValidOptionalAmount(_monthlySalaryController.text)) {
      return false;
    }
    if (widget.showHourlySalary &&
        !_isValidOptionalAmount(_hourlySalaryController.text)) {
      return false;
    }

    if (widget.showCompanyName) {
      await SalaryConfig.saveCompanyName(_companyNameController.text);
    }
    if (widget.showMonthlySalary) {
      final ok = await SalaryConfig.saveMonthlySalary(
        _monthlySalaryController.text,
      );
      if (!ok) return false;
    }
    if (widget.showHourlySalary) {
      final ok = await SalaryConfig.saveHourlySalary(
        _hourlySalaryController.text,
      );
      if (!ok) return false;
    }
    await SalaryHistoryHelper.recordCurrentSalarySettings(
      effectiveFrom: effectiveFrom,
      asNewJob: widget.isNewJob,
    );
    return true;
  }

  bool _isValidOptionalAmount(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return true;
    return NumberFormatHelper.parseAmountInput(trimmed) != null;
  }

  /// 确认保存弹窗展示项
  List<({String label, String value})> confirmItems(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final items = <({String label, String value})>[];

    final showCompany =
        widget.showCompanyName && !BossSalarySettingsHook.hideCompanyName;
    if (showCompany && _companyNameController.text.isNotEmpty) {
      items.add((
        label: l10n.labelCompanyName,
        value: _companyNameController.text,
      ));
    }
    if (widget.showMonthlySalary) {
      final parsed =
          NumberFormatHelper.parseAmountInput(_monthlySalaryController.text);
      if (parsed != null && parsed > 0) {
        items.add((
          label: widget.monthlySalaryLabel ?? l10n.labelMonthlySalary,
          value: NumberFormatHelper.formatAmount(parsed),
        ));
      }
    }
    if (widget.showHourlySalary) {
      final parsed =
          NumberFormatHelper.parseAmountInput(_hourlySalaryController.text);
      if (parsed != null && parsed > 0) {
        items.add((
          label: l10n.labelHourlySalary,
          value: NumberFormatHelper.formatRate(parsed),
        ));
      }
    }
    return items;
  }

  void _notifyChanged(String value) {
    widget.onChanged?.call();
    widget.onMonthlySalaryChanged?.call(value);
    setState(() {});
  }

  String? _buildHourlyAutoCalcHint() {
    if (!widget.showHourlySalary || widget.hourlyAutoCalcHintBuilder == null) {
      return null;
    }
    final monthly =
        NumberFormatHelper.parseAmountInput(_monthlySalaryController.text);
    return widget.hourlyAutoCalcHintBuilder!(
      monthly != null && monthly > 0 ? monthly : null,
    );
  }

  @override
  void dispose() {
    _companyNameController.dispose();
    _monthlySalaryController.dispose();
    _hourlySalaryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currencySymbol = RegionFactory.current.currencySymbol;
    final monthlyHint = widget.defaultMonthlySalary > 0
        ? NumberFormatHelper.formatAmountDisplayField(
            widget.defaultMonthlySalary)
        : l10n.allowanceHintAmount;

    final showCompany =
        widget.showCompanyName && !BossSalarySettingsHook.hideCompanyName;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showCompany) ...[
          SalaryFieldRow(
            icon: Icons.business_outlined,
            label: l10n.labelCompanyName,
            controller: _companyNameController,
            hintText: l10n.hintCompanyName,
            onChanged: _notifyChanged,
          ),
          if (widget.showMonthlySalary || widget.showHourlySalary)
            const SizedBox(height: 24),
        ],
        if (widget.showMonthlySalary) ...[
          SalaryFieldRow(
            icon: Icons.attach_money,
            label: widget.monthlySalaryLabel ?? l10n.labelMonthlySalary,
            controller: _monthlySalaryController,
            hintText: monthlyHint,
            suffix: currencySymbol,
            onChanged: _notifyChanged,
          ),
          if (widget.showHourlySalary) const SizedBox(height: 24),
        ],
        if (widget.showHourlySalary) ...[
          SalaryFieldRow(
            icon: Icons.access_time,
            label: l10n.labelHourlySalary,
            controller: _hourlySalaryController,
            hintText: _hourlySalaryHint,
            suffix: currencySymbol,
            onChanged: (value) {
              widget.onChanged?.call();
              widget.onHourlySalaryChanged?.call(value);
              setState(() {});
            },
          ),
          if (_buildHourlyAutoCalcHint() case final hint?) ...[
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(left: 44),
              child: Text(
                hint,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF9CA3AF),
                  height: 1.45,
                ),
              ),
            ),
          ],
        ],
      ],
    );
  }
}
