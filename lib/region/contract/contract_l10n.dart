import 'package:flutter_note_app/l10n/app_localizations.dart';

import '../../utils/country_provider.dart';
import '../../utils/work_day_type_constants.dart';
import '../../utils/work_system_constants.dart';

/// 合约制地区 l10n 辅助（文案均来自 arb，{area} 为当前国家名）。
extension ContractL10n on AppLocalizations {
  String contractAreaName(AppCountry country) => country.nativeName;

  String contractDayTypeLabel(int workDayType) {
    switch (workDayType) {
      case WorkDayTypeConstants.scheduledOff:
        return contractDayTypeRestDay;
      case WorkDayTypeConstants.publicHoliday:
        return contractDayTypeHoliday;
      case WorkDayTypeConstants.normalDay:
      default:
        return contractDayTypeWeekday;
    }
  }

  String contractOvertimeLabel(int workDayType) {
    switch (workDayType) {
      case WorkDayTypeConstants.scheduledOff:
        return contractOvertimeLabelRestDay;
      case WorkDayTypeConstants.publicHoliday:
        return contractOvertimeLabelHoliday;
      case WorkDayTypeConstants.normalDay:
      default:
        return contractOvertimeLabelWeekday;
    }
  }

  String contractHourlyRuleFor(int workDayType) {
    switch (workDayType) {
      case WorkDayTypeConstants.scheduledOff:
        return contractHourlyRuleRestDay;
      case WorkDayTypeConstants.publicHoliday:
        return contractHourlyRuleHoliday;
      case WorkDayTypeConstants.normalDay:
      default:
        return contractHourlyRuleWeekday;
    }
  }

  String contractMonthlyRuleFor(int workDayType) {
    switch (workDayType) {
      case WorkDayTypeConstants.scheduledOff:
        return contractMonthlyRuleRestDay;
      case WorkDayTypeConstants.publicHoliday:
        return contractMonthlyRuleHoliday;
      case WorkDayTypeConstants.normalDay:
      default:
        return contractMonthlyRuleWeekday;
    }
  }

  String workSystemDescriptionForContract(
    AppCountry country,
    int workSystemType,
  ) {
    final area = contractAreaName(country);
    switch (workSystemType) {
      case WorkSystemConstants.hourlyWage:
        return workSystemDescription1Contract(area);
      case WorkSystemConstants.fullTimeRecord:
        return workSystemDescription2Contract(area);
      case WorkSystemConstants.monthlySalaryOvertimeOnly:
        return workSystemDescription0Contract(area);
      default:
        return workSystemDescription0Contract(area);
    }
  }
}
