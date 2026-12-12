import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aicove_flutter/src/core/database/database.dart' as db;
import 'package:aicove_flutter/src/core/database/converters/database_converters.dart';
import 'package:aicove_flutter/src/features/chat/domain/conversation.dart'
    as domain;
import 'package:aicove_flutter/src/features/chat/domain/message.dart'
    as message_domain;

/// v26 → v27 → v28 → v29 迁移测试（仿 `_LegacyV17` 范式）。
///
/// 验证内容（设计文档 §八 P0 step 8）：
/// - conversations 新增 kind（NOT NULL DEFAULT 'direct'）、group_settings_json（nullable）
/// - messages 新增 sender_id（nullable）
/// - 新增 group_members 表（PK: group_id + character_id，含索引）
/// - 旧数据完整保留
/// - 实体 ↔ 表往返无损（ConversationConverter / MessageConverter）
/// - group_members CRUD 可用
void main() {
  late Directory root;
  setUp(() async {
    root = await Directory.systemTemp.createTemp('group_chat_migration_');
  });
  tearDown(() async => root.delete(recursive: true));

  File dbFile() => File('${root.path}/aicove.sqlite');

  Future<int> versionOf(db.AppDatabase database) async =>
      (await database.customSelect('PRAGMA user_version').getSingle())
          .read<int>('user_version');

  Future<Set<String>> tableNames(db.AppDatabase database) async =>
      (await database
              .customSelect("SELECT name FROM sqlite_master WHERE type='table'")
              .get())
          .map((r) => r.read<String>('name'))
          .toSet();

  group('v26 → v27 → v28 → v29 migration', () {
    test('全新安装直接建齐 group_members 表，kind 默认 direct', () async {
      final database = db.AppDatabase.forTesting(NativeDatabase(dbFile()));
      expect(await versionOf(database), 29);
      expect(await tableNames(database), contains('group_members'));
      await database.close();

      // 关闭再打开仍正常
      final reopened = db.AppDatabase.forTesting(NativeDatabase(dbFile()));
      expect(await versionOf(reopened), 29);
      expect(await tableNames(reopened), contains('group_members'));
      await reopened.close();
    });

    test('v26 库升级：conversations 加 kind/group_settings_json，messages 加 sender_id', () async {
      // 先用新版建库，塞入测试数据，再降版本到 26 模拟旧库
      final fresh = db.AppDatabase.forTesting(NativeDatabase(dbFile()));
      await fresh.into(fresh.conversations).insert(
            db.ConversationsCompanion.insert(
              id: 'c1',
              title: '角色A',
              displayName: 'A',
              createdAt: 1,
              updatedAt: 1,
            ),
          );
      await fresh.into(fresh.messages).insert(
            db.MessagesCompanion.insert(
              id: 'm1',
              conversationId: 'c1',
              role: 'user',
              content: '你好',
              createdAt: 1,
            ),
          );
      await fresh.close();

      // 降版本到 26，模拟旧客户端关闭后的库
      final legacy = db.AppDatabase.forTesting(NativeDatabase(dbFile()));
      await legacy.customStatement('PRAGMA user_version = 26');
      await legacy.close();

      // 新版打开，触发 v26→v27→v28→v29 迁移
      final database = db.AppDatabase.forTesting(NativeDatabase(dbFile()));
      expect(await versionOf(database), 29);

      // conversations.kind 有默认值 'direct'，旧行自动获得
      final convRow = await database
          .customSelect(
              "SELECT kind, group_settings_json FROM conversations WHERE id='c1'")
          .getSingle();
      expect(convRow.read<String>('kind'), 'direct');
      expect(convRow.read<String?>('group_settings_json'), isNull);

      // messages.sender_id 为 null（旧消息无发送者归属）
      final msgRow = await database
          .customSelect("SELECT sender_id FROM messages WHERE id='m1'")
          .getSingle();
      expect(msgRow.read<String?>('sender_id'), isNull);

      // group_members 表已建
      expect(await tableNames(database), contains('group_members'));

      // 原始数据完整保留
      expect(
        (await database.select(database.conversations).get()).single.id,
        'c1',
      );
      expect(
        (await database.select(database.messages).get()).single.content,
        '你好',
      );
      await database.close();
    });

    test('v26 库升级：group_members 表有正确结构和索引', () async {
      // 建库后降版本再升级
      final fresh = db.AppDatabase.forTesting(NativeDatabase(dbFile()));
      await fresh.close();

      final legacy = db.AppDatabase.forTesting(NativeDatabase(dbFile()));
      await legacy.customStatement('PRAGMA user_version = 26');
      await legacy.close();

      final database = db.AppDatabase.forTesting(NativeDatabase(dbFile()));
      // 检查 group_members 表结构
      final columns = await database
          .customSelect('PRAGMA table_info(group_members)')
          .get();
      final colMap = {
        for (final c in columns) c.read<String>('name'): c.read<String>('type'),
      };
      expect(colMap, containsPair('group_id', 'TEXT'));
      expect(colMap, containsPair('character_id', 'TEXT'));
      expect(colMap, containsPair('sort_order', 'INTEGER'));
      expect(colMap, containsPair('talkativeness', 'REAL'));
      expect(colMap, containsPair('cooldown_seconds', 'INTEGER'));
      expect(colMap, containsPair('muted', 'INTEGER'));
      expect(colMap, containsPair('group_nickname', 'TEXT'));

      // 检查索引存在
      final indexes = await database
          .customSelect(
              "SELECT name FROM sqlite_master WHERE type='index' AND tbl_name='group_members'")
          .get()
          .then((rows) => rows.map((r) => r.read<String>('name')).toSet());
      expect(indexes, contains('group_members_group_order'));

      await database.close();
    });

    test('迁移幂等：重复打开不报错', () async {
      final fresh = db.AppDatabase.forTesting(NativeDatabase(dbFile()));
      await fresh.close();

      final legacy = db.AppDatabase.forTesting(NativeDatabase(dbFile()));
      await legacy.customStatement('PRAGMA user_version = 26');
      await legacy.close();

      // 第一次打开触发迁移
      final db1 = db.AppDatabase.forTesting(NativeDatabase(dbFile()));
      expect(await versionOf(db1), 29);
      await db1.close();

      // 第二次打开——版本已是 29，不触发 onUpgrade
      final db2 = db.AppDatabase.forTesting(NativeDatabase(dbFile()));
      expect(await versionOf(db2), 29);
      expect(await tableNames(db2), contains('group_members'));
      await db2.close();
    });

    test('v27→v28：token_usage_entries 增加 group_id 列和索引', () async {
      // 先建库（v28），降版本到 27 模拟 v27 库
      final fresh = db.AppDatabase.forTesting(NativeDatabase(dbFile()));
      await fresh.close();

      final legacy = db.AppDatabase.forTesting(NativeDatabase(dbFile()));
      await legacy.customStatement('PRAGMA user_version = 27');
      await legacy.close();

      final database = db.AppDatabase.forTesting(NativeDatabase(dbFile()));
      expect(await versionOf(database), 29);

      // token_usage_entries.group_id 列存在
      final cols = await database
          .customSelect('PRAGMA table_info(token_usage_entries)')
          .get();
      final colNames =
          cols.map((c) => c.read<String>('name')).toSet();
      expect(colNames, contains('group_id'));

      // group_time 索引存在
      final indexes = await database
          .customSelect(
              "SELECT name FROM sqlite_master WHERE type='index' AND tbl_name='token_usage_entries'")
          .get()
          .then((rows) => rows.map((r) => r.read<String>('name')).toSet());
      expect(indexes, contains('token_usage_entries_group_time'));

      await database.close();
    });

    test('v28→v29：group_members 增加 activity_rates_json / is_user_role 列', () async {
      // 先建库（v29），降版本到 28 模拟 v28 库
      final fresh = db.AppDatabase.forTesting(NativeDatabase(dbFile()));
      await fresh.close();

      final legacy = db.AppDatabase.forTesting(NativeDatabase(dbFile()));
      await legacy.customStatement('PRAGMA user_version = 28');
      await legacy.close();

      final database = db.AppDatabase.forTesting(NativeDatabase(dbFile()));
      expect(await versionOf(database), 29);

      // group_members.activity_rates_json 列存在
      final cols = await database
          .customSelect('PRAGMA table_info(group_members)')
          .get();
      final colNames =
          cols.map((c) => c.read<String>('name')).toSet();
      expect(colNames, contains('activity_rates_json'));
      expect(colNames, contains('is_user_role'));

      await database.close();
    });
  });

  group('域模型与表往返', () {
    test('ConversationConverter round-trips kind and groupSettingsJson', () async {
      final database = db.AppDatabase.forTesting(NativeDatabase.memory());
      final now = DateTime.fromMillisecondsSinceEpoch(1000);

      // direct（默认）
      final direct = domain.Conversation(
        id: 'c-direct',
        title: '一对一',
        displayName: '角色A',
        createdAt: now,
        updatedAt: now,
      );
      await database.into(database.conversations).insert(
            ConversationConverter.toCompanion(direct),
          );

      // group
      final group = domain.Conversation(
        id: 'c-group',
        title: '群聊',
        displayName: '三人组',
        createdAt: now,
        updatedAt: now,
        kind: 'group',
        groupSettingsJson: '{"maxRoundsPerTrigger":2,"maxSpeakersPerRound":3}',
      );
      await database.into(database.conversations).insert(
            ConversationConverter.toCompanion(group),
          );

      final storedDirect = await (database.select(database.conversations)
            ..where((t) => t.id.equals('c-direct')))
          .getSingle();
      expect(ConversationConverter.fromDb(storedDirect).kind, 'direct');
      expect(
        ConversationConverter.fromDb(storedDirect).groupSettingsJson,
        isNull,
      );
      expect(ConversationConverter.fromDb(storedDirect).isGroup, isFalse);

      final storedGroup = await (database.select(database.conversations)
            ..where((t) => t.id.equals('c-group')))
          .getSingle();
      final groupDomain = ConversationConverter.fromDb(storedGroup);
      expect(groupDomain.kind, 'group');
      expect(groupDomain.isGroup, isTrue);
      expect(
        groupDomain.groupSettingsJson,
        '{"maxRoundsPerTrigger":2,"maxSpeakersPerRound":3}',
      );
      await database.close();
    });

    test('MessageConverter round-trips senderId', () async {
      final database = db.AppDatabase.forTesting(NativeDatabase.memory());
      final now = DateTime.fromMillisecondsSinceEpoch(1000);

      // 先建一个群会话
      await database.into(database.conversations).insert(
            db.ConversationsCompanion.insert(
              id: 'grp',
              title: '群',
              displayName: '群',
              createdAt: now.millisecondsSinceEpoch,
              updatedAt: now.millisecondsSinceEpoch,
              kind: const Value('group'),
            ),
          );

      // 用户消息（senderId = null）
      final userMsg = message_domain.Message(
        id: 'msg-user',
        role: 'user',
        content: '大家好',
        createdAt: now,
      );
      await database.into(database.messages).insert(
            MessageConverter.toCompanion(userMsg, 'grp'),
          );

      // AI 消息带 senderId
      final aiMsg = message_domain.Message(
        id: 'msg-ai',
        role: 'assistant',
        content: '你好！',
        createdAt: now,
        senderId: 'alice',
      );
      await database.into(database.messages).insert(
            MessageConverter.toCompanion(aiMsg, 'grp'),
          );

      final storedUser = await (database.select(database.messages)
            ..where((t) => t.id.equals('msg-user')))
          .getSingle();
      expect(MessageConverter.fromDb(storedUser).senderId, isNull);

      final storedAi = await (database.select(database.messages)
            ..where((t) => t.id.equals('msg-ai')))
          .getSingle();
      expect(MessageConverter.fromDb(storedAi).senderId, 'alice');
      await database.close();
    });

    test('copyWith can set and clear kind/groupSettingsJson/senderId', () {
      final now = DateTime(2026, 12, 11);

      final base = domain.Conversation(
        id: 'c',
        title: 't',
        displayName: 'd',
        createdAt: now,
        updatedAt: now,
      );
      expect(base.kind, 'direct');
      expect(base.isGroup, isFalse);

      final group = base.copyWith(
        kind: 'group',
        groupSettingsJson: '{"maxSpeakersPerRound":2}',
      );
      expect(group.kind, 'group');
      expect(group.isGroup, isTrue);
      expect(group.copyWith(title: 'x').isGroup, isTrue);
      expect(
        group.copyWith(groupSettingsJson: null).groupSettingsJson,
        isNull,
      );

      final msg = message_domain.Message(
        id: 'm',
        role: 'assistant',
        content: 'hi',
        createdAt: now,
      );
      expect(msg.senderId, isNull);
      expect(msg.copyWith(senderId: 'bob').senderId, 'bob');
      expect(msg.copyWith(senderId: null).senderId, isNull);
    });
  });

  group('group_members CRUD', () {
    test('insert, query, delete group members', () async {
      final database = db.AppDatabase.forTesting(NativeDatabase.memory());
      final now = DateTime.fromMillisecondsSinceEpoch(1000);

      await database.into(database.conversations).insert(
            db.ConversationsCompanion.insert(
              id: 'grp',
              title: '群',
              displayName: '群',
              createdAt: now.millisecondsSinceEpoch,
              updatedAt: now.millisecondsSinceEpoch,
              kind: const Value('group'),
            ),
          );

      // 插入三个成员
      for (final entry in [
        ('alice', 0, 0.8, 0, false, '爱丽丝'),
        ('bob', 1, 0.5, 10, false, null),
        ('carol', 2, 0.2, 30, true, null),
      ]) {
        await database.into(database.groupMembers).insert(
              db.GroupMembersCompanion.insert(
                groupId: 'grp',
                characterId: entry.$1,
                sortOrder: Value(entry.$2),
                talkativeness: Value(entry.$3),
                cooldownSeconds: Value(entry.$4),
                muted: Value(entry.$5),
                groupNickname: entry.$6 != null ? Value(entry.$6!) : const Value.absent(),
              ),
            );
      }

      // 按 sortOrder 查询
      final members = await (database.select(database.groupMembers)
            ..where((t) => t.groupId.equals('grp'))
            ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
          .get();
      expect(members, hasLength(3));
      expect(members[0].characterId, 'alice');
      expect(members[0].talkativeness, 0.8);
      expect(members[0].groupNickname, '爱丽丝');
      expect(members[1].characterId, 'bob');
      expect(members[1].cooldownSeconds, 10);
      expect(members[2].muted, true);

      // 删除一个成员
      await (database.delete(database.groupMembers)
            ..where((t) => t.characterId.equals('bob') & t.groupId.equals('grp')))
          .go();
      expect(
        (await database.select(database.groupMembers).get()),
        hasLength(2),
      );

      // 主键约束：不能插入重复
      await expectLater(
        database.into(database.groupMembers).insert(
              db.GroupMembersCompanion.insert(
                groupId: 'grp',
                characterId: 'alice',
              ),
            ),
        throwsA(isA<Exception>()),
      );

      await database.close();
    });
  });
}
