import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';

import '../utils/app_colors.dart';
import 'paywall_page.dart';

/// 首页等处的专业版入口：柔和金色胶囊，比裸 Material 皇冠更干净。
class ProEntryButton extends StatelessWidget {
  const ProEntryButton({
    super.key,
    this.source = 'home',
    this.onClosed,
  });

  final String source;
  final VoidCallback? onClosed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Tooltip(
      message: l10n.menuPro(l10n.appTitle),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () async {
            await PaywallPage.open(
              context,
              source: source,
              showEvenIfPro: true,
            );
            onClosed?.call();
          },
          borderRadius: BorderRadius.circular(18),
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFFFF6DF),
                  Color(0xFFF0D48A),
                ],
              ),
              border: Border.all(color: const Color(0xFFE2C36A)),
              boxShadow: [
                BoxShadow(
                  color: AppColors.proGold.withValues(alpha: 0.18),
                  blurRadius: 6,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.diamond_outlined,
                    size: 15,
                    color: AppColors.proGold.withValues(alpha: 0.95),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    l10n.proBadgeLabel,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF8A6A12),
                      height: 1.1,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 列表 / 角标用的专业版图标（线框钻石，比 workspace_premium 更利落）。
class ProFeatureIcon extends StatelessWidget {
  const ProFeatureIcon({
    super.key,
    this.size = 24,
    this.color = AppColors.proGold,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Icon(Icons.diamond_outlined, size: size, color: color);
  }
}

/// 功能旁的「专业版」角标（我的 / 设置 / 报表共用）。
class ProFeatureBadge extends StatelessWidget {
  const ProFeatureBadge({super.key, this.margin = const EdgeInsets.only(left: 6)});

  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      margin: margin,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.proGold.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: AppColors.proGold.withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.diamond_outlined,
            size: 11,
            color: AppColors.proGold,
          ),
          const SizedBox(width: 2),
          Text(
            l10n.proBadgeLabel,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: AppColors.proGold,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}
