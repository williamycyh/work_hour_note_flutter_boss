import '../../utils/work_day_type_constants.dart';
import '../region_factory.dart';
import 'tw_overtime_rates.dart';

/// 台湾地区时薪制工资和加班费计算类
///
/// 倍率来自 [TwOvertimeRates]；未自定义时与历史硬编码位级一致。
class HourlyWageCalTW {
  /// 公式里的时薪：保留输入精度（270.83），不要按展示规则收成整数。
  static String _formatMoney(double amount) {
    final region = RegionFactory.current;
    return '${region.currencySymbol}${region.formatMoneyForInput(amount)}';
  }

  static String _formatHoursAsMinutes(double hours) {
    final totalMinutes = (hours * 60).round();
    final h = totalMinutes ~/ 60;
    final m = totalMinutes % 60;

    if (m == 0) {
      return '$h';
    } else if (m == 30) {
      return '${h}.5';
    }

    return '$totalMinutes/60';
  }

  static String _tok(double rate) => TwOvertimeRates.formulaToken(rate);

  static double _apply(double base, double rate) =>
      TwOvertimeRates.apply(base, rate);

  static Map<String, dynamic> calculateHourlyWageAndOvertime({
    required int workDayType,
    required double totalHours,
    required double agreedHourlyWage,
    double? overtimeBaseHourlyWage,
    String currencySymbol = 'NT\$',
    double normalHours = 8.0,
    TwOvertimeRates rates = TwOvertimeRates.legalDefaults,
  }) {
    final baseWage = overtimeBaseHourlyWage ?? agreedHourlyWage;
    double normalWage = 0.0;
    double overtimeWage = 0.0;
    String normalWageFormula = '';
    String overtimeWageFormula = '';

    switch (workDayType) {
      case WorkDayTypeConstants.normalDay:
        final normalWorkHours =
            totalHours > normalHours ? normalHours : totalHours;
        normalWage = agreedHourlyWage * normalWorkHours;
        normalWageFormula =
            '${_formatMoney(agreedHourlyWage)} × ${_formatHoursAsMinutes(normalWorkHours)}';

        final overtimeHours =
            totalHours > normalHours ? totalHours - normalHours : 0.0;
        if (overtimeHours > 0) {
          overtimeWage =
              _calculateWeekdayOvertime(overtimeHours, baseWage, rates);
          overtimeWageFormula =
              _getWeekdayOvertimeFormula(overtimeHours, baseWage, rates);
        } else {
          overtimeWageFormula = '';
        }
        break;

      case WorkDayTypeConstants.scheduledOff:
        normalWage = 0.0;
        normalWageFormula = '';

        overtimeWage = _calculateRestDayOvertime(totalHours, baseWage, rates);
        overtimeWageFormula =
            _getRestDayOvertimeFormula(totalHours, baseWage, rates);
        break;

      case WorkDayTypeConstants.publicHoliday:
        final within8 = totalHours > 8.0 ? 8.0 : totalHours;
        normalWage = agreedHourlyWage * within8;
        normalWageFormula =
            '${_formatMoney(agreedHourlyWage)} × ${_formatHoursAsMinutes(within8)}';

        final normalOvertimeWage = baseWage * within8;
        final overtimeHours = totalHours > 8.0 ? totalHours - 8.0 : 0.0;
        if (overtimeHours > 0) {
          if (overtimeHours <= 2.0) {
            overtimeWage = normalOvertimeWage +
                _apply(baseWage, rates.holidayOtFirst2) * overtimeHours;
            overtimeWageFormula =
                '${_formatMoney(baseWage)} × ${_formatHoursAsMinutes(within8)} + ${_formatMoney(baseWage)} × ${_tok(rates.holidayOtFirst2)} × ${_formatHoursAsMinutes(overtimeHours)}';
          } else {
            final hours9to10 = 2.0;
            final hours11to12 = overtimeHours - 2.0;
            overtimeWage = normalOvertimeWage +
                _apply(baseWage, rates.holidayOtFirst2) * hours9to10 +
                _apply(baseWage, rates.holidayOtAfter2) * hours11to12;
            overtimeWageFormula =
                '${_formatMoney(baseWage)} × ${_formatHoursAsMinutes(within8)} + ${_formatMoney(baseWage)} × ${_tok(rates.holidayOtFirst2)} × ${_formatHoursAsMinutes(hours9to10)} + ${_formatMoney(baseWage)} × ${_tok(rates.holidayOtAfter2)} × ${_formatHoursAsMinutes(hours11to12)}';
          }
        } else {
          overtimeWage = normalOvertimeWage;
          overtimeWageFormula =
              '${_formatMoney(baseWage)} × ${_formatHoursAsMinutes(within8)}';
        }
        break;

      case WorkDayTypeConstants.mandatoryOff:
        final within8 = totalHours > 8.0 ? 8.0 : totalHours;
        normalWage = agreedHourlyWage * within8;
        normalWageFormula =
            '${_formatMoney(agreedHourlyWage)} × ${_formatHoursAsMinutes(within8)}';

        final normalOvertimeWage = baseWage * within8;
        final overtimeHours = totalHours > 8.0 ? totalHours - 8.0 : 0.0;
        if (overtimeHours > 0) {
          if (overtimeHours <= 2.0) {
            overtimeWage = normalOvertimeWage +
                _apply(baseWage, rates.hourlyStatutoryOt) * overtimeHours;
            overtimeWageFormula =
                '${_formatMoney(baseWage)} × ${_formatHoursAsMinutes(within8)} + ${_formatMoney(baseWage)} × ${_tok(rates.hourlyStatutoryOt)} × ${_formatHoursAsMinutes(overtimeHours)}';
          } else {
            final hours9to10 = 2.0;
            final hours11to12 = overtimeHours - 2.0;
            overtimeWage = normalOvertimeWage +
                _apply(baseWage, rates.hourlyStatutoryOt) * hours9to10 +
                _apply(baseWage, rates.hourlyStatutoryOt) * hours11to12;
            overtimeWageFormula =
                '${_formatMoney(baseWage)} × ${_formatHoursAsMinutes(within8)} + ${_formatMoney(baseWage)} × ${_tok(rates.hourlyStatutoryOt)} × ${_formatHoursAsMinutes(hours9to10)} + ${_formatMoney(baseWage)} × ${_tok(rates.hourlyStatutoryOt)} × ${_formatHoursAsMinutes(hours11to12)}';
          }
        } else {
          overtimeWage = normalOvertimeWage;
          overtimeWageFormula =
              '${_formatMoney(baseWage)} × ${_formatHoursAsMinutes(within8)}';
        }
        break;

      default:
        final within8 = totalHours > 8.0 ? 8.0 : totalHours;
        normalWage = agreedHourlyWage * within8;
        normalWageFormula =
            '${_formatMoney(agreedHourlyWage)} × ${_formatHoursAsMinutes(within8)}';
        overtimeWageFormula = '';
    }

    final roundedNormal = double.parse(normalWage.toStringAsFixed(2));
    final roundedOvertime = double.parse(overtimeWage.toStringAsFixed(2));

    return {
      'normalWage': roundedNormal,
      'overtimeWage': roundedOvertime,
      'totalWage':
          double.parse((roundedNormal + roundedOvertime).toStringAsFixed(2)),
      'normalWageFormula': normalWageFormula,
      'overtimeWageFormula': overtimeWageFormula,
    };
  }

  static double _calculateWeekdayOvertime(
      double overtimeHours, double baseWage, TwOvertimeRates rates) {
    if (overtimeHours <= 2.0) {
      return _apply(baseWage, rates.weekdayOtFirst2) * overtimeHours;
    }
    return _apply(baseWage, rates.weekdayOtFirst2) * 2.0 +
        _apply(baseWage, rates.weekdayOtAfter2) * (overtimeHours - 2.0);
  }

  static double _calculateRestDayOvertime(
      double overtimeHours, double baseWage, TwOvertimeRates rates) {
    if (overtimeHours <= 2.0) {
      return _apply(baseWage, rates.restDayOtFirst2) * overtimeHours;
    }
    if (overtimeHours <= 8.0) {
      return _apply(baseWage, rates.restDayOtFirst2) * 2.0 +
          _apply(baseWage, rates.restDayOt3to8) * (overtimeHours - 2.0);
    }
    if (overtimeHours <= 10.0) {
      return _apply(baseWage, rates.restDayOtFirst2) * 2.0 +
          _apply(baseWage, rates.restDayOt3to8) * 6.0 +
          _apply(baseWage, rates.restDayOtAfter8) * (overtimeHours - 8.0);
    }
    return _apply(baseWage, rates.restDayOtFirst2) * 2.0 +
        _apply(baseWage, rates.restDayOt3to8) * 6.0 +
        _apply(baseWage, rates.restDayOtAfter8) * 2.0 +
        _apply(baseWage, rates.restDayOtAfter8) * (overtimeHours - 10.0);
  }

  static String _getWeekdayOvertimeFormula(
      double overtimeHours, double baseWage, TwOvertimeRates rates) {
    final r1 = _tok(rates.weekdayOtFirst2);
    final r2 = _tok(rates.weekdayOtAfter2);
    if (overtimeHours <= 2.0) {
      return '${_formatMoney(baseWage)} × $r1 × ${_formatHoursAsMinutes(overtimeHours)}';
    }
    final hoursAfter2 = overtimeHours - 2.0;
    return '${_formatMoney(baseWage)} × $r1 × ${_formatHoursAsMinutes(2.0)} + ${_formatMoney(baseWage)} × $r2 × ${_formatHoursAsMinutes(hoursAfter2)}';
  }

  static String _getRestDayOvertimeFormula(
      double overtimeHours, double baseWage, TwOvertimeRates rates) {
    final r1 = _tok(rates.restDayOtFirst2);
    final r2 = _tok(rates.restDayOt3to8);
    final r3 = _tok(rates.restDayOtAfter8);
    if (overtimeHours <= 2.0) {
      return '${_formatMoney(baseWage)} × $r1 × ${_formatHoursAsMinutes(overtimeHours)}';
    }
    if (overtimeHours <= 8.0) {
      final hours3to8 = overtimeHours - 2.0;
      return '${_formatMoney(baseWage)} × $r1 × ${_formatHoursAsMinutes(2.0)} + ${_formatMoney(baseWage)} × $r2 × ${_formatHoursAsMinutes(hours3to8)}';
    }
    if (overtimeHours <= 10.0) {
      final hours9to10 = overtimeHours - 8.0;
      return '${_formatMoney(baseWage)} × $r1 × ${_formatHoursAsMinutes(2.0)} + ${_formatMoney(baseWage)} × $r2 × ${_formatHoursAsMinutes(6.0)} + ${_formatMoney(baseWage)} × $r3 × ${_formatHoursAsMinutes(hours9to10)}';
    }
    final hours11to12 = overtimeHours - 10.0;
    return '${_formatMoney(baseWage)} × $r1 × ${_formatHoursAsMinutes(2.0)} + ${_formatMoney(baseWage)} × $r2 × ${_formatHoursAsMinutes(6.0)} + ${_formatMoney(baseWage)} × $r3 × ${_formatHoursAsMinutes(2.0)} + ${_formatMoney(baseWage)} × $r3 × ${_formatHoursAsMinutes(hours11to12)}';
  }
}
