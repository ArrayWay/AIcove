library;

/// 群聊发言上下文：说话人是谁、从哪个角色会话取配置。
///
/// null = 普通一对一发送（现行为不变）。
///
/// 双源取数约定（设计文档 §2.2）：
/// - 人设 / 语音 / 插件 / workspace 授权 / 模型 / 思考档位 / 预设 recipe
///   → 从 [speakerConversationId] 加载成员自己的 `Conversation`（configConv）；
/// - 聊天历史 / 上下文起点 / 摘要边界 / 消息归属 / token 台账
///   → 群的 `Conversation`（contextConv）。
///
/// 守卫约定：
/// - `conversationId`（resolved）必须等于 [groupId]；
/// - 不允许 speaker 与非群 conversationId 同时出现。
class GroupSpeakerContext {
  const GroupSpeakerContext({
    required this.groupId,
    required this.speakerConversationId,
    required this.speakerDisplayName,
  });

  /// 群 conversationId（历史与归属）。
  final String groupId;

  /// 说话成员自己的 conversationId（配置源）。
  final String speakerConversationId;

  /// 显示名（UI 与 `[名字]:` 前缀用）。
  final String speakerDisplayName;

  @override
  bool operator ==(Object other) =>
      other is GroupSpeakerContext &&
      other.groupId == groupId &&
      other.speakerConversationId == speakerConversationId &&
      other.speakerDisplayName == speakerDisplayName;

  @override
  int get hashCode =>
      Object.hash(groupId, speakerConversationId, speakerDisplayName);

  @override
  String toString() =>
      'GroupSpeakerContext(group: $groupId, speaker: $speakerDisplayName '
      '($speakerConversationId))';
}
