import 'package:flutter/material.dart';
import 'package:flutter_note_app/l10n/app_localizations.dart';
import 'mine_widget.dart';
import 'boss/boss_company_config.dart';
import 'boss/boss_company_setup_dialog.dart';
import 'boss/boss_employees_page.dart';
import 'boss/boss_home_page.dart';
import 'boss/boss_store_schedule_page.dart';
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


  /// 切到「我的」tab 时 +1，MineWidget 监听后刷新云端备份说明计数
  final ValueNotifier<int> _mineTabActiveTick = ValueNotifier<int>(0);

  final ValueNotifier<int> _employeesTabActiveTick = ValueNotifier<int>(0);
  final ValueNotifier<int> _scheduleTabActiveTick = ValueNotifier<int>(0);
  final ValueNotifier<int> _statsTabActiveTick = ValueNotifier<int>(0);

  static const _tabMine = 4;

  void _selectTab(int index) {
    if (index == 0) _homeRefreshTick.value++;
    if (index == 1) _employeesTabActiveTick.value++;
    if (index == 2) _scheduleTabActiveTick.value++;
    if (index == 3) _statsTabActiveTick.value++;
    if (index == _tabMine) _mineTabActiveTick.value++;
    if (index == _selectedIndex) return;
    setState(() => _selectedIndex = index);
  }

  late final List<Widget> _pages = [
    // 老板版：首页 / 员工 / 排班 / 统计 / 我的
    BossHomePage(
      refreshTick: _homeRefreshTick,
      onOpenEmployees: () => _selectTab(1),
      onOpenStats: () => _selectTab(3),
    ),
    BossEmployeesPage(refreshTick: _employeesTabActiveTick),
    BossStoreSchedulePage(refreshTick: _scheduleTabActiveTick),
    BossSummaryPage(refreshTick: _statsTabActiveTick),
    MineWidget(tabActiveTick: _mineTabActiveTick),
  ];

  void _handleNotificationTabRequest() {
    final target = NotificationHelper.tabOpenRequest.value;
    if (target == null || target == _selectedIndex) return;
    if (target == _tabMine) {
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _maybeShowCompanySetup();
    });
  }

  Future<void> _maybeShowCompanySetup() async {
    if (!mounted) return;
    final done = await BossCompanyConfig.isSetupDone();
    if (done || !mounted) return;
    await showBossCompanySetupDialog(context);
    if (mounted) _homeRefreshTick.value++;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      // 老板版：进入后台时保存当前员工的设置快照
      BossWorkspace.instance.persistActive();
    }
    if (state == AppLifecycleState.resumed && _selectedIndex != _tabMine) {
      _homeRefreshTick.value++;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    NotificationHelper.tabOpenRequest
        .removeListener(_handleNotificationTabRequest);
    _homeRefreshTick.dispose();
    _employeesTabActiveTick.dispose();
    _scheduleTabActiveTick.dispose();
    _statsTabActiveTick.dispose();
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
            onTap: _selectTab,
            type: BottomNavigationBarType.fixed,
            backgroundColor: AppColors.backgroundWhite,
            elevation: 0,
            iconSize: 26,
            selectedItemColor: AppColors.primary,
            unselectedItemColor: AppColors.textSecondary,
            selectedFontSize: 11,
            unselectedFontSize: 11,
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
                label: BossStrings.of(context).tabHome,
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.groups_outlined),
                activeIcon: const Icon(Icons.groups_rounded),
                label: BossStrings.of(context).tabEmployees,
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.calendar_month_outlined),
                activeIcon: const Icon(Icons.calendar_month_rounded),
                label: BossStrings.of(context).scheduleTitle,
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.bar_chart_outlined),
                activeIcon: const Icon(Icons.bar_chart_rounded),
                label: BossStrings.of(context).tabStats,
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
