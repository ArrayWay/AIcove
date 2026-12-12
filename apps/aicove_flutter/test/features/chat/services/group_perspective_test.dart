import 'package:aicove_flutter/src/core/models/message_block.dart';
import 'package:aicove_flutter/src/features/chat/domain/group_speaker_context.dart';
import 'package:aicove_flutter/src/features/chat/domain/message.dart';
import 'package:aicove_flutter/src/features/chat/services/chat_request_message_builder.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../ui/features/chat/pages/chat_interface_test_support.dart';

/// `applyGroupPerspective` 单元测试（设计文档 §2.3）。
///
/// 验证规则：
/// - 自己的发言（senderId == speakerConversationId）→ 保持 assistant + 保留 tool
/// - 其他成员的发言（senderId != null && != speakerConversationId）→ 转 user + `[显示名]: ` 前缀
/// - 用户消息（senderId == null）→ 原样保留
/// - tool 消息仅保留属于当前发言角色的；其他成员的 tool 丢弃
/// - 前缀不落库（DB 消息不受影响）
void main() {
  late ChatRequestMessageBuilder builder;

  setUp(() {
    builder = ChatRequestMessageBuilder(
      readImageAsBase64: (_) async => null,
    );
  });

  group('applyGroupPerspective — role conversion', () {
    test('own assistant messages stay as assistant', () async {
      final speaker = GroupSpeakerContext(
        groupId: 'grp',
        speakerConversationId: 'alice',
        speakerDisplayName: 'Alice',
      );
      final history = [
        Message.text(id: 'u1', role: 'user', content: '你好'),
        Message.text(
          id: 'a1',
          role: 'assistant',
          content: '我是 Alice',
          senderId: 'alice',
        ),
      ];
      final result = await builder.buildRequestMessages(
        history,
        settings: chatInterfaceTestSettings(),
        groupSpeaker: speaker,
        memberDisplayNames: {'alice': 'Alice'},
      );
      // 用户消息保持 user
      expect(result.first['role'], 'user');
      expect(result.first['content'], '你好');
      // Alice 自己的发言保持 assistant
      final assistantMsg = result.lastWhere((m) => m['role'] == 'assistant');
      expect(assistantMsg['content'], '我是 Alice');
      expect(assistantMsg['content'], isNot(contains('[Alice]:')));
    });

    test('other members assistant messages become user with prefix', () async {
      final speaker = GroupSpeakerContext(
        groupId: 'grp',
        speakerConversationId: 'alice',
        speakerDisplayName: 'Alice',
      );
      final history = [
        Message.text(
          id: 'b1',
          role: 'assistant',
          content: '我是 Bob',
          senderId: 'bob',
        ),
        Message.text(
          id: 'a1',
          role: 'assistant',
          content: '我是 Alice',
          senderId: 'alice',
        ),
      ];
      final result = await builder.buildRequestMessages(
        history,
        settings: chatInterfaceTestSettings(),
        groupSpeaker: speaker,
        memberDisplayNames: {'alice': 'Alice', 'bob': 'Bob'},
      );
      // Bob 的发言应该被转为 user + 前缀
      final bobMsg = result.firstWhere(
        (m) => (m['content'] as String?)?.contains('[Bob]:') ?? false,
        orElse: () => fail('Bob 的消息未找到带前缀的 user 消息'),
      );
      expect(bobMsg['role'], 'user');
      expect(bobMsg['content'], '[Bob]: 我是 Bob');
      // Alice 保持 assistant
      final aliceMsg = result.lastWhere((m) => m['role'] == 'assistant');
      expect(aliceMsg['content'], '我是 Alice');
    });

    test('user messages (senderId == null) stay unchanged', () async {
      final speaker = GroupSpeakerContext(
        groupId: 'grp',
        speakerConversationId: 'alice',
        speakerDisplayName: 'Alice',
      );
      final history = [
        Message.text(id: 'u1', role: 'user', content: '大家好'),
        Message.text(
          id: 'a1',
          role: 'assistant',
          content: '你好',
          senderId: 'alice',
        ),
      ];
      final result = await builder.buildRequestMessages(
        history,
        settings: chatInterfaceTestSettings(),
        groupSpeaker: speaker,
        memberDisplayNames: {'alice': 'Alice'},
      );
      final userMsg = result.firstWhere((m) => m['role'] == 'user');
      expect(userMsg['content'], '大家好');
      expect(userMsg['content'], isNot(contains('[')));
    });

    test('other members tool messages are dropped; own tool messages kept',
        () {
      // 直接测试 applyGroupPerspective 静态方法，用预构建的 reqMessages。
      // 模拟 Bob 有一轮带 tool_calls 的 assistant 消息 + tool 结果，
      // Alice 有一轮带 tool_calls 的 assistant 消息 + tool 结果。
      final speaker = GroupSpeakerContext(
        groupId: 'grp',
        speakerConversationId: 'alice',
        speakerDisplayName: 'Alice',
      );
      final history = <Message>[
        Message.text(id: 'u1', role: 'user', content: '你好'),
        // Bob 的 assistant 消息（带 tool_calls）
        Message.text(
          id: 'b1',
          role: 'assistant',
          content: '让我查一下',
          senderId: 'bob',
        ),
        // Bob 的 tool 结果
        Message(
          id: 'b1_tool',
          role: 'tool',
          content: 'Bob 的工具结果',
          blocks: [
            ToolBlock(
              messageId: 'b1_tool',
              toolName: 'search',
              toolCallId: 'call_bob',
              result: {'output': 'Bob 的工具结果'},
            ),
          ],
          createdAt: DateTime.now(),
          senderId: 'bob',
        ),
        // Alice 的 assistant 消息（带 tool_calls）
        Message.text(
          id: 'a1',
          role: 'assistant',
          content: '我也查一下',
          senderId: 'alice',
        ),
        // Alice 的 tool 结果
        Message(
          id: 'a1_tool',
          role: 'tool',
          content: 'Alice 的工具结果',
          blocks: [
            ToolBlock(
              messageId: 'a1_tool',
              toolName: 'search',
              toolCallId: 'call_alice',
              result: {'output': 'Alice 的工具结果'},
            ),
          ],
          createdAt: DateTime.now(),
          senderId: 'alice',
        ),
      ];
      // 预构建 reqMessages（模拟 _toRequestMessages 的输出）：
      // index 0: user 消息
      // index 1: Bob assistant (tool_calls)
      // index 2: Bob tool result
      // index 3: Alice assistant (tool_calls)
      // index 4: Alice tool result
      final reqMessages = <Map<String, dynamic>>[
        {'role': 'user', 'content': '你好'},
        {
          'role': 'assistant',
          'content': '让我查一下',
          'tool_calls': [
            {
              'id': 'call_bob',
              'type': 'function',
              'function': {'name': 'search', 'arguments': '{}'},
            }
          ],
        },
        {'role': 'tool', 'content': 'Bob 的工具结果'},
        {
          'role': 'assistant',
          'content': '我也查一下',
          'tool_calls': [
            {
              'id': 'call_alice',
              'type': 'function',
              'function': {'name': 'search', 'arguments': '{}'},
            }
          ],
        },
        {'role': 'tool', 'content': 'Alice 的工具结果'},
      ];
      final messageOwnership = <int, int>{
        0: 0, // user
        1: 1, // Bob assistant
        2: 2, // Bob tool
        3: 3, // Alice assistant
        4: 4, // Alice tool
      };
      final result = ChatRequestMessageBuilder.applyGroupPerspective(
        reqMessages,
        history: history,
        messageOwnership: messageOwnership,
        speaker: speaker,
        memberDisplayNames: {'alice': 'Alice', 'bob': 'Bob'},
      );
      // Bob 的 tool 结果应被丢弃
      expect(result.toString(), isNot(contains('Bob 的工具结果')));
      // Bob 的 tool_calls 也应被丢弃（assistant 转 user 时丢 tool_calls）
      expect(result.toString(), isNot(contains('call_bob')));
      // Bob 的 assistant 文本应转为 user + 前缀
      expect(
        result.any((m) =>
            m['role'] == 'user' &&
            (m['content'] as String?)?.contains('[Bob]: 让我查一下') == true),
        isTrue,
      );
      // Alice 的 assistant 保持 assistant + 保留 tool_calls
      expect(
        result.any((m) =>
            m['role'] == 'assistant' &&
            (m['content'] as String?)?.contains('我也查一下') == true),
        isTrue,
      );
      // Alice 的 tool 结果应保留
      expect(result.toString(), contains('Alice 的工具结果'));
      // Alice 的 tool_calls 应保留
      expect(result.toString(), contains('call_alice'));
    });
  });

  group('applyGroupPerspective — anti-bleed acceptance (3 personas)', () {
    /// 防串味验收：三个角色 Alice、Bob、Carol，各自说话时不应替其他角色发言。
    /// 场景：当 Alice 发言时，历史中 Bob 和 Carol 的消息都应变为 user 角色，
    /// 只有 Alice 自己的消息才是 assistant。反之亦然。
    test('Alice speaking: only Alice messages are assistant', () async {
      final history = [
        Message.text(id: 'u1', role: 'user', content: '你们好'),
        Message.text(
          id: 'b1',
          role: 'assistant',
          content: '我是 Bob，很高兴认识你',
          senderId: 'bob',
        ),
        Message.text(
          id: 'c1',
          role: 'assistant',
          content: '我是 Carol，我也很高兴',
          senderId: 'carol',
        ),
        Message.text(
          id: 'a1',
          role: 'assistant',
          content: '我是 Alice，欢迎',
          senderId: 'alice',
        ),
      ];
      final names = {'alice': 'Alice', 'bob': 'Bob', 'carol': 'Carol'};

      // Alice 视角
      final aliceResult = await builder.buildRequestMessages(
        history,
        settings: chatInterfaceTestSettings(),
        groupSpeaker: GroupSpeakerContext(
          groupId: 'grp',
          speakerConversationId: 'alice',
          speakerDisplayName: 'Alice',
        ),
        memberDisplayNames: names,
      );
      // 只有一个 assistant 消息，且是 Alice 的
      final aliceAssistant = aliceResult.where((m) => m['role'] == 'assistant');
      expect(aliceAssistant.length, 1);
      expect(aliceAssistant.first['content'], '我是 Alice，欢迎');
      // Bob 和 Carol 都变成 user + 前缀
      expect(
        aliceResult.any((m) =>
            m['role'] == 'user' &&
            (m['content'] as String?)?.contains('[Bob]:') == true),
        isTrue,
      );
      expect(
        aliceResult.any((m) =>
            m['role'] == 'user' &&
            (m['content'] as String?)?.contains('[Carol]:') == true),
        isTrue,
      );
    });

    test('Bob speaking: only Bob messages are assistant', () async {
      final history = [
        Message.text(id: 'u1', role: 'user', content: '你们好'),
        Message.text(
          id: 'a1',
          role: 'assistant',
          content: '我是 Alice，欢迎',
          senderId: 'alice',
        ),
        Message.text(
          id: 'b1',
          role: 'assistant',
          content: '我是 Bob，很高兴认识你',
          senderId: 'bob',
        ),
        Message.text(
          id: 'c1',
          role: 'assistant',
          content: '我是 Carol，我也很高兴',
          senderId: 'carol',
        ),
      ];
      final names = {'alice': 'Alice', 'bob': 'Bob', 'carol': 'Carol'};

      final bobResult = await builder.buildRequestMessages(
        history,
        settings: chatInterfaceTestSettings(),
        groupSpeaker: GroupSpeakerContext(
          groupId: 'grp',
          speakerConversationId: 'bob',
          speakerDisplayName: 'Bob',
        ),
        memberDisplayNames: names,
      );
      // 只有 Bob 的消息是 assistant
      final bobAssistant = bobResult.where((m) => m['role'] == 'assistant');
      expect(bobAssistant.length, 1);
      expect(bobAssistant.first['content'], '我是 Bob，很高兴认识你');
      // Alice 和 Carol 都变成 user + 前缀
      expect(
        bobResult.any((m) =>
            m['role'] == 'user' &&
            (m['content'] as String?)?.contains('[Alice]:') == true),
        isTrue,
      );
      expect(
        bobResult.any((m) =>
            m['role'] == 'user' &&
            (m['content'] as String?)?.contains('[Carol]:') == true),
        isTrue,
      );
    });

    test('Carol speaking: only Carol messages are assistant', () async {
      final history = [
        Message.text(id: 'u1', role: 'user', content: '你们好'),
        Message.text(
          id: 'a1',
          role: 'assistant',
          content: '我是 Alice，欢迎',
          senderId: 'alice',
        ),
        Message.text(
          id: 'b1',
          role: 'assistant',
          content: '我是 Bob，很高兴认识你',
          senderId: 'bob',
        ),
        Message.text(
          id: 'c1',
          role: 'assistant',
          content: '我是 Carol，我也很高兴',
          senderId: 'carol',
        ),
      ];
      final names = {'alice': 'Alice', 'bob': 'Bob', 'carol': 'Carol'};

      final carolResult = await builder.buildRequestMessages(
        history,
        settings: chatInterfaceTestSettings(),
        groupSpeaker: GroupSpeakerContext(
          groupId: 'grp',
          speakerConversationId: 'carol',
          speakerDisplayName: 'Carol',
        ),
        memberDisplayNames: names,
      );
      final carolAssistant =
          carolResult.where((m) => m['role'] == 'assistant');
      expect(carolAssistant.length, 1);
      expect(carolAssistant.first['content'], '我是 Carol，我也很高兴');
      // Alice 和 Bob 都变成 user + 前缀
      expect(
        carolResult.any((m) =>
            m['role'] == 'user' &&
            (m['content'] as String?)?.contains('[Alice]:') == true),
        isTrue,
      );
      expect(
        carolResult.any((m) =>
            m['role'] == 'user' &&
            (m['content'] as String?)?.contains('[Bob]:') == true),
        isTrue,
      );
    });
  });

  group('applyGroupPerspective — no DB pollution', () {
    test('prefixes only in request, original messages unchanged', () async {
      final speaker = GroupSpeakerContext(
        groupId: 'grp',
        speakerConversationId: 'alice',
        speakerDisplayName: 'Alice',
      );
      final bobMsg = Message.text(
        id: 'b1',
        role: 'assistant',
        content: '我是 Bob',
        senderId: 'bob',
      );
      final aliceMsg = Message.text(
        id: 'a1',
        role: 'assistant',
        content: '我是 Alice',
        senderId: 'alice',
      );
      await builder.buildRequestMessages(
        [bobMsg, aliceMsg],
        settings: chatInterfaceTestSettings(),
        groupSpeaker: speaker,
        memberDisplayNames: {'alice': 'Alice', 'bob': 'Bob'},
      );
      // 原始消息 content 不变
      expect(bobMsg.content, '我是 Bob');
      expect(aliceMsg.content, '我是 Alice');
      // 原始消息 role 不变
      expect(bobMsg.role, 'assistant');
      expect(aliceMsg.role, 'assistant');
    });
  });

  group('applyGroupPerspective — edge cases', () {
    test('member not in displayNames falls back to senderId', () async {
      final speaker = GroupSpeakerContext(
        groupId: 'grp',
        speakerConversationId: 'alice',
        speakerDisplayName: 'Alice',
      );
      final history = [
        Message.text(
          id: 'x1',
          role: 'assistant',
          content: '神秘人发言',
          senderId: 'unknown_id',
        ),
      ];
      final result = await builder.buildRequestMessages(
        history,
        settings: chatInterfaceTestSettings(),
        groupSpeaker: speaker,
        memberDisplayNames: {'alice': 'Alice'}, // 不含 unknown_id
      );
      // 回退用 senderId 原文作为名字
      expect(
        result.any((m) =>
            m['role'] == 'user' &&
            (m['content'] as String?)?.contains('[unknown_id]:') == true),
        isTrue,
      );
    });

    test('groupNickname is used over displayName', () async {
      final speaker = GroupSpeakerContext(
        groupId: 'grp',
        speakerConversationId: 'alice',
        speakerDisplayName: 'Alice',
      );
      final history = [
        Message.text(
          id: 'b1',
          role: 'assistant',
          content: '大家好',
          senderId: 'bob',
        ),
      ];
      final result = await builder.buildRequestMessages(
        history,
        settings: chatInterfaceTestSettings(),
        groupSpeaker: speaker,
        memberDisplayNames: {'alice': 'Alice', 'bob': '波波'}, // 群昵称"波波"
      );
      expect(
        result.any((m) =>
            m['role'] == 'user' &&
            (m['content'] as String?)?.contains('[波波]:') == true),
        isTrue,
      );
    });
  });
}
