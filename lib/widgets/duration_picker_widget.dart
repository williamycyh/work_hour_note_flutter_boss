import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import '../utils/app_colors.dart';

class DurationPickerWidget extends StatefulWidget {
  final String initialDuration; // 格式: "3.5" 表示3.5小时，或 "3:30" 表示3小时30分钟
  final Function(String) onDurationChanged; // 返回格式: "3.5" 或 "3:30"
  final String? title; // 可选的标题，如果不提供则使用默认的"工作时长"
  final bool scrollToThirdRow; // 是否默认滚动到第三行（仅用于综合工时）
  final double? initialScrollOffset; // 可选：自定义初始滚动偏移

  const DurationPickerWidget({
    super.key,
    required this.initialDuration,
    required this.onDurationChanged,
    this.title,
    this.scrollToThirdRow = false, // 默认不滚动
    this.initialScrollOffset,
  });

  @override
  State<DurationPickerWidget> createState() => _DurationPickerWidgetState();
}

class _DurationPickerWidgetState extends State<DurationPickerWidget> {
  bool _isHourMode = true; // true: 时模式, false: 分模式
  int _hours = 0;
  int _minutes = 0;
  String _selectedHourValue = '0'; // 时模式下的选中值
  ScrollController? _gridScrollController; // GridView 的滚动控制器

  @override
  void initState() {
    super.initState();
    _parseInitialDuration();
    // 创建滚动控制器：优先使用外部自定义偏移；否则按旧逻辑处理
    final initialScrollOffset =
        widget.initialScrollOffset ?? (widget.scrollToThirdRow ? 100.0 : 0.0);
    _gridScrollController =
        ScrollController(initialScrollOffset: initialScrollOffset);
  }

  @override
  void didUpdateWidget(DurationPickerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialDuration != widget.initialDuration) {
      setState(() {
        _parseInitialDuration();
      });
    }
  }

  @override
  void dispose() {
    _gridScrollController?.dispose();
    super.dispose();
  }

  void _parseInitialDuration() {
    final duration = widget.initialDuration;

    // 判断是小时格式（如 "3.5"）还是时分格式（如 "3:30"）
    if (duration.contains(':')) {
      // 时分格式
      final parts = duration.split(':');
      _hours = int.tryParse(parts[0]) ?? 0;
      _minutes = int.tryParse(parts[1]) ?? 0;
      // 如果分钟数是0或30，使用时模式；否则使用分模式
      if (_minutes == 0 || _minutes == 30) {
        // 整数小时或半小时，使用时模式
        final totalHours = _hours + (_minutes / 60.0);
        if (totalHours % 1 == 0) {
          _selectedHourValue = totalHours.toInt().toString();
        } else {
          _selectedHourValue = totalHours.toString();
        }
        _isHourMode = true;
      } else {
        // 其他情况，使用分模式
        _isHourMode = false;
      }
    } else {
      // 小时格式（整数或半小时）
      final hours = double.tryParse(duration) ?? 0.0;
      _hours = hours.toInt();
      _minutes = ((hours - _hours) * 60).round();
      // 归一化成与网格一致的显示格式：
      // - 整数：不带小数（例如 "5"）
      // - 含小数：直接使用字符串形式（例如 "5.5"）
      if (hours % 1 == 0) {
        _selectedHourValue = _hours.toString();
      } else {
        _selectedHourValue = hours.toString();
      }
      _isHourMode = true;
    }
  }

  String _formatDuration() {
    if (_isHourMode) {
      return _selectedHourValue;
    } else {
      return '$_hours:${_minutes.toString().padLeft(2, '0')}';
    }
  }

  void _onModeChanged(bool isHourMode) {
    setState(() {
      _isHourMode = isHourMode;
      if (isHourMode) {
        // 切换到时模式：将当前的小时和分钟转换为小时数
        final totalHours = _hours + (_minutes / 60.0);
        // 找到最接近的0.5倍数
        final rounded = (totalHours * 2).round() / 2.0;
        _selectedHourValue = rounded.toString();
      }
    });
    widget.onDurationChanged(_formatDuration());
  }

  void _onHourValueSelected(String value) {
    setState(() {
      _selectedHourValue = value;
    });
    widget.onDurationChanged(_formatDuration());
  }

  void _onHoursChanged(int hours) {
    setState(() {
      _hours = hours;
    });
    widget.onDurationChanged(_formatDuration());
  }

  void _onMinutesChanged(int minutes) {
    setState(() {
      _minutes = minutes;
    });
    widget.onDurationChanged(_formatDuration());
  }

  String _getDisplayText() {
    final title = widget.title ?? AppLocalizations.of(context)!.labelWorkHours;
    if (_isHourMode) {
      final hours = double.tryParse(_selectedHourValue) ?? 0.0;
      final h = hours.toInt();
      final m = ((hours - h) * 60).round();
      return '$title: ${h}${AppLocalizations.of(context)!.suffixHour}${m}${AppLocalizations.of(context)!.suffixMinute}';
    } else {
      return '$title: $_hours${AppLocalizations.of(context)!.suffixHour}${_minutes.toString().padLeft(2, '0')}${AppLocalizations.of(context)!.suffixMinute}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 顶部显示和切换
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Builder(
                  builder: (context) {
                    final displayText = _getDisplayText();
                    String titlePart = displayText;
                    String valuePart = '';
                    final separatorIndex = displayText.indexOf(': ');
                    if (separatorIndex != -1) {
                      titlePart = displayText.substring(0, separatorIndex + 1);
                      valuePart =
                          displayText.substring(separatorIndex + 1).trim();
                    }

                    return RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: '$titlePart ',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                              color: AppColors.dialogItemTitle,
                            ),
                          ),
                          TextSpan(
                            text: valuePart,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              // 切换按钮
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildModeButton(
                      AppLocalizations.of(context)!.suffixHour,
                      true,
                    ),
                    _buildModeButton(
                      AppLocalizations.of(context)!.suffixMinute,
                      false,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        // 内容区域
        if (_isHourMode) _buildHourModeContent() else _buildMinuteModeContent(),
      ],
    );
  }

  Widget _buildModeButton(String label, bool isHour) {
    final isSelected = _isHourMode == isHour;
    return GestureDetector(
      onTap: () => _onModeChanged(isHour),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: isSelected ? Colors.white : const Color(0xFF666666),
          ),
        ),
      ),
    );
  }

  Widget _buildHourModeContent() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
      child: SizedBox(
        height: 140,
        child: GridView.builder(
          controller: _gridScrollController,
          scrollDirection: Axis.vertical,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 6,
            crossAxisSpacing: 8,
            mainAxisSpacing: 12,
            childAspectRatio: 1.2,
          ),
          itemCount: 49,
          itemBuilder: (context, index) {
            final val = index * 0.5;
            final label =
                val % 1 == 0 ? val.toInt().toString() : val.toString();
            return _buildNumberBlock(label);
          },
        ),
      ),
    );
  }

  Widget _buildMinuteModeContent() {
    return SizedBox(
      height: 140,
      child: Row(
        children: [
          Expanded(
            child: _buildWheelPicker(
              AppLocalizations.of(context)!.suffixHour,
              _hours,
              0,
              23,
              _onHoursChanged,
            ),
          ),
          Expanded(
            child: _buildWheelPicker(
              AppLocalizations.of(context)!.suffixMinute,
              _minutes,
              0,
              59,
              _onMinutesChanged,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWheelPicker(
    String label,
    int value,
    int min,
    int max,
    Function(int) onChanged,
  ) {
    return ListWheelScrollView.useDelegate(
      itemExtent: 50,
      physics: const FixedExtentScrollPhysics(),
      controller: FixedExtentScrollController(initialItem: value - min),
      diameterRatio: 1.5,
      perspective: 0.003,
      onSelectedItemChanged: (index) {
        onChanged(index + min);
      },
      childDelegate: ListWheelChildBuilderDelegate(
        builder: (context, index) {
          final itemValue = index + min;
          final isSelected = itemValue == value;
          return Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  itemValue.toString(),
                  style: TextStyle(
                    fontSize: isSelected ? 24 : 18,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected
                        ? AppColors.primary
                        : const Color(0xFF999999),
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: isSelected ? 16 : 14,
                    fontWeight: FontWeight.w500,
                    color: isSelected
                        ? AppColors.primary
                        : const Color(0xFFCCCCCC),
                  ),
                ),
              ],
            ),
          );
        },
        childCount: max - min + 1,
      ),
    );
  }

  Widget _buildNumberBlock(String value) {
    bool isSelected = _selectedHourValue == value;
    return GestureDetector(
      onTap: () => _onHourValueSelected(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : const Color(0xFFF2F4F7),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          value,
          style: TextStyle(
            fontSize: isSelected ? 18 : 16,
            color: isSelected ? Colors.white : const Color(0xFF333333),
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
