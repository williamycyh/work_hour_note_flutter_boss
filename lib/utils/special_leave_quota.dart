import '../db/database_helper.dart';
import '../db/pref_helper.dart';
import '../models/leave_ledger_entry.dart';
import '../models/work_record.dart';
import '../region/region_factory.dart';
import 'constants.dart';

/// 台湾特别休假（特休）年度额度与使用汇总。
///
/// 额度存 leave_ledger（special_grant）；使用来自请假纪录。
class SpecialLeaveQuota {
  SpecialLeaveQuota._();

  static const double minLeaveHours = 4.0;
  static const double defaultHoursPerDay = 8.0;

  static double hoursPerDay() {
    final h = RegionFactory.current.standardHoursPerDay;
    return h > 0 ? h : defaultHoursPerDay;
  }

  static double hoursToDays(double hours) => hours / hoursPerDay();

  static double daysToHours(double days) => days * hoursPerDay();

  static double minutesToDays(int minutes) =>
      hoursToDays(minutes / 60.0);

  static bool isValidLeaveHours(double hours) {
    if (hours + 1e-9 < minLeaveHours) return false;
    final halfDays = hours / minLeaveHours;
    return (halfDays - halfDays.roundToDouble()).abs() < 1e-6;
  }

  static Future<double> getQuotaHours(int year) async {
    final rows = await DatabaseHelper.instance.getLeaveLedgerEntries(
      entryType: LeaveLedgerEntry.typeSpecialGrant,
      year: year,
    );
    var minutes = 0;
    for (final e in rows) {
      minutes += e.minutes;
    }
    return minutes / 60.0;
  }

  static Future<void> setQuotaHours(int year, double hours) async {
    final clamped = hours < 0 ? 0.0 : hours;
    final minutes = (clamped * 60).round();
    final db = DatabaseHelper.instance;
    await db.softDeleteLeaveLedgerByTypeYear(
      entryType: LeaveLedgerEntry.typeSpecialGrant,
      year: year,
    );
    if (minutes > 0) {
      await db.insertLeaveLedgerEntry(
        LeaveLedgerEntry(
          entryType: LeaveLedgerEntry.typeSpecialGrant,
          minutes: minutes,
          entryDate: '$year-01-01',
          year: year,
        ),
      );
    }
  }

  static Future<void> setQuotaDays(int year, double days) async {
    await setQuotaHours(year, daysToHours(days));
  }

  static Future<List<WorkRecord>> loadRecordsForYear(int year) async {
    final pref = PrefHelper();
    final types = RegionFactory.current.supportedWorkSystemTypes;
    final all = <WorkRecord>[];
    for (final t in types) {
      all.addAll(await pref.getRecordsByType(t));
    }
    final filtered = all
        .where((r) =>
            r.leaveType == Constants.leaveSpecial &&
            (r.leaveDuration ?? 0) > 0 &&
            r.date.year == year)
        .toList();
    filtered.sort((a, b) => b.date.compareTo(a.date));
    return filtered;
  }

  static int usedMinutes(List<WorkRecord> records) {
    var total = 0;
    for (final r in records) {
      total += r.leaveDuration ?? 0;
    }
    return total;
  }

  static Future<({double quotaHours, double usedHours, double remainingHours})>
      summaryForYear(int year) async {
    final quota = await getQuotaHours(year);
    final records = await loadRecordsForYear(year);
    final usedHours = usedMinutes(records) / 60.0;
    return (
      quotaHours: quota,
      usedHours: usedHours,
      remainingHours: quota - usedHours,
    );
  }
}
