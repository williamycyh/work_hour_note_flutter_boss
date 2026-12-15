import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import '../db/pref_helper.dart';
import '../region/region_factory.dart';
import 'break_deduction_config.dart';
import 'constants.dart';
import 'number_format_helper.dart';
import 'shift_store.dart';
import 'salary_config.dart';
import 'leave_deduction_config.dart';
import 'leave_type_catalog.dart';

/// 记工弹窗（时薪制 / 记加班制 / 综合工时制）共用的工具方法
class AddWorkDialogUtils {
  AddWorkDialogUtils._();

  // ─── 上下班时间 → 工作时长 ────────────────────────────────────────────

  /// 根据上下班时间计算有效工作分钟数（含休息时间扣除）
  ///
  /// 计算上下班时间段内落在深夜时段的分钟数。
  ///
  /// [nightStartMinutes] / [nightEndMinutes]：当天 0 点起的分钟；
  /// 若 start > end 表示跨午夜（默认 22:00–05:00）。
  static int calcLateNightMinutesFromTime(
    TimeOfDay start,
    TimeOfDay end, {
    int? nightStartMinutes,
    int? nightEndMinutes,
  }) {
    final window = RegionFactory.current.lateNightWindowMinutes;
    final nightStart = nightStartMinutes ?? window.startMinutes;
    final nightEnd = nightEndMinutes ?? window.endMinutes;

    final s = start.hour * 60 + start.minute;
    final e = end.hour * 60 + end.minute;
    const mid = 24 * 60;

    int overlap(int a0, int a1, int b0, int b1) {
      final lo = a0 > b0 ? a0 : b0;
      final hi = a1 < b1 ? a1 : b1;
      final d = hi - lo;
      return d > 0 ? d : 0;
    }

    final workSegs = e > s
        ? <(int, int)>[(s, e)]
        : <(int, int)>[(s, mid), (0, e)];

    final nightSegs = nightStart < nightEnd
        ? <(int, int)>[(nightStart, nightEnd)]
        : <(int, int)>[(nightStart, mid), (0, nightEnd)];

    var total = 0;
    for (final w in workSegs) {
      for (final n in nightSegs) {
        total += overlap(w.$1, w.$2, n.$1, n.$2);
      }
    }
    return total;
  }

  /// 上下班时间差（分钟，含跨日；不含休息扣除）。
  static int grossMinutesFromClockTimes(TimeOfDay start, TimeOfDay end) {
    final startMinutes = start.hour * 60 + start.minute;
    final endMinutes = end.hour * 60 + end.minute;
    return endMinutes >= startMinutes
        ? endMinutes - startMinutes
        : (24 * 60 - startMinutes) + endMinutes;
  }

  static int calcWorkMinutesFromTime(TimeOfDay start, TimeOfDay end) {
    final totalMinutes = grossMinutesFromClockTimes(start, end);

    final breakMinutes = BreakDeductionConfig.deductMinutes(totalMinutes);
    final effective = totalMinutes - breakMinutes;
    return effective < 0 ? 0 : effective;
  }

  /// 下班相对上班日的日偏移（0=当日，1=次日…），用于展示 `10:29 +1`。
  ///
  /// [durationMinutes] 为有效工时（可能已扣休息）。若大于纯钟点差
  /// （跨日立即下班等），说明至少跨过 0 点，优先用它判断。
  static int endTimeDayOffset({
    required TimeOfDay start,
    required TimeOfDay end,
    int? durationMinutes,
  }) {
    final startM = start.hour * 60 + start.minute;
    final fromClocks = grossMinutesFromClockTimes(start, end);

    // duration 比钟点差更大 → 不是「同一天内的钟点跨夜」能解释的，按绝对工时算。
    if (durationMinutes != null && durationMinutes > fromClocks) {
      final offset = (startM + durationMinutes) ~/ (24 * 60);
      // 扣休息后可能略小于 24h，导致 offset 算成 0；但既已长于钟点差，至少 +1。
      return offset < 1 ? 1 : offset;
    }

    if (fromClocks <= 0) return 0;
    return (startM + fromClocks) ~/ (24 * 60);
  }

  static String formatTimeOfDay(TimeOfDay time) =>
      '${time.hour.toString().padLeft(2, '0')}:'
      '${time.minute.toString().padLeft(2, '0')}';

  /// 上下班时间是否可用于推算总工时（双 0:0 视为未填写）。
  static bool hasMeaningfulClockTimes(TimeOfDay? start, TimeOfDay? end) {
    if (start == null || end == null) return false;
    return !(start.hour == 0 &&
        start.minute == 0 &&
        end.hour == 0 &&
        end.minute == 0);
  }

  // ─── 时长格式转换 ─────────────────────────────────────────────────────

  /// 分钟数 → 显示字符串（整数："8"，半小时："8.5"，其他："8:20"）
  static String minutesToDurationString(int minutes) {
    final h = minutes ~/ 60;
    final m = minutes % 60;
    if (m == 0) return '$h';
    if (m == 30) return '$h.5';
    return '$h:${m.toString().padLeft(2, '0')}';
  }

  /// 显示字符串 → 小时数（"8" → 8.0，"8.5" → 8.5，"8:30" → 8.5）
  static double durationStringToHours(String duration) {
    if (duration.contains(':')) {
      final parts = duration.split(':');
      final hours = int.tryParse(parts[0]) ?? 0;
      final minutes = int.tryParse(parts[1]) ?? 0;
      return hours + (minutes / 60.0);
    }
    return double.tryParse(duration) ?? 0.0;
  }

  // ─── 日期 / 工作日类型显示 ──────────────────────────────────────────────

  static String weekdayLabel(AppLocalizations l10n, int weekday) {
    final weekdays = [
      l10n.weekdayMon,
      l10n.weekdayTue,
      l10n.weekdayWed,
      l10n.weekdayThu,
      l10n.weekdayFri,
      l10n.weekdaySat,
      l10n.weekdaySun,
    ];
    return weekdays[weekday - 1];
  }

  /// 记录列表副标题：月 + 星期（日号在别处大号单独显示）
  ///
  /// [month] 经 [DateFormat.MMM] 按当前 Locale 格式化（如 en: May、ja: 5月）
  static String formatRecordMonthWeekday(BuildContext context, DateTime date) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final monthText = DateFormat.MMM(locale).format(date);
    return l10n.formatDateMW(monthText, weekdayLabel(l10n, date.weekday));
  }

  /// 月 + 日 + 星期（完整日期行）
  static String formatMonthDayWeekday(BuildContext context, DateTime date) {
    final l10n = AppLocalizations.of(context)!;
    return l10n.formatDateMDW(
      date.month.toString(),
      date.day.toString(),
      weekdayLabel(l10n, date.weekday),
    );
  }

  /// 日期 → 顶部显示文案（弹窗标题等）
  static String currentDateLabel(BuildContext context, DateTime date) {
    return formatMonthDayWeekday(context, date);
  }

  // ─── 班次选择 ─────────────────────────────────────────────────────────

  // ─── 请假扣款计算 ──────────────────────────────────────────────────────────

  /// 请假扣款时薪文本（弹窗内外通用，含负号）
  ///
  /// [leaveType]: 2=事假, 3=病假, 4=其他假；[hourlySalary]: 当前时薪基数
  /// 调用方应在任何 await 前捕获 l10n 再传入，以避免跨异步间隙使用 BuildContext
  static Future<String?> leaveDeductionRateText(
    AppLocalizations l10n,
    int leaveType,
    double hourlySalary,
  ) async {
    await LeaveTypeCatalog.ensureLoaded();
    if (Constants.isPaidLeaveType(leaveType)) return null;
    final config = await LeaveDeductionConfig.load(leaveType);
    final amountPerHour = LeaveDeductionConfig.calcAmountPerHour(
      config,
      hourlySalary,
    );
    if (amountPerHour > 0) {
      return '-${NumberFormatHelper.formatRate(amountPerHour)}${l10n.suffixPerHour}';
    }
    return null;
  }

  /// 计算本条记录的请假扣减金额（正数）
  ///
  /// [leaveType]: null、有薪假时返回 0
  static Future<double> calculateLeaveDeductionAmount(
    int? leaveType,
    double leaveHours,
    PrefHelper prefHelper,
  ) async {
    if (leaveType == null) return 0.0;
    await LeaveTypeCatalog.ensureLoaded();
    if (Constants.isPaidLeaveType(leaveType)) return 0.0;
    final salaryConfig = await SalaryConfig.load();
    final hourlySalary = SalaryConfig.getHourlySalary(salaryConfig);
    final config = await LeaveDeductionConfig.load(leaveType);
    return LeaveDeductionConfig.calcAmountPerHour(config, hourlySalary) *
        leaveHours;
  }

  // ─── 班次选择 ─────────────────────────────────────────────────────────

  /// 从旧版 shiftText 文案推断 shiftId（兼容旧记录）
  static String? inferShiftIdFromLabel(
    ShiftConfig cfg,
    AppLocalizations l10n,
    String label,
  ) {
    final builtin = <String, String>{
      l10n.shiftMorning: ShiftStore.idMorning,
      l10n.shiftMid: ShiftStore.idMid,
      l10n.shiftNight: ShiftStore.idNight,
      l10n.shiftOvernight: ShiftStore.idOvernight,
      l10n.shiftRest: ShiftStore.idRest,
      l10n.shiftDay: ShiftStore.idDay,
    }[label];
    if (builtin != null) return builtin;
    return cfg.customShiftNames.entries
        .cast<MapEntry<String, String>?>()
        .firstWhere((e) => e?.value == label, orElse: () => null)
        ?.key;
  }
}
