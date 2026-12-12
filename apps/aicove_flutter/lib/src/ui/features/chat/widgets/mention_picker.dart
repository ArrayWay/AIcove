library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../features/chat/presentation/providers/group_member_roster_provider.dart';

/// @-提及选择器：嵌入聊天输入框的 Overlay。
///
/// 当用户在输入框中输入 `@` 时，弹出群成员选择列表。
/// 选中后在输入框中插入 `@显示名`。
class MentionPicker extends ConsumerStatefulWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;
  final String groupId;
  final VoidCallback? onMentionInserted;

  const MentionPicker({
    super.key,
    required this.controller,
    this.focusNode,
    required this.groupId,
    this.onMentionInserted,
  });

  @override
  ConsumerState<MentionPicker> createState() => _MentionPickerState();
}

class _MentionPickerState extends ConsumerState<MentionPicker> {
  OverlayEntry? _overlayEntry;
  final LayerLink _layerLink = LayerLink();
  String _query = '';
  int _mentionStartIndex = -1;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    _hideOverlay();
    super.dispose();
  }

  void _onTextChanged() {
    final text = widget.controller.text;
    final selection = widget.controller.selection;
    if (!selection.isValid || !selection.isCollapsed) {
      _hideOverlay();
      return;
    }

    final cursorPos = selection.baseOffset;
    if (cursorPos < 0 || cursorPos > text.length) {
      _hideOverlay();
      return;
    }

    // 从光标向前查找最近的 @
    final beforeCursor = text.substring(0, cursorPos);
    final atIndex = beforeCursor.lastIndexOf('@');
    if (atIndex < 0) {
      _hideOverlay();
      return;
    }

    // @ 必须在行首或前面是空白
    if (atIndex > 0) {
      final charBefore = beforeCursor[atIndex - 1];
      if (charBefore != ' ' &&
          charBefore != '\n' &&
          charBefore != '\t' &&
          charBefore != '\r') {
        _hideOverlay();
        return;
      }
    }

    // 提取 @ 后的查询文本
    final query = beforeCursor.substring(atIndex + 1);
    // 如果查询包含空格或换行，关闭
    if (query.contains(RegExp(r'[\s]'))) {
      _hideOverlay();
      return;
    }

    _mentionStartIndex = atIndex;
    _query = query;
    _showOverlay();
  }

  void _showOverlay() {
    if (_overlayEntry == null) {
      _overlayEntry = _createOverlayEntry();
      Overlay.of(context).insert(_overlayEntry!);
    } else {
      _overlayEntry!.markNeedsBuild();
    }
  }

  void _hideOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    _mentionStartIndex = -1;
    _query = '';
  }

  void _selectMember(String displayName) {
    if (_mentionStartIndex < 0) return;
    final text = widget.controller.text;
    final cursorPos = widget.controller.selection.baseOffset;
    final newText = text.substring(0, _mentionStartIndex) +
        '@$displayName ' +
        text.substring(cursorPos);
    widget.controller.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(
        offset: _mentionStartIndex + displayName.length + 2,
      ),
    );
    _hideOverlay();
    widget.onMentionInserted?.call();
  }

  OverlayEntry _createOverlayEntry() {
    return OverlayEntry(
      builder: (context) => _MentionOverlay(
        groupId: widget.groupId,
        query: _query,
        layerLink: _layerLink,
        onSelect: _selectMember,
        ref: ref,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: const SizedBox.shrink(),
    );
  }
}

class _MentionOverlay extends ConsumerWidget {
  final String groupId;
  final String query;
  final LayerLink layerLink;
  final void Function(String displayName) onSelect;
  final WidgetRef ref;

  const _MentionOverlay({
    required this.groupId,
    required this.query,
    required this.layerLink,
    required this.onSelect,
    required this.ref,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rosterAsync = ref.watch(groupMemberRosterProvider(groupId));
    final roster = rosterAsync.valueOrNull;
    if (roster == null) return const SizedBox.shrink();

    var members = roster.sortedMembers;
    if (query.isNotEmpty) {
      members = members
          .where((m) => m.displayName.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }

    if (members.isEmpty) return const SizedBox.shrink();

    return Positioned(
      bottom: 0,
      left: 0,
      child: CompositedTransformFollower(
        link: layerLink,
        showWhenUnlinked: false,
        offset: const Offset(0, -8),
        child: Material(
          elevation: 8,
          borderRadius: BorderRadius.circular(8),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 240,
              maxHeight: 200,
            ),
            child: ListView.builder(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              itemCount: members.length,
              itemBuilder: (context, index) {
                final member = members[index];
                return ListTile(
                  dense: true,
                  title: Text(member.displayName),
                  onTap: () => onSelect(member.displayName),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
