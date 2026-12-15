import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import '../utils/app_colors.dart';
import '../models/work_record.dart';
import '../utils/work_day_type_constants.dart';
import '../utils/number_format_helper.dart';

import '../region/region_factory.dart';

/// 應上班時數：四捨五入到兩位小數（7.25 → 7.25，8.256 → 8.26）
double roundRequiredHours(double hours) => NumberFormatHelper.roundHours(hours);

/// 資料庫分鐘 → 小時（兩位小數）
double requiredHoursFromMinutes(int minutes) =>
    roundRequiredHours(minutes / 60.0);

/// 小時 → 資料庫分鐘（先四捨五入到兩位小時再換算）
int requiredHoursToMinutes(double hours) =>
    (roundRequiredHours(hours) * 60).round();

/// 有效应上班：填了几小时用几小时，没填按日类型默认。
double getRequiredHours(int workDayType, double? hours) =>
    RegionFactory.current.getRequiredHours(
      workDayType: workDayType,
      hours: hours,
    );

/// 应上班存库分钟数（委托当前国家 [RegionModule]）。
int? saveRequiredHours(int workDayType, double? hours) =>
    RegionFactory.current.saveRequiredHours(
      workDayType: workDayType,
      hours: hours,
    );

/// 复制上一条：仅当上一条日类型与当天一致时带入应上班。
double? requiredHoursFromPrefillIfSameDayType({
  required WorkRecord prefill,
  required int todayWorkDayType,
}) {
  if (prefill.requiredHours == null) return null;
  final prefillType = prefill.workDayType ?? WorkDayTypeConstants.normalDay;
  if (prefillType != todayWorkDayType) return null;
  return requiredHoursFromMinutes(prefill.requiredHours!);
}

/// 應上班時數顯示：整數不帶小數（8），否則最多兩位並去掉尾零（8.5、7.25）
String formatRequiredHours(double hours) =>
    NumberFormatHelper.formatDisplayHours(hours);

/// 通用「應上班時數」選擇器
///
/// 用法：
/// ```dart
/// final picked = await showRequiredHoursPicker(context, current: _requiredHours);
/// if (picked != null) setState(() => _requiredHours = picked);
/// ```
Future<double?> showRequiredHoursPicker(
  BuildContext context, {
  required double? current,
}) async {
  return showDialog<double>(
    context: context,
    builder: (ctx) => _RequiredHoursPickerDialog(current: current),
  );
}

class _RequiredHoursPickerDialog extends StatefulWidget {
  const _RequiredHoursPickerDialog({required this.current});

  final double? current;

  @override
  State<_RequiredHoursPickerDialog> createState() =>
      _RequiredHoursPickerDialogState();
}

class _RequiredHoursPickerDialogState
    extends State<_RequiredHoursPickerDialog> {
  // 5 列 × 3 行 = 15 個選項（0～14 小時）
  static const _options = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14];

  late double? _selected;
  final _controller = TextEditingController();
  String? _inputError;

  /// 格式化顯示（最多兩位小數）
  static String _fmt(double h) => formatRequiredHours(h);

  @override
  void initState() {
    super.initState();
    _selected =
        widget.current != null ? roundRequiredHours(widget.current!) : null;
    // 若目前值不在預設選項內，預填到輸入框
    if (_selected != null && !_options.contains(_selected!)) {
      _controller.text = _fmt(_selected!);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _confirm(double hours) async {
    final value = roundRequiredHours(hours);
    Navigator.of(context).pop(value);
  }

  void _submitManual() {
    final text = _controller.text.trim();
    final raw = double.tryParse(text);
    if (raw == null || raw < 0) {
      setState(() => _inputError = AppLocalizations.of(context)!.errorRequiredHoursPositive);
      return;
    }
    // 只保留兩位小數（例如 7.256 → 7.26）
    final value = roundRequiredHours(raw);
    _confirm(value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      backgroundColor: AppColors.backgroundWhite,
      title: Text(l10n.labelRequiredHours),
      titlePadding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      contentPadding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── 說明文字 ──
            Text(
              l10n.hintRequiredHoursSubtitle,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF888888),
              ),
            ),
            const SizedBox(height: 14),
            // ── 預設選項 ──
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                mainAxisSpacing: 12,
                crossAxisSpacing: 10,
                childAspectRatio: 1.3,
              ),
              itemCount: _options.length,
              itemBuilder: (_, index) {
                final hours = _options[index];
                final isSelected =
                    _selected != null && roundRequiredHours(_selected!) == hours;
                return GestureDetector(
                  onTap: () => _confirm(hours.toDouble()),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 120),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary
                          : const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$hours',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: isSelected
                            ? Colors.white
                            : const Color(0xFF333333),
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            // ── 手動輸入 ──
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      hintText: AppLocalizations.of(context)!.hintCustomHours,
                      errorText: _inputError,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide:
                            const BorderSide(color: Color(0xFFD1D5DB)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: AppColors.primary),
                      ),
                    ),
                    onChanged: (_) {
                      if (_inputError != null) {
                        setState(() => _inputError = null);
                      }
                    },
                    onSubmitted: (_) => _submitManual(),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  height: 40,
                  child: ElevatedButton(
                    onPressed: _submitManual,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                    ),
                    child: Text(AppLocalizations.of(context)!.btnConfirm),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            l10n.btnCancel,
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
