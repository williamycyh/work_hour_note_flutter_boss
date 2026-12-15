// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Thai (`th`).
class AppLocalizationsTh extends AppLocalizations {
  AppLocalizationsTh([String locale = 'th']) : super(locale);

  @override
  String get appTitle => 'EasySalary Boss';

  @override
  String get tabHome => 'หน้าแรก';

  @override
  String get tabClockIn => 'ลงเวลา';

  @override
  String get tabMine => 'โปรไฟล์';

  @override
  String get btnAddOvertime => 'ล่วงเวลา';

  @override
  String get btnAddRecord => 'บันทึกชั่วโมง';

  @override
  String get btnAddHours => 'ชั่วโมงงาน';

  @override
  String get labelNetSalary => 'เงินเดือนสุทธิ';

  @override
  String get labelWorkHours => 'ชั่วโมงทำงาน';

  @override
  String get labelWorkIncome => 'รายได้โดยประมาณ';

  @override
  String get actionCalendar => 'ปฏิทิน';

  @override
  String get actionExport => 'ส่งออก';

  @override
  String get actionBackup => 'สำรองข้อมูล';

  @override
  String get actionStatistics => 'สถิติ';

  @override
  String get sectionTodayRecords => 'บันทึกวันนี้';

  @override
  String get emptyTodayRecords => 'ไม่มีบันทึกวันนี้ แตะเพื่อเพิ่ม';

  @override
  String get emptyTodayRecordsTitle => 'ไม่มีบันทึกวันนี้';

  @override
  String get emptyTodayRecordsHint => 'แตะเพื่อบันทึกชั่วโมงทำงาน';

  @override
  String get dialogDeleteTitle => 'ยืนยันการลบ';

  @override
  String get dialogDeleteContent => 'คุณแน่ใจหรือไม่ว่าต้องการลบบันทึกนี้?';

  @override
  String get btnCancel => 'ยกเลิก';

  @override
  String get btnDelete => 'ลบ';

  @override
  String get btnConfirm => 'ยืนยัน';

  @override
  String get btnStart => 'เริ่มต้น';

  @override
  String get splashTagline => 'บันทึกชั่วโมง คำนวณเงินเดือนง่ายขึ้น';

  @override
  String get splashAgreeText => 'เมื่อแตะ \"เริ่มต้น\" ถือว่าคุณยอมรับ';

  @override
  String get loginAgreePrefix => 'เมื่อสมัครหรือเข้าสู่ระบบ ถือว่าคุณยอมรับ';

  @override
  String get loginAgreeAnd => 'และ';

  @override
  String get splashPrivacyPolicy => 'นโยบายความเป็นส่วนตัว';

  @override
  String get labelJobFilter => 'กรองงาน: ';

  @override
  String get labelAllJobs => 'งานทั้งหมด';

  @override
  String get labelSelectColor => 'เลือกสี';

  @override
  String get labelRecordColorHint =>
      'เลือกสีเพื่อทำเครื่องหมายบันทึกนี้ จะแสดงในปฏิทินและรายการหน้าแรก';

  @override
  String get btnLogin => 'เข้าสู่ระบบ';

  @override
  String get msgBackupStarted => 'กำลังสำรองข้อมูล...';

  @override
  String get msgBackupCompleted => 'สำรองข้อมูลเสร็จสิ้น';

  @override
  String msgBackupFailed(Object error) {
    return 'สำรองข้อมูลล้มเหลว: $error';
  }

  @override
  String msgManualBackupSuccess(Object count) {
    return 'สำรองข้อมูลสำเร็จ: $count รายการ';
  }

  @override
  String get msgBackupNothingPending => 'ไม่มีข้อมูลที่ต้องสำรอง';

  @override
  String get labelLocating => 'กำลังระบุตำแหน่ง...';

  @override
  String get labelLocationUnknownPermission => 'ไม่ทราบ (ไม่มีสิทธิ์)';

  @override
  String get labelLocationUnknown => 'ไม่ทราบ';

  @override
  String get msgClockInSuccess => 'ลงเวลาเข้างานสำเร็จ';

  @override
  String get msgClockInBeforeClockOut => 'กรุณาลงเวลาเข้างานก่อน';

  @override
  String get msgClockOutSuccess => 'ลงเวลาออกงานสำเร็จ';

  @override
  String get msgUpdateClockInFailed =>
      'ไม่สามารถแก้ไขเวลาเข้างานหลังลงเวลาออกงานแล้ว';

  @override
  String get msgUpdateClockInSuccess => 'อัปเดตเวลาเข้างานแล้ว';

  @override
  String get msgUpdateClockOutSuccess => 'อัปเดตเวลาออกงานแล้ว';

  @override
  String msgClockOutSuccessWithHours(Object hours) {
    return 'ออกงานแล้ว ชั่วโมง: $hours';
  }

  @override
  String msgUpdateClockOutSuccessWithHours(Object hours) {
    return 'อัปเดตแล้ว ชั่วโมง: $hours';
  }

  @override
  String get msgPleaseClockInFirst => 'กรุณาลงเวลาเข้างานก่อน';

  @override
  String get msgUndoClockOutNoMatch =>
      'ไม่พบบันทึกการลงเวลาที่ตรงกัน สถานะออกงานถูกยกเลิกแล้ว กรุณาตรวจสอบหรือลบในปฏิทิน';

  @override
  String msgJobWorkHours(Object job, Object hours) {
    return '$job ทำงาน $hours';
  }

  @override
  String get msgPleaseAddJobFirst => 'กรุณาเพิ่มงานก่อน';

  @override
  String get msgPleaseSetHourlyBase => 'กรุณาตั้งค่าค่าแรงรายชั่วโมงก่อน';

  @override
  String get msgPleaseSetSalary => 'กรุณาตั้งค่าเงินเดือนก่อน';

  @override
  String msgSaveFailed(Object error) {
    return 'บันทึกล้มเหลว: $error';
  }

  @override
  String get labelPleaseSelectJob => 'กรุณาเลือกงาน';

  @override
  String get labelPleaseSetCompanyName => 'กรุณาตั้งชื่อบริษัทก่อน';

  @override
  String get labelJobDefault => 'งาน';

  @override
  String get btnUpdateClock => 'อัปเดตเวลา';

  @override
  String get labelNotClocked => 'ยังไม่ได้ลงเวลา';

  @override
  String msgClockedAt(Object time) {
    return 'ลงเวลาแล้ว $time';
  }

  @override
  String get btnClockIn => 'ลงเวลาเข้างาน';

  @override
  String get btnClockOut => 'ลงเวลาออกงาน';

  @override
  String get btnClocked => 'ลงเวลาแล้ว';

  @override
  String get incompletePunchBannerTitle => 'การลงเวลายังไม่ครบ';

  @override
  String incompletePunchBannerMessage(String date, String time) {
    return '$date $time เข้างานแล้ว ยังไม่ออกงาน';
  }

  @override
  String get btnMakeUpClockOut => 'ลงเวลาออกงาน';

  @override
  String get btnClockOutNow => 'ออกงานทันที';

  @override
  String get btnDismissIncompletePunch => 'ยกเลิก';

  @override
  String get dialogDismissIncompleteTitle => 'ยกเลิกการลงเวลานี้?';

  @override
  String get dialogDismissIncompleteContent =>
      'จะลบการลงเวลาเข้างานของวันนั้น และจะไม่นับเป็นชั่วโมงทำงาน';

  @override
  String get notificationIncompletePunchTitle => 'มีการลงเวลาที่ยังไม่ครบ';

  @override
  String notificationIncompletePunchBody(String date, String time) {
    return '$date $time เข้างานแล้ว — กรุณาลงเวลาออกงาน';
  }

  @override
  String get labelLoginClick => 'แตะเพื่อเข้าสู่ระบบ';

  @override
  String get labelGuestMode => 'โหมดแขก';

  @override
  String get labelClickAvatarLogin => 'เข้าสู่ระบบเพื่อซิงค์ข้อมูล';

  @override
  String get labelDataEncryptionOn => 'เปิดใช้การเข้ารหัสข้อมูลแล้ว';

  @override
  String get labelUser => 'ผู้ใช้';

  @override
  String get labelNotLoggedIn => 'ยังไม่เข้าสู่ระบบ';

  @override
  String get labelClockIn => 'ลงเวลาเข้างาน';

  @override
  String get labelClockOut => 'ลงเวลาออกงาน';

  @override
  String get notificationClockInTitle => 'สวัสดีตอนเช้า! อย่าลืมลงเวลาเข้างาน';

  @override
  String get notificationClockInBody =>
      'พร้อมทำงานแล้วหรือยัง? อย่าลืมลงเวลาเริ่มงาน!';

  @override
  String get notificationClockOutTitle => 'เยี่ยมมาก! ถึงเวลาลงเวลาออกงาน';

  @override
  String get notificationClockOutBody =>
      'ถึงเวลากลับบ้านแล้ว! อย่าลืมลงเวลาออกงาน';

  @override
  String notificationShiftClockInTitle(String shift) {
    return '「$shift」แจ้งเตือนเข้างาน';
  }

  @override
  String notificationShiftClockOutTitle(String shift) {
    return '「$shift」แจ้งเตือนออกงาน';
  }

  @override
  String get notificationWorkHoursTitle => 'แจ้งเตือนชั่วโมงทำงาน';

  @override
  String get notificationWorkHoursBody => 'อย่าลืมบันทึกชั่วโมงทำงานวันนี้!';

  @override
  String get msgLogout => 'ออกจากระบบแล้ว';

  @override
  String get menuDeleteAccount => 'ลบบัญชี';

  @override
  String get dialogDeleteAccountTitle => 'ลบบัญชี';

  @override
  String get dialogDeleteAccountContent =>
      'การดำเนินการนี้ไม่สามารถย้อนกลับได้ บัญชีและข้อมูลสำรองบนคลาวด์ทั้งหมดจะถูกลบถาวร คุณแน่ใจหรือไม่ว่าต้องการดำเนินการต่อ?';

  @override
  String get msgDeleteAccountSuccess => 'ลบบัญชีแล้ว';

  @override
  String msgDeleteAccountFailed(Object error) {
    return 'ลบบัญชีล้มเหลว: $error';
  }

  @override
  String get msgDeleteAccountReauthRequired =>
      'เพื่อความปลอดภัย กรุณาออกจากระบบ เข้าสู่ระบบใหม่ แล้วจึงลบบัญชี';

  @override
  String get btnDeleteAccountConfirm => 'ลบ';

  @override
  String get dialogLogoutTitle => 'ออกจากระบบ';

  @override
  String get dialogLogoutContent => 'คุณแน่ใจหรือไม่ว่าต้องการออกจากระบบ?';

  @override
  String get msgLoginRequired => 'กรุณาเข้าสู่ระบบก่อน';

  @override
  String msgInviteShare(Object inviteCode) {
    return 'ฉันใช้แอป EasySalary ใช้รหัสเชิญของฉัน: $inviteCode เพื่อรับสิทธิ์ Pro!';
  }

  @override
  String get dialogInviteCodeTitle => 'ใส่รหัสเชิญ';

  @override
  String get inputInviteCodeHint => 'ใส่รหัสเชิญของเพื่อน';

  @override
  String get msgInviteCodeSuccess => 'แลกรหัสเชิญสำเร็จ!';

  @override
  String get msgInviteCodeFailed =>
      'แลกรหัสล้มเหลว ตรวจสอบรหัสหรือว่าแลกไปแล้ว';

  @override
  String get btnLogout => 'ออกจากระบบ';

  @override
  String get btnLoginImmediately => 'เข้าสู่ระบบเลย';

  @override
  String get menuVipStatus => 'สถานะ Pro';

  @override
  String get labelActivated => 'เปิดใช้งานแล้ว';

  @override
  String get labelNotActivated => 'ยังไม่เปิดใช้งาน';

  @override
  String menuPro(String appName) {
    return '$appName พรีเมียม';
  }

  @override
  String get proPaywallTitle => 'อัปเกรดเป็นพรีเมียม';

  @override
  String proPaywallHeadline(String appName) {
    return 'อัปเกรดเป็น $appName พรีเมียม';
  }

  @override
  String get proPaywallSubtitle =>
      'สำรองอัตโนมัติ กู้คืนจากคลาวด์ และส่งออกรายงาน';

  @override
  String proSaveBadge(int percent) {
    return 'ประหยัด $percent%';
  }

  @override
  String proYearlyPerMonthHint(String price) {
    return 'เฉลี่ย $price/เดือน';
  }

  @override
  String proMonthlyBilledHint(String price) {
    return '$price/เดือน';
  }

  @override
  String get proLinkTerms => 'เงื่อนไขการใช้บริการ';

  @override
  String get proLinkPrivacy => 'นโยบายความเป็นส่วนตัว';

  @override
  String get proFeatureAi => 'ใช้ผู้ช่วย AI ได้มากขึ้นต่อวัน';

  @override
  String get proFeatureBackup => 'สำรองข้อมูลขึ้นคลาวด์อัตโนมัติ';

  @override
  String get proFeatureRestore => 'กู้คืนข้อมูลจากคลาวด์';

  @override
  String get proFeatureExport => 'ส่งออกรายงานเวลาทำงานและเงินเดือน';

  @override
  String get proSubscribeMonthly => 'รายเดือน';

  @override
  String get proSubscribeYearly => 'รายปี';

  @override
  String get proSubscribeLifetime => 'ซื้อขาดตลอดชีพ';

  @override
  String get proManageSubscription => 'จัดการการสมัครสมาชิก';

  @override
  String get proLifetimeOwnedCta => 'เสร็จสิ้น';

  @override
  String get proActiveHeadline => 'คุณเปิดใช้พรีเมียมแล้ว';

  @override
  String proActiveLead(String store) {
    return 'ฟีเจอร์ด้านล่างพร้อมใช้งาน หากต้องการยกเลิกหรือเปลี่ยนแพ็กเกจ ให้ไปที่การตั้งค่า $store';
  }

  @override
  String get proActiveLeadLifetime =>
      'คุณซื้อพรีเมียมแบบซื้อขาดแล้ว ฟีเจอร์ด้านล่างใช้ได้ถาวร';

  @override
  String get proBenefitsTitle => 'สิทธิประโยชน์พรีเมียม';

  @override
  String get proPlansTitle => 'เลือกแพ็กเกจ';

  @override
  String get proUpgradeCta => 'อัปเกรดเลย';

  @override
  String get proRestorePurchases => 'กู้คืนการซื้อ';

  @override
  String get proRestoreSuccess => 'กู้คืนพรีเมียมแล้ว';

  @override
  String get proRestoreNothing => 'ไม่พบรายการซื้อที่กู้คืนได้';

  @override
  String get proPurchaseSuccess => 'เปิดใช้พรีเมียมแล้ว';

  @override
  String get proPurchaseFailed => 'ซื้อไม่สำเร็จ กรุณาลองอีกครั้ง';

  @override
  String get proOfferingsUnavailable => 'โหลดแพ็กเกจไม่ได้ กรุณาลองใหม่ภายหลัง';

  @override
  String get proNotConfigured =>
      'ยังไม่สามารถซื้อได้ชั่วคราว กรุณาลองใหม่ภายหลัง';

  @override
  String proLegalNote(String store) {
    return 'ชำระเงินผ่าน $store และต่ออายุอัตโนมัติ ยกเลิกได้ตลอดเวลาในการตั้งค่า $store';
  }

  @override
  String get proAiQuotaExceeded =>
      'ใช้ AI ครบโควต้าวันนี้แล้ว อัปเกรดพรีเมียมเพื่อเพิ่มจำนวนครั้งต่อวัน';

  @override
  String get proAutoBackupNeedsPro =>
      'การสำรองอัตโนมัติเป็นฟีเจอร์พรีเมียม 「สำรองทันที」ยังใช้ฟรีได้';

  @override
  String get proCloudRestoreNeedsPro => 'การกู้คืนจากคลาวด์เป็นฟีเจอร์พรีเมียม';

  @override
  String get proBadgeLabel => 'พรีเมียม';

  @override
  String get exportFormatCsv => 'CSV';

  @override
  String get exportFormatPdf => 'รายงาน PDF';

  @override
  String get exportPdfTitle => 'รายงานเวลาทำงาน';

  @override
  String get menuAutoBackup => 'สำรองอัตโนมัติ';

  @override
  String get msgLoginRequiredBackup => 'กรุณาเข้าสู่ระบบเพื่อสำรองข้อมูล';

  @override
  String get menuBackupNow => 'สำรองตอนนี้';

  @override
  String labelUnsyncedItems(Object count) {
    return 'ยังไม่ได้ซิงค์ $count รายการ';
  }

  @override
  String get labelAllBackedUp => 'สำรองครบแล้ว';

  @override
  String get menuRestoreFromCloud => 'กู้คืนจากคลาวด์';

  @override
  String get dialogSyncCloudTitle => 'ซิงค์ข้อมูลคลาวด์';

  @override
  String get dialogSyncCloudDesc =>
      'รวมบันทึกข้ามอุปกรณ์อัตโนมัติเพื่อให้ข้อมูลเป็นปัจจุบัน ข้อมูลในเครื่องเดิมจะไม่ถูกเขียนทับ';

  @override
  String get labelSyncProgress => 'ความคืบหน้าการซิงค์';

  @override
  String get msgSyncCompleted => 'ซิงค์เสร็จสิ้น';

  @override
  String msgSyncCompletedWithCounts(Object workRecords) {
    return 'กู้คืนบันทึกการทำงาน $workRecords รายการ';
  }

  @override
  String msgSyncFailed(Object error) {
    return 'ซิงค์ล้มเหลว: $error';
  }

  @override
  String get btnSyncNow => 'ซิงค์เลย';

  @override
  String get msgLoginRequiredBackupNow => 'กรุณาเข้าสู่ระบบเพื่อสำรองข้อมูล';

  @override
  String menuInvite(Object count) {
    return 'เชิญเพื่อน ($count คน)';
  }

  @override
  String get menuInviteSubtitle => 'เชิญผู้ใช้ใหม่ ทั้งคู่ได้รับ Pro';

  @override
  String get menuInputInviteCode => 'ใส่รหัสเชิญ';

  @override
  String get menuSettings => 'การตั้งค่า';

  @override
  String get menuAbout => 'เกี่ยวกับแอป';

  @override
  String get menuShareApp => 'แชร์แอป';

  @override
  String get msgShareApp =>
      'ช่วงนี้ใช้ EasySalary บันทึกชั่วโมงงานกับคิดเงินเดือน สะดวกขึ้นเยอะเลย! ค่าล่วงเวลาเงินเดือนคำนวณให้เลย แนะนำลองดูนะ~';

  @override
  String get menuFeedback => 'ข้อเสนอแนะ';

  @override
  String get menuRateApp => 'ให้คะแนนเรา ⭐⭐⭐⭐⭐';

  @override
  String get export_header_shift => 'กะ';

  @override
  String get export_header_normal_wage => 'ค่าแรงปกติ';

  @override
  String get export_header_leave_deduction => 'ยอดหักการลา';

  @override
  String get export_header_leave_duration_hours => 'ระยะเวลาลา (ชั่วโมง)';

  @override
  String get export_header_work_day_type => 'ประเภทวันทำงาน';

  @override
  String get export_header_is_emergency => 'งานฉุกเฉิน';

  @override
  String get export_header_late_night_duration => 'ระยะเวลากลางคืน (ชั่วโมง)';

  @override
  String get export_header_late_night_wage => 'ค่าจ้างกลางคืน';

  @override
  String get export_dialog_select_fields => 'เลือกฟิลด์ส่งออก';

  @override
  String get export_dialog_section_basic => 'ฟิลด์พื้นฐาน';

  @override
  String get export_dialog_section_income => 'เกี่ยวกับรายได้';

  @override
  String get export_dialog_section_leave => 'การลาและประเภท';

  @override
  String get export_error_file_not_exists => 'ไม่พบไฟล์แล้ว';

  @override
  String export_error_cannot_open_file(Object msg) {
    return 'ไม่สามารถเปิดไฟล์: $msg';
  }

  @override
  String get export_error_share_failed => 'แชร์ล้มเหลว';

  @override
  String get export_confirm_delete_title => 'ยืนยันการลบ';

  @override
  String export_confirm_delete_content(Object fileName) {
    return 'ลบไฟล์ที่ส่งออกนี้?\n$fileName';
  }

  @override
  String get export_button_delete => 'ลบ';

  @override
  String get export_error_select_one_field => 'กรุณาเลือกอย่างน้อย 1 ฟิลด์';

  @override
  String get export_history_prev_cycle => 'รอบก่อนหน้า';

  @override
  String get export_history_next_cycle => 'รอบถัดไป';

  @override
  String get export_history_title => 'ประวัติการส่งออก';

  @override
  String get export_button_share => 'แชร์';

  @override
  String labelDeviceId(Object deviceId) {
    return 'รหัสอุปกรณ์: $deviceId';
  }

  @override
  String get reminderBefore5Min => '5 นาทีก่อนเริ่มงาน';

  @override
  String get reminderBefore10Min => '10 นาทีก่อนเริ่มงาน';

  @override
  String get reminderBefore15Min => '15 นาทีก่อนเริ่มงาน';

  @override
  String get reminderBefore30Min => '30 นาทีก่อนเริ่มงาน';

  @override
  String get reminderBefore1Hour => '1 ชั่วโมงก่อนเริ่มงาน';

  @override
  String get reminderAfter5Min => '5 นาทีหลังเลิกงาน';

  @override
  String get reminderAfter10Min => '10 นาทีหลังเลิกงาน';

  @override
  String get reminderAfter15Min => '15 นาทีหลังเลิกงาน';

  @override
  String get reminderAfter30Min => '30 นาทีหลังเลิกงาน';

  @override
  String get reminderAfter1Hour => '1 ชั่วโมงหลังเลิกงาน';

  @override
  String get reminderAtClockOutTime => 'เวลาเลิกงาน';

  @override
  String get dialogSelectReminderTime => 'เลือกเวลาแจ้งเตือน';

  @override
  String get dialogSelectClockInTime => 'เลือกเวลาเข้างาน';

  @override
  String get dialogSelectClockOutTime => 'เลือกเวลาออกงาน';

  @override
  String get labelClockInTime => 'เวลาเข้างาน';

  @override
  String get labelClockOutTime => 'เวลาออกงาน';

  @override
  String get labelReminderTime => 'เวลาแจ้งเตือน';

  @override
  String msgUrlLaunchFailed(Object url) {
    return 'ไม่สามารถเปิด URL: $url';
  }

  @override
  String get msgCheckingUpdate => 'กำลังตรวจสอบอัปเดต...';

  @override
  String get menuCheckUpdate => 'ตรวจสอบอัปเดต';

  @override
  String get dialogCheckUpdateTitle => 'ตรวจสอบอัปเดต';

  @override
  String get msgAppIsLatest => 'แอปเป็นเวอร์ชันล่าสุดแล้ว';

  @override
  String get appBarTitleAbout => 'เกี่ยวกับเรา';

  @override
  String get menuTerms => 'ข้อตกลงผู้ใช้';

  @override
  String get menuPrivacy => 'นโยบายความเป็นส่วนตัว';

  @override
  String get menuContact => 'ติดต่อนักพัฒนา';

  @override
  String get dialogAddHourlyWageTitle => 'เพิ่มงาน';

  @override
  String get dialogEditHourlyWageTitle => 'แก้ไขงาน';

  @override
  String get labelJobName => 'ชื่องาน';

  @override
  String get hintJobName => 'ใส่ชื่องาน';

  @override
  String get labelHourlyWage => 'ค่าแรงรายชั่วโมง';

  @override
  String get emptyHourlyWageJobs => 'ยังไม่มีงาน แตะเพื่อเพิ่ม';

  @override
  String get hourlyJobReorderHint => 'กดค้างแล้วลากเพื่อจัดเรียง';

  @override
  String get btnAdd => 'เพิ่ม';

  @override
  String get labelAgreedHourlyWage => 'ค่าจ้างรายชั่วโมงที่ตกลง';

  @override
  String get labelWageModeHourly => 'รายชั่วโมง';

  @override
  String get labelWageModeDaily => 'รายวัน';

  @override
  String get labelDailyWage => 'ค่าจ้างรายวัน';

  @override
  String get labelStandardHoursPerDay => 'ชั่วโมงทำงานมาตรฐานต่อวัน';

  @override
  String get hintStandardHoursPerDay => 'กรุณาใส่ชั่วโมงทำงานมาตรฐานต่อวัน';

  @override
  String get labelDerivedHourlyWage => 'เทียบเท่าค่าจ้างรายชั่วโมง';

  @override
  String get btnFullAttendance => 'เต็มวัน';

  @override
  String get hintDailyWage => 'กรุณาใส่ค่าจ้างรายวัน';

  @override
  String get hintAgreedHourlyWage => 'ใส่ค่าแรงรายชั่วโมงที่ตกลง';

  @override
  String get labelHasAllowance => 'มีเบี้ยเลี้ยงหรือไม่?';

  @override
  String get labelAllowanceAmount => 'เบี้ยเลี้ยงอื่นๆ';

  @override
  String get hintAllowanceAmount => 'ใส่จำนวนเบี้ยเลี้ยง';

  @override
  String get labelNormalWorkingHours => 'ชั่วโมงทำงานปกติเดือนนี้';

  @override
  String get hintNormalWorkingHours => 'ใส่ชั่วโมงทำงานปกติ';

  @override
  String get labelOvertimeBaseHourlyWage => 'ค่าแรงรายชั่วโมงวันทำงานปกติ';

  @override
  String get labelYes => 'ใช่';

  @override
  String get labelNo => 'ไม่';

  @override
  String get suffixHourlySalary => '/ชั่วโมง';

  @override
  String get dialogSetAttendanceDayTitle => 'ตั้งวันเริ่มรอบคำนวณเงินเดือน';

  @override
  String get dialogSetAttendanceDayDesc =>
      'รอบคำนวณเงินเดือนเริ่มในวันนี้ของทุกเดือน';

  @override
  String get hintInputAttendanceDay => 'ใส่วันที่ (1-31)';

  @override
  String get suffixDay => '';

  @override
  String get dialogSetWorkDaysTitle => 'ตั้งวันทำงาน';

  @override
  String get sectionCurrentWorkSystem => 'ระบบการทำงานปัจจุบัน';

  @override
  String get sectionRelatedSettings => 'การตั้งค่าที่เกี่ยวข้อง';

  @override
  String get settingSalarySettings => 'ตั้งค่าเงินเดือน';

  @override
  String labelBaseSalary(Object salary) {
    return 'เงินเดือนฐาน: ฿$salary/เดือน';
  }

  @override
  String get labelOvertimeHourlySalary => 'ค่าล่วงเวลา / ค่าจ้างรายชั่วโมง';

  @override
  String get settingAttendanceCycle => 'รอบคำนวณ';

  @override
  String get payPeriodSettingsTitle => 'รอบคำนวณ';

  @override
  String get payPeriodSettingsPageTitle => 'ตั้งค่ารอบคำนวณ';

  @override
  String get payPeriodSalaryCycleTitle => 'รอบคำนวณเงินเดือน';

  @override
  String get payPeriodSalaryCycleDesc =>
      'ฐานเงินเดือน ค่าเบี้ยเลี้ยง หักเงิน และวันทำงานคำนวณตามรอบนี้';

  @override
  String get payPeriodOvertimeCycleTitle => 'รอบคำนวณค่าล่วงเวลา';

  @override
  String get payPeriodOvertimeCycleDesc =>
      'ชั่วโมงและค่าล่วงเวลาคำนวณตามรอบนี้ (อาจต่างจากรอบเงินเดือน)';

  @override
  String get payPeriodTypeWeekly => 'รายสัปดาห์';

  @override
  String get payPeriodTypeBiweekly => 'ทุก 2 สัปดาห์';

  @override
  String get payPeriodTypeSemiMonthly => 'ครึ่งเดือน';

  @override
  String get payPeriodTypeMonthly => 'รายเดือน';

  @override
  String get payPeriodWeekStartLabel => 'วันเริ่มรอบเงินเดือน';

  @override
  String get payPeriodBiweeklyAnchorHint => 'นับรอบทุก 14 วันจากวันนี้';

  @override
  String get payPeriodSemiMonthlyDesc => 'วันที่ 1–15 / 16–สิ้นเดือน';

  @override
  String get payPeriodPickBiweeklyAnchor => 'เลือกวันเริ่มรอบ';

  @override
  String payPeriodPreviewCurrent(Object range) {
    return 'รอบเงินเดือน: $range';
  }

  @override
  String payPeriodSummaryWeekly(Object weekday) {
    return 'รายสัปดาห์·เริ่ม$weekday';
  }

  @override
  String payPeriodSummaryBiweekly(Object range) {
    return 'ทุก 2 สัปดาห์ $range';
  }

  @override
  String get overtimePayPeriodSplitTitle => 'รอบคำนวณค่าล่วงเวลา';

  @override
  String get overtimePayPeriodSplitDesc =>
      'ค่าล่วงเวลาคำนวณแยกจากรอบเงินเดือนได้';

  @override
  String get overtimePayPeriodStartDesc => 'วันเริ่มต้นของเดือน';

  @override
  String overtimePayPeriodPreview(Object range) {
    return 'รอบค่าล่วงเวลา: $range';
  }

  @override
  String overtimePayPeriodStatsHint(Object range) {
    return 'รอบค่าล่วงเวลา: $range';
  }

  @override
  String get overtimePayPeriodModeSame => 'เหมือนรอบเงินเดือน';

  @override
  String get overtimePayPeriodModePrevious => 'รอบก่อนหน้า';

  @override
  String get overtimePayPeriodModeNext => 'รอบถัดไป';

  @override
  String get overtimePayPeriodModeCustom =>
      'กำหนดเอง (เริ่มวันที่ของแต่ละเดือน)';

  @override
  String overtimePayPeriodPreviewSalary(Object range) {
    return 'รอบเงินเดือน: $range';
  }

  @override
  String overtimePayPeriodPreviewOvertime(Object range) {
    return 'รอบค่าล่วงเวลา: $range';
  }

  @override
  String labelAttendanceCycleCustom(Object startDay, Object endDay) {
    return '$startDay ถึง $endDay เดือนถัดไป';
  }

  @override
  String get labelAttendanceCycleDefault => 'วันที่ 1 ถึงสิ้นเดือน';

  @override
  String get labelAttendanceCyclePickerDefault =>
      'รายเดือน: วันที่ 1 ถึงสิ้นเดือน';

  @override
  String labelAttendanceCyclePickerOption(Object startDay, Object endDay) {
    return 'รายเดือน: $startDay ถึง $endDay เดือนถัดไป';
  }

  @override
  String get settingMonthlyStandardHours => 'ชั่วโมงมาตรฐานรายเดือน';

  @override
  String get settingWorkDays => 'ตั้งค่าวันทำงาน';

  @override
  String get workSystemOvertime => 'ล่วงเวลาอย่างเดียว';

  @override
  String get workSystemHourly => 'รายชั่วโมงหรือรายวัน';

  @override
  String get workSystemComprehensive => 'โหมดบันทึกครบ';

  @override
  String get workSystemMonthlyThreshold => 'ล่วงเวลารายเดือน';

  @override
  String get appBarTitleWorkSystem => 'ระบบการทำงาน';

  @override
  String get weekdayMon => 'จ.';

  @override
  String get weekdayTue => 'อ.';

  @override
  String get weekdayWed => 'พ.';

  @override
  String get weekdayThu => 'พฤ.';

  @override
  String get weekdayFri => 'ศ.';

  @override
  String get weekdaySat => 'ส.';

  @override
  String get weekdaySun => 'อา.';

  @override
  String get appBarTitleSalarySettings => 'ตั้งค่าเงินเดือน';

  @override
  String get labelMonthlySalary => 'เงินเดือนรายเดือน';

  @override
  String get labelSalaryEffectiveDate => 'วันที่มีผล';

  @override
  String get appBarTitleSalaryHistory => 'ประวัติเงินเดือน';

  @override
  String get msgSalaryHistoryEmpty =>
      'ยังไม่มีประวัติเงินเดือน บันทึกการตั้งค่าแล้วจะแสดงที่นี่';

  @override
  String get dialogDeleteSalaryHistoryContent =>
      'ลบแล้ววันที่มีผลนี้จะไม่ใช้คำนวณเงินเดือนพื้นฐาน ต้องการลบหรือไม่?';

  @override
  String get hintVoidLaterSalaryHistory =>
      'หลังบันทึก ประวัติเงินเดือนที่ใหม่กว่าวันที่มีผลนี้จะถูกยกเลิก และใช้เงินเดือนครั้งนี้เป็นหลัก\nบันทึกการลงเวลาและชั่วโมงทำงานจะไม่ได้รับผลกระทบ';

  @override
  String get labelSalaryHistoryCurrent => 'ใช้ปัจจุบัน';

  @override
  String get labelSalaryHistoryVoided => 'ไม่ใช้แล้ว';

  @override
  String get btnChangeJob => 'เปลี่ยนงาน';

  @override
  String get appBarTitleNewJobSalarySettings => 'ตั้งค่าเงินเดือนงานใหม่';

  @override
  String get dialogChangeJobTitle => 'เปลี่ยนงาน';

  @override
  String get dialogChangeJobContent =>
      'จะไปหน้าตั้งค่างานใหม่ ให้กรอกบริษัทและเงินเดือนใหม่ บันทึกเวลาและประวัติงานเดิมยังอยู่ และจะบันทึกเป็นงานใหม่ในประวัติเงินเดือน';

  @override
  String get labelHourlySalary => 'ค่าจ้างรายชั่วโมง';

  @override
  String get labelDeduction => 'หัก';

  @override
  String get sectionOvertimeSettings => 'ตั้งค่าล่วงเวลา';

  @override
  String get labelOvertimeMultiplier => 'ตัวคูณล่วงเวลา:';

  @override
  String get dialogConfirmSaveTitle => 'ยืนยันการบันทึก';

  @override
  String get btnSave => 'บันทึก';

  @override
  String get btnSaveChanges => 'บันทึกการเปลี่ยนแปลง';

  @override
  String get msgSaveSuccess => 'บันทึกสำเร็จ';

  @override
  String get overtimeNormal => 'ค่าล่วงเวลาวันทำงานปกติ';

  @override
  String get overtimeWeekend => 'ค่าทำงาน/ล่วงเวลาวันหยุดประจำสัปดาห์';

  @override
  String get overtimeHoliday => 'ค่าทำงาน/ล่วงเวลาวันหยุดนักขัตฤกษ์';

  @override
  String get actionAdd => 'เพิ่ม';

  @override
  String get titleHourlyWage => 'ค่าแรงรายชั่วโมง';

  @override
  String get hintInputName => 'ใส่ชื่อ';

  @override
  String get hintInputRate => 'ใส่อัตรา';

  @override
  String get overtimeNight => 'ล่วงเวลากลางคืน';

  @override
  String get overtimeOther => 'ล่วงเวลาอื่นๆ';

  @override
  String get labelNormal => 'ปกติ';

  @override
  String get labelWeekend => 'วันหยุดประจำสัปดาห์';

  @override
  String get labelHoliday => 'วันหยุดนักขัตฤกษ์';

  @override
  String get labelWeekday => 'วันทำงานปกติ';

  @override
  String get labelRestDay => 'วันหยุดประจำสัปดาห์';

  @override
  String get labelHolidayDay => 'วันหยุดนักขัตฤกษ์';

  @override
  String get labelStatutoryHoliday => 'วันหยุดนักขัตฤกษ์';

  @override
  String get labelWorkDayType => 'ประเภทวันทำงาน';

  @override
  String get labelNight => 'กลางคืน';

  @override
  String get labelOther => 'อื่นๆ';

  @override
  String get suffixMultiplier => 'x';

  @override
  String get currencySymbol => '฿';

  @override
  String get suffixHourlyRate => '฿/ชม.';

  @override
  String get tabOvertimeStats => 'สถิติล่วงเวลา';

  @override
  String get tabMonthlySalary => 'รายละเอียดเงินเดือน';

  @override
  String get labelOvertimeIncome => 'รายได้ล่วงเวลา';

  @override
  String get labelOvertimeDays => 'วันล่วงเวลา';

  @override
  String get labelOvertimeDuration => 'ชั่วโมงล่วงเวลา';

  @override
  String get labelOvertimeDurationDist => 'สัดส่วนชั่วโมงล่วงเวลา';

  @override
  String get labelSummary => 'สรุป';

  @override
  String get labelOvertimeOverview => 'ภาพรวมล่วงเวลา';

  @override
  String get overtimeOverviewByDayType => 'ตามประเภทวัน';

  @override
  String get overtimeOverviewByRate => 'ตามอัตรา';

  @override
  String get labelNoOvertimeData => 'ไม่มีข้อมูลล่วงเวลาในรอบนี้';

  @override
  String get labelOvertimeIncomeAnalysis => 'วิเคราะห์รายได้';

  @override
  String get labelNoData => 'ไม่มีข้อมูล';

  @override
  String get labelBasicItems => 'รายการพื้นฐาน';

  @override
  String get labelBasicSalary => 'เงินเดือนฐาน';

  @override
  String get labelOvertimeSalary => 'เงินเดือนล่วงเวลา';

  @override
  String get labelSubsidyItems => 'รายการเบี้ยเลี้ยง';

  @override
  String get btnManageSubsidies => 'จัดการเบี้ยเลี้ยง';

  @override
  String get labelDeductionItems => 'รายการหัก';

  @override
  String get btnManageDeductions => 'จัดการรายการหัก';

  @override
  String get labelNetIncomeMonthly => 'รายได้สุทธิ (รายเดือน)';

  @override
  String get labelTotalIncome => 'รายได้รวม';

  @override
  String get labelTotalDeduction => 'หักรวม:';

  @override
  String get btnImportLastMonthConfig => 'นำเข้าการตั้งค่ารอบก่อนหน้า';

  @override
  String get msgImportLastMonthNoData =>
      'ไม่มีข้อมูลการตั้งค่าสำหรับรอบก่อนหน้า';

  @override
  String msgImportLastMonthSuccess(int count) {
    return 'นำเข้า $count รายการ';
  }

  @override
  String msgImportLastMonthPartial(int imported, int skipped) {
    return 'นำเข้า $imported รายการ $skipped รายการมีอยู่แล้วจึงข้าม';
  }

  @override
  String get msgImportLastMonthAllExists =>
      'มีรายการครบแล้ว ไม่มีอะไรให้นำเข้า';

  @override
  String msgImportLastMonthFailed(Object error) {
    return 'นำเข้าล้มเหลว: $error';
  }

  @override
  String get labelPayableAmount => 'ยอดจ่าย:';

  @override
  String get labelHourlyWorkIncome => 'ค่าจ้างรายชั่วโมง';

  @override
  String get btnDeletePermanent => 'ลบถาวร';

  @override
  String dialogEditTitle(Object name) {
    return 'แก้ไข - $name';
  }

  @override
  String get labelItemName => 'ชื่อรายการ';

  @override
  String get btnDeleteItem => 'ลบรายการ';

  @override
  String dialogAddTitle(Object title) {
    return 'เพิ่ม $title';
  }

  @override
  String btnCustomAdd(Object title) {
    return 'เพิ่ม $title กำหนดเอง';
  }

  @override
  String get tooltipBack => 'กลับ';

  @override
  String get labelWelcomeBack => 'ยินดีต้อนรับกลับ';

  @override
  String get labelLoginMethod => 'เลือกวิธีเข้าสู่ระบบ';

  @override
  String get btnLoginGoogle => 'ดำเนินการต่อด้วย Google';

  @override
  String get btnLoginApple => 'ดำเนินการต่อด้วย Apple';

  @override
  String get btnLoginEmail => 'เข้าสู่ระบบ/สมัครด้วยอีเมล';

  @override
  String get titleCreateAccount => 'สร้างบัญชี';

  @override
  String get titleEmailLogin => 'เข้าสู่ระบบด้วยอีเมล';

  @override
  String get labelEmail => 'อีเมล';

  @override
  String get hintEmail => 'name@example.com';

  @override
  String get labelPassword => 'รหัสผ่าน';

  @override
  String get btnSignUp => 'สมัครสมาชิก';

  @override
  String get btnLoginAction => 'เข้าสู่ระบบ';

  @override
  String get labelHasAccount => 'มีบัญชีแล้ว? ';

  @override
  String get labelNoAccount => 'ยังไม่มีบัญชี? ';

  @override
  String get btnGoSignUp => 'สมัครสมาชิก';

  @override
  String get msgInputEmailPassword => 'ใส่อีเมลและรหัสผ่าน';

  @override
  String get titleEmailRegistered => 'อีเมลนี้ลงทะเบียนแล้ว';

  @override
  String get contentEmailRegistered =>
      'อีเมลนี้ลงทะเบียนแล้ว\n\nหากคุณใช้ Google หรือ Apple กรุณาใช้ปุ่มเหล่านั้น\n\nหากเป็นบัญชีอีเมล กรุณาเข้าสู่ระบบ';

  @override
  String get btnGoEmailLogin => 'ไปหน้าเข้าสู่ระบบ';

  @override
  String get msgWeakPassword => 'รหัสผ่านอ่อนเกินไป';

  @override
  String get btnForgotPassword => 'ลืมรหัสผ่าน?';

  @override
  String get titleForgotPassword => 'ลืมรหัสผ่าน';

  @override
  String get titleEmailSent => 'ตรวจสอบอีเมลของคุณ';

  @override
  String get btnResetPassword => 'รีเซ็ตรหัสผ่าน';

  @override
  String get msgForgotPasswordHint => 'ใส่อีเมลของคุณ เราจะส่งลิงก์รีเซ็ตให้';

  @override
  String get msgPasswordResetSent =>
      'ส่งอีเมลรีเซ็ตรหัสผ่านแล้ว กรุณาตรวจสอบกล่องจดหมาย';

  @override
  String get msgEnterEmailToReset => 'กรุณาใส่อีเมลของคุณก่อน';

  @override
  String get msgInvalidEmail => 'รูปแบบอีเมลไม่ถูกต้อง';

  @override
  String get msgLoginError =>
      'เข้าสู่ระบบไม่สำเร็จ\nคำแนะนำ: หากเคยลงทะเบียนด้วย Google/Apple กรุณาลองเข้าสู่ระบบด้วยช่องทางดังกล่าว';

  @override
  String get msgUserNotFound =>
      'อีเมลนี้ยังไม่ได้ลงทะเบียน กรุณาสมัครสมาชิกก่อน';

  @override
  String get msgWrongPassword => 'รหัสผ่านไม่ถูกต้อง กรุณาลองอีกครั้ง';

  @override
  String get msgTooManyRequests => 'พยายามหลายครั้งเกินไป กรุณาลองใหม่ภายหลัง';

  @override
  String get msgUserDisabled => 'บัญชีนี้ถูกปิดใช้งานแล้ว';

  @override
  String get msgLoggingInPleaseWait => 'กำลังเข้าสู่ระบบ กรุณารอสักครู่...';

  @override
  String msgOperationFailed(Object error) {
    return 'ดำเนินการล้มเหลว: $error';
  }

  @override
  String get labelDurationOvertime => 'ระยะเวลาล่วงเวลา';

  @override
  String get labelDurationWork => 'ระยะเวลาทำงาน';

  @override
  String get labelDurationComprehensive => 'ชั่วโมงทำงาน';

  @override
  String get labelHourlyMultiplier => 'ตัวคูณรายชั่วโมง';

  @override
  String get btnConfirmOvertime => 'ยืนยันล่วงเวลา';

  @override
  String get btnConfirmHourly => 'ยืนยันรายชั่วโมง';

  @override
  String get btnConfirmComprehensive => 'ยืนยันชั่วโมง';

  @override
  String titleCustomMultiplier(Object label) {
    return 'กำหนด $label เอง';
  }

  @override
  String get hintMultiplier => 'เช่น 1.25, 2.5...';

  @override
  String get labelStartTime => 'เวลาเริ่ม';

  @override
  String get labelEndTime => 'เวลาสิ้นสุด';

  @override
  String get labelRemark => 'หมายเหตุ';

  @override
  String get labelTip => 'ทิป';

  @override
  String get dialogSubtitleTip => 'แสดงช่องกรอกทิป';

  @override
  String get hintEnterTip => 'ใส่จำนวนทิป';

  @override
  String get labelClickToEdit => 'แตะเพื่อแก้ไข';

  @override
  String labelHourlySalaryValue(Object value) {
    return 'รายชั่วโมง: $value';
  }

  @override
  String get hintRemark => 'ใส่หมายเหตุ...';

  @override
  String get labelDateColon => 'วันที่: ';

  @override
  String get labelSettlementMultiplierColon => 'ตัวคูณคำนวณ: ';

  @override
  String get msgConfirmSave => 'บันทึกข้อมูลนี้?';

  @override
  String get titleConfirmModify => 'ยืนยันการแก้ไข';

  @override
  String get labelOvertimeMultiplierSimple => 'ตัวคูณล่วงเวลา';

  @override
  String get suffixHour => ' ชั่วโมง';

  @override
  String get suffixMinute => ' นาที';

  @override
  String get appBarTitleSwitchWorkSystem => 'สลับระบบการทำงาน';

  @override
  String get dialogSwitchSystemTitle => 'สลับระบบการทำงาน';

  @override
  String msgSwitchSystemConfirm(Object title) {
    return 'สลับไป \"$title\"? วิธีคำนวณอาจเปลี่ยนแปลง';
  }

  @override
  String msgSwitchSuccess(Object title) {
    return 'สลับเป็น: $title';
  }

  @override
  String get labelSelected => 'เลือกแล้ว';

  @override
  String get separatorComma => ', ';

  @override
  String get shiftMorning => 'เช้า';

  @override
  String get shiftMid => 'บ่าย';

  @override
  String get shiftNight => 'กลางคืน';

  @override
  String get shiftDay => 'กลางวัน';

  @override
  String get shiftOvernight => 'ข้ามคืน';

  @override
  String get shiftRest => 'พัก';

  @override
  String get sectionLeave => 'การลา';

  @override
  String get dialogTabOvertime => 'ล่วงเวลา';

  @override
  String get dialogTabWorkHours => 'เวลาทำงาน';

  @override
  String get leavePaid => 'ลาที่มีค่าจ้าง';

  @override
  String get leavePersonal => 'ลากิจ';

  @override
  String get leaveSick => 'ลาป่วย';

  @override
  String get leaveOther => 'ลาอื่นๆ';

  @override
  String get leaveSpecial => 'ลาพักร้อน';

  @override
  String get leaveCompensatory => 'วันหยุดชดเชย';

  @override
  String get labelLeaveManagement => 'จัดการวันลา';

  @override
  String get labelCompensatoryLeaveBalance => 'คงเหลือ';

  @override
  String get labelCompensatoryLeaveConverted => 'แปลงแล้ว';

  @override
  String get labelCompensatoryLeaveUsed => 'ใช้แล้ว';

  @override
  String labelCompensatoryLeaveRemainingShort(Object hours) {
    return 'เหลือ $hours ชม.';
  }

  @override
  String labelCompensatoryLeaveHoursValue(Object hours) {
    return '$hours ชม.';
  }

  @override
  String get labelCompensatoryConvertRecords => 'บันทึกการแปลง';

  @override
  String get labelCompensatoryUseRecords => 'บันทึกการใช้';

  @override
  String get emptyCompensatoryConvertRecords => 'ยังไม่มีบันทึกการแปลง';

  @override
  String get emptyCompensatoryUseRecords => 'ยังไม่มีบันทึกการใช้';

  @override
  String get btnConvertOvertimeToCompensatory => 'แปลงจาก OT';

  @override
  String get titleConvertOvertimeToCompensatory => 'แปลง OT เป็นวันหยุดชดเชย';

  @override
  String labelCompensatoryConvertMonth(Object year, Object month) {
    return '$month/$year';
  }

  @override
  String get emptyConvertibleOvertime => 'เดือนนี้ยังไม่มี OT';

  @override
  String labelConvertibleOvertimeHours(Object hours) {
    return 'แปลงได้ $hours ชม.';
  }

  @override
  String get hintConvertCompensatoryHours => 'ชั่วโมง (ขั้นต่ำ 0.5)';

  @override
  String get msgCompensatoryConvertMinHalfHour => 'แปลงขั้นต่ำ 0.5 ชั่วโมง';

  @override
  String get msgCompensatoryUseMinOneHour => 'ใช้วันหยุดชดเชยขั้นต่ำ 1 ชั่วโมง';

  @override
  String get msgCompensatoryConvertExceed => 'เกินชั่วโมง OT ที่แปลงได้';

  @override
  String get msgConfirmDeleteCompensatoryConvert =>
      'ลบการแปลงนี้? ยอดคงเหลือจะลดลง';

  @override
  String get msgConfirmDeductOvertimePayAfterConvert =>
      'คำนวณค่าล่วงเวลาใหม่ไหม? ใช้ชั่วโมงที่เหลือหลังแลก ชั่วโมงล่วงเวลาไม่เปลี่ยน';

  @override
  String labelCompensatoryConvertFromDate(Object date) {
    return 'จาก OT $date';
  }

  @override
  String get labelSpecialLeaveQuota => 'โควตาประจำปี';

  @override
  String get hintSpecialLeaveQuotaDays => 'ใส่จำนวนวัน เช่น 7 หรือ 7.5';

  @override
  String labelSpecialLeaveYear(Object year) {
    return 'ปี $year';
  }

  @override
  String get labelSpecialLeaveUsed => 'ใช้ไปแล้ว';

  @override
  String get labelSpecialLeaveRemaining => 'คงเหลือ';

  @override
  String labelSpecialLeaveRemainingShort(Object days) {
    return 'เหลือ $days วัน';
  }

  @override
  String labelSpecialLeaveDaysValue(Object days) {
    return '$days วัน';
  }

  @override
  String get labelSpecialLeaveRecords => 'บันทึกการใช้';

  @override
  String get emptySpecialLeaveRecords => 'ยังไม่มีบันทึกลาพักร้อน';

  @override
  String get msgSpecialLeaveMinHalfDay =>
      'ลาพักร้อนขั้นต่ำ 0.5 วัน (4 ชั่วโมง)';

  @override
  String get actionEdit => 'แก้ไข';

  @override
  String get actionDelete => 'ลบ';

  @override
  String get msgNoDataToday => 'ไม่มีข้อมูลวันนี้';

  @override
  String get symbolColon => ': ';

  @override
  String hourlyWorkHoursWage(Object hours) {
    return 'ทำงาน $hours ชม. ค่าจ้าง: ';
  }

  @override
  String hourlyOvertimeHoursFee(Object hours) {
    return 'ล่วงเวลา $hours ชม. ค่าล่วงเวลา: ';
  }

  @override
  String get msgConfirmSaveDeduction => 'บันทึกการตั้งค่าการหักปัจจุบัน?';

  @override
  String dialogDeleteContentDeductionItem(Object name) {
    return 'ลบรายการหัก \"$name\"? หลังลบจะไม่แสดงในรายการอีก';
  }

  @override
  String dialogDeleteContentAllowanceItem(Object name) {
    return 'ลบเบี้ยเลี้ยง \"$name\"? หลังลบจะไม่แสดงในรายการอีก';
  }

  @override
  String get msgItemDeleted => 'ลบแล้ว';

  @override
  String get allowanceTierModeTitle => 'กฎการจ่าย';

  @override
  String get allowanceTierModeSingle => 'เงื่อนไขเดียว';

  @override
  String get allowanceTierModeLadder => 'หลายขั้น — จ่ายเฉพาะขั้นสูงสุด';

  @override
  String get allowanceTierModeHint =>
      'เช่น 2 ชม. ได้ 50, 3 ชม. ได้ 100; วันนั้นทำ OT 3 ชม. จ่ายแค่ 100 ไม่บวกรวม';

  @override
  String get allowanceTierAdd => 'เพิ่มขั้น';

  @override
  String get allowanceTierHoursLabel => 'อย่างน้อย';

  @override
  String get allowanceTierAmountLabel => 'จำนวน';

  @override
  String get allowanceMsgInputValidTier =>
      'กรุณากรอกชั่วโมงและจำนวนเงินให้ครบทุกขั้น';

  @override
  String get allowanceMsgDuplicateTierHours =>
      'ชั่วโมงของแต่ละขั้นต้องไม่ซ้ำกัน';

  @override
  String allowanceTierDetailTitle(Object name) {
    return 'รายละเอียด $name';
  }

  @override
  String get allowanceTierDetailEmpty => 'รอบนี้ยังไม่มีวันที่เข้าเงื่อนไข';

  @override
  String allowanceTierDetailRow(Object hours, Object threshold) {
    return '$hours ชม. (≥$threshold)';
  }

  @override
  String get allowanceTierDetailTotal => 'รวม';

  @override
  String allowanceHourlyDetailSummary(Object rate, Object hours) {
    return 'อัตรา $rate × รวม $hours ชม.';
  }

  @override
  String allowanceHourlyDetailNotMet(Object hours, Object threshold) {
    return 'รวม $hours ชม. — ยังไม่ถึง $threshold ชม.';
  }

  @override
  String allowanceHourlyDetailDayHours(Object hours) {
    return '$hours ชม.';
  }

  @override
  String get labelDeductionAmount => 'ยอดหัก';

  @override
  String get suffixYuan => 'บาท';

  @override
  String get dialogTitleAddCustomItem => 'เพิ่มรายการกำหนดเอง';

  @override
  String get hintEnterItemName => 'ใส่ชื่อรายการ';

  @override
  String get hintEnterAmount => 'ใส่จำนวนเงิน';

  @override
  String get appBarTitleDeductionItems => 'รายการหัก';

  @override
  String labelAmountMoney(Object amount) {
    return 'จำนวน: $amount';
  }

  @override
  String get btnAddCustomItem => 'เพิ่มรายการกำหนดเอง';

  @override
  String get monthJan => 'ม.ค.';

  @override
  String get monthFeb => 'ก.พ.';

  @override
  String get monthMar => 'มี.ค.';

  @override
  String get monthApr => 'เม.ย.';

  @override
  String get monthMay => 'พ.ค.';

  @override
  String get monthJun => 'มิ.ย.';

  @override
  String get monthJul => 'ก.ค.';

  @override
  String get monthAug => 'ส.ค.';

  @override
  String get monthSep => 'ก.ย.';

  @override
  String get monthOct => 'ต.ค.';

  @override
  String get monthNov => 'พ.ย.';

  @override
  String get monthDec => 'ธ.ค.';

  @override
  String get titleStandardHoursSetting => 'ตั้งค่าชั่วโมงมาตรฐาน';

  @override
  String get actionSet => 'ตั้งค่า';

  @override
  String get shortWeekdaySun => 'อา.';

  @override
  String get shortWeekdayMon => 'จ.';

  @override
  String get shortWeekdayTue => 'อ.';

  @override
  String get shortWeekdayWed => 'พ.';

  @override
  String get shortWeekdayThu => 'พฤ.';

  @override
  String get shortWeekdayFri => 'ศ.';

  @override
  String get shortWeekdaySat => 'ส.';

  @override
  String get titleSelectWorkSystem => 'ตั้งค่างานและเงินเดือน';

  @override
  String get settingsWorkHourMode => 'ระบบการทำงาน';

  @override
  String get settingsSalaryRelated => 'งานและเงินเดือน';

  @override
  String get labelWage => 'ค่าจ้าง';

  @override
  String get labelOvertimeWage => 'ค่าจ้างล่วงเวลา';

  @override
  String get labelTotalIncomeSimple => 'รวม';

  @override
  String get menuLanguage => 'ภาษา';

  @override
  String get menuCountry => 'ประเทศ/ภูมิภาค';

  @override
  String get areaTaiwan => 'ไต้หวัน';

  @override
  String get areaJapan => 'ญี่ปุ่น';

  @override
  String get areaKorea => 'เกาหลีใต้';

  @override
  String get areaHongkong => 'ฮ่องกง';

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
  String get appBarTitleLanguage => 'ตั้งค่าภาษา';

  @override
  String get appBarTitleCountry => 'ประเทศ/ภูมิภาค';

  @override
  String get appBarTitleExport => 'ส่งออกข้อมูล';

  @override
  String get labelExportRange => 'ช่วงส่งออก';

  @override
  String get labelStartDate => 'วันที่เริ่ม';

  @override
  String get labelEndDate => 'วันที่สิ้นสุด';

  @override
  String get viewRangePickerTitle => 'เลือกช่วงที่ต้องการดู';

  @override
  String get viewRangeResetPayPeriod => 'กลับไปรอบเงินเดือน';

  @override
  String get viewRangeCustomHint =>
      'การดูชั่วคราว ไม่กระทบรอบเงินเดือน สำหรับเบี้ยเลี้ยงและรายได้สุทธิให้กลับไปดูตามรอบเงินเดือน';

  @override
  String hintMidCycleMonthlySalary(Object date, Object salary) {
    return 'รอบนี้ใช้เงินเดือนใหม่ $salary ตั้งแต่วันที่ $date';
  }

  @override
  String get msgExportSuccess => 'ส่งออกสำเร็จ';

  @override
  String get msgNoDataToExport => 'ไม่มีข้อมูลให้ส่งออก';

  @override
  String get btnSaveToLocal => 'บันทึกในเครื่อง';

  @override
  String msgFileSaved(Object path) {
    return 'บันทึกไฟล์ที่: $path';
  }

  @override
  String get calendarTotalHours => 'ชั่วโมงรวม';

  @override
  String get calendarOvertimeHours => 'ชั่วโมงล่วงเวลา';

  @override
  String get calendarOvertimeIncome => 'รายได้ล่วงเวลา';

  @override
  String get calendarOvertimeDetail => 'รายละเอียดล่วงเวลา';

  @override
  String get calendarMonthHours => 'ชั่วโมงเดือนนี้';

  @override
  String get calendarMonthIncome => 'รายได้เดือนนี้';

  @override
  String get calendarPeriodHoursWeekly => 'ชั่วโมงสัปดาห์นี้';

  @override
  String get calendarPeriodHoursBiweekly => 'ชั่วโมงราย 2 สัปดาห์';

  @override
  String get calendarPeriodHoursSemiMonthly => 'ชั่วโมงครึ่งเดือน';

  @override
  String get calendarPeriodIncomeWeekly => 'รายได้สัปดาห์นี้';

  @override
  String get calendarPeriodIncomeBiweekly => 'รายได้ราย 2 สัปดาห์';

  @override
  String get calendarPeriodIncomeSemiMonthly => 'รายได้ครึ่งเดือน';

  @override
  String get labelNetIncomeWeekly => 'รายได้สุทธิ (รายสัปดาห์)';

  @override
  String get labelNetIncomeBiweekly => 'รายได้สุทธิ (ราย 2 สัปดาห์)';

  @override
  String get labelNetIncomeSemiMonthly => 'รายได้สุทธิ (ครึ่งเดือน)';

  @override
  String get btnViewDetail => 'ดูรายละเอียด';

  @override
  String get calendarShortRest => 'หยุด';

  @override
  String get labelLeaveShort => 'ลา';

  @override
  String get labelPartTime => 'พาร์ทไทม์';

  @override
  String formatHoursMinutes(Object h, Object m) {
    return '$hชม. $mน.';
  }

  @override
  String formatHoursOnly(Object h) {
    return '$hชม.';
  }

  @override
  String get formatZeroHours => '0ชม. 0น.';

  @override
  String get btnAddRecordShort => 'เพิ่มบันทึก';

  @override
  String get dialogSelectShift => 'เลือกกะ';

  @override
  String get labelIncome => 'รายได้';

  @override
  String get labelIncomeDetail => 'รายละเอียดรายได้';

  @override
  String get btnReset => 'รีเซ็ต';

  @override
  String get hintClickToSelect => 'แตะเพื่อเลือก';

  @override
  String get allowanceSaveSuccess => 'บันทึกสำเร็จ';

  @override
  String allowanceTitleEdit(Object item) {
    return 'ตั้งค่า $item';
  }

  @override
  String get allowancePayoutTypeAllowance => 'ประเภทจ่าย';

  @override
  String get allowancePayoutTypeDeduction => 'ประเภทหัก';

  @override
  String get allowanceMonthly => 'รายเดือน';

  @override
  String get allowanceDaily => 'รายวัน';

  @override
  String get allowanceHourly => 'รายชั่วโมง';

  @override
  String get allowancePayoutHintMonthly =>
      'จ่ายก้อนรายเดือน กำหนดวันเข้างานขั้นต่ำได้';

  @override
  String get allowancePayoutHintDaily =>
      'คิดรายวัน ใส่เงื่อนไขชั่วโมงและประเภทวันตามประเทศได้';

  @override
  String get allowancePayoutHintHourly =>
      'เรท × ชั่วโมงที่นับ กำหนดชั่วโมงขั้นต่ำได้';

  @override
  String get allowancePayoutHintDeductionMonthly =>
      'หักรายเดือน แบบจำนวนคงที่หรือเปอร์เซ็นต์';

  @override
  String get allowancePayoutHintDeductionDaily =>
      'หักรายวัน จำนวนวันอัตโนมัติหรือกรอกเอง';

  @override
  String get allowanceSuffixMonthly => 'ต่อเดือน';

  @override
  String get allowanceSuffixDaily => 'ต่อวัน';

  @override
  String get allowanceSuffixHourly => 'ต่อชั่วโมง';

  @override
  String get allowanceHoursSource => 'ชั่วโมงที่ใช้คำนวณ';

  @override
  String get allowanceHoursOvertime => 'ชั่วโมงล่วงเวลา';

  @override
  String get allowanceHoursLateNight => 'ชั่วโมงกะดึก';

  @override
  String get allowanceHoursTotal => 'ชั่วโมงทำงาน';

  @override
  String get allowanceHoursCustom => 'กำหนดเอง';

  @override
  String get allowanceHoursTitle => 'จำนวนชั่วโมง';

  @override
  String get allowanceHintHours => 'กรอกชั่วโมง';

  @override
  String get allowanceUnitHour => 'ชั่วโมง';

  @override
  String get allowanceMsgInputValidHours => 'กรอกจำนวนชั่วโมงที่ถูกต้อง';

  @override
  String get allowanceConditionTitle => 'เงื่อนไขการจ่าย';

  @override
  String get allowanceConditionNone => 'ไม่มีเงื่อนไข — จ่ายเสมอ';

  @override
  String get allowanceConditionEnabled => 'จ่ายเมื่อเงื่อนไขครบ';

  @override
  String get allowanceConditionMonthlyEnabled => 'จ่ายเมื่อวันเข้างานครบ';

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
  String get allowanceConditionDailyEnabled => 'จ่ายเฉพาะวันที่เข้าเงื่อนไข';

  @override
  String get allowanceConditionHourlyEnabled => 'จ่ายเมื่อชั่วโมงถึงเกณฑ์';

  @override
  String get allowanceConditionHoursSource => 'ชั่วโมงที่ใช้คำนวณ';

  @override
  String get allowanceConditionThreshold => 'อย่างน้อยต่อวัน';

  @override
  String get allowanceConditionDailyThreshold => 'เงื่อนไขรายวัน';

  @override
  String get allowanceConditionMinDays => 'เข้างานอย่างน้อย';

  @override
  String get allowanceConditionMinDaysHint =>
      'วันที่มีบันทึกทำงานนับ 1 วัน (ไม่นับลา) ไม่ครบเดือนนี้จ่าย 0';

  @override
  String get allowanceConditionDayType => 'ประเภทวันที่ใช้';

  @override
  String get allowanceConditionDayTypeHint =>
      'เช่น เฉพาะวันทำงานปกติ ให้เลือก「วันทำงานปกติ」';

  @override
  String get allowanceConditionDayTypeAll => 'ทุกประเภท';

  @override
  String get allowanceMsgInputValidThreshold => 'กรอกเงื่อนไขชั่วโมงที่ถูกต้อง';

  @override
  String get allowanceMsgInputValidMinDays => 'กรอกจำนวนวันที่ถูกต้อง';

  @override
  String allowanceAutoDays(Object item) {
    return 'คำนวณจำนวนวัน $item อัตโนมัติ';
  }

  @override
  String get allowanceHintAmount => 'ใส่จำนวนเงิน';

  @override
  String allowanceDaysTitle(Object item) {
    return 'วัน $item';
  }

  @override
  String get allowanceHintDays => 'ใส่จำนวนวัน';

  @override
  String get allowanceUnitDay => 'วัน';

  @override
  String get allowanceCalcMode => 'วิธีคำนวณ';

  @override
  String get allowanceCalcFixed => 'จำนวนคงที่';

  @override
  String get allowanceCalcPercent => 'เปอร์เซ็นต์';

  @override
  String get allowancePercentLabel => 'อัตราส่วนหัก';

  @override
  String get allowanceHintPercent => 'กรอกเปอร์เซ็นต์';

  @override
  String get allowanceSuffixPercent => '%';

  @override
  String get allowancePercentBase => 'ฐานคำนวณ';

  @override
  String get allowanceBaseBasicSalary => 'เงินเดือนพื้นฐาน';

  @override
  String get allowanceBasePayable => 'รายได้ก่อนหัก';

  @override
  String get allowanceBaseCustom => 'กำหนดเอง';

  @override
  String get allowanceMsgInputValidPercent => 'กรอกเปอร์เซ็นต์ที่ถูกต้อง';

  @override
  String get shiftManagementTitle => 'จัดการกะ';

  @override
  String get shiftAddTitle => 'เพิ่มกะ';

  @override
  String get shiftAddHint => 'เช่น เช้า A / บ่าย B';

  @override
  String get shiftMaxShifts => 'เพิ่มได้สูงสุด 6 กะ';

  @override
  String get shiftNameEmpty => 'ชื่อกะต้องไม่ว่าง';

  @override
  String get shiftNameExists => 'มีกะนี้อยู่แล้ว';

  @override
  String get shiftDefaultTimeTitle => 'เวลาเข้า-ออกงานเริ่มต้น';

  @override
  String get shiftDefaultTimeHint =>
      'เลือกกะแล้วจะใส่เวลาและคำนวณชั่วโมงให้อัตโนมัติ (ไม่บังคับ)';

  @override
  String get shiftClearDefaultTime => 'ล้างเวลา';

  @override
  String get shiftSetDefaultTime => 'แตะเพื่อตั้งเวลาเข้า-ออกงาน';

  @override
  String get overtimeTypeShort => 'ล่วงเวลา';

  @override
  String get attendanceTitle => 'ตั้งค่าลงเวลา';

  @override
  String get attendanceAutoCalc => 'คำนวณชั่วโมงอัตโนมัติเมื่อลงเวลาออกงาน';

  @override
  String get attendanceRest4to8 => 'เวลาพัก (4–8 ชม.)';

  @override
  String get attendanceRestOver8 => 'เวลาพัก (เกิน 8 ชม.)';

  @override
  String get attendanceRestNoDeduct => 'ไม่หัก';

  @override
  String get attendanceRestDeduct30 => 'หัก 30 นาที';

  @override
  String get attendanceRestDeduct1h => 'หัก 1 ชั่วโมง';

  @override
  String get breakDeductionTitle => 'กฎการหักเวลาพัก';

  @override
  String get breakDeductionCustomRules => 'กฎพักกำหนดเอง';

  @override
  String get breakDeductionWorkFull => 'หลังทำงาน';

  @override
  String get breakDeductionDeduct => 'หัก';

  @override
  String get breakDeductionAddRule => 'เพิ่มกฎ';

  @override
  String get breakDeductionHint =>
      'เมื่อเวลาทำงานรวมจากลงเวลาเข้า-ออกถึงเกณฑ์แต่ละขั้น จะใช้การหักที่ตรงกัน (กฎที่ตรงสูงสุด) ปรับให้ตรงนโยบายบริษัทของคุณ';

  @override
  String get breakDeductionEditRule => 'แก้ไขกฎพัก';

  @override
  String get breakDeductionInvalidRule =>
      'ใส่ชั่วโมง (>0) และนาที (≥0) ที่ถูกต้อง';

  @override
  String get workScheduleTitle => 'เวลาเข้า-ออกงานและการแจ้งเตือน';

  @override
  String get workScheduleFixedTimesSection => 'เวลาเข้า-ออกงาน';

  @override
  String get workScheduleFixedTimesHint =>
      'ตั้งเวลาเข้า-ออกงานประจำของคุณ ใช้เตือนลงเวลาและคำนวณชั่วโมงทำงาน';

  @override
  String get workScheduleReminderSection => 'การเตือนลงเวลา';

  @override
  String get workScheduleReminderHint =>
      'แจ้งเตือนเมื่อถึงเวลาลงเวลา ไม่ชนกับ「แจ้งเตือนตามกะ」 และเปิดพร้อมกันได้';

  @override
  String get workScheduleNotSet => 'ยังไม่ได้ตั้ง';

  @override
  String get workScheduleOvertimeSection => 'คำนวณล่วงเวลา';

  @override
  String get workScheduleSummaryReminderOn => 'เปิดการเตือน';

  @override
  String get workScheduleSummaryReminderOff => 'ปิดการเตือน';

  @override
  String get workScheduleOvertimeByEndTime => 'คำนวณล่วงเวลาจากเวลาออกงาน';

  @override
  String get workScheduleOvertimeByEndTimeHint =>
      'เมื่อเปิด เวลาออกงานจริงที่เกินเวลาเลิกงานด้านบนจะนับเป็นล่วงเวลาอัตโนมัติ';

  @override
  String get attendanceWorkScheduleEntry => 'เวลาเข้า-ออกงานคงที่และการเตือน';

  @override
  String get workScheduleNormalEndTime => 'เวลาเลิกงานปกติ';

  @override
  String get workScheduleNormalEndTimeHint => 'จุดเริ่มล่วงเวลา เช่น 17:00';

  @override
  String get workScheduleClockInOptional =>
      'ไม่บังคับ ใช้เติมล่วงหน้าในการบันทึก';

  @override
  String get workScheduleDailyTimesHint =>
      'กรอกเวลาเข้า-ออกจริงในการบันทึกหรือการลงเวลา ไม่ตั้งในหน้านี้';

  @override
  String get workScheduleSummaryOff => 'คำนวณจากชั่วโมงรวม';

  @override
  String workScheduleSummaryOn(String time) {
    return 'ล่วงเวลาหลัง $time';
  }

  @override
  String get attendanceClockInReminder => 'แจ้งเตือนลงเวลาเข้างาน';

  @override
  String get attendanceClockOutReminder => 'แจ้งเตือนลงเวลาออกงาน';

  @override
  String get attendanceFixedReminderSection => 'แจ้งเตือนเข้า-ออกงานคงที่';

  @override
  String get attendanceFixedReminderHint =>
      'เหมาะกับเวลาเข้า-ออกงานคงที่ทุกวัน ไม่ชนกับ「แจ้งเตือนตามกะ」 และเปิดพร้อมกันได้';

  @override
  String get attendanceShiftReminderSection => 'แจ้งเตือนลงเวลาตามกะ';

  @override
  String get attendanceShiftReminderHint =>
      'เหมาะกับผลัดกะ แต่ละกะตั้งวันและเวลาลงเวลาเองได้';

  @override
  String get attendanceHoursCalcSection => 'คำนวณชั่วโมงทำงาน';

  @override
  String get attendanceShortcutSection => 'ทางลัดหน้าจอหลัก';

  @override
  String get attendanceShortcutHint =>
      'เพิ่มทางลัดหน้าจอหลักเพื่อลงเวลาเข้า/ออกงานด้วยการแตะครั้งเดียว ชื่อจะอัปเดตตามสถานะอัตโนมัติ';

  @override
  String get attendanceShortcutIosHint =>
      'iPhone รองรับ 2 วิธี: กดค้างไอคอนแอป หรือหา 「ลงเวลาเข้า-ออกงาน」ของแอปนี้ใน「คำสั่งลัด」แล้วเพิ่มไปยังหน้าจอหลัก';

  @override
  String get attendanceShortcutIosSectionHint =>
      'iPhone มี 2 วิธี เลือกอย่างใดอย่างหนึ่งหรือใช้ทั้งสองก็ได้';

  @override
  String get attendanceShortcutIosSectionHintLongPressOnly =>
      'iOS เวอร์ชันนี้รองรับเฉพาะการกดค้างไอคอนแอปเพื่อลงเวลา';

  @override
  String get attendanceShortcutIosLongPressTitle => 'กดค้างไอคอนแอป';

  @override
  String get attendanceShortcutIosMethod1Title => 'วิธีที่ 1: กดค้างไอคอนแอป';

  @override
  String attendanceShortcutIosMethod1Body(String appName) {
    return 'เมื่อเปิดใช้แล้ว กดค้าง $appName บนหน้าจอหลัก แล้วแตะ「ลงเวลาเข้างาน」หรือ「ลงเวลาออกงาน」';
  }

  @override
  String get attendanceShortcutIosMethod2Title =>
      'วิธีที่ 2: 「คำสั่งลัด」→ เพิ่มไปยังหน้าจอหลัก';

  @override
  String attendanceShortcutIosMethod2Body(String appName) {
    return 'ในแอป「คำสั่งลัด」จะมี $appName「ลงเวลาเข้า-ออกงาน」ปรากฏโดยอัตโนมัติ กดค้าง →「เพิ่มไปยังหน้าจอหลัก」จากนั้นแตะครั้งเดียวเพื่อเข้างาน และแตะอีกครั้งเพื่อออกงาน';
  }

  @override
  String get attendanceShortcutIosEnableQuickAction => 'เปิดใช้การกดค้างลงเวลา';

  @override
  String get attendanceShortcutIosCreateHome => 'เปิด「คำสั่งลัด」เพื่อเพิ่ม';

  @override
  String get attendanceShortcutIosGuideTitle =>
      'เพิ่มไปยังหน้าจอหลัก (แตะเพื่อลงเวลา)';

  @override
  String get attendanceShortcutIosGuideSteps =>
      '1. เปิด「คำสั่งลัด」แล้วหา「ลงเวลาเข้า-ออกงาน」ของแอปนี้ (ควรเห็นไอคอนลงเวลา)\n2. กดค้าง →「เพิ่มไปยังหน้าจอหลัก」\n3. ตรวจชื่อเป็น「ลงเวลาเข้า-ออกงาน」แล้วแตะเพิ่ม\n\nถ้าหน้าจอหลักยังเป็นไอคอนแอป: บันทึกไอคอนด้านล่างลงรูปภาพ แล้วตอนเพิ่มให้แตะไอคอนเลือกภาพนั้น';

  @override
  String get attendanceShortcutIosCopyLink => 'คัดลอกลิงก์ลงเวลา';

  @override
  String get attendanceShortcutIosOpenShortcuts => 'เปิด「คำสั่งลัด」';

  @override
  String get attendanceShortcutIosOpenShortcutsFailed =>
      'เปิด「คำสั่งลัด」ไม่สำเร็จ กรุณาเปิดเอง';

  @override
  String get attendanceShortcutIosShareIcon => 'บันทึกไอคอนลงเวลา';

  @override
  String get attendanceShortcutIosIconShared =>
      'ใช้เมนูแชร์เพื่อบันทึกลงรูปภาพ';

  @override
  String get attendanceShortcutIosIconShareFailed =>
      'บันทึกไอคอนลงเวลาไม่สำเร็จ';

  @override
  String get attendanceShortcutIosLinkCopied => 'คัดลอกลิงก์ลงเวลาแล้ว';

  @override
  String get attendanceShortcutIosQuickActionEnabled =>
      'เปิดใช้การกดค้างลงเวลาแล้ว กดค้างไอคอนแอปบนหน้าจอหลักเพื่อใช้งาน';

  @override
  String get attendanceShortcutIosQuickActionOn => 'กดค้างลงเวลา: เปิด';

  @override
  String get attendanceShortcutIosQuickActionOff => 'กดค้างลงเวลา: ปิด';

  @override
  String get attendanceShortcutCreate => 'เพิ่มทางลัด';

  @override
  String get attendanceShortcutUpdateLabel => 'อัปเดตชื่อทางลัด';

  @override
  String get attendanceShortcutPinned => 'เพิ่มทางลัดแล้ว';

  @override
  String get attendanceShortcutNotPinned => 'ยังไม่ได้เพิ่มทางลัด';

  @override
  String get attendanceShortcutNotSupported => 'อุปกรณ์นี้ไม่รองรับ';

  @override
  String get attendanceShortcutPinRequested => 'โปรดยืนยันในกล่องโต้ตอบของระบบ';

  @override
  String get attendanceShortcutPinFailed => 'เพิ่มทางลัดไม่สำเร็จ';

  @override
  String get attendanceShortcutCreated => 'เพิ่มทางลัดแล้ว';

  @override
  String attendanceShortcutCurrentAction(String action) {
    return 'แสดง: $action';
  }

  @override
  String get attendanceShortcutLabelUpdated => 'อัปเดตชื่อทางลัดแล้ว';

  @override
  String get shortcutLabelClockToggle => 'ลงเวลาเข้า-ออกงาน';

  @override
  String get shortcutLabelClockIn => 'ลงเวลาเข้างาน';

  @override
  String get shortcutLabelClockOut => 'ลงเวลาออกงาน';

  @override
  String get shortcutLongLabelClockIn => 'แตะเพื่อลงเวลาเข้างาน';

  @override
  String get shortcutLongLabelClockOut => 'แตะเพื่อลงเวลาออกงาน';

  @override
  String get shortcutLabelDoneToday => 'ครบแล้ววันนี้';

  @override
  String get shortcutLongLabelDoneToday => 'ลงเวลาวันนี้ครบแล้ว';

  @override
  String get msgShortcutAlreadyDoneToday => 'ลงเวลาเข้า-ออกงานวันนี้ครบแล้ว';

  @override
  String get shiftReminderSettingsTitle => 'ตั้งค่าแจ้งเตือนลงเวลาตามกะ';

  @override
  String get shiftReminderSettingsEntry => 'ตั้งแจ้งเตือนลงเวลาตามกะ';

  @override
  String get shiftReminderSettingsHint =>
      'ไม่ชนกับ「แจ้งเตือนเข้า-ออกงานคงที่」 แต่ละกะที่เปิดจะจองแจ้งเตือนลงเวลา 14 วันตามวันที่เลือก (วันทำงานเท่านั้น) วันเดียวกันหลายกะจะเตือนแยกกัน';

  @override
  String get shiftReminderEnabled => 'เปิดแจ้งเตือน';

  @override
  String get shiftReminderWeekdays => 'วันในสัปดาห์';

  @override
  String get shiftReminderSummaryOff => 'ยังไม่ตั้งค่า';

  @override
  String get shiftReminderSummaryNoWeekdays => 'เลือกวันในสัปดาห์';

  @override
  String get shiftReminderWeekdaySep => ' ';

  @override
  String get shiftReminderRestHint => 'กะพักไม่ต้องตั้งค่า';

  @override
  String get attendanceWorkHoursReminder => 'แจ้งเตือนชั่วโมงทำงาน';

  @override
  String get settingsAttendanceClockReminder => 'แจ้งเตือนลงเวลาเข้า-ออกงาน';

  @override
  String get attendanceWorkHoursReminderTime => 'เวลาแจ้งเตือน';

  @override
  String get dialogSelectWorkHoursReminderTime =>
      'เลือกเวลาแจ้งเตือนชั่วโมงทำงาน';

  @override
  String get settingsCoinSound => 'เสียงบันทึกงาน';

  @override
  String get settingsWeekStart => 'วันเริ่มต้นสัปดาห์';

  @override
  String get settingsWeekStartSunday => 'วันอาทิตย์';

  @override
  String get settingsWeekStartMonday => 'วันจันทร์';

  @override
  String get dialogSettingsTitle => 'ตั้งค่าการแสดงผลกล่องโต้ตอบ';

  @override
  String get dialogSettingsHint =>
      'ควบคุมรายการที่แสดงในกล่องเพิ่มชั่วโมง (โหมดที่ไม่ใช่การลา) ไม่กระทบตรรกะการคำนวณ';

  @override
  String get dialogSubtitleWorkDayType =>
      'แสดงตัวเลือกประเภทวันทำงานปกติ/วันหยุดประจำสัปดาห์/วันหยุดนักขัตฤกษ์';

  @override
  String get labelStartEndTime => 'เวลาเริ่ม/สิ้นสุด';

  @override
  String get dialogSubtitleStartEndTime => 'แสดงตัวเลือกเวลาเข้า-ออกงาน';

  @override
  String get dialogSubtitleJobName => 'แสดงตัวเลือกชื่องาน';

  @override
  String get dialogSubtitleShift => 'แสดงตัวเลือกกะ (เช้า/บ่าย/กลางคืน ฯลฯ)';

  @override
  String get dialogSubtitleDurationOvertime =>
      'แสดงตัวเลือกระยะเวลาล่วงเวลา (จำเป็น)';

  @override
  String get dialogSubtitleDurationWork => 'แสดงตัวเลือกระยะเวลาทำงาน (จำเป็น)';

  @override
  String get dialogSubtitleOvertimeWage => 'แสดงผลค่าจ้างล่วงเวลา';

  @override
  String get dialogSubtitleRemark => 'แสดงช่องหมายเหตุ';

  @override
  String get dialogSubtitleRequiredHours =>
      'ตั้งชั่วโมงฐาน (ค่าเริ่มต้น: 8 ชม.) คำนวณล่วงเวลาอัตโนมัติ';

  @override
  String get labelCompanyName => 'ชื่อบริษัท';

  @override
  String get hintCompanyName => 'ใส่ชื่อบริษัท';

  @override
  String get msgSelectLeaveType => 'กรุณาเลือกประเภทการลา';

  @override
  String get msgInputValidLeaveDuration => 'กรุณาใส่ระยะเวลาลาที่ถูกต้อง';

  @override
  String get msgInputValidOvertimeWage => 'กรุณาใส่ค่าจ้างล่วงเวลาที่ถูกต้อง';

  @override
  String get msgInputWorkDuration => 'กรุณาใส่ระยะเวลาทำงาน';

  @override
  String get labelLeaveType => 'ประเภทการลา';

  @override
  String get labelLeaveDuration => 'ระยะเวลาลา';

  @override
  String get labelLeaveDeductionAmount => 'ยอดหัก';

  @override
  String get labelCalculationRule => 'กฎการคำนวณ';

  @override
  String get labelFormula => 'สูตร';

  @override
  String get labelResult => 'ผลลัพธ์';

  @override
  String get labelCustomAmount => 'จำนวนกำหนดเอง';

  @override
  String get msgInputValidAmount => 'กรุณาใส่จำนวนเงินที่ถูกต้อง';

  @override
  String get labelLeaveDeductionSettings => 'ตั้งค่าการหักลา';

  @override
  String labelLeaveTypeDeductionSettings(Object type) {
    return 'ตั้งค่าการหัก$type';
  }

  @override
  String labelLeaveTypeDeductionMode(Object type) {
    return 'โหมดหัก$type';
  }

  @override
  String labelLeaveTypeDeductionRecords(Object type) {
    return 'บันทึกการหัก$type';
  }

  @override
  String get labelFormulaColon => 'สูตร: ';

  @override
  String get labelDeductionAmountColon => 'หัก: ';

  @override
  String get suffixPerHour => '/ชม.';

  @override
  String labelLeaveTypeDeductionAmount(Object type) {
    return 'หัก$type';
  }

  @override
  String formulaLeaveDeduction(Object amount, Object hours, Object total) {
    return '$amount/ชม. × $hours ชม. = $total';
  }

  @override
  String formulaLeaveDeductionPercent(
    Object mult,
    Object salary,
    Object hours,
    Object total,
  ) {
    return '$mult% × $salary × $hours ชม. = $total';
  }

  @override
  String get labelWorkDuration => 'ระยะเวลาทำงาน';

  @override
  String get labelRequiredHours => 'ชั่วโมงทำงานที่กำหนด';

  @override
  String get hintRequiredHoursSubtitle =>
      '※ กรุณาใส่ชั่วโมงทำงานสุทธิ ไม่รวมเวลาพัก (โดยทั่วไป 8.0)';

  @override
  String get labelOvertimeFee => 'ค่าล่วงเวลา';

  @override
  String get hintInputAmount => 'ใส่จำนวนเงิน';

  @override
  String msgAutoCalcFailed(Object error) {
    return 'คำนวณอัตโนมัติล้มเหลว: $error';
  }

  @override
  String msgComprehensiveHours(Object hours) {
    return 'เข้างานครบ $hours';
  }

  @override
  String get suffixHours => 'ชม.';

  @override
  String formatDateMW(Object month, Object weekday) {
    return '$month $weekday';
  }

  @override
  String formatDateMDW(Object month, Object day, Object weekday) {
    return '$month/$day $weekday';
  }

  @override
  String get workSystemFullTitle0 =>
      'ล่วงเวลาอย่างเดียว | สำหรับเงินเดือนรายเดือน';

  @override
  String get workSystemFullTitle1 =>
      'รายชั่วโมงหรือรายวัน | สำหรับพาร์ทไทม์และงานชั่วคราว';

  @override
  String get workSystemFullTitle2 =>
      'โหมดบันทึกครบ ｜ ติดตามชั่วโมงและคำนวณค่าจ้างครบถ้วน';

  @override
  String get workSystemDescription0Tw =>
      'ไม่ต้องบันทึกรายวัน บันทึกเฉพาะชั่วโมงล่วงเวลา คำนวณอัตรา 1.34 / 1.67 เท่าอัตโนมัติ';

  @override
  String get workSystemDescription1Tw =>
      'รองรับรายชั่วโมงหรือรายวัน บันทึกชั่วโมงเพื่อคำนวณค่าจ้างและล่วงเวลาอัตโนมัติ';

  @override
  String get workSystemDescription2Tw =>
      'ติดตามชั่วโมงรวมหรือลงเวลาเข้า-ออก คำนวณล่วงเวลาและค่าจ้างวันหยุดนักขัตฤกษ์สองเท่าอัตโนมัติ';

  @override
  String get workSystemDescription3Tw =>
      'สำหรับเพดานชั่วโมงรายเดือนคงที่ รวมสิ้นเดือนและคำนวณล่วงเวลาเกินเกณฑ์';

  @override
  String get workSystemDescription0Jp =>
      'ใส่เฉพาะชั่วโมงล่วงเวลา คำนวณค่าจ้างโดยไม่ต้องลงเวลารายวัน';

  @override
  String get workSystemDescription1Jp =>
      'รองรับรายชั่วโมงหรือรายวัน ใส่ชั่วโมงงาน คำนวณค่าจ้างกลางคืนและล่วงเวลาอัตโนมัติ';

  @override
  String get workSystemDescription2Jp =>
      'บันทึกชั่วโมงรายวัน รวมล่วงเวลาเกิน 8 ชม./วัน หรือ 40 ชม./สัปดาห์อัตโนมัติ';

  @override
  String get workSystemDescription3Jp =>
      'ข้ามล่วงเวลารายวัน สิ้นเดือนรวมชั่วโมงเกินเพดานตามกฎหมาย (เช่น 171.4 ชม.)';

  @override
  String get workSystemDescription0Ko =>
      'ใส่เฉพาะชั่วโมงล่วงเวลา คำนวณค่าจ้าง 1.5 เท่า/วันหยุดอัตโนมัติ';

  @override
  String get workSystemDescription1Ko =>
      'รองรับรายชั่วโมงหรือรายวัน ใส่ชั่วโมงงาน คำนวณค่าจ้างกลางคืนและล่วงเวลาอัตโนมัติ';

  @override
  String get workSystemDescription2Ko =>
      'บันทึกชั่วโมงรายวัน รวมล่วงเวลาเกิน 8 ชม./วันพร้อมค่าเพิ่มกลางคืนอัตโนมัติ';

  @override
  String get workSystemDescription3Ko =>
      'ข้ามล่วงเวลารายวัน สิ้นเดือนรวมชั่วโมงเกินโควตารายเดือนตามสัญญา';

  @override
  String get workSystemDescription0Th =>
      'บันทึกเฉพาะชั่วโมงล่วงเวลา คำนวณอัตราตามกฎหมายแรงงานไทยอัตโนมัติ (1 / 1.5 / 2 / 3 เท่า)';

  @override
  String get workSystemDescription1Th =>
      'รองรับรายชั่วโมงหรือรายวัน บันทึกเวลาทำงานแล้วคำนวณค่าจ้างและล่วงเวลา';

  @override
  String get workSystemDescription2Th =>
      'บันทึกเวลาทำงานทั้งหมด แยกวันทำงานปกติ / วันหยุดประจำสัปดาห์ / วันหยุดนักขัตฤกษ์ และคำนวณล่วงเวลา';

  @override
  String workSystemDescription0Contract(Object area) {
    return '$area ล่วงเวลาอย่างเดียว: ใส่ชั่วโมงล่วงเวลา ค่าจ้างตามอัตราสัญญา';
  }

  @override
  String workSystemDescription1Contract(Object area) {
    return '$area รายชั่วโมงหรือรายวัน: บันทึกชั่วโมง ค่าจ้างและล่วงเวลาตามอัตราสัญญา';
  }

  @override
  String workSystemDescription2Contract(Object area) {
    return '$area แบบครบ: ติดตามชั่วโมง ล่วงเวลาตามประเภทวันตามสัญญา';
  }

  @override
  String get contractRateSectionTitle => 'อัตราค่าล่วงเวลา';

  @override
  String contractRateSectionHint(Object area) {
    return 'ตั้งตัวคูณตามสัญญา (ใส่ 0 ได้) $area ไม่มีสูตรล่วงเวลาตามกฎหมาย';
  }

  @override
  String get contractRateMultiplierUnit => '×';

  @override
  String get contractRateInputHint => 'เช่น 1.5';

  @override
  String get contractRateWeekday => 'อัตราล่วงเวลาวันทำงานปกติ';

  @override
  String get contractRateRestDay => 'อัตราล่วงเวลาวันหยุดประจำสัปดาห์';

  @override
  String get contractRateHoliday => 'อัตราล่วงเวลาวันหยุดนักขัตฤกษ์';

  @override
  String get contractNightPremiumEnable => 'ค่ากะกลางคืน';

  @override
  String get contractRateNight => 'อัตราเพิ่ม';

  @override
  String get contractNightWindowTitle => 'ช่วงเวลากลางคืน';

  @override
  String get contractNightWindowHint =>
      'ชั่วโมงในช่วงนี้ได้รับค่ากะกลางคืนเพิ่มจากค่าจ้างปกติ หากเวลาเริ่มช้ากว่าเวลาสิ้นสุด ช่วงจะข้ามเที่ยงคืน (เช่น 22:00–05:00)';

  @override
  String get contractNightStart => 'เริ่ม';

  @override
  String get contractNightEnd => 'สิ้นสุด';

  @override
  String get contractLateNightFieldLabel => 'ชั่วโมงกลางคืน';

  @override
  String get contractDayTypeWeekday => 'วันทำงานปกติ';

  @override
  String get contractDayTypeRestDay => 'วันหยุดประจำสัปดาห์';

  @override
  String get contractDayTypeHoliday => 'วันหยุดนักขัตฤกษ์';

  @override
  String get contractOvertimeLabelWeekday => 'ค่าล่วงเวลาวันทำงานปกติ';

  @override
  String get contractOvertimeLabelRestDay =>
      'ค่าทำงาน/ล่วงเวลาวันหยุดประจำสัปดาห์';

  @override
  String get contractOvertimeLabelHoliday =>
      'ค่าทำงาน/ล่วงเวลาวันหยุดนักขัตฤกษ์';

  @override
  String get contractOvertimeLabelNight => 'ค่ากะกลางคืน';

  @override
  String get contractHourlyRuleWeekday =>
      'วันทำงานปกติ: จ่ายปกติภายในชั่วโมงที่กำหนด ส่วนเกิน × ค่าแรงรายชั่วโมง × ตัวคูณวันทำงานปกติ';

  @override
  String get contractHourlyRuleRestDay =>
      'วันหยุดประจำสัปดาห์: ทุกชั่วโมง × ค่าแรงรายชั่วโมง × ตัวคูณวันหยุดประจำสัปดาห์';

  @override
  String get contractHourlyRuleHoliday =>
      'วันหยุดนักขัตฤกษ์: ทุกชั่วโมง × ค่าแรงรายชั่วโมง × ตัวคูณวันหยุดนักขัตฤกษ์';

  @override
  String get contractMonthlyRuleWeekday =>
      'วันทำงานปกติ: เงินเดือนครอบคลุมชั่วโมงที่กำหนด ส่วนเกิน × ค่าแรงรายชั่วโมง × ตัวคูณวันทำงานปกติ';

  @override
  String get contractMonthlyRuleRestDay =>
      'วันหยุดประจำสัปดาห์: ทุกชั่วโมง × ค่าแรงรายชั่วโมง × ตัวคูณวันหยุดประจำสัปดาห์';

  @override
  String get contractMonthlyRuleHoliday =>
      'วันหยุดนักขัตฤกษ์: ทุกชั่วโมง × ค่าแรงรายชั่วโมง × ตัวคูณวันหยุดนักขัตฤกษ์';

  @override
  String get contractNightRule =>
      'ค่ากะกลางคืน = ชั่วโมงกลางคืน × ค่าแรงรายชั่วโมง × อัตรา เป็นค่าเพิ่มเท่านั้น ไม่ใช่ค่าจ้างเต็มสำหรับชั่วโมงนั้น ตัวอย่าง: 0.5 หมายถึง +50% ต่อชั่วโมงกลางคืน';

  @override
  String get contractRateNightHint => 'เช่น 0.5 (+50%)';

  @override
  String contractHourlyAutoCalcHint(
    Object monthly,
    Object divisor,
    Object hourly,
  ) {
    return 'รายเดือน $monthly ÷ $divisor = รายชั่วโมง $hourly';
  }

  @override
  String get workSystemFullTitle3 => 'ล่วงเวลารายเดือน ｜ เงินเดือนรายเดือน';

  @override
  String get labelMonthlyStandardHours => 'ชั่วโมงมาตรฐานรายเดือน';

  @override
  String get hintMonthlyStandardHours =>
      'คำนวณล่วงเวลาจากชั่วโมงที่เกินยอดรวมรายเดือนนี้';

  @override
  String hintMonthlyStandardHoursAuto(int workDays) {
    return 'ค่าเริ่มต้น: $workDays วันทำงาน × 8 ชั่วโมง (ไม่รวมวันหยุดประจำสัปดาห์และวันหยุดนักขัตฤกษ์)';
  }

  @override
  String get hintMonthlyStandardHoursGrid =>
      'แตะเดือนเพื่อตั้งชั่วโมงมาตรฐาน เดือนที่ไม่ได้กำหนดเองจะคำนวณเป็นวันทำงาน (ไม่รวมวันหยุดประจำสัปดาห์และวันหยุดนักขัตฤกษ์) × 8 ชั่วโมง';

  @override
  String get onboardingSelectTitle => 'เลือกประเภทการจ่ายเงิน';

  @override
  String get onboardingSkipSetup => 'ตั้งค่าภายหลัง';

  @override
  String get onboardingOptionTitle0 => 'เงินเดือนรายเดือน (ชั่วโมงคงที่)';

  @override
  String get onboardingOptionDesc0 =>
      'ทำงาน 8 ชม./วันคงที่ หยุดวันหยุดประจำสัปดาห์';

  @override
  String get onboardingOptionTitle1 => 'เงินเดือนประจำ (จัดกะ/เวลาไม่แน่นอน)';

  @override
  String get onboardingOptionDesc1 => 'ตารางยืดหยุ่น ชั่วโมงรายวันอาจเกิน 8';

  @override
  String get onboardingOptionTitle2 => 'รายชั่วโมงหรือรายวัน';

  @override
  String get onboardingOptionDesc2 =>
      'ได้ค่าจ้างรายชั่วโมงหรือรายวัน ต้องการติดตามรายได้รวม';

  @override
  String get onboardingOptionTitle3 => 'สรุปรายเดือน (ชั่วโมงยืดหยุ่น)';

  @override
  String get onboardingOptionDesc3 =>
      'ข้ามล่วงเวลารายวัน รวมชั่วโมงเกินเพดานรายเดือนสิ้นเดือน';

  @override
  String get onboarding2Title => 'คุณต้องการบันทึกอะไร?';

  @override
  String get onboarding2OptionTitle0 => 'บันทึกเฉพาะ \"ชั่วโมงล่วงเวลา\"';

  @override
  String get onboarding2OptionDesc0 =>
      'เหมาะหากไม่ลงเวลาเข้า-ออก และต้องการคำนวณค่าล่วงเวลาอย่างรวดเร็ว';

  @override
  String get onboarding2OptionTitle1 => 'บันทึก \"ลงเวลาเข้า/ออกงาน\"';

  @override
  String get onboarding2OptionDesc1 =>
      'คำนวณชั่วโมงรวมและล่วงเวลาอัตโนมัติ เหมาะกับการจับคู่บันทึกลงเวลา';

  @override
  String get onboarding2OptionTitle2 => 'บันทึก \"ชั่วโมงรวมรายวัน\"';

  @override
  String get onboarding2OptionDesc2 =>
      'ใส่จำนวนชั่วโมงที่ทำงานวันนี้ เหมาะกับคนทำกะหรือบันทึกด่วน';

  @override
  String get labelFormulaShort => 'สูตร:';

  @override
  String get labelDescriptionShort => 'สรุป:';

  @override
  String get msgSaveSuccessShort => 'บันทึกแล้ว';

  @override
  String get labelFixedAmount => 'จำนวนคงที่';

  @override
  String get labelPercentOfHourly => 'เปอร์เซ็นต์ของรายชั่วโมง';

  @override
  String get labelSelectDeductionMode => 'เลือกโหมดการหัก';

  @override
  String get hintDeductionFormula => 'เปอร์เซ็นต์ × รายชั่วโมง = หักต่อชั่วโมง';

  @override
  String get hintDeductionPerHour =>
      'แสดงการหักต่อชั่วโมง ยอดรวม = ชั่วโมง × อัตรา';

  @override
  String get labelCustomLeaveTypes => 'ประเภทการลาที่กำหนดเอง';

  @override
  String get btnAddCustomLeaveType => 'เพิ่มประเภทการลา';

  @override
  String get dialogAddCustomLeaveTypeTitle => 'เพิ่มประเภทการลา';

  @override
  String get labelLeaveTypeName => 'ชื่อประเภทการลา';

  @override
  String get labelCustomLeavePaid => 'ลาได้ค่าจ้าง (ไม่หัก)';

  @override
  String get labelPaidLeaveShort => 'ได้ค่าจ้าง';

  @override
  String get labelUnpaidLeaveShort => 'ไม่ได้รับค่าจ้าง';

  @override
  String get hintCustomLeaveTypesEmpty =>
      'เพิ่มประเภทการลาของบริษัท เช่น ลาแต่งงาน ลาไว้ทุกข์ ลาประจำเดือน';

  @override
  String dialogDeleteCustomLeaveType(String name) {
    return 'ลบประเภทการลา \"$name\"? บันทึกเดิมจะคงอยู่ แต่เลือกประเภทนี้ไม่ได้แล้ว';
  }

  @override
  String get msgCustomLeaveTypeAdded => 'เพิ่มประเภทการลาแล้ว';

  @override
  String get msgCustomLeaveTypeDeleted => 'ลบประเภทการลาแล้ว';

  @override
  String get msgCustomLeaveTypeNameEmpty => 'กรุณาใส่ชื่อประเภทการลา';

  @override
  String get msgCustomLeaveTypeDuplicate => 'มีชื่อประเภทการลานี้อยู่แล้ว';

  @override
  String get labelDate => 'วันที่';

  @override
  String get autoPrefillLastRecordToast =>
      'เติมข้อมูลจากบันทึกล่าสุดให้อัตโนมัติ (ปิดได้ในการตั้งค่า)';

  @override
  String get btnAutofillLastRecord => 'คัดลอก';

  @override
  String get copyLastRecordSuccessToast => 'คัดลอกบันทึกงานล่าสุดแล้ว';

  @override
  String get copyLastRecordNotFoundToast => 'ไม่พบบันทึกก่อนหน้า';

  @override
  String get btnClearPrefill => 'ล้างข้อมูล';

  @override
  String get dialogAutoPrefillLastRecord => 'เติมบันทึกก่อนหน้าอัตโนมัติ';

  @override
  String get dialogSubtitleAutoPrefillLastRecord =>
      'เมื่อเพิ่มบันทึกงาน จะเติมบันทึกงานล่าสุดใน 14 วันที่ผ่านมาโดยอัตโนมัติ';

  @override
  String dialogSubtitleOvertimeByEndTime(String time) {
    return 'เวลาเลิกงาน $time ส่วนที่เลิกงานจริงเกินเวลานี้จะนับเป็นล่วงเวลา';
  }

  @override
  String get labelExportFields => 'ฟิลด์ส่งออก';

  @override
  String exportSelectedFieldCount(Object count) {
    return 'เลือก $count ฟิลด์';
  }

  @override
  String displayMonthlySalary(Object symbol, Object value) {
    return 'รายเดือน: $symbol$value';
  }

  @override
  String get hintCustomHours => 'ชั่วโมงกำหนดเอง';

  @override
  String get errorRequiredHoursPositive => 'กรุณาใส่ตัวเลขที่มากกว่า 0';

  @override
  String get labelNoWorkRecords => 'ไม่มีบันทึกการทำงาน';

  @override
  String displayOvertimeFee(Object amount) {
    return 'ค่าล่วงเวลา: $amount';
  }

  @override
  String displayHourlySalary(Object symbol, Object value) {
    return 'รายชั่วโมง: $symbol$value/ชม.';
  }

  @override
  String get labelStandardHours => 'ชั่วโมงมาตรฐาน';

  @override
  String get labelActualHours => 'ชั่วโมงจริง';

  @override
  String get labelMonthlyQuotaExcess => 'เกินโควตา';

  @override
  String get hintThresholdQuotaExcess => 'ชั่วโมงจริงลบชั่วโมงมาตรฐานรายเดือน';

  @override
  String get labelThresholdPremiumBreakdown => 'รายละเอียดค่าเพิ่ม';

  @override
  String get hintThresholdPremiumNote =>
      'ค่าเพิ่มวันหยุดและกลางคืนคำนวณแยกจากส่วนเกิน ไม่นับชั่วโมงซ้ำ';

  @override
  String get labelNoThresholdPremiumData => 'ไม่มีรายละเอียดค่าเพิ่มในรอบนี้';

  @override
  String get labelSalaryBreakdownTitle => 'รายละเอียดค่าจ้าง';

  @override
  String get hintSalaryBreakdown => 'ใส่จำนวนให้ตรงสลิปเงินเดือนหรือสัญญาจ้าง';

  @override
  String get hintHourlySalaryUsage => 'ใช้คำนวณค่าเพิ่ม แก้ไขเองได้';

  @override
  String get labelColumnItem => 'รายการ';

  @override
  String get labelColumnHours => 'ชั่วโมง';

  @override
  String get labelColumnAmount => 'จำนวน';

  @override
  String get dialogRatingTitle => 'ชอบ EasySalary ไหม?';

  @override
  String get dialogRatingMessage =>
      'ความคิดเห็นของคุณช่วยให้เราปรับปรุงได้ดีขึ้น';

  @override
  String get btnRatingLater => 'ไว้ภายหลัง';

  @override
  String get btnRatingRate => '👍 ชอบมาก';

  @override
  String get btnRatingFeedback => '💬 ส่งความคิดเห็น';

  @override
  String get weeklyHolidayAllowanceName => 'ค่าเบี้ยเลี้ยงวันหยุดประจำสัปดาห์';

  @override
  String weeklyHolidayAllowanceDetailTitle(Object name, Object jobName) {
    return '$name ($jobName)';
  }

  @override
  String get labelCalculationMethod => 'วิธีคำนวณ';

  @override
  String get labelWeeklyBreakdown => 'รายละเอียดรายสัปดาห์';

  @override
  String get labelWeekPeriod => 'สัปดาห์';

  @override
  String get labelAttendanceDays => 'วันที่มาทำงาน';

  @override
  String get labelEligibleWeekCount => 'สัปดาห์ที่มีสิทธิ';

  @override
  String get suffixWeekUnit => ' สัปดาห์';

  @override
  String get labelTotalAmount => 'รวม';

  @override
  String weeklyHolidayAllowanceFormulaLine(
    Object name,
    Object hours,
    Object days,
    Object hourlyWage,
    Object dailyHours,
    Object weeklyAmount,
  ) {
    return '$name = (รายสัปดาห์ $hoursชม. ÷ $days วัน) × $hourlyWage\n= $dailyHoursชม. × $hourlyWage = $weeklyAmount';
  }

  @override
  String weeklyHolidayAllowanceAttendanceDays(Object actual, Object required) {
    return '$actual/$required วัน';
  }

  @override
  String get weeklyHolidayAllowanceWorkDaysLabel =>
      'วันทำงานตามสัญญา (รายสัปดาห์)';

  @override
  String get weeklyHolidayAllowanceHoursLabel => 'ชั่วโมงตามสัญญา (รายสัปดาห์)';

  @override
  String get suffixWorkDayUnit => ' วัน';

  @override
  String get workSystemDescription0Id =>
      'บันทึกเฉพาะชั่วโมงล่วงเวลา คิดอัตราระดับตาม PP 35/2021 อินโดนีเซีย';

  @override
  String get workSystemDescription1Id =>
      'รองรับรายชั่วโมงหรือรายวัน วันทำงาน 1.5/2.0 วันหยุด 2/3/4 ตามชั่วโมงบังคับ';

  @override
  String get workSystemDescription2Id =>
      'บันทึกชั่วโมงทั้งหมด คิดล่วงเวลาตามประเภทวันและชั่วโมงบังคับ';

  @override
  String get workSystemDescription0Sg =>
      'บันทึกเฉพาะล่วงเวลา ตาม MOM สิงคโปร์ ขั้นเงินวันหยุดและ OT 1.5 เท่า';

  @override
  String get workSystemDescription1Sg =>
      'รายชั่วโมงหรือรายวัน: วันทำงานเกินกำหนด 1.5 เท่า วันพักตามขั้นเงินวัน วันหยุดราชการ=ชั่วโมง×ค่าจ้าง+เงิน 1 วันพิเศษ+OT เกินกำหนด';

  @override
  String get workSystemDescription2Sg =>
      'บันทึกชั่วโมงทั้งหมด คิดตามวันทำงาน/วันพัก/วันหยุดราชการและชั่วโมงบังคับ';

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
  String get aiAssistantTitle => 'ผู้ช่วย AI';

  @override
  String get aiAssistantGreetingOt =>
      'สวัสดี ฉันคือผู้ช่วย EasySalary\nลอง: 「โอที 2 ชั่วโมงวันนี้」「เดือนนี้โอทีกี่ชั่วโมง」「วันหยุดคิดโอทียังไง」';

  @override
  String get aiAssistantGreetingFull =>
      'สวัสดี ฉันคือผู้ช่วย EasySalary\nลอง: 「วันนี้ทำงาน 11 ชั่วโมง」「เดือนนี้โอทีกี่ชั่วโมง」「วันหยุดคิดโอทียังไง」';

  @override
  String get aiAssistantGreetingHourly =>
      'สวัสดี ฉันคือผู้ช่วย EasySalary\nลอง: 「วันนี้ทำ 6 ชั่วโมง」「เดือนนี้ได้เท่าไหร่」「วันหยุดคิดโอทียังไง」';

  @override
  String get aiModeText => 'ข้อความ';

  @override
  String get aiModeVoice => 'เสียง';

  @override
  String get aiInputHintOt => 'บันทึกโอที ดูเดือนนี้ ถามกฎ…';

  @override
  String get aiInputHintFull => 'บันทึกชั่วโมง ดูโอที ถามกฎ…';

  @override
  String get aiInputHintHourly => 'บันทึกชั่วโมง ดูรายได้ ถามกฎ…';

  @override
  String get aiVoiceTapToSpeak => 'กดค้างเพื่อพูด';

  @override
  String get aiVoiceStop => 'ปล่อยเพื่อส่ง';

  @override
  String get aiVoiceTranscribing => 'กำลังรู้จำ…';

  @override
  String get aiVoiceSending => 'กำลังส่ง…';

  @override
  String aiRequestFailed(Object error) {
    return 'คำขอล้มเหลว: $error';
  }

  @override
  String get aiEmptyReply => 'สร้างคำตอบไม่ได้ กรุณาลองพูดใหม่';

  @override
  String get aiProcessedOk => 'เสร็จแล้ว';

  @override
  String get aiSpeechUnavailable =>
      'ต้องอนุญาตไมโครโฟนสำหรับพูด กรุณาเปิดในการตั้งค่า หรือพิมพ์ข้อความแทน';

  @override
  String get aiVoiceEmpty => 'ฟังไม่ชัด ลองพูดอีกครั้ง หรือพิมพ์ข้อความแทน';

  @override
  String aiInputTooLong(int max) {
    return 'ข้อความยาวเกินไป (สูงสุด $max ตัวอักษร)';
  }

  @override
  String get aiErrorAppCheck =>
      'App Check ล้มเหลว กรุณาลงทะเบียน debug token ของอุปกรณ์ใน Firebase Console';

  @override
  String get aiErrorTimeout =>
      'คำขอ AI หมดเวลา กรุณาตรวจสอบเครือข่ายแล้วลองใหม่';

  @override
  String get aiErrorRateLimit =>
      'เรียก App Check บ่อยเกินไป รอ 5–10 นาทีแล้วลองใหม่';

  @override
  String get aiErrorFirebaseTimeout =>
      'เริ่มต้น Firebase หมดเวลา ตรวจสอบเครือข่ายและ App Check แล้วลองใหม่';

  @override
  String aiErrorDailyLimit(int limit) {
    return 'ใช้ AI ครบลิมิตวันนี้แล้ว ($limit ครั้ง) ลองใหม่พรุ่งนี้ หรือบันทึกเอง';
  }

  @override
  String get aiChatHistory => 'ประวัติแชท';

  @override
  String get aiChatNew => 'แชทใหม่';

  @override
  String get aiChatEmpty => 'ยังไม่มีบทสนทนา\nแตะ「แชทใหม่」เพื่อเริ่ม';

  @override
  String get aiChatUntitled => 'แชทไม่มีชื่อ';

  @override
  String get aiChatDeleteTitle => 'ลบแชท?';

  @override
  String get aiChatDeleteContent => 'บทสนทนานี้จะถูกลบออกจากอุปกรณ์นี้';

  @override
  String aiChatMessageCount(int count) {
    return '$count ข้อความ';
  }

  @override
  String get schedulePageTitle => 'ตารางเวร';

  @override
  String get scheduleManagementTitle => 'จัดการตารางเวร';

  @override
  String get workPatternFixed => 'เวลาประจำ';

  @override
  String get workPatternRoster => 'ตารางเวร';

  @override
  String get scheduleShiftTypes => 'กะ';

  @override
  String get scheduleNoRule =>
      'ยังไม่มีตาราง วนทุกไม่กี่วัน หรือตามวันในสัปดาห์';

  @override
  String get scheduleSetCycle => 'ทุกไม่กี่วัน';

  @override
  String get scheduleSetWeekdays => 'ตามวันในสัปดาห์';

  @override
  String scheduleCycleSummary(int work, int rest) {
    return 'ทำ $work หยุด $rest';
  }

  @override
  String get scheduleWeekdaySummary => 'วันเดิมทุกสัปดาห์';

  @override
  String schedulePlannedHoursValue(String hours) {
    return 'วันทำงาน $hours ชม.';
  }

  @override
  String get scheduleStartDate => 'วันเริ่ม';

  @override
  String get scheduleWorkDays => 'วันทำงาน';

  @override
  String get scheduleRestDays => 'วันหยุด';

  @override
  String get schedulePlannedHours => 'ชั่วโมงที่ต้องทำ';

  @override
  String get scheduleRestMark => 'หยุด';

  @override
  String get scheduleHolidayMark => 'นข';

  @override
  String get scheduleHolidayNote => 'วันหยุดนักขัตฤกษ์ กะไม่เลื่อน';

  @override
  String get scheduleSkipHolidays => 'ไม่นับวันหยุดนักขัตฤกษ์';

  @override
  String get scheduleSkipHolidaysHint => 'วันนี้ไม่เข้ากะ กะถัดไปเลื่อนไป';

  @override
  String get scheduleHolidaySkipNote =>
      'วันหยุดนักขัตฤกษ์ วันนี้ไม่เข้ากะ กะถัดไปเลื่อนไป';

  @override
  String get scheduleEditDay => 'แก้วันนี้';

  @override
  String get scheduleFollowRule => 'ตามกฎ';

  @override
  String get scheduleMarkRest => 'วันนี้หยุด';

  @override
  String get scheduleClearDay => 'ลบวันนี้';

  @override
  String get scheduleThisDayEmpty => 'ไม่มีเวร';

  @override
  String get scheduleThisDayRest => 'หยุด';

  @override
  String get scheduleSave => 'บันทึก';

  @override
  String get schedulePickWeekday => 'เลือกอย่างน้อย 1 วัน';

  @override
  String scheduleCycleDay(int day) {
    return 'วันที่ $day';
  }

  @override
  String get scheduleEndDate => 'วันสิ้นสุด';

  @override
  String get scheduleNoEnd => 'ทำซ้ำต่อไป';

  @override
  String get scheduleThisMonth => 'เดือนนี้';

  @override
  String get scheduleThisWeek => 'สัปดาห์นี้';

  @override
  String get scheduleDeleteSegment => 'ลบตารางนี้';

  @override
  String get scheduleAddShift => 'เพิ่มกะ';

  @override
  String get scheduleRemoveShift => 'เอากะนี้ออก';

  @override
  String get scheduleSecondShift => 'กะที่ 2';
}
