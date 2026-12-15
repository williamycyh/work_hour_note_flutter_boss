import 'dart:async';

import 'package:flutter/widgets.dart';

import '../firebase/firebase_analytics_service.dart';
import '../models/work_record.dart';
import '../utils/app_sound.dart';
import 'app_navigator.dart';
import 'app_rating_dialog.dart';

/// 工作记录保存/关键节点的来源（由调用 [PrefHelper.saveRecord] 的页面传入）。
enum RecordSaveSource {
  /// 首页录入弹窗（新增 / 编辑今日记录）
  homeDialog,

  /// 打卡页（下班自动算、弹窗确认、补记等）
  clockIn,

  /// 日历页（点日、详情页补记、日详情 sheet）
  calendar,

  /// AI 助手（语音/文字记工或改记录）
  aiAssistant,
}

/// App 关键业务节点统一入口（记录增删、登录等横切逻辑集中在此）。
class AppKeyNodeHandler {
  AppKeyNodeHandler._();

  static final AppKeyNodeHandler instance = AppKeyNodeHandler._();

  /// 新增一条工作记录（持久化成功后调用）。
  Future<void> onRecordAdd(
    WorkRecord record, {
    required RecordSaveSource source,
  }) async {
    FirebaseAnalyticsService.instance.logWorkRecordAdd(
      systemType: record.systemType,
      saveSource: source.name,
    );

    // 新增记录就响（月薪无加班也算进账）；请假不响。改记录不响。
    _playCoinOnRecordAdd(record);

    // 首页新增 / 打卡页下班落库 / AI 助手写记录后尝试评分引导。
    if (source == RecordSaveSource.homeDialog ||
        source == RecordSaveSource.clockIn ||
        source == RecordSaveSource.aiAssistant) {
      // 下一帧再弹，不阻塞 saveRecord / 页面刷新。
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(_tryShowRatingDialog());
      });
    }
  }

  Future<void> _tryShowRatingDialog() async {
    final context = appNavigatorKey.currentContext;
    if (context == null || !context.mounted) return;

    await AppRatingDialog.show(context);
  }

  /// 修改一条工作记录（持久化成功后调用）。
  ///
  /// [previousRecord] 为修改前的库内快照，便于后续做 diff 或审计。
  Future<void> onRecordModify(
    WorkRecord record, {
    required RecordSaveSource source,
    WorkRecord? previousRecord,
  }) async {
    FirebaseAnalyticsService.instance.logWorkRecordEdit(
      systemType: record.systemType,
      saveSource: source.name,
    );
  }

  /// 新增记工落袋；请假记录不播。
  void _playCoinOnRecordAdd(WorkRecord record) {
    // 与全项目请假判定一致：leaveType + leaveDuration 同时成立才算请假。
    final isLeave =
        record.leaveType != null && (record.leaveDuration ?? 0) > 0;
    if (isLeave) {
      debugPrint('AppSound: skip coin (leave record)');
      return;
    }
    unawaited(AppSound.playCoinDrop());
  }
}
