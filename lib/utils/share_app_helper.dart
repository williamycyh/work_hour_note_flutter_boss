import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:share_plus/share_plus.dart';

import '../app/app_rating_guide.dart';

/// 分享 App 到系统分享面板（商店 / 官网链接）。
class ShareAppHelper {
  ShareAppHelper._();

  static const String androidPackageId = 'com.easysalary.timesheet';
  static const String websiteUrl = 'https://easysalary.app';

  static String storeOrWebsiteUrl() {
    if (kIsWeb) return websiteUrl;
    if (Platform.isIOS || Platform.isMacOS) {
      const id = AppRatingGuide.appStoreId;
      if (id != null && id.isNotEmpty) {
        return 'https://apps.apple.com/app/id$id';
      }
    }
    if (Platform.isAndroid) {
      return 'https://play.google.com/store/apps/details?id=$androidPackageId';
    }
    return websiteUrl;
  }

  static Future<void> share(String preface) {
    return Share.share('$preface\n${storeOrWebsiteUrl()}');
  }
}
