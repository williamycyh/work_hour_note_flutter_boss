import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';

import '../region_factory.dart';
import '../../utils/app_colors.dart';
import '../../utils/number_format_helper.dart';
import '../../utils/salary_config.dart';
import '../../utils/salary_history_helper.dart';
import '../../widgets/salary_settings/salary_field_row.dart';
import '../../widgets/salary_settings/salary_settings_scaffold.dart';
import 'ko_fixed_overtime_config.dart';
import 'ko_labels.dart';

/// 韩国专用：월급 구성（기본급 + 고정연장근로 + 기본시급）。
class KoSalaryBasicSection extends StatefulWidget {
  const KoSalaryBasicSection({
    super.key,
    this.defaultMonthlySalary = 3000000,
    this.onMonthlySalaryChanged,
    this.isNewJob = false,
  });

  final double defaultMonthlySalary;
  final void Function(String monthlyText)? onMonthlySalaryChanged;
  final bool isNewJob;

  @override
  KoSalaryBasicSectionState createState() => KoSalaryBasicSectionState();
}

class KoSalaryBasicSectionState extends State<KoSalaryBasicSection> {
  final _companyNameController = TextEditingController();
  final _monthlySalaryController = TextEditingController();
  final _fixedPayController = TextEditingController();
  final _fixedHoursController = TextEditingController();
  final _hourlySalaryController = TextEditingController();

  bool _fixedOvertimeEnabled = false;
  String _hourlySalaryHint = '0';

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
    final fixed = await KoFixedOvertimeConfig.load();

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
      _recalculateHourlySalary();
    }

    _fixedOvertimeEnabled = fixed.enabled;
    if (fixed.payAmount > 0) {
      _fixedPayController.text =
          NumberFormatHelper.formatAmountDisplayField(fixed.payAmount);
    }
    if (fixed.hours > 0) {
      _fixedHoursController.text = _formatHours(fixed.hours);
    }

    if (mounted) setState(() {});
  }

  Future<bool> save({DateTime? effectiveFrom}) async {
    final pay =
        NumberFormatHelper.parseAmountInput(_fixedPayController.text) ?? 0.0;
    final hours = double.tryParse(_fixedHoursController.text.trim()) ?? 0.0;
    if (_fixedOvertimeEnabled && (pay <= 0 || hours <= 0)) return false;

    // 先校验月薪/时薪可解析，再写盘，避免校验失败时 SP 已更新、履历未写
    if (!_isValidOptionalAmount(_monthlySalaryController.text)) return false;
    if (!_isValidOptionalAmount(_hourlySalaryController.text)) return false;

    await SalaryConfig.saveCompanyName(_companyNameController.text);

    final monthlyOk =
        await SalaryConfig.saveMonthlySalary(_monthlySalaryController.text);
    if (!monthlyOk) return false;

    final hourlyOk =
        await SalaryConfig.saveHourlySalary(_hourlySalaryController.text);
    if (!hourlyOk) return false;

    await KoFixedOvertimeConfig.save(
      enabled: _fixedOvertimeEnabled,
      payAmount: pay,
      hours: hours,
    );
    await RegionFactory.current.refreshRuntimeSettings();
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

  List<({String label, String value})> confirmItems(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final items = <({String label, String value})>[];

    if (!BossSalarySettingsHook.hideCompanyName &&
        _companyNameController.text.isNotEmpty) {
      items.add((
        label: l10n.labelCompanyName,
        value: _companyNameController.text,
      ));
    }

    final base =
        NumberFormatHelper.parseAmountInput(_monthlySalaryController.text);
    if (base != null && base > 0) {
      items.add((
        label: l10n.labelBasicSalary,
        value: NumberFormatHelper.formatAmount(base),
      ));
    }

    if (_fixedOvertimeEnabled) {
      final pay = NumberFormatHelper.parseAmountInput(_fixedPayController.text);
      final hours = double.tryParse(_fixedHoursController.text.trim());
      if (pay != null && pay > 0) {
        items.add((
          label: KoLabels.fixedOvertimePay,
          value: NumberFormatHelper.formatAmount(pay),
        ));
      }
      if (hours != null && hours > 0) {
        items.add((
          label: KoLabels.fixedOvertimeHours,
          value: '${_formatHours(hours)}${l10n.suffixHour}',
        ));
      }
    }

    final hourly =
        NumberFormatHelper.parseAmountInput(_hourlySalaryController.text);
    if (hourly != null && hourly > 0) {
      items.add((
        label: l10n.labelHourlySalary,
        value: NumberFormatHelper.formatRate(hourly),
      ));
    }

    return items;
  }

  void _recalculateHourlySalary() {
    final monthly =
        NumberFormatHelper.parseAmountInput(_monthlySalaryController.text) ??
            0.0;
    if (monthly <= 0) return;
    _hourlySalaryController.text = NumberFormatHelper.formatAmountDisplayField(
      monthly / KoLabels.monthlySalaryHourlyDivisor,
    );
    widget.onMonthlySalaryChanged?.call(_monthlySalaryController.text);
  }

  void _onFieldChanged() => setState(() {});

  void _onMonthlySalaryChanged(String value) {
    _recalculateHourlySalary();
    _onFieldChanged();
  }

  String? _buildHourlyAutoCalcHint() {
    final monthly =
        NumberFormatHelper.parseAmountInput(_monthlySalaryController.text);
    if (monthly == null || monthly <= 0) return null;
    return KoLabels.hourlySalaryAutoCalcHint(
      monthly: RegionFactory.current.formatMoney(monthly),
      hourly: NumberFormatHelper.formatRate(
        monthly / KoLabels.monthlySalaryHourlyDivisor,
      ),
    );
  }

  String _formatHours(double hours) {
    final rounded = (hours * 10).round() / 10;
    if ((rounded - rounded.round()).abs() < 0.001) {
      return '${rounded.round()}';
    }
    return rounded.toStringAsFixed(1);
  }

  @override
  void dispose() {
    _companyNameController.dispose();
    _monthlySalaryController.dispose();
    _fixedPayController.dispose();
    _fixedHoursController.dispose();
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _BreakdownCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.labelSalaryBreakdownTitle,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF111827),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.hintSalaryBreakdown,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF9CA3AF),
                  height: 1.45,
                ),
              ),
              if (!BossSalarySettingsHook.hideCompanyName) ...[
                const SizedBox(height: 20),
                SalaryFieldRow(
                  icon: Icons.business_outlined,
                  label: l10n.labelCompanyName,
                  controller: _companyNameController,
                  hintText: l10n.hintCompanyName,
                  onChanged: (_) => _onFieldChanged(),
                ),
              ],
              const SizedBox(height: 20),
              SalaryFieldRow(
                icon: Icons.attach_money,
                label: l10n.labelBasicSalary,
                controller: _monthlySalaryController,
                hintText: monthlyHint,
                suffix: currencySymbol,
                onChanged: _onMonthlySalaryChanged,
              ),
              const SizedBox(height: 20),
              SalaryFieldRow(
                icon: Icons.access_time,
                label: l10n.labelHourlySalary,
                controller: _hourlySalaryController,
                hintText: _hourlySalaryHint,
                suffix: currencySymbol,
                onChanged: (_) => _onFieldChanged(),
              ),
              const SizedBox(height: 6),
              _FieldHint(l10n.hintHourlySalaryUsage),
              if (_buildHourlyAutoCalcHint() case final hint?) ...[
                const SizedBox(height: 6),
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
              const SizedBox(height: 16),
              const Divider(height: 1, color: Color(0xFFE5E7EB)),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  KoLabels.fixedOvertimeSwitchTitle,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                ),
                subtitle: const Text(
                  KoLabels.fixedOvertimeSwitchHint,
                  style: TextStyle(fontSize: 12, color: Colors.grey, height: 1.4),
                ),
                value: _fixedOvertimeEnabled,
                activeThumbColor: AppColors.primary,
                onChanged: (v) => setState(() => _fixedOvertimeEnabled = v),
              ),
              if (_fixedOvertimeEnabled) ...[
                const SizedBox(height: 16),
                SalaryFieldRow(
                  icon: Icons.payments_outlined,
                  label: KoLabels.fixedOvertimePay,
                  controller: _fixedPayController,
                  hintText: '0',
                  suffix: currencySymbol,
                  onChanged: (_) => _onFieldChanged(),
                ),
                const SizedBox(height: 16),
                SalaryFieldRow(
                  icon: Icons.schedule_outlined,
                  label: KoLabels.fixedOvertimeHours,
                  controller: _fixedHoursController,
                  hintText: '30',
                  suffix: l10n.suffixHour,
                  onChanged: (_) => _onFieldChanged(),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: const Text(
                    KoLabels.salaryInputExample,
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF6B7280),
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _BreakdownCard extends StatelessWidget {
  const _BreakdownCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: child,
    );
  }
}

class _FieldHint extends StatelessWidget {
  const _FieldHint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 44),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          color: Color(0xFF9CA3AF),
          height: 1.45,
        ),
      ),
    );
  }
}
