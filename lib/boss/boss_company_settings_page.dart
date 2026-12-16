import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';

import '../db/pref_helper.dart';
import '../pages/settings/country_select_page.dart';
import '../utils/app_colors.dart';
import '../utils/app_text.dart';
import '../utils/country_provider.dart';
import '../widgets/salary_settings/salary_common_section.dart';
import 'boss_company_config.dart';
import 'boss_strings.dart';
import 'boss_workspace.dart';

/// 老板版公司设定页：上半是门店／计薪方式，下半是加班倍率（非个人版薪资页）。
class BossCompanySettingsPage extends StatefulWidget {
  const BossCompanySettingsPage({
    super.key,
    this.initialName,
    this.initialPayType,
  });

  final String? initialName;
  final BossPayType? initialPayType;

  @override
  State<BossCompanySettingsPage> createState() =>
      _BossCompanySettingsPageState();
}

class _BossCompanySettingsPageState extends State<BossCompanySettingsPage> {
  final _nameController = TextEditingController();
  BossPayType _payType = BossPayType.monthly;
  String? _nameError;
  bool _saving = false;

  bool get _supportsThreshold => BossCompanyConfig.supportsMonthlyThreshold();

  @override
  void initState() {
    super.initState();
    CountryProvider.instance.addListener(_onCountryChanged);
    _prefill();
  }

  void _onCountryChanged() {
    if (!mounted) return;
    if (!_supportsThreshold && _payType == BossPayType.monthlyThreshold) {
      _selectPayType(BossPayType.monthly);
    } else {
      setState(() {});
    }
  }

  Future<void> _prefill() async {
    final name =
        widget.initialName ?? await BossWorkspace.instance.storeName();
    final type = widget.initialPayType ?? await BossCompanyConfig.payType();
    if (!mounted) return;
    setState(() {
      _nameController.text = name;
      if (type == BossPayType.monthlyThreshold && !_supportsThreshold) {
        _payType = BossPayType.monthly;
      } else if (type == BossPayType.daily) {
        _payType = BossPayType.hourly;
      } else {
        _payType = type;
      }
    });
    await PrefHelper()
        .setWorkSystemType(BossCompanyConfig.workSystemFor(_payType));
  }

  @override
  void dispose() {
    CountryProvider.instance.removeListener(_onCountryChanged);
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _selectPayType(BossPayType type) async {
    setState(() => _payType = type);
    await PrefHelper()
        .setWorkSystemType(BossCompanyConfig.workSystemFor(type));
  }

  Future<void> _openCountrySelect() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const CountrySelectPage()),
    );
    if (mounted) setState(() {});
  }

  Future<void> _save({bool pop = true}) async {
    final s = BossStrings.of(context);
    if (_nameController.text.trim().isEmpty) {
      setState(() => _nameError = s.companyNameRequired);
      return;
    }
    setState(() => _saving = true);
    try {
      await BossCompanyConfig.saveAndApply(
        companyName: _nameController.text,
        payType: _payType,
      );
      await BossWorkspace.instance.setStoreName(_nameController.text.trim());
      if (pop && mounted) Navigator.of(context).pop(true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = BossStrings.of(context);
    final l10n = AppLocalizations.of(context)!;
    final country = CountryProvider.instance.country;
    final isMonthlyFamily = _payType == BossPayType.monthly ||
        _payType == BossPayType.monthlyThreshold;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.primary,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.backgroundCanvas,
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          title: Text(s.companySettingsTitle),
          centerTitle: true,
        ),
        body: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                children: [
                  Text(s.companySetupSectionBasics,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  _Card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(s.companyCountryLabel,
                            style: const TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        _NavRow(
                          value: country.nativeName,
                          onTap: _openCountrySelect,
                        ),
                        const SizedBox(height: 14),
                        Text(s.companyNameLabel,
                            style: const TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _nameController,
                          decoration: InputDecoration(
                            hintText: s.storeNameHint,
                            errorText: _nameError,
                            isDense: true,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onChanged: (_) {
                            if (_nameError != null) {
                              setState(() => _nameError = null);
                            }
                          },
                        ),
                        const SizedBox(height: 14),
                        Text(s.payTypeLabel,
                            style: const TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: _Chip(
                                label: s.payTypeMonthly,
                                selected: isMonthlyFamily,
                                onTap: () => _selectPayType(
                                  _supportsThreshold &&
                                          _payType ==
                                              BossPayType.monthlyThreshold
                                      ? BossPayType.monthlyThreshold
                                      : BossPayType.monthly,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _Chip(
                                label: l10n.workSystemHourly,
                                selected: _payType == BossPayType.hourly,
                                onTap: () =>
                                    _selectPayType(BossPayType.hourly),
                              ),
                            ),
                          ],
                        ),
                        if (isMonthlyFamily && _supportsThreshold) ...[
                          const SizedBox(height: 12),
                          Text(s.monthlyPayModeLabel,
                              style: const TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 8),
                          _OptionTile(
                            title: s.payModeDailyOtTitle,
                            subtitle: s.payModeDailyOtDesc,
                            selected: _payType == BossPayType.monthly,
                            onTap: () =>
                                _selectPayType(BossPayType.monthly),
                          ),
                          const SizedBox(height: 8),
                          _OptionTile(
                            title: s.payModeMonthEndOtTitle,
                            subtitle: s.payModeMonthEndOtDesc,
                            selected:
                                _payType == BossPayType.monthlyThreshold,
                            onTap: () => _selectPayType(
                                BossPayType.monthlyThreshold),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(s.overtimeSetupTitle,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  Text(s.overtimeLegalHint,
                      style: AppText.bodySecondary.copyWith(fontSize: 12)),
                  const SizedBox(height: 12),
                  const _Card(
                    child: SalaryCommonSection(),
                  ),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: SizedBox(
                  height: 50,
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _saving ? null : () => _save(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: _saving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : Text(s.save,
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w600)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: child,
    );
  }
}

class _NavRow extends StatelessWidget {
  const _NavRow({required this.value, required this.onTap});
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.backgroundCanvas,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              Expanded(child: Text(value, style: AppText.listTitle)),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? AppColors.primary.withValues(alpha: 0.08)
          : AppColors.backgroundCanvas,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          height: 42,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? AppColors.primary : const Color(0xFFE5E7EB),
              width: selected ? 2 : 1,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: selected ? AppColors.primary : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? AppColors.primary.withValues(alpha: 0.08)
          : AppColors.backgroundCanvas,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? AppColors.primary : const Color(0xFFE5E7EB),
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_off,
                size: 20,
                color: selected ? AppColors.primary : Colors.grey,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: selected
                            ? AppColors.primary
                            : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: AppText.bodySecondary
                          .copyWith(fontSize: 12, height: 1.35),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
