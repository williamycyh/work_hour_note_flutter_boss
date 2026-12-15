import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_th.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
    Locale('ja'),
    Locale('ko'),
    Locale('th'),
    Locale('zh'),
    Locale('zh', 'HK'),
    Locale('zh', 'TW'),
  ];

  /// The title of the application
  ///
  /// In zh, this message translates to:
  /// **'薪水算算老闆版'**
  String get appTitle;

  /// No description provided for @tabHome.
  ///
  /// In zh, this message translates to:
  /// **'首页'**
  String get tabHome;

  /// No description provided for @tabClockIn.
  ///
  /// In zh, this message translates to:
  /// **'打卡'**
  String get tabClockIn;

  /// No description provided for @tabMine.
  ///
  /// In zh, this message translates to:
  /// **'我的'**
  String get tabMine;

  /// No description provided for @btnAddOvertime.
  ///
  /// In zh, this message translates to:
  /// **'加班'**
  String get btnAddOvertime;

  /// No description provided for @btnAddRecord.
  ///
  /// In zh, this message translates to:
  /// **'记工时'**
  String get btnAddRecord;

  /// No description provided for @btnAddHours.
  ///
  /// In zh, this message translates to:
  /// **'工时'**
  String get btnAddHours;

  /// No description provided for @labelNetSalary.
  ///
  /// In zh, this message translates to:
  /// **'到手工资'**
  String get labelNetSalary;

  /// No description provided for @labelWorkHours.
  ///
  /// In zh, this message translates to:
  /// **'工作时长'**
  String get labelWorkHours;

  /// No description provided for @labelWorkIncome.
  ///
  /// In zh, this message translates to:
  /// **'预计收入'**
  String get labelWorkIncome;

  /// No description provided for @actionCalendar.
  ///
  /// In zh, this message translates to:
  /// **'日历'**
  String get actionCalendar;

  /// No description provided for @actionExport.
  ///
  /// In zh, this message translates to:
  /// **'导出'**
  String get actionExport;

  /// No description provided for @actionBackup.
  ///
  /// In zh, this message translates to:
  /// **'备份数据'**
  String get actionBackup;

  /// No description provided for @actionStatistics.
  ///
  /// In zh, this message translates to:
  /// **'统计'**
  String get actionStatistics;

  /// No description provided for @sectionTodayRecords.
  ///
  /// In zh, this message translates to:
  /// **'今日记录'**
  String get sectionTodayRecords;

  /// No description provided for @emptyTodayRecords.
  ///
  /// In zh, this message translates to:
  /// **'今日暂无记录，点击添加。'**
  String get emptyTodayRecords;

  /// No description provided for @emptyTodayRecordsTitle.
  ///
  /// In zh, this message translates to:
  /// **'今日暂无记录。'**
  String get emptyTodayRecordsTitle;

  /// No description provided for @emptyTodayRecordsHint.
  ///
  /// In zh, this message translates to:
  /// **'点击开始记工时'**
  String get emptyTodayRecordsHint;

  /// No description provided for @dialogDeleteTitle.
  ///
  /// In zh, this message translates to:
  /// **'确认删除'**
  String get dialogDeleteTitle;

  /// No description provided for @dialogDeleteContent.
  ///
  /// In zh, this message translates to:
  /// **'确定要删除这条记录吗？'**
  String get dialogDeleteContent;

  /// No description provided for @btnCancel.
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get btnCancel;

  /// No description provided for @btnDelete.
  ///
  /// In zh, this message translates to:
  /// **'删除'**
  String get btnDelete;

  /// No description provided for @btnConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确认'**
  String get btnConfirm;

  /// No description provided for @btnStart.
  ///
  /// In zh, this message translates to:
  /// **'开始'**
  String get btnStart;

  /// No description provided for @splashTagline.
  ///
  /// In zh, this message translates to:
  /// **'简单记工时，精准算薪水'**
  String get splashTagline;

  /// No description provided for @splashAgreeText.
  ///
  /// In zh, this message translates to:
  /// **'点击「开始」即代表您同意'**
  String get splashAgreeText;

  /// No description provided for @loginAgreePrefix.
  ///
  /// In zh, this message translates to:
  /// **'注册或登录即表示您同意本程序的'**
  String get loginAgreePrefix;

  /// No description provided for @loginAgreeAnd.
  ///
  /// In zh, this message translates to:
  /// **'与'**
  String get loginAgreeAnd;

  /// No description provided for @splashPrivacyPolicy.
  ///
  /// In zh, this message translates to:
  /// **'隐私政策'**
  String get splashPrivacyPolicy;

  /// No description provided for @labelJobFilter.
  ///
  /// In zh, this message translates to:
  /// **'工作筛选：'**
  String get labelJobFilter;

  /// No description provided for @labelAllJobs.
  ///
  /// In zh, this message translates to:
  /// **'全部工作'**
  String get labelAllJobs;

  /// No description provided for @labelSelectColor.
  ///
  /// In zh, this message translates to:
  /// **'选择颜色'**
  String get labelSelectColor;

  /// No description provided for @labelRecordColorHint.
  ///
  /// In zh, this message translates to:
  /// **'选择一个颜色用于标记此记录，会同步体现在日历中。'**
  String get labelRecordColorHint;

  /// No description provided for @btnLogin.
  ///
  /// In zh, this message translates to:
  /// **'去登录'**
  String get btnLogin;

  /// No description provided for @msgBackupStarted.
  ///
  /// In zh, this message translates to:
  /// **'开始备份...'**
  String get msgBackupStarted;

  /// No description provided for @msgBackupCompleted.
  ///
  /// In zh, this message translates to:
  /// **'备份完成'**
  String get msgBackupCompleted;

  /// No description provided for @msgBackupFailed.
  ///
  /// In zh, this message translates to:
  /// **'备份失败: {error}'**
  String msgBackupFailed(Object error);

  /// No description provided for @msgManualBackupSuccess.
  ///
  /// In zh, this message translates to:
  /// **'备份成功 {count} 条'**
  String msgManualBackupSuccess(Object count);

  /// No description provided for @msgBackupNothingPending.
  ///
  /// In zh, this message translates to:
  /// **'没有需要备份的'**
  String get msgBackupNothingPending;

  /// No description provided for @labelLocating.
  ///
  /// In zh, this message translates to:
  /// **'定位中...'**
  String get labelLocating;

  /// No description provided for @labelLocationUnknownPermission.
  ///
  /// In zh, this message translates to:
  /// **'未知(无权限)'**
  String get labelLocationUnknownPermission;

  /// No description provided for @labelLocationUnknown.
  ///
  /// In zh, this message translates to:
  /// **'未知'**
  String get labelLocationUnknown;

  /// No description provided for @msgClockInSuccess.
  ///
  /// In zh, this message translates to:
  /// **'上班打卡成功'**
  String get msgClockInSuccess;

  /// No description provided for @msgClockInBeforeClockOut.
  ///
  /// In zh, this message translates to:
  /// **'请先完成上班打卡'**
  String get msgClockInBeforeClockOut;

  /// No description provided for @msgClockOutSuccess.
  ///
  /// In zh, this message translates to:
  /// **'下班打卡成功'**
  String get msgClockOutSuccess;

  /// No description provided for @msgUpdateClockInFailed.
  ///
  /// In zh, this message translates to:
  /// **'下班打卡后无法更新上班打卡时间'**
  String get msgUpdateClockInFailed;

  /// No description provided for @msgUpdateClockInSuccess.
  ///
  /// In zh, this message translates to:
  /// **'上班打卡时间已更新'**
  String get msgUpdateClockInSuccess;

  /// No description provided for @msgUpdateClockOutSuccess.
  ///
  /// In zh, this message translates to:
  /// **'下班打卡时间已更新'**
  String get msgUpdateClockOutSuccess;

  /// No description provided for @msgClockOutSuccessWithHours.
  ///
  /// In zh, this message translates to:
  /// **'下班成功，工时：{hours}'**
  String msgClockOutSuccessWithHours(Object hours);

  /// No description provided for @msgUpdateClockOutSuccessWithHours.
  ///
  /// In zh, this message translates to:
  /// **'已更新，工时：{hours}'**
  String msgUpdateClockOutSuccessWithHours(Object hours);

  /// No description provided for @msgPleaseClockInFirst.
  ///
  /// In zh, this message translates to:
  /// **'请先进行上班打卡'**
  String get msgPleaseClockInFirst;

  /// No description provided for @msgUndoClockOutNoMatch.
  ///
  /// In zh, this message translates to:
  /// **'未找到对应打卡记录，下班状态已清除，请到日历中核对或删除记录'**
  String get msgUndoClockOutNoMatch;

  /// No description provided for @msgJobWorkHours.
  ///
  /// In zh, this message translates to:
  /// **'{job}工作{hours}'**
  String msgJobWorkHours(Object job, Object hours);

  /// No description provided for @msgPleaseAddJobFirst.
  ///
  /// In zh, this message translates to:
  /// **'请先添加工作项目'**
  String get msgPleaseAddJobFirst;

  /// No description provided for @msgPleaseSetHourlyBase.
  ///
  /// In zh, this message translates to:
  /// **'请先设置时薪基础'**
  String get msgPleaseSetHourlyBase;

  /// No description provided for @msgPleaseSetSalary.
  ///
  /// In zh, this message translates to:
  /// **'请先设置薪资'**
  String get msgPleaseSetSalary;

  /// No description provided for @msgSaveFailed.
  ///
  /// In zh, this message translates to:
  /// **'保存失败：{error}'**
  String msgSaveFailed(Object error);

  /// No description provided for @labelPleaseSelectJob.
  ///
  /// In zh, this message translates to:
  /// **'请选择工作'**
  String get labelPleaseSelectJob;

  /// No description provided for @labelPleaseSetCompanyName.
  ///
  /// In zh, this message translates to:
  /// **'请先设置公司名称'**
  String get labelPleaseSetCompanyName;

  /// No description provided for @labelJobDefault.
  ///
  /// In zh, this message translates to:
  /// **'工作'**
  String get labelJobDefault;

  /// No description provided for @btnUpdateClock.
  ///
  /// In zh, this message translates to:
  /// **'更新打卡'**
  String get btnUpdateClock;

  /// No description provided for @labelNotClocked.
  ///
  /// In zh, this message translates to:
  /// **'未打卡'**
  String get labelNotClocked;

  /// No description provided for @msgClockedAt.
  ///
  /// In zh, this message translates to:
  /// **'{time}已打卡'**
  String msgClockedAt(Object time);

  /// No description provided for @btnClockIn.
  ///
  /// In zh, this message translates to:
  /// **'上班打卡'**
  String get btnClockIn;

  /// No description provided for @btnClockOut.
  ///
  /// In zh, this message translates to:
  /// **'下班打卡'**
  String get btnClockOut;

  /// No description provided for @btnClocked.
  ///
  /// In zh, this message translates to:
  /// **'已打卡'**
  String get btnClocked;

  /// No description provided for @incompletePunchBannerTitle.
  ///
  /// In zh, this message translates to:
  /// **'未完成打卡'**
  String get incompletePunchBannerTitle;

  /// No description provided for @incompletePunchBannerMessage.
  ///
  /// In zh, this message translates to:
  /// **'{date} {time} 已上班，尚未下班'**
  String incompletePunchBannerMessage(String date, String time);

  /// No description provided for @btnMakeUpClockOut.
  ///
  /// In zh, this message translates to:
  /// **'补打下班'**
  String get btnMakeUpClockOut;

  /// No description provided for @btnClockOutNow.
  ///
  /// In zh, this message translates to:
  /// **'立即下班'**
  String get btnClockOutNow;

  /// No description provided for @btnDismissIncompletePunch.
  ///
  /// In zh, this message translates to:
  /// **'放弃'**
  String get btnDismissIncompletePunch;

  /// No description provided for @dialogDismissIncompleteTitle.
  ///
  /// In zh, this message translates to:
  /// **'放弃此次打卡？'**
  String get dialogDismissIncompleteTitle;

  /// No description provided for @dialogDismissIncompleteContent.
  ///
  /// In zh, this message translates to:
  /// **'将清除该日的上班打卡记录，且不会记入工时。'**
  String get dialogDismissIncompleteContent;

  /// No description provided for @notificationIncompletePunchTitle.
  ///
  /// In zh, this message translates to:
  /// **'尚有未完成打卡'**
  String get notificationIncompletePunchTitle;

  /// No description provided for @notificationIncompletePunchBody.
  ///
  /// In zh, this message translates to:
  /// **'{date} {time} 已上班，请补打下班'**
  String notificationIncompletePunchBody(String date, String time);

  /// No description provided for @labelLoginClick.
  ///
  /// In zh, this message translates to:
  /// **'点击登录'**
  String get labelLoginClick;

  /// No description provided for @labelGuestMode.
  ///
  /// In zh, this message translates to:
  /// **'游客模式'**
  String get labelGuestMode;

  /// No description provided for @labelClickAvatarLogin.
  ///
  /// In zh, this message translates to:
  /// **'登录账户以同步数据'**
  String get labelClickAvatarLogin;

  /// No description provided for @labelDataEncryptionOn.
  ///
  /// In zh, this message translates to:
  /// **'数据加密保护已开启'**
  String get labelDataEncryptionOn;

  /// No description provided for @labelUser.
  ///
  /// In zh, this message translates to:
  /// **'用户'**
  String get labelUser;

  /// No description provided for @labelNotLoggedIn.
  ///
  /// In zh, this message translates to:
  /// **'未登录'**
  String get labelNotLoggedIn;

  /// No description provided for @labelClockIn.
  ///
  /// In zh, this message translates to:
  /// **'上班'**
  String get labelClockIn;

  /// No description provided for @labelClockOut.
  ///
  /// In zh, this message translates to:
  /// **'下班'**
  String get labelClockOut;

  /// No description provided for @notificationClockInTitle.
  ///
  /// In zh, this message translates to:
  /// **'早安！记得打卡上班喔'**
  String get notificationClockInTitle;

  /// No description provided for @notificationClockInBody.
  ///
  /// In zh, this message translates to:
  /// **'开启活力的一天，别忘了打卡纪录出勤！'**
  String get notificationClockInBody;

  /// No description provided for @notificationClockOutTitle.
  ///
  /// In zh, this message translates to:
  /// **'辛苦了！下班记得打卡'**
  String get notificationClockOutTitle;

  /// No description provided for @notificationClockOutBody.
  ///
  /// In zh, this message translates to:
  /// **'忙完就快点回家休息，别忘了打卡再走喔！'**
  String get notificationClockOutBody;

  /// No description provided for @notificationShiftClockInTitle.
  ///
  /// In zh, this message translates to:
  /// **'「{shift}」上班打卡提醒'**
  String notificationShiftClockInTitle(String shift);

  /// No description provided for @notificationShiftClockOutTitle.
  ///
  /// In zh, this message translates to:
  /// **'「{shift}」下班打卡提醒'**
  String notificationShiftClockOutTitle(String shift);

  /// No description provided for @notificationWorkHoursTitle.
  ///
  /// In zh, this message translates to:
  /// **'工时纪录提醒'**
  String get notificationWorkHoursTitle;

  /// No description provided for @notificationWorkHoursBody.
  ///
  /// In zh, this message translates to:
  /// **'记得记录今天的工时哦！'**
  String get notificationWorkHoursBody;

  /// No description provided for @msgLogout.
  ///
  /// In zh, this message translates to:
  /// **'已退出登录'**
  String get msgLogout;

  /// No description provided for @menuDeleteAccount.
  ///
  /// In zh, this message translates to:
  /// **'删除账号'**
  String get menuDeleteAccount;

  /// No description provided for @dialogDeleteAccountTitle.
  ///
  /// In zh, this message translates to:
  /// **'删除账号'**
  String get dialogDeleteAccountTitle;

  /// No description provided for @dialogDeleteAccountContent.
  ///
  /// In zh, this message translates to:
  /// **'此操作不可恢复。您的账号及云端备份数据将被永久删除，请确认是否继续？'**
  String get dialogDeleteAccountContent;

  /// No description provided for @msgDeleteAccountSuccess.
  ///
  /// In zh, this message translates to:
  /// **'账号已删除'**
  String get msgDeleteAccountSuccess;

  /// No description provided for @msgDeleteAccountFailed.
  ///
  /// In zh, this message translates to:
  /// **'删除失败：{error}'**
  String msgDeleteAccountFailed(Object error);

  /// No description provided for @msgDeleteAccountReauthRequired.
  ///
  /// In zh, this message translates to:
  /// **'为了账号安全，请先退出并重新登录后再删除账号'**
  String get msgDeleteAccountReauthRequired;

  /// No description provided for @btnDeleteAccountConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确认删除'**
  String get btnDeleteAccountConfirm;

  /// No description provided for @dialogLogoutTitle.
  ///
  /// In zh, this message translates to:
  /// **'确认退出登录'**
  String get dialogLogoutTitle;

  /// No description provided for @dialogLogoutContent.
  ///
  /// In zh, this message translates to:
  /// **'确定要退出当前账号吗？'**
  String get dialogLogoutContent;

  /// No description provided for @msgLoginRequired.
  ///
  /// In zh, this message translates to:
  /// **'请先登录'**
  String get msgLoginRequired;

  /// No description provided for @msgInviteShare.
  ///
  /// In zh, this message translates to:
  /// **'我在使用记加班App，邀请你一起来用！注册填写我的邀请码：{inviteCode}，即可获得VIP特权！'**
  String msgInviteShare(Object inviteCode);

  /// No description provided for @dialogInviteCodeTitle.
  ///
  /// In zh, this message translates to:
  /// **'输入邀请码'**
  String get dialogInviteCodeTitle;

  /// No description provided for @inputInviteCodeHint.
  ///
  /// In zh, this message translates to:
  /// **'请输入好友的邀请码'**
  String get inputInviteCodeHint;

  /// No description provided for @msgInviteCodeSuccess.
  ///
  /// In zh, this message translates to:
  /// **'邀请码兑换成功！'**
  String get msgInviteCodeSuccess;

  /// No description provided for @msgInviteCodeFailed.
  ///
  /// In zh, this message translates to:
  /// **'兑换失败，请检查邀请码或是否已兑换'**
  String get msgInviteCodeFailed;

  /// No description provided for @btnLogout.
  ///
  /// In zh, this message translates to:
  /// **'退出登录'**
  String get btnLogout;

  /// No description provided for @btnLoginImmediately.
  ///
  /// In zh, this message translates to:
  /// **'立即登录'**
  String get btnLoginImmediately;

  /// No description provided for @menuVipStatus.
  ///
  /// In zh, this message translates to:
  /// **'专业版状态'**
  String get menuVipStatus;

  /// No description provided for @labelActivated.
  ///
  /// In zh, this message translates to:
  /// **'已开通'**
  String get labelActivated;

  /// No description provided for @labelNotActivated.
  ///
  /// In zh, this message translates to:
  /// **'未开通'**
  String get labelNotActivated;

  /// No description provided for @menuPro.
  ///
  /// In zh, this message translates to:
  /// **'{appName}专业版'**
  String menuPro(String appName);

  /// No description provided for @proPaywallTitle.
  ///
  /// In zh, this message translates to:
  /// **'升级专业版'**
  String get proPaywallTitle;

  /// No description provided for @proPaywallHeadline.
  ///
  /// In zh, this message translates to:
  /// **'升级{appName}专业版'**
  String proPaywallHeadline(String appName);

  /// No description provided for @proPaywallSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'自动备份、云端恢复、报表导出。'**
  String get proPaywallSubtitle;

  /// No description provided for @proSaveBadge.
  ///
  /// In zh, this message translates to:
  /// **'省 {percent}%'**
  String proSaveBadge(int percent);

  /// No description provided for @proYearlyPerMonthHint.
  ///
  /// In zh, this message translates to:
  /// **'约合 {price}/月'**
  String proYearlyPerMonthHint(String price);

  /// No description provided for @proMonthlyBilledHint.
  ///
  /// In zh, this message translates to:
  /// **'每月 {price}'**
  String proMonthlyBilledHint(String price);

  /// No description provided for @proLinkTerms.
  ///
  /// In zh, this message translates to:
  /// **'服务条款'**
  String get proLinkTerms;

  /// No description provided for @proLinkPrivacy.
  ///
  /// In zh, this message translates to:
  /// **'隐私政策'**
  String get proLinkPrivacy;

  /// No description provided for @proFeatureAi.
  ///
  /// In zh, this message translates to:
  /// **'AI 助理每日可用次数更多'**
  String get proFeatureAi;

  /// No description provided for @proFeatureBackup.
  ///
  /// In zh, this message translates to:
  /// **'自动备份数据到云端'**
  String get proFeatureBackup;

  /// No description provided for @proFeatureRestore.
  ///
  /// In zh, this message translates to:
  /// **'从云端恢复数据'**
  String get proFeatureRestore;

  /// No description provided for @proFeatureExport.
  ///
  /// In zh, this message translates to:
  /// **'导出工时与薪资报表'**
  String get proFeatureExport;

  /// No description provided for @proSubscribeMonthly.
  ///
  /// In zh, this message translates to:
  /// **'连续包月'**
  String get proSubscribeMonthly;

  /// No description provided for @proSubscribeYearly.
  ///
  /// In zh, this message translates to:
  /// **'连续包年'**
  String get proSubscribeYearly;

  /// No description provided for @proSubscribeLifetime.
  ///
  /// In zh, this message translates to:
  /// **'永久买断'**
  String get proSubscribeLifetime;

  /// No description provided for @proManageSubscription.
  ///
  /// In zh, this message translates to:
  /// **'管理订阅'**
  String get proManageSubscription;

  /// No description provided for @proLifetimeOwnedCta.
  ///
  /// In zh, this message translates to:
  /// **'完成'**
  String get proLifetimeOwnedCta;

  /// No description provided for @proActiveHeadline.
  ///
  /// In zh, this message translates to:
  /// **'您已开通专业版'**
  String get proActiveHeadline;

  /// No description provided for @proActiveLead.
  ///
  /// In zh, this message translates to:
  /// **'以下功能已可用。如需取消或更换方案，请前往 {store} 设置。'**
  String proActiveLead(String store);

  /// No description provided for @proActiveLeadLifetime.
  ///
  /// In zh, this message translates to:
  /// **'您已一次买断专业版，以下功能已永久可用。'**
  String get proActiveLeadLifetime;

  /// No description provided for @proBenefitsTitle.
  ///
  /// In zh, this message translates to:
  /// **'专业版权益'**
  String get proBenefitsTitle;

  /// No description provided for @proPlansTitle.
  ///
  /// In zh, this message translates to:
  /// **'选择方案'**
  String get proPlansTitle;

  /// No description provided for @proUpgradeCta.
  ///
  /// In zh, this message translates to:
  /// **'立即升级'**
  String get proUpgradeCta;

  /// No description provided for @proRestorePurchases.
  ///
  /// In zh, this message translates to:
  /// **'恢复购买'**
  String get proRestorePurchases;

  /// No description provided for @proRestoreSuccess.
  ///
  /// In zh, this message translates to:
  /// **'专业版已恢复'**
  String get proRestoreSuccess;

  /// No description provided for @proRestoreNothing.
  ///
  /// In zh, this message translates to:
  /// **'未找到可恢复的购买记录'**
  String get proRestoreNothing;

  /// No description provided for @proPurchaseSuccess.
  ///
  /// In zh, this message translates to:
  /// **'专业版已开通'**
  String get proPurchaseSuccess;

  /// No description provided for @proPurchaseFailed.
  ///
  /// In zh, this message translates to:
  /// **'购买失败，请稍后重试'**
  String get proPurchaseFailed;

  /// No description provided for @proOfferingsUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'暂时无法获取订阅方案，请稍后重试'**
  String get proOfferingsUnavailable;

  /// No description provided for @proNotConfigured.
  ///
  /// In zh, this message translates to:
  /// **'暂时无法完成购买，请稍后重试'**
  String get proNotConfigured;

  /// No description provided for @proLegalNote.
  ///
  /// In zh, this message translates to:
  /// **'费用将通过 {store} 收取并自动续订，可随时在 {store} 设置中取消。'**
  String proLegalNote(String store);

  /// No description provided for @proAiQuotaExceeded.
  ///
  /// In zh, this message translates to:
  /// **'今日 AI 次数已用完。升级专业版可提升每日可用次数。'**
  String get proAiQuotaExceeded;

  /// No description provided for @proAutoBackupNeedsPro.
  ///
  /// In zh, this message translates to:
  /// **'自动备份为专业版功能，「立即备份」仍可免费使用。'**
  String get proAutoBackupNeedsPro;

  /// No description provided for @proCloudRestoreNeedsPro.
  ///
  /// In zh, this message translates to:
  /// **'从云端恢复为专业版功能。'**
  String get proCloudRestoreNeedsPro;

  /// No description provided for @proBadgeLabel.
  ///
  /// In zh, this message translates to:
  /// **'专业版'**
  String get proBadgeLabel;

  /// No description provided for @exportFormatCsv.
  ///
  /// In zh, this message translates to:
  /// **'CSV'**
  String get exportFormatCsv;

  /// No description provided for @exportFormatPdf.
  ///
  /// In zh, this message translates to:
  /// **'PDF 报表'**
  String get exportFormatPdf;

  /// No description provided for @exportPdfTitle.
  ///
  /// In zh, this message translates to:
  /// **'工时报表'**
  String get exportPdfTitle;

  /// No description provided for @menuAutoBackup.
  ///
  /// In zh, this message translates to:
  /// **'自动备份'**
  String get menuAutoBackup;

  /// No description provided for @msgLoginRequiredBackup.
  ///
  /// In zh, this message translates to:
  /// **'请先登录账号'**
  String get msgLoginRequiredBackup;

  /// No description provided for @menuBackupNow.
  ///
  /// In zh, this message translates to:
  /// **'立即备份'**
  String get menuBackupNow;

  /// No description provided for @labelUnsyncedItems.
  ///
  /// In zh, this message translates to:
  /// **'{count} 条数据待备份'**
  String labelUnsyncedItems(Object count);

  /// No description provided for @labelAllBackedUp.
  ///
  /// In zh, this message translates to:
  /// **'已全部备份'**
  String get labelAllBackedUp;

  /// No description provided for @menuRestoreFromCloud.
  ///
  /// In zh, this message translates to:
  /// **'恢复云端记录'**
  String get menuRestoreFromCloud;

  /// No description provided for @dialogSyncCloudTitle.
  ///
  /// In zh, this message translates to:
  /// **'同步云端数据'**
  String get dialogSyncCloudTitle;

  /// No description provided for @dialogSyncCloudDesc.
  ///
  /// In zh, this message translates to:
  /// **'系统将自动整合多设备记录，确保您的数据更新至最新状态；此过程会保留您当前的本地修改，不会进行覆盖。'**
  String get dialogSyncCloudDesc;

  /// No description provided for @labelSyncProgress.
  ///
  /// In zh, this message translates to:
  /// **'同步进度'**
  String get labelSyncProgress;

  /// No description provided for @msgSyncCompleted.
  ///
  /// In zh, this message translates to:
  /// **'同步完成'**
  String get msgSyncCompleted;

  /// No description provided for @msgSyncCompletedWithCounts.
  ///
  /// In zh, this message translates to:
  /// **'已恢复 {workRecords} 条工时记录。'**
  String msgSyncCompletedWithCounts(Object workRecords);

  /// No description provided for @msgSyncFailed.
  ///
  /// In zh, this message translates to:
  /// **'同步失败：{error}'**
  String msgSyncFailed(Object error);

  /// No description provided for @btnSyncNow.
  ///
  /// In zh, this message translates to:
  /// **'立即同步'**
  String get btnSyncNow;

  /// No description provided for @msgLoginRequiredBackupNow.
  ///
  /// In zh, this message translates to:
  /// **'请先登录账号以备份数据'**
  String get msgLoginRequiredBackupNow;

  /// No description provided for @menuInvite.
  ///
  /// In zh, this message translates to:
  /// **'邀请好友 (已邀请 {count} 人)'**
  String menuInvite(Object count);

  /// No description provided for @menuInviteSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'邀请新用户注册，双方均可获得VIP时长'**
  String get menuInviteSubtitle;

  /// No description provided for @menuInputInviteCode.
  ///
  /// In zh, this message translates to:
  /// **'输入邀请码'**
  String get menuInputInviteCode;

  /// No description provided for @menuSettings.
  ///
  /// In zh, this message translates to:
  /// **'设置'**
  String get menuSettings;

  /// No description provided for @menuAbout.
  ///
  /// In zh, this message translates to:
  /// **'关于应用'**
  String get menuAbout;

  /// No description provided for @menuShareApp.
  ///
  /// In zh, this message translates to:
  /// **'分享 App'**
  String get menuShareApp;

  /// No description provided for @msgShareApp.
  ///
  /// In zh, this message translates to:
  /// **'最近用「薪水算算」记工时、算薪水，真的方便很多！加班费、薪资直接算，推荐你也试试看～'**
  String get msgShareApp;

  /// No description provided for @menuFeedback.
  ///
  /// In zh, this message translates to:
  /// **'意见反馈'**
  String get menuFeedback;

  /// No description provided for @menuRateApp.
  ///
  /// In zh, this message translates to:
  /// **'给我们评分 ⭐⭐⭐⭐⭐'**
  String get menuRateApp;

  /// No description provided for @export_header_shift.
  ///
  /// In zh, this message translates to:
  /// **'排班'**
  String get export_header_shift;

  /// No description provided for @export_header_normal_wage.
  ///
  /// In zh, this message translates to:
  /// **'正常工资'**
  String get export_header_normal_wage;

  /// No description provided for @export_header_leave_deduction.
  ///
  /// In zh, this message translates to:
  /// **'请假扣减金额'**
  String get export_header_leave_deduction;

  /// No description provided for @export_header_leave_duration_hours.
  ///
  /// In zh, this message translates to:
  /// **'请假时长(小时)'**
  String get export_header_leave_duration_hours;

  /// No description provided for @export_header_work_day_type.
  ///
  /// In zh, this message translates to:
  /// **'工作日类型'**
  String get export_header_work_day_type;

  /// No description provided for @export_header_is_emergency.
  ///
  /// In zh, this message translates to:
  /// **'是否紧急出勤'**
  String get export_header_is_emergency;

  /// No description provided for @export_header_late_night_duration.
  ///
  /// In zh, this message translates to:
  /// **'深夜时长(小时)'**
  String get export_header_late_night_duration;

  /// No description provided for @export_header_late_night_wage.
  ///
  /// In zh, this message translates to:
  /// **'深夜津贴'**
  String get export_header_late_night_wage;

  /// No description provided for @export_dialog_select_fields.
  ///
  /// In zh, this message translates to:
  /// **'选择导出字段'**
  String get export_dialog_select_fields;

  /// No description provided for @export_dialog_section_basic.
  ///
  /// In zh, this message translates to:
  /// **'基础字段'**
  String get export_dialog_section_basic;

  /// No description provided for @export_dialog_section_income.
  ///
  /// In zh, this message translates to:
  /// **'收入相关'**
  String get export_dialog_section_income;

  /// No description provided for @export_dialog_section_leave.
  ///
  /// In zh, this message translates to:
  /// **'请假与类型'**
  String get export_dialog_section_leave;

  /// No description provided for @export_error_file_not_exists.
  ///
  /// In zh, this message translates to:
  /// **'文件已不存在'**
  String get export_error_file_not_exists;

  /// No description provided for @export_error_cannot_open_file.
  ///
  /// In zh, this message translates to:
  /// **'无法打开文件：{msg}'**
  String export_error_cannot_open_file(Object msg);

  /// No description provided for @export_error_share_failed.
  ///
  /// In zh, this message translates to:
  /// **'分享失败'**
  String get export_error_share_failed;

  /// No description provided for @export_confirm_delete_title.
  ///
  /// In zh, this message translates to:
  /// **'删除确认'**
  String get export_confirm_delete_title;

  /// No description provided for @export_confirm_delete_content.
  ///
  /// In zh, this message translates to:
  /// **'确定要删除这个导出文件吗？\n{fileName}'**
  String export_confirm_delete_content(Object fileName);

  /// No description provided for @export_button_delete.
  ///
  /// In zh, this message translates to:
  /// **'删除'**
  String get export_button_delete;

  /// No description provided for @export_error_select_one_field.
  ///
  /// In zh, this message translates to:
  /// **'至少需要选择一个字段'**
  String get export_error_select_one_field;

  /// No description provided for @export_history_prev_cycle.
  ///
  /// In zh, this message translates to:
  /// **'上一周期'**
  String get export_history_prev_cycle;

  /// No description provided for @export_history_next_cycle.
  ///
  /// In zh, this message translates to:
  /// **'下一周期'**
  String get export_history_next_cycle;

  /// No description provided for @export_history_title.
  ///
  /// In zh, this message translates to:
  /// **'导出历史'**
  String get export_history_title;

  /// No description provided for @export_button_share.
  ///
  /// In zh, this message translates to:
  /// **'分享'**
  String get export_button_share;

  /// No description provided for @labelDeviceId.
  ///
  /// In zh, this message translates to:
  /// **'Device ID: {deviceId}'**
  String labelDeviceId(Object deviceId);

  /// No description provided for @reminderBefore5Min.
  ///
  /// In zh, this message translates to:
  /// **'上班前5分钟'**
  String get reminderBefore5Min;

  /// No description provided for @reminderBefore10Min.
  ///
  /// In zh, this message translates to:
  /// **'上班前10分钟'**
  String get reminderBefore10Min;

  /// No description provided for @reminderBefore15Min.
  ///
  /// In zh, this message translates to:
  /// **'上班前15分钟'**
  String get reminderBefore15Min;

  /// No description provided for @reminderBefore30Min.
  ///
  /// In zh, this message translates to:
  /// **'上班前30分钟'**
  String get reminderBefore30Min;

  /// No description provided for @reminderBefore1Hour.
  ///
  /// In zh, this message translates to:
  /// **'上班前1小时'**
  String get reminderBefore1Hour;

  /// No description provided for @reminderAfter5Min.
  ///
  /// In zh, this message translates to:
  /// **'下班后5分钟'**
  String get reminderAfter5Min;

  /// No description provided for @reminderAfter10Min.
  ///
  /// In zh, this message translates to:
  /// **'下班后10分钟'**
  String get reminderAfter10Min;

  /// No description provided for @reminderAfter15Min.
  ///
  /// In zh, this message translates to:
  /// **'下班后15分钟'**
  String get reminderAfter15Min;

  /// No description provided for @reminderAfter30Min.
  ///
  /// In zh, this message translates to:
  /// **'下班后30分钟'**
  String get reminderAfter30Min;

  /// No description provided for @reminderAfter1Hour.
  ///
  /// In zh, this message translates to:
  /// **'下班后1小时'**
  String get reminderAfter1Hour;

  /// No description provided for @reminderAtClockOutTime.
  ///
  /// In zh, this message translates to:
  /// **'下班时间'**
  String get reminderAtClockOutTime;

  /// No description provided for @dialogSelectReminderTime.
  ///
  /// In zh, this message translates to:
  /// **'选择提醒时间'**
  String get dialogSelectReminderTime;

  /// No description provided for @dialogSelectClockInTime.
  ///
  /// In zh, this message translates to:
  /// **'选择上班时间'**
  String get dialogSelectClockInTime;

  /// No description provided for @dialogSelectClockOutTime.
  ///
  /// In zh, this message translates to:
  /// **'选择下班时间'**
  String get dialogSelectClockOutTime;

  /// No description provided for @labelClockInTime.
  ///
  /// In zh, this message translates to:
  /// **'上班时间'**
  String get labelClockInTime;

  /// No description provided for @labelClockOutTime.
  ///
  /// In zh, this message translates to:
  /// **'下班时间'**
  String get labelClockOutTime;

  /// No description provided for @labelReminderTime.
  ///
  /// In zh, this message translates to:
  /// **'提醒时间'**
  String get labelReminderTime;

  /// No description provided for @msgUrlLaunchFailed.
  ///
  /// In zh, this message translates to:
  /// **'无法打开链接: {url}'**
  String msgUrlLaunchFailed(Object url);

  /// No description provided for @msgCheckingUpdate.
  ///
  /// In zh, this message translates to:
  /// **'正在检查更新...'**
  String get msgCheckingUpdate;

  /// No description provided for @menuCheckUpdate.
  ///
  /// In zh, this message translates to:
  /// **'检查更新'**
  String get menuCheckUpdate;

  /// No description provided for @dialogCheckUpdateTitle.
  ///
  /// In zh, this message translates to:
  /// **'检查更新'**
  String get dialogCheckUpdateTitle;

  /// No description provided for @msgAppIsLatest.
  ///
  /// In zh, this message translates to:
  /// **'当前已是最新版本'**
  String get msgAppIsLatest;

  /// No description provided for @appBarTitleAbout.
  ///
  /// In zh, this message translates to:
  /// **'关于我们'**
  String get appBarTitleAbout;

  /// No description provided for @menuTerms.
  ///
  /// In zh, this message translates to:
  /// **'用户协议'**
  String get menuTerms;

  /// No description provided for @menuPrivacy.
  ///
  /// In zh, this message translates to:
  /// **'隐私政策'**
  String get menuPrivacy;

  /// No description provided for @menuContact.
  ///
  /// In zh, this message translates to:
  /// **'联系开发者'**
  String get menuContact;

  /// No description provided for @dialogAddHourlyWageTitle.
  ///
  /// In zh, this message translates to:
  /// **'添加工作'**
  String get dialogAddHourlyWageTitle;

  /// No description provided for @dialogEditHourlyWageTitle.
  ///
  /// In zh, this message translates to:
  /// **'编辑工作'**
  String get dialogEditHourlyWageTitle;

  /// No description provided for @labelJobName.
  ///
  /// In zh, this message translates to:
  /// **'工作名称'**
  String get labelJobName;

  /// No description provided for @hintJobName.
  ///
  /// In zh, this message translates to:
  /// **'请输入工作名称'**
  String get hintJobName;

  /// No description provided for @labelHourlyWage.
  ///
  /// In zh, this message translates to:
  /// **'小时工资'**
  String get labelHourlyWage;

  /// No description provided for @emptyHourlyWageJobs.
  ///
  /// In zh, this message translates to:
  /// **'暂无工作，点击添加'**
  String get emptyHourlyWageJobs;

  /// No description provided for @hourlyJobReorderHint.
  ///
  /// In zh, this message translates to:
  /// **'长按并拖曳可调整排序'**
  String get hourlyJobReorderHint;

  /// No description provided for @btnAdd.
  ///
  /// In zh, this message translates to:
  /// **'添加'**
  String get btnAdd;

  /// No description provided for @labelAgreedHourlyWage.
  ///
  /// In zh, this message translates to:
  /// **'约定时薪'**
  String get labelAgreedHourlyWage;

  /// No description provided for @labelWageModeHourly.
  ///
  /// In zh, this message translates to:
  /// **'时薪'**
  String get labelWageModeHourly;

  /// No description provided for @labelWageModeDaily.
  ///
  /// In zh, this message translates to:
  /// **'日薪'**
  String get labelWageModeDaily;

  /// No description provided for @labelDailyWage.
  ///
  /// In zh, this message translates to:
  /// **'日薪'**
  String get labelDailyWage;

  /// No description provided for @labelStandardHoursPerDay.
  ///
  /// In zh, this message translates to:
  /// **'每日标准工时'**
  String get labelStandardHoursPerDay;

  /// No description provided for @hintStandardHoursPerDay.
  ///
  /// In zh, this message translates to:
  /// **'请输入每日标准工时'**
  String get hintStandardHoursPerDay;

  /// No description provided for @labelDerivedHourlyWage.
  ///
  /// In zh, this message translates to:
  /// **'换算时薪'**
  String get labelDerivedHourlyWage;

  /// No description provided for @btnFullAttendance.
  ///
  /// In zh, this message translates to:
  /// **'做满一天'**
  String get btnFullAttendance;

  /// No description provided for @hintDailyWage.
  ///
  /// In zh, this message translates to:
  /// **'请输入日薪'**
  String get hintDailyWage;

  /// No description provided for @hintAgreedHourlyWage.
  ///
  /// In zh, this message translates to:
  /// **'请输入约定时薪'**
  String get hintAgreedHourlyWage;

  /// No description provided for @labelHasAllowance.
  ///
  /// In zh, this message translates to:
  /// **'是否有加给？'**
  String get labelHasAllowance;

  /// No description provided for @labelAllowanceAmount.
  ///
  /// In zh, this message translates to:
  /// **'其他加给'**
  String get labelAllowanceAmount;

  /// No description provided for @hintAllowanceAmount.
  ///
  /// In zh, this message translates to:
  /// **'请输入加给金额'**
  String get hintAllowanceAmount;

  /// No description provided for @labelNormalWorkingHours.
  ///
  /// In zh, this message translates to:
  /// **'当月正常工作时数'**
  String get labelNormalWorkingHours;

  /// No description provided for @hintNormalWorkingHours.
  ///
  /// In zh, this message translates to:
  /// **'请输入正常工作时数'**
  String get hintNormalWorkingHours;

  /// No description provided for @labelOvertimeBaseHourlyWage.
  ///
  /// In zh, this message translates to:
  /// **'加班基准时薪'**
  String get labelOvertimeBaseHourlyWage;

  /// No description provided for @labelYes.
  ///
  /// In zh, this message translates to:
  /// **'是'**
  String get labelYes;

  /// No description provided for @labelNo.
  ///
  /// In zh, this message translates to:
  /// **'否'**
  String get labelNo;

  /// No description provided for @suffixHourlySalary.
  ///
  /// In zh, this message translates to:
  /// **'元/小时'**
  String get suffixHourlySalary;

  /// No description provided for @dialogSetAttendanceDayTitle.
  ///
  /// In zh, this message translates to:
  /// **'设置计薪起始日'**
  String get dialogSetAttendanceDayTitle;

  /// No description provided for @dialogSetAttendanceDayDesc.
  ///
  /// In zh, this message translates to:
  /// **'薪水周期从每月该日起算'**
  String get dialogSetAttendanceDayDesc;

  /// No description provided for @hintInputAttendanceDay.
  ///
  /// In zh, this message translates to:
  /// **'请输入日期 (1-31)'**
  String get hintInputAttendanceDay;

  /// No description provided for @suffixDay.
  ///
  /// In zh, this message translates to:
  /// **'号'**
  String get suffixDay;

  /// No description provided for @dialogSetWorkDaysTitle.
  ///
  /// In zh, this message translates to:
  /// **'设置工作日'**
  String get dialogSetWorkDaysTitle;

  /// No description provided for @sectionCurrentWorkSystem.
  ///
  /// In zh, this message translates to:
  /// **'当前工时制度'**
  String get sectionCurrentWorkSystem;

  /// No description provided for @sectionRelatedSettings.
  ///
  /// In zh, this message translates to:
  /// **'相关设置'**
  String get sectionRelatedSettings;

  /// No description provided for @settingSalarySettings.
  ///
  /// In zh, this message translates to:
  /// **'工资设置'**
  String get settingSalarySettings;

  /// No description provided for @labelBaseSalary.
  ///
  /// In zh, this message translates to:
  /// **'底薪：{salary}元/月'**
  String labelBaseSalary(Object salary);

  /// No description provided for @labelOvertimeHourlySalary.
  ///
  /// In zh, this message translates to:
  /// **'加班/小时工资'**
  String get labelOvertimeHourlySalary;

  /// No description provided for @settingAttendanceCycle.
  ///
  /// In zh, this message translates to:
  /// **'结算周期'**
  String get settingAttendanceCycle;

  /// No description provided for @payPeriodSettingsTitle.
  ///
  /// In zh, this message translates to:
  /// **'结算周期'**
  String get payPeriodSettingsTitle;

  /// No description provided for @payPeriodSettingsPageTitle.
  ///
  /// In zh, this message translates to:
  /// **'结算周期设置'**
  String get payPeriodSettingsPageTitle;

  /// No description provided for @payPeriodSalaryCycleTitle.
  ///
  /// In zh, this message translates to:
  /// **'薪水计算周期'**
  String get payPeriodSalaryCycleTitle;

  /// No description provided for @payPeriodSalaryCycleDesc.
  ///
  /// In zh, this message translates to:
  /// **'底薪、津贴、扣款与出勤天数按此周期统计'**
  String get payPeriodSalaryCycleDesc;

  /// No description provided for @payPeriodOvertimeCycleTitle.
  ///
  /// In zh, this message translates to:
  /// **'加班费计算周期'**
  String get payPeriodOvertimeCycleTitle;

  /// No description provided for @payPeriodOvertimeCycleDesc.
  ///
  /// In zh, this message translates to:
  /// **'加班时长与加班费按此周期统计，可与薪水周期不同'**
  String get payPeriodOvertimeCycleDesc;

  /// No description provided for @payPeriodTypeWeekly.
  ///
  /// In zh, this message translates to:
  /// **'每周'**
  String get payPeriodTypeWeekly;

  /// No description provided for @payPeriodTypeBiweekly.
  ///
  /// In zh, this message translates to:
  /// **'每 2 周'**
  String get payPeriodTypeBiweekly;

  /// No description provided for @payPeriodTypeSemiMonthly.
  ///
  /// In zh, this message translates to:
  /// **'每半月'**
  String get payPeriodTypeSemiMonthly;

  /// No description provided for @payPeriodTypeMonthly.
  ///
  /// In zh, this message translates to:
  /// **'每月'**
  String get payPeriodTypeMonthly;

  /// No description provided for @payPeriodWeekStartLabel.
  ///
  /// In zh, this message translates to:
  /// **'薪资周期起始日'**
  String get payPeriodWeekStartLabel;

  /// No description provided for @payPeriodBiweeklyAnchorHint.
  ///
  /// In zh, this message translates to:
  /// **'每 2 周从此日期起算'**
  String get payPeriodBiweeklyAnchorHint;

  /// No description provided for @payPeriodSemiMonthlyDesc.
  ///
  /// In zh, this message translates to:
  /// **'1 号～15 号 / 16 号～月末'**
  String get payPeriodSemiMonthlyDesc;

  /// No description provided for @payPeriodPickBiweeklyAnchor.
  ///
  /// In zh, this message translates to:
  /// **'选择周期开始日期'**
  String get payPeriodPickBiweeklyAnchor;

  /// No description provided for @payPeriodPreviewCurrent.
  ///
  /// In zh, this message translates to:
  /// **'薪水周期：{range}'**
  String payPeriodPreviewCurrent(Object range);

  /// No description provided for @payPeriodSummaryWeekly.
  ///
  /// In zh, this message translates to:
  /// **'每周·{weekday}起'**
  String payPeriodSummaryWeekly(Object weekday);

  /// No description provided for @payPeriodSummaryBiweekly.
  ///
  /// In zh, this message translates to:
  /// **'每 2 周 {range}'**
  String payPeriodSummaryBiweekly(Object range);

  /// No description provided for @overtimePayPeriodSplitTitle.
  ///
  /// In zh, this message translates to:
  /// **'加班费计算周期'**
  String get overtimePayPeriodSplitTitle;

  /// No description provided for @overtimePayPeriodSplitDesc.
  ///
  /// In zh, this message translates to:
  /// **'加班费按独立周期统计，可与薪水周期不同'**
  String get overtimePayPeriodSplitDesc;

  /// No description provided for @overtimePayPeriodStartDesc.
  ///
  /// In zh, this message translates to:
  /// **'每月几号起算'**
  String get overtimePayPeriodStartDesc;

  /// No description provided for @overtimePayPeriodPreview.
  ///
  /// In zh, this message translates to:
  /// **'加班费周期：{range}'**
  String overtimePayPeriodPreview(Object range);

  /// No description provided for @overtimePayPeriodStatsHint.
  ///
  /// In zh, this message translates to:
  /// **'加班费周期：{range}'**
  String overtimePayPeriodStatsHint(Object range);

  /// No description provided for @overtimePayPeriodModeSame.
  ///
  /// In zh, this message translates to:
  /// **'与薪水周期相同'**
  String get overtimePayPeriodModeSame;

  /// No description provided for @overtimePayPeriodModePrevious.
  ///
  /// In zh, this message translates to:
  /// **'前一个周期'**
  String get overtimePayPeriodModePrevious;

  /// No description provided for @overtimePayPeriodModeNext.
  ///
  /// In zh, this message translates to:
  /// **'后一个周期'**
  String get overtimePayPeriodModeNext;

  /// No description provided for @overtimePayPeriodModeCustom.
  ///
  /// In zh, this message translates to:
  /// **'自定义（每月指定日期起）'**
  String get overtimePayPeriodModeCustom;

  /// No description provided for @overtimePayPeriodPreviewSalary.
  ///
  /// In zh, this message translates to:
  /// **'薪水周期：{range}'**
  String overtimePayPeriodPreviewSalary(Object range);

  /// No description provided for @overtimePayPeriodPreviewOvertime.
  ///
  /// In zh, this message translates to:
  /// **'加班费周期：{range}'**
  String overtimePayPeriodPreviewOvertime(Object range);

  /// No description provided for @labelAttendanceCycleCustom.
  ///
  /// In zh, this message translates to:
  /// **'{startDay}号-下月{endDay}号'**
  String labelAttendanceCycleCustom(Object startDay, Object endDay);

  /// No description provided for @labelAttendanceCycleDefault.
  ///
  /// In zh, this message translates to:
  /// **'1号-月末'**
  String get labelAttendanceCycleDefault;

  /// No description provided for @labelAttendanceCyclePickerDefault.
  ///
  /// In zh, this message translates to:
  /// **'每月1号～月末'**
  String get labelAttendanceCyclePickerDefault;

  /// No description provided for @labelAttendanceCyclePickerOption.
  ///
  /// In zh, this message translates to:
  /// **'每月{startDay}号～下月{endDay}号'**
  String labelAttendanceCyclePickerOption(Object startDay, Object endDay);

  /// No description provided for @settingMonthlyStandardHours.
  ///
  /// In zh, this message translates to:
  /// **'月标准工时'**
  String get settingMonthlyStandardHours;

  /// No description provided for @settingWorkDays.
  ///
  /// In zh, this message translates to:
  /// **'工作日设置'**
  String get settingWorkDays;

  /// No description provided for @workSystemOvertime.
  ///
  /// In zh, this message translates to:
  /// **'快速记加班'**
  String get workSystemOvertime;

  /// No description provided for @workSystemHourly.
  ///
  /// In zh, this message translates to:
  /// **'时薪或日薪'**
  String get workSystemHourly;

  /// No description provided for @workSystemComprehensive.
  ///
  /// In zh, this message translates to:
  /// **'全记录模式'**
  String get workSystemComprehensive;

  /// No description provided for @workSystemMonthlyThreshold.
  ///
  /// In zh, this message translates to:
  /// **'月度加班计算'**
  String get workSystemMonthlyThreshold;

  /// No description provided for @appBarTitleWorkSystem.
  ///
  /// In zh, this message translates to:
  /// **'薪资与工时模式'**
  String get appBarTitleWorkSystem;

  /// No description provided for @weekdayMon.
  ///
  /// In zh, this message translates to:
  /// **'周一'**
  String get weekdayMon;

  /// No description provided for @weekdayTue.
  ///
  /// In zh, this message translates to:
  /// **'周二'**
  String get weekdayTue;

  /// No description provided for @weekdayWed.
  ///
  /// In zh, this message translates to:
  /// **'周三'**
  String get weekdayWed;

  /// No description provided for @weekdayThu.
  ///
  /// In zh, this message translates to:
  /// **'周四'**
  String get weekdayThu;

  /// No description provided for @weekdayFri.
  ///
  /// In zh, this message translates to:
  /// **'周五'**
  String get weekdayFri;

  /// No description provided for @weekdaySat.
  ///
  /// In zh, this message translates to:
  /// **'周六'**
  String get weekdaySat;

  /// No description provided for @weekdaySun.
  ///
  /// In zh, this message translates to:
  /// **'周日'**
  String get weekdaySun;

  /// No description provided for @appBarTitleSalarySettings.
  ///
  /// In zh, this message translates to:
  /// **'薪资设置'**
  String get appBarTitleSalarySettings;

  /// No description provided for @labelMonthlySalary.
  ///
  /// In zh, this message translates to:
  /// **'月薪'**
  String get labelMonthlySalary;

  /// No description provided for @labelSalaryEffectiveDate.
  ///
  /// In zh, this message translates to:
  /// **'生效日期'**
  String get labelSalaryEffectiveDate;

  /// No description provided for @appBarTitleSalaryHistory.
  ///
  /// In zh, this message translates to:
  /// **'薪资履历'**
  String get appBarTitleSalaryHistory;

  /// No description provided for @msgSalaryHistoryEmpty.
  ///
  /// In zh, this message translates to:
  /// **'暂无薪资履历。保存薪资设置后会显示在这里。'**
  String get msgSalaryHistoryEmpty;

  /// No description provided for @dialogDeleteSalaryHistoryContent.
  ///
  /// In zh, this message translates to:
  /// **'删除后，该生效日将不再参与基本月薪计算。确定删除？'**
  String get dialogDeleteSalaryHistoryContent;

  /// No description provided for @hintVoidLaterSalaryHistory.
  ///
  /// In zh, this message translates to:
  /// **'保存后，比本次生效日更晚的薪资履历会作废，基本月薪以本次为准。\n您的打卡、工时记录不会受影响。'**
  String get hintVoidLaterSalaryHistory;

  /// No description provided for @labelSalaryHistoryCurrent.
  ///
  /// In zh, this message translates to:
  /// **'当前生效'**
  String get labelSalaryHistoryCurrent;

  /// No description provided for @labelSalaryHistoryVoided.
  ///
  /// In zh, this message translates to:
  /// **'不再生效'**
  String get labelSalaryHistoryVoided;

  /// No description provided for @btnChangeJob.
  ///
  /// In zh, this message translates to:
  /// **'换工作'**
  String get btnChangeJob;

  /// No description provided for @appBarTitleNewJobSalarySettings.
  ///
  /// In zh, this message translates to:
  /// **'新工作薪资设定'**
  String get appBarTitleNewJobSalarySettings;

  /// No description provided for @dialogChangeJobTitle.
  ///
  /// In zh, this message translates to:
  /// **'换工作'**
  String get dialogChangeJobTitle;

  /// No description provided for @dialogChangeJobContent.
  ///
  /// In zh, this message translates to:
  /// **'将进入新工作设定页，请重新填写公司与薪资。保存后旧工作的打卡与履历会保留，并作为一份新的工作记入履历。'**
  String get dialogChangeJobContent;

  /// No description provided for @labelHourlySalary.
  ///
  /// In zh, this message translates to:
  /// **'每小时工资'**
  String get labelHourlySalary;

  /// No description provided for @labelDeduction.
  ///
  /// In zh, this message translates to:
  /// **'Deduction'**
  String get labelDeduction;

  /// No description provided for @sectionOvertimeSettings.
  ///
  /// In zh, this message translates to:
  /// **'加班工资设置'**
  String get sectionOvertimeSettings;

  /// No description provided for @labelOvertimeMultiplier.
  ///
  /// In zh, this message translates to:
  /// **'加班倍数：'**
  String get labelOvertimeMultiplier;

  /// No description provided for @dialogConfirmSaveTitle.
  ///
  /// In zh, this message translates to:
  /// **'确认保存'**
  String get dialogConfirmSaveTitle;

  /// No description provided for @btnSave.
  ///
  /// In zh, this message translates to:
  /// **'保存'**
  String get btnSave;

  /// No description provided for @btnSaveChanges.
  ///
  /// In zh, this message translates to:
  /// **'保存修改'**
  String get btnSaveChanges;

  /// No description provided for @msgSaveSuccess.
  ///
  /// In zh, this message translates to:
  /// **'保存成功'**
  String get msgSaveSuccess;

  /// No description provided for @overtimeNormal.
  ///
  /// In zh, this message translates to:
  /// **'平时加班'**
  String get overtimeNormal;

  /// No description provided for @overtimeWeekend.
  ///
  /// In zh, this message translates to:
  /// **'周末加班'**
  String get overtimeWeekend;

  /// No description provided for @overtimeHoliday.
  ///
  /// In zh, this message translates to:
  /// **'假期加班'**
  String get overtimeHoliday;

  /// No description provided for @actionAdd.
  ///
  /// In zh, this message translates to:
  /// **'添加'**
  String get actionAdd;

  /// No description provided for @titleHourlyWage.
  ///
  /// In zh, this message translates to:
  /// **'小时工资'**
  String get titleHourlyWage;

  /// No description provided for @hintInputName.
  ///
  /// In zh, this message translates to:
  /// **'请输入名称'**
  String get hintInputName;

  /// No description provided for @hintInputRate.
  ///
  /// In zh, this message translates to:
  /// **'请输入金额'**
  String get hintInputRate;

  /// No description provided for @overtimeNight.
  ///
  /// In zh, this message translates to:
  /// **'夜间加班'**
  String get overtimeNight;

  /// No description provided for @overtimeOther.
  ///
  /// In zh, this message translates to:
  /// **'其他加班'**
  String get overtimeOther;

  /// No description provided for @labelNormal.
  ///
  /// In zh, this message translates to:
  /// **'平时'**
  String get labelNormal;

  /// No description provided for @labelWeekend.
  ///
  /// In zh, this message translates to:
  /// **'周末'**
  String get labelWeekend;

  /// No description provided for @labelHoliday.
  ///
  /// In zh, this message translates to:
  /// **'假期'**
  String get labelHoliday;

  /// No description provided for @labelWeekday.
  ///
  /// In zh, this message translates to:
  /// **'平日'**
  String get labelWeekday;

  /// No description provided for @labelRestDay.
  ///
  /// In zh, this message translates to:
  /// **'休息日'**
  String get labelRestDay;

  /// No description provided for @labelHolidayDay.
  ///
  /// In zh, this message translates to:
  /// **'休假日'**
  String get labelHolidayDay;

  /// No description provided for @labelStatutoryHoliday.
  ///
  /// In zh, this message translates to:
  /// **'例假日'**
  String get labelStatutoryHoliday;

  /// No description provided for @labelWorkDayType.
  ///
  /// In zh, this message translates to:
  /// **'工作日类型'**
  String get labelWorkDayType;

  /// No description provided for @labelNight.
  ///
  /// In zh, this message translates to:
  /// **'夜间'**
  String get labelNight;

  /// No description provided for @labelOther.
  ///
  /// In zh, this message translates to:
  /// **'其他'**
  String get labelOther;

  /// No description provided for @suffixMultiplier.
  ///
  /// In zh, this message translates to:
  /// **'倍'**
  String get suffixMultiplier;

  /// No description provided for @currencySymbol.
  ///
  /// In zh, this message translates to:
  /// **'¥'**
  String get currencySymbol;

  /// No description provided for @suffixHourlyRate.
  ///
  /// In zh, this message translates to:
  /// **'¥/h'**
  String get suffixHourlyRate;

  /// No description provided for @tabOvertimeStats.
  ///
  /// In zh, this message translates to:
  /// **'加班统计'**
  String get tabOvertimeStats;

  /// No description provided for @tabMonthlySalary.
  ///
  /// In zh, this message translates to:
  /// **'薪资明细'**
  String get tabMonthlySalary;

  /// No description provided for @labelOvertimeIncome.
  ///
  /// In zh, this message translates to:
  /// **'加班收入'**
  String get labelOvertimeIncome;

  /// No description provided for @labelOvertimeDays.
  ///
  /// In zh, this message translates to:
  /// **'已加班 (天)'**
  String get labelOvertimeDays;

  /// No description provided for @labelOvertimeDuration.
  ///
  /// In zh, this message translates to:
  /// **'已加班 (小时)'**
  String get labelOvertimeDuration;

  /// No description provided for @labelOvertimeDurationDist.
  ///
  /// In zh, this message translates to:
  /// **'加班时长分布'**
  String get labelOvertimeDurationDist;

  /// No description provided for @labelSummary.
  ///
  /// In zh, this message translates to:
  /// **'汇总'**
  String get labelSummary;

  /// No description provided for @labelOvertimeOverview.
  ///
  /// In zh, this message translates to:
  /// **'加班总览'**
  String get labelOvertimeOverview;

  /// No description provided for @overtimeOverviewByDayType.
  ///
  /// In zh, this message translates to:
  /// **'按日期类型'**
  String get overtimeOverviewByDayType;

  /// No description provided for @overtimeOverviewByRate.
  ///
  /// In zh, this message translates to:
  /// **'按倍率'**
  String get overtimeOverviewByRate;

  /// No description provided for @labelNoOvertimeData.
  ///
  /// In zh, this message translates to:
  /// **'本周期暂无加班数据'**
  String get labelNoOvertimeData;

  /// No description provided for @labelOvertimeIncomeAnalysis.
  ///
  /// In zh, this message translates to:
  /// **'加班收入分析'**
  String get labelOvertimeIncomeAnalysis;

  /// No description provided for @labelNoData.
  ///
  /// In zh, this message translates to:
  /// **'暂无数据'**
  String get labelNoData;

  /// No description provided for @labelBasicItems.
  ///
  /// In zh, this message translates to:
  /// **'基本项目'**
  String get labelBasicItems;

  /// No description provided for @labelBasicSalary.
  ///
  /// In zh, this message translates to:
  /// **'基本工资'**
  String get labelBasicSalary;

  /// No description provided for @labelOvertimeSalary.
  ///
  /// In zh, this message translates to:
  /// **'加班工资'**
  String get labelOvertimeSalary;

  /// No description provided for @labelSubsidyItems.
  ///
  /// In zh, this message translates to:
  /// **'补贴项目'**
  String get labelSubsidyItems;

  /// No description provided for @btnManageSubsidies.
  ///
  /// In zh, this message translates to:
  /// **'管理补贴'**
  String get btnManageSubsidies;

  /// No description provided for @labelDeductionItems.
  ///
  /// In zh, this message translates to:
  /// **'扣款项目'**
  String get labelDeductionItems;

  /// No description provided for @btnManageDeductions.
  ///
  /// In zh, this message translates to:
  /// **'管理扣款'**
  String get btnManageDeductions;

  /// No description provided for @labelNetIncomeMonthly.
  ///
  /// In zh, this message translates to:
  /// **'本月到手金额 (元)'**
  String get labelNetIncomeMonthly;

  /// No description provided for @labelTotalIncome.
  ///
  /// In zh, this message translates to:
  /// **'总收入'**
  String get labelTotalIncome;

  /// No description provided for @labelTotalDeduction.
  ///
  /// In zh, this message translates to:
  /// **'各项扣除：'**
  String get labelTotalDeduction;

  /// No description provided for @btnImportLastMonthConfig.
  ///
  /// In zh, this message translates to:
  /// **'导入上一周期配置'**
  String get btnImportLastMonthConfig;

  /// No description provided for @msgImportLastMonthNoData.
  ///
  /// In zh, this message translates to:
  /// **'上一周期没有配置数据'**
  String get msgImportLastMonthNoData;

  /// No description provided for @msgImportLastMonthSuccess.
  ///
  /// In zh, this message translates to:
  /// **'已导入 {count} 个项目'**
  String msgImportLastMonthSuccess(int count);

  /// No description provided for @msgImportLastMonthPartial.
  ///
  /// In zh, this message translates to:
  /// **'已导入 {imported} 个项目，{skipped} 个已存在已跳过'**
  String msgImportLastMonthPartial(int imported, int skipped);

  /// No description provided for @msgImportLastMonthAllExists.
  ///
  /// In zh, this message translates to:
  /// **'所有项目都已存在，无需导入'**
  String get msgImportLastMonthAllExists;

  /// No description provided for @msgImportLastMonthFailed.
  ///
  /// In zh, this message translates to:
  /// **'导入失败：{error}'**
  String msgImportLastMonthFailed(Object error);

  /// No description provided for @labelPayableAmount.
  ///
  /// In zh, this message translates to:
  /// **'应发金额：'**
  String get labelPayableAmount;

  /// No description provided for @labelHourlyWorkIncome.
  ///
  /// In zh, this message translates to:
  /// **'工时计薪'**
  String get labelHourlyWorkIncome;

  /// No description provided for @btnDeletePermanent.
  ///
  /// In zh, this message translates to:
  /// **'彻底删除'**
  String get btnDeletePermanent;

  /// No description provided for @dialogEditTitle.
  ///
  /// In zh, this message translates to:
  /// **'编辑 - {name}'**
  String dialogEditTitle(Object name);

  /// No description provided for @labelItemName.
  ///
  /// In zh, this message translates to:
  /// **'项目名称'**
  String get labelItemName;

  /// No description provided for @btnDeleteItem.
  ///
  /// In zh, this message translates to:
  /// **'删除此项目'**
  String get btnDeleteItem;

  /// No description provided for @dialogAddTitle.
  ///
  /// In zh, this message translates to:
  /// **'添加{title}项'**
  String dialogAddTitle(Object title);

  /// No description provided for @btnCustomAdd.
  ///
  /// In zh, this message translates to:
  /// **'自定义添加{title}一项'**
  String btnCustomAdd(Object title);

  /// No description provided for @tooltipBack.
  ///
  /// In zh, this message translates to:
  /// **'返回'**
  String get tooltipBack;

  /// No description provided for @labelWelcomeBack.
  ///
  /// In zh, this message translates to:
  /// **'欢迎回来'**
  String get labelWelcomeBack;

  /// No description provided for @labelLoginMethod.
  ///
  /// In zh, this message translates to:
  /// **'请选择一种方式登录您的账户'**
  String get labelLoginMethod;

  /// No description provided for @btnLoginGoogle.
  ///
  /// In zh, this message translates to:
  /// **'通过 Google 继续'**
  String get btnLoginGoogle;

  /// No description provided for @btnLoginApple.
  ///
  /// In zh, this message translates to:
  /// **'通过 Apple 继续'**
  String get btnLoginApple;

  /// No description provided for @btnLoginEmail.
  ///
  /// In zh, this message translates to:
  /// **'使用邮箱登录/注册'**
  String get btnLoginEmail;

  /// No description provided for @titleCreateAccount.
  ///
  /// In zh, this message translates to:
  /// **'创建账户'**
  String get titleCreateAccount;

  /// No description provided for @titleEmailLogin.
  ///
  /// In zh, this message translates to:
  /// **'邮箱登录'**
  String get titleEmailLogin;

  /// No description provided for @labelEmail.
  ///
  /// In zh, this message translates to:
  /// **'邮箱地址'**
  String get labelEmail;

  /// No description provided for @hintEmail.
  ///
  /// In zh, this message translates to:
  /// **'name@example.com'**
  String get hintEmail;

  /// No description provided for @labelPassword.
  ///
  /// In zh, this message translates to:
  /// **'密码'**
  String get labelPassword;

  /// No description provided for @btnSignUp.
  ///
  /// In zh, this message translates to:
  /// **'注册'**
  String get btnSignUp;

  /// No description provided for @btnLoginAction.
  ///
  /// In zh, this message translates to:
  /// **'登录'**
  String get btnLoginAction;

  /// No description provided for @labelHasAccount.
  ///
  /// In zh, this message translates to:
  /// **'已有账号？ '**
  String get labelHasAccount;

  /// No description provided for @labelNoAccount.
  ///
  /// In zh, this message translates to:
  /// **'没有账号？ '**
  String get labelNoAccount;

  /// No description provided for @btnGoSignUp.
  ///
  /// In zh, this message translates to:
  /// **'去注册'**
  String get btnGoSignUp;

  /// No description provided for @msgInputEmailPassword.
  ///
  /// In zh, this message translates to:
  /// **'请输入邮箱和密码'**
  String get msgInputEmailPassword;

  /// No description provided for @titleEmailRegistered.
  ///
  /// In zh, this message translates to:
  /// **'邮箱已注册'**
  String get titleEmailRegistered;

  /// No description provided for @contentEmailRegistered.
  ///
  /// In zh, this message translates to:
  /// **'该邮箱已被注册。\n\n如果您之前使用 Google 或 Apple 登录，请点击对应的登录按钮。\n\n如果是邮箱账号，请直接登录。'**
  String get contentEmailRegistered;

  /// No description provided for @btnGoEmailLogin.
  ///
  /// In zh, this message translates to:
  /// **'去邮箱登录'**
  String get btnGoEmailLogin;

  /// No description provided for @msgWeakPassword.
  ///
  /// In zh, this message translates to:
  /// **'密码太弱，请使用更强的密码'**
  String get msgWeakPassword;

  /// No description provided for @btnForgotPassword.
  ///
  /// In zh, this message translates to:
  /// **'忘记密码？'**
  String get btnForgotPassword;

  /// No description provided for @titleForgotPassword.
  ///
  /// In zh, this message translates to:
  /// **'忘记密码'**
  String get titleForgotPassword;

  /// No description provided for @titleEmailSent.
  ///
  /// In zh, this message translates to:
  /// **'请查收邮件'**
  String get titleEmailSent;

  /// No description provided for @btnResetPassword.
  ///
  /// In zh, this message translates to:
  /// **'重置密码'**
  String get btnResetPassword;

  /// No description provided for @msgForgotPasswordHint.
  ///
  /// In zh, this message translates to:
  /// **'输入您的邮箱地址，我们将向您发送密码重置链接'**
  String get msgForgotPasswordHint;

  /// No description provided for @msgPasswordResetSent.
  ///
  /// In zh, this message translates to:
  /// **'密码重置邮件已发送，请查收邮件'**
  String get msgPasswordResetSent;

  /// No description provided for @msgEnterEmailToReset.
  ///
  /// In zh, this message translates to:
  /// **'请先输入邮箱地址'**
  String get msgEnterEmailToReset;

  /// No description provided for @msgInvalidEmail.
  ///
  /// In zh, this message translates to:
  /// **'邮箱格式不正确'**
  String get msgInvalidEmail;

  /// No description provided for @msgLoginError.
  ///
  /// In zh, this message translates to:
  /// **'账号或密码错误。\n提示：如曾使用 Google/Apple 登录，请使用对应按钮。'**
  String get msgLoginError;

  /// No description provided for @msgUserNotFound.
  ///
  /// In zh, this message translates to:
  /// **'该邮箱尚未注册，请先注册账号'**
  String get msgUserNotFound;

  /// No description provided for @msgWrongPassword.
  ///
  /// In zh, this message translates to:
  /// **'密码错误，请重新输入'**
  String get msgWrongPassword;

  /// No description provided for @msgTooManyRequests.
  ///
  /// In zh, this message translates to:
  /// **'操作过于频繁，请稍后再试'**
  String get msgTooManyRequests;

  /// No description provided for @msgUserDisabled.
  ///
  /// In zh, this message translates to:
  /// **'该账号已被禁用'**
  String get msgUserDisabled;

  /// No description provided for @msgLoggingInPleaseWait.
  ///
  /// In zh, this message translates to:
  /// **'登录中，请稍候...'**
  String get msgLoggingInPleaseWait;

  /// No description provided for @msgOperationFailed.
  ///
  /// In zh, this message translates to:
  /// **'操作失败: {error}'**
  String msgOperationFailed(Object error);

  /// No description provided for @labelDurationOvertime.
  ///
  /// In zh, this message translates to:
  /// **'加班时长'**
  String get labelDurationOvertime;

  /// No description provided for @labelDurationWork.
  ///
  /// In zh, this message translates to:
  /// **'工作时长'**
  String get labelDurationWork;

  /// No description provided for @labelDurationComprehensive.
  ///
  /// In zh, this message translates to:
  /// **'工时时长'**
  String get labelDurationComprehensive;

  /// No description provided for @labelHourlyMultiplier.
  ///
  /// In zh, this message translates to:
  /// **'时薪倍数'**
  String get labelHourlyMultiplier;

  /// No description provided for @btnConfirmOvertime.
  ///
  /// In zh, this message translates to:
  /// **'确认加班'**
  String get btnConfirmOvertime;

  /// No description provided for @btnConfirmHourly.
  ///
  /// In zh, this message translates to:
  /// **'确认记工'**
  String get btnConfirmHourly;

  /// No description provided for @btnConfirmComprehensive.
  ///
  /// In zh, this message translates to:
  /// **'确认工时'**
  String get btnConfirmComprehensive;

  /// No description provided for @titleCustomMultiplier.
  ///
  /// In zh, this message translates to:
  /// **'自定义{label}'**
  String titleCustomMultiplier(Object label);

  /// No description provided for @hintMultiplier.
  ///
  /// In zh, this message translates to:
  /// **'如: 1.25, 2.5...'**
  String get hintMultiplier;

  /// No description provided for @labelStartTime.
  ///
  /// In zh, this message translates to:
  /// **'开始时间'**
  String get labelStartTime;

  /// No description provided for @labelEndTime.
  ///
  /// In zh, this message translates to:
  /// **'结束时间'**
  String get labelEndTime;

  /// No description provided for @labelRemark.
  ///
  /// In zh, this message translates to:
  /// **'备注'**
  String get labelRemark;

  /// No description provided for @labelTip.
  ///
  /// In zh, this message translates to:
  /// **'小费'**
  String get labelTip;

  /// No description provided for @dialogSubtitleTip.
  ///
  /// In zh, this message translates to:
  /// **'控制是否在弹窗中显示小费输入'**
  String get dialogSubtitleTip;

  /// No description provided for @hintEnterTip.
  ///
  /// In zh, this message translates to:
  /// **'输入小费金额'**
  String get hintEnterTip;

  /// No description provided for @labelClickToEdit.
  ///
  /// In zh, this message translates to:
  /// **'点击编辑'**
  String get labelClickToEdit;

  /// No description provided for @labelHourlySalaryValue.
  ///
  /// In zh, this message translates to:
  /// **'时薪: {value}'**
  String labelHourlySalaryValue(Object value);

  /// No description provided for @hintRemark.
  ///
  /// In zh, this message translates to:
  /// **'请输入备注信息...'**
  String get hintRemark;

  /// No description provided for @labelDateColon.
  ///
  /// In zh, this message translates to:
  /// **'日期：'**
  String get labelDateColon;

  /// No description provided for @labelSettlementMultiplierColon.
  ///
  /// In zh, this message translates to:
  /// **'结算倍薪：'**
  String get labelSettlementMultiplierColon;

  /// No description provided for @msgConfirmSave.
  ///
  /// In zh, this message translates to:
  /// **'确定要保存以上信息吗？'**
  String get msgConfirmSave;

  /// No description provided for @titleConfirmModify.
  ///
  /// In zh, this message translates to:
  /// **'确认修改'**
  String get titleConfirmModify;

  /// No description provided for @labelOvertimeMultiplierSimple.
  ///
  /// In zh, this message translates to:
  /// **'加班倍数'**
  String get labelOvertimeMultiplierSimple;

  /// No description provided for @suffixHour.
  ///
  /// In zh, this message translates to:
  /// **'小时'**
  String get suffixHour;

  /// No description provided for @suffixMinute.
  ///
  /// In zh, this message translates to:
  /// **'分钟'**
  String get suffixMinute;

  /// No description provided for @appBarTitleSwitchWorkSystem.
  ///
  /// In zh, this message translates to:
  /// **'切换工时制度'**
  String get appBarTitleSwitchWorkSystem;

  /// No description provided for @dialogSwitchSystemTitle.
  ///
  /// In zh, this message translates to:
  /// **'切换工时制度'**
  String get dialogSwitchSystemTitle;

  /// No description provided for @msgSwitchSystemConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确定要切换到“{title}”制度吗？切换后部分计算方式将发生改变。'**
  String msgSwitchSystemConfirm(Object title);

  /// No description provided for @msgSwitchSuccess.
  ///
  /// In zh, this message translates to:
  /// **'已成功切换为：{title}'**
  String msgSwitchSuccess(Object title);

  /// No description provided for @labelSelected.
  ///
  /// In zh, this message translates to:
  /// **'选择'**
  String get labelSelected;

  /// No description provided for @separatorComma.
  ///
  /// In zh, this message translates to:
  /// **'、'**
  String get separatorComma;

  /// No description provided for @shiftMorning.
  ///
  /// In zh, this message translates to:
  /// **'早班'**
  String get shiftMorning;

  /// No description provided for @shiftMid.
  ///
  /// In zh, this message translates to:
  /// **'中班'**
  String get shiftMid;

  /// No description provided for @shiftNight.
  ///
  /// In zh, this message translates to:
  /// **'晚班'**
  String get shiftNight;

  /// No description provided for @shiftDay.
  ///
  /// In zh, this message translates to:
  /// **'白班'**
  String get shiftDay;

  /// No description provided for @shiftOvernight.
  ///
  /// In zh, this message translates to:
  /// **'夜班'**
  String get shiftOvernight;

  /// No description provided for @shiftRest.
  ///
  /// In zh, this message translates to:
  /// **'休息'**
  String get shiftRest;

  /// No description provided for @sectionLeave.
  ///
  /// In zh, this message translates to:
  /// **'休假'**
  String get sectionLeave;

  /// No description provided for @dialogTabOvertime.
  ///
  /// In zh, this message translates to:
  /// **'记加班'**
  String get dialogTabOvertime;

  /// No description provided for @dialogTabWorkHours.
  ///
  /// In zh, this message translates to:
  /// **'记工时'**
  String get dialogTabWorkHours;

  /// No description provided for @leavePaid.
  ///
  /// In zh, this message translates to:
  /// **'带薪休假'**
  String get leavePaid;

  /// No description provided for @leavePersonal.
  ///
  /// In zh, this message translates to:
  /// **'事假'**
  String get leavePersonal;

  /// No description provided for @leaveSick.
  ///
  /// In zh, this message translates to:
  /// **'病假'**
  String get leaveSick;

  /// No description provided for @leaveOther.
  ///
  /// In zh, this message translates to:
  /// **'其他假'**
  String get leaveOther;

  /// No description provided for @leaveSpecial.
  ///
  /// In zh, this message translates to:
  /// **'特别休假'**
  String get leaveSpecial;

  /// No description provided for @leaveCompensatory.
  ///
  /// In zh, this message translates to:
  /// **'补休'**
  String get leaveCompensatory;

  /// No description provided for @labelLeaveManagement.
  ///
  /// In zh, this message translates to:
  /// **'假期管理'**
  String get labelLeaveManagement;

  /// No description provided for @labelCompensatoryLeaveBalance.
  ///
  /// In zh, this message translates to:
  /// **'可用余额'**
  String get labelCompensatoryLeaveBalance;

  /// No description provided for @labelCompensatoryLeaveConverted.
  ///
  /// In zh, this message translates to:
  /// **'已兑换'**
  String get labelCompensatoryLeaveConverted;

  /// No description provided for @labelCompensatoryLeaveUsed.
  ///
  /// In zh, this message translates to:
  /// **'已使用'**
  String get labelCompensatoryLeaveUsed;

  /// No description provided for @labelCompensatoryLeaveRemainingShort.
  ///
  /// In zh, this message translates to:
  /// **'剩余 {hours} 小时'**
  String labelCompensatoryLeaveRemainingShort(Object hours);

  /// No description provided for @labelCompensatoryLeaveHoursValue.
  ///
  /// In zh, this message translates to:
  /// **'{hours} 小时'**
  String labelCompensatoryLeaveHoursValue(Object hours);

  /// No description provided for @labelCompensatoryConvertRecords.
  ///
  /// In zh, this message translates to:
  /// **'兑换纪录'**
  String get labelCompensatoryConvertRecords;

  /// No description provided for @labelCompensatoryUseRecords.
  ///
  /// In zh, this message translates to:
  /// **'使用纪录'**
  String get labelCompensatoryUseRecords;

  /// No description provided for @emptyCompensatoryConvertRecords.
  ///
  /// In zh, this message translates to:
  /// **'尚无兑换纪录'**
  String get emptyCompensatoryConvertRecords;

  /// No description provided for @emptyCompensatoryUseRecords.
  ///
  /// In zh, this message translates to:
  /// **'尚无使用纪录'**
  String get emptyCompensatoryUseRecords;

  /// No description provided for @btnConvertOvertimeToCompensatory.
  ///
  /// In zh, this message translates to:
  /// **'从加班兑换'**
  String get btnConvertOvertimeToCompensatory;

  /// No description provided for @titleConvertOvertimeToCompensatory.
  ///
  /// In zh, this message translates to:
  /// **'加班兑换补休'**
  String get titleConvertOvertimeToCompensatory;

  /// No description provided for @labelCompensatoryConvertMonth.
  ///
  /// In zh, this message translates to:
  /// **'{year} 年 {month} 月'**
  String labelCompensatoryConvertMonth(Object year, Object month);

  /// No description provided for @emptyConvertibleOvertime.
  ///
  /// In zh, this message translates to:
  /// **'本月暂无加班纪录'**
  String get emptyConvertibleOvertime;

  /// No description provided for @labelConvertibleOvertimeHours.
  ///
  /// In zh, this message translates to:
  /// **'可兑换 {hours} 小时'**
  String labelConvertibleOvertimeHours(Object hours);

  /// No description provided for @hintConvertCompensatoryHours.
  ///
  /// In zh, this message translates to:
  /// **'兑换时数（最小 0.5 小时）'**
  String get hintConvertCompensatoryHours;

  /// No description provided for @msgCompensatoryConvertMinHalfHour.
  ///
  /// In zh, this message translates to:
  /// **'兑换最小单位为 0.5 小时'**
  String get msgCompensatoryConvertMinHalfHour;

  /// No description provided for @msgCompensatoryUseMinOneHour.
  ///
  /// In zh, this message translates to:
  /// **'补休最小单位为 1 小时'**
  String get msgCompensatoryUseMinOneHour;

  /// No description provided for @msgCompensatoryConvertExceed.
  ///
  /// In zh, this message translates to:
  /// **'超过该笔加班可兑换时数'**
  String get msgCompensatoryConvertExceed;

  /// No description provided for @msgConfirmDeleteCompensatoryConvert.
  ///
  /// In zh, this message translates to:
  /// **'确定删除这笔兑换？删除后补休余额会减少。'**
  String get msgConfirmDeleteCompensatoryConvert;

  /// No description provided for @msgConfirmDeductOvertimePayAfterConvert.
  ///
  /// In zh, this message translates to:
  /// **'要重算加班费吗？按兑换后剩下的时数算，加班时长不变。'**
  String get msgConfirmDeductOvertimePayAfterConvert;

  /// No description provided for @labelCompensatoryConvertFromDate.
  ///
  /// In zh, this message translates to:
  /// **'来自加班 {date}'**
  String labelCompensatoryConvertFromDate(Object date);

  /// No description provided for @labelSpecialLeaveQuota.
  ///
  /// In zh, this message translates to:
  /// **'年度额度'**
  String get labelSpecialLeaveQuota;

  /// No description provided for @hintSpecialLeaveQuotaDays.
  ///
  /// In zh, this message translates to:
  /// **'请输入天数，如 7 或 7.5'**
  String get hintSpecialLeaveQuotaDays;

  /// No description provided for @labelSpecialLeaveYear.
  ///
  /// In zh, this message translates to:
  /// **'{year} 年'**
  String labelSpecialLeaveYear(Object year);

  /// No description provided for @labelSpecialLeaveUsed.
  ///
  /// In zh, this message translates to:
  /// **'已使用'**
  String get labelSpecialLeaveUsed;

  /// No description provided for @labelSpecialLeaveRemaining.
  ///
  /// In zh, this message translates to:
  /// **'剩余'**
  String get labelSpecialLeaveRemaining;

  /// No description provided for @labelSpecialLeaveRemainingShort.
  ///
  /// In zh, this message translates to:
  /// **'剩余 {days} 天'**
  String labelSpecialLeaveRemainingShort(Object days);

  /// No description provided for @labelSpecialLeaveDaysValue.
  ///
  /// In zh, this message translates to:
  /// **'{days} 天'**
  String labelSpecialLeaveDaysValue(Object days);

  /// No description provided for @labelSpecialLeaveRecords.
  ///
  /// In zh, this message translates to:
  /// **'使用纪录'**
  String get labelSpecialLeaveRecords;

  /// No description provided for @emptySpecialLeaveRecords.
  ///
  /// In zh, this message translates to:
  /// **'尚无特别休假纪录'**
  String get emptySpecialLeaveRecords;

  /// No description provided for @msgSpecialLeaveMinHalfDay.
  ///
  /// In zh, this message translates to:
  /// **'特别休假最小单位为 0.5 天（4 小时）'**
  String get msgSpecialLeaveMinHalfDay;

  /// No description provided for @actionEdit.
  ///
  /// In zh, this message translates to:
  /// **'编辑'**
  String get actionEdit;

  /// No description provided for @actionDelete.
  ///
  /// In zh, this message translates to:
  /// **'删除'**
  String get actionDelete;

  /// No description provided for @msgNoDataToday.
  ///
  /// In zh, this message translates to:
  /// **'今日暂无数据。'**
  String get msgNoDataToday;

  /// No description provided for @symbolColon.
  ///
  /// In zh, this message translates to:
  /// **'：'**
  String get symbolColon;

  /// No description provided for @hourlyWorkHoursWage.
  ///
  /// In zh, this message translates to:
  /// **'工作{hours}小时，工资：'**
  String hourlyWorkHoursWage(Object hours);

  /// No description provided for @hourlyOvertimeHoursFee.
  ///
  /// In zh, this message translates to:
  /// **'加班{hours}小时，加班费：'**
  String hourlyOvertimeHoursFee(Object hours);

  /// No description provided for @msgConfirmSaveDeduction.
  ///
  /// In zh, this message translates to:
  /// **'确定要保存当前的扣款项配置吗？'**
  String get msgConfirmSaveDeduction;

  /// No description provided for @dialogDeleteContentDeductionItem.
  ///
  /// In zh, this message translates to:
  /// **'确定要删除扣款项“{name}”吗？删除后不会再出现在列表里。'**
  String dialogDeleteContentDeductionItem(Object name);

  /// No description provided for @dialogDeleteContentAllowanceItem.
  ///
  /// In zh, this message translates to:
  /// **'确定要删除津贴“{name}”吗？删除后不会再出现在列表里。'**
  String dialogDeleteContentAllowanceItem(Object name);

  /// No description provided for @msgItemDeleted.
  ///
  /// In zh, this message translates to:
  /// **'已删除'**
  String get msgItemDeleted;

  /// No description provided for @allowanceTierModeTitle.
  ///
  /// In zh, this message translates to:
  /// **'发放规则'**
  String get allowanceTierModeTitle;

  /// No description provided for @allowanceTierModeSingle.
  ///
  /// In zh, this message translates to:
  /// **'单一条件'**
  String get allowanceTierModeSingle;

  /// No description provided for @allowanceTierModeLadder.
  ///
  /// In zh, this message translates to:
  /// **'多档条件，只发最高一档'**
  String get allowanceTierModeLadder;

  /// No description provided for @allowanceTierModeHint.
  ///
  /// In zh, this message translates to:
  /// **'例：满 2 小时 50、满 3 小时 100；当天 3 小时只发 100，不加总。'**
  String get allowanceTierModeHint;

  /// No description provided for @allowanceTierAdd.
  ///
  /// In zh, this message translates to:
  /// **'新增一档'**
  String get allowanceTierAdd;

  /// No description provided for @allowanceTierHoursLabel.
  ///
  /// In zh, this message translates to:
  /// **'满'**
  String get allowanceTierHoursLabel;

  /// No description provided for @allowanceTierAmountLabel.
  ///
  /// In zh, this message translates to:
  /// **'金额'**
  String get allowanceTierAmountLabel;

  /// No description provided for @allowanceMsgInputValidTier.
  ///
  /// In zh, this message translates to:
  /// **'请把每一档的时数和金额都填完整'**
  String get allowanceMsgInputValidTier;

  /// No description provided for @allowanceMsgDuplicateTierHours.
  ///
  /// In zh, this message translates to:
  /// **'各档的时数条件不能重复'**
  String get allowanceMsgDuplicateTierHours;

  /// No description provided for @allowanceTierDetailTitle.
  ///
  /// In zh, this message translates to:
  /// **'{name} 明细'**
  String allowanceTierDetailTitle(Object name);

  /// No description provided for @allowanceTierDetailEmpty.
  ///
  /// In zh, this message translates to:
  /// **'这个周期还没有符合条件的日期'**
  String get allowanceTierDetailEmpty;

  /// No description provided for @allowanceTierDetailRow.
  ///
  /// In zh, this message translates to:
  /// **'实际 {hours} 小时（≥{threshold}）'**
  String allowanceTierDetailRow(Object hours, Object threshold);

  /// No description provided for @allowanceTierDetailTotal.
  ///
  /// In zh, this message translates to:
  /// **'合计'**
  String get allowanceTierDetailTotal;

  /// No description provided for @allowanceHourlyDetailSummary.
  ///
  /// In zh, this message translates to:
  /// **'单价 {rate} × 合计 {hours} 小时'**
  String allowanceHourlyDetailSummary(Object rate, Object hours);

  /// No description provided for @allowanceHourlyDetailNotMet.
  ///
  /// In zh, this message translates to:
  /// **'合计 {hours} 小时，未满 {threshold} 小时'**
  String allowanceHourlyDetailNotMet(Object hours, Object threshold);

  /// No description provided for @allowanceHourlyDetailDayHours.
  ///
  /// In zh, this message translates to:
  /// **'{hours} 小时'**
  String allowanceHourlyDetailDayHours(Object hours);

  /// No description provided for @labelDeductionAmount.
  ///
  /// In zh, this message translates to:
  /// **'扣款金额'**
  String get labelDeductionAmount;

  /// No description provided for @suffixYuan.
  ///
  /// In zh, this message translates to:
  /// **'元'**
  String get suffixYuan;

  /// No description provided for @dialogTitleAddCustomItem.
  ///
  /// In zh, this message translates to:
  /// **'自定义添加项'**
  String get dialogTitleAddCustomItem;

  /// No description provided for @hintEnterItemName.
  ///
  /// In zh, this message translates to:
  /// **'请输入项目名称'**
  String get hintEnterItemName;

  /// No description provided for @hintEnterAmount.
  ///
  /// In zh, this message translates to:
  /// **'请输入金额'**
  String get hintEnterAmount;

  /// No description provided for @appBarTitleDeductionItems.
  ///
  /// In zh, this message translates to:
  /// **'扣款项'**
  String get appBarTitleDeductionItems;

  /// No description provided for @labelAmountMoney.
  ///
  /// In zh, this message translates to:
  /// **'金额: ¥{amount}'**
  String labelAmountMoney(Object amount);

  /// No description provided for @btnAddCustomItem.
  ///
  /// In zh, this message translates to:
  /// **'自定义添加一项'**
  String get btnAddCustomItem;

  /// No description provided for @monthJan.
  ///
  /// In zh, this message translates to:
  /// **'一月'**
  String get monthJan;

  /// No description provided for @monthFeb.
  ///
  /// In zh, this message translates to:
  /// **'二月'**
  String get monthFeb;

  /// No description provided for @monthMar.
  ///
  /// In zh, this message translates to:
  /// **'三月'**
  String get monthMar;

  /// No description provided for @monthApr.
  ///
  /// In zh, this message translates to:
  /// **'四月'**
  String get monthApr;

  /// No description provided for @monthMay.
  ///
  /// In zh, this message translates to:
  /// **'五月'**
  String get monthMay;

  /// No description provided for @monthJun.
  ///
  /// In zh, this message translates to:
  /// **'六月'**
  String get monthJun;

  /// No description provided for @monthJul.
  ///
  /// In zh, this message translates to:
  /// **'七月'**
  String get monthJul;

  /// No description provided for @monthAug.
  ///
  /// In zh, this message translates to:
  /// **'八月'**
  String get monthAug;

  /// No description provided for @monthSep.
  ///
  /// In zh, this message translates to:
  /// **'九月'**
  String get monthSep;

  /// No description provided for @monthOct.
  ///
  /// In zh, this message translates to:
  /// **'十月'**
  String get monthOct;

  /// No description provided for @monthNov.
  ///
  /// In zh, this message translates to:
  /// **'十一月'**
  String get monthNov;

  /// No description provided for @monthDec.
  ///
  /// In zh, this message translates to:
  /// **'十二月'**
  String get monthDec;

  /// No description provided for @titleStandardHoursSetting.
  ///
  /// In zh, this message translates to:
  /// **'标准工时设置'**
  String get titleStandardHoursSetting;

  /// No description provided for @actionSet.
  ///
  /// In zh, this message translates to:
  /// **'设置'**
  String get actionSet;

  /// No description provided for @shortWeekdaySun.
  ///
  /// In zh, this message translates to:
  /// **'日'**
  String get shortWeekdaySun;

  /// No description provided for @shortWeekdayMon.
  ///
  /// In zh, this message translates to:
  /// **'一'**
  String get shortWeekdayMon;

  /// No description provided for @shortWeekdayTue.
  ///
  /// In zh, this message translates to:
  /// **'二'**
  String get shortWeekdayTue;

  /// No description provided for @shortWeekdayWed.
  ///
  /// In zh, this message translates to:
  /// **'三'**
  String get shortWeekdayWed;

  /// No description provided for @shortWeekdayThu.
  ///
  /// In zh, this message translates to:
  /// **'四'**
  String get shortWeekdayThu;

  /// No description provided for @shortWeekdayFri.
  ///
  /// In zh, this message translates to:
  /// **'五'**
  String get shortWeekdayFri;

  /// No description provided for @shortWeekdaySat.
  ///
  /// In zh, this message translates to:
  /// **'六'**
  String get shortWeekdaySat;

  /// No description provided for @titleSelectWorkSystem.
  ///
  /// In zh, this message translates to:
  /// **'薪资与工时模式'**
  String get titleSelectWorkSystem;

  /// No description provided for @settingsWorkHourMode.
  ///
  /// In zh, this message translates to:
  /// **'工时模式'**
  String get settingsWorkHourMode;

  /// No description provided for @settingsSalaryRelated.
  ///
  /// In zh, this message translates to:
  /// **'工作与薪资'**
  String get settingsSalaryRelated;

  /// No description provided for @labelWage.
  ///
  /// In zh, this message translates to:
  /// **'工资'**
  String get labelWage;

  /// No description provided for @labelOvertimeWage.
  ///
  /// In zh, this message translates to:
  /// **'加班费'**
  String get labelOvertimeWage;

  /// No description provided for @labelTotalIncomeSimple.
  ///
  /// In zh, this message translates to:
  /// **'总收入'**
  String get labelTotalIncomeSimple;

  /// No description provided for @menuLanguage.
  ///
  /// In zh, this message translates to:
  /// **'语言设置'**
  String get menuLanguage;

  /// No description provided for @menuCountry.
  ///
  /// In zh, this message translates to:
  /// **'国家/地区'**
  String get menuCountry;

  /// No description provided for @areaTaiwan.
  ///
  /// In zh, this message translates to:
  /// **'台湾'**
  String get areaTaiwan;

  /// No description provided for @areaJapan.
  ///
  /// In zh, this message translates to:
  /// **'日本'**
  String get areaJapan;

  /// No description provided for @areaKorea.
  ///
  /// In zh, this message translates to:
  /// **'韩国'**
  String get areaKorea;

  /// No description provided for @areaHongkong.
  ///
  /// In zh, this message translates to:
  /// **'香港'**
  String get areaHongkong;

  /// No description provided for @languageEn.
  ///
  /// In zh, this message translates to:
  /// **'English'**
  String get languageEn;

  /// No description provided for @languageZh.
  ///
  /// In zh, this message translates to:
  /// **'简体中文'**
  String get languageZh;

  /// No description provided for @languageZhHant.
  ///
  /// In zh, this message translates to:
  /// **'繁体中文'**
  String get languageZhHant;

  /// No description provided for @languageJa.
  ///
  /// In zh, this message translates to:
  /// **'日本語'**
  String get languageJa;

  /// No description provided for @languageKo.
  ///
  /// In zh, this message translates to:
  /// **'한국어'**
  String get languageKo;

  /// No description provided for @appBarTitleLanguage.
  ///
  /// In zh, this message translates to:
  /// **'语言设置'**
  String get appBarTitleLanguage;

  /// No description provided for @appBarTitleCountry.
  ///
  /// In zh, this message translates to:
  /// **'国家/地区'**
  String get appBarTitleCountry;

  /// No description provided for @appBarTitleExport.
  ///
  /// In zh, this message translates to:
  /// **'导出数据'**
  String get appBarTitleExport;

  /// No description provided for @labelExportRange.
  ///
  /// In zh, this message translates to:
  /// **'导出范围'**
  String get labelExportRange;

  /// No description provided for @labelStartDate.
  ///
  /// In zh, this message translates to:
  /// **'开始日期'**
  String get labelStartDate;

  /// No description provided for @labelEndDate.
  ///
  /// In zh, this message translates to:
  /// **'结束日期'**
  String get labelEndDate;

  /// No description provided for @viewRangePickerTitle.
  ///
  /// In zh, this message translates to:
  /// **'选择查看区间'**
  String get viewRangePickerTitle;

  /// No description provided for @viewRangeResetPayPeriod.
  ///
  /// In zh, this message translates to:
  /// **'恢复结算周期'**
  String get viewRangeResetPayPeriod;

  /// No description provided for @viewRangeCustomHint.
  ///
  /// In zh, this message translates to:
  /// **'临时查看，不影响发薪周期；补贴与到手工资请切回结算周期查看。'**
  String get viewRangeCustomHint;

  /// No description provided for @hintMidCycleMonthlySalary.
  ///
  /// In zh, this message translates to:
  /// **'本周期自 {date} 起使用新月薪 {salary}'**
  String hintMidCycleMonthlySalary(Object date, Object salary);

  /// No description provided for @msgExportSuccess.
  ///
  /// In zh, this message translates to:
  /// **'导出成功'**
  String get msgExportSuccess;

  /// No description provided for @msgNoDataToExport.
  ///
  /// In zh, this message translates to:
  /// **'暂无数据可导出'**
  String get msgNoDataToExport;

  /// No description provided for @btnSaveToLocal.
  ///
  /// In zh, this message translates to:
  /// **'保存到本地'**
  String get btnSaveToLocal;

  /// No description provided for @msgFileSaved.
  ///
  /// In zh, this message translates to:
  /// **'文件已保存至: {path}'**
  String msgFileSaved(Object path);

  /// No description provided for @calendarTotalHours.
  ///
  /// In zh, this message translates to:
  /// **'总工时'**
  String get calendarTotalHours;

  /// No description provided for @calendarOvertimeHours.
  ///
  /// In zh, this message translates to:
  /// **'加班工时'**
  String get calendarOvertimeHours;

  /// No description provided for @calendarOvertimeIncome.
  ///
  /// In zh, this message translates to:
  /// **'加班收入'**
  String get calendarOvertimeIncome;

  /// No description provided for @calendarOvertimeDetail.
  ///
  /// In zh, this message translates to:
  /// **'加班明细'**
  String get calendarOvertimeDetail;

  /// No description provided for @calendarMonthHours.
  ///
  /// In zh, this message translates to:
  /// **'本月工时'**
  String get calendarMonthHours;

  /// No description provided for @calendarMonthIncome.
  ///
  /// In zh, this message translates to:
  /// **'本月收入'**
  String get calendarMonthIncome;

  /// No description provided for @calendarPeriodHoursWeekly.
  ///
  /// In zh, this message translates to:
  /// **'本周工时'**
  String get calendarPeriodHoursWeekly;

  /// No description provided for @calendarPeriodHoursBiweekly.
  ///
  /// In zh, this message translates to:
  /// **'双周工时'**
  String get calendarPeriodHoursBiweekly;

  /// No description provided for @calendarPeriodHoursSemiMonthly.
  ///
  /// In zh, this message translates to:
  /// **'半月工时'**
  String get calendarPeriodHoursSemiMonthly;

  /// No description provided for @calendarPeriodIncomeWeekly.
  ///
  /// In zh, this message translates to:
  /// **'本周收入'**
  String get calendarPeriodIncomeWeekly;

  /// No description provided for @calendarPeriodIncomeBiweekly.
  ///
  /// In zh, this message translates to:
  /// **'双周收入'**
  String get calendarPeriodIncomeBiweekly;

  /// No description provided for @calendarPeriodIncomeSemiMonthly.
  ///
  /// In zh, this message translates to:
  /// **'半月收入'**
  String get calendarPeriodIncomeSemiMonthly;

  /// No description provided for @labelNetIncomeWeekly.
  ///
  /// In zh, this message translates to:
  /// **'本周到手金额'**
  String get labelNetIncomeWeekly;

  /// No description provided for @labelNetIncomeBiweekly.
  ///
  /// In zh, this message translates to:
  /// **'双周到手金额'**
  String get labelNetIncomeBiweekly;

  /// No description provided for @labelNetIncomeSemiMonthly.
  ///
  /// In zh, this message translates to:
  /// **'半月到手金额'**
  String get labelNetIncomeSemiMonthly;

  /// No description provided for @btnViewDetail.
  ///
  /// In zh, this message translates to:
  /// **'查看明细'**
  String get btnViewDetail;

  /// No description provided for @calendarShortRest.
  ///
  /// In zh, this message translates to:
  /// **'休'**
  String get calendarShortRest;

  /// No description provided for @labelLeaveShort.
  ///
  /// In zh, this message translates to:
  /// **'假'**
  String get labelLeaveShort;

  /// No description provided for @labelPartTime.
  ///
  /// In zh, this message translates to:
  /// **'兼职'**
  String get labelPartTime;

  /// No description provided for @formatHoursMinutes.
  ///
  /// In zh, this message translates to:
  /// **'{h}小时{m}分钟'**
  String formatHoursMinutes(Object h, Object m);

  /// No description provided for @formatHoursOnly.
  ///
  /// In zh, this message translates to:
  /// **'{h}小时'**
  String formatHoursOnly(Object h);

  /// No description provided for @formatZeroHours.
  ///
  /// In zh, this message translates to:
  /// **'0小时0分钟'**
  String get formatZeroHours;

  /// No description provided for @btnAddRecordShort.
  ///
  /// In zh, this message translates to:
  /// **'补记录'**
  String get btnAddRecordShort;

  /// No description provided for @dialogSelectShift.
  ///
  /// In zh, this message translates to:
  /// **'选择排班'**
  String get dialogSelectShift;

  /// No description provided for @labelIncome.
  ///
  /// In zh, this message translates to:
  /// **'收入'**
  String get labelIncome;

  /// No description provided for @labelIncomeDetail.
  ///
  /// In zh, this message translates to:
  /// **'收入明细'**
  String get labelIncomeDetail;

  /// No description provided for @btnReset.
  ///
  /// In zh, this message translates to:
  /// **'重置'**
  String get btnReset;

  /// No description provided for @hintClickToSelect.
  ///
  /// In zh, this message translates to:
  /// **'点击选择'**
  String get hintClickToSelect;

  /// No description provided for @allowanceSaveSuccess.
  ///
  /// In zh, this message translates to:
  /// **'保存成功'**
  String get allowanceSaveSuccess;

  /// No description provided for @allowanceTitleEdit.
  ///
  /// In zh, this message translates to:
  /// **'{item}编辑'**
  String allowanceTitleEdit(Object item);

  /// No description provided for @allowancePayoutTypeAllowance.
  ///
  /// In zh, this message translates to:
  /// **'发放方式'**
  String get allowancePayoutTypeAllowance;

  /// No description provided for @allowancePayoutTypeDeduction.
  ///
  /// In zh, this message translates to:
  /// **'扣除方式'**
  String get allowancePayoutTypeDeduction;

  /// No description provided for @allowanceMonthly.
  ///
  /// In zh, this message translates to:
  /// **'按月'**
  String get allowanceMonthly;

  /// No description provided for @allowanceDaily.
  ///
  /// In zh, this message translates to:
  /// **'按日'**
  String get allowanceDaily;

  /// No description provided for @allowanceHourly.
  ///
  /// In zh, this message translates to:
  /// **'按小时'**
  String get allowanceHourly;

  /// No description provided for @allowancePayoutHintMonthly.
  ///
  /// In zh, this message translates to:
  /// **'每月发一笔固定金额；可设「出勤满几天」才发放。'**
  String get allowancePayoutHintMonthly;

  /// No description provided for @allowancePayoutHintDaily.
  ///
  /// In zh, this message translates to:
  /// **'按天计费；可设某类日出勤且当天时数达标才发。'**
  String get allowancePayoutHintDaily;

  /// No description provided for @allowancePayoutHintHourly.
  ///
  /// In zh, this message translates to:
  /// **'单价 × 统计时数；可设时数达标后才发放。'**
  String get allowancePayoutHintHourly;

  /// No description provided for @allowancePayoutHintDeductionMonthly.
  ///
  /// In zh, this message translates to:
  /// **'每月扣除一笔；可按固定金额或比例计算。'**
  String get allowancePayoutHintDeductionMonthly;

  /// No description provided for @allowancePayoutHintDeductionDaily.
  ///
  /// In zh, this message translates to:
  /// **'按天扣除；可自动或手动填写天数。'**
  String get allowancePayoutHintDeductionDaily;

  /// No description provided for @allowanceSuffixMonthly.
  ///
  /// In zh, this message translates to:
  /// **'元/月'**
  String get allowanceSuffixMonthly;

  /// No description provided for @allowanceSuffixDaily.
  ///
  /// In zh, this message translates to:
  /// **'元/日'**
  String get allowanceSuffixDaily;

  /// No description provided for @allowanceSuffixHourly.
  ///
  /// In zh, this message translates to:
  /// **'元/小时'**
  String get allowanceSuffixHourly;

  /// No description provided for @allowanceHoursSource.
  ///
  /// In zh, this message translates to:
  /// **'统计时数'**
  String get allowanceHoursSource;

  /// No description provided for @allowanceHoursOvertime.
  ///
  /// In zh, this message translates to:
  /// **'加班时数'**
  String get allowanceHoursOvertime;

  /// No description provided for @allowanceHoursLateNight.
  ///
  /// In zh, this message translates to:
  /// **'夜班时数'**
  String get allowanceHoursLateNight;

  /// No description provided for @allowanceHoursTotal.
  ///
  /// In zh, this message translates to:
  /// **'工作时数'**
  String get allowanceHoursTotal;

  /// No description provided for @allowanceHoursCustom.
  ///
  /// In zh, this message translates to:
  /// **'自定义'**
  String get allowanceHoursCustom;

  /// No description provided for @allowanceHoursTitle.
  ///
  /// In zh, this message translates to:
  /// **'时数'**
  String get allowanceHoursTitle;

  /// No description provided for @allowanceHintHours.
  ///
  /// In zh, this message translates to:
  /// **'请输入时数'**
  String get allowanceHintHours;

  /// No description provided for @allowanceUnitHour.
  ///
  /// In zh, this message translates to:
  /// **'小时'**
  String get allowanceUnitHour;

  /// No description provided for @allowanceMsgInputValidHours.
  ///
  /// In zh, this message translates to:
  /// **'请输入有效时数'**
  String get allowanceMsgInputValidHours;

  /// No description provided for @allowanceConditionTitle.
  ///
  /// In zh, this message translates to:
  /// **'发放条件'**
  String get allowanceConditionTitle;

  /// No description provided for @allowanceConditionNone.
  ///
  /// In zh, this message translates to:
  /// **'无条件，直接发放'**
  String get allowanceConditionNone;

  /// No description provided for @allowanceConditionEnabled.
  ///
  /// In zh, this message translates to:
  /// **'满足条件后发放'**
  String get allowanceConditionEnabled;

  /// No description provided for @allowanceConditionMonthlyEnabled.
  ///
  /// In zh, this message translates to:
  /// **'出勤满一定天数才发放'**
  String get allowanceConditionMonthlyEnabled;

  /// No description provided for @allowanceConditionMonthlyLeaveDeduct.
  ///
  /// In zh, this message translates to:
  /// **'按请假假别从金额中扣除'**
  String get allowanceConditionMonthlyLeaveDeduct;

  /// No description provided for @allowanceConditionMonthlyLeaveDeductHint.
  ///
  /// In zh, this message translates to:
  /// **'同一天同一假别只扣一次，扣到 0 为止。某假别金额留空表示不扣。'**
  String get allowanceConditionMonthlyLeaveDeductHint;

  /// No description provided for @allowanceLeaveDeductAmountHint.
  ///
  /// In zh, this message translates to:
  /// **'扣除金额'**
  String get allowanceLeaveDeductAmountHint;

  /// No description provided for @allowanceMsgInputLeaveDeductRule.
  ///
  /// In zh, this message translates to:
  /// **'请至少设置一种假别的扣除金额'**
  String get allowanceMsgInputLeaveDeductRule;

  /// No description provided for @allowanceConditionDailyEnabled.
  ///
  /// In zh, this message translates to:
  /// **'当天达标才发放（按天计）'**
  String get allowanceConditionDailyEnabled;

  /// No description provided for @allowanceConditionHourlyEnabled.
  ///
  /// In zh, this message translates to:
  /// **'时数达标才发放'**
  String get allowanceConditionHourlyEnabled;

  /// No description provided for @allowanceConditionHoursSource.
  ///
  /// In zh, this message translates to:
  /// **'统计时数'**
  String get allowanceConditionHoursSource;

  /// No description provided for @allowanceConditionThreshold.
  ///
  /// In zh, this message translates to:
  /// **'当天至少'**
  String get allowanceConditionThreshold;

  /// No description provided for @allowanceConditionDailyThreshold.
  ///
  /// In zh, this message translates to:
  /// **'每天达标'**
  String get allowanceConditionDailyThreshold;

  /// No description provided for @allowanceConditionMinDays.
  ///
  /// In zh, this message translates to:
  /// **'出勤满'**
  String get allowanceConditionMinDays;

  /// No description provided for @allowanceConditionMinDaysHint.
  ///
  /// In zh, this message translates to:
  /// **'有上班记录算 1 天（不含请假）。未满则本月不发这笔。'**
  String get allowanceConditionMinDaysHint;

  /// No description provided for @allowanceConditionDayType.
  ///
  /// In zh, this message translates to:
  /// **'适用日类型'**
  String get allowanceConditionDayType;

  /// No description provided for @allowanceConditionDayTypeHint.
  ///
  /// In zh, this message translates to:
  /// **'例如只算平日，就选「平日」。'**
  String get allowanceConditionDayTypeHint;

  /// No description provided for @allowanceConditionDayTypeAll.
  ///
  /// In zh, this message translates to:
  /// **'全部类型'**
  String get allowanceConditionDayTypeAll;

  /// No description provided for @allowanceMsgInputValidThreshold.
  ///
  /// In zh, this message translates to:
  /// **'请输入有效的达标时数'**
  String get allowanceMsgInputValidThreshold;

  /// No description provided for @allowanceMsgInputValidMinDays.
  ///
  /// In zh, this message translates to:
  /// **'请输入有效的天数'**
  String get allowanceMsgInputValidMinDays;

  /// No description provided for @allowanceAutoDays.
  ///
  /// In zh, this message translates to:
  /// **'自动获取{item}天数'**
  String allowanceAutoDays(Object item);

  /// No description provided for @allowanceHintAmount.
  ///
  /// In zh, this message translates to:
  /// **'请输入金额'**
  String get allowanceHintAmount;

  /// No description provided for @allowanceDaysTitle.
  ///
  /// In zh, this message translates to:
  /// **'{item}天数'**
  String allowanceDaysTitle(Object item);

  /// No description provided for @allowanceHintDays.
  ///
  /// In zh, this message translates to:
  /// **'请输入天数'**
  String get allowanceHintDays;

  /// No description provided for @allowanceUnitDay.
  ///
  /// In zh, this message translates to:
  /// **'天'**
  String get allowanceUnitDay;

  /// No description provided for @allowanceCalcMode.
  ///
  /// In zh, this message translates to:
  /// **'计算方式'**
  String get allowanceCalcMode;

  /// No description provided for @allowanceCalcFixed.
  ///
  /// In zh, this message translates to:
  /// **'固定金额'**
  String get allowanceCalcFixed;

  /// No description provided for @allowanceCalcPercent.
  ///
  /// In zh, this message translates to:
  /// **'按比例'**
  String get allowanceCalcPercent;

  /// No description provided for @allowancePercentLabel.
  ///
  /// In zh, this message translates to:
  /// **'扣款比例'**
  String get allowancePercentLabel;

  /// No description provided for @allowanceHintPercent.
  ///
  /// In zh, this message translates to:
  /// **'请输入比例'**
  String get allowanceHintPercent;

  /// No description provided for @allowanceSuffixPercent.
  ///
  /// In zh, this message translates to:
  /// **'%'**
  String get allowanceSuffixPercent;

  /// No description provided for @allowancePercentBase.
  ///
  /// In zh, this message translates to:
  /// **'计算基数'**
  String get allowancePercentBase;

  /// No description provided for @allowanceBaseBasicSalary.
  ///
  /// In zh, this message translates to:
  /// **'基本薪资'**
  String get allowanceBaseBasicSalary;

  /// No description provided for @allowanceBasePayable.
  ///
  /// In zh, this message translates to:
  /// **'应发薪资'**
  String get allowanceBasePayable;

  /// No description provided for @allowanceBaseCustom.
  ///
  /// In zh, this message translates to:
  /// **'自定义'**
  String get allowanceBaseCustom;

  /// No description provided for @allowanceMsgInputValidPercent.
  ///
  /// In zh, this message translates to:
  /// **'请输入有效比例'**
  String get allowanceMsgInputValidPercent;

  /// No description provided for @shiftManagementTitle.
  ///
  /// In zh, this message translates to:
  /// **'班别管理'**
  String get shiftManagementTitle;

  /// No description provided for @shiftAddTitle.
  ///
  /// In zh, this message translates to:
  /// **'新增班别'**
  String get shiftAddTitle;

  /// No description provided for @shiftAddHint.
  ///
  /// In zh, this message translates to:
  /// **'例如：早班A / 中班B'**
  String get shiftAddHint;

  /// No description provided for @shiftMaxShifts.
  ///
  /// In zh, this message translates to:
  /// **'最多只能选择 6 个班别'**
  String get shiftMaxShifts;

  /// No description provided for @shiftNameEmpty.
  ///
  /// In zh, this message translates to:
  /// **'班别名称不能为空'**
  String get shiftNameEmpty;

  /// No description provided for @shiftNameExists.
  ///
  /// In zh, this message translates to:
  /// **'班别已存在'**
  String get shiftNameExists;

  /// No description provided for @shiftDefaultTimeTitle.
  ///
  /// In zh, this message translates to:
  /// **'默认上下班时间'**
  String get shiftDefaultTimeTitle;

  /// No description provided for @shiftDefaultTimeHint.
  ///
  /// In zh, this message translates to:
  /// **'选班别时自动带入并计算工时；可不填'**
  String get shiftDefaultTimeHint;

  /// No description provided for @shiftClearDefaultTime.
  ///
  /// In zh, this message translates to:
  /// **'清除时间'**
  String get shiftClearDefaultTime;

  /// No description provided for @shiftSetDefaultTime.
  ///
  /// In zh, this message translates to:
  /// **'点击设定上下班时间'**
  String get shiftSetDefaultTime;

  /// No description provided for @overtimeTypeShort.
  ///
  /// In zh, this message translates to:
  /// **'加班'**
  String get overtimeTypeShort;

  /// No description provided for @attendanceTitle.
  ///
  /// In zh, this message translates to:
  /// **'打卡设置'**
  String get attendanceTitle;

  /// No description provided for @attendanceAutoCalc.
  ///
  /// In zh, this message translates to:
  /// **'下班打卡自动计算工时'**
  String get attendanceAutoCalc;

  /// No description provided for @attendanceRest4to8.
  ///
  /// In zh, this message translates to:
  /// **'4～8 小时休息时间'**
  String get attendanceRest4to8;

  /// No description provided for @attendanceRestOver8.
  ///
  /// In zh, this message translates to:
  /// **'超过 8 小时休息时间'**
  String get attendanceRestOver8;

  /// No description provided for @attendanceRestNoDeduct.
  ///
  /// In zh, this message translates to:
  /// **'不扣除休息时间'**
  String get attendanceRestNoDeduct;

  /// No description provided for @attendanceRestDeduct30.
  ///
  /// In zh, this message translates to:
  /// **'扣除 30 分钟'**
  String get attendanceRestDeduct30;

  /// No description provided for @attendanceRestDeduct1h.
  ///
  /// In zh, this message translates to:
  /// **'扣除 1 小时'**
  String get attendanceRestDeduct1h;

  /// No description provided for @breakDeductionTitle.
  ///
  /// In zh, this message translates to:
  /// **'休息规则'**
  String get breakDeductionTitle;

  /// No description provided for @breakDeductionCustomRules.
  ///
  /// In zh, this message translates to:
  /// **'自订休息规则'**
  String get breakDeductionCustomRules;

  /// No description provided for @breakDeductionWorkFull.
  ///
  /// In zh, this message translates to:
  /// **'工作满'**
  String get breakDeductionWorkFull;

  /// No description provided for @breakDeductionDeduct.
  ///
  /// In zh, this message translates to:
  /// **'扣除'**
  String get breakDeductionDeduct;

  /// No description provided for @breakDeductionAddRule.
  ///
  /// In zh, this message translates to:
  /// **'新增规则'**
  String get breakDeductionAddRule;

  /// No description provided for @breakDeductionHint.
  ///
  /// In zh, this message translates to:
  /// **'依上下班时间推算总工时时，达到对应「工作满 X 小时」档位即扣除相应分钟（取满足条件的最高一档）。可按公司制度自行调整。'**
  String get breakDeductionHint;

  /// No description provided for @breakDeductionEditRule.
  ///
  /// In zh, this message translates to:
  /// **'编辑休息规则'**
  String get breakDeductionEditRule;

  /// No description provided for @breakDeductionInvalidRule.
  ///
  /// In zh, this message translates to:
  /// **'请输入有效的小时数（>0）和分钟数（≥0）。'**
  String get breakDeductionInvalidRule;

  /// No description provided for @workScheduleTitle.
  ///
  /// In zh, this message translates to:
  /// **'上下班时间和提醒'**
  String get workScheduleTitle;

  /// No description provided for @workScheduleFixedTimesSection.
  ///
  /// In zh, this message translates to:
  /// **'上下班时间'**
  String get workScheduleFixedTimesSection;

  /// No description provided for @workScheduleFixedTimesHint.
  ///
  /// In zh, this message translates to:
  /// **'设定你日常固定的上班、下班时刻，用于打卡提醒和工时计算。'**
  String get workScheduleFixedTimesHint;

  /// No description provided for @workScheduleReminderSection.
  ///
  /// In zh, this message translates to:
  /// **'打卡提醒'**
  String get workScheduleReminderSection;

  /// No description provided for @workScheduleReminderHint.
  ///
  /// In zh, this message translates to:
  /// **'到点提醒你打卡。与「班别打卡提醒」互不干扰，可同时开启。'**
  String get workScheduleReminderHint;

  /// No description provided for @workScheduleNotSet.
  ///
  /// In zh, this message translates to:
  /// **'未设定'**
  String get workScheduleNotSet;

  /// No description provided for @workScheduleOvertimeSection.
  ///
  /// In zh, this message translates to:
  /// **'加班计算'**
  String get workScheduleOvertimeSection;

  /// No description provided for @workScheduleSummaryReminderOn.
  ///
  /// In zh, this message translates to:
  /// **'提醒已开启'**
  String get workScheduleSummaryReminderOn;

  /// No description provided for @workScheduleSummaryReminderOff.
  ///
  /// In zh, this message translates to:
  /// **'提醒未开启'**
  String get workScheduleSummaryReminderOff;

  /// No description provided for @workScheduleOvertimeByEndTime.
  ///
  /// In zh, this message translates to:
  /// **'根据下班时间自动计算加班'**
  String get workScheduleOvertimeByEndTime;

  /// No description provided for @workScheduleOvertimeByEndTimeHint.
  ///
  /// In zh, this message translates to:
  /// **'开启后，实际下班晚于上方设定的下班时间，超出部分将自动计为加班。'**
  String get workScheduleOvertimeByEndTimeHint;

  /// No description provided for @attendanceWorkScheduleEntry.
  ///
  /// In zh, this message translates to:
  /// **'固定上下班时间与提醒'**
  String get attendanceWorkScheduleEntry;

  /// No description provided for @workScheduleNormalEndTime.
  ///
  /// In zh, this message translates to:
  /// **'正常下班时间'**
  String get workScheduleNormalEndTime;

  /// No description provided for @workScheduleNormalEndTimeHint.
  ///
  /// In zh, this message translates to:
  /// **'加班起算点，例如 17:00'**
  String get workScheduleNormalEndTimeHint;

  /// No description provided for @workScheduleClockInOptional.
  ///
  /// In zh, this message translates to:
  /// **'选填，可用于记工时预填'**
  String get workScheduleClockInOptional;

  /// No description provided for @workScheduleDailyTimesHint.
  ///
  /// In zh, this message translates to:
  /// **'每日实际上下班时间请在记工弹窗或打卡中填写，不在此页设置。'**
  String get workScheduleDailyTimesHint;

  /// No description provided for @workScheduleSummaryOff.
  ///
  /// In zh, this message translates to:
  /// **'按总工时计算'**
  String get workScheduleSummaryOff;

  /// No description provided for @workScheduleSummaryOn.
  ///
  /// In zh, this message translates to:
  /// **'下班后计加班（{time}）'**
  String workScheduleSummaryOn(String time);

  /// No description provided for @attendanceClockInReminder.
  ///
  /// In zh, this message translates to:
  /// **'上班打卡提醒'**
  String get attendanceClockInReminder;

  /// No description provided for @attendanceClockOutReminder.
  ///
  /// In zh, this message translates to:
  /// **'下班打卡提醒'**
  String get attendanceClockOutReminder;

  /// No description provided for @attendanceFixedReminderSection.
  ///
  /// In zh, this message translates to:
  /// **'固定上下班打卡提醒'**
  String get attendanceFixedReminderSection;

  /// No description provided for @attendanceFixedReminderHint.
  ///
  /// In zh, this message translates to:
  /// **'适合每天上下班时间固定的情况。与「班别打卡提醒」相互独立，可同时开启。'**
  String get attendanceFixedReminderHint;

  /// No description provided for @attendanceShiftReminderSection.
  ///
  /// In zh, this message translates to:
  /// **'班别打卡提醒'**
  String get attendanceShiftReminderSection;

  /// No description provided for @attendanceShiftReminderHint.
  ///
  /// In zh, this message translates to:
  /// **'适合轮班。可为每个班别单独设定星期与时间。'**
  String get attendanceShiftReminderHint;

  /// No description provided for @attendanceHoursCalcSection.
  ///
  /// In zh, this message translates to:
  /// **'工时计算'**
  String get attendanceHoursCalcSection;

  /// No description provided for @attendanceShortcutSection.
  ///
  /// In zh, this message translates to:
  /// **'桌面快捷打卡'**
  String get attendanceShortcutSection;

  /// No description provided for @attendanceShortcutHint.
  ///
  /// In zh, this message translates to:
  /// **'添加后可从桌面一键打卡：未上班时点「上班打卡」，已上班时点「下班打卡」。名称会随状态自动更新。'**
  String get attendanceShortcutHint;

  /// No description provided for @attendanceShortcutIosHint.
  ///
  /// In zh, this message translates to:
  /// **'iPhone 支持两种方式：长按 App 图标打卡；或在「快捷指令」中找到本 App 的「上下班打卡」，添加到主屏幕后点击打卡。'**
  String get attendanceShortcutIosHint;

  /// No description provided for @attendanceShortcutIosSectionHint.
  ///
  /// In zh, this message translates to:
  /// **'iPhone 提供两种用法，可任选或同时使用。'**
  String get attendanceShortcutIosSectionHint;

  /// No description provided for @attendanceShortcutIosSectionHintLongPressOnly.
  ///
  /// In zh, this message translates to:
  /// **'当前系统仅支持长按 App 图标快捷打卡。'**
  String get attendanceShortcutIosSectionHintLongPressOnly;

  /// No description provided for @attendanceShortcutIosLongPressTitle.
  ///
  /// In zh, this message translates to:
  /// **'长按 App 图标'**
  String get attendanceShortcutIosLongPressTitle;

  /// No description provided for @attendanceShortcutIosMethod1Title.
  ///
  /// In zh, this message translates to:
  /// **'方式一：长按 App 图标'**
  String get attendanceShortcutIosMethod1Title;

  /// No description provided for @attendanceShortcutIosMethod1Body.
  ///
  /// In zh, this message translates to:
  /// **'启用后，长按主屏幕上的{appName}，点「上班打卡」或「下班打卡」。'**
  String attendanceShortcutIosMethod1Body(String appName);

  /// No description provided for @attendanceShortcutIosMethod2Title.
  ///
  /// In zh, this message translates to:
  /// **'方式二：「快捷指令」→ 添加到主屏幕'**
  String get attendanceShortcutIosMethod2Title;

  /// No description provided for @attendanceShortcutIosMethod2Body.
  ///
  /// In zh, this message translates to:
  /// **'「快捷指令」App 中会自动出现{appName}的「上下班打卡」。长按它 →「添加到主屏幕」，之后点一下上班、再点一下下班。'**
  String attendanceShortcutIosMethod2Body(String appName);

  /// No description provided for @attendanceShortcutIosEnableQuickAction.
  ///
  /// In zh, this message translates to:
  /// **'启用长按打卡'**
  String get attendanceShortcutIosEnableQuickAction;

  /// No description provided for @attendanceShortcutIosCreateHome.
  ///
  /// In zh, this message translates to:
  /// **'打开「快捷指令」添加'**
  String get attendanceShortcutIosCreateHome;

  /// No description provided for @attendanceShortcutIosGuideTitle.
  ///
  /// In zh, this message translates to:
  /// **'添加到主屏幕（点击打卡）'**
  String get attendanceShortcutIosGuideTitle;

  /// No description provided for @attendanceShortcutIosGuideSteps.
  ///
  /// In zh, this message translates to:
  /// **'1. 打开「快捷指令」，在本 App 下找到「上下班打卡」（应显示打卡专用图标）\n2. 长按 →「添加到主屏幕」\n3. 确认名称为「上下班打卡」后添加\n\n若加入主屏幕时仍是 App 图标：点下方保存打卡图标到相册，添加时再点图标换成刚存的图。'**
  String get attendanceShortcutIosGuideSteps;

  /// No description provided for @attendanceShortcutIosCopyLink.
  ///
  /// In zh, this message translates to:
  /// **'复制打卡链接'**
  String get attendanceShortcutIosCopyLink;

  /// No description provided for @attendanceShortcutIosOpenShortcuts.
  ///
  /// In zh, this message translates to:
  /// **'打开「快捷指令」'**
  String get attendanceShortcutIosOpenShortcuts;

  /// No description provided for @attendanceShortcutIosOpenShortcutsFailed.
  ///
  /// In zh, this message translates to:
  /// **'无法打开「快捷指令」，请手动打开'**
  String get attendanceShortcutIosOpenShortcutsFailed;

  /// No description provided for @attendanceShortcutIosShareIcon.
  ///
  /// In zh, this message translates to:
  /// **'保存打卡图标'**
  String get attendanceShortcutIosShareIcon;

  /// No description provided for @attendanceShortcutIosIconShared.
  ///
  /// In zh, this message translates to:
  /// **'请在分享菜单中选择保存到相册'**
  String get attendanceShortcutIosIconShared;

  /// No description provided for @attendanceShortcutIosIconShareFailed.
  ///
  /// In zh, this message translates to:
  /// **'保存打卡图标失败'**
  String get attendanceShortcutIosIconShareFailed;

  /// No description provided for @attendanceShortcutIosLinkCopied.
  ///
  /// In zh, this message translates to:
  /// **'打卡链接已复制'**
  String get attendanceShortcutIosLinkCopied;

  /// No description provided for @attendanceShortcutIosQuickActionEnabled.
  ///
  /// In zh, this message translates to:
  /// **'已启用长按打卡，请长按主屏幕 App 图标使用'**
  String get attendanceShortcutIosQuickActionEnabled;

  /// No description provided for @attendanceShortcutIosQuickActionOn.
  ///
  /// In zh, this message translates to:
  /// **'长按打卡：已启用'**
  String get attendanceShortcutIosQuickActionOn;

  /// No description provided for @attendanceShortcutIosQuickActionOff.
  ///
  /// In zh, this message translates to:
  /// **'长按打卡：未启用'**
  String get attendanceShortcutIosQuickActionOff;

  /// No description provided for @attendanceShortcutCreate.
  ///
  /// In zh, this message translates to:
  /// **'添加快捷方式'**
  String get attendanceShortcutCreate;

  /// No description provided for @attendanceShortcutUpdateLabel.
  ///
  /// In zh, this message translates to:
  /// **'刷新快捷方式名称'**
  String get attendanceShortcutUpdateLabel;

  /// No description provided for @attendanceShortcutPinned.
  ///
  /// In zh, this message translates to:
  /// **'快捷方式已添加'**
  String get attendanceShortcutPinned;

  /// No description provided for @attendanceShortcutNotPinned.
  ///
  /// In zh, this message translates to:
  /// **'尚未添加快捷方式'**
  String get attendanceShortcutNotPinned;

  /// No description provided for @attendanceShortcutNotSupported.
  ///
  /// In zh, this message translates to:
  /// **'当前设备不支持'**
  String get attendanceShortcutNotSupported;

  /// No description provided for @attendanceShortcutPinRequested.
  ///
  /// In zh, this message translates to:
  /// **'请在系统弹窗中确认添加'**
  String get attendanceShortcutPinRequested;

  /// No description provided for @attendanceShortcutPinFailed.
  ///
  /// In zh, this message translates to:
  /// **'添加快捷方式失败'**
  String get attendanceShortcutPinFailed;

  /// No description provided for @attendanceShortcutCreated.
  ///
  /// In zh, this message translates to:
  /// **'快捷方式已添加'**
  String get attendanceShortcutCreated;

  /// No description provided for @attendanceShortcutCurrentAction.
  ///
  /// In zh, this message translates to:
  /// **'当前显示：{action}'**
  String attendanceShortcutCurrentAction(String action);

  /// No description provided for @attendanceShortcutLabelUpdated.
  ///
  /// In zh, this message translates to:
  /// **'快捷方式名称已更新'**
  String get attendanceShortcutLabelUpdated;

  /// No description provided for @shortcutLabelClockToggle.
  ///
  /// In zh, this message translates to:
  /// **'上下班打卡'**
  String get shortcutLabelClockToggle;

  /// No description provided for @shortcutLabelClockIn.
  ///
  /// In zh, this message translates to:
  /// **'上班打卡'**
  String get shortcutLabelClockIn;

  /// No description provided for @shortcutLabelClockOut.
  ///
  /// In zh, this message translates to:
  /// **'下班打卡'**
  String get shortcutLabelClockOut;

  /// No description provided for @shortcutLongLabelClockIn.
  ///
  /// In zh, this message translates to:
  /// **'点击进行上班打卡'**
  String get shortcutLongLabelClockIn;

  /// No description provided for @shortcutLongLabelClockOut.
  ///
  /// In zh, this message translates to:
  /// **'点击进行下班打卡'**
  String get shortcutLongLabelClockOut;

  /// No description provided for @shortcutLabelDoneToday.
  ///
  /// In zh, this message translates to:
  /// **'今日已打卡'**
  String get shortcutLabelDoneToday;

  /// No description provided for @shortcutLongLabelDoneToday.
  ///
  /// In zh, this message translates to:
  /// **'今日上下班已打卡'**
  String get shortcutLongLabelDoneToday;

  /// No description provided for @msgShortcutAlreadyDoneToday.
  ///
  /// In zh, this message translates to:
  /// **'今日上下班均已打卡'**
  String get msgShortcutAlreadyDoneToday;

  /// No description provided for @shiftReminderSettingsTitle.
  ///
  /// In zh, this message translates to:
  /// **'班别打卡提醒设置'**
  String get shiftReminderSettingsTitle;

  /// No description provided for @shiftReminderSettingsEntry.
  ///
  /// In zh, this message translates to:
  /// **'按班别设置打卡提醒'**
  String get shiftReminderSettingsEntry;

  /// No description provided for @shiftReminderSettingsHint.
  ///
  /// In zh, this message translates to:
  /// **'与「固定上下班打卡提醒」相互独立。每个开启的班别会在所选星期的工作日，单独安排未来 14 天打卡提醒；同一天多个班别会各自提醒。'**
  String get shiftReminderSettingsHint;

  /// No description provided for @shiftReminderEnabled.
  ///
  /// In zh, this message translates to:
  /// **'开启提醒'**
  String get shiftReminderEnabled;

  /// No description provided for @shiftReminderWeekdays.
  ///
  /// In zh, this message translates to:
  /// **'生效星期'**
  String get shiftReminderWeekdays;

  /// No description provided for @shiftReminderSummaryOff.
  ///
  /// In zh, this message translates to:
  /// **'未设置'**
  String get shiftReminderSummaryOff;

  /// No description provided for @shiftReminderSummaryNoWeekdays.
  ///
  /// In zh, this message translates to:
  /// **'请选择星期'**
  String get shiftReminderSummaryNoWeekdays;

  /// No description provided for @shiftReminderWeekdaySep.
  ///
  /// In zh, this message translates to:
  /// **'、'**
  String get shiftReminderWeekdaySep;

  /// No description provided for @shiftReminderRestHint.
  ///
  /// In zh, this message translates to:
  /// **'休息班别无需设置'**
  String get shiftReminderRestHint;

  /// No description provided for @attendanceWorkHoursReminder.
  ///
  /// In zh, this message translates to:
  /// **'工时记录提醒'**
  String get attendanceWorkHoursReminder;

  /// No description provided for @settingsAttendanceClockReminder.
  ///
  /// In zh, this message translates to:
  /// **'上下班打卡提醒'**
  String get settingsAttendanceClockReminder;

  /// No description provided for @attendanceWorkHoursReminderTime.
  ///
  /// In zh, this message translates to:
  /// **'提醒时间'**
  String get attendanceWorkHoursReminderTime;

  /// No description provided for @dialogSelectWorkHoursReminderTime.
  ///
  /// In zh, this message translates to:
  /// **'选择记工时提醒时间'**
  String get dialogSelectWorkHoursReminderTime;

  /// No description provided for @settingsCoinSound.
  ///
  /// In zh, this message translates to:
  /// **'记工音效'**
  String get settingsCoinSound;

  /// No description provided for @settingsWeekStart.
  ///
  /// In zh, this message translates to:
  /// **'每周开始于'**
  String get settingsWeekStart;

  /// No description provided for @settingsWeekStartSunday.
  ///
  /// In zh, this message translates to:
  /// **'周日'**
  String get settingsWeekStartSunday;

  /// No description provided for @settingsWeekStartMonday.
  ///
  /// In zh, this message translates to:
  /// **'周一'**
  String get settingsWeekStartMonday;

  /// No description provided for @dialogSettingsTitle.
  ///
  /// In zh, this message translates to:
  /// **'弹窗显示设置'**
  String get dialogSettingsTitle;

  /// No description provided for @dialogSettingsHint.
  ///
  /// In zh, this message translates to:
  /// **'仅控制首页新增工时弹窗「非请假模式」中各项目的显示开关，暂不影响计算逻辑。'**
  String get dialogSettingsHint;

  /// No description provided for @dialogSubtitleWorkDayType.
  ///
  /// In zh, this message translates to:
  /// **'控制是否在弹窗中显示「平日/休息日/休假日/例假日」选择项'**
  String get dialogSubtitleWorkDayType;

  /// No description provided for @labelStartEndTime.
  ///
  /// In zh, this message translates to:
  /// **'上下班时间'**
  String get labelStartEndTime;

  /// No description provided for @dialogSubtitleStartEndTime.
  ///
  /// In zh, this message translates to:
  /// **'控制是否在弹窗中显示「上班时间」和「下班时间」选择项'**
  String get dialogSubtitleStartEndTime;

  /// No description provided for @dialogSubtitleJobName.
  ///
  /// In zh, this message translates to:
  /// **'控制是否在弹窗中显示「工作名称」选择项'**
  String get dialogSubtitleJobName;

  /// No description provided for @dialogSubtitleShift.
  ///
  /// In zh, this message translates to:
  /// **'控制是否在弹窗中显示「排班」选择项（早班/中班/晚班/夜班/休息/日班）'**
  String get dialogSubtitleShift;

  /// No description provided for @dialogSubtitleDurationOvertime.
  ///
  /// In zh, this message translates to:
  /// **'控制是否在弹窗中显示「加班时长」选择器（必选项）'**
  String get dialogSubtitleDurationOvertime;

  /// No description provided for @dialogSubtitleDurationWork.
  ///
  /// In zh, this message translates to:
  /// **'控制是否在弹窗中显示「工作时长」选择器（必选项）'**
  String get dialogSubtitleDurationWork;

  /// No description provided for @dialogSubtitleOvertimeWage.
  ///
  /// In zh, this message translates to:
  /// **'控制是否在弹窗中显示「加班费」计算结果'**
  String get dialogSubtitleOvertimeWage;

  /// No description provided for @dialogSubtitleRemark.
  ///
  /// In zh, this message translates to:
  /// **'控制是否在弹窗中显示「备注」输入项'**
  String get dialogSubtitleRemark;

  /// No description provided for @dialogSubtitleRequiredHours.
  ///
  /// In zh, this message translates to:
  /// **'设定基本工时（预设8小时），超出自动算加班'**
  String get dialogSubtitleRequiredHours;

  /// No description provided for @labelCompanyName.
  ///
  /// In zh, this message translates to:
  /// **'公司名称'**
  String get labelCompanyName;

  /// No description provided for @hintCompanyName.
  ///
  /// In zh, this message translates to:
  /// **'请输入公司名称'**
  String get hintCompanyName;

  /// No description provided for @msgSelectLeaveType.
  ///
  /// In zh, this message translates to:
  /// **'请选择请假类型'**
  String get msgSelectLeaveType;

  /// No description provided for @msgInputValidLeaveDuration.
  ///
  /// In zh, this message translates to:
  /// **'请输入有效的请假时长'**
  String get msgInputValidLeaveDuration;

  /// No description provided for @msgInputValidOvertimeWage.
  ///
  /// In zh, this message translates to:
  /// **'请输入有效的加班费'**
  String get msgInputValidOvertimeWage;

  /// No description provided for @msgInputWorkDuration.
  ///
  /// In zh, this message translates to:
  /// **'请输入工作时长'**
  String get msgInputWorkDuration;

  /// No description provided for @labelLeaveType.
  ///
  /// In zh, this message translates to:
  /// **'请假类型'**
  String get labelLeaveType;

  /// No description provided for @labelLeaveDuration.
  ///
  /// In zh, this message translates to:
  /// **'请假时长'**
  String get labelLeaveDuration;

  /// No description provided for @labelLeaveDeductionAmount.
  ///
  /// In zh, this message translates to:
  /// **'扣减金额'**
  String get labelLeaveDeductionAmount;

  /// No description provided for @labelCalculationRule.
  ///
  /// In zh, this message translates to:
  /// **'计算规则'**
  String get labelCalculationRule;

  /// No description provided for @labelFormula.
  ///
  /// In zh, this message translates to:
  /// **'计算公式'**
  String get labelFormula;

  /// No description provided for @labelResult.
  ///
  /// In zh, this message translates to:
  /// **'计算结果'**
  String get labelResult;

  /// No description provided for @labelCustomAmount.
  ///
  /// In zh, this message translates to:
  /// **'自定义金额'**
  String get labelCustomAmount;

  /// No description provided for @msgInputValidAmount.
  ///
  /// In zh, this message translates to:
  /// **'请输入有效的金额'**
  String get msgInputValidAmount;

  /// No description provided for @labelLeaveDeductionSettings.
  ///
  /// In zh, this message translates to:
  /// **'请假扣薪设置'**
  String get labelLeaveDeductionSettings;

  /// No description provided for @labelLeaveTypeDeductionSettings.
  ///
  /// In zh, this message translates to:
  /// **'{type}扣薪设置'**
  String labelLeaveTypeDeductionSettings(Object type);

  /// No description provided for @labelLeaveTypeDeductionMode.
  ///
  /// In zh, this message translates to:
  /// **'{type}扣薪设置方式'**
  String labelLeaveTypeDeductionMode(Object type);

  /// No description provided for @labelLeaveTypeDeductionRecords.
  ///
  /// In zh, this message translates to:
  /// **'{type}扣薪记录'**
  String labelLeaveTypeDeductionRecords(Object type);

  /// No description provided for @labelFormulaColon.
  ///
  /// In zh, this message translates to:
  /// **'计算公式：'**
  String get labelFormulaColon;

  /// No description provided for @labelDeductionAmountColon.
  ///
  /// In zh, this message translates to:
  /// **'扣减金额：'**
  String get labelDeductionAmountColon;

  /// No description provided for @suffixPerHour.
  ///
  /// In zh, this message translates to:
  /// **'/时'**
  String get suffixPerHour;

  /// No description provided for @labelLeaveTypeDeductionAmount.
  ///
  /// In zh, this message translates to:
  /// **'{type} 扣减金额'**
  String labelLeaveTypeDeductionAmount(Object type);

  /// No description provided for @formulaLeaveDeduction.
  ///
  /// In zh, this message translates to:
  /// **'{amount}/时 × {hours} 小时 = {total}'**
  String formulaLeaveDeduction(Object amount, Object hours, Object total);

  /// No description provided for @formulaLeaveDeductionPercent.
  ///
  /// In zh, this message translates to:
  /// **'{mult}% × {salary} × {hours} 小时 = {total}'**
  String formulaLeaveDeductionPercent(
    Object mult,
    Object salary,
    Object hours,
    Object total,
  );

  /// No description provided for @labelWorkDuration.
  ///
  /// In zh, this message translates to:
  /// **'工作时长'**
  String get labelWorkDuration;

  /// No description provided for @labelRequiredHours.
  ///
  /// In zh, this message translates to:
  /// **'应上班时数'**
  String get labelRequiredHours;

  /// No description provided for @hintRequiredHoursSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'※ 请输入扣除休息后的「实际工时」（通常为 8.0）'**
  String get hintRequiredHoursSubtitle;

  /// No description provided for @labelOvertimeFee.
  ///
  /// In zh, this message translates to:
  /// **'加班费'**
  String get labelOvertimeFee;

  /// No description provided for @hintInputAmount.
  ///
  /// In zh, this message translates to:
  /// **'请输入金额'**
  String get hintInputAmount;

  /// No description provided for @msgAutoCalcFailed.
  ///
  /// In zh, this message translates to:
  /// **'自动计算失败：{error}'**
  String msgAutoCalcFailed(Object error);

  /// No description provided for @msgComprehensiveHours.
  ///
  /// In zh, this message translates to:
  /// **'全记录{hours}'**
  String msgComprehensiveHours(Object hours);

  /// No description provided for @suffixHours.
  ///
  /// In zh, this message translates to:
  /// **'小时'**
  String get suffixHours;

  /// No description provided for @formatDateMW.
  ///
  /// In zh, this message translates to:
  /// **'{month} {weekday}'**
  String formatDateMW(Object month, Object weekday);

  /// No description provided for @formatDateMDW.
  ///
  /// In zh, this message translates to:
  /// **'{month}月{day}日 {weekday}'**
  String formatDateMDW(Object month, Object day, Object weekday);

  /// No description provided for @workSystemFullTitle0.
  ///
  /// In zh, this message translates to:
  /// **'快速记加班 ｜ 月薪族首选'**
  String get workSystemFullTitle0;

  /// No description provided for @workSystemFullTitle1.
  ///
  /// In zh, this message translates to:
  /// **'时薪或日薪 ｜ 兼职打工专用'**
  String get workSystemFullTitle1;

  /// No description provided for @workSystemFullTitle2.
  ///
  /// In zh, this message translates to:
  /// **'全记录模式 ｜ 完整工时对账'**
  String get workSystemFullTitle2;

  /// No description provided for @workSystemDescription0Tw.
  ///
  /// In zh, this message translates to:
  /// **'平时免记录，只记加班时数。自动换算 1.34 / 1.67 倍加班费。'**
  String get workSystemDescription0Tw;

  /// No description provided for @workSystemDescription1Tw.
  ///
  /// In zh, this message translates to:
  /// **'支持时薪或日薪，记录工时后自动计算薪资与加班费。'**
  String get workSystemDescription1Tw;

  /// No description provided for @workSystemDescription2Tw.
  ///
  /// In zh, this message translates to:
  /// **'精算工时与薪资。记录总工时或上下班时间，自动判定国定假日并计算加班。'**
  String get workSystemDescription2Tw;

  /// No description provided for @workSystemDescription3Tw.
  ///
  /// In zh, this message translates to:
  /// **'适合每月有固定总工时的制度。月底自动加总，精算超出月度规定时数的加班费。'**
  String get workSystemDescription3Tw;

  /// No description provided for @workSystemDescription0Jp.
  ///
  /// In zh, this message translates to:
  /// **'仅直接输入加班时间。无需每日打卡即可计算加班费。'**
  String get workSystemDescription0Jp;

  /// No description provided for @workSystemDescription1Jp.
  ///
  /// In zh, this message translates to:
  /// **'支持时薪或日薪。输入工作时间，自动计算深夜津贴和加班费。'**
  String get workSystemDescription1Jp;

  /// No description provided for @workSystemDescription2Jp.
  ///
  /// In zh, this message translates to:
  /// **'记录每日工作时间。自动按日汇总超过 8 小时/天或 40 小时/周的加班费。'**
  String get workSystemDescription2Jp;

  /// No description provided for @workSystemDescription3Jp.
  ///
  /// In zh, this message translates to:
  /// **'不计算每日加班，仅在月末汇总超过法定月上限（如 171.4 小时）的部分。'**
  String get workSystemDescription3Jp;

  /// No description provided for @workSystemDescription0Ko.
  ///
  /// In zh, this message translates to:
  /// **'仅输入加班时间，自动计算 1.5 倍延长/假日加班费。'**
  String get workSystemDescription0Ko;

  /// No description provided for @workSystemDescription1Ko.
  ///
  /// In zh, this message translates to:
  /// **'支持时薪或日薪。输入工时，自动计算夜间津贴和加班费。'**
  String get workSystemDescription1Ko;

  /// No description provided for @workSystemDescription2Ko.
  ///
  /// In zh, this message translates to:
  /// **'记录每日工时，自动按日汇总超过 8 小时的加班费及夜间加给。'**
  String get workSystemDescription2Ko;

  /// No description provided for @workSystemDescription3Ko.
  ///
  /// In zh, this message translates to:
  /// **'不计算每日加班，仅在月末汇总超过月度规定工时的部分。'**
  String get workSystemDescription3Ko;

  /// No description provided for @workSystemDescription0Th.
  ///
  /// In zh, this message translates to:
  /// **'只记录加班时数，按泰国劳动法自动计算倍率。'**
  String get workSystemDescription0Th;

  /// No description provided for @workSystemDescription1Th.
  ///
  /// In zh, this message translates to:
  /// **'支持时薪或日薪，记录工时后计算薪资与加班费。'**
  String get workSystemDescription1Th;

  /// No description provided for @workSystemDescription2Th.
  ///
  /// In zh, this message translates to:
  /// **'记录全部工时，按普通工作日/每周休息日/法定假日分别计算加班。'**
  String get workSystemDescription2Th;

  /// No description provided for @workSystemDescription0Contract.
  ///
  /// In zh, this message translates to:
  /// **'{area}记加班：仅输入加班时间，按合约费率自动计算加班费。'**
  String workSystemDescription0Contract(Object area);

  /// No description provided for @workSystemDescription1Contract.
  ///
  /// In zh, this message translates to:
  /// **'{area}时薪或日薪：记录工时后按合约费率自动计算薪资与加班费。'**
  String workSystemDescription1Contract(Object area);

  /// No description provided for @workSystemDescription2Contract.
  ///
  /// In zh, this message translates to:
  /// **'{area}综合工时：精算工时与薪资，按日类型与合约费率计算加班费。'**
  String workSystemDescription2Contract(Object area);

  /// No description provided for @contractRateSectionTitle.
  ///
  /// In zh, this message translates to:
  /// **'加班费率'**
  String get contractRateSectionTitle;

  /// No description provided for @contractRateSectionHint.
  ///
  /// In zh, this message translates to:
  /// **'按雇佣合约设置加班费率（倍数），可设为 0。{area}无法定加班公式。'**
  String contractRateSectionHint(Object area);

  /// No description provided for @contractRateMultiplierUnit.
  ///
  /// In zh, this message translates to:
  /// **'倍'**
  String get contractRateMultiplierUnit;

  /// No description provided for @contractRateInputHint.
  ///
  /// In zh, this message translates to:
  /// **'例如 1.5'**
  String get contractRateInputHint;

  /// No description provided for @contractRateWeekday.
  ///
  /// In zh, this message translates to:
  /// **'平日加班费率'**
  String get contractRateWeekday;

  /// No description provided for @contractRateRestDay.
  ///
  /// In zh, this message translates to:
  /// **'休息日加班费率'**
  String get contractRateRestDay;

  /// No description provided for @contractRateHoliday.
  ///
  /// In zh, this message translates to:
  /// **'法定假日加班费率'**
  String get contractRateHoliday;

  /// No description provided for @contractNightPremiumEnable.
  ///
  /// In zh, this message translates to:
  /// **'深夜加给'**
  String get contractNightPremiumEnable;

  /// No description provided for @contractRateNight.
  ///
  /// In zh, this message translates to:
  /// **'深夜加给倍率'**
  String get contractRateNight;

  /// No description provided for @contractNightWindowTitle.
  ///
  /// In zh, this message translates to:
  /// **'深夜时段'**
  String get contractNightWindowTitle;

  /// No description provided for @contractNightWindowHint.
  ///
  /// In zh, this message translates to:
  /// **'此时段内的工时，会在原有工资外另计深夜加给。开始时间晚于结束时间表示跨日（例如 22:00–05:00）。'**
  String get contractNightWindowHint;

  /// No description provided for @contractNightStart.
  ///
  /// In zh, this message translates to:
  /// **'开始时间'**
  String get contractNightStart;

  /// No description provided for @contractNightEnd.
  ///
  /// In zh, this message translates to:
  /// **'结束时间'**
  String get contractNightEnd;

  /// No description provided for @contractLateNightFieldLabel.
  ///
  /// In zh, this message translates to:
  /// **'深夜工时'**
  String get contractLateNightFieldLabel;

  /// No description provided for @contractDayTypeWeekday.
  ///
  /// In zh, this message translates to:
  /// **'平日'**
  String get contractDayTypeWeekday;

  /// No description provided for @contractDayTypeRestDay.
  ///
  /// In zh, this message translates to:
  /// **'休息日'**
  String get contractDayTypeRestDay;

  /// No description provided for @contractDayTypeHoliday.
  ///
  /// In zh, this message translates to:
  /// **'法定假日'**
  String get contractDayTypeHoliday;

  /// No description provided for @contractOvertimeLabelWeekday.
  ///
  /// In zh, this message translates to:
  /// **'平日加班'**
  String get contractOvertimeLabelWeekday;

  /// No description provided for @contractOvertimeLabelRestDay.
  ///
  /// In zh, this message translates to:
  /// **'休息日加班'**
  String get contractOvertimeLabelRestDay;

  /// No description provided for @contractOvertimeLabelHoliday.
  ///
  /// In zh, this message translates to:
  /// **'法定假日加班'**
  String get contractOvertimeLabelHoliday;

  /// No description provided for @contractOvertimeLabelNight.
  ///
  /// In zh, this message translates to:
  /// **'深夜加给'**
  String get contractOvertimeLabelNight;

  /// No description provided for @contractHourlyRuleWeekday.
  ///
  /// In zh, this message translates to:
  /// **'平日：应上班内正常薪资；超出部分 × 时薪 × 平日费率'**
  String get contractHourlyRuleWeekday;

  /// No description provided for @contractHourlyRuleRestDay.
  ///
  /// In zh, this message translates to:
  /// **'休息日：全部工时 × 时薪 × 休息日费率'**
  String get contractHourlyRuleRestDay;

  /// No description provided for @contractHourlyRuleHoliday.
  ///
  /// In zh, this message translates to:
  /// **'法定假日：全部工时 × 时薪 × 法定假日费率'**
  String get contractHourlyRuleHoliday;

  /// No description provided for @contractMonthlyRuleWeekday.
  ///
  /// In zh, this message translates to:
  /// **'平日：应上班内已含月薪；超出部分 × 时薪 × 平日费率'**
  String get contractMonthlyRuleWeekday;

  /// No description provided for @contractMonthlyRuleRestDay.
  ///
  /// In zh, this message translates to:
  /// **'休息日：全部工时 × 时薪 × 休息日费率'**
  String get contractMonthlyRuleRestDay;

  /// No description provided for @contractMonthlyRuleHoliday.
  ///
  /// In zh, this message translates to:
  /// **'法定假日：全部工时 × 时薪 × 法定假日费率'**
  String get contractMonthlyRuleHoliday;

  /// No description provided for @contractNightRule.
  ///
  /// In zh, this message translates to:
  /// **'深夜加给＝深夜时数 × 时薪 × 倍率，只计额外加给。例如倍率 0.5，即每小时多付半倍工资。'**
  String get contractNightRule;

  /// No description provided for @contractRateNightHint.
  ///
  /// In zh, this message translates to:
  /// **'例如 0.5（另加半倍）'**
  String get contractRateNightHint;

  /// No description provided for @contractHourlyAutoCalcHint.
  ///
  /// In zh, this message translates to:
  /// **'月薪 {monthly} ÷ {divisor} = 时薪 {hourly}'**
  String contractHourlyAutoCalcHint(
    Object monthly,
    Object divisor,
    Object hourly,
  );

  /// No description provided for @workSystemFullTitle3.
  ///
  /// In zh, this message translates to:
  /// **'月度加班计算 ｜ 月结对账首选'**
  String get workSystemFullTitle3;

  /// No description provided for @labelMonthlyStandardHours.
  ///
  /// In zh, this message translates to:
  /// **'月度规定工时'**
  String get labelMonthlyStandardHours;

  /// No description provided for @hintMonthlyStandardHours.
  ///
  /// In zh, this message translates to:
  /// **'当月累积工时超过此值后，超出部分按加班计算'**
  String get hintMonthlyStandardHours;

  /// No description provided for @hintMonthlyStandardHoursAuto.
  ///
  /// In zh, this message translates to:
  /// **'默认：{workDays} 个工作日 × 8 小时（已排除周末与法定假日）'**
  String hintMonthlyStandardHoursAuto(int workDays);

  /// No description provided for @hintMonthlyStandardHoursGrid.
  ///
  /// In zh, this message translates to:
  /// **'点击月份可设置该月总规定工时。未单独设置的月份将按工作日（排除周末与法定假日）× 8 小时自动计算。'**
  String get hintMonthlyStandardHoursGrid;

  /// No description provided for @onboardingSelectTitle.
  ///
  /// In zh, this message translates to:
  /// **'请选择您的计薪方式'**
  String get onboardingSelectTitle;

  /// No description provided for @onboardingSkipSetup.
  ///
  /// In zh, this message translates to:
  /// **'稍后再设定'**
  String get onboardingSkipSetup;

  /// No description provided for @onboardingOptionTitle0.
  ///
  /// In zh, this message translates to:
  /// **'月薪制（固定工时）'**
  String get onboardingOptionTitle0;

  /// No description provided for @onboardingOptionDesc0.
  ///
  /// In zh, this message translates to:
  /// **'每天固定上班 8 小时，周休二日'**
  String get onboardingOptionDesc0;

  /// No description provided for @onboardingOptionTitle1.
  ///
  /// In zh, this message translates to:
  /// **'月薪制（排班 / 变体工时）'**
  String get onboardingOptionTitle1;

  /// No description provided for @onboardingOptionDesc1.
  ///
  /// In zh, this message translates to:
  /// **'班表不固定，单日正常工时可能超过 8 小时'**
  String get onboardingOptionDesc1;

  /// No description provided for @onboardingOptionTitle2.
  ///
  /// In zh, this message translates to:
  /// **'时薪或日薪'**
  String get onboardingOptionTitle2;

  /// No description provided for @onboardingOptionDesc2.
  ///
  /// In zh, this message translates to:
  /// **'按小时或按天计薪，想算收入总额'**
  String get onboardingOptionDesc2;

  /// No description provided for @onboardingOptionTitle3.
  ///
  /// In zh, this message translates to:
  /// **'月次精算（弹性工时）'**
  String get onboardingOptionTitle3;

  /// No description provided for @onboardingOptionDesc3.
  ///
  /// In zh, this message translates to:
  /// **'不计算每日加班，月末汇总超过法定月上限的部分'**
  String get onboardingOptionDesc3;

  /// No description provided for @onboarding2Title.
  ///
  /// In zh, this message translates to:
  /// **'想记录什么？'**
  String get onboarding2Title;

  /// No description provided for @onboarding2OptionTitle0.
  ///
  /// In zh, this message translates to:
  /// **'我只想记录「加班时数」'**
  String get onboarding2OptionTitle0;

  /// No description provided for @onboarding2OptionDesc0.
  ///
  /// In zh, this message translates to:
  /// **'适合不需打卡，只想快速计算额外加班费的您。'**
  String get onboarding2OptionDesc0;

  /// No description provided for @onboarding2OptionTitle1.
  ///
  /// In zh, this message translates to:
  /// **'我想要记录「上下班时间」'**
  String get onboarding2OptionTitle1;

  /// No description provided for @onboarding2OptionDesc1.
  ///
  /// In zh, this message translates to:
  /// **'自动计算总工时与加班。适合需要对账打卡钟的您。'**
  String get onboarding2OptionDesc1;

  /// No description provided for @onboarding2OptionTitle2.
  ///
  /// In zh, this message translates to:
  /// **'我想要记录「每天总工时」'**
  String get onboarding2OptionTitle2;

  /// No description provided for @onboarding2OptionDesc2.
  ///
  /// In zh, this message translates to:
  /// **'直接填写今天做了多久。适合排班制或想快速记录的您。'**
  String get onboarding2OptionDesc2;

  /// No description provided for @labelFormulaShort.
  ///
  /// In zh, this message translates to:
  /// **'公式：'**
  String get labelFormulaShort;

  /// No description provided for @labelDescriptionShort.
  ///
  /// In zh, this message translates to:
  /// **'一句话说明：'**
  String get labelDescriptionShort;

  /// No description provided for @msgSaveSuccessShort.
  ///
  /// In zh, this message translates to:
  /// **'储存成功'**
  String get msgSaveSuccessShort;

  /// No description provided for @labelFixedAmount.
  ///
  /// In zh, this message translates to:
  /// **'固定金额'**
  String get labelFixedAmount;

  /// No description provided for @labelPercentOfHourly.
  ///
  /// In zh, this message translates to:
  /// **'依时薪百分比'**
  String get labelPercentOfHourly;

  /// No description provided for @labelSelectDeductionMode.
  ///
  /// In zh, this message translates to:
  /// **'选择扣薪设置方式'**
  String get labelSelectDeductionMode;

  /// No description provided for @hintDeductionFormula.
  ///
  /// In zh, this message translates to:
  /// **'说明：百分比 × 时薪 = 每小时扣款金额'**
  String get hintDeductionFormula;

  /// No description provided for @hintDeductionPerHour.
  ///
  /// In zh, this message translates to:
  /// **'提示：此处显示的是每小时扣薪金额，实际扣薪会依照请假时长自动计算总金额。'**
  String get hintDeductionPerHour;

  /// No description provided for @labelCustomLeaveTypes.
  ///
  /// In zh, this message translates to:
  /// **'自建假别'**
  String get labelCustomLeaveTypes;

  /// No description provided for @btnAddCustomLeaveType.
  ///
  /// In zh, this message translates to:
  /// **'新增假别'**
  String get btnAddCustomLeaveType;

  /// No description provided for @dialogAddCustomLeaveTypeTitle.
  ///
  /// In zh, this message translates to:
  /// **'新增假别'**
  String get dialogAddCustomLeaveTypeTitle;

  /// No description provided for @labelLeaveTypeName.
  ///
  /// In zh, this message translates to:
  /// **'假别名称'**
  String get labelLeaveTypeName;

  /// No description provided for @labelCustomLeavePaid.
  ///
  /// In zh, this message translates to:
  /// **'有薪假（不扣薪）'**
  String get labelCustomLeavePaid;

  /// No description provided for @labelPaidLeaveShort.
  ///
  /// In zh, this message translates to:
  /// **'有薪'**
  String get labelPaidLeaveShort;

  /// No description provided for @labelUnpaidLeaveShort.
  ///
  /// In zh, this message translates to:
  /// **'无薪'**
  String get labelUnpaidLeaveShort;

  /// No description provided for @hintCustomLeaveTypesEmpty.
  ///
  /// In zh, this message translates to:
  /// **'可新增公司自有假别，例如婚假、丧假、生理假。'**
  String get hintCustomLeaveTypesEmpty;

  /// No description provided for @dialogDeleteCustomLeaveType.
  ///
  /// In zh, this message translates to:
  /// **'确定删除假别「{name}」？已有请假记录会保留，但之后无法再选此假别。'**
  String dialogDeleteCustomLeaveType(String name);

  /// No description provided for @msgCustomLeaveTypeAdded.
  ///
  /// In zh, this message translates to:
  /// **'已新增假别'**
  String get msgCustomLeaveTypeAdded;

  /// No description provided for @msgCustomLeaveTypeDeleted.
  ///
  /// In zh, this message translates to:
  /// **'已删除假别'**
  String get msgCustomLeaveTypeDeleted;

  /// No description provided for @msgCustomLeaveTypeNameEmpty.
  ///
  /// In zh, this message translates to:
  /// **'请输入假别名称'**
  String get msgCustomLeaveTypeNameEmpty;

  /// No description provided for @msgCustomLeaveTypeDuplicate.
  ///
  /// In zh, this message translates to:
  /// **'已有相同名称的假别'**
  String get msgCustomLeaveTypeDuplicate;

  /// No description provided for @labelDate.
  ///
  /// In zh, this message translates to:
  /// **'日期'**
  String get labelDate;

  /// No description provided for @autoPrefillLastRecordToast.
  ///
  /// In zh, this message translates to:
  /// **'已自动带入上一条工时记录，可在设置中关闭'**
  String get autoPrefillLastRecordToast;

  /// No description provided for @btnAutofillLastRecord.
  ///
  /// In zh, this message translates to:
  /// **'复制'**
  String get btnAutofillLastRecord;

  /// No description provided for @copyLastRecordSuccessToast.
  ///
  /// In zh, this message translates to:
  /// **'已带入上一条工时记录'**
  String get copyLastRecordSuccessToast;

  /// No description provided for @copyLastRecordNotFoundToast.
  ///
  /// In zh, this message translates to:
  /// **'尚无可复制的记录'**
  String get copyLastRecordNotFoundToast;

  /// No description provided for @btnClearPrefill.
  ///
  /// In zh, this message translates to:
  /// **'清空'**
  String get btnClearPrefill;

  /// No description provided for @dialogAutoPrefillLastRecord.
  ///
  /// In zh, this message translates to:
  /// **'自动带入上一条记录'**
  String get dialogAutoPrefillLastRecord;

  /// No description provided for @dialogSubtitleAutoPrefillLastRecord.
  ///
  /// In zh, this message translates to:
  /// **'新增工时时，自动带入最近一条工时记录（限 14 天内）。'**
  String get dialogSubtitleAutoPrefillLastRecord;

  /// No description provided for @dialogSubtitleOvertimeByEndTime.
  ///
  /// In zh, this message translates to:
  /// **'下班时间 {time}，超过该时刻的部分计为加班'**
  String dialogSubtitleOvertimeByEndTime(String time);

  /// No description provided for @labelExportFields.
  ///
  /// In zh, this message translates to:
  /// **'导出字段'**
  String get labelExportFields;

  /// No description provided for @exportSelectedFieldCount.
  ///
  /// In zh, this message translates to:
  /// **'已选 {count} 个字段'**
  String exportSelectedFieldCount(Object count);

  /// No description provided for @displayMonthlySalary.
  ///
  /// In zh, this message translates to:
  /// **'月薪：{symbol}{value}'**
  String displayMonthlySalary(Object symbol, Object value);

  /// No description provided for @hintCustomHours.
  ///
  /// In zh, this message translates to:
  /// **'自定义时数'**
  String get hintCustomHours;

  /// No description provided for @errorRequiredHoursPositive.
  ///
  /// In zh, this message translates to:
  /// **'请输入正数'**
  String get errorRequiredHoursPositive;

  /// No description provided for @labelNoWorkRecords.
  ///
  /// In zh, this message translates to:
  /// **'暂无工作'**
  String get labelNoWorkRecords;

  /// No description provided for @displayOvertimeFee.
  ///
  /// In zh, this message translates to:
  /// **'加班费：{amount}'**
  String displayOvertimeFee(Object amount);

  /// No description provided for @displayHourlySalary.
  ///
  /// In zh, this message translates to:
  /// **'时薪：{symbol}{value}/h'**
  String displayHourlySalary(Object symbol, Object value);

  /// No description provided for @labelStandardHours.
  ///
  /// In zh, this message translates to:
  /// **'规定工时'**
  String get labelStandardHours;

  /// No description provided for @labelActualHours.
  ///
  /// In zh, this message translates to:
  /// **'实际工时'**
  String get labelActualHours;

  /// No description provided for @labelMonthlyQuotaExcess.
  ///
  /// In zh, this message translates to:
  /// **'超出规定'**
  String get labelMonthlyQuotaExcess;

  /// No description provided for @hintThresholdQuotaExcess.
  ///
  /// In zh, this message translates to:
  /// **'实际工时减去月规定工时后的超出部分。'**
  String get hintThresholdQuotaExcess;

  /// No description provided for @labelThresholdPremiumBreakdown.
  ///
  /// In zh, this message translates to:
  /// **'加给明细'**
  String get labelThresholdPremiumBreakdown;

  /// No description provided for @hintThresholdPremiumNote.
  ///
  /// In zh, this message translates to:
  /// **'假日、深夜等加给与上方「超出规定」分开计算，同一时段不重复计。'**
  String get hintThresholdPremiumNote;

  /// No description provided for @labelNoThresholdPremiumData.
  ///
  /// In zh, this message translates to:
  /// **'本周期无加给明细'**
  String get labelNoThresholdPremiumData;

  /// No description provided for @labelSalaryBreakdownTitle.
  ///
  /// In zh, this message translates to:
  /// **'月薪构成'**
  String get labelSalaryBreakdownTitle;

  /// No description provided for @hintSalaryBreakdown.
  ///
  /// In zh, this message translates to:
  /// **'请按工资单或劳动合同填写'**
  String get hintSalaryBreakdown;

  /// No description provided for @hintHourlySalaryUsage.
  ///
  /// In zh, this message translates to:
  /// **'用于计算加成工资，可手动修改。'**
  String get hintHourlySalaryUsage;

  /// No description provided for @labelColumnItem.
  ///
  /// In zh, this message translates to:
  /// **'项目'**
  String get labelColumnItem;

  /// No description provided for @labelColumnHours.
  ///
  /// In zh, this message translates to:
  /// **'时间'**
  String get labelColumnHours;

  /// No description provided for @labelColumnAmount.
  ///
  /// In zh, this message translates to:
  /// **'金额'**
  String get labelColumnAmount;

  /// No description provided for @dialogRatingTitle.
  ///
  /// In zh, this message translates to:
  /// **'喜欢 EasySalary 吗？'**
  String get dialogRatingTitle;

  /// No description provided for @dialogRatingMessage.
  ///
  /// In zh, this message translates to:
  /// **'您的反馈能帮助我们做得更好。'**
  String get dialogRatingMessage;

  /// No description provided for @btnRatingLater.
  ///
  /// In zh, this message translates to:
  /// **'稍后再说'**
  String get btnRatingLater;

  /// No description provided for @btnRatingRate.
  ///
  /// In zh, this message translates to:
  /// **'👍 很好用'**
  String get btnRatingRate;

  /// No description provided for @btnRatingFeedback.
  ///
  /// In zh, this message translates to:
  /// **'💬 意见反馈'**
  String get btnRatingFeedback;

  /// No description provided for @weeklyHolidayAllowanceName.
  ///
  /// In zh, this message translates to:
  /// **'周休津贴'**
  String get weeklyHolidayAllowanceName;

  /// No description provided for @weeklyHolidayAllowanceDetailTitle.
  ///
  /// In zh, this message translates to:
  /// **'{name} ({jobName})'**
  String weeklyHolidayAllowanceDetailTitle(Object name, Object jobName);

  /// No description provided for @labelCalculationMethod.
  ///
  /// In zh, this message translates to:
  /// **'计算方法'**
  String get labelCalculationMethod;

  /// No description provided for @labelWeeklyBreakdown.
  ///
  /// In zh, this message translates to:
  /// **'按周明细'**
  String get labelWeeklyBreakdown;

  /// No description provided for @labelWeekPeriod.
  ///
  /// In zh, this message translates to:
  /// **'周次'**
  String get labelWeekPeriod;

  /// No description provided for @labelAttendanceDays.
  ///
  /// In zh, this message translates to:
  /// **'出勤天数'**
  String get labelAttendanceDays;

  /// No description provided for @labelEligibleWeekCount.
  ///
  /// In zh, this message translates to:
  /// **'符合周数'**
  String get labelEligibleWeekCount;

  /// No description provided for @suffixWeekUnit.
  ///
  /// In zh, this message translates to:
  /// **'周'**
  String get suffixWeekUnit;

  /// No description provided for @labelTotalAmount.
  ///
  /// In zh, this message translates to:
  /// **'合计'**
  String get labelTotalAmount;

  /// No description provided for @weeklyHolidayAllowanceFormulaLine.
  ///
  /// In zh, this message translates to:
  /// **'{name} = (每周 {hours}小时 ÷ {days}日) × {hourlyWage}\n= {dailyHours}小时 × {hourlyWage} = {weeklyAmount}'**
  String weeklyHolidayAllowanceFormulaLine(
    Object name,
    Object hours,
    Object days,
    Object hourlyWage,
    Object dailyHours,
    Object weeklyAmount,
  );

  /// No description provided for @weeklyHolidayAllowanceAttendanceDays.
  ///
  /// In zh, this message translates to:
  /// **'{actual}/{required}日'**
  String weeklyHolidayAllowanceAttendanceDays(Object actual, Object required);

  /// No description provided for @weeklyHolidayAllowanceWorkDaysLabel.
  ///
  /// In zh, this message translates to:
  /// **'周所定工作日'**
  String get weeklyHolidayAllowanceWorkDaysLabel;

  /// No description provided for @weeklyHolidayAllowanceHoursLabel.
  ///
  /// In zh, this message translates to:
  /// **'周所定工时'**
  String get weeklyHolidayAllowanceHoursLabel;

  /// No description provided for @suffixWorkDayUnit.
  ///
  /// In zh, this message translates to:
  /// **'日'**
  String get suffixWorkDayUnit;

  /// No description provided for @workSystemDescription0Id.
  ///
  /// In zh, this message translates to:
  /// **'只记录加班时数，按印尼劳动法（PP 35/2021）阶梯倍率计算。'**
  String get workSystemDescription0Id;

  /// No description provided for @workSystemDescription1Id.
  ///
  /// In zh, this message translates to:
  /// **'支持时薪或日薪，记录工时后按平日 1.5/2.0、休息日/假日 2/3/4 阶梯计算。'**
  String get workSystemDescription1Id;

  /// No description provided for @workSystemDescription2Id.
  ///
  /// In zh, this message translates to:
  /// **'记录全部工时，按普通工作日/每周休息日/法定假日分别用应工时阶梯计算加班。'**
  String get workSystemDescription2Id;

  /// No description provided for @workSystemDescription0Sg.
  ///
  /// In zh, this message translates to:
  /// **'只记录加班时数，按新加坡雇佣法令（MOM）休息日日薪台阶与 1.5 倍加班计算。'**
  String get workSystemDescription0Sg;

  /// No description provided for @workSystemDescription1Sg.
  ///
  /// In zh, this message translates to:
  /// **'支持时薪或日薪：平日超出应工时 1.5×；休息日按日薪台阶；公共假日=工时×时薪+额外 1 日薪+超出加班。'**
  String get workSystemDescription1Sg;

  /// No description provided for @workSystemDescription2Sg.
  ///
  /// In zh, this message translates to:
  /// **'记录全部工时，按工作日/休息日/公共假日与应工时分别计算加班加给。'**
  String get workSystemDescription2Sg;

  /// No description provided for @workSystemDescription0Us.
  ///
  /// In zh, this message translates to:
  /// **'只记录加班时数，按美国联邦 FLSA 或加州规则计算（非豁免）。'**
  String get workSystemDescription0Us;

  /// No description provided for @workSystemDescription1Us.
  ///
  /// In zh, this message translates to:
  /// **'支持时薪或日薪，按联邦每周 40 小时或加州每日/第7天/每周规则计算加班。'**
  String get workSystemDescription1Us;

  /// No description provided for @workSystemDescription2Us.
  ///
  /// In zh, this message translates to:
  /// **'记录全部工时，按所选美国加班规则（联邦或加州）计算。'**
  String get workSystemDescription2Us;

  /// No description provided for @aiAssistantTitle.
  ///
  /// In zh, this message translates to:
  /// **'AI 助手'**
  String get aiAssistantTitle;

  /// No description provided for @aiAssistantGreetingOt.
  ///
  /// In zh, this message translates to:
  /// **'你好，我是薪水算算助手。\n试试：「今天加班 2 小时」「这个月加班多久了」「休息日加班怎么算」'**
  String get aiAssistantGreetingOt;

  /// No description provided for @aiAssistantGreetingFull.
  ///
  /// In zh, this message translates to:
  /// **'你好，我是薪水算算助手。\n试试：「今天上了 11 小时」「这个月加班多久了」「休息日加班怎么算」'**
  String get aiAssistantGreetingFull;

  /// No description provided for @aiAssistantGreetingHourly.
  ///
  /// In zh, this message translates to:
  /// **'你好，我是薪水算算助手。\n试试：「今天做了 6 小时」「这个月总共多少钱」「休息日加班怎么算」'**
  String get aiAssistantGreetingHourly;

  /// No description provided for @aiModeText.
  ///
  /// In zh, this message translates to:
  /// **'文字'**
  String get aiModeText;

  /// No description provided for @aiModeVoice.
  ///
  /// In zh, this message translates to:
  /// **'语音'**
  String get aiModeVoice;

  /// No description provided for @aiInputHintOt.
  ///
  /// In zh, this message translates to:
  /// **'记加班、查本月、问规则…'**
  String get aiInputHintOt;

  /// No description provided for @aiInputHintFull.
  ///
  /// In zh, this message translates to:
  /// **'记工时、查加班、问规则…'**
  String get aiInputHintFull;

  /// No description provided for @aiInputHintHourly.
  ///
  /// In zh, this message translates to:
  /// **'记工时、查收入、问规则…'**
  String get aiInputHintHourly;

  /// No description provided for @aiVoiceTapToSpeak.
  ///
  /// In zh, this message translates to:
  /// **'按住说话'**
  String get aiVoiceTapToSpeak;

  /// No description provided for @aiVoiceStop.
  ///
  /// In zh, this message translates to:
  /// **'松手发送'**
  String get aiVoiceStop;

  /// No description provided for @aiVoiceTranscribing.
  ///
  /// In zh, this message translates to:
  /// **'识别中…'**
  String get aiVoiceTranscribing;

  /// No description provided for @aiVoiceSending.
  ///
  /// In zh, this message translates to:
  /// **'发送中…'**
  String get aiVoiceSending;

  /// No description provided for @aiRequestFailed.
  ///
  /// In zh, this message translates to:
  /// **'请求失败：{error}'**
  String aiRequestFailed(Object error);

  /// No description provided for @aiEmptyReply.
  ///
  /// In zh, this message translates to:
  /// **'我没能生成文字回复，请换种说法再试一次。'**
  String get aiEmptyReply;

  /// No description provided for @aiProcessedOk.
  ///
  /// In zh, this message translates to:
  /// **'已处理完成。'**
  String get aiProcessedOk;

  /// No description provided for @aiSpeechUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'需要麦克风权限才能语音输入。请在系统设置中开启，或改用文字。'**
  String get aiSpeechUnavailable;

  /// No description provided for @aiVoiceEmpty.
  ///
  /// In zh, this message translates to:
  /// **'没听清，请再说一次，或改用文字。'**
  String get aiVoiceEmpty;

  /// No description provided for @aiInputTooLong.
  ///
  /// In zh, this message translates to:
  /// **'内容过长（最多 {max} 字）。'**
  String aiInputTooLong(int max);

  /// No description provided for @aiErrorAppCheck.
  ///
  /// In zh, this message translates to:
  /// **'App Check 校验失败。请确认已在 Firebase Console 登记当前设备的 debug token。'**
  String get aiErrorAppCheck;

  /// No description provided for @aiErrorTimeout.
  ///
  /// In zh, this message translates to:
  /// **'AI 请求超时，请检查网络后重试。'**
  String get aiErrorTimeout;

  /// No description provided for @aiErrorRateLimit.
  ///
  /// In zh, this message translates to:
  /// **'App Check 请求过于频繁，请等待 5–10 分钟后再试。'**
  String get aiErrorRateLimit;

  /// No description provided for @aiErrorFirebaseTimeout.
  ///
  /// In zh, this message translates to:
  /// **'Firebase 初始化超时，请确认网络与 App Check 配置后重试。'**
  String get aiErrorFirebaseTimeout;

  /// No description provided for @aiErrorDailyLimit.
  ///
  /// In zh, this message translates to:
  /// **'今日 AI 次数已用完（{limit} 次）。明天再试，或用手动记工。'**
  String aiErrorDailyLimit(int limit);

  /// No description provided for @aiChatHistory.
  ///
  /// In zh, this message translates to:
  /// **'对话记录'**
  String get aiChatHistory;

  /// No description provided for @aiChatNew.
  ///
  /// In zh, this message translates to:
  /// **'新对话'**
  String get aiChatNew;

  /// No description provided for @aiChatEmpty.
  ///
  /// In zh, this message translates to:
  /// **'还没有对话。\n点「新对话」开始。'**
  String get aiChatEmpty;

  /// No description provided for @aiChatUntitled.
  ///
  /// In zh, this message translates to:
  /// **'未命名对话'**
  String get aiChatUntitled;

  /// No description provided for @aiChatDeleteTitle.
  ///
  /// In zh, this message translates to:
  /// **'删除对话？'**
  String get aiChatDeleteTitle;

  /// No description provided for @aiChatDeleteContent.
  ///
  /// In zh, this message translates to:
  /// **'将从本机删除该对话。'**
  String get aiChatDeleteContent;

  /// No description provided for @aiChatMessageCount.
  ///
  /// In zh, this message translates to:
  /// **'{count} 条消息'**
  String aiChatMessageCount(int count);

  /// No description provided for @schedulePageTitle.
  ///
  /// In zh, this message translates to:
  /// **'排班'**
  String get schedulePageTitle;

  /// No description provided for @scheduleManagementTitle.
  ///
  /// In zh, this message translates to:
  /// **'排班管理'**
  String get scheduleManagementTitle;

  /// No description provided for @workPatternFixed.
  ///
  /// In zh, this message translates to:
  /// **'固定班'**
  String get workPatternFixed;

  /// No description provided for @workPatternRoster.
  ///
  /// In zh, this message translates to:
  /// **'排班'**
  String get workPatternRoster;

  /// No description provided for @scheduleShiftTypes.
  ///
  /// In zh, this message translates to:
  /// **'班别'**
  String get scheduleShiftTypes;

  /// No description provided for @scheduleNoRule.
  ///
  /// In zh, this message translates to:
  /// **'还没有排班。可以几天一轮，或按星期排。'**
  String get scheduleNoRule;

  /// No description provided for @scheduleSetCycle.
  ///
  /// In zh, this message translates to:
  /// **'几天一轮'**
  String get scheduleSetCycle;

  /// No description provided for @scheduleSetWeekdays.
  ///
  /// In zh, this message translates to:
  /// **'按星期排'**
  String get scheduleSetWeekdays;

  /// No description provided for @scheduleCycleSummary.
  ///
  /// In zh, this message translates to:
  /// **'做{work}休{rest}'**
  String scheduleCycleSummary(int work, int rest);

  /// No description provided for @scheduleWeekdaySummary.
  ///
  /// In zh, this message translates to:
  /// **'每周固定上班'**
  String get scheduleWeekdaySummary;

  /// No description provided for @schedulePlannedHoursValue.
  ///
  /// In zh, this message translates to:
  /// **'上班日 {hours} 小时'**
  String schedulePlannedHoursValue(String hours);

  /// No description provided for @scheduleStartDate.
  ///
  /// In zh, this message translates to:
  /// **'开始日期'**
  String get scheduleStartDate;

  /// No description provided for @scheduleWorkDays.
  ///
  /// In zh, this message translates to:
  /// **'上班几天'**
  String get scheduleWorkDays;

  /// No description provided for @scheduleRestDays.
  ///
  /// In zh, this message translates to:
  /// **'休息几天'**
  String get scheduleRestDays;

  /// No description provided for @schedulePlannedHours.
  ///
  /// In zh, this message translates to:
  /// **'应上班时数'**
  String get schedulePlannedHours;

  /// No description provided for @scheduleRestMark.
  ///
  /// In zh, this message translates to:
  /// **'休'**
  String get scheduleRestMark;

  /// No description provided for @scheduleHolidayMark.
  ///
  /// In zh, this message translates to:
  /// **'节'**
  String get scheduleHolidayMark;

  /// No description provided for @scheduleHolidayNote.
  ///
  /// In zh, this message translates to:
  /// **'法定节日，班不顺延'**
  String get scheduleHolidayNote;

  /// No description provided for @scheduleSkipHolidays.
  ///
  /// In zh, this message translates to:
  /// **'法定假日跳过'**
  String get scheduleSkipHolidays;

  /// No description provided for @scheduleSkipHolidaysHint.
  ///
  /// In zh, this message translates to:
  /// **'这天不排班，后面的班顺延'**
  String get scheduleSkipHolidaysHint;

  /// No description provided for @scheduleHolidaySkipNote.
  ///
  /// In zh, this message translates to:
  /// **'法定假日，这天不排，后面的班顺延'**
  String get scheduleHolidaySkipNote;

  /// No description provided for @scheduleEditDay.
  ///
  /// In zh, this message translates to:
  /// **'修改这一天'**
  String get scheduleEditDay;

  /// No description provided for @scheduleFollowRule.
  ///
  /// In zh, this message translates to:
  /// **'按排班规则'**
  String get scheduleFollowRule;

  /// No description provided for @scheduleMarkRest.
  ///
  /// In zh, this message translates to:
  /// **'这天休息'**
  String get scheduleMarkRest;

  /// No description provided for @scheduleClearDay.
  ///
  /// In zh, this message translates to:
  /// **'取消这天'**
  String get scheduleClearDay;

  /// No description provided for @scheduleThisDayEmpty.
  ///
  /// In zh, this message translates to:
  /// **'这天没有排班'**
  String get scheduleThisDayEmpty;

  /// No description provided for @scheduleThisDayRest.
  ///
  /// In zh, this message translates to:
  /// **'休息'**
  String get scheduleThisDayRest;

  /// No description provided for @scheduleSave.
  ///
  /// In zh, this message translates to:
  /// **'保存'**
  String get scheduleSave;

  /// No description provided for @schedulePickWeekday.
  ///
  /// In zh, this message translates to:
  /// **'请至少选一天'**
  String get schedulePickWeekday;

  /// No description provided for @scheduleCycleDay.
  ///
  /// In zh, this message translates to:
  /// **'第{day}天'**
  String scheduleCycleDay(int day);

  /// No description provided for @scheduleEndDate.
  ///
  /// In zh, this message translates to:
  /// **'结束日期'**
  String get scheduleEndDate;

  /// No description provided for @scheduleNoEnd.
  ///
  /// In zh, this message translates to:
  /// **'一直重复'**
  String get scheduleNoEnd;

  /// No description provided for @scheduleThisMonth.
  ///
  /// In zh, this message translates to:
  /// **'当月'**
  String get scheduleThisMonth;

  /// No description provided for @scheduleThisWeek.
  ///
  /// In zh, this message translates to:
  /// **'当前周'**
  String get scheduleThisWeek;

  /// No description provided for @scheduleDeleteSegment.
  ///
  /// In zh, this message translates to:
  /// **'删除这段排班'**
  String get scheduleDeleteSegment;

  /// No description provided for @scheduleAddShift.
  ///
  /// In zh, this message translates to:
  /// **'再加一班'**
  String get scheduleAddShift;

  /// No description provided for @scheduleRemoveShift.
  ///
  /// In zh, this message translates to:
  /// **'去掉这一班'**
  String get scheduleRemoveShift;

  /// No description provided for @scheduleSecondShift.
  ///
  /// In zh, this message translates to:
  /// **'第二班'**
  String get scheduleSecondShift;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'en',
    'id',
    'ja',
    'ko',
    'th',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.countryCode) {
          case 'HK':
            return AppLocalizationsZhHk();
          case 'TW':
            return AppLocalizationsZhTw();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'th':
      return AppLocalizationsTh();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
