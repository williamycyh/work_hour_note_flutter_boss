import 'package:flutter/material.dart';
import 'package:flutter_note_app/models/work_record.dart';
import 'package:flutter_note_app/region/contract/contract_overtime_calculator.dart';
import 'package:flutter_note_app/region/contract/contract_overtime_rates.dart';
import 'package:flutter_note_app/region/contract/contract_overtime_region_module.dart';
import 'package:flutter_note_app/region/contract/contract_region_profile.dart';
import 'package:flutter_note_app/utils/add_work_dialog_utils.dart';
import 'package:flutter_note_app/utils/country_provider.dart';
import 'package:flutter_note_app/utils/work_day_type_constants.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ContractOvertimeRegionModule module;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    module = ContractOvertimeRegionModule(
      ContractRegionProfile.forCountry(AppCountry.hongkong),
    );
  });

  group('ContractOvertimeCalculator', () {
    const rates = ContractOvertimeRates(
      prefsPrefix: 'hk',
      weekdayRate: 1.5,
      restDayRate: 2.0,
      holidayRate: 2.5,
      nightRate: 0.5,
    );

    test('默认费率为 0（含深夜）', () {
      const defaults = ContractOvertimeRates(prefsPrefix: 'hk');
      expect(defaults.weekdayRate, 0);
      expect(defaults.restDayRate, 0);
      expect(defaults.holidayRate, 0);
      expect(defaults.nightRate, 0);
      expect(defaults.nightStartMinutes, 22 * 60);
      expect(defaults.nightEndMinutes, 5 * 60);
    });

    test('平日时薪 10h：8h 正常 + 2h×1.5', () {
      final r = ContractOvertimeCalculator.calculateHourly(
        workDayType: WorkDayTypeConstants.normalDay,
        totalHours: 10,
        agreedHourlyWage: 100,
        rates: rates,
        formatMoney: (v) => v.toStringAsFixed(0),
      );
      expect(r['normalWage'], 800.0);
      expect(r['overtimeWage'], 300.0);
      expect(r['lateNightWage'], 0.0);
      expect(r['totalWage'], 1100.0);
    });

    test('平日加班 + 深夜加给：overtimeWage 含深夜（对齐 JP/KO）', () {
      final r = ContractOvertimeCalculator.calculateHourly(
        workDayType: WorkDayTypeConstants.normalDay,
        totalHours: 10,
        agreedHourlyWage: 100,
        rates: rates,
        lateNightHours: 3,
        formatMoney: (v) => v.toStringAsFixed(0),
      );
      expect(r['normalWage'], 800.0);
      expect(r['lateNightWage'], 150.0);
      expect(r['overtimeWage'], 450.0); // 300 + 150
      expect(r['totalWage'], 1250.0);
    });

    test('深夜费率为 0 时不计深夜加给', () {
      const zeroNight = ContractOvertimeRates(
        prefsPrefix: 'hk',
        weekdayRate: 1.5,
        nightRate: 0,
      );
      final r = ContractOvertimeCalculator.calculateHourly(
        workDayType: WorkDayTypeConstants.normalDay,
        totalHours: 10,
        agreedHourlyWage: 100,
        rates: zeroNight,
        lateNightHours: 3,
        formatMoney: (v) => v.toStringAsFixed(0),
      );
      expect(r['lateNightWage'], 0.0);
      expect(r['overtimeWage'], 300.0);
      expect(r['totalWage'], 1100.0);
    });

    test('休息日 6h：全部 ×2.0', () {
      final r = ContractOvertimeCalculator.calculateHourly(
        workDayType: WorkDayTypeConstants.scheduledOff,
        totalHours: 6,
        agreedHourlyWage: 100,
        rates: rates,
        formatMoney: (v) => v.toStringAsFixed(0),
      );
      expect(r['normalWage'], 0.0);
      expect(r['overtimeWage'], 1200.0);
    });

    test('法定假日月薪 8h：8×100×2.5', () {
      final r = ContractOvertimeCalculator.calculateMonthly(
        workDayType: WorkDayTypeConstants.publicHoliday,
        totalHours: 8,
        hourlySalary: 100,
        rates: rates,
        formatMoney: (v) => v.toStringAsFixed(0),
      );
      expect(r['overtimeWage'], 2000.0);
    });

    test('费率为 0 时不计加班费', () {
      final zeroRates = ContractOvertimeRates(
        prefsPrefix: 'hk',
        weekdayRate: 0,
      );
      final r = ContractOvertimeCalculator.calculateHourly(
        workDayType: WorkDayTypeConstants.normalDay,
        totalHours: 10,
        agreedHourlyWage: 100,
        rates: zeroRates,
        formatMoney: (v) => v.toStringAsFixed(0),
      );
      expect(r['normalWage'], 800.0);
      expect(r['overtimeWage'], 0.0);
    });
  });

  group('深夜时段重叠', () {
    test('默认 22:00–05:00：20:00–24:00 含 2h 深夜', () {
      final minutes = AddWorkDialogUtils.calcLateNightMinutesFromTime(
        const TimeOfDay(hour: 20, minute: 0),
        const TimeOfDay(hour: 0, minute: 0),
        nightStartMinutes: 22 * 60,
        nightEndMinutes: 5 * 60,
      );
      expect(minutes, 2 * 60);
    });

    test('可配置窗口 23:00–06:00', () {
      final minutes = AddWorkDialogUtils.calcLateNightMinutesFromTime(
        const TimeOfDay(hour: 22, minute: 0),
        const TimeOfDay(hour: 1, minute: 0),
        nightStartMinutes: 23 * 60,
        nightEndMinutes: 6 * 60,
      );
      expect(minutes, 2 * 60); // 23:00–01:00
    });
  });

  group('ContractOvertimeRegionModule HK', () {
    test('扣项含强积金及常见可选项；津贴含常见种子项', () {
      expect(module.defaultDeductionItems.length, 7);
      expect(module.defaultDeductionItems.first['name'], '強積金（僱員供款）');
      expect(module.defaultDeductionItems.first['selected'], isTrue);
      expect(module.defaultAllowanceItems.length, 8);
      expect(module.defaultAllowanceItems.first['name'], '交通津貼');
      expect(module.defaultAllowanceItems.first['selected'], isTrue);
    });

    test('默认未启用夜更；开启后可配置费率与时段', () {
      expect(module.supportsLateNightOvertime, isFalse);
      expect(module.isLateNightOvertimeEnabled(), isFalse);
      expect(module.lateNightWindowMinutes.startMinutes, 22 * 60);
      expect(module.lateNightWindowMinutes.endMinutes, 5 * 60);

      final enabled = ContractOvertimeRates(
        prefsPrefix: 'hk',
        nightPremiumEnabled: true,
        nightRate: 0.5,
      );
      expect(enabled.nightPremiumEnabled, isTrue);
      expect(enabled.nightRate, 0.5);
    });

    test('仅支持前三种工时制度', () {
      expect(module.supportedWorkSystemTypes.length, 3);
    });

    test('三种工作日类型定义', () {
      expect(module.workDayTypeDefs.length, 3);
    });

    test('无假日 JSON 初始化前不判定假日；初始化后可读官方公众假期', () async {
      expect(module.isHoliday(DateTime(2026, 1, 1)), isFalse);
      await module.initialize();
      expect(module.isHoliday(DateTime(2026, 1, 1)), isTrue);
      expect(module.isHoliday(DateTime(2026, 2, 17)), isTrue); // 農曆年初一
      expect(module.isHoliday(DateTime(2026, 2, 20)), isFalse);
    });

    test('calculateMonthlyThresholdOvertime 返回 0', () {
      final r = module.calculateMonthlyThresholdOvertime(
        year: 2026,
        month: 1,
        overtimeHours: 10,
        hourlySalary: 100,
        monthRecords: const <WorkRecord>[],
      );
      expect(r['overtimeWage'], 0.0);
    });
  });
}
