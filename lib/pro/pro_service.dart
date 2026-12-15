import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:in_app_purchase_storekit/store_kit_2_wrappers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../firebase/firebase_analytics_service.dart';
import '../utils/app_config.dart';
import 'pro_config.dart';
import 'pro_product.dart';

/// 购买结果：取消不应展示为「购买失败」。
enum ProPurchaseResult {
  success,
  canceled,
  failed,
}

/// 全局 Pro 权益（官方 [in_app_purchase]）。
///
/// 流程：
/// 1. [ensureInitialized]：挂 stream → 读本地缓存 → 查商品 → **静默刷新权益**
/// 2. [purchase]：购买 → purchaseStream → completePurchase → 落盘
/// 3. [restorePurchases]：仅用户点「恢复购买」时调用（iOS 可能弹 Apple ID，可接受）
///
/// 启动 / 换机同步用 StoreKit 2 / Play 静默查询，**绝不**在启动时调
/// `restorePurchases()`（那才会反复弹登录）。
class ProService extends ChangeNotifier {
  ProService._();
  static final ProService instance = ProService._();

  final InAppPurchase _iap = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _purchaseSub;

  bool _initStarted = false;
  bool _configured = false;
  bool _cacheApplied = false;
  /// 进行中的初始化。后续调用等同一次，失败后清空以便重试。
  Future<void>? _initInFlight;
  bool _isPro = false;
  /// 初始化读完本地缓存后才打开：避免每次冷启动「已是 Pro」被当成刚开通而反复改偏好。
  bool _proSideEffectsEnabled = false;
  bool _loading = false;
  String? _lastError;
  bool _lastPurchaseWasCanceled = false;

  final Map<String, ProProduct> _products = {};
  final Set<String> _ownedProductIds = {};
  /// 已向 Firebase 上报过的商店交易，避免同一笔重复 logTransaction。
  final Set<String> _loggedStoreTransactionIds = {};

  Completer<bool>? _purchaseCompleter;
  String? _pendingPurchaseProductId;
  /// 刚购买成功后短暂宽限：避免 StoreKit 瞬时查空把本地已购清掉。
  DateTime? _lastPurchaseSuccessAt;
  static const _postPurchaseEntitlementGrace = Duration(seconds: 45);

  bool get isConfigured => _configured;
  bool get isPro => _isPro;
  bool get isLoading => _loading;
  String? get lastError => _lastError;
  Set<String> get ownedProductIds => Set.unmodifiable(_ownedProductIds);

  /// 功能是否按 Pro 放行：未开启该平台 IAP 时一律放行（首发仅 iOS）。
  bool get hasProAccess => !ProConfig.iapEnabled || _isPro;

  /// 是否持有一次买断。
  bool get hasLifetime =>
      _ownedProductIds.contains(ProConfig.lifetimeProductId);

  /// 是否持有仍记在本地的订阅档（月 / 年）。
  bool get hasSubscriptionEntitlement =>
      _ownedProductIds.any(ProConfig.isSubscriptionProductId);

  ProProduct? get monthlyPackage => _products[ProConfig.monthlyProductId];
  ProProduct? get annualPackage => _products[ProConfig.yearlyProductId];
  ProProduct? get lifetimePackage => _products[ProConfig.lifetimeProductId];

  /// 只读本地已购列表并更新 [isPro]，不访问商店。
  Future<void> applyCachedEntitlements() async {
    if (_cacheApplied) return;
    try {
      await _loadCachedEntitlements();
      _cacheApplied = true;
      // 缓存已反映历史 Pro；此后「变为 Pro」才触发默认开自动备份等副作用。
      _proSideEffectsEnabled = true;
      notifyListeners();
    } catch (e, st) {
      debugPrint('ProService: cached entitlements failed: $e\n$st');
    }
  }

  Future<void> ensureInitialized() {
    if (_configured) return Future<void>.value();
    if (!ProConfig.iapEnabled) {
      debugPrint('ProService: IAP skipped (iOS-first; Android not enabled).');
      return Future<void>.value();
    }
    return _initInFlight ??= _initialize();
  }

  Future<void> _initialize() async {
    _initStarted = true;

    try {
      await applyCachedEntitlements();

      final available = await _iap.isAvailable();
      if (!available) {
        debugPrint('ProService: store not available.');
        _lastError = 'store_unavailable';
        _initStarted = false;
        _initInFlight = null;
        return;
      }

      // 必须先听 stream，再 query / purchase，否则会丢事件。
      _purchaseSub ??= _iap.purchaseStream.listen(
        _onPurchaseUpdated,
        onError: (Object e, StackTrace st) {
          debugPrint('ProService: purchaseStream error: $e\n$st');
          _lastError = e.toString();
          _finishPendingPurchase(false);
        },
      );

      await queryProducts();

      _configured = true;
      _recomputePro();
      notifyListeners();

      try {
        await _refreshEntitlementsSilently();
      } catch (_) {
        // 失败保留缓存；用户可点「恢复购买」。
      }
      debugPrint(
        'ProService: ready isPro=$_isPro '
        'products=${_products.keys.toList()} '
        'owned=${_ownedProductIds.toList()}',
      );
    } catch (e, st) {
      _lastError = e.toString();
      _initStarted = false;
      _initInFlight = null;
      debugPrint('ProService: init failed: $e\n$st');
    }
  }

  /// 向商店查询当前平台商品详情（价格文案等）。
  Future<void> queryProducts() async {
    final ids = ProConfig.allProductIds;
    final response = await _iap.queryProductDetails(ids);
    if (response.error != null) {
      _lastError = response.error!.message;
      debugPrint('ProService: queryProductDetails error: ${response.error}');
    }
    if (response.notFoundIDs.isNotEmpty) {
      debugPrint('ProService: not found: ${response.notFoundIDs}');
    }

    _products.clear();
    for (final d in response.productDetails) {
      final type = ProProduct.planTypeForId(d.id);
      if (type == null) continue;
      _products[d.id] = ProProduct(details: d, planType: type);
    }
    notifyListeners();
  }

  /// 刷新商品列表；已配置时顺带静默核对权益（不走 restore，不弹登录）。
  Future<void> refresh() async {
    _loading = true;
    notifyListeners();
    try {
      if (!_configured) {
        await ensureInitialized();
      } else {
        await queryProducts();
        await _refreshEntitlementsSilently();
      }
      _lastError = null;
    } catch (e) {
      _lastError = e.toString();
      debugPrint('ProService: refresh failed: $e');
    } finally {
      _loading = false;
      _recomputePro();
      notifyListeners();
    }
  }

  /// 本地 IAP 以商店账号为准，Firebase uid 不参与权益。
  Future<void> linkFirebaseUser(String uid) async {}

  Future<void> unlinkFirebaseUser() async {}

  /// 购买月／年订阅或终身。成功后写入本地 owned 列表。
  ///
  /// iOS 走 StoreKit 2 [SK2Product.purchase]，区分 success / cancel / pending，
  /// 避免取消或 stream 晚到时一律被当成「购买失败」。
  Future<ProPurchaseResult> purchase(ProProduct package) async {
    if (!_configured) {
      _lastError = 'store_not_configured';
      return ProPurchaseResult.failed;
    }
    if (_purchaseCompleter != null && !_purchaseCompleter!.isCompleted) {
      _lastError = 'purchase_already_in_progress';
      return ProPurchaseResult.failed;
    }

    final productId = package.identifier;
    final completer = Completer<bool>();
    _pendingPurchaseProductId = productId;
    _purchaseCompleter = completer;
    _lastPurchaseWasCanceled = false;
    _lastError = null;

    try {
      if (Platform.isIOS) {
        return await _purchaseWithStoreKit2(productId, completer);
      }

      final param = PurchaseParam(productDetails: package.details);
      final started = await _iap.buyNonConsumable(purchaseParam: param);
      if (_ownedProductIds.contains(productId)) {
        return ProPurchaseResult.success;
      }
      if (!started) {
        _lastError = 'purchase_not_started';
        _finishPendingPurchase(false);
        return ProPurchaseResult.failed;
      }
      final ok = await completer.future.timeout(
        const Duration(minutes: 5),
        onTimeout: () {
          debugPrint('ProService: purchase timed out');
          return _ownedProductIds.contains(productId);
        },
      );
      if (ok || _ownedProductIds.contains(productId)) {
        return ProPurchaseResult.success;
      }
      if (_lastPurchaseWasCanceled) {
        return ProPurchaseResult.canceled;
      }
      if (await _syncOwnedAndCheck(productId)) {
        return ProPurchaseResult.success;
      }
      _lastError ??= 'purchase_not_completed';
      return ProPurchaseResult.failed;
    } on PlatformException catch (e) {
      if (_isUserCancelError(e)) {
        debugPrint('ProService: purchase canceled: $e');
        _finishPendingPurchase(false);
        return ProPurchaseResult.canceled;
      }
      if (_ownedProductIds.contains(productId) ||
          await _syncOwnedAndCheck(productId)) {
        debugPrint(
          'ProService: buy PlatformException after grant, treat as success: $e',
        );
        return ProPurchaseResult.success;
      }
      _lastError = _formatPlatformError(e);
      debugPrint('ProService: purchase PlatformException: $e');
      _finishPendingPurchase(false);
      return ProPurchaseResult.failed;
    } catch (e) {
      if (_ownedProductIds.contains(productId) ||
          await _syncOwnedAndCheck(productId)) {
        debugPrint(
          'ProService: buy error after grant, treat as success: $e',
        );
        return ProPurchaseResult.success;
      }
      _lastError = e.toString();
      debugPrint('ProService: purchase failed: $e');
      _finishPendingPurchase(false);
      return ProPurchaseResult.failed;
    } finally {
      if (_pendingPurchaseProductId == productId) {
        _pendingPurchaseProductId = null;
      }
    }
  }

  Future<ProPurchaseResult> _purchaseWithStoreKit2(
    String productId,
    Completer<bool> completer,
  ) async {
    final sk2Result = await SK2Product.purchase(productId);
    debugPrint('ProService: SK2 purchase result=$sk2Result id=$productId');

    switch (sk2Result) {
      case SK2ProductPurchaseResult.userCancelled:
        _lastPurchaseWasCanceled = true;
        _finishPendingPurchase(false);
        return ProPurchaseResult.canceled;

      case SK2ProductPurchaseResult.pending:
        final ok = await completer.future.timeout(
          const Duration(minutes: 5),
          onTimeout: () => _ownedProductIds.contains(productId),
        );
        if (ok || await _syncOwnedAndCheck(productId)) {
          return ProPurchaseResult.success;
        }
        _lastError = 'purchase_pending_not_completed';
        _finishPendingPurchase(false);
        return ProPurchaseResult.failed;

      case SK2ProductPurchaseResult.success:
      case SK2ProductPurchaseResult.unverified:
        if (_ownedProductIds.contains(productId)) {
          _finishPendingPurchase(true);
          return ProPurchaseResult.success;
        }
        var granted = false;
        try {
          granted = await completer.future.timeout(
            const Duration(seconds: 8),
            onTimeout: () => _ownedProductIds.contains(productId),
          );
        } on TimeoutException {
          granted = _ownedProductIds.contains(productId);
        }
        if (granted || await _syncOwnedAndCheck(productId)) {
          _finishPendingPurchase(true);
          return ProPurchaseResult.success;
        }
        _lastError =
            'store_reported_${sk2Result.name}_but_entitlement_missing';
        debugPrint(
          'ProService: SK2 reported $sk2Result but entitlement missing '
          'for $productId',
        );
        _finishPendingPurchase(false);
        return ProPurchaseResult.failed;
    }
  }

  Future<bool> _syncOwnedAndCheck(String productId) async {
    try {
      await _refreshEntitlementsSilently();
    } catch (_) {}
    return _ownedProductIds.contains(productId) || _isPro;
  }

  static bool _isUserCancelError(PlatformException e) {
    final code = e.code.toLowerCase();
    final message = (e.message ?? '').toLowerCase();
    return code.contains('cancel') ||
        message.contains('cancel') ||
        message.contains('cancelled') ||
        message.contains('canceled');
  }

  static String _formatPlatformError(PlatformException e) {
    final message = e.message?.trim();
    if (message != null && message.isNotEmpty) {
      return '${e.code}: $message';
    }
    return e.code;
  }

  /// 用户主动「恢复购买」。iOS 可能弹 Apple ID（仅此处允许）。
  Future<bool> restorePurchases() async {
    if (!_configured) {
      await ensureInitialized();
      if (!_configured) return false;
    }

    _loading = true;
    notifyListeners();
    try {
      await _iap.restorePurchases();
      // restore 事件会进 purchaseStream；再静默读一遍当前权益做最终对齐。
      await Future<void>.delayed(const Duration(milliseconds: 800));
      await _refreshEntitlementsSilently();
      _lastError = null;
      return _isPro;
    } catch (e) {
      _lastError = e.toString();
      debugPrint('ProService: restore failed: $e');
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// 静默刷新已购（启动 / 打开付费墙用）。不调用 restore，不弹登录。
  ///
  /// - 月 / 年订阅：以商店为准（含过期后查空 → 清本地）
  /// - 一次买断：非消耗型，本地曾持有则保留（SK2 静默查询偶发漏掉终身单）
  /// - 查询抛错：整份保留缓存
  /// - 刚购买成功后短宽限：避免瞬时查空误清订阅
  Future<void> _refreshEntitlementsSilently() async {
    final previous = Set<String>.from(_ownedProductIds);
    try {
      final owned = await _queryOwnedProductIdsSilently();

      // 终身非消耗型：不因静默查空被清掉（用户可用「恢复购买」对齐换机）。
      if (previous.contains(ProConfig.lifetimeProductId)) {
        owned.add(ProConfig.lifetimeProductId);
      }

      if (owned.isEmpty && previous.isNotEmpty) {
        final purchasedAt = _lastPurchaseSuccessAt;
        final inGrace = purchasedAt != null &&
            DateTime.now().difference(purchasedAt) <
                _postPurchaseEntitlementGrace;
        if (inGrace) {
          debugPrint(
            'ProService: silent entitlements empty in post-purchase grace, '
            'keep cache ${previous.toList()}',
          );
          return;
        }
        debugPrint(
          'ProService: silent entitlements empty, clear local cache '
          '(was ${previous.toList()})',
        );
      }
      _ownedProductIds
        ..clear()
        ..addAll(owned);
      await _persistOwned();
      _recomputePro();
      notifyListeners();
      debugPrint(
        'ProService: silent entitlements owned=${_ownedProductIds.toList()}',
      );
    } catch (e, st) {
      _ownedProductIds
        ..clear()
        ..addAll(previous);
      _recomputePro();
      notifyListeners();
      debugPrint('ProService: silent entitlements failed, kept cache: $e\n$st');
      rethrow;
    }
  }

  Future<Set<String>> _queryOwnedProductIdsSilently() async {
    if (Platform.isIOS) {
      return _queryOwnedFromStoreKit2();
    }
    if (Platform.isAndroid) {
      return _queryOwnedFromPlayBilling();
    }
    return {};
  }

  /// StoreKit 2：读本地/账号侧交易，不触发 AppStore.sync（不弹登录）。
  /// 订阅用 expirationDate 判断是否仍有效；终身只要出现过即视为持有。
  Future<Set<String>> _queryOwnedFromStoreKit2() async {
    final txs = await SK2Transaction.transactions();
    final now = DateTime.now();
    final latestSubExpiry = <String, DateTime?>{};
    final owned = <String>{};

    for (final tx in txs) {
      final id = tx.productId;
      if (!ProConfig.isKnownProductId(id)) continue;

      if (ProConfig.isLifetimeProductId(id)) {
        owned.add(id);
        continue;
      }

      if (!ProConfig.isSubscriptionProductId(id)) continue;

      final exp = _parseStoreKitDate(tx.expirationDate);
      final prev = latestSubExpiry[id];
      if (prev == null || (exp != null && exp.isAfter(prev))) {
        latestSubExpiry[id] = exp;
      }
    }

    for (final entry in latestSubExpiry.entries) {
      final exp = entry.value;
      // 无过期字段时保守视为有效；有则必须仍在有效期内。
      if (exp == null || exp.isAfter(now)) {
        owned.add(entry.key);
      }
    }
    return owned;
  }

  Future<Set<String>> _queryOwnedFromPlayBilling() async {
    final addition =
        _iap.getPlatformAddition<InAppPurchaseAndroidPlatformAddition>();
    final response = await addition.queryPastPurchases();
    if (response.error != null) {
      throw PlatformException(
        code: response.error!.code,
        message: response.error!.message,
      );
    }
    final owned = <String>{};
    for (final p in response.pastPurchases) {
      if (!ProConfig.isKnownProductId(p.productID)) continue;
      if (p.status == PurchaseStatus.error ||
          p.status == PurchaseStatus.canceled) {
        continue;
      }
      owned.add(p.productID);
      if (p.pendingCompletePurchase) {
        await _iap.completePurchase(p);
      }
    }
    return owned;
  }

  static DateTime? _parseStoreKitDate(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  /// 打开系统订阅管理页。
  Future<void> presentCustomerCenter() async {
    final uri = ProConfig.manageSubscriptionsUri;
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _onPurchaseUpdated(List<PurchaseDetails> purchases) async {
    var changed = false;

    for (final purchase in purchases) {
      final id = purchase.productID;
      final known = ProConfig.isKnownProductId(id);

      if (!known) {
        if (purchase.pendingCompletePurchase) {
          await _iap.completePurchase(purchase);
        }
        continue;
      }

      switch (purchase.status) {
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          if (_ownedProductIds.add(id)) changed = true;
          if (purchase.status == PurchaseStatus.purchased) {
            _lastPurchaseSuccessAt = DateTime.now();
            // 仅「新购买」上报商店交易；恢复购买不算新收入。
            _logStoreTransactionIfNeeded(purchase);
          }
          // 只完结「当前正在买」的商品；勿用 pending==null 误伤。
          if (_pendingPurchaseProductId == id) {
            _finishPendingPurchase(true);
          }
          break;
        case PurchaseStatus.error:
          final err = purchase.error;
          _lastError = err == null
              ? 'purchase_error'
              : '${err.code}: ${err.message}';
          // 已发货成功后的迟到 error 忽略，避免成功后又提示失败。
          if (_pendingPurchaseProductId == id &&
              !_ownedProductIds.contains(id)) {
            _finishPendingPurchase(false);
          } else {
            debugPrint(
              'ProService: ignore purchase error for $id '
              '(pending=$_pendingPurchaseProductId owned=${_ownedProductIds.contains(id)}): '
              '${purchase.error}',
            );
          }
          break;
        case PurchaseStatus.canceled:
          _lastPurchaseWasCanceled = true;
          if (_pendingPurchaseProductId == id &&
              !_ownedProductIds.contains(id)) {
            _finishPendingPurchase(false);
          }
          break;
        case PurchaseStatus.pending:
          break;
      }

      if (purchase.pendingCompletePurchase) {
        try {
          await _iap.completePurchase(purchase);
        } catch (e) {
          // 完成交易失败不应否定已成功的购买。
          debugPrint('ProService: completePurchase failed: $e');
        }
      }
    }

    if (changed) {
      await _persistOwned();
      _recomputePro();
      notifyListeners();
    }
  }

  void _finishPendingPurchase(bool ok) {
    final c = _purchaseCompleter;
    if (c != null && !c.isCompleted) {
      c.complete(ok);
    }
    _purchaseCompleter = null;
  }

  void _logStoreTransactionIfNeeded(PurchaseDetails purchase) {
    final txId = purchase.purchaseID?.trim();
    if (txId == null || txId.isEmpty) return;
    if (!_loggedStoreTransactionIds.add(txId)) return;
    FirebaseAnalyticsService.instance.logStoreTransaction(txId);
  }

  void _recomputePro() {
    final next = _ownedProductIds.any(ProConfig.isKnownProductId);
    final becamePro = next && !_isPro;
    _isPro = next;
    if (becamePro && _proSideEffectsEnabled) {
      unawaited(_enableAutoBackupForNewPro());
    }
  }

  /// 刚开通 / 恢复 Pro 时默认打开自动备份（用户之后仍可手动关掉）。
  Future<void> _enableAutoBackupForNewPro() async {
    try {
      await AppConfig.saveAutoBackupEnabled(true);
      debugPrint('ProService: auto backup enabled for new Pro');
      notifyListeners();
    } catch (e) {
      debugPrint('ProService: enable auto backup failed: $e');
    }
  }

  Future<void> _loadCachedEntitlements() async {
    final prefs = await SharedPreferences.getInstance();
    final cached =
        prefs.getStringList(ProConfig.prefsOwnedProductIdsKey) ?? const [];
    _ownedProductIds
      ..clear()
      ..addAll(cached.where(ProConfig.isKnownProductId));
    _recomputePro();
  }

  Future<void> _persistOwned() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      ProConfig.prefsOwnedProductIdsKey,
      _ownedProductIds.toList()..sort(),
    );
    await prefs.setInt(
      ProConfig.prefsOwnedUpdatedAtKey,
      DateTime.now().millisecondsSinceEpoch,
    );
  }
}
