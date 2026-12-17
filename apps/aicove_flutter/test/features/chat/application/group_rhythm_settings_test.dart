import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:aicove_flutter/src/features/chat/services/group_director.dart';

/// 群聊节奏开关：界面上的三个档位最终落到 GroupSettings 的哪几个字段，
/// 以及旧群留下的区间还能不能被正确认出来。
void main() {
  group('copyWithRhythm', () {
    test('只覆盖节奏字段，其余设置原样保留', () {
      const existing = GroupSettings(
        maxRoundsPerTrigger: 4,
        maxSpeakersPerRound: 2,
        replyDelaySeconds: [2, 6],
        autoMaxRounds: 7,
        dailyTokenBudget: 1234,
        useMemberPresets: true,
        writeToMemberMemory: false,
        spectatorMode: false,
      );

      final merged = existing.copyWithRhythm(
        GroupSettings(
          autonomousEnabled: false,
          autonomousIntervalMinutes: AutonomousInterval.slow.minutes,
          followUpDelaySeconds: const [20, 60],
          followUpRounds: 3,
        ),
        spectatorMode: true,
      );

      expect(merged.maxRoundsPerTrigger, 4);
      expect(merged.maxSpeakersPerRound, 2);
      expect(merged.replyDelaySeconds, [2, 6]);
      expect(merged.autoMaxRounds, 7);
      expect(merged.dailyTokenBudget, 1234);
      expect(merged.useMemberPresets, isTrue);
      expect(merged.writeToMemberMemory, isFalse);
      expect(merged.spectatorMode, isTrue);

      expect(merged.autonomousEnabled, isFalse);
      expect(merged.autonomousIntervalMinutes, AutonomousInterval.slow.minutes);
      expect(merged.followUpDelaySeconds, [20, 60]);
      expect(merged.followUpRounds, 3);
    });

    test('关掉接话时层数归零、间隔清空', () {
      final merged = const GroupSettings().copyWithRhythm(
        const GroupSettings(
          followUpDelaySeconds: [20, 60],
          followUpRounds: 0,
        ),
      );

      expect(merged.followUpRounds, 0);
      expect(merged.followUpDelaySeconds, isEmpty);
    });

    test('未传 spectatorMode 时保留原值', () {
      const existing = GroupSettings(spectatorMode: true);
      final merged = existing.copyWithRhythm(const GroupSettings());
      expect(merged.spectatorMode, isTrue);
    });
  });

  group('AutonomousInterval.match', () {
    test('识别现有档位', () {
      for (final interval in AutonomousInterval.values) {
        expect(AutonomousInterval.match(interval.minutes), interval);
      }
    });

    test('旧群写入的区间落到 lively 档', () {
      for (final legacy in GroupSettings.legacyAutonomousIntervals) {
        expect(AutonomousInterval.match(legacy), AutonomousInterval.lively);
      }
    });

    test('未知区间落到 lively 档', () {
      expect(
        AutonomousInterval.match(const [99, 100]),
        AutonomousInterval.lively,
      );
      expect(AutonomousInterval.match(const []), AutonomousInterval.lively);
    });
  });

  test('toJson 与 fromJson 往返不丢节奏字段', () {
    const settings = GroupSettings(
      autonomousEnabled: false,
      autonomousIntervalMinutes: [5, 15],
      followUpDelaySeconds: [8, 25],
      followUpRounds: 1,
      spectatorMode: true,
    );

    final restored = GroupSettings.fromJson(jsonEncode(settings.toJson()));

    expect(restored.autonomousEnabled, isFalse);
    expect(restored.autonomousIntervalMinutes, [5, 15]);
    expect(restored.followUpDelaySeconds, [8, 25]);
    expect(restored.followUpRounds, 1);
    expect(restored.spectatorMode, isTrue);
    expect(restored.backgroundChatEnabled, isFalse);
  });
}
