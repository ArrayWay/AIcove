import 'package:aicove_flutter/src/core/database/database.dart' as db;
import 'package:aicove_flutter/src/core/database/database_provider.dart';
import 'package:aicove_flutter/src/features/chat/domain/message.dart';
import 'package:aicove_flutter/src/features/chat/services/chat_frontend_message_projection_service.dart';
import 'package:aicove_flutter/src/features/chat/services/chat_history_store.dart';
import 'package:aicove_flutter/src/features/chat/services/chat_message_projection_codec.dart';
import 'package:aicove_flutter/src/features/chat/services/chat_types.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 群聊发言者归属的落库/重放契约。
///
/// 渲染侧按 `message.senderId` 找成员自己的头像和群昵称，找不到就回落到
/// 群会话的名字和头像。归属只挂在原文上，所以投影、重载、打标三步都不能丢：
/// - 构建结果打标（AssistantMessageBuildResult.stampSender）
/// - 从 rawPayload 重建投影（ChatFrontendMessageProjectionService）
/// - DB 往返（MessageConverter）
void main() {
  const projection = ChatFrontendMessageProjectionService();
  final createdAt = DateTime(2026, 5, 1, 10);

  Message raw({String? senderId}) => Message(
        id: 'raw_1',
        role: 'assistant',
        content: '你们好，我是 Alice',
        createdAt: createdAt,
        status: 'sent',
        senderId: senderId,
      );

  group('stampSender', () {
    test('把发言者写到原文与每条投影上', () {
      final built = AssistantMessageBuildResult(
        rawMessage: raw(),
        messages: [
          Message.text(
            id: 'seg_1',
            role: 'assistant',
            content: '你们好',
            createdAt: createdAt,
          ),
          Message.text(
            id: 'seg_2',
            role: 'assistant',
            content: '我是 Alice',
            createdAt: createdAt,
          ),
        ],
        lastMessageText: '我是 Alice',
      );

      final stamped = built.stampSender('alice');

      expect(stamped.rawMessage?.senderId, 'alice');
      expect(stamped.messages.map((m) => m.senderId), ['alice', 'alice']);
    });

    test('空发言者不变更，避免一对一被写成空归属', () {
      final built = AssistantMessageBuildResult(
        rawMessage: raw(),
        messages: [
          Message.text(
            id: 'seg_1',
            role: 'assistant',
            content: '你好',
            createdAt: createdAt,
          ),
        ],
        lastMessageText: '你好',
      );

      expect(built.stampSender(null).rawMessage?.senderId, isNull);
      expect(built.stampSender('  ').messages.single.senderId, isNull);
    });

    test('已有归属的投影不被覆盖', () {
      final built = AssistantMessageBuildResult(
        rawMessage: raw(senderId: 'bob'),
        messages: [
          Message.text(
            id: 'seg_1',
            role: 'assistant',
            content: '你好',
            createdAt: createdAt,
            senderId: 'bob',
          ),
        ],
        lastMessageText: '你好',
      );

      expect(built.stampSender('alice').messages.single.senderId, 'bob');
    });
  });

  group('投影重放', () {
    test('从 rawPayload 重建的消息继承原文的 senderId', () {
      final payload = ChatMessageProjectionCodec.buildRawAssistantPayload(
        apiResult: const ApiCallResult(
          status: ApiRunStatus.completed,
          replyText: '你们好',
          processedText: '你们好',
          pluginEvents: [],
          toolResults: [],
        ),
      );
      final message = raw(senderId: 'alice').copyWith(
        rawPayload: {...payload, 'displayReplyText': '你们好'},
      );

      final projected = projection.projectMessage(message);

      expect(projected, isNotEmpty);
      expect(projected.map((m) => m.senderId).toSet(), {'alice'});
    });

    test('没有归属的旧消息保持为空，回落群头像', () {
      final payload = ChatMessageProjectionCodec.buildRawAssistantPayload(
        apiResult: const ApiCallResult(
          status: ApiRunStatus.completed,
          replyText: '旧消息',
          processedText: '旧消息',
          pluginEvents: [],
          toolResults: [],
        ),
      );
      final message = raw().copyWith(
        rawPayload: {...payload, 'displayReplyText': '旧消息'},
      );

      expect(
        projection.projectMessage(message).every((m) => m.senderId == null),
        isTrue,
      );
    });
  });

  group('DB 往返', () {
    late db.AppDatabase database;
    late ProviderContainer container;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      database = db.AppDatabase.forTesting(NativeDatabase.memory());
      container = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(database)],
      );
      await database
          .into(database.conversations)
          .insert(
            db.ConversationsCompanion.insert(
              id: 'c',
              title: 'c',
              displayName: 'c',
              createdAt: 0,
              updatedAt: 0,
            ),
          );
    });
    tearDown(() async {
      container.dispose();
      await database.close();
    });

    test('落库后重新读出来的原文仍带 senderId', () async {
      await container.read(chatHistoryStoreProvider).appendAssistantRawMessage(
            conversationId: 'c',
            userMessageId: '',
            rawMessage: raw(senderId: 'alice'),
            projectedMessages: const <Message>[],
            lastMessagePreview: '你们好',
            updateShortWindow: false,
          );

      final row = await (database.select(database.messages)
            ..where((t) => t.id.equals('raw_1')))
          .getSingle();

      expect(row.senderId, 'alice');
    });
  });
}
