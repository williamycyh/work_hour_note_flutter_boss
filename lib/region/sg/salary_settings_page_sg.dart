import 'package:flutter/material.dart';

import '../../region/region_factory.dart';
import '../../utils/number_format_helper.dart';
import '../../widgets/salary_settings/salary_basic_section.dart';
import '../../widgets/salary_settings/salary_common_section.dart';
import '../../widgets/salary_settings/salary_field_row.dart';
import '../../widgets/salary_settings/salary_settings_scaffold.dart';
import 'sg_labels.dart';
import 'sg_salary_params.dart';

class SgSalarySettingsPage extends StatefulWidget {
  const SgSalarySettingsPage({
    super.key,
    this.isNewJob = false,
    this.showOvertimeRates = true,
  });

  final bool isNewJob;
  final bool showOvertimeRates;

  @override
  State<SgSalarySettingsPage> createState() => _SgSalarySettingsPageState();
}

class _SgSalarySettingsPageState extends State<SgSalarySettingsPage> {
  final _basicKey = GlobalKey<SalaryBasicSectionState>();
  final _dailyController = TextEditingController();
  bool _isLoading = true;

  static const _defaultMonthlySalary = 2600.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadSgParams());
  }

  Future<void> _loadSgParams() async {
    if (widget.isNewJob) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      return;
    }
    final daily = await SgSalaryParams.loadDailySalary();
    if (!mounted) return;
    setState(() {
      if (daily > 0) {
        _dailyController.text =
            NumberFormatHelper.formatAmountDisplayField(daily);
      }
      _isLoading = false;
    });
    // 无已存日薪时：有月薪按法定日薪预填；否则时薪×8。
    if (daily <= 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _autofillDailyDefault();
      });
    }
  }

  void _recalcFromMonthly(String monthlyText) {
    final monthly =
        NumberFormatHelper.parseAmountInput(monthlyText) ?? 0.0;
    if (monthly <= 0) return;
    final hourly = SgSalaryParams.monthlyToHourly(monthly);
    _basicKey.currentState?.hourlySalaryController.text =
        NumberFormatHelper.formatAmountDisplayField(hourly);
    _fillDailyFromMonthly(monthly);
    setState(() {});
  }

  void _recalcDailyFromHourly(String hourlyText) {
    final monthly = NumberFormatHelper.parseAmountInput(
          _basicKey.currentState?.monthlySalaryController.text,
        ) ??
        0.0;
    // 有月薪时日薪跟法定公式，不跟时薪×8。
    if (monthly > 0) {
      _fillDailyFromMonthly(monthly);
      setState(() {});
      return;
    }
    final hourly =
        NumberFormatHelper.parseAmountInput(hourlyText) ?? 0.0;
    if (hourly <= 0) return;
    _fillDailyFromHourly(hourly);
    setState(() {});
  }

  void _autofillDailyDefault() {
    final monthly = NumberFormatHelper.parseAmountInput(
          _basicKey.currentState?.monthlySalaryController.text,
        ) ??
        0.0;
    if (monthly > 0) {
      _fillDailyFromMonthly(monthly);
      setState(() {});
      return;
    }
    final hourly = NumberFormatHelper.parseAmountInput(
          _basicKey.currentState?.hourlySalaryController.text,
        ) ??
        0.0;
    if (hourly > 0) {
      _fillDailyFromHourly(hourly);
      setState(() {});
    }
  }

  void _fillDailyFromMonthly(double monthly) {
    final daily = NumberFormatHelper.roundAmount(
      SgSalaryParams.monthlyToDaily(monthly),
    );
    if (daily <= 0) return;
    _dailyController.text =
        NumberFormatHelper.formatAmountDisplayField(daily);
  }

  void _fillDailyFromHourly(double hourly) {
    final daily = NumberFormatHelper.roundAmount(hourly * 8.0);
    if (daily <= 0) return;
    _dailyController.text =
        NumberFormatHelper.formatAmountDisplayField(daily);
  }

  String? _hourlyHint(double? monthly) {
    if (monthly == null || monthly <= 0) return null;
    final hourly = SgSalaryParams.monthlyToHourly(monthly);
    return SgLabels.hourlySalaryAutoCalcHint(
      monthly: NumberFormatHelper.formatAmount(monthly),
      hourly: NumberFormatHelper.formatAmount(hourly),
    );
  }

  String? _dailyHint() {
    final monthly = NumberFormatHelper.parseAmountInput(
          _basicKey.currentState?.monthlySalaryController.text,
        ) ??
        0.0;
    if (monthly > 0) {
      final daily = NumberFormatHelper.roundAmount(
        SgSalaryParams.monthlyToDaily(monthly),
      );
      return '${SgLabels.dailySalaryAutoCalcHint(
        monthly: NumberFormatHelper.formatAmount(monthly),
        daily: NumberFormatHelper.formatAmount(daily),
      )} ${SgLabels.dailySalaryEditableHint}';
    }
    final hourly = NumberFormatHelper.parseAmountInput(
          _basicKey.currentState?.hourlySalaryController.text,
        ) ??
        0.0;
    if (hourly <= 0) return SgLabels.dailySalaryEditableHint;
    final daily = NumberFormatHelper.roundAmount(hourly * 8.0);
    return '${SgLabels.dailyFromHourlyAutoHint(
      hourly: NumberFormatHelper.formatAmount(hourly),
      daily: NumberFormatHelper.formatAmount(daily),
    )} ${SgLabels.dailySalaryEditableHint}';
  }

  Future<bool> _saveAll(DateTime effectiveFrom) async {
    // 日薪先校验，避免 basic+履历已写入后日薪失败
    final dailyText = _dailyController.text.trim();
    if (dailyText.isNotEmpty &&
        NumberFormatHelper.parseAmountInput(dailyText) == null) {
      return false;
    }

    final basicOk = await _basicKey.currentState!
        .save(effectiveFrom: effectiveFrom);
    if (!basicOk) return false;
    final dailyOk =
        await SgSalaryParams.saveDailySalary(_dailyController.text);
    if (!dailyOk) return false;
    await RegionFactory.current.refreshRuntimeSettings();
    return true;
  }

  List<({String label, String value})> _confirmItems(BuildContext context) {
    final items =
        List<({String label, String value})>.from(
      _basicKey.currentState?.confirmItems(context) ?? const [],
    );
    final daily =
        NumberFormatHelper.parseAmountInput(_dailyController.text);
    if (daily != null && daily > 0) {
      items.add((
        label: SgLabels.dailySalaryLabel,
        value: NumberFormatHelper.formatAmount(daily),
      ));
    }
    return items;
  }

  @override
  void dispose() {
    _dailyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currencySymbol = RegionFactory.current.currencySymbol;
    return SalarySettingsScaffold(
      isLoading: _isLoading,
      isNewJob: widget.isNewJob,
      confirmItems: _confirmItems,
      onSave: _saveAll,
      children: [
        SalaryBasicSection(
          key: _basicKey,
          isNewJob: widget.isNewJob,
          defaultMonthlySalary: _defaultMonthlySalary,
          onMonthlySalaryChanged: _recalcFromMonthly,
          onHourlySalaryChanged: _recalcDailyFromHourly,
          hourlyAutoCalcHintBuilder: _hourlyHint,
          onChanged: () => setState(() {}),
        ),
        const SizedBox(height: 24),
        SalaryFieldRow(
          icon: Icons.calendar_today_outlined,
          label: SgLabels.dailySalaryLabel,
          controller: _dailyController,
          hintText: '0.00',
          suffix: currencySymbol,
          onChanged: (_) => setState(() {}),
        ),
        if (_dailyHint() case final hint?) ...[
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
      rateSection:
          widget.showOvertimeRates ? const SalaryCommonSection() : null,
    );
  }
}
