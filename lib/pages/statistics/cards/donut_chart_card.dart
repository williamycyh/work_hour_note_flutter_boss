import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import '../../../region/overtime_overview_row.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/number_format_helper.dart';

class DonutChartCard extends StatefulWidget {
  final List<OvertimeOverviewRow> overviewRows;
  final double totalIncome;

  const DonutChartCard({
    super.key,
    required this.overviewRows,
    required this.totalIncome,
  });

  @override
  State<DonutChartCard> createState() => _DonutChartCardState();
}

class _Slice {
  final String label;
  final double income;
  final double hours;
  _Slice(this.label, this.income, this.hours);
}

class _DonutChartCardState extends State<DonutChartCard> {
  int? _selectedIndex;

  List<_Slice> _buildSlices() {
    return widget.overviewRows
        .where((r) => r.income > 0)
        .map((r) => _Slice(r.label, r.income, r.hours))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final slices = _buildSlices();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.labelOvertimeIncomeAnalysis,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 24),
          Center(
            child: GestureDetector(
              onTapUp: (details) => _handlePieTap(details.localPosition, slices),
              child: SizedBox(
                width: 160,
                height: 160,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CustomPaint(
                      size: const Size(160, 160),
                      painter: RingChartPainter(
                        data: slices.map((s) => s.income).toList(),
                        colors: _chartColors(),
                        selectedIndex: _selectedIndex,
                      ),
                    ),
                    _buildCenterInfo(slices, l10n),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          _buildLegends(slices),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  void _handlePieTap(Offset pos, List<_Slice> slices) {
    if (widget.totalIncome == 0) return;
    final center = const Offset(80, 80);
    final distance = sqrt(pow(pos.dx - center.dx, 2) + pow(pos.dy - center.dy, 2));
    if (distance > 80 || distance < 40) {
      setState(() => _selectedIndex = null);
      return;
    }
    double angle = atan2(pos.dy - center.dy, pos.dx - center.dx);
    if (angle < -pi / 2) angle += 2 * pi;
    angle += pi / 2;
    if (angle > 2 * pi) angle -= 2 * pi;

    final total = slices.fold(0.0, (s, e) => s + e.income);
    double start = 0;
    for (int i = 0; i < slices.length; i++) {
      final sweep = (slices[i].income / total) * 2 * pi;
      if (angle >= start && angle < start + sweep) {
        setState(() => _selectedIndex = (_selectedIndex == i ? null : i));
        return;
      }
      start += sweep;
    }
  }

  Widget _buildCenterInfo(List<_Slice> slices, AppLocalizations l10n) {
    if (widget.totalIncome == 0) {
      return Text(l10n.labelNoData, style: const TextStyle(color: AppColors.textTertiary));
    }
    if (_selectedIndex != null && _selectedIndex! < slices.length) {
      final s = slices[_selectedIndex!];
      return Container(
        width: 130,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.85),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              s.label,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w500, fontSize: 13),
              textAlign: TextAlign.center,
            ),
            const Divider(color: Colors.white24, height: 10),
            Text(
              NumberFormatHelper.formatAmount(s.income),
              style: const TextStyle(
                  color: Colors.orangeAccent, fontSize: 15, fontWeight: FontWeight.w500),
            ),
            Text(
              '${s.hours.toStringAsFixed(1)}h',
              style: const TextStyle(color: Colors.white70, fontSize: 11),
            ),
          ],
        ),
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(l10n.labelTotalIncomeSimple,
            style: const TextStyle(color: AppColors.textTertiary, fontSize: 12)),
        Text(
          NumberFormatHelper.formatAmount(widget.totalIncome),
          style: const TextStyle(
              fontWeight: FontWeight.w600, fontSize: 18, color: AppColors.amount),
        ),
      ],
    );
  }

  Widget _buildLegends(List<_Slice> slices) {
    final colors = _chartColors();
    return Wrap(
      spacing: 16,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: List.generate(slices.length, (i) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                  color: colors[i % colors.length], shape: BoxShape.circle),
            ),
            const SizedBox(width: 4),
            Text(
              slices[i].label,
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ],
        );
      }),
    );
  }

  List<Color> _chartColors() => [
        AppColors.primary,
        AppColors.primary.withOpacity(0.8),
        AppColors.primary.withOpacity(0.6),
        const Color(0xFF7B1FA2),
        const Color(0xFF26A69A),
      ];

  BoxDecoration _cardDecoration() => BoxDecoration(
        color: AppColors.backgroundWhite,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      );
}

class RingChartPainter extends CustomPainter {
  final List<double> data;
  final List<Color> colors;
  final int? selectedIndex;

  RingChartPainter({required this.data, required this.colors, this.selectedIndex});

  @override
  void paint(Canvas canvas, Size size) {
    final total = data.fold(0.0, (sum, v) => sum + v);
    final center = Offset(size.width / 2, size.height / 2);
    final rect = Rect.fromCircle(center: center, radius: size.width / 2 - 10);

    if (total == 0) {
      canvas.drawCircle(
        center,
        size.width / 2 - 10,
        Paint()
          ..color = const Color(0xFFF0F2F5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 16,
      );
      return;
    }

    double startAngle = -pi / 2;
    for (int i = 0; i < data.length; i++) {
      if (data[i] == 0) continue;
      final sweep = (data[i] / total) * 2 * pi;
      final isSelected = selectedIndex == i;
      canvas.drawArc(
        rect,
        startAngle + 0.05,
        sweep - 0.1,
        false,
        Paint()
          ..color = isSelected
              ? colors[i % colors.length]
              : colors[i % colors.length].withOpacity(0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = isSelected ? 24 : 16
          ..strokeCap = StrokeCap.round,
      );
      if (isSelected) {
        canvas.drawArc(
          rect,
          startAngle + 0.05,
          sweep - 0.1,
          false,
          Paint()
            ..color = colors[i % colors.length].withOpacity(0.3)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 32
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
        );
      }
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter _) => true;
}
