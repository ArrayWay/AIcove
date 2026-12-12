library;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/utils/avatar_helper.dart';
import '../../../../core/utils/data_image.dart';

/// 群聊头像拼贴（2x2 grid）。
///
/// 当群成员 ≤ 4 时，直接拼贴成员头像。
/// 当成员 > 4 时，取前 4 个成员头像，右下角显示 "+N"。
///
/// 无图片的成员用首字母彩色块占位。
class GroupAvatarCollage extends StatelessWidget {
  final List<String> avatarUrls;
  final List<String> displayNames;
  final double size;
  final double gap;
  final double borderRadius;

  const GroupAvatarCollage({
    super.key,
    required this.avatarUrls,
    required this.displayNames,
    this.size = 48,
    this.gap = 1.5,
    this.borderRadius = 12,
  });

  @override
  Widget build(BuildContext context) {
    final urls = avatarUrls.take(4).toList();
    final names = displayNames.take(4).toList();
    final cellSize = (size - gap) / 2;

    return SizedBox(
      width: size,
      height: size,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Container(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          child: urls.isEmpty
              ? _buildFallback(context, '群', cellSize * 2)
              : GridView.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: gap,
                  crossAxisSpacing: gap,
                  padding: EdgeInsets.zero,
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  childAspectRatio: 1,
                  children: List.generate(4, (index) {
                    if (index < urls.length) {
                      return _buildAvatarCell(
                        urls[index],
                        index < names.length ? names[index] : '',
                        cellSize,
                      );
                    }
                    // 空位用占位色块
                    return Container(
                      color: Theme.of(context)
                          .colorScheme
                          .surfaceContainerHighest,
                    );
                  }),
                ),
        ),
      ),
    );
  }

  Widget _buildAvatarCell(
    String url,
    String displayName,
    double cellSize,
  ) {
    final helper = AvatarHelper(
      avatarUrl: url,
      displayName: displayName,
    );
    final provider = helper.getAvatarProvider();
    if (provider != null) {
      return Image(
        image: provider,
        fit: BoxFit.cover,
        width: cellSize,
        height: cellSize,
        errorBuilder: (_, __, ___) => _buildInitialBlock(displayName, cellSize),
      );
    }
    return _buildInitialBlock(displayName, cellSize);
  }

  Widget _buildInitialBlock(String displayName, double cellSize) {
    final initial = _getInitial(displayName);
    final color = _getColorForInitial(initial);
    return Container(
      width: cellSize,
      height: cellSize,
      color: color,
      alignment: Alignment.center,
      child: Text(
        initial,
        style: TextStyle(
          color: Colors.white,
          fontSize: cellSize * 0.45,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildFallback(BuildContext context, String text, double size) {
    return Container(
      color: Theme.of(context).colorScheme.primaryContainer,
      alignment: Alignment.center,
      child: Text(
        text,
        style: TextStyle(
          color: Theme.of(context).colorScheme.onPrimaryContainer,
          fontSize: size * 0.3,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  String _getInitial(String name) {
    if (name.isEmpty) return '?';
    return name.characters.first.toString();
  }

  Color _getColorForInitial(String initial) {
    final colors = [
      const Color(0xFFE57373),
      const Color(0xFF64B5F6),
      const Color(0xFF81C784),
      const Color(0xFFFFB74D),
      const Color(0xFFBA68C8),
      const Color(0xFF4DD0E1),
    ];
    final code = initial.codeUnits.fold<int>(0, (sum, c) => sum + c);
    return colors[code % colors.length];
  }
}
