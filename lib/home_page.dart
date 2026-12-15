import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import 'mine_widget.dart';
import 'boss/boss_employees_page.dart';
import 'boss/boss_summary_page.dart';
import 'boss/boss_strings.dart';
import 'boss/boss_workspace.dart';
import 'utils/app_colors.dart';
import 'utils/notification_helper.dart';
import 'firebase/firebase_analytics_service.dart';
import 'ai/ai_edge_entry.dart';
import 'firebase/app_remote_config.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  int _selectedIndex = 0;

  /// 点击「首页」tab 时 +1，WorkWidget 监听后刷新数据
  final ValueNotifier<int> _homeRefreshTick = ValueNotifier<int>(0);

  /// 切到打卡 tab 时 +1，ClockInPage 监听后才请求定位权限
  final ValueNotifier<int> _clockInActiveTick = ValueNotifier<int>(0);

  /// 切到「我的」tab 时 +1，MineWidget 监听后刷新云端备份说明计数
  final ValueNotifier<int> _mineTabActiveTick = ValueNotifier<int>(0);

  late final List<Widget> _pages = [
    // 老板版：首页是员工列表；中间 tab 是门店汇总（取代个人打卡页）。
    BossEmployeesPage(refreshTick: _homeRefreshTick),
    BossSummaryPage(refreshTick: _clockInActiveTick),
    MineWidget(tabActiveTick: _mineTabActiveTick),
  ];

  void _handleNotificationTabRequest() {
    final target = NotificationHelper.tabOpenRequest.value;
    if (target == null || target == _selectedIndex) return;
    if (target == 2) {
      _mineTabActiveTick.value++;
    }
    setState(() {
      _selectedIndex = target;
    });
    // 消费事件，避免重复触发
    NotificationHelper.tabOpenRequest.value = null;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    FirebaseAnalyticsService.instance.logHomeEnter();
    _selectedIndex = NotificationHelper.consumePendingTabIndex() ?? 0;
    NotificationHelper.tabOpenRequest
        .addListener(_handleNotificationTabRequest);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      // 老板版：进入后台时保存当前员工的设置快照
      BossWorkspace.instance.persistActive();
    }
    if (state == AppLifecycleState.resumed && _selectedIndex != 2) {
      _homeRefreshTick.value++;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    NotificationHelper.tabOpenRequest
        .removeListener(_handleNotificationTabRequest);
    _homeRefreshTick.dispose();
    _clockInActiveTick.dispose();
    _mineTabActiveTick.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundCanvas,
      body: Stack(
        children: [
          IndexedStack(
            index: _selectedIndex,
            children: _pages,
          ),
          ValueListenableBuilder<bool>(
            valueListenable: AppRemoteConfig.aiEntryVisible,
            builder: (context, visible, _) {
              if (!visible) return const SizedBox.shrink();
              return AiEdgeEntry(
                onDataChanged: () {
                  // Refresh home tab data after AI writes a record.
                  _homeRefreshTick.value++;
                },
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 1,
            color: AppColors.dividerNav,
          ),
          BottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: (index) {
              // 切到首页或重复点首页：通知 WorkWidget 重新拉数据
              if (index == 0) {
                _homeRefreshTick.value++;
              }
              // 切到打卡页：触发定位（首次请求权限也在此时发生）
              if (index == 1) {
                _clockInActiveTick.value++;
              }
              // 切到我的页：刷新立即备份旁的状态文案
              if (index == 2) {
                _mineTabActiveTick.value++;
              }
              if (index == _selectedIndex) return;
              setState(() {
                _selectedIndex = index;
              });
            },
            type: BottomNavigationBarType.fixed,
            backgroundColor: AppColors.backgroundWhite,
            elevation: 0,
            iconSize: 28,
            selectedItemColor: AppColors.primary,
            unselectedItemColor: AppColors.textSecondary,
            selectedFontSize: 12,
            unselectedFontSize: 12,
            selectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.w600,
            ),
            unselectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.w600,
            ),
            items: [
              BottomNavigationBarItem(
                icon: const Icon(Icons.home_outlined),
                activeIcon: const Icon(Icons.home_rounded),
                label: BossStrings.of(context).tabEmployees,
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.bar_chart_outlined),
                activeIcon: const Icon(Icons.bar_chart_rounded),
                label: BossStrings.of(context).tabSummary,
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.person_outline),
                activeIcon: const Icon(Icons.person_rounded),
                label: AppLocalizations.of(context)!.tabMine,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
