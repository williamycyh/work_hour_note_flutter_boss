import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';

import '../db/pref_helper.dart';
import '../pages/settings/country_select_page.dart';
import '../utils/app_colors.dart';
import '../utils/app_text.dart';
import '../utils/country_provider.dart';
import 'boss_company_config.dart';
import 'boss_company_settings_page.dart';
import 'boss_strings.dart';
import 'boss_workspace.dart';

/// 首次进入：公司设定弹窗（国家、店名、计薪方式、法定加班说明）。
Future<void> showBossCompanySetupDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const _BossCompanySetupDialog(),
  );
}

class _BossCompanySetupDialog extends StatefulWidget {
  const _BossCompanySetupDialog();

  @override
  State<_BossCompanySetupDialog> createState() => _BossCompanySetupDialogState();
}

class _BossCompanySetupDialogState extends State<_BossCompanySetupDialog> {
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
    // 切换国家后若不再支持月度阈值，退回普通月薪
    if (!_supportsThreshold && _payType == BossPayType.monthlyThreshold) {
      _selectPayType(BossPayType.monthly);
    } else {
      setState(() {});
    }
  }

  Future<void> _prefill() async {
    final name = await BossWorkspace.instance.storeName();
    final type = await BossCompanyConfig.payType();
    if (!mounted) return;
    setState(() {
      if (name.isNotEmpty) _nameController.text = name;
      if (type == BossPayType.monthlyThreshold && !_supportsThreshold) {
        _payType = BossPayType.monthly;
      } else if (type == BossPayType.daily) {
        _payType = BossPayType.hourly;
      } else {
        _payType = type;
      }
    });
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

  Future<void> _openCompanySettings() async {
    await PrefHelper()
        .setWorkSystemType(BossCompanyConfig.workSystemFor(_payType));
    if (!mounted) return;
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => BossCompanySettingsPage(
          initialName: _nameController.text,
          initialPayType: _payType,
        ),
      ),
    );
    if (!mounted) return;
    // 完整设定页保存后，同步回弹窗
    if (result == true) {
      final name = await BossWorkspace.instance.storeName();
      final type = await BossCompanyConfig.payType();
      if (!mounted) return;
      setState(() {
        _nameController.text = name;
        _payType = type == BossPayType.daily ? BossPayType.hourly : type;
        if (!_supportsThreshold &&
            _payType == BossPayType.monthlyThreshold) {
          _payType = BossPayType.monthly;
        }
      });
    }
  }

  Future<void> _finish() async {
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
      if (mounted) Navigator.of(context).pop();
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

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(s.companySetupTitle,
                    style: AppText.pageTitle.copyWith(fontSize: 18)),
                const SizedBox(height: 6),
                Text(s.companySetupSubtitle,
                    style: AppText.bodySecondary.copyWith(fontSize: 13)),
                const SizedBox(height: 16),

                // 国家／地区（复用设置页国家选择）
                Text(s.companyCountryLabel,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: _openCountrySelect,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE5E7EB)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              country.nativeName,
                              style: AppText.listTitle,
                            ),
                          ),
                          const Icon(Icons.chevron_right, color: Colors.grey),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                Text(s.companyNameLabel,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                TextField(
                  controller: _nameController,
                  autofocus: true,
                  textInputAction: TextInputAction.done,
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
                const SizedBox(height: 16),

                Text(s.payTypeLabel,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _PayChip(
                        label: s.payTypeMonthly,
                        selected: isMonthlyFamily,
                        onTap: () => _selectPayType(
                          _supportsThreshold &&
                                  _payType == BossPayType.monthlyThreshold
                              ? BossPayType.monthlyThreshold
                              : BossPayType.monthly,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _PayChip(
                        label: l10n.workSystemHourly,
                        selected: _payType == BossPayType.hourly,
                        onTap: () => _selectPayType(BossPayType.hourly),
                      ),
                    ),
                  ],
                ),

                // 月薪时：若地区支持月度阈值，用白话让老板选怎么算加班
                if (isMonthlyFamily && _supportsThreshold) ...[
                  const SizedBox(height: 12),
                  Text(s.monthlyPayModeLabel,
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  _PayOptionTile(
                    title: s.payModeDailyOtTitle,
                    subtitle: s.payModeDailyOtDesc,
                    selected: _payType == BossPayType.monthly,
                    onTap: () => _selectPayType(BossPayType.monthly),
                  ),
                  const SizedBox(height: 8),
                  _PayOptionTile(
                    title: s.payModeMonthEndOtTitle,
                    subtitle: s.payModeMonthEndOtDesc,
                    selected: _payType == BossPayType.monthlyThreshold,
                    onTap: () =>
                        _selectPayType(BossPayType.monthlyThreshold),
                  ),
                ],

                const SizedBox(height: 16),
                Text(s.overtimeSetupTitle,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Material(
                  color: const Color(0xFFF4F5FF),
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: _openCompanySettings,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.info_outline,
                              size: 18, color: AppColors.primary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.overtimeLegalDefault,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  s.overtimeLegalHint,
                                  style: AppText.bodySecondary
                                      .copyWith(fontSize: 12, height: 1.35),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  s.overtimeTapToEdit,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right,
                              color: AppColors.primary, size: 20),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _saving ? null : _finish,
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
                        : Text(s.companySetupFinish,
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PayChip extends StatelessWidget {
  const _PayChip({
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
          : Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          height: 44,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? AppColors.primary : const Color(0xFFE5E7EB),
              width: selected ? 2 : 1,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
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

class _PayOptionTile extends StatelessWidget {
  const _PayOptionTile({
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
          : Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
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
