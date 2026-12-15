// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => '薪水算算老闆版';

  @override
  String get tabHome => '首页';

  @override
  String get tabClockIn => '打卡';

  @override
  String get tabMine => '我的';

  @override
  String get btnAddOvertime => '加班';

  @override
  String get btnAddRecord => '记工时';

  @override
  String get btnAddHours => '工时';

  @override
  String get labelNetSalary => '到手工资';

  @override
  String get labelWorkHours => '工作时长';

  @override
  String get labelWorkIncome => '预计收入';

  @override
  String get actionCalendar => '日历';

  @override
  String get actionExport => '导出';

  @override
  String get actionBackup => '备份数据';

  @override
  String get actionStatistics => '统计';

  @override
  String get sectionTodayRecords => '今日记录';

  @override
  String get emptyTodayRecords => '今日暂无记录，点击添加。';

  @override
  String get emptyTodayRecordsTitle => '今日暂无记录。';

  @override
  String get emptyTodayRecordsHint => '点击开始记工时';

  @override
  String get dialogDeleteTitle => '确认删除';

  @override
  String get dialogDeleteContent => '确定要删除这条记录吗？';

  @override
  String get btnCancel => '取消';

  @override
  String get btnDelete => '删除';

  @override
  String get btnConfirm => '确认';

  @override
  String get btnStart => '开始';

  @override
  String get splashTagline => '简单记工时，精准算薪水';

  @override
  String get splashAgreeText => '点击「开始」即代表您同意';

  @override
  String get loginAgreePrefix => '注册或登录即表示您同意本程序的';

  @override
  String get loginAgreeAnd => '与';

  @override
  String get splashPrivacyPolicy => '隐私政策';

  @override
  String get labelJobFilter => '工作筛选：';

  @override
  String get labelAllJobs => '全部工作';

  @override
  String get labelSelectColor => '选择颜色';

  @override
  String get labelRecordColorHint => '选择一个颜色用于标记此记录，会同步体现在日历中。';

  @override
  String get btnLogin => '去登录';

  @override
  String get msgBackupStarted => '开始备份...';

  @override
  String get msgBackupCompleted => '备份完成';

  @override
  String msgBackupFailed(Object error) {
    return '备份失败: $error';
  }

  @override
  String msgManualBackupSuccess(Object count) {
    return '备份成功 $count 条';
  }

  @override
  String get msgBackupNothingPending => '没有需要备份的';

  @override
  String get labelLocating => '定位中...';

  @override
  String get labelLocationUnknownPermission => '未知(无权限)';

  @override
  String get labelLocationUnknown => '未知';

  @override
  String get msgClockInSuccess => '上班打卡成功';

  @override
  String get msgClockInBeforeClockOut => '请先完成上班打卡';

  @override
  String get msgClockOutSuccess => '下班打卡成功';

  @override
  String get msgUpdateClockInFailed => '下班打卡后无法更新上班打卡时间';

  @override
  String get msgUpdateClockInSuccess => '上班打卡时间已更新';

  @override
  String get msgUpdateClockOutSuccess => '下班打卡时间已更新';

  @override
  String msgClockOutSuccessWithHours(Object hours) {
    return '下班成功，工时：$hours';
  }

  @override
  String msgUpdateClockOutSuccessWithHours(Object hours) {
    return '已更新，工时：$hours';
  }

  @override
  String get msgPleaseClockInFirst => '请先进行上班打卡';

  @override
  String get msgUndoClockOutNoMatch => '未找到对应打卡记录，下班状态已清除，请到日历中核对或删除记录';

  @override
  String msgJobWorkHours(Object job, Object hours) {
    return '$job工作$hours';
  }

  @override
  String get msgPleaseAddJobFirst => '请先添加工作项目';

  @override
  String get msgPleaseSetHourlyBase => '请先设置时薪基础';

  @override
  String get msgPleaseSetSalary => '请先设置薪资';

  @override
  String msgSaveFailed(Object error) {
    return '保存失败：$error';
  }

  @override
  String get labelPleaseSelectJob => '请选择工作';

  @override
  String get labelPleaseSetCompanyName => '请先设置公司名称';

  @override
  String get labelJobDefault => '工作';

  @override
  String get btnUpdateClock => '更新打卡';

  @override
  String get labelNotClocked => '未打卡';

  @override
  String msgClockedAt(Object time) {
    return '$time已打卡';
  }

  @override
  String get btnClockIn => '上班打卡';

  @override
  String get btnClockOut => '下班打卡';

  @override
  String get btnClocked => '已打卡';

  @override
  String get incompletePunchBannerTitle => '未完成打卡';

  @override
  String incompletePunchBannerMessage(String date, String time) {
    return '$date $time 已上班，尚未下班';
  }

  @override
  String get btnMakeUpClockOut => '补打下班';

  @override
  String get btnClockOutNow => '立即下班';

  @override
  String get btnDismissIncompletePunch => '放弃';

  @override
  String get dialogDismissIncompleteTitle => '放弃此次打卡？';

  @override
  String get dialogDismissIncompleteContent => '将清除该日的上班打卡记录，且不会记入工时。';

  @override
  String get notificationIncompletePunchTitle => '尚有未完成打卡';

  @override
  String notificationIncompletePunchBody(String date, String time) {
    return '$date $time 已上班，请补打下班';
  }

  @override
  String get labelLoginClick => '点击登录';

  @override
  String get labelGuestMode => '游客模式';

  @override
  String get labelClickAvatarLogin => '登录账户以同步数据';

  @override
  String get labelDataEncryptionOn => '数据加密保护已开启';

  @override
  String get labelUser => '用户';

  @override
  String get labelNotLoggedIn => '未登录';

  @override
  String get labelClockIn => '上班';

  @override
  String get labelClockOut => '下班';

  @override
  String get notificationClockInTitle => '早安！记得打卡上班喔';

  @override
  String get notificationClockInBody => '开启活力的一天，别忘了打卡纪录出勤！';

  @override
  String get notificationClockOutTitle => '辛苦了！下班记得打卡';

  @override
  String get notificationClockOutBody => '忙完就快点回家休息，别忘了打卡再走喔！';

  @override
  String notificationShiftClockInTitle(String shift) {
    return '「$shift」上班打卡提醒';
  }

  @override
  String notificationShiftClockOutTitle(String shift) {
    return '「$shift」下班打卡提醒';
  }

  @override
  String get notificationWorkHoursTitle => '工时纪录提醒';

  @override
  String get notificationWorkHoursBody => '记得记录今天的工时哦！';

  @override
  String get msgLogout => '已退出登录';

  @override
  String get menuDeleteAccount => '删除账号';

  @override
  String get dialogDeleteAccountTitle => '删除账号';

  @override
  String get dialogDeleteAccountContent => '此操作不可恢复。您的账号及云端备份数据将被永久删除，请确认是否继续？';

  @override
  String get msgDeleteAccountSuccess => '账号已删除';

  @override
  String msgDeleteAccountFailed(Object error) {
    return '删除失败：$error';
  }

  @override
  String get msgDeleteAccountReauthRequired => '为了账号安全，请先退出并重新登录后再删除账号';

  @override
  String get btnDeleteAccountConfirm => '确认删除';

  @override
  String get dialogLogoutTitle => '确认退出登录';

  @override
  String get dialogLogoutContent => '确定要退出当前账号吗？';

  @override
  String get msgLoginRequired => '请先登录';

  @override
  String msgInviteShare(Object inviteCode) {
    return '我在使用记加班App，邀请你一起来用！注册填写我的邀请码：$inviteCode，即可获得VIP特权！';
  }

  @override
  String get dialogInviteCodeTitle => '输入邀请码';

  @override
  String get inputInviteCodeHint => '请输入好友的邀请码';

  @override
  String get msgInviteCodeSuccess => '邀请码兑换成功！';

  @override
  String get msgInviteCodeFailed => '兑换失败，请检查邀请码或是否已兑换';

  @override
  String get btnLogout => '退出登录';

  @override
  String get btnLoginImmediately => '立即登录';

  @override
  String get menuVipStatus => '专业版状态';

  @override
  String get labelActivated => '已开通';

  @override
  String get labelNotActivated => '未开通';

  @override
  String menuPro(String appName) {
    return '$appName专业版';
  }

  @override
  String get proPaywallTitle => '升级专业版';

  @override
  String proPaywallHeadline(String appName) {
    return '升级$appName专业版';
  }

  @override
  String get proPaywallSubtitle => '自动备份、云端恢复、报表导出。';

  @override
  String proSaveBadge(int percent) {
    return '省 $percent%';
  }

  @override
  String proYearlyPerMonthHint(String price) {
    return '约合 $price/月';
  }

  @override
  String proMonthlyBilledHint(String price) {
    return '每月 $price';
  }

  @override
  String get proLinkTerms => '服务条款';

  @override
  String get proLinkPrivacy => '隐私政策';

  @override
  String get proFeatureAi => 'AI 助理每日可用次数更多';

  @override
  String get proFeatureBackup => '自动备份数据到云端';

  @override
  String get proFeatureRestore => '从云端恢复数据';

  @override
  String get proFeatureExport => '导出工时与薪资报表';

  @override
  String get proSubscribeMonthly => '连续包月';

  @override
  String get proSubscribeYearly => '连续包年';

  @override
  String get proSubscribeLifetime => '永久买断';

  @override
  String get proManageSubscription => '管理订阅';

  @override
  String get proLifetimeOwnedCta => '完成';

  @override
  String get proActiveHeadline => '您已开通专业版';

  @override
  String proActiveLead(String store) {
    return '以下功能已可用。如需取消或更换方案，请前往 $store 设置。';
  }

  @override
  String get proActiveLeadLifetime => '您已一次买断专业版，以下功能已永久可用。';

  @override
  String get proBenefitsTitle => '专业版权益';

  @override
  String get proPlansTitle => '选择方案';

  @override
  String get proUpgradeCta => '立即升级';

  @override
  String get proRestorePurchases => '恢复购买';

  @override
  String get proRestoreSuccess => '专业版已恢复';

  @override
  String get proRestoreNothing => '未找到可恢复的购买记录';

  @override
  String get proPurchaseSuccess => '专业版已开通';

  @override
  String get proPurchaseFailed => '购买失败，请稍后重试';

  @override
  String get proOfferingsUnavailable => '暂时无法获取订阅方案，请稍后重试';

  @override
  String get proNotConfigured => '暂时无法完成购买，请稍后重试';

  @override
  String proLegalNote(String store) {
    return '费用将通过 $store 收取并自动续订，可随时在 $store 设置中取消。';
  }

  @override
  String get proAiQuotaExceeded => '今日 AI 次数已用完。升级专业版可提升每日可用次数。';

  @override
  String get proAutoBackupNeedsPro => '自动备份为专业版功能，「立即备份」仍可免费使用。';

  @override
  String get proCloudRestoreNeedsPro => '从云端恢复为专业版功能。';

  @override
  String get proBadgeLabel => '专业版';

  @override
  String get exportFormatCsv => 'CSV';

  @override
  String get exportFormatPdf => 'PDF 报表';

  @override
  String get exportPdfTitle => '工时报表';

  @override
  String get menuAutoBackup => '自动备份';

  @override
  String get msgLoginRequiredBackup => '请先登录账号';

  @override
  String get menuBackupNow => '立即备份';

  @override
  String labelUnsyncedItems(Object count) {
    return '$count 条数据待备份';
  }

  @override
  String get labelAllBackedUp => '已全部备份';

  @override
  String get menuRestoreFromCloud => '恢复云端记录';

  @override
  String get dialogSyncCloudTitle => '同步云端数据';

  @override
  String get dialogSyncCloudDesc =>
      '系统将自动整合多设备记录，确保您的数据更新至最新状态；此过程会保留您当前的本地修改，不会进行覆盖。';

  @override
  String get labelSyncProgress => '同步进度';

  @override
  String get msgSyncCompleted => '同步完成';

  @override
  String msgSyncCompletedWithCounts(Object workRecords) {
    return '已恢复 $workRecords 条工时记录。';
  }

  @override
  String msgSyncFailed(Object error) {
    return '同步失败：$error';
  }

  @override
  String get btnSyncNow => '立即同步';

  @override
  String get msgLoginRequiredBackupNow => '请先登录账号以备份数据';

  @override
  String menuInvite(Object count) {
    return '邀请好友 (已邀请 $count 人)';
  }

  @override
  String get menuInviteSubtitle => '邀请新用户注册，双方均可获得VIP时长';

  @override
  String get menuInputInviteCode => '输入邀请码';

  @override
  String get menuSettings => '设置';

  @override
  String get menuAbout => '关于应用';

  @override
  String get menuShareApp => '分享 App';

  @override
  String get msgShareApp => '最近用「薪水算算」记工时、算薪水，真的方便很多！加班费、薪资直接算，推荐你也试试看～';

  @override
  String get menuFeedback => '意见反馈';

  @override
  String get menuRateApp => '给我们评分 ⭐⭐⭐⭐⭐';

  @override
  String get export_header_shift => '排班';

  @override
  String get export_header_normal_wage => '正常工资';

  @override
  String get export_header_leave_deduction => '请假扣减金额';

  @override
  String get export_header_leave_duration_hours => '请假时长(小时)';

  @override
  String get export_header_work_day_type => '工作日类型';

  @override
  String get export_header_is_emergency => '是否紧急出勤';

  @override
  String get export_header_late_night_duration => '深夜时长(小时)';

  @override
  String get export_header_late_night_wage => '深夜津贴';

  @override
  String get export_dialog_select_fields => '选择导出字段';

  @override
  String get export_dialog_section_basic => '基础字段';

  @override
  String get export_dialog_section_income => '收入相关';

  @override
  String get export_dialog_section_leave => '请假与类型';

  @override
  String get export_error_file_not_exists => '文件已不存在';

  @override
  String export_error_cannot_open_file(Object msg) {
    return '无法打开文件：$msg';
  }

  @override
  String get export_error_share_failed => '分享失败';

  @override
  String get export_confirm_delete_title => '删除确认';

  @override
  String export_confirm_delete_content(Object fileName) {
    return '确定要删除这个导出文件吗？\n$fileName';
  }

  @override
  String get export_button_delete => '删除';

  @override
  String get export_error_select_one_field => '至少需要选择一个字段';

  @override
  String get export_history_prev_cycle => '上一周期';

  @override
  String get export_history_next_cycle => '下一周期';

  @override
  String get export_history_title => '导出历史';

  @override
  String get export_button_share => '分享';

  @override
  String labelDeviceId(Object deviceId) {
    return 'Device ID: $deviceId';
  }

  @override
  String get reminderBefore5Min => '上班前5分钟';

  @override
  String get reminderBefore10Min => '上班前10分钟';

  @override
  String get reminderBefore15Min => '上班前15分钟';

  @override
  String get reminderBefore30Min => '上班前30分钟';

  @override
  String get reminderBefore1Hour => '上班前1小时';

  @override
  String get reminderAfter5Min => '下班后5分钟';

  @override
  String get reminderAfter10Min => '下班后10分钟';

  @override
  String get reminderAfter15Min => '下班后15分钟';

  @override
  String get reminderAfter30Min => '下班后30分钟';

  @override
  String get reminderAfter1Hour => '下班后1小时';

  @override
  String get reminderAtClockOutTime => '下班时间';

  @override
  String get dialogSelectReminderTime => '选择提醒时间';

  @override
  String get dialogSelectClockInTime => '选择上班时间';

  @override
  String get dialogSelectClockOutTime => '选择下班时间';

  @override
  String get labelClockInTime => '上班时间';

  @override
  String get labelClockOutTime => '下班时间';

  @override
  String get labelReminderTime => '提醒时间';

  @override
  String msgUrlLaunchFailed(Object url) {
    return '无法打开链接: $url';
  }

  @override
  String get msgCheckingUpdate => '正在检查更新...';

  @override
  String get menuCheckUpdate => '检查更新';

  @override
  String get dialogCheckUpdateTitle => '检查更新';

  @override
  String get msgAppIsLatest => '当前已是最新版本';

  @override
  String get appBarTitleAbout => '关于我们';

  @override
  String get menuTerms => '用户协议';

  @override
  String get menuPrivacy => '隐私政策';

  @override
  String get menuContact => '联系开发者';

  @override
  String get dialogAddHourlyWageTitle => '添加工作';

  @override
  String get dialogEditHourlyWageTitle => '编辑工作';

  @override
  String get labelJobName => '工作名称';

  @override
  String get hintJobName => '请输入工作名称';

  @override
  String get labelHourlyWage => '小时工资';

  @override
  String get emptyHourlyWageJobs => '暂无工作，点击添加';

  @override
  String get hourlyJobReorderHint => '长按并拖曳可调整排序';

  @override
  String get btnAdd => '添加';

  @override
  String get labelAgreedHourlyWage => '约定时薪';

  @override
  String get labelWageModeHourly => '时薪';

  @override
  String get labelWageModeDaily => '日薪';

  @override
  String get labelDailyWage => '日薪';

  @override
  String get labelStandardHoursPerDay => '每日标准工时';

  @override
  String get hintStandardHoursPerDay => '请输入每日标准工时';

  @override
  String get labelDerivedHourlyWage => '换算时薪';

  @override
  String get btnFullAttendance => '做满一天';

  @override
  String get hintDailyWage => '请输入日薪';

  @override
  String get hintAgreedHourlyWage => '请输入约定时薪';

  @override
  String get labelHasAllowance => '是否有加给？';

  @override
  String get labelAllowanceAmount => '其他加给';

  @override
  String get hintAllowanceAmount => '请输入加给金额';

  @override
  String get labelNormalWorkingHours => '当月正常工作时数';

  @override
  String get hintNormalWorkingHours => '请输入正常工作时数';

  @override
  String get labelOvertimeBaseHourlyWage => '加班基准时薪';

  @override
  String get labelYes => '是';

  @override
  String get labelNo => '否';

  @override
  String get suffixHourlySalary => '元/小时';

  @override
  String get dialogSetAttendanceDayTitle => '设置计薪起始日';

  @override
  String get dialogSetAttendanceDayDesc => '薪水周期从每月该日起算';

  @override
  String get hintInputAttendanceDay => '请输入日期 (1-31)';

  @override
  String get suffixDay => '号';

  @override
  String get dialogSetWorkDaysTitle => '设置工作日';

  @override
  String get sectionCurrentWorkSystem => '当前工时制度';

  @override
  String get sectionRelatedSettings => '相关设置';

  @override
  String get settingSalarySettings => '工资设置';

  @override
  String labelBaseSalary(Object salary) {
    return '底薪：$salary元/月';
  }

  @override
  String get labelOvertimeHourlySalary => '加班/小时工资';

  @override
  String get settingAttendanceCycle => '结算周期';

  @override
  String get payPeriodSettingsTitle => '结算周期';

  @override
  String get payPeriodSettingsPageTitle => '结算周期设置';

  @override
  String get payPeriodSalaryCycleTitle => '薪水计算周期';

  @override
  String get payPeriodSalaryCycleDesc => '底薪、津贴、扣款与出勤天数按此周期统计';

  @override
  String get payPeriodOvertimeCycleTitle => '加班费计算周期';

  @override
  String get payPeriodOvertimeCycleDesc => '加班时长与加班费按此周期统计，可与薪水周期不同';

  @override
  String get payPeriodTypeWeekly => '每周';

  @override
  String get payPeriodTypeBiweekly => '每 2 周';

  @override
  String get payPeriodTypeSemiMonthly => '每半月';

  @override
  String get payPeriodTypeMonthly => '每月';

  @override
  String get payPeriodWeekStartLabel => '薪资周期起始日';

  @override
  String get payPeriodBiweeklyAnchorHint => '每 2 周从此日期起算';

  @override
  String get payPeriodSemiMonthlyDesc => '1 号～15 号 / 16 号～月末';

  @override
  String get payPeriodPickBiweeklyAnchor => '选择周期开始日期';

  @override
  String payPeriodPreviewCurrent(Object range) {
    return '薪水周期：$range';
  }

  @override
  String payPeriodSummaryWeekly(Object weekday) {
    return '每周·$weekday起';
  }

  @override
  String payPeriodSummaryBiweekly(Object range) {
    return '每 2 周 $range';
  }

  @override
  String get overtimePayPeriodSplitTitle => '加班费计算周期';

  @override
  String get overtimePayPeriodSplitDesc => '加班费按独立周期统计，可与薪水周期不同';

  @override
  String get overtimePayPeriodStartDesc => '每月几号起算';

  @override
  String overtimePayPeriodPreview(Object range) {
    return '加班费周期：$range';
  }

  @override
  String overtimePayPeriodStatsHint(Object range) {
    return '加班费周期：$range';
  }

  @override
  String get overtimePayPeriodModeSame => '与薪水周期相同';

  @override
  String get overtimePayPeriodModePrevious => '前一个周期';

  @override
  String get overtimePayPeriodModeNext => '后一个周期';

  @override
  String get overtimePayPeriodModeCustom => '自定义（每月指定日期起）';

  @override
  String overtimePayPeriodPreviewSalary(Object range) {
    return '薪水周期：$range';
  }

  @override
  String overtimePayPeriodPreviewOvertime(Object range) {
    return '加班费周期：$range';
  }

  @override
  String labelAttendanceCycleCustom(Object startDay, Object endDay) {
    return '$startDay号-下月$endDay号';
  }

  @override
  String get labelAttendanceCycleDefault => '1号-月末';

  @override
  String get labelAttendanceCyclePickerDefault => '每月1号～月末';

  @override
  String labelAttendanceCyclePickerOption(Object startDay, Object endDay) {
    return '每月$startDay号～下月$endDay号';
  }

  @override
  String get settingMonthlyStandardHours => '月标准工时';

  @override
  String get settingWorkDays => '工作日设置';

  @override
  String get workSystemOvertime => '快速记加班';

  @override
  String get workSystemHourly => '时薪或日薪';

  @override
  String get workSystemComprehensive => '全记录模式';

  @override
  String get workSystemMonthlyThreshold => '月度加班计算';

  @override
  String get appBarTitleWorkSystem => '薪资与工时模式';

  @override
  String get weekdayMon => '周一';

  @override
  String get weekdayTue => '周二';

  @override
  String get weekdayWed => '周三';

  @override
  String get weekdayThu => '周四';

  @override
  String get weekdayFri => '周五';

  @override
  String get weekdaySat => '周六';

  @override
  String get weekdaySun => '周日';

  @override
  String get appBarTitleSalarySettings => '薪资设置';

  @override
  String get labelMonthlySalary => '月薪';

  @override
  String get labelSalaryEffectiveDate => '生效日期';

  @override
  String get appBarTitleSalaryHistory => '薪资履历';

  @override
  String get msgSalaryHistoryEmpty => '暂无薪资履历。保存薪资设置后会显示在这里。';

  @override
  String get dialogDeleteSalaryHistoryContent => '删除后，该生效日将不再参与基本月薪计算。确定删除？';

  @override
  String get hintVoidLaterSalaryHistory =>
      '保存后，比本次生效日更晚的薪资履历会作废，基本月薪以本次为准。\n您的打卡、工时记录不会受影响。';

  @override
  String get labelSalaryHistoryCurrent => '当前生效';

  @override
  String get labelSalaryHistoryVoided => '不再生效';

  @override
  String get btnChangeJob => '换工作';

  @override
  String get appBarTitleNewJobSalarySettings => '新工作薪资设定';

  @override
  String get dialogChangeJobTitle => '换工作';

  @override
  String get dialogChangeJobContent =>
      '将进入新工作设定页，请重新填写公司与薪资。保存后旧工作的打卡与履历会保留，并作为一份新的工作记入履历。';

  @override
  String get labelHourlySalary => '每小时工资';

  @override
  String get labelDeduction => 'Deduction';

  @override
  String get sectionOvertimeSettings => '加班工资设置';

  @override
  String get labelOvertimeMultiplier => '加班倍数：';

  @override
  String get dialogConfirmSaveTitle => '确认保存';

  @override
  String get btnSave => '保存';

  @override
  String get btnSaveChanges => '保存修改';

  @override
  String get msgSaveSuccess => '保存成功';

  @override
  String get overtimeNormal => '平时加班';

  @override
  String get overtimeWeekend => '周末加班';

  @override
  String get overtimeHoliday => '假期加班';

  @override
  String get actionAdd => '添加';

  @override
  String get titleHourlyWage => '小时工资';

  @override
  String get hintInputName => '请输入名称';

  @override
  String get hintInputRate => '请输入金额';

  @override
  String get overtimeNight => '夜间加班';

  @override
  String get overtimeOther => '其他加班';

  @override
  String get labelNormal => '平时';

  @override
  String get labelWeekend => '周末';

  @override
  String get labelHoliday => '假期';

  @override
  String get labelWeekday => '平日';

  @override
  String get labelRestDay => '休息日';

  @override
  String get labelHolidayDay => '休假日';

  @override
  String get labelStatutoryHoliday => '例假日';

  @override
  String get labelWorkDayType => '工作日类型';

  @override
  String get labelNight => '夜间';

  @override
  String get labelOther => '其他';

  @override
  String get suffixMultiplier => '倍';

  @override
  String get currencySymbol => '¥';

  @override
  String get suffixHourlyRate => '¥/h';

  @override
  String get tabOvertimeStats => '加班统计';

  @override
  String get tabMonthlySalary => '薪资明细';

  @override
  String get labelOvertimeIncome => '加班收入';

  @override
  String get labelOvertimeDays => '已加班 (天)';

  @override
  String get labelOvertimeDuration => '已加班 (小时)';

  @override
  String get labelOvertimeDurationDist => '加班时长分布';

  @override
  String get labelSummary => '汇总';

  @override
  String get labelOvertimeOverview => '加班总览';

  @override
  String get overtimeOverviewByDayType => '按日期类型';

  @override
  String get overtimeOverviewByRate => '按倍率';

  @override
  String get labelNoOvertimeData => '本周期暂无加班数据';

  @override
  String get labelOvertimeIncomeAnalysis => '加班收入分析';

  @override
  String get labelNoData => '暂无数据';

  @override
  String get labelBasicItems => '基本项目';

  @override
  String get labelBasicSalary => '基本工资';

  @override
  String get labelOvertimeSalary => '加班工资';

  @override
  String get labelSubsidyItems => '补贴项目';

  @override
  String get btnManageSubsidies => '管理补贴';

  @override
  String get labelDeductionItems => '扣款项目';

  @override
  String get btnManageDeductions => '管理扣款';

  @override
  String get labelNetIncomeMonthly => '本月到手金额 (元)';

  @override
  String get labelTotalIncome => '总收入';

  @override
  String get labelTotalDeduction => '各项扣除：';

  @override
  String get btnImportLastMonthConfig => '导入上一周期配置';

  @override
  String get msgImportLastMonthNoData => '上一周期没有配置数据';

  @override
  String msgImportLastMonthSuccess(int count) {
    return '已导入 $count 个项目';
  }

  @override
  String msgImportLastMonthPartial(int imported, int skipped) {
    return '已导入 $imported 个项目，$skipped 个已存在已跳过';
  }

  @override
  String get msgImportLastMonthAllExists => '所有项目都已存在，无需导入';

  @override
  String msgImportLastMonthFailed(Object error) {
    return '导入失败：$error';
  }

  @override
  String get labelPayableAmount => '应发金额：';

  @override
  String get labelHourlyWorkIncome => '工时计薪';

  @override
  String get btnDeletePermanent => '彻底删除';

  @override
  String dialogEditTitle(Object name) {
    return '编辑 - $name';
  }

  @override
  String get labelItemName => '项目名称';

  @override
  String get btnDeleteItem => '删除此项目';

  @override
  String dialogAddTitle(Object title) {
    return '添加$title项';
  }

  @override
  String btnCustomAdd(Object title) {
    return '自定义添加$title一项';
  }

  @override
  String get tooltipBack => '返回';

  @override
  String get labelWelcomeBack => '欢迎回来';

  @override
  String get labelLoginMethod => '请选择一种方式登录您的账户';

  @override
  String get btnLoginGoogle => '通过 Google 继续';

  @override
  String get btnLoginApple => '通过 Apple 继续';

  @override
  String get btnLoginEmail => '使用邮箱登录/注册';

  @override
  String get titleCreateAccount => '创建账户';

  @override
  String get titleEmailLogin => '邮箱登录';

  @override
  String get labelEmail => '邮箱地址';

  @override
  String get hintEmail => 'name@example.com';

  @override
  String get labelPassword => '密码';

  @override
  String get btnSignUp => '注册';

  @override
  String get btnLoginAction => '登录';

  @override
  String get labelHasAccount => '已有账号？ ';

  @override
  String get labelNoAccount => '没有账号？ ';

  @override
  String get btnGoSignUp => '去注册';

  @override
  String get msgInputEmailPassword => '请输入邮箱和密码';

  @override
  String get titleEmailRegistered => '邮箱已注册';

  @override
  String get contentEmailRegistered =>
      '该邮箱已被注册。\n\n如果您之前使用 Google 或 Apple 登录，请点击对应的登录按钮。\n\n如果是邮箱账号，请直接登录。';

  @override
  String get btnGoEmailLogin => '去邮箱登录';

  @override
  String get msgWeakPassword => '密码太弱，请使用更强的密码';

  @override
  String get btnForgotPassword => '忘记密码？';

  @override
  String get titleForgotPassword => '忘记密码';

  @override
  String get titleEmailSent => '请查收邮件';

  @override
  String get btnResetPassword => '重置密码';

  @override
  String get msgForgotPasswordHint => '输入您的邮箱地址，我们将向您发送密码重置链接';

  @override
  String get msgPasswordResetSent => '密码重置邮件已发送，请查收邮件';

  @override
  String get msgEnterEmailToReset => '请先输入邮箱地址';

  @override
  String get msgInvalidEmail => '邮箱格式不正确';

  @override
  String get msgLoginError => '账号或密码错误。\n提示：如曾使用 Google/Apple 登录，请使用对应按钮。';

  @override
  String get msgUserNotFound => '该邮箱尚未注册，请先注册账号';

  @override
  String get msgWrongPassword => '密码错误，请重新输入';

  @override
  String get msgTooManyRequests => '操作过于频繁，请稍后再试';

  @override
  String get msgUserDisabled => '该账号已被禁用';

  @override
  String get msgLoggingInPleaseWait => '登录中，请稍候...';

  @override
  String msgOperationFailed(Object error) {
    return '操作失败: $error';
  }

  @override
  String get labelDurationOvertime => '加班时长';

  @override
  String get labelDurationWork => '工作时长';

  @override
  String get labelDurationComprehensive => '工时时长';

  @override
  String get labelHourlyMultiplier => '时薪倍数';

  @override
  String get btnConfirmOvertime => '确认加班';

  @override
  String get btnConfirmHourly => '确认记工';

  @override
  String get btnConfirmComprehensive => '确认工时';

  @override
  String titleCustomMultiplier(Object label) {
    return '自定义$label';
  }

  @override
  String get hintMultiplier => '如: 1.25, 2.5...';

  @override
  String get labelStartTime => '开始时间';

  @override
  String get labelEndTime => '结束时间';

  @override
  String get labelRemark => '备注';

  @override
  String get labelTip => '小费';

  @override
  String get dialogSubtitleTip => '控制是否在弹窗中显示小费输入';

  @override
  String get hintEnterTip => '输入小费金额';

  @override
  String get labelClickToEdit => '点击编辑';

  @override
  String labelHourlySalaryValue(Object value) {
    return '时薪: $value';
  }

  @override
  String get hintRemark => '请输入备注信息...';

  @override
  String get labelDateColon => '日期：';

  @override
  String get labelSettlementMultiplierColon => '结算倍薪：';

  @override
  String get msgConfirmSave => '确定要保存以上信息吗？';

  @override
  String get titleConfirmModify => '确认修改';

  @override
  String get labelOvertimeMultiplierSimple => '加班倍数';

  @override
  String get suffixHour => '小时';

  @override
  String get suffixMinute => '分钟';

  @override
  String get appBarTitleSwitchWorkSystem => '切换工时制度';

  @override
  String get dialogSwitchSystemTitle => '切换工时制度';

  @override
  String msgSwitchSystemConfirm(Object title) {
    return '确定要切换到“$title”制度吗？切换后部分计算方式将发生改变。';
  }

  @override
  String msgSwitchSuccess(Object title) {
    return '已成功切换为：$title';
  }

  @override
  String get labelSelected => '选择';

  @override
  String get separatorComma => '、';

  @override
  String get shiftMorning => '早班';

  @override
  String get shiftMid => '中班';

  @override
  String get shiftNight => '晚班';

  @override
  String get shiftDay => '白班';

  @override
  String get shiftOvernight => '夜班';

  @override
  String get shiftRest => '休息';

  @override
  String get sectionLeave => '休假';

  @override
  String get dialogTabOvertime => '记加班';

  @override
  String get dialogTabWorkHours => '记工时';

  @override
  String get leavePaid => '带薪休假';

  @override
  String get leavePersonal => '事假';

  @override
  String get leaveSick => '病假';

  @override
  String get leaveOther => '其他假';

  @override
  String get leaveSpecial => '特别休假';

  @override
  String get leaveCompensatory => '补休';

  @override
  String get labelLeaveManagement => '假期管理';

  @override
  String get labelCompensatoryLeaveBalance => '可用余额';

  @override
  String get labelCompensatoryLeaveConverted => '已兑换';

  @override
  String get labelCompensatoryLeaveUsed => '已使用';

  @override
  String labelCompensatoryLeaveRemainingShort(Object hours) {
    return '剩余 $hours 小时';
  }

  @override
  String labelCompensatoryLeaveHoursValue(Object hours) {
    return '$hours 小时';
  }

  @override
  String get labelCompensatoryConvertRecords => '兑换纪录';

  @override
  String get labelCompensatoryUseRecords => '使用纪录';

  @override
  String get emptyCompensatoryConvertRecords => '尚无兑换纪录';

  @override
  String get emptyCompensatoryUseRecords => '尚无使用纪录';

  @override
  String get btnConvertOvertimeToCompensatory => '从加班兑换';

  @override
  String get titleConvertOvertimeToCompensatory => '加班兑换补休';

  @override
  String labelCompensatoryConvertMonth(Object year, Object month) {
    return '$year 年 $month 月';
  }

  @override
  String get emptyConvertibleOvertime => '本月暂无加班纪录';

  @override
  String labelConvertibleOvertimeHours(Object hours) {
    return '可兑换 $hours 小时';
  }

  @override
  String get hintConvertCompensatoryHours => '兑换时数（最小 0.5 小时）';

  @override
  String get msgCompensatoryConvertMinHalfHour => '兑换最小单位为 0.5 小时';

  @override
  String get msgCompensatoryUseMinOneHour => '补休最小单位为 1 小时';

  @override
  String get msgCompensatoryConvertExceed => '超过该笔加班可兑换时数';

  @override
  String get msgConfirmDeleteCompensatoryConvert => '确定删除这笔兑换？删除后补休余额会减少。';

  @override
  String get msgConfirmDeductOvertimePayAfterConvert =>
      '要重算加班费吗？按兑换后剩下的时数算，加班时长不变。';

  @override
  String labelCompensatoryConvertFromDate(Object date) {
    return '来自加班 $date';
  }

  @override
  String get labelSpecialLeaveQuota => '年度额度';

  @override
  String get hintSpecialLeaveQuotaDays => '请输入天数，如 7 或 7.5';

  @override
  String labelSpecialLeaveYear(Object year) {
    return '$year 年';
  }

  @override
  String get labelSpecialLeaveUsed => '已使用';

  @override
  String get labelSpecialLeaveRemaining => '剩余';

  @override
  String labelSpecialLeaveRemainingShort(Object days) {
    return '剩余 $days 天';
  }

  @override
  String labelSpecialLeaveDaysValue(Object days) {
    return '$days 天';
  }

  @override
  String get labelSpecialLeaveRecords => '使用纪录';

  @override
  String get emptySpecialLeaveRecords => '尚无特别休假纪录';

  @override
  String get msgSpecialLeaveMinHalfDay => '特别休假最小单位为 0.5 天（4 小时）';

  @override
  String get actionEdit => '编辑';

  @override
  String get actionDelete => '删除';

  @override
  String get msgNoDataToday => '今日暂无数据。';

  @override
  String get symbolColon => '：';

  @override
  String hourlyWorkHoursWage(Object hours) {
    return '工作$hours小时，工资：';
  }

  @override
  String hourlyOvertimeHoursFee(Object hours) {
    return '加班$hours小时，加班费：';
  }

  @override
  String get msgConfirmSaveDeduction => '确定要保存当前的扣款项配置吗？';

  @override
  String dialogDeleteContentDeductionItem(Object name) {
    return '确定要删除扣款项“$name”吗？删除后不会再出现在列表里。';
  }

  @override
  String dialogDeleteContentAllowanceItem(Object name) {
    return '确定要删除津贴“$name”吗？删除后不会再出现在列表里。';
  }

  @override
  String get msgItemDeleted => '已删除';

  @override
  String get allowanceTierModeTitle => '发放规则';

  @override
  String get allowanceTierModeSingle => '单一条件';

  @override
  String get allowanceTierModeLadder => '多档条件，只发最高一档';

  @override
  String get allowanceTierModeHint =>
      '例：满 2 小时 50、满 3 小时 100；当天 3 小时只发 100，不加总。';

  @override
  String get allowanceTierAdd => '新增一档';

  @override
  String get allowanceTierHoursLabel => '满';

  @override
  String get allowanceTierAmountLabel => '金额';

  @override
  String get allowanceMsgInputValidTier => '请把每一档的时数和金额都填完整';

  @override
  String get allowanceMsgDuplicateTierHours => '各档的时数条件不能重复';

  @override
  String allowanceTierDetailTitle(Object name) {
    return '$name 明细';
  }

  @override
  String get allowanceTierDetailEmpty => '这个周期还没有符合条件的日期';

  @override
  String allowanceTierDetailRow(Object hours, Object threshold) {
    return '实际 $hours 小时（≥$threshold）';
  }

  @override
  String get allowanceTierDetailTotal => '合计';

  @override
  String allowanceHourlyDetailSummary(Object rate, Object hours) {
    return '单价 $rate × 合计 $hours 小时';
  }

  @override
  String allowanceHourlyDetailNotMet(Object hours, Object threshold) {
    return '合计 $hours 小时，未满 $threshold 小时';
  }

  @override
  String allowanceHourlyDetailDayHours(Object hours) {
    return '$hours 小时';
  }

  @override
  String get labelDeductionAmount => '扣款金额';

  @override
  String get suffixYuan => '元';

  @override
  String get dialogTitleAddCustomItem => '自定义添加项';

  @override
  String get hintEnterItemName => '请输入项目名称';

  @override
  String get hintEnterAmount => '请输入金额';

  @override
  String get appBarTitleDeductionItems => '扣款项';

  @override
  String labelAmountMoney(Object amount) {
    return '金额: ¥$amount';
  }

  @override
  String get btnAddCustomItem => '自定义添加一项';

  @override
  String get monthJan => '一月';

  @override
  String get monthFeb => '二月';

  @override
  String get monthMar => '三月';

  @override
  String get monthApr => '四月';

  @override
  String get monthMay => '五月';

  @override
  String get monthJun => '六月';

  @override
  String get monthJul => '七月';

  @override
  String get monthAug => '八月';

  @override
  String get monthSep => '九月';

  @override
  String get monthOct => '十月';

  @override
  String get monthNov => '十一月';

  @override
  String get monthDec => '十二月';

  @override
  String get titleStandardHoursSetting => '标准工时设置';

  @override
  String get actionSet => '设置';

  @override
  String get shortWeekdaySun => '日';

  @override
  String get shortWeekdayMon => '一';

  @override
  String get shortWeekdayTue => '二';

  @override
  String get shortWeekdayWed => '三';

  @override
  String get shortWeekdayThu => '四';

  @override
  String get shortWeekdayFri => '五';

  @override
  String get shortWeekdaySat => '六';

  @override
  String get titleSelectWorkSystem => '薪资与工时模式';

  @override
  String get settingsWorkHourMode => '工时模式';

  @override
  String get settingsSalaryRelated => '工作与薪资';

  @override
  String get labelWage => '工资';

  @override
  String get labelOvertimeWage => '加班费';

  @override
  String get labelTotalIncomeSimple => '总收入';

  @override
  String get menuLanguage => '语言设置';

  @override
  String get menuCountry => '国家/地区';

  @override
  String get areaTaiwan => '台湾';

  @override
  String get areaJapan => '日本';

  @override
  String get areaKorea => '韩国';

  @override
  String get areaHongkong => '香港';

  @override
  String get languageEn => 'English';

  @override
  String get languageZh => '简体中文';

  @override
  String get languageZhHant => '繁体中文';

  @override
  String get languageJa => '日本語';

  @override
  String get languageKo => '한국어';

  @override
  String get appBarTitleLanguage => '语言设置';

  @override
  String get appBarTitleCountry => '国家/地区';

  @override
  String get appBarTitleExport => '导出数据';

  @override
  String get labelExportRange => '导出范围';

  @override
  String get labelStartDate => '开始日期';

  @override
  String get labelEndDate => '结束日期';

  @override
  String get viewRangePickerTitle => '选择查看区间';

  @override
  String get viewRangeResetPayPeriod => '恢复结算周期';

  @override
  String get viewRangeCustomHint => '临时查看，不影响发薪周期；补贴与到手工资请切回结算周期查看。';

  @override
  String hintMidCycleMonthlySalary(Object date, Object salary) {
    return '本周期自 $date 起使用新月薪 $salary';
  }

  @override
  String get msgExportSuccess => '导出成功';

  @override
  String get msgNoDataToExport => '暂无数据可导出';

  @override
  String get btnSaveToLocal => '保存到本地';

  @override
  String msgFileSaved(Object path) {
    return '文件已保存至: $path';
  }

  @override
  String get calendarTotalHours => '总工时';

  @override
  String get calendarOvertimeHours => '加班工时';

  @override
  String get calendarOvertimeIncome => '加班收入';

  @override
  String get calendarOvertimeDetail => '加班明细';

  @override
  String get calendarMonthHours => '本月工时';

  @override
  String get calendarMonthIncome => '本月收入';

  @override
  String get calendarPeriodHoursWeekly => '本周工时';

  @override
  String get calendarPeriodHoursBiweekly => '双周工时';

  @override
  String get calendarPeriodHoursSemiMonthly => '半月工时';

  @override
  String get calendarPeriodIncomeWeekly => '本周收入';

  @override
  String get calendarPeriodIncomeBiweekly => '双周收入';

  @override
  String get calendarPeriodIncomeSemiMonthly => '半月收入';

  @override
  String get labelNetIncomeWeekly => '本周到手金额';

  @override
  String get labelNetIncomeBiweekly => '双周到手金额';

  @override
  String get labelNetIncomeSemiMonthly => '半月到手金额';

  @override
  String get btnViewDetail => '查看明细';

  @override
  String get calendarShortRest => '休';

  @override
  String get labelLeaveShort => '假';

  @override
  String get labelPartTime => '兼职';

  @override
  String formatHoursMinutes(Object h, Object m) {
    return '$h小时$m分钟';
  }

  @override
  String formatHoursOnly(Object h) {
    return '$h小时';
  }

  @override
  String get formatZeroHours => '0小时0分钟';

  @override
  String get btnAddRecordShort => '补记录';

  @override
  String get dialogSelectShift => '选择排班';

  @override
  String get labelIncome => '收入';

  @override
  String get labelIncomeDetail => '收入明细';

  @override
  String get btnReset => '重置';

  @override
  String get hintClickToSelect => '点击选择';

  @override
  String get allowanceSaveSuccess => '保存成功';

  @override
  String allowanceTitleEdit(Object item) {
    return '$item编辑';
  }

  @override
  String get allowancePayoutTypeAllowance => '发放方式';

  @override
  String get allowancePayoutTypeDeduction => '扣除方式';

  @override
  String get allowanceMonthly => '按月';

  @override
  String get allowanceDaily => '按日';

  @override
  String get allowanceHourly => '按小时';

  @override
  String get allowancePayoutHintMonthly => '每月发一笔固定金额；可设「出勤满几天」才发放。';

  @override
  String get allowancePayoutHintDaily => '按天计费；可设某类日出勤且当天时数达标才发。';

  @override
  String get allowancePayoutHintHourly => '单价 × 统计时数；可设时数达标后才发放。';

  @override
  String get allowancePayoutHintDeductionMonthly => '每月扣除一笔；可按固定金额或比例计算。';

  @override
  String get allowancePayoutHintDeductionDaily => '按天扣除；可自动或手动填写天数。';

  @override
  String get allowanceSuffixMonthly => '元/月';

  @override
  String get allowanceSuffixDaily => '元/日';

  @override
  String get allowanceSuffixHourly => '元/小时';

  @override
  String get allowanceHoursSource => '统计时数';

  @override
  String get allowanceHoursOvertime => '加班时数';

  @override
  String get allowanceHoursLateNight => '夜班时数';

  @override
  String get allowanceHoursTotal => '工作时数';

  @override
  String get allowanceHoursCustom => '自定义';

  @override
  String get allowanceHoursTitle => '时数';

  @override
  String get allowanceHintHours => '请输入时数';

  @override
  String get allowanceUnitHour => '小时';

  @override
  String get allowanceMsgInputValidHours => '请输入有效时数';

  @override
  String get allowanceConditionTitle => '发放条件';

  @override
  String get allowanceConditionNone => '无条件，直接发放';

  @override
  String get allowanceConditionEnabled => '满足条件后发放';

  @override
  String get allowanceConditionMonthlyEnabled => '出勤满一定天数才发放';

  @override
  String get allowanceConditionMonthlyLeaveDeduct => '按请假假别从金额中扣除';

  @override
  String get allowanceConditionMonthlyLeaveDeductHint =>
      '同一天同一假别只扣一次，扣到 0 为止。某假别金额留空表示不扣。';

  @override
  String get allowanceLeaveDeductAmountHint => '扣除金额';

  @override
  String get allowanceMsgInputLeaveDeductRule => '请至少设置一种假别的扣除金额';

  @override
  String get allowanceConditionDailyEnabled => '当天达标才发放（按天计）';

  @override
  String get allowanceConditionHourlyEnabled => '时数达标才发放';

  @override
  String get allowanceConditionHoursSource => '统计时数';

  @override
  String get allowanceConditionThreshold => '当天至少';

  @override
  String get allowanceConditionDailyThreshold => '每天达标';

  @override
  String get allowanceConditionMinDays => '出勤满';

  @override
  String get allowanceConditionMinDaysHint => '有上班记录算 1 天（不含请假）。未满则本月不发这笔。';

  @override
  String get allowanceConditionDayType => '适用日类型';

  @override
  String get allowanceConditionDayTypeHint => '例如只算平日，就选「平日」。';

  @override
  String get allowanceConditionDayTypeAll => '全部类型';

  @override
  String get allowanceMsgInputValidThreshold => '请输入有效的达标时数';

  @override
  String get allowanceMsgInputValidMinDays => '请输入有效的天数';

  @override
  String allowanceAutoDays(Object item) {
    return '自动获取$item天数';
  }

  @override
  String get allowanceHintAmount => '请输入金额';

  @override
  String allowanceDaysTitle(Object item) {
    return '$item天数';
  }

  @override
  String get allowanceHintDays => '请输入天数';

  @override
  String get allowanceUnitDay => '天';

  @override
  String get allowanceCalcMode => '计算方式';

  @override
  String get allowanceCalcFixed => '固定金额';

  @override
  String get allowanceCalcPercent => '按比例';

  @override
  String get allowancePercentLabel => '扣款比例';

  @override
  String get allowanceHintPercent => '请输入比例';

  @override
  String get allowanceSuffixPercent => '%';

  @override
  String get allowancePercentBase => '计算基数';

  @override
  String get allowanceBaseBasicSalary => '基本薪资';

  @override
  String get allowanceBasePayable => '应发薪资';

  @override
  String get allowanceBaseCustom => '自定义';

  @override
  String get allowanceMsgInputValidPercent => '请输入有效比例';

  @override
  String get shiftManagementTitle => '班别管理';

  @override
  String get shiftAddTitle => '新增班别';

  @override
  String get shiftAddHint => '例如：早班A / 中班B';

  @override
  String get shiftMaxShifts => '最多只能选择 6 个班别';

  @override
  String get shiftNameEmpty => '班别名称不能为空';

  @override
  String get shiftNameExists => '班别已存在';

  @override
  String get shiftDefaultTimeTitle => '默认上下班时间';

  @override
  String get shiftDefaultTimeHint => '选班别时自动带入并计算工时；可不填';

  @override
  String get shiftClearDefaultTime => '清除时间';

  @override
  String get shiftSetDefaultTime => '点击设定上下班时间';

  @override
  String get overtimeTypeShort => '加班';

  @override
  String get attendanceTitle => '打卡设置';

  @override
  String get attendanceAutoCalc => '下班打卡自动计算工时';

  @override
  String get attendanceRest4to8 => '4～8 小时休息时间';

  @override
  String get attendanceRestOver8 => '超过 8 小时休息时间';

  @override
  String get attendanceRestNoDeduct => '不扣除休息时间';

  @override
  String get attendanceRestDeduct30 => '扣除 30 分钟';

  @override
  String get attendanceRestDeduct1h => '扣除 1 小时';

  @override
  String get breakDeductionTitle => '休息规则';

  @override
  String get breakDeductionCustomRules => '自订休息规则';

  @override
  String get breakDeductionWorkFull => '工作满';

  @override
  String get breakDeductionDeduct => '扣除';

  @override
  String get breakDeductionAddRule => '新增规则';

  @override
  String get breakDeductionHint =>
      '依上下班时间推算总工时时，达到对应「工作满 X 小时」档位即扣除相应分钟（取满足条件的最高一档）。可按公司制度自行调整。';

  @override
  String get breakDeductionEditRule => '编辑休息规则';

  @override
  String get breakDeductionInvalidRule => '请输入有效的小时数（>0）和分钟数（≥0）。';

  @override
  String get workScheduleTitle => '上下班时间和提醒';

  @override
  String get workScheduleFixedTimesSection => '上下班时间';

  @override
  String get workScheduleFixedTimesHint => '设定你日常固定的上班、下班时刻，用于打卡提醒和工时计算。';

  @override
  String get workScheduleReminderSection => '打卡提醒';

  @override
  String get workScheduleReminderHint => '到点提醒你打卡。与「班别打卡提醒」互不干扰，可同时开启。';

  @override
  String get workScheduleNotSet => '未设定';

  @override
  String get workScheduleOvertimeSection => '加班计算';

  @override
  String get workScheduleSummaryReminderOn => '提醒已开启';

  @override
  String get workScheduleSummaryReminderOff => '提醒未开启';

  @override
  String get workScheduleOvertimeByEndTime => '根据下班时间自动计算加班';

  @override
  String get workScheduleOvertimeByEndTimeHint =>
      '开启后，实际下班晚于上方设定的下班时间，超出部分将自动计为加班。';

  @override
  String get attendanceWorkScheduleEntry => '固定上下班时间与提醒';

  @override
  String get workScheduleNormalEndTime => '正常下班时间';

  @override
  String get workScheduleNormalEndTimeHint => '加班起算点，例如 17:00';

  @override
  String get workScheduleClockInOptional => '选填，可用于记工时预填';

  @override
  String get workScheduleDailyTimesHint => '每日实际上下班时间请在记工弹窗或打卡中填写，不在此页设置。';

  @override
  String get workScheduleSummaryOff => '按总工时计算';

  @override
  String workScheduleSummaryOn(String time) {
    return '下班后计加班（$time）';
  }

  @override
  String get attendanceClockInReminder => '上班打卡提醒';

  @override
  String get attendanceClockOutReminder => '下班打卡提醒';

  @override
  String get attendanceFixedReminderSection => '固定上下班打卡提醒';

  @override
  String get attendanceFixedReminderHint =>
      '适合每天上下班时间固定的情况。与「班别打卡提醒」相互独立，可同时开启。';

  @override
  String get attendanceShiftReminderSection => '班别打卡提醒';

  @override
  String get attendanceShiftReminderHint => '适合轮班。可为每个班别单独设定星期与时间。';

  @override
  String get attendanceHoursCalcSection => '工时计算';

  @override
  String get attendanceShortcutSection => '桌面快捷打卡';

  @override
  String get attendanceShortcutHint =>
      '添加后可从桌面一键打卡：未上班时点「上班打卡」，已上班时点「下班打卡」。名称会随状态自动更新。';

  @override
  String get attendanceShortcutIosHint =>
      'iPhone 支持两种方式：长按 App 图标打卡；或在「快捷指令」中找到本 App 的「上下班打卡」，添加到主屏幕后点击打卡。';

  @override
  String get attendanceShortcutIosSectionHint => 'iPhone 提供两种用法，可任选或同时使用。';

  @override
  String get attendanceShortcutIosSectionHintLongPressOnly =>
      '当前系统仅支持长按 App 图标快捷打卡。';

  @override
  String get attendanceShortcutIosLongPressTitle => '长按 App 图标';

  @override
  String get attendanceShortcutIosMethod1Title => '方式一：长按 App 图标';

  @override
  String attendanceShortcutIosMethod1Body(String appName) {
    return '启用后，长按主屏幕上的$appName，点「上班打卡」或「下班打卡」。';
  }

  @override
  String get attendanceShortcutIosMethod2Title => '方式二：「快捷指令」→ 添加到主屏幕';

  @override
  String attendanceShortcutIosMethod2Body(String appName) {
    return '「快捷指令」App 中会自动出现$appName的「上下班打卡」。长按它 →「添加到主屏幕」，之后点一下上班、再点一下下班。';
  }

  @override
  String get attendanceShortcutIosEnableQuickAction => '启用长按打卡';

  @override
  String get attendanceShortcutIosCreateHome => '打开「快捷指令」添加';

  @override
  String get attendanceShortcutIosGuideTitle => '添加到主屏幕（点击打卡）';

  @override
  String get attendanceShortcutIosGuideSteps =>
      '1. 打开「快捷指令」，在本 App 下找到「上下班打卡」（应显示打卡专用图标）\n2. 长按 →「添加到主屏幕」\n3. 确认名称为「上下班打卡」后添加\n\n若加入主屏幕时仍是 App 图标：点下方保存打卡图标到相册，添加时再点图标换成刚存的图。';

  @override
  String get attendanceShortcutIosCopyLink => '复制打卡链接';

  @override
  String get attendanceShortcutIosOpenShortcuts => '打开「快捷指令」';

  @override
  String get attendanceShortcutIosOpenShortcutsFailed => '无法打开「快捷指令」，请手动打开';

  @override
  String get attendanceShortcutIosShareIcon => '保存打卡图标';

  @override
  String get attendanceShortcutIosIconShared => '请在分享菜单中选择保存到相册';

  @override
  String get attendanceShortcutIosIconShareFailed => '保存打卡图标失败';

  @override
  String get attendanceShortcutIosLinkCopied => '打卡链接已复制';

  @override
  String get attendanceShortcutIosQuickActionEnabled =>
      '已启用长按打卡，请长按主屏幕 App 图标使用';

  @override
  String get attendanceShortcutIosQuickActionOn => '长按打卡：已启用';

  @override
  String get attendanceShortcutIosQuickActionOff => '长按打卡：未启用';

  @override
  String get attendanceShortcutCreate => '添加快捷方式';

  @override
  String get attendanceShortcutUpdateLabel => '刷新快捷方式名称';

  @override
  String get attendanceShortcutPinned => '快捷方式已添加';

  @override
  String get attendanceShortcutNotPinned => '尚未添加快捷方式';

  @override
  String get attendanceShortcutNotSupported => '当前设备不支持';

  @override
  String get attendanceShortcutPinRequested => '请在系统弹窗中确认添加';

  @override
  String get attendanceShortcutPinFailed => '添加快捷方式失败';

  @override
  String get attendanceShortcutCreated => '快捷方式已添加';

  @override
  String attendanceShortcutCurrentAction(String action) {
    return '当前显示：$action';
  }

  @override
  String get attendanceShortcutLabelUpdated => '快捷方式名称已更新';

  @override
  String get shortcutLabelClockToggle => '上下班打卡';

  @override
  String get shortcutLabelClockIn => '上班打卡';

  @override
  String get shortcutLabelClockOut => '下班打卡';

  @override
  String get shortcutLongLabelClockIn => '点击进行上班打卡';

  @override
  String get shortcutLongLabelClockOut => '点击进行下班打卡';

  @override
  String get shortcutLabelDoneToday => '今日已打卡';

  @override
  String get shortcutLongLabelDoneToday => '今日上下班已打卡';

  @override
  String get msgShortcutAlreadyDoneToday => '今日上下班均已打卡';

  @override
  String get shiftReminderSettingsTitle => '班别打卡提醒设置';

  @override
  String get shiftReminderSettingsEntry => '按班别设置打卡提醒';

  @override
  String get shiftReminderSettingsHint =>
      '与「固定上下班打卡提醒」相互独立。每个开启的班别会在所选星期的工作日，单独安排未来 14 天打卡提醒；同一天多个班别会各自提醒。';

  @override
  String get shiftReminderEnabled => '开启提醒';

  @override
  String get shiftReminderWeekdays => '生效星期';

  @override
  String get shiftReminderSummaryOff => '未设置';

  @override
  String get shiftReminderSummaryNoWeekdays => '请选择星期';

  @override
  String get shiftReminderWeekdaySep => '、';

  @override
  String get shiftReminderRestHint => '休息班别无需设置';

  @override
  String get attendanceWorkHoursReminder => '工时记录提醒';

  @override
  String get settingsAttendanceClockReminder => '上下班打卡提醒';

  @override
  String get attendanceWorkHoursReminderTime => '提醒时间';

  @override
  String get dialogSelectWorkHoursReminderTime => '选择记工时提醒时间';

  @override
  String get settingsCoinSound => '记工音效';

  @override
  String get settingsWeekStart => '每周开始于';

  @override
  String get settingsWeekStartSunday => '周日';

  @override
  String get settingsWeekStartMonday => '周一';

  @override
  String get dialogSettingsTitle => '弹窗显示设置';

  @override
  String get dialogSettingsHint => '仅控制首页新增工时弹窗「非请假模式」中各项目的显示开关，暂不影响计算逻辑。';

  @override
  String get dialogSubtitleWorkDayType => '控制是否在弹窗中显示「平日/休息日/休假日/例假日」选择项';

  @override
  String get labelStartEndTime => '上下班时间';

  @override
  String get dialogSubtitleStartEndTime => '控制是否在弹窗中显示「上班时间」和「下班时间」选择项';

  @override
  String get dialogSubtitleJobName => '控制是否在弹窗中显示「工作名称」选择项';

  @override
  String get dialogSubtitleShift => '控制是否在弹窗中显示「排班」选择项（早班/中班/晚班/夜班/休息/日班）';

  @override
  String get dialogSubtitleDurationOvertime => '控制是否在弹窗中显示「加班时长」选择器（必选项）';

  @override
  String get dialogSubtitleDurationWork => '控制是否在弹窗中显示「工作时长」选择器（必选项）';

  @override
  String get dialogSubtitleOvertimeWage => '控制是否在弹窗中显示「加班费」计算结果';

  @override
  String get dialogSubtitleRemark => '控制是否在弹窗中显示「备注」输入项';

  @override
  String get dialogSubtitleRequiredHours => '设定基本工时（预设8小时），超出自动算加班';

  @override
  String get labelCompanyName => '公司名称';

  @override
  String get hintCompanyName => '请输入公司名称';

  @override
  String get msgSelectLeaveType => '请选择请假类型';

  @override
  String get msgInputValidLeaveDuration => '请输入有效的请假时长';

  @override
  String get msgInputValidOvertimeWage => '请输入有效的加班费';

  @override
  String get msgInputWorkDuration => '请输入工作时长';

  @override
  String get labelLeaveType => '请假类型';

  @override
  String get labelLeaveDuration => '请假时长';

  @override
  String get labelLeaveDeductionAmount => '扣减金额';

  @override
  String get labelCalculationRule => '计算规则';

  @override
  String get labelFormula => '计算公式';

  @override
  String get labelResult => '计算结果';

  @override
  String get labelCustomAmount => '自定义金额';

  @override
  String get msgInputValidAmount => '请输入有效的金额';

  @override
  String get labelLeaveDeductionSettings => '请假扣薪设置';

  @override
  String labelLeaveTypeDeductionSettings(Object type) {
    return '$type扣薪设置';
  }

  @override
  String labelLeaveTypeDeductionMode(Object type) {
    return '$type扣薪设置方式';
  }

  @override
  String labelLeaveTypeDeductionRecords(Object type) {
    return '$type扣薪记录';
  }

  @override
  String get labelFormulaColon => '计算公式：';

  @override
  String get labelDeductionAmountColon => '扣减金额：';

  @override
  String get suffixPerHour => '/时';

  @override
  String labelLeaveTypeDeductionAmount(Object type) {
    return '$type 扣减金额';
  }

  @override
  String formulaLeaveDeduction(Object amount, Object hours, Object total) {
    return '$amount/时 × $hours 小时 = $total';
  }

  @override
  String formulaLeaveDeductionPercent(
    Object mult,
    Object salary,
    Object hours,
    Object total,
  ) {
    return '$mult% × $salary × $hours 小时 = $total';
  }

  @override
  String get labelWorkDuration => '工作时长';

  @override
  String get labelRequiredHours => '应上班时数';

  @override
  String get hintRequiredHoursSubtitle => '※ 请输入扣除休息后的「实际工时」（通常为 8.0）';

  @override
  String get labelOvertimeFee => '加班费';

  @override
  String get hintInputAmount => '请输入金额';

  @override
  String msgAutoCalcFailed(Object error) {
    return '自动计算失败：$error';
  }

  @override
  String msgComprehensiveHours(Object hours) {
    return '全记录$hours';
  }

  @override
  String get suffixHours => '小时';

  @override
  String formatDateMW(Object month, Object weekday) {
    return '$month $weekday';
  }

  @override
  String formatDateMDW(Object month, Object day, Object weekday) {
    return '$month月$day日 $weekday';
  }

  @override
  String get workSystemFullTitle0 => '快速记加班 ｜ 月薪族首选';

  @override
  String get workSystemFullTitle1 => '时薪或日薪 ｜ 兼职打工专用';

  @override
  String get workSystemFullTitle2 => '全记录模式 ｜ 完整工时对账';

  @override
  String get workSystemDescription0Tw => '平时免记录，只记加班时数。自动换算 1.34 / 1.67 倍加班费。';

  @override
  String get workSystemDescription1Tw => '支持时薪或日薪，记录工时后自动计算薪资与加班费。';

  @override
  String get workSystemDescription2Tw => '精算工时与薪资。记录总工时或上下班时间，自动判定国定假日并计算加班。';

  @override
  String get workSystemDescription3Tw => '适合每月有固定总工时的制度。月底自动加总，精算超出月度规定时数的加班费。';

  @override
  String get workSystemDescription0Jp => '仅直接输入加班时间。无需每日打卡即可计算加班费。';

  @override
  String get workSystemDescription1Jp => '支持时薪或日薪。输入工作时间，自动计算深夜津贴和加班费。';

  @override
  String get workSystemDescription2Jp =>
      '记录每日工作时间。自动按日汇总超过 8 小时/天或 40 小时/周的加班费。';

  @override
  String get workSystemDescription3Jp =>
      '不计算每日加班，仅在月末汇总超过法定月上限（如 171.4 小时）的部分。';

  @override
  String get workSystemDescription0Ko => '仅输入加班时间，自动计算 1.5 倍延长/假日加班费。';

  @override
  String get workSystemDescription1Ko => '支持时薪或日薪。输入工时，自动计算夜间津贴和加班费。';

  @override
  String get workSystemDescription2Ko => '记录每日工时，自动按日汇总超过 8 小时的加班费及夜间加给。';

  @override
  String get workSystemDescription3Ko => '不计算每日加班，仅在月末汇总超过月度规定工时的部分。';

  @override
  String get workSystemDescription0Th => '只记录加班时数，按泰国劳动法自动计算倍率。';

  @override
  String get workSystemDescription1Th => '支持时薪或日薪，记录工时后计算薪资与加班费。';

  @override
  String get workSystemDescription2Th => '记录全部工时，按普通工作日/每周休息日/法定假日分别计算加班。';

  @override
  String workSystemDescription0Contract(Object area) {
    return '$area记加班：仅输入加班时间，按合约费率自动计算加班费。';
  }

  @override
  String workSystemDescription1Contract(Object area) {
    return '$area时薪或日薪：记录工时后按合约费率自动计算薪资与加班费。';
  }

  @override
  String workSystemDescription2Contract(Object area) {
    return '$area综合工时：精算工时与薪资，按日类型与合约费率计算加班费。';
  }

  @override
  String get contractRateSectionTitle => '加班费率';

  @override
  String contractRateSectionHint(Object area) {
    return '按雇佣合约设置加班费率（倍数），可设为 0。$area无法定加班公式。';
  }

  @override
  String get contractRateMultiplierUnit => '倍';

  @override
  String get contractRateInputHint => '例如 1.5';

  @override
  String get contractRateWeekday => '平日加班费率';

  @override
  String get contractRateRestDay => '休息日加班费率';

  @override
  String get contractRateHoliday => '法定假日加班费率';

  @override
  String get contractNightPremiumEnable => '深夜加给';

  @override
  String get contractRateNight => '深夜加给倍率';

  @override
  String get contractNightWindowTitle => '深夜时段';

  @override
  String get contractNightWindowHint =>
      '此时段内的工时，会在原有工资外另计深夜加给。开始时间晚于结束时间表示跨日（例如 22:00–05:00）。';

  @override
  String get contractNightStart => '开始时间';

  @override
  String get contractNightEnd => '结束时间';

  @override
  String get contractLateNightFieldLabel => '深夜工时';

  @override
  String get contractDayTypeWeekday => '平日';

  @override
  String get contractDayTypeRestDay => '休息日';

  @override
  String get contractDayTypeHoliday => '法定假日';

  @override
  String get contractOvertimeLabelWeekday => '平日加班';

  @override
  String get contractOvertimeLabelRestDay => '休息日加班';

  @override
  String get contractOvertimeLabelHoliday => '法定假日加班';

  @override
  String get contractOvertimeLabelNight => '深夜加给';

  @override
  String get contractHourlyRuleWeekday => '平日：应上班内正常薪资；超出部分 × 时薪 × 平日费率';

  @override
  String get contractHourlyRuleRestDay => '休息日：全部工时 × 时薪 × 休息日费率';

  @override
  String get contractHourlyRuleHoliday => '法定假日：全部工时 × 时薪 × 法定假日费率';

  @override
  String get contractMonthlyRuleWeekday => '平日：应上班内已含月薪；超出部分 × 时薪 × 平日费率';

  @override
  String get contractMonthlyRuleRestDay => '休息日：全部工时 × 时薪 × 休息日费率';

  @override
  String get contractMonthlyRuleHoliday => '法定假日：全部工时 × 时薪 × 法定假日费率';

  @override
  String get contractNightRule =>
      '深夜加给＝深夜时数 × 时薪 × 倍率，只计额外加给。例如倍率 0.5，即每小时多付半倍工资。';

  @override
  String get contractRateNightHint => '例如 0.5（另加半倍）';

  @override
  String contractHourlyAutoCalcHint(
    Object monthly,
    Object divisor,
    Object hourly,
  ) {
    return '月薪 $monthly ÷ $divisor = 时薪 $hourly';
  }

  @override
  String get workSystemFullTitle3 => '月度加班计算 ｜ 月结对账首选';

  @override
  String get labelMonthlyStandardHours => '月度规定工时';

  @override
  String get hintMonthlyStandardHours => '当月累积工时超过此值后，超出部分按加班计算';

  @override
  String hintMonthlyStandardHoursAuto(int workDays) {
    return '默认：$workDays 个工作日 × 8 小时（已排除周末与法定假日）';
  }

  @override
  String get hintMonthlyStandardHoursGrid =>
      '点击月份可设置该月总规定工时。未单独设置的月份将按工作日（排除周末与法定假日）× 8 小时自动计算。';

  @override
  String get onboardingSelectTitle => '请选择您的计薪方式';

  @override
  String get onboardingSkipSetup => '稍后再设定';

  @override
  String get onboardingOptionTitle0 => '月薪制（固定工时）';

  @override
  String get onboardingOptionDesc0 => '每天固定上班 8 小时，周休二日';

  @override
  String get onboardingOptionTitle1 => '月薪制（排班 / 变体工时）';

  @override
  String get onboardingOptionDesc1 => '班表不固定，单日正常工时可能超过 8 小时';

  @override
  String get onboardingOptionTitle2 => '时薪或日薪';

  @override
  String get onboardingOptionDesc2 => '按小时或按天计薪，想算收入总额';

  @override
  String get onboardingOptionTitle3 => '月次精算（弹性工时）';

  @override
  String get onboardingOptionDesc3 => '不计算每日加班，月末汇总超过法定月上限的部分';

  @override
  String get onboarding2Title => '想记录什么？';

  @override
  String get onboarding2OptionTitle0 => '我只想记录「加班时数」';

  @override
  String get onboarding2OptionDesc0 => '适合不需打卡，只想快速计算额外加班费的您。';

  @override
  String get onboarding2OptionTitle1 => '我想要记录「上下班时间」';

  @override
  String get onboarding2OptionDesc1 => '自动计算总工时与加班。适合需要对账打卡钟的您。';

  @override
  String get onboarding2OptionTitle2 => '我想要记录「每天总工时」';

  @override
  String get onboarding2OptionDesc2 => '直接填写今天做了多久。适合排班制或想快速记录的您。';

  @override
  String get labelFormulaShort => '公式：';

  @override
  String get labelDescriptionShort => '一句话说明：';

  @override
  String get msgSaveSuccessShort => '储存成功';

  @override
  String get labelFixedAmount => '固定金额';

  @override
  String get labelPercentOfHourly => '依时薪百分比';

  @override
  String get labelSelectDeductionMode => '选择扣薪设置方式';

  @override
  String get hintDeductionFormula => '说明：百分比 × 时薪 = 每小时扣款金额';

  @override
  String get hintDeductionPerHour => '提示：此处显示的是每小时扣薪金额，实际扣薪会依照请假时长自动计算总金额。';

  @override
  String get labelCustomLeaveTypes => '自建假别';

  @override
  String get btnAddCustomLeaveType => '新增假别';

  @override
  String get dialogAddCustomLeaveTypeTitle => '新增假别';

  @override
  String get labelLeaveTypeName => '假别名称';

  @override
  String get labelCustomLeavePaid => '有薪假（不扣薪）';

  @override
  String get labelPaidLeaveShort => '有薪';

  @override
  String get labelUnpaidLeaveShort => '无薪';

  @override
  String get hintCustomLeaveTypesEmpty => '可新增公司自有假别，例如婚假、丧假、生理假。';

  @override
  String dialogDeleteCustomLeaveType(String name) {
    return '确定删除假别「$name」？已有请假记录会保留，但之后无法再选此假别。';
  }

  @override
  String get msgCustomLeaveTypeAdded => '已新增假别';

  @override
  String get msgCustomLeaveTypeDeleted => '已删除假别';

  @override
  String get msgCustomLeaveTypeNameEmpty => '请输入假别名称';

  @override
  String get msgCustomLeaveTypeDuplicate => '已有相同名称的假别';

  @override
  String get labelDate => '日期';

  @override
  String get autoPrefillLastRecordToast => '已自动带入上一条工时记录，可在设置中关闭';

  @override
  String get btnAutofillLastRecord => '复制';

  @override
  String get copyLastRecordSuccessToast => '已带入上一条工时记录';

  @override
  String get copyLastRecordNotFoundToast => '尚无可复制的记录';

  @override
  String get btnClearPrefill => '清空';

  @override
  String get dialogAutoPrefillLastRecord => '自动带入上一条记录';

  @override
  String get dialogSubtitleAutoPrefillLastRecord =>
      '新增工时时，自动带入最近一条工时记录（限 14 天内）。';

  @override
  String dialogSubtitleOvertimeByEndTime(String time) {
    return '下班时间 $time，超过该时刻的部分计为加班';
  }

  @override
  String get labelExportFields => '导出字段';

  @override
  String exportSelectedFieldCount(Object count) {
    return '已选 $count 个字段';
  }

  @override
  String displayMonthlySalary(Object symbol, Object value) {
    return '月薪：$symbol$value';
  }

  @override
  String get hintCustomHours => '自定义时数';

  @override
  String get errorRequiredHoursPositive => '请输入正数';

  @override
  String get labelNoWorkRecords => '暂无工作';

  @override
  String displayOvertimeFee(Object amount) {
    return '加班费：$amount';
  }

  @override
  String displayHourlySalary(Object symbol, Object value) {
    return '时薪：$symbol$value/h';
  }

  @override
  String get labelStandardHours => '规定工时';

  @override
  String get labelActualHours => '实际工时';

  @override
  String get labelMonthlyQuotaExcess => '超出规定';

  @override
  String get hintThresholdQuotaExcess => '实际工时减去月规定工时后的超出部分。';

  @override
  String get labelThresholdPremiumBreakdown => '加给明细';

  @override
  String get hintThresholdPremiumNote => '假日、深夜等加给与上方「超出规定」分开计算，同一时段不重复计。';

  @override
  String get labelNoThresholdPremiumData => '本周期无加给明细';

  @override
  String get labelSalaryBreakdownTitle => '月薪构成';

  @override
  String get hintSalaryBreakdown => '请按工资单或劳动合同填写';

  @override
  String get hintHourlySalaryUsage => '用于计算加成工资，可手动修改。';

  @override
  String get labelColumnItem => '项目';

  @override
  String get labelColumnHours => '时间';

  @override
  String get labelColumnAmount => '金额';

  @override
  String get dialogRatingTitle => '喜欢 EasySalary 吗？';

  @override
  String get dialogRatingMessage => '您的反馈能帮助我们做得更好。';

  @override
  String get btnRatingLater => '稍后再说';

  @override
  String get btnRatingRate => '👍 很好用';

  @override
  String get btnRatingFeedback => '💬 意见反馈';

  @override
  String get weeklyHolidayAllowanceName => '周休津贴';

  @override
  String weeklyHolidayAllowanceDetailTitle(Object name, Object jobName) {
    return '$name ($jobName)';
  }

  @override
  String get labelCalculationMethod => '计算方法';

  @override
  String get labelWeeklyBreakdown => '按周明细';

  @override
  String get labelWeekPeriod => '周次';

  @override
  String get labelAttendanceDays => '出勤天数';

  @override
  String get labelEligibleWeekCount => '符合周数';

  @override
  String get suffixWeekUnit => '周';

  @override
  String get labelTotalAmount => '合计';

  @override
  String weeklyHolidayAllowanceFormulaLine(
    Object name,
    Object hours,
    Object days,
    Object hourlyWage,
    Object dailyHours,
    Object weeklyAmount,
  ) {
    return '$name = (每周 $hours小时 ÷ $days日) × $hourlyWage\n= $dailyHours小时 × $hourlyWage = $weeklyAmount';
  }

  @override
  String weeklyHolidayAllowanceAttendanceDays(Object actual, Object required) {
    return '$actual/$required日';
  }

  @override
  String get weeklyHolidayAllowanceWorkDaysLabel => '周所定工作日';

  @override
  String get weeklyHolidayAllowanceHoursLabel => '周所定工时';

  @override
  String get suffixWorkDayUnit => '日';

  @override
  String get workSystemDescription0Id => '只记录加班时数，按印尼劳动法（PP 35/2021）阶梯倍率计算。';

  @override
  String get workSystemDescription1Id =>
      '支持时薪或日薪，记录工时后按平日 1.5/2.0、休息日/假日 2/3/4 阶梯计算。';

  @override
  String get workSystemDescription2Id =>
      '记录全部工时，按普通工作日/每周休息日/法定假日分别用应工时阶梯计算加班。';

  @override
  String get workSystemDescription0Sg =>
      '只记录加班时数，按新加坡雇佣法令（MOM）休息日日薪台阶与 1.5 倍加班计算。';

  @override
  String get workSystemDescription1Sg =>
      '支持时薪或日薪：平日超出应工时 1.5×；休息日按日薪台阶；公共假日=工时×时薪+额外 1 日薪+超出加班。';

  @override
  String get workSystemDescription2Sg => '记录全部工时，按工作日/休息日/公共假日与应工时分别计算加班加给。';

  @override
  String get workSystemDescription0Us => '只记录加班时数，按美国联邦 FLSA 或加州规则计算（非豁免）。';

  @override
  String get workSystemDescription1Us =>
      '支持时薪或日薪，按联邦每周 40 小时或加州每日/第7天/每周规则计算加班。';

  @override
  String get workSystemDescription2Us => '记录全部工时，按所选美国加班规则（联邦或加州）计算。';

  @override
  String get aiAssistantTitle => 'AI 助手';

  @override
  String get aiAssistantGreetingOt =>
      '你好，我是薪水算算助手。\n试试：「今天加班 2 小时」「这个月加班多久了」「休息日加班怎么算」';

  @override
  String get aiAssistantGreetingFull =>
      '你好，我是薪水算算助手。\n试试：「今天上了 11 小时」「这个月加班多久了」「休息日加班怎么算」';

  @override
  String get aiAssistantGreetingHourly =>
      '你好，我是薪水算算助手。\n试试：「今天做了 6 小时」「这个月总共多少钱」「休息日加班怎么算」';

  @override
  String get aiModeText => '文字';

  @override
  String get aiModeVoice => '语音';

  @override
  String get aiInputHintOt => '记加班、查本月、问规则…';

  @override
  String get aiInputHintFull => '记工时、查加班、问规则…';

  @override
  String get aiInputHintHourly => '记工时、查收入、问规则…';

  @override
  String get aiVoiceTapToSpeak => '按住说话';

  @override
  String get aiVoiceStop => '松手发送';

  @override
  String get aiVoiceTranscribing => '识别中…';

  @override
  String get aiVoiceSending => '发送中…';

  @override
  String aiRequestFailed(Object error) {
    return '请求失败：$error';
  }

  @override
  String get aiEmptyReply => '我没能生成文字回复，请换种说法再试一次。';

  @override
  String get aiProcessedOk => '已处理完成。';

  @override
  String get aiSpeechUnavailable => '需要麦克风权限才能语音输入。请在系统设置中开启，或改用文字。';

  @override
  String get aiVoiceEmpty => '没听清，请再说一次，或改用文字。';

  @override
  String aiInputTooLong(int max) {
    return '内容过长（最多 $max 字）。';
  }

  @override
  String get aiErrorAppCheck =>
      'App Check 校验失败。请确认已在 Firebase Console 登记当前设备的 debug token。';

  @override
  String get aiErrorTimeout => 'AI 请求超时，请检查网络后重试。';

  @override
  String get aiErrorRateLimit => 'App Check 请求过于频繁，请等待 5–10 分钟后再试。';

  @override
  String get aiErrorFirebaseTimeout => 'Firebase 初始化超时，请确认网络与 App Check 配置后重试。';

  @override
  String aiErrorDailyLimit(int limit) {
    return '今日 AI 次数已用完（$limit 次）。明天再试，或用手动记工。';
  }

  @override
  String get aiChatHistory => '对话记录';

  @override
  String get aiChatNew => '新对话';

  @override
  String get aiChatEmpty => '还没有对话。\n点「新对话」开始。';

  @override
  String get aiChatUntitled => '未命名对话';

  @override
  String get aiChatDeleteTitle => '删除对话？';

  @override
  String get aiChatDeleteContent => '将从本机删除该对话。';

  @override
  String aiChatMessageCount(int count) {
    return '$count 条消息';
  }

  @override
  String get schedulePageTitle => '排班';

  @override
  String get scheduleManagementTitle => '排班管理';

  @override
  String get workPatternFixed => '固定班';

  @override
  String get workPatternRoster => '排班';

  @override
  String get scheduleShiftTypes => '班别';

  @override
  String get scheduleNoRule => '还没有排班。可以几天一轮，或按星期排。';

  @override
  String get scheduleSetCycle => '几天一轮';

  @override
  String get scheduleSetWeekdays => '按星期排';

  @override
  String scheduleCycleSummary(int work, int rest) {
    return '做$work休$rest';
  }

  @override
  String get scheduleWeekdaySummary => '每周固定上班';

  @override
  String schedulePlannedHoursValue(String hours) {
    return '上班日 $hours 小时';
  }

  @override
  String get scheduleStartDate => '开始日期';

  @override
  String get scheduleWorkDays => '上班几天';

  @override
  String get scheduleRestDays => '休息几天';

  @override
  String get schedulePlannedHours => '应上班时数';

  @override
  String get scheduleRestMark => '休';

  @override
  String get scheduleHolidayMark => '节';

  @override
  String get scheduleHolidayNote => '法定节日，班不顺延';

  @override
  String get scheduleSkipHolidays => '法定假日跳过';

  @override
  String get scheduleSkipHolidaysHint => '这天不排班，后面的班顺延';

  @override
  String get scheduleHolidaySkipNote => '法定假日，这天不排，后面的班顺延';

  @override
  String get scheduleEditDay => '修改这一天';

  @override
  String get scheduleFollowRule => '按排班规则';

  @override
  String get scheduleMarkRest => '这天休息';

  @override
  String get scheduleClearDay => '取消这天';

  @override
  String get scheduleThisDayEmpty => '这天没有排班';

  @override
  String get scheduleThisDayRest => '休息';

  @override
  String get scheduleSave => '保存';

  @override
  String get schedulePickWeekday => '请至少选一天';

  @override
  String scheduleCycleDay(int day) {
    return '第$day天';
  }

  @override
  String get scheduleEndDate => '结束日期';

  @override
  String get scheduleNoEnd => '一直重复';

  @override
  String get scheduleThisMonth => '当月';

  @override
  String get scheduleThisWeek => '当前周';

  @override
  String get scheduleDeleteSegment => '删除这段排班';

  @override
  String get scheduleAddShift => '再加一班';

  @override
  String get scheduleRemoveShift => '去掉这一班';

  @override
  String get scheduleSecondShift => '第二班';
}

/// The translations for Chinese, as used in Hong Kong (`zh_HK`).
class AppLocalizationsZhHk extends AppLocalizationsZh {
  AppLocalizationsZhHk() : super('zh_HK');

  @override
  String get appTitle => 'EasySalary 老闆版';

  @override
  String get tabHome => '首頁';

  @override
  String get tabClockIn => '打卡';

  @override
  String get tabMine => '我的';

  @override
  String get btnAddOvertime => '加班';

  @override
  String get btnAddRecord => '記工時';

  @override
  String get btnAddHours => '工時';

  @override
  String get labelNetSalary => '實領薪資';

  @override
  String get labelWorkHours => '工作時數';

  @override
  String get labelWorkIncome => '預計收入';

  @override
  String get actionCalendar => '日曆';

  @override
  String get actionExport => '匯出';

  @override
  String get actionBackup => '備份資料';

  @override
  String get actionStatistics => '統計';

  @override
  String get sectionTodayRecords => '今日紀錄';

  @override
  String get emptyTodayRecords => '尚無紀錄，點擊開始記工時。';

  @override
  String get emptyTodayRecordsTitle => '今日尚無紀錄。';

  @override
  String get emptyTodayRecordsHint => '輕觸開始記工時';

  @override
  String get dialogDeleteTitle => '確認刪除';

  @override
  String get dialogDeleteContent => '確定要刪除這筆紀錄嗎？';

  @override
  String get btnCancel => '取消';

  @override
  String get btnDelete => '刪除';

  @override
  String get btnConfirm => '確定';

  @override
  String get btnStart => '開始';

  @override
  String get splashTagline => '簡單記工時，精準算薪水';

  @override
  String get splashAgreeText => '點擊『開始』即代表您同意';

  @override
  String get loginAgreePrefix => '註冊或登入即表示您同意本程式的';

  @override
  String get loginAgreeAnd => '與';

  @override
  String get splashPrivacyPolicy => '隱私權政策';

  @override
  String get labelJobFilter => '工作篩選：';

  @override
  String get labelAllJobs => '全部工作';

  @override
  String get labelSelectColor => '選擇顏色';

  @override
  String get labelRecordColorHint => '為此紀錄選擇一個顏色，將會同步顯示在日曆中。';

  @override
  String get btnLogin => '立即登入';

  @override
  String get msgBackupStarted => '開始備份...';

  @override
  String get msgBackupCompleted => '備份完成';

  @override
  String msgBackupFailed(Object error) {
    return '備份失敗: $error';
  }

  @override
  String msgManualBackupSuccess(Object count) {
    return '備份成功 $count 筆';
  }

  @override
  String get msgBackupNothingPending => '沒有需要備份的';

  @override
  String get labelLocating => '定位中...';

  @override
  String get labelLocationUnknownPermission => '無法定位 (需權限)';

  @override
  String get labelLocationUnknown => '未知位置';

  @override
  String get msgClockInSuccess => '上班打卡成功';

  @override
  String get msgClockInBeforeClockOut => '尚未上班打卡，請先進行上班打卡';

  @override
  String get msgClockOutSuccess => '下班打卡成功，辛苦了！';

  @override
  String get msgUpdateClockInFailed => '已下班，無法修改上班打卡時間';

  @override
  String get msgUpdateClockInSuccess => '上班時間已更新';

  @override
  String get msgUpdateClockOutSuccess => '下班時間已更新';

  @override
  String msgClockOutSuccessWithHours(Object hours) {
    return '下班成功，工時：$hours';
  }

  @override
  String msgUpdateClockOutSuccessWithHours(Object hours) {
    return '已更新，工時：$hours';
  }

  @override
  String get msgPleaseClockInFirst => '尚未上班打卡，請先進行上班打卡';

  @override
  String get msgUndoClockOutNoMatch => '找不到對應打卡記錄，下班狀態已清除，請到日曆核對或刪除記錄';

  @override
  String msgJobWorkHours(Object job, Object hours) {
    return '$job工作$hours';
  }

  @override
  String get msgPleaseAddJobFirst => '請先新增工作項目';

  @override
  String get msgPleaseSetHourlyBase => '請先設定時薪';

  @override
  String get msgPleaseSetSalary => '請先設定薪資';

  @override
  String msgSaveFailed(Object error) {
    return '儲存失敗：$error';
  }

  @override
  String get labelPleaseSelectJob => '選擇工作';

  @override
  String get labelPleaseSetCompanyName => '請先輸入公司名稱';

  @override
  String get labelJobDefault => '工作';

  @override
  String get btnUpdateClock => '更新時間';

  @override
  String get labelNotClocked => '尚未打卡';

  @override
  String msgClockedAt(Object time) {
    return '$time已打卡';
  }

  @override
  String get btnClockIn => '上班打卡';

  @override
  String get btnClockOut => '下班打卡';

  @override
  String get btnClocked => '已打卡';

  @override
  String get incompletePunchBannerTitle => '未完成打卡';

  @override
  String incompletePunchBannerMessage(String date, String time) {
    return '$date $time 已上班，尚未下班';
  }

  @override
  String get btnMakeUpClockOut => '補打下班';

  @override
  String get btnClockOutNow => '立即下班';

  @override
  String get btnDismissIncompletePunch => '放棄';

  @override
  String get dialogDismissIncompleteTitle => '放棄此次打卡？';

  @override
  String get dialogDismissIncompleteContent => '將清除該日的上班打卡記錄，且不會記入工時。';

  @override
  String get notificationIncompletePunchTitle => '尚有未完成打卡';

  @override
  String notificationIncompletePunchBody(String date, String time) {
    return '$date $time 已上班，請補打下班';
  }

  @override
  String get labelLoginClick => '點擊登入';

  @override
  String get labelGuestMode => '訪客模式';

  @override
  String get labelClickAvatarLogin => '登入帳戶以同步資料';

  @override
  String get labelDataEncryptionOn => '資料加密保護中';

  @override
  String get labelUser => '名稱';

  @override
  String get labelNotLoggedIn => '未登入';

  @override
  String get labelClockIn => '上班';

  @override
  String get labelClockOut => '下班';

  @override
  String get notificationClockInTitle => '早安！記得打卡上班喔';

  @override
  String get notificationClockInBody => '開啟活力的一天，別忘了打卡紀錄出勤！';

  @override
  String get notificationClockOutTitle => '辛苦了！下班記得打卡';

  @override
  String get notificationClockOutBody => '忙完就快點回家休息，別忘了打卡再走喔！';

  @override
  String notificationShiftClockInTitle(String shift) {
    return '「$shift」上班打卡提醒';
  }

  @override
  String notificationShiftClockOutTitle(String shift) {
    return '「$shift」下班打卡提醒';
  }

  @override
  String get notificationWorkHoursTitle => '工時紀錄提醒';

  @override
  String get notificationWorkHoursBody => '記得記錄今天的工時哦！';

  @override
  String get msgLogout => '已登出';

  @override
  String get menuDeleteAccount => '刪除帳號';

  @override
  String get dialogDeleteAccountTitle => '刪除帳號';

  @override
  String get dialogDeleteAccountContent => '此操作無法復原。您的帳號及雲端備份資料將被永久刪除，確定要繼續嗎？';

  @override
  String get msgDeleteAccountSuccess => '帳號已刪除';

  @override
  String msgDeleteAccountFailed(Object error) {
    return '刪除失敗：$error';
  }

  @override
  String get msgDeleteAccountReauthRequired => '為了帳號安全，請先登出並重新登入後再刪除帳號';

  @override
  String get btnDeleteAccountConfirm => '確認刪除';

  @override
  String get dialogLogoutTitle => '確認登出';

  @override
  String get dialogLogoutContent => '確定要登出目前帳號嗎？';

  @override
  String get msgLoginRequired => '請先登入';

  @override
  String msgInviteShare(Object inviteCode) {
    return '我在使用《打卡記工時》App，推薦你也一起用！註冊時填寫我的邀請碼：$inviteCode，即可獲得專屬 VIP 福利喔！';
  }

  @override
  String get dialogInviteCodeTitle => '輸入邀請碼';

  @override
  String get inputInviteCodeHint => '請輸入好友的邀請碼';

  @override
  String get msgInviteCodeSuccess => '兌換成功！';

  @override
  String get msgInviteCodeFailed => '兌換失敗，請確認邀請碼是否正確';

  @override
  String get btnLogout => '登出';

  @override
  String get btnLoginImmediately => '立即登入';

  @override
  String get menuVipStatus => '專業版狀態';

  @override
  String get labelActivated => '已啟用';

  @override
  String get labelNotActivated => '未啟用';

  @override
  String menuPro(String appName) {
    return '$appName專業版';
  }

  @override
  String get proPaywallTitle => '升級專業版';

  @override
  String proPaywallHeadline(String appName) {
    return '升級$appName專業版';
  }

  @override
  String get proPaywallSubtitle => '自動備份、雲端還原、報表匯出。';

  @override
  String proSaveBadge(int percent) {
    return '慳 $percent%';
  }

  @override
  String proYearlyPerMonthHint(String price) {
    return '約合 $price/月';
  }

  @override
  String proMonthlyBilledHint(String price) {
    return '每月 $price';
  }

  @override
  String get proLinkTerms => '服務條款';

  @override
  String get proLinkPrivacy => '私隱政策';

  @override
  String get proFeatureAi => 'AI 助理每日可用次數更多';

  @override
  String get proFeatureBackup => '自動備份資料到雲端';

  @override
  String get proFeatureRestore => '從雲端還原資料';

  @override
  String get proFeatureExport => '匯出工時與薪資報表';

  @override
  String get proSubscribeMonthly => '每月訂閱';

  @override
  String get proSubscribeYearly => '每年訂閱';

  @override
  String get proSubscribeLifetime => '一次買斷';

  @override
  String get proManageSubscription => '管理訂閱';

  @override
  String get proLifetimeOwnedCta => '完成';

  @override
  String get proActiveHeadline => '你已啟用專業版';

  @override
  String proActiveLead(String store) {
    return '以下功能已可使用。如需取消或更改計劃，請到 $store 設定。';
  }

  @override
  String get proActiveLeadLifetime => '你已一次買斷專業版，以下功能已永久可用。';

  @override
  String get proBenefitsTitle => '專業版權益';

  @override
  String get proPlansTitle => '選擇計劃';

  @override
  String get proUpgradeCta => '立即升級';

  @override
  String get proRestorePurchases => '恢復購買';

  @override
  String get proRestoreSuccess => '已恢復專業版';

  @override
  String get proRestoreNothing => '找不到可恢復的購買紀錄';

  @override
  String get proPurchaseSuccess => '已啟用專業版';

  @override
  String get proPurchaseFailed => '購買失敗，請稍後再試';

  @override
  String get proOfferingsUnavailable => '暫時無法載入訂閱計劃，請稍後再試';

  @override
  String get proNotConfigured => '暫時無法完成購買，請稍後再試';

  @override
  String proLegalNote(String store) {
    return '費用會經 $store 收取並自動續訂，可隨時在 $store 設定取消。';
  }

  @override
  String get proAiQuotaExceeded => '今日 AI 次數已用完。升級專業版可提高每日可用次數。';

  @override
  String get proAutoBackupNeedsPro => '自動備份屬專業版功能，「立即備份」仍可免費使用。';

  @override
  String get proCloudRestoreNeedsPro => '從雲端還原屬專業版功能。';

  @override
  String get proBadgeLabel => '專業版';

  @override
  String get exportFormatCsv => 'CSV';

  @override
  String get exportFormatPdf => 'PDF 報表';

  @override
  String get exportPdfTitle => '工時報表';

  @override
  String get menuAutoBackup => '自動備份';

  @override
  String get msgLoginRequiredBackup => '請先登入帳號';

  @override
  String get menuBackupNow => '立即雲端備份';

  @override
  String labelUnsyncedItems(Object count) {
    return '$count 筆資料待備份';
  }

  @override
  String get labelAllBackedUp => '已全部備份';

  @override
  String get menuRestoreFromCloud => '還原雲端紀錄';

  @override
  String get dialogSyncCloudTitle => '同步雲端資料';

  @override
  String get dialogSyncCloudDesc =>
      '將自動整合多裝置紀錄，確保您的資料更新至最新狀態；此過程會保留您目前的本地更動，不會進行覆蓋';

  @override
  String get labelSyncProgress => '同步進度';

  @override
  String get msgSyncCompleted => '同步完成';

  @override
  String msgSyncCompletedWithCounts(Object workRecords) {
    return '已還原 $workRecords 筆工時紀錄。';
  }

  @override
  String msgSyncFailed(Object error) {
    return '同步失敗：$error';
  }

  @override
  String get btnSyncNow => '立即同步';

  @override
  String get msgLoginRequiredBackupNow => '請先登入帳號以進行備份';

  @override
  String menuInvite(Object count) {
    return '邀請好友 (已成功邀請 $count 人)';
  }

  @override
  String get menuInviteSubtitle => '邀請新好友註冊，雙方皆可獲得 VIP 天數';

  @override
  String get menuInputInviteCode => '輸入邀請碼';

  @override
  String get menuSettings => '設定';

  @override
  String get menuAbout => '關於程式';

  @override
  String get menuShareApp => '分享 App';

  @override
  String get msgShareApp => '最近用「薪水算算」記工時、算薪水，真的方便很多！加班費、薪資直接算，推薦你也試試看～';

  @override
  String get menuFeedback => '意見回饋';

  @override
  String get menuRateApp => '給我們評分 ⭐⭐⭐⭐⭐';

  @override
  String get export_header_shift => '排班';

  @override
  String get export_header_normal_wage => '基本薪資';

  @override
  String get export_header_leave_deduction => '請假扣款';

  @override
  String get export_header_leave_duration_hours => '請假時數 (小時)';

  @override
  String get export_header_work_day_type => '當日性質';

  @override
  String get export_header_is_emergency => '是否為緊急出勤';

  @override
  String get export_header_late_night_duration => '夜更時數 (小時)';

  @override
  String get export_header_late_night_wage => '夜更津貼';

  @override
  String get export_dialog_select_fields => '選擇匯出欄位';

  @override
  String get export_dialog_section_basic => '基本欄位';

  @override
  String get export_dialog_section_income => '薪資相關';

  @override
  String get export_dialog_section_leave => '請假與假別';

  @override
  String get export_error_file_not_exists => '檔案已不存在';

  @override
  String export_error_cannot_open_file(Object msg) {
    return '無法開啟檔案：$msg';
  }

  @override
  String get export_error_share_failed => '分享失敗';

  @override
  String get export_confirm_delete_title => '確認刪除';

  @override
  String export_confirm_delete_content(Object fileName) {
    return '確定要刪除此匯出檔案嗎？\n$fileName';
  }

  @override
  String get export_button_delete => '刪除';

  @override
  String get export_error_select_one_field => '請至少選擇一個欄位';

  @override
  String get export_history_prev_cycle => '上一區間';

  @override
  String get export_history_next_cycle => '下一區間';

  @override
  String get export_history_title => '匯出紀錄';

  @override
  String get export_button_share => '分享';

  @override
  String labelDeviceId(Object deviceId) {
    return 'Device ID: $deviceId';
  }

  @override
  String get reminderBefore5Min => '上班前 5 分鐘';

  @override
  String get reminderBefore10Min => '上班前 10 分鐘';

  @override
  String get reminderBefore15Min => '上班前 15 分鐘';

  @override
  String get reminderBefore30Min => '上班前 30 分鐘';

  @override
  String get reminderBefore1Hour => '上班前 1 小時';

  @override
  String get reminderAfter5Min => '下班後 5 分鐘';

  @override
  String get reminderAfter10Min => '下班後 10 分鐘';

  @override
  String get reminderAfter15Min => '下班後 15 分鐘';

  @override
  String get reminderAfter30Min => '下班後 30 分鐘';

  @override
  String get reminderAfter1Hour => '下班後 1 小時';

  @override
  String get reminderAtClockOutTime => '下班時間';

  @override
  String get dialogSelectReminderTime => '選擇提醒時間';

  @override
  String get dialogSelectClockInTime => '設定上班時間';

  @override
  String get dialogSelectClockOutTime => '設定下班時間';

  @override
  String get labelClockInTime => '上班時間';

  @override
  String get labelClockOutTime => '下班時間';

  @override
  String get labelReminderTime => '提醒時間';

  @override
  String msgUrlLaunchFailed(Object url) {
    return '無法開啟連結: $url';
  }

  @override
  String get msgCheckingUpdate => '正在檢查更新...';

  @override
  String get menuCheckUpdate => '版本更新';

  @override
  String get dialogCheckUpdateTitle => '版本更新';

  @override
  String get msgAppIsLatest => '目前已是最新版本';

  @override
  String get appBarTitleAbout => '關於我們';

  @override
  String get menuTerms => '服務條款';

  @override
  String get menuPrivacy => '隱私權政策';

  @override
  String get menuContact => '聯絡開發者';

  @override
  String get dialogAddHourlyWageTitle => '新增工作項目';

  @override
  String get dialogEditHourlyWageTitle => '編輯工作項目';

  @override
  String get labelJobName => '工作名稱';

  @override
  String get hintJobName => '請輸入工作名稱';

  @override
  String get labelHourlyWage => '時薪';

  @override
  String get emptyHourlyWageJobs => '尚無工作，點擊新增';

  @override
  String get hourlyJobReorderHint => '長按並拖曳可調整排序';

  @override
  String get btnAdd => '新增';

  @override
  String get labelAgreedHourlyWage => '約定時薪';

  @override
  String get labelWageModeHourly => '時薪';

  @override
  String get labelWageModeDaily => '日薪';

  @override
  String get labelDailyWage => '日薪';

  @override
  String get labelStandardHoursPerDay => '每日規定工時';

  @override
  String get hintStandardHoursPerDay => '請輸入每日規定工時';

  @override
  String get labelDerivedHourlyWage => '折合時薪';

  @override
  String get btnFullAttendance => '做滿一天';

  @override
  String get hintDailyWage => '請輸入日薪';

  @override
  String get hintAgreedHourlyWage => '請輸入約定時薪';

  @override
  String get labelHasAllowance => '是否有額外津貼？';

  @override
  String get labelAllowanceAmount => '每月固定津貼';

  @override
  String get hintAllowanceAmount => '請輸入每月津貼總額';

  @override
  String get labelNormalWorkingHours => '當月正常工時';

  @override
  String get hintNormalWorkingHours => '請輸入當月正常工時';

  @override
  String get labelOvertimeBaseHourlyWage => '加班基準時薪';

  @override
  String get labelYes => '是';

  @override
  String get labelNo => '否';

  @override
  String get suffixHourlySalary => '元/小時';

  @override
  String get dialogSetAttendanceDayTitle => '設定計薪起始日';

  @override
  String get dialogSetAttendanceDayDesc => '薪水週期從每月該日起算';

  @override
  String get hintInputAttendanceDay => '請輸入日期 (1-28)';

  @override
  String get suffixDay => '號';

  @override
  String get dialogSetWorkDaysTitle => '設定工作日';

  @override
  String get sectionCurrentWorkSystem => '目前工時模式';

  @override
  String get sectionRelatedSettings => '相關設定';

  @override
  String get settingSalarySettings => '薪資設定';

  @override
  String labelBaseSalary(Object salary) {
    return '基本薪資：$salary元/月';
  }

  @override
  String get labelOvertimeHourlySalary => '時薪';

  @override
  String get settingAttendanceCycle => '結算週期';

  @override
  String get payPeriodSettingsTitle => '結算週期';

  @override
  String get payPeriodSettingsPageTitle => '結算週期設定';

  @override
  String get payPeriodSalaryCycleTitle => '薪水計算週期';

  @override
  String get payPeriodSalaryCycleDesc => '底薪、津貼、扣款與出勤天數依此週期統計';

  @override
  String get payPeriodOvertimeCycleTitle => '加班費計算週期';

  @override
  String get payPeriodOvertimeCycleDesc => '加班時數與加班費依此週期統計，可與薪水週期不同';

  @override
  String get payPeriodTypeWeekly => '每週';

  @override
  String get payPeriodTypeBiweekly => '每 2 週';

  @override
  String get payPeriodTypeSemiMonthly => '每半月';

  @override
  String get payPeriodTypeMonthly => '每月';

  @override
  String get payPeriodWeekStartLabel => '薪資週期起始日';

  @override
  String get payPeriodBiweeklyAnchorHint => '每 2 週從此日期起算';

  @override
  String get payPeriodSemiMonthlyDesc => '1 號～15 號 / 16 號～月末';

  @override
  String get payPeriodPickBiweeklyAnchor => '選擇週期開始日期';

  @override
  String payPeriodPreviewCurrent(Object range) {
    return '薪水週期：$range';
  }

  @override
  String payPeriodSummaryWeekly(Object weekday) {
    return '每週·$weekday起';
  }

  @override
  String payPeriodSummaryBiweekly(Object range) {
    return '每 2 週 $range';
  }

  @override
  String get overtimePayPeriodSplitTitle => '加班費計算週期';

  @override
  String get overtimePayPeriodSplitDesc => '加班費可依獨立週期統計，可與薪水週期不同';

  @override
  String get overtimePayPeriodStartDesc => '每月幾號起算';

  @override
  String overtimePayPeriodPreview(Object range) {
    return '加班費週期：$range';
  }

  @override
  String overtimePayPeriodStatsHint(Object range) {
    return '加班費週期：$range';
  }

  @override
  String get overtimePayPeriodModeSame => '與薪水週期相同';

  @override
  String get overtimePayPeriodModePrevious => '前一個週期';

  @override
  String get overtimePayPeriodModeNext => '後一個週期';

  @override
  String get overtimePayPeriodModeCustom => '自訂（每月指定日期起）';

  @override
  String overtimePayPeriodPreviewSalary(Object range) {
    return '薪水週期：$range';
  }

  @override
  String overtimePayPeriodPreviewOvertime(Object range) {
    return '加班費週期：$range';
  }

  @override
  String labelAttendanceCycleCustom(Object startDay, Object endDay) {
    return '每月 $startDay 號 至 下月 $endDay 號';
  }

  @override
  String get labelAttendanceCycleDefault => '每月 1 號至月底';

  @override
  String get labelAttendanceCyclePickerDefault => '每月 1 號～月底';

  @override
  String labelAttendanceCyclePickerOption(Object startDay, Object endDay) {
    return '每月 $startDay 號～下月 $endDay 號';
  }

  @override
  String get settingMonthlyStandardHours => '每月法定工時';

  @override
  String get settingWorkDays => '上班日設定';

  @override
  String get workSystemOvertime => '快速記加班';

  @override
  String get workSystemHourly => '時薪或日薪';

  @override
  String get workSystemComprehensive => '全記錄模式';

  @override
  String get workSystemMonthlyThreshold => '月度加班計算';

  @override
  String get appBarTitleWorkSystem => '薪資與工時模式';

  @override
  String get weekdayMon => '週一';

  @override
  String get weekdayTue => '週二';

  @override
  String get weekdayWed => '週三';

  @override
  String get weekdayThu => '週四';

  @override
  String get weekdayFri => '週五';

  @override
  String get weekdaySat => '週六';

  @override
  String get weekdaySun => '週日';

  @override
  String get appBarTitleSalarySettings => '薪資設定';

  @override
  String get labelMonthlySalary => '基本月薪';

  @override
  String get labelSalaryEffectiveDate => '生效日期';

  @override
  String get appBarTitleSalaryHistory => '薪資履歷';

  @override
  String get msgSalaryHistoryEmpty => '尚無薪資履歷。儲存薪資設定後會顯示在這裡。';

  @override
  String get dialogDeleteSalaryHistoryContent => '刪除後，該生效日將不再參與基本月薪計算。確定刪除？';

  @override
  String get hintVoidLaterSalaryHistory =>
      '儲存後，比本次生效日更晚的薪資履歷會作廢，基本月薪以本次為準。\n您的打卡、工時記錄不會受影響。';

  @override
  String get labelSalaryHistoryCurrent => '目前生效';

  @override
  String get labelSalaryHistoryVoided => '不再生效';

  @override
  String get btnChangeJob => '換工作';

  @override
  String get appBarTitleNewJobSalarySettings => '新工作薪資設定';

  @override
  String get dialogChangeJobTitle => '換工作';

  @override
  String get dialogChangeJobContent =>
      '將進入新工作設定頁，請重新填寫公司與薪資。儲存後舊工作的打卡與履歷會保留，並作為一份新的工作記入履歷。';

  @override
  String get labelHourlySalary => '時薪';

  @override
  String get labelDeduction => '扣款';

  @override
  String get sectionOvertimeSettings => '加班費計算';

  @override
  String get labelOvertimeMultiplier => '加班費倍率：';

  @override
  String get dialogConfirmSaveTitle => '確認儲存';

  @override
  String get btnSave => '儲存';

  @override
  String get btnSaveChanges => '儲存修改';

  @override
  String get msgSaveSuccess => '儲存成功';

  @override
  String get overtimeNormal => '平日加班';

  @override
  String get overtimeWeekend => '休息日加班';

  @override
  String get overtimeHoliday => '國定假日';

  @override
  String get actionAdd => '新增';

  @override
  String get titleHourlyWage => '時薪';

  @override
  String get hintInputName => '請輸入名稱';

  @override
  String get hintInputRate => '請輸入金額';

  @override
  String get overtimeNight => '夜間加班';

  @override
  String get overtimeOther => '其他加班';

  @override
  String get labelNormal => '平日';

  @override
  String get labelWeekend => '週末';

  @override
  String get labelHoliday => '國定假日';

  @override
  String get labelWeekday => '平日';

  @override
  String get labelRestDay => '休息日';

  @override
  String get labelHolidayDay => '國定假日';

  @override
  String get labelStatutoryHoliday => '例假日';

  @override
  String get labelWorkDayType => '當日類型';

  @override
  String get labelNight => '夜間';

  @override
  String get labelOther => '其他';

  @override
  String get suffixMultiplier => '倍';

  @override
  String get currencySymbol => '\$';

  @override
  String get suffixHourlyRate => '\$/h';

  @override
  String get tabOvertimeStats => '加班統計';

  @override
  String get tabMonthlySalary => '薪資明細';

  @override
  String get labelOvertimeIncome => '加班費收入';

  @override
  String get labelOvertimeDays => '加班天數 (天)';

  @override
  String get labelOvertimeDuration => '總加班時數 (小時)';

  @override
  String get labelOvertimeDurationDist => '加班時數分佈';

  @override
  String get labelSummary => '總覽';

  @override
  String get labelOvertimeOverview => '加班總覽';

  @override
  String get overtimeOverviewByDayType => '按日期類型';

  @override
  String get overtimeOverviewByRate => '按倍率';

  @override
  String get labelNoOvertimeData => '本週期暫無加班紀錄';

  @override
  String get labelOvertimeIncomeAnalysis => '加班費收入分析';

  @override
  String get labelNoData => '暫無紀錄';

  @override
  String get labelBasicItems => '基本項目';

  @override
  String get labelBasicSalary => '基本薪資';

  @override
  String get labelOvertimeSalary => '加班費';

  @override
  String get labelSubsidyItems => '津貼項目';

  @override
  String get btnManageSubsidies => '管理津貼';

  @override
  String get labelDeductionItems => '扣款項目';

  @override
  String get btnManageDeductions => '管理扣款';

  @override
  String get labelNetIncomeMonthly => '本月實收薪資';

  @override
  String get labelTotalIncome => '應領總額';

  @override
  String get labelTotalDeduction => '各項扣除：';

  @override
  String get btnImportLastMonthConfig => '套用上一週期設定';

  @override
  String get msgImportLastMonthNoData => '上一週期沒有配置數據';

  @override
  String msgImportLastMonthSuccess(int count) {
    return '已匯入 $count 個項目';
  }

  @override
  String msgImportLastMonthPartial(int imported, int skipped) {
    return '已匯入 $imported 個項目，$skipped 個項目已存在已跳過';
  }

  @override
  String get msgImportLastMonthAllExists => '所有項目都已存在，無需匯入';

  @override
  String msgImportLastMonthFailed(Object error) {
    return '匯入失敗：$error';
  }

  @override
  String get labelPayableAmount => '應發金額：';

  @override
  String get labelHourlyWorkIncome => '工時計薪';

  @override
  String get btnDeletePermanent => '永久刪除';

  @override
  String dialogEditTitle(Object name) {
    return '編輯 - $name';
  }

  @override
  String get labelItemName => '項目名稱';

  @override
  String get btnDeleteItem => '刪除項目';

  @override
  String dialogAddTitle(Object title) {
    return '新增$title';
  }

  @override
  String btnCustomAdd(Object title) {
    return '自訂新增$title';
  }

  @override
  String get tooltipBack => '返回';

  @override
  String get labelWelcomeBack => '歡迎回來';

  @override
  String get labelLoginMethod => '請選擇登入方式';

  @override
  String get btnLoginGoogle => '使用 Google 帳號登入';

  @override
  String get btnLoginApple => '使用 Apple 帳號登入';

  @override
  String get btnLoginEmail => '使用電子郵件登入 / 註冊';

  @override
  String get titleCreateAccount => '建立帳號';

  @override
  String get titleEmailLogin => '電子郵件登入';

  @override
  String get labelEmail => '電子郵件';

  @override
  String get hintEmail => 'name@example.com';

  @override
  String get labelPassword => '密碼';

  @override
  String get btnSignUp => '註冊';

  @override
  String get btnLoginAction => '登入';

  @override
  String get labelHasAccount => '已有帳號？';

  @override
  String get labelNoAccount => '還沒有帳號嗎？';

  @override
  String get btnGoSignUp => '立即註冊';

  @override
  String get msgInputEmailPassword => '請輸入 Email 與密碼';

  @override
  String get titleEmailRegistered => '此 Email 已被註冊';

  @override
  String get contentEmailRegistered =>
      '此 Email 已被註冊過。\\n\\n如果您先前是透過 Google 或 Apple 帳號登入，請點擊對應的按鈕。\\n\\n若您是使用 Email 註冊，請直接前往登入。';

  @override
  String get btnGoEmailLogin => '電子郵件登入';

  @override
  String get msgWeakPassword => '密碼強度不足，請設定更強的密碼';

  @override
  String get btnForgotPassword => '忘記密碼？';

  @override
  String get titleForgotPassword => '忘記密碼';

  @override
  String get titleEmailSent => '請查收郵件';

  @override
  String get btnResetPassword => '重設密碼';

  @override
  String get msgForgotPasswordHint => '輸入您的 Email 地址，我們將寄送密碼重設連結';

  @override
  String get msgPasswordResetSent => '密碼重設郵件已寄出，請查收信件';

  @override
  String get msgEnterEmailToReset => '請先輸入 Email 地址';

  @override
  String get msgInvalidEmail => 'Email 格式有誤，請重新檢查';

  @override
  String get msgLoginError => '帳號或密碼錯誤。\n提示：若先前曾使用 Google/Apple 登入，請使用對應按鈕。';

  @override
  String get msgUserNotFound => '此 Email 尚未註冊，請先建立帳號';

  @override
  String get msgWrongPassword => '密碼錯誤，請重新輸入';

  @override
  String get msgTooManyRequests => '操作過於頻繁，請稍後再試';

  @override
  String get msgUserDisabled => '此帳號已被停用';

  @override
  String get msgLoggingInPleaseWait => '登入中，請稍候...';

  @override
  String msgOperationFailed(Object error) {
    return '發生錯誤: $error';
  }

  @override
  String get labelDurationOvertime => '加班時數';

  @override
  String get labelDurationWork => '工作時數';

  @override
  String get labelDurationComprehensive => '總工時';

  @override
  String get labelHourlyMultiplier => '時薪倍率';

  @override
  String get btnConfirmOvertime => '確認加班';

  @override
  String get btnConfirmHourly => '確認紀錄';

  @override
  String get btnConfirmComprehensive => '確認工時';

  @override
  String titleCustomMultiplier(Object label) {
    return '自訂$label';
  }

  @override
  String get hintMultiplier => '如: 1.25, 2.5...';

  @override
  String get labelStartTime => '開始時間';

  @override
  String get labelEndTime => '結束時間';

  @override
  String get labelRemark => '備註';

  @override
  String get labelTip => '小費';

  @override
  String get dialogSubtitleTip => '控制是否在彈窗中顯示小費輸入';

  @override
  String get hintEnterTip => '輸入小費金額';

  @override
  String get labelClickToEdit => '按此編輯';

  @override
  String labelHourlySalaryValue(Object value) {
    return '時薪: $value';
  }

  @override
  String get hintRemark => '請輸入備註內容...';

  @override
  String get labelDateColon => '日期：';

  @override
  String get labelSettlementMultiplierColon => '計算倍率：';

  @override
  String get msgConfirmSave => '確定要儲存以上內容嗎？';

  @override
  String get titleConfirmModify => '確認修改';

  @override
  String get labelOvertimeMultiplierSimple => '加班倍率';

  @override
  String get suffixHour => '小時';

  @override
  String get suffixMinute => '分鐘';

  @override
  String get appBarTitleSwitchWorkSystem => '切換工時模式';

  @override
  String get dialogSwitchSystemTitle => '切換工時模式';

  @override
  String msgSwitchSystemConfirm(Object title) {
    return '確定要切換到「$title」嗎？切換後計算方式將隨之調整。';
  }

  @override
  String msgSwitchSuccess(Object title) {
    return '已切換至：$title';
  }

  @override
  String get labelSelected => '選擇';

  @override
  String get separatorComma => '、';

  @override
  String get shiftMorning => '早班';

  @override
  String get shiftMid => '中班';

  @override
  String get shiftNight => '晚班';

  @override
  String get shiftDay => '白班';

  @override
  String get shiftOvernight => '大夜班';

  @override
  String get shiftRest => '休班';

  @override
  String get sectionLeave => '請假';

  @override
  String get dialogTabOvertime => '記加班';

  @override
  String get dialogTabWorkHours => '記工時';

  @override
  String get leavePaid => '有薪假';

  @override
  String get leavePersonal => '事假';

  @override
  String get leaveSick => '病假';

  @override
  String get leaveOther => '其他假';

  @override
  String get leaveSpecial => '特別休假';

  @override
  String get leaveCompensatory => '補休';

  @override
  String get labelLeaveManagement => '假期管理';

  @override
  String get labelCompensatoryLeaveBalance => '可用餘額';

  @override
  String get labelCompensatoryLeaveConverted => '已兌換';

  @override
  String get labelCompensatoryLeaveUsed => '已使用';

  @override
  String labelCompensatoryLeaveRemainingShort(Object hours) {
    return '剩餘 $hours 小時';
  }

  @override
  String labelCompensatoryLeaveHoursValue(Object hours) {
    return '$hours 小時';
  }

  @override
  String get labelCompensatoryConvertRecords => '兌換紀錄';

  @override
  String get labelCompensatoryUseRecords => '使用紀錄';

  @override
  String get emptyCompensatoryConvertRecords => '尚無兌換紀錄';

  @override
  String get emptyCompensatoryUseRecords => '尚無使用紀錄';

  @override
  String get btnConvertOvertimeToCompensatory => '從加班兌換';

  @override
  String get titleConvertOvertimeToCompensatory => '加班兌換補休';

  @override
  String labelCompensatoryConvertMonth(Object year, Object month) {
    return '$year 年 $month 月';
  }

  @override
  String get emptyConvertibleOvertime => '本月暫無加班紀錄';

  @override
  String labelConvertibleOvertimeHours(Object hours) {
    return '可兌換 $hours 小時';
  }

  @override
  String get hintConvertCompensatoryHours => '兌換時數（最小 0.5 小時）';

  @override
  String get msgCompensatoryConvertMinHalfHour => '兌換最小單位為 0.5 小時';

  @override
  String get msgCompensatoryUseMinOneHour => '補休最小單位為 1 小時';

  @override
  String get msgCompensatoryConvertExceed => '超過該筆加班可兌換時數';

  @override
  String get msgConfirmDeleteCompensatoryConvert => '確定刪除這筆兌換？刪除後補休餘額會減少。';

  @override
  String get msgConfirmDeductOvertimePayAfterConvert =>
      '要重算加班費嗎？按兌換後剩下的時數算，加班時長不變。';

  @override
  String labelCompensatoryConvertFromDate(Object date) {
    return '來自加班 $date';
  }

  @override
  String get labelSpecialLeaveQuota => '年度額度';

  @override
  String get hintSpecialLeaveQuotaDays => '請輸入天數，如 7 或 7.5';

  @override
  String labelSpecialLeaveYear(Object year) {
    return '$year 年';
  }

  @override
  String get labelSpecialLeaveUsed => '已使用';

  @override
  String get labelSpecialLeaveRemaining => '剩餘';

  @override
  String labelSpecialLeaveRemainingShort(Object days) {
    return '剩餘 $days 天';
  }

  @override
  String labelSpecialLeaveDaysValue(Object days) {
    return '$days 天';
  }

  @override
  String get labelSpecialLeaveRecords => '使用紀錄';

  @override
  String get emptySpecialLeaveRecords => '尚無特別休假紀錄';

  @override
  String get msgSpecialLeaveMinHalfDay => '特別休假最小單位為 0.5 天（4 小時）';

  @override
  String get actionEdit => '編輯';

  @override
  String get actionDelete => '刪除';

  @override
  String get msgNoDataToday => '今日暫無紀錄。';

  @override
  String get symbolColon => '：';

  @override
  String hourlyWorkHoursWage(Object hours) {
    return '工時$hours小時，薪資：';
  }

  @override
  String hourlyOvertimeHoursFee(Object hours) {
    return '加班$hours小時，加班費：';
  }

  @override
  String get msgConfirmSaveDeduction => '確定要儲存目前的扣項設定嗎？';

  @override
  String dialogDeleteContentDeductionItem(Object name) {
    return '確定要刪除扣項「$name」嗎？刪除後就不會再出現在清單裡。';
  }

  @override
  String dialogDeleteContentAllowanceItem(Object name) {
    return '確定要刪除津貼「$name」嗎？刪除後就不會再出現在清單裡。';
  }

  @override
  String get msgItemDeleted => '已刪除';

  @override
  String get allowanceTierModeTitle => '發放規則';

  @override
  String get allowanceTierModeSingle => '單一條件';

  @override
  String get allowanceTierModeLadder => '多檔條件，只發最高一檔';

  @override
  String get allowanceTierModeHint =>
      '例：滿 2 小時 50、滿 3 小時 100；當天 3 小時只發 100，不加總。';

  @override
  String get allowanceTierAdd => '新增一檔';

  @override
  String get allowanceTierHoursLabel => '滿';

  @override
  String get allowanceTierAmountLabel => '金額';

  @override
  String get allowanceMsgInputValidTier => '請把每一檔的時數和金額都填完整';

  @override
  String get allowanceMsgDuplicateTierHours => '各檔的時數條件不能重複';

  @override
  String allowanceTierDetailTitle(Object name) {
    return '$name 明細';
  }

  @override
  String get allowanceTierDetailEmpty => '這個週期還沒有符合條件的日期';

  @override
  String allowanceTierDetailRow(Object hours, Object threshold) {
    return '實際 $hours 小時（≥$threshold）';
  }

  @override
  String get allowanceTierDetailTotal => '合計';

  @override
  String allowanceHourlyDetailSummary(Object rate, Object hours) {
    return '單價 $rate × 合計 $hours 小時';
  }

  @override
  String allowanceHourlyDetailNotMet(Object hours, Object threshold) {
    return '合計 $hours 小時，未滿 $threshold 小時';
  }

  @override
  String allowanceHourlyDetailDayHours(Object hours) {
    return '$hours 小時';
  }

  @override
  String get labelDeductionAmount => '扣款金額';

  @override
  String get suffixYuan => '元';

  @override
  String get dialogTitleAddCustomItem => '自訂新增項目';

  @override
  String get hintEnterItemName => '請輸入項目名稱';

  @override
  String get hintEnterAmount => '請輸入金額';

  @override
  String get appBarTitleDeductionItems => '扣款項目';

  @override
  String labelAmountMoney(Object amount) {
    return '金額: \$$amount';
  }

  @override
  String get btnAddCustomItem => '自訂新增項目';

  @override
  String get monthJan => '一月';

  @override
  String get monthFeb => '二月';

  @override
  String get monthMar => '三月';

  @override
  String get monthApr => '四月';

  @override
  String get monthMay => '五月';

  @override
  String get monthJun => '六月';

  @override
  String get monthJul => '七月';

  @override
  String get monthAug => '八月';

  @override
  String get monthSep => '九月';

  @override
  String get monthOct => '十月';

  @override
  String get monthNov => '十一月';

  @override
  String get monthDec => '十二月';

  @override
  String get titleStandardHoursSetting => '標準工時設定';

  @override
  String get actionSet => '設定';

  @override
  String get shortWeekdaySun => '日';

  @override
  String get shortWeekdayMon => '一';

  @override
  String get shortWeekdayTue => '二';

  @override
  String get shortWeekdayWed => '三';

  @override
  String get shortWeekdayThu => '四';

  @override
  String get shortWeekdayFri => '五';

  @override
  String get shortWeekdaySat => '六';

  @override
  String get titleSelectWorkSystem => '薪資與工時模式';

  @override
  String get settingsWorkHourMode => '工時模式';

  @override
  String get settingsSalaryRelated => '工作與薪資';

  @override
  String get labelWage => '薪資';

  @override
  String get labelOvertimeWage => '加班費';

  @override
  String get labelTotalIncomeSimple => '總收入';

  @override
  String get menuLanguage => '語言設定';

  @override
  String get menuCountry => '國家/地區';

  @override
  String get areaTaiwan => '台灣';

  @override
  String get areaJapan => '日本';

  @override
  String get areaKorea => '韓國';

  @override
  String get areaHongkong => '香港';

  @override
  String get languageEn => 'English';

  @override
  String get languageZh => '簡體中文';

  @override
  String get languageZhHant => '繁體中文';

  @override
  String get languageJa => '日本語';

  @override
  String get languageKo => '한국어';

  @override
  String get appBarTitleLanguage => '語言設定';

  @override
  String get appBarTitleCountry => '國家/地區';

  @override
  String get appBarTitleExport => '匯出資料';

  @override
  String get labelExportRange => '匯出範圍';

  @override
  String get labelStartDate => '開始日期';

  @override
  String get labelEndDate => '結束日期';

  @override
  String get viewRangePickerTitle => '選擇查看區間';

  @override
  String get viewRangeResetPayPeriod => '恢復結算週期';

  @override
  String get viewRangeCustomHint => '臨時查看，不影響發薪週期；補貼與到手工資請切回結算週期查看。';

  @override
  String hintMidCycleMonthlySalary(Object date, Object salary) {
    return '本週期自 $date 起使用新月薪 $salary';
  }

  @override
  String get msgExportSuccess => '匯出成功';

  @override
  String get msgNoDataToExport => '目前沒有資料可供匯出';

  @override
  String get btnSaveToLocal => '儲存至手機';

  @override
  String msgFileSaved(Object path) {
    return '檔案已儲存至: $path';
  }

  @override
  String get calendarTotalHours => '總工時';

  @override
  String get calendarOvertimeHours => '加班時數';

  @override
  String get calendarOvertimeIncome => '加班費';

  @override
  String get calendarOvertimeDetail => '加班明細';

  @override
  String get calendarMonthHours => '本月總時數';

  @override
  String get calendarMonthIncome => '本月薪資';

  @override
  String get calendarPeriodHoursWeekly => '本週總時數';

  @override
  String get calendarPeriodHoursBiweekly => '雙週總時數';

  @override
  String get calendarPeriodHoursSemiMonthly => '半月總時數';

  @override
  String get calendarPeriodIncomeWeekly => '本週薪資';

  @override
  String get calendarPeriodIncomeBiweekly => '雙週薪資';

  @override
  String get calendarPeriodIncomeSemiMonthly => '半月薪資';

  @override
  String get labelNetIncomeWeekly => '本週實收薪資';

  @override
  String get labelNetIncomeBiweekly => '雙週實收薪資';

  @override
  String get labelNetIncomeSemiMonthly => '半月實收薪資';

  @override
  String get btnViewDetail => '查看明細';

  @override
  String get calendarShortRest => '休';

  @override
  String get labelLeaveShort => '假';

  @override
  String get labelPartTime => '兼職';

  @override
  String formatHoursMinutes(Object h, Object m) {
    return '$h小時$m分鐘';
  }

  @override
  String formatHoursOnly(Object h) {
    return '$h小時';
  }

  @override
  String get formatZeroHours => '0小時0分鐘';

  @override
  String get btnAddRecordShort => '補登';

  @override
  String get dialogSelectShift => '選擇排班';

  @override
  String get labelIncome => '薪資';

  @override
  String get labelIncomeDetail => '薪資明細';

  @override
  String get btnReset => '重設';

  @override
  String get hintClickToSelect => '請選擇';

  @override
  String get allowanceSaveSuccess => '儲存成功';

  @override
  String allowanceTitleEdit(Object item) {
    return '$item編輯';
  }

  @override
  String get allowancePayoutTypeAllowance => '發放方式';

  @override
  String get allowancePayoutTypeDeduction => '扣除方式';

  @override
  String get allowanceMonthly => '按月';

  @override
  String get allowanceDaily => '按日';

  @override
  String get allowanceHourly => '按小時';

  @override
  String get allowancePayoutHintMonthly => '每月發一筆固定金額；可設「出勤滿幾天」才發放。';

  @override
  String get allowancePayoutHintDaily => '按天計費；可設某類日出勤且當天時數達標才發。';

  @override
  String get allowancePayoutHintHourly => '單價 × 統計時數；可設時數達標後才發放。';

  @override
  String get allowancePayoutHintDeductionMonthly => '每月扣除一筆；可按固定金額或比例計算。';

  @override
  String get allowancePayoutHintDeductionDaily => '按天扣除；可自動或手動填寫天數。';

  @override
  String get allowanceSuffixMonthly => '元/月';

  @override
  String get allowanceSuffixDaily => '元/日';

  @override
  String get allowanceSuffixHourly => '元/小時';

  @override
  String get allowanceHoursSource => '統計時數';

  @override
  String get allowanceHoursOvertime => '加班時數';

  @override
  String get allowanceHoursLateNight => '夜班時數';

  @override
  String get allowanceHoursTotal => '工作時數';

  @override
  String get allowanceHoursCustom => '自訂';

  @override
  String get allowanceHoursTitle => '時數';

  @override
  String get allowanceHintHours => '請輸入時數';

  @override
  String get allowanceUnitHour => '小時';

  @override
  String get allowanceMsgInputValidHours => '請輸入有效時數';

  @override
  String get allowanceConditionTitle => '發放條件';

  @override
  String get allowanceConditionNone => '無條件，直接發放';

  @override
  String get allowanceConditionEnabled => '滿足條件後發放';

  @override
  String get allowanceConditionMonthlyEnabled => '出勤滿一定天數才發放';

  @override
  String get allowanceConditionMonthlyLeaveDeduct =>
      'Deduct from amount by leave type';

  @override
  String get allowanceConditionMonthlyLeaveDeductHint =>
      'Same leave type on the same day deducts once; never below 0. Leave blank to skip that type.';

  @override
  String get allowanceLeaveDeductAmountHint => 'Deduct amount';

  @override
  String get allowanceMsgInputLeaveDeductRule =>
      'Set a deduct amount for at least one leave type';

  @override
  String get allowanceConditionDailyEnabled => '當天達標才發放（按天計）';

  @override
  String get allowanceConditionHourlyEnabled => '時數達標才發放';

  @override
  String get allowanceConditionHoursSource => '統計時數';

  @override
  String get allowanceConditionThreshold => '當天至少';

  @override
  String get allowanceConditionDailyThreshold => '每天達標';

  @override
  String get allowanceConditionMinDays => '出勤滿';

  @override
  String get allowanceConditionMinDaysHint => '有上班紀錄算 1 天（不含請假）。未滿則本月不發這筆。';

  @override
  String get allowanceConditionDayType => '適用日類型';

  @override
  String get allowanceConditionDayTypeHint => '例如只算平日，就選「平日」。';

  @override
  String get allowanceConditionDayTypeAll => '全部類型';

  @override
  String get allowanceMsgInputValidThreshold => '請輸入有效的達標時數';

  @override
  String get allowanceMsgInputValidMinDays => '請輸入有效的天數';

  @override
  String allowanceAutoDays(Object item) {
    return '自動抓取$item天數';
  }

  @override
  String get allowanceHintAmount => '請輸入金額';

  @override
  String allowanceDaysTitle(Object item) {
    return '$item天數';
  }

  @override
  String get allowanceHintDays => '請輸入天數';

  @override
  String get allowanceUnitDay => '天';

  @override
  String get allowanceCalcMode => '計算方式';

  @override
  String get allowanceCalcFixed => '固定金額';

  @override
  String get allowanceCalcPercent => '按比例';

  @override
  String get allowancePercentLabel => '扣款比例';

  @override
  String get allowanceHintPercent => '請輸入比例';

  @override
  String get allowanceSuffixPercent => '%';

  @override
  String get allowancePercentBase => '計算基數';

  @override
  String get allowanceBaseBasicSalary => '基本薪資';

  @override
  String get allowanceBasePayable => '應發薪資';

  @override
  String get allowanceBaseCustom => '自訂';

  @override
  String get allowanceMsgInputValidPercent => '請輸入有效比例';

  @override
  String get shiftManagementTitle => '班別管理';

  @override
  String get shiftAddTitle => '新增班別';

  @override
  String get shiftAddHint => '例如：早班A / 中班B';

  @override
  String get shiftMaxShifts => '最多只能選擇 6 個班別';

  @override
  String get shiftNameEmpty => '班別名稱不能為空';

  @override
  String get shiftNameExists => '此班別名稱已重複';

  @override
  String get shiftDefaultTimeTitle => '預設上下班時間';

  @override
  String get shiftDefaultTimeHint => '選班別時自動帶入並計算工時；可不填';

  @override
  String get shiftClearDefaultTime => '清除時間';

  @override
  String get shiftSetDefaultTime => '點擊設定上下班時間';

  @override
  String get overtimeTypeShort => '加班';

  @override
  String get attendanceTitle => '打卡設定';

  @override
  String get attendanceAutoCalc => '下班打卡自動計算工時';

  @override
  String get attendanceRest4to8 => '4～8 小時休息時間';

  @override
  String get attendanceRestOver8 => '超過 8 小時休息時間';

  @override
  String get attendanceRestNoDeduct => '不扣除休息時間';

  @override
  String get attendanceRestDeduct30 => '扣除 30 分鐘';

  @override
  String get attendanceRestDeduct1h => '扣除 1 小時';

  @override
  String get breakDeductionTitle => '休息規則';

  @override
  String get breakDeductionCustomRules => '自訂休息規則';

  @override
  String get breakDeductionWorkFull => '工作滿';

  @override
  String get breakDeductionDeduct => '扣除';

  @override
  String get breakDeductionAddRule => '新增規則';

  @override
  String get breakDeductionHint =>
      '依上下班時間推算總工時時，達到對應「工作滿 X 小時」檔位即扣除相應分鐘（取滿足條件的最高一檔）。可按公司制度自行調整。';

  @override
  String get breakDeductionEditRule => '編輯休息規則';

  @override
  String get breakDeductionInvalidRule => '請輸入有效的小時數（>0）和分鐘數（≥0）。';

  @override
  String get workScheduleTitle => '上下班時間和提醒';

  @override
  String get workScheduleFixedTimesSection => '上下班時間';

  @override
  String get workScheduleFixedTimesHint => '設定你日常固定的上班、下班時刻，用於打卡提醒和工時計算。';

  @override
  String get workScheduleReminderSection => '打卡提醒';

  @override
  String get workScheduleReminderHint => '到點提醒你打卡。與「班別打卡提醒」互不干擾，可同時開啟。';

  @override
  String get workScheduleNotSet => '未設定';

  @override
  String get workScheduleOvertimeSection => '加班計算';

  @override
  String get workScheduleSummaryReminderOn => '提醒已開啟';

  @override
  String get workScheduleSummaryReminderOff => '提醒未開啟';

  @override
  String get workScheduleOvertimeByEndTime => '根據下班時間自動計算加班';

  @override
  String get workScheduleOvertimeByEndTimeHint =>
      '開啟後，實際下班晚於上方設定的下班時間，超出部分將自動計為加班。';

  @override
  String get attendanceWorkScheduleEntry => '固定上下班時間與提醒';

  @override
  String get workScheduleNormalEndTime => '正常下班時間';

  @override
  String get workScheduleNormalEndTimeHint => '加班起算點，例如 17:00';

  @override
  String get workScheduleClockInOptional => '選填，可用於記工時預填';

  @override
  String get workScheduleDailyTimesHint => '每日實際上下班時間請在記工彈窗或打卡中填寫，不在此頁設定。';

  @override
  String get workScheduleSummaryOff => '按總工時計算';

  @override
  String workScheduleSummaryOn(String time) {
    return '下班後計加班（$time）';
  }

  @override
  String get attendanceClockInReminder => '上班打卡提醒';

  @override
  String get attendanceClockOutReminder => '下班打卡提醒';

  @override
  String get attendanceFixedReminderSection => '固定上下班打卡提醒';

  @override
  String get attendanceFixedReminderHint =>
      '適合每天上下班時間固定的情況。與「班別打卡提醒」相互獨立，可同時開啟。';

  @override
  String get attendanceShiftReminderSection => '班別打卡提醒';

  @override
  String get attendanceShiftReminderHint => '適合輪班。可為每個班別單獨設定星期與時間。';

  @override
  String get attendanceHoursCalcSection => '工時計算';

  @override
  String get attendanceShortcutSection => '桌面捷徑打卡';

  @override
  String get attendanceShortcutHint =>
      '加入後可從桌面一鍵打卡：未上班時點「上班打卡」，已上班時點「下班打卡」。名稱會隨狀態自動更新。';

  @override
  String get attendanceShortcutIosHint =>
      'iPhone 支援兩種方式：長按 App 圖示打卡；或在「捷徑」中找到本 App 的「上下班打卡」，加入主畫面後點擊打卡。';

  @override
  String get attendanceShortcutIosSectionHint => 'iPhone 提供兩種用法，可任選或同時使用。';

  @override
  String get attendanceShortcutIosSectionHintLongPressOnly =>
      '目前系統僅支援長按 App 圖示快捷打卡。';

  @override
  String get attendanceShortcutIosLongPressTitle => '長按 App 圖示';

  @override
  String get attendanceShortcutIosMethod1Title => '方式一：長按 App 圖示';

  @override
  String attendanceShortcutIosMethod1Body(String appName) {
    return '啟用後，長按主畫面上的$appName，點「上班打卡」或「下班打卡」。';
  }

  @override
  String get attendanceShortcutIosMethod2Title => '方式二：「捷徑」→ 加入主畫面';

  @override
  String attendanceShortcutIosMethod2Body(String appName) {
    return '「捷徑」App 中會自動出現$appName的「上下班打卡」。長按它 →「加入主畫面」，之後點一下上班、再點一下下班。';
  }

  @override
  String get attendanceShortcutIosEnableQuickAction => '啟用長按打卡';

  @override
  String get attendanceShortcutIosCreateHome => '開啟「捷徑」加入';

  @override
  String get attendanceShortcutIosGuideTitle => '加入主畫面（點擊打卡）';

  @override
  String get attendanceShortcutIosGuideSteps =>
      '1. 開啟「捷徑」，在本 App 下找到「上下班打卡」（應顯示打卡專用圖示）\n2. 長按 →「加入主畫面」\n3. 確認名稱為「上下班打卡」後加入\n\n若加入主畫面時仍是 App 圖示：點下方儲存打卡圖示到相簿，加入時再點圖示換成剛存的圖。';

  @override
  String get attendanceShortcutIosCopyLink => '複製打卡連結';

  @override
  String get attendanceShortcutIosOpenShortcuts => '開啟「捷徑」';

  @override
  String get attendanceShortcutIosOpenShortcutsFailed => '無法開啟「捷徑」，請手動開啟';

  @override
  String get attendanceShortcutIosShareIcon => '儲存打卡圖示';

  @override
  String get attendanceShortcutIosIconShared => '請在分享選單中選擇儲存到相簿';

  @override
  String get attendanceShortcutIosIconShareFailed => '儲存打卡圖示失敗';

  @override
  String get attendanceShortcutIosLinkCopied => '打卡連結已複製';

  @override
  String get attendanceShortcutIosQuickActionEnabled =>
      '已啟用長按打卡，請長按主畫面 App 圖示使用';

  @override
  String get attendanceShortcutIosQuickActionOn => '長按打卡：已啟用';

  @override
  String get attendanceShortcutIosQuickActionOff => '長按打卡：未啟用';

  @override
  String get attendanceShortcutCreate => '加入桌面捷徑';

  @override
  String get attendanceShortcutUpdateLabel => '重新整理捷徑名稱';

  @override
  String get attendanceShortcutPinned => '捷徑已加入';

  @override
  String get attendanceShortcutNotPinned => '尚未加入捷徑';

  @override
  String get attendanceShortcutNotSupported => '目前裝置不支援';

  @override
  String get attendanceShortcutPinRequested => '請在系統彈窗中確認加入';

  @override
  String get attendanceShortcutPinFailed => '加入捷徑失敗';

  @override
  String get attendanceShortcutCreated => '捷徑已加入';

  @override
  String attendanceShortcutCurrentAction(String action) {
    return '目前顯示：$action';
  }

  @override
  String get attendanceShortcutLabelUpdated => '捷徑名稱已更新';

  @override
  String get shortcutLabelClockToggle => '上下班打卡';

  @override
  String get shortcutLabelClockIn => '上班打卡';

  @override
  String get shortcutLabelClockOut => '下班打卡';

  @override
  String get shortcutLongLabelClockIn => '點一下即可上班打卡';

  @override
  String get shortcutLongLabelClockOut => '點一下即可下班打卡';

  @override
  String get shortcutLabelDoneToday => '今日已打卡';

  @override
  String get shortcutLongLabelDoneToday => '今日上下班已打卡';

  @override
  String get msgShortcutAlreadyDoneToday => '今日上下班均已打卡';

  @override
  String get shiftReminderSettingsTitle => '班別打卡提醒設定';

  @override
  String get shiftReminderSettingsEntry => '按班別設定打卡提醒';

  @override
  String get shiftReminderSettingsHint =>
      '與「固定上下班打卡提醒」相互獨立。每個開啟的班別會在所選星期的工作日，單獨安排未來 14 天打卡提醒；同一天多個班別會各自提醒。';

  @override
  String get shiftReminderEnabled => '開啟提醒';

  @override
  String get shiftReminderWeekdays => '生效星期';

  @override
  String get shiftReminderSummaryOff => '未設定';

  @override
  String get shiftReminderSummaryNoWeekdays => '請選擇星期';

  @override
  String get shiftReminderWeekdaySep => '、';

  @override
  String get shiftReminderRestHint => '休息班別無需設定';

  @override
  String get attendanceWorkHoursReminder => '工時紀錄提醒';

  @override
  String get settingsAttendanceClockReminder => '上下班打卡提醒';

  @override
  String get attendanceWorkHoursReminderTime => '提醒時間';

  @override
  String get dialogSelectWorkHoursReminderTime => '選擇記工時提醒時間';

  @override
  String get settingsCoinSound => '記工音效';

  @override
  String get settingsWeekStart => '每週開始於';

  @override
  String get settingsWeekStartSunday => '週日';

  @override
  String get settingsWeekStartMonday => '週一';

  @override
  String get dialogSettingsTitle => '彈出視窗顯示設定';

  @override
  String get dialogSettingsHint => '僅控制首頁「新增工時」視窗中各項目的顯示開關（非請假模式），不影響薪資計算邏輯。';

  @override
  String get dialogSubtitleWorkDayType => '顯示日期類別選擇「平日/休息日/國定假日/例假日」';

  @override
  String get labelStartEndTime => '上下班時間';

  @override
  String get dialogSubtitleStartEndTime => '顯示「上班時間」與「下班時間」選擇項';

  @override
  String get dialogSubtitleJobName => '顯示「工作名稱」選擇項';

  @override
  String get dialogSubtitleShift => '顯示「排班」選擇項（早 / 中 / 晚 / 大夜 / 休 / 日班）';

  @override
  String get dialogSubtitleDurationOvertime => '顯示「加班時數」選擇器（必選項目）';

  @override
  String get dialogSubtitleDurationWork => '顯示「工作時數」選擇器（必選項目）';

  @override
  String get dialogSubtitleOvertimeWage => '顯示「加班費」試算結果';

  @override
  String get dialogSubtitleRemark => '顯示「備註」填寫欄位';

  @override
  String get dialogSubtitleRequiredHours => '設定基本工時（預設8小時），超出自動算加班';

  @override
  String get labelCompanyName => '公司名稱';

  @override
  String get hintCompanyName => '請輸入公司名稱';

  @override
  String get msgSelectLeaveType => '請選擇假別';

  @override
  String get msgInputValidLeaveDuration => '請輸入正確的請假時數';

  @override
  String get msgInputValidOvertimeWage => '請輸入正確的加班費金額';

  @override
  String get msgInputWorkDuration => '請輸入工作時數';

  @override
  String get labelLeaveType => '假別名稱';

  @override
  String get labelLeaveDuration => '請假時數';

  @override
  String get labelLeaveDeductionAmount => '扣薪金額';

  @override
  String get labelCalculationRule => '計算規則';

  @override
  String get labelFormula => '計算公式';

  @override
  String get labelResult => '計算結果';

  @override
  String get labelCustomAmount => '自訂金額';

  @override
  String get msgInputValidAmount => '請輸入正確的金額';

  @override
  String get labelLeaveDeductionSettings => '請假扣薪設定';

  @override
  String labelLeaveTypeDeductionSettings(Object type) {
    return '$type扣薪設定';
  }

  @override
  String labelLeaveTypeDeductionMode(Object type) {
    return '$type扣薪模式';
  }

  @override
  String labelLeaveTypeDeductionRecords(Object type) {
    return '$type扣薪紀錄';
  }

  @override
  String get labelFormulaColon => '計算公式：';

  @override
  String get labelDeductionAmountColon => '扣減金額：';

  @override
  String get suffixPerHour => '/小時';

  @override
  String labelLeaveTypeDeductionAmount(Object type) {
    return '$type 扣薪金額';
  }

  @override
  String formulaLeaveDeduction(Object amount, Object hours, Object total) {
    return '$amount/時 × $hours 小時 = $total';
  }

  @override
  String formulaLeaveDeductionPercent(
    Object mult,
    Object salary,
    Object hours,
    Object total,
  ) {
    return '$mult% × $salary × $hours 小時 = $total';
  }

  @override
  String get labelWorkDuration => '工作時數';

  @override
  String get labelRequiredHours => '正常工時';

  @override
  String get hintRequiredHoursSubtitle => '※ 請輸入扣除休息後的「實際工時」（通常為 8.0）';

  @override
  String get labelOvertimeFee => '加班費';

  @override
  String get hintInputAmount => '請輸入金額';

  @override
  String msgAutoCalcFailed(Object error) {
    return '自動計算失敗：$error';
  }

  @override
  String msgComprehensiveHours(Object hours) {
    return '總計 $hours';
  }

  @override
  String get suffixHours => '小時';

  @override
  String formatDateMW(Object month, Object weekday) {
    return '$month $weekday';
  }

  @override
  String formatDateMDW(Object month, Object day, Object weekday) {
    return '$month月$day日 $weekday';
  }

  @override
  String get workSystemFullTitle0 => '快速記加班 ｜ 月薪族首選';

  @override
  String get workSystemFullTitle1 => '時薪或日薪 ｜ 兼職打工專用';

  @override
  String get workSystemFullTitle2 => '全記錄模式 ｜ 完整工時對帳';

  @override
  String get workSystemDescription0Tw => '平時免紀錄，只記加班時數。自動換算 1.34 / 1.67 倍加班費。';

  @override
  String get workSystemDescription1Tw => '支援時薪或日薪，記錄工時後自動計算薪資與加班費。';

  @override
  String get workSystemDescription2Tw => '精算工時與薪資。記錄總工時或上下班時間，自動判定國定假日並計算加班。';

  @override
  String get workSystemDescription3Tw => '適合每月有固定總工時的制度。月底自動加總，精算超出月度規定時數的加班費。';

  @override
  String get workSystemDescription0Jp => '僅直接輸入加班時間。無需每日打卡即可計算加班費。';

  @override
  String get workSystemDescription1Jp => '支援時薪或日薪。輸入工作時間，自動計算夜更津貼和加班費。';

  @override
  String get workSystemDescription2Jp =>
      '記錄每日工作時間。自動按日彙總超過 8 小時/天或 40 小時/週的加班費。';

  @override
  String get workSystemDescription3Jp =>
      '不計算每日加班，僅在月末彙總超過法定月上限（如 171.4 小時）的部分。';

  @override
  String get workSystemDescription0Ko => '僅輸入加班時間，自動計算 1.5 倍延長/假日加班費。';

  @override
  String get workSystemDescription1Ko => '支援時薪或日薪。輸入工時，自動計算夜間津貼和加班費。';

  @override
  String get workSystemDescription2Ko => '記錄每日工時，自動按日彙總超過 8 小時的加班費及夜更津貼。';

  @override
  String get workSystemDescription3Ko => '不計算每日加班，僅在月末彙總超過月度規定工時的部分。';

  @override
  String get workSystemDescription0Th => '只記錄加班時數，按泰國勞動法自動計算倍率。';

  @override
  String get workSystemDescription1Th => '支援時薪或日薪，記錄工時後計算薪資與加班費。';

  @override
  String get workSystemDescription2Th => '記錄全部工時，按普通工作日/每週休息日/法定假日分別計算加班。';

  @override
  String workSystemDescription0Contract(Object area) {
    return '$area記加班：僅輸入加班時間，按合約費率自動計算加班費。';
  }

  @override
  String workSystemDescription1Contract(Object area) {
    return '$area時薪或日薪：記錄工時後按合約費率自動計算薪資與加班費。';
  }

  @override
  String workSystemDescription2Contract(Object area) {
    return '$area綜合工時：精算工時與薪資，按日類型與合約費率計算加班費。';
  }

  @override
  String get contractRateSectionTitle => '加班費率';

  @override
  String contractRateSectionHint(Object area) {
    return '依合約設定加班費率（倍率），可設為 0。$area無法定加班公式，請按僱傭合約填寫。';
  }

  @override
  String get contractRateMultiplierUnit => '倍';

  @override
  String get contractRateInputHint => '例如 1.5';

  @override
  String get contractRateWeekday => '平日加班費率';

  @override
  String get contractRateRestDay => '休息日加班費率';

  @override
  String get contractRateHoliday => '法定假日加班費率';

  @override
  String get contractNightPremiumEnable => '夜更津貼';

  @override
  String get contractRateNight => '夜更津貼倍率';

  @override
  String get contractNightWindowTitle => '夜更時段';

  @override
  String get contractNightWindowHint =>
      '此時段內的工時，會在原有薪金外另加夜更津貼。開始時間晚於結束時間表示跨日（例如 22:00–05:00）。';

  @override
  String get contractNightStart => '開始時間';

  @override
  String get contractNightEnd => '結束時間';

  @override
  String get contractLateNightFieldLabel => '夜更時數';

  @override
  String get contractDayTypeWeekday => '平日';

  @override
  String get contractDayTypeRestDay => '休息日';

  @override
  String get contractDayTypeHoliday => '法定假日';

  @override
  String get contractOvertimeLabelWeekday => '平日加班';

  @override
  String get contractOvertimeLabelRestDay => '休息日加班';

  @override
  String get contractOvertimeLabelHoliday => '法定假日加班';

  @override
  String get contractOvertimeLabelNight => '夜更津貼';

  @override
  String get contractHourlyRuleWeekday => '平日：正常工時內正常薪金；超出部分 × 時薪 × 平日費率';

  @override
  String get contractHourlyRuleRestDay => '休息日：全部工時 × 時薪 × 休息日費率';

  @override
  String get contractHourlyRuleHoliday => '法定假日：全部工時 × 時薪 × 法定假日費率';

  @override
  String get contractMonthlyRuleWeekday => '平日：正常工時內已含月薪；超出部分 × 時薪 × 平日費率';

  @override
  String get contractMonthlyRuleRestDay => '休息日：全部工時 × 時薪 × 休息日費率';

  @override
  String get contractMonthlyRuleHoliday => '法定假日：全部工時 × 時薪 × 法定假日費率';

  @override
  String get contractNightRule =>
      '夜更津貼＝夜更時數 × 時薪 × 倍率，只計額外加給。例如倍率 0.5，即每小時多付半倍薪金。';

  @override
  String get contractRateNightHint => '例如 0.5（另加半倍）';

  @override
  String contractHourlyAutoCalcHint(
    Object monthly,
    Object divisor,
    Object hourly,
  ) {
    return '月薪 $monthly ÷ $divisor = 時薪 $hourly';
  }

  @override
  String get workSystemFullTitle3 => '月度加班計算 ｜ 月結對賬首選';

  @override
  String get labelMonthlyStandardHours => '月度規定工時';

  @override
  String get hintMonthlyStandardHours => '當月累積工時超過此值後，超出部分按加班計算';

  @override
  String hintMonthlyStandardHoursAuto(int workDays) {
    return '預設：$workDays 個工作日 × 8 小時（已排除週末與法定假日）';
  }

  @override
  String get hintMonthlyStandardHoursGrid =>
      '點擊月份可設定該月總規定工時。未單獨設定的月份將按工作日（排除週末與法定假日）× 8 小時自動計算。';

  @override
  String get onboardingSelectTitle => '請選擇您的計薪方式';

  @override
  String get onboardingSkipSetup => '稍後再設定';

  @override
  String get onboardingOptionTitle0 => '月薪制（固定工時）';

  @override
  String get onboardingOptionDesc0 => '每天固定上班 8 小時，週休二日';

  @override
  String get onboardingOptionTitle1 => '月薪制（排班 / 變形工時）';

  @override
  String get onboardingOptionDesc1 => '班表不固定，單日正常工時可能超過 8 小時';

  @override
  String get onboardingOptionTitle2 => '時薪或日薪';

  @override
  String get onboardingOptionDesc2 => '按小時或按天計薪，想算薪水總額';

  @override
  String get onboardingOptionTitle3 => '彈性工時';

  @override
  String get onboardingOptionDesc3 => '不計算每日加班，以每月總工時計算加班';

  @override
  String get onboarding2Title => '您最想記錄什麼？';

  @override
  String get onboarding2OptionTitle0 => '我只想記「加班時數」';

  @override
  String get onboarding2OptionDesc0 => '適合不需精確打卡，只想快速算出加班費的您';

  @override
  String get onboarding2OptionTitle1 => '我想記「上下班時間」';

  @override
  String get onboarding2OptionDesc1 => '自動計算工時與加班，適合需要與打卡鐘對帳的您';

  @override
  String get onboarding2OptionTitle2 => '我想記「每日總工時」';

  @override
  String get onboarding2OptionDesc2 => '直接填寫工時長度，適合排班制或追求效率的您';

  @override
  String get labelFormulaShort => '公式：';

  @override
  String get labelDescriptionShort => '說明：';

  @override
  String get msgSaveSuccessShort => '儲存成功';

  @override
  String get labelFixedAmount => '固定金額';

  @override
  String get labelPercentOfHourly => '依時薪比例';

  @override
  String get labelSelectDeductionMode => '選擇扣薪設定方式';

  @override
  String get hintDeductionFormula => '說明：百分比 × 時薪 = 每小時扣款金額';

  @override
  String get hintDeductionPerHour => '提示：此處顯示為每小時扣薪額，實際扣薪將依請假時數自動計算。';

  @override
  String get labelCustomLeaveTypes => '自建假別';

  @override
  String get btnAddCustomLeaveType => '新增假別';

  @override
  String get dialogAddCustomLeaveTypeTitle => '新增假別';

  @override
  String get labelLeaveTypeName => '假別名稱';

  @override
  String get labelCustomLeavePaid => '有薪假（不扣薪）';

  @override
  String get labelPaidLeaveShort => '有薪';

  @override
  String get labelUnpaidLeaveShort => '無薪';

  @override
  String get hintCustomLeaveTypesEmpty => '可新增公司自有假別，例如婚假、喪假、生理假。';

  @override
  String dialogDeleteCustomLeaveType(String name) {
    return '確定刪除假別「$name」？已有請假紀錄會保留，但之後無法再選此假別。';
  }

  @override
  String get msgCustomLeaveTypeAdded => '已新增假別';

  @override
  String get msgCustomLeaveTypeDeleted => '已刪除假別';

  @override
  String get msgCustomLeaveTypeNameEmpty => '請輸入假別名稱';

  @override
  String get msgCustomLeaveTypeDuplicate => '已有相同名稱的假別';

  @override
  String get labelDate => '日期';

  @override
  String get autoPrefillLastRecordToast => '已自動帶入上一筆工時紀錄，可於設定中關閉';

  @override
  String get btnAutofillLastRecord => '複製';

  @override
  String get copyLastRecordSuccessToast => '已帶入上一筆工時紀錄';

  @override
  String get copyLastRecordNotFoundToast => '尚無可複製的紀錄';

  @override
  String get btnClearPrefill => '清空';

  @override
  String get dialogAutoPrefillLastRecord => '自動帶入上一筆工時';

  @override
  String get dialogSubtitleAutoPrefillLastRecord =>
      '新增工時時，自動帶入最近一筆工時紀錄（限 14 天內）。';

  @override
  String dialogSubtitleOvertimeByEndTime(String time) {
    return '下班時間 $time，超過該時刻的部分計為加班';
  }

  @override
  String get labelExportFields => '匯出欄位';

  @override
  String exportSelectedFieldCount(Object count) {
    return '已選 $count 個欄位';
  }

  @override
  String displayMonthlySalary(Object symbol, Object value) {
    return '月薪：$symbol$value';
  }

  @override
  String get hintCustomHours => '自訂時數';

  @override
  String get errorRequiredHoursPositive => '請輸入正數';

  @override
  String get labelNoWorkRecords => '暫無工作';

  @override
  String displayOvertimeFee(Object amount) {
    return '加班費：$amount';
  }

  @override
  String displayHourlySalary(Object symbol, Object value) {
    return '時薪：$symbol$value/h';
  }

  @override
  String get labelStandardHours => '規定工時';

  @override
  String get labelActualHours => '實際工時';

  @override
  String get labelMonthlyQuotaExcess => '超出規定';

  @override
  String get hintThresholdQuotaExcess => '實際工時減去月規定工時後的超出部分。';

  @override
  String get labelThresholdPremiumBreakdown => '津貼明細';

  @override
  String get hintThresholdPremiumNote => '假日、夜更等津貼與上方「超出規定」分開計算，同一時段不重複計。';

  @override
  String get labelNoThresholdPremiumData => '本週期無津貼明細';

  @override
  String get labelSalaryBreakdownTitle => '月薪構成';

  @override
  String get hintSalaryBreakdown => '請按薪資單或勞動契約填寫';

  @override
  String get hintHourlySalaryUsage => '用於計算加成工資，可手動修改。';

  @override
  String get labelColumnItem => '項目';

  @override
  String get labelColumnHours => '時間';

  @override
  String get labelColumnAmount => '金額';

  @override
  String get dialogRatingTitle => '喜歡 EasySalary 嗎？';

  @override
  String get dialogRatingMessage => '您的回饋能幫助我們做得更好。';

  @override
  String get btnRatingLater => '稍後再說';

  @override
  String get btnRatingRate => '👍 很好用';

  @override
  String get btnRatingFeedback => '💬 意見回饋';

  @override
  String get weeklyHolidayAllowanceName => '週休津貼';

  @override
  String weeklyHolidayAllowanceDetailTitle(Object name, Object jobName) {
    return '$name ($jobName)';
  }

  @override
  String get labelCalculationMethod => '計算方法';

  @override
  String get labelWeeklyBreakdown => '按週明細';

  @override
  String get labelWeekPeriod => '週次';

  @override
  String get labelAttendanceDays => '出勤天數';

  @override
  String get labelEligibleWeekCount => '符合週數';

  @override
  String get suffixWeekUnit => '週';

  @override
  String get labelTotalAmount => '合計';

  @override
  String weeklyHolidayAllowanceFormulaLine(
    Object name,
    Object hours,
    Object days,
    Object hourlyWage,
    Object dailyHours,
    Object weeklyAmount,
  ) {
    return '$name = (每週 $hours小時 ÷ $days日) × $hourlyWage\n= $dailyHours小時 × $hourlyWage = $weeklyAmount';
  }

  @override
  String weeklyHolidayAllowanceAttendanceDays(Object actual, Object required) {
    return '$actual/$required日';
  }

  @override
  String get weeklyHolidayAllowanceWorkDaysLabel => '週所定工作日';

  @override
  String get weeklyHolidayAllowanceHoursLabel => '週所定工時';

  @override
  String get suffixWorkDayUnit => '日';

  @override
  String get workSystemDescription0Id => '只記錄加班時數，按印尼勞動法（PP 35/2021）階梯倍率計算。';

  @override
  String get workSystemDescription1Id =>
      '支援時薪或日薪，記錄工時後按平日 1.5/2.0、休息日/假日 2/3/4 階梯計算。';

  @override
  String get workSystemDescription2Id =>
      '記錄全部工時，按普通工作日/每週休息日/法定假日分別用應工時階梯計算加班。';

  @override
  String get workSystemDescription0Sg =>
      '只記錄加班時數，按新加坡僱傭法令（MOM）休息日日薪台階與 1.5 倍加班計算。';

  @override
  String get workSystemDescription1Sg =>
      '支援時薪或日薪：平日超出應工時 1.5×；休息日按日薪台階；公共假日=工時×時薪+額外 1 日薪+超出加班。';

  @override
  String get workSystemDescription2Sg => '記錄全部工時，按工作日/休息日/公共假日與應工時分別計算加班加給。';

  @override
  String get workSystemDescription0Us => '只記錄加班時數，按美國聯邦 FLSA 或加州規則計算（非豁免）。';

  @override
  String get workSystemDescription1Us =>
      '支援時薪或日薪，按聯邦每週 40 小時或加州每日/第7天/每週規則計算加班。';

  @override
  String get workSystemDescription2Us => '記錄全部工時，按所選美國加班規則（聯邦或加州）計算。';

  @override
  String get aiAssistantTitle => 'AI 助手';

  @override
  String get aiAssistantGreetingOt =>
      '你好，我是薪水算算助手。\n試吓：「今日加班 2 個鐘」「呢個月加班幾耐」「休息日加班點算」';

  @override
  String get aiAssistantGreetingFull =>
      '你好，我是薪水算算助手。\n試吓：「今日返咗 11 個鐘」「呢個月加班幾耐」「休息日加班點算」';

  @override
  String get aiAssistantGreetingHourly =>
      '你好，我是薪水算算助手。\n試吓：「今日做咗 6 個鐘」「呢個月一共幾多錢」「休息日加班點算」';

  @override
  String get aiModeText => '文字';

  @override
  String get aiModeVoice => '語音';

  @override
  String get aiInputHintOt => '記加班、查今月、問規則…';

  @override
  String get aiInputHintFull => '記工時、查加班、問規則…';

  @override
  String get aiInputHintHourly => '記工時、查收入、問規則…';

  @override
  String get aiVoiceTapToSpeak => '按住講';

  @override
  String get aiVoiceStop => '鬆開傳送';

  @override
  String get aiVoiceTranscribing => '辨識中…';

  @override
  String get aiVoiceSending => '傳送中…';

  @override
  String aiRequestFailed(Object error) {
    return '請求失敗：$error';
  }

  @override
  String get aiEmptyReply => '我未能產生文字回覆，請換種說法再試一次。';

  @override
  String get aiProcessedOk => '已處理完成。';

  @override
  String get aiSpeechUnavailable => '需要咪高峰權限先用到語音輸入。請喺系統設定開啟，或者改用文字。';

  @override
  String get aiVoiceEmpty => '聽唔清，請再講一次，或者改用文字。';

  @override
  String aiInputTooLong(int max) {
    return '內容過長（最多 $max 字）。';
  }

  @override
  String get aiErrorAppCheck =>
      'App Check 驗證失敗。請確認已在 Firebase Console 登記而家裝置嘅 debug token。';

  @override
  String get aiErrorTimeout => 'AI 請求逾時，請檢查網絡後重試。';

  @override
  String get aiErrorRateLimit => 'App Check 請求過於頻繁，請等待 5–10 分鐘後再試。';

  @override
  String get aiErrorFirebaseTimeout => 'Firebase 初始化逾時，請確認網絡與 App Check 設定後重試。';

  @override
  String aiErrorDailyLimit(int limit) {
    return '今日 AI 次數已用完（$limit 次）。明日再試，或用手動記工。';
  }

  @override
  String get aiChatHistory => '對話紀錄';

  @override
  String get aiChatNew => '新對話';

  @override
  String get aiChatEmpty => '未有對話。\n撳「新對話」開始。';

  @override
  String get aiChatUntitled => '未命名對話';

  @override
  String get aiChatDeleteTitle => '刪除對話？';

  @override
  String get aiChatDeleteContent => '將從本機刪除該對話。';

  @override
  String aiChatMessageCount(int count) {
    return '$count 則訊息';
  }

  @override
  String get schedulePageTitle => '排班';

  @override
  String get scheduleManagementTitle => '排班管理';

  @override
  String get workPatternFixed => '固定班';

  @override
  String get workPatternRoster => '排班';

  @override
  String get scheduleShiftTypes => '班別';

  @override
  String get scheduleNoRule => '還沒有排班。可以幾天一輪，或按星期排。';

  @override
  String get scheduleSetCycle => '幾天一輪';

  @override
  String get scheduleSetWeekdays => '按星期排';

  @override
  String scheduleCycleSummary(int work, int rest) {
    return '做$work休$rest';
  }

  @override
  String get scheduleWeekdaySummary => '每週固定上班';

  @override
  String schedulePlannedHoursValue(String hours) {
    return '上班日 $hours 小時';
  }

  @override
  String get scheduleStartDate => '開始日期';

  @override
  String get scheduleWorkDays => '上班幾天';

  @override
  String get scheduleRestDays => '休息幾天';

  @override
  String get schedulePlannedHours => '應上班時數';

  @override
  String get scheduleRestMark => '休';

  @override
  String get scheduleHolidayMark => '節';

  @override
  String get scheduleHolidayNote => '法定假期，班不順延';

  @override
  String get scheduleSkipHolidays => '法定假期跳過';

  @override
  String get scheduleSkipHolidaysHint => '這天不排班，後面的班順延';

  @override
  String get scheduleHolidaySkipNote => '法定假期，這天不排，後面的班順延';

  @override
  String get scheduleEditDay => '修改這一天';

  @override
  String get scheduleFollowRule => '按排班規則';

  @override
  String get scheduleMarkRest => '這天休息';

  @override
  String get scheduleClearDay => '取消這天';

  @override
  String get scheduleThisDayEmpty => '這天沒有排班';

  @override
  String get scheduleThisDayRest => '休息';

  @override
  String get scheduleSave => '儲存';

  @override
  String get schedulePickWeekday => '請至少選一天';

  @override
  String scheduleCycleDay(int day) {
    return '第$day天';
  }

  @override
  String get scheduleEndDate => '結束日期';

  @override
  String get scheduleNoEnd => '一直重複';

  @override
  String get scheduleThisMonth => '當月';

  @override
  String get scheduleThisWeek => '當前週';

  @override
  String get scheduleDeleteSegment => '刪除這段排班';

  @override
  String get scheduleAddShift => '再加一班';

  @override
  String get scheduleRemoveShift => '去掉這一班';

  @override
  String get scheduleSecondShift => '第二班';
}

/// The translations for Chinese, as used in Taiwan (`zh_TW`).
class AppLocalizationsZhTw extends AppLocalizationsZh {
  AppLocalizationsZhTw() : super('zh_TW');

  @override
  String get appTitle => '薪水算算老闆版';

  @override
  String get tabHome => '首頁';

  @override
  String get tabClockIn => '打卡';

  @override
  String get tabMine => '我的';

  @override
  String get btnAddOvertime => '加班';

  @override
  String get btnAddRecord => '記工時';

  @override
  String get btnAddHours => '工時';

  @override
  String get labelNetSalary => '實領薪資';

  @override
  String get labelWorkHours => '工作時數';

  @override
  String get labelWorkIncome => '預計收入';

  @override
  String get actionCalendar => '日曆';

  @override
  String get actionExport => '匯出';

  @override
  String get actionBackup => '備份資料';

  @override
  String get actionStatistics => '統計';

  @override
  String get sectionTodayRecords => '今日紀錄';

  @override
  String get emptyTodayRecords => '尚無紀錄，點擊開始記工時。';

  @override
  String get emptyTodayRecordsTitle => '今日尚無紀錄。';

  @override
  String get emptyTodayRecordsHint => '輕觸開始記工時';

  @override
  String get dialogDeleteTitle => '確認刪除';

  @override
  String get dialogDeleteContent => '確定要刪除這筆紀錄嗎？';

  @override
  String get btnCancel => '取消';

  @override
  String get btnDelete => '刪除';

  @override
  String get btnConfirm => '確定';

  @override
  String get btnStart => '開始';

  @override
  String get splashTagline => '簡單記工時，精準算薪水';

  @override
  String get splashAgreeText => '點擊『開始』即代表您同意';

  @override
  String get loginAgreePrefix => '註冊或登入即表示您同意本程式的';

  @override
  String get loginAgreeAnd => '與';

  @override
  String get splashPrivacyPolicy => '隱私權政策';

  @override
  String get labelJobFilter => '工作篩選：';

  @override
  String get labelAllJobs => '全部工作';

  @override
  String get labelSelectColor => '選擇顏色';

  @override
  String get labelRecordColorHint => '為此紀錄選擇一個顏色，將會同步顯示在日曆中。';

  @override
  String get btnLogin => '立即登入';

  @override
  String get msgBackupStarted => '開始備份...';

  @override
  String get msgBackupCompleted => '備份完成';

  @override
  String msgBackupFailed(Object error) {
    return '備份失敗: $error';
  }

  @override
  String msgManualBackupSuccess(Object count) {
    return '備份成功 $count 筆';
  }

  @override
  String get msgBackupNothingPending => '沒有需要備份的';

  @override
  String get labelLocating => '定位中...';

  @override
  String get labelLocationUnknownPermission => '無法定位 (需權限)';

  @override
  String get labelLocationUnknown => '未知位置';

  @override
  String get msgClockInSuccess => '上班打卡成功';

  @override
  String get msgClockInBeforeClockOut => '尚未上班打卡，請先進行上班打卡';

  @override
  String get msgClockOutSuccess => '下班打卡成功，辛苦了！';

  @override
  String get msgUpdateClockInFailed => '已下班，無法修改上班打卡時間';

  @override
  String get msgUpdateClockInSuccess => '上班時間已更新';

  @override
  String get msgUpdateClockOutSuccess => '下班時間已更新';

  @override
  String msgClockOutSuccessWithHours(Object hours) {
    return '下班成功，工時：$hours';
  }

  @override
  String msgUpdateClockOutSuccessWithHours(Object hours) {
    return '已更新，工時：$hours';
  }

  @override
  String get msgPleaseClockInFirst => '尚未上班打卡，請先進行上班打卡';

  @override
  String get msgUndoClockOutNoMatch => '找不到對應打卡記錄，下班狀態已清除，請到日曆核對或刪除記錄';

  @override
  String msgJobWorkHours(Object job, Object hours) {
    return '$job工作$hours';
  }

  @override
  String get msgPleaseAddJobFirst => '請先新增工作項目';

  @override
  String get msgPleaseSetHourlyBase => '請先設定時薪';

  @override
  String get msgPleaseSetSalary => '請先設定薪資';

  @override
  String msgSaveFailed(Object error) {
    return '儲存失敗：$error';
  }

  @override
  String get labelPleaseSelectJob => '選擇工作';

  @override
  String get labelPleaseSetCompanyName => '請先輸入公司名稱';

  @override
  String get labelJobDefault => '工作';

  @override
  String get btnUpdateClock => '更新時間';

  @override
  String get labelNotClocked => '尚未打卡';

  @override
  String msgClockedAt(Object time) {
    return '$time已打卡';
  }

  @override
  String get btnClockIn => '上班打卡';

  @override
  String get btnClockOut => '下班打卡';

  @override
  String get btnClocked => '已打卡';

  @override
  String get incompletePunchBannerTitle => '未完成打卡';

  @override
  String incompletePunchBannerMessage(String date, String time) {
    return '$date $time 已上班，尚未下班';
  }

  @override
  String get btnMakeUpClockOut => '補打下班';

  @override
  String get btnClockOutNow => '立即下班';

  @override
  String get btnDismissIncompletePunch => '放棄';

  @override
  String get dialogDismissIncompleteTitle => '放棄此次打卡？';

  @override
  String get dialogDismissIncompleteContent => '將清除該日的上班打卡記錄，且不會記入工時。';

  @override
  String get notificationIncompletePunchTitle => '尚有未完成打卡';

  @override
  String notificationIncompletePunchBody(String date, String time) {
    return '$date $time 已上班，請補打下班';
  }

  @override
  String get labelLoginClick => '點擊登入';

  @override
  String get labelGuestMode => '訪客模式';

  @override
  String get labelClickAvatarLogin => '登入帳戶以同步資料';

  @override
  String get labelDataEncryptionOn => '資料加密保護中';

  @override
  String get labelUser => '名稱';

  @override
  String get labelNotLoggedIn => '未登入';

  @override
  String get labelClockIn => '上班';

  @override
  String get labelClockOut => '下班';

  @override
  String get notificationClockInTitle => '早安！記得打卡上班喔';

  @override
  String get notificationClockInBody => '開啟活力的一天，別忘了打卡紀錄出勤！';

  @override
  String get notificationClockOutTitle => '辛苦了！下班記得打卡';

  @override
  String get notificationClockOutBody => '忙完就快點回家休息，別忘了打卡再走喔！';

  @override
  String notificationShiftClockInTitle(String shift) {
    return '「$shift」上班打卡提醒';
  }

  @override
  String notificationShiftClockOutTitle(String shift) {
    return '「$shift」下班打卡提醒';
  }

  @override
  String get notificationWorkHoursTitle => '工時紀錄提醒';

  @override
  String get notificationWorkHoursBody => '記得記錄今天的工時哦！';

  @override
  String get msgLogout => '已登出';

  @override
  String get menuDeleteAccount => '刪除帳號';

  @override
  String get dialogDeleteAccountTitle => '刪除帳號';

  @override
  String get dialogDeleteAccountContent => '此操作無法復原。您的帳號及雲端備份資料將被永久刪除，確定要繼續嗎？';

  @override
  String get msgDeleteAccountSuccess => '帳號已刪除';

  @override
  String msgDeleteAccountFailed(Object error) {
    return '刪除失敗：$error';
  }

  @override
  String get msgDeleteAccountReauthRequired => '為了帳號安全，請先登出並重新登入後再刪除帳號';

  @override
  String get btnDeleteAccountConfirm => '確認刪除';

  @override
  String get dialogLogoutTitle => '確認登出';

  @override
  String get dialogLogoutContent => '確定要登出目前帳號嗎？';

  @override
  String get msgLoginRequired => '請先登入';

  @override
  String msgInviteShare(Object inviteCode) {
    return '我在使用《打卡記工時》App，推薦你也一起用！註冊時填寫我的邀請碼：$inviteCode，即可獲得專屬 VIP 福利喔！';
  }

  @override
  String get dialogInviteCodeTitle => '輸入邀請碼';

  @override
  String get inputInviteCodeHint => '請輸入好友的邀請碼';

  @override
  String get msgInviteCodeSuccess => '兌換成功！';

  @override
  String get msgInviteCodeFailed => '兌換失敗，請確認邀請碼是否正確';

  @override
  String get btnLogout => '登出';

  @override
  String get btnLoginImmediately => '立即登入';

  @override
  String get menuVipStatus => '專業版狀態';

  @override
  String get labelActivated => '已啟用';

  @override
  String get labelNotActivated => '未啟用';

  @override
  String menuPro(String appName) {
    return '$appName專業版';
  }

  @override
  String get proPaywallTitle => '升級專業版';

  @override
  String proPaywallHeadline(String appName) {
    return '升級$appName專業版';
  }

  @override
  String get proPaywallSubtitle => '自動備份、雲端還原、報表匯出。';

  @override
  String proSaveBadge(int percent) {
    return '省 $percent%';
  }

  @override
  String proYearlyPerMonthHint(String price) {
    return '約合 $price/月';
  }

  @override
  String proMonthlyBilledHint(String price) {
    return '每月 $price';
  }

  @override
  String get proLinkTerms => '服務條款';

  @override
  String get proLinkPrivacy => '隱私權政策';

  @override
  String get proFeatureAi => 'AI 助理每日可用次數更多';

  @override
  String get proFeatureBackup => '自動備份資料到雲端';

  @override
  String get proFeatureRestore => '從雲端還原資料';

  @override
  String get proFeatureExport => '匯出工時與薪資報表';

  @override
  String get proSubscribeMonthly => '每月訂閱';

  @override
  String get proSubscribeYearly => '每年訂閱';

  @override
  String get proSubscribeLifetime => '一次買斷';

  @override
  String get proManageSubscription => '管理訂閱';

  @override
  String get proLifetimeOwnedCta => '完成';

  @override
  String get proActiveHeadline => '您已啟用專業版';

  @override
  String proActiveLead(String store) {
    return '以下功能已可使用。如需取消或變更方案，請至 $store 設定。';
  }

  @override
  String get proActiveLeadLifetime => '您已一次買斷專業版，以下功能已永久可用。';

  @override
  String get proBenefitsTitle => '專業版權益';

  @override
  String get proPlansTitle => '選擇方案';

  @override
  String get proUpgradeCta => '立即升級';

  @override
  String get proRestorePurchases => '恢復購買';

  @override
  String get proRestoreSuccess => '已恢復專業版';

  @override
  String get proRestoreNothing => '找不到可恢復的購買紀錄';

  @override
  String get proPurchaseSuccess => '已啟用專業版';

  @override
  String get proPurchaseFailed => '購買失敗，請稍後再試';

  @override
  String get proOfferingsUnavailable => '暫時無法載入訂閱方案，請稍後再試';

  @override
  String get proNotConfigured => '暫時無法完成購買，請稍後再試';

  @override
  String proLegalNote(String store) {
    return '費用將透過 $store 收取並自動續訂，可隨時在 $store 設定中取消。';
  }

  @override
  String get proAiQuotaExceeded => '今日 AI 次數已用完。升級專業版可提高每日可用次數。';

  @override
  String get proAutoBackupNeedsPro => '自動備份為專業版功能，「立即備份」仍可免費使用。';

  @override
  String get proCloudRestoreNeedsPro => '從雲端還原為專業版功能。';

  @override
  String get proBadgeLabel => '專業版';

  @override
  String get exportFormatCsv => 'CSV';

  @override
  String get exportFormatPdf => 'PDF 報表';

  @override
  String get exportPdfTitle => '工時報表';

  @override
  String get menuAutoBackup => '自動備份';

  @override
  String get msgLoginRequiredBackup => '請先登入帳號';

  @override
  String get menuBackupNow => '立即雲端備份';

  @override
  String labelUnsyncedItems(Object count) {
    return '$count 筆資料待備份';
  }

  @override
  String get labelAllBackedUp => '已全部備份';

  @override
  String get menuRestoreFromCloud => '還原雲端紀錄';

  @override
  String get dialogSyncCloudTitle => '同步雲端資料';

  @override
  String get dialogSyncCloudDesc =>
      '將自動整合多裝置紀錄，確保您的資料更新至最新狀態；此過程會保留您目前的本地更動，不會進行覆蓋';

  @override
  String get labelSyncProgress => '同步進度';

  @override
  String get msgSyncCompleted => '同步完成';

  @override
  String msgSyncCompletedWithCounts(Object workRecords) {
    return '已還原 $workRecords 筆工時紀錄。';
  }

  @override
  String msgSyncFailed(Object error) {
    return '同步失敗：$error';
  }

  @override
  String get btnSyncNow => '立即同步';

  @override
  String get msgLoginRequiredBackupNow => '請先登入帳號以進行備份';

  @override
  String menuInvite(Object count) {
    return '邀請好友 (已成功邀請 $count 人)';
  }

  @override
  String get menuInviteSubtitle => '邀請新好友註冊，雙方皆可獲得 VIP 天數';

  @override
  String get menuInputInviteCode => '輸入邀請碼';

  @override
  String get menuSettings => '設定';

  @override
  String get menuAbout => '關於程式';

  @override
  String get menuShareApp => '分享 App';

  @override
  String get msgShareApp => '最近用「薪水算算」記工時、算薪水，真的方便很多！加班費、薪資直接算，推薦你也試試看～';

  @override
  String get menuFeedback => '意見回饋';

  @override
  String get menuRateApp => '給我們評分 ⭐⭐⭐⭐⭐';

  @override
  String get export_header_shift => '排班';

  @override
  String get export_header_normal_wage => '基本薪資';

  @override
  String get export_header_leave_deduction => '請假扣款';

  @override
  String get export_header_leave_duration_hours => '請假時數 (小時)';

  @override
  String get export_header_work_day_type => '當日性質';

  @override
  String get export_header_is_emergency => '是否為緊急出勤';

  @override
  String get export_header_late_night_duration => '深夜時數 (小時)';

  @override
  String get export_header_late_night_wage => '深夜津貼';

  @override
  String get export_dialog_select_fields => '選擇匯出欄位';

  @override
  String get export_dialog_section_basic => '基本欄位';

  @override
  String get export_dialog_section_income => '薪資相關';

  @override
  String get export_dialog_section_leave => '請假與假別';

  @override
  String get export_error_file_not_exists => '檔案已不存在';

  @override
  String export_error_cannot_open_file(Object msg) {
    return '無法開啟檔案：$msg';
  }

  @override
  String get export_error_share_failed => '分享失敗';

  @override
  String get export_confirm_delete_title => '確認刪除';

  @override
  String export_confirm_delete_content(Object fileName) {
    return '確定要刪除此匯出檔案嗎？\n$fileName';
  }

  @override
  String get export_button_delete => '刪除';

  @override
  String get export_error_select_one_field => '請至少選擇一個欄位';

  @override
  String get export_history_prev_cycle => '上一區間';

  @override
  String get export_history_next_cycle => '下一區間';

  @override
  String get export_history_title => '匯出紀錄';

  @override
  String get export_button_share => '分享';

  @override
  String labelDeviceId(Object deviceId) {
    return 'Device ID: $deviceId';
  }

  @override
  String get reminderBefore5Min => '上班前 5 分鐘';

  @override
  String get reminderBefore10Min => '上班前 10 分鐘';

  @override
  String get reminderBefore15Min => '上班前 15 分鐘';

  @override
  String get reminderBefore30Min => '上班前 30 分鐘';

  @override
  String get reminderBefore1Hour => '上班前 1 小時';

  @override
  String get reminderAfter5Min => '下班後 5 分鐘';

  @override
  String get reminderAfter10Min => '下班後 10 分鐘';

  @override
  String get reminderAfter15Min => '下班後 15 分鐘';

  @override
  String get reminderAfter30Min => '下班後 30 分鐘';

  @override
  String get reminderAfter1Hour => '下班後 1 小時';

  @override
  String get reminderAtClockOutTime => '下班時間';

  @override
  String get dialogSelectReminderTime => '選擇提醒時間';

  @override
  String get dialogSelectClockInTime => '設定上班時間';

  @override
  String get dialogSelectClockOutTime => '設定下班時間';

  @override
  String get labelClockInTime => '上班時間';

  @override
  String get labelClockOutTime => '下班時間';

  @override
  String get labelReminderTime => '提醒時間';

  @override
  String msgUrlLaunchFailed(Object url) {
    return '無法開啟連結: $url';
  }

  @override
  String get msgCheckingUpdate => '正在檢查更新...';

  @override
  String get menuCheckUpdate => '版本更新';

  @override
  String get dialogCheckUpdateTitle => '版本更新';

  @override
  String get msgAppIsLatest => '目前已是最新版本';

  @override
  String get appBarTitleAbout => '關於我們';

  @override
  String get menuTerms => '服務條款';

  @override
  String get menuPrivacy => '隱私權政策';

  @override
  String get menuContact => '聯絡開發者';

  @override
  String get dialogAddHourlyWageTitle => '新增工作項目';

  @override
  String get dialogEditHourlyWageTitle => '編輯工作項目';

  @override
  String get labelJobName => '工作名稱';

  @override
  String get hintJobName => '請輸入工作名稱';

  @override
  String get labelHourlyWage => '時薪';

  @override
  String get emptyHourlyWageJobs => '尚無工作，點擊新增';

  @override
  String get hourlyJobReorderHint => '長按並拖曳可調整排序';

  @override
  String get btnAdd => '新增';

  @override
  String get labelAgreedHourlyWage => '約定時薪';

  @override
  String get labelWageModeHourly => '時薪';

  @override
  String get labelWageModeDaily => '日薪';

  @override
  String get labelDailyWage => '日薪';

  @override
  String get labelStandardHoursPerDay => '每日規定工時';

  @override
  String get hintStandardHoursPerDay => '請輸入每日規定工時';

  @override
  String get labelDerivedHourlyWage => '折合時薪';

  @override
  String get btnFullAttendance => '做滿一天';

  @override
  String get hintDailyWage => '請輸入日薪';

  @override
  String get hintAgreedHourlyWage => '請輸入約定時薪';

  @override
  String get labelHasAllowance => '是否有額外加給？';

  @override
  String get labelAllowanceAmount => '每月固定加給';

  @override
  String get hintAllowanceAmount => '請輸入每月加給總額';

  @override
  String get labelNormalWorkingHours => '當月正常工時';

  @override
  String get hintNormalWorkingHours => '請輸入當月正常工時';

  @override
  String get labelOvertimeBaseHourlyWage => '加班基準時薪';

  @override
  String get labelYes => '是';

  @override
  String get labelNo => '否';

  @override
  String get suffixHourlySalary => '元/小時';

  @override
  String get dialogSetAttendanceDayTitle => '設定計薪起始日';

  @override
  String get dialogSetAttendanceDayDesc => '薪水週期從每月該日起算';

  @override
  String get hintInputAttendanceDay => '請輸入日期 (1-28)';

  @override
  String get suffixDay => '號';

  @override
  String get dialogSetWorkDaysTitle => '設定工作日';

  @override
  String get sectionCurrentWorkSystem => '目前工時模式';

  @override
  String get sectionRelatedSettings => '相關設定';

  @override
  String get settingSalarySettings => '薪資設定';

  @override
  String labelBaseSalary(Object salary) {
    return '基本薪資：$salary元/月';
  }

  @override
  String get labelOvertimeHourlySalary => '時薪';

  @override
  String get settingAttendanceCycle => '結算週期';

  @override
  String get payPeriodSettingsTitle => '結算週期';

  @override
  String get payPeriodSettingsPageTitle => '結算週期設定';

  @override
  String get payPeriodSalaryCycleTitle => '薪水計算週期';

  @override
  String get payPeriodSalaryCycleDesc => '底薪、津貼、扣款與出勤天數依此週期統計';

  @override
  String get payPeriodOvertimeCycleTitle => '加班費計算週期';

  @override
  String get payPeriodOvertimeCycleDesc => '加班時數與加班費依此週期統計，可與薪水週期不同';

  @override
  String get payPeriodTypeWeekly => '每週';

  @override
  String get payPeriodTypeBiweekly => '每 2 週';

  @override
  String get payPeriodTypeSemiMonthly => '每半月';

  @override
  String get payPeriodTypeMonthly => '每月';

  @override
  String get payPeriodWeekStartLabel => '薪資週期起始日';

  @override
  String get payPeriodBiweeklyAnchorHint => '每 2 週從此日期起算';

  @override
  String get payPeriodSemiMonthlyDesc => '1 號～15 號 / 16 號～月末';

  @override
  String get payPeriodPickBiweeklyAnchor => '選擇週期開始日期';

  @override
  String payPeriodPreviewCurrent(Object range) {
    return '薪水週期：$range';
  }

  @override
  String payPeriodSummaryWeekly(Object weekday) {
    return '每週·$weekday起';
  }

  @override
  String payPeriodSummaryBiweekly(Object range) {
    return '每 2 週 $range';
  }

  @override
  String get overtimePayPeriodSplitTitle => '加班費計算週期';

  @override
  String get overtimePayPeriodSplitDesc => '加班費可依獨立週期統計，可與薪水週期不同';

  @override
  String get overtimePayPeriodStartDesc => '每月幾號起算';

  @override
  String overtimePayPeriodPreview(Object range) {
    return '加班費週期：$range';
  }

  @override
  String overtimePayPeriodStatsHint(Object range) {
    return '加班費週期：$range';
  }

  @override
  String get overtimePayPeriodModeSame => '與薪水週期相同';

  @override
  String get overtimePayPeriodModePrevious => '前一個週期';

  @override
  String get overtimePayPeriodModeNext => '後一個週期';

  @override
  String get overtimePayPeriodModeCustom => '自訂（每月指定日期起）';

  @override
  String overtimePayPeriodPreviewSalary(Object range) {
    return '薪水週期：$range';
  }

  @override
  String overtimePayPeriodPreviewOvertime(Object range) {
    return '加班費週期：$range';
  }

  @override
  String labelAttendanceCycleCustom(Object startDay, Object endDay) {
    return '每月 $startDay 號 至 下月 $endDay 號';
  }

  @override
  String get labelAttendanceCycleDefault => '每月 1 號至月底';

  @override
  String get labelAttendanceCyclePickerDefault => '每月 1 號～月底';

  @override
  String labelAttendanceCyclePickerOption(Object startDay, Object endDay) {
    return '每月 $startDay 號～下月 $endDay 號';
  }

  @override
  String get settingMonthlyStandardHours => '每月法定工時';

  @override
  String get settingWorkDays => '上班日設定';

  @override
  String get workSystemOvertime => '快速記加班';

  @override
  String get workSystemHourly => '時薪或日薪';

  @override
  String get workSystemComprehensive => '全記錄模式';

  @override
  String get workSystemMonthlyThreshold => '月度加班計算';

  @override
  String get appBarTitleWorkSystem => '薪資與工時模式';

  @override
  String get weekdayMon => '週一';

  @override
  String get weekdayTue => '週二';

  @override
  String get weekdayWed => '週三';

  @override
  String get weekdayThu => '週四';

  @override
  String get weekdayFri => '週五';

  @override
  String get weekdaySat => '週六';

  @override
  String get weekdaySun => '週日';

  @override
  String get appBarTitleSalarySettings => '薪資設定';

  @override
  String get labelMonthlySalary => '基本月薪';

  @override
  String get labelSalaryEffectiveDate => '生效日期';

  @override
  String get appBarTitleSalaryHistory => '薪資履歷';

  @override
  String get msgSalaryHistoryEmpty => '尚無薪資履歷。儲存薪資設定後會顯示在這裡。';

  @override
  String get dialogDeleteSalaryHistoryContent => '刪除後，該生效日將不再參與基本月薪計算。確定刪除？';

  @override
  String get hintVoidLaterSalaryHistory =>
      '儲存後，比本次生效日更晚的薪資履歷會作廢，基本月薪以本次為準。\n您的打卡、工時記錄不會受影響。';

  @override
  String get labelSalaryHistoryCurrent => '目前生效';

  @override
  String get labelSalaryHistoryVoided => '不再生效';

  @override
  String get btnChangeJob => '換工作';

  @override
  String get appBarTitleNewJobSalarySettings => '新工作薪資設定';

  @override
  String get dialogChangeJobTitle => '換工作';

  @override
  String get dialogChangeJobContent =>
      '將進入新工作設定頁，請重新填寫公司與薪資。儲存後舊工作的打卡與履歷會保留，並作為一份新的工作記入履歷。';

  @override
  String get labelHourlySalary => '時薪';

  @override
  String get labelDeduction => '扣款';

  @override
  String get sectionOvertimeSettings => '加班費計算';

  @override
  String get labelOvertimeMultiplier => '加班費倍率：';

  @override
  String get dialogConfirmSaveTitle => '確認儲存';

  @override
  String get btnSave => '儲存';

  @override
  String get btnSaveChanges => '儲存修改';

  @override
  String get msgSaveSuccess => '儲存成功';

  @override
  String get overtimeNormal => '平日加班';

  @override
  String get overtimeWeekend => '休息日加班';

  @override
  String get overtimeHoliday => '國定假日';

  @override
  String get actionAdd => '新增';

  @override
  String get titleHourlyWage => '時薪';

  @override
  String get hintInputName => '請輸入名稱';

  @override
  String get hintInputRate => '請輸入金額';

  @override
  String get overtimeNight => '夜間加班';

  @override
  String get overtimeOther => '其他加班';

  @override
  String get labelNormal => '平日';

  @override
  String get labelWeekend => '週末';

  @override
  String get labelHoliday => '國定假日';

  @override
  String get labelWeekday => '平日';

  @override
  String get labelRestDay => '休息日';

  @override
  String get labelHolidayDay => '國定假日';

  @override
  String get labelStatutoryHoliday => '例假日';

  @override
  String get labelWorkDayType => '當日類型';

  @override
  String get labelNight => '夜間';

  @override
  String get labelOther => '其他';

  @override
  String get suffixMultiplier => '倍';

  @override
  String get currencySymbol => '\$';

  @override
  String get suffixHourlyRate => '\$/h';

  @override
  String get tabOvertimeStats => '加班統計';

  @override
  String get tabMonthlySalary => '薪資明細';

  @override
  String get labelOvertimeIncome => '加班費收入';

  @override
  String get labelOvertimeDays => '加班天數 (天)';

  @override
  String get labelOvertimeDuration => '總加班時數 (小時)';

  @override
  String get labelOvertimeDurationDist => '加班時數分佈';

  @override
  String get labelSummary => '總覽';

  @override
  String get labelOvertimeOverview => '加班總覽';

  @override
  String get overtimeOverviewByDayType => '按日期類型';

  @override
  String get overtimeOverviewByRate => '按倍率';

  @override
  String get labelNoOvertimeData => '本週期暫無加班紀錄';

  @override
  String get labelOvertimeIncomeAnalysis => '加班費收入分析';

  @override
  String get labelNoData => '暫無紀錄';

  @override
  String get labelBasicItems => '基本項目';

  @override
  String get labelBasicSalary => '基本薪資';

  @override
  String get labelOvertimeSalary => '加班費';

  @override
  String get labelSubsidyItems => '津貼項目';

  @override
  String get btnManageSubsidies => '管理津貼';

  @override
  String get labelDeductionItems => '扣款項目';

  @override
  String get btnManageDeductions => '管理扣款';

  @override
  String get labelNetIncomeMonthly => '本月實收薪資';

  @override
  String get labelTotalIncome => '應領總額';

  @override
  String get labelTotalDeduction => '各項扣除：';

  @override
  String get btnImportLastMonthConfig => '套用上一週期設定';

  @override
  String get msgImportLastMonthNoData => '上一週期沒有配置數據';

  @override
  String msgImportLastMonthSuccess(int count) {
    return '已匯入 $count 個項目';
  }

  @override
  String msgImportLastMonthPartial(int imported, int skipped) {
    return '已匯入 $imported 個項目，$skipped 個項目已存在已跳過';
  }

  @override
  String get msgImportLastMonthAllExists => '所有項目都已存在，無需匯入';

  @override
  String msgImportLastMonthFailed(Object error) {
    return '匯入失敗：$error';
  }

  @override
  String get labelPayableAmount => '應發金額：';

  @override
  String get labelHourlyWorkIncome => '工時計薪';

  @override
  String get btnDeletePermanent => '永久刪除';

  @override
  String dialogEditTitle(Object name) {
    return '編輯 - $name';
  }

  @override
  String get labelItemName => '項目名稱';

  @override
  String get btnDeleteItem => '刪除項目';

  @override
  String dialogAddTitle(Object title) {
    return '新增$title';
  }

  @override
  String btnCustomAdd(Object title) {
    return '自訂新增$title';
  }

  @override
  String get tooltipBack => '返回';

  @override
  String get labelWelcomeBack => '歡迎回來';

  @override
  String get labelLoginMethod => '請選擇登入方式';

  @override
  String get btnLoginGoogle => '使用 Google 帳號登入';

  @override
  String get btnLoginApple => '使用 Apple 帳號登入';

  @override
  String get btnLoginEmail => '使用電子郵件登入 / 註冊';

  @override
  String get titleCreateAccount => '建立帳號';

  @override
  String get titleEmailLogin => '電子郵件登入';

  @override
  String get labelEmail => '電子郵件';

  @override
  String get hintEmail => 'name@example.com';

  @override
  String get labelPassword => '密碼';

  @override
  String get btnSignUp => '註冊';

  @override
  String get btnLoginAction => '登入';

  @override
  String get labelHasAccount => '已有帳號？';

  @override
  String get labelNoAccount => '還沒有帳號嗎？';

  @override
  String get btnGoSignUp => '立即註冊';

  @override
  String get msgInputEmailPassword => '請輸入 Email 與密碼';

  @override
  String get titleEmailRegistered => '此 Email 已被註冊';

  @override
  String get contentEmailRegistered =>
      '此 Email 已被註冊過。\\n\\n如果您先前是透過 Google 或 Apple 帳號登入，請點擊對應的按鈕。\\n\\n若您是使用 Email 註冊，請直接前往登入。';

  @override
  String get btnGoEmailLogin => '電子郵件登入';

  @override
  String get msgWeakPassword => '密碼強度不足，請設定更強的密碼';

  @override
  String get btnForgotPassword => '忘記密碼？';

  @override
  String get titleForgotPassword => '忘記密碼';

  @override
  String get titleEmailSent => '請查收郵件';

  @override
  String get btnResetPassword => '重設密碼';

  @override
  String get msgForgotPasswordHint => '輸入您的 Email 地址，我們將寄送密碼重設連結';

  @override
  String get msgPasswordResetSent => '密碼重設郵件已寄出，請查收信件';

  @override
  String get msgEnterEmailToReset => '請先輸入 Email 地址';

  @override
  String get msgInvalidEmail => 'Email 格式有誤，請重新檢查';

  @override
  String get msgLoginError => '帳號或密碼錯誤。\n提示：若先前曾使用 Google/Apple 登入，請使用對應按鈕。';

  @override
  String get msgUserNotFound => '此 Email 尚未註冊，請先建立帳號';

  @override
  String get msgWrongPassword => '密碼錯誤，請重新輸入';

  @override
  String get msgTooManyRequests => '操作過於頻繁，請稍後再試';

  @override
  String get msgUserDisabled => '此帳號已被停用';

  @override
  String get msgLoggingInPleaseWait => '登入中，請稍候...';

  @override
  String msgOperationFailed(Object error) {
    return '發生錯誤: $error';
  }

  @override
  String get labelDurationOvertime => '加班時數';

  @override
  String get labelDurationWork => '工作時數';

  @override
  String get labelDurationComprehensive => '總工時';

  @override
  String get labelHourlyMultiplier => '時薪倍率';

  @override
  String get btnConfirmOvertime => '確認加班';

  @override
  String get btnConfirmHourly => '確認紀錄';

  @override
  String get btnConfirmComprehensive => '確認工時';

  @override
  String titleCustomMultiplier(Object label) {
    return '自訂$label';
  }

  @override
  String get hintMultiplier => '如: 1.25, 2.5...';

  @override
  String get labelStartTime => '開始時間';

  @override
  String get labelEndTime => '結束時間';

  @override
  String get labelRemark => '備註';

  @override
  String get labelTip => '小費';

  @override
  String get dialogSubtitleTip => '控制是否在彈窗中顯示小費輸入';

  @override
  String get hintEnterTip => '輸入小費金額';

  @override
  String get labelClickToEdit => '按此編輯';

  @override
  String labelHourlySalaryValue(Object value) {
    return '時薪: $value';
  }

  @override
  String get hintRemark => '請輸入備註內容...';

  @override
  String get labelDateColon => '日期：';

  @override
  String get labelSettlementMultiplierColon => '計算倍率：';

  @override
  String get msgConfirmSave => '確定要儲存以上內容嗎？';

  @override
  String get titleConfirmModify => '確認修改';

  @override
  String get labelOvertimeMultiplierSimple => '加班倍率';

  @override
  String get suffixHour => '小時';

  @override
  String get suffixMinute => '分鐘';

  @override
  String get appBarTitleSwitchWorkSystem => '切換工時模式';

  @override
  String get dialogSwitchSystemTitle => '切換工時模式';

  @override
  String msgSwitchSystemConfirm(Object title) {
    return '確定要切換到「$title」嗎？切換後計算方式將隨之調整。';
  }

  @override
  String msgSwitchSuccess(Object title) {
    return '已切換至：$title';
  }

  @override
  String get labelSelected => '選擇';

  @override
  String get separatorComma => '、';

  @override
  String get shiftMorning => '早班';

  @override
  String get shiftMid => '中班';

  @override
  String get shiftNight => '晚班';

  @override
  String get shiftDay => '白班';

  @override
  String get shiftOvernight => '大夜班';

  @override
  String get shiftRest => '休班';

  @override
  String get sectionLeave => '請假';

  @override
  String get dialogTabOvertime => '記加班';

  @override
  String get dialogTabWorkHours => '記工時';

  @override
  String get leavePaid => '有薪假';

  @override
  String get leavePersonal => '事假';

  @override
  String get leaveSick => '病假';

  @override
  String get leaveOther => '其他假';

  @override
  String get leaveSpecial => '特別休假';

  @override
  String get leaveCompensatory => '補休';

  @override
  String get labelLeaveManagement => '假期管理';

  @override
  String get labelCompensatoryLeaveBalance => '可用餘額';

  @override
  String get labelCompensatoryLeaveConverted => '已兌換';

  @override
  String get labelCompensatoryLeaveUsed => '已使用';

  @override
  String labelCompensatoryLeaveRemainingShort(Object hours) {
    return '剩餘 $hours 小時';
  }

  @override
  String labelCompensatoryLeaveHoursValue(Object hours) {
    return '$hours 小時';
  }

  @override
  String get labelCompensatoryConvertRecords => '兌換紀錄';

  @override
  String get labelCompensatoryUseRecords => '使用紀錄';

  @override
  String get emptyCompensatoryConvertRecords => '尚無兌換紀錄';

  @override
  String get emptyCompensatoryUseRecords => '尚無使用紀錄';

  @override
  String get btnConvertOvertimeToCompensatory => '從加班兌換';

  @override
  String get titleConvertOvertimeToCompensatory => '加班兌換補休';

  @override
  String labelCompensatoryConvertMonth(Object year, Object month) {
    return '$year 年 $month 月';
  }

  @override
  String get emptyConvertibleOvertime => '本月暫無加班紀錄';

  @override
  String labelConvertibleOvertimeHours(Object hours) {
    return '可兌換 $hours 小時';
  }

  @override
  String get hintConvertCompensatoryHours => '兌換時數（最小 0.5 小時）';

  @override
  String get msgCompensatoryConvertMinHalfHour => '兌換最小單位為 0.5 小時';

  @override
  String get msgCompensatoryUseMinOneHour => '補休最小單位為 1 小時';

  @override
  String get msgCompensatoryConvertExceed => '超過該筆加班可兌換時數';

  @override
  String get msgConfirmDeleteCompensatoryConvert => '確定刪除這筆兌換？刪除後補休餘額會減少。';

  @override
  String get msgConfirmDeductOvertimePayAfterConvert =>
      '要重算加班費嗎？按兌換後剩下的時數算，加班時長不變。';

  @override
  String labelCompensatoryConvertFromDate(Object date) {
    return '來自加班 $date';
  }

  @override
  String get labelSpecialLeaveQuota => '年度額度';

  @override
  String get hintSpecialLeaveQuotaDays => '請輸入天數，如 7 或 7.5';

  @override
  String labelSpecialLeaveYear(Object year) {
    return '$year 年';
  }

  @override
  String get labelSpecialLeaveUsed => '已使用';

  @override
  String get labelSpecialLeaveRemaining => '剩餘';

  @override
  String labelSpecialLeaveRemainingShort(Object days) {
    return '剩餘 $days 天';
  }

  @override
  String labelSpecialLeaveDaysValue(Object days) {
    return '$days 天';
  }

  @override
  String get labelSpecialLeaveRecords => '使用紀錄';

  @override
  String get emptySpecialLeaveRecords => '尚無特別休假紀錄';

  @override
  String get msgSpecialLeaveMinHalfDay => '特別休假最小單位為 0.5 天（4 小時）';

  @override
  String get actionEdit => '編輯';

  @override
  String get actionDelete => '刪除';

  @override
  String get msgNoDataToday => '今日暫無紀錄。';

  @override
  String get symbolColon => '：';

  @override
  String hourlyWorkHoursWage(Object hours) {
    return '工時$hours小時，薪資：';
  }

  @override
  String hourlyOvertimeHoursFee(Object hours) {
    return '加班$hours小時，加班費：';
  }

  @override
  String get msgConfirmSaveDeduction => '確定要儲存目前的扣項設定嗎？';

  @override
  String dialogDeleteContentDeductionItem(Object name) {
    return '確定要刪除扣項「$name」嗎？刪除後就不會再出現在清單裡。';
  }

  @override
  String dialogDeleteContentAllowanceItem(Object name) {
    return '確定要刪除津貼「$name」嗎？刪除後就不會再出現在清單裡。';
  }

  @override
  String get msgItemDeleted => '已刪除';

  @override
  String get allowanceTierModeTitle => '發放規則';

  @override
  String get allowanceTierModeSingle => '單一條件';

  @override
  String get allowanceTierModeLadder => '多檔條件，只發最高一檔';

  @override
  String get allowanceTierModeHint =>
      '例：滿 2 小時 50、滿 3 小時 100；當天 3 小時只發 100，不加總。';

  @override
  String get allowanceTierAdd => '新增一檔';

  @override
  String get allowanceTierHoursLabel => '滿';

  @override
  String get allowanceTierAmountLabel => '金額';

  @override
  String get allowanceMsgInputValidTier => '請把每一檔的時數和金額都填完整';

  @override
  String get allowanceMsgDuplicateTierHours => '各檔的時數條件不能重複';

  @override
  String allowanceTierDetailTitle(Object name) {
    return '$name 明細';
  }

  @override
  String get allowanceTierDetailEmpty => '這個週期還沒有符合條件的日期';

  @override
  String allowanceTierDetailRow(Object hours, Object threshold) {
    return '實際 $hours 小時（≥$threshold）';
  }

  @override
  String get allowanceTierDetailTotal => '合計';

  @override
  String allowanceHourlyDetailSummary(Object rate, Object hours) {
    return '單價 $rate × 合計 $hours 小時';
  }

  @override
  String allowanceHourlyDetailNotMet(Object hours, Object threshold) {
    return '合計 $hours 小時，未滿 $threshold 小時';
  }

  @override
  String allowanceHourlyDetailDayHours(Object hours) {
    return '$hours 小時';
  }

  @override
  String get labelDeductionAmount => '扣款金額';

  @override
  String get suffixYuan => '元';

  @override
  String get dialogTitleAddCustomItem => '自訂新增項目';

  @override
  String get hintEnterItemName => '請輸入項目名稱';

  @override
  String get hintEnterAmount => '請輸入金額';

  @override
  String get appBarTitleDeductionItems => '扣款項目';

  @override
  String labelAmountMoney(Object amount) {
    return '金額: \$$amount';
  }

  @override
  String get btnAddCustomItem => '自訂新增項目';

  @override
  String get monthJan => '一月';

  @override
  String get monthFeb => '二月';

  @override
  String get monthMar => '三月';

  @override
  String get monthApr => '四月';

  @override
  String get monthMay => '五月';

  @override
  String get monthJun => '六月';

  @override
  String get monthJul => '七月';

  @override
  String get monthAug => '八月';

  @override
  String get monthSep => '九月';

  @override
  String get monthOct => '十月';

  @override
  String get monthNov => '十一月';

  @override
  String get monthDec => '十二月';

  @override
  String get titleStandardHoursSetting => '標準工時設定';

  @override
  String get actionSet => '設定';

  @override
  String get shortWeekdaySun => '日';

  @override
  String get shortWeekdayMon => '一';

  @override
  String get shortWeekdayTue => '二';

  @override
  String get shortWeekdayWed => '三';

  @override
  String get shortWeekdayThu => '四';

  @override
  String get shortWeekdayFri => '五';

  @override
  String get shortWeekdaySat => '六';

  @override
  String get titleSelectWorkSystem => '薪資與工時模式';

  @override
  String get settingsWorkHourMode => '工時模式';

  @override
  String get settingsSalaryRelated => '工作與薪資';

  @override
  String get labelWage => '薪資';

  @override
  String get labelOvertimeWage => '加班費';

  @override
  String get labelTotalIncomeSimple => '總收入';

  @override
  String get menuLanguage => '語言設定';

  @override
  String get menuCountry => '國家/地區';

  @override
  String get areaTaiwan => '台灣';

  @override
  String get areaJapan => '日本';

  @override
  String get areaKorea => '韓國';

  @override
  String get areaHongkong => '香港';

  @override
  String get languageEn => 'English';

  @override
  String get languageZh => '簡體中文';

  @override
  String get languageZhHant => '繁體中文';

  @override
  String get languageJa => '日本語';

  @override
  String get languageKo => '한국어';

  @override
  String get appBarTitleLanguage => '語言設定';

  @override
  String get appBarTitleCountry => '國家/地區';

  @override
  String get appBarTitleExport => '匯出資料';

  @override
  String get labelExportRange => '匯出範圍';

  @override
  String get labelStartDate => '開始日期';

  @override
  String get labelEndDate => '結束日期';

  @override
  String get viewRangePickerTitle => '選擇查看區間';

  @override
  String get viewRangeResetPayPeriod => '恢復結算週期';

  @override
  String get viewRangeCustomHint => '臨時查看，不影響發薪週期；補貼與到手工資請切回結算週期查看。';

  @override
  String hintMidCycleMonthlySalary(Object date, Object salary) {
    return '本週期自 $date 起使用新月薪 $salary';
  }

  @override
  String get msgExportSuccess => '匯出成功';

  @override
  String get msgNoDataToExport => '目前沒有資料可供匯出';

  @override
  String get btnSaveToLocal => '儲存至手機';

  @override
  String msgFileSaved(Object path) {
    return '檔案已儲存至: $path';
  }

  @override
  String get calendarTotalHours => '總工時';

  @override
  String get calendarOvertimeHours => '加班時數';

  @override
  String get calendarOvertimeIncome => '加班費';

  @override
  String get calendarOvertimeDetail => '加班明細';

  @override
  String get calendarMonthHours => '本月總時數';

  @override
  String get calendarMonthIncome => '本月薪資';

  @override
  String get calendarPeriodHoursWeekly => '本週總時數';

  @override
  String get calendarPeriodHoursBiweekly => '雙週總時數';

  @override
  String get calendarPeriodHoursSemiMonthly => '半月總時數';

  @override
  String get calendarPeriodIncomeWeekly => '本週薪資';

  @override
  String get calendarPeriodIncomeBiweekly => '雙週薪資';

  @override
  String get calendarPeriodIncomeSemiMonthly => '半月薪資';

  @override
  String get labelNetIncomeWeekly => '本週實收薪資';

  @override
  String get labelNetIncomeBiweekly => '雙週實收薪資';

  @override
  String get labelNetIncomeSemiMonthly => '半月實收薪資';

  @override
  String get btnViewDetail => '查看明細';

  @override
  String get calendarShortRest => '休';

  @override
  String get labelLeaveShort => '假';

  @override
  String get labelPartTime => '兼職';

  @override
  String formatHoursMinutes(Object h, Object m) {
    return '$h小時$m分鐘';
  }

  @override
  String formatHoursOnly(Object h) {
    return '$h小時';
  }

  @override
  String get formatZeroHours => '0小時0分鐘';

  @override
  String get btnAddRecordShort => '補登';

  @override
  String get dialogSelectShift => '選擇排班';

  @override
  String get labelIncome => '薪資';

  @override
  String get labelIncomeDetail => '薪資明細';

  @override
  String get btnReset => '重設';

  @override
  String get hintClickToSelect => '請選擇';

  @override
  String get allowanceSaveSuccess => '儲存成功';

  @override
  String allowanceTitleEdit(Object item) {
    return '$item編輯';
  }

  @override
  String get allowancePayoutTypeAllowance => '發放方式';

  @override
  String get allowancePayoutTypeDeduction => '扣除方式';

  @override
  String get allowanceMonthly => '按月';

  @override
  String get allowanceDaily => '按日';

  @override
  String get allowanceHourly => '按小時';

  @override
  String get allowancePayoutHintMonthly => '每月發一筆固定金額；可設「出勤滿幾天」才發放。';

  @override
  String get allowancePayoutHintDaily => '按天計費；可設某類日出勤且當天時數達標才發。';

  @override
  String get allowancePayoutHintHourly => '單價 × 統計時數；可設時數達標後才發放。';

  @override
  String get allowancePayoutHintDeductionMonthly => '每月扣除一筆；可按固定金額或比例計算。';

  @override
  String get allowancePayoutHintDeductionDaily => '按天扣除；可自動或手動填寫天數。';

  @override
  String get allowanceSuffixMonthly => '元/月';

  @override
  String get allowanceSuffixDaily => '元/日';

  @override
  String get allowanceSuffixHourly => '元/小時';

  @override
  String get allowanceHoursSource => '統計時數';

  @override
  String get allowanceHoursOvertime => '加班時數';

  @override
  String get allowanceHoursLateNight => '夜班時數';

  @override
  String get allowanceHoursTotal => '工作時數';

  @override
  String get allowanceHoursCustom => '自訂';

  @override
  String get allowanceHoursTitle => '時數';

  @override
  String get allowanceHintHours => '請輸入時數';

  @override
  String get allowanceUnitHour => '小時';

  @override
  String get allowanceMsgInputValidHours => '請輸入有效時數';

  @override
  String get allowanceConditionTitle => '發放條件';

  @override
  String get allowanceConditionNone => '無條件，直接發放';

  @override
  String get allowanceConditionEnabled => '滿足條件後發放';

  @override
  String get allowanceConditionMonthlyEnabled => '出勤滿一定天數才發放';

  @override
  String get allowanceConditionMonthlyLeaveDeduct => '按請假假別從金額中扣除';

  @override
  String get allowanceConditionMonthlyLeaveDeductHint =>
      '同一天同一假別只扣一次，扣到 0 為止。某假別金額留空表示不扣。';

  @override
  String get allowanceLeaveDeductAmountHint => '扣除金額';

  @override
  String get allowanceMsgInputLeaveDeductRule => '請至少設定一種假別的扣除金額';

  @override
  String get allowanceConditionDailyEnabled => '當天達標才發放（按天計）';

  @override
  String get allowanceConditionHourlyEnabled => '時數達標才發放';

  @override
  String get allowanceConditionHoursSource => '統計時數';

  @override
  String get allowanceConditionThreshold => '當天至少';

  @override
  String get allowanceConditionDailyThreshold => '每天達標';

  @override
  String get allowanceConditionMinDays => '出勤滿';

  @override
  String get allowanceConditionMinDaysHint => '有上班紀錄算 1 天（不含請假）。未滿則本月不發這筆。';

  @override
  String get allowanceConditionDayType => '適用日類型';

  @override
  String get allowanceConditionDayTypeHint => '例如只算平日，就選「平日」。';

  @override
  String get allowanceConditionDayTypeAll => '全部類型';

  @override
  String get allowanceMsgInputValidThreshold => '請輸入有效的達標時數';

  @override
  String get allowanceMsgInputValidMinDays => '請輸入有效的天數';

  @override
  String allowanceAutoDays(Object item) {
    return '自動抓取$item天數';
  }

  @override
  String get allowanceHintAmount => '請輸入金額';

  @override
  String allowanceDaysTitle(Object item) {
    return '$item天數';
  }

  @override
  String get allowanceHintDays => '請輸入天數';

  @override
  String get allowanceUnitDay => '天';

  @override
  String get allowanceCalcMode => '計算方式';

  @override
  String get allowanceCalcFixed => '固定金額';

  @override
  String get allowanceCalcPercent => '按比例';

  @override
  String get allowancePercentLabel => '扣款比例';

  @override
  String get allowanceHintPercent => '請輸入比例';

  @override
  String get allowanceSuffixPercent => '%';

  @override
  String get allowancePercentBase => '計算基數';

  @override
  String get allowanceBaseBasicSalary => '基本薪資';

  @override
  String get allowanceBasePayable => '應發薪資';

  @override
  String get allowanceBaseCustom => '自訂';

  @override
  String get allowanceMsgInputValidPercent => '請輸入有效比例';

  @override
  String get shiftManagementTitle => '班別管理';

  @override
  String get shiftAddTitle => '新增班別';

  @override
  String get shiftAddHint => '例如：早班A / 中班B';

  @override
  String get shiftMaxShifts => '最多只能選擇 6 個班別';

  @override
  String get shiftNameEmpty => '班別名稱不能為空';

  @override
  String get shiftNameExists => '此班別名稱已重複';

  @override
  String get shiftDefaultTimeTitle => '預設上下班時間';

  @override
  String get shiftDefaultTimeHint => '選班別時自動帶入並計算工時；可不填';

  @override
  String get shiftClearDefaultTime => '清除時間';

  @override
  String get shiftSetDefaultTime => '點擊設定上下班時間';

  @override
  String get overtimeTypeShort => '加班';

  @override
  String get attendanceTitle => '打卡設定';

  @override
  String get attendanceAutoCalc => '下班打卡自動計算工時';

  @override
  String get attendanceRest4to8 => '4～8 小時休息時間';

  @override
  String get attendanceRestOver8 => '超過 8 小時休息時間';

  @override
  String get attendanceRestNoDeduct => '不扣除休息時間';

  @override
  String get attendanceRestDeduct30 => '扣除 30 分鐘';

  @override
  String get attendanceRestDeduct1h => '扣除 1 小時';

  @override
  String get breakDeductionTitle => '休息規則';

  @override
  String get breakDeductionCustomRules => '自訂休息規則';

  @override
  String get breakDeductionWorkFull => '工作滿';

  @override
  String get breakDeductionDeduct => '扣除';

  @override
  String get breakDeductionAddRule => '新增規則';

  @override
  String get breakDeductionHint =>
      '依上下班時間推算總工時時，達到對應「工作滿 X 小時」檔位即扣除相應分鐘（取滿足條件的最高一檔）。可按公司制度自行調整。';

  @override
  String get breakDeductionEditRule => '編輯休息規則';

  @override
  String get breakDeductionInvalidRule => '請輸入有效的小時數（>0）和分鐘數（≥0）。';

  @override
  String get workScheduleTitle => '上下班時間和提醒';

  @override
  String get workScheduleFixedTimesSection => '上下班時間';

  @override
  String get workScheduleFixedTimesHint => '設定你日常固定的上班、下班時刻，用於打卡提醒和工時計算。';

  @override
  String get workScheduleReminderSection => '打卡提醒';

  @override
  String get workScheduleReminderHint => '到點提醒你打卡。與「班別打卡提醒」互不干擾，可同時開啟。';

  @override
  String get workScheduleNotSet => '未設定';

  @override
  String get workScheduleOvertimeSection => '加班計算';

  @override
  String get workScheduleSummaryReminderOn => '提醒已開啟';

  @override
  String get workScheduleSummaryReminderOff => '提醒未開啟';

  @override
  String get workScheduleOvertimeByEndTime => '根據下班時間自動計算加班';

  @override
  String get workScheduleOvertimeByEndTimeHint =>
      '開啟後，實際下班晚於上方設定的下班時間，超出部分將自動計為加班。';

  @override
  String get attendanceWorkScheduleEntry => '固定上下班時間與提醒';

  @override
  String get workScheduleNormalEndTime => '正常下班時間';

  @override
  String get workScheduleNormalEndTimeHint => '加班起算點，例如 17:00';

  @override
  String get workScheduleClockInOptional => '選填，可用於記工時預填';

  @override
  String get workScheduleDailyTimesHint => '每日實際上下班時間請在記工彈窗或打卡中填寫，不在此頁設定。';

  @override
  String get workScheduleSummaryOff => '按總工時計算';

  @override
  String workScheduleSummaryOn(String time) {
    return '下班後計加班（$time）';
  }

  @override
  String get attendanceClockInReminder => '上班打卡提醒';

  @override
  String get attendanceClockOutReminder => '下班打卡提醒';

  @override
  String get attendanceFixedReminderSection => '固定上下班打卡提醒';

  @override
  String get attendanceFixedReminderHint =>
      '適合每天上下班時間固定的情況。與「班別打卡提醒」相互獨立，可同時開啟。';

  @override
  String get attendanceShiftReminderSection => '班別打卡提醒';

  @override
  String get attendanceShiftReminderHint => '適合輪班。可為每個班別單獨設定星期與時間。';

  @override
  String get attendanceHoursCalcSection => '工時計算';

  @override
  String get attendanceShortcutSection => '桌面捷徑打卡';

  @override
  String get attendanceShortcutHint =>
      '加入後可從桌面一鍵打卡：未上班時點「上班打卡」，已上班時點「下班打卡」。名稱會隨狀態自動更新。';

  @override
  String get attendanceShortcutIosHint =>
      'iPhone 支援兩種方式：長按 App 圖示打卡；或在「捷徑」中找到本 App 的「上下班打卡」，加入主畫面後點擊打卡。';

  @override
  String get attendanceShortcutIosSectionHint => 'iPhone 提供兩種用法，可任選或同時使用。';

  @override
  String get attendanceShortcutIosSectionHintLongPressOnly =>
      '目前系統僅支援長按 App 圖示快捷打卡。';

  @override
  String get attendanceShortcutIosLongPressTitle => '長按 App 圖示';

  @override
  String get attendanceShortcutIosMethod1Title => '方式一：長按 App 圖示';

  @override
  String attendanceShortcutIosMethod1Body(String appName) {
    return '啟用後，長按主畫面上的$appName，點「上班打卡」或「下班打卡」。';
  }

  @override
  String get attendanceShortcutIosMethod2Title => '方式二：「捷徑」→ 加入主畫面';

  @override
  String attendanceShortcutIosMethod2Body(String appName) {
    return '「捷徑」App 中會自動出現$appName的「上下班打卡」。長按它 →「加入主畫面」，之後點一下上班、再點一下下班。';
  }

  @override
  String get attendanceShortcutIosEnableQuickAction => '啟用長按打卡';

  @override
  String get attendanceShortcutIosCreateHome => '開啟「捷徑」加入';

  @override
  String get attendanceShortcutIosGuideTitle => '加入主畫面（點擊打卡）';

  @override
  String get attendanceShortcutIosGuideSteps =>
      '1. 開啟「捷徑」，在本 App 下找到「上下班打卡」（應顯示打卡專用圖示）\n2. 長按 →「加入主畫面」\n3. 確認名稱為「上下班打卡」後加入\n\n若加入主畫面時仍是 App 圖示：點下方儲存打卡圖示到相簿，加入時再點圖示換成剛存的圖。';

  @override
  String get attendanceShortcutIosCopyLink => '複製打卡連結';

  @override
  String get attendanceShortcutIosOpenShortcuts => '開啟「捷徑」';

  @override
  String get attendanceShortcutIosOpenShortcutsFailed => '無法開啟「捷徑」，請手動開啟';

  @override
  String get attendanceShortcutIosShareIcon => '儲存打卡圖示';

  @override
  String get attendanceShortcutIosIconShared => '請在分享選單中選擇儲存到相簿';

  @override
  String get attendanceShortcutIosIconShareFailed => '儲存打卡圖示失敗';

  @override
  String get attendanceShortcutIosLinkCopied => '打卡連結已複製';

  @override
  String get attendanceShortcutIosQuickActionEnabled =>
      '已啟用長按打卡，請長按主畫面 App 圖示使用';

  @override
  String get attendanceShortcutIosQuickActionOn => '長按打卡：已啟用';

  @override
  String get attendanceShortcutIosQuickActionOff => '長按打卡：未啟用';

  @override
  String get attendanceShortcutCreate => '加入桌面捷徑';

  @override
  String get attendanceShortcutUpdateLabel => '重新整理捷徑名稱';

  @override
  String get attendanceShortcutPinned => '捷徑已加入';

  @override
  String get attendanceShortcutNotPinned => '尚未加入捷徑';

  @override
  String get attendanceShortcutNotSupported => '目前裝置不支援';

  @override
  String get attendanceShortcutPinRequested => '請在系統彈窗中確認加入';

  @override
  String get attendanceShortcutPinFailed => '加入捷徑失敗';

  @override
  String get attendanceShortcutCreated => '捷徑已加入';

  @override
  String attendanceShortcutCurrentAction(String action) {
    return '目前顯示：$action';
  }

  @override
  String get attendanceShortcutLabelUpdated => '捷徑名稱已更新';

  @override
  String get shortcutLabelClockToggle => '上下班打卡';

  @override
  String get shortcutLabelClockIn => '上班打卡';

  @override
  String get shortcutLabelClockOut => '下班打卡';

  @override
  String get shortcutLongLabelClockIn => '點一下即可上班打卡';

  @override
  String get shortcutLongLabelClockOut => '點一下即可下班打卡';

  @override
  String get shortcutLabelDoneToday => '今日已打卡';

  @override
  String get shortcutLongLabelDoneToday => '今日上下班已打卡';

  @override
  String get msgShortcutAlreadyDoneToday => '今日上下班均已打卡';

  @override
  String get shiftReminderSettingsTitle => '班別打卡提醒設定';

  @override
  String get shiftReminderSettingsEntry => '按班別設定打卡提醒';

  @override
  String get shiftReminderSettingsHint =>
      '與「固定上下班打卡提醒」相互獨立。每個開啟的班別會在所選星期的工作日，單獨安排未來 14 天打卡提醒；同一天多個班別會各自提醒。';

  @override
  String get shiftReminderEnabled => '開啟提醒';

  @override
  String get shiftReminderWeekdays => '生效星期';

  @override
  String get shiftReminderSummaryOff => '未設定';

  @override
  String get shiftReminderSummaryNoWeekdays => '請選擇星期';

  @override
  String get shiftReminderWeekdaySep => '、';

  @override
  String get shiftReminderRestHint => '休息班別無需設定';

  @override
  String get attendanceWorkHoursReminder => '工時紀錄提醒';

  @override
  String get settingsAttendanceClockReminder => '上下班打卡提醒';

  @override
  String get attendanceWorkHoursReminderTime => '提醒時間';

  @override
  String get dialogSelectWorkHoursReminderTime => '選擇記工時提醒時間';

  @override
  String get settingsCoinSound => '記工音效';

  @override
  String get settingsWeekStart => '每週開始於';

  @override
  String get settingsWeekStartSunday => '週日';

  @override
  String get settingsWeekStartMonday => '週一';

  @override
  String get dialogSettingsTitle => '彈出視窗顯示設定';

  @override
  String get dialogSettingsHint => '僅控制首頁「新增工時」視窗中各項目的顯示開關（非請假模式），不影響薪資計算邏輯。';

  @override
  String get dialogSubtitleWorkDayType => '顯示日期類別選擇「平日/休息日/國定假日/例假日」';

  @override
  String get labelStartEndTime => '上下班時間';

  @override
  String get dialogSubtitleStartEndTime => '顯示「上班時間」與「下班時間」選擇項';

  @override
  String get dialogSubtitleJobName => '顯示「工作名稱」選擇項';

  @override
  String get dialogSubtitleShift => '顯示「排班」選擇項（早 / 中 / 晚 / 大夜 / 休 / 日班）';

  @override
  String get dialogSubtitleDurationOvertime => '顯示「加班時數」選擇器（必選項目）';

  @override
  String get dialogSubtitleDurationWork => '顯示「工作時數」選擇器（必選項目）';

  @override
  String get dialogSubtitleOvertimeWage => '顯示「加班費」試算結果';

  @override
  String get dialogSubtitleRemark => '顯示「備註」填寫欄位';

  @override
  String get dialogSubtitleRequiredHours => '設定基本工時（預設8小時），超出自動算加班';

  @override
  String get labelCompanyName => '公司名稱';

  @override
  String get hintCompanyName => '請輸入公司名稱';

  @override
  String get msgSelectLeaveType => '請選擇假別';

  @override
  String get msgInputValidLeaveDuration => '請輸入正確的請假時數';

  @override
  String get msgInputValidOvertimeWage => '請輸入正確的加班費金額';

  @override
  String get msgInputWorkDuration => '請輸入工作時數';

  @override
  String get labelLeaveType => '假別名稱';

  @override
  String get labelLeaveDuration => '請假時數';

  @override
  String get labelLeaveDeductionAmount => '扣薪金額';

  @override
  String get labelCalculationRule => '計算規則';

  @override
  String get labelFormula => '計算公式';

  @override
  String get labelResult => '計算結果';

  @override
  String get labelCustomAmount => '自訂金額';

  @override
  String get msgInputValidAmount => '請輸入正確的金額';

  @override
  String get labelLeaveDeductionSettings => '請假扣薪設定';

  @override
  String labelLeaveTypeDeductionSettings(Object type) {
    return '$type扣薪設定';
  }

  @override
  String labelLeaveTypeDeductionMode(Object type) {
    return '$type扣薪模式';
  }

  @override
  String labelLeaveTypeDeductionRecords(Object type) {
    return '$type扣薪紀錄';
  }

  @override
  String get labelFormulaColon => '計算公式：';

  @override
  String get labelDeductionAmountColon => '扣減金額：';

  @override
  String get suffixPerHour => '/小時';

  @override
  String labelLeaveTypeDeductionAmount(Object type) {
    return '$type 扣薪金額';
  }

  @override
  String formulaLeaveDeduction(Object amount, Object hours, Object total) {
    return '$amount/時 × $hours 小時 = $total';
  }

  @override
  String formulaLeaveDeductionPercent(
    Object mult,
    Object salary,
    Object hours,
    Object total,
  ) {
    return '$mult% × $salary × $hours 小時 = $total';
  }

  @override
  String get labelWorkDuration => '工作時數';

  @override
  String get labelRequiredHours => '應上班時數';

  @override
  String get hintRequiredHoursSubtitle => '※ 請輸入扣除休息後的「實際工時」（通常為 8.0）';

  @override
  String get labelOvertimeFee => '加班費';

  @override
  String get hintInputAmount => '請輸入金額';

  @override
  String msgAutoCalcFailed(Object error) {
    return '自動計算失敗：$error';
  }

  @override
  String msgComprehensiveHours(Object hours) {
    return '總計 $hours';
  }

  @override
  String get suffixHours => '小時';

  @override
  String formatDateMW(Object month, Object weekday) {
    return '$month $weekday';
  }

  @override
  String formatDateMDW(Object month, Object day, Object weekday) {
    return '$month月$day日 $weekday';
  }

  @override
  String get workSystemFullTitle0 => '快速記加班 ｜ 月薪族首選';

  @override
  String get workSystemFullTitle1 => '時薪或日薪 ｜ 兼職打工專用';

  @override
  String get workSystemFullTitle2 => '全記錄模式 ｜ 完整工時對帳';

  @override
  String get workSystemDescription0Tw => '平時免紀錄，只記加班時數。自動換算 1.34 / 1.67 倍加班費。';

  @override
  String get workSystemDescription1Tw => '支援時薪或日薪，記錄工時後自動計算薪資與加班費。';

  @override
  String get workSystemDescription2Tw => '精算工時與薪資。記錄總工時或上下班時間，自動判定國定假日並計算加班。';

  @override
  String get workSystemDescription3Tw => '適合每月有固定總工時的制度。月底自動加總，精算超出月度規定時數的加班費。';

  @override
  String get workSystemDescription0Jp => '僅直接輸入加班時間。無需每日打卡即可計算加班費。';

  @override
  String get workSystemDescription1Jp => '支援時薪或日薪。輸入工作時間，自動計算深夜津貼和加班費。';

  @override
  String get workSystemDescription2Jp =>
      '記錄每日工作時間。自動按日彙總超過 8 小時/天或 40 小時/週的加班費。';

  @override
  String get workSystemDescription3Jp =>
      '不計算每日加班，僅在月末彙總超過法定月上限（如 171.4 小時）的部分。';

  @override
  String get workSystemDescription0Ko => '僅輸入加班時間，自動計算 1.5 倍延長/假日加班費。';

  @override
  String get workSystemDescription1Ko => '支援時薪或日薪。輸入工時，自動計算夜間津貼和加班費。';

  @override
  String get workSystemDescription2Ko => '記錄每日工時，自動按日彙總超過 8 小時的加班費及夜間加給。';

  @override
  String get workSystemDescription3Ko => '不計算每日加班，僅在月末彙總超過月度規定工時的部分。';

  @override
  String get workSystemDescription0Th => '只記錄加班時數，按泰國勞動法自動計算倍率。';

  @override
  String get workSystemDescription1Th => '支援時薪或日薪，記錄工時後計算薪資與加班費。';

  @override
  String get workSystemDescription2Th => '記錄全部工時，按普通工作日/每週休息日/法定假日分別計算加班。';

  @override
  String workSystemDescription0Contract(Object area) {
    return '$area記加班：僅輸入加班時間，按合約費率自動計算加班費。';
  }

  @override
  String workSystemDescription1Contract(Object area) {
    return '$area時薪或日薪：記錄工時後按合約費率自動計算薪資與加班費。';
  }

  @override
  String workSystemDescription2Contract(Object area) {
    return '$area綜合工時：精算工時與薪資，按日類型與合約費率計算加班費。';
  }

  @override
  String get contractRateSectionTitle => '加班費率';

  @override
  String contractRateSectionHint(Object area) {
    return '依合約設定加班費率（倍率），可設為 0。$area無法定加班公式，請按僱傭合約填寫。';
  }

  @override
  String get contractRateMultiplierUnit => '倍';

  @override
  String get contractRateInputHint => '例如 1.5';

  @override
  String get contractRateWeekday => '平日加班費率';

  @override
  String get contractRateRestDay => '休息日加班費率';

  @override
  String get contractRateHoliday => '法定假日加班費率';

  @override
  String get contractNightPremiumEnable => '深夜加給';

  @override
  String get contractRateNight => '深夜加給倍率';

  @override
  String get contractNightWindowTitle => '深夜時段';

  @override
  String get contractNightWindowHint =>
      '此時段內的工時，會在原有薪資外另計深夜加給。開始時間晚於結束時間表示跨日（例如 22:00–05:00）。';

  @override
  String get contractNightStart => '開始時間';

  @override
  String get contractNightEnd => '結束時間';

  @override
  String get contractLateNightFieldLabel => '深夜工時';

  @override
  String get contractDayTypeWeekday => '平日';

  @override
  String get contractDayTypeRestDay => '休息日';

  @override
  String get contractDayTypeHoliday => '法定假日';

  @override
  String get contractOvertimeLabelWeekday => '平日加班';

  @override
  String get contractOvertimeLabelRestDay => '休息日加班';

  @override
  String get contractOvertimeLabelHoliday => '法定假日加班';

  @override
  String get contractOvertimeLabelNight => '深夜加給';

  @override
  String get contractHourlyRuleWeekday => '平日：應上班內正常薪資；超出部分 × 時薪 × 平日費率';

  @override
  String get contractHourlyRuleRestDay => '休息日：全部工時 × 時薪 × 休息日費率';

  @override
  String get contractHourlyRuleHoliday => '法定假日：全部工時 × 時薪 × 法定假日費率';

  @override
  String get contractMonthlyRuleWeekday => '平日：應上班內已含月薪；超出部分 × 時薪 × 平日費率';

  @override
  String get contractMonthlyRuleRestDay => '休息日：全部工時 × 時薪 × 休息日費率';

  @override
  String get contractMonthlyRuleHoliday => '法定假日：全部工時 × 時薪 × 法定假日費率';

  @override
  String get contractNightRule =>
      '深夜加給＝深夜時數 × 時薪 × 倍率，只計額外加給。例如倍率 0.5，即每小時多付半倍薪資。';

  @override
  String get contractRateNightHint => '例如 0.5（另加半倍）';

  @override
  String contractHourlyAutoCalcHint(
    Object monthly,
    Object divisor,
    Object hourly,
  ) {
    return '月薪 $monthly ÷ $divisor = 時薪 $hourly';
  }

  @override
  String get workSystemFullTitle3 => '月度加班計算 ｜ 月結對賬首選';

  @override
  String get labelMonthlyStandardHours => '月度規定工時';

  @override
  String get hintMonthlyStandardHours => '當月累積工時超過此值後，超出部分按加班計算';

  @override
  String hintMonthlyStandardHoursAuto(int workDays) {
    return '預設：$workDays 個工作日 × 8 小時（已排除週末與法定假日）';
  }

  @override
  String get hintMonthlyStandardHoursGrid =>
      '點擊月份可設定該月總規定工時。未單獨設定的月份將按工作日（排除週末與法定假日）× 8 小時自動計算。';

  @override
  String get onboardingSelectTitle => '請選擇您的計薪方式';

  @override
  String get onboardingSkipSetup => '稍後再設定';

  @override
  String get onboardingOptionTitle0 => '月薪制（固定工時）';

  @override
  String get onboardingOptionDesc0 => '每天固定上班 8 小時，週休二日';

  @override
  String get onboardingOptionTitle1 => '月薪制（排班 / 變形工時）';

  @override
  String get onboardingOptionDesc1 => '班表不固定，單日正常工時可能超過 8 小時';

  @override
  String get onboardingOptionTitle2 => '時薪或日薪';

  @override
  String get onboardingOptionDesc2 => '按小時或按天計薪，想算薪水總額';

  @override
  String get onboardingOptionTitle3 => '彈性工時';

  @override
  String get onboardingOptionDesc3 => '不計算每日加班，以每月總工時計算加班';

  @override
  String get onboarding2Title => '您最想記錄什麼？';

  @override
  String get onboarding2OptionTitle0 => '我只想記「加班時數」';

  @override
  String get onboarding2OptionDesc0 => '適合不需精確打卡，只想快速算出加班費的您';

  @override
  String get onboarding2OptionTitle1 => '我想記「上下班時間」';

  @override
  String get onboarding2OptionDesc1 => '自動計算工時與加班，適合需要與打卡鐘對帳的您';

  @override
  String get onboarding2OptionTitle2 => '我想記「每日總工時」';

  @override
  String get onboarding2OptionDesc2 => '直接填寫工時長度，適合排班制或追求效率的您';

  @override
  String get labelFormulaShort => '公式：';

  @override
  String get labelDescriptionShort => '說明：';

  @override
  String get msgSaveSuccessShort => '儲存成功';

  @override
  String get labelFixedAmount => '固定金額';

  @override
  String get labelPercentOfHourly => '依時薪比例';

  @override
  String get labelSelectDeductionMode => '選擇扣薪設定方式';

  @override
  String get hintDeductionFormula => '說明：百分比 × 時薪 = 每小時扣款金額';

  @override
  String get hintDeductionPerHour => '提示：此處顯示為每小時扣薪額，實際扣薪將依請假時數自動計算。';

  @override
  String get labelCustomLeaveTypes => '自建假別';

  @override
  String get btnAddCustomLeaveType => '新增假別';

  @override
  String get dialogAddCustomLeaveTypeTitle => '新增假別';

  @override
  String get labelLeaveTypeName => '假別名稱';

  @override
  String get labelCustomLeavePaid => '有薪假（不扣薪）';

  @override
  String get labelPaidLeaveShort => '有薪';

  @override
  String get labelUnpaidLeaveShort => '無薪';

  @override
  String get hintCustomLeaveTypesEmpty => '可新增公司自有假別，例如婚假、喪假、生理假。';

  @override
  String dialogDeleteCustomLeaveType(String name) {
    return '確定刪除假別「$name」？已有請假紀錄會保留，但之後無法再選此假別。';
  }

  @override
  String get msgCustomLeaveTypeAdded => '已新增假別';

  @override
  String get msgCustomLeaveTypeDeleted => '已刪除假別';

  @override
  String get msgCustomLeaveTypeNameEmpty => '請輸入假別名稱';

  @override
  String get msgCustomLeaveTypeDuplicate => '已有相同名稱的假別';

  @override
  String get labelDate => '日期';

  @override
  String get autoPrefillLastRecordToast => '已自動帶入上一筆工時紀錄，可於設定中關閉';

  @override
  String get btnAutofillLastRecord => '複製';

  @override
  String get copyLastRecordSuccessToast => '已帶入上一筆工時紀錄';

  @override
  String get copyLastRecordNotFoundToast => '尚無可複製的紀錄';

  @override
  String get btnClearPrefill => '清空';

  @override
  String get dialogAutoPrefillLastRecord => '自動帶入上一筆工時';

  @override
  String get dialogSubtitleAutoPrefillLastRecord =>
      '新增工時時，自動帶入最近一筆工時紀錄（限 14 天內）。';

  @override
  String dialogSubtitleOvertimeByEndTime(String time) {
    return '下班時間 $time，超過該時刻的部分計為加班';
  }

  @override
  String get labelExportFields => '匯出欄位';

  @override
  String exportSelectedFieldCount(Object count) {
    return '已選 $count 個欄位';
  }

  @override
  String displayMonthlySalary(Object symbol, Object value) {
    return '月薪：$symbol$value';
  }

  @override
  String get hintCustomHours => '自訂時數';

  @override
  String get errorRequiredHoursPositive => '請輸入正數';

  @override
  String get labelNoWorkRecords => '暫無工作';

  @override
  String displayOvertimeFee(Object amount) {
    return '加班費：$amount';
  }

  @override
  String displayHourlySalary(Object symbol, Object value) {
    return '時薪：$symbol$value/h';
  }

  @override
  String get labelStandardHours => '規定工時';

  @override
  String get labelActualHours => '實際工時';

  @override
  String get labelMonthlyQuotaExcess => '超出規定';

  @override
  String get hintThresholdQuotaExcess => '實際工時減去月規定工時後的超出部分。';

  @override
  String get labelThresholdPremiumBreakdown => '加給明細';

  @override
  String get hintThresholdPremiumNote => '假日、深夜等加給與上方「超出規定」分開計算，同一時段不重複計。';

  @override
  String get labelNoThresholdPremiumData => '本週期無加給明細';

  @override
  String get labelSalaryBreakdownTitle => '月薪構成';

  @override
  String get hintSalaryBreakdown => '請按薪資單或勞動契約填寫';

  @override
  String get hintHourlySalaryUsage => '用於計算加成工資，可手動修改。';

  @override
  String get labelColumnItem => '項目';

  @override
  String get labelColumnHours => '時間';

  @override
  String get labelColumnAmount => '金額';

  @override
  String get dialogRatingTitle => '喜歡 EasySalary 嗎？';

  @override
  String get dialogRatingMessage => '您的回饋能幫助我們做得更好。';

  @override
  String get btnRatingLater => '稍後再說';

  @override
  String get btnRatingRate => '👍 很好用';

  @override
  String get btnRatingFeedback => '💬 意見回饋';

  @override
  String get weeklyHolidayAllowanceName => '週休津貼';

  @override
  String weeklyHolidayAllowanceDetailTitle(Object name, Object jobName) {
    return '$name ($jobName)';
  }

  @override
  String get labelCalculationMethod => '計算方法';

  @override
  String get labelWeeklyBreakdown => '按週明細';

  @override
  String get labelWeekPeriod => '週次';

  @override
  String get labelAttendanceDays => '出勤天數';

  @override
  String get labelEligibleWeekCount => '符合週數';

  @override
  String get suffixWeekUnit => '週';

  @override
  String get labelTotalAmount => '合計';

  @override
  String weeklyHolidayAllowanceFormulaLine(
    Object name,
    Object hours,
    Object days,
    Object hourlyWage,
    Object dailyHours,
    Object weeklyAmount,
  ) {
    return '$name = (每週 $hours小時 ÷ $days日) × $hourlyWage\n= $dailyHours小時 × $hourlyWage = $weeklyAmount';
  }

  @override
  String weeklyHolidayAllowanceAttendanceDays(Object actual, Object required) {
    return '$actual/$required日';
  }

  @override
  String get weeklyHolidayAllowanceWorkDaysLabel => '週所定工作日';

  @override
  String get weeklyHolidayAllowanceHoursLabel => '週所定工時';

  @override
  String get suffixWorkDayUnit => '日';

  @override
  String get workSystemDescription0Id => '只記錄加班時數，按印尼勞動法（PP 35/2021）階梯倍率計算。';

  @override
  String get workSystemDescription1Id =>
      '支援時薪或日薪，記錄工時後按平日 1.5/2.0、休息日/假日 2/3/4 階梯計算。';

  @override
  String get workSystemDescription2Id =>
      '記錄全部工時，按普通工作日/每週休息日/法定假日分別用應工時階梯計算加班。';

  @override
  String get workSystemDescription0Sg =>
      '只記錄加班時數，按新加坡僱傭法令（MOM）休息日日薪台階與 1.5 倍加班計算。';

  @override
  String get workSystemDescription1Sg =>
      '支援時薪或日薪：平日超出應工時 1.5×；休息日按日薪台階；公共假日=工時×時薪+額外 1 日薪+超出加班。';

  @override
  String get workSystemDescription2Sg => '記錄全部工時，按工作日/休息日/公共假日與應工時分別計算加班加給。';

  @override
  String get workSystemDescription0Us => '只記錄加班時數，按美國聯邦 FLSA 或加州規則計算（非豁免）。';

  @override
  String get workSystemDescription1Us =>
      '支援時薪或日薪，按聯邦每週 40 小時或加州每日/第7天/每週規則計算加班。';

  @override
  String get workSystemDescription2Us => '記錄全部工時，按所選美國加班規則（聯邦或加州）計算。';

  @override
  String get aiAssistantTitle => 'AI 助手';

  @override
  String get aiAssistantGreetingOt =>
      '你好，我是薪水算算助手。\n試試：「今天加班 2 小時」「這個月加班多久了」「休息日加班怎麼算」';

  @override
  String get aiAssistantGreetingFull =>
      '你好，我是薪水算算助手。\n試試：「今天上了 11 小時」「這個月加班多久了」「休息日加班怎麼算」';

  @override
  String get aiAssistantGreetingHourly =>
      '你好，我是薪水算算助手。\n試試：「今天做了 6 小時」「這個月總共多少錢」「休息日加班怎麼算」';

  @override
  String get aiModeText => '文字';

  @override
  String get aiModeVoice => '語音';

  @override
  String get aiInputHintOt => '記加班、查本月、問規則…';

  @override
  String get aiInputHintFull => '記工時、查加班、問規則…';

  @override
  String get aiInputHintHourly => '記工時、查收入、問規則…';

  @override
  String get aiVoiceTapToSpeak => '按住說話';

  @override
  String get aiVoiceStop => '鬆開送出';

  @override
  String get aiVoiceTranscribing => '辨識中…';

  @override
  String get aiVoiceSending => '傳送中…';

  @override
  String aiRequestFailed(Object error) {
    return '請求失敗：$error';
  }

  @override
  String get aiEmptyReply => '我沒能生成文字回覆，請換種說法再試一次。';

  @override
  String get aiProcessedOk => '已處理完成。';

  @override
  String get aiSpeechUnavailable => '需要麥克風權限才能語音輸入。請在系統設定中開啟，或改用文字。';

  @override
  String get aiVoiceEmpty => '沒聽清楚，請再說一次，或改用文字。';

  @override
  String aiInputTooLong(int max) {
    return '內容過長（最多 $max 字）。';
  }

  @override
  String get aiErrorAppCheck =>
      'App Check 驗證失敗。請確認已在 Firebase Console 登記目前裝置的 debug token。';

  @override
  String get aiErrorTimeout => 'AI 請求逾時，請檢查網路後重試。';

  @override
  String get aiErrorRateLimit => 'App Check 請求過於頻繁，請等待 5–10 分鐘後再試。';

  @override
  String get aiErrorFirebaseTimeout => 'Firebase 初始化逾時，請確認網路與 App Check 設定後重試。';

  @override
  String aiErrorDailyLimit(int limit) {
    return '今日 AI 次數已用完（$limit 次）。明天再試，或用手動記工。';
  }

  @override
  String get aiChatHistory => '對話紀錄';

  @override
  String get aiChatNew => '新對話';

  @override
  String get aiChatEmpty => '尚無對話。\n點「新對話」開始。';

  @override
  String get aiChatUntitled => '未命名對話';

  @override
  String get aiChatDeleteTitle => '刪除對話？';

  @override
  String get aiChatDeleteContent => '將從本機刪除該對話。';

  @override
  String aiChatMessageCount(int count) {
    return '$count 則訊息';
  }

  @override
  String get schedulePageTitle => '排班';

  @override
  String get scheduleManagementTitle => '排班管理';

  @override
  String get workPatternFixed => '固定班';

  @override
  String get workPatternRoster => '排班';

  @override
  String get scheduleShiftTypes => '班別';

  @override
  String get scheduleNoRule => '還沒有排班。可以幾天一輪，或按星期排。';

  @override
  String get scheduleSetCycle => '幾天一輪';

  @override
  String get scheduleSetWeekdays => '按星期排';

  @override
  String scheduleCycleSummary(int work, int rest) {
    return '做$work休$rest';
  }

  @override
  String get scheduleWeekdaySummary => '每週固定上班';

  @override
  String schedulePlannedHoursValue(String hours) {
    return '上班日 $hours 小時';
  }

  @override
  String get scheduleStartDate => '開始日期';

  @override
  String get scheduleWorkDays => '上班幾天';

  @override
  String get scheduleRestDays => '休息幾天';

  @override
  String get schedulePlannedHours => '應上班時數';

  @override
  String get scheduleRestMark => '休';

  @override
  String get scheduleHolidayMark => '節';

  @override
  String get scheduleHolidayNote => '國定假日，班不順延';

  @override
  String get scheduleSkipHolidays => '國定假日跳過';

  @override
  String get scheduleSkipHolidaysHint => '這天不排班，後面的班順延';

  @override
  String get scheduleHolidaySkipNote => '國定假日，這天不排，後面的班順延';

  @override
  String get scheduleEditDay => '修改這一天';

  @override
  String get scheduleFollowRule => '按排班規則';

  @override
  String get scheduleMarkRest => '這天休息';

  @override
  String get scheduleClearDay => '取消這天';

  @override
  String get scheduleThisDayEmpty => '這天沒有排班';

  @override
  String get scheduleThisDayRest => '休息';

  @override
  String get scheduleSave => '儲存';

  @override
  String get schedulePickWeekday => '請至少選一天';

  @override
  String scheduleCycleDay(int day) {
    return '第$day天';
  }

  @override
  String get scheduleEndDate => '結束日期';

  @override
  String get scheduleNoEnd => '一直重複';

  @override
  String get scheduleThisMonth => '當月';

  @override
  String get scheduleThisWeek => '當前週';

  @override
  String get scheduleDeleteSegment => '刪除這段排班';

  @override
  String get scheduleAddShift => '再加一班';

  @override
  String get scheduleRemoveShift => '去掉這一班';

  @override
  String get scheduleSecondShift => '第二班';
}
