import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// 回归：自主聊天（模式 B）必须真的把成员的话落库。
///
/// 背景（2026-12-16）：`autonomousGroupExecutionOptions` 的 `deliverResult`
/// 曾经是一个空的 `async {}`，于是每轮自主聊天都「模型调完了、token 花掉了、
/// completed 也记了 6 条」，但群会话历史里一条消息都没有——用户看到的就是
/// 「面板全开了，成员还是从不主动说话」。
///
/// 这类空洞实现无法用行为测试捕捉（需要整个 Ref 图），所以这里直接扫描源码，
/// 把「交付回调不能是空函数体」钉成硬约束。
void main() {
  group('自主聊天交付链路（防空洞实现）', () {
    late final String source;

    setUpAll(() {
      source = File(
        'lib/src/features/chat/chat_actions_turn_runner.dart',
      ).readAsStringSync();
    });

    test('autonomousGroupExecutionOptions 的 deliverResult 必须真的落库', () {
      final start =
          source.indexOf('ChatTurnExecutionOptions autonomousGroupExecutionOptions');
      expect(start, greaterThan(0),
          reason: '找不到 autonomousGroupExecutionOptions，方法可能被改名');

      // 取到下一个方法定义之前的部分作为函数体范围。
      final tail = source.substring(start);
      final end = tail.indexOf('Future<void> _notifyUserMessageActivity');
      final body = end > 0 ? tail.substring(0, end) : tail;

      // 空洞实现：`deliverResult: ({...}) async {},`
      final emptyDelivery = RegExp(
        r'deliverResult\s*:\s*\(\{[\s\S]*?\}\)\s*async\s*\{\s*\}',
      );
      expect(emptyDelivery.hasMatch(body), isFalse,
          reason: 'deliverResult 不能是空实现，否则自主发言不会写进群历史');

      // 必须调用了真正的交付入口。
      expect(body.contains('deliverSegmentedMessages'), isTrue,
          reason: '自主轮次必须调用 deliverSegmentedMessages 才能落库');
    });
  });
}
