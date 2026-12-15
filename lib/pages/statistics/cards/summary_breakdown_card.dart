import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import '../../../region/overtime_overview_row.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/number_format_helper.dart';

class SummaryBreakdownCard extends StatefulWidget {
  final List<OvertimeOverviewRow> overviewRows;
  final List<OvertimeOverviewRow> rateOverviewRows;

  const SummaryBreakdownCard({
    super.key,
    required this.overviewRows,
    this.rateOverviewRows = const [],
  });

  @override
  State<SummaryBreakdownCard> createState() => _SummaryBreakdownCardState();
}

class _SummaryBreakdownCardState extends State<SummaryBreakdownCard> {
  /// false = 按日期类型；true = 按倍率
  bool _byRate = false;

  bool get _canToggle => widget.rateOverviewRows.isNotEmpty;

  List<OvertimeOverviewRow> get _rows =>
      _byRate && _canToggle ? widget.rateOverviewRows : widget.overviewRows;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.labelOvertimeOverview,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          if (_canToggle) ...[
            const SizedBox(height: 12),
            _buildModeToggle(l10n),
          ],
          const SizedBox(height: 16),
          if (_rows.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(l10n.labelNoOvertimeData,
                    style: const TextStyle(color: AppColors.textTertiary)),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _rows.length,
              separatorBuilder: (_, __) => const Divider(height: 32),
              itemBuilder: (context, index) {
                final row = _rows[index];
                return _buildRow(
                  context,
                  row.label,
                  NumberFormatHelper.formatAmount(row.income),
                  '${row.hours.toStringAsFixed(1)}${l10n.suffixHour}',
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildModeToggle(AppLocalizations l10n) {
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<bool>(
        segments: [
          ButtonSegment<bool>(
            value: false,
            label: Text(l10n.overtimeOverviewByDayType),
          ),
          ButtonSegment<bool>(
            value: true,
            label: Text(l10n.overtimeOverviewByRate),
          ),
        ],
        selected: {_byRate},
        onSelectionChanged: (selected) {
          setState(() => _byRate = selected.first);
        },
        style: ButtonStyle(
          visualDensity: VisualDensity.compact,
          textStyle: WidgetStateProperty.all(
            const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          ),
        ),
      ),
    );
  }

  Widget _buildRow(
      BuildContext context, String typeLabel, String amount, String hours) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              typeLabel,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              hours,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textTertiary,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              amount,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.amount,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration _cardDecoration() => BoxDecoration(
        color: AppColors.backgroundWhite,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      );
}
