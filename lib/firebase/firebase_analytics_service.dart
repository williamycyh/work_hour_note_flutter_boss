import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';

/// Firebase Analytics 事件统一入口（与 [FirebaseHelper] 云同步职责分离）。
class FirebaseAnalyticsService {
  FirebaseAnalyticsService._();

  static final FirebaseAnalyticsService instance = FirebaseAnalyticsService._();

  FirebaseAnalytics? _analytics;

  FirebaseAnalytics get _client {
    _analytics ??= FirebaseAnalytics.instance;
    return _analytics!;
  }

  /// 进入主界面（首页）
  void logHomeEnter() {
    unawaited(_logEvent('home_enter'));
  }

  /// 新增工作记录
  void logWorkRecordAdd({
    int? systemType,
    String? saveSource,
  }) {
    unawaited(_logEvent(
      'work_record_add',
      _recordEventParams(systemType: systemType, saveSource: saveSource),
    ));
  }

  /// 编辑工作记录
  void logWorkRecordEdit({
    int? systemType,
    String? saveSource,
  }) {
    unawaited(_logEvent(
      'work_record_edit',
      _recordEventParams(systemType: systemType, saveSource: saveSource),
    ));
  }

  /// 删除工作记录
  void logWorkRecordDelete({int? systemType}) {
    unawaited(_logEvent(
      'work_record_delete',
      _optionalSystemType(systemType),
    ));
  }

  /// 登录成功（Google / Apple / 邮箱登录或注册）
  void logLoginSuccess({required String loginType}) {
    unawaited(_logEvent('login_success', {'login_type': loginType}));
  }

  /// 打卡页：点击上班打卡
  void logClockInTap({int? systemType}) {
    unawaited(_logEvent('clock_in_tap', _optionalSystemType(systemType)));
  }

  /// 打卡页：点击下班打卡
  void logClockOutTap({int? systemType}) {
    unawaited(_logEvent('clock_out_tap', _optionalSystemType(systemType)));
  }

  // ─── Pro / 内购漏斗 ───────────────────────────────────────────────────────

  /// 付费墙页打开。
  /// [state]：`purchase` 正常购买墙 / `already_pro` 已购权益 / `no_offerings` 无套餐数据
  void logPaywallOpen({
    String? source,
    required String state,
  }) {
    unawaited(_logEvent('paywall_open', {
      'source': _clip(source ?? 'unknown'),
      'state': _clip(state),
    }));
  }

  /// 选择套餐
  void logPaywallPlanSelect({
    String? source,
    required String productId,
  }) {
    unawaited(_logEvent('paywall_plan_select', {
      'source': _clip(source ?? 'unknown'),
      'product_id': _clip(productId),
    }));
  }

  /// 点击购买
  void logPurchaseTap({
    String? source,
    required String productId,
  }) {
    unawaited(_logEvent('purchase_tap', {
      'source': _clip(source ?? 'unknown'),
      'product_id': _clip(productId),
    }));
  }

  /// 购买成功（自定义漏斗事件；带标价便于自建 LTV，不走 reserved `purchase` 以免叠自动 IAP）。
  void logPurchaseSuccess({
    String? source,
    required String productId,
    double? value,
    String? currency,
  }) {
    unawaited(_logEvent('purchase_success', {
      'source': _clip(source ?? 'unknown'),
      'product_id': _clip(productId),
      if (value != null) 'price': value,
      if (currency != null && currency.isNotEmpty)
        'currency': _clip(currency, 8),
    }));
  }

  /// StoreKit 2 成交后上报官方交易（供 GA 收入 / 用户价值用）。
  /// [transactionId] 来自 [PurchaseDetails.purchaseID]。
  void logStoreTransaction(String transactionId) {
    final id = transactionId.trim();
    if (id.isEmpty) return;
    if (defaultTargetPlatform != TargetPlatform.iOS &&
        defaultTargetPlatform != TargetPlatform.macOS) {
      return;
    }
    unawaited(() async {
      try {
        await _client.logTransaction(id);
        if (kDebugMode) {
          debugPrint('FirebaseAnalyticsService: logTransaction ok id=$id');
        }
      } catch (e, st) {
        debugPrint(
          'FirebaseAnalyticsService: logTransaction failed: $e\n$st',
        );
      }
    }());
  }

  /// 用户取消购买
  void logPurchaseCancel({
    String? source,
    required String productId,
  }) {
    unawaited(_logEvent('purchase_cancel', {
      'source': _clip(source ?? 'unknown'),
      'product_id': _clip(productId),
    }));
  }

  /// 购买失败
  void logPurchaseFail({
    String? source,
    required String productId,
    String? reason,
  }) {
    unawaited(_logEvent('purchase_fail', {
      'source': _clip(source ?? 'unknown'),
      'product_id': _clip(productId),
      'reason': _clip(reason ?? 'unknown'),
    }));
  }

  /// 点击恢复购买
  void logRestoreTap({String? source}) {
    unawaited(_logEvent('restore_tap', {
      'source': _clip(source ?? 'unknown'),
    }));
  }

  /// 恢复购买结果
  void logRestoreResult({
    String? source,
    required bool success,
    String? reason,
  }) {
    unawaited(_logEvent('restore_result', {
      'source': _clip(source ?? 'unknown'),
      'success': success ? 1 : 0,
      if (reason != null && reason.isNotEmpty) 'reason': _clip(reason),
    }));
  }

  /// Firebase 参数值建议 ≤100 字符
  String _clip(String value, [int max = 100]) {
    final t = value.trim();
    if (t.length <= max) return t;
    return t.substring(0, max);
  }

  Map<String, Object>? _optionalSystemType(int? systemType) {
    if (systemType == null) return null;
    return {'system_type': systemType};
  }

  Map<String, Object>? _recordEventParams({
    int? systemType,
    String? saveSource,
  }) {
    final params = <String, Object>{};
    if (systemType != null) params['system_type'] = systemType;
    if (saveSource != null) params['save_source'] = saveSource;
    return params.isEmpty ? null : params;
  }

  Future<void> _logEvent(String name, [Map<String, Object>? parameters]) async {
    try {
      await _client.logEvent(name: name, parameters: parameters);
      if (kDebugMode) {
        debugPrint(
          'FirebaseAnalyticsService: $name'
          '${parameters == null ? '' : ' $parameters'}',
        );
      }
    } catch (e, st) {
      debugPrint('FirebaseAnalyticsService: failed to log $name: $e\n$st');
    }
  }
}
