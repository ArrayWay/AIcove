import 'dart:convert';

import 'package:aicove_flutter/src/features/chat/domain/group_activity.dart';
import 'package:flutter_test/flutter_test.dart';

/// GroupMemberActivityRates 模型测试（多模态频率系统）。
///
/// 验证：
/// - JSON 解析（5 种活动类型独立频率）
/// - 旧数据兼容（fromTalkativeness）
/// - rateOf / activeTypes / copyWith / toJson 往返
void main() {
  group('GroupActivityType', () {
    test('枚举值固定不变', () {
      expect(GroupActivityType.values, hasLength(5));
      expect(GroupActivityType.text.name, 'text');
      expect(GroupActivityType.image.name, 'image');
      expect(GroupActivityType.sticker.name, 'sticker');
      expect(GroupActivityType.voice.name, 'voice');
      expect(GroupActivityType.call.name, 'call');
    });
  });

  group('GroupMemberActivityRates.fromJson', () {
    test('完整 JSON 解析 5 种频率', () {
      final json = jsonEncode({
        'text': 0.5,
        'image': 0.1,
        'sticker': 0.2,
        'voice': 0.05,
        'call': 0.01,
      });
      final rates = GroupMemberActivityRates.fromJson(json);

      expect(rates.textRate, 0.5);
      expect(rates.imageRate, 0.1);
      expect(rates.stickerRate, 0.2);
      expect(rates.voiceRate, 0.05);
      expect(rates.callRate, 0.01);
    });

    test('部分 JSON：缺失字段回退到 0', () {
      final json = jsonEncode({'text': 0.8});
      final rates = GroupMemberActivityRates.fromJson(json);

      expect(rates.textRate, 0.8);
      expect(rates.imageRate, 0.0);
      expect(rates.stickerRate, 0.0);
      expect(rates.voiceRate, 0.0);
      expect(rates.callRate, 0.0);
    });

    test('null 输入返回默认值', () {
      final rates = GroupMemberActivityRates.fromJson(null);

      expect(rates.textRate, GroupMemberActivityRates.defaultRates.textRate);
      expect(rates.imageRate, 0.0);
      expect(rates.stickerRate, 0.0);
      expect(rates.voiceRate, 0.0);
      expect(rates.callRate, 0.0);
    });

    test('空字符串返回默认值', () {
      final rates = GroupMemberActivityRates.fromJson('');

      expect(rates.textRate, GroupMemberActivityRates.defaultRates.textRate);
    });

    test('非法 JSON 返回默认值', () {
      final rates = GroupMemberActivityRates.fromJson('not json');

      expect(rates.textRate, GroupMemberActivityRates.defaultRates.textRate);
    });
  });

  group('GroupMemberActivityRates.fromTalkativeness', () {
    test('旧 talkativeness 映射到 textRate，语音取默认概率', () {
      final rates = GroupMemberActivityRates.fromTalkativeness(0.7);

      expect(rates.textRate, 0.7);
      expect(rates.imageRate, 0.0);
      expect(rates.stickerRate, 0.0);
      // 语音必须有非零默认值，否则旧成员在群里永远发不出 <tts>。
      expect(rates.voiceRate, GroupMemberActivityRates.defaultVoiceRate);
      expect(rates.callRate, 0.0);
    });

    test('零 talkativeness 只剩语音这一路', () {
      final rates = GroupMemberActivityRates.fromTalkativeness(0.0);

      expect(rates.textRate, 0.0);
      expect(rates.activeTypes, [GroupActivityType.voice]);
    });
  });

  group('rateOf', () {
    test('按活动类型返回对应频率', () {
      const rates = GroupMemberActivityRates(
        textRate: 0.6,
        imageRate: 0.3,
        stickerRate: 0.1,
        voiceRate: 0.0,
        callRate: 0.0,
      );

      expect(rates.rateOf(GroupActivityType.text), 0.6);
      expect(rates.rateOf(GroupActivityType.image), 0.3);
      expect(rates.rateOf(GroupActivityType.sticker), 0.1);
      expect(rates.rateOf(GroupActivityType.voice), 0.0);
      expect(rates.rateOf(GroupActivityType.call), 0.0);
    });
  });

  group('pickWeightedType', () {
    test('按权重把随机数落到对应类型上', () {
      const rates = GroupMemberActivityRates(
        textRate: 0.5,
        imageRate: 0.0,
        stickerRate: 0.0,
        voiceRate: 0.5,
        callRate: 0.0,
      );

      // 总权重 1.0：0.0~0.5 命中文本，0.5~1.0 命中语音。
      expect(rates.pickWeightedType(0.0), GroupActivityType.text);
      expect(rates.pickWeightedType(0.49), GroupActivityType.text);
      expect(rates.pickWeightedType(0.5), GroupActivityType.voice);
      expect(rates.pickWeightedType(0.99), GroupActivityType.voice);
    });

    test('权重全为 0 时返回 null', () {
      const rates = GroupMemberActivityRates(
        textRate: 0.0,
        imageRate: 0.0,
        stickerRate: 0.0,
        voiceRate: 0.0,
        callRate: 0.0,
      );

      expect(rates.pickWeightedType(0.5), isNull);
    });

    test('默认概率下语音有非零机会', () {
      final rates = GroupMemberActivityRates.fromTalkativeness(0.5);
      final total = GroupActivityType.values
          .map(rates.rateOf)
          .fold<double>(0, (a, b) => a + b);

      expect(total, greaterThan(0));
      // 语音占的区间就在文本之后，随机数落在其上界附近时必须能选中。
      expect(rates.pickWeightedType(0.99), isNotNull);
    });
  });

  group('activeTypes', () {
    test('只返回 rate > 0 的类型', () {
      const rates = GroupMemberActivityRates(
        textRate: 0.5,
        imageRate: 0.0,
        stickerRate: 0.3,
        voiceRate: 0.0,
        callRate: 0.0,
      );

      expect(rates.activeTypes, [
        GroupActivityType.text,
        GroupActivityType.sticker,
      ]);
    });

    test('全 0 时为空', () {
      const rates = GroupMemberActivityRates(
        textRate: 0.0,
        imageRate: 0.0,
        stickerRate: 0.0,
        voiceRate: 0.0,
        callRate: 0.0,
      );

      expect(rates.activeTypes, isEmpty);
    });

    test('全部启用', () {
      const rates = GroupMemberActivityRates(
        textRate: 0.5,
        imageRate: 0.1,
        stickerRate: 0.2,
        voiceRate: 0.05,
        callRate: 0.01,
      );

      expect(rates.activeTypes, hasLength(5));
    });
  });

  group('copyWith', () {
    test('修改单个字段', () {
      const original = GroupMemberActivityRates(
        textRate: 0.5,
        imageRate: 0.0,
        stickerRate: 0.0,
        voiceRate: 0.0,
        callRate: 0.0,
      );

      final modified = original.copyWith(imageRate: 0.3);
      expect(modified.textRate, 0.5);
      expect(modified.imageRate, 0.3);
      expect(modified.stickerRate, 0.0);
    });

    test('修改多个字段', () {
      const original = GroupMemberActivityRates(
        textRate: 0.5,
        imageRate: 0.0,
        stickerRate: 0.0,
        voiceRate: 0.0,
        callRate: 0.0,
      );

      final modified = original.copyWith(
        voiceRate: 0.2,
        callRate: 0.1,
      );
      expect(modified.textRate, 0.5);
      expect(modified.voiceRate, 0.2);
      expect(modified.callRate, 0.1);
    });
  });

  group('toJson 往返', () {
    test('toJson → fromJson 完整还原', () {
      const original = GroupMemberActivityRates(
        textRate: 0.5,
        imageRate: 0.1,
        stickerRate: 0.2,
        voiceRate: 0.05,
        callRate: 0.01,
      );

      final json = original.toJson();
      final restored = GroupMemberActivityRates.fromJson(json);

      expect(restored.textRate, original.textRate);
      expect(restored.imageRate, original.imageRate);
      expect(restored.stickerRate, original.stickerRate);
      expect(restored.voiceRate, original.voiceRate);
      expect(restored.callRate, original.callRate);
    });

    test('默认值往返', () {
      const original = GroupMemberActivityRates.defaultRates;

      final json = original.toJson();
      final restored = GroupMemberActivityRates.fromJson(json);

      expect(restored.textRate, original.textRate);
    });
  });

  group('defaultRates', () {
    test('默认只有 textRate 非零', () {
      const rates = GroupMemberActivityRates.defaultRates;

      expect(rates.textRate, 0.5);
      expect(rates.imageRate, 0.0);
      expect(rates.stickerRate, 0.0);
      expect(rates.voiceRate, 0.0);
      expect(rates.callRate, 0.0);
      expect(rates.activeTypes, [GroupActivityType.text]);
    });
  });
}
