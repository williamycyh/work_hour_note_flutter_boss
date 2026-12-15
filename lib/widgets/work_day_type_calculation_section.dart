import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';

import '../region/region_factory.dart';
import '../utils/app_colors.dart';
import '../utils/work_day_type_constants.dart';

Future<void> showWorkDayTypeHelpDialog(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  final items = RegionFactory.current.workDayTypeHelpItems(context);
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: AppColors.backgroundWhite,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(l10n.labelWorkDayType),
      content: items.isEmpty
          ? Text(
              l10n.labelNoData,
              style: const TextStyle(fontSize: 14, color: Color(0xFF666666)),
            )
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < items.length; i++) ...[
                    if (i > 0) const SizedBox(height: 12),
                    _WorkDayTypeHelpRow(item: items[i]),
                  ],
                ],
              ),
            ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text(
            l10n.btnConfirm,
            style: const TextStyle(color: AppColors.primary),
          ),
        ),
      ],
    ),
  );
}

class _WorkDayTypeHelpRow extends StatelessWidget {
  const _WorkDayTypeHelpRow({required this.item});

  final WorkDayTypeHelpItem item;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          item.label,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: Color(0xFF333333),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          item.helpText,
          style: const TextStyle(
            fontSize: 13,
            height: 1.35,
            color: Color(0xFF585E6A),
          ),
        ),
      ],
    );
  }
}

/// 费用明细弹窗：标题 + 横向选项。
class WorkDayTypeCalculationSection extends StatelessWidget {
  final int selectedType;
  final ValueChanged<int> onSelected;

  const WorkDayTypeCalculationSection({
    super.key,
    required this.selectedType,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final types = RegionFactory.current.getWorkDayTypes(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              l10n.labelCalculationRule,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xFF666666),
              ),
            ),
            const SizedBox(width: 2),
            InkWell(
              onTap: () => showWorkDayTypeHelpDialog(context),
              borderRadius: BorderRadius.circular(12),
              child: const Padding(
                padding: EdgeInsets.all(4),
                child: Icon(
                  Icons.help_outline,
                  size: 16,
                  color: Color(0xFF98A2B3),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // 单行展示；放不下横向滑动（与记工外层当日类型一致）
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var i = 0; i < types.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                _WorkDayTypeChip(
                  label: types[i]['label'] as String,
                  selected: selectedType == types[i]['value'] as int,
                  onTap: () => onSelected(types[i]['value'] as int),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// 记工弹窗外层：单行，左标签右选项（样式参考排班方块）。
class WorkDayTypeInlineRow extends StatelessWidget {
  final int selectedType;
  final ValueChanged<int> onSelected;

  const WorkDayTypeInlineRow({
    super.key,
    required this.selectedType,
    required this.onSelected,
  });

  /// 仅用于判断能否均分；实际布局不用手算宽度，避免 TextPainter 偏短导致裁切。
  static const double _blockHMargin = 3;
  static const double _blockHPadding = 6;
  static const TextStyle _blockTextStyle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
  );

  @override
  Widget build(BuildContext context) {
    final types = RegionFactory.current.getWorkDayTypes(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        children: [
          Text(
            AppLocalizations.of(context)!.labelWorkDayType,
            style: const TextStyle(
              fontSize: 16,
              color: AppColors.dialogItemTitle,
              fontWeight: FontWeight.w500,
            ),
          ),
          InkWell(
            onTap: () => showWorkDayTypeHelpDialog(context),
            borderRadius: BorderRadius.circular(12),
            child: const Padding(
              padding: EdgeInsets.fromLTRB(2, 4, 2, 4),
              child: Icon(
                Icons.help_outline,
                size: 18,
                color: Color(0xFF98A2B3),
              ),
            ),
          ),
          const SizedBox(width: 5),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final count = types.length;
                if (count == 0) return const SizedBox.shrink();

                final textScaler = MediaQuery.textScalerOf(context);
                final textDir = Directionality.of(context);
                var totalMin = 0.0;
                for (final type in types) {
                  final painter = TextPainter(
                    text: TextSpan(
                      text: type['label'] as String,
                      style: _blockTextStyle,
                    ),
                    textDirection: textDir,
                    textScaler: textScaler,
                    maxLines: 1,
                  )..layout();
                  // ceil + 余量：宁可横滑，也不因量宽偏短被挤压裁字
                  totalMin += painter.width.ceilToDouble() +
                      _blockHMargin * 2 +
                      _blockHPadding * 2 +
                      2;
                }

                List<Widget> blocks({required bool expanded}) => [
                      for (final type in types)
                        if (expanded)
                          Expanded(
                            child: _WorkDayTypeBlock(
                              label: type['label'] as String,
                              selected:
                                  selectedType == type['value'] as int,
                              onTap: () =>
                                  onSelected(type['value'] as int),
                            ),
                          )
                        else
                          _WorkDayTypeBlock(
                            label: type['label'] as String,
                            selected: selectedType == type['value'] as int,
                            onTap: () => onSelected(type['value'] as int),
                          ),
                    ];

                // 够宽：有界 Row + Expanded 均分；不够：横滑 + 内容固有宽度（不手设 SizedBox）
                if (totalMin <= constraints.maxWidth) {
                  return Row(children: blocks(expanded: true));
                }
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(children: blocks(expanded: false)),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// 费用明细：胶囊选项。
class _WorkDayTypeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _WorkDayTypeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: selected ? null : onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : const Color(0xFFF2F4F7),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.primary : const Color(0xFFE5E7EB),
          ),
        ),
        child: Text(
          label,
          maxLines: 1,
          softWrap: false,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: selected ? Colors.white : const Color(0xFF333333),
          ),
        ),
      ),
    );
  }
}

/// 外层当日类型：排班风格方块。
class _WorkDayTypeBlock extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _WorkDayTypeBlock({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: selected ? null : onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 3),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : const Color(0xFFF2F4F7),
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          maxLines: 1,
          style: TextStyle(
            fontSize: 14,
            fontWeight: selected ? FontWeight.w500 : FontWeight.w500,
            color: selected ? Colors.white : const Color(0xFF333333),
          ),
        ),
      ),
    );
  }
}
