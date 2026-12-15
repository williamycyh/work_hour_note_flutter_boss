import '../../utils/work_day_type_constants.dart';
import '../night_premium_config.dart';
import '../region_factory.dart';
import 'th_labels.dart';
import 'th_overtime_rates.dart';

/// 泰国时薪制。
///
/// 先算「当天加班时数」，再套倍率：
/// - 平日：加班 = max(0, 总工时 − 应上班)；加班 × 1.5
/// - 休息日/法定假日：全部工时都是加班；
///   ≤ 应上班 → 2.0，超出 → 3.0
///
/// 分档用的「应上班」是公司正常日工时（如 8）。休息日排班应上班常为 0，
/// 此时分档仍用标准日工时，不能拿 0 当分界。
class HourlyWageCalTH {
  static const _defaultTierHours = 8.0;

  static String _formatMoney(double amount) =>
      RegionFactory.current.formatMoney(amount);

  static String _formatHours(double hours) {
    final totalMinutes = (hours * 60).round();
    final h = totalMinutes ~/ 60;
    final m = totalMinutes % 60;
    if (m == 0) return '$h';
    if (m == 30) return '$h.5';
    return '$totalMinutes/60';
  }

  static String _tok(double rate) => ThOvertimeRates.formulaToken(rate);

  /// 休息日/假日分档门槛：有效应上班；≤0 时回退标准日工时。
  static double tierHours(double requiredHours) =>
      requiredHours > 0 ? requiredHours : _defaultTierHours;

  static Map<String, dynamic> calculateHourlyWageAndOvertime({
    required int workDayType,
    required double totalHours,
    required double agreedHourlyWage,
    double? overtimeBaseHourlyWage,
    double normalHours = 8.0,
    double lateNightHours = 0.0,
    ThOvertimeRates rates = ThOvertimeRates.legalDefaults,
  }) {
    workDayType = ThLabels.normalizeWorkDayType(workDayType);
    final baseWage = overtimeBaseHourlyWage ?? agreedHourlyWage;
    double normalWage = 0.0;
    double overtimeWage = 0.0;
    String normalWageFormula = '';
    String overtimeWageFormula = '';

    switch (workDayType) {
      case WorkDayTypeConstants.normalDay:
        // 平日：加班时数 = 总工时 − 应上班
        final required = normalHours > 0 ? normalHours : _defaultTierHours;
        final normalWorkHours =
            totalHours > required ? required : totalHours;
        normalWage = agreedHourlyWage * normalWorkHours;
        normalWageFormula =
            '${_formatMoney(agreedHourlyWage)} × ${_formatHours(normalWorkHours)}';

        final overtimeHours =
            totalHours > required ? totalHours - required : 0.0;
        if (overtimeHours > 0) {
          overtimeWage = baseWage * rates.weekdayOt * overtimeHours;
          overtimeWageFormula =
              '${_formatMoney(baseWage)} × ${_tok(rates.weekdayOt)} × ${_formatHours(overtimeHours)}';
        }
        break;

      case WorkDayTypeConstants.scheduledOff:
      case WorkDayTypeConstants.publicHoliday:
        // 休息日/假日：全部是加班时数，按应上班分 2.0 / 3.0
        final withinRate = workDayType == WorkDayTypeConstants.scheduledOff
            ? rates.hourlyRestWithin8
            : rates.hourlyHolidayWithin8;
        final afterRate = workDayType == WorkDayTypeConstants.scheduledOff
            ? rates.hourlyRestAfter8
            : rates.hourlyHolidayAfter8;
        overtimeWageFormula = _payTieredOvertimeHours(
          overtimeHours: totalHours,
          baseWage: baseWage,
          requiredHours: normalHours,
          withinRate: withinRate,
          afterRate: afterRate,
          outWage: (w) => overtimeWage = w,
        );
        break;
    }

    final roundedNormal = double.parse(normalWage.toStringAsFixed(2));
    final roundedOvertime = double.parse(overtimeWage.toStringAsFixed(2));
    final base = <String, dynamic>{
      'normalWage': roundedNormal,
      'overtimeWage': roundedOvertime,
      'totalWage':
          double.parse((roundedNormal + roundedOvertime).toStringAsFixed(2)),
      'normalWageFormula': normalWageFormula,
      'overtimeWageFormula': overtimeWageFormula,
      'lateNightWage': 0.0,
    };
    return NightPremiumConfig.mergeIntoWageResult(
      base: base,
      hourlyBase: baseWage,
      lateNightHours: lateNightHours,
      config: rates.night,
      formatMoney: _formatMoney,
      formatHours: _formatHours,
      formatRate: _tok,
      fractionDigits:
          RegionFactory.current.moneyFormatPolicy.valueFractionDigits,
    );
  }

  /// [overtimeHours] 已是当天加班时数（休息日/假日 = 全部工时）。
  static String _payTieredOvertimeHours({
    required double overtimeHours,
    required double baseWage,
    required double requiredHours,
    required double withinRate,
    required double afterRate,
    required void Function(double wage) outWage,
  }) {
    final threshold = tierHours(requiredHours);
    final within =
        overtimeHours > threshold ? threshold : overtimeHours;
    final after =
        overtimeHours > threshold ? overtimeHours - threshold : 0.0;
    var wage = 0.0;
    final parts = <String>[];
    if (within > 0) {
      wage += baseWage * withinRate * within;
      parts.add(
        '${_formatMoney(baseWage)} × ${_tok(withinRate)} × ${_formatHours(within)}',
      );
    }
    if (after > 0) {
      wage += baseWage * afterRate * after;
      parts.add(
        '${_formatMoney(baseWage)} × ${_tok(afterRate)} × ${_formatHours(after)}',
      );
    }
    outWage(wage);
    return parts.join(' + ');
  }
}
