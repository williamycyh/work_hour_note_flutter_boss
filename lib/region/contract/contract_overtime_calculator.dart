import 'dart:math';

import '../../utils/work_day_type_constants.dart';
import '../night_premium_config.dart';
import 'contract_overtime_rates.dart';

/// 合约制加班计算：加班时数 = 总工时 − 应上班；按日类型费率计酬；深夜另计加给。
class ContractOvertimeCalculator {
  static String formatHours(double hours) {
    final totalMinutes = (hours * 60).round();
    final h = totalMinutes ~/ 60;
    final m = totalMinutes % 60;
    if (m == 0) return '$h';
    if (m == 30) return '$h.5';
    return '$totalMinutes/60';
  }

  static bool _isFullOvertimeDay(int workDayType) =>
      workDayType == WorkDayTypeConstants.scheduledOff ||
      workDayType == WorkDayTypeConstants.publicHoliday;

  /// 时薪制
  static Map<String, dynamic> calculateHourly({
    required int workDayType,
    required double totalHours,
    required double agreedHourlyWage,
    required ContractOvertimeRates rates,
    double? overtimeBaseHourlyWage,
    double normalHours = 8.0,
    double lateNightHours = 0.0,
    required String Function(double) formatMoney,
  }) {
    final base = overtimeBaseHourlyWage ?? agreedHourlyWage;
    final rate = rates.rateFor(workDayType);
    final hs = formatMoney(agreedHourlyWage);
    final baseStr = formatMoney(base);

    if (agreedHourlyWage <= 0) {
      return _empty();
    }

    double normalWage = 0;
    double overtimeWage = 0;
    String normalFormula = '';
    String overtimeFormula = '';

    if (_isFullOvertimeDay(workDayType)) {
      overtimeWage = base * totalHours * rate;
      overtimeFormula = totalHours > 0
          ? '$baseStr × ${formatHours(totalHours)} × ${rate.toStringAsFixed(2)}'
          : '';
    } else {
      final normalWork = min(totalHours, normalHours);
      final overtimeHours = max(0.0, totalHours - normalHours);
      normalWage = agreedHourlyWage * normalWork;
      overtimeWage = base * overtimeHours * rate;
      normalFormula =
          normalWork > 0 ? '$hs × ${formatHours(normalWork)}' : '';
      overtimeFormula = overtimeHours > 0
          ? '$baseStr × ${formatHours(overtimeHours)} × ${rate.toStringAsFixed(2)}'
          : '';
    }

    return _withNight(
      normalWage: normalWage,
      overtimeWage: overtimeWage,
      normalFormula: normalFormula,
      overtimeFormula: overtimeFormula,
      hourlyBase: base,
      lateNightHours: lateNightHours,
      nightRate: rates.nightRate,
      formatMoney: formatMoney,
    );
  }

  /// 月薪 / 综合工时：平日应上班内已含月薪，仅计加班费 + 深夜加给。
  static Map<String, dynamic> calculateMonthly({
    required int workDayType,
    required double totalHours,
    required double hourlySalary,
    required ContractOvertimeRates rates,
    double normalHours = 8.0,
    double lateNightHours = 0.0,
    required String Function(double) formatMoney,
  }) {
    final baseStr = formatMoney(hourlySalary);
    final rate = rates.rateFor(workDayType);

    if (hourlySalary <= 0) {
      return _empty();
    }

    double overtimeWage = 0;
    String overtimeFormula = '';

    if (_isFullOvertimeDay(workDayType)) {
      overtimeWage = hourlySalary * totalHours * rate;
      overtimeFormula = totalHours > 0
          ? '$baseStr × ${formatHours(totalHours)} × ${rate.toStringAsFixed(2)}'
          : '';
    } else {
      final overtimeHours = max(0.0, totalHours - normalHours);
      overtimeWage = hourlySalary * overtimeHours * rate;
      overtimeFormula = overtimeHours > 0
          ? '$baseStr × ${formatHours(overtimeHours)} × ${rate.toStringAsFixed(2)}'
          : '';
    }

    return _withNight(
      normalWage: 0,
      overtimeWage: overtimeWage,
      normalFormula: '',
      overtimeFormula: overtimeFormula,
      hourlyBase: hourlySalary,
      lateNightHours: lateNightHours,
      nightRate: rates.nightRate,
      formatMoney: formatMoney,
    );
  }

  /// 计薪与旧版一致：由 [nightRate] / [lateNightHours] 决定；
  /// `nightPremiumEnabled` 只控制 UI 是否录入深夜小时。
  static Map<String, dynamic> _withNight({
    required double normalWage,
    required double overtimeWage,
    required String normalFormula,
    required String overtimeFormula,
    required double hourlyBase,
    required double lateNightHours,
    required double nightRate,
    required String Function(double) formatMoney,
  }) {
    return NightPremiumConfig.mergeIntoWageResult(
      base: {
        'normalWage': normalWage,
        'overtimeWage': overtimeWage,
        'normalWageFormula': normalFormula,
        'overtimeWageFormula': overtimeFormula,
      },
      hourlyBase: hourlyBase,
      lateNightHours: lateNightHours,
      config: NightPremiumConfig(
        enabled: true,
        rate: nightRate,
      ),
      formatMoney: formatMoney,
      formatHours: formatHours,
    );
  }

  static Map<String, dynamic> _empty() => {
        'normalWage': 0.0,
        'overtimeWage': 0.0,
        'lateNightWage': 0.0,
        'totalWage': 0.0,
        'normalWageFormula': '',
        'overtimeWageFormula': '',
      };
}
