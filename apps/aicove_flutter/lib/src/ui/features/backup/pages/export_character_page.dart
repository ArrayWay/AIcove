
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../features/backup/data/transfer_safety.dart';
import '../../../../features/backup/models/export_format.dart';
import '../../../../features/backup/backup_providers.dart';
import '../../../../features/chat/conversation_providers.dart';
import '../../../../features/chat/domain/conversation.dart';
import '../../../../features/chat/services/chat_history_store.dart';
import '../../../shared/animations/parallax_slide_page_route.dart';
import '../../../shared/effects/smooth_clip.dart';
import '../../../shared/widgets/index.dart';
import '../../../theme/tokens.dart';
import 'chat_preview_page.dart';

final _exportConversationMessageCountProvider =
    FutureProvider.family<int, String>((ref, conversationId) {
  return ref.read(chatHistoryStoreProvider).loadMessageCount(conversationId);
});

/// 导出角色选择页面
class ExportCharacterPage extends ConsumerStatefulWidget {
  const ExportCharacterPage({super.key, this.password = ''});

  /// 备份 ZIP 密码，空字符串表示不加密
  final String password;

  @override
  ConsumerState<ExportCharacterPage> createState() => _ExportCharacterPageState();
}

class _ExportCharacterPageState extends ConsumerState<ExportCharacterPage> {
  bool _isExporting = false;

  @override
  Widget build(BuildContext context) {
    final conversationsAsync = ref.watch(conversationsProvider);
    final selectedIds = ref.watch(selectedConversationsProvider);
    final exportProgress = ref.watch(exportProgressProvider);

    return MoePageScaffold(
      appBar: MoeAppBar(
        title: '选择角色',
        showBackButton: true,
      ),
      body: Column(
        children: [
          // 全选栏
          conversationsAsync.when(
            data: (conversations) => _buildSelectAllBar(context, conversations),
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),

          // 角色列表
          Expanded(
            child: conversationsAsync.when(
              data: (conversations) {
                if (conversations.isEmpty) {
                  return const MoeEmptyState(
                    icon: LucideIcons.users,
                    title: '暂无角色',
                    description: '创建角色后才能导出',
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: conversations.length,
                  itemBuilder: (context, index) {
                    final conv = conversations[index];
                    final isSelected = selectedIds.contains(conv.id);
                    return _buildCharacterItem(context, conv, isSelected);
                  },
                );
              },
              loading: () => const Center(child: MoeLoadingIndicator()),
              error: (e, _) => Center(child: Text('加载失败: $e')),
            ),
          ),

          // 导出进度或按钮
          if (_isExporting && exportProgress != null)
            _buildProgressBar(context, exportProgress)
          else
            _buildExportButton(context, selectedIds),
        ],
      ),
    );
  }

  Widget _buildSelectAllBar(BuildContext context, List<Conversation> conversations) {
    final selectedIds = ref.watch(selectedConversationsProvider);
    final allIds = conversations.map((c) => c.id).toList();
    final isAllSelected = allIds.isNotEmpty && 
        allIds.every((id) => selectedIds.contains(id));
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: theme.dividerColor.withValues(alpha: 0.1),
          ),
        ),
      ),
      child: Row(
        children: [
          MoeCheckbox(
            value: isAllSelected,
            onChanged: (value) {
              if (value == true) {
                ref.read(selectedConversationsProvider.notifier).selectAll(allIds);
              } else {
                ref.read(selectedConversationsProvider.notifier).clear();
              }
            },
          ),
          const SizedBox(width: 8),
          Text(
            '全选',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '已选 ${selectedIds.length}/${conversations.length}',
              textAlign: TextAlign.end,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCharacterItem(BuildContext context, Conversation conv, bool isSelected) {
    final theme = Theme.of(context);
    final messageCountAsync =
        ref.watch(_exportConversationMessageCountProvider(conv.id));

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: MoeG2ClipRRect(
        radius: 12,
        child: MoeContentSurface(
          radius: 12,
          child: InkWell(
            onTap: () {
              ref.read(selectedConversationsProvider.notifier).toggle(conv.id);
            },
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  // 复选框
                  MoeCheckbox(
                    value: isSelected,
                    onChanged: (value) {
                      ref.read(selectedConversationsProvider.notifier).toggle(conv.id);
                    },
                  ),
                  const SizedBox(width: 12),

                  // 头像
                  MoeAvatar(
                    name: conv.displayName,
                    avatarUrl: conv.avatarUrl,
                    characterImage: conv.characterImage,
                    size: 48,
                  ),
                  const SizedBox(width: 12),

                  // 名称和消息数
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          conv.displayName,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: MoeFontWeights.emphasis,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          messageCountAsync.when(
                            data: (count) => '$count 条消息',
                            loading: () => '统计消息中...',
                            error: (_, __) => '消息数加载失败',
                          ),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // 预览按钮
                  MoeIconButton(
                    icon: LucideIcons.eye,
                    size: 20,
                    tooltip: '预览聊天记录',
                    onTap: () {
                      Navigator.of(context).push(
                        ParallaxSlidePageRoute(
                          page: ChatPreviewPage(conversation: conv),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProgressBar(BuildContext context, ExportProgress progress) {
    final theme = Theme.of(context);

    return SafeArea(
      child: Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MoeG2ClipRRect(
              radius: 4,
              child: LinearProgressIndicator(
                value: progress.progress,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              progress.message ?? '导出中...',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExportButton(BuildContext context, Set<String> selectedIds) {
    final options = ref.watch(exportOptionsProvider);
    // 勾了模型配置、记忆、音色或酒馆预设就可以不选角色：这些数据不挂角色。
    final withoutCharacters = selectedIds.isEmpty &&
        transferScopesAllowEmptySelection(options.scopes);
    final canExport = selectedIds.isNotEmpty || withoutCharacters;
    final extraLabels = <String>[
      if (options.scopes.contains(SyncScope.providersConfig)) '模型配置',
      if (options.scopes.contains(SyncScope.memory)) '记忆',
      if (options.scopes.contains(SyncScope.voicePresets)) '音色预设',
      if (options.scopes.contains(SyncScope.tavernPresets)) '酒馆预设',
    ];
    final suffix = extraLabels.isEmpty ? '' : ' + ${extraLabels.join(' + ')}';

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: MoePrimaryButton(
          onPressed: canExport ? _startExport : null,
          label: selectedIds.isEmpty
              ? '仅导出${extraLabels.isEmpty ? '插件数据' : extraLabels.join(' + ')}'
              : '导出 ${selectedIds.length} 个角色$suffix',
        ),
      ),
    );
  }

  Future<void> _startExport() async {
    if (!mounted || _isExporting) return;
    final selectedIds = ref.read(selectedConversationsProvider);
    final options = ref.read(exportOptionsProvider);
    final withoutCharacters = selectedIds.isEmpty &&
        transferScopesAllowEmptySelection(options.scopes);
    if (selectedIds.isEmpty && !withoutCharacters) return;

    setState(() => _isExporting = true);

    try {
      final exporter = ref.read(conversationExporterProvider);
      final exportOptions = options.copyWith(password: widget.password);

      final result = await exporter.exportConversations(
        conversationIds: selectedIds.toList(),
        options: exportOptions,
        onProgress: (progress) {
          if (!mounted) return;
          ref.read(exportProgressProvider.notifier).state = progress;
        },
      );

      if (!mounted) return;

      // 导出成功
      ref.read(exportProgressProvider.notifier).state = null;
      setState(() => _isExporting = false);

      // 显示成功提示并分享
      _showExportSuccess(result);
    } catch (e) {
      if (!mounted) return;

      ref.read(exportProgressProvider.notifier).state = null;
      setState(() => _isExporting = false);

      MoeToast.error(context, '导出失败: $e');
    }
  }

  Future<void> _showExportSuccess(ExportResult result) =>
      showExportSuccessDialog(
        context,
        result,
        encrypted: widget.password.isNotEmpty,
      );
}

/// 导出完成后展示文件信息，用户可选择分享。
Future<void> showExportSuccessDialog(
  BuildContext context,
  ExportResult result, {
  required bool encrypted,
}) async {
  final share = await showMeoTalkDialog(
    context: context,
    title: result.hasMissingItems ? '导出完成（部分素材缺失）' : '导出成功',
    cancelText: '完成',
    confirmText: '分享',
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('文件：${result.fileName}'),
        const SizedBox(height: 4),
        if (result.conversationCount > 0 || !result.hasProviders)
          Text('角色数：${result.conversationCount}'),
        if (result.hasProviders)
          Text('模型配置：${result.providerCount} 个渠道'
              '${result.providerKeyCount > 0 ? '，含 ${result.providerKeyCount} 个 API Key' : ''}'),
        if (result.conversationCount > 0)
          Text('消息数：${result.messageCount}'),
        if (result.memoryCount > 0) Text('角色记忆：${result.memoryCount} 条'),
        if (result.voicePresetCount > 0)
          Text('音色预设：${result.voicePresetCount} 个'),
        if (result.tavernPresetCount > 0)
          Text('酒馆预设：${result.tavernPresetCount} 个文件'),
        Text('文件大小：${_formatSize(result.sizeBytes)}'),
        Text(encrypted ? '已用密码加密' : '未加密'),
        if (result.hasMissingItems) ...[
          const SizedBox(height: 12),
          _MissingItemsNotice(result: result),
        ],
      ],
    ),
  );
  if (share == true) {
    await Share.shareXFiles([XFile(result.filePath)]);
  }
}

/// 缺失素材提示：备份已生成，但下列素材在本机读不到，包内记为空。
class _MissingItemsNotice extends StatelessWidget {
  const _MissingItemsNotice({required this.result});

  final ExportResult result;

  /// 最多逐条列出这么多项，其余用汇总说明，避免弹窗过长。
  static const int _maxListed = 5;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = result.missingItems;
    final listed = items.take(_maxListed).toList();
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: theme.colorScheme.errorContainer.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '有 ${items.length} 项素材在本机已找不到，备份中记为空：',
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            result.missingSummary,
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 4),
          for (final item in listed)
            Text(
              '· ${item.kindLabel}（${item.conversationName}）',
              style: theme.textTheme.bodySmall,
            ),
          if (items.length > listed.length)
            Text(
              '· 其余 ${items.length - listed.length} 项略',
              style: theme.textTheme.bodySmall,
            ),
          const SizedBox(height: 6),
          Text(
            '其余内容已完整导出，导入后缺失项显示为占位。',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

String _formatSize(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  return '${(bytes / 1024 / 1024).toStringAsFixed(1)} MB';
}
