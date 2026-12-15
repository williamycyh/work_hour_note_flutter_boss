import '../../utils/work_day_type_constants.dart';
import 'tw_overtime_rates.dart';

/// 台湾区固定繁体中文文案（劳基法术语等，不随 App 语言切换）。
class TwLabels {
  TwLabels._();

  // ── 设置页 · 加班费标准 ──

  static const rateSectionTitle = '加班費計算基準(依勞基法)';
  static const rateSectionHint = '可自行調整倍率；未修改時與原先計算方式相同。（月薪制使用）';
  static const rateSectionHintHourlyJob =
      '此為本工作專用倍率，僅影響時薪制該工作的加班計算。';

  static const rateTypeWeekday = '平日加班';
  static const rateNormalWithin2 = '前2小時內';
  static const rateNormal3to4 = '第3小時起';

  static const rateTypeRestDay = '休息日加班';
  static const rateRest1to2 = '前1-2小時';
  static const rateRest3to8 = '第3-8小時';
  static const rateRest9to12 = '第9小時起';

  static const rateTypeHoliday = '國定假日加班';
  static const rateHolidayWithin8h = '8小時以內：加給一日薪資';
  static const rateHoliday9to10 = '第9-10小時';
  static const rateHoliday11to12 = '第11小時起';

  static const rateTypeStatutory = '例假日加班';
  static const rateStatutoryWithin8h = '8小時內：一日薪資 + 補假一天';
  static const rateStatutory9to10 = '第9-10小時（月薪）';
  static const rateStatutory11to12 = '第11小時起（月薪）';
  static const rateHourlyStatutoryAfter8 = '時薪制例假超8小時';

  static const rateTypeEmergency = '天災事變緊急出勤';
  static const rateEmergencyWeekday = '平日加班';
  static const rateEmergencyHolidayAfter8 = '國定假日超8小時';
  static const rateEmergencyStatutoryAfter8 = '例假日超8小時';

  static const rateMultiplierUnit = '倍';

  /// 统计「按倍率」：国定假日/例假日前 8 小时加发（非倍率档）。
  static const rateBreakdownHolidayFlat = '國定假日加發';
  static const rateBreakdownStatutoryFlat = '例假日加發';

  static String rateBreakdownMultiplier(double rate) =>
      '${TwOvertimeRates.displayToken(rate)} $rateMultiplierUnit';

  static String _d(double rate) => TwOvertimeRates.displayToken(rate);

  // ── 录入页 · 月薪/综合工时公式说明 ──

  static String monthlyFormula(
    int workDayType, {
    TwOvertimeRates rates = TwOvertimeRates.legalDefaults,
    bool isEmergency = false,
  }) {
    if (isEmergency) {
      switch (workDayType) {
        case WorkDayTypeConstants.normalDay:
          return '平日(緊急)：加班費一律按時薪 ${_d(rates.emergencyWeekdayOt)} 倍計算。';
        case WorkDayTypeConstants.scheduledOff:
          return '休息日(緊急)：前2小時${_d(rates.restDayOtFirst2)}倍，3–8小時${_d(rates.restDayOt3to8)}倍，9小時起${_d(rates.restDayOtAfter8)}倍。';
        case WorkDayTypeConstants.publicHoliday:
          return '國定假日(緊急)：前8小時加發1日工資；第9小時起工資 ${_d(rates.emergencyHolidayOtAfter8)} 倍計算。';
        case WorkDayTypeConstants.mandatoryOff:
          return '例假日(緊急)：前8小時加發1日工資並補假1天；第9小時起工資 ${_d(rates.emergencyStatutoryOtAfter8)} 倍計算。';
        default:
          return '';
      }
    }
    switch (workDayType) {
      case WorkDayTypeConstants.normalDay:
        return '平日加班：前2小時${_d(rates.weekdayOtFirst2)}倍，第3小時起${_d(rates.weekdayOtAfter2)}倍。';
      case WorkDayTypeConstants.scheduledOff:
        return '休息日加班：前2小時${_d(rates.restDayOtFirst2)}倍，3–8小時${_d(rates.restDayOt3to8)}倍，9小時起${_d(rates.restDayOtAfter8)}倍。';
      case WorkDayTypeConstants.publicHoliday:
        return '國定假日：前8小時加發1日工資(不計入46h上限)；第9-10小時${_d(rates.holidayOtFirst2)}倍，第11小時起${_d(rates.holidayOtAfter2)}倍。';
      case WorkDayTypeConstants.mandatoryOff:
        return '⚠️例假日：非天災事變禁止出勤。前8小時加發1日工資並補假，第9–10小時${_d(rates.statutoryOtFirst2)}倍，第11小時起${_d(rates.statutoryOtAfter2)}倍。';
      default:
        return '';
    }
  }

  // ── 时薪制加班规则说明 ──

  static String hourlyRule(
    int workDayType, {
    TwOvertimeRates rates = TwOvertimeRates.legalDefaults,
  }) {
    switch (workDayType) {
      case WorkDayTypeConstants.normalDay:
        return '平日加班：前2小時${_d(rates.weekdayOtFirst2)}倍，第3小時起${_d(rates.weekdayOtAfter2)}倍。';
      case WorkDayTypeConstants.scheduledOff:
        return '休息日加班：前2小時${_d(rates.restDayOtFirst2)}倍，第3–8小時${_d(rates.restDayOt3to8)}倍，第9小時起${_d(rates.restDayOtAfter8)}倍。';
      case WorkDayTypeConstants.publicHoliday:
        return '國定假日加班：前8小時加班費=基準時薪×時數；第9–10小時${_d(rates.holidayOtFirst2)}倍，第11小時起${_d(rates.holidayOtAfter2)}倍。';
      case WorkDayTypeConstants.mandatoryOff:
        return '⚠️例假日：非天災事變禁止出勤，前8小時加班費=基準時薪×時數；第9小時起按${_d(rates.hourlyStatutoryOt)}倍（另有補假1天）';
      default:
        return '';
    }
  }

  // ── 紧急出勤 ──

  static const emergencyAttendance = '因天災、事變或突發事件出勤';

  // ── 设置页 · 基本时薪自动推算（仅自动计算后展示）──

  static String hourlySalaryAutoCalcHint({
    required String monthly,
    required String hourly,
  }) =>
      '自動計算：$monthly ÷ 240h ≈ $hourly。若與公司制度不同，請自行修改。';
}
