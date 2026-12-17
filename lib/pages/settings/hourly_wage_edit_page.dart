import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import 'package:uuid/uuid.dart';

import '../../region/ko/ko_labels.dart';
import '../../region/ko/ko_weekly_holiday_allowance_config.dart';
import '../../region/region_factory.dart';
import '../../region/sg/sg_labels.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_text.dart';
import '../../utils/country_provider.dart';
import '../../utils/job_color_helper.dart';
import '../../utils/number_format_helper.dart';
import '../../utils/toast_helper.dart';
import '../../widgets/money_amount_text_field.dart';

class HourlyWageEditPage extends StatefulWidget {
  final Map<String, dynamic>? job;
  final int? listIndex;
  final int existingJobCount;

  /// 新增时预填工作名称（老板版用员工姓名）。
  final String? initialName;

  /// 锁定工作名称不可改（老板版：固定为员工姓名）。
  final bool lockJobName;

  /// 名称字段标签（老板版新建时用「员工姓名」）。
  final String? nameFieldLabel;

  /// 老板版员工薪资：改标题、按时薪／按日薪文案，并隐藏本页加班倍率。
  final bool forBossEmployee;
  final String? bossTitle;
  final String? bossWageModeHourlyLabel;
  final String? bossWageModeDailyLabel;

  /// 老板版：姓名下方的职务／备注等。
  final Widget? bossLeading;

  /// 老板版：薪资内容下方的额外入口（如跳转公司加班倍率）。
  final Widget? bossTrailing;

  /// 新增时默认进入日薪模式（否则为时薪）。
  final bool initialDailyWageMode;

  const HourlyWageEditPage({
    super.key,
    this.job,
    this.listIndex,
    required this.existingJobCount,
    this.initialName,
    this.lockJobName = false,
    this.nameFieldLabel,
    this.forBossEmployee = false,
    this.bossTitle,
    this.bossWageModeHourlyLabel,
    this.bossWageModeDailyLabel,
    this.bossLeading,
    this.bossTrailing,
    this.initialDailyWageMode = false,
  });

  bool get isEditing => job != null;

  @override
  State<HourlyWageEditPage> createState() => _HourlyWageEditPageState();
}

class _HourlyWageEditPageState extends State<HourlyWageEditPage> {
  late final TextEditingController _nameController;
  late final TextEditingController _agreedWageController;
  late final TextEditingController _dailyRateController;
  late final TextEditingController _allowanceController;
  late final TextEditingController _normalHoursController;
  late final TextEditingController _weeklyWorkDaysController;
  late final TextEditingController _weeklyHoursController;

  // 日薪模式
  bool _isDailyWageMode = false;
  late final TextEditingController _dailyWageController;
  late final TextEditingController _standardHoursController;
  late final TextEditingController _derivedHourlyWageController;

  bool? _hasAllowance;
  bool _weeklyHolidayEnabled = false;
  /// 该工作的加班费率字段（各国挂在 overtimeRates）。
  late Map<String, dynamic> _jobRatesFields;
  bool get _isKoreaHourly =>
      CountryProvider.instance.country == AppCountry.korea;
  bool get _isSingaporeHourly =>
      CountryProvider.instance.country == AppCountry.singapore;

  String get _currencySymbol => RegionFactory.current.currencySymbol;

  @override
  void initState() {
    super.initState();
    final job = widget.job;
    final weeklyConfig =
        KoWeeklyHolidayAllowanceConfig.fromJobMap(job ?? const {});

    _nameController = TextEditingController(
      text: widget.lockJobName
          ? (widget.initialName ?? job?['name'] ?? '')
          : (job?['name'] ?? widget.initialName ?? ''),
    );
    _agreedWageController = TextEditingController(
      text: job?['agreedHourlyWage'] != null
          ? NumberFormatHelper.formatAmountDisplayField(
              (job!['agreedHourlyWage'] as num).toDouble(),
            )
          : '',
    );
    final jobDaily = (job?['dailyBasicRate'] as num?)?.toDouble();
    _dailyRateController = TextEditingController(
      text: jobDaily != null && jobDaily > 0
          ? NumberFormatHelper.formatAmountDisplayField(jobDaily)
          : '',
    );
    // 新岗或已有时薪但未设日薪：用 时薪×8 预填。
    if (_isSingaporeHourly &&
        (jobDaily == null || jobDaily <= 0) &&
        job?['agreedHourlyWage'] != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _fillDailyFromAgreedHourly();
      });
    }
    _hasAllowance = job?['hasAllowance'] ?? false;
    _allowanceController = TextEditingController(
      text: job?['allowanceAmount'] != null
          ? NumberFormatHelper.formatAmountDisplayField(
              (job!['allowanceAmount'] as num).toDouble(),
            )
          : '',
    );
    _normalHoursController = TextEditingController(
      text: job?['normalWorkingHours']?.toString() ?? '',
    );
    _weeklyHolidayEnabled = weeklyConfig.enabled;
    _weeklyWorkDaysController = TextEditingController(
      text: weeklyConfig.contractedWorkDaysPerWeek.toString(),
    );
    _weeklyHoursController = TextEditingController(
      text: _formatWeeklyHours(weeklyConfig.contractedHoursPerWeek),
    );

    // 日薪模式：读取已存储的 dailyWage / standardHoursPerDay；新增可默认日薪
    final savedDailyWage = (job?['dailyWage'] as num?)?.toDouble();
    final savedStdHours = (job?['standardHoursPerDay'] as num?)?.toDouble();
    _isDailyWageMode = job != null
        ? (savedDailyWage != null && savedDailyWage > 0)
        : widget.initialDailyWageMode;
    _dailyWageController = TextEditingController(
      text: _isDailyWageMode
          ? NumberFormatHelper.formatAmountDisplayField(savedDailyWage!)
          : '',
    );
    _standardHoursController = TextEditingController(
      text: savedStdHours != null && savedStdHours > 0
          ? _formatWeeklyHours(savedStdHours)
          : '8',
    );
    final savedAgreedWage = (job?['agreedHourlyWage'] as num?)?.toDouble();
    _derivedHourlyWageController = TextEditingController(
      text: (_isDailyWageMode && savedAgreedWage != null && savedAgreedWage > 0)
          ? NumberFormatHelper.formatAmountDisplayField(savedAgreedWage)
          : '',
    );

    _jobRatesFields = Map<String, dynamic>.from(
      RegionFactory.current.defaultJobOvertimeRatesFields(),
    );
    if (job != null && job['overtimeRates'] is Map) {
      _jobRatesFields = {
        'overtimeRates': Map<String, dynamic>.from(job['overtimeRates'] as Map),
      };
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _agreedWageController.dispose();
    _dailyRateController.dispose();
    _allowanceController.dispose();
    _normalHoursController.dispose();
    _weeklyWorkDaysController.dispose();
    _weeklyHoursController.dispose();
    _dailyWageController.dispose();
    _standardHoursController.dispose();
    _derivedHourlyWageController.dispose();
    super.dispose();
  }

  void _autoFillDerivedRate() {
    final daily = NumberFormatHelper.parseAmountInput(_dailyWageController.text);
    final hours = double.tryParse(_standardHoursController.text.trim());
    if (daily == null || hours == null || hours <= 0) return;
    final derived = NumberFormatHelper.roundAmount(daily / hours);
    _derivedHourlyWageController.text =
        NumberFormatHelper.formatAmountDisplayField(derived);
  }

  String _formatAmount(double value) => NumberFormatHelper.formatAmount(value);

  String _formatWeeklyHours(double h) =>
      h % 1 == 0 ? h.toInt().toString() : h.toStringAsFixed(1);

  Widget _buildWageModeToggle(AppLocalizations l10n) {
    final hourlyLabel =
        widget.bossWageModeHourlyLabel ?? l10n.labelWageModeHourly;
    final dailyLabel =
        widget.bossWageModeDailyLabel ?? l10n.labelWageModeDaily;
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<bool>(
        segments: [
          ButtonSegment<bool>(
            value: false,
            label: Text(hourlyLabel),
          ),
          ButtonSegment<bool>(
            value: true,
            label: Text(dailyLabel),
          ),
        ],
        selected: {_isDailyWageMode},
        onSelectionChanged: (s) {
          if (s.isEmpty) return;
          setState(() => _isDailyWageMode = s.first);
        },
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: AppColors.primary,
          selectedForegroundColor: Colors.white,
          backgroundColor: AppColors.backgroundLight,
          foregroundColor: AppColors.textSecondary,
        ),
      ),
    );
  }

  /// 新加坡：改时薪时自动填日薪 = 时薪 × 8（用户仍可手改日薪）。
  void _fillDailyFromAgreedHourly() {
    final hourly =
        NumberFormatHelper.parseAmountInput(_agreedWageController.text) ??
            0.0;
    if (hourly <= 0) {
      _dailyRateController.clear();
      return;
    }
    final daily = NumberFormatHelper.roundAmount(hourly * 8.0);
    _dailyRateController.text =
        NumberFormatHelper.formatAmountDisplayField(daily);
  }

  InputDecoration _fieldDecoration({
    required String label,
    String? hint,
    String? suffix,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      suffixText: suffix,
      labelStyle: AppText.body.copyWith(
        color: AppColors.dialogItemTitle,
      ),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.2),
      ),
    );
  }

  double? _calculateOvertimeBaseHourlyWage() {
    final agreedWage = NumberFormatHelper.parseAmountInput(_agreedWageController.text);
    if (agreedWage == null) return null;

    if (_hasAllowance == true) {
      final allowance =
          NumberFormatHelper.parseAmountInput(_allowanceController.text) ?? 0.0;
      final normalHours =
          double.tryParse(_normalHoursController.text.trim()) ?? 0.0;
      if (normalHours > 0) {
        return NumberFormatHelper.roundAmount(
            agreedWage + (allowance / normalHours));
      }
    }
    return NumberFormatHelper.roundAmount(agreedWage);
  }

  String _weeklyHolidayCalcPreviewText() {
    final workDays =
        (int.tryParse(_weeklyWorkDaysController.text.trim()) ?? 5).clamp(1, 7);
    final parsedHours =
        NumberFormatHelper.parseAmountInput(_weeklyHoursController.text.trim());
    final hoursPerWeek = parsedHours ?? 40.0;
    return KoLabels.weeklyHolidayAllowanceCalcPreview(
      workDays: workDays,
      hoursPerWeek: hoursPerWeek,
    );
  }

  Widget _weeklyHolidayCalcPreviewBox() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.backgroundLight,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        _weeklyHolidayCalcPreviewText(),
        style: AppText.caption.copyWith(
          color: const Color(0xFF585E6A),
          height: 1.5,
        ),
      ),
    );
  }

  Future<void> _save() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final l10n = AppLocalizations.of(context)!;

    if (_nameController.text.trim().isEmpty) {
      ToastHelper.showWarning(context, l10n.hintJobName);
      return;
    }

    // 日薪模式：从日薪推算时薪
    double agreedFixed;
    double overtimeBase;
    double? savedDailyWage;
    double? savedStdHours;

    if (_isDailyWageMode) {
      final parsedDaily =
          NumberFormatHelper.parseAmountInput(_dailyWageController.text);
      if (parsedDaily == null || parsedDaily <= 0) {
        ToastHelper.showWarning(context, l10n.hintDailyWage);
        return;
      }
      final stdHours =
          double.tryParse(_standardHoursController.text.trim()) ?? 8.0;
      if (stdHours <= 0) {
        ToastHelper.showWarning(context, l10n.hintStandardHoursPerDay);
        return;
      }
      savedDailyWage = NumberFormatHelper.roundAmount(parsedDaily);
      savedStdHours = stdHours;
      final parsedDerived = NumberFormatHelper.parseAmountInput(
          _derivedHourlyWageController.text);
      agreedFixed = (parsedDerived != null && parsedDerived > 0)
          ? NumberFormatHelper.roundAmount(parsedDerived)
          : NumberFormatHelper.roundAmount(parsedDaily / stdHours);
      overtimeBase = agreedFixed;
    } else {
      if (_agreedWageController.text.trim().isEmpty) return;
      final parsedAgreed =
          NumberFormatHelper.parseAmountInput(_agreedWageController.text);
      if (parsedAgreed == null) {
        ToastHelper.showWarning(context, l10n.hintAgreedHourlyWage);
        return;
      }
      agreedFixed = NumberFormatHelper.roundAmount(parsedAgreed);
      overtimeBase = _calculateOvertimeBaseHourlyWage() ?? agreedFixed;
    }

    final trimmedName = _nameController.text.trim();
    final job = widget.job;

    final newJob = <String, dynamic>{
      'id': job?['id'] ?? const Uuid().v4(),
      'name': trimmedName,
      'wage': agreedFixed,
      'agreedHourlyWage': agreedFixed,
      'hasAllowance': _isDailyWageMode ? false : _hasAllowance,
      'allowanceAmount': (!_isDailyWageMode && _hasAllowance == true)
          ? NumberFormatHelper.parseAmountInput(_allowanceController.text)
          : null,
      'normalWorkingHours': (!_isDailyWageMode && _hasAllowance == true)
          ? double.tryParse(_normalHoursController.text.trim())
          : null,
      'overtimeBaseHourlyWage': overtimeBase,
      // 日薪字段：仅日薪模式写入，时薪模式清空
      'dailyWage': savedDailyWage,
      'standardHoursPerDay': savedStdHours,
    };

    if (_isDailyWageMode && savedDailyWage != null && savedDailyWage > 0) {
      // 日薪模式：dailyBasicRate = dailyWage（SG 需要此字段做休息日计算）
      newJob['dailyBasicRate'] = savedDailyWage;
    } else if (_isSingaporeHourly) {
      final dailyParsed =
          NumberFormatHelper.parseAmountInput(_dailyRateController.text);
      if (dailyParsed != null && dailyParsed > 0) {
        newJob['dailyBasicRate'] =
            NumberFormatHelper.roundAmount(dailyParsed);
      } else {
        newJob['dailyBasicRate'] = null;
      }
    }

    if (_isKoreaHourly) {
      final workDays =
          int.tryParse(_weeklyWorkDaysController.text.trim()) ?? 5;
      final weeklyHours =
          NumberFormatHelper.parseAmountInput(_weeklyHoursController.text.trim()) ??
              40.0;
      newJob.addAll(
        KoWeeklyHolidayAllowanceConfig(
          enabled: _weeklyHolidayEnabled,
          contractedWorkDaysPerWeek: workDays.clamp(1, 7),
          contractedHoursPerWeek: weeklyHours,
        ).toJobFields(),
      );
    }

    // 各国统一：该工作自己的加班费率。
    newJob.addAll(_jobRatesFields);

    if (job == null) {
      newJob['recordColor'] = JobColorHelper.defaultArgbForNewJob(
        widget.existingJobCount,
      );
    } else {
      final parsed = JobColorHelper.parseRecordColorArgb(job['recordColor']);
      newJob['recordColor'] =
          parsed ?? JobColorHelper.defaultArgbAtListIndex(widget.listIndex ?? 0);
    }

    if (!mounted) return;
    Navigator.pop(context, newJob);
  }

  Widget _sectionCard({
    required String title,
    required List<Widget> children,
    Widget? titleTrailing,
    double titleSpacing = 16,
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
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: AppText.listTitle.copyWith(
                    fontSize: 15,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (titleTrailing != null) titleTrailing,
            ],
          ),
          if (children.isNotEmpty) SizedBox(height: titleSpacing),
          ...children,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final overtimeBase = _calculateOvertimeBaseHourlyWage();
    final agreedWage = NumberFormatHelper.parseAmountInput(_agreedWageController.text);
    final overtimeDisplay = _isDailyWageMode ? null : (overtimeBase ?? agreedWage);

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
          widget.bossTitle ??
              (widget.isEditing
                  ? l10n.dialogEditHourlyWageTitle
                  : l10n.dialogAddHourlyWageTitle),
          style: AppText.pageTitle.copyWith(color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        children: [
          _sectionCard(
            title: widget.nameFieldLabel ?? l10n.labelJobName,
            children: [
              TextField(
                controller: _nameController,
                readOnly: widget.lockJobName,
                enableInteractiveSelection: !widget.lockJobName,
                decoration: _fieldDecoration(
                  label: widget.nameFieldLabel ?? l10n.labelJobName,
                  hint: widget.nameFieldLabel ?? l10n.hintJobName,
                ),
                autofocus: !widget.isEditing && !widget.lockJobName,
              ),
              if (widget.bossLeading != null) ...[
                const SizedBox(height: 16),
                widget.bossLeading!,
              ],
              const SizedBox(height: 16),
              // 日薪 / 时薪 切换
              _buildWageModeToggle(l10n),
              const SizedBox(height: 16),
              if (_isDailyWageMode) ...[
                // 日薪模式：日薪 + 每日标准工时
                MoneyAmountTextField(
                  controller: _dailyWageController,
                  decoration: _fieldDecoration(
                    label: l10n.labelDailyWage,
                    hint: '0.00',
                    suffix: _currencySymbol,
                  ),
                  onChanged: (_) {
                    _autoFillDerivedRate();
                    setState(() {});
                  },
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _standardHoursController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: NumberFormatHelper.hoursInputFormatters,
                  decoration: _fieldDecoration(
                    label: l10n.labelStandardHoursPerDay,
                    hint: '8',
                    suffix: l10n.suffixHour,
                  ),
                  onChanged: (_) {
                    _autoFillDerivedRate();
                    setState(() {});
                  },
                ),
                const SizedBox(height: 16),
                MoneyAmountTextField(
                  controller: _derivedHourlyWageController,
                  decoration: _fieldDecoration(
                    label: l10n.labelDerivedHourlyWage,
                    hint: '0.00',
                    suffix: l10n.suffixHourlySalary,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ] else ...[
                // 时薪模式：原来的时薪字段
                MoneyAmountTextField(
                  controller: _agreedWageController,
                  decoration: _fieldDecoration(
                    label: l10n.labelAgreedHourlyWage,
                    hint: l10n.hintAgreedHourlyWage,
                    suffix: l10n.suffixHourlySalary,
                  ),
                  onChanged: (_) {
                    if (_isSingaporeHourly) {
                      _fillDailyFromAgreedHourly();
                    }
                    setState(() {});
                  },
                ),
                if (_isSingaporeHourly) ...[
                  const SizedBox(height: 16),
                  MoneyAmountTextField(
                    controller: _dailyRateController,
                    decoration: _fieldDecoration(
                      label: SgLabels.dailySalaryLabel,
                      hint: '0.00',
                      suffix: _currencySymbol,
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    () {
                      final hourly = NumberFormatHelper.parseAmountInput(
                            _agreedWageController.text,
                          ) ??
                          0.0;
                      if (hourly <= 0) {
                        return SgLabels.dailySalaryEditableHint;
                      }
                      final daily = NumberFormatHelper.roundAmount(hourly * 8.0);
                      return '${SgLabels.dailyFromHourlyAutoHint(
                        hourly: NumberFormatHelper.formatAmount(hourly),
                        daily: NumberFormatHelper.formatAmount(daily),
                      )} ${SgLabels.dailySalaryEditableHint}';
                    }(),
                    style: AppText.caption.copyWith(
                      color: const Color(0xFF9CA3AF),
                      height: 1.4,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.labelHasAllowance,
                      style: AppText.body.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  Radio<bool?>(
                    value: false,
                    groupValue: _hasAllowance,
                    activeColor: AppColors.primary,
                    onChanged: (value) {
                      setState(() {
                        _hasAllowance = value;
                        if (value == false) {
                          _allowanceController.clear();
                          _normalHoursController.clear();
                        }
                      });
                    },
                  ),
                  Text(l10n.labelNo,
                      style: AppText.bodySecondary.copyWith(
                          color: AppColors.textSecondary)),
                  const SizedBox(width: 8),
                  Radio<bool?>(
                    value: true,
                    groupValue: _hasAllowance,
                    activeColor: AppColors.primary,
                    onChanged: (value) => setState(() => _hasAllowance = value),
                  ),
                  Text(l10n.labelYes,
                      style: AppText.bodySecondary.copyWith(
                          color: AppColors.textSecondary)),
                ],
              ),
              if (_hasAllowance == true) ...[
                const SizedBox(height: 16),
                MoneyAmountTextField(
                  controller: _allowanceController,
                  decoration: _fieldDecoration(
                    label: l10n.labelAllowanceAmount,
                    hint: l10n.hintAllowanceAmount,
                    suffix: _currencySymbol,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _normalHoursController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: NumberFormatHelper.hoursInputFormatters,
                  decoration: _fieldDecoration(
                    label: l10n.labelNormalWorkingHours,
                    hint: l10n.hintNormalWorkingHours,
                    suffix: l10n.suffixHour,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ],
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.backgroundLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.labelOvertimeBaseHourlyWage,
                        style: AppText.body.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      overtimeDisplay == null
                          ? '-'
                          : NumberFormatHelper.formatRate(overtimeDisplay),
                      style: AppText.listTitle.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              ], // end else (hourly mode)
            ],
          ),
          if (_isKoreaHourly) ...[
            const SizedBox(height: 16),
            _sectionCard(
              title: KoLabels.weeklyHolidayAllowancePerJobSectionTitle,
              titleSpacing: 12,
              titleTrailing: Switch(
                value: _weeklyHolidayEnabled,
                activeThumbColor: AppColors.primary,
                onChanged: (value) =>
                    setState(() => _weeklyHolidayEnabled = value),
              ),
              children: [
                if (_weeklyHolidayEnabled) ...[
                  TextField(
                    controller: _weeklyWorkDaysController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (_) => setState(() {}),
                    decoration: _fieldDecoration(
                      label: l10n.weeklyHolidayAllowanceWorkDaysLabel,
                      suffix: l10n.suffixWorkDayUnit,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _weeklyHoursController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) => setState(() {}),
                    decoration: _fieldDecoration(
                      label: l10n.weeklyHolidayAllowanceHoursLabel,
                      suffix: l10n.suffixHour,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _weeklyHolidayCalcPreviewBox(),
                ],
              ],
            ),
          ],
          // 老板版：加班倍率归公司设定，员工页不展示。
          if (!widget.forBossEmployee)
            Builder(
              builder: (context) {
                final region = RegionFactory.current;
                final editor = region.buildJobOvertimeRatesEditor(
                  jobRatesFields: _jobRatesFields,
                  onChanged: (next) => setState(() => _jobRatesFields = next),
                );
                if (editor == null) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: region.jobOvertimeRatesEditorHasOwnSection
                      ? editor
                      : _sectionCard(
                          title: l10n.labelOvertimeMultiplierSimple,
                          titleSpacing: 12,
                          children: [editor],
                        ),
                );
              },
            ),
          if (widget.bossTrailing != null) ...[
            const SizedBox(height: 16),
            widget.bossTrailing!,
          ],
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
          child: ElevatedButton(
            onPressed: _save,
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
    );
  }
}
