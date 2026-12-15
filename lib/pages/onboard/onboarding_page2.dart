import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import '../../db/pref_helper.dart';
import 'onboarding_finish_helper.dart';
import '../../utils/app_colors.dart';
import '../../utils/work_system_constants.dart';
import '../../utils/onboarding_config.dart';
import '../../utils/country_provider.dart';
import '../../region/us/us_labels.dart';

/// 引导第二页——选择记录方式（月薪制用户专用）
/// [salaryType] 来自第一页选择：0=月薪固定工时，1=月薪排班/变体工时
class OnboardingPage2 extends StatefulWidget {
  const OnboardingPage2({super.key, required this.salaryType});

  /// 第一页传入的月薪类型（0 或 1）
  final int salaryType;

  @override
  State<OnboardingPage2> createState() => _OnboardingPage2State();
}

class _OnboardingPage2State extends State<OnboardingPage2> {
  int? _selectedIndex;
  bool _isSaving = false;

  // 第二页选项到 workSystemType 的映射
  // 0 = 加班时数  → type 1 (快速记加班)
  // 1 = 上下班时间 → type 2 (完整模式)
  // 2 = 每天总工时 → type 2 (完整模式)
  static const _systemTypeMap = [
    WorkSystemConstants.monthlySalaryOvertimeOnly,
    WorkSystemConstants.fullTimeRecord,
    WorkSystemConstants.fullTimeRecord,
  ];

  Future<void> _selectAndContinue(int optionIndex) async {
    if (_isSaving) return;
    setState(() {
      _selectedIndex = optionIndex;
      _isSaving = true;
    });

    final systemType = _systemTypeMap[optionIndex];
    await PrefHelper().setWorkSystemType(systemType);
    // Store as 1-based index to avoid ambiguity with default 0.
    await OnboardingConfig.savePage2Index(optionIndex + 1);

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
              // Back button row
              Padding(
                padding: const EdgeInsets.only(left: 8, top: 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 20,
                      color: Color(0xFF374151),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              ),

              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(28, 20, 28, 36),
                child: Column(
                  children: [
                    Text(
                      l10n.onboarding2Title,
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

              // Option cards
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      _buildOptionCard(
                        index: 0,
                        icon: Icons.bolt_rounded,
                        title: CountryProvider.instance.country == AppCountry.usa
                            ? UsLabels.onboarding2Title0
                            : l10n.onboarding2OptionTitle0,
                        description:
                            CountryProvider.instance.country == AppCountry.usa
                                ? UsLabels.onboarding2Desc0
                                : l10n.onboarding2OptionDesc0,
                      ),
                      const SizedBox(height: 16),
                      _buildOptionCard(
                        index: 1,
                        icon: Icons.schedule_rounded,
                        title: CountryProvider.instance.country == AppCountry.usa
                            ? UsLabels.onboarding2Title1
                            : l10n.onboarding2OptionTitle1,
                        description:
                            CountryProvider.instance.country == AppCountry.usa
                                ? UsLabels.onboarding2Desc1
                                : l10n.onboarding2OptionDesc1,
                      ),
                      const SizedBox(height: 16),
                      _buildOptionCard(
                        index: 2,
                        icon: Icons.hourglass_empty_rounded,
                        title: CountryProvider.instance.country == AppCountry.usa
                            ? UsLabels.onboarding2Title2
                            : l10n.onboarding2OptionTitle2,
                        description:
                            CountryProvider.instance.country == AppCountry.usa
                                ? UsLabels.onboarding2Desc2
                                : l10n.onboarding2OptionDesc2,
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),

              // Skip link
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
            // Icon container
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

            // Text + checkmark
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: isSelected
                                ? AppColors.primary
                                : const Color(0xFF111827),
                          ),
                        ),
                      ),
                      if (isSelected)
                        const Icon(
                          Icons.check_circle_outline_rounded,
                          color: AppColors.primary,
                          size: 22,
                        ),
                    ],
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
