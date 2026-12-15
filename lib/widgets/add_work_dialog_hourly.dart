import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/work_record.dart';
import '../db/pref_helper.dart';
import '../pages/settings/dialog_item_settings_page.dart';
import '../utils/dialog_field_config.dart';
import '../utils/work_system_constants.dart';
import '../utils/work_day_type_constants.dart';
import '../region/region_factory.dart';
import '../utils/app_colors.dart';
import '../utils/app_text.dart';
import '../utils/work_day_type_helper.dart';
import '../widgets/money_amount_text_field.dart';
import '../utils/number_format_helper.dart';
import '../widgets/duration_picker_widget.dart';
import '../widgets/remark_dialog.dart';
import '../pages/settings/hourly_wage_list_page.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import '../utils/toast_helper.dart';
import '../utils/work_record_prefill_helper.dart';
import '../utils/job_color_helper.dart';
import '../widgets/record_color_picker.dart';
import '../widgets/app_pick_helpers.dart';
import '../utils/shift_store.dart';
import '../widgets/required_hours_picker.dart';
import '../utils/schedule_store.dart';
import '../utils/shift_work_fill.dart';
import '../utils/clocking_config.dart';
import '../utils/add_work_dialog_utils.dart';
import 'work_day_type_calculation_section.dart';

class AddWorkDialogHourly extends StatefulWidget {
  final DateTime? initialDate;
  final WorkRecord? record;
  final TimeOfDay? initialEndTime;
  /// 补打下班：仅从 prefs 预填上班时间，下班由用户填写。
  final bool loadClockInFromPrefs;

  const AddWorkDialogHourly({
    super.key,
    this.initialDate,
    this.record,
    this.initialEndTime,
    this.loadClockInFromPrefs = false,
  });

  @override
  State<AddWorkDialogHourly> createState() => _AddWorkDialogHourlyState();
}

class _AddWorkDialogHourlyState extends State<AddWorkDialogHourly> {
  final PrefHelper _prefHelper = PrefHelper();
  late String _workDuration;
  late String _remark;
  String? _selectedJobId;
  String? _selectedJobName;
  double? _selectedJobAgreedWage;
  double? _selectedJobOvertimeBaseWage;
  double? _selectedJobDailyWage;
  double? _selectedJobStandardHours;
  List<Map<String, dynamic>> _hourlyWageJobs = [];
  bool _isLoadingJobs = true;
  List<WorkRecord>? _prefillRecords;
  bool _hasPrefillApplied = false;
  WorkRecord? _autoPrefillRecord;
  final String _currencySymbol = RegionFactory.current.currencySymbol;
  int _workDayType =
      WorkDayTypeConstants.normalDay; // 1: 平日, 2: 休息日, 3: 休假日, 4: 例假日
  double? _normalWage;
  double? _overtimeWage;
  double? _lateNightWage;
  String? _normalWageFormula;
  String? _overtimeWageFormula;
  String _lateNightDuration = '0'; // 深夜劳动时长（JP / KO 等地区）
  TimeOfDay? _startTime; // 开始时间
  TimeOfDay? _endTime; // 结束时间

  /// 当前记录日期（可与 initialDate 不同：用户点击顶部日期修改）
  late DateTime _selectedRecordDate;

  // 时薪制排班选择：内部使用稳定 shiftId；显示名称来自 l10n/customName
  String? _selectedShiftId;
  String? _legacyShiftLabel; // 兼容旧记录：record.shiftText 仍可能是文案
  ShiftConfig? _shiftConfig;

  // 手動選擇的顏色（點擊頂部色塊切換），優先級最高
  Color? _manualColor;
  bool _isManualColorChosen = false;

  OverlayEntry? _overlayEntry;

  String _formatAmount(double value) => NumberFormatHelper.formatAmount(value);

  /// 编辑已有记录：始终可保存（数据以记录 + 当前表单为准）。
  /// 新建：须配置至少一份「时薪工作」，且等工作列表加载完。
  bool get _canSaveRecord {
    if (widget.record != null) return true;
    return !_isLoadingJobs && _hourlyWageJobs.isNotEmpty;
  }

  // 弹窗展示设定：控制各项是否显示（仅影响「非请假模式」）
  bool _showWorkDayType = false;
  bool _showStartEndTime = true;
  bool _showJobName = true; // 工作名稱（僅時薪制）
  bool _showDuration = true;
  bool _showOvertimeWage = true;
  bool _showRemarkItem = true;
  bool _showTipItem = false;
  bool _showShift = false; // 班次選擇（可由「彈窗顯示設定」控制是否顯示）
  double? _requiredHours;
  bool _showRequiredHours = false; // 應上班時數（默認不顯示，可在設定中開啟）
  double? _tip;

  void _openDialogItemSettings() {
    Navigator.of(context)
        .push(
      MaterialPageRoute(
        builder: (_) => const DialogItemSettingsPage(),
      ),
    )
        .then((_) {
      // 返回後重新讀取設定並刷新當前彈窗
      _loadDialogItemVisibility();
    });
  }

  @override
  void initState() {
    super.initState();
    final base = widget.record?.date ?? widget.initialDate ?? DateTime.now();
    _selectedRecordDate = DateTime(base.year, base.month, base.day);
    _loadInitialData();
    _loadDialogItemVisibility();

    if (widget.record != null) {
      // 若已有存儲的顏色，恢復到頂部色塊
      if (widget.record!.colorValue != null) {
        _manualColor = Color(widget.record!.colorValue!);
        _isManualColorChosen = false;
      }
      final minutes = widget.record!.duration;
      _workDuration = AddWorkDialogUtils.minutesToDurationString(minutes);
      _remark = widget.record!.remark;
      _workDayType =
          widget.record!.workDayType ?? WorkDayTypeConstants.normalDay;
      if (widget.record!.requiredHours != null) {
        _requiredHours =
            requiredHoursFromMinutes(widget.record!.requiredHours!);
      }
      // 恢复工作（优先 jobId，其次工作名）和时薪
      _selectedJobId = widget.record!.jobId;
      if (widget.record!.jobname != null) {
        _selectedJobName = widget.record!.jobname;
        if (widget.record!.hourlyWage != null) {
          _selectedJobAgreedWage = widget.record!.hourlyWage;
        }
        if (widget.record!.overtimeHourlyWage != null) {
          _selectedJobOvertimeBaseWage = widget.record!.overtimeHourlyWage;
        }
        if (_selectedJobAgreedWage == null ||
            _selectedJobOvertimeBaseWage == null ||
            (_selectedJobId == null || _selectedJobId!.isEmpty)) {
          _loadJobInfo(
            widget.record!.jobname!,
            jobId: widget.record!.jobId,
          );
        }
      }
      // 完整恢复工资字段到 state
      _normalWage = widget.record!.normalWage;
      _overtimeWage = widget.record!.overtimeWage;
      _lateNightWage = widget.record!.lateNightWage;
      _normalWageFormula = widget.record!.normalWageFormula;
      _overtimeWageFormula = widget.record!.overtimeWageFormula;
      _tip = widget.record!.tip;
      if (widget.record!.lateNightDuration != null) {
        _lateNightDuration = AddWorkDialogUtils.minutesToDurationString(
            widget.record!.lateNightDuration!);
      }

      // 恢復班次選擇
      _legacyShiftLabel = widget.record!.shiftText;

      // 恢复开始时间和结束时间（如果存在且不为空）
      final recordStartTime = widget.record!.startTime;
      final recordEndTime = widget.record!.endTime;
      // 检查时间是否有效（不是 0:0）
      if (recordStartTime.hour != 0 || recordStartTime.minute != 0) {
        _startTime = recordStartTime;
      }
      // 如果传入了初始下班时间（更新打卡时），优先使用传入的时间
      if (widget.initialEndTime != null) {
        _endTime = widget.initialEndTime;
        // 延迟执行，等待 _loadInitialData 完成，然后重新计算
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _calculateWorkDurationFromTime();
        });
      } else if (recordEndTime.hour != 0 || recordEndTime.minute != 0) {
        _endTime = recordEndTime;
      }
    } else {
      _workDuration = '0';
      _remark = '';
      _requiredHours = null;

      if (widget.initialEndTime != null) {
        _syncWorkDayTypeAndRequiredHours();
        _endTime = widget.initialEndTime;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _loadClockInTimeAndCalculate();
        });
      } else if (widget.loadClockInFromPrefs) {
        _syncWorkDayTypeAndRequiredHours();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _loadClockInTimeAndCalculate();
        });
      }
    }
  }

  String _formatHours(double h) =>
      h % 1 == 0 ? h.toInt().toString() : h.toStringAsFixed(1);

  void _applyFullAttendance() {
    final stdHours = _selectedJobStandardHours!;
    final minutes = (stdHours * 60).round();
    setState(() {
      _workDuration = AddWorkDialogUtils.minutesToDurationString(minutes);
    });
    _recalculateWages();
  }

  void _applyJobSelection(Map<String, dynamic> job) {
    _selectedJobId = job['id']?.toString();
    _selectedJobName = job['name'] as String?;
    _selectedJobAgreedWage =
        (job['agreedHourlyWage'] ?? job['wage'] ?? 0.0).toDouble();
    _selectedJobOvertimeBaseWage =
        (job['overtimeBaseHourlyWage'] ?? _selectedJobAgreedWage).toDouble();
    _selectedJobDailyWage = (job['dailyWage'] as num?)?.toDouble();
    _selectedJobStandardHours = (job['standardHoursPerDay'] as num?)?.toDouble();
    // 日薪工作：自动预填标准工时
    if ((_selectedJobDailyWage ?? 0) > 0 &&
        (_selectedJobStandardHours ?? 0) > 0) {
      _requiredHours = _selectedJobStandardHours;
    }
  }

  void _applyAutoPrefillForCurrentJob({required bool showToast}) {
    _applyLastRecordPrefillForCurrentJob(showToast: showToast);
  }

  /// 返回 true 表示已用排班的默认工时填上工作时数。
  Future<bool> _applySchedulePrefill() async {
    if (widget.record != null ||
        widget.initialEndTime != null ||
        widget.loadClockInFromPrefs) {
      return false;
    }
    final prefill = await ScheduleStore.prefillFor(_selectedRecordDate);
    if (!mounted || prefill == null) return false;
    final holiday = RegionFactory.current.isHoliday(_selectedRecordDate);
    final filledDuration = !prefill.rest && prefill.minutes > 0;
    setState(() {
      if (prefill.rest) {
        _workDayType = holiday
            ? WorkDayTypeConstants.publicHoliday
            : WorkDayTypeConstants.scheduledOff;
        _requiredHours = null;
        _selectedShiftId = null;
        _workDuration = '0';
        _startTime = null;
        _endTime = null;
      } else {
        if (holiday) {
          _workDayType = WorkDayTypeConstants.publicHoliday;
        }
        _selectedShiftId =
            prefill.shiftId != null && prefill.shiftId!.isNotEmpty
            ? prefill.shiftId
            : null;
        if (prefill.minutes > 0) {
          _requiredHours = requiredHoursFromMinutes(prefill.minutes);
          // 有班别时，工时和上下班由 [_applyShiftDefaultTimes] 填。
          if (_selectedShiftId == null || _selectedShiftId!.isEmpty) {
            _workDuration = AddWorkDialogUtils.minutesToDurationString(
              prefill.minutes,
            );
            _startTime = null;
            _endTime = null;
          }
        }
      }
    });
    if (prefill.rest || filledDuration) _recalculateWages();
    return filledDuration;
  }

  /// 带入上一条记录（自动/手动共用）；成功返回 true。
  Future<bool> _applyLastRecordPrefillForCurrentJob({
    required bool showToast,
    bool reloadPool = false,
    bool requireEnabled = true,
  }) async {
    if (widget.record != null) return false;
    if (widget.initialEndTime != null) return false;
    if (widget.loadClockInFromPrefs) return false;
    if (_hourlyWageJobs.isEmpty) return false;

    if (reloadPool) {
      _prefillRecords = await WorkRecordPrefillHelper.loadRecentPrefillPool(
        _prefHelper,
        requireEnabled: requireEnabled,
      );
      if (!mounted) return false;
    }

    final includeJobFields = _hourlyWageJobs.length <= 1;
    final pool = _prefillRecords;

    if (pool == null || pool.isEmpty) {
      await _syncWorkDayTypeAndRequiredHours();
      return false;
    }

    WorkRecord? prefill;
    if (includeJobFields) {
      prefill = WorkRecordPrefillHelper.findRecentRecord(pool);
    } else {
      final jobName = _selectedJobName?.trim();
      if (jobName != null && jobName.isNotEmpty) {
        prefill = WorkRecordPrefillHelper.findRecentRecord(
          pool,
          jobName: jobName,
        );
      }
    }

    if (!mounted) return false;
    if (prefill == null) {
      if (pool.isNotEmpty) {
        setState(() {
          _hasPrefillApplied = false;
          _autoPrefillRecord = null;
          _startTime = null;
          _endTime = null;
          _workDuration = '0';
          _normalWage = null;
          _overtimeWage = null;
          _lateNightWage = null;
          _normalWageFormula = null;
          _overtimeWageFormula = null;
          _requiredHours = null;
          _legacyShiftLabel = null;
          _selectedShiftId = null;
        });
      }
      await _syncWorkDayTypeAndRequiredHours();
      _recalculateWages();
      return false;
    }

    final record = prefill;
    _autoPrefillRecord = record;
    setState(() {
      _hasPrefillApplied = true;
      _applyPrefillFromLastRecord(
        record,
        includeJobFields: includeJobFields,
      );
      _restoreShiftFromLegacyLabel();
    });
    await _syncWorkDayTypeAndRequiredHours(prefill: record);
    _recalculateWages();

    if (showToast && mounted) {
      WorkRecordPrefillHelper.maybeShowPrefillToast(context);
    }
    return true;
  }

  Future<void> _handlePrefillOrClear() async {
    if (widget.record != null ||
        widget.initialEndTime != null ||
        widget.loadClockInFromPrefs) {
      return;
    }
    if (_hasPrefillApplied) {
      _clearPrefilledData();
      return;
    }
    final applied = await _applyLastRecordPrefillForCurrentJob(
      showToast: false,
      reloadPool: true,
      requireEnabled: false,
    );
    if (!mounted) return;
    if (applied) {
      await WorkRecordPrefillHelper.maybeShowCopyLastRecordSuccessToast(
        context,
      );
    } else {
      ToastHelper.show(
        context,
        AppLocalizations.of(context)!.copyLastRecordNotFoundToast,
      );
    }
  }

  void _clearPrefilledData() {
    setState(() {
      _hasPrefillApplied = false;
      _autoPrefillRecord = null;
      _startTime = null;
      _endTime = null;
      _workDuration = '0';
      _lateNightDuration = '0';
      _normalWage = null;
      _overtimeWage = null;
      _normalWageFormula = null;
      _overtimeWageFormula = null;
      _tip = null;
      _requiredHours = null;
      _legacyShiftLabel = null;
      _selectedShiftId = null;
      _manualColor = null;
      _isManualColorChosen = false;
    });
    _syncWorkDayTypeAndRequiredHours();
    _recalculateWages();
  }

  void _applyPrefillFromLastRecord(
    WorkRecord prefill, {
    bool includeJobFields = true,
  }) {
    _startTime = prefill.startTime;
    _endTime = prefill.endTime;
    _workDuration =
        AddWorkDialogUtils.minutesToDurationString(prefill.duration);
    _lateNightDuration = prefill.lateNightDuration != null
        ? AddWorkDialogUtils.minutesToDurationString(prefill.lateNightDuration!)
        : '0';
    _legacyShiftLabel = prefill.shiftText;
    _selectedShiftId = null;
    if (prefill.colorValue != null) {
      _manualColor = Color(prefill.colorValue!);
      _isManualColorChosen = false;
    }
    if (includeJobFields && prefill.jobname != null) {
      _selectedJobName = prefill.jobname;
      _selectedJobId = prefill.jobId;
      _selectedJobAgreedWage = prefill.hourlyWage;
      _selectedJobOvertimeBaseWage = prefill.overtimeHourlyWage;
      if (_selectedJobAgreedWage == null ||
          _selectedJobOvertimeBaseWage == null ||
          (_selectedJobId == null || _selectedJobId!.isEmpty)) {
        _loadJobInfo(prefill.jobname!, jobId: prefill.jobId);
      }
    }
    _normalWage = null;
    _overtimeWage = null;
    _normalWageFormula = null;
    _overtimeWageFormula = null;
  }

  void _restoreShiftFromLegacyLabel() {
    final cfg = _shiftConfig;
    final legacyLabel = _legacyShiftLabel;
    if (cfg == null ||
        legacyLabel == null ||
        legacyLabel.isEmpty ||
        _selectedShiftId != null) {
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    final inferredId =
        AddWorkDialogUtils.inferShiftIdFromLabel(cfg, l10n, legacyLabel);
    if (inferredId != null) {
      _selectedShiftId = inferredId;
    }
  }

  /// 加载「弹窗展示设定」对首页弹窗的影响
  Future<void> _loadDialogItemVisibility() async {
    final config = await DialogFieldConfig.load();

    final bool showWorkDayType = DialogFieldConfig.getShowWorkDayType(config) ??
        RegionFactory.current.defaultShowWorkDayType;
    final bool showJobName = DialogFieldConfig.getShowJobName(config) ?? true;
    final bool showDuration = DialogFieldConfig.getShowDuration(config) ?? true;
    final bool showOvertimeWage =
        DialogFieldConfig.getShowOvertimeWage(config) ?? true;
    final bool showRemark = DialogFieldConfig.getShowRemark(config) ?? true;
    final bool showTip = RegionFactory.current.supportsTipField &&
        (DialogFieldConfig.getShowTip(config) ??
            RegionFactory.current.defaultShowTip);
    final bool showShift = DialogFieldConfig.getShowShift(config) ?? false;
    final bool showRequiredHours =
        DialogFieldConfig.getShowRequiredHours(config);
    // 新版：使用合併的「上下班時間」開關；若沒有，兼容舊的 start/end 任一為 true
    final bool? startEndCombined =
        DialogFieldConfig.getShowStartEndTime(config);
    final bool legacyStart = DialogFieldConfig.getShowStartTime(config);
    final bool legacyEnd = DialogFieldConfig.getShowEndTime(config);
    final bool showStartEnd =
        startEndCombined ?? (legacyStart || legacyEnd || false);

    if (!mounted) return;

    setState(() {
      _showWorkDayType = showWorkDayType;
      _showJobName = showJobName;
      _showDuration = showDuration;
      _showOvertimeWage = showOvertimeWage;
      _showRemarkItem = showRemark;
      _showTipItem = showTip;
      _showStartEndTime = showStartEnd;
      _showShift = showShift;
      _showRequiredHours = showRequiredHours;
    });
  }

  // 从 SharedPreferences 读取上班打卡时间并自动计算
  Future<void> _loadClockInTimeAndCalculate() async {
    final prefs = await SharedPreferences.getInstance();
    final dateKey = '${_selectedRecordDate.year.toString().padLeft(4, '0')}-'
        '${_selectedRecordDate.month.toString().padLeft(2, '0')}-'
        '${_selectedRecordDate.day.toString().padLeft(2, '0')}';
    final clockInStr = prefs.getString(ClockingConfig.clockInKey(dateKey));

    if (clockInStr != null && clockInStr.isNotEmpty) {
      // 解析上班时间
      final parts = clockInStr.split(':');
      final h = int.tryParse(parts[0]) ?? 0;
      final m = int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0;
      _startTime = TimeOfDay(hour: h, minute: m);

      // 有下班时间时再计算工作时长
      if (_endTime != null) {
        _calculateWorkDurationFromTime();
      } else if (mounted) {
        setState(() {});
      }
    }
  }

  // 根据开始和结束时间计算工作时长
  void _calculateWorkDurationFromTime() {
    if (_startTime != null && _endTime != null) {
      final effectiveMinutes =
          AddWorkDialogUtils.calcWorkMinutesFromTime(_startTime!, _endTime!);
      if (mounted) {
        setState(() {
          _workDuration =
              AddWorkDialogUtils.minutesToDurationString(effectiveMinutes);
          if (RegionFactory.current.isLateNightOvertimeEnabled(
            jobId: _selectedJobId,
            jobName: _selectedJobName,
          )) {
            final window = RegionFactory.current.lateNightWindowMinutesFor(
              jobId: _selectedJobId,
              jobName: _selectedJobName,
            );
            final lnMinutes = AddWorkDialogUtils.calcLateNightMinutesFromTime(
              _startTime!,
              _endTime!,
              nightStartMinutes: window.startMinutes,
              nightEndMinutes: window.endMinutes,
            );
            _lateNightDuration =
                AddWorkDialogUtils.minutesToDurationString(lnMinutes);
          }
        });
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _recalculateWages();
        });
      }
    }
  }

  Map<String, dynamic>? _jobMapForSelectedId() {
    final id = _selectedJobId;
    if (id == null || _hourlyWageJobs.isEmpty) return null;
    for (final j in _hourlyWageJobs) {
      if (j['id'] == id) return j;
    }
    return null;
  }

  /// 當前選中工作在列表中的下標（用於默認色按「第幾個工作」取色）。
  int _listIndexForSelectedJob() {
    final id = _selectedJobId;
    if (id != null) {
      for (var i = 0; i < _hourlyWageJobs.length; i++) {
        if (_hourlyWageJobs[i]['id'] == id) return i;
      }
    }
    final name = _selectedJobName;
    if (name != null && name.trim().isNotEmpty) {
      final t = name.trim();
      for (var i = 0; i < _hourlyWageJobs.length; i++) {
        final n = (_hourlyWageJobs[i]['name'] as String?)?.trim();
        if (n == t) return i;
      }
    }
    return 0;
  }

  /// 取得當前記錄在彈窗頂部顯示的顏色
  Color _getCurrentRecordColor() {
    if (_isManualColorChosen && _manualColor != null) {
      return _manualColor!;
    }
    final cfg = _shiftConfig;
    if (_selectedShiftId != null &&
        _selectedShiftId!.isNotEmpty &&
        cfg != null) {
      return ShiftStore.colorForId(cfg, _selectedShiftId!);
    }
    if (_selectedJobName != null && _selectedJobName!.isNotEmpty) {
      final jm = _jobMapForSelectedId();
      final idx = _listIndexForSelectedJob();
      return JobColorHelper.getColorForJobMap(jm, idx);
    }
    return AppColors.primary;
  }

  /// 顶部色块颜色选择弹窗
  Future<void> _showColorPickerDialog() async {
    final picked =
        await showRecordColorPickerDialog(context, currentColor: _manualColor);
    if (picked != null && mounted) {
      setState(() {
        _manualColor = picked;
        _isManualColorChosen = true;
      });
    }
  }

  /// 统一重算工资：通过 RegionModule 计算，不再直接依赖任何地区的计算类。
  void _recalculateWages() {
    if (_selectedJobAgreedWage == null ||
        _selectedJobOvertimeBaseWage == null) {
      return;
    }
    final totalHours = AddWorkDialogUtils.durationStringToHours(_workDuration);
    final lateNightHours =
        AddWorkDialogUtils.durationStringToHours(_lateNightDuration);
    final result = RegionFactory.current.calculateHourlyWage(
      workDayType: _workDayType,
      totalHours: totalHours,
      agreedHourlyWage: _selectedJobAgreedWage!,
      overtimeBaseHourlyWage: _selectedJobOvertimeBaseWage,
      normalHours: getRequiredHours(_workDayType, _requiredHours),
      lateNightHours: lateNightHours,
      record: widget.record,
      date: _selectedRecordDate,
      jobId: _selectedJobId,
      jobName: _selectedJobName,
    );
    double normalWage = result['normalWage'] as double? ?? 0.0;
    String? normalWageFormula = result['normalWageFormula'] as String?;
    final isDailyJob = (_selectedJobDailyWage ?? 0) > 0 &&
        (_selectedJobStandardHours ?? 0) > 0;
    // 日薪覆盖仅限平日：休息日/假日的工资已由地区算法放入 overtimeWage，不叠加
    if (isDailyJob && _workDayType == WorkDayTypeConstants.normalDay) {
      final stdHours = _selectedJobStandardHours!;
      final dailyWage = _selectedJobDailyWage!;
      if (totalHours <= 0) {
        normalWage = 0.0;
      } else if (totalHours >= stdHours) {
        normalWage = dailyWage;
      } else {
        normalWage = NumberFormatHelper.roundAmount(
            (totalHours / stdHours) * dailyWage);
      }
      normalWageFormula = NumberFormatHelper.formatAmount(normalWage);
    }

    if (!mounted) return;
    setState(() {
      _normalWage = normalWage;
      _overtimeWage = result['overtimeWage'] as double? ?? 0.0;
      _lateNightWage = result['lateNightWage'] as double?;
      _normalWageFormula = normalWageFormula;
      _overtimeWageFormula = result['overtimeWageFormula'] as String?;
    });
  }

  void _applyWorkDayTypeChange(int type) {
    if (_workDayType == type) return;
    setState(() {
      _workDayType = type;
      // 日薪工作：始终维持标准工时，不受日类型切换影响
      if ((_selectedJobDailyWage ?? 0) > 0 &&
          (_selectedJobStandardHours ?? 0) > 0) {
        _requiredHours = _selectedJobStandardHours;
      } else {
        _requiredHours = null;
      }
    });
    _recalculateWages();
  }

  /// 按当天日期检测日类型；复制上一条时仅日类型一致才带入应上班。
  Future<void> _syncWorkDayTypeAndRequiredHours({WorkRecord? prefill}) async {
    final type = await WorkDayTypeHelper.detectWorkDayType(_selectedRecordDate);
    if (!mounted) return;
    setState(() {
      _workDayType = type;
      _requiredHours = prefill != null
          ? requiredHoursFromPrefillIfSameDayType(
              prefill: prefill,
              todayWorkDayType: type,
            )
          : null;
      // 日薪工作：应上班工时始终由工作的标准工时决定，不受 prefill 影响
      if ((_selectedJobDailyWage ?? 0) > 0 &&
          (_selectedJobStandardHours ?? 0) > 0) {
        _requiredHours = _selectedJobStandardHours;
      }
    });
  }

  Future<void> _loadInitialData({bool showPrefillToast = true}) async {
    if (widget.record == null &&
        widget.initialEndTime == null &&
        !widget.loadClockInFromPrefs) {
      _prefillRecords =
          await WorkRecordPrefillHelper.loadRecentPrefillPool(_prefHelper);
    }

    final jobs = await _prefHelper.getHourlyWageJobs();
    final shiftConfig = await ShiftStore.load(context);

    Map<String, dynamic>? initialJob;
    if (widget.record == null && jobs.isNotEmpty) {
      initialJob = jobs.first;
    }

    if (!mounted) return;
    setState(() {
      _shiftConfig = shiftConfig;
      _hourlyWageJobs = jobs;
      _isLoadingJobs = false;

      if (widget.record != null &&
          (widget.record!.jobname != null || widget.record!.jobId != null) &&
          _hourlyWageJobs.isNotEmpty) {
        _loadJobInfo(
          widget.record!.jobname ?? '',
          jobId: widget.record!.jobId,
        );
      } else if (initialJob != null) {
        _applyJobSelection(initialJob);
      }
    });

    if (widget.record == null) {
      await _applyLastRecordPrefillForCurrentJob(showToast: showPrefillToast);
    } else {
      _recalculateWages();
    }

    _restoreShiftFromLegacyLabel();
    await _applySchedulePrefill();
    await _loadDialogItemVisibility();
    final shiftId = _selectedShiftId;
    if (widget.record == null &&
        widget.initialEndTime == null &&
        !widget.loadClockInFromPrefs &&
        shiftId != null &&
        shiftId.isNotEmpty) {
      await _applyShiftDefaultTimes(shiftId);
    } else if (_selectedShiftId != null && mounted) {
      setState(() {});
    }
  }

  void _loadJobInfo(String jobName, {String? jobId}) {
    final id = (jobId ?? _selectedJobId ?? '').trim();
    Map<String, dynamic> job = {};
    if (id.isNotEmpty) {
      job = _hourlyWageJobs.firstWhere(
        (j) => j['id']?.toString() == id,
        orElse: () => {},
      );
    }
    if (job.isEmpty) {
      job = _hourlyWageJobs.firstWhere(
        (j) => j['name'] == jobName,
        orElse: () => _hourlyWageJobs.isNotEmpty ? _hourlyWageJobs[0] : {},
      );
    }
    if (job.isNotEmpty) {
      _selectedJobId = job['id']?.toString();
      _selectedJobName = job['name'] as String?;
      _selectedJobAgreedWage =
          (job['agreedHourlyWage'] ?? job['wage'] ?? 0.0).toDouble();
      _selectedJobOvertimeBaseWage =
          (job['overtimeBaseHourlyWage'] ?? _selectedJobAgreedWage).toDouble();
      _selectedJobDailyWage = (job['dailyWage'] as num?)?.toDouble();
      _selectedJobStandardHours = (job['standardHoursPerDay'] as num?)?.toDouble();
      // 日薪工作：应上班工时始终与工作设置的标准工时保持一致
      if ((_selectedJobDailyWage ?? 0) > 0 &&
          (_selectedJobStandardHours ?? 0) > 0) {
        _requiredHours = _selectedJobStandardHours;
      }
    }
  }

  @override
  void dispose() {
    _overlayEntry?.remove();
    super.dispose();
  }

  Future<void> _pickRecordDate() async {
    final picked = await showAppDatePicker(
      context: context,
      initialDate: _selectedRecordDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _selectedRecordDate = DateTime(picked.year, picked.month, picked.day);
    });
    await _syncWorkDayTypeAndRequiredHours(
      prefill: _hasPrefillApplied ? _autoPrefillRecord : null,
    );
    if ((widget.initialEndTime != null || widget.loadClockInFromPrefs) &&
        widget.record == null) {
      await _loadClockInTimeAndCalculate();
      return;
    }
    await _refreshScheduleAfterDateChange();
  }

  /// 换日期后按新的一天重填排班。这天没排班则清掉上一天带上的班别和工时。
  Future<void> _refreshScheduleAfterDateChange() async {
    if (widget.record != null ||
        widget.initialEndTime != null ||
        widget.loadClockInFromPrefs) {
      return;
    }
    final filledDuration = await _applySchedulePrefill();
    if (!mounted) return;
    if (!filledDuration && _selectedShiftId != null) {
      setState(() {
        _selectedShiftId = null;
        _workDuration = '0';
        _startTime = null;
        _endTime = null;
      });
      _recalculateWages();
      return;
    }
    final shiftId = _selectedShiftId;
    if (shiftId != null && shiftId.isNotEmpty) {
      await _applyShiftDefaultTimes(shiftId);
      return;
    }
    setState(() {
      _startTime = null;
      _endTime = null;
    });
    _recalculateWages();
  }

  void _showToast(String message) {
    ToastHelper.show(context, message);
  }

  Future<void> _showJobSelectionDialog() async {
    if (_hourlyWageJobs.isEmpty) {
      await Navigator.of(context).push(
        MaterialPageRoute(builder: (ctx) => const HourlyWageListPage()),
      );
      if (mounted) {
        await _loadInitialData(showPrefillToast: false);
      }
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.backgroundWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        titlePadding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
        contentPadding: const EdgeInsets.fromLTRB(0, 0, 0, 0),
        actionsPadding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
        title: Text(
          AppLocalizations.of(context)!.labelJobName,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        content: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.5,
          ),
          child: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: _hourlyWageJobs.length,
              itemBuilder: (context, index) {
              final job = _hourlyWageJobs[index];
              final jobId = job['id'];
              final jobName = job['name'] ?? '';
              final agreedWage =
                  (job['agreedHourlyWage'] ?? job['wage'] ?? 0.0).toDouble();
              final overtimeBaseWage =
                  job['overtimeBaseHourlyWage'] ?? agreedWage;
              final jobDailyWage = (job['dailyWage'] as num?)?.toDouble();
              final jobStdHours = (job['standardHoursPerDay'] as num?)?.toDouble();
              final isJobDailyMode =
                  (jobDailyWage ?? 0) > 0 && (jobStdHours ?? 0) > 0;
              final isSelected = _selectedJobId == jobId;

              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    onTap: () async {
                      final selectedId = jobId?.toString();
                      setState(() {
                        _hasPrefillApplied = false;
                        _startTime = null;
                        _endTime = null;
                        _workDuration = '0';
                        _normalWage = null;
                        _overtimeWage = null;
                        _normalWageFormula = null;
                        _overtimeWageFormula = null;
                        _requiredHours = null;
                        _legacyShiftLabel = null;
                        _selectedShiftId = null;
                        // 最后执行，让日薪工作的 standardHoursPerDay 覆盖上面的 null
                        _applyJobSelection(job);
                      });
                      Navigator.pop(context);
                      if (selectedId != null) {
                        final prefs = await SharedPreferences.getInstance();
                        await prefs.setString(
                            ClockingConfig.selectedJobId, selectedId);
                      }
                      _applyAutoPrefillForCurrentJob(showToast: false);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  jobName,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Text(
                                      isJobDailyMode
                                          ? '${AppLocalizations.of(context)!.labelDailyWage}：'
                                          : '${AppLocalizations.of(context)!.labelAgreedHourlyWage}：',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: AppColors.textSecondary,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    Text(
                                      isJobDailyMode
                                          ? NumberFormatHelper.formatRate(jobDailyWage!)
                                          : NumberFormatHelper.formatRate(agreedWage),
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Text(
                                      isJobDailyMode
                                          ? '${AppLocalizations.of(context)!.labelStandardHoursPerDay}：'
                                          : '${AppLocalizations.of(context)!.labelOvertimeBaseHourlyWage}：',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: AppColors.textSecondary,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    Text(
                                      isJobDailyMode
                                          ? '${jobStdHours!.toStringAsFixed(jobStdHours % 1 == 0 ? 0 : 1)}h'
                                          : NumberFormatHelper.formatRate((overtimeBaseWage as num).toDouble()),
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          if (isSelected) ...[
                            const SizedBox(width: 12),
                            const Icon(
                              Icons.check,
                              color: AppColors.primary,
                              size: 20,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Divider(
                      height: 1,
                      thickness: 1,
                      color: AppColors.dividerNav,
                    ),
                  ),
                ],
              );
            },
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              AppLocalizations.of(context)!.btnCancel,
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(builder: (ctx) => const HourlyWageListPage()),
              );
              if (mounted) {
                await _loadInitialData(showPrefillToast: false);
              }
              Navigator.pop(context);
            },
            child: Text(
              AppLocalizations.of(context)!.btnAdd,
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showRemarkDialog() async {
    final newRemark =
        await showRemarkDialog(context: context, initialRemark: _remark);
    if (newRemark != null) {
      setState(() => _remark = newRemark);
    }
  }

  Future<void> _showTipDialog() async {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController(
      text: (_tip != null && _tip! > 0)
          ? NumberFormatHelper.formatAmountDisplayField(_tip!)
          : '',
    );
    controller.selection = TextSelection(
      baseOffset: 0,
      extentOffset: controller.text.length,
    );
    final result = await showDialog<double?>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.backgroundWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(l10n.labelTip),
        content: MoneyAmountTextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: l10n.hintEnterTip,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.primary),
            ),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.btnCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, 0.0),
            child: Text(l10n.btnClearPrefill),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              final raw = controller.text.trim();
              if (raw.isEmpty) {
                Navigator.pop(ctx, 0.0);
                return;
              }
              final v = NumberFormatHelper.parseAmountInput(raw);
              if (v != null && v >= 0) Navigator.pop(ctx, v);
            },
            child: Text(l10n.btnSave),
          ),
        ],
      ),
    );
    if (!mounted || result == null) return;
    setState(() => _tip = result > 0 ? result : null);
  }

  void _handleDelete() async {
    final l10n = AppLocalizations.of(context)!;
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.backgroundWhite,
        title: Text(l10n.dialogDeleteTitle),
        content: Text(l10n.dialogDeleteContent),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.btnCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              l10n.btnDelete,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm == true && widget.record != null) {
      await _prefHelper.deleteRecord(widget.record!.id);
      if (mounted) {
        Navigator.pop(context, null);
      }
    }
  }

  void _saveRecord() {
    if (widget.record == null && _hourlyWageJobs.isEmpty) {
      _showToast(AppLocalizations.of(context)!.emptyHourlyWageJobs);
      return;
    }

    final l10n = AppLocalizations.of(context)!;
    final durationHours =
        AddWorkDialogUtils.durationStringToHours(_workDuration);
    final durationMinutes = (durationHours * 60).round();

    final overtimeMinutes =
        RegionFactory.current.calculateHourlyOvertimeMinutes(
      workDayType: _workDayType,
      durationMinutes: durationMinutes,
      normalHours: getRequiredHours(_workDayType, _requiredHours),
      record: widget.record,
      date: _selectedRecordDate,
      jobId: _selectedJobId,
      jobName: _selectedJobName,
    );

    final existing = widget.record;
    final record = WorkRecord(
      id: existing?.id,
      date: _selectedRecordDate,
      duration: durationMinutes,
      systemType: WorkSystemConstants.hourlyWage,
      createdAt: existing?.createdAt,
      isDeleted: existing?.isDeleted ?? 0,
      clockInLocation: existing?.clockInLocation,
      clockOutLocation: existing?.clockOutLocation,
    );

    record.startTime = _startTime ?? const TimeOfDay(hour: 0, minute: 0);
    record.endTime = _endTime ?? const TimeOfDay(hour: 0, minute: 0);
    record.remark = _remark;
    record.jobname = _selectedJobName;
    record.jobId = _selectedJobId;
    record.workDayType = _workDayType;
    record.overtimeDuration = overtimeMinutes;
    final lateNightHours =
        AddWorkDialogUtils.durationStringToHours(_lateNightDuration);
    final lateNightMinutes = (lateNightHours * 60).round();
    record.lateNightDuration = lateNightMinutes > 0 ? lateNightMinutes : null;
    record.lateNightWage = (lateNightMinutes > 0 && (_lateNightWage ?? 0) > 0)
        ? _lateNightWage
        : null;
    record.hourlyWage = _selectedJobAgreedWage;
    record.overtimeHourlyWage = _selectedJobOvertimeBaseWage;
    record.normalWageFormula = _normalWageFormula;
    record.normalWage = _normalWage;
    record.overtimeWageFormula = _overtimeWageFormula;
    record.overtimeWage = _overtimeWage;
    record.tip = (_tip != null && _tip! > 0) ? _tip : null;
    if (_shiftConfig != null) {
      if (_selectedShiftId != null && _selectedShiftId!.isNotEmpty) {
        record.shiftText =
            ShiftStore.labelForId(l10n, _shiftConfig!, _selectedShiftId!);
      } else {
        record.shiftText = null;
      }
    } else {
      record.shiftText = existing?.shiftText;
    }
    record.requiredHours = saveRequiredHours(_workDayType, _requiredHours);
    record.colorValue = _getCurrentRecordColor().value;
    record.syncStatus = 0;

    Navigator.pop(context, record);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        child: SingleChildScrollView(
          child: Container(
            decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(16)),
                  ),
                  child: Row(
                    children: [
                      // 左侧：设置按钮 + 日期 + 色塊
                      Row(
                        children: [
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: _openDialogItemSettings,
                            child: const Icon(
                              Icons.settings_outlined,
                              color: AppColors.primary,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: _pickRecordDate,
                            child: Text(
                              AddWorkDialogUtils.currentDateLabel(
                                  context, _selectedRecordDate),
                              style: AppText.listTitle.copyWith(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: _showColorPickerDialog,
                            child: Container(
                              width: 14,
                              height: 14,
                              decoration: BoxDecoration(
                                color: _getCurrentRecordColor(),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      // 日薪工作：满勤快捷按钮
                      if ((_selectedJobDailyWage ?? 0) > 0 &&
                          (_selectedJobStandardHours ?? 0) > 0)
                        GestureDetector(
                          onTap: _applyFullAttendance,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              border: Border.all(
                                  color: AppColors.primary, width: 1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Builder(builder: (ctx) {
                              final l = AppLocalizations.of(ctx)!;
                              return Text(
                                '${l.btnFullAttendance} ${_formatHours(_selectedJobStandardHours!)}h',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w500,
                                ),
                              );
                            }),
                          ),
                        ),
                    ],
                  ),
                ),
                const Divider(
                  height: 1,
                  indent: 16,
                  color: AppColors.dividerDialog,
                ),
                if (_isLoadingJobs)
                  const Padding(
                    padding: EdgeInsets.all(20.0),
                    child: CircularProgressIndicator(),
                  )
                else ...[
                  if (_showJobName) ...[
                    _buildJobNameItem(),
                    Divider(
                        height: 1, indent: 16, color: AppColors.dividerDialog),
                  ],
                  if (_showWorkDayType) ...[
                    WorkDayTypeInlineRow(
                      selectedType: _workDayType,
                      onSelected: _applyWorkDayTypeChange,
                    ),
                    Divider(
                        height: 1, indent: 16, color: AppColors.dividerDialog),
                  ],
                  if (_showShift) ...[
                    _buildShiftSelector(),
                    Divider(
                        height: 1, indent: 16, color: AppColors.dividerDialog),
                  ],
                  if (_showStartEndTime) ...[
                    _buildTimeItem(
                        AppLocalizations.of(context)!.labelClockInTime,
                        _startTime,
                        () => _selectTime(true),
                        subText: widget.record?.clockInLocation),
                    Divider(
                        height: 1, indent: 16, color: AppColors.dividerDialog),
                    _buildTimeItem(
                        AppLocalizations.of(context)!.labelClockOutTime,
                        _endTime,
                        () => _selectTime(false),
                        subText: widget.record?.clockOutLocation,
                        dayOffset: (_startTime != null && _endTime != null)
                            ? AddWorkDialogUtils.endTimeDayOffset(
                                start: _startTime!,
                                end: _endTime!,
                                durationMinutes:
                                    (AddWorkDialogUtils.durationStringToHours(
                                                _workDuration) *
                                            60)
                                        .round(),
                              )
                            : 0),
                    Divider(
                        height: 1, indent: 16, color: AppColors.dividerDialog),
                  ],
                  if (_showRequiredHours) ...[
                    _buildItem(
                      AppLocalizations.of(context)!.labelRequiredHours,
                      trailingText: formatRequiredHours(
                        getRequiredHours(_workDayType, _requiredHours),
                      ),
                      icon: Icons.schedule_outlined,
                      onTap: _showRequiredHoursSelectionDialog,
                    ),
                    Divider(
                        height: 1, indent: 16, color: AppColors.dividerDialog),
                  ],
                  if (_showTipItem) ...[
                    _buildItem(
                      AppLocalizations.of(context)!.labelTip,
                      trailingText: _formatAmount(_tip ?? 0.0),
                      icon: Icons.payments_outlined,
                      onTap: _showTipDialog,
                    ),
                    Divider(
                        height: 1, indent: 16, color: AppColors.dividerDialog),
                  ],
                  if (_showDuration)
                    DurationPickerWidget(
                      initialDuration: _workDuration,
                      initialScrollOffset: 56.0,
                      onDurationChanged: (String duration) {
                        setState(() {
                          _workDuration = duration;
                        });
                        _recalculateWages();
                      },
                    ),
                  if (_showDuration &&
                      RegionFactory.current.isLateNightOvertimeEnabled(
                        jobId: _selectedJobId,
                        jobName: _selectedJobName,
                      )) ...[
                    Divider(
                        height: 1, indent: 16, color: AppColors.dividerDialog),
                    _buildItem(
                      RegionFactory.current.getLateNightWorkFieldLabel(context),
                      trailingText:
                          _formatLateNightDuration(_lateNightDuration),
                      onTap: _showLateNightDurationDialog,
                    ),
                  ],
                  if (_showOvertimeWage)
                    _buildTotalIncomeItem(
                      normalWage: _normalWage,
                      overtimeWage: _overtimeWage,
                      tip: _tip,
                      normalWageFormula: _normalWageFormula,
                      overtimeWageFormula: _overtimeWageFormula,
                    ),
                  if (_showRemarkItem)
                    _buildItem(
                      AppLocalizations.of(context)!.labelRemark,
                      trailingText: _remark.isEmpty
                          ? AppLocalizations.of(context)!.labelClickToEdit
                          : (_remark.length > 10
                              ? '${_remark.substring(0, 10)}...'
                              : _remark),
                      onTap: _showRemarkDialog,
                    ),
                ],
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: SizedBox(
                          height: 54,
                          child: ElevatedButton(
                            onPressed: () => Navigator.pop(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.buttonSecondary,
                              foregroundColor: AppColors.primary,
                              elevation: 0,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              AppLocalizations.of(context)!.btnCancel,
                              maxLines: 2,
                              softWrap: true,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 16, height: 1.2),
                            ),
                          ),
                        ),
                      ),
                      if (widget.record == null &&
                          widget.initialEndTime == null &&
                          !widget.loadClockInFromPrefs) ...[
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 2,
                          child: SizedBox(
                            height: 54,
                            child: ElevatedButton(
                              onPressed: _handlePrefillOrClear,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.buttonSecondary,
                                foregroundColor: AppColors.primary,
                                elevation: 0,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: Text(
                                _hasPrefillApplied
                                    ? AppLocalizations.of(context)!
                                        .btnClearPrefill
                                    : AppLocalizations.of(context)!
                                        .btnAutofillLastRecord,
                                maxLines: 2,
                                softWrap: true,
                                textAlign: TextAlign.center,
                                style:
                                    const TextStyle(fontSize: 16, height: 1.2),
                              ),
                            ),
                          ),
                        ),
                      ],
                      if (widget.record != null) ...[
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 2,
                          child: SizedBox(
                            height: 54,
                            child: ElevatedButton(
                              onPressed: _handleDelete,
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFFFEBEE),
                                  foregroundColor: const Color(0xFFE53935),
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8))),
                              child: Text(
                                AppLocalizations.of(context)!.btnDelete,
                                maxLines: 2,
                                softWrap: true,
                                textAlign: TextAlign.center,
                                style:
                                    const TextStyle(fontSize: 16, height: 1.2),
                              ),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 3,
                        child: SizedBox(
                          height: 54,
                          child: ElevatedButton(
                            onPressed: _canSaveRecord ? _saveRecord : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              AppLocalizations.of(context)!.btnSave,
                              maxLines: 2,
                              softWrap: true,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 16, height: 1.2),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatLateNightDuration(String duration) {
    final totalMinutes =
        (AddWorkDialogUtils.durationStringToHours(duration) * 60).round();
    final l10n = AppLocalizations.of(context)!;
    return '${totalMinutes ~/ 60}${l10n.suffixHour}${totalMinutes % 60}${l10n.suffixMinute}';
  }

  void _showLateNightDurationDialog() {
    String tempDuration = _lateNightDuration;
    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          backgroundColor: AppColors.backgroundWhite,
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
          title:
              Text(RegionFactory.current.getLateNightWorkFieldLabel(context)),
          content: SizedBox(
            width: double.maxFinite,
            child: DurationPickerWidget(
              initialDuration: _lateNightDuration,
              onDurationChanged: (duration) {
                setDialogState(() => tempDuration = duration);
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                AppLocalizations.of(context)!.btnCancel,
                style: const TextStyle(color: AppColors.primary),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                setState(() => _lateNightDuration = tempDuration);
                _recalculateWages();
              },
              child: Text(
                AppLocalizations.of(context)!.btnConfirm,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItem(String title,
      {String? trailingText, VoidCallback? onTap, IconData? icon}) {
    IconData? defaultIcon;
    if (icon == null) {
      if (title == AppLocalizations.of(context)!.labelWorkDayType) {
        defaultIcon = Icons.calendar_month_outlined;
      } else if (title == AppLocalizations.of(context)!.labelRemark) {
        defaultIcon = Icons.description_outlined;
      }
    }
    final displayIcon = icon ?? defaultIcon;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            if (displayIcon != null) ...[
              Icon(
                displayIcon,
                size: 20,
                color: AppColors.icon,
              ),
              const SizedBox(width: 12),
            ],
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.dialogItemTitle,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            if (trailingText != null)
              Expanded(
                child: Text(
                  trailingText,
                  textAlign: TextAlign.end,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppColors.dialogItemValue,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            const SizedBox(width: 4),
            const Icon(
              Icons.chevron_right,
              color: AppColors.iconLight,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShiftSelector() {
    final l10n = AppLocalizations.of(context)!;
    return FutureBuilder<ShiftConfig>(
      future: ShiftStore.load(context),
      builder: (context, snapshot) {
        final cfg = snapshot.data ?? _shiftConfig;
        if (cfg == null) return const SizedBox.shrink();
        // 始终用最新 load 结果，避免默认时间保存后仍读到旧空 map
        if (snapshot.hasData) _shiftConfig = cfg;

        final enabledIds = cfg.enabledShiftIds;
        if (enabledIds.isEmpty) return const SizedBox.shrink();

        final int firstRowCount =
            enabledIds.length >= 3 ? 3 : enabledIds.length;
        final int secondRowCount =
            enabledIds.length > 3 ? enabledIds.length - firstRowCount : 0;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SizedBox(
                    width: 80,
                    child: Text(
                      AppLocalizations.of(context)!.dialogSelectShift,
                      style: TextStyle(
                        fontSize: 16,
                        color: AppColors.dialogItemTitle,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Row(
                      children: List.generate(firstRowCount, (index) {
                        final id = enabledIds[index];
                        final label = ShiftStore.labelForId(l10n, cfg, id);
                        return Expanded(
                          child: _buildShiftBlock(id, label),
                        );
                      }),
                    ),
                  ),
                ],
              ),
              if (secondRowCount > 0) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    const SizedBox(width: 80),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Row(
                        children: List.generate(secondRowCount, (index) {
                          final id = enabledIds[firstRowCount + index];
                          final label = ShiftStore.labelForId(l10n, cfg, id);
                          return Expanded(
                            child: _buildShiftBlock(id, label),
                          );
                        }),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  /// 选中班别后填写上下班和工时。打卡已有的上班时间不覆盖。
  Future<void> _applyShiftDefaultTimes(String shiftId) async {
    if (shiftId.isEmpty) return;
    final cfg = await ShiftStore.load(context);
    final plan = await ScheduleStore.prefillFor(_selectedRecordDate);
    if (!mounted) return;
    final preserveStart = widget.loadClockInFromPrefs && _startTime != null;
    final fill = resolveShiftWorkFill(
      shiftStart: ShiftStore.defaultStartTimeForId(cfg, shiftId),
      shiftEnd: ShiftStore.defaultEndTimeForId(cfg, shiftId),
      plannedMinutes: plan != null && !plan.rest ? plan.minutes : null,
    );
    setState(() {
      _shiftConfig = cfg;
      if (!preserveStart) _startTime = fill.start;
      _endTime = fill.end;
      _workDuration = AddWorkDialogUtils.minutesToDurationString(
        fill.workMinutes,
      );
      if (fill.hasClockSpan &&
          RegionFactory.current.isLateNightOvertimeEnabled(
            jobId: _selectedJobId,
            jobName: _selectedJobName,
          )) {
        final window = RegionFactory.current.lateNightWindowMinutesFor(
          jobId: _selectedJobId,
          jobName: _selectedJobName,
        );
        final lnMinutes = AddWorkDialogUtils.calcLateNightMinutesFromTime(
          _startTime!,
          _endTime!,
          nightStartMinutes: window.startMinutes,
          nightEndMinutes: window.endMinutes,
        );
        _lateNightDuration = AddWorkDialogUtils.minutesToDurationString(
          lnMinutes,
        );
      }
    });
    _recalculateWages();
  }

  Widget _buildShiftBlock(String shiftId, String label) {
    final bool isSelected = _selectedShiftId == shiftId;
    final cfg = _shiftConfig;
    final Color base =
        cfg == null ? AppColors.primary : ShiftStore.colorForId(cfg, shiftId);
    return GestureDetector(
      onTap: () {
        final selecting = !isSelected;
        setState(() {
          _selectedShiftId = selecting ? shiftId : null;
        });
        if (selecting) _applyShiftDefaultTimes(shiftId);
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? base : const Color(0xFFF2F4F7),
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.w500 : FontWeight.w500,
            color: isSelected ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _buildTotalIncomeItem({
    required double? normalWage,
    required double? overtimeWage,
    double? tip,
    required String? normalWageFormula,
    required String? overtimeWageFormula,
  }) {
    final total =
        (normalWage ?? 0.0) + (overtimeWage ?? 0.0) + (tip ?? 0.0);

    String? combinedFormula;
    final parts = <String>[];

    final effectiveNormalFormula = _stripCurrencyFromFormula(normalWageFormula);

    final cleanedOvertime = _stripCurrencyFromFormula(overtimeWageFormula);
    if (effectiveNormalFormula != null && effectiveNormalFormula.isNotEmpty) {
      parts.add(effectiveNormalFormula);
    }
    if (cleanedOvertime != null && cleanedOvertime.isNotEmpty) {
      parts.add(cleanedOvertime);
    }
    if (tip != null && tip > 0) {
      parts.add(_formatAmount(tip));
    }
    if (parts.isNotEmpty) {
      combinedFormula = parts.join(' + ');
    }

    final displayText = _formatAmount(total);

    return InkWell(
      onTap: _showTotalIncomeDetailDialog,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFF2F2FD),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: const Color(0x1A636AE8),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    AppLocalizations.of(context)!.labelIncome,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: AppColors.primary,
                    ),
                  ),
                  if (combinedFormula != null &&
                      combinedFormula.isNotEmpty) ...[
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        '($combinedFormula)',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textTertiary,
                          fontWeight: FontWeight.w500,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              displayText,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.chevron_right,
              color: AppColors.primary,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showTotalIncomeDetailDialog() async {
    final normalController = TextEditingController(
      text: _normalWage != null
          ? NumberFormatHelper.formatAmountDisplayField(_normalWage!)
          : '',
    );
    final overtimeController = TextEditingController(
      text: _overtimeWage != null
          ? NumberFormatHelper.formatAmountDisplayField(_overtimeWage!)
          : '',
    );
    final tipController = TextEditingController(
      text: NumberFormatHelper.formatAmountDisplayField(_tip ?? 0.0),
    );

    showDialog(
      context: context,
      builder: (dialogContext) {
        final l10n = AppLocalizations.of(dialogContext)!;
        int localWorkDayType = _workDayType;
        double? localRequiredHours =
            localWorkDayType == _workDayType ? _requiredHours : null;
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Map<String, dynamic>? localWageResult;
            if (_selectedJobAgreedWage != null &&
                _selectedJobOvertimeBaseWage != null) {
              final totalHours =
                  AddWorkDialogUtils.durationStringToHours(_workDuration);
              final lateNightHours =
                  AddWorkDialogUtils.durationStringToHours(_lateNightDuration);
              localWageResult = RegionFactory.current.calculateHourlyWage(
                workDayType: localWorkDayType,
                totalHours: totalHours,
                agreedHourlyWage: _selectedJobAgreedWage!,
                overtimeBaseHourlyWage: _selectedJobOvertimeBaseWage,
                normalHours:
                    getRequiredHours(localWorkDayType, localRequiredHours),
                lateNightHours: lateNightHours,
                record: widget.record,
                date: _selectedRecordDate,
                jobId: _selectedJobId,
                jobName: _selectedJobName,
              );
            }
            final localOvertimeFormula =
                localWageResult?['overtimeWageFormula'] as String?;
            final localOvertimeWage =
                localWageResult?['overtimeWage'] as double?;
            String? localNormalFormula =
                localWageResult?['normalWageFormula'] as String?;

            // 日薪工作平日：覆盖正班公式；休息日/假日交给地区算法，不覆盖
            if ((_selectedJobDailyWage ?? 0) > 0 &&
                (_selectedJobStandardHours ?? 0) > 0 &&
                localWorkDayType == WorkDayTypeConstants.normalDay) {
              final totalHours =
                  AddWorkDialogUtils.durationStringToHours(_workDuration);
              final stdHours = _selectedJobStandardHours!;
              final dailyWage = _selectedJobDailyWage!;
              double fixedNormal;
              if (totalHours <= 0) {
                fixedNormal = 0.0;
              } else if (totalHours >= stdHours) {
                fixedNormal = dailyWage;
              } else {
                fixedNormal = NumberFormatHelper.roundAmount(
                    (totalHours / stdHours) * dailyWage);
              }
              localNormalFormula = NumberFormatHelper.formatAmount(fixedNormal);
            }

            double parsedNormal = NumberFormatHelper.parseAmountInput(
                    normalController.text.trim()) ??
                (_normalWage ?? 0.0);
            double parsedOvertime = NumberFormatHelper.parseAmountInput(
                    overtimeController.text.trim()) ??
                (_overtimeWage ?? 0.0);
            double parsedTip = NumberFormatHelper.parseAmountInput(
                    tipController.text.trim()) ??
                (_tip ?? 0.0);
            final totalIncome = parsedNormal + parsedOvertime + parsedTip;

            return AlertDialog(
              backgroundColor: AppColors.backgroundWhite,
              title: Text(
                l10n.labelIncomeDetail,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
              content: ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: 320,
                  maxWidth: 400,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (RegionFactory.current.wageDialogShowsWorkDayType) ...[
                        WorkDayTypeCalculationSection(
                          selectedType: localWorkDayType,
                          onSelected: (type) {
                            setDialogState(() {
                              localWorkDayType = type;
                              // 日薪工作：始终维持工种标准工时，不受日类型切换影响
                              if ((_selectedJobDailyWage ?? 0) > 0 &&
                                  (_selectedJobStandardHours ?? 0) > 0) {
                                localRequiredHours = _selectedJobStandardHours;
                              } else {
                                localRequiredHours = null;
                              }
                              if (_selectedJobAgreedWage != null &&
                                  _selectedJobOvertimeBaseWage != null) {
                                final totalHours =
                                    AddWorkDialogUtils.durationStringToHours(
                                        _workDuration);
                                final lateNightHours =
                                    AddWorkDialogUtils.durationStringToHours(
                                        _lateNightDuration);
                                final preview =
                                    RegionFactory.current.calculateHourlyWage(
                                  workDayType: type,
                                  totalHours: totalHours,
                                  agreedHourlyWage: _selectedJobAgreedWage!,
                                  overtimeBaseHourlyWage:
                                      _selectedJobOvertimeBaseWage,
                                  normalHours: getRequiredHours(
                                      type, localRequiredHours),
                                  lateNightHours: lateNightHours,
                                  record: widget.record,
                                  date: _selectedRecordDate,
                                  jobId: _selectedJobId,
                                  jobName: _selectedJobName,
                                );
                                double effectiveNormal =
                                    preview['normalWage'] as double? ?? 0.0;
                                // 日薪工作平日：覆盖 normalWage 为日薪，非平日交给地区算法
                                if ((_selectedJobDailyWage ?? 0) > 0 &&
                                    (_selectedJobStandardHours ?? 0) > 0 &&
                                    type == WorkDayTypeConstants.normalDay) {
                                  final stdHours = _selectedJobStandardHours!;
                                  final dailyWage = _selectedJobDailyWage!;
                                  if (totalHours <= 0) {
                                    effectiveNormal = 0.0;
                                  } else if (totalHours >= stdHours) {
                                    effectiveNormal = dailyWage;
                                  } else {
                                    effectiveNormal =
                                        NumberFormatHelper.roundAmount(
                                            (totalHours / stdHours) * dailyWage);
                                  }
                                }
                                final previewOvertime =
                                    preview['overtimeWage'] as double?;
                                normalController.text =
                                    NumberFormatHelper.formatAmountDisplayField(
                                        effectiveNormal);
                                overtimeController.text =
                                    previewOvertime != null
                                        ? NumberFormatHelper
                                            .formatAmountDisplayField(
                                                previewOvertime)
                                        : '';
                              }
                            });
                          },
                        ),
                        const SizedBox(height: 16),
                      ],
                      Text(
                        l10n.labelWage,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.dialogItemTitle,
                        ),
                      ),
                      if (localNormalFormula != null &&
                          localNormalFormula.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          localNormalFormula,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      MoneyAmountTextField(
                        controller: normalController,
                        decoration: InputDecoration(
                          hintText: l10n.hintEnterAmount,
                          border: const OutlineInputBorder(
                            borderSide: BorderSide(color: AppColors.primary),
                          ),
                          focusedBorder: const OutlineInputBorder(
                            borderSide: BorderSide(color: AppColors.primary),
                          ),
                          isDense: true,
                        ),
                        onChanged: (_) {
                          setDialogState(() {});
                        },
                      ),
                      const SizedBox(height: 16),
                      Text(
                        l10n.labelOvertimeWage,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.dialogItemTitle,
                        ),
                      ),
                      if (localOvertimeFormula != null &&
                          localOvertimeFormula.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F5F5),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _stripCurrencyFromFormula(localOvertimeFormula) ??
                                localOvertimeFormula,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                      Builder(
                        builder: (ctx) {
                          final ruleDesc = RegionFactory.current
                              .getHourlyOvertimeRuleDescription(
                            ctx,
                            localWorkDayType,
                            jobId: _selectedJobId,
                            jobName: _selectedJobName,
                          );
                          final hasOvertime = (localOvertimeWage ?? 0) > 0 ||
                              (localOvertimeFormula?.isNotEmpty ?? false);
                          if (ruleDesc.isEmpty || !hasOvertime) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: EdgeInsets.only(
                              top: (localOvertimeFormula != null &&
                                      localOvertimeFormula.isNotEmpty)
                                  ? 8
                                  : 4,
                            ),
                            child: Text(
                              ruleDesc,
                              style: AppText.caption.copyWith(
                                fontSize: 12,
                                height: 1.4,
                              ),
                            ),
                          );
                        },
                      ),
                      Builder(
                        builder: (ctx) {
                          final nightRule = RegionFactory.current
                              .getLateNightOvertimeRuleDescription(ctx);
                          final lateNightHours =
                              AddWorkDialogUtils.durationStringToHours(
                                  _lateNightDuration);
                          if (nightRule.isEmpty || lateNightHours <= 0) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              nightRule,
                              style: AppText.caption.copyWith(
                                fontSize: 12,
                                height: 1.4,
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 8),
                      MoneyAmountTextField(
                        controller: overtimeController,
                        decoration: InputDecoration(
                          hintText: l10n.hintEnterAmount,
                          border: const OutlineInputBorder(
                            borderSide: BorderSide(color: AppColors.primary),
                          ),
                          focusedBorder: const OutlineInputBorder(
                            borderSide: BorderSide(color: AppColors.primary),
                          ),
                          isDense: true,
                        ),
                        onChanged: (_) {
                          setDialogState(() {});
                        },
                      ),
                      if (RegionFactory.current.supportsTipField) ...[
                        const SizedBox(height: 16),
                        Text(
                          l10n.labelTip,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.dialogItemTitle,
                          ),
                        ),
                        const SizedBox(height: 8),
                        MoneyAmountTextField(
                          controller: tipController,
                          decoration: InputDecoration(
                            hintText: l10n.hintEnterTip,
                            border: const OutlineInputBorder(
                              borderSide: BorderSide(color: AppColors.primary),
                            ),
                            focusedBorder: const OutlineInputBorder(
                              borderSide: BorderSide(color: AppColors.primary),
                            ),
                            isDense: true,
                          ),
                          onChanged: (_) {
                            setDialogState(() {});
                          },
                        ),
                      ],
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l10n.labelTotalIncome,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppColors.primary,
                            ),
                          ),
                          Text(
                            _formatAmount(totalIncome),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.textSecondary,
                  ),
                  child: Text(l10n.btnCancel),
                ),
                TextButton(
                  onPressed: () {
                    FocusManager.instance.primaryFocus?.unfocus();
                    final normalText = normalController.text.trim();
                    final overtimeText = overtimeController.text.trim();
                    final tipText = tipController.text.trim();

                    if (normalText.isNotEmpty &&
                        NumberFormatHelper.parseAmountInput(normalText) ==
                            null) {
                      ToastHelper.show(
                        dialogContext,
                        l10n.msgInputValidAmount,
                      );
                      return;
                    }
                    if (overtimeText.isNotEmpty &&
                        NumberFormatHelper.parseAmountInput(overtimeText) ==
                            null) {
                      ToastHelper.show(
                        dialogContext,
                        l10n.msgInputValidAmount,
                      );
                      return;
                    }
                    if (RegionFactory.current.supportsTipField &&
                        tipText.isNotEmpty &&
                        NumberFormatHelper.parseAmountInput(tipText) == null) {
                      ToastHelper.show(
                        dialogContext,
                        l10n.msgInputValidAmount,
                      );
                      return;
                    }

                    if (localWorkDayType != _workDayType) {
                      _applyWorkDayTypeChange(localWorkDayType);
                    }
                    setState(() {
                      _normalWage = normalText.isEmpty
                          ? null
                          : NumberFormatHelper.parseAmountInput(normalText);
                      _overtimeWage = overtimeText.isEmpty
                          ? null
                          : NumberFormatHelper.parseAmountInput(overtimeText);
                      if (RegionFactory.current.supportsTipField) {
                        final tipVal =
                            NumberFormatHelper.parseAmountInput(tipText);
                        _tip = (tipVal != null && tipVal > 0) ? tipVal : null;
                      }
                    });
                    Navigator.pop(dialogContext);
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primary,
                  ),
                  child: Text(l10n.btnConfirm),
                ),
              ],
            );
          },
        );
      },
    );
  }

  String? _stripCurrencyFromFormula(String? formula) {
    if (formula == null || formula.isEmpty) return formula;
    final cleaned = formula.replaceAll(_currencySymbol, '').trim();
    return cleaned;
  }

  Widget _buildJobNameItem() {
    return InkWell(
      onTap: _showJobSelectionDialog,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            const Icon(
              Icons.work_outline,
              size: 20,
              color: AppColors.icon,
            ),
            const SizedBox(width: 12),
            Text(
              AppLocalizations.of(context)!.labelJobName,
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.dialogItemTitle,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (_selectedJobName != null && _selectedJobName!.isNotEmpty)
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Flexible(
                      child: Text(
                        _selectedJobName!,
                        textAlign: TextAlign.end,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          color: AppColors.dialogItemValue,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    if (_selectedJobAgreedWage != null) ...[
                      const SizedBox(width: 8),
                      Text(
                        (_selectedJobDailyWage ?? 0) > 0
                            ? NumberFormatHelper.formatRate(_selectedJobDailyWage!)
                            : NumberFormatHelper.formatRate(_selectedJobAgreedWage!),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ],
                ),
              )
            else
              Expanded(
                child: Text(
                  AppLocalizations.of(context)!.hintClickToSelect,
                  textAlign: TextAlign.end,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppColors.dialogItemValue,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            const SizedBox(width: 4),
            const Icon(
              Icons.chevron_right,
              color: AppColors.iconLight,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  String _formatTimeOfDay(TimeOfDay time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _selectTime(bool isStartTime) async {
    final TimeOfDay? picked = await showAppTimePicker(
      context: context,
      initialTime: isStartTime
          ? (_startTime ?? const TimeOfDay(hour: 9, minute: 0))
          : (_endTime ?? const TimeOfDay(hour: 18, minute: 0)),
    );
    if (picked != null) {
      setState(() {
        if (isStartTime) {
          _startTime = picked;
        } else {
          _endTime = picked;
        }
      });
      if (_startTime != null && _endTime != null) {
        _calculateWorkDurationFromTime();
      }
    }
  }

  Widget _buildTimeItem(String title, TimeOfDay? time, VoidCallback onTap,
      {String? subText, int dayOffset = 0}) {
    final bool hasTime = time != null;
    final bool hasSubText = subText != null && subText.isNotEmpty;
    const valueStyle = TextStyle(
      fontSize: 16,
      color: AppColors.dialogItemValue,
      fontWeight: FontWeight.w500,
    );
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(
            horizontal: 16, vertical: hasSubText ? 12 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.access_time_outlined,
                  size: 20,
                  color: AppColors.icon,
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppColors.dialogItemTitle,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                if (!hasTime)
                  Text(
                    AppLocalizations.of(context)!.hintClickToSelect,
                    style: valueStyle,
                  )
                else
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: _formatTimeOfDay(time),
                          style: valueStyle,
                        ),
                        if (dayOffset > 0)
                          TextSpan(
                            text: ' +$dayOffset',
                            style: valueStyle.copyWith(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                      ],
                    ),
                  ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.chevron_right,
                  color: AppColors.iconLight,
                  size: 20,
                ),
              ],
            ),
            if (hasSubText)
              Padding(
                padding: const EdgeInsets.only(left: 32, top: 4),
                child: Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 12,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 3),
                    Expanded(
                      child: Text(
                        subText,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _showRequiredHoursSelectionDialog() async {
    final picked =
        await showRequiredHoursPicker(context, current: _requiredHours);
    if (picked != null) {
      setState(() => _requiredHours = picked);
      _recalculateWages();
    }
  }
}
