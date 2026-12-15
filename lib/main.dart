import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import 'splash_page.dart';
import 'utils/notification_helper.dart';
import 'utils/clock_shortcut_helper.dart';
import 'utils/language_provider.dart';
import 'utils/country_provider.dart';
import 'utils/break_deduction_config.dart';
import 'utils/leave_type_catalog.dart';
import 'l10n/app_l10n.dart';
import 'app/app_navigator.dart';
import 'app/app_rating_dialog.dart';
import 'firebase/app_remote_config.dart';
import 'firebase/firebase_ready.dart';
import 'pro/pro_service.dart';
import 'utils/app_colors.dart';
import 'utils/app_text.dart';
import 'utils/app_theme.dart';
import 'utils/app_sound.dart';
import 'boss/boss_workspace.dart';

export 'firebase/firebase_ready.dart' show firebaseReady;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.white,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );

  await ClockShortcutHelper.initialize();

  // 自建假别进内存后再开 UI，避免 isPaidLeaveType 读到空缓存
  await LeaveTypeCatalog.ensureLoaded();

  // Local/offline UI first. Firebase + App Check run in background;
  // AI / login / sync await [firebaseReady] when needed.
  // 已购状态先读本地；StoreKit 查询不挡第一帧。
  await ProService.instance.applyCachedEntitlements();

  // 老板版：启动时回到门店层级（保存上次打开员工的设置快照）。
  try {
    await BossWorkspace.instance.initializeForBoss();
  } catch (e, st) {
    debugPrint('BossWorkspace init failed: $e\n$st');
  }
  unawaited(_initFirebaseAndAppCheck());
  unawaited(_initSecondaryServices());
  unawaited(ProService.instance.ensureInitialized());

  runApp(const MyApp());
}

/// Completes [firebaseReady] after Core + App Check (or failure / timeout).
/// Does not block [runApp].
Future<void> _initFirebaseAndAppCheck() async {
  try {
    await Firebase.initializeApp().timeout(const Duration(seconds: 5));
    await _activateAppCheck().timeout(const Duration(seconds: 8));
    if (!firebaseReadyCompleter.isCompleted) {
      firebaseReadyCompleter.complete();
    }
    // Best-effort; failure must not block startup (uses in-app defaults).
    unawaited(AppRemoteConfig.ensureLoaded());
    unawaited(_linkProToFirebaseUser());
  } on TimeoutException catch (e, st) {
    debugPrint('Firebase initialization timed out: $e');
    if (!firebaseReadyCompleter.isCompleted) {
      firebaseReadyCompleter.completeError(e, st);
    }
  } catch (e, st) {
    debugPrint('Firebase initialization failed: $e');
    if (!firebaseReadyCompleter.isCompleted) {
      firebaseReadyCompleter.completeError(e, st);
    }
  }
}

Future<void> _initSecondaryServices() async {
  await NotificationHelper().initialize();
  await AppRatingDialog.ensureInstallTimeRecorded();
  await CountryProvider.instance.ensureCountryLoaded();
  await BreakDeductionConfig.ensureLoaded();
  // 预加载落袋音效，避免记工时偶发没声
  unawaited(AppSound.prepare());
}

Future<void> _linkProToFirebaseUser() async {
  try {
    await ProService.instance.ensureInitialized();
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null && uid.isNotEmpty) {
      await ProService.instance.linkFirebaseUser(uid);
    }
  } catch (e) {
    debugPrint('ProService: post-Firebase link skipped: $e');
  }
}

Future<void> _activateAppCheck() async {
  if (kDebugMode) {
    // Debug token is NOT in source code. Each device/emulator logs its own UUID
    // once (logcat / Xcode); register every UUID in Firebase Console →
    // App Check → Manage debug tokens (emulator +真机各一条).
    await FirebaseAppCheck.instance.activate(
      providerAndroid: const AndroidDebugProvider(),
      providerApple: const AppleDebugProvider(),
    );
    debugPrint(
      'App Check debug: search logcat for "App Check debug token" / '
      '"debug secret", add that UUID in Firebase Console (one entry per device).',
    );
  } else {
    await FirebaseAppCheck.instance.activate(
      providerAndroid: const AndroidPlayIntegrityProvider(),
      providerApple: const AppleAppAttestProvider(),
    );
  }
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    LanguageProvider.instance.addListener(_onLanguageChanged);
  }

  @override
  void dispose() {
    LanguageProvider.instance.removeListener(_onLanguageChanged);
    super.dispose();
  }

  void _onLanguageChanged() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: appNavigatorKey,
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      locale: LanguageProvider.instance.locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('zh'),
        Locale('zh', 'TW'),
        Locale('zh', 'HK'),
        Locale('en'),
        Locale('ja'),
        Locale('ko'),
        Locale('th'),
        Locale('id'),
      ],
      builder: (context, child) {
        final l10n = AppLocalizations.of(context);
        if (l10n != null) AppL10n.update(l10n);
        // 国产 ROM「强制粗体」仍关掉；字号允许小幅跟随系统（Dynamic Type）。
        final media = MediaQuery.of(context);
        final clamped = media.copyWith(
          boldText: false,
          textScaler: media.textScaler.clamp(
            minScaleFactor: 0.90,
            maxScaleFactor: 1.15,
          ),
        );
        return CupertinoTheme(
          data: CupertinoThemeData(
            brightness: clamped.platformBrightness,
            primaryColor: AppColors.primary,
            scaffoldBackgroundColor: AppColors.backgroundCanvas,
            barBackgroundColor: AppColors.backgroundWhite,
            textTheme: const CupertinoTextThemeData(
              textStyle: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w400,
                color: AppColors.textPrimary,
                height: 22 / 17,
                letterSpacing: -0.41,
              ),
              navTitleTextStyle: AppText.pageTitle,
              navLargeTitleTextStyle: TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
                letterSpacing: 0.37,
              ),
            ),
          ),
          child: MediaQuery(
            data: clamped,
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(),
      home: const SplashPage(),
    );
  }
}
