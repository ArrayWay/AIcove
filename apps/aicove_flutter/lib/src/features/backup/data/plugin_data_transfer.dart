import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../../../core/storage/app_data_directory.dart';
import '../../memory/data/sqlite_memory_store.dart';
import '../../memory/domain/memory_item.dart';
import '../../plugins/tts/tts_config.dart';
import 'transfer_safety.dart';

/// 记忆、音色预设、酒馆预设的备份打包与还原。
///
/// 这三类数据都不属于「某个角色的聊天记录」：记忆按角色隔离，音色与酒馆
/// 预设则是全局的。它们原先完全不在备份范围内，用户重装或换机后必须手工
/// 重建，因此单独成一个模块，避免和会话导入的事务逻辑纠缠。
///
/// 写入顺序原则：SQLite 里的记忆跟着会话事务一起提交；SharedPreferences
/// 与文件系统无法回滚，必须放在事务提交之后（和模型配置同样的规则）。

/// 记忆导出文件名。
const String kMemoryArchiveFileName = 'memory.json';

/// 音色预设导出文件名。
const String kVoicePresetsArchiveFileName = 'voice_presets.json';

/// 酒馆预设导出目录名。
const String kTavernArchiveDirectoryName = 'tavern_presets';

/// 酒馆默认选择（plugin_settings.json）在备份里的文件名。
const String kTavernSettingsArchiveFileName = 'plugin_settings.json';

/// 三类插件数据的归档版本。
const int kPluginArchiveVersion = 1;

/// 记忆条目在备份里的形状。
class MemoryTransferRecord {
  const MemoryTransferRecord({
    required this.id,
    required this.ownerId,
    required this.layer,
    required this.title,
    required this.content,
    required this.sourceIds,
    required this.locked,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String ownerId;
  final String layer;
  final String title;
  final String content;
  final List<String> sourceIds;
  final bool locked;
  final int createdAt;
  final int updatedAt;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'owner_id': ownerId,
        'layer': layer,
        'title': title,
        'content': content,
        'source_ids': sourceIds,
        'locked': locked,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };

  /// 改归属：导入冲突导致角色换新 ID 时使用。
  MemoryTransferRecord renamedOwner(String newOwnerId) =>
      MemoryTransferRecord(
        id: id,
        ownerId: newOwnerId,
        layer: layer,
        title: title,
        content: content,
        sourceIds: sourceIds,
        locked: locked,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

  /// 解析一条记忆；字段缺失或类型不符时返回 null，由调用方决定是跳过还是报错。
  static MemoryTransferRecord? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id'];
    final ownerId = raw['owner_id'];
    final layer = raw['layer'];
    final title = raw['title'];
    final content = raw['content'];
    if (id is! String || id.trim().isEmpty) return null;
    if (ownerId is! String || ownerId.trim().isEmpty) return null;
    if (layer is! String || MemoryLayers.parse(layer) == null) return null;
    if (title is! String || content is! String) return null;
    final sourceIds = raw['source_ids'];
    return MemoryTransferRecord(
      id: id,
      ownerId: ownerId,
      layer: layer,
      title: title,
      content: content,
      sourceIds: sourceIds is List
          ? sourceIds.whereType<String>().toList(growable: false)
          : const <String>[],
      locked: raw['locked'] == true,
      createdAt: raw['created_at'] is int ? raw['created_at'] as int : 0,
      updatedAt: raw['updated_at'] is int ? raw['updated_at'] as int : 0,
    );
  }
}

/// 记忆层的字符串常量（与 `MemoryLayer` 的持久化值一致）。
class MemoryLayers {
  const MemoryLayers._();

  static const String core = 'core';
  static const String archive = 'archive';

  /// 只接受已知的两层，防止坏包塞入无法渲染的层级。
  static String? parse(String value) {
    switch (value.trim()) {
      case core:
        return core;
      case archive:
        return archive;
      default:
        return null;
    }
  }
}

/// 从数据库读出指定角色的全部记忆。
///
/// 记忆按 `owner_id` 隔离，导出时只带走用户勾选的角色，避免把别人的记忆
/// 塞进同一个包里。读取后用 `saveByUser` 之外的路径写回，所以这里直接取原始行。
Future<List<MemoryTransferRecord>> readMemories(
  SqliteMemoryStore store,
  Iterable<String> ownerIds,
) async {
  final records = <MemoryTransferRecord>[];
  for (final ownerId in ownerIds) {
    final items = await store.list(ownerId);
    for (final item in items) {
      records.add(MemoryTransferRecord(
        id: item.id,
        ownerId: item.ownerId,
        layer: item.layer.name,
        title: item.title,
        content: item.content,
        sourceIds: item.sourceIds,
        locked: item.locked,
        createdAt: item.createdAt.millisecondsSinceEpoch,
        updatedAt: item.updatedAt.millisecondsSinceEpoch,
      ));
    }
  }
  return records;
}

/// 把记忆写回数据库，并同步全文索引。
///
/// 走 `saveByUser` 之外的低层写入：备份里的记忆可能已经锁定、时间戳也必须
/// 保持原样，而 `saveByUser` 会强制 `locked = true` 并改写时间。
/// 因此这里先落 `memory_items`，再重建 `memory_items_fts` 索引（与
/// `SqliteMemoryStore._write` 完全一致的写法，否则搜索会失效）。
///
/// 已存在的同 id 记忆会被覆盖，因为用户主动勾了「角色记忆」就是要求对齐来源。
Future<int> restoreMemories(
  SqliteMemoryStore store,
  Iterable<MemoryTransferRecord> records,
) async {
  var written = 0;
  for (final record in records) {
    final layer = MemoryLayer.parse(record.layer);
    final title = record.title.trim();
    if (title.isEmpty || title.length > kMemoryTitleMaxChars) continue;
    final content = record.content.trim();
    if (content.isEmpty) continue;
    final clampedContent = content.length > kMemoryContentMaxChars
        ? content.substring(0, kMemoryContentMaxChars)
        : content;
    final item = MemoryItem(
      id: record.id,
      ownerId: record.ownerId,
      layer: layer,
      title: title,
      content: clampedContent,
      sourceIds: record.sourceIds,
      locked: record.locked,
      createdAt: record.createdAt > 0
          ? DateTime.fromMillisecondsSinceEpoch(record.createdAt)
          : DateTime.now(),
      updatedAt: record.updatedAt > 0
          ? DateTime.fromMillisecondsSinceEpoch(record.updatedAt)
          : DateTime.now(),
    );
    await store.writeForTransfer(item);
    written++;
  }
  return written;
}

/// 音色预设的备份载荷。
///
/// `presets` 是 TtsConfig.voicePresets 的原始 JSON；`audio` 记录需要一起搬迁的
/// 本地参考音频，键为音频在备份里的相对路径，值为原 `localAudioPath`。
class VoicePresetsTransferPayload {
  const VoicePresetsTransferPayload({
    required this.presets,
    required this.selectedPresetId,
    required this.defaultPresetId,
    required this.audio,
  });

  final List<Map<String, dynamic>> presets;
  final String? selectedPresetId;
  final String? defaultPresetId;

  /// 备份内相对路径 -> 原机器上的绝对路径。
  final Map<String, String> audio;

  bool get isEmpty => presets.isEmpty && audio.isEmpty;

  /// 音频已经复制到本机后，把预设里的 `localAudioPath` 指向新路径。
  ///
  /// [restored] 是「原机器绝对路径 -> 本机新路径」。指向别处的路径一律清空，
  /// 免得还原后的预设引用一个本机不存在的文件。
  VoicePresetsTransferPayload withRestoredAudio(Map<String, String> restored) {
    final rewritten = presets.map((preset) {
      final current = preset['localAudioPath'];
      if (current is! String || current.isEmpty) {
        return preset;
      }
      final next = restored[current];
      return <String, dynamic>{...preset, 'localAudioPath': next};
    }).toList(growable: false);
    return VoicePresetsTransferPayload(
      presets: rewritten,
      selectedPresetId: selectedPresetId,
      defaultPresetId: defaultPresetId,
      audio: restored,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'version': kPluginArchiveVersion,
        'selected_preset_id': selectedPresetId,
        'default_preset_id': defaultPresetId,
        'presets': presets,
        'audio': audio,
      };

  static VoicePresetsTransferPayload? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final version = raw['version'];
    if (version is! int || version < 1 || version > kPluginArchiveVersion) {
      return null;
    }
    final presets = raw['presets'];
    if (presets is! List) return null;
    final audio = <String, String>{};
    final audioRaw = raw['audio'];
    if (audioRaw is Map) {
      audioRaw.forEach((key, value) {
        if (key is String && value is String) audio[key] = value;
      });
    }
    return VoicePresetsTransferPayload(
      presets: presets
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList(growable: false),
      selectedPresetId: raw['selected_preset_id'] is String
          ? raw['selected_preset_id'] as String
          : null,
      defaultPresetId: raw['default_preset_id'] is String
          ? raw['default_preset_id'] as String
          : null,
      audio: audio,
    );
  }
}

/// 音色参考音频在备份中的相对路径前缀。
const String kVoiceAudioArchivePrefix = 'files/voice/';

/// 把一份音色预设的本地参考音频接到备份里。
///
/// 音频超过 20 MB 或扩展名不受支持时返回 null：预设本体仍会导出，
/// 只是引用音频留空，由调用方计入缺失项，绝不静默生成坏包。
Future<String?> stageVoiceAudio(
  Directory exportDir,
  String sourcePath,
  String presetId,
) async {
  final trimmed = sourcePath.trim();
  if (trimmed.isEmpty) return null;
  final file = File(trimmed);
  if (!await file.exists()) return null;
  final length = await file.length();
  if (length <= 0 || length > 20 * 1024 * 1024) return null;
  final extension = sanitizeArchiveExtension(p.extension(trimmed));
  if (!const ['.wav', '.mp3', '.m4a', '.flac', '.ogg', '.aac']
      .contains(extension)) {
    return null;
  }
  // 预设 id 可能含路径分隔符或点号，只保留字母数字与下划线，其余折成下划线。
  final safeId = presetId.replaceAll(RegExp(r'[^A-Za-z0-9_]'), '_');
  final relative = '$kVoiceAudioArchivePrefix$safeId$extension';
  final target = File(
    p.join(exportDir.path, relative.replaceAll('/', p.separator)),
  );
  await target.parent.create(recursive: true);
  await file.copy(target.path);
  return relative;
}

/// 插件数据目录的解析器；单元测试可注入临时目录绕过 path_provider。
typedef PluginDirectoryResolver = Future<Directory> Function();

/// 音色预设的落盘目录（与 `VoicePresetApplication.importAudio` 保持一致）。
Future<Directory> voicePresetsDirectory({PluginDirectoryResolver? rootResolver}) async {
  final root = await (rootResolver ?? appDataDirectory)();
  return Directory(p.join(root.path, 'voice_presets'));
}

/// 酒馆预设的落盘目录（与 `SillyTavernPresetStore` 保持一致）。
Future<Directory> tavernPresetsDirectory({PluginDirectoryResolver? rootResolver}) async {
  final root = await (rootResolver ?? appDataDirectory)();
  return Directory(p.join(root.path, 'aicove', 'sillytavern_presets'));
}

/// 收集本机全部音色参考音频，供导出阶段打包。
///
/// 只收 `localAudioPath` 指向真实文件的预设；内置预设与远程音色不涉及文件。
Future<Map<String, String>> collectVoiceAudio(
  List<VoicePreset> presets,
) async {
  final result = <String, String>{};
  for (final preset in presets) {
    final path = preset.localAudioPath?.trim();
    if (path == null || path.isEmpty) continue;
    if (!await File(path).exists()) continue;
    result[preset.id] = path;
  }
  return result;
}

/// 把 `voice_presets.json` 写成字节，供导出器直接塞进压缩包。
List<int> encodeVoicePresetsPayload(VoicePresetsTransferPayload payload) =>
    utf8.encode(const JsonEncoder.withIndent('  ').convert(payload.toJson()));

/// 恢复音色参考音频，并把预设里的 `localAudioPath` 改写成新位置。
///
/// 返回「原路径 -> 新路径」的映射。音频在包内缺失时不做映射，由调用方
/// 把对应预设的 `localAudioPath` 置空——预设本体仍可用，只是参考音频失效，
/// 这比让整次导入失败更符合用户预期。
Future<Map<String, String>> restoreVoiceAudio(
  Map<String, String> audio,
  Directory importDir, {
  PluginDirectoryResolver? rootResolver,
}) async {
  if (audio.isEmpty) return const {};
  final targetDir = await voicePresetsDirectory(rootResolver: rootResolver);
  await targetDir.create(recursive: true);
  final restored = <String, String>{};
  for (final entry in audio.entries) {
    final relative = entry.key;
    final originalPath = entry.value;
    File staged;
    try {
      staged = File(safeArchivePath(importDir, relative));
    } on FormatException {
      continue;
    }
    if (!await staged.exists()) continue;
    final extension = p.extension(staged.path).toLowerCase();
    if (!const ['.wav', '.mp3', '.m4a', '.flac', '.ogg', '.aac']
        .contains(extension)) {
      continue;
    }
    final target = File(p.join(targetDir.path, p.basename(staged.path)));
    await staged.copy(target.path);
    restored[originalPath] = target.path;
  }
  return restored;
}

/// 导出时收集酒馆预设文件。
///
/// 返回「备份内相对路径 -> 源文件」的映射；不存在的文件不写入，避免坏包。
Future<Map<String, File>> collectTavernFiles({
  PluginDirectoryResolver? rootResolver,
}) async {
  final directory = await tavernPresetsDirectory(rootResolver: rootResolver);
  if (!await directory.exists()) return const {};
  final result = <String, File>{};
  final presetPattern = RegExp(r'^st_preset_[a-f0-9]{24}\.json$');
  await for (final entity in directory.list(followLinks: false)) {
    if (entity is! File) continue;
    final name = p.basename(entity.path);
    final isPreset = presetPattern.hasMatch(name);
    final isSettings = name == kTavernSettingsArchiveFileName;
    if (!isPreset && !isSettings) continue;
    result['$kTavernArchiveDirectoryName/$name'] = entity;
  }
  return result;
}

/// 还原酒馆预设文件。
///
/// 同名文件已存在时保留本机版本（旧备份不该覆盖新的手工配置），
/// 只有本机没有时才落盘。返回实际写入的预设数量。
Future<int> restoreTavernFiles(
  Directory importDir, {
  PluginDirectoryResolver? rootResolver,
}) async {
  final source = Directory(p.join(importDir.path, kTavernArchiveDirectoryName));
  if (!await source.exists()) return 0;
  final targetDir = await tavernPresetsDirectory(rootResolver: rootResolver);
  await targetDir.create(recursive: true);
  final presetPattern = RegExp(r'^st_preset_[a-f0-9]{24}\.json$');
  var restored = 0;
  await for (final entity in source.list(followLinks: false)) {
    if (entity is! File) continue;
    final name = p.basename(entity.path);
    if (!presetPattern.hasMatch(name) &&
        name != kTavernSettingsArchiveFileName) {
      continue;
    }
    // 先校验 JSON 结构，坏文件不落盘。
    try {
      final decoded = jsonDecode(await entity.readAsString());
      if (decoded is! Map) continue;
      if (name.startsWith('st_preset_') && decoded['rawPreset'] is! Map) {
        continue;
      }
    } on FormatException {
      continue;
    }
    final target = File(p.join(targetDir.path, name));
    if (await target.exists()) continue;
    await entity.copy(target.path);
    if (name.startsWith('st_preset_')) restored++;
  }
  return restored;
}

