import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:aicove_flutter/src/core/database/database.dart';
import 'package:aicove_flutter/src/core/database/repositories/repositories.dart';
import 'package:aicove_flutter/src/features/backup/data/conversation_exporter.dart';
import 'package:aicove_flutter/src/features/backup/data/conversation_importer.dart';
import 'package:aicove_flutter/src/features/backup/data/provider_transfer.dart';
import 'package:aicove_flutter/src/features/backup/data/transfer_safety.dart';
import 'package:aicove_flutter/src/features/backup/models/export_format.dart';
import 'package:aicove_flutter/src/features/settings/data/support/ui_models_store_support.dart';

/// 一份"用户真实配置"的最小样本：两个渠道、共 3 个模型、2 个 Key。
Map<String, dynamic> _storeSample() => {
      'providers': [
        {
          'id': 'openai',
          'displayName': 'OpenAI',
          'apiBaseUrl': 'https://api.openai.com/v1',
          'enabled': true,
          'apiKeys': ['sk-a', 'sk-b'],
          'models': [
            {'id': 'gpt-4o', 'name': 'GPT-4o'},
            {'id': 'gpt-4o-mini', 'name': 'GPT-4o mini'},
          ],
        },
        {
          'id': 'claude',
          'displayName': 'Claude',
          'apiBaseUrl': 'https://api.anthropic.com',
          'enabled': false,
          'apiKeys': ['sk-ant'],
          'models': [
            {'id': 'claude-3-7-sonnet', 'name': 'Sonnet'},
          ],
        },
      ],
      'provider_order': ['openai', 'claude'],
    };

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory root;
  late AppDatabase db;
  late ConversationImporter importer;
  late ConversationExporter exporter;

  Future<Directory> directory(String name) =>
      Directory(p.join(root.path, name)).create(recursive: true);

  Future<void> seedConversation() async {
    await db.into(db.conversations).insert(ConversationsCompanion.insert(
          id: 'a',
          title: 'A',
          displayName: 'A',
          createdAt: 1,
          updatedAt: 1,
        ));
    await db.into(db.messages).insert(MessagesCompanion.insert(
          id: 'm1',
          conversationId: 'a',
          role: 'user',
          content: 'hello',
          createdAt: 2,
        ));
  }

  Future<Map<String, dynamic>> readStore() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(kUiModelsStoreKey);
    if (raw == null) return <String, dynamic>{};
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  /// 构造一份备份包：默认带一条角色 + 一条消息，可注入 providers.json。
  Future<File> bundle({
    List<String> scopes = const [
      SyncScope.characterCards,
      SyncScope.chatHistory,
      SyncScope.providersConfig,
      SyncScope.providersKeys,
    ],
    Map<String, dynamic>? providersJson,
    bool includeProvidersFile = true,
    List<dynamic> cards = const [
      {'id': 'a', 'display_name': 'A', 'persona_prompt': 'p'},
    ],
    List<dynamic> messages = const [
      {'id': 'm1', 'conversation_id': 'a', 'created_at': 2, 'content': 'hi'},
    ],
  }) async {
    final archive = Archive();
    void add(String name, Object data) {
      final bytes = utf8.encode(jsonEncode(data));
      archive.addFile(ArchiveFile(name, bytes.length, bytes));
    }

    add('manifest.json', {
      ...ExportManifest(
        formatVersion: 1,
        appVersion: 'test',
        exportTime: DateTime(2026),
        includedScopes: scopes,
        conversationCount: cards.length,
        messageCount: messages.length,
        fileCount: 0,
      ).toJson(),
    });
    add('conversations.json', {'conversations': cards});
    add('messages.json', {'messages': messages});
    if (includeProvidersFile && providersJson != null) {
      add('providers.json', providersJson);
    }
    final file = File(p.join(root.path, 'b_${DateTime.now().microsecondsSinceEpoch}.zip'));
    await file.writeAsBytes(ZipEncoder().encode(archive)!);
    return file;
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    root = await Directory.systemTemp.createTemp('aicove-provider-transfer-');
    db = AppDatabase.forTesting(NativeDatabase.memory());
    importer = ConversationImporter(
      convRepo: ConversationRepository(db),
      msgRepo: MessageRepository(db),
      blockRepo: MessageBlockRepository(db),
      temporaryDirectoryResolver: () => directory('temp'),
      documentsDirectoryResolver: () => directory('docs'),
    );
    exporter = ConversationExporter(
      convRepo: ConversationRepository(db),
      msgRepo: MessageRepository(db),
      blockRepo: MessageBlockRepository(db),
      temporaryDirectoryResolver: () => directory('temp'),
      documentsDirectoryResolver: () => directory('docs'),
      outputDirectoryResolver: () => directory('output'),
      appVersionResolver: () async => 'test',
    );
  });

  tearDown(() async {
    await db.close();
    await root.delete(recursive: true);
  });

  group('导出侧', () {
    test('勾选模型配置时 providers.json 与 manifest 都带上渠道统计', () async {
      await seedConversation();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(kUiModelsStoreKey, jsonEncode(_storeSample()));

      final result = await exporter.exportConversations(
        conversationIds: ['a'],
        options: const ExportOptions(
          scopes: [SyncScope.characterCards, SyncScope.providersConfig],
        ),
      );

      expect(result.providerCount, 2);
      // 未勾密钥 → Key 既不进包也不计数。
      expect(result.providerKeyCount, 0);

      final archive =
          ZipDecoder().decodeBytes(await File(result.filePath).readAsBytes());
      expect(archive.findFile('providers.json'), isNotNull,
          reason: '勾选模型配置就必须产出 providers.json');
      final providers = jsonDecode(
        utf8.decode(archive.findFile('providers.json')!.content as List<int>),
      ) as Map<String, dynamic>;
      expect(providers['include_keys'], isFalse);
      for (final provider in providers['providers'] as List) {
        expect((provider as Map).containsKey('apiKeys'), isFalse,
            reason: '未勾密钥时不能把 Key 写进备份包');
      }
      final manifest = jsonDecode(
        utf8.decode(archive.findFile('manifest.json')!.content as List<int>),
      ) as Map<String, dynamic>;
      expect(manifest['provider_count'], 2);
    });

    test('勾选模型密钥时 Key 随包带走并计入 providerKeyCount', () async {
      await seedConversation();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(kUiModelsStoreKey, jsonEncode(_storeSample()));

      final result = await exporter.exportConversations(
        conversationIds: ['a'],
        options: const ExportOptions(
          scopes: [
            SyncScope.characterCards,
            SyncScope.providersConfig,
            SyncScope.providersKeys,
          ],
        ),
      );

      expect(result.providerKeyCount, 3);

      final archive =
          ZipDecoder().decodeBytes(await File(result.filePath).readAsBytes());
      final providers = jsonDecode(
        utf8.decode(archive.findFile('providers.json')!.content as List<int>),
      ) as Map<String, dynamic>;
      expect(providers['include_keys'], isTrue);
      final first = (providers['providers'] as List).first as Map;
      expect(first['apiKeys'], ['sk-a', 'sk-b']);
    });

    test('不勾模型配置时备份包内没有 providers.json', () async {
      await seedConversation();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(kUiModelsStoreKey, jsonEncode(_storeSample()));

      final result = await exporter.exportConversations(
        conversationIds: ['a'],
        options: const ExportOptions(
          scopes: [SyncScope.characterCards],
        ),
      );

      expect(result.hasProviders, isFalse);
      final archive =
          ZipDecoder().decodeBytes(await File(result.filePath).readAsBytes());
      expect(archive.findFile('providers.json'), isNull);
    });

    test('只导模型配置（不选角色）可以成功且文件名标明模型配置', () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(kUiModelsStoreKey, jsonEncode(_storeSample()));

      final result = await exporter.exportConversations(
        conversationIds: const [],
        options: const ExportOptions(
          scopes: [SyncScope.providersConfig, SyncScope.providersKeys],
        ),
      );

      expect(result.conversationCount, 0);
      expect(result.providerCount, 2);
      expect(result.fileName, contains('模型配置'));
      final archive =
          ZipDecoder().decodeBytes(await File(result.filePath).readAsBytes());
      expect(archive.findFile('providers.json'), isNotNull);
    });

    test('本机没有任何模型配置时导出明确报错，不产出空备份', () async {
      await seedConversation();
      await expectLater(
        exporter.exportConversations(
          conversationIds: ['a'],
          options: const ExportOptions(
            scopes: [SyncScope.characterCards, SyncScope.providersConfig],
          ),
        ),
        throwsA(isA<FormatException>()),
      );
    });

    test('只勾模型密钥会自动补上模型配置（normalizeTransferScopes）', () {
      expect(
        normalizeTransferScopes([SyncScope.providersKeys]),
        containsAll([SyncScope.providersKeys, SyncScope.providersConfig]),
      );
      expect(
        normalizeTransferScopes([SyncScope.characterCards]),
        {SyncScope.characterCards},
      );
    });
  });

  group('导入侧', () {
    // 导入侧不预置同 id 角色：那会构成冲突，事务不会提交，配置也就不会落盘。
    test('含 Key 的包导入后本机得到同样的渠道与 Key', () async {
      final file = await bundle(
        providersJson: {
          'version': kProvidersArchiveVersion,
          'include_keys': true,
          'providers': (_storeSample()['providers'] as List),
          'provider_order': ['openai', 'claude'],
        },
      );

      final result = await importer.import(
        file: file,
        selectedScopes: const [
          SyncScope.characterCards,
          SyncScope.providersConfig,
          SyncScope.providersKeys,
        ],
        selectedConversationIds: const ['a'],
      );

      expect(result.providerCount, 2);
      final store = await readStore();
      final providers = (store['providers'] as List).cast<Map>();
      expect(providers.map((e) => e['id']), ['openai', 'claude']);
      expect(providers.first['apiKeys'], ['sk-a', 'sk-b']);
      expect(store['provider_order'], ['openai', 'claude']);
    });

    test('不含 Key 的包导入时保留本机已有 Key', () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        kUiModelsStoreKey,
        jsonEncode({
          'providers': [
            {
              'id': 'openai',
              'displayName': '本机旧名字',
              'apiBaseUrl': 'https://old.example.com',
              'apiKeys': ['keep-me'],
              'models': [
                {'id': 'old', 'name': 'old'},
              ],
            },
          ],
        }),
      );

      final file = await bundle(
        providersJson: {
          'version': kProvidersArchiveVersion,
          'include_keys': false,
          'providers': [
            {
              'id': 'openai',
              'displayName': 'OpenAI',
              'apiBaseUrl': 'https://api.openai.com/v1',
              'enabled': true,
              'models': [
                {'id': 'gpt-4o', 'name': 'GPT-4o'},
              ],
            },
          ],
        },
      );

      await importer.import(
        file: file,
        selectedScopes: const [
          SyncScope.characterCards,
          SyncScope.providersConfig,
        ],
        selectedConversationIds: const ['a'],
      );

      final providers = ((await readStore())['providers'] as List).cast<Map>();
      final openai = providers.firstWhere((e) => e['id'] == 'openai');
      // 渠道配置被备份刷新，但本机 Key 绝不能被清空。
      expect(openai['apiBaseUrl'], 'https://api.openai.com/v1');
      expect(openai['apiKeys'], ['keep-me']);
    });

    test('包里有新渠道时追加，不覆盖本机已有排序', () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        kUiModelsStoreKey,
        jsonEncode({
          'providers': [
            {
              'id': 'local-only',
              'displayName': 'Local',
              'apiKeys': ['local-key'],
              'models': <dynamic>[],
            },
          ],
        }),
      );

      final file = await bundle(
        providersJson: {
          'version': kProvidersArchiveVersion,
          'include_keys': true,
          'providers': [
            {
              'id': 'openai',
              'displayName': 'OpenAI',
              'apiKeys': ['sk-a'],
              'models': <dynamic>[],
            },
          ],
        },
      );

      await importer.import(
        file: file,
        selectedScopes: const [
          SyncScope.characterCards,
          SyncScope.providersConfig,
          SyncScope.providersKeys,
        ],
        selectedConversationIds: const ['a'],
      );

      final ids = ((await readStore())['providers'] as List)
          .cast<Map>()
          .map((e) => e['id'])
          .toList();
      expect(ids, ['local-only', 'openai']);
    });

    test('旧包（manifest 未声明模型配置）仍能正常导入', () async {
      final file = await bundle(
        scopes: const [SyncScope.characterCards, SyncScope.chatHistory],
        includeProvidersFile: false,
      );

      final preview = await importer.preview(file);
      expect(preview.hasProviders, isFalse);

      final result = await importer.import(
        file: file,
        selectedScopes: const [SyncScope.characterCards],
        selectedConversationIds: const ['a'],
      );
      expect(result.providerCount, 0);
      expect(result.conversationIds, ['a']);
    });

    test('manifest 声明了模型配置但包内缺 providers.json 会被拒绝', () async {
      final file = await bundle(
        scopes: const [
          SyncScope.characterCards,
          SyncScope.providersConfig,
          SyncScope.providersKeys,
        ],
        includeProvidersFile: false,
      );

      await expectLater(
        importer.import(
          file: file,
          selectedScopes: const [
            SyncScope.characterCards,
            SyncScope.providersConfig,
          ],
          selectedConversationIds: const ['a'],
        ),
        throwsA(isA<ImportException>()),
      );
    });

    test('preview 能读出包内渠道与密钥数量', () async {
      final file = await bundle(
        providersJson: {
          'version': kProvidersArchiveVersion,
          'include_keys': true,
          'providers': (_storeSample()['providers'] as List),
        },
      );

      final preview = await importer.preview(file);
      expect(preview.hasProviders, isTrue);
      expect(preview.providerCount, 2);
      expect(preview.providerKeyCount, 3);
    });

    test('只恢复模型配置（不选角色）可以成功', () async {
      final file = await bundle(
        providersJson: {
          'version': kProvidersArchiveVersion,
          'include_keys': true,
          'providers': (_storeSample()['providers'] as List),
        },
      );

      final result = await importer.import(
        file: file,
        selectedScopes: const [
          SyncScope.providersConfig,
          SyncScope.providersKeys,
        ],
        selectedConversationIds: const [],
      );

      expect(result.conversationIds, isEmpty);
      expect(result.providerCount, 2);
      final providers = ((await readStore())['providers'] as List);
      expect(providers.length, 2);
    });
  });

  group('ProviderTransferSummary', () {
    test('null 与空列表都视为无渠道', () {
      expect(ProviderTransferSummary.fromData(null).isEmpty, isTrue);
      expect(
        ProviderTransferSummary.fromData({'providers': <dynamic>[]}).isEmpty,
        isTrue,
      );
      expect(
        ProviderTransferSummary.fromData({'providers': 'bad'}).isEmpty,
        isTrue,
      );
    });

    test('统计模型与有效 Key（空白 Key 不计）', () {
      final summary = ProviderTransferSummary.fromData({
        'providers': [
          {
            'models': [1, 2],
            'apiKeys': ['k', '  ', ''],
          },
          {'models': <dynamic>[], 'apiKeys': <dynamic>[]},
        ],
      });
      expect(summary.providerCount, 2);
      expect(summary.modelCount, 2);
      expect(summary.keyCount, 1);
    });
  });
}
