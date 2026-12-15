import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'app_config.dart';

/// 金币落袋：走原生 MediaPlayer / AVAudioPlayer，直接跟系统媒体音量。
class AppSound {
  AppSound._();

  static const _channel = MethodChannel('com.easysalary.hours/app_sound');
  static bool _starting = false;
  /// null = 尚未读 prefs；之后跟设置开关同步。
  static bool? _coinEnabled;

  static Future<void> prepare() async {
    _coinEnabled = await AppConfig.isCoinSoundEnabled();
  }

  static Future<void> setCoinSoundEnabled(bool enabled) async {
    _coinEnabled = enabled;
    await AppConfig.saveCoinSoundEnabled(enabled);
  }

  static Future<void> playCoinDrop() async {
    _coinEnabled ??= await AppConfig.isCoinSoundEnabled();
    if (_coinEnabled == false) {
      debugPrint('AppSound: skip coin (disabled in settings)');
      return;
    }
    if (_starting) return;
    _starting = true;
    try {
      await _channel.invokeMethod<void>('playCoinDrop');
      debugPrint('AppSound: native coin_drop requested');
    } catch (e, st) {
      debugPrint('AppSound.playCoinDrop failed: $e\n$st');
    } finally {
      _starting = false;
    }
  }

  static Future<void> dispose() async {}
}
