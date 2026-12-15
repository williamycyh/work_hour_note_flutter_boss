import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';

/// App-wide Firebase Remote Config (cloud flags / values), with in-app fallbacks.
///
/// Add new keys here as the product grows; callers read typed getters.
class AppRemoteConfig {
  AppRemoteConfig._();

  // --- Keys (Firebase Console → Remote Config) ---

  static const String modelNameKey = 'model_name';
  static const String aiEntryEnabledKey = 'ai_entry_enabled';
  static const String aiDailyLimitFreeKey = 'ai_daily_limit_free';
  static const String aiDailyLimitProKey = 'ai_daily_limit_pro';

  // --- Defaults (used before fetch / when RC unavailable) ---

  static const String fallbackModelName = 'gemini-3.5-flash-lite';
  static const bool fallbackAiEntryEnabled = false;
  static const int fallbackAiDailyLimitFree = 2;
  static const int fallbackAiDailyLimitPro = 50;

  /// Reactive: home AI floating entry. Starts at default until fetch completes.
  static final ValueNotifier<bool> aiEntryVisible =
      ValueNotifier(fallbackAiEntryEnabled);

  static Future<void>? _loadFuture;
  static bool _loaded = false;
  static bool _nativeAvailable = false;

  static Future<void> ensureLoaded() {
    if (_loaded) return Future.value();
    _loadFuture ??= _load();
    return _loadFuture!;
  }

  static Future<void> _load() async {
    try {
      final remoteConfig = FirebaseRemoteConfig.instance;
      await remoteConfig.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 10),
          minimumFetchInterval: kDebugMode
              ? Duration.zero
              : const Duration(hours: 1),
        ),
      );
      await remoteConfig.setDefaults({
        modelNameKey: fallbackModelName,
        aiEntryEnabledKey: fallbackAiEntryEnabled,
        aiDailyLimitFreeKey: fallbackAiDailyLimitFree,
        aiDailyLimitProKey: fallbackAiDailyLimitPro,
      });
      try {
        await remoteConfig.fetchAndActivate();
      } catch (e) {
        debugPrint('Remote Config fetch failed, using defaults: $e');
      }
      _nativeAvailable = true;
      aiEntryVisible.value = isAiEntryEnabled;
      if (kDebugMode) {
        debugPrint(
          'Remote Config ok: model_name=$geminiModelName '
          'ai_entry_enabled=$isAiEntryEnabled',
        );
      }
    } catch (e) {
      _nativeAvailable = false;
      aiEntryVisible.value = fallbackAiEntryEnabled;
      debugPrint(
        'Remote Config unavailable, using defaults '
        '(model=$fallbackModelName entry=$fallbackAiEntryEnabled): $e',
      );
      if (kDebugMode && e.toString().contains('channel-error')) {
        debugPrint(
          'After adding firebase_remote_config: stop the app and Run again '
          '(full rebuild — hot reload/restart is not enough).',
        );
      }
    } finally {
      _loaded = true;
    }
  }

  static String getString(String key, {required String fallback}) {
    if (!_nativeAvailable) return fallback;
    try {
      final value = FirebaseRemoteConfig.instance.getString(key).trim();
      if (value.isEmpty) return fallback;
      return value;
    } catch (e) {
      debugPrint('Remote Config getString($key) failed: $e');
      return fallback;
    }
  }

  static bool getBool(String key, {required bool fallback}) {
    if (!_nativeAvailable) return fallback;
    try {
      return FirebaseRemoteConfig.instance.getBool(key);
    } catch (e) {
      debugPrint('Remote Config getBool($key) failed: $e');
      return fallback;
    }
  }

  static int getInt(String key, {required int fallback}) {
    if (!_nativeAvailable) return fallback;
    try {
      final v = FirebaseRemoteConfig.instance.getInt(key);
      return v > 0 ? v : fallback;
    } catch (e) {
      debugPrint('Remote Config getInt($key) failed: $e');
      return fallback;
    }
  }

  // --- Typed accessors ---

  static String get geminiModelName =>
      getString(modelNameKey, fallback: fallbackModelName);

  static bool get isAiEntryEnabled =>
      getBool(aiEntryEnabledKey, fallback: fallbackAiEntryEnabled);

  static int get aiDailyLimitFree =>
      getInt(aiDailyLimitFreeKey, fallback: fallbackAiDailyLimitFree);

  static int get aiDailyLimitPro =>
      getInt(aiDailyLimitProKey, fallback: fallbackAiDailyLimitPro);
}
