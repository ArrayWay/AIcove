library;

import 'dart:convert';

/// 群聊成员活动类型枚举。
///
/// 每个角色在群聊中的活动不仅是文本发言，还包括多种多模态行为。
/// 每种活动类型有独立的频率调节（0.0~1.0），由 [GroupMemberActivityRates] 管理。
///
/// 设计文档 §四 模式 B 扩展：自主调度时按各类型概率独立采样。
enum GroupActivityType {
  /// 纯文本发言（默认活动）。
  text,

  /// 生成图片（通过 image_plugin 的 `<image>` 标签或 draw_image 工具）。
  image,

  /// 发送表情包（通过 sticker_registry 匹配，AI 输出 `<sticker>` 标签）。
  sticker,

  /// 发送语音消息（通过 TTS 插件的 `<tts>` 标签）。
  voice,

  /// 发起语音/视频通话（通过 voice_call feature）。
  call,
}

/// 群聊成员多模态活动频率配置。
///
/// 每种 [GroupActivityType] 有独立的概率值（0.0~1.0）：
/// - `textRate`：文本发言概率（等价于原 talkativeness）
/// - `imageRate`：生图概率
/// - `stickerRate`：表情包概率
/// - `voiceRate`：语音消息概率
/// - `callRate`：发起通话概率
///
/// 这些频率在 GroupDirector._runAutonomousRound 中独立采样：
/// 每个成员每轮可以对每种活动类型独立判定是否参与。
///
/// 存储方式：GroupMembers 表新增 `activity_rates_json` 列（TEXT，nullable），
/// 为空时回退到 talkativeness（仅文本）。
class GroupMemberActivityRates {
  /// 文本发言概率（0.0~1.0）。
  final double textRate;

  /// 生图概率（0.0~1.0）。
  final double imageRate;

  /// 表情包概率（0.0~1.0）。
  final double stickerRate;

  /// 语音消息概率（0.0~1.0）。
  final double voiceRate;

  /// 发起通话概率（0.0~1.0）。
  final double callRate;

  const GroupMemberActivityRates({
    this.textRate = 0.5,
    this.imageRate = 0.0,
    this.stickerRate = 0.0,
    this.voiceRate = 0.0,
    this.callRate = 0.0,
  });

  /// 默认值：仅文本发言（textRate=0.5，其余 0.0）。
  static const GroupMemberActivityRates defaultRates =
      GroupMemberActivityRates();

  /// 未显式配置时给语音留的默认概率。
  ///
  /// 旧数据（以及建群时没写 activity_rates_json 的成员）都会走到
  /// [fromTalkativeness]；如果语音概率是 0，群里永远凑不出 `<tts>`，
  /// 配音这条路就结构性断掉了。留一个小的默认值，让成员「偶尔」开口。
  static const double defaultVoiceRate = 0.15;

  /// 从 talkativeness 值构造（兼容旧数据：textRate=talkativeness）。
  ///
  /// 语音取 [defaultVoiceRate]；生图/表情包/通话保持 0，避免默认把群聊
  /// 变成图片和通话邀请的刷屏现场。
  factory GroupMemberActivityRates.fromTalkativeness(double talkativeness) {
    return GroupMemberActivityRates(
      textRate: talkativeness,
      voiceRate: defaultVoiceRate,
    );
  }

  /// 按频率加权挑一个活动类型。
  ///
  /// 文本与多模态活动同池竞争：文本概率高时大多数轮次仍以文字接话，
  /// 但语音/图片/表情包不会被「先看文本命中就 return」永久挡住。
  /// [roll] 是 `[0,1)` 的随机数，传进来便于测试注入。
  GroupActivityType? pickWeightedType(double roll) {
    var total = 0.0;
    for (final type in GroupActivityType.values) {
      total += rateOf(type);
    }
    if (total <= 0) return null;
    final point = roll.clamp(0.0, 0.999999) * total;
    var cursor = 0.0;
    for (final type in GroupActivityType.values) {
      cursor += rateOf(type);
      if (point < cursor) return type;
    }
    return null;
  }

  /// 从 JSON 构造。
  ///
  /// 格式：`{"text":0.5,"image":0.1,"sticker":0.2,"voice":0.0,"call":0.0}`
  /// 为空或解析失败时返回 [defaultRates]。
  factory GroupMemberActivityRates.fromJson(String? json) {
    if (json == null || json.trim().isEmpty) return defaultRates;
    try {
      final map = jsonDecode(json) as Map<String, dynamic>;
      return GroupMemberActivityRates(
        textRate: _parseRate(map['text']),
        imageRate: _parseRate(map['image']),
        stickerRate: _parseRate(map['sticker']),
        voiceRate: _parseRate(map['voice']),
        callRate: _parseRate(map['call']),
      );
    } catch (_) {
      return defaultRates;
    }
  }

  /// 转为 JSON 字符串。
  String toJson() => jsonEncode({
        'text': textRate,
        'image': imageRate,
        'sticker': stickerRate,
        'voice': voiceRate,
        'call': callRate,
      });

  /// 获取指定活动类型的频率。
  double rateOf(GroupActivityType type) {
    return switch (type) {
      GroupActivityType.text => textRate,
      GroupActivityType.image => imageRate,
      GroupActivityType.sticker => stickerRate,
      GroupActivityType.voice => voiceRate,
      GroupActivityType.call => callRate,
    };
  }

  /// 返回此成员可执行的活动类型列表（rate > 0 的类型）。
  List<GroupActivityType> get activeTypes =>
      GroupActivityType.values.where((t) => rateOf(t) > 0).toList();

  /// 是否有任何活动能力（至少一种 rate > 0）。
  bool get hasAnyActivity =>
      activeTypes.isNotEmpty;

  /// copyWith。
  GroupMemberActivityRates copyWith({
    double? textRate,
    double? imageRate,
    double? stickerRate,
    double? voiceRate,
    double? callRate,
  }) {
    return GroupMemberActivityRates(
      textRate: textRate ?? this.textRate,
      imageRate: imageRate ?? this.imageRate,
      stickerRate: stickerRate ?? this.stickerRate,
      voiceRate: voiceRate ?? this.voiceRate,
      callRate: callRate ?? this.callRate,
    );
  }

  static double _parseRate(dynamic v) {
    if (v == null) return 0.0;
    final d = (v as num).toDouble();
    return d.clamp(0.0, 1.0);
  }

  @override
  String toString() =>
      'ActivityRates(text=$textRate, image=$imageRate, sticker=$stickerRate, '
      'voice=$voiceRate, call=$callRate)';
}
