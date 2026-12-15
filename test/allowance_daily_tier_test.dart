import 'package:flutter/material.dart';
import 'package:flutter_note_app/models/allowance_item.dart';
import 'package:flutter_note_app/models/work_record.dart';
import 'package:flutter_note_app/utils/work_day_type_constants.dart';
import 'package:flutter_test/flutter_test.dart';

WorkRecord _record({
  required DateTime date,
  required int overtimeMinutes,
  int? workDayType,
}) {
  return WorkRecord(
    date: date,
    startTime: const TimeOfDay(hour: 9, minute: 0),
    endTime: const TimeOfDay(hour: 18, minute: 0),
    duration: overtimeMinutes,
    overtimeDuration: overtimeMinutes,
    systemType: 0,
    workDayType: workDayType ?? WorkDayTypeConstants.normalDay,
  );
}

void main() {
  group('Allowance daily tier exclusive', () {
    test('3h overtime picks highest matching tier only', () {
      final tiers = [
        const AllowanceDailyTierRule(thresholdHours: 2, amount: 50),
        const AllowanceDailyTierRule(thresholdHours: 3, amount: 100),
      ];
      final day = DateTime(2026, 3, 10);
      final amount = AllowanceItem.sumDailyTierExclusiveAmount(
        [_record(date: day, overtimeMinutes: 180)],
        tiers: tiers,
        conditionSource: AllowanceHoursSource.overtime,
        dayTypeFilter: WorkDayTypeConstants.normalDay,
      );
      expect(amount, 100);
    });

    test('2h overtime picks lower tier only', () {
      final tiers = [
        const AllowanceDailyTierRule(thresholdHours: 2, amount: 50),
        const AllowanceDailyTierRule(thresholdHours: 3, amount: 100),
      ];
      final day = DateTime(2026, 3, 11);
      final amount = AllowanceItem.sumDailyTierExclusiveAmount(
        [_record(date: day, overtimeMinutes: 120)],
        tiers: tiers,
        conditionSource: AllowanceHoursSource.overtime,
      );
      expect(amount, 50);
    });

    test('under threshold pays zero', () {
      final tiers = [
        const AllowanceDailyTierRule(thresholdHours: 2, amount: 50),
      ];
      final amount = AllowanceItem.sumDailyTierExclusiveAmount(
        [_record(date: DateTime(2026, 3, 12), overtimeMinutes: 60)],
        tiers: tiers,
        conditionSource: AllowanceHoursSource.overtime,
      );
      expect(amount, 0);
    });

    test('calculateFinalAmount uses tier rules when enabled', () {
      final item = AllowanceItem(
        itemType: 0,
        name: '加班津貼',
        isMonthly: AllowancePayoutType.daily,
        amount: 100,
        autoDays: 1,
        conditionEnabled: 1,
        conditionSource: AllowanceHoursSource.overtime,
        dayTypeFilter: WorkDayTypeConstants.normalDay,
        tierRulesJson: AllowanceItem.encodeDailyTierRules([
          const AllowanceDailyTierRule(thresholdHours: 2, amount: 50),
          const AllowanceDailyTierRule(thresholdHours: 3, amount: 100),
        ]),
        cycleMonth: '2026-03',
      );
      final total = item.calculateFinalAmount(
        periodRecords: [
          _record(date: DateTime(2026, 3, 10), overtimeMinutes: 180),
          _record(date: DateTime(2026, 3, 11), overtimeMinutes: 120),
        ],
      );
      expect(total, 150); // 100 + 50
    });
  });
}
