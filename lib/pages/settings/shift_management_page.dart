import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/app_localizations.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_text.dart';
import '../../utils/shift_reminder_scheduler.dart';
import '../../utils/shift_store.dart';
import '../../widgets/app_pick_helpers.dart';
import '../../widgets/record_color_picker.dart';

/// 班次管理頁面
/// 1. 顯示當前所有班次（預設 6 個：早/中/晚/夜/休息/日班）並可新增自定義班次
/// 2. 可勾選哪些班次會出現在首頁彈窗（最多 6 個）
/// 3. 可為每個班次設定默認上下班時間（選班別時自動帶入）
class ShiftManagementPage extends StatefulWidget {
  const ShiftManagementPage({super.key});

  @override
  State<ShiftManagementPage> createState() => _ShiftManagementPageState();
}

class _ShiftManagementPageState extends State<ShiftManagementPage> {
  final List<String> _allShiftIds = [];
  final Set<String> _enabledShiftIds = {};
  ShiftConfig? _config;
  bool _isLoading = true;
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    _loadShifts();
  }

  Future<void> _loadShifts() async {
    final config = await ShiftStore.load(context);

    setState(() {
      _config = config;
      _allShiftIds
        ..clear()
        ..addAll(config.allShiftIds);
      _enabledShiftIds
        ..clear()
        ..addAll(config.enabledShiftIds);
      _isLoading = false;
    });
  }

  Future<void> _saveShifts() async {
    final prefs = await SharedPreferences.getInstance();
    final config = _config;
    if (config == null) return;
    await ShiftStore.save(
      prefs,
      config.copyWith(
        allShiftIds: List<String>.from(_allShiftIds),
        enabledShiftIds: _enabledShiftIds.toList(),
      ),
    );
    _hasChanges = true;
  }

  void _popPage() {
    Navigator.pop(context, _hasChanges);
  }

  Future<void> _toggleEnabled(String shiftId, bool value) async {
    if (value) {
      // 開啟：若已達 6 個，禁止再選
      if (_enabledShiftIds.length >= 6) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.shiftMaxShifts),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }
      setState(() {
        _enabledShiftIds.add(shiftId);
      });
    } else {
      setState(() {
        _enabledShiftIds.remove(shiftId);
      });
    }
    await _saveShifts();
  }

  Future<void> _addShift() async {
    final controller = TextEditingController();
    final l10n = AppLocalizations.of(context)!;

    await showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: AppColors.backgroundWhite,
          title: Text(
            l10n.shiftAddTitle,
            style: AppText.sectionTitle.copyWith(color: AppColors.primary),
          ),
          content: TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: l10n.shiftAddHint,
              border: const OutlineInputBorder(),
              isDense: true,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.btnCancel),
            ),
            TextButton(
              onPressed: () async {
                final name = controller.text.trim();
                if (name.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l10n.shiftNameEmpty),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                  return;
                }
                final config = _config;
                if (config == null) return;
                final existingNames = _allShiftIds
                    .map((id) => ShiftStore.labelForId(l10n, config, id))
                    .toSet();
                if (existingNames.contains(name)) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l10n.shiftNameExists),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                  return;
                }
                setState(() {
                  final newId =
                      'custom_${DateTime.now().millisecondsSinceEpoch}';
                  _allShiftIds.add(newId);
                  _config = config.copyWith(
                    customShiftNames: {
                      ...config.customShiftNames,
                      newId: name,
                    },
                  );
                  if (_enabledShiftIds.length < 6) {
                    _enabledShiftIds.add(newId);
                  }
                });
                await _saveShifts();
                Navigator.pop(ctx);
              },
              child: Text(l10n.btnSave),
            ),
          ],
        );
      },
    );
  }

  Future<void> _pickShiftColor(String shiftId) async {
    final config = _config;
    if (config == null) return;

    final picked = await showRecordColorPickerDialog(
      context,
      currentColor: ShiftStore.colorForId(config, shiftId),
    );
    if (picked == null || !mounted) return;

    setState(() {
      _config = config.copyWith(
        shiftColorValues: {
          ...config.shiftColorValues,
          shiftId: picked.value,
        },
      );
    });
    await _saveShifts();
  }

  String _defaultTimeSubtitle(
    AppLocalizations l10n,
    ShiftConfig config,
    String shiftId,
  ) {
    final start = ShiftStore.defaultStartTimeForId(config, shiftId);
    final end = ShiftStore.defaultEndTimeForId(config, shiftId);
    if (start == null && end == null) {
      return l10n.shiftSetDefaultTime;
    }
    final startText =
        start == null ? '--:--' : ShiftStore.formatTimeOfDay(start);
    final endText = end == null ? '--:--' : ShiftStore.formatTimeOfDay(end);
    return '$startText – $endText';
  }

  Future<void> _editDefaultTimes(String shiftId) async {
    final config = _config;
    if (config == null) return;
    final l10n = AppLocalizations.of(context)!;
    var start = ShiftStore.defaultStartTimeForId(config, shiftId);
    var end = ShiftStore.defaultEndTimeForId(config, shiftId);

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setLocal) {
            String label(TimeOfDay? t) => t == null
                ? l10n.hintClickToSelect
                : ShiftStore.formatTimeOfDay(t);
            return AlertDialog(
              backgroundColor: AppColors.backgroundWhite,
              title: Text(
                l10n.shiftDefaultTimeTitle,
                style: AppText.sectionTitle.copyWith(color: AppColors.primary),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.shiftDefaultTimeHint,
                    style: AppText.bodySecondary.copyWith(
                      color: const Color(0xFF6B7280),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.labelClockInTime),
                    trailing: Text(
                      label(start),
                      style: AppText.listTitle,
                    ),
                    onTap: () async {
                      final picked = await showAppTimePicker(
                        context: ctx,
                        initialTime: start ?? const TimeOfDay(hour: 9, minute: 0),
                      );
                      if (picked == null) return;
                      setLocal(() => start = picked);
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.labelClockOutTime),
                    trailing: Text(
                      label(end),
                      style: AppText.listTitle,
                    ),
                    onTap: () async {
                      final picked = await showAppTimePicker(
                        context: ctx,
                        initialTime:
                            end ?? const TimeOfDay(hour: 18, minute: 0),
                      );
                      if (picked == null) return;
                      setLocal(() => end = picked);
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    setLocal(() {
                      start = null;
                      end = null;
                    });
                  },
                  child: Text(l10n.shiftClearDefaultTime),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(l10n.btnCancel),
                ),
                TextButton(
                  onPressed: () async {
                    final starts = Map<String, String>.from(
                      config.shiftDefaultStartTimes,
                    );
                    final ends = Map<String, String>.from(
                      config.shiftDefaultEndTimes,
                    );
                    if (start == null) {
                      starts.remove(shiftId);
                    } else {
                      starts[shiftId] = ShiftStore.formatTimeOfDay(start!);
                    }
                    if (end == null) {
                      ends.remove(shiftId);
                    } else {
                      ends[shiftId] = ShiftStore.formatTimeOfDay(end!);
                    }
                    setState(() {
                      _config = config.copyWith(
                        shiftDefaultStartTimes: starts,
                        shiftDefaultEndTimes: ends,
                      );
                    });
                    await _saveShifts();
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: Text(l10n.btnSave),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: _popPage,
        ),
        title: Text(
          l10n.shiftManagementTitle,
          style: AppText.pageTitle.copyWith(color: Colors.white),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: Column(
        children: [
          const Divider(
            height: 1,
            thickness: 1,
            color: AppColors.dividerNav,
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: _allShiftIds.length,
                    itemBuilder: (context, index) {
                      final config = _config!;
                      final shiftId = _allShiftIds[index];
                      final name = ShiftStore.labelForId(l10n, config, shiftId);
                      final bool enabled = _enabledShiftIds.contains(shiftId);
                      final bool canDelete =
                          !ShiftStore.builtinIds.contains(shiftId);
                      final hasTime =
                          ShiftStore.defaultStartTimeForId(config, shiftId) !=
                                  null ||
                              ShiftStore.defaultEndTimeForId(config, shiftId) !=
                                  null;

                      return Column(
                        children: [
                          ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 4),
                            onTap: () => _editDefaultTimes(shiftId),
                            title: Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    name,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppText.listTitle.copyWith(
                                      color: const Color(0xFF111827),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => _pickShiftColor(shiftId),
                                  child: Container(
                                    width: 18,
                                    height: 18,
                                    decoration: BoxDecoration(
                                      color:
                                          ShiftStore.colorForId(config, shiftId)
                                              .withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(
                                        color: ShiftStore.colorForId(
                                            config, shiftId),
                                        width: 1,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                _defaultTimeSubtitle(l10n, config, shiftId),
                                style: AppText.bodySecondary.copyWith(
                                  color: hasTime
                                      ? AppColors.primary
                                      : const Color(0xFF9CA3AF),
                                ),
                              ),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (canDelete)
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      size: 24,
                                      color: AppColors.textTertiary,
                                    ),
                                    onPressed: () async {
                                      await ShiftReminderScheduler
                                          .cancelForShift(shiftId);
                                      if (!mounted) return;
                                      setState(() {
                                        _enabledShiftIds.remove(shiftId);
                                        _allShiftIds.removeAt(index);
                                        final cfg = _config;
                                        if (cfg != null) {
                                          final newNames =
                                              Map<String, String>.from(
                                                  cfg.customShiftNames)
                                                ..remove(shiftId);
                                          final newColors =
                                              Map<String, int>.from(
                                                  cfg.shiftColorValues)
                                                ..remove(shiftId);
                                          final newStarts =
                                              Map<String, String>.from(cfg
                                                  .shiftDefaultStartTimes)
                                                ..remove(shiftId);
                                          final newEnds =
                                              Map<String, String>.from(
                                                  cfg.shiftDefaultEndTimes)
                                                ..remove(shiftId);
                                          _config = cfg.copyWith(
                                            customShiftNames: newNames,
                                            shiftColorValues: newColors,
                                            shiftDefaultStartTimes: newStarts,
                                            shiftDefaultEndTimes: newEnds,
                                          );
                                        }
                                      });
                                      await _saveShifts();
                                    },
                                  ),
                                Checkbox(
                                  value: enabled,
                                  activeColor: AppColors.primary,
                                  onChanged: (v) async {
                                    if (v == null) return;
                                    await _toggleEnabled(shiftId, v);
                                  },
                                ),
                              ],
                            ),
                          ),
                          const Divider(
                            height: 1,
                            thickness: 0.5,
                            indent: 20,
                            endIndent: 20,
                            color: AppColors.divider,
                          ),
                        ],
                      );
                    },
                  ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: _addShift,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  icon: const Icon(Icons.add, size: 20),
                  label: Text(
                    l10n.shiftAddTitle,
                    style: AppText.button,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
