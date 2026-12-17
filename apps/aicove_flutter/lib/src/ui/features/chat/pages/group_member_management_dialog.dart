library;

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/avatar_helper.dart';
import '../../../../features/chat/chat_actions.dart' show chatActionsProvider;
import '../../../../features/chat/domain/conversation.dart';
import '../../../../features/chat/domain/group_activity.dart';
import '../../../../features/chat/conversation_providers.dart';
import '../../../../features/chat/presentation/providers/group_member_roster_provider.dart';
import '../../../../features/chat/presentation/services/group_creation_service.dart';
import '../../../../features/chat/presentation/widgets/composer_model_picker_sheet.dart';
import '../../../../features/chat/services/group_director.dart';
import '../../../../features/settings/app_settings.dart';
import '../../../shared/widgets/sheets/rhythm_editors.dart';

/// 群成员管理对话框：查看/添加/移除/编辑成员。
class GroupMemberManagementDialog extends ConsumerStatefulWidget {
  final String groupId;

  const GroupMemberManagementDialog({
    super.key,
    required this.groupId,
  });

  static Future<void> show(BuildContext context, String groupId) {
    return showDialog(
      context: context,
      builder: (_) => GroupMemberManagementDialog(groupId: groupId),
    );
  }

  @override
  ConsumerState<GroupMemberManagementDialog> createState() =>
      _GroupMemberManagementDialogState();
}

class _GroupMemberManagementDialogState
    extends ConsumerState<GroupMemberManagementDialog> {
  /// 正在保存群设置时为 true，避免连点把中间态写进库。
  bool _savingSettings = false;

  @override
  Widget build(BuildContext context) {
    final rosterAsync = ref.watch(groupMemberRosterProvider(widget.groupId));
    final conversationsAsync = ref.watch(conversationsProvider);
    final allConversations = conversationsAsync.value ?? const <Conversation>[];
    final contacts = allConversations.where((c) => !c.isGroup).toList();
    final groupConv =
        allConversations.where((c) => c.id == widget.groupId).firstOrNull;
    final settings = GroupSettings.fromJson(groupConv?.groupSettingsJson);

    return AlertDialog(
      title: const Text('群成员管理'),
      content: SizedBox(
        width: double.maxFinite,
        child: rosterAsync.when(
          data: (roster) {
            final members = roster.sortedMembers;
            final currentMemberIds = members.map((m) => m.characterId).toSet();
            final availableContacts = contacts
                .where((c) => !currentMemberIds.contains(c.id))
                .toList();

            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (groupConv != null) ...[
                  _buildRhythmSection(settings, groupConv),
                  const Divider(),
                ],
                Text(
                  '当前成员（${members.length}）',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                Flexible(
                  child: SizedBox(
                    height: 200,
                    child: members.isEmpty
                        ? const Center(child: Text('暂无成员'))
                        : ListView.builder(
                            shrinkWrap: true,
                            itemCount: members.length,
                            itemBuilder: (context, index) {
                              final member = members[index];
                              return ListTile(
                                leading: _buildAvatar(
                                  member.avatarUrl,
                                  member.displayName,
                                ),
                                title: Text(member.displayName),
                                subtitle: Text(
                                  [
                                    if (member.hasGroupNickname)
                                      '群昵称: ${member.groupNickname}',
                                    '模型: ${_modelLabel(member)}',
                                  ].join(' · '),
                                ),
                                onTap: () => _editMemberModel(member),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon:
                                          const Icon(Icons.smart_toy_outlined),
                                      tooltip: '成员模型',
                                      onPressed: () => _editMemberModel(member),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.tune,
                                          color: Colors.blue),
                                      tooltip: '活动频率',
                                      onPressed: () =>
                                          _editActivityRates(member),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.remove_circle_outline,
                                          color: Colors.red),
                                      onPressed: () =>
                                          _removeMember(member.characterId),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ),
                const Divider(),
                Text(
                  '可添加（${availableContacts.length}）',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                Flexible(
                  child: SizedBox(
                    height: 150,
                    child: availableContacts.isEmpty
                        ? const Center(child: Text('没有可添加的联系人'))
                        : ListView.builder(
                            shrinkWrap: true,
                            itemCount: availableContacts.length,
                            itemBuilder: (context, index) {
                              final conv = availableContacts[index];
                              return ListTile(
                                leading: _buildAvatar(
                                  conv.avatarUrl ?? conv.characterImage,
                                  conv.displayName,
                                ),
                                title: Text(conv.displayName.isNotEmpty
                                    ? conv.displayName
                                    : conv.title),
                                trailing: IconButton(
                                  icon: const Icon(Icons.add_circle_outline,
                                      color: Colors.green),
                                  onPressed: () => _addMember(conv.id),
                                ),
                              );
                            },
                          ),
                  ),
                ),
              ],
            );
          },
          loading: () => const SizedBox(
            height: 200,
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (error, _) => SizedBox(
            height: 200,
            child: Center(child: Text('加载失败: ${error.runtimeType}')),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('完成'),
        ),
      ],
    );
  }

  Widget _buildAvatar(String? avatarUrl, String displayName) {
    final helper = AvatarHelper(
      avatarUrl: avatarUrl,
      displayName: displayName,
    );
    final provider = helper.getAvatarProvider();
    return CircleAvatar(
      radius: 18,
      backgroundImage: provider,
      child: provider == null
          ? Text(
              displayName.isNotEmpty ? displayName.characters.first : '?',
              style: const TextStyle(fontSize: 14),
            )
          : null,
    );
  }

  Future<void> _removeMember(String characterId) async {
    final roster = ref.read(groupMemberRosterProvider(widget.groupId)).valueOrNull;
    if (roster == null) return;

    final remaining = roster.members.values
        .where((m) => m.characterId != characterId)
        .map((m) => CreateGroupMemberInput(
              conversationId: m.characterId,
              groupNickname: m.groupNickname,
              talkativeness: m.talkativeness,
              cooldownSeconds: m.cooldownSeconds,
              activityRates: m.activityRates,
              isUserRole: m.isUserRole,
            ))
        .toList();

    final service = ref.read(groupCreationServiceProvider);
    await service.updateGroupMembers(
      groupId: widget.groupId,
      members: remaining,
    );
  }

  Future<void> _addMember(String characterId) async {
    final roster = ref.read(groupMemberRosterProvider(widget.groupId)).valueOrNull;
    if (roster == null) return;

    final current = roster.members.values
        .map((m) => CreateGroupMemberInput(
              conversationId: m.characterId,
              groupNickname: m.groupNickname,
              talkativeness: m.talkativeness,
              cooldownSeconds: m.cooldownSeconds,
              activityRates: m.activityRates,
              isUserRole: m.isUserRole,
            ))
        .toList();
    current.add(CreateGroupMemberInput(conversationId: characterId));

    final service = ref.read(groupCreationServiceProvider);
    await service.updateGroupMembers(
      groupId: widget.groupId,
      members: current,
    );
  }

  Widget _buildRhythmSection(GroupSettings settings, Conversation groupConv) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('群聊节奏', style: Theme.of(context).textTheme.titleSmall),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          dense: true,
          value: !settings.spectatorMode,
          onChanged: _savingSettings
              ? null
              : (v) => _saveSettings(
                    groupConv,
                    GroupSettings(
                      autonomousEnabled: settings.autonomousEnabled,
                      autonomousIntervalMinutes:
                          settings.autonomousIntervalMinutes,
                      followUpDelaySeconds: settings.followUpDelaySeconds,
                      followUpRounds: settings.followUpRounds,
                      spectatorMode: !v,
                    ).copyWithRhythm(settings, spectatorMode: !v),
                  ),
          title: const Text('参与对话'),
          subtitle: const Text('关闭后进入旁听模式：只观察角色之间的互动'),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          dense: true,
          title: const Text('成员互相接话'),
          subtitle: Text(
            settings.followUpRounds > 0
                ? '${_delayLabel(settings.followUpDelaySeconds)}，'
                    '最多 ${settings.followUpRounds} 层'
                : '关闭，每次只回一轮',
          ),
          trailing: Switch(
            value: settings.followUpRounds > 0,
            onChanged: _savingSettings
                ? null
                : (v) => _saveSettings(
                      groupConv,
                      GroupSettings(
                        autonomousEnabled: settings.autonomousEnabled,
                        autonomousIntervalMinutes:
                            settings.autonomousIntervalMinutes,
                        followUpDelaySeconds: settings.followUpDelaySeconds,
                        followUpRounds: v ? 3 : 0,
                      ),
                    ),
          ),
          onTap: () => _pickFollowUp(settings, groupConv),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          dense: true,
          title: const Text('主动发起话题'),
          subtitle: Text(
            settings.autonomousEnabled
                ? _intervalLabel(settings.autonomousIntervalMinutes)
                : '关闭，只在有人说话时才回',
          ),
          trailing: Switch(
            value: settings.autonomousEnabled,
            onChanged: _savingSettings
                ? null
                : (v) => _saveSettings(
                      groupConv,
                      GroupSettings(
                        autonomousEnabled: v,
                        autonomousIntervalMinutes:
                            settings.autonomousIntervalMinutes,
                        followUpDelaySeconds: settings.followUpDelaySeconds,
                        followUpRounds: settings.followUpRounds,
                      ),
                    ),
          ),
          onTap: () => _pickAutonomous(settings, groupConv),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            '提示：接话依赖相关度，与话题无关的成员不会硬插话。',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        const Divider(height: 24),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          dense: true,
          value: settings.backgroundChatEnabled,
          onChanged: _savingSettings
              ? null
              : (v) => _setBackgroundChat(groupConv, settings, v),
          title: const Text('后台持续发言'),
          subtitle: Text(
            settings.backgroundChatEnabled
                ? '离开聊天页后成员仍会自己聊天，会持续消耗 token'
                : '关闭时只在打开这个群聊时才会主动发言',
          ),
        ),
      ],
    );
  }

  /// 打开/关闭后台持续发言，并把许可同步给群导演。
  Future<void> _setBackgroundChat(
    Conversation groupConv,
    GroupSettings settings,
    bool enabled,
  ) async {
    if (_savingSettings) return;
    final base = GroupSettings.fromJson(groupConv.groupSettingsJson);
    final merged = base.copyWithRhythm(
      GroupSettings(
        autonomousEnabled: settings.autonomousEnabled,
        autonomousIntervalMinutes: settings.autonomousIntervalMinutes,
        followUpDelaySeconds: settings.followUpDelaySeconds,
        followUpRounds: settings.followUpRounds,
        backgroundChatEnabled: enabled,
      ),
    );
    setState(() => _savingSettings = true);
    try {
      final next = groupConv.copyWith(
        groupSettingsJson: jsonEncode(merged.toJson()),
        updatedAt: DateTime.now(),
      );
      await ref
          .read(conversationsProvider.notifier)
          .updateOne(groupConv.id, (_) => next);
      final appSettings = ref.read(appSettingsProvider).valueOrNull;
      if (appSettings != null) {
        ref.read(groupDirectorProvider).setBackgroundChat(
              groupConv: next,
              executionOptions: ref
                  .read(chatActionsProvider)
                  .groupAutonomousExecutionOptions(
                    groupConv: next,
                    settings: appSettings,
                  ),
              enabled: enabled,
            );
      }
    } finally {
      if (mounted) setState(() => _savingSettings = false);
    }
  }

  /// 选择接话间隔与层数（合并弹窗，一屏同时设置）；取消返回 null。
  Future<void> _pickFollowUp(
    GroupSettings settings,
    Conversation groupConv,
  ) async {
    final result = await RhythmFollowUpDialog.show(
      context,
      delayTitle: '接话间隔',
      roundsTitle: '接话层数',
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
    await _saveSettings(
      groupConv,
      GroupSettings(
        autonomousEnabled: settings.autonomousEnabled,
        autonomousIntervalMinutes: settings.autonomousIntervalMinutes,
        followUpDelaySeconds: result.delaySeconds,
        followUpRounds: result.rounds,
      ),
    );
  }

  /// 选择主动发起话题的间隔；取消返回 null。
  Future<void> _pickAutonomous(
    GroupSettings settings,
    Conversation groupConv,
  ) async {
    final interval = await RhythmRangeDialog.show(
      context,
      title: '主动发起话题间隔',
      unit: '分钟',
      initial: settings.autonomousIntervalMinutes,
      presets: kAutonomousIntervalPresets,
      minAllowed: 1,
      maxAllowed: 720,
      suggestMin: 2,
      suggestMax: 8,
    );
    if (interval == null || !mounted) return;
    await _saveSettings(
      groupConv,
      GroupSettings(
        autonomousEnabled: true,
        autonomousIntervalMinutes: interval,
        followUpDelaySeconds: settings.followUpDelaySeconds,
        followUpRounds: settings.followUpRounds,
      ),
    );
  }

  /// 写回群设置，并让定时器按新间隔重排。
  ///
  /// 只改库里的 json 不会影响已经注册的 [Timer]，所以保存后要通知导演重排；
  /// 关闭主动聊天时它会把定时器直接取消。
  Future<void> _saveSettings(
    Conversation groupConv,
    GroupSettings rhythm,
  ) async {
    if (_savingSettings) return;
    final base = GroupSettings.fromJson(groupConv.groupSettingsJson);
    final merged = base.copyWithRhythm(rhythm);
    setState(() => _savingSettings = true);
    try {
      final next = groupConv.copyWith(
        groupSettingsJson: jsonEncode(merged.toJson()),
        updatedAt: DateTime.now(),
      );
      await ref
          .read(conversationsProvider.notifier)
          .updateOne(groupConv.id, (_) => next);
      await ref.read(groupDirectorProvider).applyAutonomousSettings(
            groupId: groupConv.id,
            settings: merged,
          );
    } finally {
      if (mounted) setState(() => _savingSettings = false);
    }
  }

  String _delayLabel(List<int> seconds) => seconds.length > 1
      ? '${seconds.first}-${seconds.last} 秒后接话'
      : '${seconds.isEmpty ? 12 : seconds.first} 秒后接话';

  String _intervalLabel(List<int> minutes) => minutes.length > 1
      ? '每隔 ${minutes.first}-${minutes.last} 分钟'
      : '每隔 ${minutes.isEmpty ? 2 : minutes.first} 分钟';

  /// 成员当前模型的展示文案：成员自己选过就显示它，否则跟随默认。
  String _modelLabel(GroupMemberInfo member) {
    final settings = ref.read(appSettingsProvider).valueOrNull;
    final modelRef = member.sessionModel;
    if (modelRef == null) return '跟随默认模型';
    if (settings == null) return modelRef;
    if (!settings.modelList.contains(modelRef)) {
      return '原选模型已不可用（跟随默认）';
    }
    return settings.getModelDisplayName(modelRef);
  }

  /// 给单个成员单独配置模型。
  ///
  /// 模型写在成员自己的角色会话上（sessionProvider），群导演在成员发言前
  /// 读取它的模型链，所以这里改完立即对群聊生效，也不需要新增群侧字段。
  Future<void> _editMemberModel(GroupMemberInfo member) async {
    final selection = await showComposerModelPickerSheet(
      context,
      sessionModel: member.sessionModel,
    );
    if (selection == null || !mounted) return;

    await ref
        .read(conversationsProvider.notifier)
        .setConversationModel(member.characterId, selection.modelRef);
    ref.invalidate(groupMemberRosterProvider(widget.groupId));
  }

  /// 编辑成员的多模态活动频率。
  Future<void> _editActivityRates(GroupMemberInfo member) async {
    final rates = await GroupActivityRatesDialog.show(
      context,
      member.displayName,
      member.activityRates,
    );
    if (rates == null) return; // 用户取消

    final roster =
        ref.read(groupMemberRosterProvider(widget.groupId)).valueOrNull;
    if (roster == null) return;

    // 重建成员列表，更新目标成员的频率
    final updated = roster.members.values.map((m) {
      return CreateGroupMemberInput(
        conversationId: m.characterId,
        groupNickname: m.groupNickname,
        talkativeness: m.talkativeness,
        cooldownSeconds: m.cooldownSeconds,
        activityRates: m.characterId == member.characterId
            ? rates
            : m.activityRates,
        isUserRole: m.isUserRole,
      );
    }).toList();

    final service = ref.read(groupCreationServiceProvider);
    await service.updateGroupMembers(
      groupId: widget.groupId,
      members: updated,
    );
  }
}

/// 多模态活动频率编辑对话框。
///
/// 每种活动类型（文本/生图/表情包/语音/通话）有独立的频率滑块（0.0~1.0）。
/// 调节后保存到 group_members.activity_rates_json。
class GroupActivityRatesDialog extends StatefulWidget {
  final String memberName;
  final GroupMemberActivityRates initialRates;

  const GroupActivityRatesDialog({
    super.key,
    required this.memberName,
    required this.initialRates,
  });

  static Future<GroupMemberActivityRates?> show(
    BuildContext context,
    String memberName,
    GroupMemberActivityRates initialRates,
  ) {
    return showDialog<GroupMemberActivityRates>(
      context: context,
      builder: (_) => GroupActivityRatesDialog(
        memberName: memberName,
        initialRates: initialRates,
      ),
    );
  }

  @override
  State<GroupActivityRatesDialog> createState() =>
      _GroupActivityRatesDialogState();
}

class _GroupActivityRatesDialogState extends State<GroupActivityRatesDialog> {
  late double _textRate;
  late double _imageRate;
  late double _stickerRate;
  late double _voiceRate;
  late double _callRate;

  @override
  void initState() {
    super.initState();
    _textRate = widget.initialRates.textRate;
    _imageRate = widget.initialRates.imageRate;
    _stickerRate = widget.initialRates.stickerRate;
    _voiceRate = widget.initialRates.voiceRate;
    _callRate = widget.initialRates.callRate;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('${widget.memberName} 的活动频率'),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildRateSlider(
                label: '文本发言',
                icon: Icons.chat,
                value: _textRate,
                onChanged: (v) => setState(() => _textRate = v),
              ),
              _buildRateSlider(
                label: '生成图片',
                icon: Icons.image,
                value: _imageRate,
                onChanged: (v) => setState(() => _imageRate = v),
              ),
              _buildRateSlider(
                label: '表情包',
                icon: Icons.emoji_emotions,
                value: _stickerRate,
                onChanged: (v) => setState(() => _stickerRate = v),
              ),
              _buildRateSlider(
                label: '语音消息',
                icon: Icons.mic,
                value: _voiceRate,
                onChanged: (v) => setState(() => _voiceRate = v),
              ),
              _buildRateSlider(
                label: '语音/视频通话',
                icon: Icons.call,
                value: _callRate,
                onChanged: (v) => setState(() => _callRate = v),
              ),
              const SizedBox(height: 8),
              Text(
                '提示：频率 0 = 从不，1 = 每轮必定执行。\n'
                '自主聊天开启后，每种活动按独立概率采样。',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(null),
          child: const Text('取消'),
        ),
        TextButton(
          onPressed: () {
            Navigator.of(context).pop(GroupMemberActivityRates(
              textRate: _textRate,
              imageRate: _imageRate,
              stickerRate: _stickerRate,
              voiceRate: _voiceRate,
              callRate: _callRate,
            ));
          },
          child: const Text('保存'),
        ),
      ],
    );
  }

  Widget _buildRateSlider({
    required String label,
    required IconData icon,
    required double value,
    required ValueChanged<double> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          SizedBox(width: 100, child: Text(label)),
          Expanded(
            child: Slider(
              value: value,
              min: 0.0,
              max: 1.0,
              divisions: 10,
              label: '${(value * 100).round()}%',
              onChanged: onChanged,
            ),
          ),
          SizedBox(
            width: 48,
            child: Text(
              '${(value * 100).round()}%',
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
