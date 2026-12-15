import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';

import '../db/pref_helper.dart';
import '../models/work_record.dart';
import '../utils/money_format_helper.dart';
import '../utils/number_format_helper.dart';
import 'overtime_overview_row.dart';
import 'threshold_cycle_stats.dart';
import '../utils/work_day_type_constants.dart';
import '../utils/work_system_constants.dart';
import '../widgets/add_work_dialog_hourly.dart';
import '../widgets/add_work_dialog_overtime.dart';
import '../widgets/add_work_dialog_total.dart';
import '../widgets/add_work_dialog_monthly_threshold.dart';
import '../widgets/work_system_page.dart';
import '../widgets/switch_work_system_dialog.dart' as switch_dialog;

/// 地区模块抽象基类。
/// 每个地区（TW、HK、JP 等）实现此类，提供该地区特有的业务规则。
abstract class RegionModule {
  // === 基础信息 ===

  /// 金额**展示**规则（locale、货币符号/代码、小数位等；仅 [formatMoney]）。
  /// 新增国家：实现 [RegionModule] 并配置 [moneyFormatPolicy] 即可。
  MoneyFormatPolicy get moneyFormatPolicy;

  String get currencySymbol => moneyFormatPolicy.currencySymbol;

  /// ISO 4217 币种代码（JPY / TWD 等）。
  String get currencyCode => moneyFormatPolicy.currencyCode;

  /// 按当前国家/地区规则格式化金额（仅展示）；默认带货币符号。
  String formatMoney(double amount, {bool includeSymbol = true}) =>
      MoneyFormatHelper.format(
        amount,
        moneyFormatPolicy,
        includeSymbol: includeSymbol,
      );

  /// 时薪等费率：带货币符号，保留输入精度，不按展示规则取整。
  String formatRate(double amount) =>
      '$currencySymbol${formatMoneyForInput(amount)}';

  /// 输入/存储用：小数位跟随 [MoneyFormatPolicy.valueFractionDigits]。
  String formatMoneyForInput(double amount) =>
      MoneyFormatHelper.formatForInput(amount, policy: moneyFormatPolicy);

  /// 输入/存储/算薪取整。
  double roundMoney(double amount) =>
      MoneyFormatHelper.roundAmount(amount, policy: moneyFormatPolicy);

  double get standardHoursPerDay;

  // === 默认扣项/津贴 ===
  //
  // 各国可在模块中配置种子列表；返回空列表表示不预置，由用户自行添加。

  List<Map<String, dynamic>> get defaultDeductionItems;

  List<Map<String, dynamic>> get defaultAllowanceItems;

  // === 假日判断 ===

  bool isHoliday(DateTime date);

  // === 工作日类型检测（每个地区自己实现，规则不同）===

  Future<int> detectWorkDayType(
      DateTime date, Map<String, dynamic> salaryConfig);

  // === 初始化（加载假日数据等地区资源）===

  Future<void> initialize();

  /// 设置页等运行时变更后刷新内存中的计算参数（JP 加班倍率等）。
  /// 默认无操作；各地区按需重写。
  Future<void> refreshRuntimeSettings() async {}

  /// 用户切换到其他国家时调用（此时 [RegionFactory.current] 已是新国家）。
  Future<void> onCountryLeaving() async {}

  /// 用户进入某国家时调用（切换完成后或首次 [initialize] 前）。
  Future<void> onCountryEntering() async {}

  // === 薪资计算（各地区劳动法规则不同）===

  /// 时薪制：计算工资和加班费
  /// [lateNightHours] 深夜劳动时长（小时），JP / KO 等地区使用
  /// [record] / [date] 供 JP/KO 周40h池、月60h池去重（编辑中记录）
  /// [jobId] / [jobName] 池按工作隔离：优先 jobId，缺失时回退 jobName
  Map<String, dynamic> calculateHourlyWage({
    required int workDayType,
    required double totalHours,
    required double agreedHourlyWage,
    double? overtimeBaseHourlyWage,
    double normalHours = 8.0,
    double lateNightHours = 0.0,
    WorkRecord? record,
    DateTime? date,
    String? jobId,
    String? jobName,
  });

  /// 月薪制 / 综合工时制：计算加班费
  /// [lateNightHours] 深夜劳动时长（小时），JP / KO 等地区使用
  /// [jobId] / [jobName] 池按工作隔离：优先 jobId，缺失时回退 jobName（月薪公司名等）
  Map<String, dynamic> calculateMonthlyOvertime({
    required int workDayType,
    required double totalHours,
    required double hourlySalary,
    double normalHours = 8.0,
    bool isEmergency = false,
    double lateNightHours = 0.0,
    WorkRecord? record,
    DateTime? date,
    String? jobId,
    String? jobName,
  });

  /// 月度加班计算模式：当月超出规定工时的加班费（各国规则不同）
  ///
  /// [overtimeHours] 当月加班时数（总工时 − 当月规定工时，已 ≥ 0）
  /// [monthRecords] 当月工时记录，供各地区按日出勤类型等细分计算
  ///
  /// 返回 Map 至少包含：
  /// - `overtimeWage`: 加班费
  /// - `overtimeWageFormula`: 计算公式说明
  Map<String, dynamic> calculateMonthlyThresholdOvertime({
    required int year,
    required int month,
    required double overtimeHours,
    required double hourlySalary,
    required List<WorkRecord> monthRecords,
    double contractHours = 0.0,
  });

  /// 月薪制加班规则说明（各地区劳动法不同）
  String getMonthlyOvertimeRuleDescription(
      BuildContext context, int workDayType,
      {bool isEmergency = false});

  /// 是否支持紧急出勤功能（各地区劳动法不同）
  bool get supportsEmergencyAttendance;

  /// 是否支持深夜劳动补贴字段（JP / KO / 合约制等）
  bool get supportsLateNightOvertime => false;

  /// 当前记录/工作是否应展示深夜字段。
  /// 合约制：[nightPremiumEnabled] 为 true 才开启；JP/KO 等同 [supportsLateNightOvertime]。
  bool isLateNightOvertimeEnabled({String? jobId, String? jobName}) =>
      supportsLateNightOvertime;

  /// 深夜时段（可按工作覆盖）。默认同 [lateNightWindowMinutes]。
  ({int startMinutes, int endMinutes}) lateNightWindowMinutesFor({
    String? jobId,
    String? jobName,
  }) =>
      lateNightWindowMinutes;

  /// 录入弹窗 · 深夜劳动时长字段标签。
  String getLateNightWorkFieldLabel(BuildContext context) =>
      lateNightWorkFieldLabel;

  /// 无 BuildContext 时的兜底标签（固定本国语言等）。
  String get lateNightWorkFieldLabel => '';

  /// 深夜时段（当天 0 点起的分钟数）。默认定 22:00–05:00（跨午夜）。
  ({int startMinutes, int endMinutes}) get lateNightWindowMinutes =>
      (startMinutes: 22 * 60, endMinutes: 5 * 60);

  /// 周期内加班总览：各国自行分类，返回展示用行（类目文案 / 时数 / 金额）。
  List<OvertimeOverviewRow> buildOvertimeOverview(
    BuildContext context, {
    required List<WorkRecord> records,
    required int systemType,
  }) =>
      const [];

  /// 周期内加班「按倍率」总览。默认空；有数据时统计页加班概览可切换查看。
  List<OvertimeOverviewRow> buildOvertimeRateOverview(
    BuildContext context, {
    required List<WorkRecord> records,
    required int systemType,
  }) =>
      const [];

  /// Flex（月度阈值）模式加班总览：各国按自己的 threshold 统计结果映射为展示行。
  List<OvertimeOverviewRow> buildThresholdOvertimeOverview(
    ThresholdCycleStats stats,
  ) =>
      const [];

  /// Flex 模式统计页主卡片（日本変形労働時間制等）。
  Widget buildThresholdStatisticsCard(
    BuildContext context, {
    required ThresholdCycleStats stats,
    required List<OvertimeOverviewRow> overviewRows,
  }) =>
      const SizedBox.shrink();

  /// 根据总工时（分钟）计算应扣除的休息时间（分钟），各地区按法定规则实现
  int calculateBreakMinutes(int totalMinutes);

  /// 时薪制：加班分钟数。
  ///
  /// [date] / [record] / [jobId] / [jobName] 供美国等按工作周聚合的地区使用；
  /// 其他国家可忽略。
  int calculateHourlyOvertimeMinutes({
    required int workDayType,
    required int durationMinutes,
    double normalHours = 8.0,
    WorkRecord? record,
    DateTime? date,
    String? jobId,
    String? jobName,
  }) {
    final normalMinutes = (normalHours * 60).round();
    return (durationMinutes - normalMinutes).clamp(0, durationMinutes);
  }

  /// 时薪制加班规则说明（各地区劳动法不同）。
  /// [jobId]/[jobName] 有值时按该工作倍率生成文案，与 [calculateHourlyWage] 一致。
  String getHourlyOvertimeRuleDescription(
    BuildContext context,
    int workDayType, {
    String? jobId,
    String? jobName,
  });

  /// 深夜 / 夜更加给规则说明（合约制等）；默认无单独说明。
  String getLateNightOvertimeRuleDescription(BuildContext context) => '';

  /// 薪资明细弹窗是否显示「计算规则 / 日期类型」选择。
  /// 加班与日期类型无关的地区（如美国）应返回 false。
  bool get wageDialogShowsWorkDayType => true;

  /// 记工弹窗默认是否显示日期类型（prefs 未写入时）。
  bool get defaultShowWorkDayType => true;

  /// 是否支持小费字段（目前仅美国）。
  bool get supportsTipField => false;

  /// 是否支持「根据下班时间自动计算加班」。
  /// 美国等按周工时池算加班的地区应关闭，避免与当地规则冲突。
  bool get supportsOvertimeByEndTime => true;

  /// 记工弹窗默认是否显示小费（prefs 未写入时；美国时薪为 true）。
  bool get defaultShowTip => false;

  /// 是否支持特别休假（特休）。仅台湾为 true。
  bool get supportsSpecialLeave => false;

  /// 是否支持加班换补休。仅台湾为 true。
  bool get supportsCompensatoryLeave => false;

  /// 请假类型展示名。默认走 l10n；美国等可覆盖为本地常用说法（如 PTO）。
  String leaveTypeLabel(AppLocalizations l10n, int? leaveType) {
    switch (leaveType) {
      case 1:
        return l10n.leavePaid;
      case 2:
        return l10n.leavePersonal;
      case 3:
        return l10n.leaveSick;
      case 4:
        return l10n.leaveOther;
      case 5:
        return l10n.leaveSpecial;
      case 6:
        return l10n.leaveCompensatory;
      default:
        return '';
    }
  }

  // === 工作日类型定义（各国初始化一次，所有文案统一来源）===

  /// 该国所有日类型的完整定义，子类必须实现。
  List<WorkDayTypeDef> get workDayTypeDefs;

  /// 每周排班的默认值 {星期几(1-7): WorkDayTypeConstants}
  Map<int, int> get defaultWeekdayTypeMap;

  /// 薪资设置页（各地区独立实现）。
  /// [isNewJob] 为 true 时进入「换工作」空白设定页。
  Widget buildSalarySettingsPage({bool isNewJob = false});

  /// 时薪制 / 月薪制共用的薪资规则区（加班费率等）
  /// 月薪薪资设定页使用；时薪工作费率在工作详情页编辑。
  Widget buildSalaryCommonSection(BuildContext context);

  /// 时薪工作默认加班费率字段（写入 job map）。
  Map<String, dynamic> defaultJobOvertimeRatesFields() => const {};

  /// 时薪工作详情页：编辑该工作的加班费率。返回 null 表示该地区无可配费率 UI。
  Widget? buildJobOvertimeRatesEditor({
    required Map<String, dynamic> jobRatesFields,
    required ValueChanged<Map<String, dynamic>> onChanged,
  }) =>
      null;

  /// 为 true 时，[buildJobOvertimeRatesEditor] 自带完整区块标题，编辑页不再套一层 section 标题。
  bool get jobOvertimeRatesEditorHasOwnSection => false;

  /// 为缺少 overtimeRates 的工作补全（从全局 prefs 或法定默认）。
  Future<({List<Map<String, dynamic>> jobs, bool changed})>
      ensureJobOvertimeRates(List<Map<String, dynamic>> jobs) async =>
          (jobs: jobs, changed: false);

  Widget buildWorkSystemPage() => const WorkSystemPage();

  Future<void> showSwitchWorkSystemDialog(BuildContext context) =>
      switch_dialog.showSwitchWorkSystemDialog(context);

  Widget buildAddWorkDialog({
    required int workSystemType,
    DateTime? initialDate,
    WorkRecord? record,
    TimeOfDay? initialEndTime,
    bool loadClockInFromPrefs = false,
  }) {
    switch (workSystemType) {
      case WorkSystemConstants.hourlyWage:
        return AddWorkDialogHourly(
          initialDate: initialDate,
          record: record,
          initialEndTime: initialEndTime,
          loadClockInFromPrefs: loadClockInFromPrefs,
        );
      case WorkSystemConstants.fullTimeRecord:
        return AddWorkDialogTotal(
          initialDate: initialDate,
          record: record,
          initialEndTime: initialEndTime,
          loadClockInFromPrefs: loadClockInFromPrefs,
        );
      case WorkSystemConstants.monthlyThresholdOvertime:
        return AddWorkDialogMonthlyThreshold(
          initialDate: initialDate,
          record: record,
          initialEndTime: initialEndTime,
          loadClockInFromPrefs: loadClockInFromPrefs,
        );
      case WorkSystemConstants.monthlySalaryOvertimeOnly:
      default:
        return AddWorkDialogOvertime(
          initialDate: initialDate,
          record: record,
          initialEndTime: initialEndTime,
          loadClockInFromPrefs: loadClockInFromPrefs,
        );
    }
  }

  /// 当前地区支持的工时制度（切换弹窗等 UI 按此过滤）。
  List<int> get supportedWorkSystemTypes;

  /// 当前地区默认工时制度。
  int get defaultWorkSystemType =>
      WorkSystemConstants.monthlySalaryOvertimeOnly;

  /// 若 [type] 在当前地区不可用，回退到 [defaultWorkSystemType]。
  int normalizeWorkSystemType(int type) =>
      supportedWorkSystemTypes.contains(type) ? type : defaultWorkSystemType;

  /// 工时制度一句话说明（各国法规不同，由各地区模块取对应 l10n）。
  String getWorkSystemDescription(BuildContext context, int workSystemType);

  /// 记加班模式：根据加班时长推算总工时（用于传给薪资计算）
  /// 默认：平日 = 加班 + 正常工时，非平日 = 全算加班（各国通用）
  double overtimeHoursToTotalHours({
    required int workDayType,
    required double overtimeHours,
    double normalHours = 8.0,
  }) {
    if (workDayType == WorkDayTypeConstants.normalDay) {
      return overtimeHours + normalHours;
    }
    return overtimeHours;
  }

  /// 未填写时按日类型的默认应上班：平日 [standardHoursPerDay]，休息日/公休/例假 0。
  double defaultRequiredHoursFor(int workDayType) {
    if (workDayType == WorkDayTypeConstants.normalDay) {
      return standardHoursPerDay;
    }
    return 0.0;
  }

  /// 有效应上班：填了几小时用几小时，没填用 [defaultRequiredHoursFor]。
  double getRequiredHours({
    required int workDayType,
    double? hours,
  }) {
    if (hours != null) return NumberFormatHelper.roundHours(hours);
    return defaultRequiredHoursFor(workDayType);
  }

  /// 应上班写入数据库的分钟数；与默认相同则不存。
  int? saveRequiredHours({
    required int workDayType,
    double? hours,
  }) {
    if (hours == null) return null;
    final h = NumberFormatHelper.roundHours(hours);
    if (h == defaultRequiredHoursFor(workDayType)) return null;
    return (h * 60).round();
  }

  /// 综合工时：加班时长 = 总工时 − 应上班（所有日类型相同）。
  ///
  /// [date] / [record] / [jobId] / [jobName] 供美国等按工作周聚合的地区使用；
  /// 其他国家可忽略。
  double calculateOvertimeHoursFromTotal({
    required int workDayType,
    required double totalWorkHours,
    double normalHours = 8.0,
    WorkRecord? record,
    DateTime? date,
    String? jobId,
    String? jobName,
  }) {
    if (totalWorkHours <= normalHours) return 0.0;
    return totalWorkHours - normalHours;
  }

  /// value → label（由 workDayTypeDefs 推导，子类无需重写）
  String getWorkDayTypeLabel(BuildContext context, int type) => workDayTypeDefs
      .firstWhere((d) => d.value == type,
          orElse: () =>
              const WorkDayTypeDef(value: -1, label: '', overtimeLabel: ''))
      .label;

  /// value → overtimeLabel（由 workDayTypeDefs 推导，子类无需重写）
  String getOvertimeLabel(BuildContext context, int? type) => workDayTypeDefs
      .firstWhere((d) => d.value == (type ?? -1),
          orElse: () =>
              const WorkDayTypeDef(value: -1, label: '', overtimeLabel: ''))
      .overtimeLabel;

  /// 全部日类型列表，用于记录/日历选择器（由 workDayTypeDefs 推导）
  List<Map<String, dynamic>> getWorkDayTypes(BuildContext context) =>
      workDayTypeDefs.map((d) => {'value': d.value, 'label': d.label}).toList();

  /// 当日类型「？」说明（默认用 [WorkDayTypeDef.helpText]；合约制可覆盖）。
  List<WorkDayTypeHelpItem> workDayTypeHelpItems(BuildContext context) {
    return [
      for (final d in workDayTypeDefs)
        if (d.helpText.trim().isNotEmpty)
          WorkDayTypeHelpItem(
            label: getWorkDayTypeLabel(context, d.value),
            helpText: d.helpText.trim(),
          ),
    ];
  }

  /// 周期展示用加班收入（含地区固定残業等；默认仅返回割増分）。
  double displayCycleOvertimeIncome({
    required List<WorkRecord> periodRecords,
    required int systemType,
    required double premiumOvertimeIncome,
  }) =>
      premiumOvertimeIncome;

  /// 异步版：周期无记录时仍可按当前设置补全（如日本固定残業）。
  Future<double> displayCycleOvertimeIncomeAsync({
    required List<WorkRecord> periodRecords,
    required int systemType,
    required double premiumOvertimeIncome,
  }) async =>
      premiumOvertimeIncome;

  /// 时薪制周期补充收入标签（如韩国 주휴수당）；默认空。
  String get hourlyCycleSupplementOverviewLabel => '';

  /// 时薪制周期补充收入（如韩国周休津贴）。默认无。
  /// [jobIdFilter] 优先按工作 id 过滤；[jobNameFilter] 仅在无 id 时兜底。
  Future<({double income, double hours})> calculateHourlyCycleSupplement({
    required List<WorkRecord> periodRecords,
    required DateTime cycleStart,
    required DateTime cycleEnd,
    String? jobIdFilter,
    String? jobNameFilter,
  }) async =>
      (income: 0.0, hours: 0.0);

  /// 周期内自动计算的补贴项（如韩国 주휴수당），并入薪资明细补贴区。
  Future<List<Map<String, dynamic>>> buildAutoAllowanceItemsForCycle({
    required List<WorkRecord> periodRecords,
    required int systemType,
    required DateTime cycleStart,
    required DateTime cycleEnd,
  }) async =>
      const [];

  /// 変形労働時間制周期统计（日本区实现；默认返回空摘要）。
  ThresholdCycleStats calculateThresholdCycleStats({
    required List<WorkRecord> periodRecords,
    required Map<String, dynamic> salaryConfig,
  }) =>
      ThresholdCycleStats.empty;

  /// Flex 模式日历日详情（日本変形労働時間制等）。
  Future<void> showThresholdDayDetailForDate({
    required BuildContext context,
    required PrefHelper prefHelper,
    required DateTime date,
    required List<WorkRecord> sourceRecords,
    required Future<void> Function() onDataChanged,
  }) async {}

  /// 保存记录前写入地区薪资快照（日本固定残業等）。
  Future<void> stampSalarySnapshotOnRecord(WorkRecord record) async {}

  // === UI 页面工厂（各地区页面不同）===

  /// 周排班 UI 可手动指定的类型（排除 isWeeklyAssignable == false 的节假日）
  List<Map<String, dynamic>> getWeeklyDayTypeOptions(BuildContext context) =>
      workDayTypeDefs
          .where((d) => d.isWeeklyAssignable)
          .map((d) => {'value': d.value, 'label': d.label})
          .toList();
}
