import 'package:flutter/services.dart';

import '../utils/country_provider.dart';

/// Loads short local overtime/labor rule docs for AI tool use.
class AiLaborRules {
  AiLaborRules._();

  static const int maxChars = 3500;

  static String _assetPath(String countryCode) =>
      'assets/ai_rules/${countryCode.toLowerCase()}_overtime.md';

  /// Returns local doc text for [countryCode] (e.g. TW). Null if missing.
  static Future<String?> loadOvertimeRules(String countryCode) async {
    final code = _normalize(countryCode);
    if (code.isEmpty) return null;
    try {
      var text = await rootBundle.loadString(_assetPath(code));
      text = text.trim();
      if (text.length > maxChars) {
        text = '${text.substring(0, maxChars)}\n…(truncated)';
      }
      return text;
    } catch (_) {
      return null;
    }
  }

  static String _normalize(String raw) {
    final code = raw.trim().toUpperCase();
    if (code == 'KR' || code == 'KOR') return 'KO';
    if (code == 'JPN') return 'JP';
    if (code == 'TWN') return 'TW';
    return code;
  }

  static Future<String?> loadForCurrentCountry() =>
      loadOvertimeRules(CountryProvider.instance.country.code);
}
