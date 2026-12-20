import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../../../core/utils/data_image.dart';
import '../models/export_format.dart';

/// v1 中真正实现的内容。不能用 manifest 宣称不存在的记忆/供应商备份。
///
/// 记忆、音色预设、酒馆预设原先不在名单里：界面能勾选「角色记忆」，
/// 一导出就被 [validateTransferScopes] 拒收；音色与酒馆更是连入口都没有。
/// 现在三者各有独立的打包与还原实现，才允许出现在 manifest 里。
const supportedTransferScopes = {
  SyncScope.characterCards,
  SyncScope.characterSettings,
  SyncScope.chatHistory,
  SyncScope.providersConfig,
  SyncScope.providersKeys,
  SyncScope.memory,
  SyncScope.voicePresets,
  SyncScope.tavernPresets,
};

/// 这些范围不依附任何角色：一份只有它们的备份也是完整的。
const _roleIndependentScopes = {
  SyncScope.providersConfig,
  SyncScope.memory,
  SyncScope.voicePresets,
  SyncScope.tavernPresets,
};

/// 只勾了不依附角色的范围时，可以不选任何角色。
bool transferScopesAllowEmptySelection(Iterable<String> scopes) =>
    scopes.any(_roleIndependentScopes.contains);

/// 只选「模型密钥」而不选「模型配置」没有意义：没有渠道也就没有 Key 落点。
/// 校验时会自动补上模型配置，而不是让用户面对一个空导入。
Set<String> normalizeTransferScopes(Iterable<String> scopes) {
  final result = scopes.toSet();
  if (result.contains(SyncScope.providersKeys)) {
    result.add(SyncScope.providersConfig);
  }
  return result;
}

void validateTransferScopes(Iterable<String> scopes) {
  if (scopes.isEmpty) throw const FormatException('请至少选择一项导入导出内容');
  final unsupported = scopes.where((s) => !supportedTransferScopes.contains(s));
  if (unsupported.isNotEmpty) {
    throw FormatException(
        '暂不支持备份或恢复：${unsupported.map(SyncScope.getDisplayName).join('、')}。请取消这些选项；现有数据不会被修改。');
  }
}

const _cardKeys = {
  'avatar_file',
  'character_image_file',
  'voice_file',
  'persona_prompt',
  'self_address',
  'address_user',
};
const _settingsKeys = {
  'chat_background_image_file',
  'chat_background_mask_opacity',
  'chat_background_framing',
  'default_provider',
  'is_pinned',
  'is_hidden',
  'is_favorite',
  'is_muted',
  'notification_sound',
  'session_provider', 'enabled_plugins', 'recipe_id', 'thinking_levels',
  'chat_background_blur_sigma',
  'kind', 'group_settings_json',
};
const _chatHistoryKeys = {'context_start_message_id', 'context_summaries'};

/// Selecting a supported scope must not silently discard unsupported content.
void validateTransferConversation(
  Map<String, dynamic> source,
  Set<String> scopes,
) {
  void invalid() => throw const FormatException('备份中的角色设置或聊天摘要格式无效');
  if (scopes.contains(SyncScope.characterSettings)) {
    for (final key in ['session_provider', 'recipe_id', 'enabled_plugins', 'thinking_levels']) {
      if (source[key] != null && source[key] is! String) { invalid(); }
    }
    // 群聊字段：kind 必须是枚举值；group_settings_json 需可解析为对象
    if (source['kind'] != null &&
        !const {'direct', 'group'}.contains(source['kind'])) { invalid(); }
    if (source['group_settings_json'] != null && source['group_settings_json'] is! String) { invalid(); }
    final blur = source['chat_background_blur_sigma'];
    if (blur != null && (blur is! num || !blur.isFinite)) { invalid(); }
    for (final key in ['enabled_plugins', 'thinking_levels']) {
      if (source[key] == null) continue;
      dynamic decoded;
      try { decoded = jsonDecode(source[key] as String); } catch (_) { invalid(); }
      if (key == 'enabled_plugins' &&
          (decoded is! List || decoded.any((v) => v is! String))) { invalid(); }
      if (key == 'thinking_levels' &&
          (decoded is! Map || decoded.values.any((v) => v is! String))) { invalid(); }
    }
  }
  if (scopes.contains(SyncScope.chatHistory)) {
    if (source['context_start_message_id'] != null && source['context_start_message_id'] is! String) invalid();
    final summaries = source['context_summaries'];
    if (summaries != null) {
      if (summaries is! List) { invalid(); return; }
      for (final item in summaries) {
        if (item is! Map) { invalid(); continue; }
        for (final key in ['id', 'owner_id', 'kind', 'boundary_id', 'summary', 'source_ids', 'source_digest']) {
          if (item[key] is! String) invalid();
        }
        if (item['topic_boundary'] != null && item['topic_boundary'] is! String) invalid();
        if (item['created_at'] is! int) invalid();
        dynamic ids;
        try { ids = jsonDecode(item['source_ids'] as String); } catch (_) { invalid(); }
        // 兼容旧版群聊记忆：早期写入方把单个消息 ID 直接编码成字符串，
        // 而不是单元素数组。这类包仍可安全导入，按单元素列表处理。
        if (ids is String) ids = [ids];
        if (ids is! List || ids.any((v) => v is! String)) invalid();
      }
    }
  }
}

/// 身份信息用于选择目标，其余字段必须按白名单分域，而不是信任旧包的标签。
Map<String, dynamic> filterTransferConversation(
  Map<String, dynamic> source,
  Set<String> scopes,
) =>
    {
      for (final key in [
        'id',
        'title',
        'display_name',
        'created_at',
        'updated_at',
        if (scopes.contains(SyncScope.characterCards)) ..._cardKeys,
        if (scopes.contains(SyncScope.characterSettings)) ..._settingsKeys,
        if (scopes.contains(SyncScope.chatHistory)) ..._chatHistoryKeys
      ])
        if (source.containsKey(key)) key: source[key],
    };

const _dataImagePrefix = 'data:image/';
const _dataImageBase64Marker = ';base64,';
const _maxDataImageMimeLength = 64;

/// 校验内联图片 Data URI（仅放行合法的 base64 图片，拒绝其它协议或路径字符）。
///
/// 早期实现用一条正则匹配整段 data URI。头像/立绘换成内联 base64 后，载荷可达数 MB，
/// 正则引擎在这种超长输入上会耗尽调用栈，导出时直接抛 Stack Overflow。这里改成
/// 逐字符校验短头部，载荷交给 base64 解码器校验，全程线性、不递归。
bool isPortableDataImage(String? value) {
  if (value == null) return false;
  final trimmed = value.trim();
  if (!_hasPortableDataImageHeader(trimmed)) return false;
  return isDataImage(trimmed);
}

bool _hasPortableDataImageHeader(String value) {
  if (!value.startsWith(_dataImagePrefix)) return false;
  final marker = value.indexOf(_dataImageBase64Marker, _dataImagePrefix.length);
  if (marker <= _dataImagePrefix.length) return false;
  if (marker - _dataImagePrefix.length > _maxDataImageMimeLength) return false;
  // mime 段只允许 [A-Za-z0-9.+-]
  for (var i = _dataImagePrefix.length; i < marker; i++) {
    final unit = value.codeUnitAt(i);
    final isDigit = unit >= 0x30 && unit <= 0x39;
    final isUpper = unit >= 0x41 && unit <= 0x5a;
    final isLower = unit >= 0x61 && unit <= 0x7a;
    final isMimePunctuation = unit == 0x2e || unit == 0x2b || unit == 0x2d;
    if (!isDigit && !isUpper && !isLower && !isMimePunctuation) return false;
  }
  return marker + _dataImageBase64Marker.length < value.length;
}

/// 归档条目扩展名只保留安全后缀，避免原文件名末尾点/空格/冒号触发路径拒收。
String sanitizeArchiveExtension(String rawExtension) {
  final trimmed = rawExtension.trim();
  if (RegExp(r'^\.[a-zA-Z0-9]{1,16}$').hasMatch(trimmed)) {
    return trimmed.toLowerCase();
  }
  return '';
}

/// ZIP 使用可移植相对路径；无论当前系统是什么，均拒绝 Windows 绝对路径。
String safeArchivePath(Directory root, String relative) {
  final portable = relative.replaceAll('\\', '/');
  final segments = portable.split('/');
  if (portable.isEmpty ||
      portable.contains('\u0000') ||
      portable.startsWith('/') ||
      RegExp(r'^[a-zA-Z]:').hasMatch(portable) ||
      segments.any((s) =>
          s == '..' ||
          s == '.' ||
          s.contains(':') ||
          s.endsWith('.') ||
          s.endsWith(' ') ||
          RegExp(r'^(con|prn|aux|nul|com[1-9]|lpt[1-9])(\.|$)',
                  caseSensitive: false)
              .hasMatch(s))) {
    throw const FormatException('备份含不安全的文件路径');
  }
  final base = p.normalize(root.absolute.path);
  final result = p.normalize(p.join(base, portable));
  if (!p.isWithin(base, result)) {
    throw const FormatException('备份文件路径越界');
  }
  return result;
}

/// 进度仅是观察者，不能把已提交的数据或有效导出包变成“失败”。
void notifyTransferProgress<T>(void Function(T)? listener, T progress) {
  try {
    listener?.call(progress);
  } catch (_) {
    // UI 已离开或观察者自身异常不影响数据操作；业务异常不在此捕获。
  }
}
