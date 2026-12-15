library;

import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart';

import '../../../core/app_logger.dart';
import '../../../core/database/database.dart' show GroupMember;
import '../../../core/database/converters/database_converters.dart'
    show MessageConverter;
import '../../../core/database/database_provider.dart';
import '../../auto_reply/data/proactive_planner.dart' show QuietHours;
import '../../context/providers/context_providers.dart'
    show contextSummaryStoreProvider;
import '../../plugins/plugin_providers.dart' show ttsPluginConfigProvider;
import '../../plugins/tts/voice_preset_application.dart'
    show voicePresetApplicationProvider;
import '../../settings/app_settings.dart' show appSettingsProvider;
import '../application/chat_send_use_case.dart';
import '../application/chat_turn_command.dart';
import '../chat_actions.dart' show chatActionsProvider;
import '../chat_layer_providers.dart' show chatSendUseCaseProvider;
import '../conversation_providers.dart'
    show conversationByIdProvider, conversationsProvider;
import '../domain/conversation.dart';
import '../domain/group_activity.dart';
import '../domain/group_speaker_context.dart';
import '../domain/message.dart';
import '../domain/persona_prompt_codec.dart';
import 'group_memory_prompt.dart';

/// 群聊设置（从 Conversation.groupSettingsJson 解析）。
///
/// 一期只读 [maxRoundsPerTrigger] / [maxSpeakersPerRound] / [replyDelaySeconds]，
/// 其余字段先行占位（二期实现模式 B 时再消费）。
class GroupSettings {
  final int maxRoundsPerTrigger;
  final int maxSpeakersPerRound;
  final List<int> replyDelaySeconds;
  final bool autonomousEnabled;
  final List<int> autonomousIntervalMinutes;
  final int autoMaxRounds;
  final int dailyTokenBudget;
  final bool useMemberPresets;
  final bool writeToMemberMemory;

  /// 接话延迟（秒）：一轮发言结束后，其他成员在这个区间内自然接上。
  ///
  /// 这是群聊节奏的核心——真人聊天是「有人说 → 几秒到几十秒后有人接」，
  /// 而不是「等几分钟再来一轮」。分钟级的 autonomousIntervalMinutes
  /// 只负责「很久没人说话时主动开新话题」，不负责回合内的接话。
  final List<int> followUpDelaySeconds;

  /// 每次触发后最多接话几层。
  ///
  /// 1 层 = 用户发一句、成员回一轮就结束（现在的行为，像私聊）；
  /// 2 层 = 成员回完后，相关的人再互相接一句（像群聊）。
  final int followUpRounds;

  /// 旁听模式：用户不参与群聊，只观察 AI 角色之间的互动。
  /// true = 游客/旁听模式（用户消息不触发 AI 回复，仅自主调度运行）；
  /// false = 正常模式（用户消息正常触发群聊回复）。
  final bool spectatorMode;

  const GroupSettings({
    this.maxRoundsPerTrigger = 6,
    this.maxSpeakersPerRound = 3,
    this.replyDelaySeconds = const [1, 4],
    this.autonomousEnabled = true,
    this.autonomousIntervalMinutes = const [1, 3],
    this.autoMaxRounds = 10,
    this.dailyTokenBudget = 200000,
    this.useMemberPresets = false,
    this.writeToMemberMemory = true,
    this.spectatorMode = false,
    this.followUpDelaySeconds = const [3, 10],
    this.followUpRounds = 2,
  });

  factory GroupSettings.fromJson(String? json) {
    if (json == null || json.trim().isEmpty) return const GroupSettings();
    try {
      final map = jsonDecode(json) as Map<String, dynamic>;
      return GroupSettings(
        maxRoundsPerTrigger: (map['maxRoundsPerTrigger'] as num?)?.toInt() ?? 6,
        maxSpeakersPerRound:
            (map['maxSpeakersPerRound'] as num?)?.toInt() ?? 3,
        replyDelaySeconds: switch (map['replyDelaySeconds']) {
          final List l => l.map((e) => (e as num).toInt()).toList(),
          _ => const [1, 4],
        },
        autonomousEnabled: map['autonomousEnabled'] as bool? ?? true,
        autonomousIntervalMinutes: switch (map['autonomousIntervalMinutes']) {
          final List l => l.map((e) => (e as num).toInt()).toList(),
          _ => const [1, 3],
        },
        autoMaxRounds: (map['autoMaxRounds'] as num?)?.toInt() ?? 10,
        dailyTokenBudget: (map['dailyTokenBudget'] as num?)?.toInt() ?? 200000,
        useMemberPresets: map['useMemberPresets'] as bool? ?? false,
        writeToMemberMemory: map['writeToMemberMemory'] as bool? ?? true,
        spectatorMode: map['spectatorMode'] as bool? ?? false,
        followUpDelaySeconds: switch (map['followUpDelaySeconds']) {
          final List l => l.map((e) => (e as num).toInt()).toList(),
          _ => const [3, 10],
        },
        followUpRounds: (map['followUpRounds'] as num?)?.toInt() ?? 2,
      );
    } catch (_) {
      return const GroupSettings();
    }
  }

  /// 复制一份设置，只让 [rhythm] 里的节奏字段生效。
  ///
  /// 节奏字段在设置界面上成对出现：开了接话才有接话间隔和层数，关了就
  /// 统一回落到「只回一轮」。群导演里其余字段（回合上限、预算、旁听）
  /// 原样保留，[spectatorMode] 显式传入时覆盖。
  GroupSettings copyWithRhythm(GroupSettings rhythm, {bool? spectatorMode}) =>
      GroupSettings(
        maxRoundsPerTrigger: maxRoundsPerTrigger,
        maxSpeakersPerRound: maxSpeakersPerRound,
        replyDelaySeconds: replyDelaySeconds,
        autonomousEnabled: rhythm.autonomousEnabled,
        autonomousIntervalMinutes: rhythm.autonomousIntervalMinutes,
        autoMaxRounds: autoMaxRounds,
        dailyTokenBudget: dailyTokenBudget,
        useMemberPresets: useMemberPresets,
        writeToMemberMemory: writeToMemberMemory,
        spectatorMode: spectatorMode ?? this.spectatorMode,
        followUpDelaySeconds: rhythm.followUpRounds > 0
            ? rhythm.followUpDelaySeconds
            : const [],
        followUpRounds: rhythm.followUpRounds,
      );

  /// 序列化为 groupSettingsJson；未写过的字段在下次 fromJson 时取默认值。
  Map<String, dynamic> toJson() => <String, dynamic>{
        'maxRoundsPerTrigger': maxRoundsPerTrigger,
        'maxSpeakersPerRound': maxSpeakersPerRound,
        'replyDelaySeconds': replyDelaySeconds,
        'autonomousEnabled': autonomousEnabled,
        'autonomousIntervalMinutes': autonomousIntervalMinutes,
        'autoMaxRounds': autoMaxRounds,
        'dailyTokenBudget': dailyTokenBudget,
        'useMemberPresets': useMemberPresets,
        'writeToMemberMemory': writeToMemberMemory,
        'spectatorMode': spectatorMode,
        'followUpDelaySeconds': followUpDelaySeconds,
        'followUpRounds': followUpRounds,
      };

  /// 兼容旧群聊：早期创建的群把 `[3, 8]` 当成「分钟」写进库，
  /// 在设置界面上它和一分钟级的 `[1, 3]` 表示的是同一档节奏。
  static const legacyAutonomousIntervals = <List<int>>[
    [3, 8],
    [30, 120],
  ];

  /// 随机拟人延迟（replyDelaySeconds[0] ~ replyDelaySeconds[1] 秒）。
  Future<void> simulateHumanDelay(Random random) async {
    if (replyDelaySeconds.length < 2) return;
    final minSec = replyDelaySeconds.first;
    final maxSec = replyDelaySeconds.last;
    if (maxSec <= minSec) {
      await Future.delayed(Duration(seconds: minSec));
      return;
    }
    final delay = minSec + random.nextInt(maxSec - minSec + 1);
    await Future.delayed(Duration(seconds: delay));
  }
}

/// 主动发起话题的间隔档位（分钟）。
///
/// 群设置界面和建群默认值共用这一份，避免两处各写一个魔数区间。
enum AutonomousInterval {
  fast([1, 3]),
  relaxed([5, 15]),
  slow([15, 45]);

  const AutonomousInterval(this.minutes);

  /// 区间上下限（分钟）。
  final List<int> minutes;

  /// 找出与已存配置对应的档位；早期建群写入的 `[3, 8]`、
  /// `[30, 120]` 这类旧区间统一落到「最快」档。
  static AutonomousInterval match(List<int> stored) {
    if (stored.length > 1 &&
        !GroupSettings.legacyAutonomousIntervals.any(
          (legacy) => legacy.first == stored.first && legacy.last == stored.last,
        )) {
      for (final value in values) {
        if (value.minutes.first == stored.first &&
            value.minutes.last == stored.last) {
          return value;
        }
      }
    }
    return fast;
  }

  String get label => '${minutes.first}-${minutes.last} 分钟';
}

/// 单条调度计划：谁发言、为什么发言、做什么类型活动。
class GroupSpeechPlan {
  final GroupMember member;
  final GroupSpeakerContext speakerContext;

  /// 触发原因：'mention'（@必答）、'interjection'（概率插话）、'manual'（手动点名）、
  /// 'autonomous'（自主聊天）、'followUp'（回合内接话）。
  final String reason;

  /// 活动类型：决定 AI 发言时的多模态引导。
  /// - text：普通文本发言（默认）
  /// - image：引导 AI 生图（在 userMessage 中注入生图指令）
  /// - sticker：引导 AI 发表情包
  /// - voice：引导 AI 发语音消息
  /// - call：引导 AI 发起通话
  final GroupActivityType activityType;

  /// 活动类型是否已由调度方明确指派。
  ///
  /// 自主聊天按频率逐项采样后写入 [activityType]，那就是定论；
  /// @/插话/接话/手动点名只决定「谁说话」，活动类型留给执行阶段
  /// 按该成员的频率现采，否则这些路径会被钉死在纯文本。
  final bool explicitActivityType;

  const GroupSpeechPlan({
    required this.member,
    required this.speakerContext,
    required this.reason,
    this.activityType = GroupActivityType.text,
    this.explicitActivityType = false,
  });
}

/// GroupDirector 调度结果。
class GroupDirectorResult {
  /// 成功完成的发言计划。
  final List<GroupSpeechPlan> completed;

  /// 因队列被中断（用户新消息）而跳过的计划。
  final List<GroupSpeechPlan> skipped;

  /// 执行中发生的错误（不中断后续成员）。
  final List<String> errors;

  const GroupDirectorResult({
    required this.completed,
    required this.skipped,
    required this.errors,
  });

  bool get isSuccess => errors.isEmpty && completed.isNotEmpty;
}

/// 群聊调度器（设计文档 §四）。
///
/// 职责：
/// - **模式 A（用户消息触发）**：解析 @必答成员 → 概率插话候选 → 按序串行生成。
/// - **模式 B（自主聊天）**：按 autonomousIntervalMinutes(30-120min) 随机间隔触发，
///   上限 autoMaxRounds(10) 轮/次，夜间免打扰，用户消息中断当前自主轮次。
/// - **模式 C（手动点名）**：按指定成员或全员轮流触发。
/// - **每群一个串行队列**（单 in-flight）。Director 生成中用户发新消息：
///   当前发言完成后排空队列（后续计划标记为 skipped）。
/// - 每轮上下文重新从 DB 读（宪法要求）。
class GroupDirector {
  GroupDirector(this._ref, this._sendUseCase);

  final Ref _ref;
  final ChatSendUseCase _sendUseCase;
  final Random _random = Random();

  static const _logTag = 'GroupDirector';

  /// 每群的串行队列：groupId → 是否正在执行。
  final Map<String, bool> _inFlight = {};

  /// 排队等待队列空闲的接话请求：groupId → 完成信号。
  final Map<String, Completer<void>> _idleWaiters = {};

  /// 每群的取消令牌：groupId → 是否有新消息打断了当前队列。
  final Map<String, bool> _cancelled = {};

  /// 每群当前发言者：groupId → 成员显示名（供 UI "who is typing" 指示器）。
  /// null = 队列空闲；非 null = 正在生成该成员的发言。
  final Map<String, String?> _inFlightSpeaker = {};

  /// 每群的自主调度定时器：groupId → Timer。
  /// 定时器到期后触发一轮自主聊天。
  final Map<String, Timer> _autonomousTimers = {};

  /// 每群的接话定时器：groupId → Timer。
  /// 一轮发言结束后的几秒内触发，让相关成员自然接话。
  final Map<String, Timer> _followUpTimers = {};

  /// 模式 A：用户消息触发的群聊调度。
  ///
  /// [groupConv] 必须是 kind='group' 的 Conversation。
  /// [userMessage] 是用户刚发送的消息（已落库）。
  /// [executionOptions] 是执行选项（与正常发送一致）。
  ///
  /// 流程：
  /// 1. 加载群成员（非 muted）
  /// 2. 解析 @提及 → 必答成员列表（按 sortOrder 排序）
  /// 3. 计算概率插话候选（p = talkativeness × 相关度，相关度暂用 0.5 基线）
  /// 4. 合并候选，限制 maxSpeakersPerRound
  /// 5. 串行执行每个成员的发言（带 1-4s 拟人延迟）
  /// 6. @-链上限 maxRoundsPerTrigger 轮
  Future<GroupDirectorResult> dispatchOnUserMessage({
    required Conversation groupConv,
    required Message userMessage,
    required ChatTurnExecutionOptions executionOptions,
  }) async {
    final groupId = groupConv.id;
    final settings = GroupSettings.fromJson(groupConv.groupSettingsJson);

    // 旁听模式：用户消息不触发 AI 回复，仅自主调度运行
    if (settings.spectatorMode) {
      AppLogger.info(_logTag, '旁听模式，用户消息不触发群聊回复',
          metadata: {'groupId': groupId});
      return const GroupDirectorResult(
        completed: [],
        skipped: [],
        errors: [],
      );
    }

    // 加载成员
    final members = await _loadGroupMembers(groupId);
    if (members.isEmpty) {
      return const GroupDirectorResult(
        completed: [],
        skipped: [],
        errors: ['群内没有可用成员'],
      );
    }

    // 解析 @提及（先加载显示名以支持 @显示名 匹配）
    final displayNameMap = await _loadDisplayNames(members);
    _populateDisplayNameCache(members, displayNameMap);
    // 相关度判定需要成员的人设关键词，没有它就退化成固定的随机插话
    await _prepareRelevanceMaterials(members, displayNameMap);
    final mentionedIds = _parseMentions(userMessage.content, members);
    final mentionMembers = members
        .where((m) => mentionedIds.contains(m.characterId))
        .toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    // 概率插话候选：未被 @ 的成员按 talkativeness × 相关度 概率参与。
    // 相关度来自真实的话题命中（名字/人设关键词/兴趣），不再是固定基线：
    // 固定基线会让「和谁都有关」与「和谁都无关」在调度上完全等价，
    // 群聊就退化成「只有一个角色接话」的单聊。
    final nonMentioned = members.where(
      (m) => !mentionedIds.contains(m.characterId) && !m.muted,
    );
    final relevanceScores = <String, double>{
      for (final member in nonMentioned)
        member.characterId: _estimateRelevance(
          userMessage.content,
          member,
          displayNameMap: displayNameMap,
        ),
    };
    final topRelevance =
        relevanceScores.values.fold<double>(0, (a, b) => a > b ? a : b);
    final interjectionCandidates = <GroupMember>[];
    // 相关度最高的那位保底开口：群聊得有人接第一句，
    // 「所有人都没掷中骰子」等于用户发完消息石沉大海，只能靠 @ 才有人答。
    String? frontRunnerId;
    if (nonMentioned.isNotEmpty && topRelevance > 0) {
      frontRunnerId = relevanceScores.entries
          .reduce((a, b) => a.value >= b.value ? a : b)
          .key;
    }
    for (final member in nonMentioned) {
      final relevance = relevanceScores[member.characterId] ?? 0;
      // 与话题强相关的成员保底参与（否则一群人都无动于衷），
      // 其余按 talkativeness × 相关度 概率参与。
      final nearTop =
          topRelevance >= _kHighRelevance && relevance >= topRelevance - 0.15;
      final p = _interjectionProbability(relevance, member.talkativeness);
      final isFrontRunner = member.characterId == frontRunnerId;
      if (isFrontRunner || nearTop || _random.nextDouble() < p) {
        interjectionCandidates.add(member);
      }
    }
    // 相关度高者先开口：第一个人定调，后面的人才有接话的空间。
    interjectionCandidates.sort(
      (a, b) => (relevanceScores[b.characterId] ?? 0)
          .compareTo(relevanceScores[a.characterId] ?? 0),
    );

    // 合并候选：@必答优先，插话随后，限制 maxSpeakersPerRound
    final plans = <GroupSpeechPlan>[];

    for (final member in mentionMembers) {
      plans.add(GroupSpeechPlan(
        member: member,
        speakerContext: GroupSpeakerContext(
          groupId: groupId,
          speakerConversationId: member.characterId,
          speakerDisplayName: displayNameMap[member.characterId] ??
              member.groupNickname ??
              member.characterId,
        ),
        reason: 'mention',
      ));
    }
    for (final member in interjectionCandidates) {
      // maxSpeakersPerRound 只用作「单轮插话上限」，不再截断 @ 必答者；
      // 关键是不要把「和话题都相关的人」砍到只剩一个——那样就不是群聊了。
      if (plans.length >=
          mentionMembers.length + settings.maxSpeakersPerRound) {
        break;
      }
      plans.add(GroupSpeechPlan(
        member: member,
        speakerContext: GroupSpeakerContext(
          groupId: groupId,
          speakerConversationId: member.characterId,
          speakerDisplayName: displayNameMap[member.characterId] ??
              member.groupNickname ??
              member.characterId,
        ),
        reason: 'interjection',
      ));
    }

    if (plans.isEmpty) {
      return const GroupDirectorResult(
        completed: [],
        skipped: [],
        errors: [],
      );
    }

    return _executeQueue(
      groupId: groupId,
      groupConv: groupConv,
      plans: plans,
      settings: settings,
      executionOptions: executionOptions,
      userMessage: userMessage,
    );
  }

  /// 模式 C：手动点名（指定成员或全员轮流）。
  ///
  /// [memberIds] 为 null 时全员轮流（按 sortOrder），否则只触发指定成员。
  Future<GroupDirectorResult> dispatchManual({
    required Conversation groupConv,
    required Message triggerMessage,
    required ChatTurnExecutionOptions executionOptions,
    List<String>? memberIds,
  }) async {
    final groupId = groupConv.id;
    final settings = GroupSettings.fromJson(groupConv.groupSettingsJson);

    var members = await _loadGroupMembers(groupId);
    if (memberIds != null) {
      final idSet = memberIds.toSet();
      members = members.where((m) => idSet.contains(m.characterId)).toList();
    }
    if (members.isEmpty) {
      return const GroupDirectorResult(
        completed: [],
        skipped: [],
        errors: ['没有匹配的成员'],
      );
    }

    final displayNameMap = await _loadDisplayNames(members);
    _populateDisplayNameCache(members, displayNameMap);
    final plans = members.map((member) {
      return GroupSpeechPlan(
        member: member,
        speakerContext: GroupSpeakerContext(
          groupId: groupId,
          speakerConversationId: member.characterId,
          speakerDisplayName: displayNameMap[member.characterId] ??
              member.groupNickname ??
              member.characterId,
        ),
        reason: 'manual',
      );
    }).toList();

    return _executeQueue(
      groupId: groupId,
      groupConv: groupConv,
      plans: plans,
      settings: settings,
      executionOptions: executionOptions,
      userMessage: triggerMessage,
    );
  }

  /// 标记群队列取消：当前发言完成后排空剩余计划。
  /// 同时会停止自主调度定时器（用户消息中断自主轮次）。
  void cancelGroup(String groupId) {
    _cancelled[groupId] = true;
    // 用户发消息时停止当前自主轮次，但保留定时器（下一轮自主会照常触发）。
    // 待触发的接话必须取消：用户刚开口，成员不该抢着说上一轮的旧话题。
    _followUpTimers.remove(groupId)?.cancel();
  }

  // ────────────────────────────────────────────────────────────────
  // 模式 B：自主聊天
  // ────────────────────────────────────────────────────────────────

  /// 启动群的自主聊天循环。
  ///
  /// 前置条件：`GroupSettings.autonomousEnabled == true`。
  /// 流程：
  /// 1. 立即触发第一轮自主聊天
  /// 2. 每轮结束后，按 autonomousIntervalMinutes[0]~[1] 随机间隔注册下一轮
  /// 3. 每轮上限 autoMaxRounds 个成员发言
  /// 4. 夜间免打扰时段内不触发，延后到 quiet hours 结束
  /// 5. 用户消息中断当前自主轮次（cancelGroup），但不停止循环
  void startAutonomousLoop({
    required Conversation groupConv,
    required ChatTurnExecutionOptions executionOptions,
  }) async {
    final groupId = groupConv.id;
    final settings = GroupSettings.fromJson(groupConv.groupSettingsJson);

    if (!settings.autonomousEnabled) {
      AppLogger.info(_logTag, '自主聊天未启用，跳过 startAutonomousLoop',
          metadata: {'groupId': groupId});
      return;
    }

    // 如果已有定时器在运行，不重复启动
    if (_autonomousTimers.containsKey(groupId)) {
      AppLogger.info(_logTag, '自主聊天循环已在运行', metadata: {'groupId': groupId});
      return;
    }

    AppLogger.info(_logTag, '启动自主聊天循环', metadata: {
      'groupId': groupId,
      'interval': '${settings.autonomousIntervalMinutes[0]}-'
          '${settings.autonomousIntervalMinutes.last}min',
      'maxRounds': settings.autoMaxRounds,
    });

    // 立即触发第一轮
    await _runAutonomousRound(
      groupId: groupId,
      groupConv: groupConv,
      settings: settings,
      executionOptions: executionOptions,
    );
  }

  /// 停止群的自主聊天循环（取消定时器）。
  void stopAutonomousLoop(String groupId) {
    final timer = _autonomousTimers.remove(groupId);
    timer?.cancel();
    AppLogger.info(_logTag, '停止自主聊天循环', metadata: {'groupId': groupId});
  }

  /// 停止所有群的自主聊天循环。
  void stopAllAutonomous() {
    for (final entry in _autonomousTimers.entries) {
      entry.value.cancel();
      AppLogger.info(_logTag, '停止自主聊天循环', metadata: {'groupId': entry.key});
    }
    _autonomousTimers.clear();
    for (final timer in _followUpTimers.values) {
      timer.cancel();
    }
    _followUpTimers.clear();
  }

  /// 检查当前是否在群的自主聊天循环中。
  bool isAutonomousActive(String groupId) =>
      _autonomousTimers.containsKey(groupId);

  /// 获取群当前发言者显示名（供 UI "who is typing" 指示器）。
  /// 返回 null 表示队列空闲。
  String? currentSpeaker(String groupId) => _inFlightSpeaker[groupId];

  /// 执行一轮自主聊天，完成后注册下一轮定时器。
  Future<void> _runAutonomousRound({
    required String groupId,
    required Conversation groupConv,
    required GroupSettings settings,
    required ChatTurnExecutionOptions executionOptions,
  }) async {
    // 夜间免打扰检查
    final quietHours = await _resolveQuietHours();
    final now = DateTime.now();
    if (quietHours.enabled && quietHours.contains(now)) {
      final nextEnd = quietHours.nextEnd(now);
      final delay = nextEnd.difference(now);
      AppLogger.info(_logTag, '夜间免打扰，延后自主聊天', metadata: {
        'groupId': groupId,
        'nextEnd': nextEnd.toIso8601String(),
        'delayMinutes': delay.inMinutes,
      });
      _scheduleNextAutonomousRound(
        groupId: groupId,
        groupConv: groupConv,
        settings: settings,
        executionOptions: executionOptions,
        delay: delay,
      );
      return;
    }

    // 日预算检查（P1 任务 4 将扩展为完整预算服务）
    // 当前只做简单检查：如果日预算 <= 0 则跳过
    if (settings.dailyTokenBudget <= 0) {
      AppLogger.info(_logTag, '日预算耗尽，跳过自主聊天', metadata: {'groupId': groupId});
      _scheduleNextAutonomousRound(
        groupId: groupId,
        groupConv: groupConv,
        settings: settings,
        executionOptions: executionOptions,
        delay: _randomAutonomousDelay(settings),
      );
      return;
    }

    // 加载成员并构建计划
    final members = await _loadGroupMembers(groupId);
    if (members.isEmpty) {
      AppLogger.warning(_logTag, '群内无成员，跳过自主聊天',
          metadata: {'groupId': groupId});
      _scheduleNextAutonomousRound(
        groupId: groupId,
        groupConv: groupConv,
        settings: settings,
        executionOptions: executionOptions,
        delay: _randomAutonomousDelay(settings),
      );
      return;
    }

    final displayNameMap = await _loadDisplayNames(members);
    _populateDisplayNameCache(members, displayNameMap);

    // 自主模式：每个成员按多模态活动频率独立采样
    // 每轮最多 autoMaxRounds 个成员发言
    final candidates = <GroupSpeechPlan>[];
    for (final member in members) {
      // 读取成员的多模态活动频率（activityRatesJson 优先，回退 talkativeness）
      final rates = await _resolveActivityRatesAsync(groupId, member);

      // 对每种活动类型独立采样：概率 > 0 且命中则生成一条计划
      // 一个成员一轮可以产生多条计划（不同活动类型），但受 autoMaxRounds 总上限约束
      final types = rates.activeTypes;
      for (final type in types) {
        if (candidates.length >= settings.autoMaxRounds) break;
        final rate = rates.rateOf(type);
        if (_random.nextDouble() < rate) {
          candidates.add(GroupSpeechPlan(
            member: member,
            speakerContext: GroupSpeakerContext(
              groupId: groupId,
              speakerConversationId: member.characterId,
              speakerDisplayName: displayNameMap[member.characterId] ??
                  member.groupNickname ??
                  member.characterId,
            ),
            reason: 'autonomous',
            activityType: type,
            explicitActivityType: true,
          ));
        }
      }
      if (candidates.length >= settings.autoMaxRounds) break;
    }

    if (candidates.isEmpty) {
      AppLogger.info(_logTag, '本轮自主聊天无候选发言者',
          metadata: {'groupId': groupId});
    } else {
      // 使用一条合成的"触发消息"（自主模式下无用户消息）
      // 用最后一条群消息作为上下文锚点
      final triggerMessage = await _getLastGroupMessage(groupId);

      final result = await _executeQueue(
        groupId: groupId,
        groupConv: groupConv,
        plans: candidates,
        settings: settings,
        executionOptions: executionOptions,
        userMessage: triggerMessage,
      );

      AppLogger.info(_logTag, '自主聊天轮次完成', metadata: {
        'groupId': groupId,
        'completed': result.completed.length,
        'skipped': result.skipped.length,
        'errors': result.errors.length,
      });
    }

    // 注册下一轮
    _scheduleNextAutonomousRound(
      groupId: groupId,
      groupConv: groupConv,
      settings: settings,
      executionOptions: executionOptions,
      delay: _randomAutonomousDelay(settings),
    );
  }

  /// 注册下一轮自主聊天的定时器。
  void _scheduleNextAutonomousRound({
    required String groupId,
    required Conversation groupConv,
    required GroupSettings settings,
    required ChatTurnExecutionOptions executionOptions,
    required Duration delay,
  }) {
    // 取消旧定时器（如果有）
    _autonomousTimers[groupId]?.cancel();

    _autonomousTimers[groupId] = Timer(delay, () {
      _runAutonomousRound(
        groupId: groupId,
        groupConv: groupConv,
        settings: settings,
        executionOptions: executionOptions,
      );
    });

    AppLogger.info(_logTag, '注册下一轮自主聊天', metadata: {
      'groupId': groupId,
      'delaySeconds': delay.inSeconds,
    });
  }

  /// 把当前生效的自主聊天节奏写回群设置，让定时器立刻按新间隔重排。
  ///
  /// 已经注册好的 [Timer] 带着旧间隔，只改库里的 json 不会生效；
  /// 所以这里取消它，并按新间隔重新注册一次（不立即触发一轮）。
  Future<void> applyAutonomousSettings({
    required String groupId,
    required GroupSettings settings,
  }) async {
    _autonomousTimers.remove(groupId)?.cancel();
    if (!settings.autonomousEnabled) {
      AppLogger.info(_logTag, '自主聊天已关闭，停止定时器',
          metadata: {'groupId': groupId});
      return;
    }
    final conversations = await _ref.read(conversationsProvider.future);
    final groupConv =
        conversations.where((c) => c.id == groupId).firstOrNull;
    final appSettings = await _ref.read(appSettingsProvider.future);
    if (groupConv == null) return;
    _scheduleNextAutonomousRound(
      groupId: groupId,
      groupConv: groupConv,
      settings: settings,
      executionOptions: _ref
          .read(chatActionsProvider)
          .groupAutonomousExecutionOptions(
            groupConv: groupConv,
            settings: appSettings,
          ),
      delay: _randomAutonomousDelay(settings),
    );
  }

  /// 从 autonomousIntervalMinutes 生成随机延迟。
  ///
  /// 秒级区间（下限 < 1 分钟）按秒计，让「主动开个新话题」也能发生在一轮
  /// 对话里，而不是非得等上几分钟；上界仍按分钟换算。
  Duration _randomAutonomousDelay(GroupSettings settings) {
    final min = settings.autonomousIntervalMinutes.isNotEmpty
        ? settings.autonomousIntervalMinutes.first
        : 1;
    final max = settings.autonomousIntervalMinutes.length > 1
        ? settings.autonomousIntervalMinutes.last
        : 3;
    if (min < 1) {
      final upper = max * 60;
      if (upper <= 0) return const Duration(seconds: 30);
      return Duration(seconds: _random.nextInt(upper) + 1);
    }
    if (max <= min) return Duration(minutes: min);
    return Duration(minutes: min + _random.nextInt(max - min + 1));
  }

  /// 解析当前 quiet hours 设置。
  Future<QuietHours> _resolveQuietHours() async {
    try {
      final appSettings =
          await _ref.read(appSettingsProvider.future);
      final autoReply = appSettings.autoReplySettings;
      return QuietHours.parse(
        enabled: autoReply.quietHoursEnabled,
        start: autoReply.quietHoursStart,
        end: autoReply.quietHoursEnd,
      );
    } catch (_) {
      return const QuietHours.disabled();
    }
  }

  /// 获取群内最后一条消息（作为自主聊天的上下文锚点）。
  Future<Message> _getLastGroupMessage(String groupId) async {
    try {
      final repo = _ref.read(messageRepositoryProvider);
      final messages = await repo.getByConversation(
        groupId,
        limit: 1,
      );
      // repo 返回 drift 行，转成 domain Message 再返回。
      if (messages.isNotEmpty) {
        return MessageConverter.fromDb(messages.last);
      }
    } catch (_) {}
    // 兜底：返回一条空消息
    return Message(
      id: 'autonomous-trigger-${DateTime.now().millisecondsSinceEpoch}',
      role: 'user',
      content: '',
      createdAt: DateTime.now(),
    );
  }

  /// 把成员在群内的最新发言写入成员自己的 context_summary。
  ///
  /// 设计文档 §七 writeToMemberMemory：成员发言后，把发言内容作为
  /// 一条 kind='group_memory' 的摘要写入成员 conversation（characterId），
  /// 让成员在后续一对一对话中能回忆起群内发言。
  Future<void> _writeMemberMemory({
    required String groupId,
    required GroupMember member,
    required String speakerName,
  }) async {
    try {
      final repo = _ref.read(conversationRepositoryProvider);
      final msgRepo = _ref.read(messageRepositoryProvider);

      // 取成员在群内最新一条发言（senderId == member.characterId）。
      // getByConversation 返回 DESC（最新在前），取第一条匹配即最新发言。
      final messages = await msgRepo.getByConversation(groupId, limit: 20);
      final latest = [
        for (final row in messages) MessageConverter.fromDb(row),
      ].firstWhere(
        (m) => m.role == 'assistant' && m.senderId == member.characterId,
        orElse: () => Message(
          id: '',
          role: 'assistant',
          content: '',
          createdAt: DateTime.now(),
        ),
      );
      if (latest.content.trim().isEmpty) return;

      final now = DateTime.now();
      final summaryId =
          'group-memory-${member.characterId}-${latest.id}';
      // source_ids 必须是 JSON 数组（context_summaries 表的读取方按数组解码）。
      // 早期版本误把单个字符串直接 jsonEncode，产出 "raw_msg_x" 而非
      // ["raw_msg_x"]，导致备份校验与导入失败；这里必须包成数组。
      final sourceIds = jsonEncode([latest.sourceMessageIdOrSelf]);

      await repo.saveContextSummary({
        'id': summaryId,
        'owner_id': member.characterId,
        'kind': 'group_memory',
        'boundary_id': latest.id,
        'topic_boundary': latest.id,
        'summary':
            '[群聊记忆] $speakerName 在群内发言：${latest.displayText}',
        'source_ids': sourceIds,
        'source_digest': '',
        'created_at': now.millisecondsSinceEpoch,
      });

      // 增长控制：只保留最近 N 条群聊记忆，防止 context_summaries 无限膨胀。
      await _trimMemberGroupMemories(member.characterId);

      AppLogger.info(_logTag, '写入成员记忆', metadata: {
        'groupId': groupId,
        'memberId': member.characterId,
        'summaryId': summaryId,
      });
    } catch (error) {
      AppLogger.warning(_logTag, '写入成员记忆失败',
          metadata: {'memberId': member.characterId, 'error': '$error'});
    }
  }

  /// 成员群聊记忆的保留上限：一个角色最多积累多少条群聊发言记录。
  ///
  /// 注入端只取最近 [kGroupMemoryInjectLimit] 条（20），留 3 倍余量
  /// 供用户在摘要历史里翻旧账，超出部分写入时即清理。
  static const _memberGroupMemoryKeep = 60;

  /// 清理成员的旧群聊记忆，只保留最近 [_memberGroupMemoryKeep] 条。
  ///
  /// 独立 try-catch：清理失败不影响记忆写入（下次写入会再试）。
  Future<void> _trimMemberGroupMemories(String characterId) async {
    try {
      final store = asGroupMemoryStore(
        _ref.read(contextSummaryStoreProvider),
      );
      if (store == null) return;
      final removed = await store.trimGroupMemories(
        characterId,
        keep: _memberGroupMemoryKeep,
      );
      if (removed > 0) {
        AppLogger.info(_logTag, '清理超额群聊记忆', metadata: {
          'memberId': characterId,
          'removed': removed,
          'kept': _memberGroupMemoryKeep,
        });
      }
    } catch (error) {
      AppLogger.warning(
        _logTag,
        '清理群聊记忆失败，下次写入时重试',
        metadata: {
          'memberId': characterId,
          'errorType': error.runtimeType.toString(),
        },
      );
    }
  }

  /// 串行执行队列。
  Future<GroupDirectorResult> _executeQueue({
    required String groupId,
    required Conversation groupConv,
    required List<GroupSpeechPlan> plans,
    required GroupSettings settings,
    required ChatTurnExecutionOptions executionOptions,
    required Message userMessage,
    int followUpDepth = 0,
  }) async {
    // 等待队列空闲（串行）：用 Completer 挂起，不要 100ms 轮询，
    // 否则每个接话请求都要白白多等最多一个轮询周期才排队。
    while (_inFlight[groupId] == true) {
      final pending = _idleWaiters.putIfAbsent(groupId, Completer.new);
      await pending.future;
    }
    _inFlight[groupId] = true;
    _cancelled[groupId] = false;

    final completed = <GroupSpeechPlan>[];
    final skipped = <GroupSpeechPlan>[];
    final errors = <String>[];
    var round = 0;
    // _cancelled 在 finally 里会被清空，接话必须改看这个本地标记：
    // 用户在接话等待期间发了消息，cancelGroup 会把它置为 true。
    var interrupted = false;

    try {
      for (final plan in plans) {
        // 检查取消
        if (_cancelled[groupId] == true) {
          skipped.add(plan);
          continue;
        }
        if (round >= settings.maxRoundsPerTrigger) {
          skipped.add(plan);
          continue;
        }

        // 拟人延迟只用于成员之间：第一个开口的人不该让用户干等 1-4 秒，
        // 那几秒是「回复慢」体感的主要来源。后面的成员才需要打字间隔。
        if (round > 0) {
          await settings.simulateHumanDelay(_random);

          // 再次检查取消（延迟期间可能被中断）
          if (_cancelled[groupId] == true) {
            skipped.add(plan);
            continue;
          }
        }

        // 标记当前发言者（供 UI "who is typing" 指示器）
        _inFlightSpeaker[groupId] =
            plan.speakerContext.speakerDisplayName;

        try {
          // @/插话/接话这些计划本身只带人，不带活动类型；在这里按成员频率
          // 现采一次，否则用户触发的所有轮次都会被钉死在纯文本，
          // 语音、表情包、生图永远轮不到。
          final activityType = plan.explicitActivityType
              ? plan.activityType
              : await _sampleActivityType(groupId, plan.member, settings);
          // 根据活动类型构造引导文本（多模态自主活动）
          final activityPrompt = _buildActivityPrompt(activityType);
          final effectiveContent = userMessage.content.trim().isEmpty
              ? activityPrompt
              : '${userMessage.content}\n$activityPrompt';

          // 每轮上下文重新从 DB 读（宪法要求）：executeTurn 内部本来就会
          // 按发言者重建一次历史，这里再读一遍纯属白跑一次全量 IO。
          final command = ChatTurnCommand.streaming(
            conversation: groupConv,
            userMessage: userMessage.copyWith(content: effectiveContent),
            sessionId: '$groupId-director-$round',
            apiText: effectiveContent,
            traceContext: null,
            speaker: plan.speakerContext,
          );

          await _sendUseCase.executeTurn(
            command: command,
            options: executionOptions,
          );
          completed.add(plan);
          round++;

          // 成员记忆写入：把发言摘要写入成员自己的 conversation
          // 作为 context_summary，让成员在后续一对一对话中"记得"群内发言。
          if (settings.writeToMemberMemory) {
            await _writeMemberMemory(
              groupId: groupId,
              member: plan.member,
              speakerName: plan.speakerContext.speakerDisplayName,
            );
          }
        } catch (error) {
          AppLogger.warning(
            _logTag,
            '成员发言失败，跳过继续下一个',
            metadata: {
              'groupId': groupId,
              'speaker': plan.speakerContext.speakerDisplayName,
              'reason': plan.reason,
              'errorType': error.runtimeType.toString(),
            },
          );
          errors.add(
            '${plan.speakerContext.speakerDisplayName}: ${error.runtimeType}',
          );
          round++;
        }
      }
    } finally {
      _inFlight[groupId] = false;
      _inFlightSpeaker[groupId] = null;
      if (_cancelled[groupId] == true) interrupted = true;
      _cancelled.remove(groupId);
      _idleWaiters.remove(groupId)?.complete();
    }

    final result = GroupDirectorResult(
      completed: completed,
      skipped: skipped,
      errors: errors,
    );

    // 一轮说完不等于话题结束：相关但没轮到的人应当在几秒内接上，
    // 而不是等下一个分钟级定时器。这就是「群聊」和「轮流单聊」的分界。
    if (followUpDepth < settings.followUpRounds &&
        completed.isNotEmpty &&
        !interrupted) {
      _scheduleFollowUp(
        groupId: groupId,
        groupConv: groupConv,
        settings: settings,
        executionOptions: executionOptions,
        plans: plans,
        completed: completed,
        depth: followUpDepth,
        cancelled: () => _cancelled[groupId] == true,
      );
    }

    return result;
  }

  /// 为一轮发言安排「接话」：换一批相关成员在几秒后接着说。
  ///
  /// 与自主聊天（模式 B）的区别：
  /// - 自主聊天是「很久没人说话时主动开新话题」，间隔以分钟计；
  /// - 接话是「刚有人说完，话题还在」的即时延续，间隔以秒计。
  ///
  /// 已经被 @ 或刚说过话的人不重复安排，避免同一个人连续霸屏。
  void _scheduleFollowUp({
    required String groupId,
    required Conversation groupConv,
    required GroupSettings settings,
    required ChatTurnExecutionOptions executionOptions,
    required List<GroupSpeechPlan> plans,
    required List<GroupSpeechPlan> completed,
    required int depth,
    required bool Function() cancelled,
  }) {
    // 一轮接话之后要重新读库拿最新发言，所以延后到事件循环再取样。
    final delay = _randomFollowUpDelay(settings);
    _followUpTimers[groupId]?.cancel();
    _followUpTimers[groupId] = Timer(delay, () async {
      _followUpTimers.remove(groupId);
      if (cancelled()) return;
      if (_inFlight[groupId] == true) return;

      final members = await _loadGroupMembers(groupId);
      if (members.isEmpty) return;

      final displayNameMap = await _loadDisplayNames(members);
      await _prepareRelevanceMaterials(members, displayNameMap);

      // 刚说过的成员本轮不再安排，避免「一个人把话说完」。
      final spokenIds = completed.map((p) => p.member.characterId).toSet();
      final anchorText = completed
          .map((p) => p.speakerContext.speakerDisplayName)
          .join('、');
      final lastMessage = await _getLastGroupMessage(groupId);
      final contextText = '${lastMessage.content} $anchorText'
          .trim();

      final candidates = <GroupMember>[];
      for (final member in members) {
        if (spokenIds.contains(member.characterId)) continue;
        final relevance = _estimateRelevance(
          contextText,
          member,
          displayNameMap: displayNameMap,
        );
        // 接话的门槛比「主动插话」低：话题还热，愿意接的人就该接上。
        final p = relevance >= _kHighRelevance
            ? 1.0
            : member.talkativeness * relevance * 2;
        if (relevance >= _kBaselineRelevance * 2 || _random.nextDouble() < p) {
          candidates.add(member);
        }
      }
      if (candidates.isEmpty) return;

      final followUpPlans = <GroupSpeechPlan>[];
      for (final member in candidates) {
        if (followUpPlans.length >= settings.maxSpeakersPerRound) break;
        followUpPlans.add(GroupSpeechPlan(
          member: member,
          speakerContext: GroupSpeakerContext(
            groupId: groupId,
            speakerConversationId: member.characterId,
            speakerDisplayName: displayNameMap[member.characterId] ??
                member.groupNickname ??
                member.characterId,
          ),
          reason: 'followUp',
        ));
      }
      if (followUpPlans.isEmpty) return;

      AppLogger.info(_logTag, '安排接话', metadata: {
        'groupId': groupId,
        'depth': depth + 1,
        'speakers': followUpPlans
            .map((p) => p.speakerContext.speakerDisplayName)
            .join(','),
      });

      await _executeQueue(
        groupId: groupId,
        groupConv: groupConv,
        plans: followUpPlans,
        settings: settings,
        executionOptions: executionOptions,
        userMessage: lastMessage,
        followUpDepth: depth + 1,
      );
    });
  }

  /// 接话延迟：followUpDelaySeconds[0] ~ [1] 秒。
  Duration _randomFollowUpDelay(GroupSettings settings) {
    final delay = settings.followUpDelaySeconds;
    if (delay.isEmpty) return const Duration(seconds: 12);
    final minSec = delay.first;
    final maxSec = delay.length > 1 ? delay.last : minSec;
    if (maxSec <= minSec) return Duration(seconds: minSec);
    return Duration(seconds: minSec + _random.nextInt(maxSec - minSec + 1));
  }

  /// 加载群成员（非 muted，按 sortOrder 排序）。
  Future<List<GroupMember>> _loadGroupMembers(String groupId) async {
    try {
      final db = _ref.read(databaseProvider);
      return await (db.select(db.groupMembers)
            ..where((t) =>
                t.groupId.equals(groupId) & t.muted.equals(false))
            ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
          .get();
    } catch (error) {
      AppLogger.warning(_logTag, '加载群成员失败', metadata: {
        'groupId': groupId,
        'errorType': error.runtimeType.toString(),
      });
      return [];
    }
  }

  /// 加载成员显示名映射。
  Future<Map<String, String>> _loadDisplayNames(
    List<GroupMember> members,
  ) async {
    final repo = _ref.read(conversationRepositoryProvider);
    final names = <String, String>{};
    for (final member in members) {
      final nickname = member.groupNickname?.trim();
      if (nickname != null && nickname.isNotEmpty) {
        names[member.characterId] = nickname;
        continue;
      }
      try {
        final conv = await repo.getById(member.characterId);
        final displayName = conv?.displayName.trim();
        if (displayName != null && displayName.isNotEmpty) {
          names[member.characterId] = displayName;
        } else {
          final title = conv?.title.trim();
          if (title != null && title.isNotEmpty) {
            names[member.characterId] = title;
          } else {
            names[member.characterId] = member.characterId;
          }
        }
      } catch (_) {
        names[member.characterId] = member.characterId;
      }
    }
    return names;
  }

  /// 解析 @提及：从消息文本中提取 @显示名，匹配成员。
  ///
  /// 支持 `@显示名` 和 `@群昵称` 格式。返回匹配到的成员 characterId 集合。
  Set<String> _parseMentions(String text, List<GroupMember> members) {
    final mentioned = <String>{};
    // 构建 name → characterId 映射（大小写不敏感）
    final nameMap = <String, String>{};
    for (final member in members) {
      final names = [
        member.groupNickname,
        ...?_memberDisplayNamesCache[member.characterId],
      ].whereType<String>().where((n) => n.trim().isNotEmpty);
      for (final name in names) {
        nameMap[name.toLowerCase()] = member.characterId;
      }
    }
    // 匹配 @xxx
    final mentionRegex = RegExp(r'@([^\s@，。,.!?！？]+)');
    for (final match in mentionRegex.allMatches(text)) {
      final name = match.group(1)?.toLowerCase();
      if (name != null && nameMap.containsKey(name)) {
        mentioned.add(nameMap[name]!);
      }
    }
    return mentioned;
  }

  /// 成员显示名缓存（_loadDisplayNames 填充，_parseMentions 读取）。
  /// 简单实现：每次 dispatchOnUserMessage 重建。
  final Map<String, List<String>?> _memberDisplayNamesCache = {};

  /// 将显示名填入缓存，供 _parseMentions / _estimateRelevance 使用。
  void _populateDisplayNameCache(
    List<GroupMember> members,
    Map<String, String> displayNameMap,
  ) {
    _memberDisplayNamesCache.clear();
    for (final member in members) {
      final names = <String>[];
      final nickname = member.groupNickname?.trim();
      if (nickname != null && nickname.isNotEmpty) names.add(nickname);
      final displayName = displayNameMap[member.characterId];
      if (displayName != null && displayName.isNotEmpty) names.add(displayName);
      _memberDisplayNamesCache[member.characterId] =
          names.isEmpty ? null : names;
    }
  }

  /// 解析成员的多模态活动频率。
  ///
  /// 优先读取 `activityRatesJson`（GroupMember v29 新列），为空时回退到
  /// `talkativeness`（仅文本）。
  ///
  /// 注意：build_runner 重新生成前，GroupMember 类可能还没有 activityRatesJson
  /// getter。此方法通过运行时查询原始数据库行来获取，不依赖生成代码。
  Future<GroupMemberActivityRates> _resolveActivityRatesAsync(
    String groupId,
    GroupMember member,
  ) async {
    try {
      final db = _ref.read(databaseProvider);
      final rows = await db.customSelect(
        'SELECT activity_rates_json FROM group_members '
        'WHERE group_id = ? AND character_id = ?',
        variables: [Variable.withString(groupId), Variable.withString(member.characterId)],
      ).get();
      if (rows.isNotEmpty) {
        final json = rows.first.readNullable<String>('activity_rates_json');
        if (json != null && json.trim().isNotEmpty) {
          return GroupMemberActivityRates.fromJson(json);
        }
      }
    } catch (_) {
      // 列可能尚未迁移，回退
    }
    return GroupMemberActivityRates.fromTalkativeness(member.talkativeness);
  }

  /// 为用户触发/接话的发言采样一次活动类型。
  ///
  /// 原则：只在「这一轮真的做得到」时才把活动类型交给成员。
  /// - TTS 插件关闭，或该成员凑不出可用音色时，不派 `<tts>` 任务，
  ///   否则模型白白写一轮，插件那边只会记一条「未包含 <tts> 标记」；
  /// - 采样结果里文本与多模态同池竞争，所以大多数轮次仍是���字接话。
  Future<GroupActivityType> _sampleActivityType(
    String groupId,
    GroupMember member,
    GroupSettings settings,
  ) async {
    final rates = await _resolveActivityRatesAsync(groupId, member);
    final picked = rates.pickWeightedType(_random.nextDouble());
    if (picked == null) return GroupActivityType.text;
    if (picked == GroupActivityType.voice && !await _voiceUsable(member)) {
      return GroupActivityType.text;
    }
    return picked;
  }

  /// 该成员这一轮能否真的发出语音。
  ///
  /// 走和发送层同一条解析路径，这样「派了 <tts> 任务却解析不出音色」
  /// 不会发生。成员本人没绑音色时会退到全局默认音色，属正常可用。
  Future<bool> _voiceUsable(GroupMember member) async {
    try {
      if (!_ref.read(ttsPluginConfigProvider).enabled) return false;
      final owner = await _ref.read(
        conversationByIdProvider(member.characterId).future,
      );
      if (owner == null) return false;
      final request = await _ref
          .read(voicePresetApplicationProvider)
          .forRole(owner, allowPlugins: true);
      return request.error == null;
    } catch (_) {
      return false;
    }
  }

  /// 根据活动类型构造多模态引导指令。
  ///
  /// 自主调度时，在触发消息后追加活动引导文本，让 AI 知道本轮应做什么类型活动。
  /// 这些指令不会落库（仅注入到 apiText/userMessage.content 中供模型读取）。
  String _buildActivityPrompt(GroupActivityType type) {
    return switch (type) {
      GroupActivityType.text => '',
      GroupActivityType.image =>
        '（系统提示：本轮请通过 <image> 标签生成一张与当前话题相关的图片来丰富群聊氛围）',
      GroupActivityType.sticker =>
        '（系统提示：本轮请发送一个与当前情绪/话题匹配的表情包，使用 <sticker> 标签）',
      GroupActivityType.voice =>
        '（系统提示：本轮请用 <tts> 标签发送一条语音消息，用你的声音回应群聊）',
      GroupActivityType.call =>
        '（系统提示：本轮请发起一个语音通话邀请，让群友可以加入实时对话）',
    };
  }

  /// 是否算「与话题强相关」的阈值。
  ///
  /// 达到这个分数的成员本轮保底发言，不再靠随机数掷骰子决定。
  static const double _kHighRelevance = 0.75;

  /// 估算消息与成员的相关度（0~1）。
  ///
  /// 只有真的点名到某位成员、或消息里出现该成员的兴趣/身份关键词时才给高分；
  /// 完全不沾边的成员应当接近 0，这样「和谁都相关」和「和谁都不相关」才在
  /// 调度上有区别。相关度越高的成员越可能开口，也越先开口。
  double _estimateRelevance(
    String messageText,
    GroupMember member, {
    Map<String, String> displayNameMap = const {},
  }) {
    final text = messageText.toLowerCase();
    if (text.trim().isEmpty) return 0;

    // 1) 被叫到名字：最强信号。
    final names = <String>{
      ?member.groupNickname,
      ...?_memberDisplayNamesCache[member.characterId],
      ?displayNameMap[member.characterId],
    }.where((n) => n.trim().isNotEmpty);
    for (final name in names) {
      if (text.contains(name.toLowerCase())) return 1.0;
    }

    // 2) 命中了该成员的设定关键词（从人设里抽出来的特征词）。
    var score = 0.0;
    final keywords = _memberKeywords[member.characterId] ?? const <String>[];
    for (final keyword in keywords) {
      if (keyword.isEmpty) continue;
      if (text.contains(keyword.toLowerCase())) {
        score = score > 0.8 ? score : 0.8;
      }
    }
    if (score > 0) return score;

    // 3) 群昵称/设定都没沾边：只给很弱的基线，靠 talkativeness 决定是否插话。
    return _kBaselineRelevance;
  }

  /// 完全没沾边时的相关度基线。
  ///
  /// 它只表示「这人跟当前话题没关系」，不直接当发言概率用：
  /// 发言概率在 [interjectionProbability] 里由 talkativeness 决定，
  /// 两者分开，才能既让无关成员愿意接话、又让相关成员抢在前面。
  static const double _kBaselineRelevance = 0.2;

  /// 插话概率：相关度决定「谁抢答」，talkativeness 决定「谁愿意凑话」。
  double _interjectionProbability(double relevance, double talkativeness) =>
      interjectionProbability(relevance, talkativeness);

  /// 成员人设关键词缓存：characterId → 关键词列表（首次使用时从会话人设提取）。
  final Map<String, List<String>> _memberKeywords = {};

  /// 为群成员准备话题相关度所需的材料（显示名、人设关键词）。
  ///
  /// 人设关键词来自成员自己的会话（名字 + 角色设定里的高频特征词），
  /// 让「聊到音乐时音乐系角色会接话」这种相关性可判定。
  Future<void> _prepareRelevanceMaterials(
    List<GroupMember> members,
    Map<String, String> displayNameMap,
  ) async {
    final repo = _ref.read(conversationRepositoryProvider);
    for (final member in members) {
      if (_memberKeywords.containsKey(member.characterId)) continue;
      try {
        final conv = await repo.getById(member.characterId);
        final persona = PersonaPromptCodec.parse(conv?.personaPrompt ?? '')
            .rolePrompt
            .trim();
        final keywords = <String>{};
        for (final name in <String?>[
          conv?.displayName,
          conv?.title,
          member.groupNickname,
        ]) {
          final trimmed = name?.trim();
          if (trimmed != null && trimmed.length >= 2) keywords.add(trimmed);
        }
        keywords.addAll(_extractPersonaKeywords(persona));
        _memberKeywords[member.characterId] = keywords.toList();
      } catch (_) {
        _memberKeywords[member.characterId] = const [];
      }
    }
  }

  /// 从角色设定里抽特征词。
  ///
  /// 不做分词，只取「看起来像话题标签」的片段：设定里出现的中文 2-4 字词
  /// 由调用方自己给出；这里保守地取「、」「，」「。」分隔的短词与英文单词，
  /// 宁可少几个关键词，也不要把整段人设塞进匹配里导致人人高相关。
  List<String> _extractPersonaKeywords(String persona) {
    if (persona.isEmpty) return const [];
    final keywords = <String>{};
    for (final chunk in persona.split(RegExp(r'[\s，。、；;,.!?！？\[\]【】（）()]+'))) {
      final word = chunk.trim();
      if (word.length < 2 || word.length > 8) continue;
      // 过滤掉明显是句子成分的片段（含数字或纯虚词）
      if (RegExp(r'^[0-9]+$').hasMatch(word)) continue;
      keywords.add(word);
      if (keywords.length >= 24) break;
    }
    return keywords.toList();
  }
}

/// 群成员插话概率：相关度决定「谁抢答」，talkativeness 决定「谁愿意凑话」。
///
/// 旧公式是 `talkativeness × relevance`，在基线相关度 0.2、默认
/// talkativeness 0.5 时只有 10% 概率开口——一屋子人对着用户的话集体沉默，
/// 只能靠 @ 才有人答，群聊退化成「轮流单聊」。
///
/// 现在把 talkativeness 先映射到 [0.25, 0.75] 作为保底意愿，再按相关度向
/// 必答方向插值：完全不沾边的成员也有 25%~75% 概率接话，命中关键词或名字的
/// 成员相关度到顶，直接必答。
///
/// [relevance] 来自 `_estimateRelevance`，取值 0~1。[talkativeness] 为成员
/// 的活动频率（0~1），越高的角色越爱抢话。
@visibleForTesting
double interjectionProbability(double relevance, double talkativeness) {
  const highRelevance = 0.75;
  const baselineRelevance = 0.2;
  if (relevance >= highRelevance) return 1.0;
  final ratio = relevance <= baselineRelevance
      ? 0.0
      : (relevance - baselineRelevance) / (highRelevance - baselineRelevance);
  final base = 0.25 + 0.5 * talkativeness.clamp(0.0, 1.0);
  return base + (1.0 - base) * ratio.clamp(0.0, 1.0);
}

/// GroupDirector Riverpod provider（单例）。
final groupDirectorProvider = Provider<GroupDirector>((ref) {
  final sendUseCase = ref.watch(chatSendUseCaseProvider);
  return GroupDirector(ref, sendUseCase);
});

/// 群自主聊天活跃状态 provider（按 groupId 索引）。
///
/// 返回 true 表示该群正在自主聊天循环中。
/// UI 据此显示"群成员正在自主聊天中..."状态条。
final autonomousActiveProvider =
    StateProvider.family<bool, String>((ref, groupId) {
  final director = ref.watch(groupDirectorProvider);
  return director.isAutonomousActive(groupId);
});

/// 群当前发言者 provider（按 groupId 索引）。
///
/// 返回发言者显示名，null 表示队列空闲。
/// UI 据此显示"谁正在打字..."指示器。
final currentSpeakerProvider =
    StateProvider.family<String?, String>((ref, groupId) {
  final director = ref.watch(groupDirectorProvider);
  return director.currentSpeaker(groupId);
});
