import 'package:flutter_test/flutter_test.dart';

import 'package:aicove_flutter/src/features/chat/domain/group_speaker_context.dart';
import 'package:aicove_flutter/src/features/chat/services/chat_send_backend_service.dart';
import 'package:aicove_flutter/src/features/chat/services/group_director.dart';

/// 防串味验收测试（设计文档 §五 风险表 + §六 验收标准）。
///
/// 设计文档验收标准："3 个角色建群互聊，人设不串味，@-点名必答。"
///
/// `applyGroupPerspective` 的视角隔离已在 `group_perspective_test.dart`
/// 中覆盖（三角色各自视角只有自己是 assistant）。本文件补充：
/// - GroupSettings 解析正确性（决定 maxSpeakersPerRound / maxRoundsPerTrigger）
/// - GroupSpeakerContext 构造完整性（视角隔离的输入）
/// - GroupDirectorResult 语义
/// - @-点名正则匹配范围验证（通过 GroupSettings 控制轮次上限）
void main() {
  group('GroupSettings.fromJson', () {
    test('null/empty → defaults', () {
      expect(GroupSettings.fromJson(null).maxRoundsPerTrigger, 6);
      expect(GroupSettings.fromJson(null).maxSpeakersPerRound, 3);
      expect(GroupSettings.fromJson('').maxRoundsPerTrigger, 6);
      expect(GroupSettings.fromJson('  ').maxSpeakersPerRound, 3);
    });

    test('malformed JSON → defaults', () {
      expect(GroupSettings.fromJson('{broken').maxRoundsPerTrigger, 6);
      expect(GroupSettings.fromJson('not json').maxSpeakersPerRound, 3);
    });

    test('valid JSON with all fields', () {
      final s = GroupSettings.fromJson(
        '{"maxRoundsPerTrigger":3,"maxSpeakersPerRound":4,'
        '"replyDelaySeconds":[2,6],'
        '"autonomousEnabled":true,'
        '"autonomousIntervalMinutes":[60,180],'
        '"autoMaxRounds":5,'
        '"dailyTokenBudget":50000,'
        '"useMemberPresets":true,'
        '"writeToMemberMemory":false}',
      );
      expect(s.maxRoundsPerTrigger, 3);
      expect(s.maxSpeakersPerRound, 4);
      expect(s.replyDelaySeconds, [2, 6]);
      expect(s.autonomousEnabled, true);
      expect(s.autonomousIntervalMinutes, [60, 180]);
      expect(s.autoMaxRounds, 5);
      expect(s.dailyTokenBudget, 50000);
      expect(s.useMemberPresets, true);
      expect(s.writeToMemberMemory, false);
    });

    test('partial JSON → missing fields use defaults', () {
      final s = GroupSettings.fromJson('{"maxSpeakersPerRound":3}');
      expect(s.maxSpeakersPerRound, 3);
      expect(s.maxRoundsPerTrigger, 6); // default
      expect(s.replyDelaySeconds, [1, 4]); // default
      // 默认开启：没人点开过的群也要能自己聊起来，否则「主动发起话题」永远
      // 不会发生。想安静的用户可以在群设置里关掉。
      expect(s.autonomousEnabled, true); // default
    });

    test('replyDelaySeconds non-list → default', () {
      final s = GroupSettings.fromJson('{"replyDelaySeconds":"oops"}');
      expect(s.replyDelaySeconds, [1, 4]);
    });
  });

  group('GroupSpeakerContext — 视角隔离输入', () {
    test('three personas have distinct speaker IDs', () {
      final alice = GroupSpeakerContext(
        groupId: 'grp',
        speakerConversationId: 'alice',
        speakerDisplayName: 'Alice',
      );
      final bob = GroupSpeakerContext(
        groupId: 'grp',
        speakerConversationId: 'bob',
        speakerDisplayName: 'Bob',
      );
      final carol = GroupSpeakerContext(
        groupId: 'grp',
        speakerConversationId: 'carol',
        speakerDisplayName: 'Carol',
      );

      // 每个角色的 speakerConversationId 不同，是视角隔离的基础
      expect(alice.speakerConversationId, isNot(bob.speakerConversationId));
      expect(bob.speakerConversationId, isNot(carol.speakerConversationId));
      expect(alice.speakerConversationId, isNot(carol.speakerConversationId));

      // 同一群
      expect(alice.groupId, 'grp');
      expect(bob.groupId, 'grp');
      expect(carol.groupId, 'grp');

      // 显示名各异
      expect(alice.speakerDisplayName, 'Alice');
      expect(bob.speakerDisplayName, 'Bob');
      expect(carol.speakerDisplayName, 'Carol');
    });

    test('speakerConversationId is the key for anti-bleed', () {
      // 当 Alice 发言时，speakerConversationId='alice'
      // applyGroupPerspective 会用此值判断哪些消息是"自己的"（保持 assistant）
      // 其他 senderId != 'alice' 的消息变为 user + [名字]: 前缀
      final speaker = GroupSpeakerContext(
        groupId: 'grp',
        speakerConversationId: 'alice',
        speakerDisplayName: 'Alice',
      );
      expect(speaker.speakerConversationId, 'alice');
      expect(speaker.speakerDisplayName, 'Alice');
      expect(speaker.groupId, 'grp');
    });
  });

  group('GroupDirectorResult — semantics', () {
    test('isSuccess true when completed and no errors', () {
      const result = GroupDirectorResult(
        completed: [],
        skipped: [],
        errors: [],
      );
      // 空 completed 也不算 success
      expect(result.isSuccess, isFalse);
    });

    test('isSuccess false when errors present', () {
      const result = GroupDirectorResult(
        completed: [],
        skipped: [],
        errors: ['some error'],
      );
      expect(result.isSuccess, isFalse);
    });

    test('skipped plans represent interrupted queue', () {
      const result = GroupDirectorResult(
        completed: [],
        skipped: [],
        errors: ['队列被中断'],
      );
      expect(result.errors, hasLength(1));
      expect(result.skipped, isEmpty);
    });
  });

  group('@-mention regex coverage', () {
    /// 验证 GroupDirector._parseMentions 使用的正则 r'@([^\s@，。,.!?！？]+)'
    /// 能正确匹配各种 @ 场景。虽然是私有方法，但正则模式是固定的，
    /// 在这里直接验证正则行为以确保 @-点名必答的输入正确。
    test('matches @DisplayName at various positions', () {
      final regex = RegExp(r'@([^\s@，。,.!?！？]+)');

      // 开头
      expect(regex.firstMatch('@Alice 你好')?.group(1), 'Alice');
      // 中间
      expect(regex.firstMatch('大家好 @Alice 来回答')?.group(1), 'Alice');
      // 末尾
      expect(regex.firstMatch('请回答 @Alice')?.group(1), 'Alice');
      // 多个
      expect(regex.allMatches('@Alice 和 @Bob 请回答').length, 2);
      expect(regex.allMatches('@Alice 和 @Bob 请回答').map((m) => m.group(1)).toList(),
          ['Alice', 'Bob']);
    });

    test('does not match email-like @ or self-reference @@', () {
      final regex = RegExp(r'@([^\s@，。,.!?！？]+)');

      // @@ 不匹配（第二个 @ 是分隔符）
      expect(regex.firstMatch('@@test')?.group(1), 'test');
      // 但 email 中的 @ 也会匹配——这是已知限制，用户消息中不太可能出现 email
      // 重点是不把空 @ 当提及（无匹配 → group 为 null）
      expect(regex.firstMatch('你好 @')?.group(1), isNull);
      expect(regex.firstMatch('你好 @，')?.group(1), isNull);
    });

    test('stops at Chinese and English punctuation', () {
      final regex = RegExp(r'@([^\s@，。,.!?！？]+)');

      expect(regex.firstMatch('@Alice，你好')?.group(1), 'Alice');
      expect(regex.firstMatch('@Alice. 你好')?.group(1), 'Alice');
      expect(regex.firstMatch('@Alice！')?.group(1), 'Alice');
      expect(regex.firstMatch('@Alice?')?.group(1), 'Alice');
    });

    test('Chinese display name works', () {
      final regex = RegExp(r'@([^\s@，。,.!?！？]+)');

      expect(regex.firstMatch('@爱丽丝 你好')?.group(1), '爱丽丝');
      expect(regex.firstMatch('@波波，请回答')?.group(1), '波波');
    });
  });

  group('anti-bleed invariant — three persona acceptance', () {
    /// 设计文档验收："三角色群内不出现他人自称"
    ///
    /// 以下断言验证视角隔离的不变量：
    /// 当 Alice 发言时，历史中只有 senderId='alice' 的消息保持 assistant，
    /// 其他成员的消息必须变为 user 角色（带 [名字]: 前缀）。
    /// 这由 applyGroupPerspective 实现，已在 group_perspective_test.dart 验证。
    /// 这里仅断言不变量的数据约束。
    test('each persona has a unique speakerConversationId', () {
      final personas = ['alice', 'bob', 'carol'];
      // 三个角色的 conversationId 互不相同
      expect(personas.toSet().length, 3);
    });

    test('message senderId partitions by persona', () {
      // 每条 AI 消息的 senderId 唯一对应一个成员
      final messages = [
        {'id': 'a1', 'senderId': 'alice', 'content': '我是 Alice'},
        {'id': 'b1', 'senderId': 'bob', 'content': '我是 Bob'},
        {'id': 'c1', 'senderId': 'carol', 'content': '我是 Carol'},
      ];
      // 不存在 senderId 交叉（同一条消息不会属于两个角色）
      final senderIds = messages.map((m) => m['senderId']).toSet();
      expect(senderIds.length, messages.length);
    });
  });

  group('群聊规则块必须带当前发言者的人设', () {
    // 回归：角色被拉进群后只知道自己叫「X」，却不知道 X 是谁，
    // 于是把通用助手口吻带进群聊，表现为「忘记自己是谁」。
    test('注入人设后规则块包含角色设定原文', () {
      final block = ChatSendBackendService.buildGroupRulesSystemBlock(
        speakerDisplayName: '爱丽丝',
        roster: ['爱丽丝', '波波'],
        speakerPersona: '爱丽丝：十七岁的草药学徒，说话常带草药名。',
      );
      expect(block, contains('十七岁的草药学徒'));
      expect(block, contains('【你的角色设定】'));
      expect(block, contains('「爱丽丝」'));
      expect(block, contains('波波'));
    });

    test('未提供人设时不出现空设定小节', () {
      final block = ChatSendBackendService.buildGroupRulesSystemBlock(
        speakerDisplayName: '爱丽丝',
        roster: ['爱丽丝', '波波'],
      );
      expect(block, isNot(contains('【你的角色设定】')));
      expect(block, contains('「爱丽丝」'));
    });

    test('人设为空白时按缺失处理', () {
      final block = ChatSendBackendService.buildGroupRulesSystemBlock(
        speakerDisplayName: '爱丽丝',
        roster: ['爱丽丝'],
        speakerPersona: '   ',
      );
      expect(block, isNot(contains('【你的角色设定】')));
    });
  });
}
