import 'jp_overtime_rates.dart';

/// 日本区固定日文文案（法定术语等，不随 App 语言切换）。
class JpLabels {
  JpLabels._();

  // ── 固定残業（公司设置 / 统计） ──
  static const salaryBreakdownTitle = '月給の内訳';
  static const salaryBreakdownHint =
      '給与明細・雇用契約書の記載に合わせて入力してください';
  static const baseMonthlySalary = '基礎月給';
  static const fixedOvertimeSwitchTitle = '固定残業代（みなし残業）';
  static const fixedOvertimeSwitchHint =
      '給与明細に「固定残業手当」「みなし残業手当」などの記載がある場合';
  static const salaryInputExample =
      '例）雇用契約書に「基本給 30万円 ＋ 固定残業手当 5万円（30時間分）」とある場合：\n'
      '基礎月給に「30万円」、固定残業代に「5万円」、固定残業時間に「30時間」を入力してください。';
  static const fixedOvertime = '固定残業';
  static const fixedOvertimePay = '固定残業手当';
  static const fixedOvertimeHours = '固定残業時間';
  static const hoursUnit = '時間';

  // ── 加班总览 ──
  static const fixedOvertimeAllowance = '固定残業代';
  static const overtimeWithinStatutory = '法定内残業';
  static const overtimeUnder60h = '法定外残業(<60)';
  static const overtimeOver60h = '法定外残業(>60)';
  static const overtimeMandatoryOff = '法定休日';
  static const overtimeLateNight = '深夜労働';

  /// 录入弹窗 · 深夜劳动时长字段（22:00〜翌5:00）
  static const lateNightWorkField = '深夜労働（22時〜翌5時）';

  // ── 计算公式说明（录入页，倍率来自 [JpOvertimeRates]） ──

  static String _multiplier(double rate) => '×${rate.toStringAsFixed(2)}';

  static String _lateNightSuffix(JpOvertimeRates rates) =>
      '【深夜22～5時：+${rates.lateNight.toStringAsFixed(2)}】';

  static String formulaWeekday(JpOvertimeRates rates) =>
      '平日：8時間まで ${_multiplier(rates.withinStatutoryDaily)} ｜ '
      '8時間超(月60h以下) ${_multiplier(rates.weekdayUnder60h)} ｜ '
      '60h超 ${_multiplier(rates.weekdayOver60h)} ${_lateNightSuffix(rates)}';

  static String formulaScheduledOff(JpOvertimeRates rates) {
    final weeklyHours = rates.flexibleSpecialIndustry ? 44 : 40;
    return '所定休日：週${weeklyHours}h・日8hまで '
        '${_multiplier(rates.withinStatutoryDaily)} ｜ '
        '超過(月60h以下) ${_multiplier(rates.weekdayUnder60h)} ｜ '
        '60h超 ${_multiplier(rates.weekdayOver60h)} ${_lateNightSuffix(rates)}';
  }

  static String formulaPublicHoliday(JpOvertimeRates rates) =>
      '祝日：8時間まで ${_multiplier(rates.withinStatutoryDaily)} ｜ '
      '8時間超(月60h以下) ${_multiplier(rates.weekdayUnder60h)} ｜ '
      '60h超 ${_multiplier(rates.weekdayOver60h)} ${_lateNightSuffix(rates)}';

  static String formulaMandatoryOff(JpOvertimeRates rates) =>
      '法定休日：一律 ${_multiplier(rates.legalHoliday)} (月60h累計外) '
      '${_lateNightSuffix(rates)}';

  // ── 费率设定（设置页） ──
  static const rateSectionTitle = '割増賃金率'; // 加上「の設定」更像一个设置项标题
  static const rateSectionHint =
      '労働基準法第37条に基づく割増賃金率です。タップして変更できます。';

  static const rateWithinStatutory = '法定内残業';
  static const rateOvertimeUnder60h = '法定外残業（月60h以下）';
  static const rateOvertimeOver60h = '法定外残業（月60h超）';
  static const rateMandatoryOff = '法定休日労働';
  static const rateLateNight = '深夜労働（22時～5時）';
  static const rateMultiplierUnit = '倍';

  static const flexibleSpecialIndustry = '特例措置対象業種（週44時間制）';
  static const flexibleSpecialIndustryHint =
      '従業員10人未満の小売・サービス業等に適用。週の法定労働時間を44時間として計算します。';

  // ── 设置页 · 基本時給自动推算 ──

  static String _formatAvgHours(double hours) {
    final rounded = (hours * 10).round() / 10;
    if ((rounded - rounded.round()).abs() < 0.001) {
      return '${rounded.round()}';
    }
    return rounded.toStringAsFixed(1);
  }

  static String hourlySalaryAutoCalcHint({
    required String monthly,
    required String hourly,
    required int year,
    required int workDays,
    required double avgHours,
  }) {
    final avg = _formatAvgHours(avgHours);
    return '自動計算：$monthly ÷ ${avg}h ≈ $hourly（$year年・出勤日$workDays日 × 8 ÷ 12）。';
  }
}
