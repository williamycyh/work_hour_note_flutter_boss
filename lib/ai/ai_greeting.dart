import 'package:flutter_note_app/l10n/app_localizations.dart';

import '../db/pref_helper.dart';
import '../utils/work_system_constants.dart';

/// Mode-aware greeting + input hint for AI chat.
class AiGreeting {
  AiGreeting._();

  static Future<int> currentSystemType() => PrefHelper().getWorkSystemType();

  static Future<String> forCurrentMode(AppLocalizations l10n) async {
    return forSystemType(l10n, await currentSystemType());
  }

  static Future<String> hintForCurrentMode(AppLocalizations l10n) async {
    return hintForSystemType(l10n, await currentSystemType());
  }

  static String forSystemType(AppLocalizations l10n, int systemType) {
    switch (systemType) {
      case WorkSystemConstants.monthlySalaryOvertimeOnly:
        return l10n.aiAssistantGreetingOt;
      case WorkSystemConstants.hourlyWage:
        return l10n.aiAssistantGreetingHourly;
      case WorkSystemConstants.fullTimeRecord:
      case WorkSystemConstants.monthlyThresholdOvertime:
      default:
        return l10n.aiAssistantGreetingFull;
    }
  }

  static String hintForSystemType(AppLocalizations l10n, int systemType) {
    switch (systemType) {
      case WorkSystemConstants.monthlySalaryOvertimeOnly:
        return l10n.aiInputHintOt;
      case WorkSystemConstants.hourlyWage:
        return l10n.aiInputHintHourly;
      case WorkSystemConstants.fullTimeRecord:
      case WorkSystemConstants.monthlyThresholdOvertime:
      default:
        return l10n.aiInputHintFull;
    }
  }
}
