// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'EasySalary Boss';

  @override
  String get tabHome => 'Home';

  @override
  String get tabClockIn => 'Clock In';

  @override
  String get tabMine => 'ME';

  @override
  String get btnAddOvertime => 'Overtime';

  @override
  String get btnAddRecord => 'Quick Log';

  @override
  String get btnAddHours => 'Hours';

  @override
  String get labelNetSalary => 'Take-home Pay';

  @override
  String get labelWorkHours => 'Work Hours';

  @override
  String get labelWorkIncome => 'Income';

  @override
  String get actionCalendar => 'Calendar';

  @override
  String get actionExport => 'Export';

  @override
  String get actionBackup => 'Backup Data';

  @override
  String get actionStatistics => 'Statistics';

  @override
  String get sectionTodayRecords => 'Today\'s Records';

  @override
  String get emptyTodayRecords => 'No records for today, tap to add.';

  @override
  String get emptyTodayRecordsTitle => 'No records for today.';

  @override
  String get emptyTodayRecordsHint => 'Tap to log your hours';

  @override
  String get dialogDeleteTitle => 'Confirm Delete';

  @override
  String get dialogDeleteContent =>
      'Are you sure you want to delete this record?';

  @override
  String get btnCancel => 'Cancel';

  @override
  String get btnDelete => 'Delete';

  @override
  String get btnConfirm => 'Confirm';

  @override
  String get btnStart => 'Start';

  @override
  String get splashTagline => 'Track hours, Know your pay';

  @override
  String get splashAgreeText => 'By tapping \"Start\" you agree to';

  @override
  String get loginAgreePrefix =>
      'By signing up or logging in, you agree to our';

  @override
  String get loginAgreeAnd => 'and';

  @override
  String get splashPrivacyPolicy => 'Privacy Policy';

  @override
  String get labelJobFilter => 'Job filter: ';

  @override
  String get labelAllJobs => 'All Jobs';

  @override
  String get labelSelectColor => 'Select Color';

  @override
  String get labelRecordColorHint =>
      'Select a color to mark this record. It will appear in the calendar and home list.';

  @override
  String get btnLogin => 'Login';

  @override
  String get msgBackupStarted => 'Backup started...';

  @override
  String get msgBackupCompleted => 'Backup completed';

  @override
  String msgBackupFailed(Object error) {
    return 'Backup failed: $error';
  }

  @override
  String msgManualBackupSuccess(Object count) {
    return 'Backup succeeded: $count record(s).';
  }

  @override
  String get msgBackupNothingPending => 'Nothing needs backup.';

  @override
  String get labelLocating => 'Locating...';

  @override
  String get labelLocationUnknownPermission => 'Unknown (No Permission)';

  @override
  String get labelLocationUnknown => 'Unknown';

  @override
  String get msgClockInSuccess => 'Clock in successful';

  @override
  String get msgClockInBeforeClockOut => 'Please clock in first';

  @override
  String get msgClockOutSuccess => 'Clock out successful';

  @override
  String get msgUpdateClockInFailed =>
      'Cannot update clock in time after clocking out';

  @override
  String get msgUpdateClockInSuccess => 'Clock in time updated';

  @override
  String get msgUpdateClockOutSuccess => 'Clock out time updated';

  @override
  String msgClockOutSuccessWithHours(Object hours) {
    return 'Clocked out. Hours: $hours';
  }

  @override
  String msgUpdateClockOutSuccessWithHours(Object hours) {
    return 'Updated. Hours: $hours';
  }

  @override
  String get msgPleaseClockInFirst => 'Please clock in first';

  @override
  String get msgUndoClockOutNoMatch =>
      'No matching clock record found. Clock-out status was cleared—check or delete it in Calendar';

  @override
  String msgJobWorkHours(Object job, Object hours) {
    return '$job worked $hours';
  }

  @override
  String get msgPleaseAddJobFirst => 'Please add a job first';

  @override
  String get msgPleaseSetHourlyBase => 'Please set hourly base first';

  @override
  String get msgPleaseSetSalary => 'Please set your salary first';

  @override
  String msgSaveFailed(Object error) {
    return 'Save failed: $error';
  }

  @override
  String get labelPleaseSelectJob => 'Please select job';

  @override
  String get labelPleaseSetCompanyName => 'Please set company name first';

  @override
  String get labelJobDefault => 'Job';

  @override
  String get btnUpdateClock => 'Update clock';

  @override
  String get labelNotClocked => 'Not clocked';

  @override
  String msgClockedAt(Object time) {
    return '$time clocked';
  }

  @override
  String get btnClockIn => 'Clock In';

  @override
  String get btnClockOut => 'Clock Out';

  @override
  String get btnClocked => 'Clocked';

  @override
  String get incompletePunchBannerTitle => 'Incomplete punch';

  @override
  String incompletePunchBannerMessage(String date, String time) {
    return '$date $time clocked in, not clocked out';
  }

  @override
  String get btnMakeUpClockOut => 'Complete clock-out';

  @override
  String get btnClockOutNow => 'Clock out now';

  @override
  String get btnDismissIncompletePunch => 'Dismiss';

  @override
  String get dialogDismissIncompleteTitle => 'Dismiss this punch?';

  @override
  String get dialogDismissIncompleteContent =>
      'This will clear the clock-in for that day and won\'t count toward work hours.';

  @override
  String get notificationIncompletePunchTitle => 'Incomplete punch';

  @override
  String notificationIncompletePunchBody(String date, String time) {
    return '$date $time clocked in — please complete clock-out';
  }

  @override
  String get labelLoginClick => 'Click to Login';

  @override
  String get labelGuestMode => 'Guest Mode';

  @override
  String get labelClickAvatarLogin => 'Sign in to sync data';

  @override
  String get labelDataEncryptionOn => 'Data encryption protection is on';

  @override
  String get labelUser => 'User';

  @override
  String get labelNotLoggedIn => 'Not Logged In';

  @override
  String get labelClockIn => 'Clock In';

  @override
  String get labelClockOut => 'Clock Out';

  @override
  String get notificationClockInTitle => 'Good morning! Remember to clock in';

  @override
  String get notificationClockInBody =>
      'Ready for work? Don\'t forget to log your start time!';

  @override
  String get notificationClockOutTitle => 'Great job! Time to clock out';

  @override
  String get notificationClockOutBody =>
      'Time to head home! Don\'t forget to log your end time.';

  @override
  String notificationShiftClockInTitle(String shift) {
    return '$shift: Clock-in reminder';
  }

  @override
  String notificationShiftClockOutTitle(String shift) {
    return '$shift: Clock-out reminder';
  }

  @override
  String get notificationWorkHoursTitle => 'Work Hours Reminder';

  @override
  String get notificationWorkHoursBody =>
      'Don\'t forget to log your hours for today!';

  @override
  String get msgLogout => 'Logged Out';

  @override
  String get menuDeleteAccount => 'Delete Account';

  @override
  String get dialogDeleteAccountTitle => 'Delete Account';

  @override
  String get dialogDeleteAccountContent =>
      'This action cannot be undone. Your account and all cloud backup data will be permanently deleted. Are you sure you want to continue?';

  @override
  String get msgDeleteAccountSuccess => 'Account deleted';

  @override
  String msgDeleteAccountFailed(Object error) {
    return 'Failed to delete account: $error';
  }

  @override
  String get msgDeleteAccountReauthRequired =>
      'For security, please sign out, sign in again, and then delete your account';

  @override
  String get btnDeleteAccountConfirm => 'Delete';

  @override
  String get dialogLogoutTitle => 'Sign out';

  @override
  String get dialogLogoutContent => 'Are you sure you want to sign out?';

  @override
  String get msgLoginRequired => 'Please login first';

  @override
  String msgInviteShare(Object inviteCode) {
    return 'I\'m using Overtime Note App. Use my invite code: $inviteCode to get VIP!';
  }

  @override
  String get dialogInviteCodeTitle => 'Enter Invite Code';

  @override
  String get inputInviteCodeHint => 'Enter friend\'s invite code';

  @override
  String get msgInviteCodeSuccess => 'Invite code redeemed!';

  @override
  String get msgInviteCodeFailed =>
      'Redemption failed, check code or if already redeemed';

  @override
  String get btnLogout => 'Logout';

  @override
  String get btnLoginImmediately => 'Login Now';

  @override
  String get menuVipStatus => 'Pro Status';

  @override
  String get labelActivated => 'Active';

  @override
  String get labelNotActivated => 'Inactive';

  @override
  String menuPro(String appName) {
    return '$appName Pro';
  }

  @override
  String get proPaywallTitle => 'Upgrade to Pro';

  @override
  String proPaywallHeadline(String appName) {
    return 'Upgrade to $appName Pro';
  }

  @override
  String get proPaywallSubtitle =>
      'Auto backup, cloud restore, and report export.';

  @override
  String proSaveBadge(int percent) {
    return 'Save $percent%';
  }

  @override
  String proYearlyPerMonthHint(String price) {
    return 'About $price/mo';
  }

  @override
  String proMonthlyBilledHint(String price) {
    return '$price/mo';
  }

  @override
  String get proLinkTerms => 'Terms of Use';

  @override
  String get proLinkPrivacy => 'Privacy Policy';

  @override
  String get proFeatureAi => 'Higher daily AI assistant allowance';

  @override
  String get proFeatureBackup => 'Automatic cloud backup';

  @override
  String get proFeatureRestore => 'Restore data from the cloud';

  @override
  String get proFeatureExport => 'Export work and pay reports';

  @override
  String get proSubscribeMonthly => 'Monthly';

  @override
  String get proSubscribeYearly => 'Yearly';

  @override
  String get proSubscribeLifetime => 'Lifetime';

  @override
  String get proManageSubscription => 'Manage subscription';

  @override
  String get proLifetimeOwnedCta => 'Done';

  @override
  String get proActiveHeadline => 'Pro is active';

  @override
  String proActiveLead(String store) {
    return 'The features below are unlocked. Cancel or change your plan in $store settings.';
  }

  @override
  String get proActiveLeadLifetime =>
      'You own EasySalary Pro for life. The features below stay unlocked.';

  @override
  String get proBenefitsTitle => 'Pro benefits';

  @override
  String get proPlansTitle => 'Choose a plan';

  @override
  String get proUpgradeCta => 'Upgrade now';

  @override
  String get proRestorePurchases => 'Restore purchases';

  @override
  String get proRestoreSuccess => 'Pro restored';

  @override
  String get proRestoreNothing => 'No purchases found to restore';

  @override
  String get proPurchaseSuccess => 'Pro is now active';

  @override
  String get proPurchaseFailed => 'Purchase failed. Please try again.';

  @override
  String get proOfferingsUnavailable =>
      'Unable to load plans. Please try again later.';

  @override
  String get proNotConfigured =>
      'Purchases are temporarily unavailable. Please try again later.';

  @override
  String proLegalNote(String store) {
    return 'Billed through $store and renews automatically. Cancel anytime in $store settings.';
  }

  @override
  String get proAiQuotaExceeded =>
      'You\'ve reached today\'s AI limit. Upgrade to Pro for a higher daily allowance.';

  @override
  String get proAutoBackupNeedsPro =>
      'Automatic backup is a Pro feature. One-tap backup remains free.';

  @override
  String get proCloudRestoreNeedsPro => 'Cloud restore is a Pro feature.';

  @override
  String get proBadgeLabel => 'PRO';

  @override
  String get exportFormatCsv => 'CSV';

  @override
  String get exportFormatPdf => 'PDF report';

  @override
  String get exportPdfTitle => 'Work report';

  @override
  String get menuAutoBackup => 'Auto Backup';

  @override
  String get msgLoginRequiredBackup => 'Please login to backup';

  @override
  String get menuBackupNow => 'Backup Now';

  @override
  String labelUnsyncedItems(Object count) {
    return '$count unsynced items';
  }

  @override
  String get labelAllBackedUp => 'All backed up';

  @override
  String get menuRestoreFromCloud => 'Restore from Cloud';

  @override
  String get dialogSyncCloudTitle => 'Sync Cloud Data';

  @override
  String get dialogSyncCloudDesc =>
      'Automatically merge records across devices to keep your data up to date. Your local changes will be preserved and not overwritten.';

  @override
  String get labelSyncProgress => 'Sync Progress';

  @override
  String get msgSyncCompleted => 'Sync completed';

  @override
  String msgSyncCompletedWithCounts(Object workRecords) {
    return 'Restored $workRecords work records.';
  }

  @override
  String msgSyncFailed(Object error) {
    return 'Sync failed: $error';
  }

  @override
  String get btnSyncNow => 'Sync Now';

  @override
  String get msgLoginRequiredBackupNow => 'Please login to backup data';

  @override
  String menuInvite(Object count) {
    return 'Invite Friends ($count invited)';
  }

  @override
  String get menuInviteSubtitle => 'Invite new users, both get VIP time';

  @override
  String get menuInputInviteCode => 'Enter Invite Code';

  @override
  String get menuSettings => 'Settings';

  @override
  String get menuAbout => 'About App';

  @override
  String get menuShareApp => 'Share App';

  @override
  String get msgShareApp =>
      'Been using EasySalary lately to track hours and pay — so much easier! OT and salary are calculated for you. Give it a try~';

  @override
  String get menuFeedback => 'Feedback';

  @override
  String get menuRateApp => 'Rate Us ⭐⭐⭐⭐⭐';

  @override
  String get export_header_shift => 'Shift';

  @override
  String get export_header_normal_wage => 'Normal Wage';

  @override
  String get export_header_leave_deduction => 'Leave Deduction Amount';

  @override
  String get export_header_leave_duration_hours => 'Leave Duration (hours)';

  @override
  String get export_header_work_day_type => 'Work Day Type';

  @override
  String get export_header_is_emergency => 'Emergency Work';

  @override
  String get export_header_late_night_duration => 'Late Night Duration (hours)';

  @override
  String get export_header_late_night_wage => 'Late Night Pay';

  @override
  String get export_dialog_select_fields => 'Select export fields';

  @override
  String get export_dialog_section_basic => 'Basic Fields';

  @override
  String get export_dialog_section_income => 'Income Related';

  @override
  String get export_dialog_section_leave => 'Leave & Types';

  @override
  String get export_error_file_not_exists => 'File no longer exists';

  @override
  String export_error_cannot_open_file(Object msg) {
    return 'Cannot open file: $msg';
  }

  @override
  String get export_error_share_failed => 'Share failed';

  @override
  String get export_confirm_delete_title => 'Delete Confirmation';

  @override
  String export_confirm_delete_content(Object fileName) {
    return 'Delete this exported file?\n$fileName';
  }

  @override
  String get export_button_delete => 'Delete';

  @override
  String get export_error_select_one_field =>
      'Please select at least one field';

  @override
  String get export_history_prev_cycle => 'Previous Cycle';

  @override
  String get export_history_next_cycle => 'Next Cycle';

  @override
  String get export_history_title => 'Export History';

  @override
  String get export_button_share => 'Share';

  @override
  String labelDeviceId(Object deviceId) {
    return 'Device ID: $deviceId';
  }

  @override
  String get reminderBefore5Min => '5 min before work';

  @override
  String get reminderBefore10Min => '10 min before work';

  @override
  String get reminderBefore15Min => '15 min before work';

  @override
  String get reminderBefore30Min => '30 min before work';

  @override
  String get reminderBefore1Hour => '1 hour before work';

  @override
  String get reminderAfter5Min => '5 min after work';

  @override
  String get reminderAfter10Min => '10 min after work';

  @override
  String get reminderAfter15Min => '15 min after work';

  @override
  String get reminderAfter30Min => '30 min after work';

  @override
  String get reminderAfter1Hour => '1 hour after work';

  @override
  String get reminderAtClockOutTime => 'Clock-out time';

  @override
  String get dialogSelectReminderTime => 'Select Reminder Time';

  @override
  String get dialogSelectClockInTime => 'Select Clock In Time';

  @override
  String get dialogSelectClockOutTime => 'Select Clock Out Time';

  @override
  String get labelClockInTime => 'Clock In Time';

  @override
  String get labelClockOutTime => 'Clock Out Time';

  @override
  String get labelReminderTime => 'Reminder Time';

  @override
  String msgUrlLaunchFailed(Object url) {
    return 'Could not launch URL: $url';
  }

  @override
  String get msgCheckingUpdate => 'Checking for updates...';

  @override
  String get menuCheckUpdate => 'Check Update';

  @override
  String get dialogCheckUpdateTitle => 'Check Update';

  @override
  String get msgAppIsLatest => 'App is up to date';

  @override
  String get appBarTitleAbout => 'About Us';

  @override
  String get menuTerms => 'User Agreement';

  @override
  String get menuPrivacy => 'Privacy Policy';

  @override
  String get menuContact => 'Contact Developer';

  @override
  String get dialogAddHourlyWageTitle => 'Add Job';

  @override
  String get dialogEditHourlyWageTitle => 'Edit Job';

  @override
  String get labelJobName => 'Job Name';

  @override
  String get hintJobName => 'Enter job name';

  @override
  String get labelHourlyWage => 'Hourly Wage';

  @override
  String get emptyHourlyWageJobs => 'No jobs yet, tap to add';

  @override
  String get hourlyJobReorderHint => 'Long-press and drag to reorder';

  @override
  String get btnAdd => 'Add';

  @override
  String get labelAgreedHourlyWage => 'Agreed hourly rate';

  @override
  String get labelWageModeHourly => 'Hourly';

  @override
  String get labelWageModeDaily => 'Daily';

  @override
  String get labelDailyWage => 'Day rate';

  @override
  String get labelStandardHoursPerDay => 'Standard hours per day';

  @override
  String get hintStandardHoursPerDay => 'Enter standard hours per day';

  @override
  String get labelDerivedHourlyWage => 'Equivalent hourly rate';

  @override
  String get btnFullAttendance => 'Full day';

  @override
  String get hintDailyWage => 'Enter day rate';

  @override
  String get hintAgreedHourlyWage => 'Enter agreed hourly wage';

  @override
  String get labelHasAllowance => 'Has Allowance?';

  @override
  String get labelAllowanceAmount => 'Other Allowance';

  @override
  String get hintAllowanceAmount => 'Enter allowance amount';

  @override
  String get labelNormalWorkingHours => 'Normal Working Hours This Month';

  @override
  String get hintNormalWorkingHours => 'Enter normal working hours';

  @override
  String get labelOvertimeBaseHourlyWage => 'Weekday Hourly Wage';

  @override
  String get labelYes => 'Yes';

  @override
  String get labelNo => 'No';

  @override
  String get suffixHourlySalary => '/hour';

  @override
  String get dialogSetAttendanceDayTitle => 'Pay period start day';

  @override
  String get dialogSetAttendanceDayDesc =>
      'Salary period starts on this day each month';

  @override
  String get hintInputAttendanceDay => 'Enter day (1-31)';

  @override
  String get suffixDay => '';

  @override
  String get dialogSetWorkDaysTitle => 'Set Work Days';

  @override
  String get sectionCurrentWorkSystem => 'Current Work System';

  @override
  String get sectionRelatedSettings => 'Related Settings';

  @override
  String get settingSalarySettings => 'Salary Settings';

  @override
  String labelBaseSalary(Object salary) {
    return 'Base Salary: $salary/month';
  }

  @override
  String get labelOvertimeHourlySalary => 'Overtime/Hourly Salary';

  @override
  String get settingAttendanceCycle => 'Pay periods';

  @override
  String get payPeriodSettingsTitle => 'Pay periods';

  @override
  String get payPeriodSettingsPageTitle => 'Pay period settings';

  @override
  String get payPeriodSalaryCycleTitle => 'Salary pay period';

  @override
  String get payPeriodSalaryCycleDesc =>
      'Base salary, allowances, deductions, and attendance are totaled in this period';

  @override
  String get payPeriodOvertimeCycleTitle => 'Overtime pay period';

  @override
  String get payPeriodOvertimeCycleDesc =>
      'Overtime hours and pay are totaled in this period; can differ from salary';

  @override
  String get payPeriodTypeWeekly => 'Weekly';

  @override
  String get payPeriodTypeBiweekly => 'Biweekly';

  @override
  String get payPeriodTypeSemiMonthly => 'Semi-monthly';

  @override
  String get payPeriodTypeMonthly => 'Monthly';

  @override
  String get payPeriodWeekStartLabel => 'Pay period start day';

  @override
  String get payPeriodBiweeklyAnchorHint =>
      'Pay period repeats every 14 days from this date';

  @override
  String get payPeriodSemiMonthlyDesc => '1st–15th / 16th–end of month';

  @override
  String get payPeriodPickBiweeklyAnchor => 'Select period start date';

  @override
  String payPeriodPreviewCurrent(Object range) {
    return 'Salary period: $range';
  }

  @override
  String payPeriodSummaryWeekly(Object weekday) {
    return 'Weekly · from $weekday';
  }

  @override
  String payPeriodSummaryBiweekly(Object range) {
    return 'Biweekly $range';
  }

  @override
  String get overtimePayPeriodSplitTitle => 'Overtime pay period';

  @override
  String get overtimePayPeriodSplitDesc =>
      'Overtime pay can use a separate period from salary';

  @override
  String get overtimePayPeriodStartDesc => 'Start day of month';

  @override
  String overtimePayPeriodPreview(Object range) {
    return 'Overtime period: $range';
  }

  @override
  String overtimePayPeriodStatsHint(Object range) {
    return 'Overtime period: $range';
  }

  @override
  String get overtimePayPeriodModeSame => 'Same as salary period';

  @override
  String get overtimePayPeriodModePrevious => 'Previous period';

  @override
  String get overtimePayPeriodModeNext => 'Next period';

  @override
  String get overtimePayPeriodModeCustom => 'Custom (monthly from a set day)';

  @override
  String overtimePayPeriodPreviewSalary(Object range) {
    return 'Salary period: $range';
  }

  @override
  String overtimePayPeriodPreviewOvertime(Object range) {
    return 'Overtime period: $range';
  }

  @override
  String labelAttendanceCycleCustom(Object startDay, Object endDay) {
    return '$startDay to next month $endDay';
  }

  @override
  String get labelAttendanceCycleDefault => '1st to end of month';

  @override
  String get labelAttendanceCyclePickerDefault =>
      'Monthly: 1st to end of month';

  @override
  String labelAttendanceCyclePickerOption(Object startDay, Object endDay) {
    return 'Monthly: $startDay to next month $endDay';
  }

  @override
  String get settingMonthlyStandardHours => 'Monthly Standard Hours';

  @override
  String get settingWorkDays => 'Work Days Setting';

  @override
  String get workSystemOvertime => 'Overtime Only';

  @override
  String get workSystemHourly => 'Hourly or day rate';

  @override
  String get workSystemComprehensive => 'Full Attendance';

  @override
  String get workSystemMonthlyThreshold => 'Monthly Overtime';

  @override
  String get appBarTitleWorkSystem => 'Salary & Work Mode';

  @override
  String get weekdayMon => 'Mon';

  @override
  String get weekdayTue => 'Tue';

  @override
  String get weekdayWed => 'Wed';

  @override
  String get weekdayThu => 'Thu';

  @override
  String get weekdayFri => 'Fri';

  @override
  String get weekdaySat => 'Sat';

  @override
  String get weekdaySun => 'Sun';

  @override
  String get appBarTitleSalarySettings => 'Salary Settings';

  @override
  String get labelMonthlySalary => 'Monthly Salary';

  @override
  String get labelSalaryEffectiveDate => 'Effective Date';

  @override
  String get appBarTitleSalaryHistory => 'Salary History';

  @override
  String get msgSalaryHistoryEmpty =>
      'No salary history yet. Entries appear after you save salary settings.';

  @override
  String get dialogDeleteSalaryHistoryContent =>
      'After deletion, this effective date will no longer affect base salary. Delete?';

  @override
  String get hintVoidLaterSalaryHistory =>
      'After saving, salary history later than this effective date will be voided. Base monthly salary will follow this save.\nYour clock-in and work-hour records will not be affected.';

  @override
  String get labelSalaryHistoryCurrent => 'Current';

  @override
  String get labelSalaryHistoryVoided => 'No longer active';

  @override
  String get btnChangeJob => 'Change Job';

  @override
  String get appBarTitleNewJobSalarySettings => 'New Job Salary Settings';

  @override
  String get dialogChangeJobTitle => 'Change Job';

  @override
  String get dialogChangeJobContent =>
      'You\'ll open new job settings and enter the company and pay again. Previous clock-ins and history are kept, and the new job is added to salary history.';

  @override
  String get labelHourlySalary => 'Hourly Salary';

  @override
  String get labelDeduction => 'Deduction';

  @override
  String get sectionOvertimeSettings => 'Overtime Settings';

  @override
  String get labelOvertimeMultiplier => 'Overtime Multiplier:';

  @override
  String get dialogConfirmSaveTitle => 'Confirm Save';

  @override
  String get btnSave => 'Save';

  @override
  String get btnSaveChanges => 'Save Changes';

  @override
  String get msgSaveSuccess => 'Saved successfully';

  @override
  String get overtimeNormal => 'Normal Overtime';

  @override
  String get overtimeWeekend => 'Weekend Overtime';

  @override
  String get overtimeHoliday => 'Holiday Overtime';

  @override
  String get actionAdd => 'Add';

  @override
  String get titleHourlyWage => 'Hourly Wage';

  @override
  String get hintInputName => 'Enter name';

  @override
  String get hintInputRate => 'Enter rate';

  @override
  String get overtimeNight => 'Night Overtime';

  @override
  String get overtimeOther => 'Other Overtime';

  @override
  String get labelNormal => 'Normal';

  @override
  String get labelWeekend => 'Weekend';

  @override
  String get labelHoliday => 'Holiday';

  @override
  String get labelWeekday => 'Weekday';

  @override
  String get labelRestDay => 'Rest Day';

  @override
  String get labelHolidayDay => 'Holiday';

  @override
  String get labelStatutoryHoliday => 'Statutory Holiday';

  @override
  String get labelWorkDayType => 'Work Day Type';

  @override
  String get labelNight => 'Night';

  @override
  String get labelOther => 'Other';

  @override
  String get suffixMultiplier => 'x';

  @override
  String get currencySymbol => '\$';

  @override
  String get suffixHourlyRate => '\$/h';

  @override
  String get tabOvertimeStats => 'Overtime Stats';

  @override
  String get tabMonthlySalary => 'Pay Details';

  @override
  String get labelOvertimeIncome => 'Overtime Income';

  @override
  String get labelOvertimeDays => 'Overtime Days';

  @override
  String get labelOvertimeDuration => 'OT Hours';

  @override
  String get labelOvertimeDurationDist => 'Duration Distribution';

  @override
  String get labelSummary => 'Summary';

  @override
  String get labelOvertimeOverview => 'Overtime Overview';

  @override
  String get overtimeOverviewByDayType => 'By day type';

  @override
  String get overtimeOverviewByRate => 'By rate';

  @override
  String get labelNoOvertimeData => 'No overtime data for this cycle';

  @override
  String get labelOvertimeIncomeAnalysis => 'Income Analysis';

  @override
  String get labelNoData => 'No Data';

  @override
  String get labelBasicItems => 'Basic Items';

  @override
  String get labelBasicSalary => 'Basic Salary';

  @override
  String get labelOvertimeSalary => 'Overtime Salary';

  @override
  String get labelSubsidyItems => 'Subsidy Items';

  @override
  String get btnManageSubsidies => 'Manage Subsidies';

  @override
  String get labelDeductionItems => 'Deduction Items';

  @override
  String get btnManageDeductions => 'Manage Deductions';

  @override
  String get labelNetIncomeMonthly => 'Net Income (Monthly)';

  @override
  String get labelTotalIncome => 'Total Income';

  @override
  String get labelTotalDeduction => 'Total Deductions:';

  @override
  String get btnImportLastMonthConfig => 'Import Previous Cycle Config';

  @override
  String get msgImportLastMonthNoData =>
      'No config data for the previous cycle';

  @override
  String msgImportLastMonthSuccess(int count) {
    return 'Imported $count item(s)';
  }

  @override
  String msgImportLastMonthPartial(int imported, int skipped) {
    return 'Imported $imported item(s), $skipped already existed and skipped';
  }

  @override
  String get msgImportLastMonthAllExists =>
      'All items already exist, nothing to import';

  @override
  String msgImportLastMonthFailed(Object error) {
    return 'Import failed: $error';
  }

  @override
  String get labelPayableAmount => 'Payable:';

  @override
  String get labelHourlyWorkIncome => 'Hourly Work Pay';

  @override
  String get btnDeletePermanent => 'Delete Permanently';

  @override
  String dialogEditTitle(Object name) {
    return 'Edit - $name';
  }

  @override
  String get labelItemName => 'Item Name';

  @override
  String get btnDeleteItem => 'Delete Item';

  @override
  String dialogAddTitle(Object title) {
    return 'Add $title';
  }

  @override
  String btnCustomAdd(Object title) {
    return 'Custom Add $title';
  }

  @override
  String get tooltipBack => 'Back';

  @override
  String get labelWelcomeBack => 'Welcome Back';

  @override
  String get labelLoginMethod => 'Choose a login method';

  @override
  String get btnLoginGoogle => 'Continue with Google';

  @override
  String get btnLoginApple => 'Continue with Apple';

  @override
  String get btnLoginEmail => 'Login/Sign up with Email';

  @override
  String get titleCreateAccount => 'Create Account';

  @override
  String get titleEmailLogin => 'Email Login';

  @override
  String get labelEmail => 'Email';

  @override
  String get hintEmail => 'name@example.com';

  @override
  String get labelPassword => 'Password';

  @override
  String get btnSignUp => 'Sign Up';

  @override
  String get btnLoginAction => 'Login';

  @override
  String get labelHasAccount => 'Have an account? ';

  @override
  String get labelNoAccount => 'No account? ';

  @override
  String get btnGoSignUp => 'Sign Up';

  @override
  String get msgInputEmailPassword => 'Enter email and password';

  @override
  String get titleEmailRegistered => 'Email Registered';

  @override
  String get contentEmailRegistered =>
      'This email is already registered.\n\nIf you used Google or Apple, please use those buttons.\n\nIf it\'s an email account, please login.';

  @override
  String get btnGoEmailLogin => 'Go to Login';

  @override
  String get msgWeakPassword => 'Password too weak';

  @override
  String get btnForgotPassword => 'Forgot password?';

  @override
  String get titleForgotPassword => 'Forgot Password';

  @override
  String get titleEmailSent => 'Check Your Email';

  @override
  String get btnResetPassword => 'Reset Password';

  @override
  String get msgForgotPasswordHint =>
      'Enter your email and we\'ll send you a reset link';

  @override
  String get msgPasswordResetSent =>
      'Password reset email sent, please check your inbox';

  @override
  String get msgEnterEmailToReset => 'Please enter your email address first';

  @override
  String get msgInvalidEmail => 'Invalid email format';

  @override
  String get msgLoginError =>
      'Login failed.\nHint: Try Google/Apple login if used before.';

  @override
  String get msgUserNotFound =>
      'This email is not registered. Please sign up first.';

  @override
  String get msgWrongPassword => 'Incorrect password. Please try again.';

  @override
  String get msgTooManyRequests =>
      'Too many failed attempts. Please try again later.';

  @override
  String get msgUserDisabled => 'This account has been disabled.';

  @override
  String get msgLoggingInPleaseWait => 'Logging in, please wait...';

  @override
  String msgOperationFailed(Object error) {
    return 'Operation failed: $error';
  }

  @override
  String get labelDurationOvertime => 'OT Hours';

  @override
  String get labelDurationWork => 'Work Duration';

  @override
  String get labelDurationComprehensive => 'Hours Duration';

  @override
  String get labelHourlyMultiplier => 'Hourly Multiplier';

  @override
  String get btnConfirmOvertime => 'Confirm Overtime';

  @override
  String get btnConfirmHourly => 'Confirm Hourly';

  @override
  String get btnConfirmComprehensive => 'Confirm Hours';

  @override
  String titleCustomMultiplier(Object label) {
    return 'Custom $label';
  }

  @override
  String get hintMultiplier => 'e.g. 1.25, 2.5...';

  @override
  String get labelStartTime => 'Start Time';

  @override
  String get labelEndTime => 'End Time';

  @override
  String get labelRemark => 'Remark';

  @override
  String get labelTip => 'Tip';

  @override
  String get dialogSubtitleTip => 'Show tip input';

  @override
  String get hintEnterTip => 'Enter tip amount';

  @override
  String get labelClickToEdit => 'Click to edit';

  @override
  String labelHourlySalaryValue(Object value) {
    return 'Hourly: $value';
  }

  @override
  String get hintRemark => 'Enter remark...';

  @override
  String get labelDateColon => 'Date: ';

  @override
  String get labelSettlementMultiplierColon => 'Settlement Multiplier: ';

  @override
  String get msgConfirmSave => 'Save this information?';

  @override
  String get titleConfirmModify => 'Confirm Modify';

  @override
  String get labelOvertimeMultiplierSimple => 'Overtime Multiplier';

  @override
  String get suffixHour => ' Hours';

  @override
  String get suffixMinute => ' min';

  @override
  String get appBarTitleSwitchWorkSystem => 'Switch Work System';

  @override
  String get dialogSwitchSystemTitle => 'Switch Work System';

  @override
  String msgSwitchSystemConfirm(Object title) {
    return 'Switch to \"$title\"? Calculation methods may change.';
  }

  @override
  String msgSwitchSuccess(Object title) {
    return 'Switched to: $title';
  }

  @override
  String get labelSelected => 'Selected';

  @override
  String get separatorComma => ', ';

  @override
  String get shiftMorning => 'Morning';

  @override
  String get shiftMid => 'Mid';

  @override
  String get shiftNight => 'Night';

  @override
  String get shiftDay => 'Day';

  @override
  String get shiftOvernight => 'Overnight';

  @override
  String get shiftRest => 'Rest';

  @override
  String get sectionLeave => 'Leave';

  @override
  String get dialogTabOvertime => 'Overtime';

  @override
  String get dialogTabWorkHours => 'Work Hours';

  @override
  String get leavePaid => 'Paid Leave';

  @override
  String get leavePersonal => 'Personal Leave';

  @override
  String get leaveSick => 'Sick Leave';

  @override
  String get leaveOther => 'Other Leave';

  @override
  String get leaveSpecial => 'Annual Leave';

  @override
  String get leaveCompensatory => 'Comp Time';

  @override
  String get labelLeaveManagement => 'Time Off';

  @override
  String get labelCompensatoryLeaveBalance => 'Available';

  @override
  String get labelCompensatoryLeaveConverted => 'Converted';

  @override
  String get labelCompensatoryLeaveUsed => 'Used';

  @override
  String labelCompensatoryLeaveRemainingShort(Object hours) {
    return '$hours hrs left';
  }

  @override
  String labelCompensatoryLeaveHoursValue(Object hours) {
    return '$hours hrs';
  }

  @override
  String get labelCompensatoryConvertRecords => 'Conversions';

  @override
  String get labelCompensatoryUseRecords => 'Usage';

  @override
  String get emptyCompensatoryConvertRecords => 'No conversions yet';

  @override
  String get emptyCompensatoryUseRecords => 'No usage yet';

  @override
  String get btnConvertOvertimeToCompensatory => 'Convert from OT';

  @override
  String get titleConvertOvertimeToCompensatory => 'Convert OT to Comp Time';

  @override
  String labelCompensatoryConvertMonth(Object year, Object month) {
    return '$year/$month';
  }

  @override
  String get emptyConvertibleOvertime => 'No overtime this month';

  @override
  String labelConvertibleOvertimeHours(Object hours) {
    return '$hours hrs available';
  }

  @override
  String get hintConvertCompensatoryHours => 'Hours (min 0.5)';

  @override
  String get msgCompensatoryConvertMinHalfHour =>
      'Minimum convert unit is 0.5 hour';

  @override
  String get msgCompensatoryUseMinOneHour => 'Comp time minimum is 1 hour';

  @override
  String get msgCompensatoryConvertExceed => 'Exceeds convertible overtime';

  @override
  String get msgConfirmDeleteCompensatoryConvert =>
      'Delete this conversion? Balance will decrease.';

  @override
  String get msgConfirmDeductOvertimePayAfterConvert =>
      'Recalculate overtime pay? We’ll use the hours left after conversion. Overtime hours stay unchanged.';

  @override
  String labelCompensatoryConvertFromDate(Object date) {
    return 'From OT $date';
  }

  @override
  String get labelSpecialLeaveQuota => 'Annual quota';

  @override
  String get hintSpecialLeaveQuotaDays => 'Enter days, e.g. 7 or 7.5';

  @override
  String labelSpecialLeaveYear(Object year) {
    return '$year';
  }

  @override
  String get labelSpecialLeaveUsed => 'Used';

  @override
  String get labelSpecialLeaveRemaining => 'Remaining';

  @override
  String labelSpecialLeaveRemainingShort(Object days) {
    return '$days days left';
  }

  @override
  String labelSpecialLeaveDaysValue(Object days) {
    return '$days days';
  }

  @override
  String get labelSpecialLeaveRecords => 'Usage records';

  @override
  String get emptySpecialLeaveRecords => 'No annual leave records yet';

  @override
  String get msgSpecialLeaveMinHalfDay =>
      'Annual leave minimum is 0.5 day (4 hours)';

  @override
  String get actionEdit => 'Edit';

  @override
  String get actionDelete => 'Delete';

  @override
  String get msgNoDataToday => 'No data for today.';

  @override
  String get symbolColon => ': ';

  @override
  String hourlyWorkHoursWage(Object hours) {
    return 'Work ${hours}h, wage: ';
  }

  @override
  String hourlyOvertimeHoursFee(Object hours) {
    return 'Overtime ${hours}h, overtime pay: ';
  }

  @override
  String get msgConfirmSaveDeduction => 'Save current deduction settings?';

  @override
  String dialogDeleteContentDeductionItem(Object name) {
    return 'Delete deduction \"$name\"? It will no longer appear in the list.';
  }

  @override
  String dialogDeleteContentAllowanceItem(Object name) {
    return 'Delete allowance \"$name\"? It will no longer appear in the list.';
  }

  @override
  String get msgItemDeleted => 'Deleted';

  @override
  String get allowanceTierModeTitle => 'Payout rule';

  @override
  String get allowanceTierModeSingle => 'Single rule';

  @override
  String get allowanceTierModeLadder => 'Multiple tiers — highest only';

  @override
  String get allowanceTierModeHint =>
      'E.g. 2h → 50, 3h → 100; a 3h day pays 100 only (no stacking).';

  @override
  String get allowanceTierAdd => 'Add tier';

  @override
  String get allowanceTierHoursLabel => 'At least';

  @override
  String get allowanceTierAmountLabel => 'Amount';

  @override
  String get allowanceMsgInputValidTier =>
      'Enter hours and amount for every tier';

  @override
  String get allowanceMsgDuplicateTierHours =>
      'Each tier needs a different hour threshold';

  @override
  String allowanceTierDetailTitle(Object name) {
    return '$name details';
  }

  @override
  String get allowanceTierDetailEmpty => 'No matching days in this pay period';

  @override
  String allowanceTierDetailRow(Object hours, Object threshold) {
    return '${hours}h (≥${threshold}h)';
  }

  @override
  String get allowanceTierDetailTotal => 'Total';

  @override
  String allowanceHourlyDetailSummary(Object rate, Object hours) {
    return 'Rate $rate × $hours hours';
  }

  @override
  String allowanceHourlyDetailNotMet(Object hours, Object threshold) {
    return '$hours hours total — below the ${threshold}h minimum';
  }

  @override
  String allowanceHourlyDetailDayHours(Object hours) {
    return '$hours hours';
  }

  @override
  String get labelDeductionAmount => 'Deduction Amount';

  @override
  String get suffixYuan => '';

  @override
  String get dialogTitleAddCustomItem => 'Add Custom Item';

  @override
  String get hintEnterItemName => 'Enter Item Name';

  @override
  String get hintEnterAmount => 'Enter Amount';

  @override
  String get appBarTitleDeductionItems => 'Deduction Items';

  @override
  String labelAmountMoney(Object amount) {
    return 'Amount: $amount';
  }

  @override
  String get btnAddCustomItem => 'Add Custom Item';

  @override
  String get monthJan => 'Jan';

  @override
  String get monthFeb => 'Feb';

  @override
  String get monthMar => 'Mar';

  @override
  String get monthApr => 'Apr';

  @override
  String get monthMay => 'May';

  @override
  String get monthJun => 'Jun';

  @override
  String get monthJul => 'Jul';

  @override
  String get monthAug => 'Aug';

  @override
  String get monthSep => 'Sep';

  @override
  String get monthOct => 'Oct';

  @override
  String get monthNov => 'Nov';

  @override
  String get monthDec => 'Dec';

  @override
  String get titleStandardHoursSetting => 'Standard Hours Setting';

  @override
  String get actionSet => 'Set';

  @override
  String get shortWeekdaySun => 'Sun';

  @override
  String get shortWeekdayMon => 'Mon';

  @override
  String get shortWeekdayTue => 'Tue';

  @override
  String get shortWeekdayWed => 'Wed';

  @override
  String get shortWeekdayThu => 'Thu';

  @override
  String get shortWeekdayFri => 'Fri';

  @override
  String get shortWeekdaySat => 'Sat';

  @override
  String get titleSelectWorkSystem => 'Salary & Work Mode';

  @override
  String get settingsWorkHourMode => 'Work mode';

  @override
  String get settingsSalaryRelated => 'Work and pay';

  @override
  String get labelWage => 'Wage';

  @override
  String get labelOvertimeWage => 'Overtime Wage';

  @override
  String get labelTotalIncomeSimple => 'Total';

  @override
  String get menuLanguage => 'Language';

  @override
  String get menuCountry => 'Country/Region';

  @override
  String get areaTaiwan => 'Taiwan';

  @override
  String get areaJapan => 'Japan';

  @override
  String get areaKorea => 'Korea';

  @override
  String get areaHongkong => 'Hong Kong';

  @override
  String get languageEn => 'English';

  @override
  String get languageZh => '简体中文';

  @override
  String get languageZhHant => '繁體中文';

  @override
  String get languageJa => '日本語';

  @override
  String get languageKo => '한국어';

  @override
  String get appBarTitleLanguage => 'Language Settings';

  @override
  String get appBarTitleCountry => 'Country/Region';

  @override
  String get appBarTitleExport => 'Export Data';

  @override
  String get labelExportRange => 'Export Range';

  @override
  String get labelStartDate => 'Start Date';

  @override
  String get labelEndDate => 'End Date';

  @override
  String get viewRangePickerTitle => 'Select View Range';

  @override
  String get viewRangeResetPayPeriod => 'Back to Pay Period';

  @override
  String get viewRangeCustomHint =>
      'Temporary view only. Subsidies and net pay follow your pay period settings.';

  @override
  String hintMidCycleMonthlySalary(Object date, Object salary) {
    return 'New monthly salary $salary applies from $date in this period';
  }

  @override
  String get msgExportSuccess => 'Export Successful';

  @override
  String get msgNoDataToExport => 'No data to export';

  @override
  String get btnSaveToLocal => 'Save to Local';

  @override
  String msgFileSaved(Object path) {
    return 'File saved to: $path';
  }

  @override
  String get calendarTotalHours => 'Total Hours';

  @override
  String get calendarOvertimeHours => 'OT Hours';

  @override
  String get calendarOvertimeIncome => 'Overtime Income';

  @override
  String get calendarOvertimeDetail => 'Overtime Detail';

  @override
  String get calendarMonthHours => 'Month Hours';

  @override
  String get calendarMonthIncome => 'Month Income';

  @override
  String get calendarPeriodHoursWeekly => 'Weekly Hours';

  @override
  String get calendarPeriodHoursBiweekly => 'Biweekly Hours';

  @override
  String get calendarPeriodHoursSemiMonthly => 'Semi-monthly Hours';

  @override
  String get calendarPeriodIncomeWeekly => 'Weekly Income';

  @override
  String get calendarPeriodIncomeBiweekly => 'Biweekly Income';

  @override
  String get calendarPeriodIncomeSemiMonthly => 'Semi-monthly Income';

  @override
  String get labelNetIncomeWeekly => 'Weekly Net Income';

  @override
  String get labelNetIncomeBiweekly => 'Biweekly Net Income';

  @override
  String get labelNetIncomeSemiMonthly => 'Semi-monthly Net Income';

  @override
  String get btnViewDetail => 'View Detail';

  @override
  String get calendarShortRest => 'Off';

  @override
  String get labelLeaveShort => 'Leave';

  @override
  String get labelPartTime => 'Part-time';

  @override
  String formatHoursMinutes(Object h, Object m) {
    return '${h}h ${m}m';
  }

  @override
  String formatHoursOnly(Object h) {
    return '${h}h';
  }

  @override
  String get formatZeroHours => '0h 0m';

  @override
  String get btnAddRecordShort => 'Add Record';

  @override
  String get dialogSelectShift => 'Select Shift';

  @override
  String get labelIncome => 'Income';

  @override
  String get labelIncomeDetail => 'Income Detail';

  @override
  String get btnReset => 'Reset';

  @override
  String get hintClickToSelect => 'Tap to select';

  @override
  String get allowanceSaveSuccess => 'Saved successfully';

  @override
  String allowanceTitleEdit(Object item) {
    return '$item Settings';
  }

  @override
  String get allowancePayoutTypeAllowance => 'Payout Type';

  @override
  String get allowancePayoutTypeDeduction => 'Deduction Type';

  @override
  String get allowanceMonthly => 'Monthly';

  @override
  String get allowanceDaily => 'Daily';

  @override
  String get allowanceHourly => 'Hourly';

  @override
  String get allowancePayoutHintMonthly =>
      'A fixed monthly amount. Optionally require a minimum attendance days.';

  @override
  String get allowancePayoutHintDaily =>
      'Paid per day. Optionally require hours and a regional day type.';

  @override
  String get allowancePayoutHintHourly =>
      'Rate × counted hours. Optionally require a minimum hours total.';

  @override
  String get allowancePayoutHintDeductionMonthly =>
      'A monthly deduction as fixed amount or percent.';

  @override
  String get allowancePayoutHintDeductionDaily =>
      'A daily deduction with auto or manual days.';

  @override
  String get allowanceSuffixMonthly => 'per month';

  @override
  String get allowanceSuffixDaily => 'per day';

  @override
  String get allowanceSuffixHourly => 'per hour';

  @override
  String get allowanceHoursSource => 'Hours to count';

  @override
  String get allowanceHoursOvertime => 'Overtime hours';

  @override
  String get allowanceHoursLateNight => 'Night hours';

  @override
  String get allowanceHoursTotal => 'Work hours';

  @override
  String get allowanceHoursCustom => 'Custom';

  @override
  String get allowanceHoursTitle => 'Hours';

  @override
  String get allowanceHintHours => 'Enter hours';

  @override
  String get allowanceUnitHour => 'hours';

  @override
  String get allowanceMsgInputValidHours => 'Enter a valid number of hours';

  @override
  String get allowanceConditionTitle => 'Payout condition';

  @override
  String get allowanceConditionNone => 'No condition — always pay';

  @override
  String get allowanceConditionEnabled => 'Pay only when met';

  @override
  String get allowanceConditionMonthlyEnabled =>
      'Pay only after enough attendance days';

  @override
  String get allowanceConditionMonthlyLeaveDeduct =>
      'Deduct from amount by leave type';

  @override
  String get allowanceConditionMonthlyLeaveDeductHint =>
      'Same leave type on the same day deducts once; never below 0. Leave an amount blank to skip that type.';

  @override
  String get allowanceLeaveDeductAmountHint => 'Deduct amount';

  @override
  String get allowanceMsgInputLeaveDeductRule =>
      'Set a deduct amount for at least one leave type';

  @override
  String get allowanceConditionDailyEnabled =>
      'Pay only on days that meet the rule';

  @override
  String get allowanceConditionHourlyEnabled =>
      'Pay only when hours meet the minimum';

  @override
  String get allowanceConditionHoursSource => 'Hours to count';

  @override
  String get allowanceConditionThreshold => 'At least';

  @override
  String get allowanceConditionDailyThreshold => 'Daily requirement';

  @override
  String get allowanceConditionMinDays => 'Attendance at least';

  @override
  String get allowanceConditionMinDaysHint =>
      'Each work-record day counts as 1 (leave excluded). Below the minimum, this month pays 0.';

  @override
  String get allowanceConditionDayType => 'Day type';

  @override
  String get allowanceConditionDayTypeHint =>
      'For weekdays only, pick Weekday.';

  @override
  String get allowanceConditionDayTypeAll => 'All day types';

  @override
  String get allowanceMsgInputValidThreshold => 'Enter a valid hour threshold';

  @override
  String get allowanceMsgInputValidMinDays => 'Enter a valid number of days';

  @override
  String allowanceAutoDays(Object item) {
    return 'Auto-calc $item days';
  }

  @override
  String get allowanceHintAmount => 'Enter amount';

  @override
  String allowanceDaysTitle(Object item) {
    return '$item days';
  }

  @override
  String get allowanceHintDays => 'Enter days';

  @override
  String get allowanceUnitDay => 'day';

  @override
  String get allowanceCalcMode => 'Calculation';

  @override
  String get allowanceCalcFixed => 'Fixed';

  @override
  String get allowanceCalcPercent => 'Percent';

  @override
  String get allowancePercentLabel => 'Percentage';

  @override
  String get allowanceHintPercent => 'Enter percentage';

  @override
  String get allowanceSuffixPercent => '%';

  @override
  String get allowancePercentBase => 'Base amount';

  @override
  String get allowanceBaseBasicSalary => 'Basic salary';

  @override
  String get allowanceBasePayable => 'Gross pay';

  @override
  String get allowanceBaseCustom => 'Custom';

  @override
  String get allowanceMsgInputValidPercent => 'Enter a valid percentage';

  @override
  String get shiftManagementTitle => 'Shift Management';

  @override
  String get shiftAddTitle => 'Add Shift';

  @override
  String get shiftAddHint => 'e.g. Morning A / Afternoon B';

  @override
  String get shiftMaxShifts => 'Maximum 6 shifts allowed';

  @override
  String get shiftNameEmpty => 'Shift name cannot be empty';

  @override
  String get shiftNameExists => 'Shift already exists';

  @override
  String get shiftDefaultTimeTitle => 'Default clock-in / clock-out';

  @override
  String get shiftDefaultTimeHint =>
      'Auto-filled when you pick this shift; optional';

  @override
  String get shiftClearDefaultTime => 'Clear times';

  @override
  String get shiftSetDefaultTime => 'Tap to set clock-in / clock-out';

  @override
  String get overtimeTypeShort => 'Overtime';

  @override
  String get attendanceTitle => 'Clock-in Settings';

  @override
  String get attendanceAutoCalc => 'Auto-calc hours on clock-out';

  @override
  String get attendanceRest4to8 => 'Rest time (4–8h)';

  @override
  String get attendanceRestOver8 => 'Rest time (over 8h)';

  @override
  String get attendanceRestNoDeduct => 'No deduction';

  @override
  String get attendanceRestDeduct30 => 'Deduct 30 min';

  @override
  String get attendanceRestDeduct1h => 'Deduct 1 hour';

  @override
  String get breakDeductionTitle => 'Rest Break Rules';

  @override
  String get breakDeductionCustomRules => 'Custom rest rules';

  @override
  String get breakDeductionWorkFull => 'After working';

  @override
  String get breakDeductionDeduct => 'Deduct';

  @override
  String get breakDeductionAddRule => 'Add rule';

  @override
  String get breakDeductionHint =>
      'When total work time from clock-in/out reaches each threshold, the matching deduction applies (highest matched rule). Adjust to match your company policy.';

  @override
  String get breakDeductionEditRule => 'Edit rest rule';

  @override
  String get breakDeductionInvalidRule =>
      'Enter valid hours (>0) and minutes (≥0).';

  @override
  String get workScheduleTitle => 'Work Hours & Reminders';

  @override
  String get workScheduleFixedTimesSection => 'Clock-in & clock-out';

  @override
  String get workScheduleFixedTimesHint =>
      'Your usual start and end times. Used for clock reminders and hour calculation.';

  @override
  String get workScheduleReminderSection => 'Clock reminders';

  @override
  String get workScheduleReminderHint =>
      'Get notified at clock-in/out time. Independent from shift reminders; both can be on.';

  @override
  String get workScheduleNotSet => 'Not set';

  @override
  String get workScheduleOvertimeSection => 'Overtime calculation';

  @override
  String get workScheduleSummaryReminderOn => 'Reminders on';

  @override
  String get workScheduleSummaryReminderOff => 'Reminders off';

  @override
  String get workScheduleOvertimeByEndTime =>
      'Auto-calculate overtime from clock-out';

  @override
  String get workScheduleOvertimeByEndTimeHint =>
      'When on, time after the clock-out time above counts as overtime.';

  @override
  String get attendanceWorkScheduleEntry => 'Fixed hours & reminders';

  @override
  String get workScheduleNormalEndTime => 'Normal end time';

  @override
  String get workScheduleNormalEndTimeHint =>
      'Overtime starts after this time, e.g. 17:00';

  @override
  String get workScheduleClockInOptional =>
      'Optional, used to prefill work records';

  @override
  String get workScheduleDailyTimesHint =>
      'Enter actual daily clock times in the work record dialog or when clocking in/out, not on this page.';

  @override
  String get workScheduleSummaryOff => 'From total hours';

  @override
  String workScheduleSummaryOn(String time) {
    return 'After $time';
  }

  @override
  String get attendanceClockInReminder => 'Clock-in Reminder';

  @override
  String get attendanceClockOutReminder => 'Clock-out Reminder';

  @override
  String get attendanceFixedReminderSection => 'Fixed-hours clock reminders';

  @override
  String get attendanceFixedReminderHint =>
      'For a fixed daily schedule. Independent from shift reminders; both can be on.';

  @override
  String get attendanceShiftReminderSection => 'Shift clock reminders';

  @override
  String get attendanceShiftReminderHint =>
      'For rotating shifts. Set weekdays and clock times for each shift.';

  @override
  String get attendanceHoursCalcSection => 'Hours calculation';

  @override
  String get attendanceShortcutSection => 'Home screen shortcut';

  @override
  String get attendanceShortcutHint =>
      'Add a home screen shortcut to clock in or out with one tap. The label updates automatically with today’s status.';

  @override
  String get attendanceShortcutIosHint =>
      'iPhone supports two ways: long-press the app icon; or find “Clock In/Out” for this app in Shortcuts and add it to the Home Screen.';

  @override
  String get attendanceShortcutIosSectionHint =>
      'iPhone offers two methods — use either or both.';

  @override
  String get attendanceShortcutIosSectionHintLongPressOnly =>
      'This iOS version only supports long-pressing the app icon to clock.';

  @override
  String get attendanceShortcutIosLongPressTitle => 'Long-press the app icon';

  @override
  String get attendanceShortcutIosMethod1Title =>
      'Method 1: Long-press the app icon';

  @override
  String attendanceShortcutIosMethod1Body(String appName) {
    return 'After enabling, long-press $appName on the Home Screen and tap Clock in or Clock out.';
  }

  @override
  String get attendanceShortcutIosMethod2Title =>
      'Method 2: Shortcuts → Add to Home Screen';

  @override
  String attendanceShortcutIosMethod2Body(String appName) {
    return '$appName “Clock In/Out” appears automatically in the Shortcuts app. Long-press it → Add to Home Screen, then tap once to clock in and tap again to clock out.';
  }

  @override
  String get attendanceShortcutIosEnableQuickAction =>
      'Enable long-press clocking';

  @override
  String get attendanceShortcutIosCreateHome => 'Open Shortcuts to add';

  @override
  String get attendanceShortcutIosGuideTitle =>
      'Add to Home Screen (tap to clock)';

  @override
  String get attendanceShortcutIosGuideSteps =>
      '1. Open Shortcuts and find “Clock In/Out” under this app (it should show the clock icon)\n2. Long-press → Add to Home Screen\n3. Confirm the name is “Clock In/Out”, then tap Add\n\nIf Home Screen still shows the app icon: save the clock icon below to Photos, then tap the icon while adding and pick that photo.';

  @override
  String get attendanceShortcutIosCopyLink => 'Copy clocking link';

  @override
  String get attendanceShortcutIosOpenShortcuts => 'Open Shortcuts';

  @override
  String get attendanceShortcutIosOpenShortcutsFailed =>
      'Could not open Shortcuts. Please open it manually.';

  @override
  String get attendanceShortcutIosShareIcon => 'Save clock icon';

  @override
  String get attendanceShortcutIosIconShared =>
      'Use the share sheet to save it to Photos';

  @override
  String get attendanceShortcutIosIconShareFailed =>
      'Could not share the clock icon';

  @override
  String get attendanceShortcutIosLinkCopied => 'Clocking link copied';

  @override
  String get attendanceShortcutIosQuickActionEnabled =>
      'Long-press clocking enabled. Long-press the app icon on the Home Screen to use it.';

  @override
  String get attendanceShortcutIosQuickActionOn => 'Long-press clocking: On';

  @override
  String get attendanceShortcutIosQuickActionOff => 'Long-press clocking: Off';

  @override
  String get attendanceShortcutCreate => 'Add shortcut';

  @override
  String get attendanceShortcutUpdateLabel => 'Refresh shortcut label';

  @override
  String get attendanceShortcutPinned => 'Shortcut added';

  @override
  String get attendanceShortcutNotPinned => 'Shortcut not added yet';

  @override
  String get attendanceShortcutNotSupported => 'Not supported on this device';

  @override
  String get attendanceShortcutPinRequested =>
      'Confirm in the system dialog to add the shortcut';

  @override
  String get attendanceShortcutPinFailed => 'Could not add shortcut';

  @override
  String get attendanceShortcutCreated => 'Shortcut added';

  @override
  String attendanceShortcutCurrentAction(String action) {
    return 'Shows: $action';
  }

  @override
  String get attendanceShortcutLabelUpdated => 'Shortcut label updated';

  @override
  String get shortcutLabelClockToggle => 'Clock In/Out';

  @override
  String get shortcutLabelClockIn => 'Clock in';

  @override
  String get shortcutLabelClockOut => 'Clock out';

  @override
  String get shortcutLongLabelClockIn => 'Tap to clock in';

  @override
  String get shortcutLongLabelClockOut => 'Tap to clock out';

  @override
  String get shortcutLabelDoneToday => 'Done today';

  @override
  String get shortcutLongLabelDoneToday => 'Clock-in and clock-out complete';

  @override
  String get msgShortcutAlreadyDoneToday =>
      'Today’s clock-in and clock-out are complete';

  @override
  String get shiftReminderSettingsTitle => 'Shift Clock Reminder Settings';

  @override
  String get shiftReminderSettingsEntry => 'Set clock reminders by shift';

  @override
  String get shiftReminderSettingsHint =>
      'Independent from fixed-hours clock reminders. Each enabled shift schedules 14 days of clock reminders on selected weekdays (workdays only). Multiple shifts on the same day each get their own reminder.';

  @override
  String get shiftReminderEnabled => 'Enable reminder';

  @override
  String get shiftReminderWeekdays => 'Weekdays';

  @override
  String get shiftReminderSummaryOff => 'Not set';

  @override
  String get shiftReminderSummaryNoWeekdays => 'Select weekdays';

  @override
  String get shiftReminderWeekdaySep => ' ';

  @override
  String get shiftReminderRestHint => 'Rest shift does not need reminders';

  @override
  String get attendanceWorkHoursReminder => 'Work Hours Reminder';

  @override
  String get settingsAttendanceClockReminder => 'Clock-in/out reminders';

  @override
  String get attendanceWorkHoursReminderTime => 'Reminder Time';

  @override
  String get dialogSelectWorkHoursReminderTime =>
      'Select Work Hours Reminder Time';

  @override
  String get settingsCoinSound => 'Record sound';

  @override
  String get settingsWeekStart => 'Start week on';

  @override
  String get settingsWeekStartSunday => 'Sunday';

  @override
  String get settingsWeekStartMonday => 'Monday';

  @override
  String get dialogSettingsTitle => 'Dialog Display Settings';

  @override
  String get dialogSettingsHint =>
      'Controls which items appear in the add-hours dialog (non-leave mode). Does not affect calculation logic.';

  @override
  String get dialogSubtitleWorkDayType =>
      'Show weekday/rest/holiday type selector';

  @override
  String get labelStartEndTime => 'Start/End Time';

  @override
  String get dialogSubtitleStartEndTime =>
      'Show clock-in and clock-out time selectors';

  @override
  String get dialogSubtitleJobName => 'Show job name selector';

  @override
  String get dialogSubtitleShift =>
      'Show shift selector (morning/afternoon/night/etc.)';

  @override
  String get dialogSubtitleDurationOvertime =>
      'Show overtime duration picker (required)';

  @override
  String get dialogSubtitleDurationWork =>
      'Show work duration picker (required)';

  @override
  String get dialogSubtitleOvertimeWage => 'Show overtime wage result';

  @override
  String get dialogSubtitleRemark => 'Show remark input';

  @override
  String get dialogSubtitleRequiredHours =>
      'Set base hours (default: 8h). Overtime calculated automatically.';

  @override
  String get labelCompanyName => 'Company Name';

  @override
  String get hintCompanyName => 'Enter company name';

  @override
  String get msgSelectLeaveType => 'Please select leave type';

  @override
  String get msgInputValidLeaveDuration => 'Please enter valid leave duration';

  @override
  String get msgInputValidOvertimeWage => 'Please enter valid overtime wage';

  @override
  String get msgInputWorkDuration => 'Please enter work duration';

  @override
  String get labelLeaveType => 'Leave Type';

  @override
  String get labelLeaveDuration => 'Leave Duration';

  @override
  String get labelLeaveDeductionAmount => 'Deduction Amount';

  @override
  String get labelCalculationRule => 'Calculation Rule';

  @override
  String get labelFormula => 'Formula';

  @override
  String get labelResult => 'Result';

  @override
  String get labelCustomAmount => 'Custom Amount';

  @override
  String get msgInputValidAmount => 'Please enter valid amount';

  @override
  String get labelLeaveDeductionSettings => 'Leave Deduction Settings';

  @override
  String labelLeaveTypeDeductionSettings(Object type) {
    return '$type Deduction Settings';
  }

  @override
  String labelLeaveTypeDeductionMode(Object type) {
    return '$type Deduction Mode';
  }

  @override
  String labelLeaveTypeDeductionRecords(Object type) {
    return '$type Deduction Records';
  }

  @override
  String get labelFormulaColon => 'Formula: ';

  @override
  String get labelDeductionAmountColon => 'Deduction: ';

  @override
  String get suffixPerHour => '/h';

  @override
  String labelLeaveTypeDeductionAmount(Object type) {
    return '$type Deduction';
  }

  @override
  String formulaLeaveDeduction(Object amount, Object hours, Object total) {
    return '$amount/h × ${hours}h = $total';
  }

  @override
  String formulaLeaveDeductionPercent(
    Object mult,
    Object salary,
    Object hours,
    Object total,
  ) {
    return '$mult% × $salary × ${hours}h = $total';
  }

  @override
  String get labelWorkDuration => 'Work Duration';

  @override
  String get labelRequiredHours => 'Required Work Hours';

  @override
  String get hintRequiredHoursSubtitle =>
      '※ Please enter your net work hours, excluding break times (usually 8.0).';

  @override
  String get labelOvertimeFee => 'Overtime Fee';

  @override
  String get hintInputAmount => 'Enter amount';

  @override
  String msgAutoCalcFailed(Object error) {
    return 'Auto-calc failed: $error';
  }

  @override
  String msgComprehensiveHours(Object hours) {
    return 'Full attendance $hours';
  }

  @override
  String get suffixHours => 'h';

  @override
  String formatDateMW(Object month, Object weekday) {
    return '$month $weekday';
  }

  @override
  String formatDateMDW(Object month, Object day, Object weekday) {
    return '$month/$day $weekday';
  }

  @override
  String get workSystemFullTitle0 => 'Overtime Only | For Monthly Salaries';

  @override
  String get workSystemFullTitle1 =>
      'Hourly or day rate | For part-time & gigs';

  @override
  String get workSystemFullTitle2 => 'Full Mode | All-in-One Salary Record';

  @override
  String get workSystemDescription0Tw =>
      'Skip daily logs; only record overtime hours. Auto-calculates 1.34 / 1.67x rates.';

  @override
  String get workSystemDescription1Tw =>
      'Hourly or day rate; log hours to auto-calculate wages and overtime.';

  @override
  String get workSystemDescription2Tw =>
      'Track total hours or clock-in/out. Auto-calculates overtime and public-holiday double pay.';

  @override
  String get workSystemDescription3Tw =>
      'For fixed monthly hour caps; sums at month-end and calculates overtime beyond the threshold.';

  @override
  String get workSystemDescription0Jp =>
      'Enter overtime hours only; calculates pay without daily clock-in/out.';

  @override
  String get workSystemDescription1Jp =>
      'Hourly or day rate; log hours and auto-calculate late-night and overtime pay.';

  @override
  String get workSystemDescription2Jp =>
      'Log daily hours; auto-totals overtime beyond 8h/day or 40h/week.';

  @override
  String get workSystemDescription3Jp =>
      'Skips daily overtime; at month-end totals hours exceeding the statutory cap (e.g. 171.4h).';

  @override
  String get workSystemDescription0Ko =>
      'Enter overtime hours only; auto-calculates 1.5x extended / holiday pay.';

  @override
  String get workSystemDescription1Ko =>
      'Hourly or day rate; log hours and auto-calculate night-work and overtime pay.';

  @override
  String get workSystemDescription2Ko =>
      'Log daily hours; auto-totals overtime beyond 8h/day with night-work surcharge.';

  @override
  String get workSystemDescription3Ko =>
      'Skips daily overtime; at month-end totals hours exceeding the monthly contracted quota.';

  @override
  String get workSystemDescription0Th =>
      'Record overtime hours only; auto-calculates rates per Thai labor law.';

  @override
  String get workSystemDescription1Th =>
      'Hourly or day rate; log hours to calculate wages and overtime.';

  @override
  String get workSystemDescription2Th =>
      'Log all working hours; split by normal day / weekly rest / public holiday and calculate overtime.';

  @override
  String workSystemDescription0Contract(Object area) {
    return '$area overtime-only: enter overtime hours; pay from your contract rates.';
  }

  @override
  String workSystemDescription1Contract(Object area) {
    return '$area hourly or day rate: log hours; wages and overtime from your contract rates.';
  }

  @override
  String workSystemDescription2Contract(Object area) {
    return '$area comprehensive: track hours; overtime by day type per your contract.';
  }

  @override
  String get contractRateSectionTitle => 'Overtime rates';

  @override
  String contractRateSectionHint(Object area) {
    return 'Set multipliers per your contract (0 allowed). $area has no statutory overtime formula.';
  }

  @override
  String get contractRateMultiplierUnit => '×';

  @override
  String get contractRateInputHint => 'e.g. 1.5';

  @override
  String get contractRateWeekday => 'Weekday overtime rate';

  @override
  String get contractRateRestDay => 'Rest day overtime rate';

  @override
  String get contractRateHoliday => 'Public holiday overtime rate';

  @override
  String get contractNightPremiumEnable => 'Night premium';

  @override
  String get contractRateNight => 'Premium rate';

  @override
  String get contractNightWindowTitle => 'Night period';

  @override
  String get contractNightWindowHint =>
      'Hours in this period earn an extra night premium on top of regular pay. If start is later than end, the period crosses midnight (e.g. 22:00–05:00).';

  @override
  String get contractNightStart => 'Starts';

  @override
  String get contractNightEnd => 'Ends';

  @override
  String get contractLateNightFieldLabel => 'Night hours';

  @override
  String get contractDayTypeWeekday => 'Weekday';

  @override
  String get contractDayTypeRestDay => 'Rest day';

  @override
  String get contractDayTypeHoliday => 'Public holiday';

  @override
  String get contractOvertimeLabelWeekday => 'Weekday overtime';

  @override
  String get contractOvertimeLabelRestDay => 'Rest day overtime';

  @override
  String get contractOvertimeLabelHoliday => 'Public holiday overtime';

  @override
  String get contractOvertimeLabelNight => 'Night premium';

  @override
  String get contractHourlyRuleWeekday =>
      'Weekday: normal pay within required hours; excess × hourly rate × weekday multiplier';

  @override
  String get contractHourlyRuleRestDay =>
      'Rest day: all hours × hourly rate × rest-day multiplier';

  @override
  String get contractHourlyRuleHoliday =>
      'Public holiday: all hours × hourly rate × holiday multiplier';

  @override
  String get contractMonthlyRuleWeekday =>
      'Weekday: salary covers required hours; excess × hourly rate × weekday multiplier';

  @override
  String get contractMonthlyRuleRestDay =>
      'Rest day: all hours × hourly rate × rest-day multiplier';

  @override
  String get contractMonthlyRuleHoliday =>
      'Public holiday: all hours × hourly rate × holiday multiplier';

  @override
  String get contractNightRule =>
      'Night premium = night hours × hourly rate × rate. Extra pay only—not full wages for those hours. Example: 0.5 means +50% per night hour.';

  @override
  String get contractRateNightHint => 'e.g. 0.5 (+50%)';

  @override
  String contractHourlyAutoCalcHint(
    Object monthly,
    Object divisor,
    Object hourly,
  ) {
    return 'Monthly $monthly ÷ $divisor = hourly $hourly';
  }

  @override
  String get workSystemFullTitle3 => 'Monthly Overtime ｜ Monthly Payroll';

  @override
  String get labelMonthlyStandardHours => 'Monthly standard hours';

  @override
  String get hintMonthlyStandardHours =>
      'Overtime is calculated on hours exceeding this monthly total';

  @override
  String hintMonthlyStandardHoursAuto(int workDays) {
    return 'Default: $workDays work days × 8 hours (weekends and public holidays excluded)';
  }

  @override
  String get hintMonthlyStandardHoursGrid =>
      'Tap a month to set its standard hours. Months without a custom value are calculated as work days (excluding weekends and public holidays) × 8 hours.';

  @override
  String get onboardingSelectTitle => 'Choose Your Pay Type';

  @override
  String get onboardingSkipSetup => 'Set up later';

  @override
  String get onboardingOptionTitle0 => 'Monthly Salary (Fixed Hours)';

  @override
  String get onboardingOptionDesc0 => 'Fixed 8-hour workdays, weekends off';

  @override
  String get onboardingOptionTitle1 =>
      'Monthly Salary (Shift / Variable Hours)';

  @override
  String get onboardingOptionDesc1 =>
      'Flexible schedule; daily hours may exceed 8';

  @override
  String get onboardingOptionTitle2 => 'Hourly or day rate';

  @override
  String get onboardingOptionDesc2 =>
      'Paid by the hour or by the day; track total earnings';

  @override
  String get onboardingOptionTitle3 => 'Monthly Settlement (Flex Time)';

  @override
  String get onboardingOptionDesc3 =>
      'Skip daily overtime; totals hours beyond the monthly cap at month-end';

  @override
  String get onboarding2Title => 'What do you want to record?';

  @override
  String get onboarding2OptionTitle0 => 'Just record \"Overtime Hours\"';

  @override
  String get onboarding2OptionDesc0 =>
      'Great if you don\'t clock in/out and just want to calculate overtime pay quickly.';

  @override
  String get onboarding2OptionTitle1 => 'Record \"Clock-in / Clock-out\"';

  @override
  String get onboarding2OptionDesc1 =>
      'Auto-calculates total hours and overtime. Perfect for matching time-clock records.';

  @override
  String get onboarding2OptionTitle2 => 'Record \"Daily Total Hours\"';

  @override
  String get onboarding2OptionDesc2 =>
      'Just enter how many hours you worked today. Great for shift workers or quick logging.';

  @override
  String get labelFormulaShort => 'Formula:';

  @override
  String get labelDescriptionShort => 'Summary:';

  @override
  String get msgSaveSuccessShort => 'Saved';

  @override
  String get labelFixedAmount => 'Fixed amount';

  @override
  String get labelPercentOfHourly => 'Percent of hourly';

  @override
  String get labelSelectDeductionMode => 'Select deduction mode';

  @override
  String get hintDeductionFormula => 'Percent × Hourly = Deduction per hour';

  @override
  String get hintDeductionPerHour =>
      'Shows per-hour deduction; total = hours × rate.';

  @override
  String get labelCustomLeaveTypes => 'Custom leave types';

  @override
  String get btnAddCustomLeaveType => 'Add leave type';

  @override
  String get dialogAddCustomLeaveTypeTitle => 'Add leave type';

  @override
  String get labelLeaveTypeName => 'Leave type name';

  @override
  String get labelCustomLeavePaid => 'Paid leave (no deduction)';

  @override
  String get labelPaidLeaveShort => 'Paid';

  @override
  String get labelUnpaidLeaveShort => 'Unpaid';

  @override
  String get hintCustomLeaveTypesEmpty =>
      'Add company leave types, e.g. marriage, bereavement, menstrual leave.';

  @override
  String dialogDeleteCustomLeaveType(String name) {
    return 'Delete leave type \"$name\"? Existing records are kept, but this type can’t be selected again.';
  }

  @override
  String get msgCustomLeaveTypeAdded => 'Leave type added';

  @override
  String get msgCustomLeaveTypeDeleted => 'Leave type deleted';

  @override
  String get msgCustomLeaveTypeNameEmpty => 'Enter a leave type name';

  @override
  String get msgCustomLeaveTypeDuplicate =>
      'A leave type with this name already exists';

  @override
  String get labelDate => 'Date';

  @override
  String get autoPrefillLastRecordToast =>
      'Last work record auto-filled. Turn off in Settings.';

  @override
  String get btnAutofillLastRecord => 'Copy';

  @override
  String get copyLastRecordSuccessToast => 'Last work record copied.';

  @override
  String get copyLastRecordNotFoundToast => 'No previous records found';

  @override
  String get btnClearPrefill => 'Clear';

  @override
  String get dialogAutoPrefillLastRecord => 'Auto-fill Previous Record';

  @override
  String get dialogSubtitleAutoPrefillLastRecord =>
      'When adding a work record, automatically fill in the most recent work record from the past 14 days.';

  @override
  String dialogSubtitleOvertimeByEndTime(String time) {
    return 'Clock-out $time. Time after this counts as overtime.';
  }

  @override
  String get labelExportFields => 'Export Fields';

  @override
  String exportSelectedFieldCount(Object count) {
    return '$count field(s) selected';
  }

  @override
  String displayMonthlySalary(Object symbol, Object value) {
    return 'Monthly: $symbol$value';
  }

  @override
  String get hintCustomHours => 'Custom hours';

  @override
  String get errorRequiredHoursPositive => 'Please enter a positive number';

  @override
  String get labelNoWorkRecords => 'No work records';

  @override
  String displayOvertimeFee(Object amount) {
    return 'Overtime Fee: $amount';
  }

  @override
  String displayHourlySalary(Object symbol, Object value) {
    return 'Hourly: $symbol$value/h';
  }

  @override
  String get labelStandardHours => 'Standard Hours';

  @override
  String get labelActualHours => 'Actual Hours';

  @override
  String get labelMonthlyQuotaExcess => 'Over quota';

  @override
  String get hintThresholdQuotaExcess =>
      'Actual hours minus the monthly standard hours.';

  @override
  String get labelThresholdPremiumBreakdown => 'Premium breakdown';

  @override
  String get hintThresholdPremiumNote =>
      'Holiday and night premiums are calculated separately from the excess above; the same hours are not counted twice.';

  @override
  String get labelNoThresholdPremiumData =>
      'No premium breakdown for this period';

  @override
  String get labelSalaryBreakdownTitle => 'Pay breakdown';

  @override
  String get hintSalaryBreakdown =>
      'Enter amounts matching your payslip or employment contract.';

  @override
  String get hintHourlySalaryUsage =>
      'Used to calculate premium pay. You can edit manually.';

  @override
  String get labelColumnItem => 'Item';

  @override
  String get labelColumnHours => 'Hours';

  @override
  String get labelColumnAmount => 'Amount';

  @override
  String get dialogRatingTitle => 'Enjoying EasySalary?';

  @override
  String get dialogRatingMessage => 'Your feedback helps us improve.';

  @override
  String get btnRatingLater => 'Maybe later';

  @override
  String get btnRatingRate => '👍 Love it';

  @override
  String get btnRatingFeedback => '💬 Feedback';

  @override
  String get weeklyHolidayAllowanceName => 'Weekly Holiday Allowance';

  @override
  String weeklyHolidayAllowanceDetailTitle(Object name, Object jobName) {
    return '$name ($jobName)';
  }

  @override
  String get labelCalculationMethod => 'Calculation Method';

  @override
  String get labelWeeklyBreakdown => 'Weekly Breakdown';

  @override
  String get labelWeekPeriod => 'Week';

  @override
  String get labelAttendanceDays => 'Days Worked';

  @override
  String get labelEligibleWeekCount => 'Eligible Weeks';

  @override
  String get suffixWeekUnit => ' wk';

  @override
  String get labelTotalAmount => 'Total';

  @override
  String weeklyHolidayAllowanceFormulaLine(
    Object name,
    Object hours,
    Object days,
    Object hourlyWage,
    Object dailyHours,
    Object weeklyAmount,
  ) {
    return '$name = (weekly ${hours}h ÷ $days days) × $hourlyWage\n= ${dailyHours}h × $hourlyWage = $weeklyAmount';
  }

  @override
  String weeklyHolidayAllowanceAttendanceDays(Object actual, Object required) {
    return '$actual/$required days';
  }

  @override
  String get weeklyHolidayAllowanceWorkDaysLabel =>
      'Contracted work days (weekly)';

  @override
  String get weeklyHolidayAllowanceHoursLabel => 'Contracted hours (weekly)';

  @override
  String get suffixWorkDayUnit => ' days';

  @override
  String get workSystemDescription0Id =>
      'Record overtime hours only; tiered rates per Indonesian PP 35/2021.';

  @override
  String get workSystemDescription1Id =>
      'Hourly or day rate; weekday 1.5/2.0 and rest/holiday 2/3/4 tiers after required hours.';

  @override
  String get workSystemDescription2Id =>
      'Record all hours; OT tiers by day type using required hours from the dialog.';

  @override
  String get workSystemDescription0Sg =>
      'Record overtime only; Singapore MOM rest-day day-salary tiers and 1.5× OT.';

  @override
  String get workSystemDescription1Sg =>
      'Hourly or day rate: weekday 1.5× beyond required hours; rest day day-salary tiers; public holiday = hours worked + extra 1 day salary + OT beyond required hours.';

  @override
  String get workSystemDescription2Sg =>
      'Record all hours; OT/premium by working day, rest day, or public holiday using required hours.';

  @override
  String get workSystemDescription0Us =>
      'OT-only. Nonexempt FLSA Federal or California overtime rules.';

  @override
  String get workSystemDescription1Us =>
      'Hourly or day rate. Federal weekly 40h OT or California daily/7th-day/weekly rules.';

  @override
  String get workSystemDescription2Us =>
      'Record all hours; overtime by selected US rules (Federal or California).';

  @override
  String get aiAssistantTitle => 'AI Assistant';

  @override
  String get aiAssistantGreetingOt =>
      'Hi, I\'m the EasySalary assistant.\nTry: “OT 2 hours today”, “how much OT this month?”, “how does rest-day OT work?”';

  @override
  String get aiAssistantGreetingFull =>
      'Hi, I\'m the EasySalary assistant.\nTry: “worked 11 hours today”, “how much OT this month?”, “how does rest-day OT work?”';

  @override
  String get aiAssistantGreetingHourly =>
      'Hi, I\'m the EasySalary assistant.\nTry: “worked 6 hours today”, “how much did I earn this month?”, “how does rest-day OT work?”';

  @override
  String get aiModeText => 'Text';

  @override
  String get aiModeVoice => 'Voice';

  @override
  String get aiInputHintOt => 'Log OT, check this month, ask rules…';

  @override
  String get aiInputHintFull => 'Log hours, check OT, ask rules…';

  @override
  String get aiInputHintHourly => 'Log hours, check pay, ask rules…';

  @override
  String get aiVoiceTapToSpeak => 'Hold to talk';

  @override
  String get aiVoiceStop => 'Release to send';

  @override
  String get aiVoiceTranscribing => 'Recognizing…';

  @override
  String get aiVoiceSending => 'Sending…';

  @override
  String aiRequestFailed(Object error) {
    return 'Request failed: $error';
  }

  @override
  String get aiEmptyReply =>
      'I couldn\'t generate a reply. Please try rephrasing.';

  @override
  String get aiProcessedOk => 'Done.';

  @override
  String get aiSpeechUnavailable =>
      'Microphone permission is required for voice input. Enable it in system settings, or use text.';

  @override
  String get aiVoiceEmpty => 'Couldn\'t catch that. Try again, or use text.';

  @override
  String aiInputTooLong(int max) {
    return 'Message too long (max $max characters).';
  }

  @override
  String get aiErrorAppCheck =>
      'App Check failed. Register this device\'s debug token in Firebase Console.';

  @override
  String get aiErrorTimeout =>
      'AI request timed out. Check network and try again.';

  @override
  String get aiErrorRateLimit =>
      'Too many App Check attempts. Wait 5–10 minutes before retrying.';

  @override
  String get aiErrorFirebaseTimeout =>
      'Firebase init timed out. Check network and App Check, then retry.';

  @override
  String aiErrorDailyLimit(int limit) {
    return 'Daily AI limit reached ($limit messages). Try again tomorrow, or use manual entry.';
  }

  @override
  String get aiChatHistory => 'Chat history';

  @override
  String get aiChatNew => 'New chat';

  @override
  String get aiChatEmpty => 'No conversations yet.\nTap New chat to start.';

  @override
  String get aiChatUntitled => 'Untitled chat';

  @override
  String get aiChatDeleteTitle => 'Delete chat?';

  @override
  String get aiChatDeleteContent =>
      'This conversation will be removed from this device.';

  @override
  String aiChatMessageCount(int count) {
    return '$count messages';
  }

  @override
  String get schedulePageTitle => 'Schedule';

  @override
  String get scheduleManagementTitle => 'Schedule Management';

  @override
  String get workPatternFixed => 'Fixed schedule';

  @override
  String get workPatternRoster => 'Shift roster';

  @override
  String get scheduleShiftTypes => 'Shifts';

  @override
  String get scheduleNoRule =>
      'No schedule yet. Repeat every few days, or set each weekday.';

  @override
  String get scheduleSetCycle => 'Every few days';

  @override
  String get scheduleSetWeekdays => 'By weekday';

  @override
  String scheduleCycleSummary(int work, int rest) {
    return '$work on, $rest off';
  }

  @override
  String get scheduleWeekdaySummary => 'Same weekdays each week';

  @override
  String schedulePlannedHoursValue(String hours) {
    return '$hours h on workdays';
  }

  @override
  String get scheduleStartDate => 'Start date';

  @override
  String get scheduleWorkDays => 'Work days';

  @override
  String get scheduleRestDays => 'Rest days';

  @override
  String get schedulePlannedHours => 'Required hours';

  @override
  String get scheduleRestMark => 'Off';

  @override
  String get scheduleHolidayMark => 'Hol';

  @override
  String get scheduleHolidayNote =>
      'Public holiday. The shift stays on this day.';

  @override
  String get scheduleSkipHolidays => 'Skip public holidays';

  @override
  String get scheduleSkipHolidaysHint =>
      'That day is off. Later shifts move forward.';

  @override
  String get scheduleHolidaySkipNote =>
      'Public holiday. This day is off and later shifts move forward.';

  @override
  String get scheduleEditDay => 'Edit this day';

  @override
  String get scheduleFollowRule => 'Use the rule';

  @override
  String get scheduleMarkRest => 'Rest this day';

  @override
  String get scheduleClearDay => 'Clear this day';

  @override
  String get scheduleThisDayEmpty => 'Nothing scheduled';

  @override
  String get scheduleThisDayRest => 'Rest';

  @override
  String get scheduleSave => 'Save';

  @override
  String get schedulePickWeekday => 'Pick at least one day';

  @override
  String scheduleCycleDay(int day) {
    return 'Day $day';
  }

  @override
  String get scheduleEndDate => 'End date';

  @override
  String get scheduleNoEnd => 'Keep repeating';

  @override
  String get scheduleThisMonth => 'This month';

  @override
  String get scheduleThisWeek => 'This week';

  @override
  String get scheduleDeleteSegment => 'Delete this schedule';

  @override
  String get scheduleAddShift => 'Add another shift';

  @override
  String get scheduleRemoveShift => 'Remove this shift';

  @override
  String get scheduleSecondShift => 'Second shift';
}
