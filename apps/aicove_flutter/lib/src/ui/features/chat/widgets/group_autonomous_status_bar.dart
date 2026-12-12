import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../features/chat/services/group_director.dart';

/// 群聊自主聊天状态条。
///
/// 当群开启了自主聊天（autonomousEnabled）且循环正在运行时，
/// 在消息列表顶部显示一条横幅：
/// - 无具体发言者时："群成员正在自主聊天中..."
/// - 有具体发言者时："{name} 正在发言..."
///
/// 设计文档 §六 P1：自主状态条 UI + "who is typing" 指示器。
class GroupAutonomousStatusBar extends ConsumerWidget {
  const GroupAutonomousStatusBar({
    super.key,
    required this.groupId,
  });

  final String groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isActive = ref.watch(autonomousActiveProvider(groupId));
    final speaker = ref.watch(currentSpeakerProvider(groupId));

    if (!isActive) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Material(
      elevation: 0,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: colorScheme.primaryContainer.withValues(alpha: 0.7),
          border: Border(
            bottom: BorderSide(
              color: colorScheme.outlineVariant.withValues(alpha: 0.3),
            ),
          ),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation(colorScheme.onPrimaryContainer),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                speaker != null && speaker.isNotEmpty
                    ? '$speaker 正在发言...'
                    : '群成员正在自主聊天中...',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.onPrimaryContainer,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
