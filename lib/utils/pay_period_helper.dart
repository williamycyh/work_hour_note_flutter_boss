import '../models/work_record.dart';
import 'pay_period_config.dart';
import 'overtime_period_resolver.dart';

/// 统一的工资 / 出勤结算周期计算。
///
/// [PayPeriodType.monthly] 与改造前各页面的 cycle 算法一致；
/// 默认 type 为 monthly 时，老用户行为不变。
class PayPeriodHelper {
  PayPeriodHelper._();

  static DateTime dateOnly(DateTime d) =>
      DateTime(d.year, d.month, d.day);

  /// 包含 [ref] 的结算周期（start/end 与既有 monthly 逻辑一致，end 可能带时分秒）。
  static PayPeriodRange containing(PayPeriodConfig cfg, DateTime ref) {
    switch (cfg.type) {
      case PayPeriodType.monthly:
        return _monthlyRange(ref, cfg.monthlyStartDay);
      case PayPeriodType.weekly:
        return _weeklyRange(ref, cfg.weekStartWeekday);
      case PayPeriodType.biweekly:
        return _biweeklyRange(ref, cfg);
      case PayPeriodType.semiMonthly:
        return _semiMonthlyRange(ref);
    }
  }

  /// 相对 [ref] 偏移 [delta] 个周期后的参考日（用于翻页）。
  static DateTime shiftReference(
    PayPeriodConfig cfg,
    DateTime ref,
    int delta,
  ) {
    if (delta == 0) return ref;

    var probe = ref;
    final steps = delta.abs();
    final forward = delta > 0;

    for (var i = 0; i < steps; i++) {
      switch (cfg.type) {
        case PayPeriodType.monthly:
          probe = DateTime(probe.year, probe.month + (forward ? 1 : -1), probe.day);
          break;
        case PayPeriodType.weekly:
          probe = probe.add(Duration(days: forward ? 7 : -7));
          break;
        case PayPeriodType.biweekly:
          probe = probe.add(Duration(days: forward ? 14 : -14));
          break;
        case PayPeriodType.semiMonthly:
          final range = containing(cfg, probe);
          final start = dateOnly(range.start);
          if (forward) {
            if (start.day <= 15) {
              probe = DateTime(start.year, start.month, 16);
            } else {
              probe = DateTime(start.year, start.month + 1, 1);
            }
          } else {
            if (start.day <= 15) {
              probe = DateTime(start.year, start.month - 1, 16);
            } else {
              probe = DateTime(start.year, start.month, 1);
            }
          }
          break;
      }
    }
    return probe;
  }

  /// 上一完整结算周期。
  static PayPeriodRange previous(PayPeriodConfig cfg, DateTime ref) {
    return containing(cfg, shiftReference(cfg, ref, -1));
  }

  /// 津贴 / 扣项在 DB 中使用的 cycle_month 键（不改动表结构）。
  ///
  /// monthly：沿用 cycleEnd 的年月（YYYY-MM）；
  /// 其它类型：周期起始日（YYYY-MM-DD）。
  static String storageKey(PayPeriodConfig cfg, PayPeriodRange range) {
    switch (cfg.type) {
      case PayPeriodType.monthly:
        final end = range.end;
        return '${end.year}-${end.month.toString().padLeft(2, '0')}';
      case PayPeriodType.weekly:
      case PayPeriodType.biweekly:
      case PayPeriodType.semiMonthly:
        final s = dateOnly(range.start);
        return '${s.year}-${s.month.toString().padLeft(2, '0')}-${s.day.toString().padLeft(2, '0')}';
    }
  }

  /// 上一周期的 storageKey（用于「导入上一期配置」）。
  static String previousStorageKey(
    PayPeriodConfig cfg,
    PayPeriodRange current,
  ) {
    final prevRange = previous(cfg, current.end);
    return storageKey(cfg, prevRange);
  }

  static String formatRangeLabel(PayPeriodRange range) {
    String fmt(DateTime d) =>
        '${d.month.toString().padLeft(2, '0')}.${d.day.toString().padLeft(2, '0')}';
    return '${fmt(range.startDate)} - ${fmt(range.endDate)}';
  }

  /// 自定义查看区间标题（含年份，跨年时两端都带年）。
  static String formatCustomRangeLabel(DateTime start, DateTime end) {
    final s = dateOnly(start);
    final e = dateOnly(end);
    String fmt(DateTime d, {required bool withYear}) {
      if (withYear) {
        return '${d.year}.${d.month.toString().padLeft(2, '0')}.${d.day.toString().padLeft(2, '0')}';
      }
      return '${d.month.toString().padLeft(2, '0')}.${d.day.toString().padLeft(2, '0')}';
    }

    if (s.year == e.year) {
      return '${s.year}.${fmt(s, withYear: false)} - ${fmt(e, withYear: false)}';
    }
    return '${fmt(s, withYear: true)} - ${fmt(e, withYear: true)}';
  }

  /// 任意起止日构造临时查看区间（仅用于展示层过滤，不写入设置）。
  static PayPeriodRange customRange(DateTime start, DateTime end) {
    final s = dateOnly(start);
    final e = dateOnly(end);
    final normalizedStart = s.isBefore(e) ? s : e;
    final normalizedEnd = s.isBefore(e) ? e : s;
    return PayPeriodRange(
      start: normalizedStart,
      end: DateTime(
        normalizedEnd.year,
        normalizedEnd.month,
        normalizedEnd.day,
        23,
        59,
        59,
      ),
    );
  }

  static String formatRangeLabelHome(PayPeriodRange range) {
    return formatRangeLabel(range);
  }

  /// 与 [salaryRange] 配对的加班统计周期。
  static PayPeriodRange resolveOvertimeRange(
    Map<String, dynamic> salaryConfigMap,
    PayPeriodRange salaryRange,
  ) {
    return OvertimePeriodResolver.resolve(salaryConfigMap, salaryRange);
  }

  static PayPeriodRange overtimeRangeForSalaryRange({
    required PayPeriodConfig salaryConfig,
    required PayPeriodConfig overtimeConfig,
    required PayPeriodRange salaryRange,
  }) {
    if (salaryConfig.type == overtimeConfig.type &&
        salaryConfig.type == PayPeriodType.monthly &&
        salaryConfig.monthlyStartDay == overtimeConfig.monthlyStartDay) {
      return salaryRange;
    }
    final anchor = _overtimeAnchorForSalaryRange(salaryRange, overtimeConfig);
    return containing(overtimeConfig, anchor);
  }

  static DateTime _overtimeAnchorForSalaryRange(
    PayPeriodRange salaryRange,
    PayPeriodConfig overtimeConfig,
  ) {
    if (overtimeConfig.type != PayPeriodType.monthly) {
      return salaryRange.endDate;
    }
    final otStart = overtimeConfig.monthlyStartDay;
    final otEndDay = otStart > 1 ? otStart - 1 : 28;
    final end = salaryRange.endDate;
    final anchorDay = end.day <= otEndDay ? end.day : otEndDay;
    return DateTime(end.year, end.month, anchorDay);
  }

  static List<WorkRecord> filterRecords(
    List<WorkRecord> records,
    PayPeriodRange range,
  ) {
    final s = range.startDate;
    final e = range.endDate;
    return records.where((r) {
      final rd = dateOnly(r.date);
      return (rd.isAtSameMomentAs(s) || rd.isAfter(s)) &&
          (rd.isAtSameMomentAs(e) || rd.isBefore(e));
    }).toList();
  }

  static PayPeriodRange _monthlyRange(DateTime ref, int attendanceDay) {
    final day = attendanceDay.clamp(1, 28);
    late DateTime start;
    late DateTime end;

    if (ref.day >= day) {
      start = DateTime(ref.year, ref.month, day);
      end = DateTime(ref.year, ref.month + 1, day)
          .subtract(const Duration(seconds: 1));
    } else {
      start = DateTime(ref.year, ref.month - 1, day);
      end = DateTime(ref.year, ref.month, day)
          .subtract(const Duration(seconds: 1));
    }
    return PayPeriodRange(start: start, end: end);
  }

  static PayPeriodRange _weeklyRange(DateTime ref, int weekStartWeekday) {
    final start = _weekStart(ref, weekStartWeekday);
    final end = start.add(const Duration(days: 6));
    return PayPeriodRange(
      start: start,
      end: DateTime(end.year, end.month, end.day, 23, 59, 59),
    );
  }

  static PayPeriodRange _biweeklyRange(DateTime ref, PayPeriodConfig cfg) {
    final anchor = cfg.biweeklyAnchor;
    if (anchor == null) {
      return _monthlyRange(ref, cfg.monthlyStartDay);
    }

    final anchorDay = dateOnly(anchor);
    final refDay = dateOnly(ref);
    final days = refDay.difference(anchorDay).inDays;
    final periodIndex = days >= 0 ? days ~/ 14 : (days - 13) ~/ 14;
    final start = anchorDay.add(Duration(days: periodIndex * 14));
    final endDay = start.add(const Duration(days: 13));
    return PayPeriodRange(
      start: start,
      end: DateTime(endDay.year, endDay.month, endDay.day, 23, 59, 59),
    );
  }

  static PayPeriodRange _semiMonthlyRange(DateTime ref) {
    late DateTime start;
    late DateTime end;

    if (ref.day <= 15) {
      start = DateTime(ref.year, ref.month, 1);
      end = DateTime(ref.year, ref.month, 15, 23, 59, 59);
    } else {
      start = DateTime(ref.year, ref.month, 16);
      final lastDay = DateTime(ref.year, ref.month + 1, 0);
      end = DateTime(lastDay.year, lastDay.month, lastDay.day, 23, 59, 59);
    }
    return PayPeriodRange(start: start, end: end);
  }

  static DateTime _weekStart(DateTime ref, int weekStartWeekday) {
    final d = dateOnly(ref);
    var diff = (d.weekday - weekStartWeekday) % 7;
    if (diff < 0) diff += 7;
    return d.subtract(Duration(days: diff));
  }
}
