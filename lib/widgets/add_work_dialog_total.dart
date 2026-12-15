import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/work_record.dart';
import '../pages/settings/dialog_item_settings_page.dart';
import '../utils/dialog_field_config.dart';
import '../utils/constants.dart';
import '../utils/work_system_constants.dart';
import '../utils/work_day_type_constants.dart';
import '../utils/work_day_type_helper.dart';
import '../widgets/duration_picker_widget.dart';
import '../db/pref_helper.dart';
import '../widgets/money_amount_text_field.dart';
import '../utils/number_format_helper.dart';
import '../region/region_factory.dart';
import '../region/tw/tw_labels.dart';
import '../utils/app_colors.dart';
import '../utils/app_text.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import '../widgets/remark_dialog.dart';
import '../utils/toast_helper.dart';
import '../utils/work_record_prefill_helper.dart';
import '../widgets/record_color_picker.dart';
import '../widgets/app_pick_helpers.dart';
import '../utils/shift_store.dart';
import '../widgets/required_hours_picker.dart';
import '../utils/schedule_store.dart';
import '../utils/shift_work_fill.dart';
import '../utils/add_work_dialog_utils.dart';
import '../utils/leave_deduction_config.dart';
import '../utils/leave_type_catalog.dart';
import '../utils/attendance_config.dart';
import '../utils/overtime_by_end_time_helper.dart';
import '../utils/clocking_config.dart';
import '../utils/salary_config.dart';
import '../utils/compensatory_leave_bank.dart';
import '../utils/special_leave_quota.dart';
import 'leave_type_picker_dialog.dart';
import 'work_day_type_calculation_section.dart';

class AddWorkDialogTotal extends StatefulWidget {
  final DateTime? initialDate;
  final WorkRecord? record;
  final TimeOfDay? initialEndTime; // 初始下班时间（用于打卡时自动填充）
  /// 补打下班：仅从 prefs 预填上班时间，下班由用户填写。
  final bool loadClockInFromPrefs;

  /// 月度加班计算模式：只记录总工时，不在单日计算加班费
  final bool monthlyThresholdMode;

  const AddWorkDialogTotal({
    super.key,
    this.initialDate,
    this.record,
    this.initialEndTime,
    this.loadClockInFromPrefs = false,
    this.monthlyThresholdMode = false,
  });

  @override
  State<AddWorkDialogTotal> createState() => _AddWorkDialogTotalState();
}

class _AddWorkDialogTotalState extends State<AddWorkDialogTotal> {
  final PrefHelper _prefHelper = PrefHelper();
  late String _workDuration; // 工作时长（用户选择或根据上下班时间计算）
  late String _overtimeDuration; // 加班时长（仅根据工作时长自动计算）
  late String _remark;
  int _workDayType =
      WorkDayTypeConstants.normalDay; // 1: 平日, 2: 休息日, 3: 休假日, 4: 例假日
  TimeOfDay? _startTime; // 上班时间
  TimeOfDay? _endTime; // 下班时间

  late DateTime _selectedRecordDate;

  OverlayEntry? _overlayEntry;

  double? _monthlySalary; // 月薪
  double? _hourlySalary; // 时薪基础
  double? _overtimeWage; // 加班费（当前最终值）
  String? _overtimeWageFormula; // 加班费公式
  String? _jobname; // 公司名称（来自配置或已有记录）
  bool _isEmergencyAttendance = false; // 因天災、事變或突發事件出勤
  double? _requiredHours;
  final String _currencySymbol = RegionFactory.current.currencySymbol;

  // 深夜劳动时长（JP / KO 等地区）
  String _lateNightDuration = '0';
  double? _lateNightWage;

  // 请假相关字段
  bool _isLeaveMode = false; // false=加班, true=请假
  int? _leaveType; // 请假类型：1=带薪休假, 2=事假, 3=病假, 4=其他
  String _leaveDuration = '0'; // 请假时长
  double? _currentLeaveDeductionAmount; // 当前请假扣减金额（正数）

  // 弹窗展示设定控制项（仅影响加班模式）
  bool _showWorkDayType = false;
  bool _showStartEndTime = true;
  bool _showDuration = true;
  bool _showOvertimeWage = true;
  bool _showRemarkItem = true;
  bool _showTipItem = false;
  bool _showShift = false; // 班次選擇（可由「彈窗顯示設定」控制是否顯示）
  bool _showRequiredHours = false; // 應上班時數（默認不顯示，可在設定中開啟）
  double? _tip;

  // 綜合工時排班選擇：早班 / 中班 / 晚班 / 夜班 / 休息 / 日班
  String? _selectedShiftId;
  String? _legacyShiftLabel;
  ShiftConfig? _shiftConfig;
  WorkRecord? _autoPrefillRecord;
  bool _hasPrefillApplied = false;
  Map<String, dynamic> _attendanceConfig = {};

  String _formatAmount(double value) => NumberFormatHelper.formatAmount(value);

  int get _recordSystemType => widget.monthlyThresholdMode
      ? WorkSystemConstants.monthlyThresholdOvertime
      : WorkSystemConstants.fullTimeRecord;

  bool get _isMonthlyThresholdMode => widget.monthlyThresholdMode;

  @override
  void initState() {
    super.initState();
    final base = widget.record?.date ?? widget.initialDate ?? DateTime.now();
    _selectedRecordDate = DateTime(base.year, base.month, base.day);
    _workDuration = '0';
    _overtimeDuration = '0';
    _remark = '';
    _loadInitialData();

    if (widget.record != null) {
      // 若已有存儲的顏色，恢復到頂部色塊
      if (widget.record!.colorValue != null) {
        _manualColor = Color(widget.record!.colorValue!);
        _isManualColorChosen = false;
      }
      // 判断是请假还是加班：如果有leaveType或leaveDuration，则是请假
      if (widget.record!.leaveType != null ||
          widget.record!.leaveDuration != null) {
        _isLeaveMode = true;
        _leaveType = widget.record!.leaveType;
        if (widget.record!.leaveDuration != null) {
          _leaveDuration = AddWorkDialogUtils.minutesToDurationString(
            widget.record!.leaveDuration!,
          );
        }

        // 初始化当前记录的扣减金额
        AddWorkDialogUtils.calculateLeaveDeductionAmount(
          _leaveType,
          AddWorkDialogUtils.durationStringToHours(_leaveDuration),
          _prefHelper,
        ).then((value) {
          if (mounted) {
            setState(() {
              _currentLeaveDeductionAmount = value;
            });
          }
        });
      } else {
        // 恢复工作时长（duration 以分钟存储）
        _workDuration = AddWorkDialogUtils.minutesToDurationString(
          widget.record!.duration,
        );

        // 恢复加班时长（overtimeDuration 以分钟存储）
        if (widget.record!.overtimeDuration != null) {
          _overtimeDuration = AddWorkDialogUtils.minutesToDurationString(
            widget.record!.overtimeDuration!,
          );
        }

        // 恢复深夜時長（JP 専用）
        if (widget.record!.lateNightDuration != null) {
          _lateNightDuration = AddWorkDialogUtils.minutesToDurationString(
            widget.record!.lateNightDuration!,
          );
        }
      }

      _remark = widget.record!.remark;
      _tip = widget.record!.tip;
      _workDayType =
          widget.record!.workDayType ?? WorkDayTypeConstants.normalDay;

      // 恢復應上班時數
      if (widget.record!.requiredHours != null) {
        _requiredHours = requiredHoursFromMinutes(
          widget.record!.requiredHours!,
        );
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

      // 完整恢复加班费字段到 state
      _overtimeWage = widget.record!.overtimeWage;
      _overtimeWageFormula = widget.record!.overtimeWageFormula;

      // 恢复紧急出勤状态
      if (widget.record!.isEmergency != null) {
        _isEmergencyAttendance = widget.record!.isEmergency == 1;
      }
    } else {
      _requiredHours = null;
      // 如果传入了初始下班时间（打卡时），则自动填充并计算
      if (widget.initialEndTime != null) {
        _endTime = widget.initialEndTime;
        // 延迟执行，等待 _loadInitialData 完成
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _loadClockInTimeAndCalculate();
        });
      } else if (widget.loadClockInFromPrefs) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _loadClockInTimeAndCalculate();
        });
      }
    }
  }

  /// 自动带入：原样复制上一条（不含日期/备注），加班费由 [_recalculateOvertimeWage] 重算。
  void _applyPrefillFromLastRecord(WorkRecord prefill) {
    _startTime = prefill.startTime;
    _endTime = prefill.endTime;
    _workDuration = AddWorkDialogUtils.minutesToDurationString(
      prefill.duration,
    );
    if (prefill.overtimeDuration != null) {
      _overtimeDuration = AddWorkDialogUtils.minutesToDurationString(
        prefill.overtimeDuration!,
      );
    }
    _legacyShiftLabel = prefill.shiftText;
    _selectedShiftId = null;
    if (prefill.isEmergency != null) {
      _isEmergencyAttendance = prefill.isEmergency == 1;
    }
    if (prefill.colorValue != null) {
      _manualColor = Color(prefill.colorValue!);
      _isManualColorChosen = false;
    }
    _lateNightDuration = prefill.lateNightDuration != null
        ? AddWorkDialogUtils.minutesToDurationString(prefill.lateNightDuration!)
        : '0';
    _overtimeWage = null;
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
    final inferredId = AddWorkDialogUtils.inferShiftIdFromLabel(
      cfg,
      l10n,
      legacyLabel,
    );
    if (inferredId != null && mounted) {
      setState(() {
        _selectedShiftId = inferredId;
      });
    }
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
    final applied = await _applyLastRecordPrefill(
      showToast: false,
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
    if (!applied) await _syncWorkDayTypeAndRequiredHours();
  }

  void _clearPrefilledData() {
    setState(() {
      _hasPrefillApplied = false;
      _autoPrefillRecord = null;
      _startTime = null;
      _endTime = null;
      _workDuration = '0';
      _overtimeDuration = '0';
      _lateNightDuration = '0';
      _requiredHours = null;
      _legacyShiftLabel = null;
      _selectedShiftId = null;
      _isEmergencyAttendance = false;
      _manualColor = null;
      _isManualColorChosen = false;
      _overtimeWage = null;
      _overtimeWageFormula = null;
    });
    _syncWorkDayTypeAndRequiredHours();
  }

  /// 带入上一条记录（自动/手动共用）；成功返回 true。
  Future<bool> _applyLastRecordPrefill({
    required bool showToast,
    bool requireEnabled = true,
  }) async {
    if (widget.record != null ||
        widget.initialEndTime != null ||
        widget.loadClockInFromPrefs) {
      return false;
    }

    final prefill = await WorkRecordPrefillHelper.findRecentForSystemType(
      _prefHelper,
      requireEnabled: requireEnabled,
    );
    if (!mounted) return false;
    if (prefill == null) return false;

    _autoPrefillRecord = prefill;
    setState(() {
      _hasPrefillApplied = true;
      _applyPrefillFromLastRecord(prefill);
    });
    _restoreShiftFromLegacyLabel();
    await _syncWorkDayTypeAndRequiredHours(prefill: prefill);
    _recalculateOvertimeWage();

    if (showToast && mounted) {
      WorkRecordPrefillHelper.maybeShowPrefillToast(context);
    }
    return true;
  }

  /// 加载「弹窗展示设定」配置
  Future<void> _loadDialogItemVisibility() async {
    final config = await DialogFieldConfig.load();

    final bool showWorkDayType =
        DialogFieldConfig.getShowWorkDayType(config) ??
        RegionFactory.current.defaultShowWorkDayType;
    final bool showDuration = DialogFieldConfig.getShowDuration(config) ?? true;
    final bool showOvertimeWage =
        DialogFieldConfig.getShowOvertimeWage(config) ?? true;
    final bool showRemark = DialogFieldConfig.getShowRemark(config) ?? true;
    final bool showTip =
        RegionFactory.current.supportsTipField &&
        (DialogFieldConfig.getShowTip(config) ??
            RegionFactory.current.defaultShowTip);
    final bool showShift = DialogFieldConfig.getShowShift(config) ?? false;
    final bool showRequiredHours = DialogFieldConfig.getShowRequiredHours(
      config,
    );

    // 编辑：恢复当前记录；新建：保留 sync / prefill 已设置的值
    double? requiredHoursValue;
    if (widget.record != null && widget.record!.requiredHours != null) {
      requiredHoursValue = requiredHoursFromMinutes(
        widget.record!.requiredHours!,
      );
    } else {
      requiredHoursValue = _requiredHours;
    }

    // 新版合並開關；若沒有，兼容舊的 start/end 任一為 true
    final bool? startEndCombined = DialogFieldConfig.getShowStartEndTime(
      config,
    );
    final bool legacyStart = DialogFieldConfig.getShowStartTime(config);
    final bool legacyEnd = DialogFieldConfig.getShowEndTime(config);
    // 老板版：預設顯示上班 / 下班時間，方便記錄每天的上下班。
    final bool showStartEnd =
        startEndCombined ??
        (_isMonthlyThresholdMode ? true : (legacyStart || legacyEnd || true));

    if (!mounted) return;

    setState(() {
      _showWorkDayType = showWorkDayType;
      _showStartEndTime = showStartEnd;
      _showDuration = showDuration;
      _showOvertimeWage = _isMonthlyThresholdMode ? false : showOvertimeWage;
      _showRemarkItem = showRemark;
      _showTipItem = showTip;
      _showShift = showShift;
      _showRequiredHours = showRequiredHours;
      _requiredHours = requiredHoursValue;
    });

    // 应上班时数就绪后重算；自动带入不重推加班时长
    if (!_isMonthlyThresholdMode &&
        widget.record == null &&
        AddWorkDialogUtils.durationStringToHours(_workDuration) > 0) {
      if (_autoPrefillRecord != null) {
        _recalculateOvertimeWage();
      } else {
        await _recalculateFromWorkDuration();
      }
    }
  }

  void _openDialogItemSettings() {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const DialogItemSettingsPage()))
        .then((_) {
          // 返回後重新讀取設定並刷新當前彈窗（僅影響加班模式）
          _loadDialogItemVisibility();
        });
  }

  /// 綜合工時排班選擇控件：早班 / 中班 / 晚班 / 夜班 / 休息 / 日班
  Widget _buildShiftSelector() {
    final l10n = AppLocalizations.of(context)!;
    return FutureBuilder<ShiftConfig>(
      future: ShiftStore.load(context),
      builder: (context, snapshot) {
        final cfg = snapshot.data ?? _shiftConfig;
        if (cfg == null) return const SizedBox.shrink();
        // 始终用最新 load 结果，避免默认时间保存后仍读到旧空 map
        if (snapshot.hasData) _shiftConfig = cfg;

        final ids = cfg.enabledShiftIds;
        if (ids.isEmpty) return const SizedBox.shrink();

        final int firstRowCount = ids.length >= 3 ? 3 : ids.length;
        final int secondRowCount = ids.length > 3
            ? ids.length - firstRowCount
            : 0;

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
                        final id = ids[index];
                        final label = ShiftStore.labelForId(l10n, cfg, id);
                        return Expanded(child: _buildShiftBlock(id, label));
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
                          final id = ids[firstRowCount + index];
                          final label = ShiftStore.labelForId(l10n, cfg, id);
                          return Expanded(child: _buildShiftBlock(id, label));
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
          RegionFactory.current.isLateNightOvertimeEnabled(jobName: _jobname)) {
        final window = RegionFactory.current.lateNightWindowMinutesFor(
          jobName: _jobname,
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
      _calculateOvertimeDuration();
    });
    _recalculateOvertimeWage();
  }

  /// 單個班次塊，樣式參考 DurationPicker 的數字塊
  Widget _buildShiftBlock(String shiftId, String label) {
    final bool isSelected = _selectedShiftId == shiftId;
    final cfg = _shiftConfig;
    final Color base = cfg == null
        ? AppColors.primary
        : ShiftStore.colorForId(cfg, shiftId);
    return GestureDetector(
      onTap: () {
        final selecting = !isSelected;
        setState(() {
          // 再次點擊同一個班次時，取消選中
          final nextId = selecting ? shiftId : null;
          // 选中排班时，让排班颜色接管顶部色块
          if (nextId != null) {
            _manualColor = null;
          }
          _selectedShiftId = nextId;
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

  // 从 SharedPreferences 读取上班打卡时间并自动计算
  Future<void> _loadClockInTimeAndCalculate() async {
    final prefs = await SharedPreferences.getInstance();
    final dateKey =
        '${_selectedRecordDate.year.toString().padLeft(4, '0')}-'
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
    setState(() {
      if (prefill.rest) {
        _workDayType = holiday
            ? WorkDayTypeConstants.publicHoliday
            : WorkDayTypeConstants.scheduledOff;
        _requiredHours = null;
        _selectedShiftId = null;
        _workDuration = '0';
        _overtimeDuration = '0';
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
            _calculateOvertimeDuration();
          }
        }
      }
    });
    return !prefill.rest && prefill.minutes > 0;
  }

  /// 按当天日期检测日类型；复制上一条时仅日类型一致才带入应上班。
  Future<void> _syncWorkDayTypeAndRequiredHours({WorkRecord? prefill}) async {
    final type = await WorkDayTypeHelper.detectWorkDayType(_selectedRecordDate);
    if (!mounted) return;
    setState(() {
      _workDayType = type;
      if (prefill != null) {
        _requiredHours = requiredHoursFromPrefillIfSameDayType(
          prefill: prefill,
          todayWorkDayType: type,
        );
      } else {
        // 新建记录：平日且开启自动计算工时时，把「规定工时 Required Hours」
        // 当成默认的应上班时数基准（避免默认 8h）。
        final shouldUseAttendanceBase = _attendanceConfig.isNotEmpty &&
            AttendanceConfig.getAutoCalculateDuration(_attendanceConfig) &&
            type == WorkDayTypeConstants.normalDay;

        _requiredHours = shouldUseAttendanceBase
            ? roundRequiredHours(
                AttendanceConfig.getRequiredHours(_attendanceConfig),
              )
            : null;
      }
    });
  }

  /// 修复点：新增/弹窗写库时，若 `_requiredHours` 为 null 会导致记录里没有保存
  /// requiredHours，回到首页就会用地区默认 8h。
  void _applyRequiredHoursFromAttendanceConfigIfNeeded() {
    if (widget.record != null) return;
    if (_requiredHours != null) return;
    if (_workDayType != WorkDayTypeConstants.normalDay) return;
    if (_attendanceConfig.isEmpty) return;
    if (!AttendanceConfig.getAutoCalculateDuration(_attendanceConfig)) return;

    setState(() {
      _requiredHours = roundRequiredHours(
        AttendanceConfig.getRequiredHours(_attendanceConfig),
      );
      _calculateOvertimeDuration();
    });
    _recalculateOvertimeWage();
  }

  Future<void> _loadInitialData() async {
    if (widget.record == null) {
      if (widget.initialEndTime == null && !widget.loadClockInFromPrefs) {
        final applied = await _applyLastRecordPrefill(showToast: true);
        if (!applied) await _syncWorkDayTypeAndRequiredHours();
      } else {
        await _syncWorkDayTypeAndRequiredHours();
      }
    }

    final salaryConfig = await SalaryConfig.load();
    final shiftConfig = await ShiftStore.load(context);
    _attendanceConfig = await AttendanceConfig.load();
    if (!mounted) return;

    // 解决：设置里的「规定工时 Required Hours」不影响首页新增/补录的默认应上班时数。
    _applyRequiredHoursFromAttendanceConfigIfNeeded();

    final monthlySalary = SalaryConfig.getMonthlySalary(salaryConfig);
    final hourlySalary = SalaryConfig.getHourlySalary(salaryConfig);
    final companyName = SalaryConfig.getCompanyName(salaryConfig);

    final record = widget.record;
    setState(() {
      _shiftConfig = shiftConfig;
      if (monthlySalary > 0) {
        _monthlySalary = monthlySalary;
      } else if ((record?.monthlySalary ?? 0) > 0) {
        _monthlySalary = record!.monthlySalary;
      } else {
        _monthlySalary = monthlySalary;
      }
      if (hourlySalary > 0) {
        _hourlySalary = hourlySalary;
      } else if ((record?.hourlyWage ?? 0) > 0) {
        _hourlySalary = record!.hourlyWage;
      } else if ((record?.overtimeHourlyWage ?? 0) > 0) {
        _hourlySalary = record!.overtimeHourlyWage;
      } else {
        _hourlySalary = hourlySalary;
      }
      _jobname = companyName.isNotEmpty ? companyName : record?.jobname;
    });

    // best-effort: restore selected shiftId from legacy label (old records)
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
    }
    if (widget.record == null && mounted) _recalculateOvertimeWage();

    // 老板版：上班打卡后补下班时间时，等薪资与出勤设置加载完再算一次工时与加班费。
    if (widget.record != null && widget.initialEndTime != null && mounted) {
      _calculateWorkDurationFromTime();
    }
    // 老板版：之前未设定薪资时记录的工时，加班费为空；设定薪资后再次打开并储存即可补算。
    final existingRecord = widget.record;
    if (existingRecord != null &&
        widget.initialEndTime == null &&
        mounted &&
        existingRecord.overtimeWage == null &&
        existingRecord.duration > 0 &&
        existingRecord.leaveType == null &&
        (_hourlySalary ?? 0) > 0) {
      _recalculateOvertimeWage();
    }
  }

  /// 依据当前总工时 [_workDuration] 推算加班时长，并计算加班费与公式（新建/自动带入后调用）。
  Future<void> _recalculateFromWorkDuration() async {
    if (widget.record != null) return;

    if (AddWorkDialogUtils.durationStringToHours(_workDuration) <= 0) {
      if (mounted) {
        setState(() {
          _overtimeDuration = '0';
          _overtimeWage = null;
          _overtimeWageFormula = null;
        });
      }
      return;
    }

    final type = await WorkDayTypeHelper.detectWorkDayType(_selectedRecordDate);
    if (!mounted) return;
    setState(() {
      _workDayType = type;
      _calculateOvertimeDuration();
    });
    _recalculateOvertimeWage();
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
    if (widget.record == null && mounted) _recalculateOvertimeWage();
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
        _overtimeDuration = '0';
        _startTime = null;
        _endTime = null;
      });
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
  }

  void _showToast(String message) {
    ToastHelper.show(context, message);
  }

  // 根据开始和结束时间计算工作时长
  void _calculateWorkDurationFromTime() {
    if (_startTime != null && _endTime != null) {
      final effectiveMinutes = AddWorkDialogUtils.calcWorkMinutesFromTime(
        _startTime!,
        _endTime!,
      );
      setState(() {
        _workDuration = AddWorkDialogUtils.minutesToDurationString(
          effectiveMinutes,
        );
        _calculateOvertimeDuration();
        if (RegionFactory.current.isLateNightOvertimeEnabled(
          jobName: _jobname,
        )) {
          final window = RegionFactory.current.lateNightWindowMinutesFor(
            jobName: _jobname,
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
      _recalculateOvertimeWage();
    }
  }

  // 计算加班时长
  void _calculateOvertimeDuration() {
    if (_isMonthlyThresholdMode) {
      _overtimeDuration = '0';
      return;
    }
    final workHours = AddWorkDialogUtils.durationStringToHours(_workDuration);
    if (workHours <= 0) {
      _overtimeDuration = '0';
      return;
    }

    final normalHours = getRequiredHours(_workDayType, _requiredHours);
    final overtimeHours = OvertimeByEndTimeHelper.resolveOvertimeHours(
      attendanceConfig: _attendanceConfig,
      workDayType: _workDayType,
      totalWorkHours: workHours,
      normalHours: normalHours,
      startTime: _startTime,
      endTime: _endTime,
      record: widget.record,
      date: _selectedRecordDate,
      jobName: _jobname,
    );

    final overtimeMinutes = (overtimeHours * 60).round();
    _overtimeDuration = AddWorkDialogUtils.minutesToDurationString(
      overtimeMinutes,
    );
  }

  void _applyWorkDayTypeChange(int type) {
    if (_workDayType == type) return;
    setState(() {
      _workDayType = type;
      if (widget.record == null &&
          type == WorkDayTypeConstants.normalDay &&
          _attendanceConfig.isNotEmpty &&
          AttendanceConfig.getAutoCalculateDuration(_attendanceConfig)) {
        _requiredHours = roundRequiredHours(
          AttendanceConfig.getRequiredHours(_attendanceConfig),
        );
      } else {
        _requiredHours = null;
      }
      _calculateOvertimeDuration();
    });
    _recalculateOvertimeWage();
  }

  void _recalculateOvertimeWage() {
    if (_isMonthlyThresholdMode) {
      if (widget.record == null) {
        setState(() {
          _overtimeWage = null;
          _overtimeWageFormula = null;
        });
      }
      return;
    }
    if (_hourlySalary == null || _hourlySalary! <= 0) {
      if (widget.record == null) {
        setState(() {
          _overtimeWage = null;
          _overtimeWageFormula = null;
        });
      }
      return;
    }

    final actualTotalHours = AddWorkDialogUtils.durationStringToHours(
      _workDuration,
    );
    if (actualTotalHours <= 0) {
      setState(() {
        _overtimeWage = null;
        _overtimeWageFormula = null;
      });
      return;
    }

    final normalHours = getRequiredHours(_workDayType, _requiredHours);
    final overtimeHours = AddWorkDialogUtils.durationStringToHours(
      _overtimeDuration,
    );
    final totalHoursForWage = OvertimeByEndTimeHelper.resolveTotalHoursForWage(
      attendanceConfig: _attendanceConfig,
      workDayType: _workDayType,
      normalHours: normalHours,
      overtimeHours: overtimeHours,
      clockWorkHours: actualTotalHours,
      endTime: _endTime,
    );
    final lateNightHours = AddWorkDialogUtils.durationStringToHours(
      _lateNightDuration,
    );

    final result = RegionFactory.current.calculateMonthlyOvertime(
      workDayType: _workDayType,
      totalHours: totalHoursForWage,
      hourlySalary: _hourlySalary!,
      normalHours: normalHours,
      isEmergency: _isEmergencyAttendance,
      lateNightHours: lateNightHours,
      record: widget.record,
      date: _selectedRecordDate,
      jobName: _jobname,
    );

    setState(() {
      _overtimeWage = result['overtimeWage'] as double?;
      _overtimeWageFormula = result['overtimeWageFormula'] as String?;
      _lateNightWage = result['lateNightWage'] as double?;
    });
  }

  // 手動選擇的顏色（點擊頂部色塊切換），優先級最高
  Color? _manualColor;
  bool _isManualColorChosen = false;

  /// 取得當前記錄在彈窗頂部顯示的顏色：
  /// 0. 若用戶手動點擊色塊選擇了顏色 => 直接使用手動顏色
  /// 1. 若已選擇班次 => 使用班次色
  /// 2. 其他情況 => 主題紫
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
    return AppColors.primary;
  }

  /// 顶部色块颜色选择弹窗
  Future<void> _showColorPickerDialog() async {
    final picked = await showRecordColorPickerDialog(
      context,
      currentColor: _manualColor,
    );
    if (picked != null && mounted) {
      setState(() {
        _manualColor = picked;
        _isManualColorChosen = true;
      });
    }
  }

  Future<void> _saveRecord() async {
    final l10n = AppLocalizations.of(context)!;

    if (_isLeaveMode) {
      if (_leaveType == null) {
        _showToast(l10n.msgSelectLeaveType);
        return;
      }
      final leaveDurationHours = AddWorkDialogUtils.durationStringToHours(
        _leaveDuration,
      );
      if (leaveDurationHours <= 0) {
        _showToast(l10n.msgInputValidLeaveDuration);
        return;
      }
      if (_leaveType == Constants.leaveSpecial &&
          !SpecialLeaveQuota.isValidLeaveHours(leaveDurationHours)) {
        _showToast(l10n.msgSpecialLeaveMinHalfDay);
        return;
      }
      if (_leaveType == Constants.leaveCompensatory &&
          !CompensatoryLeaveBank.isValidUseHours(leaveDurationHours)) {
        _showToast(l10n.msgCompensatoryUseMinOneHour);
        return;
      }
      final leaveDurationMinutes = (leaveDurationHours * 60).round();

      final existing = widget.record;
      final record = WorkRecord(
        id: existing?.id,
        date: _selectedRecordDate,
        duration: 0,
        systemType: _recordSystemType,
        createdAt: existing?.createdAt,
        isDeleted: existing?.isDeleted ?? 0,
        clockInLocation: existing?.clockInLocation,
        clockOutLocation: existing?.clockOutLocation,
      );

      record.startTime = _startTime ?? const TimeOfDay(hour: 0, minute: 0);
      record.endTime = _endTime ?? const TimeOfDay(hour: 0, minute: 0);
      record.remark = _remark;
      record.workDayType = _workDayType;
      record.leaveType = _leaveType;
      record.leaveDuration = leaveDurationMinutes;
      record.leaveDeductionAmount =
          (_currentLeaveDeductionAmount != null &&
              _currentLeaveDeductionAmount! > 0)
          ? _currentLeaveDeductionAmount
          : 0.0;
      if (_shiftConfig != null) {
        if (_selectedShiftId != null && _selectedShiftId!.isNotEmpty) {
          record.shiftText = ShiftStore.labelForId(
            l10n,
            _shiftConfig!,
            _selectedShiftId!,
          );
        } else {
          record.shiftText = null;
        }
      } else {
        record.shiftText = existing?.shiftText;
      }
      record.requiredHours = saveRequiredHours(_workDayType, _requiredHours);
      record.colorValue = _getCurrentRecordColor().value;
      record.syncStatus = 0;
      await RegionFactory.current.stampSalarySnapshotOnRecord(record);

      Navigator.pop(context, record);
    } else {
      final durationHours = AddWorkDialogUtils.durationStringToHours(
        _workDuration,
      );
      final durationMinutes = (durationHours * 60).round();
      final overtimeMinutes = _isMonthlyThresholdMode
          ? 0
          : (AddWorkDialogUtils.durationStringToHours(_overtimeDuration) * 60)
                .round();

      final existing = widget.record;
      final record = WorkRecord(
        id: existing?.id,
        date: _selectedRecordDate,
        duration: durationMinutes,
        systemType: _recordSystemType,
        createdAt: existing?.createdAt,
        isDeleted: existing?.isDeleted ?? 0,
        clockInLocation: existing?.clockInLocation,
        clockOutLocation: existing?.clockOutLocation,
      );

      record.startTime = _startTime ?? const TimeOfDay(hour: 0, minute: 0);
      record.endTime = _endTime ?? const TimeOfDay(hour: 0, minute: 0);
      record.remark = _remark;
      record.tip = (_tip != null && _tip! > 0) ? _tip : null;
      record.jobname = _jobname;
      record.workDayType = _workDayType;
      record.overtimeDuration = overtimeMinutes > 0 ? overtimeMinutes : null;
      record.monthlySalary = _monthlySalary;
      record.hourlyWage = _hourlySalary;
      record.overtimeHourlyWage = _hourlySalary;
      if (!_isMonthlyThresholdMode) {
        record.overtimeWageFormula = _overtimeWageFormula;
        record.overtimeWage = _overtimeWage;
      }
      record.isEmergency = _isEmergencyAttendance ? 1 : 0;
      if (_shiftConfig != null) {
        if (_selectedShiftId != null && _selectedShiftId!.isNotEmpty) {
          record.shiftText = ShiftStore.labelForId(
            l10n,
            _shiftConfig!,
            _selectedShiftId!,
          );
        } else {
          record.shiftText = null;
        }
      } else {
        record.shiftText = existing?.shiftText;
      }
      record.requiredHours = saveRequiredHours(_workDayType, _requiredHours);
      final lateNightHours = AddWorkDialogUtils.durationStringToHours(
        _lateNightDuration,
      );
      final lateNightMinutes = (lateNightHours * 60).round();
      record.lateNightDuration = lateNightMinutes > 0 ? lateNightMinutes : null;
      record.lateNightWage = (lateNightMinutes > 0 && (_lateNightWage ?? 0) > 0)
          ? _lateNightWage
          : null;
      record.colorValue = _getCurrentRecordColor().value;
      record.syncStatus = 0;
      await RegionFactory.current.stampSalarySnapshotOnRecord(record);

      Navigator.pop(context, record);
    }
  }

  // 删除当前记录（仅编辑模式）
  Future<void> _handleDelete() async {
    if (widget.record == null) return;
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

    if (confirm == true) {
      await _prefHelper.deleteRecord(widget.record!.id);
      if (mounted) {
        // 返回 null 表示记录已删除
        Navigator.pop(context, null);
      }
    }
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
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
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
                                context,
                                _selectedRecordDate,
                              ),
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
                      // 右侧：标签切换
                      Row(
                        children: [
                          _buildTabText(
                            AppLocalizations.of(context)!.dialogTabWorkHours,
                            !_isLeaveMode,
                            onTap: () => setState(() => _isLeaveMode = false),
                          ),
                          const SizedBox(width: 20),
                          _buildTabText(
                            AppLocalizations.of(context)!.sectionLeave,
                            _isLeaveMode,
                            onTap: () => setState(() {
                              _isLeaveMode = true;
                              // 切换到请假模式时，默认选择带薪休假
                              if (_leaveType == null) {
                                _leaveType = 1;
                              }
                            }),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // 顶部与第一个条目之间的分割线
                const Divider(
                  height: 1,
                  indent: 16,
                  color: AppColors.dividerDialog,
                ),
                if (!_isLeaveMode) ...[
                  // 加班模式的内容（受「弹窗展示设定」控制）
                  if (_showWorkDayType) ...[
                    WorkDayTypeInlineRow(
                      selectedType: _workDayType,
                      onSelected: _applyWorkDayTypeChange,
                    ),
                    Divider(
                      height: 1,
                      indent: 16,
                      color: AppColors.dividerDialog,
                    ),
                  ],
                  // 排班選擇（僅加班模式，且可由「彈窗顯示設定」控制是否顯示）
                  if (_showShift) ...[
                    _buildShiftSelector(),
                    Divider(
                      height: 1,
                      indent: 16,
                      color: AppColors.dividerDialog,
                    ),
                  ],
                  // 上下班時間只在综合工时模式中有，展示與否由合併的「上下班時間」開關控制
                  if (_showStartEndTime) ...[
                    _buildTimeItem(
                      AppLocalizations.of(context)!.labelClockInTime,
                      _startTime,
                      () => _selectTime(true),
                      subText: widget.record?.clockInLocation,
                    ),
                    Divider(
                      height: 1,
                      indent: 16,
                      color: AppColors.dividerDialog,
                    ),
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
                                            _workDuration,
                                          ) *
                                          60)
                                      .round(),
                            )
                          : 0,
                    ),
                    Divider(
                      height: 1,
                      indent: 16,
                      color: AppColors.dividerDialog,
                    ),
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
                      height: 1,
                      indent: 16,
                      color: AppColors.dividerDialog,
                    ),
                  ],
                  if (_showTipItem) ...[
                    _buildItem(
                      AppLocalizations.of(context)!.labelTip,
                      trailingText: _formatAmount(_tip ?? 0.0),
                      icon: Icons.payments_outlined,
                      onTap: _showTipDialog,
                    ),
                    Divider(
                      height: 1,
                      indent: 16,
                      color: AppColors.dividerDialog,
                    ),
                  ],
                  if (_showDuration)
                    // 工作时长：使用与加班弹窗相同的 DurationPickerWidget，直接在当前弹窗中选择
                    DurationPickerWidget(
                      initialDuration: _workDuration,
                      title: AppLocalizations.of(context)!.labelWorkDuration,
                      scrollToThirdRow: true, // 综合工时默认滚动到第三行
                      onDurationChanged: (String duration) {
                        setState(() {
                          _workDuration = duration;
                          _calculateOvertimeDuration();
                        });
                        if (!_isMonthlyThresholdMode) {
                          _recalculateOvertimeWage();
                        }
                      },
                    ),
                  if (_showDuration &&
                      RegionFactory.current.isLateNightOvertimeEnabled(
                        jobName: _jobname,
                      )) ...[
                    Divider(
                      height: 1,
                      indent: 16,
                      color: AppColors.dividerDialog,
                    ),
                    _buildItem(
                      RegionFactory.current.getLateNightWorkFieldLabel(context),
                      trailingText: _formatLateNightDuration(
                        _lateNightDuration,
                      ),
                      trailingColor: AppColors.primary,
                      onTap: _showLateNightDurationDialog,
                    ),
                  ],
                  if (_showOvertimeWage) ...[
                    Divider(
                      height: 1,
                      indent: 16,
                      color: AppColors.dividerDialog,
                    ),
                    _buildWageItem(
                      AppLocalizations.of(context)!.labelOvertimeFee,
                      wage: _overtimeWage,
                      formula: _overtimeWageFormula,
                    ),
                  ],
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
                ] else ...[
                  // 请假模式的内容
                  FutureBuilder<Map<String, String?>>(
                    future: _getLeaveTypeDisplayData(),
                    builder: (context, snapshot) {
                      final leaveTypeName =
                          snapshot.data?['name'] ??
                          AppLocalizations.of(context)!.hintClickToSelect;
                      final deductionText = snapshot.data?['deduction'];
                      return _buildItemWithInlineAmount(
                        AppLocalizations.of(context)!.labelLeaveType,
                        trailingText: leaveTypeName,
                        amountText: deductionText,
                        onTap: _showLeaveTypeSelectionDialog,
                      );
                    },
                  ),
                  Divider(
                    height: 1,
                    indent: 16,
                    color: AppColors.dividerDialog,
                  ),
                  DurationPickerWidget(
                    initialDuration: _leaveDuration,
                    title: AppLocalizations.of(context)!.labelLeaveDuration,
                    onDurationChanged: (String duration) {
                      setState(() {
                        _leaveDuration = duration;
                      });
                      // 更新当前扣减金额
                      AddWorkDialogUtils.calculateLeaveDeductionAmount(
                        _leaveType,
                        AddWorkDialogUtils.durationStringToHours(duration),
                        _prefHelper,
                      ).then((value) {
                        if (mounted) {
                          setState(() {
                            _currentLeaveDeductionAmount = value;
                          });
                        }
                      });
                    },
                  ),
                  if (!Constants.isPaidLeaveType(_leaveType)) ...[
                    _buildItem(
                      AppLocalizations.of(context)!.labelLeaveDeductionAmount,
                      trailingText: _currentLeaveDeductionAmount != null
                          ? '-${_formatAmount(_currentLeaveDeductionAmount!)}'
                          : '-${_formatAmount(0)}',
                      onTap: _showLeaveDeductionFormulaDialog,
                    ),
                    const Divider(
                      height: 1,
                      indent: 16,
                      color: AppColors.dividerDialog,
                    ),
                  ],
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
                      // 取消按钮 (flex: 2)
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
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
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
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: Text(
                                _hasPrefillApplied
                                    ? AppLocalizations.of(
                                        context,
                                      )!.btnClearPrefill
                                    : AppLocalizations.of(
                                        context,
                                      )!.btnAutofillLastRecord,
                                maxLines: 2,
                                softWrap: true,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 16,
                                  height: 1.2,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                      // 编辑模式下显示删除按钮 (flex: 2)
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
                                  horizontal: 8,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: Text(
                                AppLocalizations.of(context)!.btnDelete,
                                maxLines: 2,
                                softWrap: true,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 16,
                                  height: 1.2,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(width: 16),
                      // 保存按钮 (flex: 3)
                      Expanded(
                        flex: 3,
                        child: SizedBox(
                          height: 54,
                          child: ElevatedButton(
                            onPressed: _saveRecord,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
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
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 28,
            vertical: 24,
          ),
          title: Text(
            RegionFactory.current.getLateNightWorkFieldLabel(context),
          ),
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
                if (!_isMonthlyThresholdMode) _recalculateOvertimeWage();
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

  Widget _buildItem(
    String title, {
    String? trailingText,
    VoidCallback? onTap,
    IconData? icon,
    Color? trailingColor,
  }) {
    // 根据title自动选择图标
    IconData? defaultIcon;
    if (icon == null) {
      if (title == AppLocalizations.of(context)!.labelWorkDayType) {
        defaultIcon = Icons.work_outline;
      } else if (title == AppLocalizations.of(context)!.labelRemark) {
        defaultIcon = Icons.description_outlined;
      } else if (title ==
          AppLocalizations.of(context)!.labelLeaveDeductionAmount) {
        defaultIcon = Icons.account_balance_wallet_outlined;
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
              Icon(displayIcon, size: 20, color: AppColors.icon),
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
            const SizedBox(width: 8),
            if (trailingText != null)
              Expanded(
                child: Text(
                  trailingText,
                  textAlign: TextAlign.end,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 16,
                    color:
                        title ==
                            AppLocalizations.of(
                              context,
                            )!.labelLeaveDeductionAmount
                        ? AppColors.buttonDangerText
                        : (trailingColor ?? AppColors.dialogItemValue),
                    fontWeight: FontWeight.w600,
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

  Widget _buildItemWithInlineAmount(
    String title, {
    String? trailingText,
    String? amountText,
    VoidCallback? onTap,
  }) {
    // 自动选择图标（目前只用于请假类型）
    IconData? defaultIcon;
    if (title == AppLocalizations.of(context)!.labelLeaveType) {
      defaultIcon = Icons.card_travel_outlined;
    }

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            if (defaultIcon != null) ...[
              Icon(defaultIcon, size: 20, color: AppColors.icon),
              const SizedBox(width: 12),
            ],
            if (title == AppLocalizations.of(context)!.labelLeaveType) ...[
              // 只针对「请假类型」这一行做特殊布局：右侧区域更长，金额字体更小
              Expanded(
                flex: 1,
                child: Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppColors.dialogItemTitle,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (trailingText != null)
                Expanded(
                  flex: 2,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Flexible(
                        child: Text(
                          trailingText,
                          textAlign: TextAlign.end,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          style: const TextStyle(
                            fontSize: 16,
                            color: AppColors.dialogItemValue,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      if (amountText != null) ...[
                        const SizedBox(width: 4),
                        Text(
                          amountText,
                          textAlign: TextAlign.end,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          style: const TextStyle(
                            fontSize: 10, // 金额更小字号
                            color: AppColors.textTertiary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
            ] else ...[
              // 其他行保持原有布局，不动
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
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Flexible(
                        child: Text(
                          trailingText,
                          textAlign: TextAlign.end,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          style: const TextStyle(
                            fontSize: 16,
                            color: AppColors.dialogItemValue,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      if (amountText != null) ...[
                        const SizedBox(width: 4),
                        Text(
                          amountText,
                          textAlign: TextAlign.end,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textTertiary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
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

  Widget _buildWageItem(String title, {double? wage, String? formula}) {
    final displayText = wage == null ? '-' : _formatAmount(wage);
    return InkWell(
      onTap: () => _showOvertimeWageDetailDialog(title, wage, formula),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFF2F2FD),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0x1A636AE8), width: 1),
        ),
        child: Row(
          children: [
            Expanded(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: AppColors.primary,
                    ),
                  ),
                  if (formula != null && formula.isNotEmpty) ...[
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        '($formula)',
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
            const Icon(Icons.chevron_right, color: AppColors.primary, size: 18),
          ],
        ),
      ),
    );
  }

  Future<void> _showOvertimeWageDetailDialog(
    String title,
    double? calculatedWage,
    String? formula,
  ) async {
    // 输入框始终为空，不回显值，只让用户输入
    final controller = TextEditingController();
    bool localIsEmergencyAttendance = _isEmergencyAttendance;
    int localWorkDayType = _workDayType;
    double? localRequiredHours = localWorkDayType == _workDayType
        ? _requiredHours
        : null;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            // 重新计算（当开关改变时）
            double? localRecalculatedWage;
            String? localRecalculatedFormula;
            final localLateNightHours =
                AddWorkDialogUtils.durationStringToHours(_lateNightDuration);

            if (_hourlySalary != null && _hourlySalary! > 0) {
              final actualTotalHours = AddWorkDialogUtils.durationStringToHours(
                _workDuration,
              );
              if (actualTotalHours > 0) {
                final normalHours = getRequiredHours(
                  localWorkDayType,
                  localRequiredHours,
                );
                final overtimeHours = AddWorkDialogUtils.durationStringToHours(
                  _overtimeDuration,
                );
                final totalHours =
                    OvertimeByEndTimeHelper.resolveTotalHoursForWage(
                      attendanceConfig: _attendanceConfig,
                      workDayType: localWorkDayType,
                      normalHours: normalHours,
                      overtimeHours: overtimeHours,
                      clockWorkHours: actualTotalHours,
                      endTime: _endTime,
                    );
                final result = RegionFactory.current.calculateMonthlyOvertime(
                  workDayType: localWorkDayType,
                  totalHours: totalHours,
                  hourlySalary: _hourlySalary!,
                  normalHours: normalHours,
                  isEmergency: localIsEmergencyAttendance,
                  lateNightHours: localLateNightHours,
                  record: widget.record,
                  date: _selectedRecordDate,
                  jobName: _jobname,
                );
                localRecalculatedWage = result['overtimeWage'] as double?;
                localRecalculatedFormula =
                    result['overtimeWageFormula'] as String?;
              }
            }

            return AlertDialog(
              backgroundColor: AppColors.backgroundWhite,
              title: Text(title),
              content: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 320, maxWidth: 400),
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
                              localRequiredHours = null;
                            });
                          },
                        ),
                        const SizedBox(height: 16),
                      ],
                      if (RegionFactory
                          .current
                          .supportsEmergencyAttendance) ...[
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                TwLabels.emergencyAttendance,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            Switch(
                              value: localIsEmergencyAttendance,
                              activeThumbColor: AppColors.primary,
                              activeTrackColor: AppColors.primary.withValues(
                                alpha: 0.5,
                              ),
                              onChanged: (value) {
                                setDialogState(() {
                                  localIsEmergencyAttendance = value;
                                });
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                      ],
                      if (localRecalculatedFormula != null &&
                          localRecalculatedFormula.isNotEmpty) ...[
                        Text(
                          AppLocalizations.of(context)!.labelFormula,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F5F5),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            localRecalculatedFormula,
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          RegionFactory.current
                              .getMonthlyOvertimeRuleDescription(
                                context,
                                localWorkDayType,
                                isEmergency: localIsEmergencyAttendance,
                              ),
                          style: AppText.caption.copyWith(
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                        Builder(
                          builder: (ctx) {
                            final nightRule = RegionFactory.current
                                .getLateNightOvertimeRuleDescription(ctx);
                            if (nightRule.isEmpty || localLateNightHours <= 0) {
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
                        const SizedBox(height: 16),
                      ],
                      Text(
                        AppLocalizations.of(context)!.labelResult,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        localRecalculatedWage != null
                            ? _formatAmount(localRecalculatedWage)
                            : '-',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        AppLocalizations.of(context)!.labelCustomAmount,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      MoneyAmountTextField(
                        controller: controller,
                        decoration: InputDecoration(
                          hintText: AppLocalizations.of(
                            context,
                          )!.hintInputAmount,
                          suffixText: _currencySymbol,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: Color(0xFFD1D5DB),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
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
                    FocusManager.instance.primaryFocus?.unfocus();
                    setState(() {
                      _isEmergencyAttendance = localIsEmergencyAttendance;
                    });
                    if (localWorkDayType != _workDayType) {
                      _applyWorkDayTypeChange(localWorkDayType);
                    } else {
                      _calculateOvertimeDuration();
                      _recalculateOvertimeWage();
                    }

                    final inputText = controller.text.trim();
                    if (inputText.isNotEmpty) {
                      final inputValue = NumberFormatHelper.parseAmountInput(
                        inputText,
                      );
                      if (inputValue == null || inputValue < 0) {
                        ToastHelper.show(
                          context,
                          AppLocalizations.of(context)!.msgInputValidAmount,
                        );
                        return;
                      }
                      setState(() {
                        _overtimeWage = inputValue;
                      });
                    }
                    Navigator.pop(dialogContext);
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
            );
          },
        );
      },
    );
  }

  void _showRemarkDialog() async {
    final newRemark = await showRemarkDialog(
      context: context,
      initialRemark: _remark,
    );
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
          autofocus: true,
          decoration: InputDecoration(
            hintText: l10n.hintEnterTip,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.primary),
            ),
          ),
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

  // 选择上班 / 下班时间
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
      // 如果两个时间都有了，自动计算工作时长
      if (_startTime != null && _endTime != null) {
        _calculateWorkDurationFromTime();
      }
    }
  }

  // 构建时间选择项
  Widget _buildTimeItem(
    String title,
    TimeOfDay? time,
    VoidCallback onTap, {
    String? subText,
    int dayOffset = 0,
  }) {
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
          horizontal: 16,
          vertical: hasSubText ? 12 : 16,
        ),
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
                          text: AddWorkDialogUtils.formatTimeOfDay(time),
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
    final picked = await showRequiredHoursPicker(
      context,
      current: _requiredHours,
    );
    if (picked != null) {
      setState(() => _requiredHours = picked);
      _calculateOvertimeDuration();
      _recalculateOvertimeWage();
    }
  }

  Widget _buildTabText(String label, bool isSelected, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              color: isSelected ? AppColors.primary : AppColors.dialogItemTitle,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (isSelected)
            Container(
              margin: const EdgeInsets.only(top: 4),
              height: 2,
              width: label.length * 8.0, // 根据文字长度调整下划线宽度
              color: AppColors.primary,
            ),
        ],
      ),
    );
  }

  Future<Map<String, String?>> _getLeaveTypeDisplayData() async {
    final l10n = AppLocalizations.of(context)!;
    if (_leaveType == null) {
      return {'name': l10n.hintClickToSelect, 'deduction': null};
    }

    final leaveTypeName = Constants.leaveTypeName(l10n, _leaveType);
    if (leaveTypeName.isEmpty) {
      return {'name': l10n.hintClickToSelect, 'deduction': null};
    }

    if (Constants.isPaidLeaveType(_leaveType)) {
      return {'name': leaveTypeName, 'deduction': null};
    }

    final salaryConfig = await SalaryConfig.load();
    final hourlySalary = SalaryConfig.getHourlySalary(salaryConfig);
    final deductionText = await AddWorkDialogUtils.leaveDeductionRateText(
      l10n,
      _leaveType!,
      hourlySalary,
    );

    return {'name': leaveTypeName, 'deduction': deductionText};
  }

  void _showLeaveTypeSelectionDialog() async {
    final l10n = AppLocalizations.of(context)!;
    final salaryConfig = await SalaryConfig.load();
    final hourlySalary = SalaryConfig.getHourlySalary(salaryConfig);

    final Map<int, String?> deductionTexts = {};
    for (final def in await LeaveTypeCatalog.deductible()) {
      deductionTexts[def.id] = await AddWorkDialogUtils.leaveDeductionRateText(
        l10n,
        def.id,
        hourlySalary,
      );
    }

    if (!mounted) return;

    final typeValue = await LeaveTypePickerDialog.show(
      context: context,
      currentType: _leaveType,
      deductionTexts: deductionTexts,
      forYear: _selectedRecordDate.year,
    );
    if (typeValue == null || !mounted) return;

    setState(() {
      _leaveType = typeValue;
    });
    final amount = await AddWorkDialogUtils.calculateLeaveDeductionAmount(
      _leaveType,
      AddWorkDialogUtils.durationStringToHours(_leaveDuration),
      _prefHelper,
    );
    if (!mounted) return;
    setState(() {
      _currentLeaveDeductionAmount = amount;
    });
  }

  void _showLeaveDeductionFormulaDialog() async {
    if (_leaveType == null || Constants.isPaidLeaveType(_leaveType)) {
      // 带薪 / 特休，不显示计算公式
      return;
    }

    final l10n = AppLocalizations.of(context)!;
    final leaveTypeName = Constants.leaveTypeName(l10n, _leaveType);
    if (leaveTypeName.isEmpty) return;

    // 获取请假时长（小时）
    final leaveHours = AddWorkDialogUtils.durationStringToHours(_leaveDuration);

    // 获取时薪和扣款设置
    final prefs = await SharedPreferences.getInstance();
    final salaryConfig = await SalaryConfig.load();
    final hourlySalary = SalaryConfig.getHourlySalary(salaryConfig);

    final prefix = LeaveDeductionConfig.prefixForType(_leaveType!);
    final modeKey = LeaveDeductionConfig.modeKey(prefix);
    final amountKey = LeaveDeductionConfig.amountPerHourKey(prefix);
    final multiplierKey = LeaveDeductionConfig.multiplierKey(prefix);

    final mode = prefs.getInt(modeKey) ?? LeaveDeductionConfig.modePercentage;
    final useDirectAmount = mode == 0;

    double amountPerHour = 0.0;
    String formulaText = '';
    String deductionAmountText = '';

    if (useDirectAmount) {
      // 固定金额模式
      amountPerHour = prefs.getDouble(amountKey) ?? 0.0;
      formulaText = l10n.formulaLeaveDeduction(
        NumberFormatHelper.formatRate(amountPerHour),
        leaveHours.toString(),
        _formatAmount(amountPerHour * leaveHours),
      );
      deductionAmountText = _formatAmount(amountPerHour * leaveHours);
    } else {
      // 百分比模式
      final multiplier = prefs.getDouble(multiplierKey) ?? 100.0;
      final factor = multiplier / 100.0;
      amountPerHour = hourlySalary * factor;
      formulaText = l10n.formulaLeaveDeductionPercent(
        multiplier.toString(),
        NumberFormatHelper.formatAmountForInput(hourlySalary),
        leaveHours.toString(),
        _formatAmount(amountPerHour * leaveHours),
      );
      deductionAmountText = _formatAmount(amountPerHour * leaveHours);
    }

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.backgroundWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          AppLocalizations.of(
            context,
          )!.labelLeaveTypeDeductionAmount(leaveTypeName),
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Color(0xFF111827),
          ),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context)!.labelFormulaColon,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF585E6A),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                formulaText,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF111827),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppLocalizations.of(context)!.labelDeductionAmountColon,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF111827),
                    ),
                  ),
                  Text(
                    '-$deductionAmountText',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.buttonDangerText,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              textStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            child: Text(l10n.btnConfirm),
          ),
        ],
      ),
    );
  }
}
