library;

import 'package:drift/drift.dart' show OrderingTerm, Variable;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/database_provider.dart';
import '../../domain/group_activity.dart';

/// 单个群成员的 UI 信息（显示名 + 头像 URL + 多模态频率）。
class GroupMemberInfo {
  final String characterId;
  final String displayName;
  final String? avatarUrl;
  final String? groupNickname;
  final double talkativeness;
  final int cooldownSeconds;
  final bool muted;

  /// 多模态活动频率（文本/生图/表情包/语音/通话）。
  final GroupMemberActivityRates activityRates;

  /// 是否为用户的 Agent 角色。
  final bool isUserRole;

  /// 该成员自己选的聊天模型（角色会话的 session_provider 原值）；
  /// null 表示跟随全局默认模型队列。
  final String? sessionModel;

  const GroupMemberInfo({
    required this.characterId,
    required this.displayName,
    this.avatarUrl,
    this.groupNickname,
    this.talkativeness = 0.5,
    this.cooldownSeconds = 0,
    this.muted = false,
    this.activityRates = GroupMemberActivityRates.defaultRates,
    this.isUserRole = false,
    this.sessionModel,
  });

  bool get hasGroupNickname =>
      groupNickname != null && groupNickname!.trim().isNotEmpty;
}

/// 群成员信息集合：characterId → GroupMemberInfo。
class GroupMemberRoster {
  final String groupId;
  final Map<String, GroupMemberInfo> members;

  const GroupMemberRoster({required this.groupId, required this.members});

  /// 按 sortOrder 排序的成员列表。
  List<GroupMemberInfo> get sortedMembers {
    // sortOrder 未存储在 GroupMemberInfo 中；按 members 插入顺序返回。
    return members.values.toList();
  }

  /// 查找 senderId 对应的成员信息。
  /// senderId == null 表示用户消息，返回 null。
  GroupMemberInfo? resolve(String? senderId) {
    if (senderId == null) return null;
    return members[senderId];
  }

  /// 获取成员显示名列表（用于头像拼贴）。
  List<String> get displayNames =>
      sortedMembers.map((m) => m.displayName).toList();

  /// 获取成员头像 URL 列表（用于头像拼贴）。
  List<String> get avatarUrls =>
      sortedMembers.map((m) => m.avatarUrl).whereType<String>().toList();
}

/// 加载指定群 ID 的成员花名册（UI 用）。
///
/// 每次调用从 DB 读取 GroupMembers 表 + 各成员的 Conversation（displayName/avatarUrl）。
/// 成员缓存依赖 Riverpod 自动失效。
final groupMemberRosterProvider =
    FutureProvider.family<GroupMemberRoster, String>((ref, groupId) async {
  final db = ref.watch(databaseProvider);
  final repo = ref.watch(conversationRepositoryProvider);

  final memberRows = await (db.select(db.groupMembers)
        ..where((t) => t.groupId.equals(groupId))
        ..orderBy([
          (t) => OrderingTerm.asc(t.sortOrder),
          (t) => OrderingTerm.asc(t.characterId),
        ]))
      .get();

  // 读取多模态频率和用户角色标记（v29 新列，用 raw query 兜底）
  Map<String, dynamic> extras = {};
  try {
    final extraRows = await db.customSelect(
      'SELECT character_id, activity_rates_json, is_user_role '
      'FROM group_members WHERE group_id = ?',
      variables: [Variable.withString(groupId)],
    ).get();
    for (final row in extraRows) {
      extras[row.read<String>('character_id')] = {
        'activity_rates_json': row.readNullable<String>('activity_rates_json'),
        'is_user_role': row.read<int>('is_user_role') == 1,
      };
    }
  } catch (_) {
    // 列可能尚未迁移，所有成员用默认频率
  }

  final members = <String, GroupMemberInfo>{};
  for (final row in memberRows) {
    String displayName = row.characterId;
    String? avatarUrl;
    String? sessionModel;

    try {
      final conv = await repo.getById(row.characterId);
      if (conv != null) {
        final nickname = row.groupNickname?.trim();
        if (nickname != null && nickname.isNotEmpty) {
          displayName = nickname;
        } else if (conv.displayName.trim().isNotEmpty) {
          displayName = conv.displayName;
        } else if (conv.title.trim().isNotEmpty) {
          displayName = conv.title;
        }
        avatarUrl = conv.avatarUrl ?? conv.characterImage;
        final model = conv.sessionProvider?.trim();
        sessionModel = (model == null || model.isEmpty) ? null : model;
      }
    } catch (_) {
      // 降级：使用 characterId 作为显示名
    }

    final extra = extras[row.characterId] ?? {};
    final ratesJson = extra['activity_rates_json'] as String?;
    final isUserRole = (extra['is_user_role'] as bool?) ?? false;

    members[row.characterId] = GroupMemberInfo(
      characterId: row.characterId,
      displayName: displayName,
      avatarUrl: avatarUrl,
      groupNickname: row.groupNickname,
      talkativeness: row.talkativeness,
      cooldownSeconds: row.cooldownSeconds,
      muted: row.muted,
      activityRates: ratesJson != null && ratesJson.trim().isNotEmpty
          ? GroupMemberActivityRates.fromJson(ratesJson)
          : GroupMemberActivityRates.fromTalkativeness(row.talkativeness),
      isUserRole: isUserRole,
      sessionModel: sessionModel,
    );
  }

  return GroupMemberRoster(groupId: groupId, members: members);
});
