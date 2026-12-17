import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:csv/csv.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart';
import 'package:open_filex/open_filex.dart';
import '../../l10n/app_localizations.dart';
import '../../db/database_helper.dart';
import '../../models/work_record.dart';
import '../../utils/toast_helper.dart';
import '../../utils/app_colors.dart';
import '../../db/pref_helper.dart';
import '../../utils/work_day_type_constants.dart';
import '../../utils/work_system_constants.dart';
import '../../utils/salary_config.dart';
import '../../utils/pay_period_config.dart';
import '../../utils/pay_period_helper.dart';
import '../../utils/app_config.dart';
import '../../region/region_factory.dart';
import '../../region/region_module.dart';
import '../../widgets/app_pick_helpers.dart';
import '../../pro/export_pdf_builder.dart';
import '../../pro/paywall_page.dart';
import '../../pro/pro_config.dart';
import '../../pro/pro_entry_button.dart';
import '../../pro/pro_service.dart';
import 'export_history_item.dart';

class ExportPage extends StatefulWidget {
  final int systemType;

  const ExportPage({super.key, required this.systemType});

  @override
  State<ExportPage> createState() => _ExportPageState();
}

class _ExportPageState extends State<ExportPage> {
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now();
  bool _isLoading = false;
  /// `csv` | `pdf`
  String _exportFormat = 'csv';
  final PrefHelper _prefHelper = PrefHelper();

  // 可选字段的固定顺序（实际可选 subset 见 [_availableFieldKeys]）
  static const List<String> _allFieldKeys = [
    'start_time',
    'end_time',
    'duration_hours',
    'overtime_hours',
    'jobname',
    'normal_wage',
    'overtime_wage',
    'tip',
    'late_night_duration',
    'late_night_wage',
    'shift_text',
    'leave_type',
    'leave_duration_hours',
    'leave_deduction_amount',
    'remark',
    'is_emergency',
    'work_day_type',
  ];

  /// 当前地区支持的导出字段（JP 深夜 / TW 紧急出勤等按 RegionModule 开关）
  List<String> get _availableFieldKeys {
    final region = RegionFactory.current;
    return [
      for (final key in _allFieldKeys)
        if (_isFieldAvailableForRegion(key, region)) key,
    ];
  }

  static bool _isFieldAvailableForRegion(String key, RegionModule region) {
    switch (key) {
      case 'is_emergency':
        return region.supportsEmergencyAttendance;
      case 'late_night_duration':
      case 'late_night_wage':
        return region.supportsLateNightOvertime;
      case 'tip':
        return region.supportsTipField;
      default:
        return true;
    }
  }

  Set<String> _defaultSelectedFieldKeys() {
    final defaults = _getDefaultFieldsBySystemType(widget.systemType).toSet();
    final available = _availableFieldKeys.toSet();
    defaults.retainWhere(available.contains);
    if (RegionFactory.current.supportsLateNightOvertime) {
      defaults.addAll(['late_night_duration', 'late_night_wage']);
    }
    if (RegionFactory.current.supportsTipField &&
        widget.systemType == WorkSystemConstants.hourlyWage) {
      defaults.add('tip');
    }
    return defaults;
  }
  // 默认勾选字段（不包含 date，date 始终导出），按制度类型区分
  static List<String> _getDefaultFieldsBySystemType(int systemType) {
    switch (systemType) {
      case WorkSystemConstants.hourlyWage:
        // 时薪制：更关注总工时和收入
        return [
          'start_time',
          'end_time',
          'duration_hours',
          'jobname',
          'normal_wage',
          'overtime_wage',
          'shift_text',
        ];
      case WorkSystemConstants.fullTimeRecord:
        // 工时全纪录：总工时 + 加班 + 请假 + 扣减
        return [
          'start_time',
          'end_time',
          'duration_hours',
          'overtime_hours',
          'jobname',
          'normal_wage',
          'overtime_wage',
          'shift_text',
          'leave_type',
          'leave_duration_hours',
          'leave_deduction_amount',
        ];
      case WorkSystemConstants.monthlyThresholdOvertime:
        return [
          'start_time',
          'end_time',
          'duration_hours',
          'jobname',
          'shift_text',
          'leave_type',
          'leave_duration_hours',
          'leave_deduction_amount',
          'remark',
        ];
      case WorkSystemConstants.monthlySalaryOvertimeOnly:
      default:
        // 月薪制记加班：只关心加班时长和加班费
        return [
          'start_time',
          'end_time',
          'overtime_hours',
          'jobname',
          'overtime_wage',
          'shift_text',
          'leave_type',
          'leave_duration_hours',
          'leave_deduction_amount',
        ];
    }
  }

  late Set<String> _selectedFieldKeys;
  List<ExportHistoryItem> _exportHistory = [];

  @override
  void initState() {
    super.initState();
    _selectedFieldKeys = _defaultSelectedFieldKeys();
    _initDateRangeByCycle();
    _loadSelectedFields();
    _refreshExportHistory();
    ProService.instance.addListener(_onProChanged);
  }

  @override
  void dispose() {
    ProService.instance.removeListener(_onProChanged);
    super.dispose();
  }

  void _onProChanged() {
    if (mounted) setState(() {});
  }

  bool get _showPdfProBadge =>
      ProConfig.iapEnabled && !ProService.instance.hasProAccess;

  /// 使用最近一个结算周期作为默认导出日期范围
  Future<void> _initDateRangeByCycle() async {
    try {
      final config = await SalaryConfig.load();
      final payPeriodConfig = PayPeriodConfig.fromSalaryConfig(config);
      final previousRange =
          PayPeriodHelper.previous(payPeriodConfig, DateTime.now());

      if (!mounted) return;
      setState(() {
        _startDate = previousRange.startDate;
        _endDate = previousRange.endDate;
      });
    } catch (_) {
      // 如果读取配置失败，保持原有默认值（当前整月）
      final now = DateTime.now();
      if (!mounted) return;
      setState(() {
        _startDate = DateTime(now.year, now.month, 1);
        _endDate = DateTime(now.year, now.month + 1, 0);
      });
    }
  }

  Future<void> _loadSelectedFields() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(AppConfig.exportSelectedFields);
    if (!mounted) return;
    setState(() {
      final available = _availableFieldKeys.toSet();
      if (list == null || list.isEmpty) {
        _selectedFieldKeys = _defaultSelectedFieldKeys();
      } else {
        _selectedFieldKeys = list.toSet().intersection(available);
        if (_selectedFieldKeys.isEmpty) {
          _selectedFieldKeys = _defaultSelectedFieldKeys();
        }
      }
    });
  }

  Future<void> _saveSelectedFields() async {
    await AppConfig.saveExportSelectedFields(_selectedFieldKeys.toList());
  }

  Future<void> _refreshExportHistory() async {
    try {
      final docDir = await getApplicationDocumentsDirectory();
      final exportDir = Directory('${docDir.path}/exports');
      if (!await exportDir.exists()) {
        if (!mounted) return;
        setState(() {
          _exportHistory = [];
        });
        return;
      }
      final files = exportDir.listSync().whereType<File>().toList()
        ..sort(
            (a, b) => b.statSync().modified.compareTo(a.statSync().modified));

      final items = files
          .map(
            (f) => ExportHistoryItem(
              fileName: f.uri.pathSegments.isNotEmpty
                  ? f.uri.pathSegments.last
                  : f.path.split(Platform.pathSeparator).last,
              path: f.path,
              createdAt: f.statSync().modified.millisecondsSinceEpoch,
            ),
          )
          .toList();

      if (!mounted) return;
      setState(() {
        _exportHistory = items;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _exportHistory = [];
      });
    }
  }

  Future<void> _deleteExportHistory(ExportHistoryItem item) async {
    try {
      final file = File(item.path);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // ignore file delete error
    }
    await _refreshExportHistory();
  }

  Future<void> _openExportHistoryItem(ExportHistoryItem item) async {
    final file = File(item.path);
    if (!await file.exists()) {
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        ToastHelper.showError(context, l10n.export_error_file_not_exists);
      }
      await _refreshExportHistory();
      return;
    }
    final result = await OpenFilex.open(item.path);
    if (result.type != ResultType.done && mounted) {
      final l10n = AppLocalizations.of(context)!;
      final msg = result.message.isNotEmpty ? result.message : result.type.name;
      ToastHelper.showError(
        context,
        l10n.export_error_cannot_open_file(msg),
      );
    }
  }

  Future<void> _shareExportHistoryItem(ExportHistoryItem item) async {
    final file = File(item.path);
    if (!await file.exists()) {
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        ToastHelper.showError(context, l10n.export_error_file_not_exists);
      }
      await _refreshExportHistory();
      return;
    }
    final result = await Share.shareXFiles(
      [XFile(item.path)],
      text: item.fileName,
    );
    if (result.status != ShareResultStatus.success && mounted) {
      final l10n = AppLocalizations.of(context)!;
      ToastHelper.showError(context, l10n.export_error_share_failed);
    }
  }

  Widget _buildHistoryActions(ExportHistoryItem item) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          onPressed: () => _shareExportHistoryItem(item),
          icon: const Icon(
            Icons.ios_share,
            size: 26,
            color: AppColors.primary,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 2),
          constraints: const BoxConstraints(),
          splashRadius: 26,
        ),
        const SizedBox(width: 6),
        IconButton(
          onPressed: () async {
            final confirmed = await showDialog<bool>(
              context: context,
              builder: (dialogCtx) {
                return AlertDialog(
                  backgroundColor: AppColors.backgroundWhite,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  title: Text(
                    l10n.export_confirm_delete_title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  content: Text(
                    l10n.export_confirm_delete_content(item.fileName),
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(dialogCtx, false),
                      child: Text(
                        l10n.btnCancel,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(dialogCtx, true),
                      child: Text(
                        l10n.export_button_delete,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.buttonDangerText,
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
            if (confirmed == true) {
              await _deleteExportHistory(item);
            }
          },
          icon: const Icon(
            Icons.delete_outline,
            size: 26,
            color: AppColors.buttonDangerText,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 2),
          constraints: const BoxConstraints(),
          splashRadius: 26,
        ),
      ],
    );
  }

  void _showFieldSelectionDialog() {
    final l10n = AppLocalizations.of(context)!;
    final current = Set<String>.from(_selectedFieldKeys);

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Widget buildChip(String key, String label) {
              final selected = current.contains(key);
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                child: FilterChip(
                  selected: selected,
                  label: Text(
                    label,
                    style: TextStyle(
                      fontSize: 13,
                      color: selected
                          ? AppColors.buttonPrimaryText
                          : AppColors.textPrimary,
                    ),
                  ),
                  selectedColor: AppColors.primary,
                  checkmarkColor: AppColors.buttonPrimaryText,
                  backgroundColor: const Color(0xFFF3F4F6),
                  onSelected: (checked) {
                    setDialogState(() {
                      if (checked) {
                        current.add(key);
                      } else {
                        current.remove(key);
                      }
                    });
                  },
                ),
              );
            }

            return AlertDialog(
              backgroundColor: AppColors.backgroundWhite,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              titlePadding: const EdgeInsets.only(
                  left: 20, right: 20, top: 20, bottom: 8),
              contentPadding:
                  const EdgeInsets.only(left: 12, right: 12, bottom: 8),
              actionsPadding:
                  const EdgeInsets.only(left: 12, right: 12, bottom: 8),
              title: Text(
                l10n.export_dialog_select_fields,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text(
                      l10n.export_dialog_section_basic,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      children: [
                        buildChip('start_time', l10n.labelStartTime),
                        buildChip('end_time', l10n.labelEndTime),
                        buildChip('duration_hours',
                            '${l10n.labelDurationWork}(${l10n.suffixHours})'),
                        buildChip('overtime_hours', l10n.labelOvertimeDuration),
                        buildChip('jobname', l10n.labelJobName),
                        buildChip('shift_text', l10n.export_header_shift),
                        buildChip('remark', l10n.labelRemark),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.export_dialog_section_income,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      children: [
                        buildChip(
                            'normal_wage', l10n.export_header_normal_wage),
                        buildChip('overtime_wage', l10n.labelOvertimeWage),
                        if (RegionFactory.current.supportsTipField)
                          buildChip('tip', l10n.labelTip),
                        if (RegionFactory.current.supportsLateNightOvertime) ...[
                          buildChip(
                              'late_night_duration',
                              l10n.export_header_late_night_duration),
                          buildChip('late_night_wage',
                              l10n.export_header_late_night_wage),
                        ],
                        buildChip('leave_deduction_amount',
                            l10n.export_header_leave_deduction),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.export_dialog_section_leave,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      children: [
                        buildChip('leave_type', l10n.sectionLeave),
                        buildChip('leave_duration_hours',
                            l10n.export_header_leave_duration_hours),
                        buildChip(
                            'work_day_type', l10n.export_header_work_day_type),
                        if (RegionFactory.current
                            .supportsEmergencyAttendance)
                          buildChip('is_emergency',
                              l10n.export_header_is_emergency),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: Text(
                    l10n.btnCancel,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () async {
                    if (current.isEmpty) {
                      ToastHelper.show(
                          context, l10n.export_error_select_one_field);
                      return;
                    }
                    setState(() {
                      _selectedFieldKeys = current;
                    });
                    await _saveSelectedFields();
                    if (mounted) {
                      Navigator.pop(dialogContext);
                    }
                  },
                  child: Text(
                    l10n.btnConfirm,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _selectDate(BuildContext context, bool isStart) async {
    final DateTime? picked = await showAppDatePicker(
      context: context,
      initialDate: isStart ? _startDate : _endDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
          if (_startDate.isAfter(_endDate)) {
            _endDate = _startDate;
          }
        } else {
          _endDate = picked;
          if (_endDate.isBefore(_startDate)) {
            _startDate = _endDate;
          }
        }
      });
    }
  }

  /// 导出格式切换（自适配宽度，避免 PDF + 专业版角标撑爆 ChoiceChip）。
  Widget _exportFormatButton({
    required bool selected,
    required VoidCallback onTap,
    required Widget child,
  }) {
    return Material(
      color: selected
          ? AppColors.primary.withValues(alpha: 0.15)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          height: 40,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected
                  ? AppColors.primary.withValues(alpha: 0.35)
                  : AppColors.divider.withValues(alpha: 0.8),
            ),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: child,
          ),
        ),
      ),
    );
  }

  Future<void> _exportData({bool share = false}) async {
    setState(() => _isLoading = true);
    try {
      if (_exportFormat == 'pdf' && !ProService.instance.hasProAccess) {
        if (mounted) {
          ToastHelper.show(
            context,
            AppLocalizations.of(context)!.proFeatureExport,
          );
          await PaywallPage.open(context, source: 'export');
        }
        return;
      }

      // 导出按日期取全部出勤，不按制度过滤；systemType 只影响栏位模板。
      final records = await DatabaseHelper.instance.getAllRecordsByDateRange(
        _startDate,
        _endDate,
      );

      if (records.isEmpty) {
        if (mounted) {
          ToastHelper.show(
              context, AppLocalizations.of(context)!.msgNoDataToExport);
        }
        return;
      }

      if (_exportFormat == 'pdf') {
        await _generateAndExportPdf(records, share: share);
      } else {
        await _generateAndExportCsv(records, share: share);
      }
    } catch (e) {
      if (mounted) {
        ToastHelper.showError(
          context,
          AppLocalizations.of(context)!.msgOperationFailed(e),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _generateAndExportPdf(List<WorkRecord> records,
      {bool share = false}) async {
    final l10n = AppLocalizations.of(context)!;
    // PDF 默认字体不含 CJK，报表文案使用英文以免乱码。
    final bytes = await ExportPdfBuilder.build(
      records: records,
      start: _startDate,
      end: _endDate,
      title: 'Work Report',
      hoursLabel: 'Hours',
      overtimeLabel: 'Overtime',
      incomeLabel: 'Income',
    );

    final baseFileName =
        'work_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.pdf';
    String? savedPath;
    try {
      final docDir = await getApplicationDocumentsDirectory();
      final exportDir = Directory('${docDir.path}/exports');
      if (!await exportDir.exists()) {
        await exportDir.create(recursive: true);
      }
      final file = File('${exportDir.path}/$baseFileName');
      await file.writeAsBytes(bytes, flush: true);
      savedPath = file.path;
      if (mounted) {
        ToastHelper.showSuccess(context, l10n.msgFileSaved(savedPath));
      }
    } catch (e) {
      debugPrint('Error saving PDF: $e');
      if (mounted) {
        ToastHelper.showError(context, l10n.msgSaveFailed(e));
      }
    }

    if (savedPath != null && savedPath.isNotEmpty) {
      await _refreshExportHistory();
    }

    if (share && savedPath != null && savedPath.isNotEmpty) {
      final result = await Share.shareXFiles(
        [XFile(savedPath)],
        text: l10n.appBarTitleExport,
      );
      if (result.status == ShareResultStatus.success && mounted) {
        ToastHelper.showSuccess(context, l10n.msgExportSuccess);
      }
    }
  }

  /// 按结算周期向前/向后切换导出范围（上一周期 / 下一周期）
  Future<void> _shiftCycle(int delta) async {
    try {
      final config = await SalaryConfig.load();
      final payPeriodConfig = PayPeriodConfig.fromSalaryConfig(config);
      final anchor = PayPeriodHelper.dateOnly(_startDate);
      final shifted =
          PayPeriodHelper.shiftReference(payPeriodConfig, anchor, delta);
      final range = PayPeriodHelper.containing(payPeriodConfig, shifted);

      if (!mounted) return;
      setState(() {
        _startDate = range.startDate;
        _endDate = range.endDate;
      });
    } catch (_) {
      // 忽略异常，保持当前日期范围不变
    }
  }

  Future<void> _generateAndExportCsv(List<WorkRecord> records,
      {bool share = false}) async {
    final l10n = AppLocalizations.of(context)!;
    List<List<dynamic>> rows = [];

    // Header：使用自然语义的表头
    final header = <dynamic>[
      l10n.labelDateColon.replaceAll('：', '').replaceAll(': ', ''), // 日期
    ];
    for (final key in _allFieldKeys) {
      if (!_selectedFieldKeys.contains(key)) continue;
      switch (key) {
        case 'start_time':
          header.add(l10n.labelStartTime);
          break;
        case 'end_time':
          header.add(l10n.labelEndTime);
          break;
        case 'duration_hours':
          header.add('${l10n.labelDurationWork}(${l10n.suffixHours})');
          break;
        case 'overtime_hours':
          header.add(l10n.labelOvertimeDuration);
          break;
        case 'jobname':
          header.add(l10n.labelJobName);
          break;
        case 'normal_wage':
          header.add(l10n.export_header_normal_wage);
          break;
        case 'overtime_wage':
          header.add(l10n.labelOvertimeWage);
          break;
        case 'tip':
          header.add(l10n.labelTip);
          break;
        case 'late_night_duration':
          header.add(l10n.export_header_late_night_duration);
          break;
        case 'late_night_wage':
          header.add(l10n.export_header_late_night_wage);
          break;
        case 'shift_text':
          header.add(l10n.export_header_shift);
          break;
        case 'leave_type':
          header.add(l10n.sectionLeave);
          break;
        case 'leave_duration_hours':
          header.add(l10n.export_header_leave_duration_hours);
          break;
        case 'leave_deduction_amount':
          header.add(l10n.export_header_leave_deduction);
          break;
        case 'remark':
          header.add(l10n.labelRemark);
          break;
        case 'is_emergency':
          header.add(l10n.export_header_is_emergency);
          break;
        case 'work_day_type':
          header.add(l10n.export_header_work_day_type);
          break;
      }
    }

    rows.add(header);

    // Data
    for (var record in records) {
      final dateStr = DateFormat('yyyy-MM-dd').format(record.date);
      final startTimeStr =
          '${record.startTime.hour.toString().padLeft(2, '0')}:${record.startTime.minute.toString().padLeft(2, '0')}';
      final endTimeStr =
          '${record.endTime.hour.toString().padLeft(2, '0')}:${record.endTime.minute.toString().padLeft(2, '0')}';

      // 加班时长：以分钟存储，导出时保留分钟
      final overtimeMinutes = record.overtimeDuration ?? 0;

      // 请假类型：转换成用户可读文案（美国等地区可覆盖）
      final leaveTypeText =
          RegionFactory.current.leaveTypeLabel(l10n, record.leaveType);

      // duration / overtime_duration / leave_duration 以「分鐘」存儲，导出時轉為「小時」，保留兩位小數
      double _toHours(int minutes) =>
          double.parse((minutes / 60.0).toStringAsFixed(2));

      final row = <dynamic>[
        dateStr,
      ];

      for (final key in _allFieldKeys) {
        if (!_selectedFieldKeys.contains(key)) continue;
        switch (key) {
          case 'start_time':
            row.add(startTimeStr);
            break;
          case 'end_time':
            row.add(endTimeStr);
            break;
          case 'duration_hours':
            row.add(_toHours(record.duration));
            break;
          case 'overtime_hours':
            row.add(_toHours(overtimeMinutes));
            break;
          case 'jobname':
            row.add(record.jobname ?? '');
            break;
          case 'normal_wage':
            row.add(record.normalWage ?? 0.0);
            break;
          case 'overtime_wage':
            row.add(record.overtimeWage ?? 0.0);
            break;
          case 'tip':
            row.add(record.tip ?? 0.0);
            break;
          case 'late_night_duration':
            row.add(_toHours(record.lateNightDuration ?? 0));
            break;
          case 'late_night_wage':
            row.add(record.lateNightWage ?? 0.0);
            break;
          case 'shift_text':
            row.add(record.shiftText ?? '');
            break;
          case 'leave_type':
            row.add(leaveTypeText);
            break;
          case 'leave_duration_hours':
            row.add(_toHours(record.leaveDuration ?? 0));
            break;
          case 'leave_deduction_amount':
            row.add(record.leaveDeductionAmount ?? 0.0);
            break;
          case 'remark':
            row.add(record.remark);
            break;
          case 'is_emergency':
            row.add(record.isEmergency == 1 ? l10n.labelYes : l10n.labelNo);
            break;
          case 'work_day_type':
            row.add(RegionFactory.current.getWorkDayTypeLabel(
              context,
              record.workDayType ?? WorkDayTypeConstants.normalDay,
            ));
            break;
        }
      }

      rows.add(row);
    }

    String csvData = const ListToCsvConverter().convert(rows);

    // 1. 始终保存一份到应用内部的导出目录
    final baseFileName =
        'work_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.csv';
    String? savedPath;

    try {
      final docDir = await getApplicationDocumentsDirectory();
      final exportDir = Directory('${docDir.path}/exports');
      if (!await exportDir.exists()) {
        await exportDir.create(recursive: true);
      }
      final file = File('${exportDir.path}/$baseFileName');
      await file.writeAsBytes(
        Uint8List.fromList([0xEF, 0xBB, 0xBF, ...utf8.encode(csvData)]),
        flush: true,
      );
      savedPath = file.path;
      if (mounted) {
        ToastHelper.showSuccess(context, l10n.msgFileSaved(savedPath));
      }
    } catch (e) {
      debugPrint('Error saving file: $e');
      if (mounted) {
        ToastHelper.showError(context, l10n.msgSaveFailed(e));
      }
    }

    if (savedPath != null && savedPath.isNotEmpty) {
      await _refreshExportHistory();
    }

    // 2. 需要分享时，再从本地路径分享（如果有）
    if (share && savedPath != null && savedPath.isNotEmpty) {
      final result = await Share.shareXFiles(
        [XFile(savedPath)],
        text: l10n.appBarTitleExport,
      );

      if (result.status == ShareResultStatus.success) {
        if (mounted) {
          ToastHelper.showSuccess(context, l10n.msgExportSuccess);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: AppColors.backgroundWhite,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          l10n.appBarTitleExport,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // 卡片 1：导出范围
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0x171A1F1F).withOpacity(0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.labelExportRange,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Row(
                        children: [
                          TextButton(
                            onPressed:
                                _isLoading ? null : () => _shiftCycle(-1),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.primary,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Text(
                              l10n.export_history_prev_cycle,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          TextButton(
                            onPressed: _isLoading ? null : () => _shiftCycle(1),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.primary,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Text(
                              l10n.export_history_next_cycle,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () => _selectDate(context, true),
                          child: InputDecorator(
                            decoration: InputDecoration(
                              labelText: l10n.labelStartDate,
                              labelStyle: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(
                                  color: AppColors.border,
                                  width: 1,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(
                                  color: AppColors.border,
                                  width: 1,
                                ),
                              ),
                              focusedBorder: const OutlineInputBorder(
                                borderSide: BorderSide(
                                  color: AppColors.primary,
                                  width: 1.2,
                                ),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                            ),
                            child: Text(
                              DateFormat('yyyy-MM-dd').format(_startDate),
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: InkWell(
                          onTap: () => _selectDate(context, false),
                          child: InputDecorator(
                            decoration: InputDecoration(
                              labelText: l10n.labelEndDate,
                              labelStyle: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(
                                  color: AppColors.border,
                                  width: 1,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(
                                  color: AppColors.border,
                                  width: 1,
                                ),
                              ),
                              focusedBorder: const OutlineInputBorder(
                                borderSide: BorderSide(
                                  color: AppColors.primary,
                                  width: 1.2,
                                ),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                            ),
                            child: Text(
                              DateFormat('yyyy-MM-dd').format(_endDate),
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // 卡片 2：导出字段
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0x171A1F1F).withOpacity(0.06),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.labelExportFields,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.exportSelectedFieldCount(
                            _selectedFieldKeys.length),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed:
                        _isLoading ? null : () => _showFieldSelectionDialog(),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.primary,
                    ),
                    child: Text(
                      l10n.export_dialog_select_fields,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _exportFormatButton(
                    selected: _exportFormat == 'csv',
                    onTap: () => setState(() => _exportFormat = 'csv'),
                    child: Text(
                      l10n.exportFormatCsv,
                      style: TextStyle(
                        color: _exportFormat == 'csv'
                            ? AppColors.primary
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _exportFormatButton(
                    selected: _exportFormat == 'pdf',
                    onTap: () => setState(() => _exportFormat = 'pdf'),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n.exportFormatPdf,
                          style: TextStyle(
                            color: _exportFormat == 'pdf'
                                ? AppColors.primary
                                : AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (_showPdfProBadge)
                          const ProFeatureBadge(
                            margin: EdgeInsets.only(left: 4),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 40),
            // 导出操作按钮
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: OutlinedButton(
                      onPressed:
                          _isLoading ? null : () => _exportData(share: false),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(
                          color: AppColors.primary,
                          width: 1.2,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        l10n.btnSaveToLocal,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.buttonPrimary,
                        foregroundColor: AppColors.buttonPrimaryText,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed:
                          _isLoading ? null : () => _exportData(share: true),
                      child: _isLoading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              l10n.export_button_share,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // 区块 2：导出历史（仅在有记录时展示）
            if (_exportHistory.isNotEmpty) ...[
              const SizedBox(height: 20),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.export_history_title,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Expanded(
                        child: ListView.separated(
                          itemCount: _exportHistory.length,
                          separatorBuilder: (_, __) => const Divider(
                            height: 12,
                            thickness: 0.5,
                            color: AppColors.divider,
                          ),
                          itemBuilder: (context, index) {
                            final item = _exportHistory[index];
                            return InkWell(
                              onTap: () => _openExportHistoryItem(item),
                              borderRadius: BorderRadius.circular(8),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 6, horizontal: 4),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.fileName,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    _buildHistoryActions(item),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
