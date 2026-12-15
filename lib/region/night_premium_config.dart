/// 可选深夜 / 夜班加给（合约制、泰国等）：非法定强制，用户开关后生效。
///
/// 计算为 **额外加给**：`时薪 × 深夜小时 × 倍率`（倍率如 0.5 = +50%），
/// 不会替代日类型加班倍率。
class NightPremiumConfig {
  static const int defaultStartMinutes = 22 * 60;
  static const int defaultEndMinutes = 5 * 60;

  final bool enabled;
  final double rate;
  final int startMinutes;
  final int endMinutes;

  const NightPremiumConfig({
    this.enabled = false,
    this.rate = 0.5,
    this.startMinutes = defaultStartMinutes,
    this.endMinutes = defaultEndMinutes,
  });

  static const disabled = NightPremiumConfig();

  NightPremiumConfig copyWith({
    bool? enabled,
    double? rate,
    int? startMinutes,
    int? endMinutes,
  }) =>
      NightPremiumConfig(
        enabled: enabled ?? this.enabled,
        rate: rate ?? this.rate,
        startMinutes: startMinutes ?? this.startMinutes,
        endMinutes: endMinutes ?? this.endMinutes,
      );

  Map<String, dynamic> toMap() => {
        'nightPremiumEnabled': enabled,
        'nightRate': rate,
        'nightStartMinutes': startMinutes,
        'nightEndMinutes': endMinutes,
      };

  static NightPremiumConfig fromMap(
    Map<String, dynamic>? map, {
    NightPremiumConfig fallback = disabled,
  }) {
    if (map == null || map.isEmpty) return fallback;
    final rate = (map['nightRate'] as num?)?.toDouble() ?? fallback.rate;
    return NightPremiumConfig(
      enabled: map['nightPremiumEnabled'] as bool? ??
          (map.containsKey('nightRate') ? rate > 0 : fallback.enabled),
      rate: rate,
      startMinutes: (map['nightStartMinutes'] as num?)?.toInt() ??
          fallback.startMinutes,
      endMinutes:
          (map['nightEndMinutes'] as num?)?.toInt() ?? fallback.endMinutes,
    );
  }

  static bool mapHasFields(Map<String, dynamic> map) =>
      map.containsKey('nightRate') ||
      map.containsKey('nightPremiumEnabled') ||
      map.containsKey('nightStartMinutes') ||
      map.containsKey('nightEndMinutes');

  double pay({
    required double hourlyBase,
    required double lateNightHours,
  }) {
    if (!enabled || lateNightHours <= 0 || rate <= 0 || hourlyBase <= 0) {
      return 0.0;
    }
    return hourlyBase * lateNightHours * rate;
  }

  static String formatClockMinutes(int minutes) {
    final m = minutes.clamp(0, 24 * 60 - 1);
    final h = m ~/ 60;
    final min = m % 60;
    return '${h.toString().padLeft(2, '0')}:${min.toString().padLeft(2, '0')}';
  }

  /// 将加给并入工资结果：`overtimeWage` 含深夜，`lateNightWage` 为拆分。
  ///
  /// [fractionDigits]：金额取整位数（IDR 等为 0；TH/合约默认 2）。
  static Map<String, dynamic> mergeIntoWageResult({
    required Map<String, dynamic> base,
    required double hourlyBase,
    required double lateNightHours,
    required NightPremiumConfig config,
    required String Function(double) formatMoney,
    required String Function(double hours) formatHours,
    String Function(double rate)? formatRate,
    int fractionDigits = 2,
  }) {
    final digits = fractionDigits < 0 ? 0 : fractionDigits;
    double roundMoney(double v) => double.parse(v.toStringAsFixed(digits));

    final nightPay = config.pay(
      hourlyBase: hourlyBase,
      lateNightHours: lateNightHours,
    );
    final rateTok = formatRate?.call(config.rate) ??
        config.rate.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');

    var otFormula = (base['overtimeWageFormula'] as String?) ?? '';
    if (nightPay > 0) {
      final nightPart =
          '+ ${formatMoney(hourlyBase)} × ${formatHours(lateNightHours)} × $rateTok';
      otFormula =
          otFormula.isEmpty ? nightPart.substring(2) : '$otFormula $nightPart';
    }

    final normal = ((base['normalWage'] as num?)?.toDouble() ?? 0.0);
    final otOnly = ((base['overtimeWage'] as num?)?.toDouble() ?? 0.0);
    final roundedNormal = roundMoney(normal);
    final roundedNight = roundMoney(nightPay);
    final roundedOvertime = roundMoney(otOnly + nightPay);

    return {
      ...base,
      'normalWage': roundedNormal,
      'overtimeWage': roundedOvertime,
      'lateNightWage': roundedNight,
      'totalWage': roundMoney(roundedNormal + roundedOvertime),
      'overtimeWageFormula': otFormula,
    };
  }
}
