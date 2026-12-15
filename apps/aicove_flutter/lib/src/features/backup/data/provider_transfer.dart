import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../settings/data/support/ui_models_store_support.dart';

/// 备份包中模型配置的文件名（与 conversations.json 同级）。
const String kProvidersArchiveFileName = 'providers.json';

/// 结构版本；导入时只接受自己认识的版本。
const int kProvidersArchiveVersion = 1;

/// 读取当前模型配置存储并转成可打包结构。
///
/// 模型配置真实落在 SharedPreferences（`aicove.ui_models.v1`），不在数据库里。
/// 这里刻意不走 `UiModelsStoreLocalDataSource.fetchAll()`：那条路径会把
/// `assets/local_keys.json` 的内置 Key 与各种默认值再注入一次，等于把
/// 「本机兜底数据」当成用户配置导出去。备份只应如实搬运已保存的内容。
///
/// [includeKeys] 为 false 时剥离 `apiKeys`，只保留渠道、地址与模型列表。
Future<Map<String, dynamic>?> loadProviderTransferData({
  required bool includeKeys,
}) async {
  final prefs = await SharedPreferences.getInstance();
  Map<String, dynamic> store;
  final raw = prefs.getString(kUiModelsStoreKey);
  if (raw != null && raw.isNotEmpty) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      store = decoded;
    } on FormatException {
      return null;
    }
  } else {
    // 兼容只会写旧 key 的历史版本。
    Map<String, dynamic>? legacy;
    for (final legacyKey in kUiModelsLegacyStoreKeys) {
      final legacyRaw = prefs.getString(legacyKey);
      if (legacyRaw == null || legacyRaw.isEmpty) continue;
      try {
        final decoded = jsonDecode(legacyRaw);
        if (decoded is! Map<String, dynamic>) continue;
        legacy = decoded;
        break;
      } on FormatException {
        continue;
      }
    }
    if (legacy == null) return null;
    store = legacy;
  }

  final providers = (store['providers'] as List? ?? const <dynamic>[])
      .whereType<Map>()
      .map((e) => Map<String, dynamic>.from(e.cast<String, dynamic>()))
      .toList(growable: false);
  if (providers.isEmpty) return null;

  final sanitized = [
    for (final provider in providers)
      {
        for (final entry in provider.entries)
          if (includeKeys || entry.key != 'apiKeys') entry.key: entry.value,
      },
  ];

  // 只搬运与渠道相关的键，其余（会话级 UI 状态、迁移标记等）不进备份包。
  return {
    'version': kProvidersArchiveVersion,
    'include_keys': includeKeys,
    'providers': sanitized,
    if (store['provider_order'] is List)
      'provider_order': store['provider_order'],
  };
}

/// 备份包内模型配置的统计信息，用于导出弹窗与导入预览展示。
class ProviderTransferSummary {
  const ProviderTransferSummary({
    required this.providerCount,
    required this.modelCount,
    required this.keyCount,
  });

  final int providerCount;
  final int modelCount;
  final int keyCount;

  static const ProviderTransferSummary empty = ProviderTransferSummary(
    providerCount: 0,
    modelCount: 0,
    keyCount: 0,
  );

  bool get isEmpty => providerCount == 0;

  static ProviderTransferSummary fromData(Map<String, dynamic>? data) {
    if (data == null) return empty;
    var models = 0;
    var keys = 0;
    final providers = data['providers'];
    if (providers is! List) return empty;
    for (final provider in providers) {
      if (provider is! Map) continue;
      final providerModels = provider['models'];
      if (providerModels is List) models += providerModels.length;
      final providerKeys = provider['apiKeys'];
      if (providerKeys is List) {
        keys += providerKeys
            .where((k) => k?.toString().trim().isNotEmpty == true)
            .length;
      }
    }
    return ProviderTransferSummary(
      providerCount: providers.length,
      modelCount: models,
      keyCount: keys,
    );
  }
}

/// 把备份包里的模型配置合并进本机存储，返回合并后的渠道数量。
///
/// 合并规则（宁可少覆盖，也不能把用户手头的配置抹掉）：
/// - 按 `id` 匹配已有渠道；只有包里带的字段被覆盖。
/// - `includeKeys` 为 false，或包里某个渠道没有可用的 Key 时，保留本机已有 Key。
/// - 本机没有的渠道直接新增。
Future<int> applyProviderTransferData(
  Map<String, dynamic> data, {
  required bool includeKeys,
}) async {
  final incoming = (data['providers'] as List? ?? const <dynamic>[])
      .whereType<Map>()
      .map((e) => Map<String, dynamic>.from(e.cast<String, dynamic>()))
      .where((e) => (e['id']?.toString().trim() ?? '').isNotEmpty)
      .toList(growable: false);
  if (incoming.isEmpty) return 0;

  final prefs = await SharedPreferences.getInstance();
  Map<String, dynamic> store = <String, dynamic>{};
  final raw = prefs.getString(kUiModelsStoreKey);
  if (raw != null && raw.isNotEmpty) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) store = decoded;
    } on FormatException {
      // 本机存储损坏时按空库处理：备份内容是当前唯一可用的配置来源。
    }
  }

  final current = (store['providers'] as List? ?? const <dynamic>[])
      .whereType<Map>()
      .map((e) => Map<String, dynamic>.from(e.cast<String, dynamic>()))
      .toList();
  final byId = <String, Map<String, dynamic>>{
    for (final provider in current)
      if ((provider['id']?.toString().trim() ?? '').isNotEmpty)
        provider['id'].toString().trim(): provider,
  };

  for (final provider in incoming) {
    final id = provider['id'].toString().trim();
    final existing = byId[id];
    if (existing == null) {
      byId[id] = Map<String, dynamic>.from(provider);
      continue;
    }
    final merged = Map<String, dynamic>.from(existing);
    for (final entry in provider.entries) {
      if (entry.key == 'id') continue;
      if (entry.key == 'apiKeys' && !includeKeys) continue;
      merged[entry.key] = entry.value;
    }
    if (!includeKeys || !_hasUsableKeys(provider['apiKeys'])) {
      // 包里没有 Key 时不能把本机已有的 Key 清空。
      if (_hasUsableKeys(existing['apiKeys'])) {
        merged['apiKeys'] = existing['apiKeys'];
      }
    }
    byId[id] = merged;
  }

  final ordered = <Map<String, dynamic>>[];
  for (final provider in current) {
    final id = provider['id']?.toString().trim() ?? '';
    final merged = byId.remove(id);
    if (merged != null) ordered.add(merged);
  }
  // 包里有、本机没有的渠道追加在末尾，保持用户原有排序不变。
  for (final provider in incoming) {
    final id = provider['id'].toString().trim();
    final merged = byId.remove(id);
    if (merged != null) ordered.add(merged);
  }
  ordered.addAll(byId.values);
  store['providers'] = ordered;

  final order = data['provider_order'];
  if (order is List) store['provider_order'] = order;

  await prefs.setString(kUiModelsStoreKey, jsonEncode(store));
  return ordered.length;
}

bool _hasUsableKeys(dynamic keys) =>
    keys is List && keys.any((k) => k?.toString().trim().isNotEmpty == true);
