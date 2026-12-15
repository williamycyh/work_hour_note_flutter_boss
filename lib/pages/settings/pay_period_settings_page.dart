import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

import '../../utils/app_colors.dart';
import '../../utils/app_text.dart';
import '../../utils/overtime_period_resolver.dart';
import '../../utils/pay_period_config.dart';
import '../../utils/pay_period_helper.dart';
import '../../utils/salary_config.dart';
import '../../utils/work_system_constants.dart';
import '../../widgets/app_pick_helpers.dart';
import '../../widgets/attendance_day_picker.dart';

class PayPeriodSettingsPage extends StatefulWidget {
  final int workSystemType;

  const PayPeriodSettingsPage({
    super.key,
    required this.workSystemType,
  });

  @override
  State<PayPeriodSettingsPage> createState() => _PayPeriodSettingsPageState();
}

class _PayPeriodSettingsPageState extends State<PayPeriodSettingsPage> {
  PayPeriodConfig _config = const PayPeriodConfig();
  Map<String, dynamic> _salaryConfig = {};
  bool _loading = true;

  List<PayPeriodType> get _types {
    if (widget.workSystemType == WorkSystemConstants.monthlyThresholdOvertime) {
      return const [PayPeriodType.monthly];
    }
    return const [
      PayPeriodType.monthly,
      PayPeriodType.semiMonthly,
      PayPeriodType.biweekly,
      PayPeriodType.weekly,
    ];
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final latest = await SalaryConfig.load();
    var config = PayPeriodConfig.fromSalaryConfig(latest);
    if (!_types.contains(config.type)) {
      config = PayPeriodConfig(
        type: PayPeriodType.monthly,
        monthlyStartDay: config.monthlyStartDay,
        weekStartWeekday: config.weekStartWeekday,
        biweeklyAnchor: config.biweeklyAnchor,
      );
    }
    if (!mounted) return;
    setState(() {
      _salaryConfig = latest;
      _config = config;
      _loading = false;
    });
  }

  Future<void> _refresh() async {
    final latest = await SalaryConfig.load();
    if (!mounted) return;
    setState(() {
      _salaryConfig = latest;
      _config = PayPeriodConfig.fromSalaryConfig(latest);
    });
  }

  Future<void> _setType(PayPeriodType type) async {
    if (type == PayPeriodType.biweekly) {
      final latest = await SalaryConfig.load();
      if (SalaryConfig.getPayPeriodBiweeklyAnchor(latest) == null) {
        if (!mounted) return;
        final picked = await showAppDatePicker(
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
        );
        if (picked == null) return;
        await SalaryConfig.savePayPeriodBiweeklyAnchor(picked);
      }
    }
    await SalaryConfig.savePayPeriodType(type);
    if (type == PayPeriodType.weekly || type == PayPeriodType.biweekly) {
      final latest = await SalaryConfig.load();
      if (!SalaryConfig.hasSavedPayPeriodWeekStart(latest)) {
        await SalaryConfig.savePayPeriodWeekStart(DateTime.monday);
      }
    }
    await _refresh();
  }

  bool get _showOvertimePayPeriodSection =>
      widget.workSystemType != WorkSystemConstants.hourlyWage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final previewRange = PayPeriodHelper.containing(_config, DateTime.now());
    final rangeLabel = PayPeriodHelper.formatRangeLabel(previewRange);
    final otRangeLabel = _showOvertimePayPeriodSection
        ? PayPeriodHelper.formatRangeLabel(
            OvertimePeriodResolver.resolve(_salaryConfig, previewRange),
          )
        : '';

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.backgroundLight,
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            l10n.payPeriodSettingsPageTitle,
            style: AppText.pageTitle.copyWith(color: Colors.white),
          ),
          centerTitle: true,
          elevation: 0,
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                key: ValueKey(_config.type),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                children: [
                  _SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _SectionHeader(
                          title: l10n.payPeriodSalaryCycleTitle,
                          description: l10n.payPeriodSalaryCycleDesc,
                          icon: Icons.account_balance_wallet_outlined,
                          accentColor: AppColors.primary,
                        ),
                        const SizedBox(height: 14),
                        _RangePreviewStrip(
                          label: l10n.payPeriodPreviewCurrent(rangeLabel),
                          accentColor: AppColors.primary,
                          backgroundColor: const Color(0xFFF4F5FF),
                        ),
                        const _GroupDivider(),
                        _TypeSelectionList(
                          l10n: l10n,
                          config: _config,
                          types: _types,
                          onTypeSelected: _setType,
                          accentColor: AppColors.primary,
                        ),
                        const _GroupDivider(),
                        _SubSettingsContent(
                          l10n: l10n,
                          config: _config,
                          onChanged: _refresh,
                        ),
                      ],
                    ),
                  ),
                  if (_showOvertimePayPeriodSection) ...[
                    const SizedBox(height: 16),
                    _SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _SectionHeader(
                            title: l10n.payPeriodOvertimeCycleTitle,
                            description: l10n.payPeriodOvertimeCycleDesc,
                            icon: Icons.more_time_outlined,
                            accentColor: const Color(0xFFE67E22),
                          ),
                          const SizedBox(height: 14),
                          _RangePreviewStrip(
                            label: l10n.overtimePayPeriodPreviewOvertime(
                              otRangeLabel,
                            ),
                            accentColor: const Color(0xFFE67E22),
                            backgroundColor: const Color(0xFFFFF8F0),
                          ),
                          const _GroupDivider(),
                          _OvertimePayPeriodContent(
                            l10n: l10n,
                            salaryConfig: _salaryConfig,
                            onChanged: _refresh,
                            accentColor: const Color(0xFFE67E22),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final Widget child;

  const _SectionCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: child,
      ),
    );
  }
}

class _GroupDivider extends StatelessWidget {
  const _GroupDivider();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 14),
      child: Divider(
        height: 1,
        thickness: 1,
        color: AppColors.dividerDialog,
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final Color accentColor;

  const _SectionHeader({
    required this.title,
    required this.description,
    required this.icon,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 20, color: accentColor),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppText.sectionTitle.copyWith(
                  fontSize: 17,
                  color: AppColors.textPrimary,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: AppText.bodySecondary.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RangePreviewStrip extends StatelessWidget {
  final String label;
  final Color accentColor;
  final Color backgroundColor;

  const _RangePreviewStrip({
    required this.label,
    required this.accentColor,
    required this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: accentColor.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Icon(Icons.date_range_outlined, color: accentColor, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: AppText.body.copyWith(
                color: AppColors.textPrimary,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TypeSelectionList extends StatelessWidget {
  final AppLocalizations l10n;
  final PayPeriodConfig config;
  final List<PayPeriodType> types;
  final Future<void> Function(PayPeriodType type) onTypeSelected;
  final Color accentColor;

  const _TypeSelectionList({
    required this.l10n,
    required this.config,
    required this.types,
    required this.onTypeSelected,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final options = [
      _TypeOptionData(
        type: PayPeriodType.monthly,
        label: l10n.payPeriodTypeMonthly,
      ),
      _TypeOptionData(
        type: PayPeriodType.semiMonthly,
        label: l10n.payPeriodTypeSemiMonthly,
      ),
      _TypeOptionData(
        type: PayPeriodType.biweekly,
        label: l10n.payPeriodTypeBiweekly,
      ),
      _TypeOptionData(
        type: PayPeriodType.weekly,
        label: l10n.payPeriodTypeWeekly,
      ),
    ];

    return Column(
      children: [
        for (var i = 0; i < options.length; i++) ...[
          if (i > 0)
            const Divider(
              height: 1,
              thickness: 0.5,
              indent: 48,
              endIndent: 0,
              color: AppColors.dividerDialog,
            ),
          _TypeOptionTile(
            label: options[i].label,
            selected: config.type == options[i].type,
            enabled: types.contains(options[i].type),
            accentColor: accentColor,
            onTap: () => onTypeSelected(options[i].type),
          ),
        ],
      ],
    );
  }
}

class _TypeOptionData {
  final PayPeriodType type;
  final String label;

  const _TypeOptionData({
    required this.type,
    required this.label,
  });
}

class _TypeOptionTile extends StatelessWidget {
  final String label;
  final bool selected;
  final bool enabled;
  final Color accentColor;
  final VoidCallback onTap;

  const _TypeOptionTile({
    required this.label,
    required this.selected,
    required this.enabled,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: _RadioDot(
                  selected: selected && enabled,
                  accentColor: accentColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: AppText.listTitle.copyWith(
                    color: enabled
                        ? (selected ? accentColor : AppColors.textPrimary)
                        : AppColors.textTertiary,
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

class _RadioDot extends StatelessWidget {
  final bool selected;
  final Color accentColor;

  const _RadioDot({
    required this.selected,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? accentColor : const Color(0xFFD0D5DD),
          width: 2,
        ),
      ),
      child: selected
          ? Center(
              child: Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: accentColor,
                ),
              ),
            )
          : null,
    );
  }
}

class _SubSettingsContent extends StatelessWidget {
  final AppLocalizations l10n;
  final PayPeriodConfig config;
  final Future<void> Function() onChanged;

  const _SubSettingsContent({
    required this.l10n,
    required this.config,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return switch (config.type) {
      PayPeriodType.weekly => _WeeklySubSettings(
          l10n: l10n,
          config: config,
          onChanged: onChanged,
        ),
      PayPeriodType.biweekly => _BiweeklySubSettings(
          l10n: l10n,
          config: config,
          onChanged: onChanged,
        ),
      PayPeriodType.semiMonthly => Text(
          l10n.payPeriodSemiMonthlyDesc,
          style: AppText.bodySecondary.copyWith(
            color: AppColors.textSecondary,
            height: 1.4,
          ),
        ),
      PayPeriodType.monthly => _MonthlySubSettings(
          l10n: l10n,
          config: config,
          onChanged: onChanged,
        ),
    };
  }
}

class _WeeklySubSettings extends StatelessWidget {
  final AppLocalizations l10n;
  final PayPeriodConfig config;
  final Future<void> Function() onChanged;

  const _WeeklySubSettings({
    required this.l10n,
    required this.config,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.payPeriodWeekStartLabel,
          style: AppText.bodySecondary.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final weekday in const [
              DateTime.monday,
              DateTime.tuesday,
              DateTime.wednesday,
              DateTime.thursday,
              DateTime.friday,
              DateTime.saturday,
              DateTime.sunday,
            ])
              _WeekdayChip(
                label: _weekdayLabel(l10n, weekday),
                selected: config.weekStartWeekday == weekday,
                onTap: () async {
                  await SalaryConfig.savePayPeriodWeekStart(weekday);
                  await onChanged();
                },
              ),
          ],
        ),
      ],
    );
  }
}

class _WeekdayChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _WeekdayChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary.withValues(alpha: 0.12)
                : AppColors.backgroundLight,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
            ),
          ),
          child: Text(
            label,
            style: AppText.bodySecondary.copyWith(
              color: selected ? AppColors.primary : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _BiweeklySubSettings extends StatelessWidget {
  final AppLocalizations l10n;
  final PayPeriodConfig config;
  final Future<void> Function() onChanged;

  const _BiweeklySubSettings({
    required this.l10n,
    required this.config,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final anchor = config.biweeklyAnchor;
    final value = anchor == null
        ? l10n.payPeriodPickBiweeklyAnchor
        : _formatAnchorDate(anchor);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.payPeriodBiweeklyAnchorHint,
          style: AppText.bodySecondary.copyWith(
            color: AppColors.textSecondary,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 10),
        _SettingRow(
          value: value,
          highlighted: anchor != null,
          onTap: () async {
            final picked = await showAppDatePicker(
              context: context,
              initialDate: anchor ?? DateTime.now(),
              firstDate: DateTime(2000),
              lastDate: DateTime(2100),
            );
            if (picked != null) {
              await SalaryConfig.savePayPeriodBiweeklyAnchor(picked);
              await onChanged();
            }
          },
        ),
      ],
    );
  }
}

class _MonthlySubSettings extends StatelessWidget {
  final AppLocalizations l10n;
  final PayPeriodConfig config;
  final Future<void> Function() onChanged;

  const _MonthlySubSettings({
    required this.l10n,
    required this.config,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.dialogSetAttendanceDayDesc,
          style: AppText.bodySecondary.copyWith(
            color: AppColors.textSecondary,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 10),
        _SettingRow(
          value: attendanceCycleOptionLabel(l10n, config.monthlyStartDay),
          highlighted: true,
          onTap: () async {
            final picked = await showAttendanceDayPicker(
              context,
              current: config.monthlyStartDay,
            );
            if (picked != null) {
              await SalaryConfig.saveAttendanceDay(picked);
              await onChanged();
            }
          },
        ),
      ],
    );
  }
}

class _OvertimePayPeriodContent extends StatelessWidget {
  final AppLocalizations l10n;
  final Map<String, dynamic> salaryConfig;
  final Future<void> Function() onChanged;
  final Color accentColor;

  const _OvertimePayPeriodContent({
    required this.l10n,
    required this.salaryConfig,
    required this.onChanged,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final mode = SalaryConfig.getOvertimePeriodMode(salaryConfig);
    final salaryType = SalaryConfig.getPayPeriodType(salaryConfig);

    final options = <(OvertimePeriodMode, String)>[
      (OvertimePeriodMode.same, l10n.overtimePayPeriodModeSame),
      (OvertimePeriodMode.previous, l10n.overtimePayPeriodModePrevious),
      (OvertimePeriodMode.next, l10n.overtimePayPeriodModeNext),
      if (salaryType != PayPeriodType.semiMonthly)
        (OvertimePeriodMode.custom, l10n.overtimePayPeriodModeCustom),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < options.length; i++) ...[
          if (i > 0)
            const Divider(
              height: 1,
              thickness: 0.5,
              indent: 48,
              endIndent: 0,
              color: AppColors.dividerDialog,
            ),
          _TypeOptionTile(
            label: options[i].$2,
            selected: mode == options[i].$1,
            enabled: true,
            accentColor: accentColor,
            onTap: () async {
              if (options[i].$1 == OvertimePeriodMode.custom) {
                await _ensureOvertimeCustomDefaults(context, salaryType);
              }
              await SalaryConfig.saveOvertimePeriodMode(options[i].$1);
              await onChanged();
            },
          ),
        ],
        if (mode == OvertimePeriodMode.custom) ...[
          const _GroupDivider(),
          _OvertimeCustomSubSettings(
            l10n: l10n,
            salaryType: salaryType,
            salaryConfig: salaryConfig,
            onChanged: onChanged,
          ),
        ],
      ],
    );
  }

  Future<void> _ensureOvertimeCustomDefaults(
    BuildContext context,
    PayPeriodType salaryType,
  ) async {
    if (salaryType == PayPeriodType.biweekly) {
      final latest = await SalaryConfig.load();
      if (latest[SalaryConfig.overtimePayPeriodBiweeklyAnchor] == null &&
          SalaryConfig.getPayPeriodBiweeklyAnchor(latest) == null) {
        if (!context.mounted) return;
        final picked = await showAppDatePicker(
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
        );
        if (picked != null) {
          await SalaryConfig.saveOvertimePayPeriodBiweeklyAnchor(picked);
        }
      }
    }
  }
}

class _OvertimeCustomSubSettings extends StatelessWidget {
  final AppLocalizations l10n;
  final PayPeriodType salaryType;
  final Map<String, dynamic> salaryConfig;
  final Future<void> Function() onChanged;

  const _OvertimeCustomSubSettings({
    required this.l10n,
    required this.salaryType,
    required this.salaryConfig,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    switch (salaryType) {
      case PayPeriodType.monthly:
        return _OvertimeMonthlySubSettings(
          l10n: l10n,
          startDay: SalaryConfig.getOvertimeCustomMonthlyStartDay(salaryConfig),
          onChanged: onChanged,
        );
      case PayPeriodType.weekly:
        return _OvertimeWeeklySubSettings(
          l10n: l10n,
          weekStart: SalaryConfig.getOvertimePayPeriodWeekStart(salaryConfig),
          onChanged: onChanged,
        );
      case PayPeriodType.biweekly:
        return _OvertimeBiweeklySubSettings(
          l10n: l10n,
          anchor: SalaryConfig.getOvertimePayPeriodBiweeklyAnchor(salaryConfig),
          onChanged: onChanged,
        );
      case PayPeriodType.semiMonthly:
        return const SizedBox.shrink();
    }
  }
}

class _OvertimeMonthlySubSettings extends StatelessWidget {
  final AppLocalizations l10n;
  final int startDay;
  final Future<void> Function() onChanged;

  const _OvertimeMonthlySubSettings({
    required this.l10n,
    required this.startDay,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.overtimePayPeriodStartDesc,
          style: AppText.bodySecondary.copyWith(
            color: AppColors.textSecondary,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 10),
        _SettingRow(
          value: attendanceCycleOptionLabel(l10n, startDay),
          highlighted: true,
          onTap: () async {
            final picked = await showAttendanceDayPicker(
              context,
              current: startDay,
            );
            if (picked != null) {
              await SalaryConfig.saveOvertimePayPeriodStartDay(picked);
              await onChanged();
            }
          },
        ),
      ],
    );
  }
}

class _OvertimeWeeklySubSettings extends StatelessWidget {
  final AppLocalizations l10n;
  final int weekStart;
  final Future<void> Function() onChanged;

  const _OvertimeWeeklySubSettings({
    required this.l10n,
    required this.weekStart,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.payPeriodWeekStartLabel,
          style: AppText.bodySecondary.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final weekday in const [
              DateTime.monday,
              DateTime.tuesday,
              DateTime.wednesday,
              DateTime.thursday,
              DateTime.friday,
              DateTime.saturday,
              DateTime.sunday,
            ])
              _WeekdayChip(
                label: _weekdayLabel(l10n, weekday),
                selected: weekStart == weekday,
                onTap: () async {
                  await SalaryConfig.saveOvertimePayPeriodWeekStart(weekday);
                  await onChanged();
                },
              ),
          ],
        ),
      ],
    );
  }
}

class _OvertimeBiweeklySubSettings extends StatelessWidget {
  final AppLocalizations l10n;
  final DateTime? anchor;
  final Future<void> Function() onChanged;

  const _OvertimeBiweeklySubSettings({
    required this.l10n,
    required this.anchor,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final value = anchor == null
        ? l10n.payPeriodPickBiweeklyAnchor
        : _formatAnchorDate(anchor!);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.payPeriodBiweeklyAnchorHint,
          style: AppText.bodySecondary.copyWith(
            color: AppColors.textSecondary,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 10),
        _SettingRow(
          value: value,
          highlighted: anchor != null,
          onTap: () async {
            final picked = await showAppDatePicker(
              context: context,
              initialDate: anchor ?? DateTime.now(),
              firstDate: DateTime(2000),
              lastDate: DateTime(2100),
            );
            if (picked != null) {
              await SalaryConfig.saveOvertimePayPeriodBiweeklyAnchor(picked);
              await onChanged();
            }
          },
        ),
      ],
    );
  }
}

class _SettingRow extends StatelessWidget {
  final String value;
  final bool highlighted;
  final VoidCallback onTap;

  const _SettingRow({
    required this.value,
    required this.highlighted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.backgroundLight,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body.copyWith(
                    color: highlighted
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: Color(0xFFD0D5DD),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _weekdayLabel(AppLocalizations l10n, int weekday) {
  switch (weekday) {
    case DateTime.monday:
      return l10n.weekdayMon;
    case DateTime.tuesday:
      return l10n.weekdayTue;
    case DateTime.wednesday:
      return l10n.weekdayWed;
    case DateTime.thursday:
      return l10n.weekdayThu;
    case DateTime.friday:
      return l10n.weekdayFri;
    case DateTime.saturday:
      return l10n.weekdaySat;
    case DateTime.sunday:
      return l10n.weekdaySun;
    default:
      return l10n.weekdayMon;
  }
}

String _formatAnchorDate(DateTime date) {
  return DateFormat('yyyy/M/d').format(date);
}
