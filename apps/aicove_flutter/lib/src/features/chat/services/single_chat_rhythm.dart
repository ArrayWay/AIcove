import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_logger.dart';
import '../../settings/app_settings.dart';
import '../chat_actions.dart';
import '../conversation_providers.dart';
import '../domain/conversation.dart';
import 'group_director.dart' show GroupSettings;

/// 单聊角色的「聊天节奏」。
///
/// 群聊那套节奏（成员互相接话 / 主动发起话题 / 后台持续发言）在单聊里同样
/// 成立，只是语义要换一下：
///
/// - **连续追问**（对应群聊的「成员互相接话」）：角色说完一句后，隔几秒
///   自己再补一句，最多 N 层。真人聊天经常是「一句 → 停一下 → 又想起什么
///   再补一句」，而不是一次把话说完。
/// - **主动发起话题**：用户很久没说话时，角色自己找个话题开口。
/// - **后台持续发言**：离开聊天页后是否仍让角色主动说话。
///
/// 设置复用 [GroupSettings]（存在 `Conversation.groupSettingsJson`），
/// 键名与群聊一致，避免两套模型各自演化。
class SingleChatRhythm {
  SingleChatRhythm(this._ref);

  final Ref _ref;
  static const _logTag = 'SingleChatRhythm';

  /// 每个会话的「主动发起话题」定时器。
  final Map<String, Timer> _autonomousTimers = <String, Timer>{};

  /// 每个会话的「连续追问」定时器。
  final Map<String, Timer> _followUpTimers = <String, Timer>{};

  /// 允许在后台持续发言的会话（离开聊天页也不停）。
  final Set<String> _backgroundConversations = <String>{};

  final Random _random = Random();

  /// 连续追问的层数上限，防止配置异常时无限自问自答。
  static const int _maxFollowUpRounds = 20;

  /// 追问间隔（秒）：角色补一句前停顿多久。
  ///
  /// 太短像刷屏，太长用户已经走开了。4-12 秒是群聊接话的同一档。
  static const List<int> _defaultFollowUpDelaySeconds = <int>[4, 12];

  // ==================== 连续追问 ====================

  /// 角色回复完成后调用：按设置决定要不要自己再补一句。
  ///
  /// [round] 是当前已经追问到第几层（首次回复后传 1）。
  /// 返回 true 表示已排入下一句。
  bool scheduleFollowUp({
    required Conversation conversation,
    required int round,
  }) {
    if (conversation.isGroup) return false;
    final settings = GroupSettings.fromJson(conversation.groupSettingsJson);
    final maxRounds = settings.followUpRounds.clamp(0, _maxFollowUpRounds);
    if (maxRounds <= 0 || round >= maxRounds) return false;

    final convId = conversation.id;
    _followUpTimers.remove(convId)?.cancel();

    final delay = _randomFollowUpDelay(settings);
    _followUpTimers[convId] = Timer(delay, () {
      _followUpTimers.remove(convId);
      unawaited(_runFollowUp(conversation: conversation, round: round + 1));
    });

    AppLogger.info(_logTag, '排入连续追问', metadata: {
      'convId': convId,
      'round': round + 1,
      'maxRounds': maxRounds,
      'delaySeconds': delay.inSeconds,
    });
    return true;
  }

  Future<void> _runFollowUp({
    required Conversation conversation,
    required int round,
  }) async {
    final convId = conversation.id;
    // 用户已经开口了，就别再自问自答。
    if (_ref.read(activeConversationIdProvider) != convId) {
      AppLogger.info(_logTag, '连续追问跳过：用户已切走', metadata: {
        'convId': convId,
      });
      return;
    }
    try {
      await _ref.read(chatActionsProvider).sendFollowUpContinuation(
            conversation: conversation,
            round: round,
          );
    } catch (error) {
      AppLogger.warning(_logTag, '连续追问失败', metadata: {
        'convId': convId,
        'round': round,
        'error': error.toString(),
      });
    }
  }

  void cancelFollowUp(String conversationId) {
    _followUpTimers.remove(conversationId)?.cancel();
  }

  // ==================== 主动发起话题 ====================

  /// 启动单聊的「主动发起话题」循环。
  ///
  /// 与群聊一致：立即触发第一轮，之后按 [GroupSettings.autonomousIntervalMinutes]
  /// 随机间隔注册下一轮。幂等——已在运行直接返回。
  Future<void> startAutonomousLoop({
    required Conversation conversation,
    required AppSettings appSettings,
  }) async {
    if (conversation.isGroup) return;
    final convId = conversation.id;
    final settings = GroupSettings.fromJson(conversation.groupSettingsJson);
    if (!settings.autonomousEnabled) {
      AppLogger.info(_logTag, '主动发起话题未启用，跳过', metadata: {
        'convId': convId,
      });
      return;
    }
    if (_autonomousTimers.containsKey(convId)) {
      AppLogger.info(_logTag, '主动发起话题循环已在运行', metadata: {
        'convId': convId,
      });
      return;
    }

    AppLogger.info(_logTag, '启动主动发起话题循环', metadata: {
      'convId': convId,
      'interval': _intervalLabel(settings.autonomousIntervalMinutes),
    });
    await _runAutonomousRound(conversation: conversation);
  }

  Future<void> _runAutonomousRound({
    required Conversation conversation,
  }) async {
    final convId = conversation.id;
    final settings = GroupSettings.fromJson(conversation.groupSettingsJson);
    if (!settings.autonomousEnabled) {
      _autonomousTimers.remove(convId)?.cancel();
      return;
    }

    try {
      await _ref.read(chatActionsProvider).sendProactiveTopic(
            conversation: conversation,
          );
    } catch (error) {
      AppLogger.warning(_logTag, '主动发起话题失败', metadata: {
        'convId': convId,
        'error': error.toString(),
      });
    }

    _scheduleNextAutonomousRound(
      conversation: conversation,
      settings: settings,
      delay: _randomAutonomousDelay(settings),
    );
  }

  void _scheduleNextAutonomousRound({
    required Conversation conversation,
    required GroupSettings settings,
    required Duration delay,
  }) {
    final convId = conversation.id;
    _autonomousTimers[convId]?.cancel();
    _autonomousTimers[convId] = Timer(delay, () {
      unawaited(_runAutonomousRound(conversation: conversation));
    });
    AppLogger.info(_logTag, '注册下一轮主动发起话题', metadata: {
      'convId': convId,
      'delaySeconds': delay.inSeconds,
    });
  }

  void stopAutonomousLoop(String conversationId) {
    _autonomousTimers.remove(conversationId)?.cancel();
    AppLogger.info(_logTag, '停止主动发起话题循环', metadata: {
      'convId': conversationId,
    });
  }

  bool isAutonomousActive(String conversationId) =>
      _autonomousTimers.containsKey(conversationId);

  // ==================== 后台持续发言 ====================

  /// 打开/关闭某个单聊的「后台持续发言」。
  ///
  /// 关闭时如果用户不在这个会话里，就把循环停掉；打开时立刻接回来。
  Future<void> setBackgroundChat({
    required Conversation conversation,
    required AppSettings appSettings,
    required bool enabled,
  }) async {
    final convId = conversation.id;
    if (enabled) {
      _backgroundConversations.add(convId);
      await startAutonomousLoop(
        conversation: conversation,
        appSettings: appSettings,
      );
    } else {
      _backgroundConversations.remove(convId);
      if (_ref.read(activeConversationIdProvider) != convId) {
        stopAutonomousLoop(convId);
      }
    }
    AppLogger.info(_logTag, '后台持续发言已切换', metadata: {
      'convId': convId,
      'enabled': enabled,
    });
  }

  bool isBackgroundChatEnabled(String conversationId) =>
      _backgroundConversations.contains(conversationId);

  /// 应用启动时恢复所有「该在后台持续发言」的单聊。
  ///
  /// 与群聊的 `restoreBackgroundAutonomousGroups` 同理：重启后如果不主动
  /// 点进聊天页，循环一次都不会启动，面板上开着也等于没开。
  Future<void> restoreBackgroundAutonomousConversations() async {
    final List<Conversation> conversations;
    final AppSettings appSettings;
    try {
      conversations = await _ref.read(conversationsProvider.future);
      appSettings = await _ref.read(appSettingsProvider.future);
    } catch (error) {
      AppLogger.warning(_logTag, '启动恢复主动话题失败：读取会话列表出错',
          metadata: {'error': error.toString()});
      return;
    }

    var restored = 0;
    for (final conv in conversations) {
      if (conv.isGroup) continue;
      final settings = GroupSettings.fromJson(conv.groupSettingsJson);
      if (!settings.autonomousEnabled || !settings.backgroundChatEnabled) {
        continue;
      }
      if (_autonomousTimers.containsKey(conv.id)) continue;
      _backgroundConversations.add(conv.id);
      restored++;
      AppLogger.info(_logTag, '启动恢复后台主动话题', metadata: {
        'convId': conv.id,
        'interval': _intervalLabel(settings.autonomousIntervalMinutes),
      });
      unawaited(
        startAutonomousLoop(conversation: conv, appSettings: appSettings),
      );
    }
    AppLogger.info(_logTag, '启动恢复主动话题完成', metadata: {
      'conversations': conversations.where((c) => !c.isGroup).length,
      'restored': restored,
    });
  }

  /// 用户进入某个单聊页时调用：把循环接回来。
  Future<void> onConversationOpened({
    required Conversation conversation,
    required AppSettings appSettings,
  }) async {
    if (conversation.isGroup) return;
    final settings = GroupSettings.fromJson(conversation.groupSettingsJson);
    if (!settings.autonomousEnabled) return;
    await startAutonomousLoop(
      conversation: conversation,
      appSettings: appSettings,
    );
  }

  /// 用户离开某个单聊页时调用：没开后台持续发言就停掉循环。
  void onConversationClosed(String conversationId) {
    if (_backgroundConversations.contains(conversationId)) return;
    stopAutonomousLoop(conversationId);
    cancelFollowUp(conversationId);
  }

  void stopAll() {
    for (final timer in _autonomousTimers.values) {
      timer.cancel();
    }
    _autonomousTimers.clear();
    for (final timer in _followUpTimers.values) {
      timer.cancel();
    }
    _followUpTimers.clear();
  }

  // ==================== 工具 ====================

  Duration _randomFollowUpDelay(GroupSettings settings) {
    final range = settings.followUpDelaySeconds.isEmpty
        ? _defaultFollowUpDelaySeconds
        : settings.followUpDelaySeconds;
    if (range.length < 2) {
      return Duration(seconds: range.isEmpty ? 6 : range.first);
    }
    final minSec = range.first;
    final maxSec = range.last;
    if (maxSec <= minSec) return Duration(seconds: minSec);
    return Duration(seconds: minSec + _random.nextInt(maxSec - minSec + 1));
  }

  /// 从 autonomousIntervalMinutes 生成随机延迟（与群聊同一套换算）。
  Duration _randomAutonomousDelay(GroupSettings settings) {
    final min = settings.autonomousIntervalMinutes.isNotEmpty
        ? settings.autonomousIntervalMinutes.first
        : 2;
    final max = settings.autonomousIntervalMinutes.length > 1
        ? settings.autonomousIntervalMinutes.last
        : 8;
    if (min < 1) {
      final upper = max * 60;
      if (upper <= 0) return const Duration(seconds: 30);
      return Duration(seconds: _random.nextInt(upper) + 1);
    }
    if (max <= min) return Duration(minutes: min);
    return Duration(minutes: min + _random.nextInt(max - min + 1));
  }

  String _intervalLabel(List<int> minutes) {
    if (minutes.isEmpty) return '关闭';
    if (minutes.length < 2) return '${minutes.first} 分钟';
    return '${minutes.first}-${minutes.last} 分钟';
  }
}

final singleChatRhythmProvider = Provider<SingleChatRhythm>((ref) {
  final rhythm = SingleChatRhythm(ref);
  ref.onDispose(rhythm.stopAll);
  return rhythm;
});
