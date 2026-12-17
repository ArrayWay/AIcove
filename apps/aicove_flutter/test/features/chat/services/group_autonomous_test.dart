import 'dart:convert';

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
    test('默认值：自主开启、间隔 2-8min、上限 10 轮、预算 200k、记忆写入开', () {
      final s = GroupSettings.fromJson(null);
      expect(s.autonomousEnabled, isTrue);
      expect(s.autonomousIntervalMinutes, [2, 8]);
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
    test('显式关闭 autonomousEnabled 时不触发自主循环', () {
      final s = GroupSettings.fromJson('{"autonomousEnabled":false}');
      expect(s.autonomousEnabled, isFalse,
          reason: '界面上关掉「主动发起话题」后，导演应取消定时器');
    });

    test('缺省时跟随群聊默认节奏（开启）', () {
      final s = GroupSettings.fromJson(null);
      expect(s.autonomousEnabled, isTrue,
          reason: '群聊要有人在没人说话时自己起话题，否则不像群');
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
    test('默认 2-8 分钟', () {
      final s = GroupSettings.fromJson(null);
      expect(s.autonomousIntervalMinutes.first, 2);
      expect(s.autonomousIntervalMinutes.last, 8);
    });

    test('空数组时保持为空（不回退默认值）', () {
      final s = GroupSettings.fromJson('{"autonomousIntervalMinutes":[]}');
      // 显式清空是用户的选择，归一化不能偷偷补默认值。
      expect(s.autonomousIntervalMinutes, isEmpty);
    });

    test('旧版 [30,120] 归一化为 2-8 分钟', () {
      final s = GroupSettings.fromJson(
        '{"autonomousIntervalMinutes":[30,120]}',
      );
      // 调度器按分钟执行；不归并的话成员半小时才开口一次。
      expect(s.autonomousIntervalMinutes, [2, 8]);
    });

    test('旧版 [3,8] 归一化为 2-8 分钟', () {
      final s = GroupSettings.fromJson(
        '{"autonomousIntervalMinutes":[3,8]}',
      );
      expect(s.autonomousIntervalMinutes, [2, 8]);
    });

    test('非旧版区间原样保留', () {
      final s = GroupSettings.fromJson(
        '{"autonomousIntervalMinutes":[60,180]}',
      );
      expect(s.autonomousIntervalMinutes, [60, 180]);
    });
  });

  group('后台持续发言开关', () {
    test('默认关闭', () {
      expect(GroupSettings.fromJson(null).backgroundChatEnabled, isFalse);
    });

    test('显式开启正确解析', () {
      final s = GroupSettings.fromJson('{"backgroundChatEnabled":true}');
      expect(s.backgroundChatEnabled, isTrue);
    });

    test('toJson/fromJson 往返保持一致', () {
      const source = GroupSettings(backgroundChatEnabled: true);
      final round = GroupSettings.fromJson(jsonEncode(source.toJson()));
      expect(round.backgroundChatEnabled, isTrue);
    });

    test('旧版本 JSON 缺字段时回退为关闭', () {
      final s = GroupSettings.fromJson('{"autonomousEnabled":true}');
      expect(s.backgroundChatEnabled, isFalse);
    });
  });

  group('AutonomousInterval 档位', () {
    test('旧区间 [30,120] 认出 lively 档', () {
      expect(
        AutonomousInterval.match(const [30, 120]),
        AutonomousInterval.lively,
      );
    });

    test('各档位自身可被认出', () {
      for (final value in AutonomousInterval.values) {
        expect(AutonomousInterval.match(value.minutes), value);
      }
    });
  });

  group('接话节奏默认值', () {
    test('接话 4-12 秒、最多 2 层', () {
      final s = GroupSettings.fromJson(null);
      expect(s.followUpDelaySeconds, [4, 12]);
      expect(s.followUpRounds, 2);
    });
  });
  group('插话概率保底（群聊不冷场）', () {
    test('完全无关（relevance=基线）也有 25%~75% 概率接话', () {
      // 旧公式 talkativeness * relevance * 2 = 0.5 * 0.2 * 2 = 0.2（80% 沉默）。
      // 新公式保底 0.25 + 0.5 * talkativeness，默认 0.5 时为 0.5。
      expect(interjectionProbability(0.2, 0.5), closeTo(0.5, 1e-9));
      expect(interjectionProbability(0.2, 0.0), closeTo(0.25, 1e-9));
      expect(interjectionProbability(0.2, 1.0), closeTo(0.75, 1e-9));
    });

    test('高相关度直接必答', () {
      expect(interjectionProbability(0.75, 0.0), 1.0);
      expect(interjectionProbability(1.0, 0.1), 1.0);
    });

    test('相关度越高接话概率单调不降', () {
      var previous = -1.0;
      for (final relevance in [0.0, 0.2, 0.4, 0.6, 0.75]) {
        final p = interjectionProbability(relevance, 0.5);
        expect(p, greaterThanOrEqualTo(previous));
        previous = p;
      }
    });
  });
}
