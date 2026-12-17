part of 'chat_actions.dart';

extension ChatActionsTurnRunner on ChatActions {
  Future<ChatSendTurnResult?> _executeTurnCommand({
    required ChatTurnCommand command,
    required Future<AppSettings> Function() loadSettings,
    List<String> Function(AppSettings settings)? resolveModelsToTry,
    List<String> Function(AppSettings settings, GroupSpeakerContext speaker)?
        resolveSpeakerModelsToTry,
    Future<ChatPreparedTurn> Function(AppSettings settings)? prepareTurn,
    required ChatFailoverExecutor executeWithFailover,
    required void Function(String toolName) onToolExecuting,
    required ChatResultDelivery deliverResult,
    required bool Function() isCurrent,
    void Function(String delta)? onStreamTextDelta,
    void Function()? onStreamTextReset,
    void Function()? onStreamToolCallObserved,
    void Function()? onStreamingFallback,
  }) {
    final task = _activeGenerations[command.conversation.id];
    return _sendUseCase.executeTurn(
      command: command,
      options: ChatTurnExecutionOptions(
        loadSettings: loadSettings,
        prepareTurn: prepareTurn,
        resolveModelsToTry: resolveModelsToTry,
        resolveSpeakerModelsToTry: resolveSpeakerModelsToTry,
        executeWithFailover: executeWithFailover,
        onToolExecuting: onToolExecuting,
        deliverResult: ({
          required settings,
          required apiResult,
          required buildResult,
        }) async {
          task?.toolProgress.formalRawId = buildResult.rawMessage?.id;
          try {
            await deliverResult(
              settings: settings,
              apiResult: apiResult,
              buildResult: buildResult,
            );
          } finally {
            // 交接点是正式 raw 落库，与后续分段展示、取消、交付报错无关。
            if (task != null) {
              try {
                if (await _formalRawStored(task)) {
                  await _settleToolProgress(task);
                }
              } catch (e) {
                AppLogger.warning('ChatActions', '工具过程交接失败',
                    metadata: {'convId': task.convId, 'error': e.toString()});
              }
            }
          }
        },
        isCurrent: isCurrent,
        onStreamTextDelta: onStreamTextDelta,
        onStreamTextReset: onStreamTextReset,
        onStreamToolCallObserved: onStreamToolCallObserved,
        onStreamingFallback: onStreamingFallback,
      ),
    );
  }

  /// 群聊成员的执行选项：每个成员一套流式交付与失败切换。
  ///
  /// 导演在每个成员发言前才调用这里，所以发言者已经确定：模型链、过程记录
  /// 归属和交付都能按成员各自的会话走，而不是压在群会话上。
  ChatTurnExecutionOptions _buildGroupTurnOptions({
    required Conversation conv,
    required String convId,
    required int runId,
    required String userMsgId,
    required AppSettings settings,
    required TraceContext? traceContext,
    required TraceLogger? trace,
    required _StreamPlaceholderDelivery? Function() streamDelivery,
    required void Function() onStreamCommitted,
  }) {
    bool isCurrent() => _isGenerationCurrent(convId, runId);
    final task = _activeGenerations[convId];
    return ChatTurnExecutionOptions(
      loadSettings: () async => settings,
      // 中途停止、工具过程这些提前落库的路径拿的是任务上的身份，
      // 发言者一确定就写进去，别让它们退化成群会话的名字和头像。
      onSpeakerResolved: (speaker) {
        task?.toolProgress.senderId = speaker.speakerConversationId;
      },
      // 每个成员用自己的模型：模型是发言者会话的一部分，不是群的。
      resolveSpeakerModelsToTry: (settings, speaker) {
        final speakerConv = _ref.read(
          resolvedConversationByIdProvider(speaker.speakerConversationId),
        );
        return _resolvePreferredChatModels(settings, speakerConv ?? conv);
      },
      executeWithFailover: ({
        required modelsToTry,
        required buildConfig,
        required execute,
        required settings,
      }) =>
          _executeWithFailover(
        convId: convId,
        modelsToTry: modelsToTry,
        buildConfig: buildConfig,
        execute: (config) {
          streamDelivery()?.setTransportStreaming(
            config.presetScript?.hasContentTransport ?? false,
          );
          return execute(config.copyWith(
            onTransportStreamingChanged: (enabled) =>
                streamDelivery()?.setTransportStreaming(enabled),
          ));
        },
        settings: settings,
      ),
      onToolExecuting: (toolName) => _updateStatusForTool(convId, toolName),
      deliverResult: ({
        required settings,
        required apiResult,
        required buildResult,
      }) async {
        task?.toolProgress.formalRawId = buildResult.rawMessage?.id;
        final delivery = streamDelivery();
        final finalText = _resolveFinalStreamText(apiResult, buildResult);
        if (delivery != null && delivery.canFinalizeWith(finalText: finalText)) {
          await delivery.finalize(finalText: finalText);
          if (!isCurrent()) return;
          await _commitStreamDelivery(
            streamDelivery: delivery,
            runId: runId,
            convId: convId,
            userMsgId: userMsgId,
            buildResult: buildResult,
            replyText: apiResult.rawReplyText,
            pluginEvents: apiResult.pluginEvents,
            ttsEnabled: settings.ttsEnabled,
            explicitTts: true,
            trace: trace,
          );
          onStreamCommitted();
          return;
        }
        await delivery?.removePlaceholders();
        if (!isCurrent()) return;
        await _ttsHandler.deliverSegmentedMessages(
          convId: convId,
          userMsgId: userMsgId,
          buildResult: buildResult,
          replyText: apiResult.rawReplyText,
          pluginEvents: apiResult.pluginEvents,
          ttsEnabled: settings.ttsEnabled,
          explicitTts: true,
          shouldCommit: isCurrent,
          trace: trace,
        );
      },
      isCurrent: isCurrent,
      onStreamTextDelta: (delta) {
        if (!isCurrent()) return;
        if (delta.isNotEmpty) _setConversationRetryStatus(convId, null);
        streamDelivery()?.onDelta(delta);
      },
      onStreamTextReset: () {
        if (!isCurrent()) return;
        streamDelivery()?.onStreamReset();
      },
      onStreamToolCallObserved: () {
        if (!isCurrent()) return;
        streamDelivery()?.onToolCallObserved();
      },
      onStreamingFallback: () {
        if (!isCurrent()) return;
        streamDelivery()?.onStreamingFallback();
      },
    );
  }

  /// 自主聊天（模式 B）用的执行选项。
  ///
  /// 自主轮次没有前台消息、没有输入框，但仍然是一次真实的模型调用：
  /// 失败切换、工具执行、结果落库都必须照常走，否则成员「主动说的话」
  /// 不会进入历史，也拿不到自己的模型。这里只把流式占位等交互相关部分关掉。
  ChatTurnExecutionOptions autonomousGroupExecutionOptions({
    required Conversation groupConv,
    required AppSettings settings,
  }) {
    final convId = groupConv.id;
    final task = _activeGenerations[convId];
    return ChatTurnExecutionOptions(
      loadSettings: () async => settings,
      onSpeakerResolved: (speaker) {
        task?.toolProgress.senderId = speaker.speakerConversationId;
      },
      resolveSpeakerModelsToTry: (settings, speaker) {
        final speakerConv = _ref.read(
          resolvedConversationByIdProvider(speaker.speakerConversationId),
        );
        return _resolvePreferredChatModels(settings, speakerConv ?? groupConv);
      },
      executeWithFailover: ({
        required modelsToTry,
        required buildConfig,
        required execute,
        required settings,
      }) =>
          _executeWithFailover(
        convId: convId,
        modelsToTry: modelsToTry,
        buildConfig: buildConfig,
        execute: execute,
        settings: settings,
      ),
      onToolExecuting: (toolName) {},
      // 落库：自主轮次没有前台流式占位，也没有输入框里的用户消息，
      // 但成员说的话必须真的写进群会话历史，否则用户看到的就是
      // 「日志说这轮完成了 6 条，聊天界面一条都没有」。
      //
      // userMsgId 用本轮发言者自己的消息锚点（导演传进来的合成触发消息），
      // 它只用于诊断归属与「发送成功」标记，不存在时退回空串。
      deliverResult: ({
        required settings,
        required apiResult,
        required buildResult,
      }) async {
        task?.toolProgress.formalRawId = buildResult.rawMessage?.id;
        await _ttsHandler.deliverSegmentedMessages(
          convId: convId,
          userMsgId: buildResult.rawMessage?.sourceMessageId ??
              buildResult.rawMessage?.id ??
              '',
          buildResult: buildResult,
          replyText: apiResult.rawReplyText,
          pluginEvents: apiResult.pluginEvents,
          ttsEnabled: settings.ttsEnabled,
          explicitTts: true,
          // 自主发言是「用户没在看时自己冒出来的消息」，必须计未读，
          // 否则群聊徽标永远停在 1。
          countAsUnread: true,
        );
      },
      isCurrent: () => true,
    );
  }

  /// 单聊角色「自己开口」的执行选项。
  ///
  /// 与 [autonomousGroupExecutionOptions] 同构：没有前台用户消息、没有输入框，
  /// 但模型调用、失败切换、结果落库都要照常走。区别只有两点：
  /// 1. 发言者是单聊角色自己（不是群成员）；
  /// 2. 落库时计未读——用户没在看时冒出来的消息才算未读。
  ChatTurnExecutionOptions _singleChatSelfTalkOptions({
    required Conversation conversation,
    required AppSettings settings,
  }) {
    final convId = conversation.id;
    final task = _activeGenerations[convId];
    return ChatTurnExecutionOptions(
      loadSettings: () async => settings,
      onSpeakerResolved: (speaker) {
        task?.toolProgress.senderId = speaker.speakerConversationId;
      },
      resolveSpeakerModelsToTry: (settings, speaker) {
        final speakerConv = _ref.read(
          resolvedConversationByIdProvider(speaker.speakerConversationId),
        );
        return _resolvePreferredChatModels(settings, speakerConv ?? conversation);
      },
      executeWithFailover: ({
        required modelsToTry,
        required buildConfig,
        required execute,
        required settings,
      }) =>
          _executeWithFailover(
        convId: convId,
        modelsToTry: modelsToTry,
        buildConfig: buildConfig,
        execute: execute,
        settings: settings,
      ),
      onToolExecuting: (toolName) {},
      deliverResult: ({
        required settings,
        required apiResult,
        required buildResult,
      }) async {
        task?.toolProgress.formalRawId = buildResult.rawMessage?.id;
        await _ttsHandler.deliverSegmentedMessages(
          convId: convId,
          userMsgId: buildResult.rawMessage?.sourceMessageId ??
              buildResult.rawMessage?.id ??
              '',
          buildResult: buildResult,
          replyText: apiResult.rawReplyText,
          pluginEvents: apiResult.pluginEvents,
          ttsEnabled: settings.ttsEnabled,
          explicitTts: true,
          countAsUnread: true,
        );
      },
      isCurrent: () => true,
    );
  }

  /// 单聊角色「连续追问」：说完一句后自己再补一句。
  ///
  /// 真人聊天经常是「一句 → 停一下 → 又想起什么再补一句」。这里不伪造用户
  /// 消息，直接以角色身份再跑一轮，让上下文自然延续。
  Future<void> sendFollowUpContinuation({
    required Conversation conversation,
    required int round,
  }) async {
    if (conversation.isGroup) return;
    final settings = await _ref.read(appSettingsProvider.future);
    final anchor = await _lastAssistantMessage(conversation.id);
    final prompt = _followUpPrompt(round);
    final command = ChatTurnCommand.streaming(
      conversation: conversation,
      userMessage: (anchor ??
              _sendPort.createUserMessage(text: prompt, imagePath: null))
          .copyWith(content: prompt),
      sessionId: '${conversation.id}-followup-$round',
      apiText: prompt,
      traceContext: null,
      speaker: GroupSpeakerContext(
        groupId: conversation.id,
        speakerConversationId: conversation.id,
        speakerDisplayName: conversation.displayName,
      ),
    );
    await _sendUseCase.executeTurn(
      command: command,
      options: _singleChatSelfTalkOptions(
        conversation: conversation,
        settings: settings,
      ),
    );
  }

  /// 单聊角色「主动发起话题」：用户很久没说话时自己找个话题开口。
  Future<void> sendProactiveTopic({required Conversation conversation}) async {
    if (conversation.isGroup) return;
    final settings = await _ref.read(appSettingsProvider.future);
    final anchor = await _lastAssistantMessage(conversation.id);
    final prompt = _proactiveTopicPrompt();
    final command = ChatTurnCommand.streaming(
      conversation: conversation,
      userMessage: (anchor ??
              _sendPort.createUserMessage(text: prompt, imagePath: null))
          .copyWith(content: prompt),
      sessionId: '${conversation.id}-proactive-'
          '${DateTime.now().millisecondsSinceEpoch}',
      apiText: prompt,
      traceContext: null,
      speaker: GroupSpeakerContext(
        groupId: conversation.id,
        speakerConversationId: conversation.id,
        speakerDisplayName: conversation.displayName,
      ),
    );
    await _sendUseCase.executeTurn(
      command: command,
      options: _singleChatSelfTalkOptions(
        conversation: conversation,
        settings: settings,
      ),
    );
  }

  /// 取会话最后一条助手消息，作为「自己开口」的上下文锚点。
  Future<Message?> _lastAssistantMessage(String conversationId) async {
    try {
      final messages = await _ref
          .read(conversationTimelineCacheProvider)
          .loadCachedMessages(conversationId);
      for (final message in messages.reversed) {
        if (message.role == 'assistant') return message;
      }
    } catch (error) {
      AppLogger.warning('ChatActions', '读取上下文锚点失败',
          metadata: {'convId': conversationId, 'error': error.toString()});
    }
    return null;
  }

  /// 连续追问的引导语。
  ///
  /// 不写「请再说一句」这种机械指令——那会让角色复读。给一个「想起什么
  /// 再补一句」的自然动机，并明确禁止重复上一句。
  String _followUpPrompt(int round) {
    if (round <= 1) {
      return '（你刚说完一句，忽然又想起点什么，想再补一句。'
          '自然接着说，不要重复刚才说过的内容，也不要解释你在补话。）';
    }
    return '（你还想再说一句。保持自然，不要重复前面说过的内容。）';
  }

  /// 主动发起话题的引导语。
  String _proactiveTopicPrompt() {
    return '（对方有一阵没说话了。你想主动找个话题开口，'
        '可以聊聊你最近在想的事、问问对方在做什么，或者分享一件小事。'
        '自然一点，不要提「很久没说话」这件事。）';
  }

  Future<void> _notifyUserMessageActivity(
    String conversationId,
    Message userMessage,
  ) {
    return _ref.read(analyzerSchedulerProvider).handleUserMessageActivity(
          conversationId: conversationId,
          messageId: userMessage.id,
          occurredAt: userMessage.createdAt,
        );
  }

  List<String> _resolvePreferredChatModels(
    AppSettings settings,
    Conversation? conv,
  ) {
    return conversationChatModels(settings, conv);
  }

  Future<void> _persistUserMessageForSend(
      {required String convId,
      required Message userMsg,
      required String displayText,
      required int runId,
      ChatEditDraft? edit,
      bool finishOnFailure = true,
      void Function(Message)? onUserCommitted}) async {
    try {
      if (edit == null) {
        await _sendPort.addUserMessage(
            convId: convId, userMsg: userMsg, displayText: displayText);
      } else {
        if (edit.conversationId != convId) throw StateError('编辑会话不匹配');
        await _ref.read(chatEditPortProvider).commitEdit(edit, userMsg);
      }
    } catch (_) {
      // 没有受理这条消息：排队的输入不再接着发。
      if (_isGenerationCurrent(convId, runId)) {
        _activeGenerations[convId]!.failed = true;
      }
      if (finishOnFailure) await _finishGeneration(convId, runId);
      rethrow;
    }
    try {
      final remoteRuns = await ModelRequestLedger.instance.activeRemoteRunsForConversation(convId);
      _ref.read(conversationRemoteRunningNoticeProvider(convId).notifier).state = remoteRuns.isEmpty ? null : '另一台设备（${remoteRuns.first.deviceName}）正在生成回复，已继续在本机发送';
    } catch (error) {
      AppLogger.warning('ModelRequestLedger', '读取模型请求记录失败', metadata: {'error': '$error'});
    }
    onUserCommitted?.call(userMsg);
    if (edit != null) {
      try {
        await _ref
            .read(conversationTimelineCacheProvider)
            .reloadConversationFromRawStore(convId);
      } catch (_) {
        AppLogger.warning('ChatActions', '编辑已落库，时间线刷新失败；重新进入会话可恢复');
      }
    }
  }

  Future<void> _sendText(String text,
      {ChatEditDraft? edit, void Function(Message)? onUserCommitted,
      Conversation? targetConversation, Message? preparedMessage,
      bool batchHasImage = false, int? preparedRunId,
      _QueuedSend? queued}) async {
    final conv = targetConversation ?? _ref.read(activeConversationProvider);
    if (conv == null || text.trim().isEmpty) return;
    final convId = conv.id;

    final userMsg = preparedMessage ?? _sendPort.createUserMessage(text: text, imagePath: null);
    queued?.messageId = userMsg.id;
    // 在第一个 await 前登记任务，排队输入交接时不暴露空闲状态。
    final runId = preparedRunId ?? _startGeneration(
      convId: convId, userMsgId: userMsg.id, queued: queued,
    );
    final generation = _activeGenerations[convId]!;
    TraceContext? traceContext;
    TraceLogger? trace;
    AppSettings? settingsSnapshot;
    _StreamPlaceholderDelivery? streamDelivery;
    var streamCommitted = false;
    var userPersisted = false;
    var persistenceStarted = false;
    void acceptUserMessage(Message message) {
      userPersisted = true;
      queued?.phase = _QueuedPhase.committed;
      onUserCommitted?.call(message);
    }
    try {
      traceContext = await _startTurnTrace(
        convId: convId,
        turnId: userMsg.id,
        entry: 'send_text',
        meta: {'inputLength': text.length},
      );
      trace = AppLogger.startTrace('AI消息发送',
          source: 'ChatActions', traceId: traceContext?.traceId);
      if (!_isGenerationCurrent(convId, runId)) return;
      if (queued != null) {
        // 落库前被停止的排队输入已由停止退回，这里不再落库。
        if (!_isGenerationCurrent(convId, runId)) return;
        queued.phase = _QueuedPhase.persisting;
      }
      persistenceStarted = true;
      await _persistUserMessageForSend(
          convId: convId,
          userMsg: userMsg,
          displayText: text,
          runId: runId,
          edit: edit,
          finishOnFailure: false,
          onUserCommitted: (message) {
            acceptUserMessage(message);
          });
      _recordTurnTrace(
        traceContext,
        TraceStage.userMessagePersisted,
        meta: {'hasImage': false},
      );
      await _awaitGenerationKeepAlive(convId, runId);
      await _notifyUserMessageActivity(convId, userMsg);
      if (!_isGenerationCurrent(convId, runId)) return;

      final initialSettings = await _ref.read(appSettingsProvider.future);
      settingsSnapshot = initialSettings;
      streamDelivery = await _createStreamDelivery(
        convId: convId,
        runId: runId,
        settings: initialSettings,
        traceContext: traceContext,
      );
      await streamDelivery.start();
      _setGenerationInterruptCleanup(convId, runId, () async {
        await _savePartialStream(delivery: streamDelivery, convId: convId, userMsgId: userMsg.id,
          status: ApiRunStatus.cancelled, settings: initialSettings, task: generation);
        await streamDelivery?.removePlaceholders();
        streamDelivery?.dispose();
      });
      await _runWithProviderRefreshRetry<void>(
        entry: 'send_text',
        convId: convId,
        beforeRetry: (_) async {
          if (!streamCommitted) {
            await streamDelivery?.removePlaceholders();
          }
          streamDelivery?.dispose();
          streamDelivery = null;
          streamCommitted = false;
        },
        task: () async {
          final settings = initialSettings;
          if (streamDelivery == null) {
            streamDelivery = await _createStreamDelivery(
              convId: convId,
              runId: runId,
              settings: settings,
              traceContext: traceContext,
            );
            await streamDelivery!.start();
          }

          // 群聊不由单个助手代答：交给导演按成员逐个发言，每条消息才会带上
          // 自己的发言者、人设和模型。
          if (conv.isGroup) {
            final groupResult = await _ref
                .read(groupDirectorProvider)
                .dispatchOnUserMessage(
                  groupConv: conv,
                  userMessage: userMsg,
                  executionOptions: _buildGroupTurnOptions(
                    conv: conv,
                    convId: convId,
                    runId: runId,
                    userMsgId: userMsg.id,
                    settings: settings,
                    traceContext: traceContext,
                    trace: trace,
                    streamDelivery: () => streamDelivery,
                    onStreamCommitted: () => streamCommitted = true,
                  ),
                );
            if (!_isGenerationCurrent(convId, runId)) return;
            if (groupResult.completed.isEmpty && groupResult.errors.isNotEmpty) {
              AppLogger.warning(
                'ChatActions',
                '群聊本轮没有成员完成发言',
                metadata: {
                  'convId': convId,
                  'errors': groupResult.errors.join(' | '),
                },
              );
              _setConversationError(convId, groupResult.errors.first);
            }
            trace?.end(additionalMessage: '群聊发言完成');
            _recordTurnTrace(traceContext, TraceStage.turnCompleted);
            return;
          }

          final turnResult = await _executeStreamingTurn(
            command: ChatTurnCommand.streaming(
              conversation: conv,
              userMessage: userMsg,
              sessionId: convId,
              apiText: text,
              traceContext: traceContext,
              trace: trace,
            ),
            loadSettings: () async => settings,
            resolveModelsToTry: (settings) => batchHasImage
                ? conversationChatModels(settings, conv,
                    base: _sendPort.buildImageSendModelRefs(settings))
                : _resolvePreferredChatModels(settings, conv),
            executeWithFailover: ({
              required modelsToTry,
              required buildConfig,
              required execute,
              required settings,
            }) =>
                _executeWithFailover(
              convId: convId,
              modelsToTry: modelsToTry,
              buildConfig: buildConfig,
              execute: (config) {
                streamDelivery?.setTransportStreaming(
                  config.presetScript?.hasContentTransport ?? false,
                );
                return execute(config.copyWith(
                  onTransportStreamingChanged: (enabled) =>
                      streamDelivery?.setTransportStreaming(enabled),
                ));
              },
              settings: settings,
            ),
            convId: convId,
            runId: runId,
            userMsgId: userMsg.id,
            streamDelivery: () => streamDelivery,
            onStreamCommitted: () => streamCommitted = true,
          );
          if (turnResult == null) return;
          if (!_isGenerationCurrent(convId, runId)) return;
          for (final message in turnResult.buildResult.messages) {
            _diagnostics.bindMessage(
                message.id, _diagnostics.forTurn(traceContext?.turnId));
          }
          _recordTurnTrace(
            traceContext,
            TraceStage.messageDelivered,
            meta: {
              'assistantMessageCount': turnResult.buildResult.messages.length,
              'streamCommitted': streamCommitted,
            },
          );
          trace?.end(additionalMessage: '完成');
          _recordTurnTrace(traceContext, TraceStage.turnCompleted);

          // 单聊「连续追问」：角色说完后按设置决定要不要自己再补一句。
          // 群聊走导演的多成员接话，这里只处理单聊。
          if (!conv.isGroup) {
            _ref.read(singleChatRhythmProvider).scheduleFollowUp(
                  conversation: conv,
                  round: 1,
                );
          }
        },
      );
    } catch (e, stack) {
      // addUserMessage may commit raw before a cache/summary refresh fails.
      // Only a durable row counts as acceptance; never mark a nonexistent draft.
      if (!userPersisted && persistenceStarted) {
        var stored = false;
        try {
          stored = await _ref.read(chatHistoryStoreProvider).isRawMessageActive(
            conversationId: convId, messageId: userMsg.id);
        } catch (lookupError) {
          AppLogger.warning('ChatActions', '确认用户消息落库状态失败',
              metadata: {'error': lookupError.toString()});
        }
        if (stored) {
          try {
            acceptUserMessage(userMsg);
          } catch (callbackError) {
            AppLogger.warning('ChatActions', '用户消息已落库，受理回调失败',
                metadata: {'error': callbackError.toString()});
          }
        }
      }
      generation.failed = true;
      if (!userPersisted) rethrow;
      if (!_isGenerationCurrent(convId, runId)) return;
      try {
        if (streamDelivery != null) {
          await _savePartialStream(delivery: streamDelivery, convId: convId,
            userMsgId: userMsg.id, status: ApiRunStatus.failed,
            settings: settingsSnapshot!, task: generation);
        }
      } catch (partialError) {
        AppLogger.warning('ChatActions', '保存半截回复失败',
            metadata: {'error': partialError.toString()});
      }
      if (!_isGenerationCurrent(convId, runId)) return;
      trace?.error('失败', metadata: {'error': e.toString()});
      trace?.end(additionalMessage: '失败');
      _recordTurnTrace(
        traceContext,
        TraceStage.turnFailed,
        status: TraceEventStatus.failed,
        error: e,
        stackTrace: stack,
        meta: {'error': e.toString()},
      );
      _setConversationError(convId, e.toString());
      await _sendPort.markUserMessageFailed(
          convId: convId, userMsgId: userMsg.id);
    } finally {
      try {
        if (!streamCommitted) await streamDelivery?.removePlaceholders();
      } catch (cleanupError) {
        AppLogger.warning('ChatActions', '清理流式占位失败',
            metadata: {'error': cleanupError.toString()});
      } finally {
        try {
          streamDelivery?.dispose();
        } finally {
          await _finishGeneration(convId, runId);
        }
      }
    }
  }

  String _resolveFinalStreamText(
    ApiCallResult apiResult,
    AssistantMessageBuildResult buildResult,
  ) {
    final rawReplyText = apiResult.replyText.trim();
    if (rawReplyText.isNotEmpty) {
      return apiResult.replyText;
    }
    final processedText = apiResult.processedText.trim();
    if (processedText.isNotEmpty) {
      return processedText;
    }
    return _extractAssistantTextForStream(buildResult);
  }

  String _extractAssistantTextForStream(
      AssistantMessageBuildResult buildResult) {
    final parts = <String>[];
    for (final message in buildResult.messages) {
      if (message.role != 'assistant') continue;
      final blocks = message.blocks;
      if (blocks != null && blocks.isNotEmpty) {
        for (final block in blocks.whereType<TextBlock>()) {
          final text = block.content.trim();
          if (text.isNotEmpty) {
            parts.add(text);
          }
        }
        continue;
      }
      final text = message.content.trim();
      if (text.isNotEmpty) {
        parts.add(text);
      }
    }
    return parts.join('\n');
  }

}
