import 'package:flutter_note_app/l10n/app_localizations.dart';

import '../utils/pay_period_config.dart';
import '../utils/pay_period_helper.dart';
import 'attendance_day_picker.dart';

/// 列表 / 设置项右侧显示的周期摘要。
String payPeriodSummaryLabel(AppLocalizations l10n, PayPeriodConfig config) {
  switch (config.type) {
    case PayPeriodType.weekly:
      return l10n.payPeriodSummaryWeekly(
          _weekdayLabel(l10n, config.weekStartWeekday));
    case PayPeriodType.biweekly:
      final anchor = config.biweeklyAnchor;
      if (anchor == null) return l10n.payPeriodTypeBiweekly;
      final range = PayPeriodHelper.containing(config, DateTime.now());
      return l10n.payPeriodSummaryBiweekly(
        PayPeriodHelper.formatRangeLabel(range),
      );
    case PayPeriodType.semiMonthly:
      return l10n.payPeriodTypeSemiMonthly;
    case PayPeriodType.monthly:
      return attendanceCycleOptionLabel(l10n, config.monthlyStartDay);
  }
}

String _weekdayLabel(AppLocalizations l10n, int weekday) {
  switch (weekday) {
    case DateTime.monday:
      return l10n.weekdayMon;
    case DateTime.tuesday:
      return l10n.weekdayTue;
    case DateTime.wednesday:
      return l10n.weekdayWed;
    case DateTime.thursday:
      return l10n.weekdayThu;
    case DateTime.friday:
      return l10n.weekdayFri;
    case DateTime.saturday:
      return l10n.weekdaySat;
    case DateTime.sunday:
      return l10n.weekdaySun;
    default:
      return l10n.weekdayMon;
  }
}

