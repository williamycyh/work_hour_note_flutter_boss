import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_text.dart';
import '../../utils/country_provider.dart';
import '../../utils/language_provider.dart';
import '../../utils/onboarding_config.dart';

/// 通用国家选择页，设置页和引导页共用。
class CountrySelectPage extends StatefulWidget {
  const CountrySelectPage({super.key});

  @override
  State<CountrySelectPage> createState() => _CountrySelectPageState();
}

class _CountrySelectPageState extends State<CountrySelectPage> {
  AppCountry _current = CountryProvider.instance.country;

  static const _countries = [
    (country: AppCountry.taiwan, flag: '🇹🇼'),
    (country: AppCountry.hongkong, flag: '🇭🇰'),
    (country: AppCountry.japan, flag: '🇯🇵'),
    (country: AppCountry.korea, flag: '🇰🇷'),
    (country: AppCountry.thailand, flag: '🇹🇭'),
    (country: AppCountry.indonesia, flag: '🇮🇩'),
    (country: AppCountry.singapore, flag: '🇸🇬'),
    (country: AppCountry.usa, flag: '🇺🇸'),
  ];

  Future<void> _select(AppCountry country) async {
    if (country == _current) {
      Navigator.pop(context);
      return;
    }
    setState(() => _current = country);
    final prefs = await SharedPreferences.getInstance();
    final onboardingDone = prefs.getBool(OnboardingConfig.completed) ?? false;
    if (onboardingDone) {
      await CountryProvider.instance.setCountry(country);
    } else {
      await CountryProvider.instance.commitCountrySelection(country);
    }
    await LanguageProvider.instance.syncWithCountry(country);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          l10n.appBarTitleCountry,
          style: AppText.pageTitle.copyWith(color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 12),
        itemCount: _countries.length,
        separatorBuilder: (_, __) => const Divider(
          height: 1,
          thickness: 0.5,
          indent: 20,
          color: Color(0xFFEEEEEE),
        ),
        itemBuilder: (context, i) {
          final item = _countries[i];
          final isSelected = _current == item.country;
          return ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            leading: Text(item.flag, style: const TextStyle(fontSize: 28)),
            title: Text(
              item.country.nativeName,
              style: AppText.listTitle.copyWith(
                color: isSelected
                    ? AppColors.primary
                    : AppColors.textPrimary,
              ),
            ),
            trailing: isSelected
                ? const Icon(Icons.check_rounded,
                    color: AppColors.primary, size: 22)
                : null,
            onTap: () => _select(item.country),
          );
        },
      ),
    );
  }
}
