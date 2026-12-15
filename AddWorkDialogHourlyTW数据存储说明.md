# AddWorkDialogHourlyTW 数据存储说明
数据库存储：
1. date 当天的日期
2. start_time / end_time 开始上班时间 和 结束上班时间
3. duration 工作时长
4.  remark 备注
5. system_type ：WorkSystemConstants里面的类型
6.  overtime_type 这个字段先去掉吧，从数据库去掉
7. jobname: 工作名称
8. work_day_type:  WorkDayTypeConstants里面的类型
9. normal_wage_formula: 普通工资计算公式，可算出工资
10. custom_normal_wage: 工资
11. overtime_wage_formula: 加班工资计算公式，可算出加班费
12. custom_overtime_wage: 加班费
13. created_at： 创建时间
14. updated_at：更新时间
15. is_deleted 是否被删除
16. sync_status 是否应同步到服务器


## 一、用户填写的数据

### 1.1 主要输入字段
- **工作名称** (`_selectedJobName`): 从 `_hourlyWageJobs` 列表中选择
- **工作日类型** (`_workDayType`): 
  - `'weekday'` - 平日
  - `'restDay'` - 休息日
  - `'holidayDay'` - 休假日
  - `'statutoryHoliday'` - 例假日
- **工作时长** (`_workDuration`): 字符串格式，如 `"8.5"` 或 `"3:30"`
- **备注** (`_remark`): 用户输入的备注信息

### 1.2 计算相关数据
- **约定时薪** (`_selectedJobAgreedWage`): 从选中的工作获取
- **加班基准时薪** (`_selectedJobOvertimeBaseWage`): 从选中的工作获取，如果未设置则使用约定时薪
- **自定义正常工资** (`_customNormalWage`): 用户可自定义，用于覆盖计算值（**仅用于显示，不存储到数据库**）
- **自定义加班费** (`_customOvertimeWage`): 用户可自定义，用于覆盖计算值（**仅用于显示，不存储到数据库**）

## 二、数据存储流程

### 2.1 创建 WorkRecord 对象

在 `_showConfirmDialog` 的确认按钮中创建 `WorkRecord`：

```dart
WorkRecord(
  id: widget.record?.id,  // 编辑时使用原ID，新建时自动生成UUID
  date: widget.record?.date ?? widget.initialDate ?? DateTime.now(),
  startTime: const TimeOfDay(hour: 0, minute: 0),  // 固定为 00:00
  endTime: const TimeOfDay(hour: 0, minute: 0),   // 固定为 00:00
  duration: _workDuration,  // 工作时长字符串
  remark: _remark,           // 备注
  systemType: WorkSystemConstants.hourlyWage,  // 值为 1
  overtimeType: _getOvertimeTypeByWorkDayType(_workDayType),  // 等效倍数
)
```

### 2.2 overtimeType 的计算逻辑

`_getOvertimeTypeByWorkDayType` 方法计算等效倍数：

```dart
等效倍数 = 总工资 / (约定时薪 × 工作时长)
```

**注意**：当前实现**没有考虑自定义工资**（`_customNormalWage` 和 `_customOvertimeWage`），只使用计算出的总工资。

如果无法计算（时薪或工作时长为0），则使用默认倍数：
- `weekday`: 1.0
- `restDay`: 1.33
- `holidayDay`: 2.0
- `statutoryHoliday`: 2.0

### 2.3 WorkRecord.toMap() 转换

`WorkRecord` 对象通过 `toMap()` 转换为 Map：

```dart
{
  'id': id,                                    // String
  'date': date.toIso8601String().split('T')[0], // "YYYY-MM-DD"
  'start_time': "00:00",                       // 固定格式
  'end_time': "00:00",                         // 固定格式
  'duration': double.tryParse(duration) ?? 0.0, // REAL (浮点数)
  'remark': remark,                            // String
  'system_type': 1,                            // INTEGER (时薪制)
  'overtime_type': overtimeType,               // REAL (等效倍数)
  'created_at': createdAt,                     // INTEGER (时间戳)
  'updated_at': updatedAt,                     // INTEGER (时间戳)
  'is_deleted': 0,                             // INTEGER
  'sync_status': 0,                            // INTEGER
}
```

## 三、数据库存储

### 3.1 数据库表结构

存储在 SQLite 数据库 `work_hour_note.db` 的 `work_records` 表中：

```sql
CREATE TABLE work_records ( 
  id TEXT PRIMARY KEY, 
  date TEXT NOT NULL,
  start_time TEXT NOT NULL,
  end_time TEXT NOT NULL,
  duration REAL NOT NULL,        -- 工作时长（小时，浮点数）
  remark TEXT NOT NULL,
  system_type INTEGER NOT NULL,  -- 1 = 时薪制
  overtime_type REAL NOT NULL DEFAULT 1.5,  -- 等效倍数
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  is_deleted INTEGER NOT NULL DEFAULT 0,
  sync_status INTEGER NOT NULL DEFAULT 0
)
```

### 3.2 保存流程

1. **用户点击确认** → `_showConfirmDialog` 中的确认按钮
2. **创建 WorkRecord** → 使用填写的数据创建对象
3. **调用 PrefHelper.saveRecord()** → `work_widget.dart` 中调用
4. **DatabaseHelper.insertRecord()** → 插入到 SQLite 数据库
5. **FirebaseHelper.syncUnsyncedRecords()** → 同步到 Firebase（如果已登录）

## 四、数据丢失问题

### 4.1 未存储的数据

以下数据**没有存储到数据库**，只在 UI 层使用：

1. **工作名称** (`_selectedJobName`): 
   - 只存储了 `overtimeType`（等效倍数）
   - 无法从数据库恢复具体是哪个工作
   - 无法恢复约定时薪和加班基准时薪

2. **工作日类型** (`_workDayType`):
   - 只存储了 `overtimeType`（等效倍数）
   - 无法从数据库恢复具体是哪种工作日类型

3. **自定义工资** (`_customNormalWage`, `_customOvertimeWage`):
   - 完全未存储
   - 如果用户自定义了工资，下次打开记录时无法恢复

### 4.2 数据恢复问题

从数据库读取记录时：
- ✅ 可以恢复：日期、工作时长、备注、等效倍数
- ❌ 无法恢复：工作名称、工作日类型、约定时薪、加班基准时薪、自定义工资

## 五、建议改进

### 5.1 扩展 WorkRecord 模型

如果需要完整保存时薪制数据，建议添加字段：

```dart
class WorkRecord {
  // ... 现有字段 ...
  
  // 时薪制专用字段（可选）
  String? jobId;              // 工作ID
  String? jobName;            // 工作名称
  double? agreedHourlyWage;   // 约定时薪
  double? overtimeBaseHourlyWage; // 加班基准时薪
  String? workDayType;        // 工作日类型
  double? customNormalWage;   // 自定义正常工资
  double? customOvertimeWage; // 自定义加班费
}
```

### 5.2 数据库迁移

需要升级数据库版本，添加新字段：

```sql
ALTER TABLE work_records ADD COLUMN job_id TEXT;
ALTER TABLE work_records ADD COLUMN job_name TEXT;
ALTER TABLE work_records ADD COLUMN agreed_hourly_wage REAL;
ALTER TABLE work_records ADD COLUMN overtime_base_hourly_wage REAL;
ALTER TABLE work_records ADD COLUMN work_day_type TEXT;
ALTER TABLE work_records ADD COLUMN custom_normal_wage REAL;
ALTER TABLE work_records ADD COLUMN custom_overtime_wage REAL;
```

### 5.3 修复 overtimeType 计算

如果用户自定义了工资，应该使用自定义值计算等效倍数：

```dart
double _getOvertimeTypeByWorkDayType(String workDayType) {
  if (_selectedJobAgreedWage != null && _selectedJobOvertimeBaseWage != null) {
    final durationHours = _parseDurationToHours(_workDuration);
    if (durationHours > 0) {
      // 使用自定义值（如果有）或计算值
      final totalWage = (_customNormalWage ?? 0.0) + (_customOvertimeWage ?? 0.0);
      if (totalWage > 0) {
        // 如果用户自定义了工资，使用自定义值
        final equivalentMultiplier = totalWage / (_selectedJobAgreedWage! * durationHours);
        return equivalentMultiplier;
      } else {
        // 否则使用计算值
        final result = HourlyWageCalTW.calculateHourlyWageAndOvertime(...);
        final calculatedTotalWage = result['totalWage'] ?? 0.0;
        final equivalentMultiplier = calculatedTotalWage / (_selectedJobAgreedWage! * durationHours);
        return equivalentMultiplier;
      }
    }
  }
  // ... 默认倍数 ...
}
```

## 六、当前存储的数据映射表

| 用户输入/选择 | WorkRecord 字段 | 数据库字段 | 数据类型 | 说明 |
|------------|---------------|-----------|---------|------|
| 工作名称 | ❌ 未存储 | - | - | 只通过 overtimeType 间接体现 |
| 工作日类型 | ❌ 未存储 | - | - | 只通过 overtimeType 间接体现 |
| 工作时长 | `duration` | `duration` | REAL | 存储为浮点数（小时） |
| 备注 | `remark` | `remark` | TEXT | 直接存储 |
| 约定时薪 | ❌ 未存储 | - | - | 从工作列表获取，不存储 |
| 加班基准时薪 | ❌ 未存储 | - | - | 从工作列表获取，不存储 |
| 自定义正常工资 | ❌ 未存储 | - | - | 仅用于显示 |
| 自定义加班费 | ❌ 未存储 | - | - | 仅用于显示 |
| 等效倍数 | `overtimeType` | `overtime_type` | REAL | 通过计算得出 |
| 系统类型 | `systemType` | `system_type` | INTEGER | 固定为 1（时薪制） |
| 日期 | `date` | `date` | TEXT | "YYYY-MM-DD" 格式 |
| 开始时间 | `startTime` | `start_time` | TEXT | 固定为 "00:00" |
| 结束时间 | `endTime` | `end_time` | TEXT | 固定为 "00:00" |
