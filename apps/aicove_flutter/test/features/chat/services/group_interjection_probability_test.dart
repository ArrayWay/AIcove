import 'package:flutter_test/flutter_test.dart';

import 'package:aicove_flutter/src/features/chat/services/group_director.dart';

/// 群聊主动性验收测试。
///
/// 用户反馈的现象：「群聊里经常需要特意 @ 角色才有人答复，根本没有群聊的
/// 主动性和抢答感」。根因是旧公式 `talkativeness × relevance`：基线相关度
/// 0.2 乘以默认 talkativeness 0.5，插话概率只有 10%，一屋子人对用户的话
/// 集体沉默。
///
/// 本文件把「新概率契约」钉死，防止以后又被改回沉默版：
/// - 完全无关 + 默认活跃度，概率仍要明显高于旧公式的 10%
/// - 命中名字/关键词（相关度到顶）必须必答
/// - 活跃度越高越爱接话
/// - 相关度越高越爱接话
/// - 概率始终落在 [0, 1]
void main() {
  group('interjectionProbability 插话概率契约', () {
    test('完全不相关时不再集体沉默（默认活跃度 0.5 保底 50%）', () {
      final p = interjectionProbability(0.2, 0.5);
      expect(p, closeTo(0.5, 1e-9),
          reason: '旧公式给 0.1，用户看到的就是「发完消息没人理」');
      expect(p, greaterThan(0.1), reason: '必须显著高于旧的沉默版');
    });

    test('命中名字或关键词（相关度到顶）必须必答', () {
      expect(interjectionProbability(0.75, 0.0), 1.0);
      expect(interjectionProbability(1.0, 0.0), 1.0);
      expect(interjectionProbability(1.0, 1.0), 1.0);
    });

    test('活跃度越高越愿意接话', () {
      final quiet = interjectionProbability(0.2, 0.0);
      final normal = interjectionProbability(0.2, 0.5);
      final chatty = interjectionProbability(0.2, 1.0);
      expect(quiet, lessThan(normal));
      expect(normal, lessThan(chatty));
      expect(quiet, closeTo(0.25, 1e-9));
      expect(chatty, closeTo(0.75, 1e-9));
    });

    test('相关度越高越愿意接话（抢答感）', () {
      final unrelated = interjectionProbability(0.0, 0.5);
      final baseline = interjectionProbability(0.2, 0.5);
      final mid = interjectionProbability(0.5, 0.5);
      final nearTop = interjectionProbability(0.74, 0.5);
      expect(unrelated, lessThanOrEqualTo(baseline));
      expect(baseline, lessThan(mid));
      expect(mid, lessThan(nearTop));
      expect(nearTop, lessThan(1.0));
    });

    test('概率始终落在 [0, 1]，越界输入被夹紧', () {
      for (final relevance in [-1.0, 0.0, 0.3, 0.9, 2.0]) {
        for (final talkativeness in [-1.0, 0.0, 0.5, 1.0, 2.0]) {
          final p = interjectionProbability(relevance, talkativeness);
          expect(p, inInclusiveRange(0.0, 1.0),
              reason: 'relevance=$relevance talkativeness=$talkativeness');
        }
      }
    });

    test('一群默认成员里至少有一位会开口', () {
      // 三人群，全是默认活跃度、都与话题无关：按新概率，
      // 「一个都不说话」的概率必须是少数情况。
      final p = interjectionProbability(0.2, 0.5);
      final silentProbability = (1 - p) * (1 - p) * (1 - p);
      expect(silentProbability, lessThan(0.15),
          reason: '旧公式下三人全沉默的概率约 0.73，相当于必须 @ 才有人答');
    });
  });
}
