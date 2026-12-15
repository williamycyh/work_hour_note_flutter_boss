import 'dart:convert';

import 'package:uuid/uuid.dart';

import 'work_record.dart';
import '../utils/work_day_type_constants.dart';

/// 按月项目的计算方式：固定金额 / 按比例（扣款）
class AllowanceCalcMode {
  static const int fixed = 0;
  static const int percent = 1;
}

/// 按比例时的计算基数
class AllowancePercentBase {
  static const int basicSalary = 0;
  static const int payable = 1;
  static const int custom = 2;
}

/// 发放方式：按日 / 按月 / 按小时
class AllowancePayoutType {
  static const int daily = 0;
  static const int monthly = 1;
  static const int hourly = 2;
}

/// 按小时时的统计时数来源；发放条件的统计时数复用同一套（不含自定义）
class AllowanceHoursSource {
  static const int overtime = 0;
  static const int lateNight = 1;
  static const int total = 2;
  static const int custom = 3;
}

/// 发放条件：适用日类型。0 = 不限；其余为 [WorkDayTypeConstants]
class AllowanceDayTypeFilter {
  static const int all = 0;
}

/// 按月津贴「有条件」时的互斥模式（与 [AllowanceItem.conditionEnabled] 配合）
class AllowanceMonthlyConditionMode {
  /// 出勤满 N 天才发整笔
  static const int attendanceDays = 0;

  /// 整月金额按请假假别定额扣除
  static const int leaveDeduct = 1;
}

/// 按月 + 请假扣减：某假别在周期内每出现一天扣一笔。
class AllowanceLeaveDeductRule {
  final int leaveType;
  final double amount;

  const AllowanceLeaveDeductRule({
    required this.leaveType,
    required this.amount,
  });

  Map<String, dynamic> toJson() => {
        'leave_type': leaveType,
        'amount': amount,
      };

  factory AllowanceLeaveDeductRule.fromJson(Map<String, dynamic> json) {
    return AllowanceLeaveDeductRule(
      leaveType: (json['leave_type'] as num).toInt(),
      amount: (json['amount'] as num).toDouble(),
    );
  }
}

/// 按日 + 阶梯：当天加班时数达标后，取「门槛最高且仍满足」的一档定额。
class AllowanceDailyTierRule {
  final double thresholdHours;
  final double amount;

  const AllowanceDailyTierRule({
    required this.thresholdHours,
    required this.amount,
  });

  Map<String, dynamic> toJson() => {
        'threshold_hours': thresholdHours,
        'amount': amount,
      };

  factory AllowanceDailyTierRule.fromJson(Map<String, dynamic> json) {
    return AllowanceDailyTierRule(
      thresholdHours: (json['threshold_hours'] as num).toDouble(),
      amount: (json['amount'] as num).toDouble(),
    );
  }
}

/// 按日阶梯某一天的发放明细。
class AllowanceDailyTierDayDetail {
  final DateTime date;
  final double hours;
  final double thresholdHours;
  final double amount;

  const AllowanceDailyTierDayDetail({
    required this.date,
    required this.hours,
    required this.thresholdHours,
    required this.amount,
  });
}

class AllowanceItem {
  final String id;
  final int itemType; // 0=补贴，1=扣款
  final String name; // 项目名称
  /// 发放方式：0=按日，1=按月，2=按小时（见 [AllowancePayoutType]）
  final int isMonthly;
  final double amount; // 固定金额，或按日单价，或按小时单价
  final int autoDays; // 1=自动计算天数，0=手动输入
  final double? inputDays; // 用户输入的天数（autoDays=0时必填）
  final int calcMode; // 0=固定金额，1=按比例（仅按月扣款）
  final double? percent; // 比例（如 5 表示 5%）
  final int baseType; // 0=基本薪资，1=应发薪资，2=自定义
  final double? customBase; // 自定义基数
  final int hoursSource; // 按小时：时数来源
  final double? customHours; // 按小时 + 自定义时数
  /// 是否启用发放条件
  final int conditionEnabled; // 0/1
  /// 条件统计时数：加班 / 夜班 / 工作时数（见 [AllowanceHoursSource]）
  final int conditionSource;
  /// 每天达标门槛（小时）：按日计费 / 按月数达标天 / 按小时周期闸门
  final double? thresholdHours;
  /// 按月条件：满多少达标天才发放整笔
  final double? thresholdDays;
  /// 适用日类型：0=不限，否则 [WorkDayTypeConstants]
  final int dayTypeFilter;
  /// JSON 数组：按日阶梯津贴（就高择一），见 [AllowanceDailyTierRule]
  final String? tierRulesJson;
  /// 按月条件模式：见 [AllowanceMonthlyConditionMode]
  final int monthlyConditionMode;
  /// JSON 数组：按假别扣减规则，见 [AllowanceLeaveDeductRule]
  final String? leaveDeductRulesJson;
  final String cycleMonth; // 周期月份 (YYYY-MM)
  final int createdAt;
  final int updatedAt;
  final int isDeleted;
  final int syncStatus;

  AllowanceItem({
    String? id,
    required this.itemType,
    required this.name,
    required this.isMonthly,
    required this.amount,
    required this.autoDays,
    this.inputDays,
    this.calcMode = AllowanceCalcMode.fixed,
    this.percent,
    this.baseType = AllowancePercentBase.payable,
    this.customBase,
    this.hoursSource = AllowanceHoursSource.overtime,
    this.customHours,
    this.conditionEnabled = 0,
    this.conditionSource = AllowanceHoursSource.overtime,
    this.thresholdHours,
    this.thresholdDays,
    this.dayTypeFilter = AllowanceDayTypeFilter.all,
    this.tierRulesJson,
    this.monthlyConditionMode = AllowanceMonthlyConditionMode.attendanceDays,
    this.leaveDeductRulesJson,
    required this.cycleMonth,
    int? createdAt,
    int? updatedAt,
    this.isDeleted = 0,
    this.syncStatus = 0,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now().millisecondsSinceEpoch,
        updatedAt = updatedAt ?? DateTime.now().millisecondsSinceEpoch;

  bool get isDailyPayout => isMonthly == AllowancePayoutType.daily;

  bool get isMonthlyPayout => isMonthly == AllowancePayoutType.monthly;

  bool get isHourlyPayout => isMonthly == AllowancePayoutType.hourly;

  /// 按比例仅对「按月扣款」生效；津贴即使脏数据也不会走比例。
  bool get isPercentMode =>
      itemType == 1 &&
      isMonthlyPayout &&
      calcMode == AllowanceCalcMode.percent;

  bool get hasPayoutCondition => conditionEnabled == 1;

  /// 津贴按日 + 条件：按达标天数计费
  bool get usesDailyCondition =>
      itemType == 0 && isDailyPayout && hasPayoutCondition;

  List<AllowanceDailyTierRule> get dailyTierRules =>
      parseDailyTierRules(tierRulesJson);

  bool get usesDailyTierRules =>
      itemType == 0 && isDailyPayout && dailyTierRules.isNotEmpty;

  /// 津贴按月 + 条件（出勤天数或请假扣减）
  bool get usesMonthlyCondition =>
      itemType == 0 && isMonthlyPayout && hasPayoutCondition;

  /// 按月 + 出勤满 N 天发整笔
  bool get usesMonthlyAttendanceCondition =>
      usesMonthlyCondition &&
      monthlyConditionMode == AllowanceMonthlyConditionMode.attendanceDays;

  /// 按月 + 按假别从金额中扣除
  bool get usesMonthlyLeaveDeductCondition =>
      usesMonthlyCondition &&
      monthlyConditionMode == AllowanceMonthlyConditionMode.leaveDeduct;

  List<AllowanceLeaveDeductRule> get leaveDeductRules =>
      parseLeaveDeductRules(leaveDeductRulesJson);

  /// 津贴按小时 + 条件：复用统计时数，达标则单价×时数，否则 0
  bool get usesHourlyCondition =>
      itemType == 0 && isHourlyPayout && hasPayoutCondition;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'item_type': itemType,
      'name': name,
      'is_monthly': isMonthly,
      'amount': amount,
      'auto_days': autoDays,
      'input_days': inputDays,
      'calc_mode': calcMode,
      'percent': percent,
      'base_type': baseType,
      'custom_base': customBase,
      'hours_source': hoursSource,
      'custom_hours': customHours,
      'condition_enabled': conditionEnabled,
      'condition_source': conditionSource,
      'threshold_hours': thresholdHours,
      'threshold_days': thresholdDays,
      'day_type_filter': dayTypeFilter,
      'tier_rules_json': tierRulesJson,
      'monthly_condition_mode': monthlyConditionMode,
      'leave_deduct_rules_json': leaveDeductRulesJson,
      'cycle_month': cycleMonth,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'is_deleted': isDeleted,
      'sync_status': syncStatus,
    };
  }

  factory AllowanceItem.fromMap(Map<String, dynamic> map) {
    return AllowanceItem(
      id: map['id'],
      itemType: map['item_type'] ?? 0,
      name: map['name'],
      isMonthly: map['is_monthly'] ?? AllowancePayoutType.monthly,
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      autoDays: map['auto_days'] ?? 0,
      inputDays: map['input_days'] != null
          ? (map['input_days'] as num).toDouble()
          : null,
      calcMode: map['calc_mode'] ?? AllowanceCalcMode.fixed,
      percent: map['percent'] != null ? (map['percent'] as num).toDouble() : null,
      baseType: map['base_type'] ?? AllowancePercentBase.payable,
      customBase: map['custom_base'] != null
          ? (map['custom_base'] as num).toDouble()
          : null,
      hoursSource: map['hours_source'] ?? AllowanceHoursSource.overtime,
      customHours: map['custom_hours'] != null
          ? (map['custom_hours'] as num).toDouble()
          : null,
      conditionEnabled: map['condition_enabled'] ?? 0,
      conditionSource:
          map['condition_source'] ?? AllowanceHoursSource.overtime,
      thresholdHours: map['threshold_hours'] != null
          ? (map['threshold_hours'] as num).toDouble()
          : null,
      thresholdDays: map['threshold_days'] != null
          ? (map['threshold_days'] as num).toDouble()
          : null,
      dayTypeFilter: map['day_type_filter'] ?? AllowanceDayTypeFilter.all,
      tierRulesJson: map['tier_rules_json'] as String?,
      monthlyConditionMode: map['monthly_condition_mode'] ??
          AllowanceMonthlyConditionMode.attendanceDays,
      leaveDeductRulesJson: map['leave_deduct_rules_json'] as String?,
      cycleMonth: map['cycle_month'],
      createdAt: map['created_at'],
      updatedAt: map['updated_at'],
      isDeleted: map['is_deleted'] ?? 0,
      syncStatus: map['sync_status'] ?? 0,
    );
  }

  static List<AllowanceLeaveDeductRule> parseLeaveDeductRules(String? json) {
    if (json == null || json.trim().isEmpty) return const [];
    try {
      final decoded = jsonDecode(json);
      if (decoded is! List) return const [];
      final rules = <AllowanceLeaveDeductRule>[];
      for (final entry in decoded) {
        if (entry is! Map) continue;
        final map = Map<String, dynamic>.from(entry);
        final type = (map['leave_type'] as num?)?.toInt();
        final amount = (map['amount'] as num?)?.toDouble();
        if (type == null || amount == null || amount <= 0) continue;
        rules.add(AllowanceLeaveDeductRule(leaveType: type, amount: amount));
      }
      return rules;
    } catch (_) {
      return const [];
    }
  }

  static String? encodeLeaveDeductRules(List<AllowanceLeaveDeductRule> rules) {
    final valid = rules.where((r) => r.amount > 0).toList();
    if (valid.isEmpty) return null;
    return jsonEncode(valid.map((e) => e.toJson()).toList());
  }

  /// 周期内按假别扣减合计：同一天同一假别只扣一次。
  static double sumLeaveDeductAmount(
    List<WorkRecord> periodRecords,
    List<AllowanceLeaveDeductRule> rules,
  ) {
    if (rules.isEmpty) return 0;
    final amountByType = <int, double>{
      for (final r in rules) r.leaveType: r.amount,
    };
    final seen = <String>{};
    var total = 0.0;
    for (final r in periodRecords) {
      if (r.isDeleted != 0) continue;
      final leaveType = r.leaveType;
      if (leaveType == null) continue;
      final deduct = amountByType[leaveType];
      if (deduct == null || deduct <= 0) continue;
      final key =
          '${r.date.year}-${r.date.month.toString().padLeft(2, '0')}-${r.date.day.toString().padLeft(2, '0')}-$leaveType';
      if (!seen.add(key)) continue;
      total += deduct;
    }
    return total;
  }

  static int _recordMinutes(WorkRecord r, int source) {
    switch (source) {
      case AllowanceHoursSource.lateNight:
        return r.lateNightDuration ?? 0;
      case AllowanceHoursSource.total:
        return r.duration;
      case AllowanceHoursSource.overtime:
      default:
        return r.overtimeDuration ?? 0;
    }
  }

  /// 从周期记录汇总时数（分钟→小时）。请假记录不计入自动时数。
  static double sumCycleHours(
    List<WorkRecord> periodRecords,
    int hoursSource,
  ) {
    var minutes = 0;
    for (final r in periodRecords) {
      if (r.isDeleted != 0) continue;
      if (r.leaveType != null) continue;
      minutes += _recordMinutes(r, hoursSource);
    }
    return minutes / 60.0;
  }

  static List<AllowanceDailyTierRule> parseDailyTierRules(String? json) {
    if (json == null || json.trim().isEmpty) return const [];
    try {
      final decoded = jsonDecode(json);
      if (decoded is! List) return const [];
      final rules = <AllowanceDailyTierRule>[];
      for (final entry in decoded) {
        if (entry is! Map) continue;
        final map = Map<String, dynamic>.from(entry);
        final h = (map['threshold_hours'] as num?)?.toDouble();
        final a = (map['amount'] as num?)?.toDouble();
        if (h == null || a == null || h <= 0 || a <= 0) continue;
        rules.add(
          AllowanceDailyTierRule(thresholdHours: h, amount: a),
        );
      }
      rules.sort((a, b) => a.thresholdHours.compareTo(b.thresholdHours));
      return rules;
    } catch (_) {
      return const [];
    }
  }

  static String? encodeDailyTierRules(List<AllowanceDailyTierRule> rules) {
    if (rules.isEmpty) return null;
    final sorted = [...rules]
      ..sort((a, b) => a.thresholdHours.compareTo(b.thresholdHours));
    return jsonEncode(sorted.map((e) => e.toJson()).toList());
  }

  /// 按日阶梯：每日取满足门槛中最高一档的定额，再跨日加总。
  static double sumDailyTierExclusiveAmount(
    List<WorkRecord> periodRecords, {
    required List<AllowanceDailyTierRule> tiers,
    required int conditionSource,
    int dayTypeFilter = AllowanceDayTypeFilter.all,
  }) {
    return listDailyTierExclusiveDetails(
      periodRecords,
      tiers: tiers,
      conditionSource: conditionSource,
      dayTypeFilter: dayTypeFilter,
    ).fold<double>(0, (sum, e) => sum + e.amount);
  }

  /// 按日阶梯明细（仅含有发放金额的日期）。
  static List<AllowanceDailyTierDayDetail> listDailyTierExclusiveDetails(
    List<WorkRecord> periodRecords, {
    required List<AllowanceDailyTierRule> tiers,
    required int conditionSource,
    int dayTypeFilter = AllowanceDayTypeFilter.all,
  }) {
    if (tiers.isEmpty) return const [];
    final byDay = <String, List<WorkRecord>>{};
    for (final r in periodRecords) {
      if (r.isDeleted != 0) continue;
      if (r.leaveType != null) continue;
      final key =
          '${r.date.year}-${r.date.month.toString().padLeft(2, '0')}-${r.date.day.toString().padLeft(2, '0')}';
      byDay.putIfAbsent(key, () => []).add(r);
    }

    final dayKeys = byDay.keys.toList()..sort();
    final details = <AllowanceDailyTierDayDetail>[];
    for (final key in dayKeys) {
      final records = byDay[key]!;
      if (dayTypeFilter != AllowanceDayTypeFilter.all) {
        final type =
            records.first.workDayType ?? WorkDayTypeConstants.normalDay;
        if (type != dayTypeFilter) continue;
      }
      var minutes = 0;
      for (final r in records) {
        minutes += _recordMinutes(r, conditionSource);
      }
      final dayHours = minutes / 60.0;
      AllowanceDailyTierRule? picked;
      for (final tier in tiers) {
        if (dayHours >= tier.thresholdHours &&
            (picked == null ||
                tier.thresholdHours > picked.thresholdHours)) {
          picked = tier;
        }
      }
      if (picked == null) continue;
      final parts = key.split('-');
      details.add(
        AllowanceDailyTierDayDetail(
          date: DateTime(
            int.parse(parts[0]),
            int.parse(parts[1]),
            int.parse(parts[2]),
          ),
          hours: dayHours,
          thresholdHours: picked.thresholdHours,
          amount: picked.amount,
        ),
      );
    }
    return details;
  }

  /// 按日 + 单一门槛：达标日明细（每天发固定金额）。
  static List<AllowanceDailyTierDayDetail> listDailyConditionDayDetails(
    List<WorkRecord> periodRecords, {
    required int conditionSource,
    required double thresholdHours,
    required double amount,
    int dayTypeFilter = AllowanceDayTypeFilter.all,
  }) {
    if (thresholdHours <= 0 || amount <= 0) return const [];
    return listDailyTierExclusiveDetails(
      periodRecords,
      tiers: [
        AllowanceDailyTierRule(
          thresholdHours: thresholdHours,
          amount: amount,
        ),
      ],
      conditionSource: conditionSource,
      dayTypeFilter: dayTypeFilter,
    );
  }

  /// 按小时：按日列出统计时数（用于条件明细弹窗）。
  static List<({DateTime date, double hours})> listHourlyDayHoursDetails(
    List<WorkRecord> periodRecords, {
    required int hoursSource,
    int dayTypeFilter = AllowanceDayTypeFilter.all,
  }) {
    final byDay = <String, List<WorkRecord>>{};
    for (final r in periodRecords) {
      if (r.isDeleted != 0) continue;
      if (r.leaveType != null) continue;
      if (dayTypeFilter != AllowanceDayTypeFilter.all) {
        final type = r.workDayType ?? WorkDayTypeConstants.normalDay;
        if (type != dayTypeFilter) continue;
      }
      final key =
          '${r.date.year}-${r.date.month.toString().padLeft(2, '0')}-${r.date.day.toString().padLeft(2, '0')}';
      byDay.putIfAbsent(key, () => []).add(r);
    }
    final dayKeys = byDay.keys.toList()..sort();
    final details = <({DateTime date, double hours})>[];
    for (final key in dayKeys) {
      final records = byDay[key]!;
      var minutes = 0;
      for (final r in records) {
        minutes += _recordMinutes(r, hoursSource);
      }
      if (minutes <= 0) continue;
      final parts = key.split('-');
      details.add((
        date: DateTime(
          int.parse(parts[0]),
          int.parse(parts[1]),
          int.parse(parts[2]),
        ),
        hours: minutes / 60.0,
      ));
    }
    return details;
  }

  /// 按日 + 条件：统计「达标天数」（每个符合条件的日期计 1 天）。
  static int countConditionDays(
    List<WorkRecord> periodRecords, {
    required int conditionSource,
    required double thresholdHours,
    int dayTypeFilter = AllowanceDayTypeFilter.all,
  }) {
    final byDay = <String, List<WorkRecord>>{};
    for (final r in periodRecords) {
      if (r.isDeleted != 0) continue;
      if (r.leaveType != null) continue;
      final key =
          '${r.date.year}-${r.date.month.toString().padLeft(2, '0')}-${r.date.day.toString().padLeft(2, '0')}';
      byDay.putIfAbsent(key, () => []).add(r);
    }

    var count = 0;
    for (final records in byDay.values) {
      if (dayTypeFilter != AllowanceDayTypeFilter.all) {
        final type =
            records.first.workDayType ?? WorkDayTypeConstants.normalDay;
        if (type != dayTypeFilter) continue;
      }
      var minutes = 0;
      for (final r in records) {
        minutes += _recordMinutes(r, conditionSource);
      }
      if (minutes / 60.0 >= thresholdHours) {
        count++;
      }
    }
    return count;
  }

  /// 按月 + 条件：统计出勤天数（有上班记录的日期；不含请假）。
  static int countAttendanceDays(
    List<WorkRecord> periodRecords, {
    int dayTypeFilter = AllowanceDayTypeFilter.all,
  }) {
    final byDay = <String, List<WorkRecord>>{};
    for (final r in periodRecords) {
      if (r.isDeleted != 0) continue;
      if (r.leaveType != null) continue;
      final key =
          '${r.date.year}-${r.date.month.toString().padLeft(2, '0')}-${r.date.day.toString().padLeft(2, '0')}';
      byDay.putIfAbsent(key, () => []).add(r);
    }

    var count = 0;
    for (final records in byDay.values) {
      if (dayTypeFilter != AllowanceDayTypeFilter.all) {
        final type =
            records.first.workDayType ?? WorkDayTypeConstants.normalDay;
        if (type != dayTypeFilter) continue;
      }
      count++;
    }
    return count;
  }

  /// 按小时条件等：周期内符合日类型的时数汇总（小时）。
  static double sumConditionHours(
    List<WorkRecord> periodRecords, {
    required int conditionSource,
    int dayTypeFilter = AllowanceDayTypeFilter.all,
  }) {
    var minutes = 0;
    for (final r in periodRecords) {
      if (r.isDeleted != 0) continue;
      if (r.leaveType != null) continue;
      if (dayTypeFilter != AllowanceDayTypeFilter.all) {
        final type = r.workDayType ?? WorkDayTypeConstants.normalDay;
        if (type != dayTypeFilter) continue;
      }
      minutes += _recordMinutes(r, conditionSource);
    }
    return minutes / 60.0;
  }

  /// 按比例时的计算基数（固定金额模式返回 null）
  double? resolvePercentBase({
    double basicSalary = 0,
    double payableAmount = 0,
  }) {
    if (!isPercentMode) return null;
    switch (baseType) {
      case AllowancePercentBase.basicSalary:
        return basicSalary;
      case AllowancePercentBase.custom:
        return customBase ?? 0;
      case AllowancePercentBase.payable:
      default:
        return payableAmount;
    }
  }

  /// 按小时时实际使用的时数（自定义或周期汇总）
  double resolveHours({
    double overtimeHours = 0,
    double lateNightHours = 0,
    double totalHours = 0,
    List<WorkRecord>? periodRecords,
  }) {
    if (!isHourlyPayout) return 0;
    if (hoursSource == AllowanceHoursSource.custom) {
      return customHours ?? 0;
    }
    // 有发放条件时按适用日过滤后汇总（与门槛判断同一套时数）
    if (usesHourlyCondition && periodRecords != null) {
      return sumConditionHours(
        periodRecords,
        conditionSource: hoursSource,
        dayTypeFilter: dayTypeFilter,
      );
    }
    switch (hoursSource) {
      case AllowanceHoursSource.lateNight:
        return lateNightHours;
      case AllowanceHoursSource.total:
        return totalHours;
      case AllowanceHoursSource.overtime:
      default:
        return overtimeHours;
    }
  }

  /// 计算最终金额。按比例 / 按小时 / 发放条件用当前周期数据实时算。
  double calculateFinalAmount({
    int workDays = 0,
    double basicSalary = 0,
    double payableAmount = 0,
    double overtimeHours = 0,
    double lateNightHours = 0,
    double totalHours = 0,
    List<WorkRecord>? periodRecords,
  }) {
    if (isPercentMode) {
      final rate = (percent ?? 0) / 100.0;
      final base = resolvePercentBase(
            basicSalary: basicSalary,
            payableAmount: payableAmount,
          ) ??
          0;
      return base * rate;
    }
    if (isHourlyPayout) {
      final hours = resolveHours(
        overtimeHours: overtimeHours,
        lateNightHours: lateNightHours,
        totalHours: totalHours,
        periodRecords: periodRecords,
      );
      if (usesHourlyCondition) {
        final threshold = thresholdHours ?? 0;
        if (threshold <= 0) return 0;
        if (hours < threshold) return 0;
      }
      return amount * hours;
    }
    // 按月 + 条件：出勤满 N 天 / 按假别扣除（互斥）
    if (usesMonthlyCondition) {
      if (periodRecords == null) return 0;
      if (usesMonthlyLeaveDeductCondition) {
        final rules = leaveDeductRules;
        if (rules.isEmpty) return amount;
        final deduct = sumLeaveDeductAmount(periodRecords, rules);
        final paid = amount - deduct;
        return paid > 0 ? paid : 0;
      }
      final dayThreshold = thresholdDays ?? 0;
      if (dayThreshold <= 0) return 0;
      final days = countAttendanceDays(
        periodRecords,
        dayTypeFilter: dayTypeFilter,
      );
      return days >= dayThreshold ? amount : 0;
    }
    if (isMonthlyPayout) {
      return amount;
    }
    // 按日 + 条件：阶梯就高择一，或达标天数 × 金额
    if (usesDailyCondition) {
      if (periodRecords == null) return 0;
      if (usesDailyTierRules) {
        return sumDailyTierExclusiveAmount(
          periodRecords,
          tiers: dailyTierRules,
          conditionSource: conditionSource,
          dayTypeFilter: dayTypeFilter,
        );
      }
      final threshold = thresholdHours ?? 0;
      if (threshold <= 0) return 0;
      final days = countConditionDays(
        periodRecords,
        conditionSource: conditionSource,
        thresholdHours: threshold,
        dayTypeFilter: dayTypeFilter,
      );
      return amount * days;
    }
    // 按日（无条件）
    final days = autoDays == 1 ? workDays.toDouble() : (inputDays ?? 0.0);
    return amount * days;
  }
}
