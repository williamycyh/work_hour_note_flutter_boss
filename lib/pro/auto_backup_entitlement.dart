import 'pro_config.dart';
import 'pro_service.dart';

/// 自动云备份 / 云端还原是否可用：仅专业版（或该平台未开启 IAP 时全量放行）。
class AutoBackupEntitlement {
  AutoBackupEntitlement._();

  static Future<bool> isAllowed() async {
    return ProConfig.iapEnabled ? ProService.instance.isPro : true;
  }

  /// 同步判断（UI 即时刷新用）。
  static bool get isAllowedSync =>
      !ProConfig.iapEnabled || ProService.instance.isPro;
}
