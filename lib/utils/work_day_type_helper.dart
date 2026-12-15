import 'salary_config.dart';
import '../region/region_factory.dart';

class WorkDayTypeHelper {
  static Future<int> detectWorkDayType(DateTime date) async {
    final salaryConfig = await SalaryConfig.load();
    return RegionFactory.current.detectWorkDayType(date, salaryConfig);
  }
}

