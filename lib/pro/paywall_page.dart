import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

import '../firebase/firebase_analytics_service.dart';
import '../utils/app_colors.dart';
import '../utils/toast_helper.dart';
import 'pro_config.dart';
import 'pro_product.dart';
import 'pro_service.dart';

/// 自建 Pro 页（购买墙 + 已购权益），风格对齐「我的」页。
class PaywallPage extends StatefulWidget {
  const PaywallPage({super.key, this.source});

  final String? source;

  /// [showEvenIfPro]：我的页进入时展示已购权益；功能闸门场景默认已是 Pro 则直接返回 true。
  /// 埋点只在真正打开本页时记 `paywall_open`（含 state）；未进页不记。
  static Future<bool> open(
    BuildContext context, {
    String? source,
    bool showEvenIfPro = false,
  }) async {
    // 首发仅 iOS：Android 暂不收费、不弹墙。
    if (!ProConfig.iapEnabled) {
      return true;
    }
    await ProService.instance.ensureInitialized();
    if (ProService.instance.isPro && !showEvenIfPro) {
      return true;
    }
    if (!context.mounted) return false;
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => PaywallPage(source: source),
        fullscreenDialog: true,
      ),
    );
    return result == true || ProService.instance.isPro;
  }

  @override
  State<PaywallPage> createState() => _PaywallPageState();
}

class _PaywallPageState extends State<PaywallPage> {
  static const _termsUrl = 'https://easysalary.app/terms/';
  static const _privacyUrl = 'https://easysalary.app/privacy/';
  static const _pageBg = Color(0xFFF6F6F6);

  bool _busy = false;
  ProProduct? _selected;
  late final bool _openedAsPro;
  /// 购买/恢复成功后只关一次，避免与 [_onProChanged] 双 pop 误关下一页。
  bool _closingAfterGrant = false;

  @override
  void initState() {
    super.initState();
    _openedAsPro = ProService.instance.isPro;
    ProService.instance.addListener(_onProChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await ProService.instance.ensureInitialized();
      await ProService.instance.refresh();
      if (!mounted) return;
      final pro = ProService.instance;
      setState(() {
        _selected = pro.annualPackage ??
            pro.monthlyPackage ??
            pro.lifetimePackage;
      });
      final String state;
      if (_openedAsPro || pro.isPro) {
        state = 'already_pro';
      } else if (_selected == null) {
        state = 'no_offerings';
      } else {
        state = 'purchase';
      }
      FirebaseAnalyticsService.instance.logPaywallOpen(
        source: widget.source,
        state: state,
      );
    });
  }

  @override
  void dispose() {
    ProService.instance.removeListener(_onProChanged);
    super.dispose();
  }

  void _onProChanged() {
    if (!mounted) return;
    setState(() {});
    // 仅「从非 Pro 购买成功」时自动关闭；已购页保持打开。
    if (!_openedAsPro && ProService.instance.isPro) {
      _closeAfterGrant();
    }
  }

  void _closeAfterGrant() {
    if (_closingAfterGrant || _openedAsPro || !mounted) return;
    _closingAfterGrant = true;
    // 延后到帧末再 pop，避免在 notifyListeners 中途拆路由导致上一页漏刷。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop(true);
      }
    });
  }

  Future<void> _buy() async {
    final l10n = AppLocalizations.of(context)!;
    final pkg = _selected;
    final analytics = FirebaseAnalyticsService.instance;
    if (pkg == null) {
      analytics.logPurchaseFail(
        source: widget.source,
        productId: 'none',
        reason: 'no_product_selected',
      );
      ToastHelper.show(context, l10n.proOfferingsUnavailable);
      return;
    }
    analytics.logPurchaseTap(
      source: widget.source,
      productId: pkg.identifier,
    );
    setState(() => _busy = true);
    try {
      final result = await ProService.instance.purchase(pkg);
      if (!mounted) return;
      // 以最终权益为准：商店已发货时即使中间态异常也算成功。
      final granted = result == ProPurchaseResult.success ||
          ProService.instance.ownedProductIds.contains(pkg.identifier) ||
          ProService.instance.isPro;
      if (granted) {
        analytics.logPurchaseSuccess(
          source: widget.source,
          productId: pkg.identifier,
          value: pkg.storeProduct.price,
          currency: pkg.storeProduct.currencyCode,
        );
        ToastHelper.show(context, l10n.proPurchaseSuccess);
        _closeAfterGrant();
        return;
      }
      // 用户取消：不弹失败，避免审核误判。
      if (result == ProPurchaseResult.canceled) {
        analytics.logPurchaseCancel(
          source: widget.source,
          productId: pkg.identifier,
        );
        return;
      }
      analytics.logPurchaseFail(
        source: widget.source,
        productId: pkg.identifier,
        reason: ProService.instance.lastError ?? 'purchase_failed',
      );
      ToastHelper.showError(context, _purchaseFailedMessage(l10n));
    } catch (e) {
      if (!mounted) return;
      if (ProService.instance.ownedProductIds.contains(pkg.identifier) ||
          ProService.instance.isPro) {
        analytics.logPurchaseSuccess(
          source: widget.source,
          productId: pkg.identifier,
          value: pkg.storeProduct.price,
          currency: pkg.storeProduct.currencyCode,
        );
        ToastHelper.show(context, l10n.proPurchaseSuccess);
        _closeAfterGrant();
        return;
      }
      analytics.logPurchaseFail(
        source: widget.source,
        productId: pkg.identifier,
        reason: e.toString(),
      );
      ToastHelper.showError(
        context,
        _purchaseFailedMessage(l10n, fallbackDetail: e.toString()),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _purchaseFailedMessage(
    AppLocalizations l10n, {
    String? fallbackDetail,
  }) {
    final detail =
        (ProService.instance.lastError ?? fallbackDetail)?.trim();
    if (detail == null || detail.isEmpty) {
      return l10n.proPurchaseFailed;
    }
    return '${l10n.proPurchaseFailed} ($detail)';
  }

  Future<void> _restore() async {
    final l10n = AppLocalizations.of(context)!;
    final analytics = FirebaseAnalyticsService.instance;
    analytics.logRestoreTap(source: widget.source);
    setState(() => _busy = true);
    try {
      final ok = await ProService.instance.restorePurchases();
      if (!mounted) return;
      analytics.logRestoreResult(
        source: widget.source,
        success: ok,
        reason: ok ? null : 'nothing_restored',
      );
      ToastHelper.show(
        context,
        ok ? l10n.proRestoreSuccess : l10n.proRestoreNothing,
      );
      if (ok) _closeAfterGrant();
    } catch (e) {
      analytics.logRestoreResult(
        source: widget.source,
        success: false,
        reason: e.toString(),
      );
      if (mounted) {
        ToastHelper.showError(context, l10n.proPurchaseFailed);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _selectPlan(ProProduct product) {
    setState(() => _selected = product);
    FirebaseAnalyticsService.instance.logPaywallPlanSelect(
      source: widget.source,
      productId: product.identifier,
    );
  }

  Future<void> _manage() async {
    setState(() => _busy = true);
    try {
      await ProService.instance.presentCustomerCenter();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  int? _yearlySavePercent(ProProduct? annual, ProProduct? monthly) {
    if (annual == null || monthly == null) return null;
    final y = annual.storeProduct.price;
    final m = monthly.storeProduct.price;
    if (m <= 0 || y <= 0) return null;
    final fullYear = m * 12;
    if (fullYear <= y) return null;
    return ((1 - y / fullYear) * 100).round().clamp(1, 99);
  }

  String? _yearlyPerMonthPrice(ProProduct annual) {
    final y = annual.storeProduct.price;
    if (y <= 0) return null;
    final perMonth = y / 12;
    final sample = annual.storeProduct.priceString;
    if (sample.contains(r'$')) {
      return '\$${perMonth.toStringAsFixed(2)}';
    }
    return perMonth.toStringAsFixed(2);
  }

  String get _storeDisplayName =>
      Platform.isIOS ? 'App Store' : 'Google Play';

  List<({IconData icon, String text})> _benefits(AppLocalizations l10n) => [
        (icon: Icons.cloud_upload_outlined, text: l10n.proFeatureBackup),
        (icon: Icons.cloud_download_outlined, text: l10n.proFeatureRestore),
        (icon: Icons.description_outlined, text: l10n.proFeatureExport),
      ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isPro = ProService.instance.isPro;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: _pageBg,
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          elevation: 0,
          leading: IconButton(
            onPressed: _busy ? null : () => Navigator.of(context).pop(isPro),
            icon: const Icon(Icons.close, color: Colors.white),
          ),
          title: Text(
            isPro ? l10n.menuPro(l10n.appTitle) : l10n.proPaywallTitle,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          centerTitle: true,
        ),
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (isPro) _activeHeaderCard(l10n) else _upgradeHeaderCard(l10n),
                    // 购买页先展示方案（含终身），避免底部栏挡住需上滑才看到。
                    if (!isPro) ...[
                      const SizedBox(height: 14),
                      _plansCard(l10n),
                    ],
                    const SizedBox(height: 14),
                    _benefitsCard(l10n, unlocked: isPro),
                  ],
                ),
              ),
            ),
            _bottomBar(l10n, isPro: isPro),
          ],
        ),
      ),
    );
  }

  BoxDecoration get _cardDecoration => BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F171A1F),
            blurRadius: 1,
            offset: Offset(0, 0),
          ),
          BoxShadow(
            color: Color(0x17171A1F),
            blurRadius: 3,
            offset: Offset(0, 1),
          ),
        ],
      );

  Widget _upgradeHeaderCard(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, Color(0xFF7B7FEE)],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x17171A1F),
            blurRadius: 3,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.diamond_outlined,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.proPaywallHeadline(l10n.appTitle),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.proPaywallSubtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.9),
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _activeHeaderCard(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
      decoration: _cardDecoration,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.verified_rounded,
              color: AppColors.primary,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.proActiveHeadline,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  ProService.instance.hasSubscriptionEntitlement
                      ? l10n.proActiveLead(_storeDisplayName)
                      : l10n.proActiveLeadLifetime,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    l10n.labelActivated,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF2E7D32),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _benefitsCard(AppLocalizations l10n, {required bool unlocked}) {
    final items = _benefits(l10n);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      decoration: _cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.proBenefitsTitle,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(items[i].icon, color: AppColors.primary, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    items[i].text,
                    style: const TextStyle(
                      fontSize: 15,
                      color: AppColors.textPrimary,
                      height: 1.35,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  unlocked ? Icons.check_circle : Icons.lock_outline,
                  size: 20,
                  color: unlocked
                      ? const Color(0xFF2E7D32)
                      : AppColors.textTertiary,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _plansCard(AppLocalizations l10n) {
    final pro = ProService.instance;
    final monthly = pro.monthlyPackage;
    final annual = pro.annualPackage;
    final lifetime = pro.lifetimePackage;
    final savePercent = _yearlySavePercent(annual, monthly);

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.35),
          width: 1.5,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x28636AE8),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
          BoxShadow(
            color: Color(0x17171A1F),
            blurRadius: 3,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.sell_outlined,
                  size: 16,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                l10n.proPlansTitle,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _plansSection(
            l10n: l10n,
            pro: pro,
            annual: annual,
            monthly: monthly,
            lifetime: lifetime,
            savePercent: savePercent,
          ),
        ],
      ),
    );
  }

  Widget _plansSection({
    required AppLocalizations l10n,
    required ProService pro,
    required ProProduct? annual,
    required ProProduct? monthly,
    required ProProduct? lifetime,
    required int? savePercent,
  }) {
    if (!pro.isConfigured) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF4E5),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          l10n.proNotConfigured,
          style: const TextStyle(fontSize: 13, color: Color(0xFF8A5A00)),
        ),
      );
    }

    if (annual == null && monthly == null && lifetime == null) {
      return Text(
        l10n.proOfferingsUnavailable,
        textAlign: TextAlign.center,
        style: const TextStyle(color: AppColors.textSecondary),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (annual != null && monthly != null)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _planCard(
                    title: l10n.proSubscribeYearly,
                    priceLine: annual.storeProduct.priceString,
                    subtitle: _yearlyPerMonthPrice(annual) != null
                        ? l10n.proYearlyPerMonthHint(
                            _yearlyPerMonthPrice(annual)!)
                        : null,
                    selected: _selected?.identifier == annual.identifier,
                    saveBadge: savePercent != null
                        ? l10n.proSaveBadge(savePercent)
                        : null,
                    onTap: () => _selectPlan(annual),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _planCard(
                    title: l10n.proSubscribeMonthly,
                    priceLine: monthly.storeProduct.priceString,
                    subtitle: l10n.proMonthlyBilledHint(
                      monthly.storeProduct.priceString,
                    ),
                    selected: _selected?.identifier == monthly.identifier,
                    onTap: () => _selectPlan(monthly),
                  ),
                ),
              ],
            ),
          )
        else ...[
          if (annual != null)
            _planCard(
              title: l10n.proSubscribeYearly,
              priceLine: annual.storeProduct.priceString,
              subtitle: _yearlyPerMonthPrice(annual) != null
                  ? l10n.proYearlyPerMonthHint(_yearlyPerMonthPrice(annual)!)
                  : null,
              selected: _selected?.identifier == annual.identifier,
              saveBadge: savePercent != null
                  ? l10n.proSaveBadge(savePercent)
                  : null,
              onTap: () => _selectPlan(annual),
            ),
          if (monthly != null) ...[
            if (annual != null) const SizedBox(height: 10),
            _planCard(
              title: l10n.proSubscribeMonthly,
              priceLine: monthly.storeProduct.priceString,
              subtitle: l10n.proMonthlyBilledHint(
                monthly.storeProduct.priceString,
              ),
              selected: _selected?.identifier == monthly.identifier,
              onTap: () => _selectPlan(monthly),
            ),
          ],
        ],
        if (lifetime != null) ...[
          const SizedBox(height: 10),
          _planCard(
            title: l10n.proSubscribeLifetime,
            priceLine: lifetime.storeProduct.priceString,
            subtitle: null,
            selected: _selected?.identifier == lifetime.identifier,
            onTap: () => _selectPlan(lifetime),
          ),
        ],
      ],
    );
  }

  Widget _planCard({
    required String title,
    required String priceLine,
    required String? subtitle,
    required bool selected,
    required VoidCallback onTap,
    String? saveBadge,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _busy ? null : onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? AppColors.primary : const Color(0xFFD8DBF0),
              width: selected ? 2 : 1,
            ),
            color: selected
                ? AppColors.primary.withValues(alpha: 0.08)
                : const Color(0xFFF8F9FF),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (saveBadge != null) ...[
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE53935),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    saveBadge,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: selected
                            ? AppColors.primary
                            : AppColors.textPrimary,
                      ),
                    ),
                  ),
                  Icon(
                    selected
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    color: selected ? AppColors.primary : AppColors.textTertiary,
                    size: 22,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                priceLine,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: selected ? AppColors.primary : AppColors.textPrimary,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textTertiary,
                    height: 1.3,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _bottomBar(AppLocalizations l10n, {required bool isPro}) {
    final pro = ProService.instance;
    final canBuy = pro.isConfigured && _selected != null;
    // 仅订阅档需要「管理订阅」；一次买断没有可管理的订阅。
    final showManageSubscription =
        isPro && pro.hasSubscriptionEntitlement;
    final VoidCallback? primaryAction;
    final String primaryLabel;
    if (!isPro) {
      primaryAction = canBuy ? _buy : null;
      primaryLabel = l10n.proUpgradeCta;
    } else if (showManageSubscription) {
      primaryAction = _manage;
      primaryLabel = l10n.proManageSubscription;
    } else {
      primaryAction = () {
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop(true);
        }
      };
      primaryLabel = l10n.proLifetimeOwnedCta;
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 6,
            offset: Offset(0, -1),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _busy ? null : primaryAction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor:
                      AppColors.primary.withValues(alpha: 0.4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: _busy
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        primaryLabel,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
              ),
            ),
            if (!isPro) ...[
              const SizedBox(height: 10),
              Text(
                l10n.proLegalNote(_storeDisplayName),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 9,
                  color: AppColors.textTertiary,
                  height: 1.3,
                ),
              ),
            ],
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (!isPro) ...[
                  TextButton(
                    onPressed: _busy ? null : _restore,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 8,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      l10n.proRestorePurchases,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const Text('|', style: TextStyle(color: AppColors.textTertiary)),
                ],
                TextButton(
                  onPressed: () => _openUrl(_termsUrl),
                  style: _linkStyle,
                  child: Text(
                    l10n.proLinkTerms,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
                const Text('|', style: TextStyle(color: AppColors.textTertiary)),
                TextButton(
                  onPressed: () => _openUrl(_privacyUrl),
                  style: _linkStyle,
                  child: Text(
                    l10n.proLinkPrivacy,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }

  ButtonStyle get _linkStyle => TextButton.styleFrom(
        foregroundColor: AppColors.textSecondary,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      );
}
