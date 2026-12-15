import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_note_app/utils/add_work_dialog_utils.dart';

void main() {
  group('AddWorkDialogUtils.grossMinutesFromClockTimes', () {
    test('同日：09:00–18:00 = 540 分钟', () {
      expect(
        AddWorkDialogUtils.grossMinutesFromClockTimes(
          const TimeOfDay(hour: 9, minute: 0),
          const TimeOfDay(hour: 18, minute: 0),
        ),
        540,
      );
    });

    test('跨日：22:00–02:00 = 240 分钟', () {
      expect(
        AddWorkDialogUtils.grossMinutesFromClockTimes(
          const TimeOfDay(hour: 22, minute: 0),
          const TimeOfDay(hour: 2, minute: 0),
        ),
        240,
      );
    });
  });
}
