// 群聊点发送直接生效，不再落进"暂存 + 确认发送"那一步。
import 'dart:async';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:aicove_flutter/src/core/database/database.dart' as db;
import 'package:aicove_flutter/src/core/database/database_provider.dart';
import 'package:aicove_flutter/src/core/utils/message_formatter.dart';
import 'package:aicove_flutter/src/features/chat/application/chat_page_send_support.dart';
import 'package:aicove_flutter/src/features/chat/chat_actions.dart';
import 'package:aicove_flutter/src/features/chat/chat_providers.dart';
import 'package:aicove_flutter/src/features/chat/conversation_providers.dart';
import 'package:aicove_flutter/src/features/chat/conversation_timeline_providers.dart';
import 'package:aicove_flutter/src/features/chat/domain/conversation.dart';
import 'package:aicove_flutter/src/features/chat/domain/message.dart';
import 'package:aicove_flutter/src/features/chat/presentation/widgets/composer.dart';
import 'package:aicove_flutter/src/features/settings/app_settings.dart';
import 'package:aicove_flutter/src/ui/features/chat/pages/chat_page.dart';
import 'package:aicove_flutter/src/ui/theme/tokens.dart';

class _FakeAppSettingsNotifier extends AppSettingsNotifier {
  _FakeAppSettingsNotifier(this._settings);

  final AppSettings _settings;

  @override
  Future<AppSettings> build() async => _settings;
}

AppSettings _settings({required bool allowMultiMessageSend}) {
  const defaultModelRef = 'openai:gpt-4o-mini';
  return AppSettings(
    ttsEnabled: true,
    defaultModelName: defaultModelRef,
    defaultPersonaPrompt: '',
    modelList: const <String>[defaultModelRef],
    allKnownModels: const <String>[defaultModelRef],
    modelDisplayNames: const <String, String>{},
    modelTypes: const <String, String>{},
    modelConfigs: const <String, ModelConfig>{},
    apiKey: '',
    apiBaseUrl: 'https://api.openai.com/v1',
    imageGenerationEnabled: false,
    maxFileUploadMB: 10,
    contextWindowTokens: 272000,
    customModels: const <CustomModel>[],
    providers: const <ProviderAuth>[
      ProviderAuth(
        id: 'openai',
        apiKeys: <String>['test-key'],
        apiBaseUrl: 'https://api.openai.com/v1',
      ),
    ],
    modelProviderMap: const <String, String>{
      defaultModelRef: 'openai',
      'gpt-4o-mini': 'openai',
    },
    backendApiKey: '',
    messageChunkingEnabled: false,
    messageFormatConfig: const MessageFormatConfig(),
    textScaleFactor: 1.0,
    uiScaleFactor: 1.0,
    imagePreviewScale: 1.0,
    autoReplySettings: const AutoReplySettings(),
    globalBackgroundColor: GlobalBackgroundColor.white,
    chatBackgroundColor: ChatBackgroundColor.defaultColor,
    isDarkMode: false,
    useSystemTheme: true,
    accentColor: 'FC96AA',
    hideUserAvatar: true,
    defaultChatModels: const <String>[defaultModelRef],
    streamSegmentDelaySeconds: 0,
    allowMultiMessageSend: allowMultiMessageSend,
  );
}

/// 只观察有没有真的发出去：转发到模型的整条链路不在本用例范围内。
class _RecordingChatActions extends ChatActions {
  _RecordingChatActions(Ref ref) : super(ref);
  final List<String> sentTexts = <String>[];

  @override
  Future<void> sendComposerText(String text) async {
    sentTexts.add(text);
  }
}

class _AlwaysAllowSendSupport extends ChatPageSendSupport {
  _AlwaysAllowSendSupport(super.ref);

  @override
  Future<ChatPageVisionCompatibilityDecision> resolveVisionCompatibility({
    required Conversation conversation,
    bool currentMessageHasImage = false,
  }) async => const ChatPageVisionCompatibilityDecision.allow();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  for (final isGroup in <bool>[true, false]) {
    testWidgets('allowMultiMessageSend 打开时群聊仍然直接发送 isGroup=$isGroup', (
      tester,
    ) async {
      final now = DateTime(2026, 3, 24, 10, 0, 0);
      final conversation = Conversation(
        id: isGroup ? 'group_direct_send' : 'direct_send',
        title: isGroup ? '周末闲聊群' : '纳西妲',
        displayName: isGroup ? '周末闲聊群' : '纳西妲',
        kind: isGroup ? 'group' : 'direct',
        createdAt: now,
        updatedAt: now,
      );
      final database = db.AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(database.close);
      await database.into(database.conversations).insert(
            db.ConversationsCompanion.insert(
              id: conversation.id,
              title: conversation.title,
              displayName: conversation.displayName,
              createdAt: 0,
              updatedAt: 0,
            ),
          );
      late _RecordingChatActions actions;
      final container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(database),
          appSettingsProvider.overrideWith(
            () => _FakeAppSettingsNotifier(
              _settings(allowMultiMessageSend: true),
            ),
          ),
          chatActionsProvider.overrideWith(
            (ref) => actions = _RecordingChatActions(ref),
          ),
          chatPageSendSupportProvider.overrideWith(
            (ref) => _AlwaysAllowSendSupport(ref),
          ),
          activeConversationProvider.overrideWith((ref) => conversation),
          resolvedConversationByIdProvider(conversation.id)
              .overrideWith((ref) => conversation),
          conversationSnapshotByIdProvider(conversation.id)
              .overrideWith((ref) => conversation),
          conversationMessagesProvider(conversation.id)
              .overrideWith((ref) => const AsyncValue.data(<Message>[])),
          conversationHasMoreProvider(conversation.id)
              .overrideWith((ref) => false),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: ThemeData(
              extensions: <ThemeExtension<dynamic>>[MoeColors.light()],
            ),
            home: ChatPage(
              conversationId: conversation.id,
              initialConversation: conversation,
            ),
          ),
        ),
      );
      await tester.pump();

      final composer = tester.widget<Composer>(find.byType(Composer));
      final accepted = await composer.onSubmitText!('大家好');
      await tester.pump();

      final staged = container.read(
        stagedUserMessagesProvider(conversation.id),
      );
      if (isGroup) {
        expect(accepted, isTrue);
        expect(staged, isEmpty);
        expect(actions.sentTexts, <String>['大家好']);
      } else {
        expect(staged.map((m) => m.content), <String>['大家好']);
        expect(actions.sentTexts, isEmpty);
      }
    });
  }
}
