library;

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/converters/database_converters.dart';
import '../../../../core/database/database_provider.dart';
import '../../../../core/utils/avatar_helper.dart';
import '../../../../features/chat/domain/conversation.dart';
import '../../../../features/chat/domain/group_activity.dart';
import '../../../../features/chat/conversation_providers.dart';
import '../../../../features/chat/presentation/services/group_creation_service.dart';
import '../../../../features/chat/services/group_director.dart'
    show AutonomousInterval;

/// 建群对话框：选择成员 → 输入群名 → 创建。
///
/// 成员列表来自现有 kind='direct' 的 Conversation（即角色联系人）。
class CreateGroupDialog extends ConsumerStatefulWidget {
  const CreateGroupDialog({super.key});

  /// 弹出建群对话框。返回新建群 ID，取消返回 null。
  static Future<String?> show(BuildContext context) {
    return showDialog<String>(
      context: context,
      builder: (_) => const CreateGroupDialog(),
    );
  }

  @override
  ConsumerState<CreateGroupDialog> createState() => _CreateGroupDialogState();
}

class _CreateGroupDialogState extends ConsumerState<CreateGroupDialog> {
  final _titleController = TextEditingController();
  final _searchController = TextEditingController();
  final Set<String> _selectedIds = {};
  bool _creating = false;
  String _searchQuery = '';

  // 用户 Agent 角色创建
  final _userAgentNameController = TextEditingController();
  final _userAgentPersonaController = TextEditingController();
  bool _createUserAgent = false;

  // 旁听模式
  bool _spectatorMode = false;

  @override
  void dispose() {
    _titleController.dispose();
    _searchController.dispose();
    _userAgentNameController.dispose();
    _userAgentPersonaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final conversationsAsync = ref.watch(conversationsProvider);
    final allConversations = conversationsAsync.value ?? const <Conversation>[];
    // 只显示 kind='direct' 的角色（非群聊）
    final allContacts = allConversations.where((c) => !c.isGroup).toList();

    // 搜索过滤
    final query = _searchQuery.trim().toLowerCase();
    final filteredContacts = query.isEmpty
        ? allContacts
        : allContacts.where((c) {
            final name = c.displayName.isNotEmpty ? c.displayName : c.title;
            return name.toLowerCase().contains(query);
          }).toList();

    // 已选置顶、未选按原顺序
    final selectedContacts = filteredContacts
        .where((c) => _selectedIds.contains(c.id))
        .toList();
    final unselectedContacts = filteredContacts
        .where((c) => !_selectedIds.contains(c.id))
        .toList();
    final sortedContacts = [...selectedContacts, ...unselectedContacts];

    // 已选角色的预览头像列表
    final selectedPreview = allContacts
        .where((c) => _selectedIds.contains(c.id))
        .toList();

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 标题行
              Row(
                children: [
                  const Icon(Icons.group_add, size: 24),
                  const SizedBox(width: 8),
                  Text(
                    '新建群聊',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
              const SizedBox(height: 12),
            // 群名输入
            TextField(
              controller: _titleController,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: '群名称',
                hintText: '给这个群聊起个名字...',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.group),
              ),
            ),
            const SizedBox(height: 12),
            // 用户 Agent 角色创建
            CheckboxListTile(
              value: _createUserAgent,
              onChanged: (v) => setState(() => _createUserAgent = v ?? false),
              title: const Text('创建我的 Agent 角色'),
              subtitle: const Text('创建一个 AI 角色作为你的代理加入群聊'),
              dense: true,
            ),
            if (_createUserAgent) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: _userAgentNameController,
                  decoration: const InputDecoration(
                    labelText: 'Agent 角色名',
                    hintText: '例：我的分身',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: _userAgentPersonaController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: '角色人设',
                    hintText: '描述这个角色的人格、说话风格...',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            // 旁听模式开关
            SwitchListTile(
              value: _spectatorMode,
              onChanged: (v) => setState(() => _spectatorMode = v),
              title: const Text('旁听模式（游客）'),
              subtitle: const Text('你只观察 AI 角色之间的互动，不参与对话'),
              dense: true,
            ),
            const Divider(),
            // 已选角色头像预览条
            if (selectedPreview.isNotEmpty) ...[
              SizedBox(
                height: 56,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: selectedPreview.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final conv = selectedPreview[index];
                    return Stack(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: _buildAvatar(conv, radius: 18),
                        ),
                        Positioned(
                          top: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: () => setState(
                                () => _selectedIds.remove(conv.id)),
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.error,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.close,
                                size: 12,
                                color: Theme.of(context).colorScheme.onError,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
            ],
            // 标题行 + 全选/清空
            Row(
              children: [
                Text(
                  '邀请角色加入（已选 ${_selectedIds.length} 人）',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const Spacer(),
                if (allContacts.isNotEmpty) ...[
                  TextButton(
                    onPressed: _selectedIds.length == allContacts.length
                        ? null
                        : () => setState(() {
                              _selectedIds
                                  .addAll(allContacts.map((c) => c.id));
                            }),
                    child: const Text('全选'),
                  ),
                  TextButton(
                    onPressed: _selectedIds.isEmpty
                        ? null
                        : () => setState(_selectedIds.clear),
                    child: const Text('清空'),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 4),
            // 搜索框
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: '搜索角色名...',
                prefixIcon: const Icon(Icons.search, size: 20),
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 6),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
              ),
              onChanged: (value) => setState(() => _searchQuery = value),
            ),
            const SizedBox(height: 8),
            // 成员列表
            Flexible(
              child: SizedBox(
                height: 280,
                child: sortedContacts.isEmpty
                    ? Center(
                        child: Text(
                          allContacts.isEmpty
                              ? '没有可选的角色联系人'
                              : '没有匹配的角色',
                        ),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        itemCount: sortedContacts.length,
                        itemBuilder: (context, index) {
                          final conv = sortedContacts[index];
                          final isSelected = _selectedIds.contains(conv.id);
                          final name = conv.displayName.isNotEmpty
                              ? conv.displayName
                              : conv.title;
                          return ListTile(
                            leading: _buildAvatar(conv),
                            title: Text(name),
                            trailing: isSelected
                                ? const Icon(Icons.check_circle,
                                    color: Colors.green)
                                : const Icon(Icons.circle_outlined,
                                    color: Colors.grey),
                            onTap: () {
                              setState(() {
                                if (isSelected) {
                                  _selectedIds.remove(conv.id);
                                } else {
                                  _selectedIds.add(conv.id);
                                }
                              });
                            },
                          );
                        },
                      ),
              ),
            ),
              // 操作按钮
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _creating
                        ? null
                        : () => Navigator.of(context).pop(null),
                    child: const Text('取消'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: _creating ||
                            _titleController.text.trim().isEmpty ||
                            _selectedIds.length < (_createUserAgent ? 1 : 2)
                        ? null
                        : () => _handleCreate(context),
                    child: _creating
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('创建'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar(Conversation conv, {double radius = 20}) {
    final helper = AvatarHelper(
      avatarUrl: conv.avatarUrl,
      characterImage: conv.characterImage,
      displayName: conv.displayName,
    );
    final provider = helper.getAvatarProvider();
    return CircleAvatar(
      radius: radius,
      backgroundImage: provider,
      child: provider == null
          ? Text(
              conv.displayName.isNotEmpty
                  ? conv.displayName.characters.first
                  : '?',
              style: const TextStyle(fontSize: 16),
            )
          : null,
    );
  }

  Future<void> _handleCreate(BuildContext context) async {
    setState(() => _creating = true);
    try {
      final service = ref.read(groupCreationServiceProvider);
      final convRepo = ref.read(conversationRepositoryProvider);
      final now = DateTime.now();

      final members = _selectedIds
          .map((id) => CreateGroupMemberInput(conversationId: id))
          .toList();

      // 如果用户选择创建 Agent 角色，先创建角色 Conversation 再加入群
      if (_createUserAgent) {
        final agentName = _userAgentNameController.text.trim();
        final agentPersona = _userAgentPersonaController.text.trim();
        if (agentName.isNotEmpty) {
          final agentId =
              'conv_${now.millisecondsSinceEpoch}_${now.microsecond}_user';
          final agentConv = Conversation(
            id: agentId,
            title: agentName,
            displayName: agentName,
            personaPrompt: agentPersona.isEmpty
                ? '你是 $agentName，一个在群聊中代表用户发言的 AI 角色。'
                : agentPersona,
            kind: 'direct',
            enabledPlugins: const ['memory', 'time_awareness'],
            createdAt: now,
            updatedAt: now,
          );
          await convRepo
              .upsert(ConversationConverter.toCompanion(agentConv));
          await ref.read(conversationsProvider.notifier).addOne(agentConv);

          members.add(CreateGroupMemberInput(
            conversationId: agentId,
            isUserRole: true,
            activityRates: const GroupMemberActivityRates(
              textRate: 0.3,
              imageRate: 0.0,
              stickerRate: 0.1,
              voiceRate: 0.2,
              callRate: 0.0,
            ),
          ));
        }
      }

      // 构建群设置 JSON
      final groupSettings = <String, dynamic>{
        'maxRoundsPerTrigger': 6,
        'maxSpeakersPerRound': 3,
        'autonomousEnabled': true,
        'autonomousIntervalMinutes': AutonomousInterval.lively.minutes,
        'followUpDelaySeconds': [4, 12],
        'followUpRounds': 3,
        'autoMaxRounds': 10,
        'dailyTokenBudget': 200000,
        'useMemberPresets': false,
        'writeToMemberMemory': true,
        'replyDelaySeconds': [1, 4],
        'spectatorMode': _spectatorMode,
        // 后台持续发言默认关闭，用户可在群设置里显式打开。
        'backgroundChatEnabled': false,
      };

      final result = await service.createGroup(
        title: _titleController.text.trim(),
        members: members,
        groupSettingsJson: jsonEncode(groupSettings),
      );
      if (mounted) {
        Navigator.of(context).pop(result.groupId);
      }
    } catch (error) {
      if (mounted) {
        setState(() => _creating = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('创建失败: ${error.runtimeType}')),
        );
      }
    }
  }
}
