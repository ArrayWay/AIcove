library;

import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/converters/database_converters.dart';
import '../../../../core/database/database.dart' show GroupMembersCompanion;
import '../../../../core/database/database_provider.dart';
import '../../conversation_providers.dart';
import '../../domain/conversation.dart';
import '../../domain/group_activity.dart';
import '../providers/group_member_roster_provider.dart';

/// 建群时的成员输入。
class CreateGroupMemberInput {
  final String conversationId;
  final String? groupNickname;
  final double talkativeness;
  final int cooldownSeconds;

  /// 多模态活动频率（null 时用 talkativeness 兼容旧逻辑）。
  final GroupMemberActivityRates? activityRates;

  /// 是否为用户的 Agent 角色（用户创建的 AI 代理）。
  final bool isUserRole;

  const CreateGroupMemberInput({
    required this.conversationId,
    this.groupNickname,
    this.talkativeness = 0.5,
    this.cooldownSeconds = 0,
    this.activityRates,
    this.isUserRole = false,
  });
}

/// 建群结果。
class CreateGroupResult {
  final String groupId;

  const CreateGroupResult({required this.groupId});
}

/// 群聊创建服务：创建 kind='group' 的 Conversation + 写入 GroupMembers 表。
class GroupCreationService {
  GroupCreationService(this._ref);

  final Ref _ref;

  /// 创建群聊。
  ///
  /// [title] 群标题；[displayName] 群显示名（null 时用 title）。
  /// [members] 成员列表（characterId = 成员自己的 conversationId）。
  /// [groupSettingsJson] 群设置 JSON（null 时用默认值）。
  ///
  /// 返回新建的群 conversationId。
  Future<CreateGroupResult> createGroup({
    required String title,
    String? displayName,
    required List<CreateGroupMemberInput> members,
    String? groupSettingsJson,
  }) async {
    final db = _ref.read(databaseProvider);
    final now = DateTime.now();
    final groupId = 'conv_${now.millisecondsSinceEpoch}_${now.microsecond}';

    final settingsJson =
        groupSettingsJson ?? jsonEncode(_defaultGroupSettings());

    // 创建群 Conversation
    final groupConv = Conversation(
      id: groupId,
      title: title,
      displayName: displayName ?? title,
      kind: 'group',
      groupSettingsJson: settingsJson,
      enabledPlugins: const [],
      createdAt: now,
      updatedAt: now,
    );

    // 写入群 Conversation
    final convRepo = _ref.read(conversationRepositoryProvider);
    await convRepo.upsert(ConversationConverter.toCompanion(groupConv));

    // 写入成员表
    await db.batch((batch) {
      for (var i = 0; i < members.length; i++) {
        final member = members[i];
        batch.insert(
          db.groupMembers,
          GroupMembersCompanion.insert(
            groupId: groupId,
            characterId: member.conversationId,
            sortOrder: Value(i),
            talkativeness: Value(member.talkativeness),
            cooldownSeconds: Value(member.cooldownSeconds),
            muted: const Value(false),
            groupNickname: member.groupNickname != null
                ? Value(member.groupNickname)
                : const Value.absent(),
          ),
        );
      }
    });

    // 追加写入多模态活动频率和用户角色标记（兼容 build_runner 未跑的情况）
    for (final member in members) {
      await _upsertMemberExtras(groupId, member);
    }
    await _ref.read(conversationsProvider.notifier).addOne(groupConv);

    return CreateGroupResult(groupId: groupId);
  }

  /// 更新群成员（增删改）。
  ///
  /// [groupId] 群 ID。
  /// [members] 新的完整成员列表（会替换现有成员）。
  Future<void> updateGroupMembers({
    required String groupId,
    required List<CreateGroupMemberInput> members,
  }) async {
    final db = _ref.read(databaseProvider);

    // 删除旧成员
    await (db.delete(db.groupMembers)
          ..where((t) => t.groupId.equals(groupId)))
        .go();

    // 写入新成员
    await db.batch((batch) {
      for (var i = 0; i < members.length; i++) {
        final member = members[i];
        batch.insert(
          db.groupMembers,
          GroupMembersCompanion.insert(
            groupId: groupId,
            characterId: member.conversationId,
            sortOrder: Value(i),
            talkativeness: Value(member.talkativeness),
            cooldownSeconds: Value(member.cooldownSeconds),
            muted: const Value(false),
            groupNickname: member.groupNickname != null
                ? Value(member.groupNickname)
                : const Value.absent(),
          ),
        );
      }
    });

    // 追加写入多模态活动频率和用户角色标记
    for (final member in members) {
      await _upsertMemberExtras(groupId, member);
    }

    // 使 roster provider 失效
    _ref.invalidate(groupMemberRosterProvider(groupId));
  }

  Map<String, dynamic> _defaultGroupSettings() {
    return {
      'maxRoundsPerTrigger': 6,
      'maxSpeakersPerRound': 3,
      'autonomousEnabled': true,
      'autonomousIntervalMinutes': [2, 8],
      'followUpDelaySeconds': [4, 12],
      'followUpRounds': 3,
      'autoMaxRounds': 10,
      'dailyTokenBudget': 200000,
      'useMemberPresets': false,
      'writeToMemberMemory': true,
      'replyDelaySeconds': [1, 4],
      'spectatorMode': false,
      // 后台持续发言默认关闭：会持续烧 token，交给用户显式选择。
      'backgroundChatEnabled': false,
    };
  }

  /// 用 raw SQL 更新成员的多模态活动频率和用户角色标记。
  ///
  /// 这些列是 v29 迁移新增的，在 build_runner 重新生成前
  /// GroupMembersCompanion.insert 不支持这些参数，所以用 raw SQL 兜底。
  Future<void> _upsertMemberExtras(
    String groupId,
    CreateGroupMemberInput member,
  ) async {
    try {
      final db = _ref.read(databaseProvider);
      // 未显式配置时按 talkativeness 派生一份（含语音默认概率）写进去，
      // 否则这一列留空，运行时回退到「仅文本」，群里就永远没有语音。
      final rates = member.activityRates ??
          GroupMemberActivityRates.fromTalkativeness(member.talkativeness);
      final ratesJson = rates.toJson();
      await db.customStatement(
        'UPDATE group_members SET activity_rates_json = ?, is_user_role = ? '
        'WHERE group_id = ? AND character_id = ?',
        [ratesJson, member.isUserRole ? 1 : 0, groupId, member.conversationId],
      );
    } catch (_) {
      // 列可能尚未迁移，静默忽略（迁移后自动生效）
    }
  }
}

final groupCreationServiceProvider = Provider<GroupCreationService>((ref) {
  return GroupCreationService(ref);
});
