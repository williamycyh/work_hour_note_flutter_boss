import '../../utils/work_day_type_constants.dart';
import 'sg_overtime_rates.dart';

/// 新加坡区固定文案（英文；用 8 小时举例）。
///
/// Off day 使用 [WorkDayTypeConstants.mandatoryOff]（仅本区语义）。
class SgLabels {
  SgLabels._();

  /// 不折叠 Off day(4)；与 ID 不同。
  static int normalizeWorkDayType(int workDayType) => workDayType;

  static const dayTypeNormal = 'Working day';
  static const dayTypeOff = 'Off day';
  static const dayTypeRest = 'Rest day';
  static const dayTypeHoliday = 'Public holiday';

  static const dayTypeHelpNormal = 'A normal working day';
  static const dayTypeHelpOff =
      'A day off that is not your weekly rest day (e.g. Saturday if you work Mon–Fri)';
  static const dayTypeHelpRest = 'Your weekly rest day (often Sunday)';
  static const dayTypeHelpHoliday = 'A Singapore public holiday';

  static const overtimeLabelNormal = 'Weekday OT';
  static const overtimeLabelOff = 'Off day pay';
  static const overtimeLabelRest = 'Rest day pay';
  static const overtimeLabelHoliday = 'Public holiday pay';

  static const rateSectionTitle = 'Pay rates';
  static const rateSectionHint =
      'Defaults follow MOM rules (example: 8 required hours). '
      'Tap a row to change. “Daily wage” = Daily basic rate on your salary page.';

  static const rateWeekdayTitle = 'Working day';
  static const rateWeekdaySubtitle =
      'A normal workday. Only time after the required hours is overtime.';
  static const rateWeekdayOt = 'Overtime after 8 hours';

  static const rateOffTitle = 'Off day';
  static const rateOffSubtitle =
      'A day off that is not your weekly rest day '
      '(e.g. Saturday if you work Mon–Fri). Every hour uses this rate.';
  static const rateOffOt = 'Every hour worked';

  static const rateRestTitle = 'Rest day (weekly rest)';
  static const rateRestSubtitle =
      'Usually Sunday. Pay uses your daily wage, not hourly × 8. '
      '“4 hours” = half of an 8-hour required day.';

  static const rateRestUpToHalf = 'Work 4 hours or less';
  static const rateRestMoreThanHalf = 'Work more than 4 hours';
  static const rateRestBeyond = 'Each hour after 8 hours';

  static const rateHolidayTitle = 'Public holiday';
  static const rateHolidaySubtitle =
      'Working on a PH: you get extra daily wage, '
      'plus overtime for hours after the required day.';
  static const rateHolidayExtra = 'Extra daily wage for working';
  static const rateHolidayBeyond = 'Each hour after 8 hours';

  /// e.g. 1.5 × hourly wage
  static const rateMultiplierUnit = '× hourly wage';
  /// e.g. 1 × daily wage (= one day's pay)
  static const rateDaysUnit = '× daily wage';

  static const weeklyDaysLabel = 'Working days per week';
  static const dailySalaryLabel = 'Daily basic rate';
  static const dailySalaryEditableHint = 'You can edit this value.';
  static const weeklyDaysHint =
      'Used for auto daily rate: monthly × 12 ÷ (52 × 5).';

  static String _d(double rate) => SgOvertimeRates.formulaToken(rate);

  static String monthlyFormula(
    int workDayType, {
    SgOvertimeRates rates = SgOvertimeRates.legalDefaults,
  }) {
    switch (normalizeWorkDayType(workDayType)) {
      case WorkDayTypeConstants.normalDay:
        return 'Working day: after required hours, overtime = '
            '${_d(rates.weekdayOtRate)} × hourly wage';
      case WorkDayTypeConstants.mandatoryOff:
        return 'Off day: every hour = '
            '${_d(rates.offDayOtRate)} × hourly wage';
      case WorkDayTypeConstants.scheduledOff:
        return 'Rest day: ≤ half day → ${_d(rates.restUpToHalfDays)} × daily wage; '
            'more than half → ${_d(rates.restMoreThanHalfDays)} × daily wage; '
            'after required hours → ${_d(rates.restBeyondOtRate)} × hourly wage';
      case WorkDayTypeConstants.publicHoliday:
        return 'Public holiday: +${_d(rates.holidayExtraDays)} × daily wage, '
            'then after required hours → ${_d(rates.holidayBeyondOtRate)} × hourly wage';
      default:
        return '';
    }
  }

  static String hourlyRule(
    int workDayType, {
    SgOvertimeRates rates = SgOvertimeRates.legalDefaults,
  }) {
    switch (normalizeWorkDayType(workDayType)) {
      case WorkDayTypeConstants.publicHoliday:
        return 'Public holiday (hourly job): hours × hourly wage + '
            '${_d(rates.holidayExtraDays)} × daily wage + '
            'after required hours → ${_d(rates.holidayBeyondOtRate)} × hourly wage';
      default:
        return monthlyFormula(workDayType, rates: rates);
    }
  }

  static String hourlySalaryAutoCalcHint({
    required String monthly,
    required String hourly,
  }) =>
      'Hourly ≈ $monthly × 12 ÷ (52 × 44) = $hourly';

  static String dailySalaryAutoCalcHint({
    required String monthly,
    required String daily,
  }) =>
      'Daily ≈ $monthly × 12 ÷ (52 × 5) = $daily';

  static String dailyFromHourlyAutoHint({
    required String hourly,
    required String daily,
  }) =>
      'Daily ≈ $hourly × 8 = $daily';

  static String jobDailyFromHourlyHint(String hourly, String daily) =>
      'Daily ≈ $hourly × 8 = $daily. You can edit this value.';
}
