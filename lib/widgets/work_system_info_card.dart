import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import 'package:flutter_note_app/utils/app_colors.dart';
import 'package:flutter_note_app/utils/app_text.dart';

/// 與「切換工時制度」選項卡視覺一致，供切換頁與工時制度頁「當前制度」共用。
class WorkSystemInfoCard extends StatelessWidget {
  const WorkSystemInfoCard({
    super.key,
    required this.title,
    required this.formula,
    required this.description,
    this.selected = false,
    this.showSelectedBadge = true,
    this.onTap,
    this.accentColor,
  });

  final String title;
  final String formula;
  final String description;
  final bool selected;

  /// 為 false 時不顯示右上角「已選擇」角標
  final bool showSelectedBadge;
  final VoidCallback? onTap;

  /// 主色（邊框、選中標題、角標）；預設 [AppColors.primary]
  final Color? accentColor;

  static const Color _borderIdle = Color(0xFFE5E7EB);
  static const Color _titleIdle = Color(0xFF111827);
  static const Color _bodyColor = Color(0xFF585E6A);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final accent = accentColor ?? AppColors.primary;

    final Widget card = Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? accent : _borderIdle,
              width: selected ? 1.5 : 1,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1F000000),
                offset: Offset(0, 2),
                blurRadius: 4,
              ),
              BoxShadow(
                color: Color(0x00171A1F),
                offset: Offset(0, 0),
                blurRadius: 0,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppText.pageTitle.copyWith(
                  color: selected ? accent : _titleIdle,
                ),
              ),
              if (formula.trim().isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  l10n.labelFormulaShort,
                  style: AppText.listTitle.copyWith(
                    fontSize: 14,
                    color: _titleIdle,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  formula,
                  style: AppText.listTitle.copyWith(
                    fontSize: 15,
                    color: _titleIdle,
                  ),
                ),
              ],
              if (description.trim().isNotEmpty) ...[
                const SizedBox(height: 12),
                if (formula.trim().isNotEmpty) ...[
                  Text(
                    l10n.labelDescriptionShort,
                    style: AppText.listTitle.copyWith(
                      fontSize: 14,
                      color: _titleIdle,
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
                Text(
                  description,
                  style: AppText.body.copyWith(
                    color: _bodyColor,
                    height: 1.5,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (selected && showSelectedBadge)
          Positioned(
            top: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: accent,
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.check, color: Colors.white, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    l10n.labelSelected,
                    style: AppText.bodySecondary.copyWith(
                      color: Colors.white,
                      fontWeight: AppText.medium,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: card,
      );
    }
    return card;
  }
}
