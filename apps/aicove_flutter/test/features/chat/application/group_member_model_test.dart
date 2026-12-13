import 'package:flutter_test/flutter_test.dart';

import 'package:aicove_flutter/src/core/utils/message_formatter.dart';
import 'package:aicove_flutter/src/features/chat/application/conversation_model.dart';
import 'package:aicove_flutter/src/features/chat/domain/conversation.dart';
import 'package:aicove_flutter/src/features/settings/app_settings.dart';

/// 群聊里每个成员用自己的模型，而不是全群压在一个模型上。
void main() {
  final settings = _settings();

  Conversation member(String id, String? model) => Conversation(
        id: id,
        title: id,
        displayName: id,
        createdAt: DateTime(2026),
        updatedAt: DateTime(2026),
        messages: const [],
        sessionProvider: model,
      );

  test('members bound to different models keep their own primary model', () {
    final alice = member('alice', 'openai:c');
    final bob = member('bob', 'openai:b');

    expect(conversationPrimaryModel(settings, alice), 'openai:c');
    expect(conversationPrimaryModel(settings, bob), 'openai:b');
  });

  test('a member without its own model falls back to the default queue', () {
    final carol = member('carol', null);

    expect(conversationPrimaryModel(settings, carol), 'openai:a');
    expect(conversationChatModels(settings, carol), ['openai:a', 'openai:b']);
  });

  test('a member whose model was removed falls back instead of failing', () {
    final dave = member('dave', 'openai:removed');

    expect(conversationPrimaryModel(settings, dave), 'openai:a');
  });

  test('one member choice does not leak into another member', () {
    final alice = member('alice', 'openai:c');
    final bob = member('bob', null);

    expect(conversationPrimaryModel(settings, alice), 'openai:c');
    expect(conversationPrimaryModel(settings, bob), 'openai:a');
  });
}

AppSettings _settings() {
  const models = ['openai:a', 'openai:b', 'openai:c'];
  return AppSettings(
    ttsEnabled: false,
    defaultModelName: 'openai:a',
    defaultChatModels: const ['openai:a', 'openai:b'],
    defaultPersonaPrompt: '',
    modelList: models,
    allKnownModels: models,
    modelDisplayNames: const {},
    modelTypes: const {},
    modelConfigs: const {},
    apiKey: '',
    apiBaseUrl: '',
    imageGenerationEnabled: false,
    maxFileUploadMB: 10,
    contextWindowTokens: 1000,
    customModels: const [],
    providers: const [],
    modelProviderMap: const {},
    backendApiKey: '',
    messageChunkingEnabled: false,
    messageFormatConfig: const MessageFormatConfig(),
    textScaleFactor: 1.0,
    uiScaleFactor: 1.0,
    autoReplySettings: const AutoReplySettings(),
    globalBackgroundColor: GlobalBackgroundColor.white,
    chatBackgroundColor: ChatBackgroundColor.defaultColor,
    isDarkMode: false,
    useSystemTheme: true,
    accentColor: 'FC96AA',
  );
}
