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
}
