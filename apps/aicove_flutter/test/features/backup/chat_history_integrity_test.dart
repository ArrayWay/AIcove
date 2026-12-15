import 'dart:convert';
import 'dart:io';

import 'package:aicove_flutter/src/core/media/media_asset.dart';
import 'package:aicove_flutter/src/core/media/media_store.dart';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:aicove_flutter/src/core/database/database.dart'
    hide MessageBlock;
import 'package:aicove_flutter/src/core/database/repositories/repositories.dart';
import 'package:aicove_flutter/src/core/database/converters/database_converters.dart';
import 'package:aicove_flutter/src/core/models/message_block.dart';
import 'package:aicove_flutter/src/core/models/block_status.dart';
import 'package:aicove_flutter/src/features/backup/data/conversation_exporter.dart';
import 'package:aicove_flutter/src/features/backup/data/conversation_importer.dart';
import 'package:aicove_flutter/src/features/backup/models/export_format.dart';
import 'package:aicove_flutter/src/features/chat/services/chat_frontend_message_projection_service.dart';
import 'package:aicove_flutter/src/features/chat/services/chat_message_projection_codec.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final previous = driftRuntimeOptions.dontWarnAboutMultipleDatabases;
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  tearDownAll(
      () => driftRuntimeOptions.dontWarnAboutMultipleDatabases = previous);
  late AppDatabase source;
  late AppDatabase target;
  late Directory root;
  late ConversationExporter exporter;
  late MediaStore mediaStore;
  late ConversationImporter importer;
  const scopes = [SyncScope.characterCards, SyncScope.chatHistory];
  Future<Directory> dir(String name) =>
      Directory(p.join(root.path, name)).create(recursive: true);
  Future<ExportResult> exportResult(
          {bool images = true,
          bool audio = true,
          List<String> selected = scopes}) async =>
      exporter.exportConversations(
          conversationIds: ['a'],
          options: ExportOptions(
              scopes: selected,
              includeImages: images,
              includeAudio: audio));
  Future<File> export(
          {bool images = true,
          bool audio = true,
          List<String> selected = scopes}) async =>
      File((await exportResult(
              images: images, audio: audio, selected: selected))
          .filePath);
  Future<void> restore(File file) async {
    await importer.import(
        file: file, selectedScopes: scopes, selectedConversationIds: ['a']);
  }

  Future<void> block(String type, String data) async {
    await source.into(source.messageBlocks).insert(
        MessageBlocksCompanion.insert(
            id: 'block', messageId: 'm', type: type, data: data, createdAt: 2));
  }

  Future<List<MessageBlock>> loadBlocks(AppDatabase db, String id) async {
    final rows = await MessageBlockRepository(db).getByMessage(id);
    final blocks = rows.map(MessageBlockConverter.fromDb).toList();
    expect(blocks.every((b) => b != null), isTrue,
        reason: 'restored blocks must be understood by the real DB converter');
    return blocks.cast<MessageBlock>();
  }

  const imageSnapshot = ImageGenerationSnapshot(providerId: 'original-provider',
    modelId:'original-model', requestProvider:'openai',prompt:'cat',negativePrompt:'old',
    width:1024,height:768,steps:31,guidanceScale:6.5,
    basePrompt: 'cat', baseNegativePrompt: 'base negative');
  Map<String, dynamic> payloadFor(String kind, String path, String shape) {
    final base = <String, dynamic>{
      'version': 1,
      'rawReplyText': '正文',
      'processedText': '正文',
      'providerConfig': {'apiKey': 'never-export-me'}
    };
    if (shape == 'supplement') {
      return ChatMessageProjectionCodec.copyWithSupplementInsertOps(base, [
        StoredSupplementInsertOp(
            kind: kind,
            textCharsBefore: 0,
            forceAppendToTail: false,
            localPath: kind == 'image' ? path : null,
            generationSnapshot: kind == 'image' ? imageSnapshot : null,
            audioUrl: kind == 'audio' ? path : null,
            text: '语音正文'),
      ]);
    }
    if (shape == 'plugin') {
      return {
        ...base,
        'pluginContents': [
          {
            'type': kind,
            'localPath': path,
            if (kind == 'image') 'generationSnapshot': imageSnapshot.toJson(),
            if (kind == 'audio') 'durationMs': 1250
          },
        ]
      };
    }
    if (shape == 'tool') {
      return {
        ...base,
        'toolAudioResults': [
          {'audioUrl': path, 'text': '语音正文'}
        ]
      };
    }
    final data = kind == 'image'
        ? ImageBlock(id: 'cached', messageId: 'cached-message', localPath: path, generationSnapshot:imageSnapshot)
            .toJson()
        : AudioBlock(
                id: 'cached',
                messageId: 'cached-message',
                url: path,
                text: '语音正文',
                durationSeconds: 1.25)
            .toJson();
    return {
      ...base..remove('processedText'),
      'projectedMessages': [
        {
          'id': 'cached-message',
          'role': 'assistant',
          'content': '正文',
          'createdAt': 2,
          'status': 'sent',
          'blocks': [data],
        }
      ]
    };
  }

  Future<void> storePayload(Map<String, dynamic> payload) => source
      .update(source.messages)
      .write(MessagesCompanion(rawPayload: Value(jsonEncode(payload))))
      .then((_) {});

  Future<List<File>> backups() async => (await dir('output'))
      .list()
      .where((f) => f is File)
      .cast<File>()
      .toList();
  setUp(() async {
    root = await Directory.systemTemp.createTemp('aicove-history-integrity-');
    source = AppDatabase.forTesting(NativeDatabase.memory());
    target = AppDatabase.forTesting(NativeDatabase.memory());
    mediaStore = MediaStore(await dir('media'), 'test');
    exporter = ConversationExporter(
        mediaStoreResolver: () async => mediaStore,
        convRepo: ConversationRepository(source),
        msgRepo: MessageRepository(source),
        blockRepo: MessageBlockRepository(source),
        temporaryDirectoryResolver: () => dir('temp'),
        documentsDirectoryResolver: () => dir('source-docs'),
        outputDirectoryResolver: () => dir('output'),
        appVersionResolver: () async => 'test');
    importer = ConversationImporter(
        convRepo: ConversationRepository(target),
        msgRepo: MessageRepository(target),
        blockRepo: MessageBlockRepository(target),
        temporaryDirectoryResolver: () => dir('temp'),
        documentsDirectoryResolver: () => dir('target-docs'));
    await source.into(source.conversations).insert(
        ConversationsCompanion.insert(
            id: 'a',
            title: '角色',
            displayName: '角色',
            personaPrompt: const Value('基本人设'),
            createdAt: 1,
            updatedAt: 1));
    await source.into(source.messages).insert(MessagesCompanion.insert(
        id: 'm',
        conversationId: 'a',
        role: 'assistant',
        content: '正文',
        createdAt: 2));
  });
  tearDown(() async {
    await mediaStore.close();
    await source.close();
    await target.close();
    await root.delete(recursive: true);
  });

  for (final type in ['image', 'audio', 'file']) {
    test(
        'H01 selected $type missing locally exports with a reported gap and keeps old backup',
        () async {
      final old = await export();
      final bytes = await old.readAsBytes();
      final key = type == 'image'
          ? 'localPath'
          : type == 'audio'
              ? 'url'
              : 'filePath';
      await block(type, jsonEncode({key: p.join(root.path, 'missing.bin')}));
      final result = await exportResult();
      // 缺失素材不再中止导出：记入清单，其余内容照常打包。
      expect(result.missingItems.map((i) => i.kind), contains(type));
      expect(result.hasMissingItems, isTrue);
      expect(await old.readAsBytes(), bytes);
      expect((await backups()).length, 2);
      expect(await (await dir('temp')).list().toList(), isEmpty);
      // 降级后的块必须能被导入侧读回，且不再声称成功。
      await restore(File(result.filePath));
      final restored = (await loadBlocks(target, 'm'))
          .where((b) => b.type.name == type)
          .single;
      expect(restored.status, BlockStatus.error);
    });
  }
  for (final type in ['image', 'audio']) {
    test('H02 explicitly excluded missing $type must not block text backup',
        () async {
      await block(
          type,
          jsonEncode({
            type == 'image' ? 'localPath' : 'url':
                p.join(root.path, 'missing.bin')
          }));
      await restore(await export(images: false, audio: false));
      expect((await MessageRepository(target).getById('m'))!.content, '正文');
    });
  }
  for (final raw in ['{broken', '[]', 'null']) {
    test('H03 malformed nonempty block $raw degrades to error without touching source',
        () async {
      await block('image', raw);
      // 单条块数据损坏只降级它自己，不能把整批可恢复的聊天记录拖下水。
      final result = await exportResult();
      expect(result.messageCount, 1);
      final archive =
          ZipDecoder().decodeBytes(await File(result.filePath).readAsBytes());
      final message = (jsonDecode(utf8.decode(
              archive.findFile('messages.json')!.content as List<int>))['messages']
          as List).single as Map<String, dynamic>;
      final exported = (message['blocks'] as List).single as Map<String, dynamic>;
      expect(exported['status'], 'error');
      // 源数据必须原样保留，降级只发生在导出副本上。
      expect(
          (await MessageBlockRepository(source).getById('block'))!.data, raw);
    });
  }
  test('H04 card-only export ignores corrupt unselected chat', () async {
    await block('image', '{broken');
    await restore(await export(selected: [SyncScope.characterCards]));
    expect((await ConversationRepository(target).getById('a'))!.personaPrompt,
        '基本人设');
    expect(await target.select(target.messages).get(), isEmpty);
  });
  for (final field in ['avatar', 'poster']) {
    test('H05 missing selected $field is reported instead of silently disappearing',
        () async {
      final path = p.join(root.path, 'missing.png');
      await source.update(source.conversations).write(ConversationsCompanion(
          avatarUrl: field == 'avatar' ? Value(path) : const Value.absent(),
          characterImage:
              field == 'poster' ? Value(path) : const Value.absent()));
      final result = await exportResult();
      expect(result.missingItems.map((i) => i.kind),
          contains(field == 'avatar' ? 'avatar' : 'characterImage'));
      // 卡片其余字段仍要完整导出，不能因为一张图丢了就整张卡作废。
      await restore(File(result.filePath));
      expect((await ConversationRepository(target).getById('a'))!.personaPrompt,
          '基本人设');
    });
  }
  for (final reference in [
    'assets/characters/Arona.webp',
    'https://example.invalid/avatar.png'
  ]) {
    test('H06 basic card retains supported reference $reference', () async {
      await source.update(source.conversations).write(ConversationsCompanion(
          avatarUrl: Value(reference), characterImage: Value(reference)));
      final result = await exportResult();
      // 远程地址与内置资源本身随包带走，算成缺失就是误报。
      expect(result.missingItems, isEmpty);
      await restore(File(result.filePath));
      final card = (await ConversationRepository(target).getById('a'))!;
      expect([card.avatarUrl, card.characterImage, card.personaPrompt],
          [reference, reference, '基本人设']);
    });
  }
  test('H06b block with portable reference is not reported missing', () async {
    // 远程 URL 与内置资源不需要本地文件，复制失败也不该进缺失清单。
    for (final reference in [
      'https://example.invalid/remote.png',
      'assets/characters/Arona.webp'
    ]) {
      await source.delete(source.messageBlocks).go();
      await block('image', jsonEncode({'url': reference}));
      final result = await exportResult();
      expect(result.missingItems, isEmpty, reason: reference);
      await restore(File(result.filePath));
      final restored = (await loadBlocks(target, 'm')).single;
      expect(restored.status, isNot(BlockStatus.error), reason: reference);
    }
  });
  for (final kind in ['image', 'audio']) {
    for (final shape in [
      'supplement',
      'plugin',
      'cached',
      if (kind == 'audio') 'tool'
    ]) {
      test('H07 actual chat rebuild retains $shape $kind and bytes', () async {
        final media = File(
            p.join(root.path, 'supplement.${kind == 'image' ? 'png' : 'mp3'}'));
        await media.writeAsBytes([1, 2, 3]);
        final payload = payloadFor(kind, media.path, shape);
        await storePayload(payload);
        const projector = ChatFrontendMessageProjectionService();
        final before = projector.projectMessage(MessageConverter.fromDb(
            (await MessageRepository(source).getById('m'))!,
            blocks: await loadBlocks(source, 'm')));
        expect(
            before.expand((m) => m.blocks ?? <MessageBlock>[]).where(
                (b) => kind == 'image' ? b is ImageBlock : b is AudioBlock),
            hasLength(1),
            reason: 'fixture must really render media before export');
        final file = await export();
        await restore(file);
        final row = (await MessageRepository(target).getById('m'))!;
        expect([row.content, row.conversationId, row.role, row.createdAt],
            ['正文', 'a', 'assistant', 2]);
        final after = projector.projectMessage(MessageConverter.fromDb(row,
            blocks: await loadBlocks(target, 'm')));
        final mediaBlocks = after
            .expand((m) => m.blocks ?? <MessageBlock>[])
            .where((b) => kind == 'image' ? b is ImageBlock : b is AudioBlock)
            .toList();
        expect(mediaBlocks, hasLength(1));
        if (kind == 'image') {
          expect((mediaBlocks.single as ImageBlock).generationSnapshot!.toJson(), imageSnapshot.toJson());
        }
        final restoredPath = kind == 'image'
            ? (mediaBlocks.single as ImageBlock).localPath!
            : (mediaBlocks.single as AudioBlock).url;
        expect(restoredPath, startsWith(p.join(root.path, 'target-docs')));
        expect(await File(restoredPath).readAsBytes(), [1, 2, 3]);
        expect(
            after.every((m) =>
                m.sourceMessageId == 'm' &&
                m.createdAt.millisecondsSinceEpoch == 2),
            isTrue);
        expect(
            after.expand((m) => [m.content,
                ...?m.blocks?.whereType<TextBlock>().map((b) => b.content)]),
            contains('正文'));
        final archive = ZipDecoder().decodeBytes(await file.readAsBytes());
        final manifest = jsonDecode(utf8
            .decode(archive.findFile('manifest.json')!.content as List<int>));
        expect(manifest['format_version'], 1);
        final messageJson = utf8
            .decode(archive.findFile('messages.json')!.content as List<int>);
        expect(messageJson, isNot(contains('never-export-me')));
        expect(messageJson, isNot(contains('raw_payload')));
        expect(messageJson, isNot(contains(media.path)));
        expect((await MessageRepository(source).getById('m'))!.rawPayload,
            jsonEncode(payload));
        expect(await source.select(source.messageBlocks).get(), isEmpty);
      });
    }
    test('H08 excluded $kind remains excluded even inside payload', () async {
      await storePayload(
          payloadFor(kind, p.join(root.path, 'missing'), 'cached'));
      await restore(await export(images: false, audio: false));
      expect(
          (await loadBlocks(target, 'm'))
              .where((b) => b is ImageBlock || b is AudioBlock),
          isEmpty);
      expect((await MessageRepository(target).getById('m'))!.content, '正文');
    });
    test('H09 missing supplemental $kind is reported and text still exports',
        () async {
      await storePayload(
          payloadFor(kind, p.join(root.path, 'missing'), 'supplement'));
      final result = await exportResult();
      expect(result.missingItems.map((i) => i.kind), contains(kind));
      // 正文必须完整保留，不能因为一张图/一段语音丢了就整条消息作废。
      await restore(File(result.filePath));
      expect((await MessageRepository(target).getById('m'))!.content, '正文');
    });
  }
  for (final kind in ['image', 'audio']) {
    test('H10 createNew $kind rewrites DB, block and displayed ownership',
        () async {
      final media = File(p.join(root.path, 'media.bin'));
      await media.writeAsBytes([1, 2, 3]);
      await storePayload(payloadFor(kind, media.path, 'cached'));
      final file = await export();
      await restore(file);
      final result = await importer.import(
          file: file,
          selectedScopes: scopes,
          selectedConversationIds: ['a'],
          conflictResolutions: {'a': ImportConflictResolution.createNew});
      final messages = await MessageRepository(target)
          .getAllByConversationOrderedStable(result.conversationIds.single);
      expect(messages, hasLength(1));
      expect(messages.single.id, isNot('m'));
      final rows =
          await MessageBlockRepository(target).getByMessage(messages.single.id);
      expect(rows.where((b) => b.type == kind), hasLength(1));
      for (final row in rows) {
        final decoded = MessageBlockConverter.fromDb(row)!;
        expect(decoded.id, row.id);
        expect(decoded.messageId, messages.single.id);
      }
      final display = const ChatFrontendMessageProjectionService()
          .projectMessage(MessageConverter.fromDb(messages.single,
              blocks: await loadBlocks(target, messages.single.id)));
      expect(
          display.every((m) => m.sourceMessageId == messages.single.id), isTrue,
          reason:
              'a displayed copy must target its own raw row, not the original character');
      expect(messages.single.sourceMessageId, 'm',
          reason: 'DB import provenance must stay available for merge');
      expect(
          (await loadBlocks(target, 'm')).where(
              (b) => kind == 'image' ? b is ImageBlock : b is AudioBlock),
          hasLength(1));
    });
  }
  test('H11 repeated merge and existing media do not duplicate attachments',
      () async {
    final media = File(p.join(root.path, 'image.png'));
    await media.writeAsBytes([1, 2, 3]);
    await block(
        'image',
        jsonEncode(
            ImageBlock(id: 'block', messageId: 'm', localPath: media.path)
                .toJson()));
    await storePayload(payloadFor('image', media.path, 'supplement'));
    final file = await export();
    await restore(file);
    final merged = await importer.import(
        file: file,
        selectedScopes: scopes,
        selectedConversationIds: ['a'],
        conflictResolutions: {'a': ImportConflictResolution.merge});
    expect(merged.messagesImported, 0);
    expect(
        (await loadBlocks(target, 'm')).whereType<ImageBlock>(), hasLength(1));
  });
  test('H12 semantic supplements override stale cached media', () async {
    final media = File(p.join(root.path, 'new.png'));
    await media.writeAsBytes([1, 2, 3]);
    final payload = payloadFor('image', p.join(root.path, 'old-missing.png'), 'cached');
    payload.addAll(payloadFor('image', media.path, 'supplement'));
    await storePayload(payload);
    await restore(await export());
    final image = (await loadBlocks(target, 'm')).whereType<ImageBlock>().single;
    expect(await File(image.localPath!).readAsBytes(), [1, 2, 3]);
  });
  test('H14 repeated references preserve occurrences but copy bytes once',
      () async {
    final media = File(p.join(root.path, 'image.png'));
    await media.writeAsBytes([1, 2, 3]);
    final payload = payloadFor('image', media.path, 'supplement');
    final op = (payload['supplementInsertOps'] as List).single;
    payload['supplementInsertOps'] = [op, op];
    await storePayload(payload);
    final first = await export();
    final second = await export();
    List<dynamic> blockIds(File file) {
      final archive = ZipDecoder().decodeBytes(file.readAsBytesSync());
      final json = jsonDecode(
          utf8.decode(archive.findFile('messages.json')!.content as List<int>));
      return (json['messages'][0]['blocks'] as List)
          .map((b) => b['id'])
          .toList();
    }

    expect(blockIds(first), blockIds(second));
    await restore(first);
    expect(
        (await loadBlocks(target, 'm')).whereType<ImageBlock>(), hasLength(2));
    final archive = ZipDecoder().decodeBytes(await first.readAsBytes());
    expect(
        archive.files.where((f) => f.name.startsWith('files/')), hasLength(1));
  });
  test('H15 inline image survives and remains excluded after a round trip',
      () async {
    final data =
        ImageBlock(id: 'cached', messageId: 'cached-message', base64: 'AQID')
            .toJson();
    await storePayload({
      'version': 1,
      'projectedMessages': [
        {
          'id': 'cached-message',
          'role': 'assistant',
          'content': '正文',
          'createdAt': 2,
          'blocks': [data],
        }
      ]
    });
    await restore(await export());
    expect(
        (await loadBlocks(target, 'm')).whereType<ImageBlock>().single.base64,
        'AQID');
    // Simulate an imported native block being exported again with images disabled.
    final restored =
        (await loadBlocks(target, 'm')).whereType<ImageBlock>().single;
    await source
        .update(source.messages)
        .write(const MessagesCompanion(rawPayload: Value(null)));
    await block('image', jsonEncode(restored.toJson()));
    final excluded = ZipDecoder()
        .decodeBytes(await (await export(images: false)).readAsBytes());
    final text =
        utf8.decode(excluded.findFile('messages.json')!.content as List<int>);
    expect(text, isNot(contains('AQID')));
    expect(
        (jsonDecode(text)['messages'][0]['blocks'] as List)
            .where((b) => b['type'] == 'image'),
        isEmpty);
  });
  test('H16 card-only export does not inspect or leak payload media', () async {
    await storePayload(
        payloadFor('audio', p.join(root.path, 'missing.mp3'), 'supplement'));
    final archive = ZipDecoder().decodeBytes(
        await (await export(selected: [SyncScope.characterCards]))
            .readAsBytes());
    expect(archive.files.where((f) => f.name.startsWith('files/')), isEmpty);
    final json = jsonDecode(
        utf8.decode(archive.findFile('messages.json')!.content as List<int>));
    expect(json['messages'], isEmpty);
  });
  test('H18 cached text must not resurrect an old native image', () async {
    final old = File(p.join(root.path, 'old.png'));
    await old.writeAsBytes([9]);
    await block(
        'image',
        jsonEncode(ImageBlock(id: 'block', messageId: 'm', localPath: old.path)
            .toJson()));
    await storePayload({
      'version': 1,
      'projectedMessages': [
        {
          'id': 'view',
          'role': 'assistant',
          'content': '正文',
          'createdAt': 2,
          'blocks': [],
        }
      ]
    });
    final before = const ChatFrontendMessageProjectionService().projectMessage(
        MessageConverter.fromDb((await MessageRepository(source).getById('m'))!,
            blocks: await loadBlocks(source, 'm')));
    expect(
        before
            .expand((m) => m.blocks ?? <MessageBlock>[])
            .whereType<ImageBlock>(),
        isEmpty);
    await restore(await export());
    expect((await loadBlocks(target, 'm')).whereType<ImageBlock>(), isEmpty);
  });
  test('H19 cached media replaces stale native media without reading its file',
      () async {
    final media = File(p.join(root.path, 'new.png'));
    await media.writeAsBytes([1, 2, 3]);
    await block(
        'image',
        jsonEncode(ImageBlock(
                id: 'block',
                messageId: 'm',
                localPath: p.join(root.path, 'old-missing.png'))
            .toJson()));
    await storePayload(payloadFor('image', media.path, 'cached'));
    await restore(await export());
    final image =
        (await loadBlocks(target, 'm')).whereType<ImageBlock>().single;
    expect(await File(image.localPath!).readAsBytes(), [1, 2, 3]);
  });
  test('H20 user message ignores assistant-only supplemental payload',
      () async {
    await source
        .update(source.messages)
        .write(const MessagesCompanion(role: Value('user')));
    await storePayload(payloadFor(
        'image', p.join(root.path, 'unused-missing.png'), 'supplement'));
    await restore(await export());
    expect((await loadBlocks(target, 'm')).whereType<ImageBlock>(), isEmpty);
    expect((await MessageRepository(target).getById('m'))!.role, 'user');
  });
  test('H17 text-only export ignores unused corrupt media payload', () async {
    await source
        .update(source.messages)
        .write(const MessagesCompanion(rawPayload: Value('{broken')));
    await restore(await export(images: false, audio: false));
    expect((await MessageRepository(target).getById('m'))!.content, '正文');
  });
  test('H13 malformed known media fails instead of silently dropping it',
      () async {
    await storePayload({
      'version': 1,
      'supplementInsertOps': [
        {'kind': 'image', 'localPath': 42}
      ]
    });
    await expectLater(export(), throwsFormatException);
    expect(await backups(), isEmpty);
  });

  test('H21 task receipt exports as one line of text, not a live card',
      () async {
    final receipt = TaskReceiptBlock(
      id: 'block',
      messageId: 'm',
      receiptId: 'r1',
      taskId: 't1',
      receiptStatus: TaskReceiptStatus.needsInput,
      summary: '查到两家店',
      question: '要哪一家？',
      executorDevice: 'mac',
    );
    await source.update(source.messages).write(
        MessagesCompanion(content: Value(receipt.content), role: const Value('user')));
    await source
        .into(source.messageBlocks)
        .insert(MessageBlockConverter.toCompanion(receipt, 'm', 0));

    final archive = ZipDecoder().decodeBytes(await (await export()).readAsBytes());
    final message = (jsonDecode(utf8.decode(
            archive.findFile('messages.json')!.content as List<int>))['messages']
        as List).single as Map<String, dynamic>;
    const line = '[杂活回执：需要用户回答] 任务 t1 查到两家店 问题：要哪一家？';
    expect(message['content'], line);
    final data = (message['blocks'] as List).single['data'] as Map;
    expect(data['content'], line);
    expect(data.containsKey('taskReceipt'), isFalse);

    await restore(await export());
    final restored = await loadBlocks(target, 'm');
    expect(restored.single, isNot(isA<TaskReceiptBlock>()));
    expect((restored.single as TextBlock).content, line);
  });
  Map<String, dynamic> stickerEvent(String path, {String type = 'sticker_convert'}) => {
    'pluginId': 'sticker', 'type': type, 'data': {
      'assetPath': path, 'stickerId': 'saved-sticker', 'tag': '开心',
    }, 'id': 'event', 'createdAt': DateTime(2026).toIso8601String(),
  };
  for (final round in [false, true]) {
    for (final supplement in [false, true]) {
      test('H22 saved sticker event round=$round supplement=$supplement survives once', () async {
        final sticker = File(p.join(root.path, 'sticker.gif'));
        await sticker.writeAsBytes([7, 8, 9]);
        final semantic = {
          'replyText': '正文<sticker tag="开心"/>', 'processedText': '正文',
          'pluginEvents': [stickerEvent(sticker.path)],
        };
        await block('emoji', jsonEncode(EmojiBlock(id: 'block', messageId: 'm',
            emojiId: 'saved-sticker', path: sticker.path).toJson()));
        await storePayload({
          'processedText': '正文', 'displayReplyText': semantic['replyText'],
          'pluginEvents': round ? [stickerEvent(p.join(root.path, 'unused'))] : semantic['pluginEvents'],
          if (round) 'replyRounds': [semantic],
          if (supplement) 'supplementInsertOps': [{
            'kind': 'image', 'textCharsBefore': 0, 'forceAppendToTail': false,
            'localPath': sticker.path,
          }],
          'projectedMessages': [{'blocks': [EmojiBlock(id: 'old', messageId: 'old',
              emojiId: 'old', path: p.join(root.path, 'old-missing')).toJson()]}],
        });
        await restore(await export());
        final emoji = (await loadBlocks(target, 'm')).whereType<EmojiBlock>().single;
        expect(emoji.emojiId, 'saved-sticker');
        expect(await File(emoji.path).readAsBytes(), [7, 8, 9]);
      });
    }
  }
  test('H23 sticker pluginId is sufficient and excluded missing stickers are ignored', () async {
    final sticker = File(p.join(root.path, 'sticker.gif'));
    await sticker.writeAsBytes([7]);
    await storePayload({'displayReplyText': '<sticker tag="开心"/>',
      'pluginEvents': [stickerEvent(sticker.path, type: 'legacy')],});
    await restore(await export());
    expect((await loadBlocks(target, 'm')).whereType<EmojiBlock>(), hasLength(1));
    await sticker.delete();
    // 表情包本体丢了：记入缺失清单，但导出照常完成。
    final result = await exportResult();
    expect(result.missingItems.map((i) => i.kind), contains('emoji'));
    final archive = ZipDecoder().decodeBytes(await (await export(images: false)).readAsBytes());
    expect(archive.files.where((f) => f.name.startsWith('files/')), isEmpty);
    final json = jsonDecode(utf8.decode(archive.findFile('messages.json')!.content as List<int>));
    expect((json['messages'][0]['blocks'] as List).where((b) => b['type'] == 'emoji'), isEmpty);
  });
  test('H24 managed sticker uses original bytes and never substitutes thumbnail', () async {
    final original = File(p.join(root.path, 'original.gif'));
    final thumbnail = File(p.join(root.path, 'thumbnail.webp'));
    await original.writeAsBytes([1, 2, 3, 4]);
    await thumbnail.writeAsBytes([9]);
    final asset = MediaAsset(id: 'a' * 64, mimeType: 'image/gif', byteLength: 4, createdAtMs: 2);
    await mediaStore.save(LocalMedia(asset, originalPath: original.path, thumbnailPath: thumbnail.path));
    await storePayload({'displayReplyText': '<sticker tag="开心"/>',
      'pluginEvents': [stickerEvent(asset.reference)],});
    await restore(await export());
    final emoji = (await loadBlocks(target, 'm')).whereType<EmojiBlock>().single;
    expect(await File(emoji.path).readAsBytes(), [1, 2, 3, 4]);
    expect(p.extension(emoji.path), '.gif');
    await original.delete();
    // 原图丢失：记入缺失清单，不能拿缩略图充数，也不能中止导出。
    final result = await exportResult();
    expect(result.missingItems.map((i) => i.kind), contains('emoji'));
    await export(images: false);
  });

  test('H25 unmatched event does not revive hidden native sticker', () async {
    final missing = p.join(root.path, 'hidden-missing.gif');
    await block('emoji', jsonEncode(EmojiBlock(id: 'block', messageId: 'm',
        emojiId: 'saved-sticker', path: missing).toJson()));
    await storePayload({'displayReplyText': '只有正文',
      'pluginEvents': [stickerEvent(missing)],});
    await restore(await export());
    expect((await loadBlocks(target, 'm')).whereType<EmojiBlock>(), isEmpty);
  });
  test('H26 repeated event occurrences are retained but bytes copied once', () async {
    final sticker = File(p.join(root.path, 'repeat.gif'));
    await sticker.writeAsBytes([7]);
    await storePayload({'displayReplyText': '<sticker tag="开心"/><sticker tag="开心"/>',
      'pluginEvents': [stickerEvent(sticker.path), stickerEvent(sticker.path)],});
    final file = await export();
    await restore(file);
    expect((await loadBlocks(target, 'm')).whereType<EmojiBlock>(), hasLength(2));
    final archive = ZipDecoder().decodeBytes(await file.readAsBytes());
    expect(archive.files.where((f) => f.name.startsWith('files/')), hasLength(1));
  });

  test('H27 relative sticker path resolves through the sticker library', () async {
    // 表情包引用是相对 stickers/files/ 的：导出前必须已加载表情库，
    // 否则「其实存在」的表情会被误判成缺失，导出成空引用。
    final sticker = File(p.join(root.path, 'relative.gif'));
    await sticker.writeAsBytes([5, 6]);
    await block('emoji', jsonEncode(EmojiBlock(id: 'block', messageId: 'm',
        emojiId: 'saved-sticker', path: sticker.path).toJson()));
    final result = await exportResult();
    expect(result.missingItems, isEmpty);
    final archive = ZipDecoder().decodeBytes(await File(result.filePath).readAsBytes());
    expect(archive.files.where((f) => f.name.startsWith('files/')), hasLength(1));
    await restore(File(result.filePath));
    final emoji = (await loadBlocks(target, 'm')).whereType<EmojiBlock>().single;
    expect(await File(emoji.path).readAsBytes(), [5, 6]);
  });
}
