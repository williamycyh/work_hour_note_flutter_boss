import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../db/pref_helper.dart';
import '../region/region_factory.dart';
import 'dialog_field_config.dart';
import 'onboarding_config.dart';
import 'salary_config.dart';

enum AppCountry {
  /// 各地本地常用写法，不随 App 语言翻译。
  taiwan('TW', '台灣'),
  japan('JP', '日本'),
  korea('KO', '한국'),
  hongkong('HK', '香港'),
  thailand('TH', 'ไทย'),
  indonesia('ID', 'Indonesia'),
  singapore('SG', 'Singapore'),
  usa('US', 'United States');

  final String code;
  final String nativeName;
  const AppCountry(this.code, this.nativeName);
}

extension AppCountryL10n on AppCountry {
  /// 国家/地区展示名（本地文字，不随语言翻译）。
  String localizedName(AppLocalizations l10n) => nativeName;
}

class CountryProvider extends ChangeNotifier {
  static final CountryProvider _instance = CountryProvider._internal();
  static CountryProvider get instance => _instance;

  static const String _keyCountry = 'app_country';

  AppCountry _country = AppCountry.taiwan;
  AppCountry get country => _country;

  Future<void>? _loadFuture;
  AppCountry? _regionAppliedFor;

  CountryProvider._internal() {
    ensureCountryLoaded();
  }

  Future<void> ensureCountryLoaded() {
    _loadFuture ??= _loadCountryOnly();
    return _loadFuture!;
  }

  Future<void> ensureInitialized() => ensureCountryLoaded();

  Future<void> commitCountrySelection(AppCountry country) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyCountry, country.code);
    _country = country;
    RegionFactory.invalidateCache();
    _regionAppliedFor = null;
    notifyListeners();
  }

  Future<void> enterHome() async {
    await ensureCountryLoaded();
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey(_keyCountry)) {
      await prefs.setString(_keyCountry, _country.code);
    }
    if (_regionAppliedFor == _country) return;

    final region = RegionFactory.current;
    await PrefHelper().initSalaryChecklistsIfEmpty(
      allowanceDefaults: region.defaultAllowanceItems,
      deductionDefaults: region.defaultDeductionItems,
    );
    await PrefHelper().remigrateWorkSystemForRegion();
    await region.onCountryEntering();
    await region.initialize();
    _regionAppliedFor = _country;
  }

  Future<void> setCountry(AppCountry country) async {
    final prefs = await SharedPreferences.getInstance();
    final onboardingDone = prefs.getBool(OnboardingConfig.completed) ?? false;
    if (!onboardingDone) {
      await commitCountrySelection(country);
      return;
    }

    final previous = _country;
    if (previous == country) return;

    final leavingModule = RegionFactory.moduleFor(previous);
    await commitCountrySelection(country);

    final enteringModule = RegionFactory.current;
    await leavingModule.onCountryLeaving();

    await PrefHelper().resetSalaryChecklistsToDefaults(
      allowanceDefaults: enteringModule.defaultAllowanceItems,
      deductionDefaults: enteringModule.defaultDeductionItems,
    );
    await PrefHelper().remigrateWorkSystemForRegion();
    await PrefHelper().clearCycleAllowances();
    await SalaryConfig.resetWeekdayTypeMapToRegionDefault();

    final workSystemType = await PrefHelper().getWorkSystemType();
    await DialogFieldConfig.applyRegionDefaultsOnCountryChange(
      workSystemType: workSystemType,
      defaultShowWorkDayType: enteringModule.defaultShowWorkDayType,
      defaultShowTip: enteringModule.defaultShowTip,
    );

    await enteringModule.onCountryEntering();
    await enteringModule.initialize();
    _regionAppliedFor = _country;
    notifyListeners();
  }

  static AppCountry resolveDefaultCountryFromSystem() {
    for (final loc in ui.PlatformDispatcher.instance.locales) {
      switch (loc.countryCode?.toUpperCase()) {
        case 'JP':
          return AppCountry.japan;
        case 'TW':
          return AppCountry.taiwan;
        case 'KR':
          return AppCountry.korea;
        case 'HK':
          return AppCountry.hongkong;
        case 'TH':
          return AppCountry.thailand;
        case 'ID':
          return AppCountry.indonesia;
        case 'SG':
          return AppCountry.singapore;
        case 'US':
          return AppCountry.usa;
      }
    }
    for (final loc in ui.PlatformDispatcher.instance.locales) {
      switch (loc.languageCode) {
        case 'ja':
          return AppCountry.japan;
        case 'zh':
          return AppCountry.taiwan;
        case 'ko':
          return AppCountry.korea;
        case 'th':
          return AppCountry.thailand;
        case 'id':
          return AppCountry.indonesia;
        case 'en':
          if (loc.countryCode?.toUpperCase() == 'US') {
            return AppCountry.usa;
          }
      }
      if (loc.countryCode?.toUpperCase() == 'SG') {
        return AppCountry.singapore;
      }
      if (loc.countryCode?.toUpperCase() == 'HK') {
        return AppCountry.hongkong;
      }
      if (loc.countryCode?.toUpperCase() == 'US') {
        return AppCountry.usa;
      }
    }
    return AppCountry.taiwan;
  }

  Future<void> _loadCountryOnly() async {
    final prefs = await SharedPreferences.getInstance();
    final String? code = prefs.getString(_keyCountry);
    if (code != null) {
      _country = AppCountry.values.firstWhere(
        (c) => c.code == code,
        orElse: () => AppCountry.taiwan,
      );
    } else {
      _country = resolveDefaultCountryFromSystem();
    }
    RegionFactory.invalidateCache();
    notifyListeners();
  }
}
