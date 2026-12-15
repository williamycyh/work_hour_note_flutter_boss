import '../../utils/country_provider.dart';
import '../../utils/holiday_calendar_helper.dart';
import '../../utils/language_provider.dart';
import '../../utils/money_format_helper.dart';
import '../hk/hk_default_salary_items.dart';

/// 合约制国家元数据（货币等）；新增合约国只改此表。
class _ContractCountryMeta {
  final String currencyCode;
  final String currencySymbol;
  final int fractionDigits;
  final String? holidayAssetPath;
  final double defaultMonthlySalary;
  final double monthlyToHourlyDivisor;
  final List<Map<String, dynamic>> defaultDeductionItems;
  final List<Map<String, dynamic>> defaultAllowanceItems;

  const _ContractCountryMeta({
    required this.currencyCode,
    required this.currencySymbol,
    required this.fractionDigits,
    this.holidayAssetPath,
    this.defaultMonthlySalary = 20000,
    this.monthlyToHourlyDivisor = 240,
    this.defaultDeductionItems = const [],
    this.defaultAllowanceItems = const [],
  });
}

/// 合约制加班地区配置（香港等共用 [ContractOvertimeRegionModule]）。
/// 新加坡为独立法定模块（lib/region/sg），不走此路径。
///
/// 通过 [forCountry] 按 [AppCountry] 自动推导 prefs 前缀、货币、格式化 locale 等；
/// 无需为每个国家单独写 `*_region_profile.dart`。
class ContractRegionProfile {
  /// 各国货币等覆盖项；未列出的国家用 [metaFor] 通用默认。
  static const Map<AppCountry, _ContractCountryMeta> _registry = {
    AppCountry.hongkong: _ContractCountryMeta(
      currencyCode: 'HKD',
      currencySymbol: 'HK\$',
      fractionDigits: 2,
      holidayAssetPath: HolidayAssets.hk,
      defaultDeductionItems: HkDefaultSalaryItems.defaultDeductionItems,
      defaultAllowanceItems: HkDefaultSalaryItems.defaultAllowanceItems,
    ),
  };

  static _ContractCountryMeta metaFor(AppCountry country) =>
      _registry[country] ??
      _ContractCountryMeta(
        currencyCode: country.code,
        currencySymbol: country.code,
        fractionDigits: 2,
      );

  factory ContractRegionProfile.forCountry(AppCountry country) {
    return ContractRegionProfile._(country: country, meta: metaFor(country));
  }

  ContractRegionProfile._({
    required this.country,
    required _ContractCountryMeta meta,
  })  : prefsPrefix = country.code.toLowerCase(),
        _meta = meta,
        holidayAssetPath = meta.holidayAssetPath,
        defaultDeductionItems = meta.defaultDeductionItems,
        defaultAllowanceItems = meta.defaultAllowanceItems,
        defaultMonthlySalary = meta.defaultMonthlySalary,
        monthlyToHourlyDivisor = meta.monthlyToHourlyDivisor;

  final AppCountry country;
  final String prefsPrefix;
  final String? holidayAssetPath;
  final List<Map<String, dynamic>> defaultDeductionItems;
  final List<Map<String, dynamic>> defaultAllowanceItems;
  final double defaultMonthlySalary;
  final double monthlyToHourlyDivisor;

  final _ContractCountryMeta _meta;

  /// 金额展示：币种来自国家表，locale 跟随当前 App 语言 + 国家码（如 `zh_HK`、`en_HK`）。
  MoneyFormatPolicy get moneyFormatPolicy => MoneyFormatPolicy(
        locale: _formatLocaleFor(country),
        currencyCode: _meta.currencyCode,
        currencySymbol: _meta.currencySymbol,
        fractionDigits: _meta.fractionDigits,
      );

  static String _formatLocaleFor(AppCountry country) {
    final lang = LanguageProvider.instance.locale.languageCode;
    if (lang.isEmpty) return 'en_${country.code}';
    return '${lang}_${country.code}';
  }
}
