import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';

import '../../utils/app_colors.dart';
import '../../utils/app_text.dart';
import '../../db/pref_helper.dart';
import '../../region/region_factory.dart';
import '../../utils/attendance_config.dart';
import '../../utils/dialog_field_config.dart';
import '../../utils/shift_reminder_scheduler.dart';
import '../../utils/work_system_constants.dart';
import 'shift_management_page.dart';
import 'work_schedule_settings_page.dart';

/// 设置首页弹窗中哪些项目显示的页面
class DialogItemSettingsPage extends StatefulWidget {
  const DialogItemSettingsPage({super.key});

  @override
  State<DialogItemSettingsPage> createState() => _DialogItemSettingsPageState();
}

class _DialogItemSettingsPageState extends State<DialogItemSettingsPage> {
  final PrefHelper _prefHelper = PrefHelper();

  /// 配置项 key 列表（仅針對「非請假模式」的項目）
  final List<String> _settingKeys = const [
    DialogFieldConfig.showWorkDayType,
    // 上下班時間：用一個開關控制（僅綜合工時模式）
    DialogFieldConfig.showStartEndTime,
    DialogFieldConfig.showDuration, // 工作時長/加班時長
    DialogFieldConfig.showJobName, // 工作名稱（僅時薪制）
    DialogFieldConfig.showOvertimeWage,
    DialogFieldConfig.showRemark,
    DialogFieldConfig.showTip,
    DialogFieldConfig.showShift, // 班次選擇（所有制度可選，默認關閉）
    DialogFieldConfig.showRequiredHours, // 應上班時數（所有制度可選，默認關閉）
    DialogFieldConfig.autoPrefillLastRecord, // 自動帶入上一條記錄（三種模式均默認關）
  ];

  /// 當前開關值（統一由 _loadPrefs 讀取後賦值）
  final Map<String, bool> _values = {};

  bool _isLoading = true;
  int _workSystemType = WorkSystemConstants.monthlySalaryOvertimeOnly;
  bool _overtimeByEndTimeEnabled = false;
  String _clockOutTime = '18:00';

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final workSystemType = await _prefHelper.getWorkSystemType();
    final attendanceConfig = await AttendanceConfig.load();
    await DialogFieldConfig.load();
    _workSystemType = workSystemType;
    _applyWorkScheduleFromConfig(attendanceConfig);

    // 各工時制度的默認顯示配置（避免不同制度混在一個 map 裡用條件分支）
    final dayTypeDefault = RegionFactory.current.defaultShowWorkDayType;
    final Map<String, bool> defaultValuesOvertimeOnly = {
      DialogFieldConfig.showWorkDayType: dayTypeDefault,
      DialogFieldConfig.showStartEndTime: false,
      DialogFieldConfig.showDuration: true,
      DialogFieldConfig.showJobName: false,
      DialogFieldConfig.showOvertimeWage: true,
      DialogFieldConfig.showRemark: true,
      DialogFieldConfig.showTip: false,
      DialogFieldConfig.showShift: false,
      DialogFieldConfig.showRequiredHours: false,
      DialogFieldConfig.autoPrefillLastRecord: false,
    };
    final Map<String, bool> defaultValuesHourlyWage = {
      DialogFieldConfig.showWorkDayType: dayTypeDefault,
      DialogFieldConfig.showStartEndTime: false,
      DialogFieldConfig.showDuration: true,
      DialogFieldConfig.showJobName: true,
      DialogFieldConfig.showOvertimeWage: true,
      DialogFieldConfig.showRemark: true,
      DialogFieldConfig.showTip: RegionFactory.current.defaultShowTip,
      DialogFieldConfig.showShift: false,
      DialogFieldConfig.showRequiredHours: false,
      DialogFieldConfig.autoPrefillLastRecord: false,
    };
    final Map<String, bool> defaultValuesFullTimeRecord = {
      DialogFieldConfig.showWorkDayType: dayTypeDefault,
      DialogFieldConfig.showStartEndTime: false,
      DialogFieldConfig.showDuration: true,
      DialogFieldConfig.showJobName: false,
      DialogFieldConfig.showOvertimeWage: true,
      DialogFieldConfig.showRemark: true,
      DialogFieldConfig.showTip: false,
      DialogFieldConfig.showShift: false,
      DialogFieldConfig.showRequiredHours: false,
      DialogFieldConfig.autoPrefillLastRecord: false,
    };
    final Map<String, bool> defaultValuesMonthlyThreshold = {
      DialogFieldConfig.showWorkDayType: dayTypeDefault,
      DialogFieldConfig.showStartEndTime: true,
      DialogFieldConfig.showDuration: true,
      DialogFieldConfig.showJobName: false,
      DialogFieldConfig.showOvertimeWage: false,
      DialogFieldConfig.showRemark: true,
      DialogFieldConfig.showTip: false,
      DialogFieldConfig.showShift: false,
      DialogFieldConfig.showRequiredHours: false,
      DialogFieldConfig.autoPrefillLastRecord: false,
    };

    final Map<String, bool> defaultValues =
        workSystemType == WorkSystemConstants.hourlyWage
            ? defaultValuesHourlyWage
            : workSystemType == WorkSystemConstants.fullTimeRecord
                ? defaultValuesFullTimeRecord
                : workSystemType == WorkSystemConstants.monthlyThresholdOvertime
                    ? defaultValuesMonthlyThreshold
                    : defaultValuesOvertimeOnly;

    setState(() {
      for (final key in _settingKeys) {
        final stored = prefs.getBool(key);

        // 工作時長/加班時長：不管之前存了什麼，一律強制為 true（必選）
        if (key == DialogFieldConfig.showDuration ||
            key == DialogFieldConfig.showOvertimeWage) {
          _values[key] = true;
          prefs.setBool(key, true);
        } else {
          _values[key] = stored ?? (defaultValues[key] ?? true);
        }
      }
      _isLoading = false;
    });
  }

  void _applyWorkScheduleFromConfig(Map<String, dynamic> config) {
    _overtimeByEndTimeEnabled =
        AttendanceConfig.getOvertimeByEndTimeEnabled(config);
    _clockOutTime = AttendanceConfig.getClockOutTime(config);
  }

  Future<void> _updateValue(String key, bool value) async {
    setState(() {
      _values[key] = value;
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  Future<void> _setOvertimeByEndTimeEnabled(bool value) async {
    await AttendanceConfig.saveOvertimeByEndTimeEnabled(value);
    if (value) {
      await DialogFieldConfig.saveShowStartEndTime(true);
    }
    if (!mounted) return;
    setState(() {
      _overtimeByEndTimeEnabled = value;
      if (value) {
        _values[DialogFieldConfig.showStartEndTime] = true;
      }
    });

    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const WorkScheduleSettingsPage()),
    );
    if (!mounted) return;

    final config = await AttendanceConfig.load();
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _applyWorkScheduleFromConfig(config);
      _values[DialogFieldConfig.showStartEndTime] =
          prefs.getBool(DialogFieldConfig.showStartEndTime) ??
              (_values[DialogFieldConfig.showStartEndTime] ?? false);
    });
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
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          l10n.dialogSettingsTitle,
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
                : ListView(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    children: [
                      _buildSection(_buildDisplaySettingItems(l10n)),
                      const SizedBox(height: 12),
                      _buildSection(_buildBehaviorSettingItems(l10n)),
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 8),
                        child: Text(
                          l10n.dialogSettingsHint,
                          style: AppText.caption.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  /// 彈窗欄位顯示開關
  List<Widget> _buildDisplaySettingItems(AppLocalizations l10n) {
    final List<Widget> items = [];
    void addItem(Widget w) {
      if (items.isNotEmpty) items.add(_buildDivider());
      items.add(w);
    }

    // 1. 工作日類型（所有模式都有）
    addItem(
      _buildSwitchTile(
        title: l10n.labelWorkDayType,
        keyName: DialogFieldConfig.showWorkDayType,
        subtitle: l10n.dialogSubtitleWorkDayType,
      ),
    );

    // 2. 上下班時間（所有模式都有，但僅綜合工時模式默認開啟）
    addItem(
      _buildSwitchTile(
        title: l10n.labelStartEndTime,
        keyName: DialogFieldConfig.showStartEndTime,
        subtitle: l10n.dialogSubtitleStartEndTime,
      ),
    );

    // 3. 工作名稱（僅時薪制）
    if (_workSystemType == WorkSystemConstants.hourlyWage) {
      addItem(
        _buildSwitchTile(
          title: l10n.labelJobName,
          keyName: DialogFieldConfig.showJobName,
          subtitle: l10n.dialogSubtitleJobName,
        ),
      );
    }

    // 4. 班次選擇（所有制度可選，默認關閉）
    addItem(
      _buildSwitchTile(
        title: l10n.dialogSelectShift,
        keyName: DialogFieldConfig.showShift,
        subtitle: l10n.dialogSubtitleShift,
      ),
    );

    // 5. 應上班時數（所有制度可選，默認關閉）
    addItem(
      _buildSwitchTile(
        title: l10n.labelRequiredHours,
        keyName: DialogFieldConfig.showRequiredHours,
        subtitle: l10n.dialogSubtitleRequiredHours,
      ),
    );

    // 7. 工作時長/加班時長（所有模式都有，但標題不同）
    final durationTitle =
        _workSystemType == WorkSystemConstants.monthlySalaryOvertimeOnly
            ? l10n.labelDurationOvertime // 記加班：顯示「加班時長」
            : l10n.labelWorkHours; // 其他：顯示「工作時長」
    final durationSubtitle =
        _workSystemType == WorkSystemConstants.monthlySalaryOvertimeOnly
            ? l10n.dialogSubtitleDurationOvertime
            : l10n.dialogSubtitleDurationWork;
    addItem(
      _buildSwitchTile(
        title: durationTitle,
        keyName: DialogFieldConfig.showDuration,
        subtitle: durationSubtitle,
      ),
    );

    // 8. 加班費（月度加班计算模式不在单日显示）
    if (_workSystemType != WorkSystemConstants.monthlyThresholdOvertime) {
      final String overtimeWageSubtitle =
          _workSystemType == WorkSystemConstants.hourlyWage
              ? l10n.dialogSubtitleOvertimeWage
                  // 时薪制：文案从「加班费」替换为「收入」（仅 UI 文本，不动逻辑）
                  .replaceAll('加班费', l10n.labelIncome)
                  .replaceAll('加班費', l10n.labelIncome)
                  .replaceAll(RegExp(r'overtime wage', caseSensitive: false),
                      l10n.labelIncome)
              : l10n.dialogSubtitleOvertimeWage;

      addItem(
        _buildSwitchTile(
          // 时薪制下：此处展示名称改为「收入」（仅 UI 文案）
          title: _workSystemType == WorkSystemConstants.hourlyWage
              ? l10n.labelIncome
              : l10n.labelOvertimeWage,
          keyName: DialogFieldConfig.showOvertimeWage,
          subtitle: overtimeWageSubtitle,
        ),
      );
    }

    // 9. 備註（所有模式都有）
    addItem(
      _buildSwitchTile(
        title: l10n.labelRemark,
        keyName: DialogFieldConfig.showRemark,
        subtitle: l10n.dialogSubtitleRemark,
      ),
    );

    // 10. 小費（支持的地区，如美国；各工时制度均可开关，仅时薪默认开）
    if (RegionFactory.current.supportsTipField) {
      addItem(
        _buildSwitchTile(
          title: l10n.labelTip,
          keyName: DialogFieldConfig.showTip,
          subtitle: l10n.dialogSubtitleTip,
        ),
      );
    }

    return items;
  }

  /// 行為與管理（非欄位顯示）
  List<Widget> _buildBehaviorSettingItems(AppLocalizations l10n) {
    final List<Widget> items = [];
    void addItem(Widget w) {
      if (items.isNotEmpty) items.add(_buildDivider());
      items.add(w);
    }

    if (_workSystemType != WorkSystemConstants.hourlyWage &&
        _workSystemType != WorkSystemConstants.monthlyThresholdOvertime &&
        RegionFactory.current.supportsOvertimeByEndTime) {
      addItem(
        ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
          title: Text(
            l10n.workScheduleOvertimeByEndTime,
            style: AppText.listTitle,
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              l10n.dialogSubtitleOvertimeByEndTime(_clockOutTime),
              style: AppText.caption.copyWith(color: AppColors.textSecondary),
            ),
          ),
          trailing: Switch(
            value: _overtimeByEndTimeEnabled,
            onChanged: _setOvertimeByEndTimeEnabled,
            activeColor: AppColors.primary,
          ),
        ),
      );
    }

    addItem(
      _buildSwitchTile(
        title: l10n.dialogAutoPrefillLastRecord,
        keyName: DialogFieldConfig.autoPrefillLastRecord,
        subtitle: l10n.dialogSubtitleAutoPrefillLastRecord,
      ),
    );

    addItem(
      ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        title: Text(
          l10n.shiftManagementTitle,
          style: AppText.listTitle,
        ),
        trailing: const Icon(
          Icons.chevron_right,
          color: Color(0xFFD0D5DD),
          size: 20,
        ),
        onTap: () async {
          await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const ShiftManagementPage(),
            ),
          );
          if (!mounted) return;
          await ShiftReminderScheduler.reschedule(context);
        },
      ),
    );

    return items;
  }

  Widget _buildSwitchTile({
    required String title,
    required String keyName,
    String? subtitle,
  }) {
    // 工作時長/加班費 為必選項，開關不可關閉
    final bool isRequired = keyName == DialogFieldConfig.showDuration ||
        keyName == DialogFieldConfig.showOvertimeWage;
    final bool value = _values[keyName] ?? false;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      title: Text.rich(
        TextSpan(
          children: [
            if (isRequired)
              TextSpan(
                text: '* ',
                style: AppText.listTitle.copyWith(color: Colors.red),
              ),
            TextSpan(
              text: title,
              style: AppText.listTitle,
            ),
          ],
        ),
      ),
      subtitle: subtitle != null
          ? Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                subtitle,
                style: AppText.caption.copyWith(color: AppColors.textSecondary),
              ),
            )
          : null,
      trailing: Switch(
        value: value,
        onChanged: (val) {
          if (isRequired) {
            // 必選項：不允許關閉，強制保持為 true
            if (!val) return;
            _updateValue(keyName, true);
          } else {
            _updateValue(keyName, val);
          }
        },
        activeColor: AppColors.primary,
      ),
      enabled: true,
    );
  }

  Widget _buildSection(List<Widget> children) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 0),
      decoration: const BoxDecoration(
        color: Colors.white,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: children,
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(
      height: 1,
      thickness: 0.5,
      indent: 20,
      endIndent: 0,
      color: Color(0xFFEEEEEE),
    );
  }
}
