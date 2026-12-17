import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../db/pref_helper.dart';
import '../region/region_factory.dart';
import '../utils/work_system_constants.dart';
import 'boss_workspace.dart';

/// 公司发薪方式（门店默认计薪制度）。
enum BossPayType {
  /// 月薪 · 全记录
  monthly,

  /// 月薪 · 月度阈值（日／韩等地区）
  monthlyThreshold,

  hourly,
  daily,
}

/// 老板版：公司 / 门店级设定（存在 `boss_` 全局键，不随员工切换）。
class BossCompanyConfig {
  BossCompanyConfig._();

  static const String setupDoneKey = 'boss_company_setup_done';
  static const String payTypeKey = 'boss_pay_type';
  static const String defaultWorkSystemKey = 'boss_default_work_system';
  static const String prefsSeedKey = 'boss_company_prefs_seed';

  static Future<bool> isSetupDone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(setupDoneKey) ?? false;
  }

  static Future<void> setSetupDone(bool done) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(setupDoneKey, done);
  }

  static Future<BossPayType> payType() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(payTypeKey) ?? BossPayType.monthly.name;
    return BossPayType.values.firstWhere(
      (e) => e.name == raw,
      orElse: () => BossPayType.monthly,
    );
  }

  static int workSystemFor(BossPayType type) {
    switch (type) {
      case BossPayType.hourly:
      case BossPayType.daily:
        return WorkSystemConstants.hourlyWage;
      case BossPayType.monthlyThreshold:
        return WorkSystemConstants.monthlyThresholdOvertime;
      case BossPayType.monthly:
        return WorkSystemConstants.fullTimeRecord;
    }
  }

  /// 当前地区是否支持月度阈值。
  static bool supportsMonthlyThreshold() {
    return RegionFactory.current.supportedWorkSystemTypes
        .contains(WorkSystemConstants.monthlyThresholdOvertime);
  }

  static Future<int> resolvedWorkSystemType() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getInt(defaultWorkSystemKey);
    if (stored != null) return stored;
    return workSystemFor(await payType());
  }

  /// 公司名 + 计薪方式；并把当前加班倍率等写入公司种子，供新员工继承。
  static Future<void> saveAndApply({
    required String companyName,
    required BossPayType payType,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final system = workSystemFor(payType);

    await prefs.setString('boss_store_name', companyName.trim());
    await prefs.setString(payTypeKey, payType.name);
    await prefs.setInt(defaultWorkSystemKey, system);
    await PrefHelper().setWorkSystemType(system);
    await capturePrefsSeed();
    await prefs.setBool(setupDoneKey, true);
  }

  /// 把门店层当前的制度 / 加班倍率等打包进公司种子。
  static Future<void> capturePrefsSeed() async {
    final prefs = await SharedPreferences.getInstance();
    final data = <String, dynamic>{};
    for (final key in prefs.getKeys()) {
      if (BossWorkspace.isGlobalKey(key)) continue;
      if (!_shouldSeedKey(key)) continue;
      final value = prefs.get(key);
      if (value is bool) {
        data[key] = {'t': 'b', 'v': value};
      } else if (value is int) {
        data[key] = {'t': 'i', 'v': value};
      } else if (value is double) {
        data[key] = {'t': 'd', 'v': value};
      } else if (value is String) {
        data[key] = {'t': 's', 'v': value};
      } else if (value is List) {
        data[key] = {
          't': 'l',
          'v': value.map((e) => e.toString()).toList(),
        };
      }
    }
    final system = await resolvedWorkSystemType();
    data['work_system_type'] = {'t': 'i', 'v': system};
    await prefs.setString(prefsSeedKey, jsonEncode(data));
  }

  static bool _shouldSeedKey(String key) {
    if (key == 'work_system_type') return true;
    final lower = key.toLowerCase();
    return lower.contains('overtime') ||
        lower.contains('ot_rate') ||
        lower.startsWith('tw_') ||
        lower.startsWith('jp_') ||
        lower.startsWith('ko_') ||
        lower.startsWith('us_') ||
        lower.startsWith('sg_') ||
        lower.startsWith('th_') ||
        lower.startsWith('id_');
  }

  /// 新员工继承公司制度与加班倍率；底薪每人单独设。
  static Future<Map<String, dynamic>> employeeSeedSnapshot() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(prefsSeedKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        return Map<String, dynamic>.from(jsonDecode(raw) as Map);
      } catch (_) {}
    }
    final system = await resolvedWorkSystemType();
    return {
      'work_system_type': {'t': 'i', 'v': system},
    };
  }

  /// 把公司种子里的加班倍率写回当前激活的 prefs（员工空间）。
  static Future<void> applyOtSeedToActivePrefs() async {
    final seed = await employeeSeedSnapshot();
    final prefs = await SharedPreferences.getInstance();
    for (final entry in seed.entries) {
      if (!_shouldSeedKey(entry.key)) continue;
      final item = entry.value;
      if (item is! Map) continue;
      final map = Map<String, dynamic>.from(item);
      final v = map['v'];
      switch (map['t']) {
        case 'b':
          await prefs.setBool(entry.key, v as bool);
          break;
        case 'i':
          await prefs.setInt(entry.key, (v as num).toInt());
          break;
        case 'd':
          await prefs.setDouble(entry.key, (v as num).toDouble());
          break;
        case 's':
          await prefs.setString(entry.key, v as String);
          break;
        case 'l':
          await prefs.setStringList(
            entry.key,
            (v as List).map((e) => e.toString()).toList(),
          );
          break;
      }
    }
  }
}
