import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_note_app/utils/number_format_helper.dart';

void main() {
  group('NumberFormatHelper.formatDisplayHours', () {
    test('strips trailing zeros', () {
      expect(NumberFormatHelper.formatDisplayHours(25.0), '25');
      expect(NumberFormatHelper.formatDisplayHours(25.1), '25.1');
      expect(NumberFormatHelper.formatDisplayHours(25.10), '25.1');
      expect(NumberFormatHelper.formatDisplayHours(7.25), '7.25');
    });

    test('rounds to two decimals before formatting', () {
      expect(NumberFormatHelper.formatDisplayHours(8.256), '8.26');
      expect(NumberFormatHelper.formatDisplayHours(8.254), '8.25');
    });

    test('formatDisplayHoursFromMinutes', () {
      expect(NumberFormatHelper.formatDisplayHoursFromMinutes(150), '2.5');
      expect(NumberFormatHelper.formatDisplayHoursFromMinutes(480), '8');
    });
  });
}
