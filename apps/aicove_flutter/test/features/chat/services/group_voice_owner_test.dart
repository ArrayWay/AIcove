import 'package:aicove_flutter/src/core/utils/message_formatter.dart';
import 'package:aicove_flutter/src/features/chat/services/chat_types.dart';
import 'package:aicove_flutter/src/features/plugins/tts/voice_request.dart';
import 'package:aicove_flutter/src/features/settings/app_settings.dart';
import 'package:aicove_flutter/src/features/settings/settings_models.dart';
import 'package:flutter_test/flutter_test.dart';

/// 群聊发言时语音是按「发言成员」取的配置，请求的 sessionId 却是群 id。
/// 归属校验必须比发声角色（configOwnerId），不能拿群 id 去比成员。
void main() {
  test('群聊发言：语音属于成员时不算不一致', () {
    final config = _config(voiceOwner: 'char_alice', configOwner: 'char_alice');

    expect(_mismatch(config, sessionId: 'conv_group'), isFalse);
  });

  test('群聊发言换了成员而语音还是上一个成员的，仍然报错', () {
    final config = _config(voiceOwner: 'char_alice', configOwner: 'char_bob');

    expect(_mismatch(config, sessionId: 'conv_group'), isTrue);
  });

  test('单聊（没有 configOwnerId）退回按 sessionId 校验', () {
    expect(
      _mismatch(_config(voiceOwner: 'conv_a'), sessionId: 'conv_a'),
      isFalse,
    );
    expect(
      _mismatch(_config(voiceOwner: 'conv_a'), sessionId: 'conv_b'),
      isTrue,
    );
  });

  test('copyWith 保留发声角色，中途换请求不会丢归属', () {
    final config = _config(voiceOwner: 'char_alice', configOwner: 'char_alice');

    final copied = config.copyWith(messages: const <Map<String, dynamic>>[]);

    expect(copied.configOwnerId, 'char_alice');
    expect(copied.voiceRequest?.ownerId, 'char_alice');
  });
}

AppSettings _settings() => const AppSettings(
  ttsEnabled: true,
  defaultModelName: 'openai:gpt-4o',
  defaultPersonaPrompt: '',
  modelList: <String>[],
  allKnownModels: <String>[],
  modelDisplayNames: <String, String>{},
  modelTypes: <String, String>{},
  modelConfigs: <String, ModelConfig>{},
  apiKey: '',
  apiBaseUrl: 'https://api.openai.com/v1',
  maxFileUploadMB: 10,
  imageGenerationEnabled: false,
  contextWindowTokens: 272000,
  customModels: <CustomModel>[],
  providers: <ProviderAuth>[
    ProviderAuth(
      id: 'openai',
      apiKeys: <String>['test-key'],
      apiBaseUrl: 'https://api.openai.com/v1',
    ),
  ],
  modelProviderMap: <String, String>{'openai:gpt-4o': 'openai'},
  backendApiKey: '',
  messageChunkingEnabled: false,
  messageFormatConfig: const MessageFormatConfig(),
  autoReplySettings: const AutoReplySettings(),
  textScaleFactor: 1.0,
  uiScaleFactor: 1.0,
  imagePreviewScale: 1.0,
  globalBackgroundColor: GlobalBackgroundColor.white,
  chatBackgroundColor: ChatBackgroundColor.defaultColor,
  isDarkMode: false,
  useSystemTheme: true,
  accentColor: 'FC96AA',
);

ApiConfig _config({required String voiceOwner, String? configOwner}) => ApiConfig(
  settings: _settings(),
  modelFullId: 'openai:gpt-4o',
  providerApiBase: 'https://example.invalid',
  customConfig: const <String, dynamic>{},
  messages: const <Map<String, dynamic>>[],
  voiceRequest: VoiceRequest(ownerId: voiceOwner),
  configOwnerId: configOwner,
);

bool _mismatch(ApiConfig config, {required String sessionId}) =>
    config.voiceRequest != null &&
    config.voiceRequest!.ownerId != (config.configOwnerId ?? sessionId);
