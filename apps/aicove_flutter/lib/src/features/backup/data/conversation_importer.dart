import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:archive/archive_io.dart' show InputFileStream;
import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;

import 'plugin_data_transfer.dart';
import 'provider_transfer.dart';
import 'transfer_safety.dart';
import '../../../core/database/converters/database_converters.dart';
import '../../context/domain/context_summary.dart';
import '../../memory/data/sqlite_memory_store.dart';
import '../models/export_format.dart';
import '../../../core/database/database.dart';
import '../../../core/database/repositories/repositories.dart';
import '../../../core/models/message_block.dart' as domain;
import '../../chat/id_gen.dart';
import '../../../core/storage/app_data_directory.dart';
import 'package:path_provider/path_provider.dart';

/// 会话导入服务
class ConversationImporter {
  final ConversationRepository _convRepo;
  final MessageRepository _msgRepo;
  final MessageBlockRepository _blockRepo;
  final Future<Directory> Function() _temporaryDirectoryResolver;
  final Future<Directory> Function() _documentsDirectoryResolver;

  /// 记忆跟会话一起落在 SQLite 里，但写入入口必须能保留锁定状态与时间戳。
  final SqliteMemoryStore? _memoryStore;

  /// 音色预设所在的 `aicove.plugins.tts.config` 无法回滚，
  /// 因此不在导入器内部直接写，而是交给调用方在事务提交后执行。
  final Future<void> Function(VoicePresetsTransferPayload payload)?
      _voicePresetsRestorer;

  ConversationImporter({
    required ConversationRepository convRepo,
    required MessageRepository msgRepo,
    required MessageBlockRepository blockRepo,
    Future<Directory> Function()? temporaryDirectoryResolver,
    Future<Directory> Function()? documentsDirectoryResolver,
    SqliteMemoryStore? memoryStore,
    Future<void> Function(VoicePresetsTransferPayload payload)? voicePresetsRestorer,
  })  : _convRepo = convRepo,
        _msgRepo = msgRepo,
        _blockRepo = blockRepo,
        _temporaryDirectoryResolver =
            temporaryDirectoryResolver ?? getTemporaryDirectory,
        _documentsDirectoryResolver =
            documentsDirectoryResolver ?? appDataDirectory,
        _memoryStore = memoryStore,
        _voicePresetsRestorer = voicePresetsRestorer;

  /// (注释已丢失)
  Future<ImportPreview> preview(File file, {String? password}) async {
    final importDir = await _extractToTempDir(file, password);

    try {
      // 读取 manifest
      final manifestFile = File(p.join(importDir.path, 'manifest.json'));
      if (!await manifestFile.exists()) {
        throw ImportException('无效的导入文件：缺少 manifest.json');
      }

      final manifestJson = jsonDecode(await manifestFile.readAsString());
      final manifest = ExportManifest.fromJson(manifestJson);
      final providerSummary = ProviderTransferSummary.fromData(
        await _readProviderData(importDir, manifest),
      );

      // (注释已丢失)
      final isCompatible = manifest.formatVersion >= 1 &&
          manifest.formatVersion <= kExportFormatVersion;
      String? incompatibleReason;
      if (!isCompatible) {
        incompatibleReason = manifest.formatVersion < 1
            ? '文件格式版本无效'
            : '文件版本过新（v${manifest.formatVersion}），请更新 App';
      }

      final convList =
          await _readRecords(importDir, 'conversations.json', 'conversations');
      final hasHistory =
          manifest.includedScopes.contains(SyncScope.chatHistory);
      final msgList = hasHistory
          ? await _readRecords(importDir, 'messages.json', 'messages')
          : <dynamic>[];
      _validateArchiveIndex(
          manifestJson, convList, hasHistory ? msgList : null);

      // 按包声明统计；不读取旧包误夹带的未声明聊天。
      Map<String, int> messageCountByConv = {};
      Map<String, int> imageCountByConv = {};
      Map<String, int> audioCountByConv = {};
      Map<String, int?> lastMessageTimeByConv = {};

      if (hasHistory) {
        for (final msg in msgList) {
          final convId = msg['conversation_id'] as String;
          messageCountByConv[convId] = (messageCountByConv[convId] ?? 0) + 1;

          // (注释已丢失)
          final createdAt = msg['created_at'] as int?;
          if (createdAt != null) {
            final current = lastMessageTimeByConv[convId];
            if (current == null || createdAt > current) {
              lastMessageTimeByConv[convId] = createdAt;
            }
          }

          // 统计媒体文件
          final blocks = msg['blocks'] as List<dynamic>?;
          if (blocks != null) {
            for (final block in blocks) {
              final type = block['type'] as String?;
              if (type == 'image') {
                imageCountByConv[convId] = (imageCountByConv[convId] ?? 0) + 1;
              } else if (type == 'audio') {
                audioCountByConv[convId] = (audioCountByConv[convId] ?? 0) + 1;
              }
            }
          }
        }
      }

      // (注释已丢失)
      final conversations = convList.map((conv) {
        final id = conv['id'] as String;
        final lastTime = lastMessageTimeByConv[id];
        final rawAvatar = conv['avatar_file'] as String?;
        return ConversationPreview(
          id: id,
          displayName: conv['display_name'] as String? ??
              conv['title'] as String? ??
              '未知',
          avatarPath: rawAvatar == null || rawAvatar.trim().isEmpty
              ? null
              : rawAvatar,
          messageCount: messageCountByConv[id] ?? 0,
          imageCount: imageCountByConv[id] ?? 0,
          audioCount: audioCountByConv[id] ?? 0,
          lastMessageTime: lastTime != null
              ? DateTime.fromMillisecondsSinceEpoch(lastTime)
              : null,
        );
      }).toList();

      return ImportPreview(
        formatVersion: manifest.formatVersion,
        appVersion: manifest.appVersion,
        exportTime: manifest.exportTime,
        exportDevice: manifest.exportDevice,
        conversations: conversations,
        includedScopes: manifest.includedScopes,
        isCompatible: isCompatible,
        incompatibleReason: incompatibleReason,
        providerCount: providerSummary.providerCount,
        providerKeyCount: providerSummary.keyCount,
      );
    } finally {
      // 清理临时目录
      await importDir.delete(recursive: true);
    }
  }

  /// 执行导入
  Future<ImportResult> import({
    required File file,
    required List<String> selectedScopes,
    required List<String> selectedConversationIds,
    Map<String, ImportConflictResolution> conflictResolutions = const {},
    String? password,
    void Function(ImportProgress)? onProgress,
  }) async {
    selectedScopes = List.unmodifiable(selectedScopes);
    selectedConversationIds = List.unmodifiable(selectedConversationIds);
    conflictResolutions = Map.unmodifiable(conflictResolutions);
    validateTransferScopes(selectedScopes);
    final normalizedSelection = normalizeTransferScopes(selectedScopes);
    // 记忆、音色、酒馆与模型配置不依附角色；只恢复它们时不必选角色。
    if ((!transferScopesAllowEmptySelection(normalizedSelection) &&
            selectedConversationIds.isEmpty) ||
        selectedConversationIds.toSet().length !=
            selectedConversationIds.length) {
      throw ImportException('请选择有效且不重复的角色');
    }
    void report(ImportProgress progress) =>
        notifyTransferProgress(onProgress, progress);
    report(const ImportProgress(
      ImportPhase.extracting,
      0.0,
      message: '解压文件...',
    ));

    final importDir = await _extractToTempDir(file, password);
    Directory? jobFiles;
    var committed = false;

    try {
      report(const ImportProgress(
        ImportPhase.validating,
        0.1,
        message: '验证文件格式...',
      ));

      final manifestFile = File(p.join(importDir.path, 'manifest.json'));
      if (!await manifestFile.exists()) {
        throw ImportException('Invalid import file');
      }

      final manifestJson = jsonDecode(await manifestFile.readAsString());
      final manifest = ExportManifest.fromJson(manifestJson);

      if (manifest.formatVersion < 1) throw ImportException('文件格式版本无效');
      if (manifest.formatVersion > kExportFormatVersion) {
        throw ImportException('文件版本过新，请更新 App');
      }

      final scopes = selectedScopes.toSet()
        ..retainAll(manifest.includedScopes.toSet())
        ..addAll(normalizedSelection.where(
            (s) => manifest.includedScopes.contains(s)));
      validateTransferScopes(scopes);
      final includeHistory = scopes.contains(SyncScope.chatHistory);
      final includeProviders = scopes.contains(SyncScope.providersConfig);
      final includeProviderKeys = scopes.contains(SyncScope.providersKeys);
      final includeMemory = scopes.contains(SyncScope.memory);
      final includeVoicePresets = scopes.contains(SyncScope.voicePresets);
      final includeTavernPresets = scopes.contains(SyncScope.tavernPresets);
      final providerData =
          includeProviders ? await _readProviderData(importDir, manifest) : null;
      if (includeProviders && providerData == null) {
        throw ImportException('备份声明包含模型配置，但包内缺少 providers.json');
      }
      // 声明了就必须有：否则用户会以为记忆/音色/酒馆已经恢复。
      final memoryRecords =
          includeMemory ? await _readMemoryRecords(importDir) : const <MemoryTransferRecord>[];
      final voicePayload = includeVoicePresets
          ? await _readVoicePresets(importDir)
          : null;

      final convList = await _readRecords(
          importDir, 'conversations.json', 'conversations',
          required: selectedConversationIds.isNotEmpty);
      final msgList = includeHistory
          ? await _readRecords(importDir, 'messages.json', 'messages',
              required: selectedConversationIds.isNotEmpty)
          : <dynamic>[];
      _validateArchiveIndex(
          manifestJson, convList, includeHistory ? msgList : null);

      // (注释已丢失)
      final selectedConvs = convList
          .where((c) => selectedConversationIds.contains(c['id']))
          .map((c) {
            final source = Map<String, dynamic>.from(c as Map);
            validateTransferConversation(source, scopes);
            return _normalizeConversationFileFields(
              filterTransferConversation(source, scopes),
            );
          })
          .toList();
      if (selectedConvs.length != selectedConversationIds.length ||
          selectedConvs.map((c) => c['id']).toSet().length !=
              selectedConvs.length) {
        throw ImportException('备份中的角色缺失或 ID 重复');
      }
      final selectedMessages = msgList
          .where((m) => selectedConversationIds.contains(m['conversation_id']))
          .toList();
      _validateMessageIds(selectedMessages);

      // 获取应用数据目录
      final appDir = await _documentsDirectoryResolver();
      final filesRoot = Directory(p.join(appDir.path, 'imported_files'));
      if (await FileSystemEntity.type(filesRoot.path, followLinks: false) ==
          FileSystemEntityType.link) {
        throw ImportException('附件目录不能是符号链接');
      }
      await filesRoot.create(recursive: true);
      final filesDir = await filesRoot.createTemp('import_');
      jobFiles = filesDir;

      final result = await _convRepo.transaction(() async {
        // (注释已丢失)
        report(const ImportProgress(
          ImportPhase.importing,
          0.2,
          message: '检查冲突...',
        ));

        final conflicts = <ImportConflict>[];
        final existingConvIds = <String>{};

        for (final conv in selectedConvs) {
          final convId = conv['id'] as String;
          final existing = await _convRepo.getById(convId);
          if (existing != null) {
            existingConvIds.add(convId);
            final resolution = conflictResolutions[convId];
            if (existing.deletedAt != null &&
                (resolution == ImportConflictResolution.merge ||
                    resolution == ImportConflictResolution.replace)) {
              throw ImportException('目标角色在回收站中，请先恢复角色或导入为新副本');
            }
            conflicts.add(ImportConflict(
              type: 'conversation',
              id: convId,
              name: conv['display_name'] as String? ?? '未知',
              resolution: resolution,
            ));
          }
        }

        // 如果有未解决的冲突，返回等待用户处理
        final unresolvedConflicts =
            conflicts.where((c) => c.resolution == null).toList();
        if (unresolvedConflicts.isNotEmpty) {
          return ImportResult(
            conversationIds: [],
            messagesImported: 0,
            filesImported: 0,
            conflicts: unresolvedConflicts,
          );
        }

        // 导入数据
        final importedConvIds = <String>[];
        int messagesImported = 0;
        int filesImported = 0;
        int skipped = 0;
        // 备份里的原角色 ID -> 本机落库后的角色 ID。
        // 冲突时角色会换新 ID，记忆必须跟着改归属，否则挂到不存在的角色上。
        final ownerIdMapping = <String, String>{};

        for (var i = 0; i < selectedConvs.length; i++) {
          final conv = selectedConvs[i];
          final originalId = conv['id'] as String;
          final progress = 0.3 + (0.5 * i / selectedConvs.length);

          report(ImportProgress(
            ImportPhase.importing,
            progress,
            currentItem: conv['display_name'] as String?,
            message: '导入中 ${conv['display_name']}...',
          ));

          // (注释已丢失)
          String newConvId;
          final resolution = conflictResolutions[originalId];
          final messageIdMapping = <String, String>{};
          final blockIdMapping = <String, String>{};

          if (existingConvIds.contains(originalId)) {
            switch (resolution) {
              case ImportConflictResolution.skip:
                skipped++;
                continue;
              case ImportConflictResolution.createNew:
                newConvId = genId('conv');
                break;
              case ImportConflictResolution.merge:
              case ImportConflictResolution.replace:
                newConvId = originalId;
                if (includeHistory &&
                    resolution == ImportConflictResolution.replace) {
                  await _msgRepo.deleteByConversation(originalId);
                  await _convRepo.clearContextSummaries(originalId);
                  await _convRepo.setContextBoundary(originalId, null);
                }
                break;
              default:
                continue;
            }
          } else {
            newConvId = originalId;
          }

          // 复制文件
          final fileMapping = <String, String>{};

          // 复制头像
          final avatarFile = conv['avatar_file'] as String?;
          if (avatarFile != null) {
            final newPath = await _copyImportedFile(
              importDir,
              avatarFile,
              filesDir,
              'avatar_$newConvId',
            );
            if (newPath != null) {
              fileMapping[avatarFile] = newPath;
              filesImported++;
            }
          }

          // 复制立绘
          final characterFile = conv['character_image_file'] as String?;
          if (characterFile != null) {
            final newPath = await _copyImportedFile(
              importDir,
              characterFile,
              filesDir,
              'character_$newConvId',
            );
            if (newPath != null) {
              fileMapping[characterFile] = newPath;
              filesImported++;
            }
          }

          // copy chat background
          final chatBackgroundFile =
              conv['chat_background_image_file'] as String?;
          if (chatBackgroundFile != null) {
            final newPath = await _copyImportedFile(
              importDir,
              chatBackgroundFile,
              filesDir,
              'chat_bg_$newConvId',
            );
            if (newPath != null) {
              fileMapping[chatBackgroundFile] = newPath;
              filesImported++;
            }
          }

          // 导入会话
          if (!existingConvIds.contains(originalId) ||
              resolution == ImportConflictResolution.createNew) {
            await _importConversation(conv, newConvId, fileMapping);
          } else if (scopes.contains(SyncScope.characterCards)) {
            await _mergeBasicCard(conv, newConvId, fileMapping);
          }
          if (existingConvIds.contains(originalId) &&
              resolution != ImportConflictResolution.createNew &&
              scopes.contains(SyncScope.characterSettings)) {
            await _mergeSettings(conv, newConvId, fileMapping,
                merge: resolution == ImportConflictResolution.merge);
          }
          importedConvIds.add(newConvId);
          if (newConvId != originalId) ownerIdMapping[originalId] = newConvId;

          // 导入消息
          final convMessages =
              msgList.where((m) => m['conversation_id'] == originalId).toList();

          // 获取已有消息 ID（用于合并模式去重）
          Set<String> existingMsgIds = {};
          Set<String> existingSourceMsgIds = {};
          if (resolution == ImportConflictResolution.merge) {
            final existingMsgs =
                await _msgRepo.getAllByConversationOrderedStable(newConvId);
            _validateMergeOrder(existingMsgs, convMessages);
            existingMsgIds = existingMsgs.map((m) => m.id).toSet();
            for (final msg in convMessages) {
              final source = _sourceId(msg['source_message_id'], msg['id'] as String);
              for (final existing in existingMsgs) {
                if (existing.id == msg['id'] || existing.id == source ||
                    existing.sourceMessageId == msg['id'] || existing.sourceMessageId == source) {
                  messageIdMapping[msg['id'] as String] = existing.id;
                  break;
                }
              }
            }
            existingSourceMsgIds = {
              ...existingMsgIds,
              ...existingMsgs.map((m) => m.sourceMessageId).whereType<String>(),
            };
          }

          if (resolution == ImportConflictResolution.createNew) {
            for (final msg in convMessages) {
              final oldMsgId = msg['id'] as String;
              messageIdMapping[oldMsgId] = genId('msg');
              final blocks = msg['blocks'] as List<dynamic>? ?? const [];
              for (final block in blocks) {
                final oldBlockId = block['id'] as String?;
                if (oldBlockId == null || oldBlockId.isEmpty) continue;
                blockIdMapping[oldBlockId] = genId('blk');
              }
            }
          }

          for (final msg in convMessages) {
            final msgId = msg['id'] as String;
            final sourceMessageId = _sourceId(msg['source_message_id'], msgId);

            // 合并模式跳过已存在的消息
            if (resolution == ImportConflictResolution.merge &&
                (existingMsgIds.contains(msgId) ||
                    existingSourceMsgIds.contains(msgId) ||
                    existingSourceMsgIds.contains(sourceMessageId))) {
              skipped++;
              continue;
            }

            // 复制消息中的文件
            final blocks = msg['blocks'] as List<dynamic>?;
            if (blocks != null) {
              for (final block in blocks) {
                final data = block['data'] as Map<String, dynamic>?;
                if (data == null) continue;

                for (final key in ['localPath', 'url', 'filePath', 'path']) {
                  final filePath = data[key] as String?;
                  if (filePath != null &&
                      filePath.isNotEmpty &&
                      !filePath.startsWith('data:')) {
                    final newPath = await _copyImportedFile(
                      importDir,
                      filePath,
                      filesDir,
                      block['id'] as String,
                    );
                    if (newPath != null) {
                      fileMapping[filePath] = newPath;
                      filesImported++;
                    }
                  }
                }
              }
            }

            await _importMessage(
              msg,
              newConvId,
              fileMapping,
              overrideMessageId: messageIdMapping[msgId],
              blockIdMapping: blockIdMapping,
            );
            existingMsgIds.add(messageIdMapping[msgId] ?? msgId);
            existingSourceMsgIds.add(sourceMessageId);
            messagesImported++;
          }

          if (!includeHistory) continue;
          if (conv.containsKey('context_summaries') || conv.containsKey('context_start_message_id')) {
            final messages = await _msgRepo.getAllByConversationOrderedStable(newConvId);
            final ids = messages.map((m) => m.id).toSet();
            String? mapped(dynamic value, {bool allowForeign = false}) {
              if (value == null) return null;
              final id = messageIdMapping[value] ?? value as String;
              if (!ids.contains(id)) {
                // 群聊记忆的 owner 是成员的一对一会话，但它引用的消息属于群聊
                // 会话。全新导入时消息 ID 原样保留，群聊会话也在同一个包里，
                // 因此保留原引用即可；运行时也从不按这些 ID 回查消息。
                if (allowForeign) return id;
                throw ImportException('聊天摘要引用的消息不存在，已取消导入');
              }
              return id;
            }
            final blocks = await _blockRepo.getByMessages(ids.toList());
            final byMessage = <String, List<domain.MessageBlock>>{};
            for (final block in blocks) {
              final decoded = MessageBlockConverter.fromDb(block);
              if (decoded != null) byMessage.putIfAbsent(block.messageId, () => []).add(decoded);
            }
            final rawMessages = [for (final m in messages) MessageConverter.fromDb(m, blocks: byMessage[m.id])];
            if (resolution != ImportConflictResolution.merge && conv.containsKey('context_summaries')) {
              await _convRepo.clearContextSummaries(newConvId);
            }
            for (final item in (conv['context_summaries'] as List? ?? const [])) {
              final row = Map<String, dynamic>.from(item as Map);
              if (row['owner_id'] != originalId) throw ImportException('聊天摘要所属角色不匹配');
              // 群聊记忆跨会话引用群聊消息，且运行时只读取 summary/created_at，
              // 因此允许保留本会话之外的引用；其余摘要仍严格校验。
              final allowForeign = row['kind'] == 'group_memory';
              final decodedIds = jsonDecode(row['source_ids'] as String);
              // 兼容旧版写入方产出的单字符串格式。
              final idList = decodedIds is List ? decodedIds : [decodedIds];
              final sourceIds = idList.map((id) => mapped(id, allowForeign: allowForeign)!).toList();
              final sourceSet = sourceIds.toSet();
              row['id'] = resolution == ImportConflictResolution.createNew ? genId('summary') : row['id'];
              row['owner_id'] = newConvId;
              row['boundary_id'] = mapped(row['boundary_id'], allowForeign: allowForeign);
              row['topic_boundary'] = mapped(row['topic_boundary'], allowForeign: allowForeign);
              row['source_ids'] = jsonEncode(sourceIds);
              row['source_digest'] = contextSourceDigest(rawMessages.where((m) => sourceSet.contains(m.id)));
              await _convRepo.saveContextSummary(row);
            }
            if (conv.containsKey('context_start_message_id')) {
              await _convRepo.setContextBoundary(newConvId, mapped(conv['context_start_message_id']));
            }
          }
          final lastMessage = await _msgRepo.getLastMessageStable(newConvId);
          if (lastMessage == null) {
            await _convRepo.clearSummary(
              newConvId,
              DateTime.now().millisecondsSinceEpoch,
            );
          } else {
            await _convRepo.updateSummary(
              newConvId,
              lastMessage.content,
              lastMessage.createdAt,
            );
          }
        }

        return ImportResult(
          conversationIds: importedConvIds,
          messagesImported: messagesImported,
          filesImported: filesImported,
          skipped: skipped,
          conflicts: [],
          ownerIdMapping: ownerIdMapping,
        );
      });
      committed = result.conflicts.isEmpty;
      if (committed) {
        // 模型配置落在 SharedPreferences，数据库事务回滚管不到它。
        // 必须在事务成功提交之后再写，否则数据库回滚而配置已改 = 半提交。
        var providerCount = 0;
        if (includeProviders && providerData != null) {
          providerCount = await applyProviderTransferData(
            providerData,
            includeKeys: includeProviderKeys,
          );
        }
        // 记忆在 SQLite 里，但同样是「事务之外不能回滚的补充写入」：
        // 只有会话和附件都提交成功后才落库，避免半提交。
        if (includeMemory && memoryRecords.isNotEmpty) {
          final store = _memoryStore;
          if (store != null) {
            // 冲突时角色会拿到新 ID，记忆必须跟着改归属，
            // 否则记忆会挂在一个已经不存在的角色上，界面上永远看不到。
            final ownerMap = result.ownerIdMapping;
            await restoreMemories(
              store,
              memoryRecords.map((record) {
                final mappedOwner = ownerMap[record.ownerId];
                if (mappedOwner == null || mappedOwner == record.ownerId) {
                  return record;
                }
                return record.renamedOwner(mappedOwner);
              }),
            );
          }
        }
        // 音色预设与参考音频同理：SharedPreferences + 文件系统无法回滚。
        // 音频先落到本机目录，再把指向「新路径」的预设交给回调写配置，
        // 这样回调不需要知道导入目录在哪。
        if (includeVoicePresets && voicePayload != null) {
          final restorer = _voicePresetsRestorer;
          if (restorer != null) {
            final restoredAudio = await restoreVoiceAudio(
              voicePayload.audio,
              importDir,
              rootResolver: _documentsDirectoryResolver,
            );
            await restorer(voicePayload.withRestoredAudio(restoredAudio));
          }
        }
        // 酒馆预设是纯文件，最后写入；同名文件保留本机版本。
        if (includeTavernPresets) {
          await restoreTavernFiles(importDir,
              rootResolver: _documentsDirectoryResolver);
        }
        report(const ImportProgress(ImportPhase.done, 1.0, message: '导入完成'));
        return ImportResult(
          conversationIds: result.conversationIds,
          messagesImported: result.messagesImported,
          filesImported: result.filesImported,
          skipped: result.skipped,
          conflicts: const [],
          providerCount: providerCount,
          ownerIdMapping: result.ownerIdMapping,
        );
      }
      return result;
    } finally {
      // 独立任务目录：回滚只删除本次附件，不触碰旧角色的文件。
      if (!committed && jobFiles != null) await _cleanupDirectory(jobFiles);
      await _cleanupDirectory(importDir);
    }
  }

  /// 把备份包解压到临时目录。
  ///
  /// 全程流式：只把中央目录读进内存，条目内容按需从文件随机读取并逐个落盘，
  /// 峰值内存约等于「单个最大条目」，与备份包总大小无关。
  /// 早期实现用 `readAsBytes()` 整包读入再 `decodeBytes(verify: true)` 全量解压，
  /// 数百 MB 的备份在手机上必然 OOM（表现为「备份文件超过 256 MiB」）。
  Future<Directory> _extractToTempDir(File file, String? password) async {
    // 只限制解压后的总量，压缩包本身大小不再设上限。
    const maxExpandedBytes = 2 * 1024 * 1024 * 1024;
    const maxEntries = 10000;
    final archiveLength = await file.length();
    if (archiveLength == 0) throw ImportException('备份文件为空');
    final input = InputFileStream(file.path);
    try {
      // 先读目录和本地文件头，禁止在大小/路径预检之前启用 CRC 解压校验。
      // 密码必须在这里就传进去：ZipFile 构造时才会初始化 AES/ZipCrypto 密钥，
      // 之后再补 password 无效，读 content 会直接解密失败。
      final zipDirectory = ZipDirectory.read(input, password: password);
      if (zipDirectory.fileHeaders.length > maxEntries) {
        throw ImportException('备份文件数量超过 $maxEntries');
      }
      final encrypted =
          zipDirectory.fileHeaders.any((h) => (h.file!.flags & 0x1) != 0);
      if (encrypted && (password == null || password.isEmpty)) {
        throw BackupPasswordRequiredException('该备份已加密，请输入密码');
      }
      final tempDir = await _temporaryDirectoryResolver();
      final importDir = await tempDir.createTemp('import_');
      try {
        final paths = <String>{};
        var expanded = 0;
        // 使用原始目录而非 Archive（会合并同名条目），才能发现重复名称。
        for (final header in zipDirectory.fileHeaders) {
          final local = header.file!;
          final path = safeArchivePath(importDir, header.filename);
          final size = local.uncompressedSize ?? -1;
          if (header.filename != local.filename ||
              ((header.externalFileAttributes ?? 0) >> 16 & 0xF000) == 0xA000 ||
              !paths.add(path.toLowerCase())) {
            throw ImportException('备份含链接、重复路径或不一致的文件头');
          }
          expanded += size;
          if (size < 0 ||
              size != header.uncompressedSize ||
              expanded > maxExpandedBytes) {
            throw ImportException('备份解压后超过 2 GiB，请拆分后导入');
          }
        }
        var written = 0;
        for (final header in zipDirectory.fileHeaders) {
          final path = safeArchivePath(importDir, header.filename);
          final local = header.file!;
          if (!header.filename.endsWith('/')) {
            final List<int> content;
            try {
              content = local.content;
            } on ArchiveException {
              rethrow;
            } catch (_) {
              // archive 对 AES 密码校验失败只抛普通 Exception。
              if (!encrypted) rethrow;
              throw BackupPasswordRequiredException('密码错误，请重新输入');
            }
            written += content.length;
            if (written > maxExpandedBytes ||
                content.length != local.uncompressedSize) {
              throw ImportException('备份文件大小不一致或超限');
            }
            final output = File(path);
            await output.create(recursive: true);
            await output.writeAsBytes(content, flush: false);
          } else {
            await Directory(path).create(recursive: true);
          }
        }
        return importDir;
      } catch (_) {
        await _cleanupDirectory(importDir);
        rethrow;
      }
    } finally {
      input.close();
    }
  }

  Map<String, dynamic> _normalizeConversationFileFields(
      Map<String, dynamic> conv) {
    for (final key in [
      'avatar_file',
      'character_image_file',
      'chat_background_image_file',
    ]) {
      if (!conv.containsKey(key)) continue;
      final value = conv[key];
      if (value is String && value.trim().isEmpty) {
        conv[key] = null;
      }
    }
    return conv;
  }

  /// 读取包内的记忆。
  ///
  /// 声明了「角色记忆」却没有 `memory.json` 属于坏包，必须拒绝：
  /// 空导入会让用户以为记忆已经回来，实际上是零条。
  Future<List<MemoryTransferRecord>> _readMemoryRecords(
    Directory importDir,
  ) async {
    final file = File(p.join(importDir.path, kMemoryArchiveFileName));
    if (!await file.exists()) {
      throw ImportException('备份声明包含角色记忆，但包内缺少 memory.json');
    }
    dynamic decoded;
    try {
      decoded = jsonDecode(await file.readAsString());
    } on FormatException {
      throw ImportException('备份中的角色记忆格式损坏');
    }
    if (decoded is! Map) throw ImportException('备份中的角色记忆结构无效');
    final version = decoded['version'];
    if (version is! int || version < 1 || version > kPluginArchiveVersion) {
      throw ImportException('备份中的角色记忆版本不受支持');
    }
    final list = decoded['memories'];
    if (list is! List) throw ImportException('备份中的角色记忆缺少条目列表');
    final records = <MemoryTransferRecord>[];
    for (final raw in list) {
      final record = MemoryTransferRecord.fromJson(raw);
      // 单条坏数据跳过而不是整包失败：记忆是逐条独立的。
      if (record == null) continue;
      records.add(record);
    }
    return records;
  }

  /// 读取包内的音色预设。
  Future<VoicePresetsTransferPayload?> _readVoicePresets(
    Directory importDir,
  ) async {
    final file = File(p.join(importDir.path, kVoicePresetsArchiveFileName));
    if (!await file.exists()) {
      throw ImportException('备份声明包含音色预设，但包内缺少 voice_presets.json');
    }
    dynamic decoded;
    try {
      decoded = jsonDecode(await file.readAsString());
    } on FormatException {
      throw ImportException('备份中的音色预设格式损坏');
    }
    final payload = VoicePresetsTransferPayload.fromJson(decoded);
    if (payload == null) {
      throw ImportException('备份中的音色预设版本不受支持');
    }
    return payload;
  }

  /// 读取包内的模型配置。
  ///
  /// 只有 manifest 声明了模型配置时才会找这个文件：旧包没有它，不能当作损坏。
  /// 声明了却拿不到内容就是坏包，必须拒绝，否则用户会以为配置已恢复。
  Future<Map<String, dynamic>?> _readProviderData(
    Directory importDir,
    ExportManifest manifest,
  ) async {
    if (!manifest.includedScopes.contains(SyncScope.providersConfig)) {
      return null;
    }
    final file = File(p.join(importDir.path, kProvidersArchiveFileName));
    if (!await file.exists()) return null;
    dynamic decoded;
    try {
      decoded = jsonDecode(await file.readAsString());
    } on FormatException {
      throw ImportException('备份中的模型配置格式损坏');
    }
    if (decoded is! Map<String, dynamic>) {
      throw ImportException('备份中的模型配置结构无效');
    }
    final version = decoded['version'];
    if (version is! int || version < 1 || version > kProvidersArchiveVersion) {
      throw ImportException('备份中的模型配置版本不受支持');
    }
    if (decoded['providers'] is! List) {
      throw ImportException('备份中的模型配置缺少渠道列表');
    }
    return decoded;
  }

  /// (注释已丢失)
  Future<String?> _copyImportedFile(
    Directory importDir,
    String relativePath,
    Directory targetDir,
    String baseName,
  ) async {
    if (relativePath.trim().isEmpty ||
        relativePath.startsWith('https://') ||
        relativePath.startsWith('http://') ||
        relativePath.startsWith('assets/') ||
        isPortableDataImage(relativePath)) {
      return null;
    }
    final path = safeArchivePath(importDir, relativePath);
    if (!relativePath.replaceAll('\\', '/').startsWith('files/')) {
      throw ImportException('附件引用必须位于备份的 files 目录');
    }
    final sourceFile = File(path);
    if (await FileSystemEntity.type(path, followLinks: false) !=
            FileSystemEntityType.file ||
        !p.isWithin(await importDir.resolveSymbolicLinks(),
            await sourceFile.resolveSymbolicLinks())) {
      throw ImportException('备份附件缺失或路径不安全');
    }
    final ext = p.extension(relativePath);
    final targetPath = p.join(targetDir.path, '${genId('file')}$ext');
    await sourceFile.copy(targetPath);

    return targetPath;
  }

  static Future<void> _cleanupDirectory(Directory directory) async {
    try {
      if (await directory.exists()) await directory.delete(recursive: true);
    } on FileSystemException {
      // 清理失败最多留下独立任务的孤立文件，不能遮盖原异常或已提交的结果。
    }
  }

  Future<List<dynamic>> _readRecords(Directory directory, String name,
      String key, {bool required = true}) async {
    final file = File(p.join(directory.path, name));
    if (!await file.exists()) {
      // 只导插件数据的备份没有角色清单，不该因此判为坏包。
      if (!required) return const <dynamic>[];
      throw ImportException('无效备份：缺少 $name');
    }
    dynamic decoded;
    try {
      decoded = jsonDecode(await file.readAsString());
    } on FormatException {
      throw ImportException('备份文件 $name 格式损坏');
    }
    if (decoded is! Map || decoded[key] is! List) {
      throw ImportException('备份文件 $name 数据结构无效');
    }
    return decoded[key] as List<dynamic>;
  }

  /// 统计字段可缺省，但明确声明的数量不能与内容矛盾。
  /// 基础归属检查覆盖整个聊天索引；具体块字段仍只校验选中的角色。
  static void _validateArchiveIndex(Map<String, dynamic> manifest,
      List<dynamic> conversations, List<dynamic>? messages) {
    void count(String key, int actual) {
      final expected = manifest[key];
      if (expected != null &&
          (expected is! int || expected < 0 || expected != actual)) {
        throw ImportException('备份声明的记录数量与实际内容不一致，已取消导入');
      }
    }

    // SQLite 可存的整数范围大于 Dart DateTime；落库成功不等于能显示。
    void timestamp(dynamic record, String field) {
      final value = record[field];
      if (value != null &&
          (value is! int ||
              value < -8640000000000000 ||
              value > 8640000000000000)) {
        throw ImportException('备份时间字段 $field 无效，已取消导入');
      }
    }

    count('conversation_count', conversations.length);
    final owners = <String>{};
    for (final record in conversations) {
      final id = record is Map ? record['id'] : null;
      if (!_validArchiveId(id) || !owners.add(id)) {
        throw ImportException('备份角色标识无效或重复');
      }
      timestamp(record, 'created_at');
      timestamp(record, 'updated_at');
    }
    if (messages == null) return;
    count('message_count', messages.length);
    final ids = <String>{};
    for (final record in messages) {
      final id = record is Map ? record['id'] : null;
      final owner = record is Map ? record['conversation_id'] : null;
      if (!_validArchiveId(id) || !ids.add(id)) {
        throw ImportException('备份消息标识无效或重复');
      }
      if (owner is! String || !owners.contains(owner)) {
        throw ImportException('备份包含无法归属到角色的聊天记录，已取消导入');
      }
      _sourceId(record['source_message_id'], id);
      timestamp(record, 'created_at');
    }
  }

  // SQLite 绑定采用 UTF-8；孤立 UTF-16 代理项会被替换，导致不同 ID 合并。
  // 只接受可无损往返的标识，不能自动替换后继续导入。
  static bool _validArchiveId(dynamic id) =>
      id is String &&
      id.trim().isNotEmpty &&
      id.length <= 512 &&
      utf8.decode(utf8.encode(id)) == id;

  static String _sourceId(dynamic source, String fallback) {
    // 可选来源缺省/空白意味着未知，不能把所有新消息都归到同一个空去重键。
    if (source == null || (source is String && source.trim().isEmpty)) {
      return fallback;
    }
    if (!_validArchiveId(source)) throw ImportException('备份来源标识无效');
    return source as String;
  }

  static void _validateMessageIds(List<dynamic> messages) {
    final messageIds = <String>{};
    final blockIds = <String>{};
    bool addId(Set<String> ids, dynamic id) =>
        _validArchiveId(id) && ids.add(id);
    for (final msg in messages) {
      if (!addId(messageIds, msg['id'])) throw ImportException('消息 ID 无效或重复');
      for (final block in msg['blocks'] as List<dynamic>? ?? const []) {
        if (!addId(blockIds, block['id'])) throw ImportException('附件 ID 无效或重复');
        _sourceId(block['source_block_id'], block['id']);
      }
    }
  }

  /// 同毫秒的稳定顺序由 SQLite 插入次序决定；不能靠追加修复中间缺口。
  /// 不重排本地 rowid、不篡改时间；检测到已知矛盾时由副本导入保留包内顺序。
  static void _validateMergeOrder(
      List<Message> existing, List<dynamic> incoming) {
    final byIdentity = <String, int>{};
    for (var i = 0; i < existing.length; i++) {
      byIdentity[existing[i].id] = i;
      final source = existing[i].sourceMessageId;
      if (source != null && source.trim().isNotEmpty) byIdentity[source] = i;
    }
    final pendingTimes = <int>{};
    final lastExistingIndex = <int, int>{};
    for (final message in incoming) {
      final time = message['created_at'] as int?;
      final id = message['id'] as String;
      final index = byIdentity[id] ??
          byIdentity[_sourceId(message['source_message_id'], id)];
      if (time == null) continue; // 旧包未知时间不猜测相对位置。
      if (index == null) {
        pendingTimes.add(time);
      } else if (existing[index].createdAt == time) {
        if (pendingTimes.contains(time) ||
            index < (lastExistingIndex[time] ?? -1)) {
          throw ImportException('备份与本地的同毫秒消息顺序无法安全合并，请导入为新副本');
        }
        lastExistingIndex[time] = index;
      }
    }
  }

  /// 只更新本次明确选择且包中实际存在的基本卡片字段。
  /// 音色/插件绑定和角色设置仍留给各自的迁移流程，不能借卡片合并覆盖。
  Future<void> _mergeBasicCard(Map<String, dynamic> card, String id,
      Map<String, String> fileMapping) async {
    final existing = (await _convRepo.getById(id))!;
    Value<String?> optional(String key) => card.containsKey(key)
        ? Value(fileMapping[card[key]] ?? card[key] as String?)
        : const Value.absent();
    await _convRepo.upsert(ConversationsCompanion.insert(
      id: id,
      title: card['title'] as String? ?? existing.title,
      displayName: card['display_name'] as String? ?? existing.displayName,
      createdAt: existing.createdAt,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
      avatarUrl: optional('avatar_file'),
      characterImage: optional('character_image_file'),
      personaPrompt: card.containsKey('persona_prompt')
          ? Value(card['persona_prompt'] as String? ?? '')
          : const Value.absent(),
      selfAddress: optional('self_address'),
      addressUser: optional('address_user'),
    ));
  }

  Future<void> _mergeSettings(Map<String, dynamic> data, String id,
      Map<String, String> files, {required bool merge}) async {
    final existing = (await _convRepo.getById(id))!;
    Value<T> field<T>(String key, T Function(dynamic) convert) {
      final value = data[key];
      return value == null ? const Value.absent() : Value(convert(value));
    }
    Value<String?> nullableString(String key, String Function(dynamic) convert) {
      if (!data.containsKey(key) || (merge && data[key] == null)) return const Value.absent();
      return Value(data[key] == null ? null : convert(data[key]));
    }
    String plugins(dynamic value) => merge && existing.enabledPlugins != null
        ? jsonEncode({...((jsonDecode(existing.enabledPlugins!) as List).cast<String>()), ...((jsonDecode(value as String) as List).cast<String>())}.toList())
        : value as String;
    String levels(dynamic value) => merge && existing.thinkingLevels != null
        ? jsonEncode({...jsonDecode(existing.thinkingLevels!) as Map, ...jsonDecode(value as String) as Map})
        : value as String;
    await _convRepo.upsert(ConversationsCompanion.insert(
      id: id, title: existing.title, displayName: existing.displayName,
      createdAt: existing.createdAt, updatedAt: DateTime.now().millisecondsSinceEpoch,
      sessionProvider: nullableString('session_provider', (v) => v as String),
      enabledPlugins: nullableString('enabled_plugins', plugins),
      recipeId: nullableString('recipe_id', (v) => v as String),
      thinkingLevels: nullableString('thinking_levels', levels),
      kind: !data.containsKey('kind') || (merge && data['kind'] == null)
          ? const Value.absent() : Value(data['kind'] as String),
      groupSettingsJson: nullableString('group_settings_json', (v) => v as String),
      chatBackgroundBlurSigma: !data.containsKey('chat_background_blur_sigma') || (merge && data['chat_background_blur_sigma'] == null)
          ? const Value.absent() : Value((data['chat_background_blur_sigma'] as num?)?.toDouble()),
      defaultProvider: field('default_provider', (v) => v as String),
      chatBackgroundImage: field('chat_background_image_file', (v) => files[v] ?? v as String),
      chatBackgroundMaskOpacity: field('chat_background_mask_opacity', (v) => (v as num).toDouble()),
      chatBackgroundFraming: field('chat_background_framing', (v) => v as String),
      isPinned: field('is_pinned', (v) => v as bool),
      isHidden: field('is_hidden', (v) => v as bool),
      isFavorite: field('is_favorite', (v) => v as bool),
      isMuted: field('is_muted', (v) => v as bool),
      notificationSound: field('notification_sound', (v) => v as bool),
    ));
  }

  /// 导入会话
  Future<void> _importConversation(
    Map<String, dynamic> conv,
    String newId,
    Map<String, String> fileMapping,
  ) async {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final avatarUrl =
        fileMapping[conv['avatar_file']] ?? conv['avatar_file'] as String?;
    final characterImage = fileMapping[conv['character_image_file']] ??
        conv['character_image_file'] as String?;

    await _convRepo.upsert(ConversationsCompanion.insert(
      id: newId,
      title: conv['title'] as String? ?? conv['display_name'] as String? ?? '',
      displayName: conv['display_name'] as String? ?? '',
      avatarUrl: Value(avatarUrl),
      characterImage: Value(characterImage),
      chatBackgroundImage: Value(
        fileMapping[conv['chat_background_image_file']] ??
            conv['chat_background_image_file'] as String?,
      ),
      chatBackgroundMaskOpacity:
          Value((conv['chat_background_mask_opacity'] as num?)?.toDouble()),
      chatBackgroundFraming:
          Value(conv['chat_background_framing'] as String?),
      voiceFile: Value(conv['voice_file'] as String?),
      personaPrompt: Value(conv['persona_prompt'] as String? ?? ''),
      selfAddress: Value(conv['self_address'] as String?),
      addressUser: Value(conv['address_user'] as String?),
      defaultProvider: Value(conv['default_provider'] as String?),
      sessionProvider: Value(conv['session_provider'] as String?),
      enabledPlugins: Value(conv['enabled_plugins'] as String?),
      recipeId: Value(conv['recipe_id'] as String?),
      thinkingLevels: Value(conv['thinking_levels'] as String?),
      kind: Value(conv['kind'] as String? ?? 'direct'),
      groupSettingsJson: Value(conv['group_settings_json'] as String?),
      chatBackgroundBlurSigma: Value((conv['chat_background_blur_sigma'] as num?)?.toDouble()),
      createdAt: conv['created_at'] as int? ?? nowMs,
      updatedAt: nowMs,
      isPinned: Value(conv['is_pinned'] as bool? ?? false),
      isHidden: Value(conv['is_hidden'] as bool? ?? false),
      isFavorite: Value(conv['is_favorite'] as bool? ?? false),
      isMuted: Value(conv['is_muted'] as bool? ?? false),
      notificationSound: Value(conv['notification_sound'] as bool? ?? true),
    ));

    // 模糊背景属于可重建缓存，不在原子导入事务中触发平台/图像异步任务。
  }

  /// 先校验本轮覆盖的主要聊天块，不能等读取端吞掉解码错误后才发现丢内容。
  /// 只接受可读取的既有领域类型，不执行工具或代码。
  void _validateReadableChatBlock(String type, Map<String, dynamic> data) {
    if (type == 'unknown') return; // 原生初始化占位块没有待还原的业务内容。
    if (!const {
      'mainText',
      'thinking',
      'image',
      'audio',
      'file',
      'emoji',
      'tool',
      'code',
      'error'
    }.contains(type)) {
      throw ImportException('当前版本无法读取该聊天内容类型，已取消整批导入');
    }
    const failure = '聊天内容块损坏或当前版本无法读取，已取消整批导入';
    // 只有“声明成功”的附件块才必须带可用引用。导出侧会把附件已丢失的块
    // 降级为 error，这类块允许缺少路径，否则用户永远无法恢复历史备份。
    final claimsSuccess = data['status'] == 'success';
    if (type == 'image' &&
        claimsSuccess &&
        !['localPath', 'url', 'base64'].any((key) =>
            data[key] is String && (data[key] as String).trim().isNotEmpty)) {
      throw ImportException(failure);
    }
    if (type == 'audio') {
      final url = data['url'];
      if (claimsSuccess && (url is! String || url.trim().isEmpty)) {
        throw ImportException(failure);
      }
      final duration = data['durationSeconds'];
      if (duration != null) {
        if (duration is! num || !duration.isFinite || duration < 0) {
          throw ImportException(failure);
        }
        data['durationSeconds'] = duration.toDouble();
      }
    }
    if (type == 'file') {
      // 附件本体缺失（从未落盘或未进包）时保留卡片元数据，但不再声称成功。
      // 单个丢失附件不应让用户放弃整批可恢复的聊天记录。
      final path = data['filePath'];
      if (path is! String || path.trim().isEmpty) {
        data['status'] = 'error';
      }
      // 大小字段缺失可以补 0（历史备份只留元数据），但类型错误或负数
      // 说明数据已损坏，必须拒绝，不能静默归零把坏数据写进本地库。
      final size = data['fileSize'];
      if (size == null) {
        data['fileSize'] = 0;
      } else if (size is! int || size < 0) {
        throw ImportException(failure);
      }
    }
    if (type == 'emoji') {
      final path = data['path'];
      if (claimsSuccess && (path is! String || path.trim().isEmpty)) {
        throw ImportException(failure);
      }
    }
    try {
      // 与实际聊天读取用相同领域解码器；不触发图片解码、播放或网络请求。
      domain.MessageBlock.fromJson(data);
    } catch (_) {
      throw ImportException(failure);
    }
  }

  /// 导入消息
  Future<void> _importMessage(
    Map<String, dynamic> msg,
    String convId,
    Map<String, String> fileMapping, {
    String? overrideMessageId,
    Map<String, String> blockIdMapping = const {},
  }) async {
    final originalMsgId = msg['id'] as String;
    final msgId = overrideMessageId ?? originalMsgId;
    final nowMs = DateTime.now().millisecondsSinceEpoch;

    if (await _msgRepo.getById(msgId) != null) {
      throw ImportException('消息 ID 与本地记录冲突；已取消整批导入，请选择新建副本');
    }
    await _msgRepo.upsert(MessagesCompanion.insert(
      id: msgId,
      conversationId: convId,
      role: msg['role'] as String? ?? 'user',
      content: msg['content'] as String? ?? '',
      status: Value(msg['status'] as String? ?? 'sent'),
      createdAt: msg['created_at'] as int? ?? nowMs,
      sourceMessageId:
          Value(_sourceId(msg['source_message_id'], originalMsgId)),
      senderId: Value(msg['sender_id'] as String?),
    ));

    // 导入 blocks
    final blocks = msg['blocks'] as List<dynamic>?;
    if (blocks != null) {
      for (var i = 0; i < blocks.length; i++) {
        final block = blocks[i];
        final blockId =
            blockIdMapping[block['id'] as String?] ?? block['id'] as String;
        final data = block['data'] as Map<String, dynamic>?;
        final innerType = data?['type'];
        final normalizedInner =
            innerType == 'text' ? 'mainText' : innerType;
        final rawDeclared = block['type'] as String?;
        final declaredType = rawDeclared ?? normalizedInner ?? 'unknown';
        // 历史版本把 file/code/error 块的外层 type 落库成 unknown，
        // 此时外层不携带任何类型信息，应以内层为准而不是判定为冲突。
        final type = declaredType == 'unknown' && normalizedInner != null
            ? normalizedInner
            : (declaredType == 'text' ? 'mainText' : declaredType);
        final status = block['status'] as String? ??
            data?['status'] as String? ??
            'success';
        if (normalizedInner != null && normalizedInner != type) {
          throw ImportException('聊天内容块的内外类型不一致，已取消整批导入');
        }
        // v1 旧包可只在外层提供身份字段；内层身份始终归属于实际目标行。
        final updatedData = <String, dynamic>{
          ...?data,
          'id': blockId,
          'messageId': msgId,
          'type': type,
          'status': status,
        };
        for (final key in ['localPath', 'url', 'filePath', 'path']) {
          if (updatedData[key] != null &&
              fileMapping.containsKey(updatedData[key])) {
            updatedData[key] = fileMapping[updatedData[key]];
          }
        }
        _validateReadableChatBlock(type, updatedData);
        // 校验会把缺失引用的附件块降级为 error，落库状态必须与数据层一致。
        final effectiveStatus = updatedData['status'] as String? ?? status;

        if (await _blockRepo.getById(blockId) != null) {
          throw ImportException('附件 ID 与本地记录冲突；已取消整批导入，请选择新建副本');
        }
        await _blockRepo.upsert(MessageBlocksCompanion.insert(
          id: blockId,
          messageId: msgId,
          sourceBlockId:
              Value(_sourceId(block['source_block_id'], block['id'] as String)),
          type: type,
          status: Value(effectiveStatus),
          sortOrder: Value(block['sort_order'] as int? ?? i),
          data: jsonEncode(updatedData),
          createdAt: nowMs,
        ));
      }
    }
  }
}

/// 导入异常
class ImportException implements Exception {
  final String message;
  ImportException(this.message);

  @override
  String toString() => message;
}

/// 备份已加密但未提供密码或密码错误；界面据此弹出密码输入框。
class BackupPasswordRequiredException extends ImportException {
  BackupPasswordRequiredException(super.message);
}
