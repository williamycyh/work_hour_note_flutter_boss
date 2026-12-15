import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';

import '../../utils/app_colors.dart';
import '../../utils/app_text.dart';
import '../../utils/break_deduction_config.dart';
import '../../utils/country_provider.dart';

class BreakDeductionSettingsPage extends StatefulWidget {
  const BreakDeductionSettingsPage({super.key});

  @override
  State<BreakDeductionSettingsPage> createState() =>
      _BreakDeductionSettingsPageState();
}

class _BreakDeductionSettingsPageState extends State<BreakDeductionSettingsPage> {
  BreakDeductionMode _mode = BreakDeductionMode.custom;
  List<BreakDeductionRule> _rules = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await BreakDeductionConfig.ensureLoaded();
    if (!mounted) return;
    setState(() {
      _mode = BreakDeductionConfig.mode;
      _rules = BreakDeductionConfig.rules.map((r) => r.copyWith()).toList();
      if (_mode == BreakDeductionMode.custom && _rules.isEmpty) {
        _rules = [
          const BreakDeductionRule(hours: 4, minutes: 30),
          const BreakDeductionRule(hours: 8, minutes: 60),
        ];
      }
      _loading = false;
    });
  }

  Future<void> _persist() async {
    await BreakDeductionConfig.save(mode: _mode, rules: _rules);
  }

  void _setMode(BreakDeductionMode mode) {
    setState(() {
      _mode = mode;
      if (mode == BreakDeductionMode.custom && _rules.isEmpty) {
        final defaults =
            BreakDeductionConfig.legalDefaultsFor(CountryProvider.instance.country);
        _rules = defaults.isNotEmpty
            ? defaults.map((r) => r.copyWith()).toList()
            : const [
                BreakDeductionRule(hours: 4, minutes: 30),
                BreakDeductionRule(hours: 8, minutes: 60),
              ];
      }
    });
    _persist();
  }

  Future<void> _editRule(int index) async {
    final l10n = AppLocalizations.of(context)!;
    final rule = _rules[index];
    final hoursController = TextEditingController(
      text: _formatNum(rule.hours),
    );
    final minutesController = TextEditingController(
      text: rule.minutes.toString(),
    );

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.backgroundWhite,
        title: Text(l10n.breakDeductionEditRule),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: hoursController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: l10n.breakDeductionWorkFull,
                suffixText: l10n.suffixHours,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: minutesController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: l10n.breakDeductionDeduct,
                suffixText: l10n.suffixMinute,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.btnCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.btnSave),
          ),
        ],
      ),
    );

    if (ok != true || !mounted) return;

    final hours = double.tryParse(hoursController.text.trim());
    final minutes = int.tryParse(minutesController.text.trim());
    if (hours == null || hours <= 0 || minutes == null || minutes < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.breakDeductionInvalidRule)),
      );
      return;
    }

    setState(() {
      _rules[index] = BreakDeductionRule(hours: hours, minutes: minutes);
      _rules.sort((a, b) => a.hours.compareTo(b.hours));
    });
    await _persist();
  }

  void _addRule() {
    if (_rules.length >= BreakDeductionConfig.maxRules) return;
    final nextHours = _rules.isEmpty
        ? 4.0
        : (_rules.last.hours + 2).clamp(1.0, 24.0);
    setState(() {
      _rules.add(BreakDeductionRule(hours: nextHours, minutes: 30));
      _rules.sort((a, b) => a.hours.compareTo(b.hours));
    });
    _persist();
  }

  void _removeRule(int index) {
    if (_rules.length <= 1) return;
    setState(() => _rules.removeAt(index));
    _persist();
  }

  String _formatNum(double v) {
    if (v == v.roundToDouble()) return v.toInt().toString();
    return v.toString();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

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
            l10n.breakDeductionTitle,
            style: AppText.pageTitle.copyWith(color: Colors.white),
          ),
          centerTitle: true,
          elevation: 0,
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.symmetric(vertical: 12),
                children: [
                  _card(
                    child: Column(
                      children: [
                        RadioListTile<BreakDeductionMode>(
                          title: Text(l10n.attendanceRestNoDeduct),
                          value: BreakDeductionMode.none,
                          groupValue: _mode,
                          activeColor: AppColors.primary,
                          onChanged: (v) {
                            if (v != null) _setMode(v);
                          },
                        ),
                        const Divider(height: 1, indent: 16, endIndent: 16),
                        RadioListTile<BreakDeductionMode>(
                          title: Text(l10n.breakDeductionCustomRules),
                          value: BreakDeductionMode.custom,
                          groupValue: _mode,
                          activeColor: AppColors.primary,
                          onChanged: (v) {
                            if (v != null) _setMode(v);
                          },
                        ),
                      ],
                    ),
                  ),
                  if (_mode == BreakDeductionMode.custom) ...[
                    const SizedBox(height: 12),
                    _card(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                            child: Text(
                              l10n.breakDeductionCustomRules,
                              style: AppText.listTitle.copyWith(
                                fontSize: 15,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          for (var i = 0; i < _rules.length; i++) ...[
                            if (i > 0)
                              const Divider(height: 1, indent: 20, endIndent: 0),
                            _ruleRow(context, i),
                          ],
                          if (_rules.length < BreakDeductionConfig.maxRules)
                            ListTile(
                              leading: const Icon(
                                Icons.add_circle_outline,
                                color: AppColors.primary,
                              ),
                              title: Text(
                                l10n.breakDeductionAddRule,
                                style: AppText.button.copyWith(
                                  color: AppColors.primary,
                                ),
                              ),
                              onTap: _addRule,
                            ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                      child: Text(
                        l10n.breakDeductionHint,
                        style: AppText.bodySecondary.copyWith(
                          color: const Color(0xFF888888),
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
      ),
    );
  }

  Widget _ruleRow(BuildContext context, int index) {
    final l10n = AppLocalizations.of(context)!;
    final rule = _rules[index];
    final hoursText = _formatNum(rule.hours);

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      title: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 4,
        runSpacing: 4,
        children: [
          Text(l10n.breakDeductionWorkFull),
          Text(
            hoursText,
            style: AppText.sectionTitle.copyWith(color: AppColors.primary),
          ),
          Text(l10n.suffixHours),
          Text(l10n.breakDeductionDeduct),
          Text(
            '${rule.minutes}',
            style: AppText.sectionTitle.copyWith(color: AppColors.primary),
          ),
          Text(l10n.suffixMinute),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_rules.length > 1)
            IconButton(
              icon: const Icon(Icons.remove_circle_outline, color: Colors.grey),
              onPressed: () => _removeRule(index),
            ),
          const Icon(Icons.chevron_right, color: Colors.black54),
        ],
      ),
      onTap: () => _editRule(index),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      color: Colors.white,
      child: child,
    );
  }
}
