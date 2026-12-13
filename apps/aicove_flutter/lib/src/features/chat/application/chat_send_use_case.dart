library;

import '../../../core/app_logger.dart' show TraceLogger;
import '../../observability/trace_models.dart' show TraceContext;
import '../../settings/app_settings.dart';
import '../domain/conversation.dart';
import '../domain/group_speaker_context.dart';
import '../domain/message.dart';
import '../services/chat_types.dart'
    show ApiCallResult, ApiConfig, AssistantMessageBuildResult;
import 'chat_ports.dart';
import 'chat_turn_command.dart';

typedef ChatFailoverExecutor = Future<(ApiCallResult, AppSettings)> Function({
  required List<String> modelsToTry,
  required Future<ApiConfig> Function(String model) buildConfig,
  required Future<ApiCallResult> Function(ApiConfig config) execute,
  required AppSettings settings,
});

typedef ChatResultDelivery = Future<void> Function({
  required AppSettings settings,
  required ApiCallResult apiResult,
  required AssistantMessageBuildResult buildResult,
});

class ChatPreparedTurn {
  const ChatPreparedTurn({
    required this.requestConversation,
    required this.history,
    required this.sessionId,
    this.modelsToTry,
    this.transformApiResult,
  });

  final Conversation requestConversation;
  final List<Message> history;
  final String sessionId;
  final List<String>? modelsToTry;
  final ApiCallResult Function(ApiCallResult rawResult)? transformApiResult;
}

class ChatSendTurnResult {
  const ChatSendTurnResult({
    required this.apiResult,
    required this.buildResult,
    required this.settings,
  });

  final ApiCallResult apiResult;
  final AssistantMessageBuildResult buildResult;
  final AppSettings settings;
}

class ChatTurnExecutionOptions {
  const ChatTurnExecutionOptions({
    required this.loadSettings,
    this.prepareTurn,
    this.resolveModelsToTry,
    this.onSpeakerResolved,
    this.resolveSpeakerModelsToTry,
    required this.executeWithFailover,
    required this.onToolExecuting,
    required this.deliverResult,
    required this.isCurrent,
    this.onStreamTextDelta,
    this.onStreamTextReset,
    this.onStreamToolCallObserved,
    this.onStreamingFallback,
  });

  final Future<AppSettings> Function() loadSettings;
  final Future<ChatPreparedTurn> Function(AppSettings settings)? prepareTurn;
  final List<String> Function(AppSettings settings)? resolveModelsToTry;

  /// 群聊发言者确定后通知宿主，让「这次生成归属谁」在流式占位、
  /// 中途停止、工具过程这些提前落库的路径上也有身份可用。
  final void Function(GroupSpeakerContext speaker)? onSpeakerResolved;

  /// 群聊发言时的模型链：每个成员用自己的模型，而不是群或全局默认。
  ///
  /// 与 [resolveModelsToTry] 分开，是因为成员只在轮到它发言时才知道是谁，
  /// 提前按群会话解析会把全群都压到同一个模型上。
  final List<String> Function(AppSettings settings, GroupSpeakerContext speaker)?
      resolveSpeakerModelsToTry;
  final ChatFailoverExecutor executeWithFailover;
  final void Function(String toolName) onToolExecuting;
  final ChatResultDelivery deliverResult;
  final bool Function() isCurrent;
  final void Function(String delta)? onStreamTextDelta;
  final void Function()? onStreamTextReset;
  final void Function()? onStreamToolCallObserved;
  final void Function()? onStreamingFallback;
}

class ChatSendUseCase {
  const ChatSendUseCase(this._sendPort);

  final ChatSendPort _sendPort;

  List<String> _normalizeModelsToTry({
    required AppSettings settings,
    List<String>? candidates,
  }) {
    final normalized = <String>[];

    void addCandidate(String? value) {
      final model = value?.trim();
      if (model == null || model.isEmpty || normalized.contains(model)) {
        return;
      }
      normalized.add(model);
    }

    for (final model in candidates ?? const <String>[]) {
      addCandidate(model);
    }

    if (normalized.isNotEmpty) {
      return normalized;
    }

    for (final model in settings.defaultChatModels) {
      addCandidate(model);
    }
    addCandidate(settings.defaultModelName);
    return normalized;
  }

  Future<ChatSendTurnResult?> executeTurn({
    required ChatTurnCommand command,
    required ChatTurnExecutionOptions options,
  }) async {
    final settings = await options.loadSettings();
    if (!options.isCurrent()) return null;

    final preparedTurn = options.prepareTurn != null
        ? await options.prepareTurn!(settings)
        : ChatPreparedTurn(
            requestConversation: command.conversation,
            history: await _sendPort.prepareHistoryFromStore(
              conv: command.conversation,
              userMsg: command.userMessage,
            ),
            sessionId: command.sessionId,
          );
    if (!options.isCurrent()) return null;

    final speaker = command.speaker;
    if (speaker != null) options.onSpeakerResolved?.call(speaker);
    final speakerModels = speaker == null
        ? null
        : options.resolveSpeakerModelsToTry?.call(
            settings,
            speaker,
          );
    final modelsToTry = _normalizeModelsToTry(
      settings: settings,
      candidates: preparedTurn.modelsToTry ??
          speakerModels ??
          options.resolveModelsToTry?.call(settings),
    );

    return _executeTurn(
      conversation: preparedTurn.requestConversation,
      userMessage: command.userMessage,
      apiText: command.apiText,
      traceContext: command.traceContext,
      trace: command.trace,
      settings: settings,
      history: preparedTurn.history,
      speaker: command.speaker,
      modelsToTry: modelsToTry,
      transformApiResult: preparedTurn.transformApiResult,
      executeWithFailover: options.executeWithFailover,
      execute: (config) => _sendPort.executeApiCall(
        config: config,
        sessionId: preparedTurn.sessionId,
        userText: command.apiText,
        turnId: command.userMessage.id,
        trace: command.trace,
        onToolExecuting: options.onToolExecuting,
        enableStreaming: command.isStreaming,
        onStreamTextDelta: options.onStreamTextDelta,
        onStreamTextReset: options.onStreamTextReset,
        onStreamToolCallObserved: options.onStreamToolCallObserved,
        onStreamingFallback: options.onStreamingFallback,
      ),
      deliverResult: options.deliverResult,
      isCurrent: options.isCurrent,
    );
  }

  Future<ChatSendTurnResult?> _executeTurn({
    required Conversation conversation,
    required Message userMessage,
    required String apiText,
    required TraceContext? traceContext,
    TraceLogger? trace,
    required AppSettings settings,
    required List<Message> history,
    GroupSpeakerContext? speaker,
    required List<String> modelsToTry,
    ApiCallResult Function(ApiCallResult rawResult)? transformApiResult,
    required ChatFailoverExecutor executeWithFailover,
    required Future<ApiCallResult> Function(ApiConfig config) execute,
    required ChatResultDelivery deliverResult,
    required bool Function() isCurrent,
  }) async {
    final (rawApiResult, usedSettings) = await executeWithFailover(
      modelsToTry: modelsToTry,
      buildConfig: (model) => _sendPort.prepareApiConfig(
        conv: conversation,
        history: history,
        userText: apiText,
        trace: trace,
        overrideModel: model,
        conversationId: conversation.id,
        speaker: speaker,
        traceContext: traceContext,
      ),
      execute: execute,
      settings: settings,
    );
    if (!isCurrent()) return null;
    final apiResult = transformApiResult?.call(rawApiResult) ?? rawApiResult;

    // 旧的“消息整理中”阶段会在 API 返回后额外切一次前端状态，
    // 但当前多模态链路已经在 deliverResult 内按顺序直接交付，
    // 再切一层 post-processing 状态只会制造闪烁，不再参与运行时流程。
    // 群聊发言：把发言者的 conversationId 写进 senderId，UI 才能按成员
    // 还原各自的头像与群昵称；缺了它整段群聊都会显示成群自己的名字和头像。
    final buildResult = _sendPort
        .buildAssistantMessages(
          apiResult: apiResult,
          settings: usedSettings,
        )
        .stampSender(speaker?.speakerConversationId);
    if (!isCurrent()) return null;

    await deliverResult(
      settings: usedSettings,
      apiResult: apiResult,
      buildResult: buildResult,
    );
    if (!isCurrent()) return null;

    return ChatSendTurnResult(
      apiResult: apiResult,
      buildResult: buildResult,
      settings: usedSettings,
    );
  }
}
