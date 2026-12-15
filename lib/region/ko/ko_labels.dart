import 'ko_overtime_rates.dart';

/// 韩国区固定韩文文案（法定术语等，不随 App 语言切换）。
class KoLabels {
  KoLabels._();

  // ── 5人以下（法定概念）──
  static const underFiveEmployeesTitle = '5인 미만 사업장';
  static const underFiveEmployeesHint =
      '켜면 5인 미만 사업장은 기본 임금(×1.0)으로 계산됩니다. 아래에서 수정할 수 있습니다.';

  // ── 日类型（평일 / 휴무일 / 주휴일 / 공휴일）──
  static const dayTypeNormal = '평일';
  static const dayTypeScheduledOff = '휴무일';
  static const dayTypeMandatoryOff = '주휴일';
  static const dayTypePublicHoliday = '공휴일';

  static const dayTypeHelpNormal = '일반 근무일';
  static const dayTypeHelpScheduledOff = '회사가 정한 쉬는 날(주휴일·공휴일 제외)';
  static const dayTypeHelpMandatoryOff = '법에 따른 주 1회 유급 주휴일(흔히 일요일)';
  static const dayTypeHelpPublicHoliday = '관공서 공휴일 등 법정 공휴일';

  static const overtimeLabelWeekday = '연장근로';
  static const overtimeLabelScheduledOff = '휴무일 근로';
  static const overtimeLabelMandatoryOff = '주휴일 근로';
  static const overtimeLabelPublicHoliday = '공휴일 근로';

  // ── 费率设定（法定术语） ──
  static const rateSectionTitle = '할증임금률';
  static const rateSectionHint =
      '근로기준법 제56조에 따른 할증임금률입니다. 눌러서 변경할 수 있습니다.';

  static const rateGeneralOvertime = '소정근로 초과(일 8시간·주 40시간 이내)';
  static const rateOvertime = '연장근로(일 8시간·주 40시간 초과)';
  static const rateHolidayWithin8h = '휴일근로(8시간 이내)';
  static const rateHolidayOver8h = '휴일근로(8시간 초과)';
  static const rateNightWork = '야간근로(22시~06시)';

  /// 月薪 → 时薪推算（韩国常用：月급 ÷ 209h）
  static const monthlySalaryHourlyDivisor = 209.0;

  static String hourlySalaryAutoCalcHint({
    required String monthly,
    required String hourly,
  }) =>
      '자동 계산: $monthly ÷ ${monthlySalaryHourlyDivisor.toInt()}h ≈ $hourly. '
      '회사 기준과 다르면 직접 수정하세요.';

  // ── 고정연장근로（法定术语 · 2026 고용노동부 지침: 고정 OT ≠ 포괄임금제）──
  static const fixedOvertimeSwitchTitle = '고정 연장근로수당';
  static const fixedOvertimeSwitchHint =
      '급여명세서 또는 근로계약서에 고정 연장근로수당과 월 고정 연장근로시간이 명시된 경우';
  static const salaryInputExample =
      '예) 근로계약서 또는 급여명세서에 '
      '「기본급 300만 원 + 고정 연장근로수당 50만 원(월 30시간 포함)」인 경우:\n'
      '기본급에 「300만 원」, 고정 연장근로수당에 「50만 원」, 고정 연장근로시간에 「30시간」을 입력하세요.';
  static const fixedOvertimePay = '고정 연장근로수당';
  static const fixedOvertimeHours = '고정 연장근로시간';
  static const fixedOvertimeAllowance = '고정 연장근로수당';

  // ── 加班总览（与 할증임금율 同名）──
  static const overtimeGeneralOvertime = rateGeneralOvertime;
  static const overtimeExtended = rateOvertime;
  static const overtimeHolidayWithin8h = rateHolidayWithin8h;
  static const overtimeHolidayOver8h = rateHolidayOver8h;
  static const overtimeNightWork = rateNightWork;

  // ── 深夜劳动字段（与 야간근로 费率同名）──
  static const nightWorkField = rateNightWork;

  // ── 计算公式说明（录入页） ──

  static String _multiplier(double rate) => '×${rate.toStringAsFixed(1)}';

  static String _nightSuffix(KoOvertimeRates rates) =>
      '【야간 22~06시：+${rates.nightWork.toStringAsFixed(1)}】';

  static String formulaWeekday(KoOvertimeRates rates) =>
      '평일：소정초과~일8시간·주40시간 ${_multiplier(rates.generalOvertime)} ｜ '
      '일8시간·주40시간 초과 ${_multiplier(rates.overtimeRate)} '
      '${_nightSuffix(rates)}';

  static String formulaScheduledOff(KoOvertimeRates rates) =>
      '휴무일：일8시간·주40시간 이내 ${_multiplier(rates.generalOvertime)} ｜ '
      '초과 ${_multiplier(rates.overtimeRate)} '
      '${_nightSuffix(rates)}';

  static String formulaHoliday(KoOvertimeRates rates) =>
      '공휴일：8시간 이내 ${_multiplier(rates.holidayWithin8h)} ｜ '
      '8시간 초과 ${_multiplier(rates.holidayOver8h)} '
      '${_nightSuffix(rates)}';

  static String formulaMandatoryOff(KoOvertimeRates rates) =>
      '주휴일：8시간 이내 ${_multiplier(rates.holidayWithin8h)} ｜ '
      '8시간 초과 ${_multiplier(rates.holidayOver8h)} '
      '${_nightSuffix(rates)}';

  // ── 周休津贴（주휴수당）──
  static const weeklyHolidayAllowanceSettingsTitle = '주휴수당 설정';
  static const weeklyHolidayAllowanceEnableTitle = '주휴수당 계산';
  static const weeklyHolidayAllowanceHint =
      '시급제 전용입니다. 주휴수당은 근로기준법에 따라 매주 자동 판정·계산됩니다.';
  static const weeklyHolidayAllowanceAutoCheckHint =
      '매주 자동 확인\n'
      '· 주간 소정 근로시간 ≥ 15시간\n'
      '· 해당 주 출근일수(실제 근무 + 소정근로일 공휴일) ≥ 주간 소정 근로일수\n'
      '· 소정근로일이 공휴일인 경우 출근으로 인정\n'
      '· 해당 주 실제 근무 1일 이상 필요\n\n'
      '주휴수당 = (주간 소정 근로시간 ÷ 주간 소정 근로일수) × 시급';
  static const weeklyHolidayAllowanceOverview = '주휴수당';
  static const weeklyHolidayAllowancePerJobSectionTitle = '주휴수당';

  /// 编辑页底部：一句说明（N/M 取自用户输入）。
  static String weeklyHolidayAllowanceCalcPreview({
    required int workDays,
    required double hoursPerWeek,
  }) {
    final hoursText = formatHourNumber(hoursPerWeek);
    return '설정된 주 $workDays일 모두 출근하고, 주 $hoursText시간 이상 근무 시 '
        '주휴수당이 자동 계산됩니다.';
  }

  static String formatHourNumber(double h) =>
      h % 1 == 0 ? h.toInt().toString() : h.toStringAsFixed(1);
}
