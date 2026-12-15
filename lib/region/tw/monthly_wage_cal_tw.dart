import '../../utils/work_day_type_constants.dart';
import '../region_factory.dart';
import 'tw_overtime_rates.dart';

/// 台湾地区月薪制工资和加班费计算类
///
/// 根据台湾劳动法规定，计算月薪制在不同工作日类型下的工资和加班费。
/// 倍率来自 [TwOvertimeRates]；未自定义时与历史硬编码（4/3、5/3、8/3、2）位级一致。
class MonthlyWageCalTW {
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

  /// 公式里的时薪：保留输入精度（270.83），不要按展示规则收成整数。
  static String _formatSalary(double salary) {
    final region = RegionFactory.current;
    return '${region.currencySymbol}${region.formatMoneyForInput(salary)}';
  }

  static String _tok(double rate) => TwOvertimeRates.formulaToken(rate);

  static double _apply(double base, double rate) =>
      TwOvertimeRates.apply(base, rate);

  /// 计算月薪制工资和加班费
  static Map<String, dynamic> calculateMonthlyWageAndOvertime({
    required int workDayType,
    required double totalHours,
    required double hourlySalary,
    double normalHours = 8.0,
    TwOvertimeRates rates = TwOvertimeRates.legalDefaults,
  }) {
    double normalWage = 0.0;
    double overtimeWage = 0.0;
    String normalWageFormula = '';
    String overtimeWageFormula = '';
    bool hasCompensatoryLeave = false;

    switch (workDayType) {
      case WorkDayTypeConstants.normalDay:
        normalWage = 0.0;
        normalWageFormula = '';

        final overtimeHours =
            totalHours > normalHours ? totalHours - normalHours : 0.0;
        if (overtimeHours > 0) {
          overtimeWage =
              _calculateWeekdayOvertime(overtimeHours, hourlySalary, rates);
          overtimeWageFormula =
              _getWeekdayOvertimeFormula(overtimeHours, hourlySalary, rates);
        } else {
          overtimeWageFormula = '';
        }
        break;

      case WorkDayTypeConstants.scheduledOff:
        normalWage = 0.0;
        normalWageFormula = '';

        final within8 = totalHours > 8.0 ? 8.0 : totalHours;
        double normalHoursOvertimeWage = 0.0;
        String normalHoursOvertimeFormula = '';

        if (within8 > 0) {
          if (within8 <= 2.0) {
            normalHoursOvertimeWage =
                _apply(hourlySalary, rates.restDayOtFirst2) * within8;
            final formattedSalary = _formatSalary(hourlySalary);
            normalHoursOvertimeFormula =
                '$formattedSalary × ${_tok(rates.restDayOtFirst2)} × $within8';
          } else {
            final hours1to2 = 2.0;
            final hours3to8 = within8 - 2.0;
            normalHoursOvertimeWage =
                _apply(hourlySalary, rates.restDayOtFirst2) * hours1to2 +
                    _apply(hourlySalary, rates.restDayOt3to8) * hours3to8;
            final formattedSalary = _formatSalary(hourlySalary);
            normalHoursOvertimeFormula =
                '$formattedSalary × ${_tok(rates.restDayOtFirst2)} × $hours1to2 + $formattedSalary × ${_tok(rates.restDayOt3to8)} × $hours3to8';
          }
        }

        final overtimeHours = totalHours > 8.0 ? totalHours - 8.0 : 0.0;
        double overtimeHoursWage = 0.0;
        String overtimeHoursFormula = '';

        if (overtimeHours > 0) {
          overtimeHoursWage =
              _calculateRestDayOvertime(overtimeHours, hourlySalary, rates);
          overtimeHoursFormula =
              _getRestDayOvertimeFormula(overtimeHours, hourlySalary, rates);
        }

        overtimeWage = normalHoursOvertimeWage + overtimeHoursWage;
        if (normalHoursOvertimeFormula.isNotEmpty &&
            overtimeHoursFormula.isNotEmpty) {
          overtimeWageFormula =
              '$normalHoursOvertimeFormula + $overtimeHoursFormula';
        } else if (normalHoursOvertimeFormula.isNotEmpty) {
          overtimeWageFormula = normalHoursOvertimeFormula;
        } else if (overtimeHoursFormula.isNotEmpty) {
          overtimeWageFormula = overtimeHoursFormula;
        } else {
          overtimeWageFormula = '';
        }
        break;

      case WorkDayTypeConstants.publicHoliday:
        normalWage = 0.0;
        normalWageFormula = '';

        double normalHoursOvertimeWage = 0.0;
        String normalHoursOvertimeFormula = '';

        if (totalHours > 0) {
          normalHoursOvertimeWage = hourlySalary * 8.0;
          final formattedSalary = _formatSalary(hourlySalary);
          normalHoursOvertimeFormula = '8 × $formattedSalary';
        }

        final overtimeHours = totalHours > 8.0 ? totalHours - 8.0 : 0.0;
        double overtimeHoursWage = 0.0;
        String overtimeHoursFormula = '';

        if (overtimeHours > 0) {
          overtimeHoursWage =
              _calculateHolidayOvertime(overtimeHours, hourlySalary, rates);
          overtimeHoursFormula =
              _getHolidayOvertimeFormula(overtimeHours, hourlySalary, rates);
        }

        overtimeWage = normalHoursOvertimeWage + overtimeHoursWage;
        if (normalHoursOvertimeFormula.isNotEmpty &&
            overtimeHoursFormula.isNotEmpty) {
          overtimeWageFormula =
              '$normalHoursOvertimeFormula + $overtimeHoursFormula';
        } else if (normalHoursOvertimeFormula.isNotEmpty) {
          overtimeWageFormula = normalHoursOvertimeFormula;
        } else if (overtimeHoursFormula.isNotEmpty) {
          overtimeWageFormula = overtimeHoursFormula;
        } else {
          overtimeWageFormula = '';
        }
        break;

      case WorkDayTypeConstants.mandatoryOff:
        normalWage = 0.0;
        normalWageFormula = '';
        hasCompensatoryLeave = true;

        double normalHoursOvertimeWage = 0.0;
        String normalHoursOvertimeFormula = '';

        if (totalHours > 0) {
          normalHoursOvertimeWage = hourlySalary * 8.0;
          final formattedSalary = _formatSalary(hourlySalary);
          normalHoursOvertimeFormula = '8 × $formattedSalary';
        }

        final overtimeHours = totalHours > 8.0 ? totalHours - 8.0 : 0.0;
        double overtimeHoursWage = 0.0;
        String overtimeHoursFormula = '';

        if (overtimeHours > 0) {
          overtimeHoursWage =
              _calculateStatutoryOvertime(overtimeHours, hourlySalary, rates);
          overtimeHoursFormula =
              _getStatutoryOvertimeFormula(overtimeHours, hourlySalary, rates);
        }

        overtimeWage = normalHoursOvertimeWage + overtimeHoursWage;
        if (normalHoursOvertimeFormula.isNotEmpty &&
            overtimeHoursFormula.isNotEmpty) {
          overtimeWageFormula =
              '$normalHoursOvertimeFormula + $overtimeHoursFormula';
        } else if (normalHoursOvertimeFormula.isNotEmpty) {
          overtimeWageFormula = normalHoursOvertimeFormula;
        } else if (overtimeHoursFormula.isNotEmpty) {
          overtimeWageFormula = overtimeHoursFormula;
        } else {
          overtimeWageFormula = '';
        }
        break;

      default:
        normalWage = 0.0;
        normalWageFormula = '';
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
      'hasCompensatoryLeave': hasCompensatoryLeave,
    };
  }

  static Map<String, dynamic> calculateMonthlyThresholdOvertime({
    required double overtimeHours,
    required double hourlySalary,
    TwOvertimeRates rates = TwOvertimeRates.legalDefaults,
  }) {
    if (overtimeHours <= 0 || hourlySalary <= 0) {
      return {
        'overtimeWage': 0.0,
        'overtimeWageFormula': '',
      };
    }

    final overtimeWage =
        _calculateWeekdayOvertime(overtimeHours, hourlySalary, rates);
    final overtimeWageFormula =
        _getWeekdayOvertimeFormula(overtimeHours, hourlySalary, rates);

    return {
      'overtimeWage': double.parse(overtimeWage.toStringAsFixed(2)),
      'overtimeWageFormula': overtimeWageFormula,
    };
  }

  static double _calculateWeekdayOvertime(
      double overtimeHours, double hourlySalary, TwOvertimeRates rates) {
    if (overtimeHours <= 2.0) {
      return _apply(hourlySalary, rates.weekdayOtFirst2) * overtimeHours;
    }
    return _apply(hourlySalary, rates.weekdayOtFirst2) * 2.0 +
        _apply(hourlySalary, rates.weekdayOtAfter2) * (overtimeHours - 2.0);
  }

  static double _calculateHolidayOvertime(
      double overtimeHours, double hourlySalary, TwOvertimeRates rates) {
    if (overtimeHours <= 2.0) {
      return _apply(hourlySalary, rates.holidayOtFirst2) * overtimeHours;
    }
    return _apply(hourlySalary, rates.holidayOtFirst2) * 2.0 +
        _apply(hourlySalary, rates.holidayOtAfter2) * (overtimeHours - 2.0);
  }

  static double _calculateStatutoryOvertime(
      double overtimeHours, double hourlySalary, TwOvertimeRates rates) {
    if (overtimeHours <= 2.0) {
      return _apply(hourlySalary, rates.statutoryOtFirst2) * overtimeHours;
    }
    return _apply(hourlySalary, rates.statutoryOtFirst2) * 2.0 +
        _apply(hourlySalary, rates.statutoryOtAfter2) * (overtimeHours - 2.0);
  }

  static double _calculateRestDayOvertime(
      double overtimeHours, double hourlySalary, TwOvertimeRates rates) {
    return _apply(hourlySalary, rates.restDayOtAfter8) * overtimeHours;
  }

  static String _getWeekdayOvertimeFormula(
      double overtimeHours, double hourlySalary, TwOvertimeRates rates) {
    final formattedSalary = _formatSalary(hourlySalary);
    final r1 = _tok(rates.weekdayOtFirst2);
    final r2 = _tok(rates.weekdayOtAfter2);
    if (overtimeHours <= 2.0) {
      return '$formattedSalary × $r1 × ${_formatHoursAsMinutes(overtimeHours)}';
    }
    final hours11to12 = overtimeHours - 2.0;
    return '$formattedSalary × $r1 × ${_formatHoursAsMinutes(2.0)}'
        ' + $formattedSalary × $r2 × ${_formatHoursAsMinutes(hours11to12)}';
  }

  static String _getHolidayOvertimeFormula(
      double overtimeHours, double hourlySalary, TwOvertimeRates rates) {
    final formattedSalary = _formatSalary(hourlySalary);
    final r1 = _tok(rates.holidayOtFirst2);
    final r2 = _tok(rates.holidayOtAfter2);
    if (overtimeHours <= 2.0) {
      return '$formattedSalary × $r1 × ${_formatHoursAsMinutes(overtimeHours)}';
    }
    final hours11to12 = overtimeHours - 2.0;
    return '$formattedSalary × $r1 × ${_formatHoursAsMinutes(2.0)}'
        ' + $formattedSalary × $r2 × ${_formatHoursAsMinutes(hours11to12)}';
  }

  static String _getStatutoryOvertimeFormula(
      double overtimeHours, double hourlySalary, TwOvertimeRates rates) {
    final formattedSalary = _formatSalary(hourlySalary);
    final r1 = _tok(rates.statutoryOtFirst2);
    final r2 = _tok(rates.statutoryOtAfter2);
    if (overtimeHours <= 2.0) {
      return '$formattedSalary × $r1 × ${_formatHoursAsMinutes(overtimeHours)}';
    }
    final hours11to12 = overtimeHours - 2.0;
    return '$formattedSalary × $r1 × ${_formatHoursAsMinutes(2.0)}'
        ' + $formattedSalary × $r2 × ${_formatHoursAsMinutes(hours11to12)}';
  }

  static String _getRestDayOvertimeFormula(
      double overtimeHours, double hourlySalary, TwOvertimeRates rates) {
    final formattedSalary = _formatSalary(hourlySalary);
    return '$formattedSalary × ${_tok(rates.restDayOtAfter8)} × ${_formatHoursAsMinutes(overtimeHours)}';
  }

  /// 计算因天災、事變或突發事件出勤的加班费
  static Map<String, dynamic> calculateEmergencyAttendanceOvertime({
    required int workDayType,
    required double totalHours,
    required double hourlySalary,
    double normalHours = 8.0,
    TwOvertimeRates rates = TwOvertimeRates.legalDefaults,
  }) {
    double normalWage = 0.0;
    double overtimeWage = 0.0;
    String normalWageFormula = '';
    String overtimeWageFormula = '';
    final formattedSalary = _formatSalary(hourlySalary);

    switch (workDayType) {
      case WorkDayTypeConstants.normalDay:
        final overtimeHours =
            totalHours > normalHours ? totalHours - normalHours : 0.0;
        if (overtimeHours > 0) {
          overtimeWage =
              _apply(hourlySalary, rates.emergencyWeekdayOt) * overtimeHours;
          overtimeWageFormula =
              '$formattedSalary × ${_formatHoursAsMinutes(overtimeHours)} × ${_tok(rates.emergencyWeekdayOt)}';
        } else {
          overtimeWageFormula = '';
        }
        break;

      case WorkDayTypeConstants.scheduledOff:
        final within8 = totalHours > 8.0 ? 8.0 : totalHours;
        double normalHoursWage = 0.0;
        String normalHoursFormula = '';

        if (within8 > 0) {
          if (within8 <= 2.0) {
            normalHoursWage =
                _apply(hourlySalary, rates.restDayOtFirst2) * within8;
            normalHoursFormula =
                '$formattedSalary × ${_tok(rates.restDayOtFirst2)} × $within8';
          } else {
            final hours1to2 = 2.0;
            final hours3to8 = within8 - 2.0;
            normalHoursWage =
                _apply(hourlySalary, rates.restDayOtFirst2) * hours1to2 +
                    _apply(hourlySalary, rates.restDayOt3to8) * hours3to8;
            normalHoursFormula =
                '$formattedSalary × ${_tok(rates.restDayOtFirst2)} × $hours1to2 + $formattedSalary × ${_tok(rates.restDayOt3to8)} × $hours3to8';
          }
        }

        final overtimeHours = totalHours > 8.0 ? totalHours - 8.0 : 0.0;
        double overtimeHoursWage = 0.0;
        String overtimeHoursFormula = '';

        if (overtimeHours > 0) {
          overtimeHoursWage =
              _apply(hourlySalary, rates.restDayOtAfter8) * overtimeHours;
          overtimeHoursFormula =
              '$formattedSalary × ${_tok(rates.restDayOtAfter8)} × ${_formatHoursAsMinutes(overtimeHours)}';
        }

        overtimeWage = normalHoursWage + overtimeHoursWage;
        if (normalHoursFormula.isNotEmpty && overtimeHoursFormula.isNotEmpty) {
          overtimeWageFormula = '$normalHoursFormula + $overtimeHoursFormula';
        } else if (normalHoursFormula.isNotEmpty) {
          overtimeWageFormula = normalHoursFormula;
        } else if (overtimeHoursFormula.isNotEmpty) {
          overtimeWageFormula = overtimeHoursFormula;
        } else {
          overtimeWageFormula = '';
        }
        break;

      case WorkDayTypeConstants.publicHoliday:
        double normalHoursWage = 0.0;
        String normalHoursFormula = '';

        if (totalHours > 0) {
          normalHoursWage = hourlySalary * 8.0;
          normalHoursFormula = '8 × $formattedSalary';
        }

        final overtimeHours = totalHours > 8.0 ? totalHours - 8.0 : 0.0;
        double overtimeHoursWage = 0.0;
        String overtimeHoursFormula = '';

        if (overtimeHours > 0) {
          overtimeHoursWage = _apply(
                  hourlySalary, rates.emergencyHolidayOtAfter8) *
              overtimeHours;
          overtimeHoursFormula =
              '$formattedSalary × ${_formatHoursAsMinutes(overtimeHours)} × ${_tok(rates.emergencyHolidayOtAfter8)}';
        }

        overtimeWage = normalHoursWage + overtimeHoursWage;
        if (normalHoursFormula.isNotEmpty && overtimeHoursFormula.isNotEmpty) {
          overtimeWageFormula = '$normalHoursFormula + $overtimeHoursFormula';
        } else if (normalHoursFormula.isNotEmpty) {
          overtimeWageFormula = normalHoursFormula;
        } else if (overtimeHoursFormula.isNotEmpty) {
          overtimeWageFormula = overtimeHoursFormula;
        } else {
          overtimeWageFormula = '';
        }
        break;

      case WorkDayTypeConstants.mandatoryOff:
        double normalHoursWage = 0.0;
        String normalHoursFormula = '';

        if (totalHours > 0) {
          normalHoursWage = hourlySalary * 8.0;
          normalHoursFormula = '8 × $formattedSalary';
        }

        final overtimeHours = totalHours > 8.0 ? totalHours - 8.0 : 0.0;
        double overtimeHoursWage = 0.0;
        String overtimeHoursFormula = '';

        if (overtimeHours > 0) {
          overtimeHoursWage = _apply(
                  hourlySalary, rates.emergencyStatutoryOtAfter8) *
              overtimeHours;
          overtimeHoursFormula =
              '$formattedSalary × ${_formatHoursAsMinutes(overtimeHours)} × ${_tok(rates.emergencyStatutoryOtAfter8)}';
        }

        overtimeWage = normalHoursWage + overtimeHoursWage;
        if (normalHoursFormula.isNotEmpty && overtimeHoursFormula.isNotEmpty) {
          overtimeWageFormula = '$normalHoursFormula + $overtimeHoursFormula';
        } else if (normalHoursFormula.isNotEmpty) {
          overtimeWageFormula = normalHoursFormula;
        } else if (overtimeHoursFormula.isNotEmpty) {
          overtimeWageFormula = overtimeHoursFormula;
        } else {
          overtimeWageFormula = '';
        }
        break;

      default:
        normalWage = 0.0;
        normalWageFormula = '';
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
}
