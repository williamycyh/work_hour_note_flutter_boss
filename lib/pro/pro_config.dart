import 'dart:io' show Platform;

/// 商店内购配置：Android / iOS 商品 ID 分开预留。
///
/// **首发策略**：只上架 iOS（[iapEnabled] == iOS）。Android ID 已与 iOS 对齐预留，
/// 上 Play 收费时把 [iapEnabledOnAndroid] 改为 true 即可。
class ProConfig {
  ProConfig._();

  /// 上 Google Play 并开启内购时改为 `true`。
  static const iapEnabledOnAndroid = false;

  /// 当前平台是否走商店内购／Pro 闸门。
  static bool get iapEnabled =>
      Platform.isIOS || (Platform.isAndroid && iapEnabledOnAndroid);

  // ─── Android（Google Play）— 暂与 iOS 同 ID ────────────────────────────────
  static const androidMonthlyId = 'easysalary_monthly';
  static const androidYearlyId = 'easysalary_year';
  static const androidLifetimeId = 'easysalary_lifetime';
  static const androidPackageName = 'com.easysalary.timesheet';

  // ─── iOS（App Store Connect）──────────────────────────────────────────────
  // 订阅：easysalary_monthly（1 个月）、easysalary_year（1 年）
  // 非消耗型：easysalary_lifetime
  static const iosMonthlyId = 'easysalary_monthly';
  static const iosYearlyId = 'easysalary_year';
  static const iosLifetimeId = 'easysalary_lifetime';
  static const iosBundleId = 'com.easysalary.timesheet';

  // ─── 当前平台解析 ─────────────────────────────────────────────────────────
  static bool get _isIOS => Platform.isIOS;

  static String get monthlyProductId =>
      _isIOS ? iosMonthlyId : androidMonthlyId;

  static String get yearlyProductId =>
      _isIOS ? iosYearlyId : androidYearlyId;

  static String get lifetimeProductId =>
      _isIOS ? iosLifetimeId : androidLifetimeId;

  static Set<String> get allProductIds => {
        monthlyProductId,
        yearlyProductId,
        lifetimeProductId,
      };

  static Set<String> get subscriptionProductIds => {
        monthlyProductId,
        yearlyProductId,
      };

  static bool isKnownProductId(String id) => allProductIds.contains(id);

  static bool isSubscriptionProductId(String id) =>
      subscriptionProductIds.contains(id);

  static bool isLifetimeProductId(String id) => id == lifetimeProductId;

  /// 系统「管理订阅」页。
  static Uri get manageSubscriptionsUri {
    if (_isIOS) {
      return Uri.parse('https://apps.apple.com/account/subscriptions');
    }
    return Uri.parse(
      'https://play.google.com/store/account/subscriptions'
      '?package=$androidPackageName',
    );
  }

  // ─── 本地缓存 key ─────────────────────────────────────────────────────────
  static const prefsOwnedProductIdsKey = 'pro_iap_owned_product_ids';
  static const prefsOwnedUpdatedAtKey = 'pro_iap_owned_updated_at_ms';

}
