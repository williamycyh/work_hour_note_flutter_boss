import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import 'home_page.dart';
import 'utils/app_colors.dart';
import 'utils/country_provider.dart';
import 'utils/language_provider.dart';
import 'utils/onboarding_config.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  /// 到点必须离开闪屏，不依赖 _init 里某一步有没有写超时。
  static const _leaveAfter = Duration(seconds: 4);

  Timer? _leaveTimer;
  bool _left = false;
  /// 读不到引导标记时进首页，避免老用户被送回引导。
  bool _onboardingDone = true;

  @override
  void initState() {
    super.initState();
    _leaveTimer = Timer(_leaveAfter, _leave);
    _init();
  }

  @override
  void dispose() {
    _leaveTimer?.cancel();
    super.dispose();
  }

  void _leave() {
    if (_left || !mounted) return;
    _left = true;
    _leaveTimer?.cancel();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => const HomePage(),
      ),
    );
  }

  Future<void> _init() async {
    try {
      final prefs = await SharedPreferences.getInstance().timeout(
        const Duration(seconds: 2),
      );
      // 老板版：没有计薪方式选择引导（固定全记录模式），直接进入老板首页。
      _onboardingDone = true;
      if (!(prefs.getBool(OnboardingConfig.completed) ?? false)) {
        await prefs.setBool(OnboardingConfig.completed, true);
      }

      try {
        await LanguageProvider.instance.ensureInitialized().timeout(
          const Duration(seconds: 2),
        );
      } catch (e, st) {
        debugPrint('Splash: language init skipped: $e\n$st');
      }
      if (_left || !mounted) return;

      await Future.delayed(const Duration(milliseconds: 800));
      if (_left || !mounted) return;

      if (_onboardingDone) {
        try {
          await CountryProvider.instance.enterHome().timeout(
            const Duration(seconds: 2),
          );
        } catch (e, st) {
          debugPrint('Splash: enterHome skipped: $e\n$st');
        }
      } else {
        try {
          await prefs.setBool(OnboardingConfig.completed, false);
        } catch (e, st) {
          debugPrint('Splash: onboarding flag skipped: $e\n$st');
        }
      }
    } catch (e, st) {
      debugPrint('Splash: init failed, force leave: $e\n$st');
    }
    _leave();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: SizedBox(
            width: double.infinity,
            child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // 上方留白：占剩余空间的 38%，让 logo 偏上居中
              const Spacer(flex: 38),

              // Logo
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.10),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Image.asset(
                    'assets/icon/launcher_mini.png',
                    width: 64,
                    height: 64,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // App 名称
              Text(
                AppLocalizations.of(context)!.appTitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF111827),
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 6),

              // 标语
              Text(
                AppLocalizations.of(context)!.splashTagline,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: Color(0xFF9CA3AF),
                ),
              ),

              // 下方留白
              const Spacer(flex: 62),

              // 底部版权小字
              Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: Text(
                  '© ${DateTime.now().year} EasySalary',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFFD1D5DB),
                  ),
                ),
              ),
            ],
          ),
          ),
        ),
      ),
    );
  }
}
