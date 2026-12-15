import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import '../../db/pref_helper.dart';
import 'onboarding_finish_helper.dart';
import 'onboarding_page2.dart';
import '../../region/region_factory.dart';
import '../../utils/app_colors.dart';
import '../../utils/work_system_constants.dart';
import '../../utils/onboarding_config.dart';
import '../../utils/country_provider.dart';
import '../../region/us/us_labels.dart';
import '../settings/country_select_page.dart';

/// 首次进入App时的引导页——选择计薪方式
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  int? _selectedIndex;
  bool _isSaving = false;

  bool get _supportsMonthlyThreshold => RegionFactory.current
      .supportedWorkSystemTypes
      .contains(WorkSystemConstants.monthlyThresholdOvertime);

  /// index 0/1=月薪→第二页，2=时薪，3=月次精算（仅 JP）
  Future<void> _selectAndContinue(int index) async {
    if (_isSaving) return;

    setState(() => _selectedIndex = index);

    if (index == 0 || index == 1) {
      await OnboardingConfig.savePage1Index(index + 1);
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => OnboardingPage2(salaryType: index),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    if (index == 2) {
      await OnboardingConfig.savePage1Index(3);
      await PrefHelper().setWorkSystemType(WorkSystemConstants.hourlyWage);
    } else if (index == 3) {
      await OnboardingConfig.savePage1Index(4);
      await PrefHelper().setWorkSystemType(
        WorkSystemConstants.monthlyThresholdOvertime,
      );
    }
    if (!mounted) return;
    await OnboardingFinishHelper.completeOnboardingAndGoHome(context);
  }

  Future<void> _skipSetup() async {
    if (_isSaving) return;
    if (!mounted) return;
    await OnboardingFinishHelper.completeOnboardingAndGoHome(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(28, 28, 28, 28),
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const CountrySelectPage()),
                        );
                        if (mounted) {
                          setState(() => _selectedIndex = null);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3F4F6),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.public,
                                size: 18, color: Color(0xFF6B7280)),
                            const SizedBox(width: 8),
                            Text(
                              CountryProvider.instance.country.nativeName,
                              style: const TextStyle(
                                fontSize: 15,
                                color: Color(0xFF374151),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(Icons.keyboard_arrow_down_rounded,
                                size: 20, color: Color(0xFF6B7280)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      l10n.onboardingSelectTitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF111827),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      _buildOptionCard(
                        index: 0,
                        icon: Icons.calendar_today_rounded,
                        title: CountryProvider.instance.country == AppCountry.usa
                            ? UsLabels.onboardingTitle0
                            : l10n.onboardingOptionTitle0,
                        description:
                            CountryProvider.instance.country == AppCountry.usa
                                ? UsLabels.onboardingDesc0
                                : l10n.onboardingOptionDesc0,
                      ),
                      const SizedBox(height: 16),
                      _buildOptionCard(
                        index: 1,
                        icon: Icons.calendar_month_rounded,
                        title: CountryProvider.instance.country == AppCountry.usa
                            ? UsLabels.onboardingTitle1
                            : l10n.onboardingOptionTitle1,
                        description:
                            CountryProvider.instance.country == AppCountry.usa
                                ? UsLabels.onboardingDesc1
                                : l10n.onboardingOptionDesc1,
                      ),
                      const SizedBox(height: 16),
                      _buildOptionCard(
                        index: 2,
                        icon: Icons.schedule_rounded,
                        title: CountryProvider.instance.country == AppCountry.usa
                            ? UsLabels.onboardingTitle2
                            : l10n.onboardingOptionTitle2,
                        description:
                            CountryProvider.instance.country == AppCountry.usa
                                ? UsLabels.onboardingDesc2
                                : l10n.onboardingOptionDesc2,
                      ),
                      if (_supportsMonthlyThreshold) ...[
                        const SizedBox(height: 16),
                        _buildOptionCard(
                          index: 3,
                          icon: Icons.date_range_rounded,
                          title: l10n.onboardingOptionTitle3,
                          description: l10n.onboardingOptionDesc3,
                        ),
                      ],
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 32, top: 8),
                child: GestureDetector(
                  onTap: _skipSetup,
                  behavior: HitTestBehavior.opaque,
                  child: Text(
                    l10n.onboardingSkipSetup,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF9CA3AF),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOptionCard({
    required int index,
    required IconData icon,
    required String title,
    required String description,
  }) {
    final isSelected = _selectedIndex == index;

    return GestureDetector(
      onTap: () => _selectAndContinue(index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primary : const Color(0xFFE5E7EB),
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x14000000),
              offset: Offset(0, 2),
              blurRadius: 6,
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: AppColors.primary,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: isSelected
                          ? AppColors.primary
                          : const Color(0xFF111827),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF6B7280),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
