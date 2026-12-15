import 'jp_fixed_overtime_config.dart';
import '../../models/work_record.dart';
import '../../utils/work_system_constants.dart';

/// 日本区工作记录上的薪资快照（录入时写入，统计时读库）。
class WorkRecordSalarySnapshot {
  WorkRecordSalarySnapshot._();

  static void applyFixedOvertimeToRecord(
    WorkRecord record,
    JpFixedOvertimeConfig config,
  ) {
    if (!config.isActive) {
      record.fixedOvertimePay = null;
      record.fixedOvertimeHours = null;
      return;
    }
    record.fixedOvertimePay = config.payAmount;
    record.fixedOvertimeHours = config.hours;
  }

  static Future<void> stampFixedOvertimeFromPrefs(WorkRecord record) async {
    applyFixedOvertimeToRecord(record, await JpFixedOvertimeConfig.load());
  }

  /// 周期统计：取周期内最近一条含固定残業快照的记录；无快照时用 [settingsFallback]。
  static ({double pay, double hours}) resolveFixedOvertime(
    List<WorkRecord> periodRecords, {
    JpFixedOvertimeConfig? settingsFallback,
  }) {
    WorkRecord? latest;
    for (final r in periodRecords) {
      if (r.isDeleted != 0) continue;
      if ((r.fixedOvertimeHours ?? 0) <= 0) continue;
      if (latest == null ||
          _dateOnly(r.date).isAfter(_dateOnly(latest.date))) {
        latest = r;
      }
    }
    if (latest == null) {
      return _fixedFromSettings(settingsFallback);
    }
    return (
      pay: latest.fixedOvertimePay ?? 0.0,
      hours: latest.fixedOvertimeHours ?? 0.0,
    );
  }

  static ({double pay, double hours}) _fixedFromSettings(
    JpFixedOvertimeConfig? settingsFallback,
  ) {
    if (settingsFallback != null && settingsFallback.isActive) {
      return (
        pay: settingsFallback.payAmount,
        hours: settingsFallback.hours,
      );
    }
    return (pay: 0.0, hours: 0.0);
  }

  /// 异步：记录快照优先，否则读当前 prefs 设置（周期无记录时仍含固定残業）。
  static Future<({double pay, double hours})> resolveFixedOvertimeForCycle(
    List<WorkRecord> periodRecords,
  ) async {
    final fromRecords = resolveFixedOvertime(periodRecords);
    if (fromRecords.pay > 0) return fromRecords;
    return resolveFixedOvertime(
      periodRecords,
      settingsFallback: await JpFixedOvertimeConfig.load(),
    );
  }

  /// 展示用加班收入：割増分 + 固定残業手当（非时薪制）。
  static double displayOvertimeIncome({
    required List<WorkRecord> periodRecords,
    required int systemType,
    required double premiumOvertimeIncome,
    JpFixedOvertimeConfig? settingsFallback,
  }) {
    if (systemType == WorkSystemConstants.hourlyWage) {
      return premiumOvertimeIncome;
    }
    final fixed = resolveFixedOvertime(
      periodRecords,
      settingsFallback: settingsFallback,
    );
    if (fixed.pay <= 0) return premiumOvertimeIncome;
    return premiumOvertimeIncome + fixed.pay;
  }

  static Future<double> displayOvertimeIncomeForCycle({
    required List<WorkRecord> periodRecords,
    required int systemType,
    required double premiumOvertimeIncome,
  }) async {
    if (systemType == WorkSystemConstants.hourlyWage) {
      return premiumOvertimeIncome;
    }
    final fixed = await resolveFixedOvertimeForCycle(periodRecords);
    if (fixed.pay <= 0) return premiumOvertimeIncome;
    return premiumOvertimeIncome + fixed.pay;
  }

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
}
