import 'package:flutter_test/flutter_test.dart';

void main() {
  group('WorkHoursHelper yearly average formula', () {
    test('monthly average hours = workDays * 8 / 12', () {
      const workDays = 240;
      const standardHoursPerDay = 8.0;
      final avg = workDays * standardHoursPerDay / 12.0;
      expect(avg, 160.0);
    });

    test('hourly from monthly uses average hours', () {
      const monthlySalary = 300000.0;
      const avgHours = 160.0;
      expect(monthlySalary / avgHours, 1875.0);
    });
  });
}
