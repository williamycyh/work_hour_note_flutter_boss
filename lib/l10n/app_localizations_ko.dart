// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appTitle => 'EasySalary Boss';

  @override
  String get tabHome => '홈';

  @override
  String get tabClockIn => '출퇴근';

  @override
  String get tabMine => '마이';

  @override
  String get btnAddOvertime => '초과근무';

  @override
  String get btnAddRecord => '근무 기록';

  @override
  String get btnAddHours => '근무 기록';

  @override
  String get labelNetSalary => '실수령액';

  @override
  String get labelWorkHours => '근무 시간';

  @override
  String get labelWorkIncome => '예상 수입';

  @override
  String get actionCalendar => '달력';

  @override
  String get actionExport => '내보내기';

  @override
  String get actionBackup => '데이터 백업';

  @override
  String get actionStatistics => '통계';

  @override
  String get sectionTodayRecords => '오늘 기록';

  @override
  String get emptyTodayRecords => '오늘 기록이 없습니다. 탭하여 추가하세요.';

  @override
  String get emptyTodayRecordsTitle => '오늘 기록이 없어요.';

  @override
  String get emptyTodayRecordsHint => '탭하여 근무를 기록하세요';

  @override
  String get dialogDeleteTitle => '삭제 확인';

  @override
  String get dialogDeleteContent => '이 기록을 삭제하시겠습니까？';

  @override
  String get btnCancel => '취소';

  @override
  String get btnDelete => '삭제';

  @override
  String get btnConfirm => '확인';

  @override
  String get btnStart => '시작';

  @override
  String get splashTagline => '간편한 근무 기록, 정확한 급여 계산';

  @override
  String get splashAgreeText => '「시작」을 탭하면 다음에 동의한 것으로 간주됩니다：';

  @override
  String get loginAgreePrefix => '회원가입 또는 로그인하면 본 앱의';

  @override
  String get loginAgreeAnd => '및';

  @override
  String get splashPrivacyPolicy => '개인정보처리방침';

  @override
  String get labelJobFilter => '근무지 필터：';

  @override
  String get labelAllJobs => '전체 근무지';

  @override
  String get labelSelectColor => '색상 선택';

  @override
  String get labelRecordColorHint => '이 기록의 색상을 선택하면 캘린더에 함께 표시됩니다.';

  @override
  String get btnLogin => '로그인';

  @override
  String get msgBackupStarted => '백업 중...';

  @override
  String get msgBackupCompleted => '백업이 완료되었습니다';

  @override
  String msgBackupFailed(Object error) {
    return '백업 실패: $error';
  }

  @override
  String msgManualBackupSuccess(Object count) {
    return '$count건 백업 완료';
  }

  @override
  String get msgBackupNothingPending => '백업할 항목이 없습니다';

  @override
  String get labelLocating => '위치 확인 중...';

  @override
  String get labelLocationUnknownPermission => '알 수 없음(권한 없음)';

  @override
  String get labelLocationUnknown => '알 수 없음';

  @override
  String get msgClockInSuccess => '출근 기록 완료';

  @override
  String get msgClockInBeforeClockOut => '먼저 출근 기록을 해주세요';

  @override
  String get msgClockOutSuccess => '퇴근 기록 완료';

  @override
  String get msgUpdateClockInFailed => '퇴근 기록 후에는 출근 시간을 수정할 수 없습니다';

  @override
  String get msgUpdateClockInSuccess => '출근 시간이 수정되었습니다';

  @override
  String get msgUpdateClockOutSuccess => '퇴근 시간이 수정되었습니다';

  @override
  String msgClockOutSuccessWithHours(Object hours) {
    return '퇴근 완료. 근무: $hours';
  }

  @override
  String msgUpdateClockOutSuccessWithHours(Object hours) {
    return '업데이트. 근무: $hours';
  }

  @override
  String get msgPleaseClockInFirst => '먼저 출근 기록을 해주세요';

  @override
  String get msgUndoClockOutNoMatch =>
      '해당하는 출퇴근 기록을 찾지 못했습니다. 퇴근 상태는 해제되었습니다. 캘린더에서 확인하거나 삭제해 주세요';

  @override
  String msgJobWorkHours(Object job, Object hours) {
    return '$job 근무 $hours';
  }

  @override
  String get msgPleaseAddJobFirst => '먼저 근무를 추가해주세요';

  @override
  String get msgPleaseSetHourlyBase => '먼저 시급 기준을 설정해주세요';

  @override
  String get msgPleaseSetSalary => '먼저 급여를 설정해주세요';

  @override
  String msgSaveFailed(Object error) {
    return '저장에 실패했습니다: $error';
  }

  @override
  String get labelPleaseSelectJob => '근무지를 선택해주세요';

  @override
  String get labelPleaseSetCompanyName => '먼저 회사명을 설정해주세요';

  @override
  String get labelJobDefault => '근무';

  @override
  String get btnUpdateClock => '출퇴근 수정';

  @override
  String get labelNotClocked => '미기록';

  @override
  String msgClockedAt(Object time) {
    return '$time 기록 완료';
  }

  @override
  String get btnClockIn => '출근 기록';

  @override
  String get btnClockOut => '퇴근 기록';

  @override
  String get btnClocked => '기록 완료';

  @override
  String get incompletePunchBannerTitle => '미완료 출퇴근';

  @override
  String incompletePunchBannerMessage(String date, String time) {
    return '$date $time 출근함, 퇴근 미기록';
  }

  @override
  String get btnMakeUpClockOut => '퇴근 기록하기';

  @override
  String get btnClockOutNow => '지금 퇴근';

  @override
  String get btnDismissIncompletePunch => '포기';

  @override
  String get dialogDismissIncompleteTitle => '이 출근 기록을 포기할까요?';

  @override
  String get dialogDismissIncompleteContent =>
      '해당 날짜의 출근 기록이 삭제되며 근무 시간에 포함되지 않습니다.';

  @override
  String get notificationIncompletePunchTitle => '미완료 출퇴근';

  @override
  String notificationIncompletePunchBody(String date, String time) {
    return '$date $time 출근함 — 퇴근을 기록해 주세요';
  }

  @override
  String get labelLoginClick => '탭하여 로그인';

  @override
  String get labelGuestMode => '게스트 모드';

  @override
  String get labelClickAvatarLogin => '로그인하여 데이터 동기화';

  @override
  String get labelDataEncryptionOn => '데이터 암호화 보호 활성화';

  @override
  String get labelUser => '사용자';

  @override
  String get labelNotLoggedIn => '미로그인';

  @override
  String get labelClockIn => '출근';

  @override
  String get labelClockOut => '퇴근';

  @override
  String get notificationClockInTitle => '좋은 아침! 출근 기록을 잊지 마세요';

  @override
  String get notificationClockInBody => '활기찬 하루를 시작하세요! 출퇴근 기록을 잊지 마세요!';

  @override
  String get notificationClockOutTitle => '수고하셨습니다! 퇴근 기록을 해주세요';

  @override
  String get notificationClockOutBody => '집에 가기 전에 퇴근 기록을 잊지 마세요!';

  @override
  String notificationShiftClockInTitle(String shift) {
    return '「$shift」출근 알림';
  }

  @override
  String notificationShiftClockOutTitle(String shift) {
    return '「$shift」퇴근 알림';
  }

  @override
  String get notificationWorkHoursTitle => '근무 시간 기록 알림';

  @override
  String get notificationWorkHoursBody => '오늘도 근무 시간을 기록해 주세요';

  @override
  String get msgLogout => '로그아웃 완료';

  @override
  String get menuDeleteAccount => '계정 삭제';

  @override
  String get dialogDeleteAccountTitle => '계정 삭제';

  @override
  String get dialogDeleteAccountContent =>
      '이 작업은 되돌릴 수 없습니다. 계정과 클라우드 백업 데이터가 영구적으로 삭제됩니다. 계속하시겠습니까？';

  @override
  String get msgDeleteAccountSuccess => '계정이 삭제되었습니다';

  @override
  String msgDeleteAccountFailed(Object error) {
    return '삭제 실패：$error';
  }

  @override
  String get msgDeleteAccountReauthRequired =>
      '보안을 위해 로그아웃 후 다시 로그인하여 계정을 삭제해주세요';

  @override
  String get btnDeleteAccountConfirm => '삭제 확인';

  @override
  String get dialogLogoutTitle => '로그아웃 확인';

  @override
  String get dialogLogoutContent => '현재 계정에서 로그아웃하시겠습니까？';

  @override
  String get msgLoginRequired => '먼저 로그인해주세요';

  @override
  String msgInviteShare(Object inviteCode) {
    return 'EasySalary 앱을 사용하고 있습니다! 초대 코드 $inviteCode를 입력하면 VIP 혜택을 받을 수 있습니다！';
  }

  @override
  String get dialogInviteCodeTitle => '초대 코드 입력';

  @override
  String get inputInviteCodeHint => '친구의 초대 코드를 입력해주세요';

  @override
  String get msgInviteCodeSuccess => '초대 코드 등록 완료！';

  @override
  String get msgInviteCodeFailed => '등록 실패, 코드를 확인하거나 이미 사용한 코드인지 확인해주세요';

  @override
  String get btnLogout => '로그아웃';

  @override
  String get btnLoginImmediately => '지금 로그인';

  @override
  String get menuVipStatus => '프리미엄 상태';

  @override
  String get labelActivated => '이용 중';

  @override
  String get labelNotActivated => '미가입';

  @override
  String menuPro(String appName) {
    return '$appName 프리미엄';
  }

  @override
  String get proPaywallTitle => '프리미엄으로 업그레이드';

  @override
  String proPaywallHeadline(String appName) {
    return '$appName 프리미엄으로 업그레이드';
  }

  @override
  String get proPaywallSubtitle => '자동 백업, 클라우드 복원, 보고서 내보내기.';

  @override
  String proSaveBadge(int percent) {
    return '$percent% 할인';
  }

  @override
  String proYearlyPerMonthHint(String price) {
    return '월 약 $price';
  }

  @override
  String proMonthlyBilledHint(String price) {
    return '월 $price';
  }

  @override
  String get proLinkTerms => '이용약관';

  @override
  String get proLinkPrivacy => '개인정보 처리방침';

  @override
  String get proFeatureAi => 'AI 어시스턴트 일일 이용 한도 상향';

  @override
  String get proFeatureBackup => '데이터를 클라우드에 자동 백업';

  @override
  String get proFeatureRestore => '클라우드에서 데이터 복원';

  @override
  String get proFeatureExport => '근무·급여 보고서 내보내기';

  @override
  String get proSubscribeMonthly => '월간 구독';

  @override
  String get proSubscribeYearly => '연간 구독';

  @override
  String get proSubscribeLifetime => '평생 이용';

  @override
  String get proManageSubscription => '구독 관리';

  @override
  String get proLifetimeOwnedCta => '완료';

  @override
  String get proActiveHeadline => '프리미엄을 이용 중입니다';

  @override
  String proActiveLead(String store) {
    return '아래 기능을 사용할 수 있습니다. 해지 또는 요금제 변경은 $store 설정에서 하세요.';
  }

  @override
  String get proActiveLeadLifetime => '프리미엄을 평생 구매하셨습니다. 아래 기능을 계속 사용할 수 있습니다.';

  @override
  String get proBenefitsTitle => '프리미엄 혜택';

  @override
  String get proPlansTitle => '요금제 선택';

  @override
  String get proUpgradeCta => '지금 업그레이드';

  @override
  String get proRestorePurchases => '구매 복원';

  @override
  String get proRestoreSuccess => '프리미엄이 복원되었습니다';

  @override
  String get proRestoreNothing => '복원할 구매 내역이 없습니다';

  @override
  String get proPurchaseSuccess => '프리미엄이 활성화되었습니다';

  @override
  String get proPurchaseFailed => '구매에 실패했습니다. 잠시 후 다시 시도해 주세요.';

  @override
  String get proOfferingsUnavailable => '구독 상품을 불러올 수 없습니다. 잠시 후 다시 시도해 주세요.';

  @override
  String get proNotConfigured => '일시적으로 구매할 수 없습니다. 잠시 후 다시 시도해 주세요.';

  @override
  String proLegalNote(String store) {
    return '결제는 $store를 통해 이루어지며 자동 갱신됩니다. $store 설정에서 언제든 해지할 수 있습니다.';
  }

  @override
  String get proAiQuotaExceeded =>
      '오늘의 AI 이용 한도에 도달했습니다. 프리미엄으로 업그레이드하면 일일 한도가 늘어납니다.';

  @override
  String get proAutoBackupNeedsPro =>
      '자동 백업은 프리미엄 기능입니다. 「지금 백업」은 계속 무료로 이용할 수 있습니다.';

  @override
  String get proCloudRestoreNeedsPro => '클라우드 복원은 프리미엄 기능입니다.';

  @override
  String get proBadgeLabel => '프리미엄';

  @override
  String get exportFormatCsv => 'CSV';

  @override
  String get exportFormatPdf => 'PDF 보고서';

  @override
  String get exportPdfTitle => '근무 보고서';

  @override
  String get menuAutoBackup => '자동 백업';

  @override
  String get msgLoginRequiredBackup => '먼저 계정에 로그인해주세요';

  @override
  String get menuBackupNow => '지금 백업';

  @override
  String labelUnsyncedItems(Object count) {
    return '$count건 백업 대기 중';
  }

  @override
  String get labelAllBackedUp => '모두 백업 완료';

  @override
  String get menuRestoreFromCloud => '클라우드에서 복원';

  @override
  String get dialogSyncCloudTitle => '클라우드 데이터 동기화';

  @override
  String get dialogSyncCloudDesc =>
      '시스템이 여러 기기의 기록을 자동으로 통합하여 최신 상태로 유지합니다. 현재 로컬 수정 내용은 보존되며 덮어쓰지 않습니다.';

  @override
  String get labelSyncProgress => '동기화 진행률';

  @override
  String get msgSyncCompleted => '동기화 완료';

  @override
  String msgSyncCompletedWithCounts(Object workRecords) {
    return '$workRecords건의 근무 기록이 복원되었습니다.';
  }

  @override
  String msgSyncFailed(Object error) {
    return '동기화 실패：$error';
  }

  @override
  String get btnSyncNow => '지금 동기화';

  @override
  String get msgLoginRequiredBackupNow => '데이터 백업을 위해 먼저 로그인해주세요';

  @override
  String menuInvite(Object count) {
    return '친구 초대 ($count명 초대됨)';
  }

  @override
  String get menuInviteSubtitle => '신규 사용자 초대 시 양쪽 모두 VIP 기간 획득';

  @override
  String get menuInputInviteCode => '초대 코드 입력';

  @override
  String get menuSettings => '설정';

  @override
  String get menuAbout => '앱 정보';

  @override
  String get menuShareApp => '앱 공유';

  @override
  String get msgShareApp =>
      '요즘 EasySalary로 근무시간이랑 급여 계산하는데 진짜 편해졌어! 연장수당이랑 월급이 바로 나와. 너도 한번 써봐~';

  @override
  String get menuFeedback => '의견 보내기';

  @override
  String get menuRateApp => '평가하기 ⭐⭐⭐⭐⭐';

  @override
  String get export_header_shift => '교대 근무';

  @override
  String get export_header_normal_wage => '정상 임금';

  @override
  String get export_header_leave_deduction => '휴가 공제 금액';

  @override
  String get export_header_leave_duration_hours => '휴가 시간(시간)';

  @override
  String get export_header_work_day_type => '근무일 유형';

  @override
  String get export_header_is_emergency => '긴급 출근 여부';

  @override
  String get export_header_late_night_duration => '야간 근무 시간(시간)';

  @override
  String get export_header_late_night_wage => '야간 수당';

  @override
  String get export_dialog_select_fields => '내보낼 항목 선택';

  @override
  String get export_dialog_section_basic => '기본 항목';

  @override
  String get export_dialog_section_income => '수입 관련';

  @override
  String get export_dialog_section_leave => '휴가 및 유형';

  @override
  String get export_error_file_not_exists => '파일이 존재하지 않습니다';

  @override
  String export_error_cannot_open_file(Object msg) {
    return '파일을 열 수 없습니다：$msg';
  }

  @override
  String get export_error_share_failed => '공유 실패';

  @override
  String get export_confirm_delete_title => '삭제 확인';

  @override
  String export_confirm_delete_content(Object fileName) {
    return '이 내보내기 파일을 삭제하시겠습니까？\n$fileName';
  }

  @override
  String get export_button_delete => '삭제';

  @override
  String get export_error_select_one_field => '최소 하나의 항목을 선택해야 합니다';

  @override
  String get export_history_prev_cycle => '이전 주기';

  @override
  String get export_history_next_cycle => '다음 주기';

  @override
  String get export_history_title => '내보내기 기록';

  @override
  String get export_button_share => '공유';

  @override
  String labelDeviceId(Object deviceId) {
    return 'Device ID: $deviceId';
  }

  @override
  String get reminderBefore5Min => '출근 5분 전';

  @override
  String get reminderBefore10Min => '출근 10분 전';

  @override
  String get reminderBefore15Min => '출근 15분 전';

  @override
  String get reminderBefore30Min => '출근 30분 전';

  @override
  String get reminderBefore1Hour => '출근 1시간 전';

  @override
  String get reminderAfter5Min => '퇴근 5분 후';

  @override
  String get reminderAfter10Min => '퇴근 10분 후';

  @override
  String get reminderAfter15Min => '퇴근 15분 후';

  @override
  String get reminderAfter30Min => '퇴근 30분 후';

  @override
  String get reminderAfter1Hour => '퇴근 1시간 후';

  @override
  String get reminderAtClockOutTime => '퇴근 시간';

  @override
  String get dialogSelectReminderTime => '알림 시간 선택';

  @override
  String get dialogSelectClockInTime => '출근 시간 선택';

  @override
  String get dialogSelectClockOutTime => '퇴근 시간 선택';

  @override
  String get labelClockInTime => '출근 시간';

  @override
  String get labelClockOutTime => '퇴근 시간';

  @override
  String get labelReminderTime => '알림 시간';

  @override
  String msgUrlLaunchFailed(Object url) {
    return '링크를 열 수 없습니다: $url';
  }

  @override
  String get msgCheckingUpdate => '업데이트 확인 중...';

  @override
  String get menuCheckUpdate => '업데이트 확인';

  @override
  String get dialogCheckUpdateTitle => '업데이트 확인';

  @override
  String get msgAppIsLatest => '현재 최신 버전입니다';

  @override
  String get appBarTitleAbout => '회사 소개';

  @override
  String get menuTerms => '이용약관';

  @override
  String get menuPrivacy => '개인정보처리방침';

  @override
  String get menuContact => '개발자 문의';

  @override
  String get dialogAddHourlyWageTitle => '근무 추가';

  @override
  String get dialogEditHourlyWageTitle => '근무 정보 수정';

  @override
  String get labelJobName => '근무지 이름';

  @override
  String get hintJobName => '근무지 이름을 입력해주세요';

  @override
  String get labelHourlyWage => '시급';

  @override
  String get emptyHourlyWageJobs => '등록된 근무지가 없습니다. 탭하여 추가하세요';

  @override
  String get hourlyJobReorderHint => '길게 눌러 드래그하면 순서를 바꿀 수 있어요';

  @override
  String get btnAdd => '추가';

  @override
  String get labelAgreedHourlyWage => '약정 시급';

  @override
  String get labelWageModeHourly => '시급';

  @override
  String get labelWageModeDaily => '일급';

  @override
  String get labelDailyWage => '일급';

  @override
  String get labelStandardHoursPerDay => '1일 소정근로시간';

  @override
  String get hintStandardHoursPerDay => '1일 소정근로시간을 입력해 주세요';

  @override
  String get labelDerivedHourlyWage => '시급 환산';

  @override
  String get btnFullAttendance => '하루치';

  @override
  String get hintDailyWage => '일급을 입력해 주세요';

  @override
  String get hintAgreedHourlyWage => '약정 시급을 입력해주세요';

  @override
  String get labelHasAllowance => '추가 수당';

  @override
  String get labelAllowanceAmount => '기타 수당';

  @override
  String get hintAllowanceAmount => '수당 금액을 입력해주세요';

  @override
  String get labelNormalWorkingHours => '월평균 소정근로시간';

  @override
  String get hintNormalWorkingHours => '소정근로시간을 입력해주세요';

  @override
  String get labelOvertimeBaseHourlyWage => '초과근무 기준 시급';

  @override
  String get labelYes => '예';

  @override
  String get labelNo => '아니요';

  @override
  String get suffixHourlySalary => '원/시';

  @override
  String get dialogSetAttendanceDayTitle => '출근 시작일 설정';

  @override
  String get dialogSetAttendanceDayDesc => '급여 주기는 매월 해당 날짜부터 계산됩니다';

  @override
  String get hintInputAttendanceDay => '날짜 입력 (1-31)';

  @override
  String get suffixDay => '일';

  @override
  String get dialogSetWorkDaysTitle => '근무일 설정';

  @override
  String get sectionCurrentWorkSystem => '현재 근무 제도';

  @override
  String get sectionRelatedSettings => '관련 설정';

  @override
  String get settingSalarySettings => '급여 설정';

  @override
  String labelBaseSalary(Object salary) {
    return '기본급：$salary원/월';
  }

  @override
  String get labelOvertimeHourlySalary => '초과근무/시급';

  @override
  String get settingAttendanceCycle => '정산 주기';

  @override
  String get payPeriodSettingsTitle => '정산 주기';

  @override
  String get payPeriodSettingsPageTitle => '정산 주기 설정';

  @override
  String get payPeriodSalaryCycleTitle => '급여 정산 주기';

  @override
  String get payPeriodSalaryCycleDesc => '기본급·수당·공제·출근 일수는 이 주기로 집계합니다';

  @override
  String get payPeriodOvertimeCycleTitle => '초과근무 수당 정산 주기';

  @override
  String get payPeriodOvertimeCycleDesc =>
      '초과근무 시간·수당은 이 주기로 집계합니다(급여 주기와 다를 수 있습니다)';

  @override
  String get payPeriodTypeWeekly => '매주';

  @override
  String get payPeriodTypeBiweekly => '2주마다';

  @override
  String get payPeriodTypeSemiMonthly => '반월';

  @override
  String get payPeriodTypeMonthly => '매월';

  @override
  String get payPeriodWeekStartLabel => '급여 주기 시작일';

  @override
  String get payPeriodBiweeklyAnchorHint => '이 날짜부터 14일마다 정산';

  @override
  String get payPeriodSemiMonthlyDesc => '1–15일 / 16일–월말';

  @override
  String get payPeriodPickBiweeklyAnchor => '시작일 선택';

  @override
  String payPeriodPreviewCurrent(Object range) {
    return '급여 주기: $range';
  }

  @override
  String payPeriodSummaryWeekly(Object weekday) {
    return '매주·$weekday 시작';
  }

  @override
  String payPeriodSummaryBiweekly(Object range) {
    return '2주마다 $range';
  }

  @override
  String get overtimePayPeriodSplitTitle => '초과근무 수당 정산 주기';

  @override
  String get overtimePayPeriodSplitDesc => '초과근무 수당은 급여 주기와 별도로 설정할 수 있습니다';

  @override
  String get overtimePayPeriodStartDesc => '매월 시작일';

  @override
  String overtimePayPeriodPreview(Object range) {
    return '초과근무 수당 주기: $range';
  }

  @override
  String overtimePayPeriodStatsHint(Object range) {
    return '초과근무 수당 주기: $range';
  }

  @override
  String get overtimePayPeriodModeSame => '급여 주기와 동일';

  @override
  String get overtimePayPeriodModePrevious => '이전 주기';

  @override
  String get overtimePayPeriodModeNext => '다음 주기';

  @override
  String get overtimePayPeriodModeCustom => '사용자 지정(매월 특정일부터)';

  @override
  String overtimePayPeriodPreviewSalary(Object range) {
    return '급여 주기: $range';
  }

  @override
  String overtimePayPeriodPreviewOvertime(Object range) {
    return '초과근무 수당 주기: $range';
  }

  @override
  String labelAttendanceCycleCustom(Object startDay, Object endDay) {
    return '$startDay일~다음달 $endDay일';
  }

  @override
  String get labelAttendanceCycleDefault => '1일~말일';

  @override
  String get labelAttendanceCyclePickerDefault => '매월 1일~말일';

  @override
  String labelAttendanceCyclePickerOption(Object startDay, Object endDay) {
    return '매월 $startDay일~다음달 $endDay일';
  }

  @override
  String get settingMonthlyStandardHours => '월 소정근로시간';

  @override
  String get settingWorkDays => '근무일 설정';

  @override
  String get workSystemOvertime => '간편 초과근무 기록';

  @override
  String get workSystemHourly => '시급 또는 일급';

  @override
  String get workSystemComprehensive => '전체 기록';

  @override
  String get workSystemMonthlyThreshold => '선택적 근로시간제';

  @override
  String get appBarTitleWorkSystem => '근무 제도';

  @override
  String get weekdayMon => '월요일';

  @override
  String get weekdayTue => '화요일';

  @override
  String get weekdayWed => '수요일';

  @override
  String get weekdayThu => '목요일';

  @override
  String get weekdayFri => '금요일';

  @override
  String get weekdaySat => '토요일';

  @override
  String get weekdaySun => '일요일';

  @override
  String get appBarTitleSalarySettings => '급여 설정';

  @override
  String get labelMonthlySalary => '월급';

  @override
  String get labelSalaryEffectiveDate => '적용 시작일';

  @override
  String get appBarTitleSalaryHistory => '급여 이력';

  @override
  String get msgSalaryHistoryEmpty => '급여 이력이 없습니다. 급여 설정을 저장하면 여기에 표시됩니다.';

  @override
  String get dialogDeleteSalaryHistoryContent =>
      '삭제하면 해당 적용일이 기본급 계산에 더 이상 사용되지 않습니다. 삭제할까요?';

  @override
  String get hintVoidLaterSalaryHistory =>
      '저장하면 이번 적용일보다 늦은 급여 이력은 무효가 되며, 기본 월급은 이번 설정을 따릅니다.\n출퇴근·근무시간 기록에는 영향이 없습니다.';

  @override
  String get labelSalaryHistoryCurrent => '현재 적용';

  @override
  String get labelSalaryHistoryVoided => '더 이상 적용 안 됨';

  @override
  String get btnChangeJob => '직장 변경';

  @override
  String get appBarTitleNewJobSalarySettings => '새 직장 급여 설정';

  @override
  String get dialogChangeJobTitle => '직장 변경';

  @override
  String get dialogChangeJobContent =>
      '새 직장 설정 화면으로 이동해 회사명과 급여를 다시 입력하세요. 이전 직장의 출퇴근·이력은 유지되며, 급여 이력에 새 직장으로 기록됩니다.';

  @override
  String get labelHourlySalary => '시급';

  @override
  String get labelDeduction => '공제';

  @override
  String get sectionOvertimeSettings => '초과근무 급여 설정';

  @override
  String get labelOvertimeMultiplier => '초과근무 배율：';

  @override
  String get dialogConfirmSaveTitle => '저장 확인';

  @override
  String get btnSave => '저장';

  @override
  String get btnSaveChanges => '수정 저장';

  @override
  String get msgSaveSuccess => '저장 완료';

  @override
  String get overtimeNormal => '평일 초과근무';

  @override
  String get overtimeWeekend => '주말 초과근무';

  @override
  String get overtimeHoliday => '공휴일 초과근무';

  @override
  String get actionAdd => '추가';

  @override
  String get titleHourlyWage => '시급';

  @override
  String get hintInputName => '이름을 입력해주세요';

  @override
  String get hintInputRate => '금액을 입력해주세요';

  @override
  String get overtimeNight => '야간 근무';

  @override
  String get overtimeOther => '기타 초과근무';

  @override
  String get labelNormal => '평일';

  @override
  String get labelWeekend => '주말';

  @override
  String get labelHoliday => '공휴일';

  @override
  String get labelWeekday => '평일';

  @override
  String get labelRestDay => '휴무일';

  @override
  String get labelHolidayDay => '공휴일';

  @override
  String get labelStatutoryHoliday => '주휴일';

  @override
  String get labelWorkDayType => '근무일 종류';

  @override
  String get labelNight => '야간';

  @override
  String get labelOther => '기타';

  @override
  String get suffixMultiplier => '배';

  @override
  String get currencySymbol => '₩';

  @override
  String get suffixHourlyRate => '₩/h';

  @override
  String get tabOvertimeStats => '초과근무 통계';

  @override
  String get tabMonthlySalary => '급여 명세';

  @override
  String get labelOvertimeIncome => '초과근무 수당';

  @override
  String get labelOvertimeDays => '초과근무 일수';

  @override
  String get labelOvertimeDuration => '초과근무 시간';

  @override
  String get labelOvertimeDurationDist => '초과근무 시간 분포';

  @override
  String get labelSummary => '요약';

  @override
  String get labelOvertimeOverview => '초과근무 개요';

  @override
  String get overtimeOverviewByDayType => '날짜 유형별';

  @override
  String get overtimeOverviewByRate => '배율별';

  @override
  String get labelNoOvertimeData => '이번 주기에 초과근무 데이터가 없습니다';

  @override
  String get labelOvertimeIncomeAnalysis => '초과근무 수당 분석';

  @override
  String get labelNoData => '데이터 없음';

  @override
  String get labelBasicItems => '기본 항목';

  @override
  String get labelBasicSalary => '기본급';

  @override
  String get labelOvertimeSalary => '초과근무 급여';

  @override
  String get labelSubsidyItems => '수당 항목';

  @override
  String get btnManageSubsidies => '수당 관리';

  @override
  String get labelDeductionItems => '공제 항목';

  @override
  String get btnManageDeductions => '공제 관리';

  @override
  String get labelNetIncomeMonthly => '이번 달 실수령액 (원)';

  @override
  String get labelTotalIncome => '총 수입';

  @override
  String get labelTotalDeduction => '공제 항목：';

  @override
  String get btnImportLastMonthConfig => '이전 주기 설정 가져오기';

  @override
  String get msgImportLastMonthNoData => '이전 주기 설정 데이터가 없습니다';

  @override
  String msgImportLastMonthSuccess(int count) {
    return '$count개 항목 가져오기 완료';
  }

  @override
  String msgImportLastMonthPartial(int imported, int skipped) {
    return '$imported개 항목 가져오기, $skipped개 항목은 이미 존재하여 건너뜀';
  }

  @override
  String get msgImportLastMonthAllExists => '모든 항목이 이미 존재합니다. 가져오기가 필요하지 않습니다';

  @override
  String msgImportLastMonthFailed(Object error) {
    return '가져오기 실패：$error';
  }

  @override
  String get labelPayableAmount => '지급 금액：';

  @override
  String get labelHourlyWorkIncome => '시급 급여';

  @override
  String get btnDeletePermanent => '완전 삭제';

  @override
  String dialogEditTitle(Object name) {
    return '편집 - $name';
  }

  @override
  String get labelItemName => '항목명';

  @override
  String get btnDeleteItem => '이 항목 삭제';

  @override
  String dialogAddTitle(Object title) {
    return '$title 항목 추가';
  }

  @override
  String btnCustomAdd(Object title) {
    return '$title 항목 직접 추가';
  }

  @override
  String get tooltipBack => '뒤로';

  @override
  String get labelWelcomeBack => '돌아오신 것을 환영합니다';

  @override
  String get labelLoginMethod => '계정 로그인 방법을 선택하세요';

  @override
  String get btnLoginGoogle => 'Google로 계속하기';

  @override
  String get btnLoginApple => 'Apple로 계속하기';

  @override
  String get btnLoginEmail => '이메일로 로그인/회원가입';

  @override
  String get titleCreateAccount => '계정 만들기';

  @override
  String get titleEmailLogin => '이메일 로그인';

  @override
  String get labelEmail => '이메일 주소';

  @override
  String get hintEmail => 'name@example.com';

  @override
  String get labelPassword => '비밀번호';

  @override
  String get btnSignUp => '회원가입';

  @override
  String get btnLoginAction => '로그인';

  @override
  String get labelHasAccount => '이미 계정이 있으신가요？ ';

  @override
  String get labelNoAccount => '계정이 없으신가요？ ';

  @override
  String get btnGoSignUp => '회원가입하기';

  @override
  String get msgInputEmailPassword => '이메일과 비밀번호를 입력해주세요';

  @override
  String get titleEmailRegistered => '이미 등록된 이메일';

  @override
  String get contentEmailRegistered =>
      '이 이메일은 이미 등록되어 있습니다.\n\nGoogle 또는 Apple로 이전에 로그인하셨다면 해당 버튼을 사용하세요.\n\n이메일 계정이라면 바로 로그인하세요.';

  @override
  String get btnGoEmailLogin => '이메일로 로그인하기';

  @override
  String get msgWeakPassword => '비밀번호가 너무 약합니다. 더 강한 비밀번호를 사용해주세요';

  @override
  String get btnForgotPassword => '비밀번호를 잊으셨나요？';

  @override
  String get titleForgotPassword => '비밀번호 찾기';

  @override
  String get titleEmailSent => '이메일을 확인해주세요';

  @override
  String get btnResetPassword => '비밀번호 재설정';

  @override
  String get msgForgotPasswordHint => '이메일 주소를 입력하면 비밀번호 재설정 링크를 보내드립니다';

  @override
  String get msgPasswordResetSent => '비밀번호 재설정 이메일이 발송되었습니다. 이메일을 확인해주세요';

  @override
  String get msgEnterEmailToReset => '이메일 주소를 먼저 입력해주세요';

  @override
  String get msgInvalidEmail => '이메일 형식이 올바르지 않습니다';

  @override
  String get msgLoginError =>
      '계정 또는 비밀번호가 올바르지 않습니다.\n힌트: Google/Apple로 로그인하셨다면 해당 버튼을 사용해주세요.';

  @override
  String get msgUserNotFound => '이 이메일은 아직 등록되지 않았습니다. 먼저 회원가입해주세요';

  @override
  String get msgWrongPassword => '비밀번호가 올바르지 않습니다. 다시 입력해주세요';

  @override
  String get msgTooManyRequests => '요청이 너무 많습니다. 잠시 후 다시 시도해주세요';

  @override
  String get msgUserDisabled => '이 계정은 비활성화되었습니다';

  @override
  String get msgLoggingInPleaseWait => '로그인 중, 잠시만 기다려주세요...';

  @override
  String msgOperationFailed(Object error) {
    return '작업 실패: $error';
  }

  @override
  String get labelDurationOvertime => '초과근무 시간';

  @override
  String get labelDurationWork => '근무 시간';

  @override
  String get labelDurationComprehensive => '총 근무 시간';

  @override
  String get labelHourlyMultiplier => '시급 배율';

  @override
  String get btnConfirmOvertime => '초과근무 확인';

  @override
  String get btnConfirmHourly => '근무 확인';

  @override
  String get btnConfirmComprehensive => '근무 시간 확인';

  @override
  String titleCustomMultiplier(Object label) {
    return '$label 직접 입력';
  }

  @override
  String get hintMultiplier => '예: 1.25, 2.5...';

  @override
  String get labelStartTime => '시작 시간';

  @override
  String get labelEndTime => '종료 시간';

  @override
  String get labelRemark => '메모';

  @override
  String get labelTip => '팁';

  @override
  String get dialogSubtitleTip => '팁 입력 표시';

  @override
  String get hintEnterTip => '팁 금액 입력';

  @override
  String get labelClickToEdit => '탭하여 수정';

  @override
  String labelHourlySalaryValue(Object value) {
    return '시급: $value';
  }

  @override
  String get hintRemark => '메모를 입력해주세요...';

  @override
  String get labelDateColon => '날짜：';

  @override
  String get labelSettlementMultiplierColon => '정산 배율：';

  @override
  String get msgConfirmSave => '위 정보를 저장하시겠습니까？';

  @override
  String get titleConfirmModify => '수정 확인';

  @override
  String get labelOvertimeMultiplierSimple => '초과근무 배율';

  @override
  String get suffixHour => '시간';

  @override
  String get suffixMinute => '분';

  @override
  String get appBarTitleSwitchWorkSystem => '근무 제도 변경';

  @override
  String get dialogSwitchSystemTitle => '근무 제도 변경';

  @override
  String msgSwitchSystemConfirm(Object title) {
    return '\"$title\" 제도로 변경하시겠습니까? 변경 후 일부 계산 방식이 달라질 수 있습니다.';
  }

  @override
  String msgSwitchSuccess(Object title) {
    return '\"$title\" 제도로 변경되었습니다';
  }

  @override
  String get labelSelected => '선택됨';

  @override
  String get separatorComma => '、';

  @override
  String get shiftMorning => '오전';

  @override
  String get shiftMid => '오후';

  @override
  String get shiftNight => '야간';

  @override
  String get shiftDay => '주간';

  @override
  String get shiftOvernight => '심야';

  @override
  String get shiftRest => '휴무';

  @override
  String get sectionLeave => '휴가';

  @override
  String get dialogTabOvertime => '초과근무 기록';

  @override
  String get dialogTabWorkHours => '근무 기록';

  @override
  String get leavePaid => '유급 휴가';

  @override
  String get leavePersonal => '개인 사유 휴가';

  @override
  String get leaveSick => '병가';

  @override
  String get leaveOther => '기타 휴가';

  @override
  String get leaveSpecial => '연차 휴가';

  @override
  String get leaveCompensatory => '대체휴가';

  @override
  String get labelLeaveManagement => '휴가·결근 관리';

  @override
  String get labelCompensatoryLeaveBalance => '잔여';

  @override
  String get labelCompensatoryLeaveConverted => '전환';

  @override
  String get labelCompensatoryLeaveUsed => '사용';

  @override
  String labelCompensatoryLeaveRemainingShort(Object hours) {
    return '잔여 $hours시간';
  }

  @override
  String labelCompensatoryLeaveHoursValue(Object hours) {
    return '$hours시간';
  }

  @override
  String get labelCompensatoryConvertRecords => '전환 기록';

  @override
  String get labelCompensatoryUseRecords => '사용 기록';

  @override
  String get emptyCompensatoryConvertRecords => '전환 기록이 없습니다';

  @override
  String get emptyCompensatoryUseRecords => '사용 기록이 없습니다';

  @override
  String get btnConvertOvertimeToCompensatory => '연장근로에서 전환';

  @override
  String get titleConvertOvertimeToCompensatory => '연장근로 → 대체휴가';

  @override
  String labelCompensatoryConvertMonth(Object year, Object month) {
    return '$year년 $month월';
  }

  @override
  String get emptyConvertibleOvertime => '이번 달 연장근로가 없습니다';

  @override
  String labelConvertibleOvertimeHours(Object hours) {
    return '전환 가능 $hours시간';
  }

  @override
  String get hintConvertCompensatoryHours => '시간 (최소 0.5)';

  @override
  String get msgCompensatoryConvertMinHalfHour => '전환 최소 단위는 0.5시간입니다';

  @override
  String get msgCompensatoryUseMinOneHour => '대체휴가는 최소 1시간입니다';

  @override
  String get msgCompensatoryConvertExceed => '전환 가능 시간을 초과했습니다';

  @override
  String get msgConfirmDeleteCompensatoryConvert => '이 전환을 삭제할까요? 잔여가 감소합니다.';

  @override
  String get msgConfirmDeductOvertimePayAfterConvert =>
      '연장수당을 다시 계산할까요? 전환 후 남은 시간으로 계산합니다. 연장근로 시간은 변하지 않습니다.';

  @override
  String labelCompensatoryConvertFromDate(Object date) {
    return '연장근로 $date';
  }

  @override
  String get labelSpecialLeaveQuota => '연간 부여 일수';

  @override
  String get hintSpecialLeaveQuotaDays => '일수를 입력하세요 (예: 7 또는 7.5)';

  @override
  String labelSpecialLeaveYear(Object year) {
    return '$year년';
  }

  @override
  String get labelSpecialLeaveUsed => '사용';

  @override
  String get labelSpecialLeaveRemaining => '잔여';

  @override
  String labelSpecialLeaveRemainingShort(Object days) {
    return '잔여 $days일';
  }

  @override
  String labelSpecialLeaveDaysValue(Object days) {
    return '$days일';
  }

  @override
  String get labelSpecialLeaveRecords => '사용 기록';

  @override
  String get emptySpecialLeaveRecords => '연차 기록이 없습니다';

  @override
  String get msgSpecialLeaveMinHalfDay => '연차는 최소 0.5일(4시간) 단위입니다';

  @override
  String get actionEdit => '편집';

  @override
  String get actionDelete => '삭제';

  @override
  String get msgNoDataToday => '오늘 기록이 없습니다.';

  @override
  String get symbolColon => '：';

  @override
  String hourlyWorkHoursWage(Object hours) {
    return '$hours시간 근무, 급여：';
  }

  @override
  String hourlyOvertimeHoursFee(Object hours) {
    return '$hours시간 초과근무, 수당：';
  }

  @override
  String get msgConfirmSaveDeduction => '현재 공제 설정을 저장하시겠습니까？';

  @override
  String dialogDeleteContentDeductionItem(Object name) {
    return '공제 항목 \"$name\"을 삭제할까요? 삭제하면 목록에서 사라집니다.';
  }

  @override
  String dialogDeleteContentAllowanceItem(Object name) {
    return '수당 \"$name\"을 삭제할까요? 삭제하면 목록에서 사라집니다.';
  }

  @override
  String get msgItemDeleted => '삭제했습니다';

  @override
  String get allowanceTierModeTitle => '지급 규칙';

  @override
  String get allowanceTierModeSingle => '조건 1개';

  @override
  String get allowanceTierModeLadder => '단계 조건 (가장 높은 단계만)';

  @override
  String get allowanceTierModeHint =>
      '예: 2시간 50, 3시간 100. 당일 3시간이면 100만 지급(합산 없음).';

  @override
  String get allowanceTierAdd => '단계 추가';

  @override
  String get allowanceTierHoursLabel => '최소';

  @override
  String get allowanceTierAmountLabel => '금액';

  @override
  String get allowanceMsgInputValidTier => '각 단계의 시간과 금액을 모두 입력해 주세요';

  @override
  String get allowanceMsgDuplicateTierHours => '각 단계의 시간 조건은 겹칠 수 없습니다';

  @override
  String allowanceTierDetailTitle(Object name) {
    return '$name 상세';
  }

  @override
  String get allowanceTierDetailEmpty => '이번 기간에 해당 날짜가 없습니다';

  @override
  String allowanceTierDetailRow(Object hours, Object threshold) {
    return '$hours시간 ($threshold시간 이상)';
  }

  @override
  String get allowanceTierDetailTotal => '합계';

  @override
  String allowanceHourlyDetailSummary(Object rate, Object hours) {
    return '단가 $rate × 합계 $hours시간';
  }

  @override
  String allowanceHourlyDetailNotMet(Object hours, Object threshold) {
    return '합계 $hours시간 (기준 $threshold시간 미달)';
  }

  @override
  String allowanceHourlyDetailDayHours(Object hours) {
    return '$hours시간';
  }

  @override
  String get labelDeductionAmount => '공제 금액';

  @override
  String get suffixYuan => '원';

  @override
  String get dialogTitleAddCustomItem => '직접 추가';

  @override
  String get hintEnterItemName => '항목명을 입력해주세요';

  @override
  String get hintEnterAmount => '금액을 입력해주세요';

  @override
  String get appBarTitleDeductionItems => '공제 항목';

  @override
  String labelAmountMoney(Object amount) {
    return '금액: ₩$amount';
  }

  @override
  String get btnAddCustomItem => '항목 직접 추가';

  @override
  String get monthJan => '1월';

  @override
  String get monthFeb => '2월';

  @override
  String get monthMar => '3월';

  @override
  String get monthApr => '4월';

  @override
  String get monthMay => '5월';

  @override
  String get monthJun => '6월';

  @override
  String get monthJul => '7월';

  @override
  String get monthAug => '8월';

  @override
  String get monthSep => '9월';

  @override
  String get monthOct => '10월';

  @override
  String get monthNov => '11월';

  @override
  String get monthDec => '12월';

  @override
  String get titleStandardHoursSetting => '표준 근무 시간 설정';

  @override
  String get actionSet => '설정';

  @override
  String get shortWeekdaySun => '일';

  @override
  String get shortWeekdayMon => '월';

  @override
  String get shortWeekdayTue => '화';

  @override
  String get shortWeekdayWed => '수';

  @override
  String get shortWeekdayThu => '목';

  @override
  String get shortWeekdayFri => '금';

  @override
  String get shortWeekdaySat => '토';

  @override
  String get titleSelectWorkSystem => '급여 및 근무 제도 설정';

  @override
  String get settingsWorkHourMode => '근무 제도';

  @override
  String get settingsSalaryRelated => '근무와 급여';

  @override
  String get labelWage => '급여';

  @override
  String get labelOvertimeWage => '초과근무 수당';

  @override
  String get labelTotalIncomeSimple => '총 수입';

  @override
  String get menuLanguage => '언어 설정';

  @override
  String get menuCountry => '국가/지역';

  @override
  String get areaTaiwan => '대만';

  @override
  String get areaJapan => '일본';

  @override
  String get areaKorea => '한국';

  @override
  String get areaHongkong => '홍콩';

  @override
  String get languageEn => 'English';

  @override
  String get languageZh => '중국어(간체)';

  @override
  String get languageZhHant => '중국어(번체)';

  @override
  String get languageJa => '日本語';

  @override
  String get languageKo => '한국어';

  @override
  String get appBarTitleLanguage => '언어 설정';

  @override
  String get appBarTitleCountry => '국가/지역';

  @override
  String get appBarTitleExport => '데이터 내보내기';

  @override
  String get labelExportRange => '내보내기 범위';

  @override
  String get labelStartDate => '시작 날짜';

  @override
  String get labelEndDate => '종료 날짜';

  @override
  String get viewRangePickerTitle => '조회 기간 선택';

  @override
  String get viewRangeResetPayPeriod => '정산 주기로 돌아가기';

  @override
  String get viewRangeCustomHint => '임시 조회입니다. 수당·실수령액은 정산 주기 기준으로 확인하세요.';

  @override
  String hintMidCycleMonthlySalary(Object date, Object salary) {
    return '이번 정산 주기에는 $date부터 새 월급 $salary을(를) 적용합니다';
  }

  @override
  String get msgExportSuccess => '내보내기 완료';

  @override
  String get msgNoDataToExport => '내보낼 데이터가 없습니다';

  @override
  String get btnSaveToLocal => '로컬에 저장';

  @override
  String msgFileSaved(Object path) {
    return '파일이 저장되었습니다: $path';
  }

  @override
  String get calendarTotalHours => '총 근무 시간';

  @override
  String get calendarOvertimeHours => '초과근무 시간';

  @override
  String get calendarOvertimeIncome => '초과근무 수당';

  @override
  String get calendarOvertimeDetail => '초과근무 상세';

  @override
  String get calendarMonthHours => '이번 달 근무 시간';

  @override
  String get calendarMonthIncome => '이번 달 수입';

  @override
  String get calendarPeriodHoursWeekly => '이번 주 근무 시간';

  @override
  String get calendarPeriodHoursBiweekly => '2주 근무 시간';

  @override
  String get calendarPeriodHoursSemiMonthly => '반월 근무 시간';

  @override
  String get calendarPeriodIncomeWeekly => '이번 주 수입';

  @override
  String get calendarPeriodIncomeBiweekly => '2주 수입';

  @override
  String get calendarPeriodIncomeSemiMonthly => '반월 수입';

  @override
  String get labelNetIncomeWeekly => '이번 주 실수령액';

  @override
  String get labelNetIncomeBiweekly => '2주 실수령액';

  @override
  String get labelNetIncomeSemiMonthly => '반월 실수령액';

  @override
  String get btnViewDetail => '상세 보기';

  @override
  String get calendarShortRest => '휴';

  @override
  String get labelLeaveShort => '휴';

  @override
  String get labelPartTime => '아르바이트';

  @override
  String formatHoursMinutes(Object h, Object m) {
    return '$h시간 $m분';
  }

  @override
  String formatHoursOnly(Object h) {
    return '$h시간';
  }

  @override
  String get formatZeroHours => '0시간 0분';

  @override
  String get btnAddRecordShort => '기록 추가';

  @override
  String get dialogSelectShift => '교대 근무 선택';

  @override
  String get labelIncome => '수입';

  @override
  String get labelIncomeDetail => '수입 상세';

  @override
  String get btnReset => '초기화';

  @override
  String get hintClickToSelect => '탭하여 선택';

  @override
  String get allowanceSaveSuccess => '저장 완료';

  @override
  String allowanceTitleEdit(Object item) {
    return '$item 편집';
  }

  @override
  String get allowancePayoutTypeAllowance => '지급 방식';

  @override
  String get allowancePayoutTypeDeduction => '공제 방식';

  @override
  String get allowanceMonthly => '월별';

  @override
  String get allowanceDaily => '일별';

  @override
  String get allowanceHourly => '시간별';

  @override
  String get allowancePayoutHintMonthly => '매월 고정 금액. 최소 출근 일수를 조건으로 둘 수 있습니다.';

  @override
  String get allowancePayoutHintDaily => '일당 지급. 지역 일 유형과 시간 조건을 둘 수 있습니다.';

  @override
  String get allowancePayoutHintHourly => '단가 × 집계 시간. 최소 시간을 조건으로 둘 수 있습니다.';

  @override
  String get allowancePayoutHintDeductionMonthly =>
      '매월 공제. 고정 금액 또는 비율로 계산합니다.';

  @override
  String get allowancePayoutHintDeductionDaily => '일 공제. 일수는 자동 또는 수동입니다.';

  @override
  String get allowanceSuffixMonthly => '원/월';

  @override
  String get allowanceSuffixDaily => '원/일';

  @override
  String get allowanceSuffixHourly => '원/시간';

  @override
  String get allowanceHoursSource => '집계 시간';

  @override
  String get allowanceHoursOvertime => '연장 근무 시간';

  @override
  String get allowanceHoursLateNight => '야간 근무 시간';

  @override
  String get allowanceHoursTotal => '근무 시간';

  @override
  String get allowanceHoursCustom => '사용자 지정';

  @override
  String get allowanceHoursTitle => '시간 수';

  @override
  String get allowanceHintHours => '시간 입력';

  @override
  String get allowanceUnitHour => '시간';

  @override
  String get allowanceMsgInputValidHours => '유효한 시간을 입력하세요';

  @override
  String get allowanceConditionTitle => '지급 조건';

  @override
  String get allowanceConditionNone => '조건 없음 — 항상 지급';

  @override
  String get allowanceConditionEnabled => '조건 충족 시 지급';

  @override
  String get allowanceConditionMonthlyEnabled => '출근 일수가 충분할 때만 지급';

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
  String get allowanceConditionDailyEnabled => '조건을 충족한 날에만 일당 지급';

  @override
  String get allowanceConditionHourlyEnabled => '시간이 기준 이상일 때만 지급';

  @override
  String get allowanceConditionHoursSource => '집계 시간';

  @override
  String get allowanceConditionThreshold => '하루 최소';

  @override
  String get allowanceConditionDailyThreshold => '일일 달성';

  @override
  String get allowanceConditionMinDays => '출근';

  @override
  String get allowanceConditionMinDaysHint =>
      '출근 기록이 있는 날을 1일로 셉니다(휴가 제외). 미달이면 이번 달 이 항목은 0입니다.';

  @override
  String get allowanceConditionDayType => '적용 날짜 유형';

  @override
  String get allowanceConditionDayTypeHint => '평일만이면 「평일」을 선택하세요.';

  @override
  String get allowanceConditionDayTypeAll => '모든 유형';

  @override
  String get allowanceMsgInputValidThreshold => '유효한 시간 조건을 입력하세요';

  @override
  String get allowanceMsgInputValidMinDays => '유효한 일수를 입력하세요';

  @override
  String allowanceAutoDays(Object item) {
    return '$item 일수 자동 조회';
  }

  @override
  String get allowanceHintAmount => '금액을 입력해주세요';

  @override
  String allowanceDaysTitle(Object item) {
    return '$item 일수';
  }

  @override
  String get allowanceHintDays => '일수를 입력해주세요';

  @override
  String get allowanceUnitDay => '일';

  @override
  String get allowanceCalcMode => '계산 방식';

  @override
  String get allowanceCalcFixed => '고정 금액';

  @override
  String get allowanceCalcPercent => '비율';

  @override
  String get allowancePercentLabel => '공제 비율';

  @override
  String get allowanceHintPercent => '비율 입력';

  @override
  String get allowanceSuffixPercent => '%';

  @override
  String get allowancePercentBase => '계산 기준';

  @override
  String get allowanceBaseBasicSalary => '기본급';

  @override
  String get allowanceBasePayable => '지급 총액';

  @override
  String get allowanceBaseCustom => '사용자 지정';

  @override
  String get allowanceMsgInputValidPercent => '유효한 비율을 입력하세요';

  @override
  String get shiftManagementTitle => '교대 근무 관리';

  @override
  String get shiftAddTitle => '교대 근무 추가';

  @override
  String get shiftAddHint => '예: 오전A / 오후B';

  @override
  String get shiftMaxShifts => '최대 6개의 교대 근무만 선택할 수 있습니다';

  @override
  String get shiftNameEmpty => '교대 근무 이름을 입력해주세요';

  @override
  String get shiftNameExists => '이미 존재하는 교대 근무입니다';

  @override
  String get shiftDefaultTimeTitle => '기본 출퇴근 시간';

  @override
  String get shiftDefaultTimeHint => '교대 선택 시 자동 입력되고 근무 시간을 계산합니다(선택)';

  @override
  String get shiftClearDefaultTime => '시간 지우기';

  @override
  String get shiftSetDefaultTime => '눌러서 출퇴근 시간 설정';

  @override
  String get overtimeTypeShort => '초과근무';

  @override
  String get attendanceTitle => '출퇴근 기록 설정';

  @override
  String get attendanceAutoCalc => '퇴근 기록 시 근무 시간 자동 계산';

  @override
  String get attendanceRest4to8 => '4~8시간 휴식 시간';

  @override
  String get attendanceRestOver8 => '8시간 초과 휴식 시간';

  @override
  String get attendanceRestNoDeduct => '휴식 시간 공제 없음';

  @override
  String get attendanceRestDeduct30 => '30분 공제';

  @override
  String get attendanceRestDeduct1h => '1시간 공제';

  @override
  String get breakDeductionTitle => '휴식 규칙';

  @override
  String get breakDeductionCustomRules => '사용자 지정 휴식 규칙';

  @override
  String get breakDeductionWorkFull => '근무';

  @override
  String get breakDeductionDeduct => '공제';

  @override
  String get breakDeductionAddRule => '규칙 추가';

  @override
  String get breakDeductionHint =>
      '출퇴근 시간으로 총 근무 시간을 계산할 때 각 「근무 X 시간」 기준에 도달하면 해당 분을 공제합니다(가장 높은 해당 규칙 적용). 회사 제도에 맞게 조정할 수 있습니다.';

  @override
  String get breakDeductionEditRule => '휴식 규칙 편집';

  @override
  String get breakDeductionInvalidRule => '유효한 시간(>0)과 분(≥0)을 입력하세요.';

  @override
  String get workScheduleTitle => '출퇴근 시간 및 알림';

  @override
  String get workScheduleFixedTimesSection => '출퇴근 시간';

  @override
  String get workScheduleFixedTimesHint =>
      '평소 출·퇴근 시각을 설정합니다. 출퇴근 알림과 근무 시간 계산에 사용됩니다.';

  @override
  String get workScheduleReminderSection => '출퇴근 알림';

  @override
  String get workScheduleReminderHint =>
      '출퇴근 시각에 알림을 받습니다. 「근무조별 출퇴근 알림」과 독립적으로 함께 켤 수 있습니다.';

  @override
  String get workScheduleNotSet => '미설정';

  @override
  String get workScheduleOvertimeSection => '초과근무 계산';

  @override
  String get workScheduleSummaryReminderOn => '알림 켜짐';

  @override
  String get workScheduleSummaryReminderOff => '알림 꺼짐';

  @override
  String get workScheduleOvertimeByEndTime => '퇴근 시간으로 초과근무 자동 계산';

  @override
  String get workScheduleOvertimeByEndTimeHint =>
      '켜면 실제 퇴근이 위에서 설정한 퇴근 시간을 넘는 부분이 자동으로 초과근무로 계산됩니다.';

  @override
  String get attendanceWorkScheduleEntry => '고정 출퇴근 시간 및 알림';

  @override
  String get workScheduleNormalEndTime => '정상 퇴근 시간';

  @override
  String get workScheduleNormalEndTimeHint => '초과근무 시작 시점, 예: 17:00';

  @override
  String get workScheduleClockInOptional => '선택, 기록 사전 입력용';

  @override
  String get workScheduleDailyTimesHint =>
      '실제 출퇴근 시간은 기록 창 또는 출퇴근 기록에서 입력하세요. 이 페이지에서는 설정하지 않습니다.';

  @override
  String get workScheduleSummaryOff => '총 근무시간으로 계산';

  @override
  String workScheduleSummaryOn(String time) {
    return '$time 이후 초과근무';
  }

  @override
  String get attendanceClockInReminder => '출근 기록 알림';

  @override
  String get attendanceClockOutReminder => '퇴근 기록 알림';

  @override
  String get attendanceFixedReminderSection => '고정 출퇴근 알림';

  @override
  String get attendanceFixedReminderHint =>
      '매일 같은 출퇴근 시간에 적합합니다. 「근무조별 출퇴근 알림」과 독립이며 함께 켤 수 있습니다.';

  @override
  String get attendanceShiftReminderSection => '근무조별 출퇴근 알림';

  @override
  String get attendanceShiftReminderHint =>
      '교대 근무에 적합합니다. 근무조마다 요일과 시간을 따로 설정할 수 있습니다.';

  @override
  String get attendanceHoursCalcSection => '근무시간 계산';

  @override
  String get attendanceShortcutSection => '홈 화면 바로가기';

  @override
  String get attendanceShortcutHint =>
      '바로가기를 추가하면 한 번 탭으로 출퇴근할 수 있습니다. 표시 이름은 상태에 따라 자동으로 바뀝니다.';

  @override
  String get attendanceShortcutIosHint =>
      'iPhone에서는 두 가지 방법이 있습니다. 앱 아이콘을 길게 누르거나, 「단축어」에서 이 앱의 「출퇴근 기록」을 찾아 홈 화면에 추가하세요.';

  @override
  String get attendanceShortcutIosSectionHint =>
      'iPhone에서는 두 가지 방법을 제공합니다. 하나만 쓰거나 둘 다 써도 됩니다.';

  @override
  String get attendanceShortcutIosSectionHintLongPressOnly =>
      '이 iOS 버전에서는 앱 아이콘을 길게 눌러 출퇴근하는 방식만 사용할 수 있습니다.';

  @override
  String get attendanceShortcutIosLongPressTitle => '앱 아이콘 길게 누르기';

  @override
  String get attendanceShortcutIosMethod1Title => '방법 1: 앱 아이콘 길게 누르기';

  @override
  String attendanceShortcutIosMethod1Body(String appName) {
    return '사용 설정 후 홈 화면의 $appName를 길게 누르고 「출근 기록」또는 「퇴근 기록」을 탭하세요.';
  }

  @override
  String get attendanceShortcutIosMethod2Title => '방법 2: 「단축어」→ 홈 화면에 추가';

  @override
  String attendanceShortcutIosMethod2Body(String appName) {
    return '「단축어」앱에 $appName의 「출퇴근 기록」이 자동으로 나타납니다. 길게 누르기 →「홈 화면에 추가」한 뒤, 탭 한 번으로 출근·다시 탭하면 퇴근합니다.';
  }

  @override
  String get attendanceShortcutIosEnableQuickAction => '길게 누르기 출퇴근 사용';

  @override
  String get attendanceShortcutIosCreateHome => '「단축어」열어서 추가';

  @override
  String get attendanceShortcutIosGuideTitle => '홈 화면에 추가 (탭으로 출퇴근)';

  @override
  String get attendanceShortcutIosGuideSteps =>
      '1. 「단축어」에서 이 앱의 「출퇴근 기록」을 찾으세요(출퇴근 전용 아이콘이 표시됩니다)\n2. 길게 누르기 →「홈 화면에 추가」\n3. 이름이 「출퇴근 기록」인지 확인한 뒤 추가하세요\n\n홈 화면이 앱 아이콘인 경우: 아래에서 출퇴근 아이콘을 사진에 저장한 뒤, 추가할 때 아이콘을 탭해 그 사진을 선택하세요.';

  @override
  String get attendanceShortcutIosCopyLink => '출퇴근 링크 복사';

  @override
  String get attendanceShortcutIosOpenShortcuts => '「단축어」열기';

  @override
  String get attendanceShortcutIosOpenShortcutsFailed =>
      '「단축어」를 열 수 없습니다. 직접 열어 주세요.';

  @override
  String get attendanceShortcutIosShareIcon => '출퇴근 아이콘 저장';

  @override
  String get attendanceShortcutIosIconShared => '공유 메뉴에서 사진에 저장하세요';

  @override
  String get attendanceShortcutIosIconShareFailed => '출퇴근 아이콘을 저장하지 못했습니다';

  @override
  String get attendanceShortcutIosLinkCopied => '출퇴근 링크가 복사되었습니다';

  @override
  String get attendanceShortcutIosQuickActionEnabled =>
      '길게 누르기 출퇴근이 켜졌습니다. 홈 화면 앱 아이콘을 길게 눌러 사용하세요.';

  @override
  String get attendanceShortcutIosQuickActionOn => '길게 누르기 출퇴근: 켜짐';

  @override
  String get attendanceShortcutIosQuickActionOff => '길게 누르기 출퇴근: 꺼짐';

  @override
  String get attendanceShortcutCreate => '바로가기 추가';

  @override
  String get attendanceShortcutUpdateLabel => '표시 이름 새로고침';

  @override
  String get attendanceShortcutPinned => '바로가기 추가됨';

  @override
  String get attendanceShortcutNotPinned => '아직 추가되지 않음';

  @override
  String get attendanceShortcutNotSupported => '이 기기에서는 지원되지 않습니다';

  @override
  String get attendanceShortcutPinRequested => '시스템 대화상자에서 추가를 확인하세요';

  @override
  String get attendanceShortcutPinFailed => '바로가기 추가 실패';

  @override
  String get attendanceShortcutCreated => '바로가기가 추가되었습니다';

  @override
  String attendanceShortcutCurrentAction(String action) {
    return '현재 표시: $action';
  }

  @override
  String get attendanceShortcutLabelUpdated => '표시 이름이 업데이트되었습니다';

  @override
  String get shortcutLabelClockToggle => '출퇴근 기록';

  @override
  String get shortcutLabelClockIn => '출근 기록';

  @override
  String get shortcutLabelClockOut => '퇴근 기록';

  @override
  String get shortcutLongLabelClockIn => '탭하여 출근 기록';

  @override
  String get shortcutLongLabelClockOut => '탭하여 퇴근 기록';

  @override
  String get shortcutLabelDoneToday => '오늘 완료';

  @override
  String get shortcutLongLabelDoneToday => '오늘 출퇴근 완료';

  @override
  String get msgShortcutAlreadyDoneToday => '오늘 출퇴근이 모두 완료되었습니다';

  @override
  String get shiftReminderSettingsTitle => '근무조별 출퇴근 알림 설정';

  @override
  String get shiftReminderSettingsEntry => '근무조별 출퇴근 알림 설정';

  @override
  String get shiftReminderSettingsHint =>
      '「고정 출퇴근 알림」과 독립입니다. 켜진 근무조마다 선택 요일의 평일에 14일 출퇴근 알림을 따로 예약합니다. 같은 날 여러 근무조가 있으면 각각 알림이 갑니다.';

  @override
  String get shiftReminderEnabled => '알림 사용';

  @override
  String get shiftReminderWeekdays => '요일';

  @override
  String get shiftReminderSummaryOff => '설정 안 함';

  @override
  String get shiftReminderSummaryNoWeekdays => '요일 선택';

  @override
  String get shiftReminderWeekdaySep => ' ';

  @override
  String get shiftReminderRestHint => '휴식 근무조는 설정 불필요';

  @override
  String get attendanceWorkHoursReminder => '근무 시간 기록 알림';

  @override
  String get settingsAttendanceClockReminder => '출퇴근 기록 알림';

  @override
  String get attendanceWorkHoursReminderTime => '알림 시간';

  @override
  String get dialogSelectWorkHoursReminderTime => '근무 시간 기록 알림 시간 선택';

  @override
  String get settingsCoinSound => '기록 효과음';

  @override
  String get settingsWeekStart => '한 주의 시작';

  @override
  String get settingsWeekStartSunday => '일요일';

  @override
  String get settingsWeekStartMonday => '월요일';

  @override
  String get dialogSettingsTitle => '팝업 표시 설정';

  @override
  String get dialogSettingsHint =>
      '홈 화면에서 근무 시간 추가 팝업의 「비휴가 모드」에서 각 항목의 표시 여부만 제어하며, 계산 로직에는 영향을 주지 않습니다.';

  @override
  String get dialogSubtitleWorkDayType =>
      '팝업에서 「평일/휴무일/공휴일/주휴일」 선택 항목 표시 여부 제어';

  @override
  String get labelStartEndTime => '출퇴근 시간';

  @override
  String get dialogSubtitleStartEndTime =>
      '팝업에서 「출근 시간」 및 「퇴근 시간」 선택 항목 표시 여부 제어';

  @override
  String get dialogSubtitleJobName => '팝업에서 「근무지 이름」 선택 항목 표시 여부 제어';

  @override
  String get dialogSubtitleShift =>
      '팝업에서 「교대 근무」 선택 항목 표시 여부 제어 (오전/오후/야간/심야/휴식/주간)';

  @override
  String get dialogSubtitleDurationOvertime =>
      '팝업에서 「초과근무 시간」 선택기 표시 여부 제어 (필수 항목)';

  @override
  String get dialogSubtitleDurationWork => '팝업에서 「근무 시간」 선택기 표시 여부 제어 (필수 항목)';

  @override
  String get dialogSubtitleOvertimeWage => '팝업에서 「초과근무 수당」 계산 결과 표시 여부 제어';

  @override
  String get dialogSubtitleRemark => '팝업에서 「메모」 입력 항목 표시 여부 제어';

  @override
  String get dialogSubtitleRequiredHours =>
      '기본 근무 시간 설정 (기본값 8시간), 초과분은 자동으로 초과근무로 계산';

  @override
  String get labelCompanyName => '회사명';

  @override
  String get hintCompanyName => '회사명을 입력해주세요';

  @override
  String get msgSelectLeaveType => '휴가 종류를 선택해주세요';

  @override
  String get msgInputValidLeaveDuration => '올바른 휴가 시간을 입력해주세요';

  @override
  String get msgInputValidOvertimeWage => '유효한 초과근무 수당을 입력해주세요';

  @override
  String get msgInputWorkDuration => '근무 시간을 입력해주세요';

  @override
  String get labelLeaveType => '휴가 종류';

  @override
  String get labelLeaveDuration => '휴가 시간';

  @override
  String get labelLeaveDeductionAmount => '공제 금액';

  @override
  String get labelCalculationRule => '계산 규칙';

  @override
  String get labelFormula => '계산 공식';

  @override
  String get labelResult => '계산 결과';

  @override
  String get labelCustomAmount => '직접 입력';

  @override
  String get msgInputValidAmount => '올바른 금액을 입력해주세요';

  @override
  String get labelLeaveDeductionSettings => '휴가 급여 공제 설정';

  @override
  String labelLeaveTypeDeductionSettings(Object type) {
    return '$type 공제 설정';
  }

  @override
  String labelLeaveTypeDeductionMode(Object type) {
    return '$type 공제 방식';
  }

  @override
  String labelLeaveTypeDeductionRecords(Object type) {
    return '$type 공제 기록';
  }

  @override
  String get labelFormulaColon => '계산 공식：';

  @override
  String get labelDeductionAmountColon => '공제 금액：';

  @override
  String get suffixPerHour => '/시간';

  @override
  String labelLeaveTypeDeductionAmount(Object type) {
    return '$type 공제 금액';
  }

  @override
  String formulaLeaveDeduction(Object amount, Object hours, Object total) {
    return '$amount/시간 × $hours시간 = $total';
  }

  @override
  String formulaLeaveDeductionPercent(
    Object mult,
    Object salary,
    Object hours,
    Object total,
  ) {
    return '$mult% × $salary × $hours시간 = $total';
  }

  @override
  String get labelWorkDuration => '근무 시간';

  @override
  String get labelRequiredHours => '소정 근무 시간';

  @override
  String get hintRequiredHoursSubtitle =>
      '※ 휴식 시간 공제 후 「실제 근무 시간」을 입력해주세요 (일반적으로 8.0)';

  @override
  String get labelOvertimeFee => '초과근무 수당';

  @override
  String get hintInputAmount => '금액을 입력해주세요';

  @override
  String msgAutoCalcFailed(Object error) {
    return '자동 계산 실패：$error';
  }

  @override
  String msgComprehensiveHours(Object hours) {
    return '전체 기록 $hours';
  }

  @override
  String get suffixHours => '시간';

  @override
  String formatDateMW(Object month, Object weekday) {
    return '$month $weekday';
  }

  @override
  String formatDateMDW(Object month, Object day, Object weekday) {
    return '$month월 $day일 $weekday';
  }

  @override
  String get workSystemFullTitle0 => '간편 초과근무 기록 ｜ 월급제 전용';

  @override
  String get workSystemFullTitle1 => '시급 또는 일급 ｜ 아르바이트용';

  @override
  String get workSystemFullTitle2 => '전체 기록 모드 ｜ 근무시간 통합 관리';

  @override
  String get workSystemDescription0Tw =>
      '평소에는 기록 없이 초과근무 시간만 입력. 1.34/1.67배 초과근무 수당 자동 계산.';

  @override
  String get workSystemDescription1Tw =>
      '시급 또는 일급 지원. 근무 시간 기록 후 급여 및 초과근무 수당 자동 계산.';

  @override
  String get workSystemDescription2Tw =>
      '근무 시간과 급여 정밀 계산. 총 근무 시간 또는 출퇴근 시간 기록, 법정공휴일 자동 판정 및 초과근무 계산.';

  @override
  String get workSystemDescription3Tw =>
      '매월 고정 총 근무 시간 제도에 적합. 월말 자동 합산, 월 규정 시간 초과분 초과근무 수당 정산.';

  @override
  String get workSystemDescription0Jp =>
      '초과근무 시간만 직접 입력. 매일 출퇴근 기록 없이 초과근무 수당 계산.';

  @override
  String get workSystemDescription1Jp =>
      '시급 또는 일급 지원. 근무 시간을 입력하면 심야 수당 및 초과근무 수당 자동 계산.';

  @override
  String get workSystemDescription2Jp =>
      '매일 근무 시간 기록. 일 8시간 또는 주 40시간 초과 초과근무 수당 일별 자동 합산.';

  @override
  String get workSystemDescription3Jp =>
      '매일 초과근무 계산 없이, 월말에 법정 월 상한(예: 171.4시간) 초과분만 합산.';

  @override
  String get workSystemDescription0Ko =>
      '초과근무 시간만 입력하면 연장근로(1.5배) 및 휴일근로(1.5~2.0배)를 자동으로 계산합니다.';

  @override
  String get workSystemDescription1Ko =>
      '시급 또는 일급 지원. 근무 시간을 입력하면 야간수당 및 초과근무수당을 자동으로 계산합니다.';

  @override
  String get workSystemDescription2Ko =>
      '매일 근무 시간을 기록하면 연장근로, 야간근로 및 휴일근로 수당을 자동으로 계산합니다.';

  @override
  String get workSystemDescription3Ko =>
      '하루 8시간을 초과해도 연장근로를 계산하지 않으며, 월말에 월 소정근로시간 초과분만 계산합니다.';

  @override
  String get workSystemDescription0Th =>
      '초과근무 시간만 기록. 태국 노동법에 따른 배율을 자동 계산합니다.';

  @override
  String get workSystemDescription1Th =>
      '시급 또는 일급 지원. 근무 시간을 기록해 급여와 초과근무 수당을 계산합니다.';

  @override
  String get workSystemDescription2Th =>
      '전체 근무 시간을 기록. 평일/주휴/공휴일로 구분해 초과근무를 계산합니다.';

  @override
  String workSystemDescription0Contract(Object area) {
    return '$area 연장근로 기록: 연장 시간만 입력. 계약 배율로 자동 계산.';
  }

  @override
  String workSystemDescription1Contract(Object area) {
    return '$area 시급 또는 일급: 근무 시간 기록 후 계약 배율로 급여·연장근로 수당 자동 계산.';
  }

  @override
  String workSystemDescription2Contract(Object area) {
    return '$area 종합 근무: 근무 시간 기록, 일 유형별 계약 배율로 연장근로 수당 계산.';
  }

  @override
  String get contractRateSectionTitle => '연장근로 배율';

  @override
  String contractRateSectionHint(Object area) {
    return '계약에 따라 연장근로 배율 설정(0 가능). $area에는 법정 연장근로 산식이 없습니다.';
  }

  @override
  String get contractRateMultiplierUnit => '배';

  @override
  String get contractRateInputHint => '예: 1.5';

  @override
  String get contractRateWeekday => '평일 연장근로 배율';

  @override
  String get contractRateRestDay => '휴일 연장근로 배율';

  @override
  String get contractRateHoliday => '공휴일 연장근로 배율';

  @override
  String get contractNightPremiumEnable => '야간수당';

  @override
  String get contractRateNight => '야간수당 배율';

  @override
  String get contractNightWindowTitle => '야간 시간대';

  @override
  String get contractNightWindowHint =>
      '이 시간대 근무에는 통상 임금 외에 야간수당을 더합니다. 시작이 종료보다 늦으면 자정을 넘깁니다(예: 22:00–05:00).';

  @override
  String get contractNightStart => '시작 시각';

  @override
  String get contractNightEnd => '종료 시각';

  @override
  String get contractLateNightFieldLabel => '야간 근무 시간';

  @override
  String get contractDayTypeWeekday => '평일';

  @override
  String get contractDayTypeRestDay => '휴일';

  @override
  String get contractDayTypeHoliday => '공휴일';

  @override
  String get contractOvertimeLabelWeekday => '평일 연장근로';

  @override
  String get contractOvertimeLabelRestDay => '휴일 연장근로';

  @override
  String get contractOvertimeLabelHoliday => '공휴일 연장근로';

  @override
  String get contractOvertimeLabelNight => '야간수당';

  @override
  String get contractHourlyRuleWeekday => '평일: 소정 시간 내 통상 임금; 초과분 × 시급 × 평일 배율';

  @override
  String get contractHourlyRuleRestDay => '휴일: 전 시간 × 시급 × 휴일 배율';

  @override
  String get contractHourlyRuleHoliday => '공휴일: 전 시간 × 시급 × 공휴일 배율';

  @override
  String get contractMonthlyRuleWeekday =>
      '평일: 소정 시간은 월급에 포함; 초과분 × 시급 × 평일 배율';

  @override
  String get contractMonthlyRuleRestDay => '휴일: 전 시간 × 시급 × 휴일 배율';

  @override
  String get contractMonthlyRuleHoliday => '공휴일: 전 시간 × 시급 × 공휴일 배율';

  @override
  String get contractNightRule =>
      '야간수당 = 야간 시간 × 시급 × 배율. 가산분만이며 통상 임금은 포함되지 않습니다. 예: 0.5 = 시간당 +0.5배.';

  @override
  String get contractRateNightHint => '예: 0.5(+0.5배)';

  @override
  String contractHourlyAutoCalcHint(
    Object monthly,
    Object divisor,
    Object hourly,
  ) {
    return '월급 $monthly ÷ $divisor = 시급 $hourly';
  }

  @override
  String get workSystemFullTitle3 => '선택적 근로시간제 ｜ 월 정산';

  @override
  String get labelMonthlyStandardHours => '월 소정근로시간';

  @override
  String get hintMonthlyStandardHours =>
      '월말 누적 근무시간이 이 값을 초과하면 초과분을 연장근로로 계산합니다.';

  @override
  String hintMonthlyStandardHoursAuto(int workDays) {
    return '기본값：$workDays개 근무일 × 8시간 (주말 및 공휴일 제외)';
  }

  @override
  String get hintMonthlyStandardHoursGrid =>
      '월을 선택하여 해당 월의 소정근로시간을 설정할 수 있습니다. 설정하지 않은 달은 근무일(주말 및 공휴일 제외) × 8시간으로 자동 계산됩니다.';

  @override
  String get onboardingSelectTitle => '급여 계산 방식을 선택해 주세요';

  @override
  String get onboardingSkipSetup => '나중에 설정하기';

  @override
  String get onboardingOptionTitle0 => '월급제 (고정 근무시간)';

  @override
  String get onboardingOptionDesc0 => '매일 8시간 근무, 주 5일(주말 휴무) 근무';

  @override
  String get onboardingOptionTitle1 => '월급제 (교대 / 변형 근무시간)';

  @override
  String get onboardingOptionDesc1 =>
      '근무표가 고정되지 않으며, 하루 소정 근무시간이 8시간을 넘을 수 있습니다';

  @override
  String get onboardingOptionTitle2 => '시급 또는 일급';

  @override
  String get onboardingOptionDesc2 => '시급 또는 일급으로 일하며, 총 급여를 계산하고 싶은 분';

  @override
  String get onboardingOptionTitle3 => '선택적 근로시간제';

  @override
  String get onboardingOptionDesc3 =>
      '매일 연장근로를 따로 계산하지 않고, 월말에 월 소정근로시간 초과분을 합산합니다';

  @override
  String get onboarding2Title => '무엇을 기록하시겠습니까?';

  @override
  String get onboarding2OptionTitle0 => '「초과근무 시간」만 기록하고 싶습니다';

  @override
  String get onboarding2OptionDesc0 =>
      '매일 출퇴근 기록이 필요 없고, 추가 수당만 빠르게 계산하려는 분에게 적합합니다.';

  @override
  String get onboarding2OptionTitle1 => '「출퇴근 시간」을 기록하고 싶습니다';

  @override
  String get onboarding2OptionDesc1 =>
      '총 근무시간과 초과근무를 자동 계산합니다. 출퇴근 기록 대조가 필요한 분에게 적합합니다.';

  @override
  String get onboarding2OptionTitle2 => '「매일 총 근무시간」을 기록하고 싶습니다';

  @override
  String get onboarding2OptionDesc2 =>
      '오늘 근무한 시간을 직접 입력합니다. 교대 근무제나 빠르게 기록하려는 분에게 적합합니다.';

  @override
  String get labelFormulaShort => '공식：';

  @override
  String get labelDescriptionShort => '한 줄 설명：';

  @override
  String get msgSaveSuccessShort => '저장 완료';

  @override
  String get labelFixedAmount => '고정 금액';

  @override
  String get labelPercentOfHourly => '시급 기준 비율';

  @override
  String get labelSelectDeductionMode => '공제 방식 선택';

  @override
  String get hintDeductionFormula => '설명：비율 × 시급 = 시간당 공제 금액';

  @override
  String get hintDeductionPerHour =>
      '안내：여기에 표시된 금액은 시간당 공제 금액이며, 실제 공제는 휴가 시간에 따라 총 금액이 자동 계산됩니다.';

  @override
  String get labelCustomLeaveTypes => '사용자 지정 휴가';

  @override
  String get btnAddCustomLeaveType => '휴가 추가';

  @override
  String get dialogAddCustomLeaveTypeTitle => '휴가 추가';

  @override
  String get labelLeaveTypeName => '휴가 이름';

  @override
  String get labelCustomLeavePaid => '유급 휴가(공제 없음)';

  @override
  String get labelPaidLeaveShort => '유급';

  @override
  String get labelUnpaidLeaveShort => '무급';

  @override
  String get hintCustomLeaveTypesEmpty =>
      '회사 고유 휴가(결혼, 조사, 생리 휴가 등)를 추가할 수 있습니다.';

  @override
  String dialogDeleteCustomLeaveType(String name) {
    return '휴가 「$name」을(를) 삭제할까요? 기존 기록은 유지되지만 더 이상 선택할 수 없습니다.';
  }

  @override
  String get msgCustomLeaveTypeAdded => '휴가를 추가했습니다';

  @override
  String get msgCustomLeaveTypeDeleted => '휴가를 삭제했습니다';

  @override
  String get msgCustomLeaveTypeNameEmpty => '휴가 이름을 입력하세요';

  @override
  String get msgCustomLeaveTypeDuplicate => '같은 이름의 휴가가 이미 있습니다';

  @override
  String get labelDate => '날짜';

  @override
  String get autoPrefillLastRecordToast =>
      '이전 근무 기록을 자동으로 불러왔습니다. 설정에서 끌 수 있습니다';

  @override
  String get btnAutofillLastRecord => '복사';

  @override
  String get copyLastRecordSuccessToast => '이전 근무 기록을 불러왔습니다';

  @override
  String get copyLastRecordNotFoundToast => '복사할 기록이 없습니다';

  @override
  String get btnClearPrefill => '지우기';

  @override
  String get dialogAutoPrefillLastRecord => '이전 기록 자동 불러오기';

  @override
  String get dialogSubtitleAutoPrefillLastRecord =>
      '근무 시간 추가 시 가장 최근 근무 기록을 자동으로 불러옵니다 (14일 이내)';

  @override
  String dialogSubtitleOvertimeByEndTime(String time) {
    return '퇴근 시간 $time. 이 시간을 넘긴 부분은 초과근무로 계산됩니다';
  }

  @override
  String get labelExportFields => '내보내기 항목';

  @override
  String exportSelectedFieldCount(Object count) {
    return '$count개 항목 선택됨';
  }

  @override
  String displayMonthlySalary(Object symbol, Object value) {
    return '월급：$symbol$value';
  }

  @override
  String get hintCustomHours => '직접 시간 입력';

  @override
  String get errorRequiredHoursPositive => '양수를 입력해주세요';

  @override
  String get labelNoWorkRecords => '근무 없음';

  @override
  String displayOvertimeFee(Object amount) {
    return '초과근무 수당：$amount';
  }

  @override
  String displayHourlySalary(Object symbol, Object value) {
    return '시급：$symbol$value/h';
  }

  @override
  String get labelStandardHours => '표준 근무 시간';

  @override
  String get labelActualHours => '실제 근무 시간';

  @override
  String get labelMonthlyQuotaExcess => '월 소정 초과';

  @override
  String get hintThresholdQuotaExcess => '실제 근무 시간에서 월 소정 근로시간을 뺀 값입니다.';

  @override
  String get labelThresholdPremiumBreakdown => '할증임금 내역';

  @override
  String get hintThresholdPremiumNote =>
      '주휴일·공휴일·야간 등은 위의 월 소정 초과와 별도로 계산되며, 동일 시간에 대해 중복 지급되지 않습니다.';

  @override
  String get labelNoThresholdPremiumData => '이번 주기에 할증임금 내역이 없습니다';

  @override
  String get labelSalaryBreakdownTitle => '월급 구성';

  @override
  String get hintSalaryBreakdown => '급여명세서·근로계약서 기재와 맞게 입력하세요';

  @override
  String get hintHourlySalaryUsage => '할증임금 계산에 사용합니다. 직접 수정할 수 있습니다.';

  @override
  String get labelColumnItem => '항목';

  @override
  String get labelColumnHours => '시간';

  @override
  String get labelColumnAmount => '금액';

  @override
  String get dialogRatingTitle => 'EasySalary가 마음에 드시나요?';

  @override
  String get dialogRatingMessage => '의견은 개선에 도움이 됩니다.';

  @override
  String get btnRatingLater => '나중에';

  @override
  String get btnRatingRate => '👍 좋아요';

  @override
  String get btnRatingFeedback => '💬 의견 보내기';

  @override
  String get weeklyHolidayAllowanceName => '주휴수당';

  @override
  String weeklyHolidayAllowanceDetailTitle(Object name, Object jobName) {
    return '$name ($jobName)';
  }

  @override
  String get labelCalculationMethod => '계산 방법';

  @override
  String get labelWeeklyBreakdown => '주별 내역';

  @override
  String get labelWeekPeriod => '주차';

  @override
  String get labelAttendanceDays => '출근일수';

  @override
  String get labelEligibleWeekCount => '대상 주';

  @override
  String get suffixWeekUnit => '주';

  @override
  String get labelTotalAmount => '합계';

  @override
  String weeklyHolidayAllowanceFormulaLine(
    Object name,
    Object hours,
    Object days,
    Object hourlyWage,
    Object dailyHours,
    Object weeklyAmount,
  ) {
    return '$name = (주 $hours시간 ÷ $days일) × $hourlyWage\n= $dailyHours시간 × $hourlyWage = $weeklyAmount';
  }

  @override
  String weeklyHolidayAllowanceAttendanceDays(Object actual, Object required) {
    return '$actual/$required일';
  }

  @override
  String get weeklyHolidayAllowanceWorkDaysLabel => '주 소정 근로일수';

  @override
  String get weeklyHolidayAllowanceHoursLabel => '주 소정 근로시간';

  @override
  String get suffixWorkDayUnit => '일';

  @override
  String get workSystemDescription0Id =>
      '초과근무 시간만 기록. 인도네시아 PP 35/2021 단계 배율로 계산.';

  @override
  String get workSystemDescription1Id =>
      '시급 또는 일급 지원. 평일 1.5/2.0, 휴일 2/3/4 단계로 계산.';

  @override
  String get workSystemDescription2Id => '전체 근무 기록. 일 유형과 소정근로시간으로 단계 초과근무 계산.';

  @override
  String get workSystemDescription0Sg =>
      '초과근무만 기록. 싱가포르 MOM 휴일 일급 단계와 1.5배 계산.';

  @override
  String get workSystemDescription1Sg =>
      '시급 또는 일급 지원. 평일 소정 초과 1.5배, 휴일 일급 단계, 공휴일은 근무시간×시급+추가 1일분+초과 OT.';

  @override
  String get workSystemDescription2Sg => '전체 근무 기록. 근무일/휴일/공휴일과 소정시간으로 할증 계산.';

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
  String get aiAssistantTitle => 'AI 도우미';

  @override
  String get aiAssistantGreetingOt =>
      '안녕하세요. EasySalary 도우미입니다.\n예: 「오늘 야근 2시간」「이번 달 초과근무」「휴일 근무 계산」';

  @override
  String get aiAssistantGreetingFull =>
      '안녕하세요. EasySalary 도우미입니다.\n예: 「오늘 11시간 근무」「이번 달 초과근무」「휴일 근무 계산」';

  @override
  String get aiAssistantGreetingHourly =>
      '안녕하세요. EasySalary 도우미입니다.\n예: 「오늘 6시간 일함」「이번 달 수입」「휴일 근무 계산」';

  @override
  String get aiModeText => '문자';

  @override
  String get aiModeVoice => '음성';

  @override
  String get aiInputHintOt => '야근 기록, 이번 달 조회, 규칙 질문…';

  @override
  String get aiInputHintFull => '근무 기록, 초과근무 조회, 규칙 질문…';

  @override
  String get aiInputHintHourly => '근무 기록, 수입 조회, 규칙 질문…';

  @override
  String get aiVoiceTapToSpeak => '길게 눌러 말하기';

  @override
  String get aiVoiceStop => '손을 떼면 전송';

  @override
  String get aiVoiceTranscribing => '인식 중…';

  @override
  String get aiVoiceSending => '전송 중…';

  @override
  String aiRequestFailed(Object error) {
    return '요청 실패: $error';
  }

  @override
  String get aiEmptyReply => '답변을 만들지 못했습니다. 다른 표현으로 다시 시도해 주세요.';

  @override
  String get aiProcessedOk => '처리되었습니다.';

  @override
  String get aiSpeechUnavailable =>
      '음성 입력에는 마이크 권한이 필요합니다. 설정에서 허용하거나 텍스트로 입력하세요.';

  @override
  String get aiVoiceEmpty => '알아듣지 못했습니다. 다시 말하거나 텍스트로 입력하세요.';

  @override
  String aiInputTooLong(int max) {
    return '내용이 너무 깁니다(최대 $max자).';
  }

  @override
  String get aiErrorAppCheck =>
      'App Check 검증에 실패했습니다. Firebase Console에 이 기기의 debug token을 등록하세요.';

  @override
  String get aiErrorTimeout => 'AI 요청이 시간 초과되었습니다. 네트워크를 확인한 뒤 다시 시도하세요.';

  @override
  String get aiErrorRateLimit => 'App Check 요청이 너무 많습니다. 5–10분 후 다시 시도하세요.';

  @override
  String get aiErrorFirebaseTimeout =>
      'Firebase 초기화가 시간 초과되었습니다. 네트워크와 App Check를 확인하세요.';

  @override
  String aiErrorDailyLimit(int limit) {
    return '오늘 AI 한도($limit회)를 모두 사용했습니다. 내일 다시 시도하거나 수동으로 기록하세요.';
  }

  @override
  String get aiChatHistory => '대화 기록';

  @override
  String get aiChatNew => '새 대화';

  @override
  String get aiChatEmpty => '대화가 없습니다.\n「새 대화」로 시작하세요.';

  @override
  String get aiChatUntitled => '제목 없는 대화';

  @override
  String get aiChatDeleteTitle => '대화를 삭제할까요?';

  @override
  String get aiChatDeleteContent => '이 대화가 기기에서 삭제됩니다.';

  @override
  String aiChatMessageCount(int count) {
    return '메시지 $count개';
  }

  @override
  String get schedulePageTitle => '근무표';

  @override
  String get scheduleManagementTitle => '근무표 관리';

  @override
  String get workPatternFixed => '고정 근무';

  @override
  String get workPatternRoster => '근무표';

  @override
  String get scheduleShiftTypes => '근무조';

  @override
  String get scheduleNoRule => '아직 근무표가 없습니다. 며칠마다 반복하거나, 요일로 정할 수 있습니다.';

  @override
  String get scheduleSetCycle => '며칠마다';

  @override
  String get scheduleSetWeekdays => '요일로';

  @override
  String scheduleCycleSummary(int work, int rest) {
    return '$work일 근무 $rest일 휴무';
  }

  @override
  String get scheduleWeekdaySummary => '매주 같은 요일';

  @override
  String schedulePlannedHoursValue(String hours) {
    return '근무일 $hours시간';
  }

  @override
  String get scheduleStartDate => '시작일';

  @override
  String get scheduleWorkDays => '근무 일수';

  @override
  String get scheduleRestDays => '휴무 일수';

  @override
  String get schedulePlannedHours => '소정근로시간';

  @override
  String get scheduleRestMark => '휴';

  @override
  String get scheduleHolidayMark => '공';

  @override
  String get scheduleHolidayNote => '공휴일. 이 날의 근무는 그대로';

  @override
  String get scheduleSkipHolidays => '공휴일은 주기에 넣지 않음';

  @override
  String get scheduleSkipHolidaysHint => '이 날은 쉬고, 이후 근무는 뒤로 밀림';

  @override
  String get scheduleHolidaySkipNote => '공휴일. 이 날은 쉬고, 이후 근무는 뒤로 밀림';

  @override
  String get scheduleEditDay => '이 날 수정';

  @override
  String get scheduleFollowRule => '규칙대로';

  @override
  String get scheduleMarkRest => '이 날은 휴무';

  @override
  String get scheduleClearDay => '이 날 해제';

  @override
  String get scheduleThisDayEmpty => '근무 없음';

  @override
  String get scheduleThisDayRest => '휴무';

  @override
  String get scheduleSave => '저장';

  @override
  String get schedulePickWeekday => '하루 이상 선택하세요';

  @override
  String scheduleCycleDay(int day) {
    return '$day일째';
  }

  @override
  String get scheduleEndDate => '종료일';

  @override
  String get scheduleNoEnd => '계속 반복';

  @override
  String get scheduleThisMonth => '이번 달';

  @override
  String get scheduleThisWeek => '이번 주';

  @override
  String get scheduleDeleteSegment => '이 근무표 삭제';

  @override
  String get scheduleAddShift => '근무 하나 더';

  @override
  String get scheduleRemoveShift => '이 근무 빼기';

  @override
  String get scheduleSecondShift => '둘째 근무';
}
