import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter_note_app/utils/work_system_constants.dart';

class WorkRecord {
  final String id;
  DateTime date;
  TimeOfDay startTime;
  TimeOfDay endTime;

  /// 工作时长（分钟）
  int duration;
  String remark;
  int systemType; // WorkSystemConstants 类型
  String? jobname; // 记工时当时的工作名（展示快照，改名不回写）
  /// 时薪工作 ID（池/周休/统计按此关联；改名后不变）
  String? jobId;
  int? workDayType; // WorkDayTypeConstants 类型
  /// 加班时长（分钟）
  int? overtimeDuration;
  double? monthlySalary; // 月薪
  double? fixedOvertimePay; // 固定残業代（录入快照，JP）
  double? fixedOvertimeHours; // 固定残業時間（录入快照，JP）
  double? hourlyWage; // 约定时薪
  double? overtimeHourlyWage; // 加班基准时薪
  String? normalWageFormula; // 普通工资计算公式
  double? normalWage; // 最终正常工资（自定义或公式计算后的值）
  String? overtimeWageFormula; // 加班工资计算公式
  double? overtimeWage; // 最终加班费（自定义或公式计算后的值）
  String? clockInLocation; // 上班打卡地点
  String? clockOutLocation; // 下班打卡地点
  int? isEmergency; // 是否因天災、事變或突發事件出勤（0:否, 1:是）
  String? shiftText; // 班次文案（早班/中班/晚班/夜班/休息/日班 等，為空表示未選擇）
  int? leaveType; // 1有薪 2事假 3病假 4其他 5特休(TW) 6补休(TW)
  int? leaveDuration; // 请假时长（分钟）
  double? leaveDeductionAmount; // 请假扣减金额（本条记录总金额，正数）
  /// 應上班時數（分鐘），用戶手動設定的當天應出勤時數
  int? requiredHours;
  /// 记录自定义颜色（Color.value），用于日历和列表统一展示
  int? colorValue;
  /// 深夜労働時長（分鐘），僅 JP 使用（22〜5 時段）
  int? lateNightDuration;
  /// 深夜労働費用，僅 JP 使用；與 overtimeWage（含深夜）分開存以便統計拆分
  double? lateNightWage;
  /// 小费（美元等），美国时薪等场景使用
  double? tip;
  final int createdAt;
  int updatedAt;
  int isDeleted;
  int syncStatus;

  WorkRecord({
    String? id,
    required this.date,
    TimeOfDay? startTime,
    TimeOfDay? endTime,
    required this.duration,
    String? remark,
    required this.systemType,
    this.jobname,
    this.jobId,
    this.workDayType,
    this.overtimeDuration,
    this.monthlySalary,
    this.fixedOvertimePay,
    this.fixedOvertimeHours,
    this.hourlyWage,
    this.overtimeHourlyWage,
    this.normalWageFormula,
    this.normalWage,
    this.overtimeWageFormula,
    this.overtimeWage,
    this.clockInLocation,
    this.clockOutLocation,
    this.isEmergency,
    this.shiftText,
    this.leaveType,
    this.leaveDuration,
    this.leaveDeductionAmount,
    this.requiredHours,
    this.colorValue,
    this.lateNightDuration,
    this.lateNightWage,
    this.tip,
    int? createdAt,
    int? updatedAt,
    this.isDeleted = 0,
    this.syncStatus = 0,
  })  : id = id ?? const Uuid().v4(),
        startTime = startTime ?? const TimeOfDay(hour: 0, minute: 0),
        endTime = endTime ?? const TimeOfDay(hour: 0, minute: 0),
        remark = remark ?? '',
        createdAt = createdAt ?? DateTime.now().millisecondsSinceEpoch,
        updatedAt = updatedAt ?? DateTime.now().millisecondsSinceEpoch;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String().split('T')[0],
      'start_time': _formatTimeOfDay(startTime),
      'end_time': _formatTimeOfDay(endTime),
      // 以「分钟」为单位存储
      'duration': duration,
      'remark': remark,
      'system_type': systemType,
      'jobname': jobname,
      'job_id': jobId,
      'work_day_type': workDayType,
      // 以「分钟」为单位存储
      'overtime_duration': overtimeDuration,
      'monthly_salary': monthlySalary,
      'fixed_overtime_pay': fixedOvertimePay,
      'fixed_overtime_hours': fixedOvertimeHours,
      'hourly_wage': hourlyWage,
      'overtime_hourly_wage': overtimeHourlyWage,
      'normal_wage_formula': normalWageFormula,
      'normal_wage': normalWage,
      'overtime_wage_formula': overtimeWageFormula,
      'overtime_wage': overtimeWage,
      'clock_in_location': clockInLocation,
      'clock_out_location': clockOutLocation,
      'is_emergency': isEmergency,
      'shift_text': shiftText,
      'leave_type': leaveType,
      'leave_duration': leaveDuration,
      'leave_deduction_amount': leaveDeductionAmount,
      'required_hours': requiredHours,
      'color_value': colorValue,
      'late_night_duration': lateNightDuration,
      'late_night_wage': lateNightWage,
      'tip': tip,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'is_deleted': isDeleted,
      'sync_status': syncStatus,
    };
  }

  factory WorkRecord.fromMap(Map<String, dynamic> map) {
    return WorkRecord(
      id: map['id'],
      date: DateTime.parse(map['date']),
      startTime: _parseTimeOfDay((map['start_time'] ?? '00:00').toString()),
      endTime: _parseTimeOfDay((map['end_time'] ?? '00:00').toString()),
      // 统一按分钟读取
      duration: (map['duration'] as num).toInt(),
      remark: map['remark'] ?? '',
      systemType: map['system_type'] ?? WorkSystemConstants.monthlySalaryOvertimeOnly,
      jobname: map['jobname'],
      jobId: map['job_id'] as String?,
      workDayType:
          map['work_day_type'] != null ? map['work_day_type'] as int : null,
      overtimeDuration: map['overtime_duration'] != null
          ? (map['overtime_duration'] as num).toInt()
          : null,
      monthlySalary: map['monthly_salary'] != null
          ? (map['monthly_salary'] as num).toDouble()
          : null,
      fixedOvertimePay: map['fixed_overtime_pay'] != null
          ? (map['fixed_overtime_pay'] as num).toDouble()
          : null,
      fixedOvertimeHours: map['fixed_overtime_hours'] != null
          ? (map['fixed_overtime_hours'] as num).toDouble()
          : null,
      hourlyWage: map['hourly_wage'] != null
          ? (map['hourly_wage'] as num).toDouble()
          : null,
      overtimeHourlyWage: map['overtime_hourly_wage'] != null
          ? (map['overtime_hourly_wage'] as num).toDouble()
          : null,
      normalWageFormula: map['normal_wage_formula'],
      normalWage: map['normal_wage'] != null
          ? (map['normal_wage'] as num).toDouble()
          : null,
      overtimeWageFormula: map['overtime_wage_formula'],
      overtimeWage: map['overtime_wage'] != null
          ? (map['overtime_wage'] as num).toDouble()
          : null,
      clockInLocation: map['clock_in_location'],
      clockOutLocation: map['clock_out_location'],
      isEmergency: map['is_emergency'] != null
          ? (map['is_emergency'] as num).toInt()
          : null,
      shiftText: map['shift_text'],
      leaveType: map['leave_type'] != null
          ? (map['leave_type'] as num).toInt()
          : null,
      leaveDuration: map['leave_duration'] != null
          ? (map['leave_duration'] as num).toInt()
          : null,
      leaveDeductionAmount: map['leave_deduction_amount'] != null
          ? (map['leave_deduction_amount'] as num).toDouble()
          : null,
      requiredHours: map['required_hours'] != null
          ? (map['required_hours'] as num).toInt()
          : null,
      colorValue: map['color_value'] != null
          ? (map['color_value'] as num).toInt()
          : null,
      lateNightDuration: map['late_night_duration'] != null
          ? (map['late_night_duration'] as num).toInt()
          : null,
      lateNightWage: map['late_night_wage'] != null
          ? (map['late_night_wage'] as num).toDouble()
          : null,
      tip: map['tip'] != null ? (map['tip'] as num).toDouble() : null,
      createdAt: map['created_at'],
      updatedAt: map['updated_at'],
      isDeleted: map['is_deleted'] ?? 0,
      syncStatus: map['sync_status'] ?? 0,
    );
  }

  /// 本条记工收入（不含请假扣款）：时薪 = 正常 + 加班 + 小费；
  /// 记加班 / 综合工时 = 加班 + 小费。
  double get recordedWorkIncome {
    final tipAmount = tip ?? 0.0;
    switch (systemType) {
      case WorkSystemConstants.hourlyWage:
        return (normalWage ?? 0.0) + (overtimeWage ?? 0.0) + tipAmount;
      case WorkSystemConstants.monthlySalaryOvertimeOnly:
      case WorkSystemConstants.fullTimeRecord:
        return (overtimeWage ?? 0.0) + tipAmount;
      default:
        return tipAmount;
    }
  }

  static String _formatTimeOfDay(TimeOfDay tod) {
    final hour = tod.hour.toString().padLeft(2, '0');
    final minute = tod.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  static TimeOfDay _parseTimeOfDay(String s) {
    final parts = s.split(':');
    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }
}
