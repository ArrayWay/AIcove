import 'dart:convert';
import 'dart:io';

import '../../../core/media/media_asset.dart';
import '../../../core/media/media_store.dart';
import '../../../core/models/image_generation_snapshot.dart';
import '../../../core/models/message_block.dart' show taskReceiptExportLine, EmojiBlock, MessageBlock;

import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:uuid/uuid.dart';

import '../models/export_format.dart';
import '../../../core/database/repositories/repositories.dart';
import '../../../core/database/database.dart' show Message;
import '../../memory/data/sqlite_memory_store.dart';
import '../../plugins/tts/tts_config.dart';
import '../../stickers/sticker_library.dart';
import '../../chat/id_gen.dart';
import '../../chat/services/chat_message_processor.dart';
import '../../chat/services/chat_message_projection_codec.dart';
import '../../chat/services/chat_types.dart' show ReplyRound;
import 'plugin_data_transfer.dart';
import 'provider_transfer.dart';
import 'transfer_safety.dart';

/// 素材引用的解析结果。
///
/// 必须区分「正常跳过」和「真的缺失」：远程 URL、内联 data、内置资源
/// 本来就不需要打包，把它们算成缺失会让用户看到一堆假警告。
class _SourceResolution {
  const _SourceResolution._(this.file, this.skipped);

  const _SourceResolution.found(File file) : this._(file, false);
  const _SourceResolution.missing() : this._(null, false);
  const _SourceResolution.skip() : this._(null, true);

  /// 可打包的本机文件；为 null 表示没有可打包内容。
  final File? file;

  /// true 表示该引用本就不参与打包（远程/内联/内置资源）。
  final bool skipped;
}

/// 会话导出服务
class ConversationExporter {
  final Future<MediaStore> Function() _mediaStoreResolver;
  final ConversationRepository _convRepo;
  final MessageRepository _msgRepo;
  final MessageBlockRepository _blockRepo;
  final Future<Directory> Function() _temporaryDirectoryResolver;
  final Future<Directory> Function() _documentsDirectoryResolver;
  final Future<Directory?> Function() _externalStorageDirectoryResolver;
  final Future<String> Function() _appVersionResolver;
  final Future<Directory> Function()? _outputDirectoryResolver;

  /// 记忆存在 SQLite 的 `memory_items` 里，按角色隔离。
  final SqliteMemoryStore? _memoryStore;

  /// 音色预设存在 `aicove.plugins.tts.config` 里，属于全局插件配置。
  final Future<TtsConfig> Function()? _ttsConfigResolver;

  ConversationExporter({
    Future<MediaStore> Function()? mediaStoreResolver,
    required ConversationRepository convRepo,
    required MessageRepository msgRepo,
    required MessageBlockRepository blockRepo,
    Future<Directory> Function()? temporaryDirectoryResolver,
    Future<Directory> Function()? documentsDirectoryResolver,
    Future<Directory?> Function()? externalStorageDirectoryResolver,
    Future<String> Function()? appVersionResolver,
    Future<Directory> Function()? outputDirectoryResolver,
    SqliteMemoryStore? memoryStore,
    Future<TtsConfig> Function()? ttsConfigResolver,
  })  : _mediaStoreResolver = mediaStoreResolver ?? (() => MediaStore.shared),
        _convRepo = convRepo,
        _msgRepo = msgRepo,
        _blockRepo = blockRepo,
        _temporaryDirectoryResolver =
            temporaryDirectoryResolver ?? getTemporaryDirectory,
        _documentsDirectoryResolver =
            documentsDirectoryResolver ?? getApplicationDocumentsDirectory,
        _externalStorageDirectoryResolver =
            externalStorageDirectoryResolver ?? getExternalStorageDirectory,
        _appVersionResolver = appVersionResolver ?? _defaultAppVersionResolver,
        _outputDirectoryResolver = outputDirectoryResolver,
        _memoryStore = memoryStore,
        _ttsConfigResolver = ttsConfigResolver;

  /// 读取指定角色的记忆。
  ///
  /// 没注入记忆库时直接报错：静默写一份空的 `memory.json` 会让用户以为
  /// 记忆已备份，恢复后却一片空白，这比导出失败更糟。
  Future<List<MemoryTransferRecord>> _collectMemories(
    List<String> conversationIds,
  ) async {
    final store = _memoryStore;
    if (store == null) {
      throw const FormatException('记忆导出未就绪，请重启 App 后重试');
    }
    return readMemories(store, conversationIds);
  }

  /// 收集音色预设本体，并把本地参考音频复制进 `files/voice/`。
  ///
  /// 预设全部带走（包括内置与远程音色），因为角色的 `voiceFile` 直接指向
  /// 预设 id，只带一部分会让恢复后的角色绑定指向不存在的预设。
  Future<VoicePresetsTransferPayload?> _collectVoicePresets(
    Directory exportDir,
    Directory filesDir,
  ) async {
    final resolver = _ttsConfigResolver;
    if (resolver == null) return null;
    final config = await resolver();
    final presets = config.voicePresets;
    final audio = await collectVoiceAudio(presets);
    final audioRelative = <String, String>{};
    for (final entry in audio.entries) {
      final relative = await stageVoiceAudio(exportDir, entry.value, entry.key);
      if (relative == null) {
        // 音频读不到就把它从预设里摘掉，避免恢复后指向一台不存在的机器路径。
        continue;
      }
      audioRelative[relative] = entry.value;
    }
    final presetJson = <Map<String, dynamic>>[];
    for (final preset in presets) {
      final json = preset.toJson();
      final path = preset.localAudioPath;
      if (path != null && path.trim().isNotEmpty) {
        final matched = audioRelative.entries
            .where((e) => e.value == path.trim())
            .map((e) => e.key)
            .firstOrNull;
        if (matched == null) {
          json['localAudioPath'] = null;
        }
      }
      presetJson.add(json);
    }
    return VoicePresetsTransferPayload(
      presets: presetJson,
      selectedPresetId: config.selectedVoicePresetId,
      defaultPresetId: config.defaultVoicePresetId,
      audio: audioRelative,
    );
  }


  /// 导出多个会话
  Future<ExportResult> exportConversations({
    required List<String> conversationIds,
    ExportOptions options = const ExportOptions(),
    void Function(ExportProgress)? onProgress,
  }) async {
    conversationIds = List.unmodifiable(conversationIds);
    validateTransferScopes(options.scopes);
    final password = normalizeBackupPassword(options.password);
    final scopes = normalizeTransferScopes(options.scopes);
    final includeProviders = scopes.contains(SyncScope.providersConfig);
    final includeProviderKeys = scopes.contains(SyncScope.providersKeys);
    final includeMemory = scopes.contains(SyncScope.memory);
    final includeVoicePresets = scopes.contains(SyncScope.voicePresets);
    final includeTavernPresets = scopes.contains(SyncScope.tavernPresets);
    // 记忆、音色、酒馆都不依附具体角色，只勾这些也能导出一份完整的备份。
    if (conversationIds.toSet().length != conversationIds.length ||
        (!transferScopesAllowEmptySelection(scopes) && conversationIds.isEmpty)) {
      throw const FormatException('请选择有效且不重复的角色');
    }
    final includeCards = scopes.contains(SyncScope.characterCards);
    final includeSettings = scopes.contains(SyncScope.characterSettings);
    void report(ExportProgress progress) =>
        notifyTransferProgress(onProgress, progress);
    report(const ExportProgress(
      ExportPhase.preparing,
      0.0,
      message: '准备导出...',
    ));

    // 1. 创建临时目录
    final tempDir = await _temporaryDirectoryResolver();
    final exportId = const Uuid().v4();
    final exportDir = await tempDir.createTemp('export_');
    final filesDir = Directory(p.join(exportDir.path, 'files'));
    await filesDir.create();

    // 模型配置存在 SharedPreferences 里，与数据库无关；先读出来再打包。
    final providerData = includeProviders
        ? await loadProviderTransferData(includeKeys: includeProviderKeys)
        : null;
    if (includeProviders && providerData == null) {
      throw const FormatException('本机还没有任何模型配置可供导出');
    }
    final providerSummary = ProviderTransferSummary.fromData(providerData);

    // 表情包引用是相对 `stickers/files/` 的，重定位依赖表情库已加载。
    // 不预加载会把「其实存在」的表情误判为缺失，导出成空引用。
    await StickerLibrary.ensureLoaded();

    try {
      // 2. 查询数据
      report(const ExportProgress(
        ExportPhase.queryingData,
        0.1,
        message: '查询数据...',
      ));

      final conversations = <Map<String, dynamic>>[];
      final allMessages = <Map<String, dynamic>>[];
      final fileMapping = <String, String>{}; // (注释已丢失)
      int totalFileCount = 0;
      // 记录确实读不到本体的素材，导出照常完成，由界面如实告知用户。
      final missingItems = <ExportMissingItem>[];
      void recordMissing(String kind, String conversationName, String reference) {
        missingItems.add(ExportMissingItem(
          kind: kind,
          conversationName: conversationName,
          reference: reference,
        ));
      }

      // 只有「既没打包进 files/，也没有可移植引用」才是真的缺失。
      // 远程地址与内置资源本身能随包带走，算成缺失就是误报。
      void recordIfUsableMissing(
          String kind, String conversationName, String reference) {
        if (fileMapping.containsKey(reference)) return;
        if (_portableImageReference(reference) != null) return;
        recordMissing(kind, conversationName, reference);
      }

      for (var i = 0; i < conversationIds.length; i++) {
        final convId = conversationIds[i];
        final progress = 0.1 + (0.3 * i / conversationIds.length);

        // 查询会话
        final dbConv = await _convRepo.getById(convId);
        if (dbConv == null || dbConv.deletedAt != null) {
          throw const FormatException('选中的角色已不存在，请重新选择');
        }

        // 查询消息（全部）
        final dbMsgs = scopes.contains(SyncScope.chatHistory)
            ? await _msgRepo.getAllByConversationOrderedStable(convId)
            : <Message>[];
        final messageIds = dbMsgs.map((m) => m.id).toList();
        final dbBlocks = await _blockRepo.getByMessages(messageIds);

        if (dbBlocks.any((block) => block.type == 'video')) {
          throw const FormatException('暂不支持备份视频块及缩略图，请取消聊天记录；不会生成不完整的备份。');
        }

        // (注释已丢失)
        final blocksByMsgId = <String, List<Map<String, dynamic>>>{};
        // 历史版本把 file/code/error 块的外层 type 落库成 unknown。
        // 导出必须以内层 data.type 为准，否则附件会被当成未知块而漏打包。
        for (final dbBlock in dbBlocks) {
          Map<String, dynamic> decoded;
          try {
            decoded = _decodeJsonMapSafely(dbBlock.data);
          } on FormatException {
            // 单条块数据损坏只影响它自己：降级为 error 块保留占位，
            // 不能让一条坏记录把整批可恢复的聊天记录都拖下水。
            decoded = <String, dynamic>{
              'type': dbBlock.type,
              'status': 'error',
            };
          }
          blocksByMsgId.putIfAbsent(dbBlock.messageId, () => []).add({
            'id': dbBlock.id,
            'source_block_id': dbBlock.sourceBlockId,
            'type': _effectiveBlockType(dbBlock.type, decoded),
            'status': decoded['status'] == 'error' ? 'error' : dbBlock.status,
            'sort_order': dbBlock.sortOrder,
            'data': decoded,
          });
        }

        // (注释已丢失)
        report(ExportProgress(
          ExportPhase.copyingFiles,
          progress,
          message: '处理 ${dbConv.displayName} 的文件...',
        ));

        // 复制头像
        if (includeCards &&
            dbConv.avatarUrl != null &&
            dbConv.avatarUrl!.isNotEmpty) {
          final newPath = await _copyFileIfExists(
            dbConv.avatarUrl!,
            filesDir,
            'avatar_${dbConv.id}',
            onMissing: () => recordIfUsableMissing(
                'avatar', dbConv.displayName, dbConv.avatarUrl!),
          );
          if (newPath != null) {
            fileMapping[dbConv.avatarUrl!] = newPath;
            totalFileCount++;
          }
        }

        // 复制角色立绘
        if (includeCards &&
            dbConv.characterImage != null &&
            dbConv.characterImage!.isNotEmpty) {
          final newPath = await _copyFileIfExists(
            dbConv.characterImage!,
            filesDir,
            'character_${dbConv.id}',
            onMissing: () => recordIfUsableMissing(
                'characterImage', dbConv.displayName, dbConv.characterImage!),
          );
          if (newPath != null) {
            fileMapping[dbConv.characterImage!] = newPath;
            totalFileCount++;
          }
        }

        // copy chat background
        if (includeSettings &&
            dbConv.chatBackgroundImage != null &&
            dbConv.chatBackgroundImage!.isNotEmpty) {
          final newPath = await _copyFileIfExists(
            dbConv.chatBackgroundImage!,
            filesDir,
            'chat_bg_${dbConv.id}',
            onMissing: () => recordIfUsableMissing('chatBackground',
                dbConv.displayName, dbConv.chatBackgroundImage!),
          );
          if (newPath != null) {
            fileMapping[dbConv.chatBackgroundImage!] = newPath;
            totalFileCount++;
          }
        }

        // 构建会话 JSON
        conversations.add(filterTransferConversation(
          {..._buildConversationJson(dbConv, fileMapping),
            if (scopes.contains(SyncScope.chatHistory))
              'context_summaries': _normalizeSummarySourceIds(
                await _convRepo.getContextSummaries(convId),
              ),
          },
          scopes,
        ));

        // (注释已丢失)
        for (final dbMsg in dbMsgs) {
          final blocks = _withStoredMedia(
            dbMsg,
            blocksByMsgId[dbMsg.id] ?? [],
            options,
          );

          // 复制消息中的媒体文件
          for (final block in blocks) {
            final data = block['data'] as Map<String, dynamic>?;
            if (data == null) continue;

            final blockType = block['type'] as String?;
            String? filePath;

            if (blockType == 'image' && options.includeImages) {
              filePath = data['localPath'] as String? ?? data['url'] as String?;
            } else if (blockType == 'audio' && options.includeAudio) {
              filePath = data['url'] as String?;
            } else if (blockType == 'file') {
              filePath = data['filePath'] as String?;
            } else if (blockType == 'emoji' && options.includeImages) {
              filePath = data['path'] as String?;
            }

            if (filePath != null &&
                !filePath.startsWith('http') &&
                !fileMapping.containsKey(filePath)) {
              final newPath = await _copyFileIfExists(
                filePath,
                filesDir,
                block['id'] as String,
                stickerId: blockType == 'emoji' ? data['emojiId'] as String? : null,
              );
              if (newPath != null) {
                fileMapping[filePath] = newPath;
                totalFileCount++;
              }
            }
          }

          final messageJson = _buildMessageJson(dbMsg, blocks, fileMapping);
          // 以「导出后的实际数据」判定缺失：路径被剥离且没有可移植引用，
          // 才是这份备份里真的没有该素材。复制失败但仍有远程地址的不算缺失。
          for (final block in messageJson['blocks'] as List) {
            final map = block as Map<String, dynamic>;
            final data = map['data'];
            if (data is! Map<String, dynamic>) continue;
            final blockType = map['type'] as String? ?? 'unknown';
            if (!_isFileBackedBlock(blockType)) continue;
            if (!_missingAttachmentReference(blockType, data)) continue;
            // 缺失块必须在内外两层都标成 error：导入侧按内层 status 判断
            // 是否可以缺引用，只改外层会让它仍以为这是一条健康的附件块。
            data['status'] = 'error';
            map['status'] = 'error';
            recordMissing(blockType, dbConv.displayName,
                (data['localPath'] ?? data['url'] ?? data['filePath'] ?? data['path'] ?? '')
                    .toString());
          }
          allMessages.add(messageJson);
        }
      }

      // 4. 生成 JSON 文件
      report(const ExportProgress(
        ExportPhase.packaging,
        0.7,
        message: '生成导出文件...',
      ));

      // 记忆、音色、酒馆预设都不属于会话数据，单独收集后一并写入包内。
      // 缺失的记忆库或插件配置不能当作「空数据」写进备份，否则用户会以为
      // 已经备份成功，恢复时才发现什么都没有。
      final memoryRecords = includeMemory
          ? await _collectMemories(conversationIds)
          : const <MemoryTransferRecord>[];
      final voicePayload = includeVoicePresets
          ? await _collectVoicePresets(exportDir, filesDir)
          : null;
      final tavernFiles =
          includeTavernPresets
              ? await collectTavernFiles(
                  rootResolver: _documentsDirectoryResolver)
              : const <String, File>{};
      if (includeTavernPresets) {
        for (final entry in tavernFiles.entries) {
          final target =
              File(p.join(exportDir.path, entry.key.replaceAll('/', p.separator)));
          await target.parent.create(recursive: true);
          await entry.value.copy(target.path);
        }
        totalFileCount += tavernFiles.length;
      }
      if (voicePayload != null) {
        totalFileCount += voicePayload.audio.length;
      }

      // 获取应用版本
      final appVersion = await _appVersionResolver();

      // manifest.json
      final manifest = ExportManifest(
        formatVersion: kExportFormatVersion,
        appVersion: appVersion,
        exportTime: DateTime.now(),
        exportDevice: '${Platform.operatingSystem} / ${Platform.localHostname}',
        includedScopes: scopes.toList(growable: false),
        conversationCount: conversations.length,
        messageCount: allMessages.length,
        fileCount: totalFileCount,
        providerCount: providerSummary.providerCount,
      );
      await File(p.join(exportDir.path, 'manifest.json')).writeAsString(
          const JsonEncoder.withIndent('  ').convert(manifest.toJson()));

      // providers.json：仅在勾选模型配置时写入
      if (providerData != null) {
        await File(p.join(exportDir.path, kProvidersArchiveFileName))
            .writeAsString(const JsonEncoder.withIndent('  ')
                .convert(providerData));
      }

      // conversations.json
      await File(p.join(exportDir.path, 'conversations.json'))
          .writeAsString(const JsonEncoder.withIndent('  ').convert({
        'version': 1,
        'conversations': conversations,
      }));

      // messages.json
      await File(p.join(exportDir.path, 'messages.json'))
          .writeAsString(const JsonEncoder.withIndent('  ').convert({
        'version': 1,
        'messages': allMessages,
      }));

      // memory.json：只在勾选角色记忆时写入，且必须能读到记忆库。
      if (includeMemory) {
        await File(p.join(exportDir.path, kMemoryArchiveFileName))
            .writeAsString(const JsonEncoder.withIndent('  ').convert({
          'version': kPluginArchiveVersion,
          'memories': [
            for (final record in memoryRecords) record.toJson(),
          ],
        }));
      }

      // voice_presets.json：音色预设本体；参考音频已经放进 files/voice/。
      if (voicePayload != null) {
        await File(p.join(exportDir.path, kVoicePresetsArchiveFileName))
            .writeAsBytes(encodeVoicePresetsPayload(voicePayload));
      }

      // (注释已丢失)
      report(const ExportProgress(
        ExportPhase.packaging,
        0.85,
        message: '压缩文件...',
      ));

      final archive = Archive();
      await _addDirectoryToArchive(archive, exportDir, exportDir.path);

      final zipBytes = ZipEncoder(password: password).encode(archive);
      if (zipBytes == null) {
        throw Exception('ZIP 压缩失败');
      }

      // (注释已丢失)
      final dateStr = _formatDate(DateTime.now());
      String fileName;
      if (conversations.isEmpty) {
        fileName =
            'export_模型配置_${dateStr}_$exportId$kExportFileExtension';
      } else if (conversations.length == 1) {
        final name = conversations.first['display_name'] as String? ?? 'export';
        fileName =
            'export_${_sanitizeFileName(name)}_${dateStr}_$exportId$kExportFileExtension';
      } else {
        fileName =
            'export_${conversations.length}个角色_${dateStr}_$exportId$kExportFileExtension';
      }

      // (注释已丢失)
      File outputFile;
      try {
        final downloadsDir = _outputDirectoryResolver != null
            ? await _outputDirectoryResolver()
            : await _getDownloadsDirectory();
        await downloadsDir.create(recursive: true);
        outputFile = await _writeOutput(downloadsDir, fileName, zipBytes);
      } on FileSystemException {
        final fallbackDir = await _documentsDirectoryResolver();
        await fallbackDir.create(recursive: true);
        outputFile = await _writeOutput(fallbackDir, fileName, zipBytes);
      }

      // 6. 清理临时目录
      await _cleanup(exportDir);

      report(const ExportProgress(
        ExportPhase.done,
        1.0,
        message: 'Export completed',
      ));

      return ExportResult(
        filePath: outputFile.path,
        fileName: fileName,
        conversationCount: conversations.length,
        messageCount: allMessages.length,
        fileCount: totalFileCount,
        sizeBytes: await outputFile.length(),
        missingItems: List.unmodifiable(missingItems),
        providerCount: providerSummary.providerCount,
        providerKeyCount: providerSummary.keyCount,
        memoryCount: memoryRecords.length,
        voicePresetCount: voicePayload?.presets.length ?? 0,
        tavernPresetCount: tavernFiles.length,
      );
    } catch (e) {
      // 清理临时目录
      await _cleanup(exportDir);
      rethrow;
    }
  }

  Future<File> _writeOutput(
      Directory directory, String name, List<int> bytes) async {
    final target = File(p.join(directory.path, name));
    // 独占保留目标名；任何已有文件（包括其它实例刚写的）都不能覆盖。
    await target.create(exclusive: true);
    final partial = File('${target.path}.partial');
    try {
      await partial.writeAsBytes(bytes, flush: true);
      await partial.rename(target.path);
      return target;
    } catch (_) {
      for (final file in [partial, target]) {
        try {
          if (await file.exists()) await file.delete();
        } on FileSystemException {/* 不遮盖写入异常 */}
      }
      rethrow;
    }
  }

  static Future<void> _cleanup(Directory directory) async {
    try {
      if (await directory.exists()) await directory.delete(recursive: true);
    } on FileSystemException {/* 清理失败不影响已经生成的有效备份 */}
  }

  /// 把库里保存的引用解析成本机可读文件。
  ///
  /// 判定必须与聊天渲染/发送链路一致，否则会把「其实读得到」的素材误报成缺失：
  /// 1. 媒体库引用（`aicove-media://<id>`）走 [MediaStore.original]，与
  ///    `media_resolver.dart` 发送时用的是同一个 API；
  /// 2. `file://` URI 先转成本机路径，不能直接丢给 `File()`；
  /// 3. 表情包相对引用交给 [StickerLibrary.resolveLocalPath] 重定位，
  ///    该函数依赖表情库已加载，调用方需先 `ensureLoaded()`；
  /// 4. 内置资源（`assets/`、`packages/`）不是用户数据，不参与打包。
  ///
  /// 返回值区分三种情况，避免把「本来就不需要打包」误报成「缺失」。
  Future<_SourceResolution> _resolveSourceFile(
    String sourcePath, {
    String? stickerId,
  }) async {
    final trimmed = sourcePath.trim();
    if (trimmed.isEmpty) return const _SourceResolution.skip();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return const _SourceResolution.skip();
    }
    if (trimmed.startsWith('data:')) return const _SourceResolution.skip();
    if (trimmed.startsWith('assets/') || trimmed.startsWith('packages/')) {
      return const _SourceResolution.skip();
    }

    final mediaId = mediaIdFromReference(trimmed);
    if (mediaId != null) {
      try {
        return _SourceResolution.found(
          await (await _mediaStoreResolver()).original(mediaId),
        );
      } on OriginalMediaUnavailable {
        // 原图不在本机是可预期的历史状态，不是导出故障。
        return const _SourceResolution.missing();
      }
    }

    // 表情包/本地文件：先按渲染侧同样的规则重定位，再判断是否存在。
    final resolved = StickerLibrary.resolveLocalPath(
      trimmed,
      stickerId: stickerId,
    );
    final candidate = File(_toLocalFilePath(resolved));
    if (await candidate.exists()) return _SourceResolution.found(candidate);
    // 重定位失败时再试一次原始路径，避免因表情库未加载而漏扫。
    final raw = File(_toLocalFilePath(trimmed));
    if (raw.path != candidate.path && await raw.exists()) {
      return _SourceResolution.found(raw);
    }
    return const _SourceResolution.missing();
  }

  /// `file://` URI 转本机路径；普通路径原样返回。
  String _toLocalFilePath(String value) {
    final uri = Uri.tryParse(value);
    if (uri != null && uri.scheme == 'file') {
      try {
        return uri.toFilePath();
      } on UnsupportedError {
        return value;
      }
    }
    return value;
  }

  /// 复制素材并返回打包后的相对路径。
  ///
  /// [onMissing] 只在「引用指向本机素材但读不到」时触发；
  /// 远程 URL、内联 data、内置资源属于正常跳过，不会误报缺失。
  Future<String?> _copyFileIfExists(
    String sourcePath,
    Directory targetDir,
    String baseName, {
    String? stickerId,
    void Function()? onMissing,
  }) async {
    final resolution = await _resolveSourceFile(
      sourcePath,
      stickerId: stickerId,
    );
    if (resolution.skipped) return null;
    final sourceFile = resolution.file;
    if (sourceFile == null) {
      onMissing?.call();
      return null;
    }

    final ext = sanitizeArchiveExtension(p.extension(sourceFile.path));
    final targetPath = 'files/${genId('file')}$ext';
    final targetFile = File(p.join(targetDir.parent.path, targetPath));

    await sourceFile.copy(targetFile.path);
    return targetPath;
  }

  // 保留应用已有的内置资源/网络引用/合法内联图片，但不能把本机私有路径冒充可移植图片。
  String? _portableImageReference(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;
    if (trimmed.startsWith('assets/') ||
        trimmed.startsWith('http://') ||
        trimmed.startsWith('https://') ||
        isPortableDataImage(trimmed)) {
      return trimmed;
    }
    return null;
  }

  /// 归一化聊天摘要的 source_ids 为 JSON 数组。
  ///
  /// 早期群聊记忆写入方把单个消息 ID 直接 jsonEncode，库里留下
  /// `"raw_msg_x"` 这样的字符串行。导出时统一转成 `["raw_msg_x"]`，
  /// 避免把历史坏格式继续传播到新备份里。
  List<Map<String, dynamic>> _normalizeSummarySourceIds(
    List<Map<String, dynamic>> rows,
  ) => [
    for (final row in rows)
      if (row['source_ids'] is! String)
        row
      else
        () {
          dynamic decoded;
          try {
            decoded = jsonDecode(row['source_ids'] as String);
          } catch (_) {
            return row;
          }
          if (decoded is! String) return row;
          return {...row, 'source_ids': jsonEncode([decoded])};
        }(),
  ];

  /// 构建会话 JSON
  Map<String, dynamic> _buildConversationJson(
    dynamic dbConv,
    Map<String, String> fileMapping,
  ) {    return {
      'id': dbConv.id,
      'title': dbConv.title,
      'display_name': dbConv.displayName,
      'avatar_file': fileMapping[dbConv.avatarUrl] ??
          _portableImageReference(dbConv.avatarUrl),
      'character_image_file': fileMapping[dbConv.characterImage] ??
          _portableImageReference(dbConv.characterImage),
      'chat_background_image_file': fileMapping[dbConv.chatBackgroundImage] ??
          _portableImageReference(dbConv.chatBackgroundImage),
      'chat_background_mask_opacity': dbConv.chatBackgroundMaskOpacity,
      'chat_background_framing': dbConv.chatBackgroundFraming,
      'voice_file': dbConv.voiceFile,
      'persona_prompt': dbConv.personaPrompt,
      'self_address': dbConv.selfAddress,
      'address_user': dbConv.addressUser,
      'default_provider': dbConv.defaultProvider,
      'session_provider': dbConv.sessionProvider,
      'enabled_plugins': dbConv.enabledPlugins,
      'recipe_id': dbConv.recipeId,
      'thinking_levels': dbConv.thinkingLevels,
      'kind': dbConv.kind,
      'group_settings_json': dbConv.groupSettingsJson,
      'chat_background_blur_sigma': dbConv.chatBackgroundBlurSigma,
      'context_start_message_id': dbConv.contextStartMessageId,
      'created_at': _toEpochMillis(dbConv.createdAt),
      'updated_at': _toEpochMillis(dbConv.updatedAt),
      'is_pinned': dbConv.isPinned,
      'is_hidden': dbConv.isHidden,
      'is_favorite': dbConv.isFavorite,
      'is_muted': dbConv.isMuted,
      'notification_sound': dbConv.notificationSound,
    };
  }

  /// 将 DB 中已保存的媒体材料转换为 v1 本就支持的附件块。
  /// 不导出整份 raw_payload，不改原始正文，不读取当前 UI 或插件配置。
  List<Map<String, dynamic>> _withStoredMedia(
    Message message,
    List<Map<String, dynamic>> original,
    ExportOptions options,
  ) {
    // 排除媒体也适用于既有块（包括内嵌 base64），不能只停止复制文件。
    original = original
        .where((b) =>
            ((b['type'] != 'image' && b['type'] != 'emoji') ||
                options.includeImages) &&
            (b['type'] != 'audio' || options.includeAudio))
        .toList();
    if (message.rawPayload == null || message.rawPayload!.trim().isEmpty) {
      return original;
    }
    Map<String, dynamic> payload;
    try {
      // 普通文件没有图片/语音开关，关闭两项后仍需读取有效缓存中的文件。
      payload = _decodeJsonMapSafely(message.rawPayload!);
    } on FormatException {
      // 原始载荷损坏时只丢失「缓存里多出来的附件」，已落库的块仍然完整。
      // 中止整批导出会让用户连正文都拿不到，因此这里一律降级为跳过缓存。
      return original;
    }
    final media = <Map<String, dynamic>>[];
    void collect(dynamic kind, Map<String, dynamic> item,
        {String audioKey = 'url', bool nativeBlock = false}) {
      if (kind == 'video') {
        throw const FormatException('暂不支持备份视频块及缩略图，请取消聊天记录；不会生成不完整的备份。');
      }
      final selected = switch (kind) {
        'image' => options.includeImages,
        'audio' => options.includeAudio,
        'emoji' => nativeBlock && options.includeImages,
        'file' => nativeBlock,
        _ => false,
      };
      if (selected) {
        media.add(
            _normalizeStoredMedia(kind as String, item, audioKey: audioKey));
      }
    }

    // 与真实聊天还原器的优先级保持一致，避免把已被覆盖的旧附件复活。
    final semantic = message.role == 'assistant' &&
        ChatMessageProjectionCodec.hasProjectionSemantics(payload);
    final cached = semantic
        ? <Map<String, dynamic>>[]
        : _mediaObjects(payload['projectedMessages']);
    var authoritative = cached.isNotEmpty;
    if (cached.isNotEmpty) {
      for (final message in cached) {
        for (final block in _mediaObjects(message['blocks'])) {
          collect(block['type'], block, nativeBlock: true);
        }
      }
    } else if (message.role == 'assistant') {
      final supplements = _mediaObjects(payload['supplementInsertOps']);
      authoritative = semantic || supplements.isNotEmpty;
      if (supplements.isNotEmpty) {
        for (final item in supplements) {
          collect(item['kind'], item, audioKey: 'audioUrl');
        }
      } else {
        final rounds = _mediaObjects(payload['replyRounds']);
        final contents = rounds.isEmpty
            ? _mediaObjects(payload['pluginContents'])
            : [for (final round in rounds) ..._mediaObjects(round['pluginContents'])];
        final audioResults = _mediaObjects(payload['toolAudioResults']);
        authoritative = semantic || contents.isNotEmpty || audioResults.isNotEmpty;
        for (final item in contents) {
          collect(item['type'], item, audioKey: 'localPath');
        }
        for (final item in audioResults) {
          collect('audio', item, audioKey: 'audioUrl');
        }
      }
      // Replay only the saved, pure projection algorithm. Events are not plugin
      // execution: matching text/rounds decide which sticker occurrences exist.
      final rounds = ChatMessageProjectionCodec.replyRounds(payload);
      final rebuilt = const ChatMessageProcessor().buildAssistantMessages(
        rawMessageId: message.id,
        rawCreatedAt: DateTime.fromMillisecondsSinceEpoch(message.createdAt),
        replyText: ChatMessageProjectionCodec.rawReplyText(payload) ?? message.content,
        processedText: ChatMessageProjectionCodec.processedText(payload) ?? '',
        displayReplyText: ChatMessageProjectionCodec.displayReplyText(payload),
        pluginEvents: ChatMessageProjectionCodec.pluginEvents(payload),
        contents: supplements.isEmpty
            ? ChatMessageProjectionCodec.pluginContents(payload) : const [],
        replyRounds: supplements.isEmpty ? rounds : [
          for (final round in rounds)
            ReplyRound(replyText: round.replyText, rawText: round.rawText,
              processedText: round.processedText, pluginEvents: round.pluginEvents,
              reasoning: round.reasoning, toolCallIds: round.toolCallIds),
        ],
      );
      for (final projected in rebuilt.messages) {
        for (final block in projected.blocks ?? const <MessageBlock>[]) {
          if (block is EmojiBlock) {
            collect('emoji', block.toJson(), nativeBlock: true);
            authoritative = true;
          }
        }
      }
    }
    if (authoritative) {
      // 高优先级材料也会明确隐藏旧 DB 媒体，不能把两份表示简单求并集。
      final active = <String, List<Map<String, dynamic>>>{};
      for (final item in media) {
        final key = _mediaIdentity(item['type'] as String, item);
        active.putIfAbsent(key, () => []).add(item);
      }
      final positions = <String, int>{};
      final reconciled = <Map<String, dynamic>>[];
      for (final block in original) {
        if (!_isFileBackedBlock(block['type'])) {
          reconciled.add(block);
          continue;
        }
        final key = _mediaIdentity(
            block['type'] as String, block['data'] as Map<String, dynamic>);
        final candidates = active[key] ?? const [];
        final index = positions[key] ?? 0;
        if (index >= candidates.length) continue;
        positions[key] = index + 1;
        final current = candidates[index];
        // 文件引用相同也不能保留旧名称/旧表情文字；只保留标准块身份。
        reconciled.add({
          ...block,
          'status': current['status'],
          'data': {
            ...current,
            'id': block['id'],
            'messageId': message.id,
            'createdAt': DateTime.fromMillisecondsSinceEpoch(message.createdAt)
                .toIso8601String(),
          }
        });
      }
      original = reconciled;
    }
    if (media.isEmpty) return original;

    final result = original.map((b) => Map<String, dynamic>.from(b)).toList();
    final ids = result.map((b) => b['id']).toSet();
    final represented = <String, int>{};
    for (final block in original) {
      if (_isFileBackedBlock(block['type'])) {
        final key = _mediaIdentity(
            block['type'] as String, block['data'] as Map<String, dynamic>);
        represented[key] = (represented[key] ?? 0) + 1;
      }
    }
    var ordinal = 0;
    Map<String, dynamic> makeBlock(Map<String, dynamic> data, int order) {
      String id;
      do {
        id = const Uuid().v5(Namespace.url.value,
            'aicove/export-media/${message.id}/${ordinal++}');
      } while (!ids.add(id));
      return {
        'id': id,
        'source_block_id': id,
        'type': data['type'],
        'status': data['status'] ?? 'success',
        'sort_order': order,
        'data': {
          ...data,
          'id': id,
          'messageId': message.id,
          'createdAt': DateTime.fromMillisecondsSinceEpoch(message.createdAt)
              .toIso8601String()
        },
      };
    }

    // 附件存在后气泡会按 blocks 渲染，必须保留原正文，不能让正文被附件遮掉。
    if (message.content.isNotEmpty &&
        !result.any((b) => b['type'] == 'mainText')) {
      final firstOrder = result.fold<int>(
          0,
          (min, b) =>
              (b['sort_order'] as int) < min ? b['sort_order'] as int : min);
      result.insert(
          0,
          makeBlock({
            'type': 'mainText',
            'status': 'success',
            'content': message.content
          }, firstOrder - 1));
    }
    var order = result.fold<int>(
            0,
            (max, b) =>
                (b['sort_order'] as int) > max ? b['sort_order'] as int : max) +
        1;
    for (final item in media) {
      final key = _mediaIdentity(item['type'] as String, item);
      final remaining = represented[key] ?? 0;
      if (remaining > 0) {
        represented[key] = remaining - 1;
      } else {
        result.add(makeBlock(item, order++));
      }
    }
    return result;
  }

  List<Map<String, dynamic>> _mediaObjects(dynamic value) {
    if (value == null) return const [];
    if (value is! List || value.any((item) => item is! Map<String, dynamic>)) {
      throw const FormatException('聊天媒体材料损坏，已停止导出，未修改原记录。');
    }
    return value.cast<Map<String, dynamic>>();
  }

  String? _mediaString(Map<String, dynamic> data, String key) {
    final value = data[key];
    if (value == null) return null;
    if (value is! String) throw const FormatException('聊天媒体字段格式错误，已停止导出。');
    return value.isEmpty ? null : value;
  }

  Map<String, dynamic> _normalizeStoredMedia(
      String kind, Map<String, dynamic> item,
      {required String audioKey}) {
    final data = <String, dynamic>{
      'type': kind,
      'status': _mediaString(item, 'status') ?? 'success'
    };
    if (kind == 'image') {
      final snapshot = ImageGenerationSnapshot.tryRead(item['generationSnapshot']);
      if (snapshot != null) data['generationSnapshot'] = snapshot.toJson();
      for (final key in ['localPath', 'url', 'base64', 'prompt']) {
        final value = _mediaString(item, key);
        if (value != null) data[key] = value;
      }
      final caption = _mediaString(item, 'caption');
      if (!data.containsKey('prompt') && caption != null) {
        data['prompt'] = caption;
      }
      for (final key in ['width', 'height']) {
        final value = item[key];
        if (value != null) {
          if (value is! int || value < 0) {
            throw const FormatException('聊天图片尺寸格式错误，已停止导出。');
          }
          data[key] = value;
        }
      }
      if (!data.containsKey('localPath') &&
          !data.containsKey('url') &&
          !data.containsKey('base64')) {
        // 历史数据里图片本体可能早已丢失。中止整批导出会让用户连文字记录都拿不到，
        // 降级为 error 块后导入侧会渲染占位图，其余内容完整保留。
        data['status'] = 'error';
      }
    } else if (kind == 'file' || kind == 'emoji') {
      final requiredKeys = kind == 'file'
          ? ['filePath', 'fileName', 'mimeType']
          : ['path', 'emojiId'];
      for (final key in requiredKeys) {
        final value = _mediaString(item, key);
        if (value == null) {
          // 同上：缺字段只降级当前块，不中止整批导出。
          data['status'] = 'error';
          continue;
        }
        data[key] = value;
      }
      if (kind == 'file') {
        final size = item['fileSize'];
        if (size is! int || size < 0) {
          // 大小被写坏是结构性损坏，不是「附件丢了」。静默归零会让损坏的
          // 数据一路流进新备份，必须拒绝整个包裹。
          throw const FormatException('聊天文件大小格式错误，已停止导出。');
        }
        data['fileSize'] = size;
      } else {
        for (final key in ['matchedTag', 'originalText']) {
          final value = _mediaString(item, key);
          if (value != null) data[key] = value;
        }
      }
    } else {
      final url = _mediaString(item, audioKey);
      if (url == null) {
        // 语音文件丢失时保留空地址，渲染侧会回退为不可用语音条。
        data['url'] = '';
        data['status'] = 'error';
      } else {
        data['url'] = url;
      }
      final text = _mediaString(item, 'text');
      if (text != null) data['text'] = text;
      final duration = item['durationSeconds'] ?? item['durationMs'];
      if (duration != null) {
        if (duration is! num || !duration.isFinite || duration < 0) {
          // 同为结构性损坏：时长写坏不能被当成「语音缺失」悄悄吞掉。
          throw const FormatException('聊天语音时长格式错误，已停止导出。');
        }
        data['durationSeconds'] =
            duration.toDouble() / (item['durationSeconds'] == null ? 1000 : 1);
      }
    }
    return data;
  }

  bool _isFileBackedBlock(Object? type) =>
      const {'image', 'audio', 'file', 'emoji'}.contains(type);

  /// 外层 type 为 unknown 时以内层 data.type 为准。
  /// 历史版本把 FileBlock 等类型落库成 unknown，外层不携带任何类型信息。
  String _effectiveBlockType(String outer, Map<String, dynamic> data) {
    if (outer != 'unknown') return outer;
    final inner = data['type'];
    if (inner is! String || inner.isEmpty) return outer;
    return inner == 'text' ? 'mainText' : inner;
  }

  /// 附件块是否已没有任何可用引用（既无打包路径也无远程地址）。
  bool _missingAttachmentReference(String type, Map<String, dynamic> data) {
    bool present(String key) {
      final value = data[key];
      return value is String && value.trim().isNotEmpty;
    }

    // 四类附件都必须覆盖：_copyFileIfExists 在文件缺失时返回 null，
    // 路径会被剥离，此时若仍声称 success，导入侧会判定为损坏并整批拒绝。
    // 图片回退占位图、文件回退信息卡片、语音与表情包回退为不可用状态，
    // 都比让用户丢掉整批聊天记录更合理。
    return switch (type) {
      'image' => !present('localPath') && !present('url') && !present('base64'),
      'file' => !present('filePath'),
      'audio' => !present('url'),
      'emoji' => !present('path'),
      _ => false,
    };
  }

  String _mediaIdentity(String kind, Map<String, dynamic> data) => jsonEncode([
        kind,
        switch (kind) {
          'image' => data['localPath'] ?? data['url'] ?? data['base64'],
          'file' => data['filePath'],
          'emoji' => data['path'],
          _ => data['url'],
        },
      ]);

  /// 构建消息 JSON
  Map<String, dynamic> _buildMessageJson(
    dynamic dbMsg,
    List<Map<String, dynamic>> blocks,
    Map<String, String> fileMapping,
  ) {
    String? receiptLine;
    // 更新 blocks 中的文件路径
    final updatedBlocks = blocks.map((block) {
      final data = block['data'] as Map<String, dynamic>?;
      if (data == null) return block;
      // ADR0088 §4: receipts leave as one line of text, never as live cards.
      if (data['taskReceipt'] is Map) {
        receiptLine = taskReceiptExportLine(data['content'] as String? ?? '');
        return {
          ...block,
          'data': {...data, 'content': receiptLine}..remove('taskReceipt'),
        };
      }

      final newData = Map<String, dynamic>.from(data);

      // 更新各种文件路径
      for (final key in ['localPath', 'url', 'filePath', 'path']) {
        final value = newData[key];
        if (value is String && fileMapping.containsKey(value)) {
          newData[key] = fileMapping[value];
        } else if (value is String &&
            value.isNotEmpty &&
            !value.startsWith('http://') &&
            !value.startsWith('https://') &&
            !value.startsWith('assets/') &&
            !value.startsWith('data:')) {
          // 未打包或主动排除的本地附件不能留下设备私有路径。
          newData.remove(key);
        }
      }

      // 附件不再有可用引用时不能继续声称 success：导入侧会按“声明成功却
      // 缺文件”判定为损坏并整批拒绝。降级为 error 才如实表达内容已不可用。
      // 覆盖两种情况：引用被剥离，以及库里本就从未落盘（无 filePath）。
      final blockType = _effectiveBlockType(
          block['type'] as String? ?? 'unknown', newData);
      if (newData['status'] == 'success' &&
          _missingAttachmentReference(blockType, newData)) {
        newData['status'] = 'error';
      }

      return {
        ...block,
        'status': newData['status'] ?? block['status'],
        'data': newData,
      };
    }).toList();

    return {
      'id': dbMsg.id,
      'source_message_id': dbMsg.sourceMessageId,
      'conversation_id': dbMsg.conversationId,
      'role': dbMsg.role,
      'content': receiptLine ?? dbMsg.content,
      'status': dbMsg.status,
      'created_at': _toEpochMillis(dbMsg.createdAt),
      'sender_id': dbMsg.senderId,
      'blocks': updatedBlocks,
    };
  }

  /// 将目录添加到 Archive
  Future<void> _addDirectoryToArchive(
    Archive archive,
    Directory dir,
    String basePath,
  ) async {
    await for (final entity in dir.list(recursive: true)) {
      if (entity is File) {
        final relativePath = p.relative(entity.path, from: basePath);
        final bytes = await entity.readAsBytes();
        archive.addFile(ArchiveFile(
          relativePath.replaceAll('\\', '/'),
          bytes.length,
          bytes,
        ));
      }
    }
  }

  /// 获取下载目录
  Future<Directory> _getDownloadsDirectory() async {
    if (Platform.isAndroid) {
      // Android: /storage/emulated/0/Download
      final dir = Directory('/storage/emulated/0/Download');
      if (await dir.exists()) {
        return dir;
      }
      // (注释已丢失)
      final extDir = await _externalStorageDirectoryResolver();
      return extDir ?? await _documentsDirectoryResolver();
    } else if (Platform.isWindows) {
      // (注释已丢失)
      final userProfile = Platform.environment['USERPROFILE'];
      if (userProfile != null) {
        final dir = Directory(p.join(userProfile, 'Downloads'));
        if (await dir.exists()) {
          return dir;
        }
      }
    }
    // (注释已丢失)
    return await _documentsDirectoryResolver();
  }

  /// (注释已丢失)
  String _formatDate(DateTime date) {
    return '${date.year}${date.month.toString().padLeft(2, '0')}${date.day.toString().padLeft(2, '0')}';
  }

  Map<String, dynamic> _decodeJsonMapSafely(String raw) {
    if (raw.trim().isEmpty) return <String, dynamic>{};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      if (decoded is Map) {
        return decoded.map(
          (key, value) => MapEntry(key.toString(), value),
        );
      }
    } on FormatException {
      // 不带原始 JSON 内容，避免把聊天或文件路径塞进错误提示。
      throw const FormatException('聊天附件数据损坏，已停止导出；原始记录和已有备份未被修改。');
    }
    throw const FormatException('聊天附件数据格式无效，已停止导出；原始记录和已有备份未被修改。');
  }

  String _sanitizeFileName(String fileName) {
    final sanitized = fileName
        .replaceAll(RegExp(r'[\\/:*?"<>|]'), '_')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return sanitized.isEmpty ? 'export' : sanitized;
  }

  static Future<String> _defaultAppVersionResolver() async {
    final packageInfo = await PackageInfo.fromPlatform();
    return packageInfo.version;
  }

  int? _toEpochMillis(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is DateTime) return value.millisecondsSinceEpoch;
    return null;
  }
}
