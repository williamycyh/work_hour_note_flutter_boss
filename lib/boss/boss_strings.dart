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
  String get companySettingsTitle =>
      _t('公司設定', '会社設定', 'Company settings');
  String get companySetupSectionBasics =>
      _t('門店與計薪', '店舗と給与形態', 'Store & pay');
  String get companyNameLabel => _t('公司／門店名稱', '会社／店舗名', 'Company / store name');
  String get companyNameRequired =>
      _t('請輸入公司名稱', '会社名を入力してください', 'Please enter a company name');
  String get companyCountryLabel => _t('國家／地區', '国／地域', 'Country / region');
  String get payTypeLabel => _t('發薪方式', '給与形態', 'Pay type');
  String get payTypeMonthly => _t('月薪', '月給', 'Monthly');
  String get payTypeHourly => _t('時薪', '時給', 'Hourly');
  String get payTypeDaily => _t('日薪', '日給', 'Daily');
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
  String get companySetupFinish => _t('完成', '完了', 'Done');
  String get addEmployee => _t('新增員工', '従業員を追加', 'Add employee');
  String get editEmployee => _t('編輯員工', '従業員を編集', 'Edit employee');
  String get employeeName => _t('員工姓名', '氏名', 'Name');
  String get employeeRole => _t('職位（選填，如：工讀生）', '役職（任意）', 'Role (optional)');
  String get employeeNote => _t('備註（選填）', 'メモ（任意）', 'Note (optional)');
  String get nameRequired => _t('請輸入員工姓名', '氏名を入力してください', 'Please enter a name');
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
  String monthlySalary(String amount) => _t('月薪 $amount', '月給 $amount', 'Monthly $amount');
  String hourlySalary(String amount) => _t('時薪 $amount', '時給 $amount', 'Hourly $amount');
  String monthHours(String h) => _t('本月工時 ${h}h', '今月の労働 ${h}h', 'Hours this month ${h}h');
  String monthOvertime(String h, String pay) =>
      _t('加班 ${h}h · 加班費 $pay', '残業 ${h}h · 残業代 $pay', 'OT ${h}h · OT pay $pay');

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

  String get sectionBind => _t('員工綁定（個人版）', '従業員の紐付け（個人版）', 'Binding (personal app)');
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
  String archivedCount(int n) => _t('已離職員工（$n）', '退職した従業員（$n）', 'Former employees ($n)');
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
        '預估應付 = 月薪 + 加班費 − 請假扣款（全記錄模式）。津貼、勞健保等其他項目請在各員工的統計頁查看。',
        '支払見込 = 月給 + 残業代 − 休暇控除（全記録モード）。手当や保険などは各従業員の統計画面で確認してください。',
        'Est. pay = monthly salary + overtime pay − leave deductions (full-record mode). See each employee\'s statistics for allowances and other items.',
      );
  String get noEmployeesForSummary => _t('新增員工後，這裡會顯示門店匯總。', '従業員を追加すると集計が表示されます。', 'Add employees to see the store summary.');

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
  String get pendingNone => _t('目前沒有待處理的出勤異常。', '対応が必要な勤怠はありません。', 'No attendance issues right now.');
  String get issueMissingRecord => _t('排班上班但沒有紀錄', 'シフト勤務日に記録なし', 'Scheduled but no record');
  String get issueIncomplete => _t('上下班時間不完整', '出退勤時刻が不完全', 'Clock times incomplete');
  String get pendingHint => _t(
        '缺紀錄只統計有設定排班的員工。點一項可進入該員工檔案補登。',
        '記録なしはシフト設定済みの従業員のみ対象です。タップすると従業員ページで補記できます。',
        'Missing records are only checked for staff with a schedule. Tap an item to open the employee and add the record.',
      );

  String get monthOverview => _t('本月統計', '今月の統計', 'Monthly stats');
  String get viewStats => _t('查看統計', '統計を見る', 'View stats');

  String get profileTitle => _t('員工檔案', '従業員ページ', 'Employee profile');
  String get sectionInfo => _t('資料與薪資規則', '情報と給与ルール', 'Info & pay rules');
  String get sectionAttendance => _t('出勤紀錄', '勤怠記録', 'Attendance');
  String get sectionSchedule => _t('班表', 'シフト', 'Schedule');
  String get payRules => _t('薪資與加班規則', '給与・残業ルール', 'Salary & overtime rules');
  String get allowanceStats => _t('津貼與詳細統計', '手当と詳細統計', 'Allowances & detailed stats');
  String get editSchedule => _t('編輯班表', 'シフトを編集', 'Edit schedule');
  String get addMissingRecord => _t('補登紀錄', '記録を補記', 'Add record');
  String get leaveDeduction => _t('請假扣款', '休暇控除', 'Leave deduction');
  String get workDays => _t('出勤天數', '出勤日数', 'Days worked');
  String daysValue(int n) => _t('$n 天', '$n 日', '$n d');
  String get noRecordsThisMonth => _t('這個月還沒有出勤紀錄。', 'この月の勤怠記録はありません。', 'No attendance records this month.');
  String get tapToEdit => _t('點一筆紀錄可修改', '記録をタップして編集', 'Tap a record to edit');
  String get noSchedule => _t('尚未設定排班', 'シフト未設定', 'No schedule set');
  String scheduledDays(int work, int rest) =>
      _t('本月排班上班 $work 天 · 排休 $rest 天', '今月の勤務 $work 日 · 休み $rest 日', '$work work days · $rest days off this month');
  String get scheduledWork => _t('排班上班', '勤務予定', 'Scheduled');
  String get scheduledRest => _t('排休', '休み予定', 'Day off');
  String get recordedMark => _t('有紀錄', '記録あり', 'Recorded');
  String get missingMark => _t('缺紀錄', '記録なし', 'Missing');
  String get exportEmployee => _t('匯出此員工報表', 'この従業員のレポート出力', 'Export this employee');
  String get exportSummary => _t('匯出', '出力', 'Export');
  String get basicInfo => _t('基本資料', '基本情報', 'Basic info');
  String get leaveHours => _t('請假', '休暇', 'Leave');
  String get editRecord => _t('修改紀錄', '記録を編集', 'Edit record');
  String get addAnotherRecord => _t('再新增一筆', 'もう1件追加', 'Add another record');
  String get notClockedOut => _t('未下班', '退勤前', 'Not clocked out');
  String get recordHoursTitle => _t('記錄工時', '労働時間を記録', 'Record hours');
  String get recordPickEmployee => _t('點選員工，記錄或修改這天的上下班時間', '従業員を選んで、この日の出退勤を記録・編集', 'Tap an employee to record or edit this day');
  String get recordSalaryHint => _t('尚未設定薪資也可以先記錄工時。設定薪資後，打開該筆紀錄再儲存一次，就會補算加班費。', '給与未設定でも労働時間を記録できます。給与設定後に記録を開いて保存し直すと残業代が計算されます。', 'Hours can be recorded before salary is set. After setting salary, open the record and save it again to calculate overtime pay.');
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
  String get recordHoursSubtitle => _t('選員工，填上下班時間', '従業員を選び時刻を入力', 'Pick staff, enter times');
  String get clockInEntry => _t('考勤打卡', '勤怠打刻', 'Clock in/out');
  String get clockPickEmployee => _t('選擇打卡員工', '打刻する従業員を選択', 'Choose employee');
  String get clockChangeEmployee => _t('更換員工', '従業員を変更', 'Change');
  String get clockDoneToday => _t('今日已完成打卡', '本日の打刻は完了', 'Done for today');
  String get clockNeedInFirst => _t('請先上班打卡', '先に出勤を打刻してください', 'Clock in first');
  String get clockHint => _t('打卡會記錄這名員工的上下班時間，下班後自動計算工時與加班費。', '打刻でこの従業員の出退勤を記録し、退勤後に労働時間と残業代を自動計算します。', 'Clock-ins record this employee\'s times; hours and overtime pay are calculated after clocking out.');
  String get kioskSubtitle => _t('員工自己打上下班', '従業員が出退勤を打刻', 'Staff clock in/out');
}
