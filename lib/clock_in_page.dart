import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import 'db/pref_helper.dart';
import 'firebase/firebase_analytics_service.dart';
import 'models/work_record.dart';
import 'utils/app_colors.dart';
import 'utils/app_nav.dart';
import 'utils/app_text.dart';
import 'pages/settings/attendance_settings_page.dart';
import 'pages/calendar/calendar_page.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import 'utils/work_system_constants.dart';
import 'region/region_factory.dart';
import 'utils/toast_helper.dart';
import 'utils/attendance_config.dart';
import 'utils/global_attendance_reminder_scheduler.dart';
import 'utils/shift_reminder_config.dart';
import 'utils/shift_reminder_scheduler.dart';
import 'utils/shift_store.dart';
import 'utils/salary_config.dart';
import 'utils/salary_setup_guard.dart';
import 'utils/clocking_config.dart';
import 'utils/add_work_dialog_utils.dart';
import 'services/clocking_service.dart';
import 'utils/notification_helper.dart';
import 'utils/clock_shortcut_helper.dart';
import 'utils/app_theme.dart';
import 'widgets/incomplete_punch_banner.dart';
import 'widgets/ui/app_surface_card.dart';
import 'widgets/ui/pressable_scale.dart';

class ClockInPage extends StatefulWidget {
  const ClockInPage({super.key, required this.tabActiveTick});

  /// 每次用户切换到打卡 tab 时 +1，用于触发定位（避免 initState 时过早请求权限）
  final ValueNotifier<int> tabActiveTick;

  @override
  State<ClockInPage> createState() => _ClockInPageState();
}

class _ClockInPageState extends State<ClockInPage> {
  final PrefHelper _prefHelper = PrefHelper();
  final ClockingService _clockingService = ClockingService();

  // 打卡状态
  bool _clockedIn = false; // 是否已上班打卡
  bool _clockedOut = false; // 是否已下班打卡
  String _clockInTime = ''; // 上班打卡时间
  String _clockOutTime = ''; // 下班打卡时间
  String _locationText = ''; // 当前位置
  bool _isLocating = false; // 是否正在定位
  // 登录相关状态已不在本页展示/使用（顶部改为显示公司名称）

  // 计划的上班/下班时间后缀（空字符串 = 只显示「上班/下班」，用于多班别命中当天）
  String _plannedClockInTime = '09:00';
  String _plannedClockOutTime = '18:00';

  // 当前日期（用于打卡记录）
  DateTime _currentDate = DateTime.now();

  // 时薪制相关
  int _currentSystemType = WorkSystemConstants.monthlySalaryOvertimeOnly;
  List<Map<String, dynamic>> _hourlyWageJobs = [];
  String? _selectedJobId; // 当前选中的job ID
  String _selectedJobName = ''; // 当前选中的job名称
  String _companyName = ''; // 公司名称（来自薪资设定）

  IncompletePunch? _incompletePunch;
  bool _incompletePunchBusy = false;

  @override
  void initState() {
    super.initState();
    _loadTodayRecord();
    _loadUserInfo();
    _loadSystemTypeAndJobs();
    _loadCompanyName();
    // 检查日期变化（每分钟检查一次即可，不需要每秒）
    _checkDateChange();

    // 监听 tab 激活事件：切到打卡页时才请求定位权限和刷新提醒
    widget.tabActiveTick.addListener(_onTabActive);
    ClockShortcutHelper.toggleExecuteTick.addListener(_onShortcutToggleRequest);
    NotificationHelper.incompletePunchDateRequest
        .addListener(_onIncompletePunchNotificationRequest);

    // 延迟执行依赖 InheritedWidget (AppLocalizations) 的操作
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _refreshAttendanceRemindersIfNeeded();
      _loadIncompletePunch(
        openMakeUpIfPending:
            NotificationHelper.consumePendingOpenMakeUpDialog(),
      );
    });
  }

  void _onShortcutToggleRequest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _executeShortcutToggle();
    });
  }

  Future<void> _executeShortcutToggle() async {
    await _loadSystemTypeAndJobs();
    final state = await _clockingService.loadTodayRecord(_currentDate);
    if (!mounted) return;
    _applyClockState(state);

    final l10n = AppLocalizations.of(context)!;
    if (!state.clockedIn) {
      await _handleClockIn();
    } else if (!state.clockedOut) {
      await _handleClockOut();
    } else {
      _showSnackBar(l10n.msgShortcutAlreadyDoneToday);
    }
    await _syncClockShortcutLabel();
  }

  Future<void> _onSalarySettingsReturned() async {
    await _loadSystemTypeAndJobs();
    await _loadCompanyName();
  }

  Future<void> _onReturnedFromSalarySettings() async {
    if (!mounted) return;
    await _onSalarySettingsReturned();
  }

  Future<bool> _ensureSalaryReadyForClock() async {
    if (!mounted) return false;
    return SalarySetupGuard.ensureReady(
      context: context,
      prefHelper: _prefHelper,
      systemType: _currentSystemType,
      onReturnedFromSettings: _onReturnedFromSalarySettings,
    );
  }

  Future<void> _syncClockShortcutLabel() async {
    if (!mounted) return;
    await ClockShortcutHelper.syncShortcutLabel(
      AppLocalizations.of(context)!,
      clockedIn: _clockedIn,
      clockedOut: _clockedOut,
    );
  }

  void _onIncompletePunchNotificationRequest() {
    if (NotificationHelper.incompletePunchDateRequest.value == null) return;
    NotificationHelper.incompletePunchDateRequest.value = null;
    _loadIncompletePunch(openMakeUpIfPending: true);
  }

  Future<void> _loadIncompletePunch({bool openMakeUpIfPending = false}) async {
    final item = await _clockingService.findIncompletePunch();
    if (!mounted) return;

    setState(() => _incompletePunch = item);

    if (item != null) {
      final l10n = AppLocalizations.of(context)!;
      final dateLabel =
          AddWorkDialogUtils.formatMonthDayWeekday(context, item.date);
      await NotificationHelper().scheduleIncompletePunchReminder(
        dateKey: ClockingService.buildDateKey(item.date),
        title: l10n.notificationIncompletePunchTitle,
        body: l10n.notificationIncompletePunchBody(
          dateLabel,
          item.clockInTime,
        ),
      );

      if (openMakeUpIfPending) {
        final requestedDate =
            NotificationHelper.consumePendingIncompletePunchDate();
        if (requestedDate == ClockingService.buildDateKey(item.date)) {
          await _showMakeUpClockOutDialog(item);
        }
      }
    } else {
      await NotificationHelper().cancelIncompletePunchReminder();
    }
  }

  Future<void> _loadCompanyName() async {
    try {
      final salaryConfig = await SalaryConfig.load();
      final name = SalaryConfig.getCompanyName(salaryConfig);
      if (!mounted) return;
      setState(() {
        _companyName = name;
      });
    } catch (_) {
      // ignore
    }
  }

  // 检查日期变化（用于跨天时重新加载记录）
  void _checkDateChange() {
    Timer.periodic(const Duration(minutes: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final now = DateTime.now();
      if (_currentDate.year != now.year ||
          _currentDate.month != now.month ||
          _currentDate.day != now.day) {
        setState(() {
          _currentDate = now;
        });
        _loadTodayRecord();
        _loadPlannedDisplayTimes();
        _loadIncompletePunch();
      }
    });
  }

  /// 顶部卡片：根据今天命中的班别提醒决定显示时间。
  /// - 0 个班别：固定时间
  /// - 1 个班别：该班别时间（不带班别名，避免多语言标题过长）
  /// - 多个班别：只显示「上班/下班」，不带时间
  Future<void> _loadPlannedDisplayTimes() async {
    final prefs = await SharedPreferences.getInstance();
    final fixedIn = prefs.getString(AttendanceConfig.clockInTime) ?? '09:00';
    final fixedOut = prefs.getString(AttendanceConfig.clockOutTime) ?? '18:00';

    String plannedIn = fixedIn;
    String plannedOut = fixedOut;

    try {
      if (!mounted) return;
      final shiftConfig = await ShiftStore.load(context);
      final shiftSettings = await ShiftReminderConfig.loadAll();
      final matches = ShiftReminderConfig.resolveAllForWeekday(
        weekday: DateTime.now().weekday,
        shiftOrder: ShiftStore.enabledIdsInOrder(shiftConfig),
        allSettings: shiftSettings,
      );

      if (matches.length == 1) {
        final setting = matches.first.value;
        plannedIn = setting.clockInTime;
        plannedOut = setting.clockOutTime;
      } else if (matches.length > 1) {
        plannedIn = '';
        plannedOut = '';
      }
    } catch (_) {
      // 班别数据异常时回退固定时间
    }

    if (!mounted) return;
    setState(() {
      _plannedClockInTime = plannedIn;
      _plannedClockOutTime = plannedOut;
    });
  }

  Future<void> _refreshAttendanceRemindersIfNeeded() async {
    await _loadPlannedDisplayTimes();

    // 每天只刷新一次：如果今天已经刷新过，则直接返回
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now();
    final todayKey = '${today.year}-${today.month}-${today.day}';
    final lastRefresh = prefs.getString(AttendanceConfig.lastRefreshDate);
    if (lastRefresh == todayKey) {
      return;
    }

    final clockInEnabled =
        prefs.getBool(AttendanceConfig.clockInReminderEnabled) ?? false;
    final clockOutEnabled =
        prefs.getBool(AttendanceConfig.clockOutReminderEnabled) ?? false;
    final shiftSettings = await ShiftReminderConfig.loadAll();
    final anyShiftEnabled = shiftSettings.values.any(
      (s) => s.reminderEnabled && s.weekdays.isNotEmpty,
    );

    // 没有开启任何提醒，只更新展示时间即可
    if (!clockInEnabled && !clockOutEnabled && !anyShiftEnabled) return;

    await GlobalAttendanceReminderScheduler.reschedule(context);
    await ShiftReminderScheduler.reschedule(context);

    // 刷新完成后记录今天的日期，避免当天重复刷新
    await AttendanceConfig.saveLastRefreshDate(todayKey);
  }

  void _onTabActive() {
    if (!mounted) return;
    _fetchLocation();
    _refreshAttendanceRemindersIfNeeded();
    _loadCompanyName();
    _loadSystemTypeAndJobs();
    _loadIncompletePunch();
  }

  @override
  void dispose() {
    widget.tabActiveTick.removeListener(_onTabActive);
    ClockShortcutHelper.toggleExecuteTick.removeListener(_onShortcutToggleRequest);
    NotificationHelper.incompletePunchDateRequest
        .removeListener(_onIncompletePunchNotificationRequest);
    super.dispose();
  }

  // 加载用户信息
  void _loadUserInfo() {
    // 预留：若未来需要在打卡页展示登录信息，可在这里恢复监听逻辑
  }

  // 加载系统类型和job列表
  Future<void> _loadSystemTypeAndJobs() async {
    final systemType = await _prefHelper.getWorkSystemType();
    setState(() {
      _currentSystemType = systemType;
    });

    if (systemType == WorkSystemConstants.hourlyWage) {
      final jobs = await _prefHelper.getHourlyWageJobs();
      final prefs = await SharedPreferences.getInstance();
      final savedJobId = prefs.getString(ClockingConfig.selectedJobId);

      String? selectedId;
      String selectedName = '';

      if (savedJobId != null && jobs.any((job) => job['id'] == savedJobId)) {
        // 使用保存的job
        selectedId = savedJobId;
        final job = jobs.firstWhere((job) => job['id'] == savedJobId);
        selectedName = job['name'] ?? '';
      } else if (jobs.isNotEmpty) {
        // 使用第一个job（最新添加的）
        selectedId = jobs[0]['id']?.toString();
        selectedName = jobs[0]['name'] ?? '';
        // 保存到SharedPreferences
        if (selectedId != null) {
          await prefs.setString(ClockingConfig.selectedJobId, selectedId);
        }
      }

      if (mounted) {
        setState(() {
          _hourlyWageJobs = jobs;
          _selectedJobId = selectedId;
          _selectedJobName = selectedName;
        });
      }
    }
  }

  // 加载今天的打卡记录（从 SharedPreferences 中的简单键值，而不是独立表）
  Future<void> _loadTodayRecord() async {
    final state = await _clockingService.loadTodayRecord(_currentDate);
    if (!mounted) return;
    _applyClockState(state);
  }

  void _applyClockState(TodayClockState state) {
    setState(() {
      _clockInTime = state.clockInTime;
      _clockOutTime = state.clockOutTime;
      _clockedIn = state.clockedIn;
      _clockedOut = state.clockedOut;
    });
    _syncClockShortcutLabel();
  }

  String? get _clockOutLocation =>
      !_isLocating && _locationText.isNotEmpty ? _locationText : null;

  // 获取定位
  Future<void> _fetchLocation() async {
    if (_isLocating) return;
    if (!mounted) return;
    setState(() {
      _isLocating = true;
      _locationText = AppLocalizations.of(context)!.labelLocating;
    });

    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (!mounted) return;

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (!mounted) return;
        setState(() {
          _locationText =
              AppLocalizations.of(context)!.labelLocationUnknownPermission;
          _isLocating = false;
        });
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      final Placemark pm =
          placemarks.isNotEmpty ? placemarks.first : Placemark();

      // 去重并去掉包含关系的冗余字段，避免“北京市 北京市 通州区 北京市通州区...”这类重复
      final List<String> rawParts = [
        pm.administrativeArea,
        pm.locality,
        pm.subLocality,
        pm.street,
        pm.name,
      ].where((e) => e != null && e.trim().isNotEmpty).cast<String>().toList();

      final List<String> parts = [];
      for (int i = 0; i < rawParts.length; i++) {
        final current = rawParts[i];
        // 如果后面的更详细字段已经包含当前字段，则认为当前字段是冗余的
        bool isRedundant = false;
        for (int j = i + 1; j < rawParts.length; j++) {
          if (rawParts[j].contains(current)) {
            isRedundant = true;
            break;
          }
        }
        if (!isRedundant && (parts.isEmpty || parts.last != current)) {
          parts.add(current);
        }
      }

      if (!mounted) return;
      setState(() {
        _locationText = parts.isNotEmpty
            ? parts.join(' ')
            : AppLocalizations.of(context)!.labelLocationUnknown;
        _isLocating = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _locationText = AppLocalizations.of(context)!.labelLocationUnknown;
        _isLocating = false;
      });
    }
  }

  // 上班打卡操作
  Future<void> _handleClockIn() async {
    if (!await _ensureSalaryReadyForClock()) return;

    final systemType = await _clockingService.getWorkSystemType();
    FirebaseAnalyticsService.instance.logClockInTap(systemType: systemType);
    final state = await _clockingService.clockIn(
      date: _currentDate,
      location: _clockOutLocation,
    );
    if (!mounted) return;
    _applyClockState(state);
    _showSnackBar(AppLocalizations.of(context)!.msgClockInSuccess);
  }

  // 下班打卡操作
  Future<void> _handleClockOut() async {
    if (!_clockedIn) {
      _showSnackBar(AppLocalizations.of(context)!.msgClockInBeforeClockOut);
      return;
    }
    if (!await _ensureSalaryReadyForClock()) return;

    final systemType = await _clockingService.getWorkSystemType();
    FirebaseAnalyticsService.instance.logClockOutTap(systemType: systemType);
    await _showClockOutDialog();
  }

  // 忽略是否已上班打卡的下班打卡（用于点击「下班」卡片补打卡）
  Future<void> _handleClockOutWithoutCheck() async {
    if (!await _ensureSalaryReadyForClock()) return;
    await _showClockOutDialog();
  }

  Future<void> _showClockOutDialog() async {
    final flow = await _clockingService.resolveClockOutFlow();
    if (flow.kind == ClockOutFlowKind.auto) {
      await _performAutoClockOut(isUpdate: false);
    } else {
      await _showManualClockOutDialog(
        isUpdate: false,
        systemType: flow.systemType,
      );
    }
  }

  Future<void> _performAutoClockOut({required bool isUpdate}) async {
    try {
      final result = await _clockingService.autoClockOut(
        date: _currentDate,
        clockOutLocation: _clockOutLocation,
        isUpdate: isUpdate,
        defaultJobName: AppLocalizations.of(context)!.labelJobDefault,
      );
      if (!mounted) return;
      _applyClockState(result.state);
      _showAutoClockOutSuccess(result, isUpdate: isUpdate);
    } on ClockingFailure catch (failure) {
      if (!mounted) return;
      _showClockingFailure(failure);
    } catch (e) {
      if (!mounted) return;
      _showSnackBar(AppLocalizations.of(context)!.msgAutoCalcFailed(e));
    }
  }

  void _showAutoClockOutSuccess(
    AutoClockOutSuccess result, {
    required bool isUpdate,
  }) {
    final workHours = switch (result) {
      AutoClockOutHourlySuccess(:final durationHours) => durationHours,
      AutoClockOutComprehensiveSuccess(:final workHours) => workHours,
      AutoClockOutSimpleSuccess() => null,
    };
    _showClockOutResultToast(isUpdate: isUpdate, workHours: workHours);
  }

  String _formatWorkHoursText(double hours) {
    final l10n = AppLocalizations.of(context)!;
    final hoursValue = hours % 1 == 0
        ? hours.toInt().toString()
        : hours.toStringAsFixed(1);
    return '$hoursValue${l10n.suffixHour}';
  }

  double? _workHoursFromRecord(WorkRecord record) {
    if (record.duration <= 0) return null;
    return record.duration / 60.0;
  }

  void _showClockOutResultToast({
    required bool isUpdate,
    double? workHours,
  }) {
    final l10n = AppLocalizations.of(context)!;
    if (workHours != null && workHours > 0) {
      final hoursText = _formatWorkHoursText(workHours);
      final message = isUpdate
          ? l10n.msgUpdateClockOutSuccessWithHours(hoursText)
          : l10n.msgClockOutSuccessWithHours(hoursText);
      _showSnackBar(message);
      return;
    }

    _showSnackBar(
      isUpdate ? l10n.msgUpdateClockOutSuccess : l10n.msgClockOutSuccess,
    );
  }

  void _showClockingFailure(ClockingFailure failure) {
    final l10n = AppLocalizations.of(context)!;
    switch (failure.error) {
      case ClockingError.clockInBeforeClockOut:
        _showSnackBar(l10n.msgClockInBeforeClockOut);
      case ClockingError.updateClockInAfterClockOut:
        _showSnackBar(l10n.msgUpdateClockInFailed);
      case ClockingError.pleaseClockInFirst:
        _showSnackBar(l10n.msgPleaseClockInFirst);
      case ClockingError.pleaseAddJobFirst:
        _showSnackBar(l10n.msgPleaseAddJobFirst);
    }
  }

  Future<void> _showManualClockOutDialog({
    required bool isUpdate,
    required int systemType,
    DateTime? date,
  }) async {
    final targetDate = date ?? _currentDate;
    final applyToTodayUi = _isSameCalendarDay(targetDate, _currentDate);
    final l10n = AppLocalizations.of(context)!;
    ImmediateClockOutResult immediate;
    try {
      immediate = await _clockingService.persistClockOutOnClick(
        date: targetDate,
        clockOutLocation: _clockOutLocation,
        defaultJobName: l10n.labelJobDefault,
      );
    } on ClockingFailure catch (failure) {
      if (!mounted) return;
      _showClockingFailure(failure);
      return;
    } catch (e) {
      if (!mounted) return;
      _showSnackBar(l10n.msgAutoCalcFailed(e));
      return;
    }

    if (!mounted) return;
    if (applyToTodayUi) {
      _applyClockState(immediate.state);
    }

    final result = await showModalBottomSheet<WorkRecord?>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => RegionFactory.current.buildAddWorkDialog(
        workSystemType: systemType,
        initialDate: targetDate,
        record: immediate.record,
      ),
    );

    if (result == null) {
      if (!mounted) return;
      _showClockOutResultToast(
        isUpdate: isUpdate &&
            systemType != WorkSystemConstants.hourlyWage,
        workHours: _workHoursFromRecord(immediate.record),
      );
      return;
    }

    Future<void> saveAndNotify() async {
      final state = await _clockingService.saveManualClockOut(
        date: targetDate,
        record: result,
      );
      if (!mounted) return;
      if (applyToTodayUi) {
        _applyClockState(state);
      }
      _showClockOutResultToast(
        isUpdate: isUpdate &&
            systemType != WorkSystemConstants.hourlyWage,
        workHours: _workHoursFromRecord(result),
      );
    }

    if (systemType == WorkSystemConstants.hourlyWage) {
      await saveAndNotify();
      return;
    }

    try {
      await saveAndNotify();
    } catch (e) {
      _showSnackBar(l10n.msgSaveFailed(e));
    }
  }

  // 更新上班打卡时间
  Future<void> _updateClockIn() async {
    try {
      final state = await _clockingService.updateClockIn(_currentDate);
      if (!mounted) return;
      _applyClockState(state);
      _showSnackBar(AppLocalizations.of(context)!.msgUpdateClockInSuccess);
    } on ClockingFailure catch (failure) {
      if (!mounted) return;
      _showClockingFailure(failure);
    }
  }

  // 更新下班打卡时间
  Future<void> _updateClockOut() async {
    final flow = await _clockingService.resolveClockOutFlow();
    if (flow.kind == ClockOutFlowKind.auto) {
      await _performAutoClockOut(isUpdate: true);
    } else {
      await _showManualClockOutDialog(
        isUpdate: true,
        systemType: flow.systemType,
      );
    }
  }

  Future<void> _undoClockIn() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.backgroundWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
    if (confirmed != true || !mounted) return;
    final state = await _clockingService.undoClockIn(_currentDate);
    if (!mounted) return;
    _applyClockState(state);
  }

  Future<void> _undoClockOut() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.backgroundWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
    if (confirmed != true || !mounted) return;
    final result = await _clockingService.undoClockOut(_currentDate);
    if (!mounted) return;
    _applyClockState(result.state);
    if (!result.deletedRecord) {
      _showSnackBar(l10n.msgUndoClockOutNoMatch);
    }
  }

  void _showSnackBar(String message) {
    ToastHelper.show(context, message);
  }

  bool _isSameCalendarDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// 未完成打卡：用当前时间立即下班（走与正常下班相同的自动/手动流程）。
  Future<void> _clockOutIncompleteNow(IncompletePunch item) async {
    if (!await _ensureSalaryReadyForClock()) return;

    final l10n = AppLocalizations.of(context)!;
    final systemType = await _clockingService.getWorkSystemType();
    FirebaseAnalyticsService.instance.logClockOutTap(systemType: systemType);

    setState(() => _incompletePunchBusy = true);
    try {
      final flow = await _clockingService.resolveClockOutFlow();
      if (!mounted) return;

      if (flow.kind == ClockOutFlowKind.auto) {
        final result = await _clockingService.autoClockOut(
          date: item.date,
          clockOutLocation: _clockOutLocation,
          isUpdate: false,
          defaultJobName: l10n.labelJobDefault,
        );
        if (!mounted) return;
        if (_isSameCalendarDay(item.date, _currentDate)) {
          _applyClockState(result.state);
        }
        _showAutoClockOutSuccess(result, isUpdate: false);
      } else {
        await _showManualClockOutDialog(
          isUpdate: false,
          systemType: flow.systemType,
          date: item.date,
        );
      }

      await NotificationHelper().cancelIncompletePunchReminder();
      if (!mounted) return;
      await _loadIncompletePunch();
    } on ClockingFailure catch (failure) {
      if (mounted) _showClockingFailure(failure);
    } catch (e) {
      if (mounted) _showSnackBar(l10n.msgAutoCalcFailed(e));
    } finally {
      if (mounted) setState(() => _incompletePunchBusy = false);
    }
  }

  Future<void> _showMakeUpClockOutDialog(IncompletePunch item) async {
    if (!await _ensureSalaryReadyForClock()) return;

    final l10n = AppLocalizations.of(context)!;
    final systemType = await _clockingService.getWorkSystemType();
    if (!mounted) return;
    final result = await showModalBottomSheet<WorkRecord?>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => RegionFactory.current.buildAddWorkDialog(
        workSystemType: systemType,
        initialDate: item.date,
        loadClockInFromPrefs: true,
      ),
    );

    if (result == null || !mounted) return;

    setState(() => _incompletePunchBusy = true);
    try {
      await _clockingService.saveManualClockOut(
        date: item.date,
        record: result,
      );
      await NotificationHelper().cancelIncompletePunchReminder();
      if (!mounted) return;
      _showClockOutResultToast(
        isUpdate: false,
        workHours: _workHoursFromRecord(result),
      );
      await _loadIncompletePunch();
    } catch (e) {
      if (mounted) _showSnackBar(l10n.msgSaveFailed(e));
    } finally {
      if (mounted) setState(() => _incompletePunchBusy = false);
    }
  }

  Future<void> _confirmDismissIncomplete(IncompletePunch item) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.backgroundWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(l10n.dialogDismissIncompleteTitle),
        content: Text(l10n.dialogDismissIncompleteContent),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.btnCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.btnConfirm),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _incompletePunchBusy = true);
    try {
      await _clockingService.dismissIncompletePunch(item.date);
      await NotificationHelper().cancelIncompletePunchReminder();
      if (!mounted) return;
      await _loadIncompletePunch();
    } finally {
      if (mounted) setState(() => _incompletePunchBusy = false);
    }
  }

  // 显示job选择对话框
  Future<void> _showJobSelectionDialog() async {
    if (_hourlyWageJobs.isEmpty) {
      _showSnackBar(AppLocalizations.of(context)!.msgPleaseAddJobFirst);
      return;
    }

    final selectedJob = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.backgroundWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        titlePadding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
        contentPadding: const EdgeInsets.fromLTRB(0, 0, 0, 0),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppLocalizations.of(context)!.labelPleaseSelectJob,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.pop(context),
            ),
          ],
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
                final isSelected = _selectedJobId == jobId;

                return ListTile(
                  title: Text(
                    jobName,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight:
                          isSelected ? FontWeight.w500 : FontWeight.normal,
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textPrimary,
                    ),
                  ),
                  trailing: isSelected
                      ? const Icon(
                          Icons.check,
                          color: AppColors.primary,
                        )
                      : null,
                  onTap: () {
                    Navigator.pop(context, job);
                  },
                );
              },
            ),
          ),
        ),
      ),
    );

    if (selectedJob != null) {
      final prefs = await SharedPreferences.getInstance();
      final jobId = selectedJob['id']?.toString();
      if (jobId != null) {
        await prefs.setString(ClockingConfig.selectedJobId, jobId);

        if (mounted) {
          setState(() {
            _selectedJobId = jobId;
            _selectedJobName = selectedJob['name'] ?? '';
          });
        }
      }
    }
  }

  // 中间按钮点击事件
  void _handleMainButtonTap() {
    if (!_clockedIn) {
      _handleClockIn();
    } else if (!_clockedOut) {
      _handleClockOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.backgroundWhite,
        body: Column(
          children: [
            // 顶部标题栏
            Container(
              height: 70,
              margin: const EdgeInsets.only(top: 30),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              color: AppColors.backgroundWhite,
              child: Row(
                children: [
                  // App 图标
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Image.asset(
                        'assets/icon/launcher_mini.png',
                        width: 20,
                        height: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // 单行标题文案
                  Text(
                    AppLocalizations.of(context)!.appTitle,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF111827),
                    ),
                  ),
                  const Spacer(),
                ],
              ),
            ),
            const Divider(
              height: 1,
              thickness: 1,
              color: AppColors.dividerNav,
            ),

            // 公司信息卡片（背景/阴影与首页“今日记录”卡片一致）
            Container(
              margin: const EdgeInsets.fromLTRB(16, 18, 16, 10),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
              decoration: BoxDecoration(
                color: AppColors.backgroundWhite,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  // 时薪制：显示job选择，非时薪制：显示用户头像和名称
                  if (_currentSystemType == WorkSystemConstants.hourlyWage) ...[
                    // Job选择区域
                    Expanded(
                      child: GestureDetector(
                        onTap: _showJobSelectionDialog,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _selectedJobName.isNotEmpty
                                  ? _selectedJobName
                                  : AppLocalizations.of(context)!
                                      .labelPleaseSelectJob,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: _selectedJobName.isNotEmpty
                                    ? FontWeight.w500
                                    : FontWeight.w400,
                                color: _selectedJobName.isNotEmpty
                                    ? AppColors.textPrimary
                                    : AppColors.textTertiary,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.arrow_drop_down,
                              color: AppColors.primary,
                              size: 24,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ] else ...[
                    // 左侧公司图标
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5FF),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.apartment_rounded,
                        size: 26,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    // 公司名称
                    Expanded(
                      child: GestureDetector(
                        onTap: _companyName.isEmpty &&
                                _currentSystemType !=
                                    WorkSystemConstants.hourlyWage
                            ? () async {
                                await AppNav.push(
                                  context,
                                  RegionFactory.current
                                      .buildSalarySettingsPage(),
                                );
                                _loadCompanyName();
                              }
                            : null,
                        child: Text(
                          _companyName.isNotEmpty
                              ? _companyName
                              : AppLocalizations.of(context)!
                                  .labelPleaseSetCompanyName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: _companyName.isNotEmpty
                                ? const Color(0xFF111827)
                                : const Color(0xFF9CA3AF),
                          ),
                        ),
                      ),
                    ),
                  ],
                  // 日历按钮
                  IconButton(
                    iconSize: 28,
                    icon: const Icon(Icons.calendar_today_outlined),
                    color: AppColors.primary,
                    onPressed: () {
                      AppNav.push(context, const CalendarPage());
                    },
                  ),
                  // 设置按钮
                  IconButton(
                    iconSize: 28,
                    icon: const Icon(Icons.settings_outlined),
                    color: AppColors.primary,
                    onPressed: () async {
                      await AppNav.push(
                        context,
                        const AttendanceSettingsPage(),
                      );
                      // 返回后重新加载job列表（可能添加了新job）
                      _loadSystemTypeAndJobs();
                      _loadCompanyName();
                      _loadPlannedDisplayTimes();
                    },
                  ),
                ],
              ),
            ),

            if (_incompletePunch != null)
              IncompletePunchBanner(
                item: _incompletePunch!,
                busy: _incompletePunchBusy,
                onClockOutNow: () =>
                    _clockOutIncompleteNow(_incompletePunch!),
                onMakeUp: () => _showMakeUpClockOutDialog(_incompletePunch!),
                onDismiss: () => _confirmDismissIncomplete(_incompletePunch!),
              ),

            // 顶部打卡状态区域（IntrinsicHeight：两卡等高，高度随内容较多的那张增高）
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 上班打卡区域（未打卡时可点整卡上班）
                    Expanded(
                      child: PressableScale(
                        enabled: !_clockedIn,
                        onTap: _clockedIn ? null : _handleClockIn,
                        child: _buildClockSection(
                          title:
                              '${AppLocalizations.of(context)!.labelClockIn}$_plannedClockInTime',
                          isClocked: _clockedIn,
                          clockTime: _clockInTime,
                          onUpdate: _clockedOut
                              ? null
                              : _updateClockIn, // 下班打卡后不能更新上班打卡
                          onUndo: (_clockedIn && !_clockedOut)
                              ? _undoClockIn
                              : null,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // 下班打卡区域（点击整卡可进行下班打卡，忽略是否已上班打卡）
                    Expanded(
                      child: PressableScale(
                        enabled: !_clockedOut,
                        onTap:
                            _clockedOut ? null : _handleClockOutWithoutCheck,
                        child: _buildClockSection(
                          title:
                              '${AppLocalizations.of(context)!.labelClockOut}$_plannedClockOutTime',
                          isClocked: _clockedOut,
                          clockTime: _clockOutTime,
                          onUpdate: _clockedOut
                              ? _updateClockOut
                              : null, // 只有下班打卡后才能更新
                          onUndo: _clockedOut ? _undoClockOut : null,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 中间打卡按钮区域（下方紧跟位置信息）
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // 大圆形打卡按钮
                    PressableScale(
                      enabled: !(_clockedIn && _clockedOut),
                      onTap: _handleMainButtonTap,
                      scaleDown: 0.96,
                      child: Container(
                        width: 212,
                        height: 212,
                        decoration: BoxDecoration(
                          color: (_clockedIn && _clockedOut)
                              ? AppColors.textTertiary
                              : AppColors.primary,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.24),
                              blurRadius: 28,
                              spreadRadius: 0,
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              !_clockedIn
                                  ? AppLocalizations.of(context)!.btnClockIn
                                  : !_clockedOut
                                      ? AppLocalizations.of(context)!
                                          .btnClockOut
                                      : AppLocalizations.of(context)!
                                          .btnClocked,
                              style: AppText.sectionTitle.copyWith(
                                color: Colors.white,
                                fontSize: 21,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const _ClockTimeDisplay(),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    // 位置信息：紧贴打卡按钮下方
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.location_on,
                            color: AppColors.textSecondary,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              _locationText.isEmpty
                                  ? AppLocalizations.of(context)!.labelLocating
                                  : _locationText,
                              style: AppText.caption.copyWith(
                                color: AppColors.textSecondary,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 构建打卡区域
  Widget _buildClockSection({
    required String title,
    required bool isClocked,
    required String clockTime,
    required VoidCallback? onUpdate,
    VoidCallback? onUndo,
  }) {
    return AppSurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      radius: AppTheme.radiusMd,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        mainAxisSize: MainAxisSize.max,
        children: [
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppText.sectionTitle,
          ),
          const SizedBox(height: 8),
          if (isClocked) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: Icon(
                    Icons.check_circle,
                    color: Color(0xFF22C55E),
                    size: 16,
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    AppLocalizations.of(context)!.msgClockedAt(clockTime),
                    style: AppText.bodySecondary.copyWith(height: 1.35),
                    softWrap: true,
                  ),
                ),
              ],
            ),
            if (onUpdate != null || onUndo != null) ...[
              const SizedBox(height: 6),
              Wrap(
                spacing: 18,
                runSpacing: 6,
                children: [
                  if (onUpdate != null)
                    PressableScale(
                      onTap: onUpdate,
                      child: Text(
                        AppLocalizations.of(context)!.btnUpdateClock,
                        style: AppText.caption.copyWith(
                          color: AppColors.primary,
                          fontWeight: AppText.medium,
                        ),
                      ),
                    ),
                  if (onUndo != null)
                    PressableScale(
                      onTap: onUndo,
                      child: Tooltip(
                        message: AppLocalizations.of(context)!.btnDelete,
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F4F6),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.delete_outline_rounded,
                            size: 14,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ] else
            Text(
              AppLocalizations.of(context)!.labelNotClocked,
              style: AppText.caption,
            ),
        ],
      ),
    );
  }
}

// 独立的时间显示 widget，自己管理每秒更新，不影响父组件重建
class _ClockTimeDisplay extends StatefulWidget {
  const _ClockTimeDisplay();

  @override
  State<_ClockTimeDisplay> createState() => _ClockTimeDisplayState();
}

class _ClockTimeDisplayState extends State<_ClockTimeDisplay> {
  DateTime _currentTime = DateTime.now();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _currentTime = DateTime.now();
        });
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatTime(DateTime dateTime) {
    return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}:${dateTime.second.toString().padLeft(2, '0')}';
  }

  String _formatDate(DateTime dateTime) {
    return AddWorkDialogUtils.formatMonthDayWeekday(context, dateTime);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          _formatDate(_currentTime),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          _formatTime(_currentTime),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
