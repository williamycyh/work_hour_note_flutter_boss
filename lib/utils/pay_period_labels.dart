import 'package:flutter_note_app/l10n/app_localizations.dart';

import 'pay_period_config.dart';

/// 按结算周期类型返回用户可见文案（工时 / 收入 / 到手等）。
class PayPeriodLabels {
  PayPeriodLabels._();

  static String periodHoursLabel(AppLocalizations l10n, PayPeriodType type) {
    switch (type) {
      case PayPeriodType.weekly:
        return l10n.calendarPeriodHoursWeekly;
      case PayPeriodType.biweekly:
        return l10n.calendarPeriodHoursBiweekly;
      case PayPeriodType.semiMonthly:
        return l10n.calendarPeriodHoursSemiMonthly;
      case PayPeriodType.monthly:
        return l10n.calendarMonthHours;
    }
  }

  static String periodIncomeLabel(AppLocalizations l10n, PayPeriodType type) {
    switch (type) {
      case PayPeriodType.weekly:
        return l10n.calendarPeriodIncomeWeekly;
      case PayPeriodType.biweekly:
        return l10n.calendarPeriodIncomeBiweekly;
      case PayPeriodType.semiMonthly:
        return l10n.calendarPeriodIncomeSemiMonthly;
      case PayPeriodType.monthly:
        return l10n.calendarMonthIncome;
    }
  }

  static String netIncomeLabel(AppLocalizations l10n, PayPeriodType type) {
    switch (type) {
      case PayPeriodType.weekly:
        return l10n.labelNetIncomeWeekly;
      case PayPeriodType.biweekly:
        return l10n.labelNetIncomeBiweekly;
      case PayPeriodType.semiMonthly:
        return l10n.labelNetIncomeSemiMonthly;
      case PayPeriodType.monthly:
        return l10n.labelNetIncomeMonthly;
    }
  }
}
