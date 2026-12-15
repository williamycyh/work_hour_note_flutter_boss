import '../../utils/work_day_type_constants.dart';
import 'th_overtime_rates.dart';

/// 泰国区固定泰文文案（劳动法术语等，不随 App 语言切换）。
class ThLabels {
  ThLabels._();

  /// 泰国无 [mandatoryOff]；他国或历史记录中的该类型按休息日计。
  static int normalizeWorkDayType(int workDayType) =>
      workDayType == WorkDayTypeConstants.mandatoryOff
          ? WorkDayTypeConstants.scheduledOff
          : workDayType;

  static const dayTypeNormal = 'วันทำงานปกติ';
  static const dayTypeRest = 'วันหยุดประจำสัปดาห์';
  static const dayTypeHoliday = 'วันหยุดนักขัตฤกษ์';

  static const dayTypeHelpNormal = 'วันทำงานปกติ';
  static const dayTypeHelpRest =
      'วันหยุดประจำสัปดาห์ตามที่ตกลง (เช่น เสาร์–อาทิตย์)';
  static const dayTypeHelpHoliday = 'วันหยุดนักขัตฤกษ์ตามประกาศ';

  /// 平日：ค่าล่วงเวลา；休息日/假日：含「ค่าทำงานในวันหยุด」与「ค่าล่วงเวลาในวันหยุด」。
  static const overtimeLabelNormal = 'ค่าล่วงเวลาวันทำงานปกติ';
  static const overtimeLabelRest = 'ค่าทำงาน/ล่วงเวลาวันหยุดประจำสัปดาห์';
  static const overtimeLabelHoliday = 'ค่าทำงาน/ล่วงเวลาวันหยุดนักขัตฤกษ์';

  static const rateSectionTitle = 'อัตราค่าล่วงเวลา';
  static const rateSectionHintMonthly =
      'ค่าเริ่มต้นตามกฎหมาย สามารถปรับได้ (ใช้กับโหมดเงินเดือน)';
  static const rateSectionHintHourlyJob =
      'อัตราของงานนี้เท่านั้น ใช้คำนวณค่าจ้างรายชั่วโมง';

  static const rateTypeWeekday = 'วันทำงานปกติ';
  /// 倍率编辑短标签：相对「应工作时数」，不写死 8。
  static const rateWeekdayAfter8Short = 'เกินชั่วโมงทำงานปกติ';

  static const rateTypeRest = 'วันหยุดประจำสัปดาห์';
  static const rateWithin8Short = 'ชั่วโมงทำงานปกติแรก';
  static const rateAfter8Short = 'เกินชั่วโมงทำงานปกติ';

  static const rateTypeHoliday = 'วันหยุดนักขัตฤกษ์';

  static const rateMultiplierUnit = 'เท่า';

  static const nightPremiumEnable = 'ค่ากะกลางคืน';
  static const nightRateLabel = 'อัตราเพิ่ม';
  static const nightRateHint = 'เช่น 0.5 (+50%)';
  static const nightWindowTitle = 'ช่วงเวลากลางคืน';
  static const nightWindowHint =
      'ชั่วโมงในช่วงนี้ได้รับค่ากะกลางคืนเพิ่มจากค่าจ้างปกติ หากเวลาเริ่มช้ากว่าเวลาสิ้นสุด ช่วงจะข้ามเที่ยงคืน (เช่น 22:00–05:00)';
  static const nightStart = 'เริ่ม';
  static const nightEnd = 'สิ้นสุด';
  static const nightFieldLabel = 'ชั่วโมงกลางคืน';
  static const overtimeLabelNight = 'ค่ากะกลางคืน';
  static const nightRuleHint =
      'ค่ากะกลางคืน = ชั่วโมงกลางคืน × ค่าแรงรายชั่วโมง × อัตรา เป็นค่าเพิ่มเท่านั้น ไม่ใช่ค่าจ้างเต็มสำหรับชั่วโมงนั้น';

  static String _d(double rate) => ThOvertimeRates.formulaToken(rate);

  static String monthlyFormula(
    int workDayType, {
    ThOvertimeRates rates = ThOvertimeRates.legalDefaults,
  }) {
    switch (normalizeWorkDayType(workDayType)) {
      case WorkDayTypeConstants.normalDay:
        return 'วันทำงานปกติ: เกินชั่วโมงทำงานปกติ คิด ${_d(rates.weekdayOt)} เท่า';
      case WorkDayTypeConstants.scheduledOff:
        return 'วันหยุดประจำสัปดาห์ (เงินเดือน): ค่าทำงานในวันหยุด ${_d(rates.monthlyRestWithin8)} เท่า, ค่าล่วงเวลาในวันหยุด ${_d(rates.monthlyRestAfter8)} เท่า';
      case WorkDayTypeConstants.publicHoliday:
        return 'วันหยุดนักขัตฤกษ์ (เงินเดือน): ค่าทำงานในวันหยุด ${_d(rates.monthlyHolidayWithin8)} เท่า, ค่าล่วงเวลาในวันหยุด ${_d(rates.monthlyHolidayAfter8)} เท่า';
      default:
        return '';
    }
  }

  static String hourlyRule(
    int workDayType, {
    ThOvertimeRates rates = ThOvertimeRates.legalDefaults,
  }) {
    switch (normalizeWorkDayType(workDayType)) {
      case WorkDayTypeConstants.normalDay:
        return 'วันทำงานปกติ: เกินชั่วโมงทำงานปกติ คิด ${_d(rates.weekdayOt)} เท่า';
      case WorkDayTypeConstants.scheduledOff:
        return 'วันหยุดประจำสัปดาห์ (รายชั่วโมง): ค่าทำงานในวันหยุด ${_d(rates.hourlyRestWithin8)} เท่า, ค่าล่วงเวลาในวันหยุด ${_d(rates.hourlyRestAfter8)} เท่า';
      case WorkDayTypeConstants.publicHoliday:
        return 'วันหยุดนักขัตฤกษ์ (รายชั่วโมง): ค่าทำงานในวันหยุด ${_d(rates.hourlyHolidayWithin8)} เท่า, ค่าล่วงเวลาในวันหยุด ${_d(rates.hourlyHolidayAfter8)} เท่า';
      default:
        return '';
    }
  }

  static String hourlySalaryAutoCalcHint({
    required String monthly,
    required String hourly,
  }) =>
      'ค่าจ้างรายชั่วโมง ≈ $monthly ÷ 240 = $hourly';
}
