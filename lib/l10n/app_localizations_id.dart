// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'EasySalary Boss';

  @override
  String get tabHome => 'Rumah';

  @override
  String get tabClockIn => 'Jam Masuk';

  @override
  String get tabMine => 'AKU';

  @override
  String get btnAddOvertime => 'Lembur';

  @override
  String get btnAddRecord => 'Catatan Cepat';

  @override
  String get btnAddHours => 'Jam';

  @override
  String get labelNetSalary => 'Pembayaran Bawa Pulang';

  @override
  String get labelWorkHours => 'Jam Kerja';

  @override
  String get labelWorkIncome => 'Penghasilan';

  @override
  String get actionCalendar => 'Kalender';

  @override
  String get actionExport => 'Ekspor';

  @override
  String get actionBackup => 'Data Cadangan';

  @override
  String get actionStatistics => 'Statistik';

  @override
  String get sectionTodayRecords => 'Rekor Hari Ini';

  @override
  String get emptyTodayRecords =>
      'Tidak ada catatan untuk hari ini, ketuk untuk menambahkan.';

  @override
  String get emptyTodayRecordsTitle => 'Tidak ada catatan untuk hari ini.';

  @override
  String get emptyTodayRecordsHint => 'Ketuk untuk mencatat jam kerja Anda';

  @override
  String get dialogDeleteTitle => 'Konfirmasi Hapus';

  @override
  String get dialogDeleteContent =>
      'Apakah Anda yakin ingin menghapus catatan ini?';

  @override
  String get btnCancel => 'Batal';

  @override
  String get btnDelete => 'Hapus';

  @override
  String get btnConfirm => 'Konfirmasi';

  @override
  String get btnStart => 'Awal';

  @override
  String get splashTagline => 'Lacak jam kerja, sederhanakan pembayaran Anda';

  @override
  String get splashAgreeText => 'Dengan mengetuk \"Mulai\" Anda menyetujuinya';

  @override
  String get loginAgreePrefix =>
      'Dengan mendaftar atau masuk, Anda menyetujui kami';

  @override
  String get loginAgreeAnd => 'Dan';

  @override
  String get splashPrivacyPolicy => 'Kebijakan Privasi';

  @override
  String get labelJobFilter => 'Filter pekerjaan:';

  @override
  String get labelAllJobs => 'Semua Pekerjaan';

  @override
  String get labelSelectColor => 'Pilih Warna';

  @override
  String get labelRecordColorHint =>
      'Pilih warna untuk menandai catatan ini. Itu akan muncul di kalender dan daftar rumah.';

  @override
  String get btnLogin => 'Masuk';

  @override
  String get msgBackupStarted => 'Pencadangan dimulai...';

  @override
  String get msgBackupCompleted => 'Pencadangan selesai';

  @override
  String msgBackupFailed(Object error) {
    return 'Pencadangan gagal: $error';
  }

  @override
  String msgManualBackupSuccess(Object count) {
    return 'Pencadangan berhasil: data $count.';
  }

  @override
  String get msgBackupNothingPending => 'Tidak ada yang perlu cadangan.';

  @override
  String get labelLocating => 'Menemukan...';

  @override
  String get labelLocationUnknownPermission => 'Tidak Diketahui (Tanpa Izin)';

  @override
  String get labelLocationUnknown => 'Tidak dikenal';

  @override
  String get msgClockInSuccess => 'Jam berhasil';

  @override
  String get msgClockInBeforeClockOut => 'Silakan masuk terlebih dahulu';

  @override
  String get msgClockOutSuccess => 'Jam keluar berhasil';

  @override
  String get msgUpdateClockInFailed =>
      'Tidak dapat memperbarui jam masuk setelah jam keluar';

  @override
  String get msgUpdateClockInSuccess => 'Jam tepat waktu diperbarui';

  @override
  String get msgUpdateClockOutSuccess => 'Waktu keluar jam diperbarui';

  @override
  String msgClockOutSuccessWithHours(Object hours) {
    return 'Selesai. Jam: $hours';
  }

  @override
  String msgUpdateClockOutSuccessWithHours(Object hours) {
    return 'Diperbarui. Jam: $hours';
  }

  @override
  String get msgPleaseClockInFirst => 'Silakan masuk terlebih dahulu';

  @override
  String get msgUndoClockOutNoMatch =>
      'Tidak menemukan catatan absensi yang cocok. Status pulang sudah dibersihkan, cek atau hapus di Kalender';

  @override
  String msgJobWorkHours(Object job, Object hours) {
    return '$job bekerja $hours';
  }

  @override
  String get msgPleaseAddJobFirst =>
      'Silakan tambahkan pekerjaan terlebih dahulu';

  @override
  String get msgPleaseSetHourlyBase =>
      'Harap tetapkan basis per jam terlebih dahulu';

  @override
  String get msgPleaseSetSalary => 'Silakan tentukan gaji Anda terlebih dahulu';

  @override
  String msgSaveFailed(Object error) {
    return 'Gagal menyimpan: $error';
  }

  @override
  String get labelPleaseSelectJob => 'Silakan pilih pekerjaan';

  @override
  String get labelPleaseSetCompanyName =>
      'Harap tetapkan nama perusahaan terlebih dahulu';

  @override
  String get labelJobDefault => 'Pekerjaan';

  @override
  String get btnUpdateClock => 'Perbarui jam';

  @override
  String get labelNotClocked => 'Tidak memiliki jam';

  @override
  String msgClockedAt(Object time) {
    return '$time jam';
  }

  @override
  String get btnClockIn => 'Jam Masuk';

  @override
  String get btnClockOut => 'Jam Keluar';

  @override
  String get btnClocked => 'Jam';

  @override
  String get incompletePunchBannerTitle => 'Absensi belum selesai';

  @override
  String incompletePunchBannerMessage(String date, String time) {
    return '$date $time masuk, belum keluar';
  }

  @override
  String get btnMakeUpClockOut => 'Lengkapi keluar';

  @override
  String get btnClockOutNow => 'Pulang sekarang';

  @override
  String get btnDismissIncompletePunch => 'Abaikan';

  @override
  String get dialogDismissIncompleteTitle => 'Abaikan absensi ini?';

  @override
  String get dialogDismissIncompleteContent =>
      'Catatan masuk hari itu akan dihapus dan tidak dihitung sebagai jam kerja.';

  @override
  String get notificationIncompletePunchTitle => 'Absensi belum selesai';

  @override
  String notificationIncompletePunchBody(String date, String time) {
    return '$date $time masuk — silakan lengkapi jam keluar';
  }

  @override
  String get labelLoginClick => 'Klik untuk Masuk';

  @override
  String get labelGuestMode => 'Modus Tamu';

  @override
  String get labelClickAvatarLogin => 'Masuk untuk menyinkronkan data';

  @override
  String get labelDataEncryptionOn => 'Perlindungan enkripsi data aktif';

  @override
  String get labelUser => 'Pengguna';

  @override
  String get labelNotLoggedIn => 'Tidak Masuk';

  @override
  String get labelClockIn => 'Jam Masuk';

  @override
  String get labelClockOut => 'Jam Keluar';

  @override
  String get notificationClockInTitle =>
      'Selamat pagi! Ingatlah untuk mencatat waktu';

  @override
  String get notificationClockInBody =>
      'Siap untuk bekerja? Jangan lupa mencatat waktu mulai Anda!';

  @override
  String get notificationClockOutTitle => 'Kerja bagus! Waktunya keluar';

  @override
  String get notificationClockOutBody =>
      'Saatnya pulang! Jangan lupa untuk mencatat waktu berakhir Anda.';

  @override
  String notificationShiftClockInTitle(String shift) {
    return '$shift: Pengingat masuk';
  }

  @override
  String notificationShiftClockOutTitle(String shift) {
    return '$shift: Pengingat pulang';
  }

  @override
  String get notificationWorkHoursTitle => 'Pengingat Jam Kerja';

  @override
  String get notificationWorkHoursBody =>
      'Jangan lupa mencatat jam kerja Anda hari ini!';

  @override
  String get msgLogout => 'Keluar';

  @override
  String get menuDeleteAccount => 'Hapus Akun';

  @override
  String get dialogDeleteAccountTitle => 'Hapus Akun';

  @override
  String get dialogDeleteAccountContent =>
      'Tindakan ini tidak dapat dibatalkan. Akun Anda dan semua data cadangan cloud akan dihapus secara permanen. Apakah Anda yakin ingin melanjutkan?';

  @override
  String get msgDeleteAccountSuccess => 'Akun dihapus';

  @override
  String msgDeleteAccountFailed(Object error) {
    return 'Gagal menghapus akun: $error';
  }

  @override
  String get msgDeleteAccountReauthRequired =>
      'Demi keamanan, harap keluar, masuk lagi, lalu hapus akun Anda';

  @override
  String get btnDeleteAccountConfirm => 'Hapus';

  @override
  String get dialogLogoutTitle => 'Keluar';

  @override
  String get dialogLogoutContent => 'Apakah Anda yakin ingin keluar?';

  @override
  String get msgLoginRequired => 'Silakan login terlebih dahulu';

  @override
  String msgInviteShare(Object inviteCode) {
    return 'Saya menggunakan Aplikasi Catatan Lembur. Gunakan kode undangan saya: $inviteCode untuk mendapatkan VIP!';
  }

  @override
  String get dialogInviteCodeTitle => 'Masukkan Kode Undangan';

  @override
  String get inputInviteCodeHint => 'Masukkan kode undangan teman';

  @override
  String get msgInviteCodeSuccess => 'Kode undangan telah ditukarkan!';

  @override
  String get msgInviteCodeFailed =>
      'Penukaran gagal, periksa kode atau apakah sudah ditukarkan';

  @override
  String get btnLogout => 'Keluar';

  @override
  String get btnLoginImmediately => 'Masuk Sekarang';

  @override
  String get menuVipStatus => 'Status Pro';

  @override
  String get labelActivated => 'Diaktifkan';

  @override
  String get labelNotActivated => 'Tidak Diaktifkan';

  @override
  String menuPro(String appName) {
    return '$appName Premium';
  }

  @override
  String get proPaywallTitle => 'Tingkatkan ke Premium';

  @override
  String proPaywallHeadline(String appName) {
    return 'Tingkatkan ke $appName Premium';
  }

  @override
  String get proPaywallSubtitle =>
      'Cadangan otomatis, pulihkan dari cloud, dan ekspor laporan.';

  @override
  String proSaveBadge(int percent) {
    return 'Hemat $percent%';
  }

  @override
  String proYearlyPerMonthHint(String price) {
    return 'Sekitar $price/bln';
  }

  @override
  String proMonthlyBilledHint(String price) {
    return '$price/bln';
  }

  @override
  String get proLinkTerms => 'Ketentuan Layanan';

  @override
  String get proLinkPrivacy => 'Kebijakan Privasi';

  @override
  String get proFeatureAi => 'Kuota asisten AI harian lebih besar';

  @override
  String get proFeatureBackup => 'Cadangan data otomatis ke cloud';

  @override
  String get proFeatureRestore => 'Pulihkan data dari cloud';

  @override
  String get proFeatureExport => 'Ekspor laporan jam kerja dan gaji';

  @override
  String get proSubscribeMonthly => 'Bulanan';

  @override
  String get proSubscribeYearly => 'Tahunan';

  @override
  String get proSubscribeLifetime => 'Sekali bayar seumur hidup';

  @override
  String get proManageSubscription => 'Kelola langganan';

  @override
  String get proLifetimeOwnedCta => 'Selesai';

  @override
  String get proActiveHeadline => 'Premium sudah aktif';

  @override
  String proActiveLead(String store) {
    return 'Fitur di bawah sudah dapat digunakan. Batalkan atau ubah paket di pengaturan $store.';
  }

  @override
  String get proActiveLeadLifetime =>
      'Anda telah membeli Premium selamanya. Fitur di bawah tetap tersedia.';

  @override
  String get proBenefitsTitle => 'Manfaat Premium';

  @override
  String get proPlansTitle => 'Pilih paket';

  @override
  String get proUpgradeCta => 'Tingkatkan sekarang';

  @override
  String get proRestorePurchases => 'Pulihkan pembelian';

  @override
  String get proRestoreSuccess => 'Premium dipulihkan';

  @override
  String get proRestoreNothing => 'Tidak ada pembelian yang dapat dipulihkan';

  @override
  String get proPurchaseSuccess => 'Premium sudah aktif';

  @override
  String get proPurchaseFailed => 'Pembelian gagal. Silakan coba lagi.';

  @override
  String get proOfferingsUnavailable =>
      'Tidak dapat memuat paket. Silakan coba lagi nanti.';

  @override
  String get proNotConfigured =>
      'Pembelian sementara tidak tersedia. Silakan coba lagi nanti.';

  @override
  String proLegalNote(String store) {
    return 'Ditagih melalui $store dan diperpanjang otomatis. Batalkan kapan saja di pengaturan $store.';
  }

  @override
  String get proAiQuotaExceeded =>
      'Kuota AI hari ini sudah habis. Tingkatkan ke Premium untuk kuota harian lebih besar.';

  @override
  String get proAutoBackupNeedsPro =>
      'Cadangan otomatis adalah fitur Premium. Cadangan sekali ketuk tetap gratis.';

  @override
  String get proCloudRestoreNeedsPro =>
      'Pulihkan dari cloud adalah fitur Premium.';

  @override
  String get proBadgeLabel => 'Premium';

  @override
  String get exportFormatCsv => 'CSV';

  @override
  String get exportFormatPdf => 'Laporan PDF';

  @override
  String get exportPdfTitle => 'Laporan kerja';

  @override
  String get menuAutoBackup => 'Pencadangan Otomatis';

  @override
  String get msgLoginRequiredBackup => 'Silakan masuk ke cadangan';

  @override
  String get menuBackupNow => 'Cadangkan Sekarang';

  @override
  String labelUnsyncedItems(Object count) {
    return '$count belum sinkron';
  }

  @override
  String get labelAllBackedUp => 'Semua dicadangkan';

  @override
  String get menuRestoreFromCloud => 'Pulihkan dari Cloud';

  @override
  String get dialogSyncCloudTitle => 'Sinkronkan Data Cloud';

  @override
  String get dialogSyncCloudDesc =>
      'Gabungkan catatan di seluruh perangkat secara otomatis agar data Anda selalu terbaru. Perubahan lokal Anda akan dipertahankan dan tidak ditimpa.';

  @override
  String get labelSyncProgress => 'Sinkronisasi Kemajuan';

  @override
  String get msgSyncCompleted => 'Sinkronisasi selesai';

  @override
  String msgSyncCompletedWithCounts(Object workRecords) {
    return 'Catatan kerja $workRecords dipulihkan.';
  }

  @override
  String msgSyncFailed(Object error) {
    return 'Sinkronisasi gagal: $error';
  }

  @override
  String get btnSyncNow => 'Sinkronkan Sekarang';

  @override
  String get msgLoginRequiredBackupNow =>
      'Silakan login untuk membuat cadangan data';

  @override
  String menuInvite(Object count) {
    return 'Undang Teman ($count diundang)';
  }

  @override
  String get menuInviteSubtitle =>
      'Undang pengguna baru, keduanya mendapat waktu VIP';

  @override
  String get menuInputInviteCode => 'Masukkan Kode Undangan';

  @override
  String get menuSettings => 'Pengaturan';

  @override
  String get menuAbout => 'Tentang Aplikasi';

  @override
  String get menuShareApp => 'Bagikan Aplikasi';

  @override
  String get msgShareApp =>
      'Baru-baru ini pakai EasySalary buat catat jam kerja dan hitung gaji, jauh lebih praktis! Lembur sama gaji langsung dihitung. Coba juga yuk~';

  @override
  String get menuFeedback => 'Masukan';

  @override
  String get menuRateApp => 'Nilai Kami ⭐⭐⭐⭐⭐';

  @override
  String get export_header_shift => 'Menggeser';

  @override
  String get export_header_normal_wage => 'Upah Normal';

  @override
  String get export_header_leave_deduction => 'Tinggalkan Jumlah Pengurangan';

  @override
  String get export_header_leave_duration_hours => 'Durasi Cuti (jam)';

  @override
  String get export_header_work_day_type => 'Jenis Hari Kerja';

  @override
  String get export_header_is_emergency => 'Pekerjaan Darurat';

  @override
  String get export_header_late_night_duration => 'Durasi Larut Malam (jam)';

  @override
  String get export_header_late_night_wage => 'Pembayaran Larut Malam';

  @override
  String get export_dialog_select_fields => 'Pilih bidang ekspor';

  @override
  String get export_dialog_section_basic => 'Bidang Dasar';

  @override
  String get export_dialog_section_income => 'Terkait Pendapatan';

  @override
  String get export_dialog_section_leave => 'Tinggalkan & Jenis';

  @override
  String get export_error_file_not_exists => 'Berkas sudah tidak ada lagi';

  @override
  String export_error_cannot_open_file(Object msg) {
    return 'Tidak dapat membuka file: $msg';
  }

  @override
  String get export_error_share_failed => 'Gagal berbagi';

  @override
  String get export_confirm_delete_title => 'Hapus Konfirmasi';

  @override
  String export_confirm_delete_content(Object fileName) {
    return 'Hapus file yang diekspor ini?\n$fileName';
  }

  @override
  String get export_button_delete => 'Menghapus';

  @override
  String get export_error_select_one_field =>
      'Silakan pilih setidaknya satu bidang';

  @override
  String get export_history_prev_cycle => 'Siklus Sebelumnya';

  @override
  String get export_history_next_cycle => 'Siklus Berikutnya';

  @override
  String get export_history_title => 'Ekspor Riwayat';

  @override
  String get export_button_share => 'Membagikan';

  @override
  String labelDeviceId(Object deviceId) {
    return 'ID Perangkat: $deviceId';
  }

  @override
  String get reminderBefore5Min => '5 menit sebelum bekerja';

  @override
  String get reminderBefore10Min => '10 menit sebelum bekerja';

  @override
  String get reminderBefore15Min => '15 menit sebelum bekerja';

  @override
  String get reminderBefore30Min => '30 menit sebelum bekerja';

  @override
  String get reminderBefore1Hour => '1 jam sebelum bekerja';

  @override
  String get reminderAfter5Min => '5 menit setelah bekerja';

  @override
  String get reminderAfter10Min => '10 menit setelah bekerja';

  @override
  String get reminderAfter15Min => '15 menit setelah bekerja';

  @override
  String get reminderAfter30Min => '30 menit setelah bekerja';

  @override
  String get reminderAfter1Hour => '1 jam setelah bekerja';

  @override
  String get reminderAtClockOutTime => 'Waktu habis';

  @override
  String get dialogSelectReminderTime => 'Pilih Waktu Pengingat';

  @override
  String get dialogSelectClockInTime => 'Pilih Jam Dalam Waktu';

  @override
  String get dialogSelectClockOutTime => 'Pilih Waktu Keluar Jam';

  @override
  String get labelClockInTime => 'Jam Dalam Waktu';

  @override
  String get labelClockOutTime => 'Waktu Keluar Jam';

  @override
  String get labelReminderTime => 'Waktu Pengingat';

  @override
  String msgUrlLaunchFailed(Object url) {
    return 'Tidak dapat meluncurkan URL: $url';
  }

  @override
  String get msgCheckingUpdate => 'Memeriksa pembaruan...';

  @override
  String get menuCheckUpdate => 'Periksa Pembaruan';

  @override
  String get dialogCheckUpdateTitle => 'Periksa Pembaruan';

  @override
  String get msgAppIsLatest => 'Aplikasi sudah diperbarui';

  @override
  String get appBarTitleAbout => 'Tentang Kami';

  @override
  String get menuTerms => 'Perjanjian Pengguna';

  @override
  String get menuPrivacy => 'Kebijakan Privasi';

  @override
  String get menuContact => 'Hubungi Pengembang';

  @override
  String get dialogAddHourlyWageTitle => 'Tambahkan Pekerjaan';

  @override
  String get dialogEditHourlyWageTitle => 'Sunting Pekerjaan';

  @override
  String get labelJobName => 'Nama Pekerjaan';

  @override
  String get hintJobName => 'Masukkan nama pekerjaan';

  @override
  String get labelHourlyWage => 'Upah Per Jam';

  @override
  String get emptyHourlyWageJobs =>
      'Belum ada pekerjaan, ketuk untuk menambahkan';

  @override
  String get hourlyJobReorderHint =>
      'Tekan lama lalu seret untuk mengatur urutan';

  @override
  String get btnAdd => 'Tambah';

  @override
  String get labelAgreedHourlyWage => 'Upah per jam yang disepakati';

  @override
  String get labelWageModeHourly => 'Per jam';

  @override
  String get labelWageModeDaily => 'Harian';

  @override
  String get labelDailyWage => 'Upah harian';

  @override
  String get labelStandardHoursPerDay => 'Jam kerja standar per hari';

  @override
  String get hintStandardHoursPerDay => 'Masukkan jam kerja standar per hari';

  @override
  String get labelDerivedHourlyWage => 'Setara upah per jam';

  @override
  String get btnFullAttendance => 'Sehari penuh';

  @override
  String get hintDailyWage => 'Masukkan upah harian';

  @override
  String get hintAgreedHourlyWage => 'Masukkan upah per jam yang disepakati';

  @override
  String get labelHasAllowance => 'Punya Tunjangan?';

  @override
  String get labelAllowanceAmount => 'Tunjangan Lainnya';

  @override
  String get hintAllowanceAmount => 'Masukkan jumlah tunjangan';

  @override
  String get labelNormalWorkingHours => 'Jam Kerja Normal Bulan Ini';

  @override
  String get hintNormalWorkingHours => 'Masukkan jam kerja normal';

  @override
  String get labelOvertimeBaseHourlyWage => 'Upah Per Jam Hari Kerja';

  @override
  String get labelYes => 'Ya';

  @override
  String get labelNo => 'TIDAK';

  @override
  String get suffixHourlySalary => '/jam';

  @override
  String get dialogSetAttendanceDayTitle => 'Tetapkan Hari Mulai Kehadiran';

  @override
  String get dialogSetAttendanceDayDesc =>
      'Siklus kehadiran dimulai pada hari ini setiap bulan';

  @override
  String get hintInputAttendanceDay => 'Masuk hari (1-31)';

  @override
  String get suffixDay => '';

  @override
  String get dialogSetWorkDaysTitle => 'Tetapkan Hari Kerja';

  @override
  String get sectionCurrentWorkSystem => 'Sistem Kerja Saat Ini';

  @override
  String get sectionRelatedSettings => 'Pengaturan Terkait';

  @override
  String get settingSalarySettings => 'Pengaturan Gaji';

  @override
  String labelBaseSalary(Object salary) {
    return 'Gaji Pokok: $salary/bulan';
  }

  @override
  String get labelOvertimeHourlySalary => 'Gaji Lembur/Per Jam';

  @override
  String get settingAttendanceCycle => 'Periode gaji';

  @override
  String get payPeriodSettingsTitle => 'Periode gaji';

  @override
  String get payPeriodSettingsPageTitle => 'Pengaturan periode gaji';

  @override
  String get payPeriodSalaryCycleTitle => 'Periode gaji';

  @override
  String get payPeriodSalaryCycleDesc =>
      'Gaji pokok, tunjangan, potongan, dan kehadiran dihitung dalam periode ini';

  @override
  String get payPeriodOvertimeCycleTitle => 'Periode upah lembur';

  @override
  String get payPeriodOvertimeCycleDesc =>
      'Jam dan upah lembur dihitung dalam periode ini; bisa berbeda dari gaji';

  @override
  String get payPeriodTypeWeekly => 'Mingguan';

  @override
  String get payPeriodTypeBiweekly => 'Dwi-mingguan';

  @override
  String get payPeriodTypeSemiMonthly => 'Setengah bulan';

  @override
  String get payPeriodTypeMonthly => 'Bulanan';

  @override
  String get payPeriodWeekStartLabel => 'Hari mulai periode gaji';

  @override
  String get payPeriodBiweeklyAnchorHint =>
      'Periode berulang setiap 14 hari dari tanggal ini';

  @override
  String get payPeriodSemiMonthlyDesc => 'Tanggal 1–15 / 16–akhir bulan';

  @override
  String get payPeriodPickBiweeklyAnchor => 'Pilih tanggal mulai';

  @override
  String payPeriodPreviewCurrent(Object range) {
    return 'Periode gaji: $range';
  }

  @override
  String payPeriodSummaryWeekly(Object weekday) {
    return 'Mingguan · dari $weekday';
  }

  @override
  String payPeriodSummaryBiweekly(Object range) {
    return 'Dwi-mingguan $range';
  }

  @override
  String get overtimePayPeriodSplitTitle => 'Periode lembur';

  @override
  String get overtimePayPeriodSplitDesc =>
      'Upah lembur dapat dihitung dalam periode terpisah dari gaji';

  @override
  String get overtimePayPeriodStartDesc => 'Tanggal mulai setiap bulan';

  @override
  String overtimePayPeriodPreview(Object range) {
    return 'Periode lembur: $range';
  }

  @override
  String overtimePayPeriodStatsHint(Object range) {
    return 'Periode lembur: $range';
  }

  @override
  String get overtimePayPeriodModeSame => 'Sama dengan periode gaji';

  @override
  String get overtimePayPeriodModePrevious => 'Periode sebelumnya';

  @override
  String get overtimePayPeriodModeNext => 'Periode berikutnya';

  @override
  String get overtimePayPeriodModeCustom =>
      'Kustom (bulanan dari tanggal tertentu)';

  @override
  String overtimePayPeriodPreviewSalary(Object range) {
    return 'Periode gaji: $range';
  }

  @override
  String overtimePayPeriodPreviewOvertime(Object range) {
    return 'Periode lembur: $range';
  }

  @override
  String labelAttendanceCycleCustom(Object startDay, Object endDay) {
    return '$startDay ke bulan depan $endDay';
  }

  @override
  String get labelAttendanceCycleDefault => 'tanggal 1 hingga akhir bulan';

  @override
  String get labelAttendanceCyclePickerDefault =>
      'Bulanan: tanggal 1 hingga akhir bulan';

  @override
  String labelAttendanceCyclePickerOption(Object startDay, Object endDay) {
    return 'Bulanan: $startDay hingga bulan depan $endDay';
  }

  @override
  String get settingMonthlyStandardHours => 'Jam Standar Bulanan';

  @override
  String get settingWorkDays => 'Pengaturan Hari Kerja';

  @override
  String get workSystemOvertime => 'Hanya Lembur';

  @override
  String get workSystemHourly => 'Upah per jam atau harian';

  @override
  String get workSystemComprehensive => 'Kehadiran Penuh';

  @override
  String get workSystemMonthlyThreshold => 'Lembur Bulanan';

  @override
  String get appBarTitleWorkSystem => 'Sistem kerja';

  @override
  String get weekdayMon => 'Senin';

  @override
  String get weekdayTue => 'Selasa';

  @override
  String get weekdayWed => 'Menikahi';

  @override
  String get weekdayThu => 'Kam';

  @override
  String get weekdayFri => 'Jumat';

  @override
  String get weekdaySat => 'Duduk';

  @override
  String get weekdaySun => 'Matahari';

  @override
  String get appBarTitleSalarySettings => 'Pengaturan Gaji';

  @override
  String get labelMonthlySalary => 'Gaji Bulanan';

  @override
  String get labelSalaryEffectiveDate => 'Tanggal Berlaku';

  @override
  String get appBarTitleSalaryHistory => 'Riwayat Gaji';

  @override
  String get msgSalaryHistoryEmpty =>
      'Belum ada riwayat gaji. Entri muncul setelah Anda menyimpan pengaturan gaji.';

  @override
  String get dialogDeleteSalaryHistoryContent =>
      'Setelah dihapus, tanggal berlaku ini tidak lagi dipakai untuk gaji pokok. Hapus?';

  @override
  String get hintVoidLaterSalaryHistory =>
      'Setelah disimpan, riwayat gaji yang lebih baru dari tanggal berlaku ini akan dibatalkan. Gaji pokok mengikuti penyimpanan ini.\nCatatan absen dan jam kerja Anda tidak terpengaruh.';

  @override
  String get labelSalaryHistoryCurrent => 'Berlaku sekarang';

  @override
  String get labelSalaryHistoryVoided => 'Tidak berlaku lagi';

  @override
  String get btnChangeJob => 'Ganti pekerjaan';

  @override
  String get appBarTitleNewJobSalarySettings =>
      'Pengaturan gaji pekerjaan baru';

  @override
  String get dialogChangeJobTitle => 'Ganti pekerjaan';

  @override
  String get dialogChangeJobContent =>
      'Anda akan membuka pengaturan pekerjaan baru dan mengisi perusahaan serta gaji lagi. Absensi dan riwayat lama tetap ada, dan pekerjaan baru dicatat di riwayat gaji.';

  @override
  String get labelHourlySalary => 'Gaji Per Jam';

  @override
  String get labelDeduction => 'Deduksi';

  @override
  String get sectionOvertimeSettings => 'Pengaturan Lembur';

  @override
  String get labelOvertimeMultiplier => 'Pengganda Perpanjangan Waktu:';

  @override
  String get dialogConfirmSaveTitle => 'Konfirmasi Simpan';

  @override
  String get btnSave => 'Simpan';

  @override
  String get btnSaveChanges => 'Simpan Perubahan';

  @override
  String get msgSaveSuccess => 'Berhasil disimpan';

  @override
  String get overtimeNormal => 'Lembur Biasa';

  @override
  String get overtimeWeekend => 'Lembur Akhir Pekan';

  @override
  String get overtimeHoliday => 'Lembur Liburan';

  @override
  String get actionAdd => 'Tambah';

  @override
  String get titleHourlyWage => 'Upah Per Jam';

  @override
  String get hintInputName => 'Masukkan nama';

  @override
  String get hintInputRate => 'Masukkan tarif';

  @override
  String get overtimeNight => 'Lembur Malam';

  @override
  String get overtimeOther => 'Lembur Lainnya';

  @override
  String get labelNormal => 'Biasa';

  @override
  String get labelWeekend => 'Akhir pekan';

  @override
  String get labelHoliday => 'Hari libur';

  @override
  String get labelWeekday => 'Hari kerja';

  @override
  String get labelRestDay => 'Hari istirahat';

  @override
  String get labelHolidayDay => 'Hari libur';

  @override
  String get labelStatutoryHoliday => 'Hari Libur Wajib';

  @override
  String get labelWorkDayType => 'Jenis Hari Kerja';

  @override
  String get labelNight => 'Malam';

  @override
  String get labelOther => 'Lainnya';

  @override
  String get suffixMultiplier => 'X';

  @override
  String get currencySymbol => '\$';

  @override
  String get suffixHourlyRate => '\$/jam';

  @override
  String get tabOvertimeStats => 'Statistik Lembur';

  @override
  String get tabMonthlySalary => 'Rincian Gaji';

  @override
  String get labelOvertimeIncome => 'Pendapatan Lembur';

  @override
  String get labelOvertimeDays => 'Hari Lembur';

  @override
  String get labelOvertimeDuration => 'Jam Lembur';

  @override
  String get labelOvertimeDurationDist => 'Distribusi Durasi';

  @override
  String get labelSummary => 'Ringkasan';

  @override
  String get labelOvertimeOverview => 'Ikhtisar Lembur';

  @override
  String get overtimeOverviewByDayType => 'Menurut jenis hari';

  @override
  String get overtimeOverviewByRate => 'Menurut tarif';

  @override
  String get labelNoOvertimeData => 'Tidak ada data lembur untuk siklus ini';

  @override
  String get labelOvertimeIncomeAnalysis => 'Analisis Pendapatan';

  @override
  String get labelNoData => 'Tidak Ada Data';

  @override
  String get labelBasicItems => 'Barang Dasar';

  @override
  String get labelBasicSalary => 'Gaji Pokok';

  @override
  String get labelOvertimeSalary => 'Gaji Lembur';

  @override
  String get labelSubsidyItems => 'Barang Subsidi';

  @override
  String get btnManageSubsidies => 'Kelola Subsidi';

  @override
  String get labelDeductionItems => 'Item Pengurangan';

  @override
  String get btnManageDeductions => 'Kelola Pengurangan';

  @override
  String get labelNetIncomeMonthly => 'Pendapatan Bersih (Bulanan)';

  @override
  String get labelTotalIncome => 'Pendapatan';

  @override
  String get labelTotalDeduction => 'Potongan:';

  @override
  String get btnImportLastMonthConfig => 'Impor Konfigurasi Periode Sebelumnya';

  @override
  String get msgImportLastMonthNoData =>
      'Tidak ada data konfigurasi untuk periode sebelumnya';

  @override
  String msgImportLastMonthSuccess(int count) {
    return 'Item $count yang diimpor';
  }

  @override
  String msgImportLastMonthPartial(int imported, int skipped) {
    return 'Item $imported yang diimpor, $skipped sudah ada dan dilewati';
  }

  @override
  String get msgImportLastMonthAllExists =>
      'Semua barang sudah ada, tidak ada yang perlu di import';

  @override
  String msgImportLastMonthFailed(Object error) {
    return 'Impor gagal: $error';
  }

  @override
  String get labelPayableAmount => 'Bruto:';

  @override
  String get labelHourlyWorkIncome => 'Gaji Kerja Per Jam';

  @override
  String get btnDeletePermanent => 'Hapus Secara Permanen';

  @override
  String dialogEditTitle(Object name) {
    return 'Sunting - $name';
  }

  @override
  String get labelItemName => 'Nama Barang';

  @override
  String get btnDeleteItem => 'Hapus Barang';

  @override
  String dialogAddTitle(Object title) {
    return 'Tambahkan $title';
  }

  @override
  String btnCustomAdd(Object title) {
    return 'Kustom Tambahkan $title';
  }

  @override
  String get tooltipBack => 'Kembali';

  @override
  String get labelWelcomeBack => 'Selamat Datang kembali';

  @override
  String get labelLoginMethod => 'Pilih metode masuk';

  @override
  String get btnLoginGoogle => 'Lanjutkan dengan Google';

  @override
  String get btnLoginApple => 'Lanjutkan dengan Apple';

  @override
  String get btnLoginEmail => 'Masuk/Daftar dengan Email';

  @override
  String get titleCreateAccount => 'Buat Akun';

  @override
  String get titleEmailLogin => 'Masuk Email';

  @override
  String get labelEmail => 'E-mail';

  @override
  String get hintEmail => 'nama@contoh.com';

  @override
  String get labelPassword => 'Kata sandi';

  @override
  String get btnSignUp => 'Daftar';

  @override
  String get btnLoginAction => 'Masuk';

  @override
  String get labelHasAccount => 'Punya akun?';

  @override
  String get labelNoAccount => 'Tidak ada akun?';

  @override
  String get btnGoSignUp => 'Daftar';

  @override
  String get msgInputEmailPassword => 'Masukkan email dan kata sandi';

  @override
  String get titleEmailRegistered => 'Email Terdaftar';

  @override
  String get contentEmailRegistered =>
      'Email ini sudah terdaftar.\n\nJika Anda menggunakan Google atau Apple, silakan gunakan tombol tersebut.\n\nJika itu akun email, silakan login.';

  @override
  String get btnGoEmailLogin => 'Pergi ke Masuk';

  @override
  String get msgWeakPassword => 'Kata sandi terlalu lemah';

  @override
  String get btnForgotPassword => 'Lupa kata sandi?';

  @override
  String get titleForgotPassword => 'Lupa Kata Sandi';

  @override
  String get titleEmailSent => 'Periksa Email Anda';

  @override
  String get btnResetPassword => 'Atur Ulang Kata Sandi';

  @override
  String get msgForgotPasswordHint =>
      'Masukkan email Anda dan kami akan mengirimkan Anda tautan reset';

  @override
  String get msgPasswordResetSent =>
      'Email pengaturan ulang kata sandi terkirim, silakan periksa kotak masuk Anda';

  @override
  String get msgEnterEmailToReset =>
      'Silakan masukkan alamat email Anda terlebih dahulu';

  @override
  String get msgInvalidEmail => 'Format email tidak valid';

  @override
  String get msgLoginError =>
      'Gagal masuk.\nPetunjuk: Coba login Google/Apple jika pernah digunakan sebelumnya.';

  @override
  String get msgUserNotFound =>
      'Email ini tidak terdaftar. Silakan mendaftar terlebih dahulu.';

  @override
  String get msgWrongPassword => 'Kata sandi salah. Silakan coba lagi.';

  @override
  String get msgTooManyRequests =>
      'Terlalu banyak upaya yang gagal. Silakan coba lagi nanti.';

  @override
  String get msgUserDisabled => 'Akun ini telah dinonaktifkan.';

  @override
  String get msgLoggingInPleaseWait => 'Masuk, harap tunggu...';

  @override
  String msgOperationFailed(Object error) {
    return 'Operasi gagal: $error';
  }

  @override
  String get labelDurationOvertime => 'Durasi Lembur';

  @override
  String get labelDurationWork => 'Lama pengerjaan';

  @override
  String get labelDurationComprehensive => 'Durasi Jam';

  @override
  String get labelHourlyMultiplier => 'Pengganda Per Jam';

  @override
  String get btnConfirmOvertime => 'Konfirmasi Lembur';

  @override
  String get btnConfirmHourly => 'Konfirmasi Setiap Jam';

  @override
  String get btnConfirmComprehensive => 'Konfirmasi Jam';

  @override
  String titleCustomMultiplier(Object label) {
    return '$label khusus';
  }

  @override
  String get hintMultiplier => 'misalnya 1.25, 2.5...';

  @override
  String get labelStartTime => 'Waktu Mulai';

  @override
  String get labelEndTime => 'Akhir Waktu';

  @override
  String get labelRemark => 'Komentar';

  @override
  String get labelTip => 'Tip';

  @override
  String get dialogSubtitleTip => 'Tampilkan input tip';

  @override
  String get hintEnterTip => 'Masukkan tip';

  @override
  String get labelClickToEdit => 'Klik untuk mengedit';

  @override
  String labelHourlySalaryValue(Object value) {
    return 'Setiap Jam: $value';
  }

  @override
  String get hintRemark => 'Masukkan komentar...';

  @override
  String get labelDateColon => 'Tanggal:';

  @override
  String get labelSettlementMultiplierColon => 'Pengganda Penyelesaian:';

  @override
  String get msgConfirmSave => 'Simpan informasi ini?';

  @override
  String get titleConfirmModify => 'Konfirmasi Modifikasi';

  @override
  String get labelOvertimeMultiplierSimple => 'Pengganda Lembur';

  @override
  String get suffixHour => 'Jam';

  @override
  String get suffixMinute => 'menit';

  @override
  String get appBarTitleSwitchWorkSystem => 'Ganti Sistem Kerja';

  @override
  String get dialogSwitchSystemTitle => 'Ganti Sistem Kerja';

  @override
  String msgSwitchSystemConfirm(Object title) {
    return 'Beralih ke \"$title\"? Metode penghitungan dapat berubah.';
  }

  @override
  String msgSwitchSuccess(Object title) {
    return 'Beralih ke: $title';
  }

  @override
  String get labelSelected => 'Terpilih';

  @override
  String get separatorComma => ',';

  @override
  String get shiftMorning => 'Pagi';

  @override
  String get shiftMid => 'Siang';

  @override
  String get shiftNight => 'Malam';

  @override
  String get shiftDay => 'Hari';

  @override
  String get shiftOvernight => 'Semalam';

  @override
  String get shiftRest => 'Istirahat';

  @override
  String get sectionLeave => 'Cuti';

  @override
  String get dialogTabOvertime => 'Lembur';

  @override
  String get dialogTabWorkHours => 'Jam Kerja';

  @override
  String get leavePaid => 'Cuti Berbayar';

  @override
  String get leavePersonal => 'Cuti Pribadi';

  @override
  String get leaveSick => 'Cuti sakit';

  @override
  String get leaveOther => 'Cuti Lainnya';

  @override
  String get leaveSpecial => 'Cuti Tahunan';

  @override
  String get leaveCompensatory => 'Cuti Pengganti';

  @override
  String get labelLeaveManagement => 'Kelola Cuti';

  @override
  String get labelCompensatoryLeaveBalance => 'Saldo';

  @override
  String get labelCompensatoryLeaveConverted => 'Dikonversi';

  @override
  String get labelCompensatoryLeaveUsed => 'Terpakai';

  @override
  String labelCompensatoryLeaveRemainingShort(Object hours) {
    return 'Sisa $hours jam';
  }

  @override
  String labelCompensatoryLeaveHoursValue(Object hours) {
    return '$hours jam';
  }

  @override
  String get labelCompensatoryConvertRecords => 'Konversi';

  @override
  String get labelCompensatoryUseRecords => 'Penggunaan';

  @override
  String get emptyCompensatoryConvertRecords => 'Belum ada konversi';

  @override
  String get emptyCompensatoryUseRecords => 'Belum ada penggunaan';

  @override
  String get btnConvertOvertimeToCompensatory => 'Konversi dari lembur';

  @override
  String get titleConvertOvertimeToCompensatory =>
      'Konversi lembur ke cuti pengganti';

  @override
  String labelCompensatoryConvertMonth(Object year, Object month) {
    return '$month/$year';
  }

  @override
  String get emptyConvertibleOvertime => 'Tidak ada lembur bulan ini';

  @override
  String labelConvertibleOvertimeHours(Object hours) {
    return 'Tersedia $hours jam';
  }

  @override
  String get hintConvertCompensatoryHours => 'Jam (min 0.5)';

  @override
  String get msgCompensatoryConvertMinHalfHour => 'Minimal konversi 0.5 jam';

  @override
  String get msgCompensatoryUseMinOneHour => 'Cuti pengganti minimal 1 jam';

  @override
  String get msgCompensatoryConvertExceed =>
      'Melebihi jam lembur yang bisa dikonversi';

  @override
  String get msgConfirmDeleteCompensatoryConvert =>
      'Hapus konversi ini? Saldo akan berkurang.';

  @override
  String get msgConfirmDeductOvertimePayAfterConvert =>
      'Hitung ulang upah lembur? Pakai sisa jam setelah konversi. Durasi lembur tidak berubah.';

  @override
  String labelCompensatoryConvertFromDate(Object date) {
    return 'Dari lembur $date';
  }

  @override
  String get labelSpecialLeaveQuota => 'Kuota tahunan';

  @override
  String get hintSpecialLeaveQuotaDays => 'Masukkan hari, mis. 7 atau 7.5';

  @override
  String labelSpecialLeaveYear(Object year) {
    return '$year';
  }

  @override
  String get labelSpecialLeaveUsed => 'Terpakai';

  @override
  String get labelSpecialLeaveRemaining => 'Sisa';

  @override
  String labelSpecialLeaveRemainingShort(Object days) {
    return 'Sisa $days hari';
  }

  @override
  String labelSpecialLeaveDaysValue(Object days) {
    return '$days hari';
  }

  @override
  String get labelSpecialLeaveRecords => 'Catatan penggunaan';

  @override
  String get emptySpecialLeaveRecords => 'Belum ada catatan cuti tahunan';

  @override
  String get msgSpecialLeaveMinHalfDay =>
      'Cuti tahunan minimal 0.5 hari (4 jam)';

  @override
  String get actionEdit => 'Sunting';

  @override
  String get actionDelete => 'Hapus';

  @override
  String get msgNoDataToday => 'Tidak ada data untuk hari ini.';

  @override
  String get symbolColon => ':';

  @override
  String hourlyWorkHoursWage(Object hours) {
    return 'Kerja $hours jam, upah:';
  }

  @override
  String hourlyOvertimeHoursFee(Object hours) {
    return 'Lembur $hours jam, upah lembur:';
  }

  @override
  String get msgConfirmSaveDeduction =>
      'Simpan pengaturan pemotongan saat ini?';

  @override
  String dialogDeleteContentDeductionItem(Object name) {
    return 'Hapus potongan \"$name\"? Setelah dihapus, tidak akan muncul lagi di daftar.';
  }

  @override
  String dialogDeleteContentAllowanceItem(Object name) {
    return 'Hapus tunjangan \"$name\"? Setelah dihapus, tidak akan muncul lagi di daftar.';
  }

  @override
  String get msgItemDeleted => 'Berhasil dihapus';

  @override
  String get allowanceTierModeTitle => 'Aturan pembayaran';

  @override
  String get allowanceTierModeSingle => 'Satu syarat';

  @override
  String get allowanceTierModeLadder =>
      'Beberapa tingkatan — ambil yang tertinggi';

  @override
  String get allowanceTierModeHint =>
      'Contoh: 2 jam → 50, 3 jam → 100; hari dengan 3 jam hanya dapat 100 (tidak dijumlah).';

  @override
  String get allowanceTierAdd => 'Tambah tingkatan';

  @override
  String get allowanceTierHoursLabel => 'Minimal';

  @override
  String get allowanceTierAmountLabel => 'Jumlah';

  @override
  String get allowanceMsgInputValidTier =>
      'Isi jam dan jumlah untuk setiap tingkatan';

  @override
  String get allowanceMsgDuplicateTierHours =>
      'Jam syarat tiap tingkatan tidak boleh sama';

  @override
  String allowanceTierDetailTitle(Object name) {
    return 'Rincian $name';
  }

  @override
  String get allowanceTierDetailEmpty =>
      'Belum ada hari yang memenuhi syarat di periode ini';

  @override
  String allowanceTierDetailRow(Object hours, Object threshold) {
    return '$hours jam (≥$threshold)';
  }

  @override
  String get allowanceTierDetailTotal => 'Total';

  @override
  String allowanceHourlyDetailSummary(Object rate, Object hours) {
    return 'Tarif $rate × total $hours jam';
  }

  @override
  String allowanceHourlyDetailNotMet(Object hours, Object threshold) {
    return 'Total $hours jam — belum mencapai $threshold jam';
  }

  @override
  String allowanceHourlyDetailDayHours(Object hours) {
    return '$hours jam';
  }

  @override
  String get labelDeductionAmount => 'Jumlah Pengurangan';

  @override
  String get suffixYuan => '';

  @override
  String get dialogTitleAddCustomItem => 'Tambahkan Item Khusus';

  @override
  String get hintEnterItemName => 'Masukkan Nama Barang';

  @override
  String get hintEnterAmount => 'Masukkan Jumlah';

  @override
  String get appBarTitleDeductionItems => 'Item Pengurangan';

  @override
  String labelAmountMoney(Object amount) {
    return 'Jumlah: $amount';
  }

  @override
  String get btnAddCustomItem => 'Tambahkan Item Khusus';

  @override
  String get monthJan => 'Januari';

  @override
  String get monthFeb => 'Februari';

  @override
  String get monthMar => 'Merusak';

  @override
  String get monthApr => 'April';

  @override
  String get monthMay => 'Mungkin';

  @override
  String get monthJun => 'Juni';

  @override
  String get monthJul => 'Juli';

  @override
  String get monthAug => 'Agustus';

  @override
  String get monthSep => 'September';

  @override
  String get monthOct => 'Oktober';

  @override
  String get monthNov => 'November';

  @override
  String get monthDec => 'Desember';

  @override
  String get titleStandardHoursSetting => 'Pengaturan Jam Standar';

  @override
  String get actionSet => 'Atur';

  @override
  String get shortWeekdaySun => 'Matahari';

  @override
  String get shortWeekdayMon => 'Senin';

  @override
  String get shortWeekdayTue => 'Selasa';

  @override
  String get shortWeekdayWed => 'Menikahi';

  @override
  String get shortWeekdayThu => 'Kam';

  @override
  String get shortWeekdayFri => 'Jumat';

  @override
  String get shortWeekdaySat => 'Duduk';

  @override
  String get titleSelectWorkSystem => 'Pengaturan Pekerjaan & Gaji';

  @override
  String get settingsWorkHourMode => 'Sistem kerja';

  @override
  String get settingsSalaryRelated => 'Kerja dan gaji';

  @override
  String get labelWage => 'Gaji';

  @override
  String get labelOvertimeWage => 'Upah Lembur';

  @override
  String get labelTotalIncomeSimple => 'Jumlah';

  @override
  String get menuLanguage => 'Bahasa';

  @override
  String get menuCountry => 'Negara/Wilayah';

  @override
  String get areaTaiwan => 'Taiwan';

  @override
  String get areaJapan => 'Jepang';

  @override
  String get areaKorea => 'Korea Selatan';

  @override
  String get areaHongkong => 'Hong Kong';

  @override
  String get languageEn => 'Bahasa Inggris';

  @override
  String get languageZh => '简体中文';

  @override
  String get languageZhHant => '繁體中文';

  @override
  String get languageJa => '日本語';

  @override
  String get languageKo => '한국어';

  @override
  String get appBarTitleLanguage => 'Pengaturan Bahasa';

  @override
  String get appBarTitleCountry => 'Negara/Wilayah';

  @override
  String get appBarTitleExport => 'Ekspor Data';

  @override
  String get labelExportRange => 'Rentang Ekspor';

  @override
  String get labelStartDate => 'Tanggal Mulai';

  @override
  String get labelEndDate => 'Tanggal Berakhir';

  @override
  String get viewRangePickerTitle => 'Pilih Rentang Tampilan';

  @override
  String get viewRangeResetPayPeriod => 'Kembali ke Periode Gaji';

  @override
  String get viewRangeCustomHint =>
      'Tampilan sementara. Subsidi dan gaji bersih mengikuti periode gaji Anda.';

  @override
  String hintMidCycleMonthlySalary(Object date, Object salary) {
    return 'Dalam periode ini, gaji bulanan baru $salary berlaku sejak $date';
  }

  @override
  String get msgExportSuccess => 'Ekspor Berhasil';

  @override
  String get msgNoDataToExport => 'Tidak ada data untuk diekspor';

  @override
  String get btnSaveToLocal => 'Simpan ke Lokal';

  @override
  String msgFileSaved(Object path) {
    return 'File disimpan ke: $path';
  }

  @override
  String get calendarTotalHours => 'Jumlah Jam';

  @override
  String get calendarOvertimeHours => 'Jam Lembur';

  @override
  String get calendarOvertimeIncome => 'Pendapatan Lembur';

  @override
  String get calendarOvertimeDetail => 'Detail Lembur';

  @override
  String get calendarMonthHours => 'Jam Bulan';

  @override
  String get calendarMonthIncome => 'Pendapatan Bulan';

  @override
  String get calendarPeriodHoursWeekly => 'Jam Minggu Ini';

  @override
  String get calendarPeriodHoursBiweekly => 'Jam Dwi-minggu';

  @override
  String get calendarPeriodHoursSemiMonthly => 'Jam Setengah Bulan';

  @override
  String get calendarPeriodIncomeWeekly => 'Pendapatan Minggu Ini';

  @override
  String get calendarPeriodIncomeBiweekly => 'Pendapatan Dwi-minggu';

  @override
  String get calendarPeriodIncomeSemiMonthly => 'Pendapatan Setengah Bulan';

  @override
  String get labelNetIncomeWeekly => 'Pendapatan Bersih (Mingguan)';

  @override
  String get labelNetIncomeBiweekly => 'Pendapatan Bersih (Dwi-mingguan)';

  @override
  String get labelNetIncomeSemiMonthly => 'Pendapatan Bersih (Setengah Bulan)';

  @override
  String get btnViewDetail => 'Lihat Detil';

  @override
  String get calendarShortRest => 'Off';

  @override
  String get labelLeaveShort => 'Meninggalkan';

  @override
  String get labelPartTime => 'Paruh waktu';

  @override
  String formatHoursMinutes(Object h, Object m) {
    return '$h jam $m mnt';
  }

  @override
  String formatHoursOnly(Object h) {
    return '$h jam';
  }

  @override
  String get formatZeroHours => '0 jam 0 menit';

  @override
  String get btnAddRecordShort => 'Tambahkan Rekam';

  @override
  String get dialogSelectShift => 'Pilih Bergeser';

  @override
  String get labelIncome => 'Penghasilan';

  @override
  String get labelIncomeDetail => 'Detil Pendapatan';

  @override
  String get btnReset => 'Atur Ulang';

  @override
  String get hintClickToSelect => 'Ketuk pilih';

  @override
  String get allowanceSaveSuccess => 'Berhasil disimpan';

  @override
  String allowanceTitleEdit(Object item) {
    return 'Pengaturan $item';
  }

  @override
  String get allowancePayoutTypeAllowance => 'Jenis Pembayaran';

  @override
  String get allowancePayoutTypeDeduction => 'Jenis Pengurangan';

  @override
  String get allowanceMonthly => 'Bulanan';

  @override
  String get allowanceDaily => 'Sehari-hari';

  @override
  String get allowanceHourly => 'Per jam';

  @override
  String get allowancePayoutHintMonthly =>
      'Jumlah tetap bulanan. Bisa syarat hari kehadiran minimum.';

  @override
  String get allowancePayoutHintDaily =>
      'Dibayar per hari. Bisa syarat jam dan jenis hari sesuai wilayah.';

  @override
  String get allowancePayoutHintHourly =>
      'Tarif × jam. Bisa syarat jam minimum.';

  @override
  String get allowancePayoutHintDeductionMonthly =>
      'Potongan bulanan, tetap atau persen.';

  @override
  String get allowancePayoutHintDeductionDaily =>
      'Potongan harian, hari otomatis atau manual.';

  @override
  String get allowanceSuffixMonthly => 'per bulan';

  @override
  String get allowanceSuffixDaily => 'per hari';

  @override
  String get allowanceSuffixHourly => 'per jam';

  @override
  String get allowanceHoursSource => 'Jam yang dihitung';

  @override
  String get allowanceHoursOvertime => 'Jam lembur';

  @override
  String get allowanceHoursLateNight => 'Jam malam';

  @override
  String get allowanceHoursTotal => 'Jam kerja';

  @override
  String get allowanceHoursCustom => 'Kustom';

  @override
  String get allowanceHoursTitle => 'Jam';

  @override
  String get allowanceHintHours => 'Masukkan jam';

  @override
  String get allowanceUnitHour => 'jam';

  @override
  String get allowanceMsgInputValidHours => 'Masukkan jumlah jam yang valid';

  @override
  String get allowanceConditionTitle => 'Syarat pembayaran';

  @override
  String get allowanceConditionNone => 'Tanpa syarat — selalu bayar';

  @override
  String get allowanceConditionEnabled => 'Bayar jika syarat terpenuhi';

  @override
  String get allowanceConditionMonthlyEnabled =>
      'Bayar hanya jika hari hadir cukup';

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
  String get allowanceConditionDailyEnabled =>
      'Bayar hanya pada hari yang memenuhi syarat';

  @override
  String get allowanceConditionHourlyEnabled =>
      'Bayar hanya jika jam mencapai minimum';

  @override
  String get allowanceConditionHoursSource => 'Jam yang dihitung';

  @override
  String get allowanceConditionThreshold => 'Minimal per hari';

  @override
  String get allowanceConditionDailyThreshold => 'Syarat harian';

  @override
  String get allowanceConditionMinDays => 'Hadir minimal';

  @override
  String get allowanceConditionMinDaysHint =>
      'Hari dengan catatan kerja dihitung 1 (cuti tidak). Di bawah minimum, item ini 0 bulan ini.';

  @override
  String get allowanceConditionDayType => 'Jenis hari yang berlaku';

  @override
  String get allowanceConditionDayTypeHint =>
      'Kalau hanya hari kerja, pilih \"Hari Kerja\".';

  @override
  String get allowanceConditionDayTypeAll => 'Semua jenis';

  @override
  String get allowanceMsgInputValidThreshold =>
      'Masukkan ambang jam yang valid';

  @override
  String get allowanceMsgInputValidMinDays => 'Masukkan jumlah hari yang valid';

  @override
  String allowanceAutoDays(Object item) {
    return 'Kalkulasi otomatis $item hari';
  }

  @override
  String get allowanceHintAmount => 'Masukkan jumlah';

  @override
  String allowanceDaysTitle(Object item) {
    return '$item hari';
  }

  @override
  String get allowanceHintDays => 'Masukkan hari';

  @override
  String get allowanceUnitDay => 'hari';

  @override
  String get allowanceCalcMode => 'Cara hitung';

  @override
  String get allowanceCalcFixed => 'Jumlah tetap';

  @override
  String get allowanceCalcPercent => 'Persentase';

  @override
  String get allowancePercentLabel => 'Persentase potongan';

  @override
  String get allowanceHintPercent => 'Masukkan persentase';

  @override
  String get allowanceSuffixPercent => '%';

  @override
  String get allowancePercentBase => 'Dasar hitung';

  @override
  String get allowanceBaseBasicSalary => 'Gaji pokok';

  @override
  String get allowanceBasePayable => 'Pendapatan bruto';

  @override
  String get allowanceBaseCustom => 'Kustom';

  @override
  String get allowanceMsgInputValidPercent => 'Masukkan persentase yang valid';

  @override
  String get shiftManagementTitle => 'Manajemen Pergeseran';

  @override
  String get shiftAddTitle => 'Tambahkan Pergeseran';

  @override
  String get shiftAddHint => 'misalnya Pagi A / Siang B';

  @override
  String get shiftMaxShifts => 'Maksimum 6 shift diperbolehkan';

  @override
  String get shiftNameEmpty => 'Nama shift tidak boleh kosong';

  @override
  String get shiftNameExists => 'Pergeseran sudah ada';

  @override
  String get shiftDefaultTimeTitle => 'Jam masuk/pulang default';

  @override
  String get shiftDefaultTimeHint =>
      'Otomatis terisi saat pilih shift dan hitung jam kerja; opsional';

  @override
  String get shiftClearDefaultTime => 'Hapus waktu';

  @override
  String get shiftSetDefaultTime => 'Ketuk untuk atur jam masuk/pulang';

  @override
  String get overtimeTypeShort => 'Lembur';

  @override
  String get attendanceTitle => 'Pengaturan Jam Masuk';

  @override
  String get attendanceAutoCalc => 'Hitung jam secara otomatis saat jam habis';

  @override
  String get attendanceRest4to8 => 'Waktu istirahat (4–8 jam)';

  @override
  String get attendanceRestOver8 => 'Waktu istirahat (lebih dari 8 jam)';

  @override
  String get attendanceRestNoDeduct => 'Tidak ada pengurangan';

  @override
  String get attendanceRestDeduct30 => 'Kurangi 30 menit';

  @override
  String get attendanceRestDeduct1h => 'Kurangi 1 jam';

  @override
  String get breakDeductionTitle => 'Aturan Istirahat';

  @override
  String get breakDeductionCustomRules => 'Aturan istirahat khusus';

  @override
  String get breakDeductionWorkFull => 'Setelah bekerja';

  @override
  String get breakDeductionDeduct => 'Mengurangi';

  @override
  String get breakDeductionAddRule => 'Tambahkan aturan';

  @override
  String get breakDeductionHint =>
      'Ketika total waktu kerja dari jam masuk/keluar mencapai setiap ambang batas, pengurangan pencocokan berlaku (aturan pencocokan tertinggi). Sesuaikan agar sesuai dengan kebijakan perusahaan Anda.';

  @override
  String get breakDeductionEditRule => 'Edit aturan istirahat';

  @override
  String get breakDeductionInvalidRule =>
      'Masukkan jam yang valid (>0) dan menit (≥0).';

  @override
  String get workScheduleTitle => 'Jam masuk/pulang & pengingat';

  @override
  String get workScheduleFixedTimesSection => 'Jam masuk & pulang';

  @override
  String get workScheduleFixedTimesHint =>
      'Atur jam masuk dan pulang biasa Anda. Digunakan untuk pengingat absen dan perhitungan jam kerja.';

  @override
  String get workScheduleReminderSection => 'Pengingat absen';

  @override
  String get workScheduleReminderHint =>
      'Diberi tahu saat waktunya absen. Terpisah dari «pengingat per shift»; keduanya bisa aktif bersamaan.';

  @override
  String get workScheduleNotSet => 'Belum diatur';

  @override
  String get workScheduleOvertimeSection => 'Perhitungan lembur';

  @override
  String get workScheduleSummaryReminderOn => 'Pengingat aktif';

  @override
  String get workScheduleSummaryReminderOff => 'Pengingat nonaktif';

  @override
  String get workScheduleOvertimeByEndTime => 'Hitung lembur dari jam pulang';

  @override
  String get workScheduleOvertimeByEndTimeHint =>
      'Saat aktif, waktu pulang aktual yang melewati jam pulang di atas otomatis dihitung sebagai lembur.';

  @override
  String get attendanceWorkScheduleEntry => 'Jam tetap & pengingat';

  @override
  String get workScheduleNormalEndTime => 'Jam pulang normal';

  @override
  String get workScheduleNormalEndTimeHint =>
      'Mulai lembur setelah waktu ini, mis. 17:00';

  @override
  String get workScheduleClockInOptional =>
      'Opsional, untuk pengisian awal catatan';

  @override
  String get workScheduleDailyTimesHint =>
      'Isi waktu masuk/pulang aktual di dialog catatan atau saat absen, bukan di halaman ini.';

  @override
  String get workScheduleSummaryOff => 'Dari total jam';

  @override
  String workScheduleSummaryOn(String time) {
    return 'Lembur setelah $time';
  }

  @override
  String get attendanceClockInReminder => 'Pengingat Jam Masuk';

  @override
  String get attendanceClockOutReminder => 'Pengingat jam habis';

  @override
  String get attendanceFixedReminderSection => 'Pengingat jam tetap';

  @override
  String get attendanceFixedReminderHint =>
      'Untuk jam masuk/pulang tetap setiap hari. Terpisah dari «pengingat per shift»; keduanya bisa aktif.';

  @override
  String get attendanceShiftReminderSection => 'Pengingat absen per shift';

  @override
  String get attendanceShiftReminderHint =>
      'Untuk shift bergilir. Setiap shift bisa punya hari dan jam absen sendiri.';

  @override
  String get attendanceHoursCalcSection => 'Perhitungan jam kerja';

  @override
  String get attendanceShortcutSection => 'Pintasan layar utama';

  @override
  String get attendanceShortcutHint =>
      'Tambahkan pintasan layar utama untuk absen masuk atau keluar dengan satu ketukan. Nama diperbarui otomatis sesuai status hari ini.';

  @override
  String get attendanceShortcutIosHint =>
      'iPhone mendukung dua cara: tekan lama ikon aplikasi, atau temukan “Absen masuk/keluar” milik app ini di Pintasan lalu tambahkan ke Layar Utama.';

  @override
  String get attendanceShortcutIosSectionHint =>
      'iPhone menyediakan dua cara — pilih salah satu atau keduanya.';

  @override
  String get attendanceShortcutIosSectionHintLongPressOnly =>
      'Versi iOS ini hanya mendukung absen dengan menekan lama ikon aplikasi.';

  @override
  String get attendanceShortcutIosLongPressTitle => 'Tekan lama ikon aplikasi';

  @override
  String get attendanceShortcutIosMethod1Title =>
      'Cara 1: Tekan lama ikon aplikasi';

  @override
  String attendanceShortcutIosMethod1Body(String appName) {
    return 'Setelah diaktifkan, tekan lama $appName di Layar Utama lalu ketuk Absen masuk atau Absen keluar.';
  }

  @override
  String get attendanceShortcutIosMethod2Title =>
      'Cara 2: Pintasan → Tambah ke Layar Utama';

  @override
  String attendanceShortcutIosMethod2Body(String appName) {
    return '“Absen masuk/keluar” milik $appName muncul otomatis di app Pintasan. Tekan lama → Tambahkan ke Layar Utama, lalu ketuk sekali untuk masuk dan ketuk lagi untuk keluar.';
  }

  @override
  String get attendanceShortcutIosEnableQuickAction =>
      'Aktifkan absen tekan lama';

  @override
  String get attendanceShortcutIosCreateHome => 'Buka Pintasan untuk menambah';

  @override
  String get attendanceShortcutIosGuideTitle =>
      'Tambah ke Layar Utama (ketuk untuk absen)';

  @override
  String get attendanceShortcutIosGuideSteps =>
      '1. Buka Pintasan dan temukan “Absen masuk/keluar” di bawah app ini (ikon absen seharusnya tampil)\n2. Tekan lama → Tambahkan ke Layar Utama\n3. Pastikan namanya “Absen masuk/keluar”, lalu ketuk Tambah\n\nJika Layar Utama masih ikon app: simpan ikon absen di bawah ke Foto, lalu saat menambah ketuk ikon dan pilih foto itu';

  @override
  String get attendanceShortcutIosCopyLink => 'Salin tautan absen';

  @override
  String get attendanceShortcutIosOpenShortcuts => 'Buka Pintasan';

  @override
  String get attendanceShortcutIosOpenShortcutsFailed =>
      'Tidak dapat membuka Pintasan. Buka secara manual.';

  @override
  String get attendanceShortcutIosShareIcon => 'Simpan ikon absen';

  @override
  String get attendanceShortcutIosIconShared =>
      'Gunakan menu berbagi untuk menyimpan ke Foto';

  @override
  String get attendanceShortcutIosIconShareFailed =>
      'Gagal membagikan ikon absen';

  @override
  String get attendanceShortcutIosLinkCopied => 'Tautan absen disalin';

  @override
  String get attendanceShortcutIosQuickActionEnabled =>
      'Absen tekan lama diaktifkan. Tekan lama ikon aplikasi di Layar Utama untuk menggunakannya.';

  @override
  String get attendanceShortcutIosQuickActionOn => 'Absen tekan lama: Aktif';

  @override
  String get attendanceShortcutIosQuickActionOff =>
      'Absen tekan lama: Nonaktif';

  @override
  String get attendanceShortcutCreate => 'Tambah pintasan';

  @override
  String get attendanceShortcutUpdateLabel => 'Perbarui nama pintasan';

  @override
  String get attendanceShortcutPinned => 'Pintasan ditambahkan';

  @override
  String get attendanceShortcutNotPinned => 'Pintasan belum ditambahkan';

  @override
  String get attendanceShortcutNotSupported =>
      'Tidak didukung di perangkat ini';

  @override
  String get attendanceShortcutPinRequested =>
      'Konfirmasi di dialog sistem untuk menambahkan';

  @override
  String get attendanceShortcutPinFailed => 'Gagal menambahkan pintasan';

  @override
  String get attendanceShortcutCreated => 'Pintasan ditambahkan';

  @override
  String attendanceShortcutCurrentAction(String action) {
    return 'Menampilkan: $action';
  }

  @override
  String get attendanceShortcutLabelUpdated => 'Nama pintasan diperbarui';

  @override
  String get shortcutLabelClockToggle => 'Absen masuk/keluar';

  @override
  String get shortcutLabelClockIn => 'Absen masuk';

  @override
  String get shortcutLabelClockOut => 'Absen keluar';

  @override
  String get shortcutLongLabelClockIn => 'Ketuk untuk absen masuk';

  @override
  String get shortcutLongLabelClockOut => 'Ketuk untuk absen keluar';

  @override
  String get shortcutLabelDoneToday => 'Selesai hari ini';

  @override
  String get shortcutLongLabelDoneToday => 'Absen hari ini selesai';

  @override
  String get msgShortcutAlreadyDoneToday =>
      'Absen masuk dan keluar hari ini sudah selesai';

  @override
  String get shiftReminderSettingsTitle =>
      'Pengaturan pengingat absen per shift';

  @override
  String get shiftReminderSettingsEntry => 'Atur pengingat absen per shift';

  @override
  String get shiftReminderSettingsHint =>
      'Terpisah dari «pengingat jam tetap». Setiap shift yang diaktifkan menjadwalkan 14 hari pengingat absen pada hari yang dipilih (hari kerja saja). Beberapa shift di hari yang sama masing-masing diingatkan.';

  @override
  String get shiftReminderEnabled => 'Aktifkan pengingat';

  @override
  String get shiftReminderWeekdays => 'Hari kerja';

  @override
  String get shiftReminderSummaryOff => 'Belum diatur';

  @override
  String get shiftReminderSummaryNoWeekdays => 'Pilih hari';

  @override
  String get shiftReminderWeekdaySep => ' ';

  @override
  String get shiftReminderRestHint => 'Shift istirahat tidak perlu diatur';

  @override
  String get attendanceWorkHoursReminder => 'Pengingat Jam Kerja';

  @override
  String get settingsAttendanceClockReminder => 'Pengingat jam masuk/pulang';

  @override
  String get attendanceWorkHoursReminderTime => 'Waktu Pengingat';

  @override
  String get dialogSelectWorkHoursReminderTime =>
      'Pilih Waktu Pengingat Jam Kerja';

  @override
  String get settingsCoinSound => 'Suara pencatatan';

  @override
  String get settingsWeekStart => 'Minggu dimulai pada';

  @override
  String get settingsWeekStartSunday => 'Minggu';

  @override
  String get settingsWeekStartMonday => 'Senin';

  @override
  String get dialogSettingsTitle => 'Pengaturan Tampilan Dialog';

  @override
  String get dialogSettingsHint =>
      'Mengontrol item mana yang muncul dalam dialog tambah jam kerja (mode non-cuti). Tidak mempengaruhi logika perhitungan.';

  @override
  String get dialogSubtitleWorkDayType =>
      'Tampilkan pemilih jenis hari kerja/istirahat/hari libur';

  @override
  String get labelStartEndTime => 'Waktu Mulai/Berakhir';

  @override
  String get dialogSubtitleStartEndTime =>
      'Tampilkan pemilih waktu masuk dan keluar';

  @override
  String get dialogSubtitleJobName => 'Tampilkan pemilih nama pekerjaan';

  @override
  String get dialogSubtitleShift =>
      'Tampilkan pemilih shift (pagi/siang/malam/dll.)';

  @override
  String get dialogSubtitleDurationOvertime =>
      'Tampilkan pemilih durasi lembur (wajib)';

  @override
  String get dialogSubtitleDurationWork =>
      'Tampilkan pemilih durasi kerja (wajib)';

  @override
  String get dialogSubtitleOvertimeWage => 'Tampilkan hasil upah lembur';

  @override
  String get dialogSubtitleRemark => 'Tampilkan masukan komentar';

  @override
  String get dialogSubtitleRequiredHours =>
      'Tetapkan jam kerja (default: 8 jam). Lembur dihitung secara otomatis.';

  @override
  String get labelCompanyName => 'Nama perusahaan';

  @override
  String get hintCompanyName => 'Masukkan nama perusahaan';

  @override
  String get msgSelectLeaveType => 'Silakan pilih jenis cuti';

  @override
  String get msgInputValidLeaveDuration =>
      'Silakan masukkan durasi cuti yang valid';

  @override
  String get msgInputValidOvertimeWage =>
      'Silakan masukkan upah lembur yang valid';

  @override
  String get msgInputWorkDuration => 'Silakan masukkan durasi kerja';

  @override
  String get labelLeaveType => 'Tinggalkan Jenis';

  @override
  String get labelLeaveDuration => 'Tinggalkan Durasi';

  @override
  String get labelLeaveDeductionAmount => 'Jumlah Pengurangan';

  @override
  String get labelCalculationRule => 'Aturan Perhitungan';

  @override
  String get labelFormula => 'Rumus';

  @override
  String get labelResult => 'Hasil';

  @override
  String get labelCustomAmount => 'Jumlah Khusus';

  @override
  String get msgInputValidAmount => 'Silakan masukkan jumlah yang valid';

  @override
  String get labelLeaveDeductionSettings => 'Pengaturan potongan cuti';

  @override
  String labelLeaveTypeDeductionSettings(Object type) {
    return 'Pengaturan Pengurangan $type';
  }

  @override
  String labelLeaveTypeDeductionMode(Object type) {
    return 'Mode Pengurangan $type';
  }

  @override
  String labelLeaveTypeDeductionRecords(Object type) {
    return 'Catatan Pengurangan $type';
  }

  @override
  String get labelFormulaColon => 'Rumus:';

  @override
  String get labelDeductionAmountColon => 'Deduksi:';

  @override
  String get suffixPerHour => '/H';

  @override
  String labelLeaveTypeDeductionAmount(Object type) {
    return 'Pengurangan $type';
  }

  @override
  String formulaLeaveDeduction(Object amount, Object hours, Object total) {
    return '$amount/jam × $hours jam = $total';
  }

  @override
  String formulaLeaveDeductionPercent(
    Object mult,
    Object salary,
    Object hours,
    Object total,
  ) {
    return '$mult% × $salary × $hours jam = $total';
  }

  @override
  String get labelWorkDuration => 'Lama pengerjaan';

  @override
  String get labelRequiredHours => 'Jam Kerja yang Diperlukan';

  @override
  String get hintRequiredHoursSubtitle =>
      '※ Silakan masukkan jam kerja bersih Anda, tidak termasuk waktu istirahat (biasanya 8.0).';

  @override
  String get labelOvertimeFee => 'Biaya Lembur';

  @override
  String get hintInputAmount => 'Masukkan jumlah';

  @override
  String msgAutoCalcFailed(Object error) {
    return 'Penghitungan otomatis gagal: $error';
  }

  @override
  String msgComprehensiveHours(Object hours) {
    return 'Kehadiran penuh $hours';
  }

  @override
  String get suffixHours => 'H';

  @override
  String formatDateMW(Object month, Object weekday) {
    return '$month $weekday';
  }

  @override
  String formatDateMDW(Object month, Object day, Object weekday) {
    return '$month/$day $weekday';
  }

  @override
  String get workSystemFullTitle0 => 'Hanya Lembur | Untuk Gaji Bulanan';

  @override
  String get workSystemFullTitle1 =>
      'Upah per jam atau harian | Untuk paruh waktu & pekerja lepas';

  @override
  String get workSystemFullTitle2 => 'Modus Penuh | Catatan Gaji All-in-One';

  @override
  String get workSystemDescription0Tw =>
      'Lewati catatan harian; hanya mencatat jam lembur. Menghitung tarif 1,34 / 1,67x secara otomatis.';

  @override
  String get workSystemDescription1Tw =>
      'Upah per jam atau harian; catat jam untuk menghitung gaji dan lembur secara otomatis.';

  @override
  String get workSystemDescription2Tw =>
      'Lacak total jam atau jam masuk/keluar. Menghitung secara otomatis upah lembur dan hari libur nasional.';

  @override
  String get workSystemDescription3Tw =>
      'Untuk batas jam bulanan tetap; jumlah pada akhir bulan dan menghitung waktu lembur di luar ambang batas.';

  @override
  String get workSystemDescription0Jp =>
      'Masukkan jam lembur saja; menghitung gaji tanpa jam masuk/keluar harian.';

  @override
  String get workSystemDescription1Jp =>
      'Upah per jam atau harian; catat jam, hitung otomatis gaji larut malam dan lembur.';

  @override
  String get workSystemDescription2Jp =>
      'Catat jam harian; total waktu lembur melebihi 8 jam/hari atau 40 jam/minggu.';

  @override
  String get workSystemDescription3Jp =>
      'Melewatkan lembur setiap hari; pada akhir bulan total jam melebihi batas menurut undang-undang (misalnya 171,4 jam).';

  @override
  String get workSystemDescription0Ko =>
      'Masukkan jam lembur saja; menghitung otomatis 1,5x pembayaran diperpanjang / hari libur.';

  @override
  String get workSystemDescription1Ko =>
      'Upah per jam atau harian; catat jam, hitung otomatis kerja malam dan upah lembur.';

  @override
  String get workSystemDescription2Ko =>
      'Catat jam harian; total waktu lembur melebihi 8 jam/hari dengan biaya tambahan kerja malam.';

  @override
  String get workSystemDescription3Ko =>
      'Melewatkan lembur setiap hari; pada akhir bulan total jam melebihi kuota kontrak bulanan.';

  @override
  String get workSystemDescription0Th =>
      'Catat jam lembur saja; menghitung tarif secara otomatis sesuai undang-undang ketenagakerjaan Thailand.';

  @override
  String get workSystemDescription1Th =>
      'Upah per jam atau harian; catat jam untuk menghitung upah dan lembur.';

  @override
  String get workSystemDescription2Th =>
      'Catat semua jam kerja; dibagi berdasarkan hari biasa/istirahat mingguan/hari libur dan menghitung lembur.';

  @override
  String workSystemDescription0Contract(Object area) {
    return '$area khusus lembur: masukkan jam lembur; membayar dari tarif kontrak Anda.';
  }

  @override
  String workSystemDescription1Contract(Object area) {
    return '$area per jam atau harian: catat jam; upah dan lembur dari tarif kontrak Anda.';
  }

  @override
  String workSystemDescription2Contract(Object area) {
    return '$area komprehensif: jam lacak; lembur berdasarkan jenis hari sesuai kontrak Anda.';
  }

  @override
  String get contractRateSectionTitle => 'Tarif lembur';

  @override
  String contractRateSectionHint(Object area) {
    return 'Tetapkan pengganda per kontrak Anda (0 diperbolehkan). $area tidak memiliki rumus lembur menurut undang-undang.';
  }

  @override
  String get contractRateMultiplierUnit => '×';

  @override
  String get contractRateInputHint => 'misalnya 1.5';

  @override
  String get contractRateWeekday => 'Tarif lembur hari kerja';

  @override
  String get contractRateRestDay => 'Tarif lembur hari istirahat';

  @override
  String get contractRateHoliday => 'Tarif lembur hari libur nasional';

  @override
  String get contractNightPremiumEnable => 'Premi malam';

  @override
  String get contractRateNight => 'Tarif premium';

  @override
  String get contractNightWindowTitle => 'Periode malam';

  @override
  String get contractNightWindowHint =>
      'Jam kerja dalam periode ini mendapatkan premi malam tambahan di luar gaji reguler. Jika waktu mulai lebih lambat dari waktu berakhir, periodenya melewati tengah malam (misalnya 22:00–05:00).';

  @override
  String get contractNightStart => 'Dimulai';

  @override
  String get contractNightEnd => 'Berakhir';

  @override
  String get contractLateNightFieldLabel => 'Jam malam';

  @override
  String get contractDayTypeWeekday => 'Hari kerja';

  @override
  String get contractDayTypeRestDay => 'Hari istirahat';

  @override
  String get contractDayTypeHoliday => 'Hari libur umum';

  @override
  String get contractOvertimeLabelWeekday => 'Lembur hari kerja';

  @override
  String get contractOvertimeLabelRestDay => 'Hari istirahat lembur';

  @override
  String get contractOvertimeLabelHoliday => 'Lembur hari libur nasional';

  @override
  String get contractOvertimeLabelNight => 'Premi malam';

  @override
  String get contractHourlyRuleWeekday =>
      'Hari kerja: pembayaran normal dalam jam yang disyaratkan; kelebihan × tarif per jam × pengganda hari kerja';

  @override
  String get contractHourlyRuleRestDay =>
      'Hari istirahat: semua jam × tarif per jam × pengganda hari istirahat';

  @override
  String get contractHourlyRuleHoliday =>
      'Hari libur umum: semua jam × tarif per jam × pengganda hari libur';

  @override
  String get contractMonthlyRuleWeekday =>
      'Hari kerja: gaji mencakup jam kerja; kelebihan × tarif per jam × pengganda hari kerja';

  @override
  String get contractMonthlyRuleRestDay =>
      'Hari istirahat: semua jam × tarif per jam × pengganda hari istirahat';

  @override
  String get contractMonthlyRuleHoliday =>
      'Hari libur umum: semua jam × tarif per jam × pengganda hari libur';

  @override
  String get contractNightRule =>
      'Premi malam = jam malam × tarif per jam × tarif. Hanya gaji tambahan—bukan upah penuh untuk jam-jam tersebut. Contoh: 0,5 berarti +50% per jam malam.';

  @override
  String get contractRateNightHint => 'misalnya 0,5 (+50%)';

  @override
  String contractHourlyAutoCalcHint(
    Object monthly,
    Object divisor,
    Object hourly,
  ) {
    return '$monthly bulanan $divisor = $hourly per jam';
  }

  @override
  String get workSystemFullTitle3 => 'Lembur Bulanan ｜ Penggajian Bulanan';

  @override
  String get labelMonthlyStandardHours => 'Jam standar bulanan';

  @override
  String get hintMonthlyStandardHours =>
      'Lembur dihitung berdasarkan jam yang melebihi total bulanan ini';

  @override
  String hintMonthlyStandardHoursAuto(int workDays) {
    return 'Default: $workDays hari kerja × 8 jam (tidak termasuk akhir pekan dan hari libur nasional)';
  }

  @override
  String get hintMonthlyStandardHoursGrid =>
      'Ketuk satu bulan untuk menyetel jam standarnya. Bulan tanpa nilai khusus dihitung sebagai hari kerja (tidak termasuk akhir pekan dan hari libur nasional) × 8 jam.';

  @override
  String get onboardingSelectTitle => 'Pilih Jenis Pembayaran Anda';

  @override
  String get onboardingSkipSetup => 'Siapkan nanti';

  @override
  String get onboardingOptionTitle0 => 'Gaji Bulanan (Jam Tetap)';

  @override
  String get onboardingOptionDesc0 =>
      'Memperbaiki hari kerja 8 jam, libur akhir pekan';

  @override
  String get onboardingOptionTitle1 => 'Gaji Bulanan (Shift / Jam Variabel)';

  @override
  String get onboardingOptionDesc1 =>
      'Jadwal fleksibel; jam kerja sehari-hari mungkin melebihi 8';

  @override
  String get onboardingOptionTitle2 => 'Upah per jam atau harian';

  @override
  String get onboardingOptionDesc2 =>
      'Dibayar per jam atau per hari, ingin melacak total penghasilan';

  @override
  String get onboardingOptionTitle3 => 'Setelmen Bulanan (Waktu Fleksibel)';

  @override
  String get onboardingOptionDesc3 =>
      'Lewati lembur setiap hari; total jam melebihi batas bulanan pada akhir bulan';

  @override
  String get onboarding2Title => 'Apa yang ingin Anda rekam?';

  @override
  String get onboarding2OptionTitle0 => 'Catat saja \"Jam Lembur\"';

  @override
  String get onboarding2OptionDesc0 =>
      'Bagus jika Anda tidak masuk/keluar dan hanya ingin menghitung upah lembur dengan cepat.';

  @override
  String get onboarding2OptionTitle1 => 'Rekam \"Jam masuk / Jam keluar\"';

  @override
  String get onboarding2OptionDesc1 =>
      'Menghitung otomatis total jam dan lembur. Sempurna untuk mencocokkan catatan waktu-jam.';

  @override
  String get onboarding2OptionTitle2 => 'Catat \"Jam Total Harian\"';

  @override
  String get onboarding2OptionDesc2 =>
      'Cukup masukkan berapa jam Anda bekerja hari ini. Cocok untuk pekerja shift atau logging cepat.';

  @override
  String get labelFormulaShort => 'Rumus:';

  @override
  String get labelDescriptionShort => 'Ringkasan:';

  @override
  String get msgSaveSuccessShort => 'Disimpan';

  @override
  String get labelFixedAmount => 'Jumlah tetap';

  @override
  String get labelPercentOfHourly => 'Persen setiap jam';

  @override
  String get labelSelectDeductionMode => 'Pilih mode pengurangan';

  @override
  String get hintDeductionFormula => 'Persen × Per Jam = Pengurangan per jam';

  @override
  String get hintDeductionPerHour =>
      'Menunjukkan pengurangan per jam; total = jam × tarif.';

  @override
  String get labelCustomLeaveTypes => 'Jenis cuti khusus';

  @override
  String get btnAddCustomLeaveType => 'Tambah jenis cuti';

  @override
  String get dialogAddCustomLeaveTypeTitle => 'Tambah jenis cuti';

  @override
  String get labelLeaveTypeName => 'Nama jenis cuti';

  @override
  String get labelCustomLeavePaid => 'Cuti berbayar (tanpa potongan)';

  @override
  String get labelPaidLeaveShort => 'Berbayar';

  @override
  String get labelUnpaidLeaveShort => 'Tidak berbayar';

  @override
  String get hintCustomLeaveTypesEmpty =>
      'Tambahkan jenis cuti perusahaan, mis. cuti menikah, duka, menstruasi.';

  @override
  String dialogDeleteCustomLeaveType(String name) {
    return 'Hapus jenis cuti \"$name\"? Catatan lama tetap ada, tetapi jenis ini tidak bisa dipilih lagi.';
  }

  @override
  String get msgCustomLeaveTypeAdded => 'Jenis cuti ditambahkan';

  @override
  String get msgCustomLeaveTypeDeleted => 'Jenis cuti dihapus';

  @override
  String get msgCustomLeaveTypeNameEmpty => 'Masukkan nama jenis cuti';

  @override
  String get msgCustomLeaveTypeDuplicate =>
      'Jenis cuti dengan nama ini sudah ada';

  @override
  String get labelDate => 'Tanggal';

  @override
  String get autoPrefillLastRecordToast =>
      'Catatan kerja terakhir terisi otomatis. Matikan di Pengaturan.';

  @override
  String get btnAutofillLastRecord => 'Salin';

  @override
  String get copyLastRecordSuccessToast => 'Catatan kerja terakhir disalin.';

  @override
  String get copyLastRecordNotFoundToast =>
      'Tidak ada catatan sebelumnya yang ditemukan';

  @override
  String get btnClearPrefill => 'Jernih';

  @override
  String get dialogAutoPrefillLastRecord => 'Isi Otomatis Catatan Sebelumnya';

  @override
  String get dialogSubtitleAutoPrefillLastRecord =>
      'Saat menambahkan catatan pekerjaan, secara otomatis mengisi catatan pekerjaan terbaru dari 14 hari terakhir.';

  @override
  String dialogSubtitleOvertimeByEndTime(String time) {
    return 'Jam pulang $time. Melewati jam ini dihitung lembur';
  }

  @override
  String get labelExportFields => 'Ekspor Bidang';

  @override
  String exportSelectedFieldCount(Object count) {
    return '$count bidang dipilih';
  }

  @override
  String displayMonthlySalary(Object symbol, Object value) {
    return 'Bulanan: $symbol$value';
  }

  @override
  String get hintCustomHours => 'Jam khusus';

  @override
  String get errorRequiredHoursPositive => 'Silakan masukkan angka positif';

  @override
  String get labelNoWorkRecords => 'Tidak ada catatan kerja';

  @override
  String displayOvertimeFee(Object amount) {
    return 'Biaya Lembur: $amount';
  }

  @override
  String displayHourlySalary(Object symbol, Object value) {
    return 'Setiap jam: $symbol$value/jam';
  }

  @override
  String get labelStandardHours => 'Jam Standar';

  @override
  String get labelActualHours => 'Jam Sebenarnya';

  @override
  String get labelMonthlyQuotaExcess => 'Melebihi kuota';

  @override
  String get hintThresholdQuotaExcess =>
      'Jam sebenarnya dikurangi jam standar bulanan.';

  @override
  String get labelThresholdPremiumBreakdown => 'Perincian premium';

  @override
  String get hintThresholdPremiumNote =>
      'Premi hari libur dan malam dihitung terpisah dari kelebihan di atas; jam yang sama tidak dihitung dua kali.';

  @override
  String get labelNoThresholdPremiumData =>
      'Tidak ada rincian premi untuk periode ini';

  @override
  String get labelSalaryBreakdownTitle => 'Rincian pembayaran';

  @override
  String get hintSalaryBreakdown =>
      'Masukkan jumlah yang sesuai dengan slip gaji atau kontrak kerja Anda.';

  @override
  String get hintHourlySalaryUsage =>
      'Digunakan untuk menghitung pembayaran premi. Anda dapat mengedit secara manual.';

  @override
  String get labelColumnItem => 'Barang';

  @override
  String get labelColumnHours => 'Jam';

  @override
  String get labelColumnAmount => 'Jumlah';

  @override
  String get dialogRatingTitle => 'Menikmati EasySalary?';

  @override
  String get dialogRatingMessage => 'Masukan Anda membantu kami berkembang.';

  @override
  String get btnRatingLater => 'Nanti';

  @override
  String get btnRatingRate => '👍 Suka';

  @override
  String get btnRatingFeedback => '💬 Masukan';

  @override
  String get weeklyHolidayAllowanceName => 'Tunjangan Hari Raya Mingguan';

  @override
  String weeklyHolidayAllowanceDetailTitle(Object name, Object jobName) {
    return '$name ($jobName)';
  }

  @override
  String get labelCalculationMethod => 'Metode Perhitungan';

  @override
  String get labelWeeklyBreakdown => 'Perincian Mingguan';

  @override
  String get labelWeekPeriod => 'Pekan';

  @override
  String get labelAttendanceDays => 'Hari Bekerja';

  @override
  String get labelEligibleWeekCount => 'Minggu yang Memenuhi Syarat';

  @override
  String get suffixWeekUnit => 'minggu';

  @override
  String get labelTotalAmount => 'Jumlah';

  @override
  String weeklyHolidayAllowanceFormulaLine(
    Object name,
    Object hours,
    Object days,
    Object hourlyWage,
    Object dailyHours,
    Object weeklyAmount,
  ) {
    return '$name = ($hours jam/minggu, $days hari) × $hourlyWage\n= $dailyHours jam × $hourlyWage = $weeklyAmount';
  }

  @override
  String weeklyHolidayAllowanceAttendanceDays(Object actual, Object required) {
    return '$actual/$required hari';
  }

  @override
  String get weeklyHolidayAllowanceWorkDaysLabel =>
      'Hari kerja kontrak (mingguan)';

  @override
  String get weeklyHolidayAllowanceHoursLabel => 'Jam kontrak (mingguan)';

  @override
  String get suffixWorkDayUnit => 'hari';

  @override
  String get workSystemDescription0Id =>
      'Catat hanya jam lembur; tarif bertingkat sesuai PP 35/2021 Indonesia.';

  @override
  String get workSystemDescription1Id =>
      'Upah per jam atau harian; tarif hari kerja 1,5/2,0 serta hari istirahat/libur 2/3/4 setelah jam kerja wajib.';

  @override
  String get workSystemDescription2Id =>
      'Catat semua jam kerja; tingkat lembur berdasarkan jenis hari dengan jam kerja wajib dari dialog.';

  @override
  String get workSystemDescription0Sg =>
      'Catat hanya lembur; tangga gaji harian hari istirahat MOM Singapura dan OT 1,5×.';

  @override
  String get workSystemDescription1Sg =>
      'Upah per jam atau harian: hari kerja 1,5× di luar jam wajib; istirahat tangga gaji harian; libur resmi = jam kerja + 1 hari gaji tambahan + OT di luar jam wajib.';

  @override
  String get workSystemDescription2Sg =>
      'Catat semua jam; hitung menurut hari kerja/istirahat/libur resmi dan jam wajib.';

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
  String get aiAssistantTitle => 'Asisten AI';

  @override
  String get aiAssistantGreetingOt =>
      'Hai, saya asisten EasySalary.\nCoba: “lembur 2 jam hari ini”, “berapa jam OT bulan ini?”, “cara hitung OT hari libur?”';

  @override
  String get aiAssistantGreetingFull =>
      'Hai, saya asisten EasySalary.\nCoba: “kerja 11 jam hari ini”, “berapa jam OT bulan ini?”, “cara hitung OT hari libur?”';

  @override
  String get aiAssistantGreetingHourly =>
      'Hai, saya asisten EasySalary.\nCoba: “kerja 6 jam hari ini”, “berapa penghasilan bulan ini?”, “cara hitung OT hari libur?”';

  @override
  String get aiModeText => 'Teks';

  @override
  String get aiModeVoice => 'Suara';

  @override
  String get aiInputHintOt => 'Catat OT, cek bulan ini, tanya aturan…';

  @override
  String get aiInputHintFull => 'Catat jam, cek OT, tanya aturan…';

  @override
  String get aiInputHintHourly => 'Catat jam, cek penghasilan, tanya aturan…';

  @override
  String get aiVoiceTapToSpeak => 'Tahan untuk bicara';

  @override
  String get aiVoiceStop => 'Lepas untuk kirim';

  @override
  String get aiVoiceTranscribing => 'Mengenali…';

  @override
  String get aiVoiceSending => 'Mengirim…';

  @override
  String aiRequestFailed(Object error) {
    return 'Permintaan gagal: $error';
  }

  @override
  String get aiEmptyReply =>
      'Tidak bisa membuat balasan. Coba ubah kalimatnya.';

  @override
  String get aiProcessedOk => 'Selesai.';

  @override
  String get aiSpeechUnavailable =>
      'Izin mikrofon diperlukan untuk suara. Aktifkan di pengaturan, atau ketik teks.';

  @override
  String get aiVoiceEmpty =>
      'Tidak terdengar jelas. Coba lagi, atau ketik teks.';

  @override
  String aiInputTooLong(int max) {
    return 'Pesan terlalu panjang (maks $max karakter).';
  }

  @override
  String get aiErrorAppCheck =>
      'App Check gagal. Daftarkan debug token perangkat ini di Firebase Console.';

  @override
  String get aiErrorTimeout =>
      'Permintaan AI kehabisan waktu. Periksa jaringan lalu coba lagi.';

  @override
  String get aiErrorRateLimit =>
      'Terlalu banyak percobaan App Check. Tunggu 5–10 menit lalu coba lagi.';

  @override
  String get aiErrorFirebaseTimeout =>
      'Inisialisasi Firebase kehabisan waktu. Periksa jaringan dan App Check.';

  @override
  String aiErrorDailyLimit(int limit) {
    return 'Batas AI harian tercapai ($limit pesan). Coba lagi besok, atau input manual.';
  }

  @override
  String get aiChatHistory => 'Riwayat chat';

  @override
  String get aiChatNew => 'Chat baru';

  @override
  String get aiChatEmpty =>
      'Belum ada percakapan.\nKetuk Chat baru untuk mulai.';

  @override
  String get aiChatUntitled => 'Chat tanpa judul';

  @override
  String get aiChatDeleteTitle => 'Hapus chat?';

  @override
  String get aiChatDeleteContent =>
      'Percakapan ini akan dihapus dari perangkat ini.';

  @override
  String aiChatMessageCount(int count) {
    return '$count pesan';
  }

  @override
  String get schedulePageTitle => 'Jadwal';

  @override
  String get scheduleManagementTitle => 'Kelola Jadwal';

  @override
  String get workPatternFixed => 'Jadwal tetap';

  @override
  String get workPatternRoster => 'Jadwal shift';

  @override
  String get scheduleShiftTypes => 'Shift';

  @override
  String get scheduleNoRule =>
      'Belum ada jadwal. Ulangi setiap beberapa hari, atau tentukan tiap hari dalam seminggu.';

  @override
  String get scheduleSetCycle => 'Setiap beberapa hari';

  @override
  String get scheduleSetWeekdays => 'Per hari seminggu';

  @override
  String scheduleCycleSummary(int work, int rest) {
    return 'Kerja $work libur $rest';
  }

  @override
  String get scheduleWeekdaySummary => 'Hari tetap tiap minggu';

  @override
  String schedulePlannedHoursValue(String hours) {
    return 'Hari kerja $hours jam';
  }

  @override
  String get scheduleStartDate => 'Tanggal mulai';

  @override
  String get scheduleWorkDays => 'Hari kerja';

  @override
  String get scheduleRestDays => 'Hari libur';

  @override
  String get schedulePlannedHours => 'Jam yang dihitung';

  @override
  String get scheduleRestMark => 'Libur';

  @override
  String get scheduleHolidayMark => 'Nas';

  @override
  String get scheduleHolidayNote =>
      'Hari libur nasional. Shift tetap di hari ini.';

  @override
  String get scheduleSkipHolidays => 'Lewati hari libur nasional';

  @override
  String get scheduleSkipHolidaysHint =>
      'Hari ini libur. Shift berikutnya geser.';

  @override
  String get scheduleHolidaySkipNote =>
      'Hari libur nasional. Hari ini libur, shift berikutnya geser.';

  @override
  String get scheduleEditDay => 'Ubah hari ini';

  @override
  String get scheduleFollowRule => 'Ikuti aturan';

  @override
  String get scheduleMarkRest => 'Hari ini libur';

  @override
  String get scheduleClearDay => 'Hapus hari ini';

  @override
  String get scheduleThisDayEmpty => 'Tidak ada jadwal';

  @override
  String get scheduleThisDayRest => 'Libur';

  @override
  String get scheduleSave => 'Simpan';

  @override
  String get schedulePickWeekday => 'Pilih minimal satu hari';

  @override
  String scheduleCycleDay(int day) {
    return 'Hari ke-$day';
  }

  @override
  String get scheduleEndDate => 'Tanggal selesai';

  @override
  String get scheduleNoEnd => 'Terus berulang';

  @override
  String get scheduleThisMonth => 'Bulan ini';

  @override
  String get scheduleThisWeek => 'Minggu ini';

  @override
  String get scheduleDeleteSegment => 'Hapus jadwal ini';

  @override
  String get scheduleAddShift => 'Tambah shift';

  @override
  String get scheduleRemoveShift => 'Hapus shift ini';

  @override
  String get scheduleSecondShift => 'Shift kedua';
}
