import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import '../widgets/work_widget.dart';

/// 某员工的上下班纪录：复用个人版首页 WorkWidget（已固定为全记录模式）。
/// 调用方需先 [BossWorkspace.activate] 到该员工。
class BossEmployeeRecordsPage extends StatefulWidget {
  const BossEmployeeRecordsPage({super.key, required this.employeeName});

  final String employeeName;

  @override
  State<BossEmployeeRecordsPage> createState() =>
      _BossEmployeeRecordsPageState();
}

class _BossEmployeeRecordsPageState extends State<BossEmployeeRecordsPage> {
  final ValueNotifier<int> _refreshTick = ValueNotifier<int>(0);

  @override
  void dispose() {
    _refreshTick.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundCanvas,
      body: Column(
        children: [
          Expanded(
            child: WorkWidget(
              homeRefreshTick: _refreshTick,
              employeeName: widget.employeeName,
              onBack: () => Navigator.of(context).pop(),
            ),
          ),
        ],
      ),
    );
  }
}
