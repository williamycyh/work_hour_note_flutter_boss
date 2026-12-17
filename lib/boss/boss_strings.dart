import 'package:flutter/widgets.dart';

/// 老板版界面文案。
///
/// 不改动个人版的 arb 文件，按当前语言返回：繁中（zh，含 TW/HK）、日文、英文（其他语言回退英文）。
class BossStrings {
  BossStrings._(this._lang);

  final String _lang; // zh / ja / en

  static BossStrings of(BuildContext context) {
    final code = Localizations.localeOf(context).languageCode;
    if (code == 'zh') return BossStrings._('zh');
    if (code == 'ja') return BossStrings._('ja');
    return BossStrings._('en');
  }

  String _t(String zh, String ja, String en) =>
      _lang == 'zh' ? zh : (_lang == 'ja' ? ja : en);

  String get appName => _t('薪水算算老闆版', 'EasySalary 事業主版', 'EasySalary Boss');
  String get tabEmployees => _t('員工', '従業員', 'Staff');
  String get tabSummary => _t('匯總', '集計', 'Summary');

  String get storeNameHint => _t('我的門店', 'マイ店舗', 'My store');
  String get editStoreName => _t('門店名稱', '店舗名', 'Store name');

  // ─── 公司首次设定 ───────────────────────────────────────────
  String get companySetupTitle => _t('設定你的公司', '会社を設定', 'Set up your company');
  String get companySetupSubtitle => _t(
    '之後新增員工會套用這裡的預設。',
    '追加する従業員にここでの既定が適用されます。',
    'New employees inherit these defaults.',
  );
  String get settingsTitle => _t('設定', '設定', 'Settings');
  String get companySettingsTitle => _t('公司設定', '会社設定', 'Company settings');
  String get companySetupSectionBasics => _t('門店與計薪', '店舗と給与形態', 'Store & pay');
  String get companyNameLabel =>
      _t('公司／門店名稱', '会社／店舗名', 'Company / store name');
  String get companyNameRequired =>
      _t('請輸入公司名稱', '会社名を入力してください', 'Please enter a company name');
  String get companyCountryLabel => _t('國家／地區', '国／地域', 'Country / region');
  String get payTypeLabel => _t('發薪方式', '給与形態', 'Pay type');
  String get payTypeMonthly => _t('月薪', '月給', 'Monthly');
  String get payTypeHourly => _t('按時薪', '時給で', 'By hour');
  String get payTypeDaily => _t('按日薪', '日給で', 'By day');
  String get employeeSalaryTitle => _t('設定薪資', '給与設定', 'Set pay');
  String get monthlyPayModeLabel =>
      _t('月薪加班怎麼算', '月給の残業の計算方法', 'How monthly OT is calculated');
  String get payModeDailyOtTitle =>
      _t('按日出勤算加班', '毎日の出勤で残業を計算', 'OT from daily attendance');
  String get payModeDailyOtDesc => _t(
    '記上下班時間，當天超時就計入加班。',
    '出退勤を記録し、その日の超過分を残業にします。',
    'Record clock times; overtime over the daily limit counts that day.',
  );
  String get payModeMonthEndOtTitle =>
      _t('月底彙總算加班', '月末にまとめて残業精算', 'OT settled at month end');
  String get payModeMonthEndOtDesc => _t(
    '平時記工時，月底對月規定工時，超出部分才算加班。',
    '日々は労働時間を記録し、月末に月の所定時間と比べて超過分だけ残業にします。',
    'Log hours daily; only hours over the monthly quota count as OT.',
  );
  String get overtimeSetupTitle => _t('加班計算', '残業の計算', 'Overtime');
  String get overtimeLegalDefault =>
      _t('預設依當地法定倍率計算', '現地の法定倍率で計算', 'Uses statutory OT rates by default');
  String get overtimeLegalHint => _t(
    '未改動時按當地法規倍率算加班；點此可調整倍率與詳細規則。',
    '未変更なら現地法令の倍率で計算。タップで倍率と詳細を設定できます。',
    'Uses local statutory rates unless changed. Tap to adjust rates and details.',
  );
  String get overtimeTapToEdit =>
      _t('點擊進入完整設定', 'タップして詳細設定へ', 'Tap for full settings');
  String get openCompanyOvertimeRates =>
      _t('加班倍率（公司統一）', '残業倍率（会社共通）', 'OT rates (company)');
  String get openCompanyOvertimeRatesHint =>
      _t('點擊前往公司設定調整', 'タップして会社設定で変更', 'Tap to edit in company settings');
  String get companySetupFinish => _t('完成', '完了', 'Done');
  String get addEmployee => _t('新增員工', '従業員を追加', 'Add employee');
  String get editEmployee => _t('編輯員工', '従業員を編集', 'Edit employee');
  String get employeeName => _t('員工姓名', '氏名', 'Name');
  String get basicInfoSettings => _t('員工基本資訊', '従業員の基本情報', 'Employee profile');
  String get basicInfoCardTitle => _t('基本資訊', '基本情報', 'Profile');
  String get employeeRole => _t('職務', '職位', 'Title');
  String get employeeRoleHint => _t(
    '例如：正職、工讀生、店長',
    '例：正社員、アルバイト、店長',
    'e.g. Full-time, part-time, manager',
  );
  String get employeeNote => _t('備註', 'メモ', 'Note');
  String get employeeNoteHint =>
      _t('內部備註，僅老闆可見', '社内メモ（事業主のみ）', 'Internal note, boss only');
  String get tapToEditBasicInfo =>
      _t('點擊編輯基本資訊', 'タップして編集', 'Tap to edit profile');
  String get noRoleOrNote =>
      _t('尚未填寫職務或備註', '職位・メモ未設定', 'No title or note yet');
  String get nameRequired =>
      _t('請輸入員工姓名', '氏名を入力してください', 'Please enter a name');
  String get save => _t('儲存', '保存', 'Save');
  String get cancel => _t('取消', 'キャンセル', 'Cancel');
  String get delete => _t('刪除', '削除', 'Delete');

  String get emptyTitle => _t('還沒有員工', '従業員がいません', 'No employees yet');
  String get emptyHint => _t(
    '點「新增員工」手動加入，或產生邀請碼讓員工之後在個人版綁定。',
    '「従業員を追加」で登録するか、招待コードを発行して個人版から紐付けできます。',
    'Tap "Add employee" to add staff, or create an invite code for later binding from the personal app.',
  );

  String get salaryNotSet => _t('尚未設定薪資', '給与未設定', 'Salary not set');
  String issueCount(int n) => _t('待處理 $n', '要対応 $n', '$n to review');
  String weekAttendDays(int n) =>
      _t('本週出勤 $n 天', '今週の出勤 $n 日', '$n days this week');
  String weekHours(String h) =>
      _t('本週工時 ${h}h', '今週の労働 ${h}h', '${h}h this week');
  String monthlySalary(String amount) =>
      _t('月薪 $amount', '月給 $amount', 'Monthly $amount');
  String hourlySalary(String amount) =>
      _t('時薪 $amount', '時給 $amount', 'Hourly $amount');
  String dailySalary(String amount) =>
      _t('日薪 $amount', '日給 $amount', 'Daily $amount');
  String get salaryConfigured => _t('已設定薪資', '給与設定済み', 'Pay set');
  String monthHours(String h) =>
      _t('本月工時 ${h}h', '今月の労働 ${h}h', 'Hours this month ${h}h');
  String monthOvertime(String h, String pay) => _t(
    '加班 ${h}h · 加班費 $pay',
    '残業 ${h}h · 残業代 $pay',
    'OT ${h}h · OT pay $pay',
  );

  String get sectionWork => _t('工時與薪資', '労働時間と給与', 'Hours & pay');
  String get recordsTitle => _t('上下班紀錄', '出退勤の記録', 'Clock-in/out records');
  String get recordsSubtitle => _t(
    '記錄每天上下班時間，自動計算加班費（全記錄模式）',
    '毎日の出退勤を記録し、残業代を自動計算（全記録モード）',
    'Record daily clock-in/out; overtime pay is calculated automatically',
  );
  String get salaryTitle => _t('薪資設定', '給与設定', 'Salary settings');
  String get salarySubtitle => _t(
    '月薪 / 加班基準時薪、加班倍率、請假扣薪等',
    '月給 / 残業基準時給、割増率、休暇控除など',
    'Monthly / hourly base, overtime rates, leave deductions',
  );
  String get calendarTitle => _t('月曆', 'カレンダー', 'Calendar');
  String get statisticsTitle => _t('統計', '統計', 'Statistics');
  String get exportTitle => _t('匯出報表', 'レポート出力', 'Export report');
  String get scheduleTitle => _t('排班', 'シフト', 'Schedule');

  String get sectionBind =>
      _t('員工綁定（個人版）', '従業員の紐付け（個人版）', 'Binding (personal app)');
  String get inviteCode => _t('邀請碼', '招待コード', 'Invite code');
  String get generateCode => _t('產生邀請碼', '招待コードを発行', 'Create invite code');
  String get regenerateCode => _t('重新產生', '再発行', 'Regenerate');
  String get copyCode => _t('複製', 'コピー', 'Copy');
  String get shareCode => _t('分享', '共有', 'Share');
  String get copied => _t('已複製邀請碼', '招待コードをコピーしました', 'Invite code copied');
  String shareText(String store, String name, String code) => _t(
    '$store 邀請 $name 綁定員工帳號，邀請碼：$code',
    '$store から $name さんへの招待コード：$code',
    '$store invites $name to bind. Invite code: $code',
  );
  String get bindStatusNone => _t('未綁定', '未紐付け', 'Not bound');
  String get bindStatusInvited => _t('等待員工綁定', '紐付け待ち', 'Waiting for employee');
  String get bindStatusBound => _t('已綁定', '紐付け済み', 'Bound');
  String get bindExplain => _t(
    '綁定後，員工可在個人版用門店邀請碼加入，員工自己的打卡紀錄會進入這名員工的門店帳本，由老闆確認。\n'
        '目前為本地邀請碼：跨 App 綁定與同步需要後端（雲端門店 / 邀請碼校驗），個人版也需要新增「輸入邀請碼」入口，接通前請由老闆手動記錄員工工時。',
    '紐付け後、従業員は個人版で店舗の招待コードを入力して参加し、本人の打刻がこの従業員の店舗台帳に入り、事業主が確認します。\n'
        '現在はローカルの招待コードです。アプリ間の紐付けと同期にはバックエンドが必要で、個人版にも招待コード入力画面が必要です。それまでは事業主が手動で記録してください。',
    'Once bound, employees join with the store invite code in the personal app, and their clock-ins go into this employee\'s store ledger for the boss to confirm.\n'
        'Currently this is a local invite code: cross-app binding and sync need a backend, and the personal app needs an "enter invite code" screen. Until then, the boss records hours manually.',
  );

  String get sectionManage => _t('管理', '管理', 'Manage');
  String get archive => _t('設為離職', '退職にする', 'Mark as left');
  String get unarchive => _t('恢復在職', '在職に戻す', 'Restore');
  String get archived => _t('已離職', '退職済み', 'Left');
  String archivedCount(int n) =>
      _t('已離職員工（$n）', '退職した従業員（$n）', 'Former employees ($n)');
  String get deleteEmployee => _t('刪除員工', '従業員を削除', 'Delete employee');
  String get deleteConfirm => _t(
    '將刪除這名員工及其全部工時紀錄與薪資設定，且無法恢復。確定刪除？',
    'この従業員とすべての記録・給与設定を削除します。元に戻せません。削除しますか？',
    'This deletes the employee and all their records and salary settings. This cannot be undone. Delete?',
  );

  String get summaryTitle => _t('門店匯總', '店舗集計', 'Store summary');
  String get prevMonth => _t('上個月', '前月', 'Previous month');
  String get nextMonth => _t('下個月', '翌月', 'Next month');
  String get totalWorkHours => _t('總工時', '総労働時間', 'Total hours');
  String get totalOvertimeHours => _t('總加班', '総残業', 'Total OT');
  String get totalOvertimePay => _t('加班費合計', '残業代合計', 'Total OT pay');
  String get employee => _t('員工', '従業員', 'Employee');
  String get hours => _t('工時', '労働', 'Hours');
  String get overtime => _t('加班', '残業', 'OT');
  String get overtimePay => _t('加班費', '残業代', 'OT pay');
  String get estimatedPay => _t('預估應付', '支払見込', 'Est. pay');
  String get summaryNote => _t(
    '預估應付依公司計薪方式計算：月薪／門檻為月薪 + 加班費 − 請假扣款；時薪／日薪為正常工資 + 加班費 − 請假扣款。津貼、勞健保等請在各員工的統計頁查看。',
    '支払見込は会社の給与形態に従います。月給／閾値は月給＋残業代−休暇控除、時給／日給は基本給＋残業代−休暇控除。手当や保険は各従業員の統計画面で確認してください。',
    'Est. pay follows company pay type: monthly/threshold = salary + OT − leave; hourly/daily = base wages + OT − leave. See each employee\'s statistics for allowances and other items.',
  );
  String get noEmployeesForSummary => _t(
    '新增員工後，這裡會顯示門店匯總。',
    '従業員を追加すると集計が表示されます。',
    'Add employees to see the store summary.',
  );

  // ─── 老板版 v2：首页 / 员工 / 员工档案 / 统计 ───────────────
  String get tabHome => _t('首頁', 'ホーム', 'Home');
  String get tabStats => _t('統計', '統計', 'Stats');
  String get employeesTitle => _t('員工管理', '従業員管理', 'Employees');
  String employeeCount(int n) => _t('在職 $n 人', '在職 $n 名', '$n active');

  String get todayAttendance => _t('今日出勤', '本日の出勤', "Today's attendance");
  String get countAttended => _t('出勤', '出勤', 'In');
  String get countAbsent => _t('未出勤', '未出勤', 'Absent');
  String get statusRecorded => _t('已記錄', '記録あり', 'Recorded');
  String get statusLeave => _t('請假', '休暇', 'On leave');
  String get statusMissing => _t('未記錄', '未記録', 'No record');
  String get statusRest => _t('排休', '休み', 'Day off');
  String get statusNoRecord => _t('無記錄', '記録なし', 'No record');
  String get statusOther => _t('排休／無記錄', '休み／記録なし', 'Off / none');
  String get todayStaff => _t('今日員工狀態', '本日の従業員状況', 'Staff today');
  String get viewAll => _t('全部員工', 'すべて', 'All staff');

  String get pendingTitle => _t('待處理', '要対応', 'Needs attention');
  String pendingCount(int n) => _t('$n 項', '$n 件', '$n');
  String get pendingNone =>
      _t('目前沒有待處理的出勤異常。', '対応が必要な勤怠はありません。', 'No attendance issues right now.');
  String get issueMissingRecord =>
      _t('排班上班但沒有紀錄', 'シフト勤務日に記録なし', 'Scheduled but no record');
  String get issueIncomplete =>
      _t('上下班時間不完整', '出退勤時刻が不完全', 'Clock times incomplete');
  String get pendingHint => _t(
    '缺紀錄只統計有設定排班的員工。點一項可進入該員工檔案補登。',
    '記録なしはシフト設定済みの従業員のみ対象です。タップすると従業員ページで補記できます。',
    'Missing records are only checked for staff with a schedule. Tap an item to open the employee and add the record.',
  );

  String get monthOverview => _t('本月統計', '今月の統計', 'Monthly stats');
  String get weekOverview => _t('本週考勤', '今週の勤怠', 'This week');
  String get weekSchedule => _t('本週排班', '今週のシフト', 'This week\'s schedule');
  String get storeScheduleTitle => _t('門店排班', '店舗シフト', 'Store schedule');
  String get storeScheduleHint => _t(
    '先套用星期班或複製上週，再點格子改例外。',
    '曜日シフトか先週コピー後、マスで例外を修正。',
    'Apply a weekly pattern or copy last week, then tweak cells.',
  );
  String plannedHoursLabel(String h) =>
      _t('計劃 $h 小時', '予定 $h 時間', '$h h planned');
  String unscheduledLabel(int n) => _t('未排 $n 格', '未割当 $n', '$n open');

  /// 个人排班页（老板端）：不再另排一套，只看月历、点改天。
  String get personalScheduleBossHint =>
      _t('點日期可改當天班', '日付をタップして当日を変更', 'Tap a day to change that shift');
  String get viewMonthSchedule => _t('月曆', '月カレンダー', 'Month');
  String get storeMonthTitle => _t('門店月曆', '店舗カレンダー', 'Store month');
  String get personalScheduleEntry => _t('個人班表', '個人シフト', 'Personal schedule');
  String get shiftTemplates => _t('班別', '勤務区分', 'Shifts');
  String get stampHint => _t(
    '先點上方班別，再點格子蓋上',
    '上の勤務区分を選んでからマスをタップ',
    'Tap a shift above, then tap cells',
  );
  String get stampHintActive => _t(
    '已選中，點格子即可蓋上 · 再點班別可取消',
    '選択中。マスをタップで適用 · 再タップで解除',
    'Selected — tap cells to apply · tap shift again to cancel',
  );
  String get stampGuideTitle => _t('快速排班', 'かんたんシフト', 'Quick schedule');
  String get stampGuideBody => _t(
    '先點上方班別，再點格子蓋上',
    '上の勤務区分を選んでからマスをタップ',
    'Tap a shift above, then tap cells',
  );
  String get stampGuideGotIt => _t('知道了', 'OK', 'Got it');
  String get monthDayHint => _t(
    '點日期看當天名單，再點人改班',
    '日付をタップして当日の名簿を確認し、人を選んで変更',
    'Tap a day to see who’s on, then tap a person to change',
  );
  String get monthDotLegend => _t(
    '彩點＝當天有哪些班別',
    '色点＝その日の勤務区分',
    'Dots = shift types that day',
  );
  String get monthDayStaffTitle => _t('當日排班', '当日のシフト', 'Day schedule');
  String get shareWeekSchedule => _t('分享本週排班', '今週を共有', 'Share this week');
  String get exportWeekSchedule => _t('導出本週排班', '今週を書き出し', 'Export this week');
  String get exportMonthSchedule => _t('導出本月排班', '今月を書き出し', 'Export this month');
  String shareEmployeeWeek(String name) =>
      _t('分享 $name 的班表', '$name のシフトを共有', 'Share $name\'s schedule');
  String get clearWeekSchedule => _t('清空本週', '今週をクリア', 'Clear this week');
  String get clearMonthSchedule => _t('清空本月', '今月をクリア', 'Clear this month');
  String get clearWeekConfirm => _t(
    '清空本週所有員工的班次安排？此操作可再重新排。',
    '今週の全員のシフトをクリアしますか？',
    'Clear this week’s shifts for all staff?',
  );
  String get clearMonthConfirm => _t(
    '清空本月所有員工的班次安排？此操作可再重新排。',
    '今月の全員のシフトをクリアしますか？',
    'Clear this month’s shifts for all staff?',
  );
  String get clearWeekDone => _t('已清空本週排班', 'クリアしました', 'Week cleared');
  String get clearMonthDone => _t('已清空本月排班', 'クリアしました', 'Month cleared');
  String plannedHoursShort(String h) =>
      _t('計劃 $h h', '予定 $h h', '$h h planned');
  String roughCostShort(String amount) =>
      _t('粗估 $amount', '概算 $amount', 'Est. $amount');
  String get roughCostHourlyOnlyHint => _t(
    '粗估僅含已設時薪／日薪的員工',
    '概算は時給・日給設定者のみ',
    'Estimate includes hourly/daily staff only',
  );
  String get batchDayHint => _t(
    '長按日期可把當天全部蓋上目前班次',
    '日付を長押しで当日全員に適用',
    'Long-press a day to stamp everyone',
  );
  String get stampRest => _t('休', '休', 'Off');
  String dayStaffCount(int n) => _t('$n 人', '$n 人', '$n');
  String dayPeakCount(int n) => _t('峰 $n', 'ピーク $n', 'peak $n');
  String get dayCoverageTitle => _t('當日在崗', '当日の人数', 'On duty');
  String hourStaffCount(String hour, int n) =>
      _t('$hour  ·  $n 人', '$hour  ·  $n 人', '$hour · $n');
  String get applyWeekPattern => _t('套用星期班', '曜日シフト', 'Weekly pattern');
  String get applyWeekPatternHint => _t(
    '設好每週幾上什麼班，從本週起自動重複，不用每週再排。',
    '曜日ごとのシフトを決めると、今週から自動で繰り返します。',
    'Set each weekday once. It repeats from this week on.',
  );
  String get applyWeekPatternDone =>
      _t('已套用，之後每週自動重複', '適用しました。毎週繰り返します', 'Applied. It repeats every week.');
  String get presetWeekdays => _t('一至五上班', '月〜金', 'Mon–Fri');
  String get presetEveryDay => _t('每天同一班', '毎日同じ', 'Same every day');
  String get applyTo => _t('套用給', '適用先', 'Apply to');
  String get selectAll => _t('全選', 'すべて', 'All');
  String get copyPrevWeek => _t('複製上週', '先週をコピー', 'Copy last week');
  String get copyPrevWeekConfirm => _t(
    '用上一週的班次覆蓋本週所有員工的安排？之後仍可點格子微調。',
    '先週のシフトで今週の全員の予定を上書きします。後からマスで調整できます。',
    'Overwrite this week for all staff with last week’s shifts? You can still tweak cells after.',
  );
  String get copyPrevWeekDone =>
      _t('已複製上週排班', '先週をコピーしました', 'Copied last week');
  String get copyPrevWeekEmpty => _t(
    '上一週還沒有可複製的排班',
    '先週にコピーできるシフトがありません',
    'Nothing to copy from last week',
  );
  String get confirmAction => _t('確定', 'OK', 'OK');
  String get scheduleConfigured => _t('已設定排班', 'シフト設定済み', 'Schedule set');
  String get scheduleWeekHint =>
      _t('點一下可編輯此人班表', 'タップしてシフトを編集', 'Tap to edit this schedule');
  String get chipWork => _t('班', '勤', 'Work');
  String get schedulePickTitle => _t('選擇班次', 'シフトを選択', 'Choose shift');
  String get scheduleFollowRule => _t('恢復規則', 'ルールに戻す', 'Follow rule');
  String get scheduleClearDay => _t('清除當天', '当日をクリア', 'Clear day');
  String get scheduleEditRules => _t('排班規則', 'シフト規則', 'Schedule rules');
  String get noRecordsThisDay =>
      _t('這天還沒有出勤紀錄。', 'この日の勤怠記録はありません。', 'No attendance for this day.');
  String get viewStats => _t('查看統計', '統計を見る', 'View stats');

  /// 周一=1 … 周日=7，与 [DateTime.weekday] 一致。
  String weekdayShort(int weekday) {
    switch (weekday) {
      case DateTime.monday:
        return _t('一', '月', 'Mon');
      case DateTime.tuesday:
        return _t('二', '火', 'Tue');
      case DateTime.wednesday:
        return _t('三', '水', 'Wed');
      case DateTime.thursday:
        return _t('四', '木', 'Thu');
      case DateTime.friday:
        return _t('五', '金', 'Fri');
      case DateTime.saturday:
        return _t('六', '土', 'Sat');
      case DateTime.sunday:
      default:
        return _t('日', '日', 'Sun');
    }
  }

  String get chipRest => _t('休', '休', 'Off');
  String get chipLeave => _t('假', '休', 'Leave');
  String get chipMissing => _t('缺', '欠', 'Miss');
  String get chipOpen => _t('上班', '勤務中', 'In');

  String get profileTitle => _t('員工檔案', '従業員ページ', 'Employee profile');
  String get sectionInfo => _t('資料與薪資規則', '情報と給与ルール', 'Info & pay rules');
  String get sectionAttendance => _t('出勤紀錄', '勤怠記録', 'Attendance');
  String get sectionSchedule => _t('班表', 'シフト', 'Schedule');
  String get sectionMore => _t('更多', 'その他', 'More');
  String get payRules => _t('薪資設定', '給与設定', 'Pay settings');
  String get payRulesHint => _t('底薪與計薪規則', '基本給と計算ルール', 'Base pay & rules');
  String get allowanceStats =>
      _t('津貼與詳細統計', '手当と詳細統計', 'Allowances & detailed stats');
  String get editSchedule => _t('編輯班表', 'シフトを編集', 'Edit schedule');
  String get openCalendar => _t('查看月曆', 'カレンダーを見る', 'Open calendar');
  String get addMissingRecord => _t('補登紀錄', '記録を補記', 'Add record');
  String get leaveDeduction => _t('請假扣款', '休暇控除', 'Leave deduction');
  String get workDays => _t('出勤天數', '出勤日数', 'Days worked');
  String daysValue(int n) => _t('$n 天', '$n 日', '$n d');
  String get noRecordsThisMonth =>
      _t('這個月還沒有出勤紀錄。', 'この月の勤怠記録はありません。', 'No attendance records this month.');
  String get tapToEdit => _t('點一筆紀錄可修改', '記録をタップして編集', 'Tap a record to edit');
  String get noSchedule => _t('尚未設定排班', 'シフト未設定', 'No schedule set');
  String scheduledDays(int work, int rest) => _t(
    '本月排班上班 $work 天 · 排休 $rest 天',
    '今月の勤務 $work 日 · 休み $rest 日',
    '$work work days · $rest days off this month',
  );
  String get scheduledWork => _t('排班上班', '勤務予定', 'Scheduled');
  String get scheduledRest => _t('排休', '休み予定', 'Day off');
  String get recordedMark => _t('有紀錄', '記録あり', 'Recorded');
  String get missingMark => _t('缺紀錄', '記録なし', 'Missing');
  String get exportEmployee =>
      _t('匯出此員工報表', 'この従業員のレポート出力', 'Export this employee');
  String get exportSummary => _t('匯出', '出力', 'Export');
  String get basicInfo => _t('基本資料', '基本情報', 'Basic info');
  String get leaveHours => _t('請假', '休暇', 'Leave');
  String get editRecord => _t('修改紀錄', '記録を編集', 'Edit record');
  String get addAnotherRecord => _t('再新增一筆', 'もう1件追加', 'Add another record');
  String get notClockedOut => _t('未下班', '退勤前', 'Not clocked out');
  String get recordHoursTitle => _t('記錄工時', '労働時間を記録', 'Record hours');
  String get recordPickEmployee => _t(
    '點選員工，記錄或修改這天的上下班時間',
    '従業員を選んで、この日の出退勤を記録・編集',
    'Tap an employee to record or edit this day',
  );
  String get recordSalaryHint => _t(
    '尚未設定薪資也可以先記錄工時。設定薪資後，打開該筆紀錄再儲存一次，就會補算加班費。',
    '給与未設定でも労働時間を記録できます。給与設定後に記録を開いて保存し直すと残業代が計算されます。',
    'Hours can be recorded before salary is set. After setting salary, open the record and save it again to calculate overtime pay.',
  );
  String get goSetSalary => _t('去設定', '設定する', 'Set up');
  String get tapToRecord => _t('點擊記錄上下班', 'タップして出退勤を記録', 'Tap to record');
  String get clockInAt => _t('上班時間', '出勤時刻', 'Clocked in at');
  String get punchIn => _t('上班', '出勤', 'Clock in');
  String get punchOut => _t('下班', '退勤', 'Clock out');
  String get manualRecord => _t('手動輸入時間', '時刻を手入力', 'Enter times manually');
  String get kioskTitle => _t('門店打卡', '店舗打刻', 'Store clock');
  String get kioskPickName => _t('請點選自己的名字', '自分の名前をタップ', 'Tap your name');
  String get workingSince => _t('上班中', '勤務中', 'Working since');
  String get notClockedIn => _t('未上班', '未出勤', 'Not clocked in');
  String get recordHoursSubtitle =>
      _t('選員工，填上下班時間', '従業員を選び時刻を入力', 'Pick staff, enter times');
  String get clockInEntry => _t('考勤打卡', '勤怠打刻', 'Clock in/out');
  String get clockPickEmployee => _t('選擇打卡員工', '打刻する従業員を選択', 'Choose employee');
  String get clockChangeEmployee => _t('更換員工', '従業員を変更', 'Change');
  String get clockDoneToday => _t('今日已完成打卡', '本日の打刻は完了', 'Done for today');
  String get clockNeedInFirst =>
      _t('請先上班打卡', '先に出勤を打刻してください', 'Clock in first');
  String get clockHint => _t(
    '打卡會記錄這名員工的上下班時間，下班後自動計算工時與加班費。',
    '打刻でこの従業員の出退勤を記録し、退勤後に労働時間と残業代を自動計算します。',
    'Clock-ins record this employee\'s times; hours and overtime pay are calculated after clocking out.',
  );
  String get kioskSubtitle =>
      _t('員工自己打上下班', '従業員が出退勤を打刻', 'Staff clock in/out');
}
