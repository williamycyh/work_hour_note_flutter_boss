import 'package:shared_preferences/shared_preferences.dart';

import '../firebase/app_remote_config.dart';
import 'pro_service.dart';

/// AI 每日用量（本地计数；Pro 用户走更高上限）。
class AiQuotaService {
  AiQuotaService._();

  static const _dayKey = 'ai_quota_day';
  static const _countKey = 'ai_quota_count';

  /// `yyyy-MM-dd` in local time.
  static String _todayKey([DateTime? now]) {
    final d = now ?? DateTime.now();
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$m-$day';
  }

  static Future<({int used, int limit})> status() async {
    final prefs = await SharedPreferences.getInstance();
    final today = _todayKey();
    final storedDay = prefs.getString(_dayKey);
    final used = storedDay == today ? (prefs.getInt(_countKey) ?? 0) : 0;
    final limit = ProService.instance.hasProAccess
        ? AppRemoteConfig.aiDailyLimitPro
        : AppRemoteConfig.aiDailyLimitFree;
    return (used: used, limit: limit);
  }

  /// 是否还能再消耗一次（发送消息 / 语音转写各算 1）。
  static Future<bool> canUse() async {
    final s = await status();
    return s.used < s.limit;
  }

  static Future<void> consume() async {
    final prefs = await SharedPreferences.getInstance();
    final today = _todayKey();
    final storedDay = prefs.getString(_dayKey);
    final used = storedDay == today ? (prefs.getInt(_countKey) ?? 0) : 0;
    await prefs.setString(_dayKey, today);
    await prefs.setInt(_countKey, used + 1);
  }

  static Future<int> remaining() async {
    final s = await status();
    final left = s.limit - s.used;
    return left < 0 ? 0 : left;
  }
}
