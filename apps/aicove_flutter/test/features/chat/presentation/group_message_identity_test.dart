import 'package:aicove_flutter/src/features/chat/presentation/providers/group_member_roster_provider.dart';
import 'package:flutter_test/flutter_test.dart';

/// 群聊里「谁在说话」必须能落到具体成员身上：
/// 头像按 senderId 找发言人自己，名字不能回退成群名。
void main() {
  GroupMemberRoster rosterWith({
    required String alice,
    required String bob,
    String? aliceAvatar,
    String? bobAvatar,
  }) =>
      GroupMemberRoster(
        groupId: 'g1',
        members: {
          'alice': GroupMemberInfo(
            characterId: 'alice',
            displayName: alice,
            avatarUrl: aliceAvatar,
          ),
          'bob': GroupMemberInfo(
            characterId: 'bob',
            displayName: bob,
            avatarUrl: bobAvatar,
          ),
        },
      );

  test('每个成员解析到自己的名字和头像', () {
    final roster = rosterWith(
      alice: '爱丽丝',
      bob: '巴布',
      aliceAvatar: 'alice.png',
      bobAvatar: 'bob.png',
    );

    expect(roster.resolve('alice')?.displayName, '爱丽丝');
    expect(roster.resolve('alice')?.avatarUrl, 'alice.png');
    expect(roster.resolve('bob')?.displayName, '巴布');
    expect(roster.resolve('bob')?.avatarUrl, 'bob.png');
  });

  test('用户消息没有成员归属，解析结果为空而不是借用某个成员', () {
    final roster = rosterWith(alice: '爱丽丝', bob: '巴布');

    expect(roster.resolve(null), isNull);
  });

  test('未知发言者解析为空，不会退化成群身份', () {
    final roster = rosterWith(alice: '爱丽丝', bob: '巴布');

    expect(roster.resolve('ghost'), isNull);
  });

  test('两个成员的头像互不串用', () {
    final roster = rosterWith(
      alice: '爱丽丝',
      bob: '巴布',
      aliceAvatar: 'alice.png',
      bobAvatar: null,
    );

    expect(roster.resolve('alice')?.avatarUrl, 'alice.png');
    expect(roster.resolve('bob')?.avatarUrl, isNull);
  });

  test('roster 按 sortOrder 载入时成员仍在同一个 map 里可按 ID 取', () {
    final roster = rosterWith(alice: '爱丽丝', bob: '巴布');

    expect(roster.members.length, 2);
    expect(roster.displayNames, containsAll(<String>['爱丽丝', '巴布']));
  });
}
