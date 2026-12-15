import 'package:flutter/material.dart';

/// 语言选择页显示名（各语言 native name，不随 App 界面语言翻译）。
class LanguageDisplayNames {
  LanguageDisplayNames._();

  static const zhHans = '简体中文';
  static const zhHant = '繁體中文（台灣）';
  static const zhHantHk = '繁體中文（香港）';
  static const en = 'English';
  static const ja = '日本語';
  static const ko = '한국어';
  static const th = 'ไทย';
  static const id = 'Bahasa Indonesia';

  static const options = <LanguageOption>[
    LanguageOption(locale: Locale('zh'), displayName: zhHans),
    LanguageOption(locale: Locale('zh', 'TW'), displayName: zhHant),
    LanguageOption(locale: Locale('zh', 'HK'), displayName: zhHantHk),
    LanguageOption(locale: Locale('en'), displayName: en),
    LanguageOption(locale: Locale('ja'), displayName: ja),
    LanguageOption(locale: Locale('ko'), displayName: ko),
    LanguageOption(locale: Locale('th'), displayName: th),
    LanguageOption(locale: Locale('id'), displayName: id),
  ];

  static String forLocale(Locale locale) {
    switch (locale.languageCode) {
      case 'zh':
        if (locale.countryCode == 'HK') return zhHantHk;
        return locale.countryCode == 'TW' ? zhHant : zhHans;
      case 'en':
        return en;
      case 'ja':
        return ja;
      case 'ko':
        return ko;
      case 'th':
        return th;
      case 'id':
        return id;
      default:
        return zhHant;
    }
  }
}

class LanguageOption {
  const LanguageOption({
    required this.locale,
    required this.displayName,
  });

  final Locale locale;
  final String displayName;

  bool matches(Locale current) {
    if (locale.languageCode != current.languageCode) return false;
    if (locale.languageCode == 'zh') {
      return locale.countryCode == current.countryCode;
    }
    return true;
  }
}
