import '../../models/work_record.dart';
import '../../utils/work_day_type_constants.dart';
import '../../utils/work_system_constants.dart';
import '../overtime_overview_row.dart';
import 'tw_labels.dart';
import 'tw_overtime_rates.dart';

/// 单笔加班按时数拆到倍率档（或加发档），再汇总成总览行。
class TwOvertimeRateBreakdown {
  TwOvertimeRateBreakdown._();

  static List<OvertimeOverviewRow> buildRows({
    required List<WorkRecord> records,
    required int systemType,
    required TwOvertimeRates Function(WorkRecord record) ratesForRecord,
  }) {
    final buckets = <String, _RateBucket>{};

    for (final r in records) {
      if (r.isDeleted != 0) continue;
      if (r.leaveType != null && (r.leaveDuration ?? 0) > 0) continue;

      final otHours = (r.overtimeDuration ?? 0) / 60.0;
      final workHours = r.duration / 60.0;
      final otIncome = r.overtimeWage ?? 0.0;
      if (otHours <= 0 && otIncome <= 0) continue;

      final type = r.workDayType ?? WorkDayTypeConstants.normalDay;
      final rates = ratesForRecord(r);
      final isEmergency = r.isEmergency == 1;
      // 国定假日/例假日：时薪制 overtimeDuration 只存超 8h 部分，倍率拆分要用当日总工时。
      final hoursForSplit = _hoursForRateSplit(
        workDayType: type,
        overtimeHours: otHours,
        workHours: workHours,
      );
      var segments = _splitHours(
        workDayType: type,
        hours: hoursForSplit,
        rates: rates,
        isEmergency: isEmergency,
        systemType: systemType,
      );
      // 与「按日期类型」一致：0 小时但仍有加班费时也要显示（常见于国定假日加发）。
      if (segments.isEmpty && otIncome > 0) {
        segments = _zeroHourIncomeFallback(type, systemType);
      }
      if (segments.isEmpty) continue;

      final totalWeight =
          segments.fold<double>(0, (s, seg) => s + seg.hours * seg.weightRate);
      for (final seg in segments) {
        final incomeShare = totalWeight > 0
            ? otIncome * (seg.hours * seg.weightRate) / totalWeight
            : (segments.length == 1 ? otIncome : 0.0);
        if (seg.hours <= 0 && incomeShare <= 0) continue;
        buckets
            .putIfAbsent(seg.key, () => _RateBucket(seg.label, seg.sortOrder))
            .add(seg.hours, incomeShare);
      }
    }

    final rows = buckets.values.toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return [
      for (final b in rows)
        if (b.hours > 0 || b.income > 0)
          OvertimeOverviewRow(
            label: b.label,
            hours: b.hours,
            income: b.income,
          ),
    ];
  }

  /// 国定假日/例假日按总工时拆（含未满 8h 的加发）；其余用 overtimeDuration。
  static double _hoursForRateSplit({
    required int workDayType,
    required double overtimeHours,
    required double workHours,
  }) {
    if (workDayType == WorkDayTypeConstants.publicHoliday ||
        workDayType == WorkDayTypeConstants.mandatoryOff) {
      if (workHours > 0) return workHours;
    }
    return overtimeHours;
  }

  /// overtimeDuration/duration 都为 0，但仍有加班费时的兜底行。
  static List<_RateSegment> _zeroHourIncomeFallback(
    int workDayType,
    int systemType,
  ) {
    switch (workDayType) {
      case WorkDayTypeConstants.publicHoliday:
        if (systemType == WorkSystemConstants.hourlyWage) {
          return [
            _RateSegment(
              key: 'rate_1',
              label: TwLabels.rateBreakdownMultiplier(1.0),
              hours: 0,
              weightRate: 1.0,
              sortOrder: _rateSortOrder(1.0),
            ),
          ];
        }
        return [
          const _RateSegment(
            key: 'flat_holiday',
            label: TwLabels.rateBreakdownHolidayFlat,
            hours: 0,
            weightRate: 1.0,
            sortOrder: 10,
          ),
        ];
      case WorkDayTypeConstants.mandatoryOff:
        if (systemType == WorkSystemConstants.hourlyWage) {
          return [
            _RateSegment(
              key: 'rate_1',
              label: TwLabels.rateBreakdownMultiplier(1.0),
              hours: 0,
              weightRate: 1.0,
              sortOrder: _rateSortOrder(1.0),
            ),
          ];
        }
        return [
          const _RateSegment(
            key: 'flat_statutory',
            label: TwLabels.rateBreakdownStatutoryFlat,
            hours: 0,
            weightRate: 1.0,
            sortOrder: 20,
          ),
        ];
      default:
        return [
          _RateSegment(
            key: 'rate_other',
            label: TwLabels.rateBreakdownMultiplier(1.0),
            hours: 0,
            weightRate: 1.0,
            sortOrder: _rateSortOrder(1.0),
          ),
        ];
    }
  }

  /// 将一笔加班时数拆成若干档。
  ///
  /// [hours]：平日/休息日为加班时长；国定假日/例假日为当日工作总时数。
  static List<_RateSegment> _splitHours({
    required int workDayType,
    required double hours,
    required TwOvertimeRates rates,
    required bool isEmergency,
    required int systemType,
  }) {
    if (hours <= 0) return const [];

    switch (workDayType) {
      case WorkDayTypeConstants.normalDay:
        if (isEmergency) {
          return [
            _rateSeg(rates.emergencyWeekdayOt, hours),
          ];
        }
        return _splitFirst2ThenRest(
          hours,
          first2: rates.weekdayOtFirst2,
          after2: rates.weekdayOtAfter2,
        );

      case WorkDayTypeConstants.scheduledOff:
        return _splitRestDay(hours, rates);

      case WorkDayTypeConstants.publicHoliday:
        return _splitHolidayOrStatutory(
          hours: hours,
          isEmergency: isEmergency,
          systemType: systemType,
          flatLabel: TwLabels.rateBreakdownHolidayFlat,
          flatKey: 'flat_holiday',
          flatSort: 10,
          first2: rates.holidayOtFirst2,
          after2: rates.holidayOtAfter2,
          emergencyAfter8: rates.emergencyHolidayOtAfter8,
        );

      case WorkDayTypeConstants.mandatoryOff:
        final afterRate = systemType == WorkSystemConstants.hourlyWage
            ? rates.hourlyStatutoryOt
            : rates.statutoryOtFirst2;
        final after2Rate = systemType == WorkSystemConstants.hourlyWage
            ? rates.hourlyStatutoryOt
            : rates.statutoryOtAfter2;
        return _splitHolidayOrStatutory(
          hours: hours,
          isEmergency: isEmergency,
          systemType: systemType,
          flatLabel: TwLabels.rateBreakdownStatutoryFlat,
          flatKey: 'flat_statutory',
          flatSort: 20,
          first2: afterRate,
          after2: after2Rate,
          emergencyAfter8: rates.emergencyStatutoryOtAfter8,
        );

      default:
        return const [];
    }
  }

  static List<_RateSegment> _splitRestDay(double hours, TwOvertimeRates rates) {
    final segs = <_RateSegment>[];
    var remain = hours;
    final h1 = remain > 2 ? 2.0 : remain;
    if (h1 > 0) {
      segs.add(_rateSeg(rates.restDayOtFirst2, h1));
      remain -= h1;
    }
    final h2 = remain > 6 ? 6.0 : remain;
    if (h2 > 0) {
      segs.add(_rateSeg(rates.restDayOt3to8, h2));
      remain -= h2;
    }
    if (remain > 0) {
      segs.add(_rateSeg(rates.restDayOtAfter8, remain));
    }
    return segs;
  }

  static List<_RateSegment> _splitHolidayOrStatutory({
    required double hours,
    required bool isEmergency,
    required int systemType,
    required String flatLabel,
    required String flatKey,
    required int flatSort,
    required double first2,
    required double after2,
    required double emergencyAfter8,
  }) {
    final within8 = hours > 8.0 ? 8.0 : hours;
    final after8 = hours > 8.0 ? hours - 8.0 : 0.0;
    final segs = <_RateSegment>[];

    if (within8 > 0) {
      // 月薪：前 8h 为加发一日工资；时薪：按实际时数以 1 倍计入加班费。
      if (systemType == WorkSystemConstants.hourlyWage) {
        segs.add(_RateSegment(
          key: 'rate_1',
          label: TwLabels.rateBreakdownMultiplier(1.0),
          hours: within8,
          weightRate: 1.0,
          sortOrder: _rateSortOrder(1.0),
        ));
      } else {
        segs.add(_RateSegment(
          key: flatKey,
          label: flatLabel,
          hours: within8,
          weightRate: 1.0,
          sortOrder: flatSort,
        ));
      }
    }

    if (after8 > 0) {
      if (isEmergency) {
        segs.add(_rateSeg(emergencyAfter8, after8));
      } else {
        segs.addAll(_splitFirst2ThenRest(
          after8,
          first2: first2,
          after2: after2,
        ));
      }
    }
    return segs;
  }

  static List<_RateSegment> _splitFirst2ThenRest(
    double hours, {
    required double first2,
    required double after2,
  }) {
    if (hours <= 2.0) return [_rateSeg(first2, hours)];
    return [
      _rateSeg(first2, 2.0),
      _rateSeg(after2, hours - 2.0),
    ];
  }

  static _RateSegment _rateSeg(double rate, double hours) => _RateSegment(
        key: 'rate_${TwOvertimeRates.displayToken(rate)}',
        label: TwLabels.rateBreakdownMultiplier(rate),
        hours: hours,
        weightRate: rate,
        sortOrder: _rateSortOrder(rate),
      );

  static int _rateSortOrder(double rate) {
    // 倍率档排在加发档之后；同档按倍率大小。
    return 100 + (rate * 100).round();
  }
}

class _RateSegment {
  final String key;
  final String label;
  final double hours;
  final double weightRate;
  final int sortOrder;

  const _RateSegment({
    required this.key,
    required this.label,
    required this.hours,
    required this.weightRate,
    required this.sortOrder,
  });
}

class _RateBucket {
  final String label;
  final int sortOrder;
  double hours = 0;
  double income = 0;

  _RateBucket(this.label, this.sortOrder);

  void add(double h, double i) {
    hours += h;
    income += i;
  }
}
