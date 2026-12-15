import '../utils/country_provider.dart';
import 'contract/contract_overtime_region_module.dart';
import 'contract/contract_region_profile.dart';
import 'id/id_region_module.dart';
import 'jp/jp_region_module.dart';
import 'ko/ko_region_module.dart';
import 'region_module.dart';
import 'sg/sg_region_module.dart';
import 'th/th_region_module.dart';
import 'tw/tw_region_module.dart';
import 'us/us_region_module.dart';

class RegionFactory {
  static RegionModule? _cached;
  static AppCountry? _cachedCountry;

  static RegionModule get current {
    final country = CountryProvider.instance.country;
    if (_cached == null || _cachedCountry != country) {
      _cachedCountry = country;
      _cached = _resolve(country);
    }
    return _cached!;
  }

  /// 切换国家前解析离开地区的模块（不写入 cache）。
  static RegionModule moduleFor(AppCountry country) => _resolve(country);

  /// 法定国家单独指定；未列出的国家默认走 [ContractOvertimeRegionModule]。
  static RegionModule _resolve(AppCountry country) => switch (country) {
        AppCountry.taiwan => TwRegionModule(),
        AppCountry.japan => JpRegionModule(),
        AppCountry.korea => KoRegionModule(),
        AppCountry.thailand => ThRegionModule(),
        AppCountry.indonesia => IdRegionModule(),
        AppCountry.singapore => SgRegionModule(),
        AppCountry.usa => UsRegionModule(),
        _ => ContractOvertimeRegionModule(
            ContractRegionProfile.forCountry(country),
          ),
      };

  static void invalidateCache() {
    _cached = null;
    _cachedCountry = null;
  }
}
