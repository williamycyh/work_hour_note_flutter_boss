import '../../utils/work_day_type_constants.dart';
import 'us_overtime_rates.dart';

/// 美国区固定英文文案（不随 App 语言翻译）。
class UsLabels {
  UsLabels._();

  static int normalizeWorkDayType(int workDayType) =>
      workDayType == WorkDayTypeConstants.mandatoryOff
          ? WorkDayTypeConstants.scheduledOff
          : workDayType;

  static const dayTypeNormal = 'Workday';
  static const dayTypeRest = 'Day off';
  static const dayTypeHoliday = 'Public holiday';

  static const dayTypeHelpNormal = 'A regular workday';
  static const dayTypeHelpRest = 'Your usual day off (e.g. Saturday or Sunday)';
  static const dayTypeHelpHoliday = 'A public holiday or company holiday';

  static const overtimeLabelNormal = 'Overtime';
  static const overtimeLabelRest = 'Day-off overtime';
  static const overtimeLabelHoliday = 'Holiday overtime';

  /// 统计概览：按倍率拆分（California 常见 1.5× / 2.0×）
  static String overtimeAtRate(double rate) =>
      '${UsOvertimeRates.formulaToken(rate)} $rateMultiplierUnit OT';
  static const overtimeWeeklyUpgrade = 'Weekly OT (after 40h)';

  static const leavePto = 'PTO';
  static const leaveUnpaid = 'Unpaid Leave';
  static const leaveSick = 'Sick Leave';
  static const leaveOther = 'Other Leave';

  // —— 首次引导（美国固定英文，不跟 App 语言翻译）——
  static const onboardingTitle0 = 'Salary (OT only)';
  static const onboardingDesc0 =
      'Salaried nonexempt: track overtime pay under FLSA or California rules';
  static const onboardingTitle1 = 'Salary (full time record)';
  static const onboardingDesc1 =
      'Log full workdays; overtime follows Federal or California rules';
  static const onboardingTitle2 = 'Hourly or day rate';
  static const onboardingDesc2 =
      'Paid by the hour or by the day — track hours, overtime, tips, and total pay';

  static const onboarding2Title0 = 'Just record overtime';
  static const onboarding2Desc0 =
      'Skip clock-in/out. Enter overtime hours and get OT pay quickly.';
  static const onboarding2Title1 = 'Record clock-in / clock-out';
  static const onboarding2Desc1 =
      'Auto-calculates hours and overtime. Good for matching a time clock.';
  static const onboarding2Title2 = 'Record daily total hours';
  static const onboarding2Desc2 =
      'Enter how many hours you worked today. Good for shifts or quick logging.';

  static const rateSectionTitle = 'Overtime rules';
  static const rateSectionHint =
      'Defaults follow FLSA (Federal) or California Labor Code §510. '
      'Change only if your employer uses different rates.';

  static const ruleFederal = 'Federal (FLSA)';
  static const ruleCalifornia = 'California';
  static const ruleTitle = 'Which rules?';

  static const rateWeeklyOt = 'Weekly overtime rate (after 40h)';
  static const rateDailyOt = 'Daily overtime rate (after 8h)';
  static const rateDailyDouble = 'Daily double time (after 12h)';
  static const rateSeventhOt = '7th consecutive day — first 8h';
  static const rateSeventhDouble = '7th consecutive day — after 8h';
  /// 对齐日/台：数字后跟文字单位（倍 → times），不用光秃秃的 "×"。
  static const rateMultiplierUnit = 'times';

  static const workweekSunday = 'Week starts Sunday';
  static const workweekMonday = 'Week starts Monday';

  static String _rate(double rate) => UsOvertimeRates.formulaToken(rate);

  static String hourlySalaryAutoCalcHint({
    required String monthly,
    required String hourly,
  }) =>
      'From monthly $monthly → about $hourly / hour '
      '(monthly × 12 ÷ 52 ÷ 40). Nonexempt only.';

  static String ruleHint(UsOvertimeRates rates) {
    if (rates.rule == UsOtRule.federal) {
      return 'Federal: overtime after '
          '${UsOvertimeRates.formulaToken(rates.weeklyThresholdHours)}h / week '
          'at ${_rate(rates.weeklyOtRate)} $rateMultiplierUnit. '
          'No daily overtime.';
    }
    return 'California: daily OT after '
        '${UsOvertimeRates.formulaToken(rates.dailyOtAfterHours)}h '
        '(${_rate(rates.dailyOtRate)} $rateMultiplierUnit), '
        'double after '
        '${UsOvertimeRates.formulaToken(rates.dailyDoubleAfterHours)}h '
        '(${_rate(rates.dailyDoubleRate)} $rateMultiplierUnit); '
        '7th consecutive workday premiums; '
        'weekly OT after '
        '${UsOvertimeRates.formulaToken(rates.weeklyThresholdHours)}h '
        '(no stacking on the same hour).';
  }

  static String monthlyFormula(UsOvertimeRates rates) => ruleHint(rates);

  static String hourlyRule(UsOvertimeRates rates) => ruleHint(rates);
}
