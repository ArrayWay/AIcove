/// 导出文件格式定义
/// 基于 docs/备份与同步方案/离线导入导出功能设计.md

/// 当前导出格式版本
const int kExportFormatVersion = 1;

/// First-release coverage, shared by export and restore entry points.
const transferCoverageNotice =
    '支持备份与恢复角色卡、聊天记录、基础设置、模型配置（渠道、模型列表、API Key）、'
    '角色记忆、音色预设与酒馆预设。';

/// 只勾选模型配置、不选任何角色时的允许场景说明。
const transferProvidersOnlyNotice = '未选择角色：本次只备份或恢复模型配置。';

/// 导出文件扩展名（标准 ZIP，可选 AES-256 密码）
const String kExportFileExtension = '.zip';

/// 旧版导出扩展名，内容同为 ZIP，仅用于继续导入旧备份
const String kLegacyExportFileExtension = '.aicove';

bool isBackupFilePath(String path) {
  final lower = path.toLowerCase();
  return lower.endsWith(kExportFileExtension) ||
      lower.endsWith(kLegacyExportFileExtension);
}

/// 备份密码只允许可打印 ASCII：archive 按 UTF-16 码元逐字节派生密钥，
/// 限制后才能与 7-Zip 等工具派生出同一把 AES 密钥。
final RegExp backupPasswordCharacters = RegExp(r'[\x20-\x7E]');

/// 空密码视为不加密；含不支持字符时抛出 [FormatException]。
String? normalizeBackupPassword(String? password) {
  if (password == null || password.isEmpty) return null;
  if (password.split('').any((c) => !backupPasswordCharacters.hasMatch(c))) {
    throw const FormatException('备份密码只能使用英文字母、数字和英文符号');
  }
  return password;
}

/// 同步范围（Scope）定义
/// 基于 docs/05_历史归档/20261022_文档进度更新/04_功能模块规范/备份与同步方案/同步范围清单.md（旧 v1/v2 清单）
class SyncScope {
  static const String chatHistory = 'chat.history';
  static const String characterCards = 'characters.cards';
  static const String characterSettings = 'characters.per_settings';
  static const String providersConfig = 'providers.config';
  static const String providersKeys = 'providers.keys';
  static const String memory = 'memory';
  static const String memoryTrash = 'memory.trash';

  /// 插件-语音设置里的音色预设（含本地参考音频）。
  static const String voicePresets = 'plugins.voice_presets';

  /// 插件-酒馆相关：预设、正则、世界书与默认预设选择。
  static const String tavernPresets = 'plugins.tavern_presets';

  /// 所有可选范围
  static const List<String> allScopes = [
    chatHistory,
    characterCards,
    characterSettings,
    providersConfig,
    providersKeys,
    memory,
    voicePresets,
    tavernPresets,
  ];

  /// 默认导出范围
  static const List<String> defaultExportScopes = [
    chatHistory,
    characterCards,
  ];

  /// Scope 的中文名称
  static String getDisplayName(String scope) {
    switch (scope) {
      case chatHistory:
        return '聊天记录';
      case characterCards:
        return '角色卡';
      case characterSettings:
        return '基本偏好';
      case providersConfig:
        return '模型配置';
      case providersKeys:
        return '模型密钥';
      case memory:
        return '角色记忆';
      case voicePresets:
        return '音色预设';
      case tavernPresets:
        return '酒馆预设';
      default:
        return scope;
    }
  }

  /// Scope 的描述
  static String getDescription(String scope) {
    switch (scope) {
      case chatHistory:
        return '所有聊天消息（含图片、语音等）';
      case characterCards:
        return '头像、人设、称呼、立绘等';
      case characterSettings:
        return '置顶、收藏、免打扰等设置';
      case providersConfig:
        return 'API 地址、模型列表等';
      case providersKeys:
        return 'API Key（敏感数据）';
      case memory:
        return 'AI 记住的内容';
      case voicePresets:
        return '语音插件里的音色与参考音频';
      case tavernPresets:
        return '酒馆预设、正则、世界书与默认预设';
      default:
        return '';
    }
  }
}

/// 导出选项
class ExportOptions {
  /// 要导出的范围
  final List<String> scopes;

  /// 是否包含图片
  final bool includeImages;

  /// 是否包含语音
  final bool includeAudio;

  /// 是否包含视频
  final bool includeVideo;

  /// ZIP 密码；为空表示不加密
  final String? password;

  const ExportOptions({
    this.scopes = const [SyncScope.chatHistory, SyncScope.characterCards],
    this.includeImages = true,
    this.includeAudio = true,
    this.includeVideo = true,
    this.password,
  });

  ExportOptions copyWith({
    List<String>? scopes,
    bool? includeImages,
    bool? includeAudio,
    bool? includeVideo,
    String? password,
  }) {
    return ExportOptions(
      scopes: scopes ?? this.scopes,
      includeImages: includeImages ?? this.includeImages,
      includeAudio: includeAudio ?? this.includeAudio,
      includeVideo: includeVideo ?? this.includeVideo,
      password: password ?? this.password,
    );
  }
}

/// 导出进度
class ExportProgress {
  final ExportPhase phase;
  final double progress; // 0.0 - 1.0
  final String? currentFile;
  final String? message;

  const ExportProgress(
    this.phase,
    this.progress, {
    this.currentFile,
    this.message,
  });
}

/// 导出阶段
enum ExportPhase {
  preparing, // 准备中
  queryingData, // 查询数据
  copyingFiles, // 复制文件
  packaging, // 打包
  done, // 完成
  error, // 出错
}

/// 导出时发现缺失的素材。
///
/// 缺失不等于导出失败：备份仍会生成，只是这些素材在包里记为空引用，
/// 导入后渲染为占位。这里只负责如实告知用户缺了什么。
class ExportMissingItem {
  /// 素材类别：`avatar` / `characterImage` / `chatBackground` /
  /// `image` / `audio` / `file` / `emoji`。
  final String kind;

  /// 所属角色名，便于用户定位。
  final String conversationName;

  /// 原始引用（本机路径或媒体库 ID），仅用于提示，不写入备份。
  final String reference;

  const ExportMissingItem({
    required this.kind,
    required this.conversationName,
    this.reference = '',
  });

  /// 面向用户的中文类别名。
  String get kindLabel => switch (kind) {
        'avatar' => '角色头像',
        'characterImage' => '角色立绘',
        'chatBackground' => '聊天背景',
        'image' => '图片',
        'audio' => '语音',
        'file' => '文件',
        'emoji' => '表情包',
        _ => '素材',
      };

  @override
  String toString() => '$kindLabel（$conversationName）';
}

/// 导出结果
class ExportResult {
  final String filePath;
  final String fileName;
  final int conversationCount;
  final int messageCount;
  final int fileCount;
  final int sizeBytes;

  /// 未能打包进备份的素材。为空表示全部素材完整导出。
  final List<ExportMissingItem> missingItems;

  /// 备份中包含的模型渠道数量；0 表示未包含模型配置。
  final int providerCount;

  /// 备份中包含的模型密钥数量；0 表示未包含密钥或没有任何 Key。
  final int providerKeyCount;

  /// 备份中包含的角色记忆条数；0 表示未包含记忆。
  final int memoryCount;

  /// 备份中包含的音色预设数量；0 表示未包含音色预设。
  final int voicePresetCount;

  /// 备份中包含的酒馆预设文件数量；0 表示未包含酒馆预设。
  final int tavernPresetCount;

  const ExportResult({
    required this.filePath,
    required this.fileName,
    required this.conversationCount,
    required this.messageCount,
    required this.fileCount,
    required this.sizeBytes,
    this.missingItems = const [],
    this.providerCount = 0,
    this.providerKeyCount = 0,
    this.memoryCount = 0,
    this.voicePresetCount = 0,
    this.tavernPresetCount = 0,
  });

  bool get hasMissingItems => missingItems.isNotEmpty;

  bool get hasProviders => providerCount > 0;

  /// 是否带了任何不依附角色的插件数据。
  bool get hasPlugins =>
      memoryCount > 0 || voicePresetCount > 0 || tavernPresetCount > 0;

  /// 按类别汇总，例如 `图片 ×2、语音 ×1`。
  String get missingSummary {
    final counts = <String, int>{};
    for (final item in missingItems) {
      counts[item.kindLabel] = (counts[item.kindLabel] ?? 0) + 1;
    }
    return counts.entries.map((e) => '${e.key} ×${e.value}').join('、');
  }
}

/// 导入模式
enum ImportMode {
  create, // 新建角色
  merge, // 合并到已有
  replace, // 覆盖已有（危险）
}

/// 导入预览
class ImportPreview {
  final int formatVersion;
  final String appVersion;
  final DateTime exportTime;
  final String? exportDevice;
  final List<ConversationPreview> conversations;
  final List<String> includedScopes;
  final bool isCompatible;
  final String? incompatibleReason;

  /// 备份中包含的模型渠道数量；0 表示未包含模型配置。
  final int providerCount;

  /// 备份中包含的模型密钥数量。
  final int providerKeyCount;

  const ImportPreview({
    required this.formatVersion,
    required this.appVersion,
    required this.exportTime,
    this.exportDevice,
    required this.conversations,
    required this.includedScopes,
    this.isCompatible = true,
    this.incompatibleReason,
    this.providerCount = 0,
    this.providerKeyCount = 0,
  });

  bool get hasProviders => providerCount > 0;

  int get totalMessageCount =>
      conversations.fold(0, (sum, c) => sum + c.messageCount);

  int get totalImageCount =>
      conversations.fold(0, (sum, c) => sum + c.imageCount);

  int get totalAudioCount =>
      conversations.fold(0, (sum, c) => sum + c.audioCount);
}

/// 单个会话的预览信息
class ConversationPreview {
  final String id;
  final String displayName;
  final String? avatarPath;
  final int messageCount;
  final int imageCount;
  final int audioCount;
  final DateTime? lastMessageTime;

  const ConversationPreview({
    required this.id,
    required this.displayName,
    this.avatarPath,
    required this.messageCount,
    this.imageCount = 0,
    this.audioCount = 0,
    this.lastMessageTime,
  });
}

/// 导入进度
class ImportProgress {
  final ImportPhase phase;
  final double progress;
  final String? currentItem;
  final String? message;

  const ImportProgress(
    this.phase,
    this.progress, {
    this.currentItem,
    this.message,
  });
}

/// 导入阶段
enum ImportPhase {
  extracting, // 解压中
  validating, // 验证格式
  importing, // 导入数据
  copyingFiles, // 复制文件
  done, // 完成
  error, // 出错
}

/// 导入结果
class ImportResult {
  final List<String> conversationIds;
  final int messagesImported;
  final int filesImported;
  final int skipped;
  final List<ImportConflict> conflicts;

  /// 本次合并进来的模型渠道数量；0 表示未导入模型配置。
  final int providerCount;

  /// 备份里原角色 ID -> 本机落库后的角色 ID。
  ///
  /// 冲突选择「新建副本」时两者不同；记忆这类按角色归属的数据必须跟着改，
  /// 否则会挂到一个不存在的角色上。
  final Map<String, String> ownerIdMapping;

  const ImportResult({
    required this.conversationIds,
    required this.messagesImported,
    required this.filesImported,
    this.skipped = 0,
    this.conflicts = const [],
    this.providerCount = 0,
    this.ownerIdMapping = const {},
  });
}

/// 导入冲突
class ImportConflict {
  final String type; // 'conversation', 'message', etc.
  final String id;
  final String name;
  final ImportConflictResolution? resolution;

  const ImportConflict({
    required this.type,
    required this.id,
    required this.name,
    this.resolution,
  });

  ImportConflict copyWith({ImportConflictResolution? resolution}) {
    return ImportConflict(
      type: type,
      id: id,
      name: name,
      resolution: resolution ?? this.resolution,
    );
  }
}

/// 冲突解决方式
enum ImportConflictResolution {
  skip, // 跳过
  merge, // 合并
  createNew, // 新建副本
  replace, // 覆盖（危险）
}

/// Manifest 文件结构
class ExportManifest {
  final int formatVersion;
  final String appVersion;
  final String appName;
  final DateTime exportTime;
  final String? exportDevice;
  final List<String> includedScopes;
  final int conversationCount;
  final int messageCount;
  final int fileCount;
  final int? totalSizeBytes;
  final String? checksum;

  /// 模型渠道数量；0 表示未包含模型配置。
  final int providerCount;

  const ExportManifest({
    required this.formatVersion,
    required this.appVersion,
    this.appName = 'AIcove',
    required this.exportTime,
    this.exportDevice,
    required this.includedScopes,
    required this.conversationCount,
    required this.messageCount,
    required this.fileCount,
    this.totalSizeBytes,
    this.checksum,
    this.providerCount = 0,
  });

  Map<String, dynamic> toJson() => {
        'format_version': formatVersion,
        'app_version': appVersion,
        'app_name': appName,
        'export_time': exportTime.toIso8601String(),
        'export_device': exportDevice,
        'included_scopes': includedScopes,
        'conversation_count': conversationCount,
        'message_count': messageCount,
        'file_count': fileCount,
        'total_size_bytes': totalSizeBytes,
        'checksum': checksum,
        'provider_count': providerCount,
      };

  factory ExportManifest.fromJson(Map<String, dynamic> json) {
    return ExportManifest(
      formatVersion: json['format_version'] as int,
      appVersion: json['app_version'] as String,
      appName: json['app_name'] as String? ?? 'AIcove',
      exportTime: DateTime.parse(json['export_time'] as String),
      exportDevice: json['export_device'] as String?,
      includedScopes: (json['included_scopes'] as List<dynamic>?)
              ?.cast<String>() ??
          [],
      conversationCount: json['conversation_count'] as int? ?? 0,
      messageCount: json['message_count'] as int? ?? 0,
      fileCount: json['file_count'] as int? ?? 0,
      totalSizeBytes: json['total_size_bytes'] as int?,
      checksum: json['checksum'] as String?,
      providerCount: json['provider_count'] as int? ?? 0,
    );
  }
}
