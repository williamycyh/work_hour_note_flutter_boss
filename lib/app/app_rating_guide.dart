import 'package:flutter/foundation.dart';
import 'package:in_app_review/in_app_review.dart';

/// App Store / Google Play 系统评分 / 跳转商店（业务时机由外部决定）。
class AppRatingGuide {
  AppRatingGuide._({InAppReview? inAppReview})
      : _inAppReview = inAppReview ?? InAppReview.instance;

  static final AppRatingGuide instance = AppRatingGuide._();

  final InAppReview _inAppReview;

  /// iOS / macOS：App Store Connect → General → App Information → Apple ID（纯数字）。
  static const String? appStoreId = "6768900552";

  /// 调起系统应用内评分弹窗（不跳转商店）。
  Future<void> requestReview() async {
    if (kIsWeb) return;
    if (!await _inAppReview.isAvailable()) return;
    await _inAppReview.requestReview();
  }

  /// 跳转 App Store / Google Play 详情页。
  Future<void> openStoreListing() async {
    if (kIsWeb) return;

    await _inAppReview.openStoreListing(
      appStoreId: appStoreId,
    );
  }
}
