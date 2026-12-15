import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import 'package:path_provider/path_provider.dart';
import 'package:quick_actions/quick_actions.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/clocking_service.dart';

/// 桌面 / 快捷操作打卡：
/// - Android：固定桌面快捷方式，点击切换上下班
/// - iOS：长按 App 图标 Quick Action；或通过「快捷指令」添加桌面图标（`easysalary://clock`）点击切换
class ClockShortcutHelper {
  ClockShortcutHelper._();

  static const _channel = MethodChannel('com.easysalary.hours/clock_shortcut');
  static const _prefEnabled = 'clock_shortcut_enabled';
  static const _shortcutType = 'clock_toggle';

  /// iOS 深度链接（备用）；主路径为 App Shortcuts。
  static const iosClockDeepLink = 'easysalary://clock';

  /// iOS App Shortcuts（捷徑加到主屏幕）需系统 ≥ 16。
  static bool get supportsIosHomeAppShortcuts {
    if (!Platform.isIOS) return false;
    final match = RegExp(r'Version (\d+)')
        .firstMatch(Platform.operatingSystemVersion);
    if (match == null) return false;
    return int.parse(match.group(1)!) >= 16;
  }

  static const QuickActions _quickActions = QuickActions();

  /// 递增时 [ClockInPage] 应执行一次上下班切换。
  static final ValueNotifier<int> toggleExecuteTick = ValueNotifier<int>(0);

  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onShortcutToggle') {
        _requestToggleExecution();
      }
    });

    if (Platform.isIOS) {
      await _quickActions.initialize((type) {
        if (type == _shortcutType) {
          _requestToggleExecution();
        }
      });
    }
  }

  /// iOS：每次进首页都重新注册长按 Quick Action，避免重装/调试后菜单项丢失。
  static Future<void> ensureIosQuickActions(AppLocalizations l10n) async {
    if (!Platform.isIOS) return;
    final clockState = await ClockingService().loadTodayRecord();
    final labels = labelsForState(
      l10n,
      clockedIn: clockState.clockedIn,
      clockedOut: clockState.clockedOut,
    );
    await _quickActions.setShortcutItems([
      ShortcutItem(
        type: _shortcutType,
        localizedTitle: labels.shortLabel,
        icon: 'ClockShortcut',
      ),
    ]);
    await _markIosEnabled();
  }

  static void _requestToggleExecution() {
    toggleExecuteTick.value++;
  }

  /// 读取并清除原生侧待执行的快捷打卡（冷启动 / 热启动统一入口）。
  static Future<bool> consumePendingToggle() async {
    if (!Platform.isAndroid && !Platform.isIOS) return false;
    try {
      final pending = await _channel.invokeMethod<bool>('consumePendingToggle');
      if (pending == true) {
        _requestToggleExecution();
        return true;
      }
    } catch (_) {}
    return false;
  }

  static Future<bool> isSupported() async {
    if (Platform.isAndroid) {
      try {
        return await _channel.invokeMethod<bool>('isPinSupported') ?? false;
      } catch (_) {
        return false;
      }
    }
    if (Platform.isIOS) return true;
    return false;
  }

  /// Android：桌面快捷方式是否已固定；iOS：是否已启用长按 Quick Action。
  static Future<bool> isEnabled() async {
    if (Platform.isAndroid) {
      try {
        return await _channel.invokeMethod<bool>('isPinned') ?? false;
      } catch (_) {
        return false;
      }
    }
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_prefEnabled) ?? false;
  }

  static Future<void> _markIosEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefEnabled, true);
  }

  /// 根据当前打卡状态返回快捷方式应显示的标签（下一击将执行的动作）。
  ///
  /// 仅两种展示：未上班 / 已上班未下班 → 下班；其余（含已下班）→ 上班。
  /// 已下班后仍显示「上班打卡」，避免跨天未打开 App 时停留在「今日已打卡」。
  static ({String shortLabel, String longLabel}) labelsForState(
    AppLocalizations l10n, {
    required bool clockedIn,
    required bool clockedOut,
  }) {
    final nextIsClockOut = clockedIn && !clockedOut;
    final shortLabel =
        nextIsClockOut ? l10n.shortcutLabelClockOut : l10n.shortcutLabelClockIn;
    final longLabel = nextIsClockOut
        ? l10n.shortcutLongLabelClockOut
        : l10n.shortcutLongLabelClockIn;
    return (shortLabel: shortLabel, longLabel: longLabel);
  }

  /// 创建快捷方式（Android 弹系统对话框固定到桌面；iOS 注册长按 Quick Action）。
  ///
  /// Android 返回 true 表示启动器支持并已弹出添加对话框，不代表用户已确认添加。
  static Future<bool> createShortcut(AppLocalizations l10n) async {
    final clockState = await ClockingService().loadTodayRecord();
    final labels = labelsForState(
      l10n,
      clockedIn: clockState.clockedIn,
      clockedOut: clockState.clockedOut,
    );

    if (Platform.isAndroid) {
      try {
        final launcherSupported =
            await _channel.invokeMethod<bool>('requestPin', {
          'label': labels.shortLabel,
          'longLabel': labels.longLabel,
        });
        return launcherSupported ?? false;
      } catch (_) {
        return false;
      }
    }

    if (Platform.isIOS) {
      await _quickActions.setShortcutItems([
        ShortcutItem(
          type: _shortcutType,
          localizedTitle: labels.shortLabel,
          icon: 'ClockShortcut',
        ),
      ]);
      await _markIosEnabled();
      return true;
    }

    return false;
  }

  /// 打开系统「快捷指令」App（iOS），便于用户创建桌面点击打卡。
  static Future<bool> openShortcutsApp() async {
    if (!Platform.isIOS) return false;
    try {
      return await _channel.invokeMethod<bool>('openShortcutsApp') ?? false;
    } catch (_) {
      return false;
    }
  }

  /// 分享打卡图标，便于加入主屏幕时选用（系统捷徑默认用 App 图标，需手动改）。
  static Future<bool> shareClockShortcutIcon() async {
    try {
      final data = await rootBundle.load('assets/icon/ic_launcher_shortcut.png');
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/ic_launcher_shortcut.png');
      await file.writeAsBytes(data.buffer.asUint8List());
      await Share.shareXFiles([XFile(file.path)]);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// 打卡状态变化后更新快捷方式文案。
  static Future<void> syncShortcutLabel(
    AppLocalizations l10n, {
    required bool clockedIn,
    required bool clockedOut,
  }) async {
    final labels = labelsForState(
      l10n,
      clockedIn: clockedIn,
      clockedOut: clockedOut,
    );

    if (Platform.isAndroid) {
      final enabled = await isEnabled();
      if (!enabled) return;
      try {
        await _channel.invokeMethod('updateLabel', {
          'label': labels.shortLabel,
          'longLabel': labels.longLabel,
        });
      } catch (_) {}
      return;
    }

    if (Platform.isIOS) {
      // Always re-apply; iOS drops dynamic quick actions after reinstall / some launches.
      await _quickActions.setShortcutItems([
        ShortcutItem(
          type: _shortcutType,
          localizedTitle: labels.shortLabel,
          icon: 'ClockShortcut',
        ),
      ]);
      await _markIosEnabled();
    }
  }
}
