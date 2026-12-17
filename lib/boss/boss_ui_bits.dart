import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import 'boss_attendance.dart';
import 'boss_employee.dart';
import 'boss_strings.dart';

/// 老板版共用的小组件：卡片、分区标题、状态标签、员工头像。
class BossCard extends StatelessWidget {
  const BossCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin = EdgeInsets.zero,
    this.color = Colors.white,
  });

  final Widget child;
  final EdgeInsets padding;
  final EdgeInsets margin;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: child,
    );
  }
}

class BossSectionTitle extends StatelessWidget {
  const BossSectionTitle(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class BossAvatar extends StatelessWidget {
  const BossAvatar(this.employee, {super.key, this.radius = 20});

  final BossEmployee employee;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final name = employee.name.trim();
    final letter =
        name.isEmpty ? '?' : String.fromCharCode(name.runes.first);
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.primary.withValues(alpha: 0.12),
      child: Text(
        letter,
        style: TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.w700,
          fontSize: radius * 0.85,
        ),
      ),
    );
  }
}

({String label, Color color}) bossStatusStyle(
    BossTodayStatus status, BossStrings s) {
  switch (status) {
    case BossTodayStatus.recorded:
      return (label: s.statusRecorded, color: const Color(0xFF2E9E5B));
    case BossTodayStatus.leave:
      return (label: s.statusLeave, color: const Color(0xFF3B82F6));
    case BossTodayStatus.missing:
      return (label: s.statusMissing, color: const Color(0xFFE67E22));
    case BossTodayStatus.rest:
      return (label: s.statusRest, color: Colors.grey);
    case BossTodayStatus.noRecord:
      return (label: s.statusNoRecord, color: Colors.grey);
  }
}

class BossStatusChip extends StatelessWidget {
  const BossStatusChip({super.key, required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class BossTodayChip extends StatelessWidget {
  const BossTodayChip({super.key, required this.status});

  final BossTodayStatus status;

  @override
  Widget build(BuildContext context) {
    final st = bossStatusStyle(status, BossStrings.of(context));
    return BossStatusChip(label: st.label, color: st.color);
  }
}

/// 顶部白色标题栏，与现有老板版页面一致。
class BossTopBar extends StatelessWidget {
  const BossTopBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 70,
          margin: const EdgeInsets.only(top: 30),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          color: Colors.white,
          child: child,
        ),
        const Divider(height: 1, thickness: 1, color: AppColors.dividerNav),
      ],
    );
  }
}
