import 'package:in_app_purchase/in_app_purchase.dart';

import 'pro_config.dart';

enum ProPlanType { monthly, annual, lifetime }

/// 付费墙商品包装。
class ProProduct {
  ProProduct({required this.details, required this.planType});

  final ProductDetails details;
  final ProPlanType planType;

  String get identifier => details.id;

  ProStoreProduct get storeProduct => ProStoreProduct(details);

  static ProPlanType? planTypeForId(String id) {
    if (id == ProConfig.monthlyProductId) return ProPlanType.monthly;
    if (id == ProConfig.yearlyProductId) return ProPlanType.annual;
    if (id == ProConfig.lifetimeProductId) return ProPlanType.lifetime;
    return null;
  }
}

class ProStoreProduct {
  ProStoreProduct(this._details);

  final ProductDetails _details;

  double get price => _details.rawPrice;
  String get priceString => _details.price;
  String get currencyCode => _details.currencyCode;
  String get title => _details.title;
  String get description => _details.description;
}
