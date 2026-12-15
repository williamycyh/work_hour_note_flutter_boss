import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'country_provider.dart';

class LanguageProvider extends ChangeNotifier {
  static final LanguageProvider _instance = LanguageProvider._internal();
  static LanguageProvider get instance => _instance;

  static const String _keyLanguage = 'app_language';
  static const String _keyLanguageManuallySet = 'app_language_manually_set';

  /// 启动与加载完成前使用；加载后始终为具体语言（不再支持「跟随系统」= null）
  Locale _locale = const Locale('zh', 'TW');
  Locale get locale => _locale;

  /// 与 [_loadFromPrefs] 共享的 Future，保证只从本地读一次且可 await（进首页前应等待）
  Future<void>? _loadFuture;

  LanguageProvider._internal() {
    ensureInitialized();
  }

  /// 等待从 SharedPreferences 读完语言（默认或用户上次选择均已持久化在此）。
  /// 闪屏/进首页前应 await，避免极短瞬间仍用内存默认值。
  Future<void> ensureInitialized() {
    _loadFuture ??= _loadFromPrefs();
    return _loadFuture!;
  }

  Future<void> _persistLanguagePrefs(Locale locale, {required bool manuallySet}) async {
    final prefs = await SharedPreferences.getInstance();
    String value = locale.languageCode;
    if (locale.countryCode != null) {
      value += '_${locale.countryCode}';
    }
    await prefs.setString(_keyLanguage, value);
    await prefs.setBool(_keyLanguageManuallySet, manuallySet);
  }

  /// 系统语言无法匹配时的兜底（按当前国家）。
  static Locale defaultLocaleForCountry(AppCountry country) {
    switch (country) {
      case AppCountry.taiwan:
        return const Locale('zh', 'TW');
      case AppCountry.japan:
        return const Locale('ja');
      case AppCountry.korea:
        return const Locale('ko');
      case AppCountry.hongkong:
        return const Locale('zh', 'HK');
      case AppCountry.thailand:
        return const Locale('th');
      case AppCountry.indonesia:
        return const Locale('id');
      case AppCountry.singapore:
        return const Locale('en');
      case AppCountry.usa:
        return const Locale('en');
    }
  }

  /// 跟随系统：按 [PlatformDispatcher.locales] 匹配本 App 支持项；
  /// 均不匹配时按 [country] 兜底。
  ///
  /// 匹配策略：`zh_HK` / `zh_TW` 分别对应；其余 `zh` 按当前国家兜底。
  static Locale resolveLocaleFromSystem({required AppCountry country}) {
    final preferred = ui.PlatformDispatcher.instance.locales;
    if (preferred.isNotEmpty) {
      for (final loc in preferred) {
        final resolved = _localeFromSupportedSystemLanguage(loc, country: country);
        if (resolved != null) return resolved;
      }
    } else {
      final fromSystem = _localeFromSupportedSystemLanguage(
        ui.PlatformDispatcher.instance.locale,
        country: country,
      );
      if (fromSystem != null) return fromSystem;
    }
    return defaultLocaleForCountry(country);
  }

  static Locale? _localeFromSupportedSystemLanguage(
    Locale systemLocale, {
    required AppCountry country,
  }) {
    switch (systemLocale.languageCode) {
      case 'zh':
        if (systemLocale.countryCode == 'HK') {
          return const Locale('zh', 'HK');
        }
        if (systemLocale.countryCode == 'TW') {
          return const Locale('zh', 'TW');
        }
        return defaultLocaleForCountry(country);
      case 'en':
        return const Locale('en');
      case 'ja':
        return const Locale('ja');
      case 'ko':
        return const Locale('ko');
      case 'th':
        return const Locale('th');
      case 'id':
        return const Locale('id');
      default:
        return null;
    }
  }

  static Locale? _localeFromPersistedCode(String langCode) {
    switch (langCode) {
      case 'zh_HK':
        return const Locale('zh', 'HK');
      case 'zh_TW':
        return const Locale('zh', 'TW');
      case 'zh':
        return const Locale('zh');
      case 'en':
        return const Locale('en');
      case 'ja':
        return const Locale('ja');
      case 'ko':
        return const Locale('ko');
      case 'th':
        return const Locale('th');
      case 'id':
        return const Locale('id');
      default:
        return null;
    }
  }

  /// 未在 App 内手动选语言 → 每次启动跟随系统；手动选过后 → 固定为用户选择。
  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final bool manuallySet = prefs.getBool(_keyLanguageManuallySet) ?? false;
    final String? langCode = prefs.getString(_keyLanguage);

    await CountryProvider.instance.ensureInitialized();
    final country = CountryProvider.instance.country;

    if (manuallySet) {
      final restored =
          langCode != null ? _localeFromPersistedCode(langCode) : null;
      if (restored != null) {
        _locale = restored;
      } else {
        _locale = resolveLocaleFromSystem(country: country);
        await _persistLanguagePrefs(_locale, manuallySet: false);
      }
    } else {
      _locale = resolveLocaleFromSystem(country: country);
      await _persistLanguagePrefs(_locale, manuallySet: false);
    }
    notifyListeners();
  }

  Future<void> setLanguage(Locale locale) async {
    _locale = locale;
    await _persistLanguagePrefs(locale, manuallySet: true);
    notifyListeners();
  }

  /// 切换国家后同步语言：切到该国家默认语言（各国均适用）。
  Future<void> syncWithCountry(AppCountry country) async {
    final next = defaultLocaleForCountry(country);
    if (_locale == next) return;
    _locale = next;
    await _persistLanguagePrefs(_locale, manuallySet: false);
    notifyListeners();
  }
}
