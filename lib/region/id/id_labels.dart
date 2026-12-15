import '../../utils/work_day_type_constants.dart';
import 'id_overtime_rates.dart';

/// 印尼区固定文案（面向普通人；尽量少用 N / 法律术语）。
class IdLabels {
  IdLabels._();

  static int normalizeWorkDayType(int workDayType) =>
      workDayType == WorkDayTypeConstants.mandatoryOff
          ? WorkDayTypeConstants.scheduledOff
          : workDayType;

  static const dayTypeNormal = 'Hari Kerja';
  static const dayTypeRest = 'Libur Mingguan';
  static const dayTypeHoliday = 'Hari Libur Resmi';

  static const dayTypeHelpNormal = 'Hari kerja biasa';
  static const dayTypeHelpRest =
      'Hari libur mingguan yang disepakati (mis. Sabtu/Minggu)';
  static const dayTypeHelpHoliday = 'Hari libur resmi nasional';

  static const overtimeLabelNormal = 'Lembur Hari Kerja';
  static const overtimeLabelRest = 'Lembur Hari Istirahat';
  static const overtimeLabelHoliday = 'Lembur Hari Libur Resmi';

  static const rateSectionTitle = 'Cara hitung lembur';
  static const rateSectionHint =
      'Angka di bawah sudah sesuai aturan Indonesia (PP 35/2021). '
      'Umumnya tidak perlu diubah. Ketuk jika perusahaanmu beda.';

  static const rateWeekdayTitle = 'Kalau hari kerja biasa';
  static const rateWeekdaySubtitle =
      'Contoh memakai 8 jam = jam kerja wajib. Angka ini bisa berbeda sesuai jadwalmu, diisi saat catat jam.';
  static const rateWeekdayHint =
      'Hanya jam di luar jam kerja wajib yang dihitung lembur.';
  static const rateWeekdayFirst = 'Jam lembur pertama (setelah 8 jam)';
  static const rateWeekdayAfter = 'Jam lembur berikutnya';

  static const rateRestTitle = 'Hari istirahat mingguan';
  static const rateRestSubtitle =
      'Semua jam di hari itu dihitung. '
      'Contoh 8 jam wajib: 8 jam pertama, jam ke-9, jam ke-10+ '
      '(jam wajib diisi saat catat). Default 2× · 3× · 4×.';

  static const rateHolidayTitle = 'Hari libur resmi';
  static const rateHolidaySubtitle =
      'Cara hitungnya sama dengan hari istirahat. '
      'Tarif di bawah bisa diubah terpisah.';

  /// 三档
  static const rateWithinN = '8 jam pertama';
  static const rateHourNPlus1 = 'Jam ke-9';
  static const rateAfterNPlus1 = 'Jam ke-10 ke atas';

  static const rateMultiplierUnit = 'kali';

  static const nightPremiumSectionTitle = 'Tambahan malam (opsional)';
  static const nightPremiumEnable = 'Pakai tambahan malam';
  static const nightRateLabel = 'Besaran tambahan';
  static const nightRateHint = 'contoh 0.5 = +50%';
  static const nightWindowTitle = 'Jam malam';
  static const nightWindowHint =
      'Jam kerja yang masuk rentang ini dapat tambahan.';
  static const nightStart = 'Mulai';
  static const nightEnd = 'Selesai';
  static const nightFieldLabel = 'Jam malam';
  static const overtimeLabelNight = 'Tunjangan malam';
  static const nightRuleHint =
      'Tambahan saja: jam malam × upah/jam × besaran. '
      'Tidak mengganti upah lembur di atas.';

  static String _d(double rate) => IdOvertimeRates.formulaToken(rate);

  static String monthlyFormula(
    int workDayType, {
    IdOvertimeRates rates = IdOvertimeRates.legalDefaults,
  }) {
    switch (normalizeWorkDayType(workDayType)) {
      case WorkDayTypeConstants.normalDay:
        return 'Hari kerja: hanya jam di luar jam wajib (contoh 8 jam). '
            'Jam lembur pertama × ${_d(rates.weekdayFirstHour)}, '
            'sisanya × ${_d(rates.weekdayAfterFirst)}';
      case WorkDayTypeConstants.scheduledOff:
        return 'Hari istirahat: semua jam dihitung. '
            '8 jam pertama × ${_d(rates.restWithinN)}, '
            'jam ke-9 × ${_d(rates.restHourNPlus1)}, '
            'jam ke-10+ × ${_d(rates.restAfterNPlus1)} '
            '(8 = jam wajib; bisa berbeda sesuai jadwalmu)';
      case WorkDayTypeConstants.publicHoliday:
        return 'Hari libur resmi: semua jam dihitung. '
            '8 jam pertama × ${_d(rates.holidayWithinN)}, '
            'jam ke-9 × ${_d(rates.holidayHourNPlus1)}, '
            'jam ke-10+ × ${_d(rates.holidayAfterNPlus1)} '
            '(8 = jam wajib; bisa berbeda sesuai jadwalmu)';
      default:
        return '';
    }
  }

  static String hourlyRule(
    int workDayType, {
    IdOvertimeRates rates = IdOvertimeRates.legalDefaults,
  }) =>
      monthlyFormula(workDayType, rates: rates);

  static String hourlySalaryAutoCalcHint({
    required String monthly,
    required String hourly,
  }) =>
      'Upah per jam ≈ $monthly ÷ 173 = $hourly';
}
