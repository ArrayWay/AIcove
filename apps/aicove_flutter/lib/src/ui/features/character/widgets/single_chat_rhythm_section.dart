import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../features/chat/conversation_providers.dart';
import '../../../../features/chat/domain/conversation.dart';
import '../../../../features/chat/services/group_director.dart'
    show GroupSettings;
import '../../../../features/chat/services/single_chat_rhythm.dart';
import '../../../../features/settings/app_settings.dart';
import '../../../../ui/shared/widgets/index.dart';

/// 单聊角色的「聊天节奏」面板。
///
/// 群聊那套节奏（成员互相接话 / 主动发起话题 / 后台持续发言）在单聊里同样
/// 成立，只是语义换一下：
/// - 成员互相接话 → **连续追问**：角色说完后自己再补一句，最多 N 层；
/// - 主动发起话题 → 用户很久没说话时角色自己找话题开口；
/// - 后台持续发言 → 离开聊天页后是否仍让角色主动说话。
///
/// 设置存在 `Conversation.groupSettingsJson`，与群聊共用同一份模型和键名。
class SingleChatRhythmSection extends ConsumerStatefulWidget {
  const SingleChatRhythmSection({super.key, required this.conversation});

  final Conversation conversation;

  @override
  ConsumerState<SingleChatRhythmSection> createState() =>
      _SingleChatRhythmSectionState();
}

class _SingleChatRhythmSectionState
    extends ConsumerState<SingleChatRhythmSection> {
  bool _saving = false;

  /// 本地即时状态：开关先跟着手指走，落库在后台完成。
  ///
  /// 之前直接读 `widget.conversation.groupSettingsJson`，而那是父组件传下来的
  /// 旧值——要等 `updateOne` 写完、父组件重建才会变，所以开关看起来「迟钝」。
  GroupSettings? _local;

  /// 打开开关时的默认层数：3 层是「像活人」和「不太烧 token」的折中。
  /// 想要更多层可以点行进去自定义，上限跟着 `_RoundsDialog.maxRounds`。
  static const int _kDefaultFollowUpRounds = 3;

  GroupSettings get _settings =>
      _local ?? GroupSettings.fromJson(widget.conversation.groupSettingsJson);

  @override
  void didUpdateWidget(SingleChatRhythmSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 外部（同步、撤销）改了设置时以外部为准，但别覆盖正在进行的本地编辑。
    if (!_saving &&
        oldWidget.conversation.groupSettingsJson !=
            widget.conversation.groupSettingsJson) {
      _local = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = _settings;
    return MoeSettingsGroup(
      margin: EdgeInsets.zero,
      children: [
        MoeSettingsRow(
          label: '连续追问',
          subtitle: settings.followUpRounds > 0
              ? '角色回完自己再补一句，${_delayLabel(settings.followUpDelaySeconds)}，'
                  '最多 ${settings.followUpRounds} 层'
              : '关闭，每次只回一轮',
          trailingType: MoeSettingsRowTrailing.switchControl,
          switchValue: settings.followUpRounds > 0,
          onSwitchChanged: (v) => _save(
            GroupSettings(
              autonomousEnabled: settings.autonomousEnabled,
              autonomousIntervalMinutes: settings.autonomousIntervalMinutes,
              followUpDelaySeconds: settings.followUpDelaySeconds,
              followUpRounds: v ? _kDefaultFollowUpRounds : 0,
            ),
          ),
          onTap: () => _pickFollowUp(settings),
        ),
        MoeSettingsRow(
          label: '主动发起话题',
          subtitle: settings.autonomousEnabled
              ? '不等你开口，${_intervalLabel(settings.autonomousIntervalMinutes)}自己找话题'
              : '关闭，只在有人说话时才回',
          trailingType: MoeSettingsRowTrailing.switchControl,
          switchValue: settings.autonomousEnabled,
          onSwitchChanged: (v) => _save(
            GroupSettings(
              autonomousEnabled: v,
              autonomousIntervalMinutes: settings.autonomousIntervalMinutes,
              followUpDelaySeconds: settings.followUpDelaySeconds,
              followUpRounds: settings.followUpRounds,
            ),
          ),
          onTap: () => _pickAutonomous(settings),
        ),
        MoeSettingsRow(
          label: '后台持续发言',
          subtitle: settings.backgroundChatEnabled
              ? '离开聊天页后「主动发起话题」继续跑，会持续消耗 token'
              : '关闭时，离开聊天页就暂停「主动发起话题」',
          trailingType: MoeSettingsRowTrailing.switchControl,
          switchValue: settings.backgroundChatEnabled,
          onSwitchChanged: (v) => _setBackgroundChat(settings, v),
          showDivider: false,
        ),
      ],
    );
  }

  Future<void> _pickFollowUp(GroupSettings settings) async {
    final result = await RhythmFollowUpDialog.show(
      context,
      delayTitle: '追问间隔',
      roundsTitle: '追问层数',
      initialDelay: settings.followUpDelaySeconds,
      initialRounds: settings.followUpRounds,
      delayPresets: kFollowUpDelayPresets,
      minAllowed: 1,
      maxAllowed: 600,
      suggestMin: 4,
      suggestMax: 12,
      unit: '秒',
    );
    if (result == null || !mounted) return;
    await _save(
      GroupSettings(
        autonomousEnabled: settings.autonomousEnabled,
        autonomousIntervalMinutes: settings.autonomousIntervalMinutes,
        followUpDelaySeconds: result.delaySeconds,
        followUpRounds: result.rounds,
      ),
    );
  }

  Future<void> _pickAutonomous(GroupSettings settings) async {
    final interval = await _pickRange(
      title: '主动发起话题间隔',
      unit: '分钟',
      current: settings.autonomousIntervalMinutes,
      presets: kAutonomousIntervalPresets,
      minAllowed: 1,
      maxAllowed: 720,
      suggestMin: 2,
      suggestMax: 8,
    );
    if (interval == null || !mounted) return;
    await _save(
      GroupSettings(
        autonomousEnabled: true,
        autonomousIntervalMinutes: interval,
        followUpDelaySeconds: settings.followUpDelaySeconds,
        followUpRounds: settings.followUpRounds,
      ),
    );
  }

  /// 时间区间：预设档位之外还能自己填「最小-最大」。
  Future<List<int>?> _pickRange({
    required String title,
    required String unit,
    required List<int> current,
    required List<List<int>> presets,
    required int minAllowed,
    required int maxAllowed,
    int suggestMin = 1,
    int suggestMax = 4,
  }) {
    return showDialog<List<int>>(
      context: context,
      builder: (dialogContext) => RhythmRangeDialog(
        title: title,
        unit: unit,
        initial: current,
        presets: presets,
        minAllowed: minAllowed,
        maxAllowed: maxAllowed,
        suggestMin: suggestMin,
        suggestMax: suggestMax,
        // 没配过时用建议区间的上界，避免默认变成「固定 4 秒」这种怪值。
        emptyFallback: suggestMax,
      ),
    );
  }

  /// 写回设置，并让单聊节奏服务按新配置重排定时器。
  ///
  /// 顺序很重要：先 `setState` 让开关立刻跟手，再落库和重排定时器。
  /// 反过来做的话，开关要等数据库写完才动，手感就是「延迟很高」。
  Future<void> _save(GroupSettings rhythm) async {
    final base = _settings;
    final merged = base.copyWithRhythm(rhythm);
    setState(() {
      _local = merged;
      _saving = true;
    });
    try {
      final next = widget.conversation.copyWith(
        groupSettingsJson: jsonEncode(merged.toJson()),
        updatedAt: DateTime.now(),
      );
      await ref
          .read(conversationsProvider.notifier)
          .updateOne(widget.conversation.id, (_) => next);
      final appSettings = ref.read(appSettingsProvider).valueOrNull;
      if (appSettings != null) {
        final rhythmService = ref.read(singleChatRhythmProvider);
        if (merged.autonomousEnabled) {
          await rhythmService.startAutonomousLoop(
            conversation: next,
            appSettings: appSettings,
          );
        } else {
          rhythmService.stopAutonomousLoop(next.id);
        }
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// 打开/关闭后台持续发言，并把许可同步给节奏服务。
  Future<void> _setBackgroundChat(GroupSettings settings, bool enabled) async {
    final merged = _settings.copyWithRhythm(
      GroupSettings(
        autonomousEnabled: settings.autonomousEnabled,
        autonomousIntervalMinutes: settings.autonomousIntervalMinutes,
        followUpDelaySeconds: settings.followUpDelaySeconds,
        followUpRounds: settings.followUpRounds,
        backgroundChatEnabled: enabled,
      ),
    );
    setState(() {
      _local = merged;
      _saving = true;
    });
    try {
      final next = widget.conversation.copyWith(
        groupSettingsJson: jsonEncode(merged.toJson()),
        updatedAt: DateTime.now(),
      );
      await ref
          .read(conversationsProvider.notifier)
          .updateOne(widget.conversation.id, (_) => next);
      final appSettings = ref.read(appSettingsProvider).valueOrNull;
      if (appSettings != null) {
        await ref.read(singleChatRhythmProvider).setBackgroundChat(
              conversation: next,
              appSettings: appSettings,
              enabled: enabled,
            );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String _delayLabel(List<int> seconds) => seconds.length > 1
      ? '${seconds.first}-${seconds.last} 秒后追问'
      : '${seconds.isEmpty ? 12 : seconds.first} 秒后追问';

  String _intervalLabel(List<int> minutes) => minutes.length > 1
      ? '每隔 ${minutes.first}-${minutes.last} 分钟'
      : '每隔 ${minutes.isEmpty ? 2 : minutes.first} 分钟';
}

