import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz;
import 'work_day_type_constants.dart';
import 'work_day_type_helper.dart';
import 'shift_reminder_config.dart';

class NotificationHelper {
  static final NotificationHelper _instance = NotificationHelper._internal();
  factory NotificationHelper() => _instance;
  NotificationHelper._internal();
  // 通知点击后的跨页面跳转事件：1 = 打卡页 tab
  static final ValueNotifier<int?> tabOpenRequest = ValueNotifier<int?>(null);
  static int? _pendingTabIndex;

  /// 未完成打卡通知点击后，待打开的补打日期（yyyy-MM-dd）。
  static final ValueNotifier<String?> incompletePunchDateRequest =
      ValueNotifier<String?>(null);
  static String? _pendingIncompletePunchDate;
  static bool _pendingOpenMakeUpDialog = false;

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  // 通知ID
  static const int clockInNotificationId = 1;
  static const int clockOutNotificationId = 2;
  static const int workHoursReminderNotificationId = 3;
  static const int incompletePunchNotificationId = 4;

  Future<void> initialize() async {
    if (_initialized) return;

    // 初始化时区
    tz.initializeTimeZones();
    // 使用设备的真实时区（IANA 名称），避免写死某个地区（如 Asia/Shanghai）。
    // 失败时回退到 UTC（至少保证通知不会直接崩）。
    try {
      final TimezoneInfo localTz = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(localTz.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('UTC'));
    }

    // Android 初始化设置
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS：不在 initialize 时请求权限，否则 main 里后台一调 initialize 就会立刻弹系统框。
    // 在用户开启打卡/记工时提醒时再调 [requestPermissions]（见考勤设置、设置页）。
    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    _initialized = true;
  }

  /// 请求通知权限，在用户进入主页后调用，避免在引导页过早弹出权限对话框
  Future<void> requestPermissions() async {
    // Android 13+ 通知权限
    final AndroidFlutterLocalNotificationsPlugin? androidImpl =
        _notifications.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (androidImpl != null) {
      await androidImpl.requestNotificationsPermission();
    }

    // iOS 权限请求
    final IOSFlutterLocalNotificationsPlugin? iosImpl =
        _notifications.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
    if (iosImpl != null) {
      await iosImpl.requestPermissions(alert: true, badge: true, sound: true);
    }
  }

  /// Android 12+：精确闹钟权限。只在「开启上下班提醒并写入日程」时尝试请求。
  Future<void> _requestAndroidExactAlarmsIfNeeded() async {
    final AndroidFlutterLocalNotificationsPlugin? android =
        _notifications.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return;
    final canExact = await android.canScheduleExactNotifications();
    if (canExact == false) {
      await android.requestExactAlarmsPermission();
    }
  }

  void _onNotificationTapped(NotificationResponse response) {
    // 通知点击后按类型切换底部 tab
    if (response.id == null) return;
    final int tappedId = response.id!;
    final bool isClockInReminder =
        tappedId == clockInNotificationId ||
        tappedId ~/ 1000 == clockInNotificationId;
    final bool isClockOutReminder =
        tappedId == clockOutNotificationId ||
        tappedId ~/ 1000 == clockOutNotificationId;
    final bool isShiftAttendanceReminder = _isShiftAttendanceReminder(tappedId);
    final bool isWorkHoursReminder =
        tappedId == workHoursReminderNotificationId ||
        tappedId ~/ 1000 == workHoursReminderNotificationId;
    if (isClockInReminder || isClockOutReminder || isShiftAttendanceReminder) {
      _pendingTabIndex = 1;
      tabOpenRequest.value = 1;
      return;
    }
    if (isWorkHoursReminder) {
      _pendingTabIndex = 0;
      tabOpenRequest.value = 0;
      return;
    }
    if (tappedId == incompletePunchNotificationId) {
      final dateKey = response.payload;
      if (dateKey != null && dateKey.isNotEmpty) {
        _pendingIncompletePunchDate = dateKey;
        _pendingOpenMakeUpDialog = true;
        incompletePunchDateRequest.value = dateKey;
      }
      _pendingTabIndex = 1;
      tabOpenRequest.value = 1;
    }
  }

  static String? consumePendingIncompletePunchDate() {
    final value = _pendingIncompletePunchDate;
    _pendingIncompletePunchDate = null;
    return value;
  }

  static bool consumePendingOpenMakeUpDialog() {
    final value = _pendingOpenMakeUpDialog;
    _pendingOpenMakeUpDialog = false;
    return value;
  }

  static int? consumePendingTabIndex() {
    final value = _pendingTabIndex;
    _pendingTabIndex = null;
    return value;
  }

  static bool _isShiftAttendanceReminder(int tappedId) {
    final base = tappedId ~/ 1000;
    if (base >= 10 && base <= 19) return true;
    if (base >= 200 && base < 900) return true;
    return false;
  }

  /// 某一「日历日」上的提醒时刻
  tz.TZDateTime _reminderTimeOnCalendarDay({
    required tz.TZDateTime calendarDay,
    required TimeOfDay workTime,
    required int reminderMinutes,
    required bool isBefore,
  }) {
    final workDateTime = tz.TZDateTime(
      tz.local,
      calendarDay.year,
      calendarDay.month,
      calendarDay.day,
      workTime.hour,
      workTime.minute,
    );
    if (isBefore) {
      return workDateTime.subtract(Duration(minutes: reminderMinutes));
    }
    return workDateTime.add(Duration(minutes: reminderMinutes));
  }

  /// Prefer exact alarms via SCHEDULE_EXACT_ALARM; fall back if user denies.
  /// Never rely on USE_EXACT_ALARM (Play-restricted for non-alarm apps).
  Future<AndroidScheduleMode> _androidScheduleMode() async {
    final AndroidFlutterLocalNotificationsPlugin? android =
        _notifications.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) {
      return AndroidScheduleMode.inexactAllowWhileIdle;
    }
    final canExact = await android.canScheduleExactNotifications();
    if (canExact == false) {
      return AndroidScheduleMode.inexactAllowWhileIdle;
    }
    return AndroidScheduleMode.exactAllowWhileIdle;
  }

  // 设置未来若干天的通知（仅平日；平日判定与首页弹窗一致）
  Future<void> scheduleDailyWorkdayNotification({
    required int id,
    required String title,
    required String body,
    required TimeOfDay workTime,
    required int reminderMinutes,
    required bool isBefore, // true=上班前, false=下班后
    int daysToSchedule = 14, // 默认预先安排未来 14 天
  }) async {
    await initialize();
    await cancelNotification(id);
    await _scheduleWorkdayNotificationsForRange(
      id: id,
      title: title,
      body: body,
      workTime: workTime,
      reminderMinutes: reminderMinutes,
      isBefore: isBefore,
      daysToSchedule: daysToSchedule,
    );
  }

  /// 按日解析上下班时间（班别规则 / 全局兜底）。
  Future<void> scheduleDailyWorkdayNotificationWithResolver({
    required int id,
    required String title,
    required String body,
    required bool isBefore,
    required Future<DayAttendanceReminderPlan?> Function(tz.TZDateTime day)
        resolveDay,
    required bool pickClockIn,
    int daysToSchedule = 14,
  }) async {
    await initialize();
    await cancelNotification(id);

    final now = tz.TZDateTime.now(tz.local);
    final todayStart = tz.TZDateTime(tz.local, now.year, now.month, now.day);
    await _requestAndroidExactAlarmsIfNeeded();
    final androidMode = await _androidScheduleMode();

    for (int day = 0; day < daysToSchedule; day++) {
      final targetDay = todayStart.add(Duration(days: day));
      final plan = await resolveDay(targetDay);
      if (plan == null) continue;

      final enabled = pickClockIn ? plan.clockInEnabled : plan.clockOutEnabled;
      if (!enabled) continue;

      final workTime = pickClockIn ? plan.clockInTime : plan.clockOutTime;
      final reminderMinutes =
          pickClockIn ? plan.clockInReminderMinutes : plan.clockOutReminderMinutes;

      final scheduledTime = _reminderTimeOnCalendarDay(
        calendarDay: targetDay,
        workTime: workTime,
        reminderMinutes: reminderMinutes,
        isBefore: isBefore,
      );

      if (scheduledTime.isAfter(now)) {
        await _notifications.zonedSchedule(
          id * 1000 + day,
          title,
          body,
          scheduledTime,
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'attendance_reminder',
              'Attendance reminders',
              channelDescription: 'Clocking in and out reminders',
              importance: Importance.high,
              priority: Priority.high,
              showWhen: true,
            ),
            iOS: DarwinNotificationDetails(
              presentAlert: true,
              presentBadge: true,
              presentSound: true,
            ),
          ),
          androidScheduleMode: androidMode,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
      }
    }
  }

  /// 班别提醒：仅在所选星期几的平日触发，独立于全局上下班提醒。
  Future<void> scheduleShiftWeekdayNotification({
    required int id,
    required String title,
    required String body,
    required Set<int> weekdays,
    required TimeOfDay workTime,
    required int reminderMinutes,
    required bool isBefore,
    int daysToSchedule = 14,
  }) async {
    await initialize();
    await cancelNotification(id);

    final now = tz.TZDateTime.now(tz.local);
    final todayStart = tz.TZDateTime(tz.local, now.year, now.month, now.day);
    await _requestAndroidExactAlarmsIfNeeded();
    final androidMode = await _androidScheduleMode();

    for (int day = 0; day < daysToSchedule; day++) {
      final targetDay = todayStart.add(Duration(days: day));
      if (!weekdays.contains(targetDay.weekday)) continue;

      final dayType = await WorkDayTypeHelper.detectWorkDayType(targetDay);
      if (dayType != WorkDayTypeConstants.normalDay) continue;

      final scheduledTime = _reminderTimeOnCalendarDay(
        calendarDay: targetDay,
        workTime: workTime,
        reminderMinutes: reminderMinutes,
        isBefore: isBefore,
      );

      if (scheduledTime.isAfter(now)) {
        await _notifications.zonedSchedule(
          id * 1000 + day,
          title,
          body,
          scheduledTime,
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'shift_attendance_reminder',
              'Shift attendance reminders',
              channelDescription: 'Per-shift clocking reminders',
              importance: Importance.high,
              priority: Priority.high,
              showWhen: true,
            ),
            iOS: DarwinNotificationDetails(
              presentAlert: true,
              presentBadge: true,
              presentSound: true,
            ),
          ),
          androidScheduleMode: androidMode,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
      }
    }
  }

  /// 内置班别与自定义班别使用独立通知 ID（与全局 ID 1/2 不共用）。
  static int shiftClockInNotificationId(String shiftId) {
    const builtins = <String, int>{
      'morning': 10,
      'mid': 12,
      'night': 14,
      'overnight': 16,
      'day': 18,
    };
    final builtin = builtins[shiftId];
    if (builtin != null) return builtin;
    final slot = shiftId.hashCode.abs() % 350;
    return 200 + slot * 2;
  }

  static int shiftClockOutNotificationId(String shiftId) {
    return shiftClockInNotificationId(shiftId) + 1;
  }

  Future<void> cancelShiftReminderNotifications(List<String> shiftIds) async {
    for (final shiftId in shiftIds) {
      if (shiftId == 'rest') continue;
      await cancelNotification(shiftClockInNotificationId(shiftId));
      await cancelNotification(shiftClockOutNotificationId(shiftId));
    }
  }

  // 为未来 N 天逐日设置通知（由 daysToSchedule 控制）
  Future<void> _scheduleWorkdayNotificationsForRange({
    required int id,
    required String title,
    required String body,
    required TimeOfDay workTime,
    required int reminderMinutes,
    required bool isBefore,
    required int daysToSchedule,
  }) async {
    final now = tz.TZDateTime.now(tz.local);
    final todayStart = tz.TZDateTime(tz.local, now.year, now.month, now.day);
    await _requestAndroidExactAlarmsIfNeeded();
    final androidMode = await _androidScheduleMode();

    for (int day = 0; day < daysToSchedule; day++) {
      final targetDay = todayStart.add(Duration(days: day));
      final dayType = await WorkDayTypeHelper.detectWorkDayType(targetDay);
      if (dayType != WorkDayTypeConstants.normalDay) {
        continue;
      }
      final scheduledTime = _reminderTimeOnCalendarDay(
        calendarDay: targetDay,
        workTime: workTime,
        reminderMinutes: reminderMinutes,
        isBefore: isBefore,
      );

      if (scheduledTime.isAfter(now)) {
        await _notifications.zonedSchedule(
          id * 1000 + day,
          title,
          body,
          scheduledTime,
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'attendance_reminder',
              'Attendance reminders',
              channelDescription: 'Clocking in and out reminders',
              importance: Importance.high,
              priority: Priority.high,
              showWhen: true,
            ),
            iOS: DarwinNotificationDetails(
              presentAlert: true,
              presentBadge: true,
              presentSound: true,
            ),
          ),
          androidScheduleMode: androidMode,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
      }
    }
  }

  // 每天固定时间提醒（用于“记工时提醒”）
  Future<void> scheduleDailyFixedTimeNotification({
    required int id,
    required String title,
    required String body,
    required TimeOfDay reminderTime,
  }) async {
    await initialize();
    await cancelNotification(id);

    final now = tz.TZDateTime.now(tz.local);
    var scheduledTime = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      reminderTime.hour,
      reminderTime.minute,
    );
    // 每日重复通知的首次触发必须是未来时间
    if (!scheduledTime.isAfter(now)) {
      scheduledTime = scheduledTime.add(const Duration(days: 1));
    }

    await _requestAndroidExactAlarmsIfNeeded();
    final androidMode = await _androidScheduleMode();
    await _notifications.zonedSchedule(
      id,
      title,
      body,
      scheduledTime,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'work_hours_reminder',
          'Work Hour Reminder',
          channelDescription: 'Daily reminders to record work hours',
          importance: Importance.high,
          priority: Priority.high,
          showWhen: true,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: androidMode,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  // 取消通知
  Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
    // 取消所有相关的通知（包括未来30天的）
    for (int day = 0; day < 30; day++) {
      await _notifications.cancel(id * 1000 + day);
    }
  }

  // 取消所有考勤提醒
  Future<void> cancelAllAttendanceNotifications() async {
    await cancelNotification(clockInNotificationId);
    await cancelNotification(clockOutNotificationId);
  }

  /// 次日 8:30 提醒用户补打未完成打卡；[dateKey] 为 yyyy-MM-dd。
  Future<void> scheduleIncompletePunchReminder({
    required String dateKey,
    required String title,
    required String body,
  }) async {
    await initialize();
    await cancelNotification(incompletePunchNotificationId);

    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, 8, 30);
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    await _requestAndroidExactAlarmsIfNeeded();
    final androidMode = await _androidScheduleMode();

    await _notifications.zonedSchedule(
      incompletePunchNotificationId,
      title,
      body,
      scheduled,
      NotificationDetails(
        android: AndroidNotificationDetails(
          'incomplete_punch_reminder',
          'Incomplete punch reminders',
          channelDescription: 'Reminders to complete missed clock-out',
          importance: Importance.high,
          priority: Priority.high,
          showWhen: true,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: androidMode,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: dateKey,
    );
  }

  Future<void> cancelIncompletePunchReminder() async {
    await cancelNotification(incompletePunchNotificationId);
  }
}
