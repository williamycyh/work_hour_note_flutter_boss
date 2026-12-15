import 'dart:convert';

import 'package:flutter/services.dart';

/// 各地区法定假日 JSON 资源路径
/// https://holidays-jp.github.io/api/v1/date.json
/// https://holidays-calendar.net/2027/calendar/taiwan_calendar.html
/// HK: https://www.gov.hk/tc/about/abouthk/holiday/ （憲報公布之公眾假期）
abstract class HolidayAssets {
  static const tw = 'assets/json/holidays_tw.json';
  static const jp = 'assets/json/holidays_jp.json';
  static const ko = 'assets/json/holidays_ko.json';
  static const hk = 'assets/json/holidays_hk.json';
  static const th = 'assets/json/holidays_th.json';
  static const id = 'assets/json/holidays_id.json';
  static const sg = 'assets/json/holidays_sg.json';
  static const us = 'assets/json/holidays_us.json';
}

/// 通用法定假日日历：解析 `{ "YYYY-MM-DD": "假日名称" }` 格式 JSON
class HolidayCalendarHelper {
  HolidayCalendarHelper({required this.assetPath});

  final String assetPath;

  Set<String> _holidayDates = {};
  Map<String, String> _holidayNames = {};
  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      final jsonString = await rootBundle.loadString(assetPath);
      final dynamic decoded = jsonDecode(jsonString);

      if (decoded is Map) {
        _holidayNames = decoded.map(
          (key, value) => MapEntry(key.toString(), value.toString()),
        );
        _holidayDates = _holidayNames.keys.toSet();
      } else {
        throw FormatException(
          '$assetPath must be a date→name object, got ${decoded.runtimeType}',
        );
      }

      _isInitialized = true;
    } catch (e) {
      print('Failed to load holidays from $assetPath: $e');
      _holidayDates = {};
      _holidayNames = {};
      _isInitialized = true;
    }
  }

  bool isHoliday(DateTime date) {
    if (!_isInitialized) {
      print('HolidayCalendarHelper not initialized: $assetPath');
      return false;
    }
    return _holidayDates.contains(_formatDate(date));
  }

  bool isHolidayByString(String dateString) {
    if (!_isInitialized) {
      print('HolidayCalendarHelper not initialized: $assetPath');
      return false;
    }
    return _holidayDates.contains(dateString);
  }

  String? getHolidayName(DateTime date) {
    if (!_isInitialized) return null;
    return _holidayNames[_formatDate(date)];
  }

  String? getHolidayNameByString(String dateString) {
    if (!_isInitialized) return null;
    return _holidayNames[dateString];
  }

  bool get isInitialized => _isInitialized;

  Set<String> get holidayDates => Set.unmodifiable(_holidayDates);

  static String _formatDate(DateTime date) {
    final year = date.year.toString();
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }
}
