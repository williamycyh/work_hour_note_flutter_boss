// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'EasySalary 事業主版';

  @override
  String get tabHome => 'ホーム';

  @override
  String get tabClockIn => '打刻';

  @override
  String get tabMine => 'マイページ';

  @override
  String get btnAddOvertime => '残業記録';

  @override
  String get btnAddRecord => '勤務記録';

  @override
  String get btnAddHours => '勤務記録';

  @override
  String get labelNetSalary => '手取り額';

  @override
  String get labelWorkHours => '総労働時間';

  @override
  String get labelWorkIncome => '見込み給与';

  @override
  String get actionCalendar => 'カレンダー';

  @override
  String get actionExport => 'データ出力';

  @override
  String get actionBackup => 'データバックアップ';

  @override
  String get actionStatistics => '給与統計';

  @override
  String get sectionTodayRecords => '本日の記録';

  @override
  String get emptyTodayRecords => '記録がありません。タップして入力を開始してください。';

  @override
  String get emptyTodayRecordsTitle => '本日の記録はありません。';

  @override
  String get emptyTodayRecordsHint => 'タップして入力を開始してください。';

  @override
  String get dialogDeleteTitle => '削除の確認';

  @override
  String get dialogDeleteContent => 'この記録を削除してもよろしいですか？';

  @override
  String get btnCancel => 'キャンセル';

  @override
  String get btnDelete => '削除';

  @override
  String get btnConfirm => '確定';

  @override
  String get btnStart => 'スタート';

  @override
  String get splashTagline => 'かんたん勤務記録、給与を自動計算';

  @override
  String get splashAgreeText => '「スタート」をタップすることで、以下に同意したものとみなされます：';

  @override
  String get loginAgreePrefix => '登録またはログインすることで、当アプリの';

  @override
  String get loginAgreeAnd => 'および';

  @override
  String get splashPrivacyPolicy => 'プライバシーポリシー';

  @override
  String get labelJobFilter => '仕事フィルター：';

  @override
  String get labelAllJobs => 'すべての仕事';

  @override
  String get labelSelectColor => 'カラー選択';

  @override
  String get labelRecordColorHint => 'この記録のカラーを選択すると、カレンダーに同期して表示されます。';

  @override
  String get btnLogin => 'ログインする';

  @override
  String get msgBackupStarted => 'バックアップ中...';

  @override
  String get msgBackupCompleted => 'バックアップが完了しました';

  @override
  String msgBackupFailed(Object error) {
    return 'バックアップに失敗しました: $error';
  }

  @override
  String msgManualBackupSuccess(Object count) {
    return '$count 件のデータをバックアップしました';
  }

  @override
  String get msgBackupNothingPending => '同期が必要なデータはありません';

  @override
  String get labelLocating => '位置情報を取得中...';

  @override
  String get labelLocationUnknownPermission => '位置情報の許可が必要です';

  @override
  String get labelLocationUnknown => '位置情報不明';

  @override
  String get msgClockInSuccess => '出勤打刻が完了しました';

  @override
  String get msgClockInBeforeClockOut => '出勤記録がありません。先に出勤打刻をしてください';

  @override
  String get msgClockOutSuccess => '退勤打刻が完了しました。お疲れ様でした！';

  @override
  String get msgUpdateClockInFailed => '退勤打刻済みのため、出勤時刻は変更できません';

  @override
  String get msgUpdateClockInSuccess => '出勤時刻を変更しました';

  @override
  String get msgUpdateClockOutSuccess => '退勤時刻を変更しました';

  @override
  String msgClockOutSuccessWithHours(Object hours) {
    return '退勤完了。勤務：$hours';
  }

  @override
  String msgUpdateClockOutSuccessWithHours(Object hours) {
    return '更新しました。勤務：$hours';
  }

  @override
  String get msgPleaseClockInFirst => '出勤記録がないため、勤務時間を計算できません';

  @override
  String get msgUndoClockOutNoMatch =>
      '対応する打刻記録が見つかりません。退勤状態は解除しました。カレンダーで確認・削除してください';

  @override
  String msgJobWorkHours(Object job, Object hours) {
    return '$job：勤務時間 $hours';
  }

  @override
  String get msgPleaseAddJobFirst => '先に勤務先を追加してください';

  @override
  String get msgPleaseSetHourlyBase => '先に時給を設定してください';

  @override
  String get msgPleaseSetSalary => '先に基本給を設定してください';

  @override
  String msgSaveFailed(Object error) {
    return '保存に失敗しました ($error)';
  }

  @override
  String get labelPleaseSelectJob => '勤務先を選択してください';

  @override
  String get labelPleaseSetCompanyName => '先に会社名を入力してください';

  @override
  String get labelJobDefault => '未設定';

  @override
  String get btnUpdateClock => '時刻を変更';

  @override
  String get labelNotClocked => '未打刻';

  @override
  String msgClockedAt(Object time) {
    return '$time 打刻済み';
  }

  @override
  String get btnClockIn => '出勤打刻';

  @override
  String get btnClockOut => '退勤打刻';

  @override
  String get btnClocked => '打刻済み';

  @override
  String get incompletePunchBannerTitle => '未完了の打刻';

  @override
  String incompletePunchBannerMessage(String date, String time) {
    return '$date $time 出勤済み、退勤未打刻';
  }

  @override
  String get btnMakeUpClockOut => '退勤を記録';

  @override
  String get btnClockOutNow => '今すぐ退勤';

  @override
  String get btnDismissIncompletePunch => '破棄';

  @override
  String get dialogDismissIncompleteTitle => 'この打刻を破棄しますか？';

  @override
  String get dialogDismissIncompleteContent => 'その日の出勤記録が削除され、工数に含まれません。';

  @override
  String get notificationIncompletePunchTitle => '未完了の打刻があります';

  @override
  String notificationIncompletePunchBody(String date, String time) {
    return '$date $time 出勤済み — 退勤を記録してください';
  }

  @override
  String get labelLoginClick => 'タップしてログイン';

  @override
  String get labelGuestMode => 'ゲストモード';

  @override
  String get labelClickAvatarLogin => 'ログインするとデータを同期できます';

  @override
  String get labelDataEncryptionOn => 'データは暗号化されて保護されています';

  @override
  String get labelUser => '名前';

  @override
  String get labelNotLoggedIn => '未ログイン';

  @override
  String get labelClockIn => '出勤';

  @override
  String get labelClockOut => '退勤';

  @override
  String get notificationClockInTitle => 'おはようございます！出勤打刻はお済みですか？';

  @override
  String get notificationClockInBody => '今日も一日頑張りましょう！忘れずに出勤打刻をしてくださいね。';

  @override
  String get notificationClockOutTitle => 'お疲れ様でした！退勤打刻を忘れずに';

  @override
  String get notificationClockOutBody => '本日の業務は終了ですか？退勤打刻をして、ゆっくり休んでくださいね。';

  @override
  String notificationShiftClockInTitle(String shift) {
    return '「$shift」出勤打刻リマインダー';
  }

  @override
  String notificationShiftClockOutTitle(String shift) {
    return '「$shift」退勤打刻リマインダー';
  }

  @override
  String get notificationWorkHoursTitle => '勤怠記録のリマインダー';

  @override
  String get notificationWorkHoursBody => '本日の勤務内容を記録しましょう';

  @override
  String get msgLogout => 'ログアウトしました';

  @override
  String get menuDeleteAccount => 'アカウント削除';

  @override
  String get dialogDeleteAccountTitle => 'アカウント削除の確認';

  @override
  String get dialogDeleteAccountContent =>
      'この操作は取り消せません。アカウントおよびクラウド上のバックアップデータは完全に削除されます。本当に削除してもよろしいですか？';

  @override
  String get msgDeleteAccountSuccess => 'アカウントを削除しました';

  @override
  String msgDeleteAccountFailed(Object error) {
    return 'アカウントの削除に失敗しました：$error';
  }

  @override
  String get msgDeleteAccountReauthRequired => 'セキュリティ保護のため、再ログインによる認証が必要です';

  @override
  String get btnDeleteAccountConfirm => '削除を確定する';

  @override
  String get dialogLogoutTitle => 'ログアウトの確認';

  @override
  String get dialogLogoutContent => '本当にログアウトしますか？';

  @override
  String get msgLoginRequired => 'ログインが必要です';

  @override
  String msgInviteShare(Object inviteCode) {
    return '勤務・給与計算アプリ『EasySalary』を使ってみて！登録時に私の招待コード【$inviteCode】を入力すると、限定のVIP特典がもらえるよ！';
  }

  @override
  String get dialogInviteCodeTitle => '招待コード入力';

  @override
  String get inputInviteCodeHint => '友達の招待コードを入力してください';

  @override
  String get msgInviteCodeSuccess => '特典の適用に成功しました！';

  @override
  String get msgInviteCodeFailed => '適用に失敗しました。招待コードが正しいか確認してください';

  @override
  String get btnLogout => 'ログアウト';

  @override
  String get btnLoginImmediately => '今すぐログイン';

  @override
  String get menuVipStatus => 'プレミアムプラン状態';

  @override
  String get labelActivated => '利用中';

  @override
  String get labelNotActivated => '未加入';

  @override
  String menuPro(String appName) {
    return '$appName プレミアム';
  }

  @override
  String get proPaywallTitle => 'プレミアムにアップグレード';

  @override
  String proPaywallHeadline(String appName) {
    return '$appName プレミアムにアップグレード';
  }

  @override
  String get proPaywallSubtitle => '自動バックアップ、クラウド復元、レポート書き出し。';

  @override
  String proSaveBadge(int percent) {
    return '$percent%お得';
  }

  @override
  String proYearlyPerMonthHint(String price) {
    return '月あたり約 $price';
  }

  @override
  String proMonthlyBilledHint(String price) {
    return '月額 $price';
  }

  @override
  String get proLinkTerms => '利用規約';

  @override
  String get proLinkPrivacy => 'プライバシーポリシー';

  @override
  String get proFeatureAi => 'AIアシスタントの1日あたり利用回数を拡大';

  @override
  String get proFeatureBackup => 'データをクラウドへ自動バックアップ';

  @override
  String get proFeatureRestore => 'クラウドからデータを復元';

  @override
  String get proFeatureExport => '勤務・給与レポートを書き出し';

  @override
  String get proSubscribeMonthly => '月額プラン';

  @override
  String get proSubscribeYearly => '年額プラン';

  @override
  String get proSubscribeLifetime => '買い切り';

  @override
  String get proManageSubscription => 'サブスクリプションを管理';

  @override
  String get proLifetimeOwnedCta => '完了';

  @override
  String get proActiveHeadline => 'プレミアムをご利用中です';

  @override
  String proActiveLead(String store) {
    return '以下の機能がご利用いただけます。解約やプラン変更は、$store の設定から行えます。';
  }

  @override
  String get proActiveLeadLifetime => '買い切りでプレミアムを購入済みです。以下の機能は永続的にご利用いただけます。';

  @override
  String get proBenefitsTitle => 'プレミアムの特典';

  @override
  String get proPlansTitle => 'プランを選択';

  @override
  String get proUpgradeCta => 'アップグレードする';

  @override
  String get proRestorePurchases => '購入を復元';

  @override
  String get proRestoreSuccess => 'プレミアムを復元しました';

  @override
  String get proRestoreNothing => '復元できる購入がありません';

  @override
  String get proPurchaseSuccess => 'プレミアムが有効になりました';

  @override
  String get proPurchaseFailed => '購入に失敗しました。時間をおいて再度お試しください。';

  @override
  String get proOfferingsUnavailable => 'プランを読み込めません。時間をおいて再度お試しください。';

  @override
  String get proNotConfigured => '現在購入できません。時間をおいて再度お試しください。';

  @override
  String proLegalNote(String store) {
    return 'お支払いは $store 経由で行われ、自動更新されます。$store の設定からいつでも解約できます。';
  }

  @override
  String get proAiQuotaExceeded => '本日のAI利用回数の上限に達しました。プレミアムで回数を拡大できます。';

  @override
  String get proAutoBackupNeedsPro =>
      '自動バックアップはプレミアム機能です。「今すぐバックアップ」は引き続き無料でご利用いただけます。';

  @override
  String get proCloudRestoreNeedsPro => 'クラウド復元はプレミアム機能です。';

  @override
  String get proBadgeLabel => 'プレミアム';

  @override
  String get exportFormatCsv => 'CSV';

  @override
  String get exportFormatPdf => 'PDF レポート';

  @override
  String get exportPdfTitle => '勤怠レポート';

  @override
  String get menuAutoBackup => '自動バックアップ';

  @override
  String get msgLoginRequiredBackup => '先にアカウントへログインしてください';

  @override
  String get menuBackupNow => 'クラウドにバックアップ';

  @override
  String labelUnsyncedItems(Object count) {
    return '未同期 $count 件';
  }

  @override
  String get labelAllBackedUp => 'バックアップ済み';

  @override
  String get menuRestoreFromCloud => 'クラウドから復元';

  @override
  String get dialogSyncCloudTitle => 'クラウドから復元';

  @override
  String get dialogSyncCloudDesc =>
      'クラウド上の最新データを端末に取り込みます。端末内の未同期データが上書きされることはありません。';

  @override
  String get labelSyncProgress => '復元中...';

  @override
  String get msgSyncCompleted => '復元が完了しました';

  @override
  String msgSyncCompletedWithCounts(Object workRecords) {
    return 'クラウドから $workRecords 件の勤務記録を復元しました。';
  }

  @override
  String msgSyncFailed(Object error) {
    return '復元に失敗しました：$error';
  }

  @override
  String get btnSyncNow => '今すぐ復元';

  @override
  String get msgLoginRequiredBackupNow => 'バックアップを行うにはログインしてください';

  @override
  String menuInvite(Object count) {
    return '友達を招待 ($count 名の招待に成功)';
  }

  @override
  String get menuInviteSubtitle => '友達が登録すると、双方にVIP期間をプレゼント';

  @override
  String get menuInputInviteCode => '招待コードを入力';

  @override
  String get menuSettings => '設定';

  @override
  String get menuAbout => 'このアプリについて';

  @override
  String get menuShareApp => 'アプリをシェア';

  @override
  String get msgShareApp =>
      '最近、勤務時間と給料の計算に EasySalary 使ってるんだけど、めっちゃ楽！残業代も給料もすぐ出せるから、よかったら試してみて〜';

  @override
  String get menuFeedback => 'フィードバック・要望';

  @override
  String get menuRateApp => '評価する ⭐⭐⭐⭐⭐';

  @override
  String get export_header_shift => 'シフト';

  @override
  String get export_header_normal_wage => '基本給';

  @override
  String get export_header_leave_deduction => '欠勤・休暇控除';

  @override
  String get export_header_leave_duration_hours => '休暇時間 (時間)';

  @override
  String get export_header_work_day_type => '休日区分';

  @override
  String get export_header_is_emergency => '災害・突発出勤';

  @override
  String get export_header_late_night_duration => '深夜労働時間 (時間)';

  @override
  String get export_header_late_night_wage => '深夜手当';

  @override
  String get export_dialog_select_fields => '出力項目の選択';

  @override
  String get export_dialog_section_basic => '基本項目';

  @override
  String get export_dialog_section_income => '給与・手当関連';

  @override
  String get export_dialog_section_leave => '休暇・控除関連';

  @override
  String get export_error_file_not_exists => 'ファイルが存在しません';

  @override
  String export_error_cannot_open_file(Object msg) {
    return 'ファイルを開けません: $msg';
  }

  @override
  String get export_error_share_failed => '共有に失敗しました';

  @override
  String get export_confirm_delete_title => '記録の削除';

  @override
  String export_confirm_delete_content(Object fileName) {
    return 'この出力ファイルを削除してもよろしいですか？\n$fileName';
  }

  @override
  String get export_button_delete => '削除';

  @override
  String get export_error_select_one_field => '少なくとも1つの項目を選択してください';

  @override
  String get export_history_prev_cycle => '前の期間';

  @override
  String get export_history_next_cycle => '次の期間';

  @override
  String get export_history_title => '出力履歴';

  @override
  String get export_button_share => '共有';

  @override
  String labelDeviceId(Object deviceId) {
    return 'デバイスID: $deviceId';
  }

  @override
  String get reminderBefore5Min => '始業 5 分前';

  @override
  String get reminderBefore10Min => '始業 10 分前';

  @override
  String get reminderBefore15Min => '始業 15 分前';

  @override
  String get reminderBefore30Min => '始業 30 分前';

  @override
  String get reminderBefore1Hour => '始業 1 時間前';

  @override
  String get reminderAfter5Min => '終業 5 分後';

  @override
  String get reminderAfter10Min => '終業 10 分後';

  @override
  String get reminderAfter15Min => '終業 15 分後';

  @override
  String get reminderAfter30Min => '終業 30 分後';

  @override
  String get reminderAfter1Hour => '終業 1 時間後';

  @override
  String get reminderAtClockOutTime => '終業時刻';

  @override
  String get dialogSelectReminderTime => '通知時間の選択';

  @override
  String get dialogSelectClockInTime => '出勤予定時刻の設定';

  @override
  String get dialogSelectClockOutTime => '退勤予定時刻の設定';

  @override
  String get labelClockInTime => '出勤時刻';

  @override
  String get labelClockOutTime => '退勤時刻';

  @override
  String get labelReminderTime => '通知設定時間';

  @override
  String msgUrlLaunchFailed(Object url) {
    return 'リンクを開けません: $url';
  }

  @override
  String get msgCheckingUpdate => 'アップデートを確認中...';

  @override
  String get menuCheckUpdate => 'バージョン確認';

  @override
  String get dialogCheckUpdateTitle => 'アップデート確認';

  @override
  String get msgAppIsLatest => '最新のバージョンです';

  @override
  String get appBarTitleAbout => 'このアプリについて';

  @override
  String get menuTerms => '利用規約';

  @override
  String get menuPrivacy => 'プライバシーポリシー';

  @override
  String get menuContact => 'お問い合わせ';

  @override
  String get dialogAddHourlyWageTitle => '勤務先の追加';

  @override
  String get dialogEditHourlyWageTitle => '勤務先の編集';

  @override
  String get labelJobName => '勤務先・仕事';

  @override
  String get hintJobName => '勤務先または会社名を入力';

  @override
  String get labelHourlyWage => '時給';

  @override
  String get emptyHourlyWageJobs => '仕事が登録されていません。タップして追加してください';

  @override
  String get hourlyJobReorderHint => '長押ししてドラッグで並べ替え';

  @override
  String get btnAdd => '追加';

  @override
  String get labelAgreedHourlyWage => '契約時給';

  @override
  String get labelWageModeHourly => '時給';

  @override
  String get labelWageModeDaily => '日給';

  @override
  String get labelDailyWage => '日給';

  @override
  String get labelStandardHoursPerDay => '1日の所定労働時間';

  @override
  String get hintStandardHoursPerDay => '1日の所定労働時間を入力';

  @override
  String get labelDerivedHourlyWage => '時給換算';

  @override
  String get btnFullAttendance => '1日分';

  @override
  String get hintDailyWage => '日給を入力';

  @override
  String get hintAgreedHourlyWage => '契約時給を入力';

  @override
  String get labelHasAllowance => '固定手当の有無';

  @override
  String get labelAllowanceAmount => '月額固定手当';

  @override
  String get hintAllowanceAmount => '毎月の固定手当総額を入力';

  @override
  String get labelNormalWorkingHours => '月平均所定労働時間';

  @override
  String get hintNormalWorkingHours => '月平均所定労働時間を入力';

  @override
  String get labelOvertimeBaseHourlyWage => '残業の基準時給';

  @override
  String get labelYes => 'はい';

  @override
  String get labelNo => 'いいえ';

  @override
  String get suffixHourlySalary => '円/時';

  @override
  String get dialogSetAttendanceDayTitle => '給与の締め日';

  @override
  String get dialogSetAttendanceDayDesc => '給与期間は毎月この日から起算します';

  @override
  String get hintInputAttendanceDay => '日付を入力（1〜28、または末日）';

  @override
  String get suffixDay => '日';

  @override
  String get dialogSetWorkDaysTitle => '所定労働日の設定';

  @override
  String get sectionCurrentWorkSystem => '現在の勤怠モード';

  @override
  String get sectionRelatedSettings => '関連設定';

  @override
  String get settingSalarySettings => '基本給・割増率';

  @override
  String labelBaseSalary(Object salary) {
    return '基本給: $salary円/月';
  }

  @override
  String get labelOvertimeHourlySalary => '単価/h';

  @override
  String get settingAttendanceCycle => '締め期間';

  @override
  String get payPeriodSettingsTitle => '締め期間';

  @override
  String get payPeriodSettingsPageTitle => '締め期間の設定';

  @override
  String get payPeriodSalaryCycleTitle => '給与の締め期間';

  @override
  String get payPeriodSalaryCycleDesc => '基本給・手当・控除・出勤日数はこの期間で集計します';

  @override
  String get payPeriodOvertimeCycleTitle => '残業代の締め期間';

  @override
  String get payPeriodOvertimeCycleDesc =>
      '残業時間・残業代はこの期間で集計します（給与の締め期間と別に設定できます）';

  @override
  String get payPeriodTypeWeekly => '毎週';

  @override
  String get payPeriodTypeBiweekly => '隔週';

  @override
  String get payPeriodTypeSemiMonthly => '半月';

  @override
  String get payPeriodTypeMonthly => '毎月';

  @override
  String get payPeriodWeekStartLabel => '給与期間の開始日';

  @override
  String get payPeriodBiweeklyAnchorHint => 'この日から14日ごとに締めます';

  @override
  String get payPeriodSemiMonthlyDesc => '1日～15日 / 16日～月末';

  @override
  String get payPeriodPickBiweeklyAnchor => '開始日を選択';

  @override
  String payPeriodPreviewCurrent(Object range) {
    return '給与期間：$range';
  }

  @override
  String payPeriodSummaryWeekly(Object weekday) {
    return '毎週·$weekday始まり';
  }

  @override
  String payPeriodSummaryBiweekly(Object range) {
    return '隔週 $range';
  }

  @override
  String get overtimePayPeriodSplitTitle => '残業代の締め期間';

  @override
  String get overtimePayPeriodSplitDesc => '残業代は給与の締め期間とは別の期間で集計できます';

  @override
  String get overtimePayPeriodStartDesc => '毎月の開始日';

  @override
  String overtimePayPeriodPreview(Object range) {
    return '残業代期間：$range';
  }

  @override
  String overtimePayPeriodStatsHint(Object range) {
    return '残業代の締め期間：$range';
  }

  @override
  String get overtimePayPeriodModeSame => '給与期間と同じ';

  @override
  String get overtimePayPeriodModePrevious => '前の締め期間';

  @override
  String get overtimePayPeriodModeNext => '次の締め期間';

  @override
  String get overtimePayPeriodModeCustom => 'カスタム（毎月の開始日を指定）';

  @override
  String overtimePayPeriodPreviewSalary(Object range) {
    return '給与期間：$range';
  }

  @override
  String overtimePayPeriodPreviewOvertime(Object range) {
    return '残業代期間：$range';
  }

  @override
  String labelAttendanceCycleCustom(Object startDay, Object endDay) {
    return '毎月 $startDay 日 〜 翌月 $endDay 日';
  }

  @override
  String get labelAttendanceCycleDefault => '毎月 1 日 〜 月末';

  @override
  String get labelAttendanceCyclePickerDefault => '毎月 1 日〜月末';

  @override
  String labelAttendanceCyclePickerOption(Object startDay, Object endDay) {
    return '毎月 $startDay 日〜翌月 $endDay 日';
  }

  @override
  String get settingMonthlyStandardHours => '月間所定労働時間';

  @override
  String get settingWorkDays => '勤務日・休日設定';

  @override
  String get workSystemOvertime => '残業管理';

  @override
  String get workSystemHourly => '時給・日給';

  @override
  String get workSystemComprehensive => '勤務記録';

  @override
  String get workSystemMonthlyThreshold => '月次精算';

  @override
  String get appBarTitleWorkSystem => '勤怠モード選択';

  @override
  String get weekdayMon => '月';

  @override
  String get weekdayTue => '火';

  @override
  String get weekdayWed => '水';

  @override
  String get weekdayThu => '木';

  @override
  String get weekdayFri => '金';

  @override
  String get weekdaySat => '土';

  @override
  String get weekdaySun => '日';

  @override
  String get appBarTitleSalarySettings => '基本給・割増率の設定';

  @override
  String get labelMonthlySalary => '基本給(月給)';

  @override
  String get labelSalaryEffectiveDate => '適用開始日';

  @override
  String get appBarTitleSalaryHistory => '給与履歴';

  @override
  String get msgSalaryHistoryEmpty => '履歴はまだありません。給与設定を保存すると表示されます。';

  @override
  String get dialogDeleteSalaryHistoryContent =>
      '削除すると、この適用日は基本給の計算に使われません。削除しますか？';

  @override
  String get hintVoidLaterSalaryHistory =>
      '保存後、今回の適用日より後の給与履歴は無効になり、基本給は今回の設定が優先されます。\n打刻・勤務時間の記録には影響しません。';

  @override
  String get labelSalaryHistoryCurrent => '現在有効';

  @override
  String get labelSalaryHistoryVoided => '適用終了';

  @override
  String get btnChangeJob => '勤務を変更';

  @override
  String get appBarTitleNewJobSalarySettings => '新しい勤務の給与設定';

  @override
  String get dialogChangeJobTitle => '勤務を変更';

  @override
  String get dialogChangeJobContent =>
      '新しい勤務の設定画面に進み、会社名と給与を入力し直してください。以前の勤務の打刻と履歴は残り、給与履歴には新しい勤務として記録されます。';

  @override
  String get labelHourlySalary => '基本時給';

  @override
  String get labelDeduction => '控除(差し引き)';

  @override
  String get sectionOvertimeSettings => '割増賃金（残業代）計算';

  @override
  String get labelOvertimeMultiplier => '割増倍率：';

  @override
  String get dialogConfirmSaveTitle => '保存の確認';

  @override
  String get btnSave => '保存';

  @override
  String get btnSaveChanges => '変更を保存';

  @override
  String get msgSaveSuccess => '保存しました';

  @override
  String get overtimeNormal => '時間外労働(法定外)';

  @override
  String get overtimeWeekend => '法定休日労働';

  @override
  String get overtimeHoliday => '所定休日労働';

  @override
  String get actionAdd => '追加';

  @override
  String get titleHourlyWage => '時給単価';

  @override
  String get hintInputName => '名称を入力してください';

  @override
  String get hintInputRate => '金額を入力してください';

  @override
  String get overtimeNight => '深夜労働(22-5時)';

  @override
  String get overtimeOther => 'その他割増';

  @override
  String get labelNormal => '平日';

  @override
  String get labelWeekend => '法定休日';

  @override
  String get labelHoliday => '所定休日';

  @override
  String get labelWeekday => '平日';

  @override
  String get labelRestDay => '所定休日';

  @override
  String get labelHolidayDay => '法定休日';

  @override
  String get labelStatutoryHoliday => '法定休日';

  @override
  String get labelWorkDayType => '休日区分';

  @override
  String get labelNight => '深夜';

  @override
  String get labelOther => 'その他';

  @override
  String get suffixMultiplier => '倍';

  @override
  String get currencySymbol => '¥';

  @override
  String get suffixHourlyRate => '円/時間';

  @override
  String get tabOvertimeStats => '残業分析';

  @override
  String get tabMonthlySalary => '給与明細';

  @override
  String get labelOvertimeIncome => '残業手当';

  @override
  String get labelOvertimeDays => '残業日数';

  @override
  String get labelOvertimeDuration => '総残業時間';

  @override
  String get labelOvertimeDurationDist => '残業時間のグラフ';

  @override
  String get labelSummary => 'サマリー';

  @override
  String get labelOvertimeOverview => '残業状況一覧';

  @override
  String get overtimeOverviewByDayType => '日付種別';

  @override
  String get overtimeOverviewByRate => '割増率';

  @override
  String get labelNoOvertimeData => '対象期間の残業データはありません';

  @override
  String get labelOvertimeIncomeAnalysis => '残業代手当の内訳';

  @override
  String get labelNoData => 'データなし';

  @override
  String get labelBasicItems => '基本項目';

  @override
  String get labelBasicSalary => '基本給';

  @override
  String get labelOvertimeSalary => '割増手当(残業代)';

  @override
  String get labelSubsidyItems => '支給手当項目';

  @override
  String get btnManageSubsidies => '手当の管理';

  @override
  String get labelDeductionItems => '控除項目';

  @override
  String get btnManageDeductions => '控除の管理';

  @override
  String get labelNetIncomeMonthly => '当月支給手取り額';

  @override
  String get labelTotalIncome => '総支給額';

  @override
  String get labelTotalDeduction => '控除合計額：';

  @override
  String get btnImportLastMonthConfig => '前の周期の設定をコピー';

  @override
  String get msgImportLastMonthNoData => '前の周期に設定データがありません';

  @override
  String msgImportLastMonthSuccess(int count) {
    return '$count 件の項目をインポートしました';
  }

  @override
  String msgImportLastMonthPartial(int imported, int skipped) {
    return '$imported 件をインポート、$skipped 件は既存のためスキップ';
  }

  @override
  String get msgImportLastMonthAllExists => 'すべての項目が既に存在します';

  @override
  String msgImportLastMonthFailed(Object error) {
    return 'インポートに失敗しました：$error';
  }

  @override
  String get labelPayableAmount => '支給額：';

  @override
  String get labelHourlyWorkIncome => '時給計算';

  @override
  String get btnDeletePermanent => '完全に削除';

  @override
  String dialogEditTitle(Object name) {
    return '編集 - $name';
  }

  @override
  String get labelItemName => '項目名';

  @override
  String get btnDeleteItem => 'この項目を削除';

  @override
  String dialogAddTitle(Object title) {
    return '$titleの追加';
  }

  @override
  String btnCustomAdd(Object title) {
    return '$titleのカスタム追加';
  }

  @override
  String get tooltipBack => '戻る';

  @override
  String get labelWelcomeBack => 'ようこそ';

  @override
  String get labelLoginMethod => 'ログイン方法を選択してください';

  @override
  String get btnLoginGoogle => 'Googleでログイン';

  @override
  String get btnLoginApple => 'Appleでログイン';

  @override
  String get btnLoginEmail => 'メールでログイン・新規登録';

  @override
  String get titleCreateAccount => 'アカウント新規作成';

  @override
  String get titleEmailLogin => 'メールアドレスでログイン';

  @override
  String get labelEmail => 'メールアドレス';

  @override
  String get hintEmail => 'name@example.com';

  @override
  String get labelPassword => 'パスワード';

  @override
  String get btnSignUp => '新規登録';

  @override
  String get btnLoginAction => 'ログイン';

  @override
  String get labelHasAccount => 'アカウントをお持ちですか？';

  @override
  String get labelNoAccount => 'アカウントをお持ちでないですか？';

  @override
  String get btnGoSignUp => '今すぐ登録';

  @override
  String get msgInputEmailPassword => 'メールアドレスとパスワードを入力してください';

  @override
  String get titleEmailRegistered => '登録済みのメールアドレスです';

  @override
  String get contentEmailRegistered =>
      'このメールアドレスは既に登録されています。\\n\\n以前 Google または Apple 連携でログインしたことがある場合は、該当のボタンをお試しください。\\n\\n通常の登録の場合は、ログイン画面へお進みください。';

  @override
  String get btnGoEmailLogin => 'ログイン画面へ';

  @override
  String get msgWeakPassword => 'パスワードが簡単すぎます。より安全なパスワードを設定してください';

  @override
  String get btnForgotPassword => 'パスワードをお忘れの方';

  @override
  String get titleForgotPassword => 'パスワードの再設定';

  @override
  String get titleEmailSent => 'メールをご確認ください';

  @override
  String get btnResetPassword => 'パスワード再設定';

  @override
  String get msgForgotPasswordHint => '登録済みのメールアドレスを入力してください。再設定用のリンクをお送りします。';

  @override
  String get msgPasswordResetSent => 'パスワード再設定メールを送信しました。ご確認ください。';

  @override
  String get msgEnterEmailToReset => '先にメールアドレスをご入力ください';

  @override
  String get msgInvalidEmail => 'メールアドレスの形式が正しくありません';

  @override
  String get msgLoginError =>
      'メールアドレスまたはパスワードが間違っています。\nヒント：SNS連携（Google/Apple）で作成したアカウントの場合は、対応するボタンからログインしてください。';

  @override
  String get msgUserNotFound => 'このメールアドレスは登録されていません。新規登録を行ってください';

  @override
  String get msgWrongPassword => 'パスワードが間違っています';

  @override
  String get msgTooManyRequests => 'リクエスト回数が多すぎます。しばらく時間を置いてから再度お試しください';

  @override
  String get msgUserDisabled => 'このアカウントは無効化されています';

  @override
  String get msgLoggingInPleaseWait => 'ログインしています。少々お待ちください...';

  @override
  String msgOperationFailed(Object error) {
    return 'エラーが発生しました ($error)';
  }

  @override
  String get labelDurationOvertime => '残業時間';

  @override
  String get labelDurationWork => '実働時間';

  @override
  String get labelDurationComprehensive => '総労働時間';

  @override
  String get labelHourlyMultiplier => '割増倍率';

  @override
  String get btnConfirmOvertime => '残業を確定';

  @override
  String get btnConfirmHourly => '勤務を確定';

  @override
  String get btnConfirmComprehensive => '工時を確定';

  @override
  String titleCustomMultiplier(Object label) {
    return '$labelのカスタム設定';
  }

  @override
  String get hintMultiplier => '例: 1.25, 1.35, 1.5...';

  @override
  String get labelStartTime => '開始時刻';

  @override
  String get labelEndTime => '終了時刻';

  @override
  String get labelRemark => 'メモ';

  @override
  String get labelTip => 'チップ';

  @override
  String get dialogSubtitleTip => 'チップ入力の表示';

  @override
  String get hintEnterTip => 'チップ金額を入力';

  @override
  String get labelClickToEdit => 'タップして編集';

  @override
  String labelHourlySalaryValue(Object value) {
    return '時給単価: $value';
  }

  @override
  String get hintRemark => 'メモを入力してください';

  @override
  String get labelDateColon => '日付：';

  @override
  String get labelSettlementMultiplierColon => '計算倍率：';

  @override
  String get msgConfirmSave => '上記の内容で保存してもよろしいですか？';

  @override
  String get titleConfirmModify => '変更の確認';

  @override
  String get labelOvertimeMultiplierSimple => '割増率';

  @override
  String get suffixHour => '時間';

  @override
  String get suffixMinute => '分';

  @override
  String get appBarTitleSwitchWorkSystem => '勤怠モードの切り替え';

  @override
  String get dialogSwitchSystemTitle => '勤怠モードの切り替え';

  @override
  String msgSwitchSystemConfirm(Object title) {
    return '「$title」モードに切り替えますか？切り替えると残業・給与の計算ロジックが変更されます。';
  }

  @override
  String msgSwitchSuccess(Object title) {
    return 'モードを切り替えました：$title';
  }

  @override
  String get labelSelected => '選択中';

  @override
  String get separatorComma => '、';

  @override
  String get shiftMorning => '早番';

  @override
  String get shiftMid => '中番';

  @override
  String get shiftNight => '遅番';

  @override
  String get shiftDay => '日勤';

  @override
  String get shiftOvernight => '夜勤';

  @override
  String get shiftRest => '公休';

  @override
  String get sectionLeave => '休暇';

  @override
  String get dialogTabOvertime => '残業登録';

  @override
  String get dialogTabWorkHours => '勤務登録';

  @override
  String get leavePaid => '有給休暇';

  @override
  String get leavePersonal => '私用欠勤';

  @override
  String get leaveSick => '病欠';

  @override
  String get leaveOther => 'その他休暇';

  @override
  String get leaveSpecial => '特別休暇';

  @override
  String get leaveCompensatory => '代休';

  @override
  String get labelLeaveManagement => '休暇・欠勤管理';

  @override
  String get labelCompensatoryLeaveBalance => '残高';

  @override
  String get labelCompensatoryLeaveConverted => '振替済';

  @override
  String get labelCompensatoryLeaveUsed => '使用済';

  @override
  String labelCompensatoryLeaveRemainingShort(Object hours) {
    return '残り $hours 時間';
  }

  @override
  String labelCompensatoryLeaveHoursValue(Object hours) {
    return '$hours 時間';
  }

  @override
  String get labelCompensatoryConvertRecords => '振替記録';

  @override
  String get labelCompensatoryUseRecords => '使用記録';

  @override
  String get emptyCompensatoryConvertRecords => '振替記録はまだありません';

  @override
  String get emptyCompensatoryUseRecords => '使用記録はまだありません';

  @override
  String get btnConvertOvertimeToCompensatory => '残業から振替';

  @override
  String get titleConvertOvertimeToCompensatory => '残業を代休に振替';

  @override
  String labelCompensatoryConvertMonth(Object year, Object month) {
    return '$year年$month月';
  }

  @override
  String get emptyConvertibleOvertime => '今月の残業記録がありません';

  @override
  String labelConvertibleOvertimeHours(Object hours) {
    return '振替可能 $hours 時間';
  }

  @override
  String get hintConvertCompensatoryHours => '時間（最小 0.5）';

  @override
  String get msgCompensatoryConvertMinHalfHour => '振替の最小単位は 0.5 時間です';

  @override
  String get msgCompensatoryUseMinOneHour => '代休の最小単位は 1 時間です';

  @override
  String get msgCompensatoryConvertExceed => '振替可能時間を超えています';

  @override
  String get msgConfirmDeleteCompensatoryConvert => 'この振替を削除しますか？残高が減ります。';

  @override
  String get msgConfirmDeductOvertimePayAfterConvert =>
      '残業代を再計算しますか？振替後の残り時間で計算します。残業時間は変わりません。';

  @override
  String labelCompensatoryConvertFromDate(Object date) {
    return '残業 $date から';
  }

  @override
  String get labelSpecialLeaveQuota => '年間付与日数';

  @override
  String get hintSpecialLeaveQuotaDays => '日数を入力（例：7 または 7.5）';

  @override
  String labelSpecialLeaveYear(Object year) {
    return '$year年';
  }

  @override
  String get labelSpecialLeaveUsed => '使用済み';

  @override
  String get labelSpecialLeaveRemaining => '残り';

  @override
  String labelSpecialLeaveRemainingShort(Object days) {
    return '残り $days 日';
  }

  @override
  String labelSpecialLeaveDaysValue(Object days) {
    return '$days 日';
  }

  @override
  String get labelSpecialLeaveRecords => '使用記録';

  @override
  String get emptySpecialLeaveRecords => '特別休暇の記録はまだありません';

  @override
  String get msgSpecialLeaveMinHalfDay => '特別休暇の最小単位は0.5日（4時間）です';

  @override
  String get actionEdit => '編集';

  @override
  String get actionDelete => '削除';

  @override
  String get msgNoDataToday => '本日の記録はありません。';

  @override
  String get symbolColon => '：';

  @override
  String hourlyWorkHoursWage(Object hours) {
    return '実働 $hours 時間、給与：';
  }

  @override
  String hourlyOvertimeHoursFee(Object hours) {
    return '残業 $hours 時間、残業代：';
  }

  @override
  String get msgConfirmSaveDeduction => '現在の控除設定を保存しますか？';

  @override
  String dialogDeleteContentDeductionItem(Object name) {
    return '控除項目「$name」を削除しますか？削除すると一覧に表示されなくなります。';
  }

  @override
  String dialogDeleteContentAllowanceItem(Object name) {
    return '手当「$name」を削除しますか？削除すると一覧に表示されなくなります。';
  }

  @override
  String get msgItemDeleted => '削除しました';

  @override
  String get allowanceTierModeTitle => '支給ルール';

  @override
  String get allowanceTierModeSingle => '条件1つ';

  @override
  String get allowanceTierModeLadder => '段階条件（高い方だけ支給）';

  @override
  String get allowanceTierModeHint => '例：2時間で50、3時間で100。当日3時間なら100のみ（合算なし）。';

  @override
  String get allowanceTierAdd => '段階を追加';

  @override
  String get allowanceTierHoursLabel => '最低';

  @override
  String get allowanceTierAmountLabel => '金額';

  @override
  String get allowanceMsgInputValidTier => '各段階の時間と金額を入力してください';

  @override
  String get allowanceMsgDuplicateTierHours => '各段階の時間条件は重複できません';

  @override
  String allowanceTierDetailTitle(Object name) {
    return '$nameの明細';
  }

  @override
  String get allowanceTierDetailEmpty => 'この期間に該当する日がありません';

  @override
  String allowanceTierDetailRow(Object hours, Object threshold) {
    return '$hours時間（$threshold時間以上）';
  }

  @override
  String get allowanceTierDetailTotal => '合計';

  @override
  String allowanceHourlyDetailSummary(Object rate, Object hours) {
    return '単価 $rate × 合計 $hours 時間';
  }

  @override
  String allowanceHourlyDetailNotMet(Object hours, Object threshold) {
    return '合計 $hours 時間（基準 $threshold 時間未満）';
  }

  @override
  String allowanceHourlyDetailDayHours(Object hours) {
    return '$hours 時間';
  }

  @override
  String get labelDeductionAmount => '控除金額';

  @override
  String get suffixYuan => '円';

  @override
  String get dialogTitleAddCustomItem => '項目のカスタム追加';

  @override
  String get hintEnterItemName => '項目名を入力してください';

  @override
  String get hintEnterAmount => '金額を入力してください';

  @override
  String get appBarTitleDeductionItems => '控除・差し引き項目';

  @override
  String labelAmountMoney(Object amount) {
    return '金額: ￥$amount';
  }

  @override
  String get btnAddCustomItem => 'カスタム項目を追加';

  @override
  String get monthJan => '1月';

  @override
  String get monthFeb => '2月';

  @override
  String get monthMar => '3月';

  @override
  String get monthApr => '4月';

  @override
  String get monthMay => '5月';

  @override
  String get monthJun => '6月';

  @override
  String get monthJul => '7月';

  @override
  String get monthAug => '8月';

  @override
  String get monthSep => '9月';

  @override
  String get monthOct => '10月';

  @override
  String get monthNov => '11月';

  @override
  String get monthDec => '12月';

  @override
  String get titleStandardHoursSetting => '所定・法定労働時間設定';

  @override
  String get actionSet => '設定';

  @override
  String get shortWeekdaySun => '日';

  @override
  String get shortWeekdayMon => '月';

  @override
  String get shortWeekdayTue => '火';

  @override
  String get shortWeekdayWed => '水';

  @override
  String get shortWeekdayThu => '木';

  @override
  String get shortWeekdayFri => '金';

  @override
  String get shortWeekdaySat => '土';

  @override
  String get titleSelectWorkSystem => '給与・勤怠モード設定';

  @override
  String get settingsWorkHourMode => '勤怠モード';

  @override
  String get settingsSalaryRelated => '勤務と給与';

  @override
  String get labelWage => '基本給';

  @override
  String get labelOvertimeWage => '残業代';

  @override
  String get labelTotalIncomeSimple => '総支給額';

  @override
  String get menuLanguage => '言語';

  @override
  String get menuCountry => '国・地域';

  @override
  String get areaTaiwan => '台湾';

  @override
  String get areaJapan => '日本';

  @override
  String get areaKorea => '韓国';

  @override
  String get areaHongkong => '香港';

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
  String get appBarTitleLanguage => '言語';

  @override
  String get appBarTitleCountry => '国・地域';

  @override
  String get appBarTitleExport => 'データ出力・エクスポート';

  @override
  String get labelExportRange => '出力範囲';

  @override
  String get labelStartDate => '開始日';

  @override
  String get labelEndDate => '終了日';

  @override
  String get viewRangePickerTitle => '表示期間を選択';

  @override
  String get viewRangeResetPayPeriod => '締め日サイクルに戻す';

  @override
  String get viewRangeCustomHint => '一時的な表示です。手当・手取りは締め日サイクルでご確認ください。';

  @override
  String hintMidCycleMonthlySalary(Object date, Object salary) {
    return 'この期間は $date から新しい基本給 $salary を使用します';
  }

  @override
  String get msgExportSuccess => '出力が完了しました';

  @override
  String get msgNoDataToExport => '出力対象のデータがありません';

  @override
  String get btnSaveToLocal => '端末に保存';

  @override
  String msgFileSaved(Object path) {
    return 'ファイルが保存されました: $path';
  }

  @override
  String get calendarTotalHours => '総実働時間';

  @override
  String get calendarOvertimeHours => '総残業時間';

  @override
  String get calendarOvertimeIncome => '残業代';

  @override
  String get calendarOvertimeDetail => '残業明細';

  @override
  String get calendarMonthHours => '総労働時間';

  @override
  String get calendarMonthIncome => '給与予測額';

  @override
  String get calendarPeriodHoursWeekly => '週次総労働時間';

  @override
  String get calendarPeriodHoursBiweekly => '隔週総労働時間';

  @override
  String get calendarPeriodHoursSemiMonthly => '半月総労働時間';

  @override
  String get calendarPeriodIncomeWeekly => '週次給与';

  @override
  String get calendarPeriodIncomeBiweekly => '隔週給与';

  @override
  String get calendarPeriodIncomeSemiMonthly => '半月給与';

  @override
  String get labelNetIncomeWeekly => '週次手取り額';

  @override
  String get labelNetIncomeBiweekly => '隔週手取り額';

  @override
  String get labelNetIncomeSemiMonthly => '半月手取り額';

  @override
  String get btnViewDetail => '詳細を見る';

  @override
  String get calendarShortRest => '休';

  @override
  String get labelLeaveShort => '公休';

  @override
  String get labelPartTime => 'アルバイト';

  @override
  String formatHoursMinutes(Object h, Object m) {
    return '${h}h ${m}m';
  }

  @override
  String formatHoursOnly(Object h) {
    return '${h}h';
  }

  @override
  String get formatZeroHours => '0時間0分';

  @override
  String get btnAddRecordShort => '手動追加';

  @override
  String get dialogSelectShift => 'シフト';

  @override
  String get labelIncome => '見込給与';

  @override
  String get labelIncomeDetail => '給与明細';

  @override
  String get btnReset => 'リセット';

  @override
  String get hintClickToSelect => '選択してください';

  @override
  String get allowanceSaveSuccess => '手当を保存しました';

  @override
  String allowanceTitleEdit(Object item) {
    return '$itemの編集';
  }

  @override
  String get allowancePayoutTypeAllowance => '支給タイプ';

  @override
  String get allowancePayoutTypeDeduction => '控除タイプ';

  @override
  String get allowanceMonthly => '月単位';

  @override
  String get allowanceDaily => '日単位';

  @override
  String get allowanceHourly => '時間単位';

  @override
  String get allowancePayoutHintMonthly => '毎月の定額支給。出勤日数の下限を条件にできます。';

  @override
  String get allowancePayoutHintDaily => '日額支給。地域の日区分と時間条件を付けられます。';

  @override
  String get allowancePayoutHintHourly => '単価×集計時間。時間の下限を条件にできます。';

  @override
  String get allowancePayoutHintDeductionMonthly => '毎月の控除。定額または割合で計算できます。';

  @override
  String get allowancePayoutHintDeductionDaily => '日額控除。日数は自動または手動です。';

  @override
  String get allowanceSuffixMonthly => '円/月';

  @override
  String get allowanceSuffixDaily => '円/日';

  @override
  String get allowanceSuffixHourly => '円/時間';

  @override
  String get allowanceHoursSource => '集計する時間';

  @override
  String get allowanceHoursOvertime => '残業時間';

  @override
  String get allowanceHoursLateNight => '深夜時間';

  @override
  String get allowanceHoursTotal => '労働時間';

  @override
  String get allowanceHoursCustom => 'カスタム';

  @override
  String get allowanceHoursTitle => '時間数';

  @override
  String get allowanceHintHours => '時間を入力';

  @override
  String get allowanceUnitHour => '時間';

  @override
  String get allowanceMsgInputValidHours => '有効な時間を入力してください';

  @override
  String get allowanceConditionTitle => '支給条件';

  @override
  String get allowanceConditionNone => '条件なし（常に支給）';

  @override
  String get allowanceConditionEnabled => '条件を満たしたときのみ支給';

  @override
  String get allowanceConditionMonthlyEnabled => '出勤日数が足りるときのみ支給';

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
  String get allowanceConditionDailyEnabled => '条件を満たした日だけ日額を支給';

  @override
  String get allowanceConditionHourlyEnabled => '時間の下限を満たすときのみ支給';

  @override
  String get allowanceConditionHoursSource => '集計する時間';

  @override
  String get allowanceConditionThreshold => '1日あたり少なくとも';

  @override
  String get allowanceConditionDailyThreshold => '1日あたりの条件';

  @override
  String get allowanceConditionMinDays => '出勤';

  @override
  String get allowanceConditionMinDaysHint =>
      '出勤記録がある日を1日とします（休暇除く）。足りない月はこの支給は0です。';

  @override
  String get allowanceConditionDayType => '適用日区分';

  @override
  String get allowanceConditionDayTypeHint => '平日だけなら「平日」を選んでください。';

  @override
  String get allowanceConditionDayTypeAll => 'すべての区分';

  @override
  String get allowanceMsgInputValidThreshold => '有効な時間条件を入力してください';

  @override
  String get allowanceMsgInputValidMinDays => '有効な日数を入力してください';

  @override
  String allowanceAutoDays(Object item) {
    return '出勤日数を自動取得する（対象：$item）';
  }

  @override
  String get allowanceHintAmount => '金額を入力してください';

  @override
  String allowanceDaysTitle(Object item) {
    return '$item日数';
  }

  @override
  String get allowanceHintDays => '日数を入力してください';

  @override
  String get allowanceUnitDay => '日';

  @override
  String get allowanceCalcMode => '計算方法';

  @override
  String get allowanceCalcFixed => '固定額';

  @override
  String get allowanceCalcPercent => '割合';

  @override
  String get allowancePercentLabel => '控除割合';

  @override
  String get allowanceHintPercent => '割合を入力';

  @override
  String get allowanceSuffixPercent => '%';

  @override
  String get allowancePercentBase => '計算基準';

  @override
  String get allowanceBaseBasicSalary => '基本給';

  @override
  String get allowanceBasePayable => '支給総額';

  @override
  String get allowanceBaseCustom => 'カスタム';

  @override
  String get allowanceMsgInputValidPercent => '有効な割合を入力してください';

  @override
  String get shiftManagementTitle => 'シフト管理';

  @override
  String get shiftAddTitle => 'シフトを追加';

  @override
  String get shiftAddHint => '例：早番、遅番、夜勤';

  @override
  String get shiftMaxShifts => '選択できるシフトは最大6個までです';

  @override
  String get shiftNameEmpty => 'シフト名を入力してください';

  @override
  String get shiftNameExists => 'このシフト名は既に登録されています';

  @override
  String get shiftDefaultTimeTitle => 'デフォルト出退勤時刻';

  @override
  String get shiftDefaultTimeHint => 'シフト選択時に自動入力し、勤務時間を計算します（任意）';

  @override
  String get shiftClearDefaultTime => '時刻をクリア';

  @override
  String get shiftSetDefaultTime => 'タップして出退勤時刻を設定';

  @override
  String get overtimeTypeShort => '残業';

  @override
  String get attendanceTitle => '打刻・勤怠ルール設定';

  @override
  String get attendanceAutoCalc => '退勤時の労働時間自動計算';

  @override
  String get attendanceRest4to8 => '実働4時間〜8時間未満';

  @override
  String get attendanceRestOver8 => '実働8時間超え';

  @override
  String get attendanceRestNoDeduct => '自動控除なし';

  @override
  String get attendanceRestDeduct30 => '30分控除';

  @override
  String get attendanceRestDeduct1h => '1時間控除';

  @override
  String get breakDeductionTitle => '休憩ルール';

  @override
  String get breakDeductionCustomRules => 'カスタム休憩ルール';

  @override
  String get breakDeductionWorkFull => '勤務';

  @override
  String get breakDeductionDeduct => '控除';

  @override
  String get breakDeductionAddRule => 'ルールを追加';

  @override
  String get breakDeductionHint =>
      '出退勤時刻から総労働時間を算出する際、各「勤務 X 時間」しきい値に達すると対応する分を控除します（最も高い該当ルールを適用）。会社の制度に合わせて調整できます。';

  @override
  String get breakDeductionEditRule => '休憩ルールを編集';

  @override
  String get breakDeductionInvalidRule => '有効な時間（>0）と分（≥0）を入力してください。';

  @override
  String get workScheduleTitle => '勤務時間とリマインダー';

  @override
  String get workScheduleFixedTimesSection => '出退勤時刻';

  @override
  String get workScheduleFixedTimesHint =>
      'いつもの出勤・退勤時刻を設定します。打刻リマインダーと勤務時間の計算に使います。';

  @override
  String get workScheduleReminderSection => '打刻リマインダー';

  @override
  String get workScheduleReminderHint =>
      '出退勤の時刻に通知します。「シフト別打刻リマインダー」とは独立し、同時にオンにできます。';

  @override
  String get workScheduleNotSet => '未設定';

  @override
  String get workScheduleOvertimeSection => '残業計算';

  @override
  String get workScheduleSummaryReminderOn => 'リマインダーON';

  @override
  String get workScheduleSummaryReminderOff => 'リマインダーOFF';

  @override
  String get workScheduleOvertimeByEndTime => '退勤時刻から残業を自動計算';

  @override
  String get workScheduleOvertimeByEndTimeHint =>
      'オンにすると、実際の退勤が上で設定した退勤時刻を超えた分を自動で残業として計算します。';

  @override
  String get attendanceWorkScheduleEntry => '固定の出退勤時刻とリマインダー';

  @override
  String get workScheduleNormalEndTime => '通常退勤時刻';

  @override
  String get workScheduleNormalEndTimeHint => '残業の起算点（例：17:00）';

  @override
  String get workScheduleClockInOptional => '任意。記録の事前入力に使用';

  @override
  String get workScheduleDailyTimesHint =>
      '実際の出退勤時刻は記録ダイアログまたは打刻で入力してください。このページでは設定しません。';

  @override
  String get workScheduleSummaryOff => '総労働時間で計算';

  @override
  String workScheduleSummaryOn(String time) {
    return '$time 以降を残業';
  }

  @override
  String get attendanceClockInReminder => '出勤打刻リマインダー';

  @override
  String get attendanceClockOutReminder => '退勤打刻リマインダー';

  @override
  String get attendanceFixedReminderSection => '固定出退勤の打刻リマインダー';

  @override
  String get attendanceFixedReminderHint =>
      '毎日同じ出退勤時間向け。「シフト別打刻リマインダー」とは独立し、同時にオンにできます。';

  @override
  String get attendanceShiftReminderSection => 'シフト別打刻リマインダー';

  @override
  String get attendanceShiftReminderHint => '交代勤務向け。シフトごとに曜日と時刻を個別設定できます。';

  @override
  String get attendanceHoursCalcSection => '勤務時間の計算';

  @override
  String get attendanceShortcutSection => 'ホーム画面ショートカット';

  @override
  String get attendanceShortcutHint =>
      '追加するとワンタップで出勤・退勤できます。表示名は状態に応じて自動更新されます。';

  @override
  String get attendanceShortcutIosHint =>
      'iPhone では2つの方法があります：アプリアイコンの長押し、または「ショートカット」で本アプリの「出退勤打刻」をホーム画面に追加。';

  @override
  String get attendanceShortcutIosSectionHint =>
      'iPhone では2つの方法があります。どちらか一方、または両方を使えます。';

  @override
  String get attendanceShortcutIosSectionHintLongPressOnly =>
      'この iOS バージョンでは、アプリアイコンの長押し打刻のみ利用できます。';

  @override
  String get attendanceShortcutIosLongPressTitle => 'アプリアイコンを長押し';

  @override
  String get attendanceShortcutIosMethod1Title => '方法1：アプリアイコンを長押し';

  @override
  String attendanceShortcutIosMethod1Body(String appName) {
    return '有効化後、ホーム画面の $appName を長押しし、「出勤打刻／退勤打刻」をタップします。';
  }

  @override
  String get attendanceShortcutIosMethod2Title => '方法2：「ショートカット」→ ホーム画面に追加';

  @override
  String attendanceShortcutIosMethod2Body(String appName) {
    return '「ショートカット」アプリに $appName の「出退勤打刻」が自動表示されます。長押し →「ホーム画面に追加」で、タップ出勤／退勤できます。';
  }

  @override
  String get attendanceShortcutIosEnableQuickAction => '長押し打刻を有効にする';

  @override
  String get attendanceShortcutIosCreateHome => '「ショートカット」を開いて追加';

  @override
  String get attendanceShortcutIosGuideTitle => 'ホーム画面に追加（タップ打刻）';

  @override
  String get attendanceShortcutIosGuideSteps =>
      '1.「ショートカット」で本アプリの「出退勤打刻」を見つける（打刻用アイコンが表示されます）\n2. 長押し →「ホーム画面に追加」\n3. 名前が「出退勤打刻」であることを確認して追加\n\nホーム画面がアプリアイコンのままの場合：下で打刻アイコンを写真に保存し、追加時にアイコンをタップしてその写真を選んでください。';

  @override
  String get attendanceShortcutIosCopyLink => '打刻リンクをコピー';

  @override
  String get attendanceShortcutIosOpenShortcuts => '「ショートカット」を開く';

  @override
  String get attendanceShortcutIosOpenShortcutsFailed =>
      '「ショートカット」を開けませんでした。手動で開いてください。';

  @override
  String get attendanceShortcutIosShareIcon => '打刻アイコンを保存';

  @override
  String get attendanceShortcutIosIconShared => '共有シートから写真に保存してください';

  @override
  String get attendanceShortcutIosIconShareFailed => '打刻アイコンを保存できませんでした';

  @override
  String get attendanceShortcutIosLinkCopied => '打刻リンクをコピーしました';

  @override
  String get attendanceShortcutIosQuickActionEnabled =>
      '長押し打刻を有効にしました。ホーム画面のアプリアイコンを長押しして使ってください。';

  @override
  String get attendanceShortcutIosQuickActionOn => '長押し打刻：オン';

  @override
  String get attendanceShortcutIosQuickActionOff => '長押し打刻：オフ';

  @override
  String get attendanceShortcutCreate => 'ショートカットを追加';

  @override
  String get attendanceShortcutUpdateLabel => '表示名を更新';

  @override
  String get attendanceShortcutPinned => 'ショートカットを追加済み';

  @override
  String get attendanceShortcutNotPinned => 'まだ追加されていません';

  @override
  String get attendanceShortcutNotSupported => 'この端末では非対応です';

  @override
  String get attendanceShortcutPinRequested => 'システムダイアログで追加を確認してください';

  @override
  String get attendanceShortcutPinFailed => 'ショートカットを追加できませんでした';

  @override
  String get attendanceShortcutCreated => 'ショートカットを追加しました';

  @override
  String attendanceShortcutCurrentAction(String action) {
    return '表示：$action';
  }

  @override
  String get attendanceShortcutLabelUpdated => '表示名を更新しました';

  @override
  String get shortcutLabelClockToggle => '出退勤打刻';

  @override
  String get shortcutLabelClockIn => '出勤打刻';

  @override
  String get shortcutLabelClockOut => '退勤打刻';

  @override
  String get shortcutLongLabelClockIn => 'タップして出勤打刻';

  @override
  String get shortcutLongLabelClockOut => 'タップして退勤打刻';

  @override
  String get shortcutLabelDoneToday => '本日完了';

  @override
  String get shortcutLongLabelDoneToday => '本日の出退勤は完了';

  @override
  String get msgShortcutAlreadyDoneToday => '本日の出勤・退勤は完了しています';

  @override
  String get shiftReminderSettingsTitle => 'シフト別打刻リマインダー設定';

  @override
  String get shiftReminderSettingsEntry => 'シフト別に打刻リマインダーを設定';

  @override
  String get shiftReminderSettingsHint =>
      '「固定出退勤の打刻リマインダー」とは独立。有効にしたシフトごとに、選択した曜日の平日で14日分の打刻リマインダーを個別に予約します。同じ日に複数シフトがある場合はそれぞれ通知します。';

  @override
  String get shiftReminderEnabled => 'リマインダーを有効にする';

  @override
  String get shiftReminderWeekdays => '曜日';

  @override
  String get shiftReminderSummaryOff => '未設定';

  @override
  String get shiftReminderSummaryNoWeekdays => '曜日を選択';

  @override
  String get shiftReminderWeekdaySep => '・';

  @override
  String get shiftReminderRestHint => '休みシフトは設定不要';

  @override
  String get attendanceWorkHoursReminder => '記録リマインダー';

  @override
  String get settingsAttendanceClockReminder => '出退勤打刻リマインダー';

  @override
  String get attendanceWorkHoursReminderTime => 'リマインダー時刻';

  @override
  String get dialogSelectWorkHoursReminderTime => 'リマインダー時刻を選択';

  @override
  String get settingsCoinSound => '記録サウンド';

  @override
  String get settingsWeekStart => '週の始まり';

  @override
  String get settingsWeekStartSunday => '日曜日';

  @override
  String get settingsWeekStartMonday => '月曜日';

  @override
  String get dialogSettingsTitle => '入力項目の表示設定';

  @override
  String get dialogSettingsHint =>
      'ホーム画面の「勤務記録」入力項目の表示／非表示を切り替えます。給与計算には影響しません。';

  @override
  String get dialogSubtitleWorkDayType => '「平日／所定休日／法定休日」の選択項目を表示';

  @override
  String get labelStartEndTime => '始業・終業時刻';

  @override
  String get dialogSubtitleStartEndTime => '「始業・終業時刻」の入力欄を表示';

  @override
  String get dialogSubtitleJobName => '「勤務先・仕事名」の選択項目を表示';

  @override
  String get dialogSubtitleShift => '「シフト」の選択項目を表示（早番・遅番など）';

  @override
  String get dialogSubtitleDurationOvertime => '「残業時間」の入力欄を表示';

  @override
  String get dialogSubtitleDurationWork => '「実働時間」の入力欄を表示';

  @override
  String get dialogSubtitleOvertimeWage => '残業代の試算結果を表示';

  @override
  String get dialogSubtitleRemark => '「メモ」欄を表示';

  @override
  String get dialogSubtitleRequiredHours => '所定労働時間（標準8時間）を設定。超過分を残業として計算';

  @override
  String get labelCompanyName => '会社名・勤務先';

  @override
  String get hintCompanyName => '会社名または勤務先名を入力';

  @override
  String get msgSelectLeaveType => '休暇・欠勤の種類を選択してください';

  @override
  String get msgInputValidLeaveDuration => '正しい休暇時間を入力してください';

  @override
  String get msgInputValidOvertimeWage => '正確な残業手当の金額を入力してください';

  @override
  String get msgInputWorkDuration => '就業時間(実働)を入力してください';

  @override
  String get labelLeaveType => '休暇・欠勤の種類';

  @override
  String get labelLeaveDuration => '日数・時間';

  @override
  String get labelLeaveDeductionAmount => '欠勤控除額';

  @override
  String get labelCalculationRule => '計算ルール';

  @override
  String get labelFormula => '計算式';

  @override
  String get labelResult => '計算結果';

  @override
  String get labelCustomAmount => 'カスタム金額';

  @override
  String get msgInputValidAmount => '正しい金額を入力してください';

  @override
  String get labelLeaveDeductionSettings => '休暇・欠勤控除の設定';

  @override
  String labelLeaveTypeDeductionSettings(Object type) {
    return '$type控除の設定';
  }

  @override
  String labelLeaveTypeDeductionMode(Object type) {
    return '$type控除モード';
  }

  @override
  String labelLeaveTypeDeductionRecords(Object type) {
    return '$type控除履歴';
  }

  @override
  String get labelFormulaColon => '計算公式：';

  @override
  String get labelDeductionAmountColon => '控除金額：';

  @override
  String get suffixPerHour => '/時間';

  @override
  String labelLeaveTypeDeductionAmount(Object type) {
    return '$type 控除合計額';
  }

  @override
  String formulaLeaveDeduction(Object amount, Object hours, Object total) {
    return '$amount/h × $hours 時間 = $total';
  }

  @override
  String formulaLeaveDeductionPercent(
    Object mult,
    Object salary,
    Object hours,
    Object total,
  ) {
    return '$mult% × $salary × $hours 時間 = $total';
  }

  @override
  String get labelWorkDuration => '実働時間';

  @override
  String get labelRequiredHours => '所定労働時間';

  @override
  String get hintRequiredHoursSubtitle => '※休憩時間を除いた「実働時間」を入力してください（通常は 8.0）';

  @override
  String get labelOvertimeFee => '残業手当';

  @override
  String get hintInputAmount => '金額を入力してください';

  @override
  String msgAutoCalcFailed(Object error) {
    return '自動計算に失敗しました ($error)';
  }

  @override
  String msgComprehensiveHours(Object hours) {
    return '実働時間 $hours';
  }

  @override
  String get suffixHours => '時間';

  @override
  String formatDateMW(Object month, Object weekday) {
    return '$month $weekday';
  }

  @override
  String formatDateMDW(Object month, Object day, Object weekday) {
    return '$month月$day日($weekday)';
  }

  @override
  String get workSystemFullTitle0 => '残業管理 ｜ 残業のみ記録';

  @override
  String get workSystemFullTitle1 => '時給・日給 ｜ アルバイト・パート向け';

  @override
  String get workSystemFullTitle2 => '勤務記録 ｜ 出退勤記録';

  @override
  String get workSystemDescription0Tw =>
      '普段の記録は不要で、残業時間のみ入力。1.34/1.67倍の割増賃金を自動計算。';

  @override
  String get workSystemDescription1Tw => '時給または日給に対応。稼働時間を記録し、給与と残業代を自動計算。';

  @override
  String get workSystemDescription2Tw => '総労働時間または出退勤を記録。国定祝日を判定し、残業代を自動計算。';

  @override
  String get workSystemDescription3Tw => '月間の規定労働時間を超えた分を、月末にまとめて残業代として精算。';

  @override
  String get workSystemDescription0Jp => '残業時間だけを直接入力。毎日の打刻なしで残業代を計算。';

  @override
  String get workSystemDescription1Jp => '時給または日給に対応。働いた時間を入力し、深夜手当や残業代を自動計算。';

  @override
  String get workSystemDescription2Jp =>
      '毎日の勤務時間を記録。1日8hや週40hを超えた残業代を日ごとに自動で集計。';

  @override
  String get workSystemDescription3Jp =>
      '毎日の残業は計算せず、月末に月法定上限（171.4h等）を超えた分だけを集計。';

  @override
  String get workSystemDescription0Ko => '残業時間のみ入力。1.5倍の延長・休日割増賃金を自動計算。';

  @override
  String get workSystemDescription1Ko => '時給または日給に対応。労働時間を入力し、夜間割増と残業代を自動計算。';

  @override
  String get workSystemDescription2Ko => '毎日の労働時間を記録。1日8時間超の残業代と夜間割増を自動集計。';

  @override
  String get workSystemDescription3Ko =>
      '毎日の残業は計算せず、月末に月の所定労働時間を超えた分だけを集計して割増賃金を計算。';

  @override
  String get workSystemDescription0Th => '残業時間のみ記録。タイ労働法に基づく割増率を自動計算。';

  @override
  String get workSystemDescription1Th => '時給または日給に対応。稼働時間を記録し、給与と残業代を計算。';

  @override
  String get workSystemDescription2Th => '全労働時間を記録。通常勤務日／週休／祝日に分けて残業を計算。';

  @override
  String workSystemDescription0Contract(Object area) {
    return '$area記加班：残業時間のみ入力。契約倍率で残業代を自動計算。';
  }

  @override
  String workSystemDescription1Contract(Object area) {
    return '$area時給・日給：稼働時間を記録し、契約倍率で給与と残業代を自動計算。';
  }

  @override
  String workSystemDescription2Contract(Object area) {
    return '$area総労働時間：出退勤を記録し、日タイプ別に契約倍率で残業代を計算。';
  }

  @override
  String get contractRateSectionTitle => '残業倍率';

  @override
  String contractRateSectionHint(Object area) {
    return '契約に基づき残業倍率を設定（0可）。$areaに法定残業公式はありません。';
  }

  @override
  String get contractRateMultiplierUnit => '倍';

  @override
  String get contractRateInputHint => '例：1.5';

  @override
  String get contractRateWeekday => '平日残業倍率';

  @override
  String get contractRateRestDay => '休日残業倍率';

  @override
  String get contractRateHoliday => '祝日残業倍率';

  @override
  String get contractNightPremiumEnable => '深夜割増';

  @override
  String get contractRateNight => '深夜割増倍率';

  @override
  String get contractNightWindowTitle => '深夜時間帯';

  @override
  String get contractNightWindowHint =>
      'この時間帯の労働には、通常賃金に加えて深夜割増を加算します。開始が終了より後の場合は日をまたぎます（例：22:00〜05:00）。';

  @override
  String get contractNightStart => '開始時刻';

  @override
  String get contractNightEnd => '終了時刻';

  @override
  String get contractLateNightFieldLabel => '深夜労働時間';

  @override
  String get contractDayTypeWeekday => '平日';

  @override
  String get contractDayTypeRestDay => '休日';

  @override
  String get contractDayTypeHoliday => '祝日';

  @override
  String get contractOvertimeLabelWeekday => '平日残業';

  @override
  String get contractOvertimeLabelRestDay => '休日残業';

  @override
  String get contractOvertimeLabelHoliday => '祝日残業';

  @override
  String get contractOvertimeLabelNight => '深夜割増';

  @override
  String get contractHourlyRuleWeekday => '平日：所定内は通常賃金；超過分 × 時給 × 平日倍率';

  @override
  String get contractHourlyRuleRestDay => '休日：全時間 × 時給 × 休日倍率';

  @override
  String get contractHourlyRuleHoliday => '祝日：全時間 × 時給 × 祝日倍率';

  @override
  String get contractMonthlyRuleWeekday => '平日：所定内は月給に含む；超過分 × 時給 × 平日倍率';

  @override
  String get contractMonthlyRuleRestDay => '休日：全時間 × 時給 × 休日倍率';

  @override
  String get contractMonthlyRuleHoliday => '祝日：全時間 × 時給 × 祝日倍率';

  @override
  String get contractNightRule =>
      '深夜割増＝深夜時間 × 時給 × 倍率。追加分のみで、通常賃金は含みません。例：0.5＝1時間あたり +0.5倍。';

  @override
  String get contractRateNightHint => '例：0.5（+0.5倍）';

  @override
  String contractHourlyAutoCalcHint(
    Object monthly,
    Object divisor,
    Object hourly,
  ) {
    return '月給 $monthly ÷ $divisor = 時給 $hourly';
  }

  @override
  String get workSystemFullTitle3 => '月次精算 ｜ フレックス向け';

  @override
  String get labelMonthlyStandardHours => '月間所定労働時間';

  @override
  String get hintMonthlyStandardHours => '当月の累計労働時間がこの値を超えた分を残業（時間外労働）として計算';

  @override
  String hintMonthlyStandardHoursAuto(int workDays) {
    return 'デフォルト：$workDays 営業日 × 8 時間（土日・祝日を除く）';
  }

  @override
  String get hintMonthlyStandardHoursGrid =>
      '月をタップして、その月の所定労働時間を設定できます。未設定の月は営業日（土日・祝日を除く）× 8 時間で自動計算されます。';

  @override
  String get onboardingSelectTitle => '給与形態を選択してください';

  @override
  String get onboardingSkipSetup => '後で設定する';

  @override
  String get onboardingOptionTitle0 => '月給制（固定勤務）';

  @override
  String get onboardingOptionDesc0 => '土日休みなど、毎日決まった時間で働く方';

  @override
  String get onboardingOptionTitle1 => '月給制（シフト・変形勤務）';

  @override
  String get onboardingOptionDesc1 => '日によって勤務時間が変わる方';

  @override
  String get onboardingOptionTitle2 => '時給・日給';

  @override
  String get onboardingOptionDesc2 => '時給または日給で働く方。日々の収入を把握したい';

  @override
  String get onboardingOptionTitle3 => 'フレックスタイム制';

  @override
  String get onboardingOptionDesc3 => '毎日の残業ではなく、月ごとの総労働時間で管理する方';

  @override
  String get onboarding2Title => '主にどの項目を記録したいですか？';

  @override
  String get onboarding2OptionTitle0 => '残業時間だけ記録';

  @override
  String get onboarding2OptionDesc0 => '打刻不要。残業代を自動計算';

  @override
  String get onboarding2OptionTitle1 => '出退勤を記録';

  @override
  String get onboarding2OptionDesc1 => '出退勤を入力。勤務時間と残業を自動計算';

  @override
  String get onboarding2OptionTitle2 => '勤務時間を記録';

  @override
  String get onboarding2OptionDesc2 => '時刻入力不要。1日の総時間をシンプルに入力';

  @override
  String get labelFormulaShort => 'ロジック：';

  @override
  String get labelDescriptionShort => '説明：';

  @override
  String get msgSaveSuccessShort => '保存完了';

  @override
  String get labelFixedAmount => '固定金額控除';

  @override
  String get labelPercentOfHourly => '時給ベースの割合控除';

  @override
  String get labelSelectDeductionMode => '控除計算方法の選択';

  @override
  String get hintDeductionFormula => '説明：控除割合(%) × 基準時給 ＝ 1時間あたりの控除額';

  @override
  String get hintDeductionPerHour =>
      'ヒント：ここに表示されているのは1時間あたりの控除額です。実際の控除額は、入力された休暇時間に基づいて自動算出されます。';

  @override
  String get labelCustomLeaveTypes => 'カスタム休暇';

  @override
  String get btnAddCustomLeaveType => '休暇を追加';

  @override
  String get dialogAddCustomLeaveTypeTitle => '休暇を追加';

  @override
  String get labelLeaveTypeName => '休暇名';

  @override
  String get labelCustomLeavePaid => '有給（控除なし）';

  @override
  String get labelPaidLeaveShort => '有給';

  @override
  String get labelUnpaidLeaveShort => '無給';

  @override
  String get hintCustomLeaveTypesEmpty => '会社独自の休暇（結婚・忌引・生理休暇など）を追加できます。';

  @override
  String dialogDeleteCustomLeaveType(String name) {
    return '休暇「$name」を削除しますか？既存の記録は残りますが、以降は選択できません。';
  }

  @override
  String get msgCustomLeaveTypeAdded => '休暇を追加しました';

  @override
  String get msgCustomLeaveTypeDeleted => '休暇を削除しました';

  @override
  String get msgCustomLeaveTypeNameEmpty => '休暇名を入力してください';

  @override
  String get msgCustomLeaveTypeDuplicate => '同じ名前の休暇が既にあります';

  @override
  String get labelDate => '日付';

  @override
  String get autoPrefillLastRecordToast => '前回の勤務記録の内容を自動反映しました（設定でオフにできます）';

  @override
  String get btnAutofillLastRecord => 'コピー';

  @override
  String get copyLastRecordSuccessToast => '前回の勤務記録を反映しました';

  @override
  String get copyLastRecordNotFoundToast => 'コピー可能な過去の記録がありません';

  @override
  String get btnClearPrefill => 'クリア';

  @override
  String get dialogAutoPrefillLastRecord => '前回記録を自動入力';

  @override
  String get dialogSubtitleAutoPrefillLastRecord =>
      '新規入力時に、直近14日以内の記録内容を自動で引き継ぎます';

  @override
  String dialogSubtitleOvertimeByEndTime(String time) {
    return '退勤時刻 $time。この時刻を超えた分が残業になります';
  }

  @override
  String get labelExportFields => '出力項目の選択';

  @override
  String exportSelectedFieldCount(Object count) {
    return '$count 個の項目を選択中';
  }

  @override
  String displayMonthlySalary(Object symbol, Object value) {
    return '月給：$symbol$value';
  }

  @override
  String get hintCustomHours => 'カスタム時間';

  @override
  String get errorRequiredHoursPositive => '正の数値を入力してください';

  @override
  String get labelNoWorkRecords => '勤務データなし';

  @override
  String displayOvertimeFee(Object amount) {
    return '残業手当：$amount';
  }

  @override
  String displayHourlySalary(Object symbol, Object value) {
    return '時給：$symbol$value/h';
  }

  @override
  String get labelStandardHours => '所定労働時間';

  @override
  String get labelActualHours => '実働時間';

  @override
  String get labelMonthlyQuotaExcess => '所定超過';

  @override
  String get hintThresholdQuotaExcess => '実労働時間から所定労働時間を引いた値です。';

  @override
  String get labelThresholdPremiumBreakdown => '割増賃金内訳';

  @override
  String get hintThresholdPremiumNote =>
      '法定休日・深夜等は上記の所定超過とは別に計算され、同一時間の二重計算はありません。';

  @override
  String get labelNoThresholdPremiumData => 'この期間に割増賃金内訳はありません';

  @override
  String get labelSalaryBreakdownTitle => '月給の内訳';

  @override
  String get hintSalaryBreakdown => '給与明細・雇用契約書の記載に合わせて入力してください';

  @override
  String get hintHourlySalaryUsage => '残業代の計算に使用します。手動で変更できます。';

  @override
  String get labelColumnItem => '項目名';

  @override
  String get labelColumnHours => '時間数';

  @override
  String get labelColumnAmount => '金額';

  @override
  String get dialogRatingTitle => 'EasySalaryを気に入っていますか？';

  @override
  String get dialogRatingMessage => 'ご意見は改善の参考になります。';

  @override
  String get btnRatingLater => '後で';

  @override
  String get btnRatingRate => '👍 気に入った';

  @override
  String get btnRatingFeedback => '💬 フィードバック';

  @override
  String get weeklyHolidayAllowanceName => '週休手当';

  @override
  String weeklyHolidayAllowanceDetailTitle(Object name, Object jobName) {
    return '$name ($jobName)';
  }

  @override
  String get labelCalculationMethod => '計算方法';

  @override
  String get labelWeeklyBreakdown => '週別内訳';

  @override
  String get labelWeekPeriod => '週';

  @override
  String get labelAttendanceDays => '出勤日数';

  @override
  String get labelEligibleWeekCount => '対象週';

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
    return '$name = (週 $hours時間 ÷ $days日) × $hourlyWage\n= $dailyHours時間 × $hourlyWage = $weeklyAmount';
  }

  @override
  String weeklyHolidayAllowanceAttendanceDays(Object actual, Object required) {
    return '$actual/$required日';
  }

  @override
  String get weeklyHolidayAllowanceWorkDaysLabel => '週所定労働日数';

  @override
  String get weeklyHolidayAllowanceHoursLabel => '週所定労働時間';

  @override
  String get suffixWorkDayUnit => '日';

  @override
  String get workSystemDescription0Id => '残業時間のみ記録。インドネシアPP 35/2021の段階割増で計算。';

  @override
  String get workSystemDescription1Id => '時給または日給に対応。平日1.5/2.0、休祝日2/3/4の段階で計算。';

  @override
  String get workSystemDescription2Id => '全勤務を記録。日区分と所定労働時間で段階残業を計算。';

  @override
  String get workSystemDescription0Sg => '残業のみ記録。シンガポールMOMの休日日給段階と1.5倍残業。';

  @override
  String get workSystemDescription1Sg =>
      '時給または日給に対応。平日は所定超1.5倍、休日は日給段階、祝日は実働×時給＋追加1日分＋超過分の残業。';

  @override
  String get workSystemDescription2Sg => '全勤務を記録。平日・休日・祝日と所定時間で割増を計算。';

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
  String get aiAssistantTitle => 'AIアシスタント';

  @override
  String get aiAssistantGreetingOt =>
      'こんにちは。EasySalaryアシスタントです。\n例：「今日残業2時間」「今月の残業は？」「休日出勤の計算は？」';

  @override
  String get aiAssistantGreetingFull =>
      'こんにちは。EasySalaryアシスタントです。\n例：「今日11時間働いた」「今月の残業は？」「休日出勤の計算は？」';

  @override
  String get aiAssistantGreetingHourly =>
      'こんにちは。EasySalaryアシスタントです。\n例：「今日6時間働いた」「今月の収入は？」「休日出勤の計算は？」';

  @override
  String get aiModeText => '文字';

  @override
  String get aiModeVoice => '音声';

  @override
  String get aiInputHintOt => '残業記録・今月確認・ルール質問…';

  @override
  String get aiInputHintFull => '勤務記録・残業確認・ルール質問…';

  @override
  String get aiInputHintHourly => '勤務記録・収入確認・ルール質問…';

  @override
  String get aiVoiceTapToSpeak => '長押しで話す';

  @override
  String get aiVoiceStop => '離すと送信';

  @override
  String get aiVoiceTranscribing => '認識中…';

  @override
  String get aiVoiceSending => '送信中…';

  @override
  String aiRequestFailed(Object error) {
    return 'リクエスト失敗：$error';
  }

  @override
  String get aiEmptyReply => '返信を生成できませんでした。言い方を変えてもう一度お試しください。';

  @override
  String get aiProcessedOk => '完了しました。';

  @override
  String get aiSpeechUnavailable => '音声入力にはマイクの許可が必要です。設定で許可するか、文字入力をご利用ください。';

  @override
  String get aiVoiceEmpty => '聞き取れませんでした。もう一度話すか、文字で入力してください。';

  @override
  String aiInputTooLong(int max) {
    return '長すぎます（最大 $max 文字）。';
  }

  @override
  String get aiErrorAppCheck =>
      'App Checkの検証に失敗しました。Firebase Consoleでこの端末のdebug tokenを登録してください。';

  @override
  String get aiErrorTimeout => 'AIの応答がタイムアウトしました。ネットワークを確認して再試行してください。';

  @override
  String get aiErrorRateLimit => 'App Checkの試行が多すぎます。5〜10分待ってから再試行してください。';

  @override
  String get aiErrorFirebaseTimeout =>
      'Firebaseの初期化がタイムアウトしました。ネットワークとApp Checkを確認してください。';

  @override
  String aiErrorDailyLimit(int limit) {
    return '本日のAI利用上限（$limit回）に達しました。明日またお試しいただくか、手動入力をご利用ください。';
  }

  @override
  String get aiChatHistory => 'チャット履歴';

  @override
  String get aiChatNew => '新しいチャット';

  @override
  String get aiChatEmpty => 'まだ会話がありません。\n「新しいチャット」で開始できます。';

  @override
  String get aiChatUntitled => '無題のチャット';

  @override
  String get aiChatDeleteTitle => 'チャットを削除しますか？';

  @override
  String get aiChatDeleteContent => 'この会話はこの端末から削除されます。';

  @override
  String aiChatMessageCount(int count) {
    return '$count 件のメッセージ';
  }

  @override
  String get schedulePageTitle => 'シフト';

  @override
  String get scheduleManagementTitle => 'シフト表管理';

  @override
  String get workPatternFixed => '固定勤務';

  @override
  String get workPatternRoster => 'シフト';

  @override
  String get scheduleShiftTypes => '勤務区分';

  @override
  String get scheduleNoRule => 'まだシフトがありません。何日で一周するか、曜日で決められます。';

  @override
  String get scheduleSetCycle => '何日で一周';

  @override
  String get scheduleSetWeekdays => '曜日で';

  @override
  String scheduleCycleSummary(int work, int rest) {
    return '$work勤$rest休';
  }

  @override
  String get scheduleWeekdaySummary => '毎週固定';

  @override
  String schedulePlannedHoursValue(String hours) {
    return '出勤日 $hours 時間';
  }

  @override
  String get scheduleStartDate => '開始日';

  @override
  String get scheduleWorkDays => '出勤日数';

  @override
  String get scheduleRestDays => '休日数';

  @override
  String get schedulePlannedHours => '所定労働時間';

  @override
  String get scheduleRestMark => '休';

  @override
  String get scheduleHolidayMark => '祝';

  @override
  String get scheduleHolidayNote => '祝日。この日のシフトはそのまま';

  @override
  String get scheduleSkipHolidays => '祝日は周期に数えない';

  @override
  String get scheduleSkipHolidaysHint => 'この日は休み。以降のシフトは繰り下がる';

  @override
  String get scheduleHolidaySkipNote => '祝日。この日は休み、以降のシフトは繰り下がる';

  @override
  String get scheduleEditDay => 'この日を変更';

  @override
  String get scheduleFollowRule => 'ルールに戻す';

  @override
  String get scheduleMarkRest => 'この日は休み';

  @override
  String get scheduleClearDay => 'この日を解除';

  @override
  String get scheduleThisDayEmpty => 'シフトなし';

  @override
  String get scheduleThisDayRest => '休み';

  @override
  String get scheduleSave => '保存';

  @override
  String get schedulePickWeekday => '1日以上選んでください';

  @override
  String scheduleCycleDay(int day) {
    return '$day日目';
  }

  @override
  String get scheduleEndDate => '終了日';

  @override
  String get scheduleNoEnd => 'ずっと繰り返す';

  @override
  String get scheduleThisMonth => '今月';

  @override
  String get scheduleThisWeek => '今週';

  @override
  String get scheduleDeleteSegment => 'このシフトを削除';

  @override
  String get scheduleAddShift => 'もう1つ追加';

  @override
  String get scheduleRemoveShift => 'このシフトを外す';

  @override
  String get scheduleSecondShift => '2つ目';
}
