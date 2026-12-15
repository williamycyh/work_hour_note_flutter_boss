import '../models/work_record.dart';
import '../utils/work_system_constants.dart';
import '../region/region_factory.dart';
import '../l10n/app_l10n.dart';
import '../utils/record_cycle_stats_helper.dart';
import '../db/pref_helper.dart';
import '../db/database_helper.dart';
import '../models/allowance_item.dart';
import 'constants.dart';
import 'leave_type_catalog.dart';
import 'money_format_helper.dart';
import 'salary_config.dart';
import 'pay_period_config.dart';
import 'pay_period_helper.dart';
import 'overtime_period_resolver.dart';

class NetIncomeResult {
  final double workIncome;
  final double payableAmount;
  final double totalDeduction;
  final double netIncome;

  const NetIncomeResult({
    required this.workIncome,
    required this.payableAmount,
    required this.totalDeduction,
    required this.netIncome,
  });
}

class NetIncomeHelper {
  static double sumAmountItems(List<Map<String, dynamic>> items) {
    double total = 0.0;
    for (final item in items) {
      total +=
          MoneyFormatHelper.parseInput(
            item['amount']?.toString(),
            policy: RegionFactory.current.moneyFormatPolicy,
          ) ??
          0.0;
    }
    return total;
  }

  static double sumHourlyWorkIncomeByJob(
    Map<String, Map<String, double>> workHourIncomeByJob,
  ) {
    double total = 0.0;
    for (final entry in workHourIncomeByJob.values) {
      total += entry['totalWage'] ?? 0.0;
    }
    return total;
  }

  static double sumLeaveDeduction(List<WorkRecord> periodRecords) {
    double total = 0.0;
    for (final r in periodRecords) {
      final leaveType = r.leaveType;
      if (leaveType == null || Constants.isPaidLeaveType(leaveType)) continue;
      total += r.leaveDeductionAmount ?? 0.0;
    }
    return total;
  }

  static NetIncomeResult calculate({
    required int systemType,
    required double baseSalary,
    required double overtimeSalary,
    required double hourlyWorkIncome,
    required double totalAllowance,
    required double totalDeduction,
  }) {
    final workIncome = systemType == WorkSystemConstants.hourlyWage
        ? hourlyWorkIncome
        : (baseSalary + overtimeSalary);

    final payableAmount = workIncome + totalAllowance;
    final netIncome = payableAmount - totalDeduction;

    return NetIncomeResult(
      workIncome: workIncome,
      payableAmount: payableAmount,
      totalDeduction: totalDeduction,
      netIncome: netIncome,
    );
  }

  /// 首页与薪资明细统一调用的净收入入口。
  static NetIncomeResult calculateNetIncome({
    required int systemType,
    required double baseSalary,
    required double overtimeSalary,
    required double hourlyWorkIncome,
    required List<Map<String, dynamic>> allowanceItems,
    required List<Map<String, dynamic>> deductionItems,
    required List<WorkRecord> periodRecords,
    bool includeLeaveDeduction = true,
  }) {
    final totalAllowance = sumAmountItems(allowanceItems);
    final totalDeduction =
        sumAmountItems(deductionItems) +
        (includeLeaveDeduction ? sumLeaveDeduction(periodRecords) : 0.0);

    return calculate(
      systemType: systemType,
      baseSalary: baseSalary,
      overtimeSalary: overtimeSalary,
      hourlyWorkIncome: hourlyWorkIncome,
      totalAllowance: totalAllowance,
      totalDeduction: totalDeduction,
    );
  }

  static Future<NetIncomeResult> calculateNetIncomeByCycle({
    required int systemType,
    required DateTime cycleStart,
    required DateTime cycleEnd,
  }) async {
    final pref = PrefHelper();
    final records = await pref.getRecordsByType(systemType);
    final salaryConfig = await SalaryConfig.load();

    final salaryRange = PayPeriodRange(start: cycleStart, end: cycleEnd);
    final otRange = OvertimePeriodResolver.resolve(salaryConfig, salaryRange);
    final useSeparateOtFilter =
        systemType != WorkSystemConstants.monthlyThresholdOvertime &&
        systemType != WorkSystemConstants.hourlyWage &&
        OvertimePeriodResolver.isDistinctFromSalary(salaryConfig, salaryRange);

    final start = DateTime(cycleStart.year, cycleStart.month, cycleStart.day);
    final end = DateTime(cycleEnd.year, cycleEnd.month, cycleEnd.day);
    final periodRecords = records.where((r) {
      final d = DateTime(r.date.year, r.date.month, r.date.day);
      return (d.isAtSameMomentAs(start) || d.isAfter(start)) &&
          (d.isAtSameMomentAs(end) || d.isBefore(end));
    }).toList();

    final otPeriodRecords = useSeparateOtFilter
        ? PayPeriodHelper.filterRecords(records, otRange)
        : periodRecords;

    final baseSalary = await SalaryConfig.resolveMonthlySalaryForCycle(
      asOf: DateTime(end.year, end.month, end.day),
      records: periodRecords,
      config: salaryConfig,
    );

    double hourlyWorkIncome = 0.0;
    double overtimeSalary = 0.0;
    if (systemType == WorkSystemConstants.hourlyWage) {
      hourlyWorkIncome = RecordCycleStatsHelper.calculateCycleStats(
        periodRecords: periodRecords,
        systemType: systemType,
      ).workIncome;
    } else if (systemType == WorkSystemConstants.monthlyThresholdOvertime) {
      overtimeSalary = RegionFactory.current
          .calculateThresholdCycleStats(
            periodRecords: periodRecords,
            salaryConfig: salaryConfig,
          )
          .overtimeIncome;
    } else {
      overtimeSalary = RecordCycleStatsHelper.calculateCycleStats(
        periodRecords: otPeriodRecords,
        systemType: systemType,
      ).overtimeIncome;
    }

    overtimeSalary = await RegionFactory.current
        .displayCycleOvertimeIncomeAsync(
          periodRecords: otPeriodRecords,
          systemType: systemType,
          premiumOvertimeIncome: overtimeSalary,
        );

    final payPeriodConfig = PayPeriodConfig.fromSalaryConfig(salaryConfig);
    final periodRange = PayPeriodRange(start: cycleStart, end: cycleEnd);
    final cycleMonth = PayPeriodHelper.storageKey(payPeriodConfig, periodRange);
    final uniqueDates = <String>{};
    for (final r in periodRecords) {
      final d = DateTime(r.date.year, r.date.month, r.date.day);
      uniqueDates.add(
        '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}',
      );
    }
    final workDays = uniqueDates.length;
    // 按小时津贴的时数与加班收入同口径：单独加班周期时用 otPeriodRecords
    final overtimeHours = AllowanceItem.sumCycleHours(
      otPeriodRecords,
      AllowanceHoursSource.overtime,
    );
    final lateNightHours = AllowanceItem.sumCycleHours(
      otPeriodRecords,
      AllowanceHoursSource.lateNight,
    );
    final totalHours = AllowanceItem.sumCycleHours(
      otPeriodRecords,
      AllowanceHoursSource.total,
    );

    final dbAllowanceItems = await DatabaseHelper.instance
        .getAllowanceItemsForCycle(cycleMonth, itemType: 0);
    final dbDeductionItems = await DatabaseHelper.instance
        .getAllowanceItemsForCycle(cycleMonth, itemType: 1);
    final selectedAllowanceItems = await pref.getSelectedAllowanceItems();
    final selectedDeductionItems = await pref.getSelectedDeductionItems();

    double resolveAmount(AllowanceItem item, {required double payableAmount}) {
      return item.calculateFinalAmount(
        workDays: workDays,
        basicSalary: baseSalary,
        payableAmount: payableAmount,
        overtimeHours: overtimeHours,
        lateNightHours: lateNightHours,
        totalHours: totalHours,
        // 按小时走加班周期；按日/按月条件仍按薪资周期
        periodRecords: item.isHourlyPayout ? otPeriodRecords : periodRecords,
      );
    }

    final allowanceNames = <String>{};
    final allowanceItems = <Map<String, dynamic>>[];
    for (final item in dbAllowanceItems) {
      if (allowanceNames.add(item.name)) {
        allowanceItems.add({
          'name': item.name,
          'amount': resolveAmount(item, payableAmount: 0),
        });
      }
    }
    for (final item in selectedAllowanceItems) {
      final name = item['name'] as String;
      if (allowanceNames.add(name)) {
        allowanceItems.add({'name': name, 'amount': 0.0});
      }
    }

    final autoAllowances = await RegionFactory.current
        .buildAutoAllowanceItemsForCycle(
          periodRecords: periodRecords,
          systemType: systemType,
          cycleStart: start,
          cycleEnd: end,
        );
    for (final item in autoAllowances.reversed) {
      final name = item['name'] as String;
      if (allowanceNames.add(name)) {
        allowanceItems.insert(0, item);
      }
    }

    final workIncome = systemType == WorkSystemConstants.hourlyWage
        ? hourlyWorkIncome
        : (baseSalary + overtimeSalary);
    final totalAllowance = sumAmountItems(allowanceItems);
    final payableAmount = workIncome + totalAllowance;

    final l10n = AppL10n.i;
    await LeaveTypeCatalog.ensureLoaded();
    final leaveNames = Constants.leaveTypeNames(l10n).toSet();
    final deductionNames = <String>{};
    final deductionItems = <Map<String, dynamic>>[];
    for (final item in dbDeductionItems) {
      if (leaveNames.contains(item.name)) continue;
      if (deductionNames.add(item.name)) {
        deductionItems.add({
          'name': item.name,
          'amount': resolveAmount(item, payableAmount: payableAmount),
        });
      }
    }
    for (final item in selectedDeductionItems) {
      final name = item['name'] as String;
      if (leaveNames.contains(name)) continue;
      if (deductionNames.add(name)) {
        deductionItems.add({'name': name, 'amount': 0.0});
      }
    }

    return calculateNetIncome(
      systemType: systemType,
      baseSalary: baseSalary,
      overtimeSalary: overtimeSalary,
      hourlyWorkIncome: hourlyWorkIncome,
      allowanceItems: allowanceItems,
      deductionItems: deductionItems,
      periodRecords: periodRecords,
      includeLeaveDeduction: true,
    );
  }
}
