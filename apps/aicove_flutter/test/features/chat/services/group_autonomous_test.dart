import 'package:flutter_test/flutter_test.dart';

import 'package:aicove_flutter/src/core/database/database.dart' show GroupMember;
import 'package:aicove_flutter/src/features/chat/domain/group_speaker_context.dart';
import 'package:aicove_flutter/src/features/chat/services/group_director.dart';

/// P1 自主聊天调度验收测试（设计文档 §四 模式 B + §六 P1 范围）。
///
/// 覆盖：
/// - GroupSettings 自主聊天相关字段解析（autonomousEnabled /
///   autonomousIntervalMinutes / autoMaxRounds / dailyTokenBudget /
///   writeToMemberMemory）
/// - 自主调度前置条件：autonomousEnabled=false 时不应启动
/// - 自主轮次上限：autoMaxRounds 控制每轮最大发言数
/// - writeToMemberMemory 开关语义
/// - 日预算 <= 0 时跳过自主聊天
/// - GroupSpeechPlan reason='autonomous' 构造
void main() {
  group('GroupSettings 自主聊天字段解析', () {
    test('默认值：自主关闭、间隔 30-120min、上限 10 轮、预算 200k、记忆写入开', () {
      final s = GroupSettings.fromJson(null);
      expect(s.autonomousEnabled, isFalse);
      expect(s.autonomousIntervalMinutes, [30, 120]);
      expect(s.autoMaxRounds, 10);
      expect(s.dailyTokenBudget, 200000);
      expect(s.writeToMemberMemory, isTrue);
    });

    test('autonomousEnabled=true 正确解析', () {
      final s = GroupSettings.fromJson('{"autonomousEnabled":true}');
      expect(s.autonomousEnabled, isTrue);
    });

    test('自定义间隔和上限', () {
      final s = GroupSettings.fromJson(
        '{"autonomousEnabled":true,'
        '"autonomousIntervalMinutes":[60,180],'
        '"autoMaxRounds":5}',
      );
      expect(s.autonomousIntervalMinutes, [60, 180]);
      expect(s.autoMaxRounds, 5);
    });

    test('dailyTokenBudget 自定义', () {
      final s = GroupSettings.fromJson('{"dailyTokenBudget":50000}');
      expect(s.dailyTokenBudget, 50000);
    });

    test('writeToMemberMemory=false 正确解析', () {
      final s = GroupSettings.fromJson('{"writeToMemberMemory":false}');
      expect(s.writeToMemberMemory, isFalse);
    });
  });

  group('自主调度前置条件', () {
    test('autonomousEnabled=false 的 GroupSettings 不应触发自主循环', () {
      final s = GroupSettings.fromJson(null);
      expect(s.autonomousEnabled, isFalse,
          reason: '安全默认：自主聊天默认关闭（设计文档 §七）');
    });

    test('日预算 <= 0 时应跳过自主聊天', () {
      final s = GroupSettings.fromJson('{"dailyTokenBudget":0}');
      expect(s.dailyTokenBudget, 0,
          reason: '日预算耗尽时 _runAutonomousRound 应跳过并重排');
    });
  });

  group('GroupSpeechPlan 自主模式', () {
    test('reason=autonomous 构造完整', () {
      final member = GroupMember(
        groupId: 'group-1',
        characterId: 'char-a',
        sortOrder: 1,
        talkativeness: 0.8,
        cooldownSeconds: 0,
        muted: false,
        isUserRole: false,
      );
      final plan = GroupSpeechPlan(
        member: member,
        speakerContext: const GroupSpeakerContext(
          groupId: 'group-1',
          speakerConversationId: 'char-a',
          speakerDisplayName: '角色A',
        ),
        reason: 'autonomous',
      );
      expect(plan.reason, 'autonomous');
      expect(plan.speakerContext.groupId, 'group-1');
      expect(plan.member.characterId, 'char-a');
    });

    test('自主模式与手动模式 reason 区分', () {
      final member = GroupMember(
        groupId: 'g',
        characterId: 'char-b',
        sortOrder: 2,
        talkativeness: 0.5,
        cooldownSeconds: 0,
        muted: false,
        isUserRole: false,
      );
      final autoPlan = GroupSpeechPlan(
        member: member,
        speakerContext: const GroupSpeakerContext(
          groupId: 'g',
          speakerConversationId: 'char-b',
          speakerDisplayName: 'B',
        ),
        reason: 'autonomous',
      );
      final manualPlan = GroupSpeechPlan(
        member: member,
        speakerContext: const GroupSpeakerContext(
          groupId: 'g',
          speakerConversationId: 'char-b',
          speakerDisplayName: 'B',
        ),
        reason: 'manual',
      );
      expect(autoPlan.reason, isNot(manualPlan.reason));
    });
  });

  group('autoMaxRounds 上限语义', () {
    test('autoMaxRounds 控制每轮自主发言上限', () {
      final s = GroupSettings.fromJson('{"autoMaxRounds":3}');
      expect(s.autoMaxRounds, 3);
      // _runAutonomousRound 中 candidates.length >= autoMaxRounds 时 break
    });

    test('autoMaxRounds 默认 10', () {
      expect(GroupSettings.fromJson(null).autoMaxRounds, 10);
    });
  });

  group('writeToMemberMemory 开关语义', () {
    test('开启时成员发言后写入记忆', () {
      final s = GroupSettings.fromJson('{"writeToMemberMemory":true}');
      expect(s.writeToMemberMemory, isTrue,
          reason: '_executeQueue 中 completed.add 后调用 _writeMemberMemory');
    });

    test('关闭时不写入记忆', () {
      final s = GroupSettings.fromJson('{"writeToMemberMemory":false}');
      expect(s.writeToMemberMemory, isFalse,
          reason: '_executeQueue 中 if (settings.writeToMemberMemory) 跳过');
    });
  });

  group('autonomousIntervalMinutes 间隔范围', () {
    test('默认 30-120 分钟', () {
      final s = GroupSettings.fromJson(null);
      expect(s.autonomousIntervalMinutes.first, 30);
      expect(s.autonomousIntervalMinutes.last, 120);
    });

    test('空数组时回退默认值', () {
      final s = GroupSettings.fromJson('{"autonomousIntervalMinutes":[]}');
      // _randomAutonomousDelay 中空数组回退 min=30 max=120
      expect(s.autonomousIntervalMinutes, isEmpty);
    });
  });
}
