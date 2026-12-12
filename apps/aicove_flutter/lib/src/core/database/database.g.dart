// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $ConversationsTable extends Conversations
    with TableInfo<$ConversationsTable, Conversation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConversationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _avatarUrlMeta = const VerificationMeta(
    'avatarUrl',
  );
  @override
  late final GeneratedColumn<String> avatarUrl = GeneratedColumn<String>(
    'avatar_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _characterImageMeta = const VerificationMeta(
    'characterImage',
  );
  @override
  late final GeneratedColumn<String> characterImage = GeneratedColumn<String>(
    'character_image',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _chatBackgroundImageMeta =
      const VerificationMeta('chatBackgroundImage');
  @override
  late final GeneratedColumn<String> chatBackgroundImage =
      GeneratedColumn<String>(
        'chat_background_image',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _chatBackgroundMaskOpacityMeta =
      const VerificationMeta('chatBackgroundMaskOpacity');
  @override
  late final GeneratedColumn<double> chatBackgroundMaskOpacity =
      GeneratedColumn<double>(
        'chat_background_mask_opacity',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _chatBackgroundBlurSigmaMeta =
      const VerificationMeta('chatBackgroundBlurSigma');
  @override
  late final GeneratedColumn<double> chatBackgroundBlurSigma =
      GeneratedColumn<double>(
        'chat_background_blur_sigma',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _chatBackgroundFramingMeta =
      const VerificationMeta('chatBackgroundFraming');
  @override
  late final GeneratedColumn<String> chatBackgroundFraming =
      GeneratedColumn<String>(
        'chat_background_framing',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _blurredBackgroundMeta = const VerificationMeta(
    'blurredBackground',
  );
  @override
  late final GeneratedColumn<String> blurredBackground =
      GeneratedColumn<String>(
        'blurred_background',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _selfAddressMeta = const VerificationMeta(
    'selfAddress',
  );
  @override
  late final GeneratedColumn<String> selfAddress = GeneratedColumn<String>(
    'self_address',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _addressUserMeta = const VerificationMeta(
    'addressUser',
  );
  @override
  late final GeneratedColumn<String> addressUser = GeneratedColumn<String>(
    'address_user',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _voiceFileMeta = const VerificationMeta(
    'voiceFile',
  );
  @override
  late final GeneratedColumn<String> voiceFile = GeneratedColumn<String>(
    'voice_file',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _personaPromptMeta = const VerificationMeta(
    'personaPrompt',
  );
  @override
  late final GeneratedColumn<String> personaPrompt = GeneratedColumn<String>(
    'persona_prompt',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _defaultProviderMeta = const VerificationMeta(
    'defaultProvider',
  );
  @override
  late final GeneratedColumn<String> defaultProvider = GeneratedColumn<String>(
    'default_provider',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sessionProviderMeta = const VerificationMeta(
    'sessionProvider',
  );
  @override
  late final GeneratedColumn<String> sessionProvider = GeneratedColumn<String>(
    'session_provider',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isPinnedMeta = const VerificationMeta(
    'isPinned',
  );
  @override
  late final GeneratedColumn<bool> isPinned = GeneratedColumn<bool>(
    'is_pinned',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_pinned" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isHiddenMeta = const VerificationMeta(
    'isHidden',
  );
  @override
  late final GeneratedColumn<bool> isHidden = GeneratedColumn<bool>(
    'is_hidden',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_hidden" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isFavoriteMeta = const VerificationMeta(
    'isFavorite',
  );
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
    'is_favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isMutedMeta = const VerificationMeta(
    'isMuted',
  );
  @override
  late final GeneratedColumn<bool> isMuted = GeneratedColumn<bool>(
    'is_muted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_muted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _notificationSoundMeta = const VerificationMeta(
    'notificationSound',
  );
  @override
  late final GeneratedColumn<bool> notificationSound = GeneratedColumn<bool>(
    'notification_sound',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("notification_sound" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _enabledPluginsMeta = const VerificationMeta(
    'enabledPlugins',
  );
  @override
  late final GeneratedColumn<String> enabledPlugins = GeneratedColumn<String>(
    'enabled_plugins',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _recipeIdMeta = const VerificationMeta(
    'recipeId',
  );
  @override
  late final GeneratedColumn<String> recipeId = GeneratedColumn<String>(
    'recipe_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _thinkingLevelsMeta = const VerificationMeta(
    'thinkingLevels',
  );
  @override
  late final GeneratedColumn<String> thinkingLevels = GeneratedColumn<String>(
    'thinking_levels',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _chatDisplayStyleMeta = const VerificationMeta(
    'chatDisplayStyle',
  );
  @override
  late final GeneratedColumn<String> chatDisplayStyle = GeneratedColumn<String>(
    'chat_display_style',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imagePreviewScaleMeta = const VerificationMeta(
    'imagePreviewScale',
  );
  @override
  late final GeneratedColumn<double> imagePreviewScale =
      GeneratedColumn<double>(
        'image_preview_scale',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _expandAudioTextMeta = const VerificationMeta(
    'expandAudioText',
  );
  @override
  late final GeneratedColumn<bool> expandAudioText = GeneratedColumn<bool>(
    'expand_audio_text',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("expand_audio_text" IN (0, 1))',
    ),
  );
  static const VerificationMeta _hideUserAvatarMeta = const VerificationMeta(
    'hideUserAvatar',
  );
  @override
  late final GeneratedColumn<bool> hideUserAvatar = GeneratedColumn<bool>(
    'hide_user_avatar',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("hide_user_avatar" IN (0, 1))',
    ),
  );
  static const VerificationMeta _chunkEnabledMeta = const VerificationMeta(
    'chunkEnabled',
  );
  @override
  late final GeneratedColumn<bool> chunkEnabled = GeneratedColumn<bool>(
    'chunk_enabled',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("chunk_enabled" IN (0, 1))',
    ),
  );
  static const VerificationMeta _filterPunctuationMeta = const VerificationMeta(
    'filterPunctuation',
  );
  @override
  late final GeneratedColumn<bool> filterPunctuation = GeneratedColumn<bool>(
    'filter_punctuation',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("filter_punctuation" IN (0, 1))',
    ),
  );
  static const VerificationMeta _chunkPunctuationSetIdMeta =
      const VerificationMeta('chunkPunctuationSetId');
  @override
  late final GeneratedColumn<String> chunkPunctuationSetId =
      GeneratedColumn<String>(
        'chunk_punctuation_set_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _agentModeMeta = const VerificationMeta(
    'agentMode',
  );
  @override
  late final GeneratedColumn<String> agentMode = GeneratedColumn<String>(
    'agent_mode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('direct'),
  );
  static const VerificationMeta _groupSettingsJsonMeta = const VerificationMeta(
    'groupSettingsJson',
  );
  @override
  late final GeneratedColumn<String> groupSettingsJson =
      GeneratedColumn<String>(
        'group_settings_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastMessageMeta = const VerificationMeta(
    'lastMessage',
  );
  @override
  late final GeneratedColumn<String> lastMessage = GeneratedColumn<String>(
    'last_message',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastMessageTimeMeta = const VerificationMeta(
    'lastMessageTime',
  );
  @override
  late final GeneratedColumn<int> lastMessageTime = GeneratedColumn<int>(
    'last_message_time',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _unreadCountMeta = const VerificationMeta(
    'unreadCount',
  );
  @override
  late final GeneratedColumn<int> unreadCount = GeneratedColumn<int>(
    'unread_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _parentConversationIdMeta =
      const VerificationMeta('parentConversationId');
  @override
  late final GeneratedColumn<String> parentConversationId =
      GeneratedColumn<String>(
        'parent_conversation_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _forkFromMessageIdMeta = const VerificationMeta(
    'forkFromMessageId',
  );
  @override
  late final GeneratedColumn<String> forkFromMessageId =
      GeneratedColumn<String>(
        'fork_from_message_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _conflictOfMeta = const VerificationMeta(
    'conflictOf',
  );
  @override
  late final GeneratedColumn<String> conflictOf = GeneratedColumn<String>(
    'conflict_of',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _contextStartMessageIdMeta =
      const VerificationMeta('contextStartMessageId');
  @override
  late final GeneratedColumn<String> contextStartMessageId =
      GeneratedColumn<String>(
        'context_start_message_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _purgeAtMeta = const VerificationMeta(
    'purgeAt',
  );
  @override
  late final GeneratedColumn<int> purgeAt = GeneratedColumn<int>(
    'purge_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    displayName,
    avatarUrl,
    characterImage,
    chatBackgroundImage,
    chatBackgroundMaskOpacity,
    chatBackgroundBlurSigma,
    chatBackgroundFraming,
    blurredBackground,
    selfAddress,
    addressUser,
    voiceFile,
    personaPrompt,
    defaultProvider,
    sessionProvider,
    isPinned,
    isHidden,
    isFavorite,
    isMuted,
    notificationSound,
    enabledPlugins,
    recipeId,
    thinkingLevels,
    chatDisplayStyle,
    imagePreviewScale,
    expandAudioText,
    hideUserAvatar,
    chunkEnabled,
    filterPunctuation,
    chunkPunctuationSetId,
    agentMode,
    kind,
    groupSettingsJson,
    lastMessage,
    lastMessageTime,
    unreadCount,
    parentConversationId,
    forkFromMessageId,
    conflictOf,
    contextStartMessageId,
    deletedAt,
    purgeAt,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'conversations';
  @override
  VerificationContext validateIntegrity(
    Insertable<Conversation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('avatar_url')) {
      context.handle(
        _avatarUrlMeta,
        avatarUrl.isAcceptableOrUnknown(data['avatar_url']!, _avatarUrlMeta),
      );
    }
    if (data.containsKey('character_image')) {
      context.handle(
        _characterImageMeta,
        characterImage.isAcceptableOrUnknown(
          data['character_image']!,
          _characterImageMeta,
        ),
      );
    }
    if (data.containsKey('chat_background_image')) {
      context.handle(
        _chatBackgroundImageMeta,
        chatBackgroundImage.isAcceptableOrUnknown(
          data['chat_background_image']!,
          _chatBackgroundImageMeta,
        ),
      );
    }
    if (data.containsKey('chat_background_mask_opacity')) {
      context.handle(
        _chatBackgroundMaskOpacityMeta,
        chatBackgroundMaskOpacity.isAcceptableOrUnknown(
          data['chat_background_mask_opacity']!,
          _chatBackgroundMaskOpacityMeta,
        ),
      );
    }
    if (data.containsKey('chat_background_blur_sigma')) {
      context.handle(
        _chatBackgroundBlurSigmaMeta,
        chatBackgroundBlurSigma.isAcceptableOrUnknown(
          data['chat_background_blur_sigma']!,
          _chatBackgroundBlurSigmaMeta,
        ),
      );
    }
    if (data.containsKey('chat_background_framing')) {
      context.handle(
        _chatBackgroundFramingMeta,
        chatBackgroundFraming.isAcceptableOrUnknown(
          data['chat_background_framing']!,
          _chatBackgroundFramingMeta,
        ),
      );
    }
    if (data.containsKey('blurred_background')) {
      context.handle(
        _blurredBackgroundMeta,
        blurredBackground.isAcceptableOrUnknown(
          data['blurred_background']!,
          _blurredBackgroundMeta,
        ),
      );
    }
    if (data.containsKey('self_address')) {
      context.handle(
        _selfAddressMeta,
        selfAddress.isAcceptableOrUnknown(
          data['self_address']!,
          _selfAddressMeta,
        ),
      );
    }
    if (data.containsKey('address_user')) {
      context.handle(
        _addressUserMeta,
        addressUser.isAcceptableOrUnknown(
          data['address_user']!,
          _addressUserMeta,
        ),
      );
    }
    if (data.containsKey('voice_file')) {
      context.handle(
        _voiceFileMeta,
        voiceFile.isAcceptableOrUnknown(data['voice_file']!, _voiceFileMeta),
      );
    }
    if (data.containsKey('persona_prompt')) {
      context.handle(
        _personaPromptMeta,
        personaPrompt.isAcceptableOrUnknown(
          data['persona_prompt']!,
          _personaPromptMeta,
        ),
      );
    }
    if (data.containsKey('default_provider')) {
      context.handle(
        _defaultProviderMeta,
        defaultProvider.isAcceptableOrUnknown(
          data['default_provider']!,
          _defaultProviderMeta,
        ),
      );
    }
    if (data.containsKey('session_provider')) {
      context.handle(
        _sessionProviderMeta,
        sessionProvider.isAcceptableOrUnknown(
          data['session_provider']!,
          _sessionProviderMeta,
        ),
      );
    }
    if (data.containsKey('is_pinned')) {
      context.handle(
        _isPinnedMeta,
        isPinned.isAcceptableOrUnknown(data['is_pinned']!, _isPinnedMeta),
      );
    }
    if (data.containsKey('is_hidden')) {
      context.handle(
        _isHiddenMeta,
        isHidden.isAcceptableOrUnknown(data['is_hidden']!, _isHiddenMeta),
      );
    }
    if (data.containsKey('is_favorite')) {
      context.handle(
        _isFavoriteMeta,
        isFavorite.isAcceptableOrUnknown(data['is_favorite']!, _isFavoriteMeta),
      );
    }
    if (data.containsKey('is_muted')) {
      context.handle(
        _isMutedMeta,
        isMuted.isAcceptableOrUnknown(data['is_muted']!, _isMutedMeta),
      );
    }
    if (data.containsKey('notification_sound')) {
      context.handle(
        _notificationSoundMeta,
        notificationSound.isAcceptableOrUnknown(
          data['notification_sound']!,
          _notificationSoundMeta,
        ),
      );
    }
    if (data.containsKey('enabled_plugins')) {
      context.handle(
        _enabledPluginsMeta,
        enabledPlugins.isAcceptableOrUnknown(
          data['enabled_plugins']!,
          _enabledPluginsMeta,
        ),
      );
    }
    if (data.containsKey('recipe_id')) {
      context.handle(
        _recipeIdMeta,
        recipeId.isAcceptableOrUnknown(data['recipe_id']!, _recipeIdMeta),
      );
    }
    if (data.containsKey('thinking_levels')) {
      context.handle(
        _thinkingLevelsMeta,
        thinkingLevels.isAcceptableOrUnknown(
          data['thinking_levels']!,
          _thinkingLevelsMeta,
        ),
      );
    }
    if (data.containsKey('chat_display_style')) {
      context.handle(
        _chatDisplayStyleMeta,
        chatDisplayStyle.isAcceptableOrUnknown(
          data['chat_display_style']!,
          _chatDisplayStyleMeta,
        ),
      );
    }
    if (data.containsKey('image_preview_scale')) {
      context.handle(
        _imagePreviewScaleMeta,
        imagePreviewScale.isAcceptableOrUnknown(
          data['image_preview_scale']!,
          _imagePreviewScaleMeta,
        ),
      );
    }
    if (data.containsKey('expand_audio_text')) {
      context.handle(
        _expandAudioTextMeta,
        expandAudioText.isAcceptableOrUnknown(
          data['expand_audio_text']!,
          _expandAudioTextMeta,
        ),
      );
    }
    if (data.containsKey('hide_user_avatar')) {
      context.handle(
        _hideUserAvatarMeta,
        hideUserAvatar.isAcceptableOrUnknown(
          data['hide_user_avatar']!,
          _hideUserAvatarMeta,
        ),
      );
    }
    if (data.containsKey('chunk_enabled')) {
      context.handle(
        _chunkEnabledMeta,
        chunkEnabled.isAcceptableOrUnknown(
          data['chunk_enabled']!,
          _chunkEnabledMeta,
        ),
      );
    }
    if (data.containsKey('filter_punctuation')) {
      context.handle(
        _filterPunctuationMeta,
        filterPunctuation.isAcceptableOrUnknown(
          data['filter_punctuation']!,
          _filterPunctuationMeta,
        ),
      );
    }
    if (data.containsKey('chunk_punctuation_set_id')) {
      context.handle(
        _chunkPunctuationSetIdMeta,
        chunkPunctuationSetId.isAcceptableOrUnknown(
          data['chunk_punctuation_set_id']!,
          _chunkPunctuationSetIdMeta,
        ),
      );
    }
    if (data.containsKey('agent_mode')) {
      context.handle(
        _agentModeMeta,
        agentMode.isAcceptableOrUnknown(data['agent_mode']!, _agentModeMeta),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('group_settings_json')) {
      context.handle(
        _groupSettingsJsonMeta,
        groupSettingsJson.isAcceptableOrUnknown(
          data['group_settings_json']!,
          _groupSettingsJsonMeta,
        ),
      );
    }
    if (data.containsKey('last_message')) {
      context.handle(
        _lastMessageMeta,
        lastMessage.isAcceptableOrUnknown(
          data['last_message']!,
          _lastMessageMeta,
        ),
      );
    }
    if (data.containsKey('last_message_time')) {
      context.handle(
        _lastMessageTimeMeta,
        lastMessageTime.isAcceptableOrUnknown(
          data['last_message_time']!,
          _lastMessageTimeMeta,
        ),
      );
    }
    if (data.containsKey('unread_count')) {
      context.handle(
        _unreadCountMeta,
        unreadCount.isAcceptableOrUnknown(
          data['unread_count']!,
          _unreadCountMeta,
        ),
      );
    }
    if (data.containsKey('parent_conversation_id')) {
      context.handle(
        _parentConversationIdMeta,
        parentConversationId.isAcceptableOrUnknown(
          data['parent_conversation_id']!,
          _parentConversationIdMeta,
        ),
      );
    }
    if (data.containsKey('fork_from_message_id')) {
      context.handle(
        _forkFromMessageIdMeta,
        forkFromMessageId.isAcceptableOrUnknown(
          data['fork_from_message_id']!,
          _forkFromMessageIdMeta,
        ),
      );
    }
    if (data.containsKey('conflict_of')) {
      context.handle(
        _conflictOfMeta,
        conflictOf.isAcceptableOrUnknown(data['conflict_of']!, _conflictOfMeta),
      );
    }
    if (data.containsKey('context_start_message_id')) {
      context.handle(
        _contextStartMessageIdMeta,
        contextStartMessageId.isAcceptableOrUnknown(
          data['context_start_message_id']!,
          _contextStartMessageIdMeta,
        ),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('purge_at')) {
      context.handle(
        _purgeAtMeta,
        purgeAt.isAcceptableOrUnknown(data['purge_at']!, _purgeAtMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Conversation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Conversation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      avatarUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_url'],
      ),
      characterImage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}character_image'],
      ),
      chatBackgroundImage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chat_background_image'],
      ),
      chatBackgroundMaskOpacity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}chat_background_mask_opacity'],
      ),
      chatBackgroundBlurSigma: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}chat_background_blur_sigma'],
      ),
      chatBackgroundFraming: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chat_background_framing'],
      ),
      blurredBackground: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}blurred_background'],
      ),
      selfAddress: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}self_address'],
      ),
      addressUser: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}address_user'],
      ),
      voiceFile: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}voice_file'],
      ),
      personaPrompt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}persona_prompt'],
      )!,
      defaultProvider: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_provider'],
      ),
      sessionProvider: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_provider'],
      ),
      isPinned: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_pinned'],
      )!,
      isHidden: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_hidden'],
      )!,
      isFavorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_favorite'],
      )!,
      isMuted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_muted'],
      )!,
      notificationSound: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}notification_sound'],
      )!,
      enabledPlugins: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}enabled_plugins'],
      ),
      recipeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recipe_id'],
      ),
      thinkingLevels: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thinking_levels'],
      ),
      chatDisplayStyle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chat_display_style'],
      ),
      imagePreviewScale: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}image_preview_scale'],
      ),
      expandAudioText: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}expand_audio_text'],
      ),
      hideUserAvatar: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}hide_user_avatar'],
      ),
      chunkEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}chunk_enabled'],
      ),
      filterPunctuation: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}filter_punctuation'],
      ),
      chunkPunctuationSetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chunk_punctuation_set_id'],
      ),
      agentMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}agent_mode'],
      ),
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      groupSettingsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_settings_json'],
      ),
      lastMessage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_message'],
      ),
      lastMessageTime: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_message_time'],
      ),
      unreadCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unread_count'],
      )!,
      parentConversationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_conversation_id'],
      ),
      forkFromMessageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fork_from_message_id'],
      ),
      conflictOf: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conflict_of'],
      ),
      contextStartMessageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}context_start_message_id'],
      ),
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      purgeAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}purge_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ConversationsTable createAlias(String alias) {
    return $ConversationsTable(attachedDatabase, alias);
  }
}

class Conversation extends DataClass implements Insertable<Conversation> {
  final String id;
  final String title;
  final String displayName;
  final String? avatarUrl;
  final String? characterImage;
  final String? chatBackgroundImage;
  final double? chatBackgroundMaskOpacity;
  final double? chatBackgroundBlurSigma;
  final String? chatBackgroundFraming;
  final String? blurredBackground;
  final String? selfAddress;
  final String? addressUser;
  final String? voiceFile;
  final String personaPrompt;
  final String? defaultProvider;
  final String? sessionProvider;
  final bool isPinned;
  final bool isHidden;
  final bool isFavorite;
  final bool isMuted;
  final bool notificationSound;
  final String? enabledPlugins;
  final String? recipeId;
  final String? thinkingLevels;
  final String? chatDisplayStyle;
  final double? imagePreviewScale;
  final bool? expandAudioText;
  final bool? hideUserAvatar;
  final bool? chunkEnabled;
  final bool? filterPunctuation;
  final String? chunkPunctuationSetId;
  final String? agentMode;
  final String kind;
  final String? groupSettingsJson;
  final String? lastMessage;
  final int? lastMessageTime;
  final int unreadCount;
  final String? parentConversationId;
  final String? forkFromMessageId;
  final String? conflictOf;
  final String? contextStartMessageId;
  final int? deletedAt;
  final int? purgeAt;
  final int createdAt;
  final int updatedAt;
  const Conversation({
    required this.id,
    required this.title,
    required this.displayName,
    this.avatarUrl,
    this.characterImage,
    this.chatBackgroundImage,
    this.chatBackgroundMaskOpacity,
    this.chatBackgroundBlurSigma,
    this.chatBackgroundFraming,
    this.blurredBackground,
    this.selfAddress,
    this.addressUser,
    this.voiceFile,
    required this.personaPrompt,
    this.defaultProvider,
    this.sessionProvider,
    required this.isPinned,
    required this.isHidden,
    required this.isFavorite,
    required this.isMuted,
    required this.notificationSound,
    this.enabledPlugins,
    this.recipeId,
    this.thinkingLevels,
    this.chatDisplayStyle,
    this.imagePreviewScale,
    this.expandAudioText,
    this.hideUserAvatar,
    this.chunkEnabled,
    this.filterPunctuation,
    this.chunkPunctuationSetId,
    this.agentMode,
    required this.kind,
    this.groupSettingsJson,
    this.lastMessage,
    this.lastMessageTime,
    required this.unreadCount,
    this.parentConversationId,
    this.forkFromMessageId,
    this.conflictOf,
    this.contextStartMessageId,
    this.deletedAt,
    this.purgeAt,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['display_name'] = Variable<String>(displayName);
    if (!nullToAbsent || avatarUrl != null) {
      map['avatar_url'] = Variable<String>(avatarUrl);
    }
    if (!nullToAbsent || characterImage != null) {
      map['character_image'] = Variable<String>(characterImage);
    }
    if (!nullToAbsent || chatBackgroundImage != null) {
      map['chat_background_image'] = Variable<String>(chatBackgroundImage);
    }
    if (!nullToAbsent || chatBackgroundMaskOpacity != null) {
      map['chat_background_mask_opacity'] = Variable<double>(
        chatBackgroundMaskOpacity,
      );
    }
    if (!nullToAbsent || chatBackgroundBlurSigma != null) {
      map['chat_background_blur_sigma'] = Variable<double>(
        chatBackgroundBlurSigma,
      );
    }
    if (!nullToAbsent || chatBackgroundFraming != null) {
      map['chat_background_framing'] = Variable<String>(chatBackgroundFraming);
    }
    if (!nullToAbsent || blurredBackground != null) {
      map['blurred_background'] = Variable<String>(blurredBackground);
    }
    if (!nullToAbsent || selfAddress != null) {
      map['self_address'] = Variable<String>(selfAddress);
    }
    if (!nullToAbsent || addressUser != null) {
      map['address_user'] = Variable<String>(addressUser);
    }
    if (!nullToAbsent || voiceFile != null) {
      map['voice_file'] = Variable<String>(voiceFile);
    }
    map['persona_prompt'] = Variable<String>(personaPrompt);
    if (!nullToAbsent || defaultProvider != null) {
      map['default_provider'] = Variable<String>(defaultProvider);
    }
    if (!nullToAbsent || sessionProvider != null) {
      map['session_provider'] = Variable<String>(sessionProvider);
    }
    map['is_pinned'] = Variable<bool>(isPinned);
    map['is_hidden'] = Variable<bool>(isHidden);
    map['is_favorite'] = Variable<bool>(isFavorite);
    map['is_muted'] = Variable<bool>(isMuted);
    map['notification_sound'] = Variable<bool>(notificationSound);
    if (!nullToAbsent || enabledPlugins != null) {
      map['enabled_plugins'] = Variable<String>(enabledPlugins);
    }
    if (!nullToAbsent || recipeId != null) {
      map['recipe_id'] = Variable<String>(recipeId);
    }
    if (!nullToAbsent || thinkingLevels != null) {
      map['thinking_levels'] = Variable<String>(thinkingLevels);
    }
    if (!nullToAbsent || chatDisplayStyle != null) {
      map['chat_display_style'] = Variable<String>(chatDisplayStyle);
    }
    if (!nullToAbsent || imagePreviewScale != null) {
      map['image_preview_scale'] = Variable<double>(imagePreviewScale);
    }
    if (!nullToAbsent || expandAudioText != null) {
      map['expand_audio_text'] = Variable<bool>(expandAudioText);
    }
    if (!nullToAbsent || hideUserAvatar != null) {
      map['hide_user_avatar'] = Variable<bool>(hideUserAvatar);
    }
    if (!nullToAbsent || chunkEnabled != null) {
      map['chunk_enabled'] = Variable<bool>(chunkEnabled);
    }
    if (!nullToAbsent || filterPunctuation != null) {
      map['filter_punctuation'] = Variable<bool>(filterPunctuation);
    }
    if (!nullToAbsent || chunkPunctuationSetId != null) {
      map['chunk_punctuation_set_id'] = Variable<String>(chunkPunctuationSetId);
    }
    if (!nullToAbsent || agentMode != null) {
      map['agent_mode'] = Variable<String>(agentMode);
    }
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || groupSettingsJson != null) {
      map['group_settings_json'] = Variable<String>(groupSettingsJson);
    }
    if (!nullToAbsent || lastMessage != null) {
      map['last_message'] = Variable<String>(lastMessage);
    }
    if (!nullToAbsent || lastMessageTime != null) {
      map['last_message_time'] = Variable<int>(lastMessageTime);
    }
    map['unread_count'] = Variable<int>(unreadCount);
    if (!nullToAbsent || parentConversationId != null) {
      map['parent_conversation_id'] = Variable<String>(parentConversationId);
    }
    if (!nullToAbsent || forkFromMessageId != null) {
      map['fork_from_message_id'] = Variable<String>(forkFromMessageId);
    }
    if (!nullToAbsent || conflictOf != null) {
      map['conflict_of'] = Variable<String>(conflictOf);
    }
    if (!nullToAbsent || contextStartMessageId != null) {
      map['context_start_message_id'] = Variable<String>(contextStartMessageId);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    if (!nullToAbsent || purgeAt != null) {
      map['purge_at'] = Variable<int>(purgeAt);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  ConversationsCompanion toCompanion(bool nullToAbsent) {
    return ConversationsCompanion(
      id: Value(id),
      title: Value(title),
      displayName: Value(displayName),
      avatarUrl: avatarUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(avatarUrl),
      characterImage: characterImage == null && nullToAbsent
          ? const Value.absent()
          : Value(characterImage),
      chatBackgroundImage: chatBackgroundImage == null && nullToAbsent
          ? const Value.absent()
          : Value(chatBackgroundImage),
      chatBackgroundMaskOpacity:
          chatBackgroundMaskOpacity == null && nullToAbsent
          ? const Value.absent()
          : Value(chatBackgroundMaskOpacity),
      chatBackgroundBlurSigma: chatBackgroundBlurSigma == null && nullToAbsent
          ? const Value.absent()
          : Value(chatBackgroundBlurSigma),
      chatBackgroundFraming: chatBackgroundFraming == null && nullToAbsent
          ? const Value.absent()
          : Value(chatBackgroundFraming),
      blurredBackground: blurredBackground == null && nullToAbsent
          ? const Value.absent()
          : Value(blurredBackground),
      selfAddress: selfAddress == null && nullToAbsent
          ? const Value.absent()
          : Value(selfAddress),
      addressUser: addressUser == null && nullToAbsent
          ? const Value.absent()
          : Value(addressUser),
      voiceFile: voiceFile == null && nullToAbsent
          ? const Value.absent()
          : Value(voiceFile),
      personaPrompt: Value(personaPrompt),
      defaultProvider: defaultProvider == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultProvider),
      sessionProvider: sessionProvider == null && nullToAbsent
          ? const Value.absent()
          : Value(sessionProvider),
      isPinned: Value(isPinned),
      isHidden: Value(isHidden),
      isFavorite: Value(isFavorite),
      isMuted: Value(isMuted),
      notificationSound: Value(notificationSound),
      enabledPlugins: enabledPlugins == null && nullToAbsent
          ? const Value.absent()
          : Value(enabledPlugins),
      recipeId: recipeId == null && nullToAbsent
          ? const Value.absent()
          : Value(recipeId),
      thinkingLevels: thinkingLevels == null && nullToAbsent
          ? const Value.absent()
          : Value(thinkingLevels),
      chatDisplayStyle: chatDisplayStyle == null && nullToAbsent
          ? const Value.absent()
          : Value(chatDisplayStyle),
      imagePreviewScale: imagePreviewScale == null && nullToAbsent
          ? const Value.absent()
          : Value(imagePreviewScale),
      expandAudioText: expandAudioText == null && nullToAbsent
          ? const Value.absent()
          : Value(expandAudioText),
      hideUserAvatar: hideUserAvatar == null && nullToAbsent
          ? const Value.absent()
          : Value(hideUserAvatar),
      chunkEnabled: chunkEnabled == null && nullToAbsent
          ? const Value.absent()
          : Value(chunkEnabled),
      filterPunctuation: filterPunctuation == null && nullToAbsent
          ? const Value.absent()
          : Value(filterPunctuation),
      chunkPunctuationSetId: chunkPunctuationSetId == null && nullToAbsent
          ? const Value.absent()
          : Value(chunkPunctuationSetId),
      agentMode: agentMode == null && nullToAbsent
          ? const Value.absent()
          : Value(agentMode),
      kind: Value(kind),
      groupSettingsJson: groupSettingsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(groupSettingsJson),
      lastMessage: lastMessage == null && nullToAbsent
          ? const Value.absent()
          : Value(lastMessage),
      lastMessageTime: lastMessageTime == null && nullToAbsent
          ? const Value.absent()
          : Value(lastMessageTime),
      unreadCount: Value(unreadCount),
      parentConversationId: parentConversationId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentConversationId),
      forkFromMessageId: forkFromMessageId == null && nullToAbsent
          ? const Value.absent()
          : Value(forkFromMessageId),
      conflictOf: conflictOf == null && nullToAbsent
          ? const Value.absent()
          : Value(conflictOf),
      contextStartMessageId: contextStartMessageId == null && nullToAbsent
          ? const Value.absent()
          : Value(contextStartMessageId),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      purgeAt: purgeAt == null && nullToAbsent
          ? const Value.absent()
          : Value(purgeAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Conversation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Conversation(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      displayName: serializer.fromJson<String>(json['displayName']),
      avatarUrl: serializer.fromJson<String?>(json['avatarUrl']),
      characterImage: serializer.fromJson<String?>(json['characterImage']),
      chatBackgroundImage: serializer.fromJson<String?>(
        json['chatBackgroundImage'],
      ),
      chatBackgroundMaskOpacity: serializer.fromJson<double?>(
        json['chatBackgroundMaskOpacity'],
      ),
      chatBackgroundBlurSigma: serializer.fromJson<double?>(
        json['chatBackgroundBlurSigma'],
      ),
      chatBackgroundFraming: serializer.fromJson<String?>(
        json['chatBackgroundFraming'],
      ),
      blurredBackground: serializer.fromJson<String?>(
        json['blurredBackground'],
      ),
      selfAddress: serializer.fromJson<String?>(json['selfAddress']),
      addressUser: serializer.fromJson<String?>(json['addressUser']),
      voiceFile: serializer.fromJson<String?>(json['voiceFile']),
      personaPrompt: serializer.fromJson<String>(json['personaPrompt']),
      defaultProvider: serializer.fromJson<String?>(json['defaultProvider']),
      sessionProvider: serializer.fromJson<String?>(json['sessionProvider']),
      isPinned: serializer.fromJson<bool>(json['isPinned']),
      isHidden: serializer.fromJson<bool>(json['isHidden']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
      isMuted: serializer.fromJson<bool>(json['isMuted']),
      notificationSound: serializer.fromJson<bool>(json['notificationSound']),
      enabledPlugins: serializer.fromJson<String?>(json['enabledPlugins']),
      recipeId: serializer.fromJson<String?>(json['recipeId']),
      thinkingLevels: serializer.fromJson<String?>(json['thinkingLevels']),
      chatDisplayStyle: serializer.fromJson<String?>(json['chatDisplayStyle']),
      imagePreviewScale: serializer.fromJson<double?>(
        json['imagePreviewScale'],
      ),
      expandAudioText: serializer.fromJson<bool?>(json['expandAudioText']),
      hideUserAvatar: serializer.fromJson<bool?>(json['hideUserAvatar']),
      chunkEnabled: serializer.fromJson<bool?>(json['chunkEnabled']),
      filterPunctuation: serializer.fromJson<bool?>(json['filterPunctuation']),
      chunkPunctuationSetId: serializer.fromJson<String?>(
        json['chunkPunctuationSetId'],
      ),
      agentMode: serializer.fromJson<String?>(json['agentMode']),
      kind: serializer.fromJson<String>(json['kind']),
      groupSettingsJson: serializer.fromJson<String?>(
        json['groupSettingsJson'],
      ),
      lastMessage: serializer.fromJson<String?>(json['lastMessage']),
      lastMessageTime: serializer.fromJson<int?>(json['lastMessageTime']),
      unreadCount: serializer.fromJson<int>(json['unreadCount']),
      parentConversationId: serializer.fromJson<String?>(
        json['parentConversationId'],
      ),
      forkFromMessageId: serializer.fromJson<String?>(
        json['forkFromMessageId'],
      ),
      conflictOf: serializer.fromJson<String?>(json['conflictOf']),
      contextStartMessageId: serializer.fromJson<String?>(
        json['contextStartMessageId'],
      ),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      purgeAt: serializer.fromJson<int?>(json['purgeAt']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'displayName': serializer.toJson<String>(displayName),
      'avatarUrl': serializer.toJson<String?>(avatarUrl),
      'characterImage': serializer.toJson<String?>(characterImage),
      'chatBackgroundImage': serializer.toJson<String?>(chatBackgroundImage),
      'chatBackgroundMaskOpacity': serializer.toJson<double?>(
        chatBackgroundMaskOpacity,
      ),
      'chatBackgroundBlurSigma': serializer.toJson<double?>(
        chatBackgroundBlurSigma,
      ),
      'chatBackgroundFraming': serializer.toJson<String?>(
        chatBackgroundFraming,
      ),
      'blurredBackground': serializer.toJson<String?>(blurredBackground),
      'selfAddress': serializer.toJson<String?>(selfAddress),
      'addressUser': serializer.toJson<String?>(addressUser),
      'voiceFile': serializer.toJson<String?>(voiceFile),
      'personaPrompt': serializer.toJson<String>(personaPrompt),
      'defaultProvider': serializer.toJson<String?>(defaultProvider),
      'sessionProvider': serializer.toJson<String?>(sessionProvider),
      'isPinned': serializer.toJson<bool>(isPinned),
      'isHidden': serializer.toJson<bool>(isHidden),
      'isFavorite': serializer.toJson<bool>(isFavorite),
      'isMuted': serializer.toJson<bool>(isMuted),
      'notificationSound': serializer.toJson<bool>(notificationSound),
      'enabledPlugins': serializer.toJson<String?>(enabledPlugins),
      'recipeId': serializer.toJson<String?>(recipeId),
      'thinkingLevels': serializer.toJson<String?>(thinkingLevels),
      'chatDisplayStyle': serializer.toJson<String?>(chatDisplayStyle),
      'imagePreviewScale': serializer.toJson<double?>(imagePreviewScale),
      'expandAudioText': serializer.toJson<bool?>(expandAudioText),
      'hideUserAvatar': serializer.toJson<bool?>(hideUserAvatar),
      'chunkEnabled': serializer.toJson<bool?>(chunkEnabled),
      'filterPunctuation': serializer.toJson<bool?>(filterPunctuation),
      'chunkPunctuationSetId': serializer.toJson<String?>(
        chunkPunctuationSetId,
      ),
      'agentMode': serializer.toJson<String?>(agentMode),
      'kind': serializer.toJson<String>(kind),
      'groupSettingsJson': serializer.toJson<String?>(groupSettingsJson),
      'lastMessage': serializer.toJson<String?>(lastMessage),
      'lastMessageTime': serializer.toJson<int?>(lastMessageTime),
      'unreadCount': serializer.toJson<int>(unreadCount),
      'parentConversationId': serializer.toJson<String?>(parentConversationId),
      'forkFromMessageId': serializer.toJson<String?>(forkFromMessageId),
      'conflictOf': serializer.toJson<String?>(conflictOf),
      'contextStartMessageId': serializer.toJson<String?>(
        contextStartMessageId,
      ),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'purgeAt': serializer.toJson<int?>(purgeAt),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  Conversation copyWith({
    String? id,
    String? title,
    String? displayName,
    Value<String?> avatarUrl = const Value.absent(),
    Value<String?> characterImage = const Value.absent(),
    Value<String?> chatBackgroundImage = const Value.absent(),
    Value<double?> chatBackgroundMaskOpacity = const Value.absent(),
    Value<double?> chatBackgroundBlurSigma = const Value.absent(),
    Value<String?> chatBackgroundFraming = const Value.absent(),
    Value<String?> blurredBackground = const Value.absent(),
    Value<String?> selfAddress = const Value.absent(),
    Value<String?> addressUser = const Value.absent(),
    Value<String?> voiceFile = const Value.absent(),
    String? personaPrompt,
    Value<String?> defaultProvider = const Value.absent(),
    Value<String?> sessionProvider = const Value.absent(),
    bool? isPinned,
    bool? isHidden,
    bool? isFavorite,
    bool? isMuted,
    bool? notificationSound,
    Value<String?> enabledPlugins = const Value.absent(),
    Value<String?> recipeId = const Value.absent(),
    Value<String?> thinkingLevels = const Value.absent(),
    Value<String?> chatDisplayStyle = const Value.absent(),
    Value<double?> imagePreviewScale = const Value.absent(),
    Value<bool?> expandAudioText = const Value.absent(),
    Value<bool?> hideUserAvatar = const Value.absent(),
    Value<bool?> chunkEnabled = const Value.absent(),
    Value<bool?> filterPunctuation = const Value.absent(),
    Value<String?> chunkPunctuationSetId = const Value.absent(),
    Value<String?> agentMode = const Value.absent(),
    String? kind,
    Value<String?> groupSettingsJson = const Value.absent(),
    Value<String?> lastMessage = const Value.absent(),
    Value<int?> lastMessageTime = const Value.absent(),
    int? unreadCount,
    Value<String?> parentConversationId = const Value.absent(),
    Value<String?> forkFromMessageId = const Value.absent(),
    Value<String?> conflictOf = const Value.absent(),
    Value<String?> contextStartMessageId = const Value.absent(),
    Value<int?> deletedAt = const Value.absent(),
    Value<int?> purgeAt = const Value.absent(),
    int? createdAt,
    int? updatedAt,
  }) => Conversation(
    id: id ?? this.id,
    title: title ?? this.title,
    displayName: displayName ?? this.displayName,
    avatarUrl: avatarUrl.present ? avatarUrl.value : this.avatarUrl,
    characterImage: characterImage.present
        ? characterImage.value
        : this.characterImage,
    chatBackgroundImage: chatBackgroundImage.present
        ? chatBackgroundImage.value
        : this.chatBackgroundImage,
    chatBackgroundMaskOpacity: chatBackgroundMaskOpacity.present
        ? chatBackgroundMaskOpacity.value
        : this.chatBackgroundMaskOpacity,
    chatBackgroundBlurSigma: chatBackgroundBlurSigma.present
        ? chatBackgroundBlurSigma.value
        : this.chatBackgroundBlurSigma,
    chatBackgroundFraming: chatBackgroundFraming.present
        ? chatBackgroundFraming.value
        : this.chatBackgroundFraming,
    blurredBackground: blurredBackground.present
        ? blurredBackground.value
        : this.blurredBackground,
    selfAddress: selfAddress.present ? selfAddress.value : this.selfAddress,
    addressUser: addressUser.present ? addressUser.value : this.addressUser,
    voiceFile: voiceFile.present ? voiceFile.value : this.voiceFile,
    personaPrompt: personaPrompt ?? this.personaPrompt,
    defaultProvider: defaultProvider.present
        ? defaultProvider.value
        : this.defaultProvider,
    sessionProvider: sessionProvider.present
        ? sessionProvider.value
        : this.sessionProvider,
    isPinned: isPinned ?? this.isPinned,
    isHidden: isHidden ?? this.isHidden,
    isFavorite: isFavorite ?? this.isFavorite,
    isMuted: isMuted ?? this.isMuted,
    notificationSound: notificationSound ?? this.notificationSound,
    enabledPlugins: enabledPlugins.present
        ? enabledPlugins.value
        : this.enabledPlugins,
    recipeId: recipeId.present ? recipeId.value : this.recipeId,
    thinkingLevels: thinkingLevels.present
        ? thinkingLevels.value
        : this.thinkingLevels,
    chatDisplayStyle: chatDisplayStyle.present
        ? chatDisplayStyle.value
        : this.chatDisplayStyle,
    imagePreviewScale: imagePreviewScale.present
        ? imagePreviewScale.value
        : this.imagePreviewScale,
    expandAudioText: expandAudioText.present
        ? expandAudioText.value
        : this.expandAudioText,
    hideUserAvatar: hideUserAvatar.present
        ? hideUserAvatar.value
        : this.hideUserAvatar,
    chunkEnabled: chunkEnabled.present ? chunkEnabled.value : this.chunkEnabled,
    filterPunctuation: filterPunctuation.present
        ? filterPunctuation.value
        : this.filterPunctuation,
    chunkPunctuationSetId: chunkPunctuationSetId.present
        ? chunkPunctuationSetId.value
        : this.chunkPunctuationSetId,
    agentMode: agentMode.present ? agentMode.value : this.agentMode,
    kind: kind ?? this.kind,
    groupSettingsJson: groupSettingsJson.present
        ? groupSettingsJson.value
        : this.groupSettingsJson,
    lastMessage: lastMessage.present ? lastMessage.value : this.lastMessage,
    lastMessageTime: lastMessageTime.present
        ? lastMessageTime.value
        : this.lastMessageTime,
    unreadCount: unreadCount ?? this.unreadCount,
    parentConversationId: parentConversationId.present
        ? parentConversationId.value
        : this.parentConversationId,
    forkFromMessageId: forkFromMessageId.present
        ? forkFromMessageId.value
        : this.forkFromMessageId,
    conflictOf: conflictOf.present ? conflictOf.value : this.conflictOf,
    contextStartMessageId: contextStartMessageId.present
        ? contextStartMessageId.value
        : this.contextStartMessageId,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    purgeAt: purgeAt.present ? purgeAt.value : this.purgeAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Conversation copyWithCompanion(ConversationsCompanion data) {
    return Conversation(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      avatarUrl: data.avatarUrl.present ? data.avatarUrl.value : this.avatarUrl,
      characterImage: data.characterImage.present
          ? data.characterImage.value
          : this.characterImage,
      chatBackgroundImage: data.chatBackgroundImage.present
          ? data.chatBackgroundImage.value
          : this.chatBackgroundImage,
      chatBackgroundMaskOpacity: data.chatBackgroundMaskOpacity.present
          ? data.chatBackgroundMaskOpacity.value
          : this.chatBackgroundMaskOpacity,
      chatBackgroundBlurSigma: data.chatBackgroundBlurSigma.present
          ? data.chatBackgroundBlurSigma.value
          : this.chatBackgroundBlurSigma,
      chatBackgroundFraming: data.chatBackgroundFraming.present
          ? data.chatBackgroundFraming.value
          : this.chatBackgroundFraming,
      blurredBackground: data.blurredBackground.present
          ? data.blurredBackground.value
          : this.blurredBackground,
      selfAddress: data.selfAddress.present
          ? data.selfAddress.value
          : this.selfAddress,
      addressUser: data.addressUser.present
          ? data.addressUser.value
          : this.addressUser,
      voiceFile: data.voiceFile.present ? data.voiceFile.value : this.voiceFile,
      personaPrompt: data.personaPrompt.present
          ? data.personaPrompt.value
          : this.personaPrompt,
      defaultProvider: data.defaultProvider.present
          ? data.defaultProvider.value
          : this.defaultProvider,
      sessionProvider: data.sessionProvider.present
          ? data.sessionProvider.value
          : this.sessionProvider,
      isPinned: data.isPinned.present ? data.isPinned.value : this.isPinned,
      isHidden: data.isHidden.present ? data.isHidden.value : this.isHidden,
      isFavorite: data.isFavorite.present
          ? data.isFavorite.value
          : this.isFavorite,
      isMuted: data.isMuted.present ? data.isMuted.value : this.isMuted,
      notificationSound: data.notificationSound.present
          ? data.notificationSound.value
          : this.notificationSound,
      enabledPlugins: data.enabledPlugins.present
          ? data.enabledPlugins.value
          : this.enabledPlugins,
      recipeId: data.recipeId.present ? data.recipeId.value : this.recipeId,
      thinkingLevels: data.thinkingLevels.present
          ? data.thinkingLevels.value
          : this.thinkingLevels,
      chatDisplayStyle: data.chatDisplayStyle.present
          ? data.chatDisplayStyle.value
          : this.chatDisplayStyle,
      imagePreviewScale: data.imagePreviewScale.present
          ? data.imagePreviewScale.value
          : this.imagePreviewScale,
      expandAudioText: data.expandAudioText.present
          ? data.expandAudioText.value
          : this.expandAudioText,
      hideUserAvatar: data.hideUserAvatar.present
          ? data.hideUserAvatar.value
          : this.hideUserAvatar,
      chunkEnabled: data.chunkEnabled.present
          ? data.chunkEnabled.value
          : this.chunkEnabled,
      filterPunctuation: data.filterPunctuation.present
          ? data.filterPunctuation.value
          : this.filterPunctuation,
      chunkPunctuationSetId: data.chunkPunctuationSetId.present
          ? data.chunkPunctuationSetId.value
          : this.chunkPunctuationSetId,
      agentMode: data.agentMode.present ? data.agentMode.value : this.agentMode,
      kind: data.kind.present ? data.kind.value : this.kind,
      groupSettingsJson: data.groupSettingsJson.present
          ? data.groupSettingsJson.value
          : this.groupSettingsJson,
      lastMessage: data.lastMessage.present
          ? data.lastMessage.value
          : this.lastMessage,
      lastMessageTime: data.lastMessageTime.present
          ? data.lastMessageTime.value
          : this.lastMessageTime,
      unreadCount: data.unreadCount.present
          ? data.unreadCount.value
          : this.unreadCount,
      parentConversationId: data.parentConversationId.present
          ? data.parentConversationId.value
          : this.parentConversationId,
      forkFromMessageId: data.forkFromMessageId.present
          ? data.forkFromMessageId.value
          : this.forkFromMessageId,
      conflictOf: data.conflictOf.present
          ? data.conflictOf.value
          : this.conflictOf,
      contextStartMessageId: data.contextStartMessageId.present
          ? data.contextStartMessageId.value
          : this.contextStartMessageId,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      purgeAt: data.purgeAt.present ? data.purgeAt.value : this.purgeAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Conversation(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('displayName: $displayName, ')
          ..write('avatarUrl: $avatarUrl, ')
          ..write('characterImage: $characterImage, ')
          ..write('chatBackgroundImage: $chatBackgroundImage, ')
          ..write('chatBackgroundMaskOpacity: $chatBackgroundMaskOpacity, ')
          ..write('chatBackgroundBlurSigma: $chatBackgroundBlurSigma, ')
          ..write('chatBackgroundFraming: $chatBackgroundFraming, ')
          ..write('blurredBackground: $blurredBackground, ')
          ..write('selfAddress: $selfAddress, ')
          ..write('addressUser: $addressUser, ')
          ..write('voiceFile: $voiceFile, ')
          ..write('personaPrompt: $personaPrompt, ')
          ..write('defaultProvider: $defaultProvider, ')
          ..write('sessionProvider: $sessionProvider, ')
          ..write('isPinned: $isPinned, ')
          ..write('isHidden: $isHidden, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('isMuted: $isMuted, ')
          ..write('notificationSound: $notificationSound, ')
          ..write('enabledPlugins: $enabledPlugins, ')
          ..write('recipeId: $recipeId, ')
          ..write('thinkingLevels: $thinkingLevels, ')
          ..write('chatDisplayStyle: $chatDisplayStyle, ')
          ..write('imagePreviewScale: $imagePreviewScale, ')
          ..write('expandAudioText: $expandAudioText, ')
          ..write('hideUserAvatar: $hideUserAvatar, ')
          ..write('chunkEnabled: $chunkEnabled, ')
          ..write('filterPunctuation: $filterPunctuation, ')
          ..write('chunkPunctuationSetId: $chunkPunctuationSetId, ')
          ..write('agentMode: $agentMode, ')
          ..write('kind: $kind, ')
          ..write('groupSettingsJson: $groupSettingsJson, ')
          ..write('lastMessage: $lastMessage, ')
          ..write('lastMessageTime: $lastMessageTime, ')
          ..write('unreadCount: $unreadCount, ')
          ..write('parentConversationId: $parentConversationId, ')
          ..write('forkFromMessageId: $forkFromMessageId, ')
          ..write('conflictOf: $conflictOf, ')
          ..write('contextStartMessageId: $contextStartMessageId, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('purgeAt: $purgeAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    title,
    displayName,
    avatarUrl,
    characterImage,
    chatBackgroundImage,
    chatBackgroundMaskOpacity,
    chatBackgroundBlurSigma,
    chatBackgroundFraming,
    blurredBackground,
    selfAddress,
    addressUser,
    voiceFile,
    personaPrompt,
    defaultProvider,
    sessionProvider,
    isPinned,
    isHidden,
    isFavorite,
    isMuted,
    notificationSound,
    enabledPlugins,
    recipeId,
    thinkingLevels,
    chatDisplayStyle,
    imagePreviewScale,
    expandAudioText,
    hideUserAvatar,
    chunkEnabled,
    filterPunctuation,
    chunkPunctuationSetId,
    agentMode,
    kind,
    groupSettingsJson,
    lastMessage,
    lastMessageTime,
    unreadCount,
    parentConversationId,
    forkFromMessageId,
    conflictOf,
    contextStartMessageId,
    deletedAt,
    purgeAt,
    createdAt,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Conversation &&
          other.id == this.id &&
          other.title == this.title &&
          other.displayName == this.displayName &&
          other.avatarUrl == this.avatarUrl &&
          other.characterImage == this.characterImage &&
          other.chatBackgroundImage == this.chatBackgroundImage &&
          other.chatBackgroundMaskOpacity == this.chatBackgroundMaskOpacity &&
          other.chatBackgroundBlurSigma == this.chatBackgroundBlurSigma &&
          other.chatBackgroundFraming == this.chatBackgroundFraming &&
          other.blurredBackground == this.blurredBackground &&
          other.selfAddress == this.selfAddress &&
          other.addressUser == this.addressUser &&
          other.voiceFile == this.voiceFile &&
          other.personaPrompt == this.personaPrompt &&
          other.defaultProvider == this.defaultProvider &&
          other.sessionProvider == this.sessionProvider &&
          other.isPinned == this.isPinned &&
          other.isHidden == this.isHidden &&
          other.isFavorite == this.isFavorite &&
          other.isMuted == this.isMuted &&
          other.notificationSound == this.notificationSound &&
          other.enabledPlugins == this.enabledPlugins &&
          other.recipeId == this.recipeId &&
          other.thinkingLevels == this.thinkingLevels &&
          other.chatDisplayStyle == this.chatDisplayStyle &&
          other.imagePreviewScale == this.imagePreviewScale &&
          other.expandAudioText == this.expandAudioText &&
          other.hideUserAvatar == this.hideUserAvatar &&
          other.chunkEnabled == this.chunkEnabled &&
          other.filterPunctuation == this.filterPunctuation &&
          other.chunkPunctuationSetId == this.chunkPunctuationSetId &&
          other.agentMode == this.agentMode &&
          other.kind == this.kind &&
          other.groupSettingsJson == this.groupSettingsJson &&
          other.lastMessage == this.lastMessage &&
          other.lastMessageTime == this.lastMessageTime &&
          other.unreadCount == this.unreadCount &&
          other.parentConversationId == this.parentConversationId &&
          other.forkFromMessageId == this.forkFromMessageId &&
          other.conflictOf == this.conflictOf &&
          other.contextStartMessageId == this.contextStartMessageId &&
          other.deletedAt == this.deletedAt &&
          other.purgeAt == this.purgeAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ConversationsCompanion extends UpdateCompanion<Conversation> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> displayName;
  final Value<String?> avatarUrl;
  final Value<String?> characterImage;
  final Value<String?> chatBackgroundImage;
  final Value<double?> chatBackgroundMaskOpacity;
  final Value<double?> chatBackgroundBlurSigma;
  final Value<String?> chatBackgroundFraming;
  final Value<String?> blurredBackground;
  final Value<String?> selfAddress;
  final Value<String?> addressUser;
  final Value<String?> voiceFile;
  final Value<String> personaPrompt;
  final Value<String?> defaultProvider;
  final Value<String?> sessionProvider;
  final Value<bool> isPinned;
  final Value<bool> isHidden;
  final Value<bool> isFavorite;
  final Value<bool> isMuted;
  final Value<bool> notificationSound;
  final Value<String?> enabledPlugins;
  final Value<String?> recipeId;
  final Value<String?> thinkingLevels;
  final Value<String?> chatDisplayStyle;
  final Value<double?> imagePreviewScale;
  final Value<bool?> expandAudioText;
  final Value<bool?> hideUserAvatar;
  final Value<bool?> chunkEnabled;
  final Value<bool?> filterPunctuation;
  final Value<String?> chunkPunctuationSetId;
  final Value<String?> agentMode;
  final Value<String> kind;
  final Value<String?> groupSettingsJson;
  final Value<String?> lastMessage;
  final Value<int?> lastMessageTime;
  final Value<int> unreadCount;
  final Value<String?> parentConversationId;
  final Value<String?> forkFromMessageId;
  final Value<String?> conflictOf;
  final Value<String?> contextStartMessageId;
  final Value<int?> deletedAt;
  final Value<int?> purgeAt;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const ConversationsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.displayName = const Value.absent(),
    this.avatarUrl = const Value.absent(),
    this.characterImage = const Value.absent(),
    this.chatBackgroundImage = const Value.absent(),
    this.chatBackgroundMaskOpacity = const Value.absent(),
    this.chatBackgroundBlurSigma = const Value.absent(),
    this.chatBackgroundFraming = const Value.absent(),
    this.blurredBackground = const Value.absent(),
    this.selfAddress = const Value.absent(),
    this.addressUser = const Value.absent(),
    this.voiceFile = const Value.absent(),
    this.personaPrompt = const Value.absent(),
    this.defaultProvider = const Value.absent(),
    this.sessionProvider = const Value.absent(),
    this.isPinned = const Value.absent(),
    this.isHidden = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.isMuted = const Value.absent(),
    this.notificationSound = const Value.absent(),
    this.enabledPlugins = const Value.absent(),
    this.recipeId = const Value.absent(),
    this.thinkingLevels = const Value.absent(),
    this.chatDisplayStyle = const Value.absent(),
    this.imagePreviewScale = const Value.absent(),
    this.expandAudioText = const Value.absent(),
    this.hideUserAvatar = const Value.absent(),
    this.chunkEnabled = const Value.absent(),
    this.filterPunctuation = const Value.absent(),
    this.chunkPunctuationSetId = const Value.absent(),
    this.agentMode = const Value.absent(),
    this.kind = const Value.absent(),
    this.groupSettingsJson = const Value.absent(),
    this.lastMessage = const Value.absent(),
    this.lastMessageTime = const Value.absent(),
    this.unreadCount = const Value.absent(),
    this.parentConversationId = const Value.absent(),
    this.forkFromMessageId = const Value.absent(),
    this.conflictOf = const Value.absent(),
    this.contextStartMessageId = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.purgeAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ConversationsCompanion.insert({
    required String id,
    required String title,
    required String displayName,
    this.avatarUrl = const Value.absent(),
    this.characterImage = const Value.absent(),
    this.chatBackgroundImage = const Value.absent(),
    this.chatBackgroundMaskOpacity = const Value.absent(),
    this.chatBackgroundBlurSigma = const Value.absent(),
    this.chatBackgroundFraming = const Value.absent(),
    this.blurredBackground = const Value.absent(),
    this.selfAddress = const Value.absent(),
    this.addressUser = const Value.absent(),
    this.voiceFile = const Value.absent(),
    this.personaPrompt = const Value.absent(),
    this.defaultProvider = const Value.absent(),
    this.sessionProvider = const Value.absent(),
    this.isPinned = const Value.absent(),
    this.isHidden = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.isMuted = const Value.absent(),
    this.notificationSound = const Value.absent(),
    this.enabledPlugins = const Value.absent(),
    this.recipeId = const Value.absent(),
    this.thinkingLevels = const Value.absent(),
    this.chatDisplayStyle = const Value.absent(),
    this.imagePreviewScale = const Value.absent(),
    this.expandAudioText = const Value.absent(),
    this.hideUserAvatar = const Value.absent(),
    this.chunkEnabled = const Value.absent(),
    this.filterPunctuation = const Value.absent(),
    this.chunkPunctuationSetId = const Value.absent(),
    this.agentMode = const Value.absent(),
    this.kind = const Value.absent(),
    this.groupSettingsJson = const Value.absent(),
    this.lastMessage = const Value.absent(),
    this.lastMessageTime = const Value.absent(),
    this.unreadCount = const Value.absent(),
    this.parentConversationId = const Value.absent(),
    this.forkFromMessageId = const Value.absent(),
    this.conflictOf = const Value.absent(),
    this.contextStartMessageId = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.purgeAt = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       displayName = Value(displayName),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Conversation> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? displayName,
    Expression<String>? avatarUrl,
    Expression<String>? characterImage,
    Expression<String>? chatBackgroundImage,
    Expression<double>? chatBackgroundMaskOpacity,
    Expression<double>? chatBackgroundBlurSigma,
    Expression<String>? chatBackgroundFraming,
    Expression<String>? blurredBackground,
    Expression<String>? selfAddress,
    Expression<String>? addressUser,
    Expression<String>? voiceFile,
    Expression<String>? personaPrompt,
    Expression<String>? defaultProvider,
    Expression<String>? sessionProvider,
    Expression<bool>? isPinned,
    Expression<bool>? isHidden,
    Expression<bool>? isFavorite,
    Expression<bool>? isMuted,
    Expression<bool>? notificationSound,
    Expression<String>? enabledPlugins,
    Expression<String>? recipeId,
    Expression<String>? thinkingLevels,
    Expression<String>? chatDisplayStyle,
    Expression<double>? imagePreviewScale,
    Expression<bool>? expandAudioText,
    Expression<bool>? hideUserAvatar,
    Expression<bool>? chunkEnabled,
    Expression<bool>? filterPunctuation,
    Expression<String>? chunkPunctuationSetId,
    Expression<String>? agentMode,
    Expression<String>? kind,
    Expression<String>? groupSettingsJson,
    Expression<String>? lastMessage,
    Expression<int>? lastMessageTime,
    Expression<int>? unreadCount,
    Expression<String>? parentConversationId,
    Expression<String>? forkFromMessageId,
    Expression<String>? conflictOf,
    Expression<String>? contextStartMessageId,
    Expression<int>? deletedAt,
    Expression<int>? purgeAt,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (displayName != null) 'display_name': displayName,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
      if (characterImage != null) 'character_image': characterImage,
      if (chatBackgroundImage != null)
        'chat_background_image': chatBackgroundImage,
      if (chatBackgroundMaskOpacity != null)
        'chat_background_mask_opacity': chatBackgroundMaskOpacity,
      if (chatBackgroundBlurSigma != null)
        'chat_background_blur_sigma': chatBackgroundBlurSigma,
      if (chatBackgroundFraming != null)
        'chat_background_framing': chatBackgroundFraming,
      if (blurredBackground != null) 'blurred_background': blurredBackground,
      if (selfAddress != null) 'self_address': selfAddress,
      if (addressUser != null) 'address_user': addressUser,
      if (voiceFile != null) 'voice_file': voiceFile,
      if (personaPrompt != null) 'persona_prompt': personaPrompt,
      if (defaultProvider != null) 'default_provider': defaultProvider,
      if (sessionProvider != null) 'session_provider': sessionProvider,
      if (isPinned != null) 'is_pinned': isPinned,
      if (isHidden != null) 'is_hidden': isHidden,
      if (isFavorite != null) 'is_favorite': isFavorite,
      if (isMuted != null) 'is_muted': isMuted,
      if (notificationSound != null) 'notification_sound': notificationSound,
      if (enabledPlugins != null) 'enabled_plugins': enabledPlugins,
      if (recipeId != null) 'recipe_id': recipeId,
      if (thinkingLevels != null) 'thinking_levels': thinkingLevels,
      if (chatDisplayStyle != null) 'chat_display_style': chatDisplayStyle,
      if (imagePreviewScale != null) 'image_preview_scale': imagePreviewScale,
      if (expandAudioText != null) 'expand_audio_text': expandAudioText,
      if (hideUserAvatar != null) 'hide_user_avatar': hideUserAvatar,
      if (chunkEnabled != null) 'chunk_enabled': chunkEnabled,
      if (filterPunctuation != null) 'filter_punctuation': filterPunctuation,
      if (chunkPunctuationSetId != null)
        'chunk_punctuation_set_id': chunkPunctuationSetId,
      if (agentMode != null) 'agent_mode': agentMode,
      if (kind != null) 'kind': kind,
      if (groupSettingsJson != null) 'group_settings_json': groupSettingsJson,
      if (lastMessage != null) 'last_message': lastMessage,
      if (lastMessageTime != null) 'last_message_time': lastMessageTime,
      if (unreadCount != null) 'unread_count': unreadCount,
      if (parentConversationId != null)
        'parent_conversation_id': parentConversationId,
      if (forkFromMessageId != null) 'fork_from_message_id': forkFromMessageId,
      if (conflictOf != null) 'conflict_of': conflictOf,
      if (contextStartMessageId != null)
        'context_start_message_id': contextStartMessageId,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (purgeAt != null) 'purge_at': purgeAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ConversationsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? displayName,
    Value<String?>? avatarUrl,
    Value<String?>? characterImage,
    Value<String?>? chatBackgroundImage,
    Value<double?>? chatBackgroundMaskOpacity,
    Value<double?>? chatBackgroundBlurSigma,
    Value<String?>? chatBackgroundFraming,
    Value<String?>? blurredBackground,
    Value<String?>? selfAddress,
    Value<String?>? addressUser,
    Value<String?>? voiceFile,
    Value<String>? personaPrompt,
    Value<String?>? defaultProvider,
    Value<String?>? sessionProvider,
    Value<bool>? isPinned,
    Value<bool>? isHidden,
    Value<bool>? isFavorite,
    Value<bool>? isMuted,
    Value<bool>? notificationSound,
    Value<String?>? enabledPlugins,
    Value<String?>? recipeId,
    Value<String?>? thinkingLevels,
    Value<String?>? chatDisplayStyle,
    Value<double?>? imagePreviewScale,
    Value<bool?>? expandAudioText,
    Value<bool?>? hideUserAvatar,
    Value<bool?>? chunkEnabled,
    Value<bool?>? filterPunctuation,
    Value<String?>? chunkPunctuationSetId,
    Value<String?>? agentMode,
    Value<String>? kind,
    Value<String?>? groupSettingsJson,
    Value<String?>? lastMessage,
    Value<int?>? lastMessageTime,
    Value<int>? unreadCount,
    Value<String?>? parentConversationId,
    Value<String?>? forkFromMessageId,
    Value<String?>? conflictOf,
    Value<String?>? contextStartMessageId,
    Value<int?>? deletedAt,
    Value<int?>? purgeAt,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return ConversationsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      displayName: displayName ?? this.displayName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      characterImage: characterImage ?? this.characterImage,
      chatBackgroundImage: chatBackgroundImage ?? this.chatBackgroundImage,
      chatBackgroundMaskOpacity:
          chatBackgroundMaskOpacity ?? this.chatBackgroundMaskOpacity,
      chatBackgroundBlurSigma:
          chatBackgroundBlurSigma ?? this.chatBackgroundBlurSigma,
      chatBackgroundFraming:
          chatBackgroundFraming ?? this.chatBackgroundFraming,
      blurredBackground: blurredBackground ?? this.blurredBackground,
      selfAddress: selfAddress ?? this.selfAddress,
      addressUser: addressUser ?? this.addressUser,
      voiceFile: voiceFile ?? this.voiceFile,
      personaPrompt: personaPrompt ?? this.personaPrompt,
      defaultProvider: defaultProvider ?? this.defaultProvider,
      sessionProvider: sessionProvider ?? this.sessionProvider,
      isPinned: isPinned ?? this.isPinned,
      isHidden: isHidden ?? this.isHidden,
      isFavorite: isFavorite ?? this.isFavorite,
      isMuted: isMuted ?? this.isMuted,
      notificationSound: notificationSound ?? this.notificationSound,
      enabledPlugins: enabledPlugins ?? this.enabledPlugins,
      recipeId: recipeId ?? this.recipeId,
      thinkingLevels: thinkingLevels ?? this.thinkingLevels,
      chatDisplayStyle: chatDisplayStyle ?? this.chatDisplayStyle,
      imagePreviewScale: imagePreviewScale ?? this.imagePreviewScale,
      expandAudioText: expandAudioText ?? this.expandAudioText,
      hideUserAvatar: hideUserAvatar ?? this.hideUserAvatar,
      chunkEnabled: chunkEnabled ?? this.chunkEnabled,
      filterPunctuation: filterPunctuation ?? this.filterPunctuation,
      chunkPunctuationSetId:
          chunkPunctuationSetId ?? this.chunkPunctuationSetId,
      agentMode: agentMode ?? this.agentMode,
      kind: kind ?? this.kind,
      groupSettingsJson: groupSettingsJson ?? this.groupSettingsJson,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
      unreadCount: unreadCount ?? this.unreadCount,
      parentConversationId: parentConversationId ?? this.parentConversationId,
      forkFromMessageId: forkFromMessageId ?? this.forkFromMessageId,
      conflictOf: conflictOf ?? this.conflictOf,
      contextStartMessageId:
          contextStartMessageId ?? this.contextStartMessageId,
      deletedAt: deletedAt ?? this.deletedAt,
      purgeAt: purgeAt ?? this.purgeAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (avatarUrl.present) {
      map['avatar_url'] = Variable<String>(avatarUrl.value);
    }
    if (characterImage.present) {
      map['character_image'] = Variable<String>(characterImage.value);
    }
    if (chatBackgroundImage.present) {
      map['chat_background_image'] = Variable<String>(
        chatBackgroundImage.value,
      );
    }
    if (chatBackgroundMaskOpacity.present) {
      map['chat_background_mask_opacity'] = Variable<double>(
        chatBackgroundMaskOpacity.value,
      );
    }
    if (chatBackgroundBlurSigma.present) {
      map['chat_background_blur_sigma'] = Variable<double>(
        chatBackgroundBlurSigma.value,
      );
    }
    if (chatBackgroundFraming.present) {
      map['chat_background_framing'] = Variable<String>(
        chatBackgroundFraming.value,
      );
    }
    if (blurredBackground.present) {
      map['blurred_background'] = Variable<String>(blurredBackground.value);
    }
    if (selfAddress.present) {
      map['self_address'] = Variable<String>(selfAddress.value);
    }
    if (addressUser.present) {
      map['address_user'] = Variable<String>(addressUser.value);
    }
    if (voiceFile.present) {
      map['voice_file'] = Variable<String>(voiceFile.value);
    }
    if (personaPrompt.present) {
      map['persona_prompt'] = Variable<String>(personaPrompt.value);
    }
    if (defaultProvider.present) {
      map['default_provider'] = Variable<String>(defaultProvider.value);
    }
    if (sessionProvider.present) {
      map['session_provider'] = Variable<String>(sessionProvider.value);
    }
    if (isPinned.present) {
      map['is_pinned'] = Variable<bool>(isPinned.value);
    }
    if (isHidden.present) {
      map['is_hidden'] = Variable<bool>(isHidden.value);
    }
    if (isFavorite.present) {
      map['is_favorite'] = Variable<bool>(isFavorite.value);
    }
    if (isMuted.present) {
      map['is_muted'] = Variable<bool>(isMuted.value);
    }
    if (notificationSound.present) {
      map['notification_sound'] = Variable<bool>(notificationSound.value);
    }
    if (enabledPlugins.present) {
      map['enabled_plugins'] = Variable<String>(enabledPlugins.value);
    }
    if (recipeId.present) {
      map['recipe_id'] = Variable<String>(recipeId.value);
    }
    if (thinkingLevels.present) {
      map['thinking_levels'] = Variable<String>(thinkingLevels.value);
    }
    if (chatDisplayStyle.present) {
      map['chat_display_style'] = Variable<String>(chatDisplayStyle.value);
    }
    if (imagePreviewScale.present) {
      map['image_preview_scale'] = Variable<double>(imagePreviewScale.value);
    }
    if (expandAudioText.present) {
      map['expand_audio_text'] = Variable<bool>(expandAudioText.value);
    }
    if (hideUserAvatar.present) {
      map['hide_user_avatar'] = Variable<bool>(hideUserAvatar.value);
    }
    if (chunkEnabled.present) {
      map['chunk_enabled'] = Variable<bool>(chunkEnabled.value);
    }
    if (filterPunctuation.present) {
      map['filter_punctuation'] = Variable<bool>(filterPunctuation.value);
    }
    if (chunkPunctuationSetId.present) {
      map['chunk_punctuation_set_id'] = Variable<String>(
        chunkPunctuationSetId.value,
      );
    }
    if (agentMode.present) {
      map['agent_mode'] = Variable<String>(agentMode.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (groupSettingsJson.present) {
      map['group_settings_json'] = Variable<String>(groupSettingsJson.value);
    }
    if (lastMessage.present) {
      map['last_message'] = Variable<String>(lastMessage.value);
    }
    if (lastMessageTime.present) {
      map['last_message_time'] = Variable<int>(lastMessageTime.value);
    }
    if (unreadCount.present) {
      map['unread_count'] = Variable<int>(unreadCount.value);
    }
    if (parentConversationId.present) {
      map['parent_conversation_id'] = Variable<String>(
        parentConversationId.value,
      );
    }
    if (forkFromMessageId.present) {
      map['fork_from_message_id'] = Variable<String>(forkFromMessageId.value);
    }
    if (conflictOf.present) {
      map['conflict_of'] = Variable<String>(conflictOf.value);
    }
    if (contextStartMessageId.present) {
      map['context_start_message_id'] = Variable<String>(
        contextStartMessageId.value,
      );
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (purgeAt.present) {
      map['purge_at'] = Variable<int>(purgeAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConversationsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('displayName: $displayName, ')
          ..write('avatarUrl: $avatarUrl, ')
          ..write('characterImage: $characterImage, ')
          ..write('chatBackgroundImage: $chatBackgroundImage, ')
          ..write('chatBackgroundMaskOpacity: $chatBackgroundMaskOpacity, ')
          ..write('chatBackgroundBlurSigma: $chatBackgroundBlurSigma, ')
          ..write('chatBackgroundFraming: $chatBackgroundFraming, ')
          ..write('blurredBackground: $blurredBackground, ')
          ..write('selfAddress: $selfAddress, ')
          ..write('addressUser: $addressUser, ')
          ..write('voiceFile: $voiceFile, ')
          ..write('personaPrompt: $personaPrompt, ')
          ..write('defaultProvider: $defaultProvider, ')
          ..write('sessionProvider: $sessionProvider, ')
          ..write('isPinned: $isPinned, ')
          ..write('isHidden: $isHidden, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('isMuted: $isMuted, ')
          ..write('notificationSound: $notificationSound, ')
          ..write('enabledPlugins: $enabledPlugins, ')
          ..write('recipeId: $recipeId, ')
          ..write('thinkingLevels: $thinkingLevels, ')
          ..write('chatDisplayStyle: $chatDisplayStyle, ')
          ..write('imagePreviewScale: $imagePreviewScale, ')
          ..write('expandAudioText: $expandAudioText, ')
          ..write('hideUserAvatar: $hideUserAvatar, ')
          ..write('chunkEnabled: $chunkEnabled, ')
          ..write('filterPunctuation: $filterPunctuation, ')
          ..write('chunkPunctuationSetId: $chunkPunctuationSetId, ')
          ..write('agentMode: $agentMode, ')
          ..write('kind: $kind, ')
          ..write('groupSettingsJson: $groupSettingsJson, ')
          ..write('lastMessage: $lastMessage, ')
          ..write('lastMessageTime: $lastMessageTime, ')
          ..write('unreadCount: $unreadCount, ')
          ..write('parentConversationId: $parentConversationId, ')
          ..write('forkFromMessageId: $forkFromMessageId, ')
          ..write('conflictOf: $conflictOf, ')
          ..write('contextStartMessageId: $contextStartMessageId, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('purgeAt: $purgeAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MessagesTable extends Messages with TableInfo<$MessagesTable, Message> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MessagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _conversationIdMeta = const VerificationMeta(
    'conversationId',
  );
  @override
  late final GeneratedColumn<String> conversationId = GeneratedColumn<String>(
    'conversation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES conversations (id)',
    ),
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('sent'),
  );
  static const VerificationMeta _summarizedMeta = const VerificationMeta(
    'summarized',
  );
  @override
  late final GeneratedColumn<bool> summarized = GeneratedColumn<bool>(
    'summarized',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("summarized" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _summarizedAtMeta = const VerificationMeta(
    'summarizedAt',
  );
  @override
  late final GeneratedColumn<int> summarizedAt = GeneratedColumn<int>(
    'summarized_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _replacedByMeta = const VerificationMeta(
    'replacedBy',
  );
  @override
  late final GeneratedColumn<String> replacedBy = GeneratedColumn<String>(
    'replaced_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMessageIdMeta = const VerificationMeta(
    'sourceMessageId',
  );
  @override
  late final GeneratedColumn<String> sourceMessageId = GeneratedColumn<String>(
    'source_message_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rawPayloadMeta = const VerificationMeta(
    'rawPayload',
  );
  @override
  late final GeneratedColumn<String> rawPayload = GeneratedColumn<String>(
    'raw_payload',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _senderIdMeta = const VerificationMeta(
    'senderId',
  );
  @override
  late final GeneratedColumn<String> senderId = GeneratedColumn<String>(
    'sender_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _conflictOfMeta = const VerificationMeta(
    'conflictOf',
  );
  @override
  late final GeneratedColumn<String> conflictOf = GeneratedColumn<String>(
    'conflict_of',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _purgeAtMeta = const VerificationMeta(
    'purgeAt',
  );
  @override
  late final GeneratedColumn<int> purgeAt = GeneratedColumn<int>(
    'purge_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    conversationId,
    role,
    content,
    status,
    summarized,
    summarizedAt,
    replacedBy,
    sourceMessageId,
    rawPayload,
    senderId,
    conflictOf,
    deletedAt,
    purgeAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'messages';
  @override
  VerificationContext validateIntegrity(
    Insertable<Message> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('conversation_id')) {
      context.handle(
        _conversationIdMeta,
        conversationId.isAcceptableOrUnknown(
          data['conversation_id']!,
          _conversationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_conversationIdMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('summarized')) {
      context.handle(
        _summarizedMeta,
        summarized.isAcceptableOrUnknown(data['summarized']!, _summarizedMeta),
      );
    }
    if (data.containsKey('summarized_at')) {
      context.handle(
        _summarizedAtMeta,
        summarizedAt.isAcceptableOrUnknown(
          data['summarized_at']!,
          _summarizedAtMeta,
        ),
      );
    }
    if (data.containsKey('replaced_by')) {
      context.handle(
        _replacedByMeta,
        replacedBy.isAcceptableOrUnknown(data['replaced_by']!, _replacedByMeta),
      );
    }
    if (data.containsKey('source_message_id')) {
      context.handle(
        _sourceMessageIdMeta,
        sourceMessageId.isAcceptableOrUnknown(
          data['source_message_id']!,
          _sourceMessageIdMeta,
        ),
      );
    }
    if (data.containsKey('raw_payload')) {
      context.handle(
        _rawPayloadMeta,
        rawPayload.isAcceptableOrUnknown(data['raw_payload']!, _rawPayloadMeta),
      );
    }
    if (data.containsKey('sender_id')) {
      context.handle(
        _senderIdMeta,
        senderId.isAcceptableOrUnknown(data['sender_id']!, _senderIdMeta),
      );
    }
    if (data.containsKey('conflict_of')) {
      context.handle(
        _conflictOfMeta,
        conflictOf.isAcceptableOrUnknown(data['conflict_of']!, _conflictOfMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('purge_at')) {
      context.handle(
        _purgeAtMeta,
        purgeAt.isAcceptableOrUnknown(data['purge_at']!, _purgeAtMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Message map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Message(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      conversationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conversation_id'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      summarized: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}summarized'],
      )!,
      summarizedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}summarized_at'],
      ),
      replacedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}replaced_by'],
      ),
      sourceMessageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_message_id'],
      ),
      rawPayload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_payload'],
      ),
      senderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sender_id'],
      ),
      conflictOf: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conflict_of'],
      ),
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      purgeAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}purge_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $MessagesTable createAlias(String alias) {
    return $MessagesTable(attachedDatabase, alias);
  }
}

class Message extends DataClass implements Insertable<Message> {
  final String id;
  final String conversationId;
  final String role;
  final String content;
  final String status;
  final bool summarized;
  final int? summarizedAt;
  final String? replacedBy;
  final String? sourceMessageId;
  final String? rawPayload;
  final String? senderId;
  final String? conflictOf;
  final int? deletedAt;
  final int? purgeAt;
  final int createdAt;
  const Message({
    required this.id,
    required this.conversationId,
    required this.role,
    required this.content,
    required this.status,
    required this.summarized,
    this.summarizedAt,
    this.replacedBy,
    this.sourceMessageId,
    this.rawPayload,
    this.senderId,
    this.conflictOf,
    this.deletedAt,
    this.purgeAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['conversation_id'] = Variable<String>(conversationId);
    map['role'] = Variable<String>(role);
    map['content'] = Variable<String>(content);
    map['status'] = Variable<String>(status);
    map['summarized'] = Variable<bool>(summarized);
    if (!nullToAbsent || summarizedAt != null) {
      map['summarized_at'] = Variable<int>(summarizedAt);
    }
    if (!nullToAbsent || replacedBy != null) {
      map['replaced_by'] = Variable<String>(replacedBy);
    }
    if (!nullToAbsent || sourceMessageId != null) {
      map['source_message_id'] = Variable<String>(sourceMessageId);
    }
    if (!nullToAbsent || rawPayload != null) {
      map['raw_payload'] = Variable<String>(rawPayload);
    }
    if (!nullToAbsent || senderId != null) {
      map['sender_id'] = Variable<String>(senderId);
    }
    if (!nullToAbsent || conflictOf != null) {
      map['conflict_of'] = Variable<String>(conflictOf);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    if (!nullToAbsent || purgeAt != null) {
      map['purge_at'] = Variable<int>(purgeAt);
    }
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  MessagesCompanion toCompanion(bool nullToAbsent) {
    return MessagesCompanion(
      id: Value(id),
      conversationId: Value(conversationId),
      role: Value(role),
      content: Value(content),
      status: Value(status),
      summarized: Value(summarized),
      summarizedAt: summarizedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(summarizedAt),
      replacedBy: replacedBy == null && nullToAbsent
          ? const Value.absent()
          : Value(replacedBy),
      sourceMessageId: sourceMessageId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceMessageId),
      rawPayload: rawPayload == null && nullToAbsent
          ? const Value.absent()
          : Value(rawPayload),
      senderId: senderId == null && nullToAbsent
          ? const Value.absent()
          : Value(senderId),
      conflictOf: conflictOf == null && nullToAbsent
          ? const Value.absent()
          : Value(conflictOf),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      purgeAt: purgeAt == null && nullToAbsent
          ? const Value.absent()
          : Value(purgeAt),
      createdAt: Value(createdAt),
    );
  }

  factory Message.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Message(
      id: serializer.fromJson<String>(json['id']),
      conversationId: serializer.fromJson<String>(json['conversationId']),
      role: serializer.fromJson<String>(json['role']),
      content: serializer.fromJson<String>(json['content']),
      status: serializer.fromJson<String>(json['status']),
      summarized: serializer.fromJson<bool>(json['summarized']),
      summarizedAt: serializer.fromJson<int?>(json['summarizedAt']),
      replacedBy: serializer.fromJson<String?>(json['replacedBy']),
      sourceMessageId: serializer.fromJson<String?>(json['sourceMessageId']),
      rawPayload: serializer.fromJson<String?>(json['rawPayload']),
      senderId: serializer.fromJson<String?>(json['senderId']),
      conflictOf: serializer.fromJson<String?>(json['conflictOf']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      purgeAt: serializer.fromJson<int?>(json['purgeAt']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'conversationId': serializer.toJson<String>(conversationId),
      'role': serializer.toJson<String>(role),
      'content': serializer.toJson<String>(content),
      'status': serializer.toJson<String>(status),
      'summarized': serializer.toJson<bool>(summarized),
      'summarizedAt': serializer.toJson<int?>(summarizedAt),
      'replacedBy': serializer.toJson<String?>(replacedBy),
      'sourceMessageId': serializer.toJson<String?>(sourceMessageId),
      'rawPayload': serializer.toJson<String?>(rawPayload),
      'senderId': serializer.toJson<String?>(senderId),
      'conflictOf': serializer.toJson<String?>(conflictOf),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'purgeAt': serializer.toJson<int?>(purgeAt),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  Message copyWith({
    String? id,
    String? conversationId,
    String? role,
    String? content,
    String? status,
    bool? summarized,
    Value<int?> summarizedAt = const Value.absent(),
    Value<String?> replacedBy = const Value.absent(),
    Value<String?> sourceMessageId = const Value.absent(),
    Value<String?> rawPayload = const Value.absent(),
    Value<String?> senderId = const Value.absent(),
    Value<String?> conflictOf = const Value.absent(),
    Value<int?> deletedAt = const Value.absent(),
    Value<int?> purgeAt = const Value.absent(),
    int? createdAt,
  }) => Message(
    id: id ?? this.id,
    conversationId: conversationId ?? this.conversationId,
    role: role ?? this.role,
    content: content ?? this.content,
    status: status ?? this.status,
    summarized: summarized ?? this.summarized,
    summarizedAt: summarizedAt.present ? summarizedAt.value : this.summarizedAt,
    replacedBy: replacedBy.present ? replacedBy.value : this.replacedBy,
    sourceMessageId: sourceMessageId.present
        ? sourceMessageId.value
        : this.sourceMessageId,
    rawPayload: rawPayload.present ? rawPayload.value : this.rawPayload,
    senderId: senderId.present ? senderId.value : this.senderId,
    conflictOf: conflictOf.present ? conflictOf.value : this.conflictOf,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    purgeAt: purgeAt.present ? purgeAt.value : this.purgeAt,
    createdAt: createdAt ?? this.createdAt,
  );
  Message copyWithCompanion(MessagesCompanion data) {
    return Message(
      id: data.id.present ? data.id.value : this.id,
      conversationId: data.conversationId.present
          ? data.conversationId.value
          : this.conversationId,
      role: data.role.present ? data.role.value : this.role,
      content: data.content.present ? data.content.value : this.content,
      status: data.status.present ? data.status.value : this.status,
      summarized: data.summarized.present
          ? data.summarized.value
          : this.summarized,
      summarizedAt: data.summarizedAt.present
          ? data.summarizedAt.value
          : this.summarizedAt,
      replacedBy: data.replacedBy.present
          ? data.replacedBy.value
          : this.replacedBy,
      sourceMessageId: data.sourceMessageId.present
          ? data.sourceMessageId.value
          : this.sourceMessageId,
      rawPayload: data.rawPayload.present
          ? data.rawPayload.value
          : this.rawPayload,
      senderId: data.senderId.present ? data.senderId.value : this.senderId,
      conflictOf: data.conflictOf.present
          ? data.conflictOf.value
          : this.conflictOf,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      purgeAt: data.purgeAt.present ? data.purgeAt.value : this.purgeAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Message(')
          ..write('id: $id, ')
          ..write('conversationId: $conversationId, ')
          ..write('role: $role, ')
          ..write('content: $content, ')
          ..write('status: $status, ')
          ..write('summarized: $summarized, ')
          ..write('summarizedAt: $summarizedAt, ')
          ..write('replacedBy: $replacedBy, ')
          ..write('sourceMessageId: $sourceMessageId, ')
          ..write('rawPayload: $rawPayload, ')
          ..write('senderId: $senderId, ')
          ..write('conflictOf: $conflictOf, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('purgeAt: $purgeAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    conversationId,
    role,
    content,
    status,
    summarized,
    summarizedAt,
    replacedBy,
    sourceMessageId,
    rawPayload,
    senderId,
    conflictOf,
    deletedAt,
    purgeAt,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Message &&
          other.id == this.id &&
          other.conversationId == this.conversationId &&
          other.role == this.role &&
          other.content == this.content &&
          other.status == this.status &&
          other.summarized == this.summarized &&
          other.summarizedAt == this.summarizedAt &&
          other.replacedBy == this.replacedBy &&
          other.sourceMessageId == this.sourceMessageId &&
          other.rawPayload == this.rawPayload &&
          other.senderId == this.senderId &&
          other.conflictOf == this.conflictOf &&
          other.deletedAt == this.deletedAt &&
          other.purgeAt == this.purgeAt &&
          other.createdAt == this.createdAt);
}

class MessagesCompanion extends UpdateCompanion<Message> {
  final Value<String> id;
  final Value<String> conversationId;
  final Value<String> role;
  final Value<String> content;
  final Value<String> status;
  final Value<bool> summarized;
  final Value<int?> summarizedAt;
  final Value<String?> replacedBy;
  final Value<String?> sourceMessageId;
  final Value<String?> rawPayload;
  final Value<String?> senderId;
  final Value<String?> conflictOf;
  final Value<int?> deletedAt;
  final Value<int?> purgeAt;
  final Value<int> createdAt;
  final Value<int> rowid;
  const MessagesCompanion({
    this.id = const Value.absent(),
    this.conversationId = const Value.absent(),
    this.role = const Value.absent(),
    this.content = const Value.absent(),
    this.status = const Value.absent(),
    this.summarized = const Value.absent(),
    this.summarizedAt = const Value.absent(),
    this.replacedBy = const Value.absent(),
    this.sourceMessageId = const Value.absent(),
    this.rawPayload = const Value.absent(),
    this.senderId = const Value.absent(),
    this.conflictOf = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.purgeAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MessagesCompanion.insert({
    required String id,
    required String conversationId,
    required String role,
    required String content,
    this.status = const Value.absent(),
    this.summarized = const Value.absent(),
    this.summarizedAt = const Value.absent(),
    this.replacedBy = const Value.absent(),
    this.sourceMessageId = const Value.absent(),
    this.rawPayload = const Value.absent(),
    this.senderId = const Value.absent(),
    this.conflictOf = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.purgeAt = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       conversationId = Value(conversationId),
       role = Value(role),
       content = Value(content),
       createdAt = Value(createdAt);
  static Insertable<Message> custom({
    Expression<String>? id,
    Expression<String>? conversationId,
    Expression<String>? role,
    Expression<String>? content,
    Expression<String>? status,
    Expression<bool>? summarized,
    Expression<int>? summarizedAt,
    Expression<String>? replacedBy,
    Expression<String>? sourceMessageId,
    Expression<String>? rawPayload,
    Expression<String>? senderId,
    Expression<String>? conflictOf,
    Expression<int>? deletedAt,
    Expression<int>? purgeAt,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (conversationId != null) 'conversation_id': conversationId,
      if (role != null) 'role': role,
      if (content != null) 'content': content,
      if (status != null) 'status': status,
      if (summarized != null) 'summarized': summarized,
      if (summarizedAt != null) 'summarized_at': summarizedAt,
      if (replacedBy != null) 'replaced_by': replacedBy,
      if (sourceMessageId != null) 'source_message_id': sourceMessageId,
      if (rawPayload != null) 'raw_payload': rawPayload,
      if (senderId != null) 'sender_id': senderId,
      if (conflictOf != null) 'conflict_of': conflictOf,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (purgeAt != null) 'purge_at': purgeAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MessagesCompanion copyWith({
    Value<String>? id,
    Value<String>? conversationId,
    Value<String>? role,
    Value<String>? content,
    Value<String>? status,
    Value<bool>? summarized,
    Value<int?>? summarizedAt,
    Value<String?>? replacedBy,
    Value<String?>? sourceMessageId,
    Value<String?>? rawPayload,
    Value<String?>? senderId,
    Value<String?>? conflictOf,
    Value<int?>? deletedAt,
    Value<int?>? purgeAt,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return MessagesCompanion(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      role: role ?? this.role,
      content: content ?? this.content,
      status: status ?? this.status,
      summarized: summarized ?? this.summarized,
      summarizedAt: summarizedAt ?? this.summarizedAt,
      replacedBy: replacedBy ?? this.replacedBy,
      sourceMessageId: sourceMessageId ?? this.sourceMessageId,
      rawPayload: rawPayload ?? this.rawPayload,
      senderId: senderId ?? this.senderId,
      conflictOf: conflictOf ?? this.conflictOf,
      deletedAt: deletedAt ?? this.deletedAt,
      purgeAt: purgeAt ?? this.purgeAt,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (conversationId.present) {
      map['conversation_id'] = Variable<String>(conversationId.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (summarized.present) {
      map['summarized'] = Variable<bool>(summarized.value);
    }
    if (summarizedAt.present) {
      map['summarized_at'] = Variable<int>(summarizedAt.value);
    }
    if (replacedBy.present) {
      map['replaced_by'] = Variable<String>(replacedBy.value);
    }
    if (sourceMessageId.present) {
      map['source_message_id'] = Variable<String>(sourceMessageId.value);
    }
    if (rawPayload.present) {
      map['raw_payload'] = Variable<String>(rawPayload.value);
    }
    if (senderId.present) {
      map['sender_id'] = Variable<String>(senderId.value);
    }
    if (conflictOf.present) {
      map['conflict_of'] = Variable<String>(conflictOf.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (purgeAt.present) {
      map['purge_at'] = Variable<int>(purgeAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MessagesCompanion(')
          ..write('id: $id, ')
          ..write('conversationId: $conversationId, ')
          ..write('role: $role, ')
          ..write('content: $content, ')
          ..write('status: $status, ')
          ..write('summarized: $summarized, ')
          ..write('summarizedAt: $summarizedAt, ')
          ..write('replacedBy: $replacedBy, ')
          ..write('sourceMessageId: $sourceMessageId, ')
          ..write('rawPayload: $rawPayload, ')
          ..write('senderId: $senderId, ')
          ..write('conflictOf: $conflictOf, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('purgeAt: $purgeAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MessageProjectionMappingsTable extends MessageProjectionMappings
    with TableInfo<$MessageProjectionMappingsTable, MessageProjectionMapping> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MessageProjectionMappingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _conversationIdMeta = const VerificationMeta(
    'conversationId',
  );
  @override
  late final GeneratedColumn<String> conversationId = GeneratedColumn<String>(
    'conversation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES conversations (id)',
    ),
  );
  static const VerificationMeta _rawMessageIdMeta = const VerificationMeta(
    'rawMessageId',
  );
  @override
  late final GeneratedColumn<String> rawMessageId = GeneratedColumn<String>(
    'raw_message_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES messages (id)',
    ),
  );
  static const VerificationMeta _projectedMessageIdMeta =
      const VerificationMeta('projectedMessageId');
  @override
  late final GeneratedColumn<String> projectedMessageId =
      GeneratedColumn<String>(
        'projected_message_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _projectionKindMeta = const VerificationMeta(
    'projectionKind',
  );
  @override
  late final GeneratedColumn<String> projectionKind = GeneratedColumn<String>(
    'projection_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('message'),
  );
  static const VerificationMeta _segmentIndexMeta = const VerificationMeta(
    'segmentIndex',
  );
  @override
  late final GeneratedColumn<int> segmentIndex = GeneratedColumn<int>(
    'segment_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _projectionVersionMeta = const VerificationMeta(
    'projectionVersion',
  );
  @override
  late final GeneratedColumn<String> projectionVersion =
      GeneratedColumn<String>(
        'projection_version',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    conversationId,
    rawMessageId,
    projectedMessageId,
    projectionKind,
    segmentIndex,
    projectionVersion,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'message_projection_mappings';
  @override
  VerificationContext validateIntegrity(
    Insertable<MessageProjectionMapping> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('conversation_id')) {
      context.handle(
        _conversationIdMeta,
        conversationId.isAcceptableOrUnknown(
          data['conversation_id']!,
          _conversationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_conversationIdMeta);
    }
    if (data.containsKey('raw_message_id')) {
      context.handle(
        _rawMessageIdMeta,
        rawMessageId.isAcceptableOrUnknown(
          data['raw_message_id']!,
          _rawMessageIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_rawMessageIdMeta);
    }
    if (data.containsKey('projected_message_id')) {
      context.handle(
        _projectedMessageIdMeta,
        projectedMessageId.isAcceptableOrUnknown(
          data['projected_message_id']!,
          _projectedMessageIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_projectedMessageIdMeta);
    }
    if (data.containsKey('projection_kind')) {
      context.handle(
        _projectionKindMeta,
        projectionKind.isAcceptableOrUnknown(
          data['projection_kind']!,
          _projectionKindMeta,
        ),
      );
    }
    if (data.containsKey('segment_index')) {
      context.handle(
        _segmentIndexMeta,
        segmentIndex.isAcceptableOrUnknown(
          data['segment_index']!,
          _segmentIndexMeta,
        ),
      );
    }
    if (data.containsKey('projection_version')) {
      context.handle(
        _projectionVersionMeta,
        projectionVersion.isAcceptableOrUnknown(
          data['projection_version']!,
          _projectionVersionMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {rawMessageId, projectedMessageId},
  ];
  @override
  MessageProjectionMapping map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MessageProjectionMapping(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      conversationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conversation_id'],
      )!,
      rawMessageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_message_id'],
      )!,
      projectedMessageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}projected_message_id'],
      )!,
      projectionKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}projection_kind'],
      )!,
      segmentIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}segment_index'],
      )!,
      projectionVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}projection_version'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $MessageProjectionMappingsTable createAlias(String alias) {
    return $MessageProjectionMappingsTable(attachedDatabase, alias);
  }
}

class MessageProjectionMapping extends DataClass
    implements Insertable<MessageProjectionMapping> {
  final String id;
  final String conversationId;
  final String rawMessageId;
  final String projectedMessageId;
  final String projectionKind;
  final int segmentIndex;
  final String? projectionVersion;
  final int createdAt;
  const MessageProjectionMapping({
    required this.id,
    required this.conversationId,
    required this.rawMessageId,
    required this.projectedMessageId,
    required this.projectionKind,
    required this.segmentIndex,
    this.projectionVersion,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['conversation_id'] = Variable<String>(conversationId);
    map['raw_message_id'] = Variable<String>(rawMessageId);
    map['projected_message_id'] = Variable<String>(projectedMessageId);
    map['projection_kind'] = Variable<String>(projectionKind);
    map['segment_index'] = Variable<int>(segmentIndex);
    if (!nullToAbsent || projectionVersion != null) {
      map['projection_version'] = Variable<String>(projectionVersion);
    }
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  MessageProjectionMappingsCompanion toCompanion(bool nullToAbsent) {
    return MessageProjectionMappingsCompanion(
      id: Value(id),
      conversationId: Value(conversationId),
      rawMessageId: Value(rawMessageId),
      projectedMessageId: Value(projectedMessageId),
      projectionKind: Value(projectionKind),
      segmentIndex: Value(segmentIndex),
      projectionVersion: projectionVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(projectionVersion),
      createdAt: Value(createdAt),
    );
  }

  factory MessageProjectionMapping.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MessageProjectionMapping(
      id: serializer.fromJson<String>(json['id']),
      conversationId: serializer.fromJson<String>(json['conversationId']),
      rawMessageId: serializer.fromJson<String>(json['rawMessageId']),
      projectedMessageId: serializer.fromJson<String>(
        json['projectedMessageId'],
      ),
      projectionKind: serializer.fromJson<String>(json['projectionKind']),
      segmentIndex: serializer.fromJson<int>(json['segmentIndex']),
      projectionVersion: serializer.fromJson<String?>(
        json['projectionVersion'],
      ),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'conversationId': serializer.toJson<String>(conversationId),
      'rawMessageId': serializer.toJson<String>(rawMessageId),
      'projectedMessageId': serializer.toJson<String>(projectedMessageId),
      'projectionKind': serializer.toJson<String>(projectionKind),
      'segmentIndex': serializer.toJson<int>(segmentIndex),
      'projectionVersion': serializer.toJson<String?>(projectionVersion),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  MessageProjectionMapping copyWith({
    String? id,
    String? conversationId,
    String? rawMessageId,
    String? projectedMessageId,
    String? projectionKind,
    int? segmentIndex,
    Value<String?> projectionVersion = const Value.absent(),
    int? createdAt,
  }) => MessageProjectionMapping(
    id: id ?? this.id,
    conversationId: conversationId ?? this.conversationId,
    rawMessageId: rawMessageId ?? this.rawMessageId,
    projectedMessageId: projectedMessageId ?? this.projectedMessageId,
    projectionKind: projectionKind ?? this.projectionKind,
    segmentIndex: segmentIndex ?? this.segmentIndex,
    projectionVersion: projectionVersion.present
        ? projectionVersion.value
        : this.projectionVersion,
    createdAt: createdAt ?? this.createdAt,
  );
  MessageProjectionMapping copyWithCompanion(
    MessageProjectionMappingsCompanion data,
  ) {
    return MessageProjectionMapping(
      id: data.id.present ? data.id.value : this.id,
      conversationId: data.conversationId.present
          ? data.conversationId.value
          : this.conversationId,
      rawMessageId: data.rawMessageId.present
          ? data.rawMessageId.value
          : this.rawMessageId,
      projectedMessageId: data.projectedMessageId.present
          ? data.projectedMessageId.value
          : this.projectedMessageId,
      projectionKind: data.projectionKind.present
          ? data.projectionKind.value
          : this.projectionKind,
      segmentIndex: data.segmentIndex.present
          ? data.segmentIndex.value
          : this.segmentIndex,
      projectionVersion: data.projectionVersion.present
          ? data.projectionVersion.value
          : this.projectionVersion,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MessageProjectionMapping(')
          ..write('id: $id, ')
          ..write('conversationId: $conversationId, ')
          ..write('rawMessageId: $rawMessageId, ')
          ..write('projectedMessageId: $projectedMessageId, ')
          ..write('projectionKind: $projectionKind, ')
          ..write('segmentIndex: $segmentIndex, ')
          ..write('projectionVersion: $projectionVersion, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    conversationId,
    rawMessageId,
    projectedMessageId,
    projectionKind,
    segmentIndex,
    projectionVersion,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MessageProjectionMapping &&
          other.id == this.id &&
          other.conversationId == this.conversationId &&
          other.rawMessageId == this.rawMessageId &&
          other.projectedMessageId == this.projectedMessageId &&
          other.projectionKind == this.projectionKind &&
          other.segmentIndex == this.segmentIndex &&
          other.projectionVersion == this.projectionVersion &&
          other.createdAt == this.createdAt);
}

class MessageProjectionMappingsCompanion
    extends UpdateCompanion<MessageProjectionMapping> {
  final Value<String> id;
  final Value<String> conversationId;
  final Value<String> rawMessageId;
  final Value<String> projectedMessageId;
  final Value<String> projectionKind;
  final Value<int> segmentIndex;
  final Value<String?> projectionVersion;
  final Value<int> createdAt;
  final Value<int> rowid;
  const MessageProjectionMappingsCompanion({
    this.id = const Value.absent(),
    this.conversationId = const Value.absent(),
    this.rawMessageId = const Value.absent(),
    this.projectedMessageId = const Value.absent(),
    this.projectionKind = const Value.absent(),
    this.segmentIndex = const Value.absent(),
    this.projectionVersion = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MessageProjectionMappingsCompanion.insert({
    required String id,
    required String conversationId,
    required String rawMessageId,
    required String projectedMessageId,
    this.projectionKind = const Value.absent(),
    this.segmentIndex = const Value.absent(),
    this.projectionVersion = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       conversationId = Value(conversationId),
       rawMessageId = Value(rawMessageId),
       projectedMessageId = Value(projectedMessageId),
       createdAt = Value(createdAt);
  static Insertable<MessageProjectionMapping> custom({
    Expression<String>? id,
    Expression<String>? conversationId,
    Expression<String>? rawMessageId,
    Expression<String>? projectedMessageId,
    Expression<String>? projectionKind,
    Expression<int>? segmentIndex,
    Expression<String>? projectionVersion,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (conversationId != null) 'conversation_id': conversationId,
      if (rawMessageId != null) 'raw_message_id': rawMessageId,
      if (projectedMessageId != null)
        'projected_message_id': projectedMessageId,
      if (projectionKind != null) 'projection_kind': projectionKind,
      if (segmentIndex != null) 'segment_index': segmentIndex,
      if (projectionVersion != null) 'projection_version': projectionVersion,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MessageProjectionMappingsCompanion copyWith({
    Value<String>? id,
    Value<String>? conversationId,
    Value<String>? rawMessageId,
    Value<String>? projectedMessageId,
    Value<String>? projectionKind,
    Value<int>? segmentIndex,
    Value<String?>? projectionVersion,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return MessageProjectionMappingsCompanion(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      rawMessageId: rawMessageId ?? this.rawMessageId,
      projectedMessageId: projectedMessageId ?? this.projectedMessageId,
      projectionKind: projectionKind ?? this.projectionKind,
      segmentIndex: segmentIndex ?? this.segmentIndex,
      projectionVersion: projectionVersion ?? this.projectionVersion,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (conversationId.present) {
      map['conversation_id'] = Variable<String>(conversationId.value);
    }
    if (rawMessageId.present) {
      map['raw_message_id'] = Variable<String>(rawMessageId.value);
    }
    if (projectedMessageId.present) {
      map['projected_message_id'] = Variable<String>(projectedMessageId.value);
    }
    if (projectionKind.present) {
      map['projection_kind'] = Variable<String>(projectionKind.value);
    }
    if (segmentIndex.present) {
      map['segment_index'] = Variable<int>(segmentIndex.value);
    }
    if (projectionVersion.present) {
      map['projection_version'] = Variable<String>(projectionVersion.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MessageProjectionMappingsCompanion(')
          ..write('id: $id, ')
          ..write('conversationId: $conversationId, ')
          ..write('rawMessageId: $rawMessageId, ')
          ..write('projectedMessageId: $projectedMessageId, ')
          ..write('projectionKind: $projectionKind, ')
          ..write('segmentIndex: $segmentIndex, ')
          ..write('projectionVersion: $projectionVersion, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MessageBlocksTable extends MessageBlocks
    with TableInfo<$MessageBlocksTable, MessageBlock> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MessageBlocksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _messageIdMeta = const VerificationMeta(
    'messageId',
  );
  @override
  late final GeneratedColumn<String> messageId = GeneratedColumn<String>(
    'message_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES messages (id)',
    ),
  );
  static const VerificationMeta _sourceBlockIdMeta = const VerificationMeta(
    'sourceBlockId',
  );
  @override
  late final GeneratedColumn<String> sourceBlockId = GeneratedColumn<String>(
    'source_block_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('success'),
  );
  static const VerificationMeta _dataMeta = const VerificationMeta('data');
  @override
  late final GeneratedColumn<String> data = GeneratedColumn<String>(
    'data',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    messageId,
    sourceBlockId,
    type,
    status,
    data,
    sortOrder,
    deletedAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'message_blocks';
  @override
  VerificationContext validateIntegrity(
    Insertable<MessageBlock> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('message_id')) {
      context.handle(
        _messageIdMeta,
        messageId.isAcceptableOrUnknown(data['message_id']!, _messageIdMeta),
      );
    } else if (isInserting) {
      context.missing(_messageIdMeta);
    }
    if (data.containsKey('source_block_id')) {
      context.handle(
        _sourceBlockIdMeta,
        sourceBlockId.isAcceptableOrUnknown(
          data['source_block_id']!,
          _sourceBlockIdMeta,
        ),
      );
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('data')) {
      context.handle(
        _dataMeta,
        this.data.isAcceptableOrUnknown(data['data']!, _dataMeta),
      );
    } else if (isInserting) {
      context.missing(_dataMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MessageBlock map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MessageBlock(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      messageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message_id'],
      )!,
      sourceBlockId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_block_id'],
      ),
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      data: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}data'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $MessageBlocksTable createAlias(String alias) {
    return $MessageBlocksTable(attachedDatabase, alias);
  }
}

class MessageBlock extends DataClass implements Insertable<MessageBlock> {
  final String id;
  final String messageId;
  final String? sourceBlockId;
  final String type;
  final String status;
  final String data;
  final int sortOrder;
  final int? deletedAt;
  final int createdAt;
  const MessageBlock({
    required this.id,
    required this.messageId,
    this.sourceBlockId,
    required this.type,
    required this.status,
    required this.data,
    required this.sortOrder,
    this.deletedAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['message_id'] = Variable<String>(messageId);
    if (!nullToAbsent || sourceBlockId != null) {
      map['source_block_id'] = Variable<String>(sourceBlockId);
    }
    map['type'] = Variable<String>(type);
    map['status'] = Variable<String>(status);
    map['data'] = Variable<String>(data);
    map['sort_order'] = Variable<int>(sortOrder);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  MessageBlocksCompanion toCompanion(bool nullToAbsent) {
    return MessageBlocksCompanion(
      id: Value(id),
      messageId: Value(messageId),
      sourceBlockId: sourceBlockId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceBlockId),
      type: Value(type),
      status: Value(status),
      data: Value(data),
      sortOrder: Value(sortOrder),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      createdAt: Value(createdAt),
    );
  }

  factory MessageBlock.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MessageBlock(
      id: serializer.fromJson<String>(json['id']),
      messageId: serializer.fromJson<String>(json['messageId']),
      sourceBlockId: serializer.fromJson<String?>(json['sourceBlockId']),
      type: serializer.fromJson<String>(json['type']),
      status: serializer.fromJson<String>(json['status']),
      data: serializer.fromJson<String>(json['data']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'messageId': serializer.toJson<String>(messageId),
      'sourceBlockId': serializer.toJson<String?>(sourceBlockId),
      'type': serializer.toJson<String>(type),
      'status': serializer.toJson<String>(status),
      'data': serializer.toJson<String>(data),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  MessageBlock copyWith({
    String? id,
    String? messageId,
    Value<String?> sourceBlockId = const Value.absent(),
    String? type,
    String? status,
    String? data,
    int? sortOrder,
    Value<int?> deletedAt = const Value.absent(),
    int? createdAt,
  }) => MessageBlock(
    id: id ?? this.id,
    messageId: messageId ?? this.messageId,
    sourceBlockId: sourceBlockId.present
        ? sourceBlockId.value
        : this.sourceBlockId,
    type: type ?? this.type,
    status: status ?? this.status,
    data: data ?? this.data,
    sortOrder: sortOrder ?? this.sortOrder,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    createdAt: createdAt ?? this.createdAt,
  );
  MessageBlock copyWithCompanion(MessageBlocksCompanion data) {
    return MessageBlock(
      id: data.id.present ? data.id.value : this.id,
      messageId: data.messageId.present ? data.messageId.value : this.messageId,
      sourceBlockId: data.sourceBlockId.present
          ? data.sourceBlockId.value
          : this.sourceBlockId,
      type: data.type.present ? data.type.value : this.type,
      status: data.status.present ? data.status.value : this.status,
      data: data.data.present ? data.data.value : this.data,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MessageBlock(')
          ..write('id: $id, ')
          ..write('messageId: $messageId, ')
          ..write('sourceBlockId: $sourceBlockId, ')
          ..write('type: $type, ')
          ..write('status: $status, ')
          ..write('data: $data, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    messageId,
    sourceBlockId,
    type,
    status,
    data,
    sortOrder,
    deletedAt,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MessageBlock &&
          other.id == this.id &&
          other.messageId == this.messageId &&
          other.sourceBlockId == this.sourceBlockId &&
          other.type == this.type &&
          other.status == this.status &&
          other.data == this.data &&
          other.sortOrder == this.sortOrder &&
          other.deletedAt == this.deletedAt &&
          other.createdAt == this.createdAt);
}

class MessageBlocksCompanion extends UpdateCompanion<MessageBlock> {
  final Value<String> id;
  final Value<String> messageId;
  final Value<String?> sourceBlockId;
  final Value<String> type;
  final Value<String> status;
  final Value<String> data;
  final Value<int> sortOrder;
  final Value<int?> deletedAt;
  final Value<int> createdAt;
  final Value<int> rowid;
  const MessageBlocksCompanion({
    this.id = const Value.absent(),
    this.messageId = const Value.absent(),
    this.sourceBlockId = const Value.absent(),
    this.type = const Value.absent(),
    this.status = const Value.absent(),
    this.data = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MessageBlocksCompanion.insert({
    required String id,
    required String messageId,
    this.sourceBlockId = const Value.absent(),
    required String type,
    this.status = const Value.absent(),
    required String data,
    this.sortOrder = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       messageId = Value(messageId),
       type = Value(type),
       data = Value(data),
       createdAt = Value(createdAt);
  static Insertable<MessageBlock> custom({
    Expression<String>? id,
    Expression<String>? messageId,
    Expression<String>? sourceBlockId,
    Expression<String>? type,
    Expression<String>? status,
    Expression<String>? data,
    Expression<int>? sortOrder,
    Expression<int>? deletedAt,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (messageId != null) 'message_id': messageId,
      if (sourceBlockId != null) 'source_block_id': sourceBlockId,
      if (type != null) 'type': type,
      if (status != null) 'status': status,
      if (data != null) 'data': data,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MessageBlocksCompanion copyWith({
    Value<String>? id,
    Value<String>? messageId,
    Value<String?>? sourceBlockId,
    Value<String>? type,
    Value<String>? status,
    Value<String>? data,
    Value<int>? sortOrder,
    Value<int?>? deletedAt,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return MessageBlocksCompanion(
      id: id ?? this.id,
      messageId: messageId ?? this.messageId,
      sourceBlockId: sourceBlockId ?? this.sourceBlockId,
      type: type ?? this.type,
      status: status ?? this.status,
      data: data ?? this.data,
      sortOrder: sortOrder ?? this.sortOrder,
      deletedAt: deletedAt ?? this.deletedAt,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (messageId.present) {
      map['message_id'] = Variable<String>(messageId.value);
    }
    if (sourceBlockId.present) {
      map['source_block_id'] = Variable<String>(sourceBlockId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (data.present) {
      map['data'] = Variable<String>(data.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MessageBlocksCompanion(')
          ..write('id: $id, ')
          ..write('messageId: $messageId, ')
          ..write('sourceBlockId: $sourceBlockId, ')
          ..write('type: $type, ')
          ..write('status: $status, ')
          ..write('data: $data, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProvidersTable extends Providers
    with TableInfo<$ProvidersTable, Provider> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProvidersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _apiBaseUrlMeta = const VerificationMeta(
    'apiBaseUrl',
  );
  @override
  late final GeneratedColumn<String> apiBaseUrl = GeneratedColumn<String>(
    'api_base_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _capabilitiesMeta = const VerificationMeta(
    'capabilities',
  );
  @override
  late final GeneratedColumn<String> capabilities = GeneratedColumn<String>(
    'capabilities',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _customConfigMeta = const VerificationMeta(
    'customConfig',
  );
  @override
  late final GeneratedColumn<String> customConfig = GeneratedColumn<String>(
    'custom_config',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _modelTypeMeta = const VerificationMeta(
    'modelType',
  );
  @override
  late final GeneratedColumn<String> modelType = GeneratedColumn<String>(
    'model_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _visibleModelsMeta = const VerificationMeta(
    'visibleModels',
  );
  @override
  late final GeneratedColumn<String> visibleModels = GeneratedColumn<String>(
    'visible_models',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _hiddenModelsMeta = const VerificationMeta(
    'hiddenModels',
  );
  @override
  late final GeneratedColumn<String> hiddenModels = GeneratedColumn<String>(
    'hidden_models',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _apiKeysMeta = const VerificationMeta(
    'apiKeys',
  );
  @override
  late final GeneratedColumn<String> apiKeys = GeneratedColumn<String>(
    'api_keys',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _conflictOfMeta = const VerificationMeta(
    'conflictOf',
  );
  @override
  late final GeneratedColumn<String> conflictOf = GeneratedColumn<String>(
    'conflict_of',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _purgeAtMeta = const VerificationMeta(
    'purgeAt',
  );
  @override
  late final GeneratedColumn<int> purgeAt = GeneratedColumn<int>(
    'purge_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    displayName,
    apiBaseUrl,
    enabled,
    capabilities,
    customConfig,
    modelType,
    visibleModels,
    hiddenModels,
    apiKeys,
    conflictOf,
    deletedAt,
    purgeAt,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'providers';
  @override
  VerificationContext validateIntegrity(
    Insertable<Provider> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('api_base_url')) {
      context.handle(
        _apiBaseUrlMeta,
        apiBaseUrl.isAcceptableOrUnknown(
          data['api_base_url']!,
          _apiBaseUrlMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_apiBaseUrlMeta);
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('capabilities')) {
      context.handle(
        _capabilitiesMeta,
        capabilities.isAcceptableOrUnknown(
          data['capabilities']!,
          _capabilitiesMeta,
        ),
      );
    }
    if (data.containsKey('custom_config')) {
      context.handle(
        _customConfigMeta,
        customConfig.isAcceptableOrUnknown(
          data['custom_config']!,
          _customConfigMeta,
        ),
      );
    }
    if (data.containsKey('model_type')) {
      context.handle(
        _modelTypeMeta,
        modelType.isAcceptableOrUnknown(data['model_type']!, _modelTypeMeta),
      );
    }
    if (data.containsKey('visible_models')) {
      context.handle(
        _visibleModelsMeta,
        visibleModels.isAcceptableOrUnknown(
          data['visible_models']!,
          _visibleModelsMeta,
        ),
      );
    }
    if (data.containsKey('hidden_models')) {
      context.handle(
        _hiddenModelsMeta,
        hiddenModels.isAcceptableOrUnknown(
          data['hidden_models']!,
          _hiddenModelsMeta,
        ),
      );
    }
    if (data.containsKey('api_keys')) {
      context.handle(
        _apiKeysMeta,
        apiKeys.isAcceptableOrUnknown(data['api_keys']!, _apiKeysMeta),
      );
    }
    if (data.containsKey('conflict_of')) {
      context.handle(
        _conflictOfMeta,
        conflictOf.isAcceptableOrUnknown(data['conflict_of']!, _conflictOfMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('purge_at')) {
      context.handle(
        _purgeAtMeta,
        purgeAt.isAcceptableOrUnknown(data['purge_at']!, _purgeAtMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Provider map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Provider(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      apiBaseUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}api_base_url'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      capabilities: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}capabilities'],
      )!,
      customConfig: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}custom_config'],
      )!,
      modelType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model_type'],
      ),
      visibleModels: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}visible_models'],
      )!,
      hiddenModels: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hidden_models'],
      )!,
      apiKeys: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}api_keys'],
      )!,
      conflictOf: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conflict_of'],
      ),
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      purgeAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}purge_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ProvidersTable createAlias(String alias) {
    return $ProvidersTable(attachedDatabase, alias);
  }
}

class Provider extends DataClass implements Insertable<Provider> {
  final String id;
  final String displayName;
  final String apiBaseUrl;
  final bool enabled;
  final String capabilities;
  final String customConfig;
  final String? modelType;
  final String visibleModels;
  final String hiddenModels;
  final String apiKeys;
  final String? conflictOf;
  final int? deletedAt;
  final int? purgeAt;
  final int createdAt;
  final int updatedAt;
  const Provider({
    required this.id,
    required this.displayName,
    required this.apiBaseUrl,
    required this.enabled,
    required this.capabilities,
    required this.customConfig,
    this.modelType,
    required this.visibleModels,
    required this.hiddenModels,
    required this.apiKeys,
    this.conflictOf,
    this.deletedAt,
    this.purgeAt,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['display_name'] = Variable<String>(displayName);
    map['api_base_url'] = Variable<String>(apiBaseUrl);
    map['enabled'] = Variable<bool>(enabled);
    map['capabilities'] = Variable<String>(capabilities);
    map['custom_config'] = Variable<String>(customConfig);
    if (!nullToAbsent || modelType != null) {
      map['model_type'] = Variable<String>(modelType);
    }
    map['visible_models'] = Variable<String>(visibleModels);
    map['hidden_models'] = Variable<String>(hiddenModels);
    map['api_keys'] = Variable<String>(apiKeys);
    if (!nullToAbsent || conflictOf != null) {
      map['conflict_of'] = Variable<String>(conflictOf);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    if (!nullToAbsent || purgeAt != null) {
      map['purge_at'] = Variable<int>(purgeAt);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  ProvidersCompanion toCompanion(bool nullToAbsent) {
    return ProvidersCompanion(
      id: Value(id),
      displayName: Value(displayName),
      apiBaseUrl: Value(apiBaseUrl),
      enabled: Value(enabled),
      capabilities: Value(capabilities),
      customConfig: Value(customConfig),
      modelType: modelType == null && nullToAbsent
          ? const Value.absent()
          : Value(modelType),
      visibleModels: Value(visibleModels),
      hiddenModels: Value(hiddenModels),
      apiKeys: Value(apiKeys),
      conflictOf: conflictOf == null && nullToAbsent
          ? const Value.absent()
          : Value(conflictOf),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      purgeAt: purgeAt == null && nullToAbsent
          ? const Value.absent()
          : Value(purgeAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Provider.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Provider(
      id: serializer.fromJson<String>(json['id']),
      displayName: serializer.fromJson<String>(json['displayName']),
      apiBaseUrl: serializer.fromJson<String>(json['apiBaseUrl']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      capabilities: serializer.fromJson<String>(json['capabilities']),
      customConfig: serializer.fromJson<String>(json['customConfig']),
      modelType: serializer.fromJson<String?>(json['modelType']),
      visibleModels: serializer.fromJson<String>(json['visibleModels']),
      hiddenModels: serializer.fromJson<String>(json['hiddenModels']),
      apiKeys: serializer.fromJson<String>(json['apiKeys']),
      conflictOf: serializer.fromJson<String?>(json['conflictOf']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      purgeAt: serializer.fromJson<int?>(json['purgeAt']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'displayName': serializer.toJson<String>(displayName),
      'apiBaseUrl': serializer.toJson<String>(apiBaseUrl),
      'enabled': serializer.toJson<bool>(enabled),
      'capabilities': serializer.toJson<String>(capabilities),
      'customConfig': serializer.toJson<String>(customConfig),
      'modelType': serializer.toJson<String?>(modelType),
      'visibleModels': serializer.toJson<String>(visibleModels),
      'hiddenModels': serializer.toJson<String>(hiddenModels),
      'apiKeys': serializer.toJson<String>(apiKeys),
      'conflictOf': serializer.toJson<String?>(conflictOf),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'purgeAt': serializer.toJson<int?>(purgeAt),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  Provider copyWith({
    String? id,
    String? displayName,
    String? apiBaseUrl,
    bool? enabled,
    String? capabilities,
    String? customConfig,
    Value<String?> modelType = const Value.absent(),
    String? visibleModels,
    String? hiddenModels,
    String? apiKeys,
    Value<String?> conflictOf = const Value.absent(),
    Value<int?> deletedAt = const Value.absent(),
    Value<int?> purgeAt = const Value.absent(),
    int? createdAt,
    int? updatedAt,
  }) => Provider(
    id: id ?? this.id,
    displayName: displayName ?? this.displayName,
    apiBaseUrl: apiBaseUrl ?? this.apiBaseUrl,
    enabled: enabled ?? this.enabled,
    capabilities: capabilities ?? this.capabilities,
    customConfig: customConfig ?? this.customConfig,
    modelType: modelType.present ? modelType.value : this.modelType,
    visibleModels: visibleModels ?? this.visibleModels,
    hiddenModels: hiddenModels ?? this.hiddenModels,
    apiKeys: apiKeys ?? this.apiKeys,
    conflictOf: conflictOf.present ? conflictOf.value : this.conflictOf,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    purgeAt: purgeAt.present ? purgeAt.value : this.purgeAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Provider copyWithCompanion(ProvidersCompanion data) {
    return Provider(
      id: data.id.present ? data.id.value : this.id,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      apiBaseUrl: data.apiBaseUrl.present
          ? data.apiBaseUrl.value
          : this.apiBaseUrl,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      capabilities: data.capabilities.present
          ? data.capabilities.value
          : this.capabilities,
      customConfig: data.customConfig.present
          ? data.customConfig.value
          : this.customConfig,
      modelType: data.modelType.present ? data.modelType.value : this.modelType,
      visibleModels: data.visibleModels.present
          ? data.visibleModels.value
          : this.visibleModels,
      hiddenModels: data.hiddenModels.present
          ? data.hiddenModels.value
          : this.hiddenModels,
      apiKeys: data.apiKeys.present ? data.apiKeys.value : this.apiKeys,
      conflictOf: data.conflictOf.present
          ? data.conflictOf.value
          : this.conflictOf,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      purgeAt: data.purgeAt.present ? data.purgeAt.value : this.purgeAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Provider(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('apiBaseUrl: $apiBaseUrl, ')
          ..write('enabled: $enabled, ')
          ..write('capabilities: $capabilities, ')
          ..write('customConfig: $customConfig, ')
          ..write('modelType: $modelType, ')
          ..write('visibleModels: $visibleModels, ')
          ..write('hiddenModels: $hiddenModels, ')
          ..write('apiKeys: $apiKeys, ')
          ..write('conflictOf: $conflictOf, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('purgeAt: $purgeAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    displayName,
    apiBaseUrl,
    enabled,
    capabilities,
    customConfig,
    modelType,
    visibleModels,
    hiddenModels,
    apiKeys,
    conflictOf,
    deletedAt,
    purgeAt,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Provider &&
          other.id == this.id &&
          other.displayName == this.displayName &&
          other.apiBaseUrl == this.apiBaseUrl &&
          other.enabled == this.enabled &&
          other.capabilities == this.capabilities &&
          other.customConfig == this.customConfig &&
          other.modelType == this.modelType &&
          other.visibleModels == this.visibleModels &&
          other.hiddenModels == this.hiddenModels &&
          other.apiKeys == this.apiKeys &&
          other.conflictOf == this.conflictOf &&
          other.deletedAt == this.deletedAt &&
          other.purgeAt == this.purgeAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ProvidersCompanion extends UpdateCompanion<Provider> {
  final Value<String> id;
  final Value<String> displayName;
  final Value<String> apiBaseUrl;
  final Value<bool> enabled;
  final Value<String> capabilities;
  final Value<String> customConfig;
  final Value<String?> modelType;
  final Value<String> visibleModels;
  final Value<String> hiddenModels;
  final Value<String> apiKeys;
  final Value<String?> conflictOf;
  final Value<int?> deletedAt;
  final Value<int?> purgeAt;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const ProvidersCompanion({
    this.id = const Value.absent(),
    this.displayName = const Value.absent(),
    this.apiBaseUrl = const Value.absent(),
    this.enabled = const Value.absent(),
    this.capabilities = const Value.absent(),
    this.customConfig = const Value.absent(),
    this.modelType = const Value.absent(),
    this.visibleModels = const Value.absent(),
    this.hiddenModels = const Value.absent(),
    this.apiKeys = const Value.absent(),
    this.conflictOf = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.purgeAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProvidersCompanion.insert({
    required String id,
    required String displayName,
    required String apiBaseUrl,
    this.enabled = const Value.absent(),
    this.capabilities = const Value.absent(),
    this.customConfig = const Value.absent(),
    this.modelType = const Value.absent(),
    this.visibleModels = const Value.absent(),
    this.hiddenModels = const Value.absent(),
    this.apiKeys = const Value.absent(),
    this.conflictOf = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.purgeAt = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       displayName = Value(displayName),
       apiBaseUrl = Value(apiBaseUrl),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Provider> custom({
    Expression<String>? id,
    Expression<String>? displayName,
    Expression<String>? apiBaseUrl,
    Expression<bool>? enabled,
    Expression<String>? capabilities,
    Expression<String>? customConfig,
    Expression<String>? modelType,
    Expression<String>? visibleModels,
    Expression<String>? hiddenModels,
    Expression<String>? apiKeys,
    Expression<String>? conflictOf,
    Expression<int>? deletedAt,
    Expression<int>? purgeAt,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (displayName != null) 'display_name': displayName,
      if (apiBaseUrl != null) 'api_base_url': apiBaseUrl,
      if (enabled != null) 'enabled': enabled,
      if (capabilities != null) 'capabilities': capabilities,
      if (customConfig != null) 'custom_config': customConfig,
      if (modelType != null) 'model_type': modelType,
      if (visibleModels != null) 'visible_models': visibleModels,
      if (hiddenModels != null) 'hidden_models': hiddenModels,
      if (apiKeys != null) 'api_keys': apiKeys,
      if (conflictOf != null) 'conflict_of': conflictOf,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (purgeAt != null) 'purge_at': purgeAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProvidersCompanion copyWith({
    Value<String>? id,
    Value<String>? displayName,
    Value<String>? apiBaseUrl,
    Value<bool>? enabled,
    Value<String>? capabilities,
    Value<String>? customConfig,
    Value<String?>? modelType,
    Value<String>? visibleModels,
    Value<String>? hiddenModels,
    Value<String>? apiKeys,
    Value<String?>? conflictOf,
    Value<int?>? deletedAt,
    Value<int?>? purgeAt,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return ProvidersCompanion(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      apiBaseUrl: apiBaseUrl ?? this.apiBaseUrl,
      enabled: enabled ?? this.enabled,
      capabilities: capabilities ?? this.capabilities,
      customConfig: customConfig ?? this.customConfig,
      modelType: modelType ?? this.modelType,
      visibleModels: visibleModels ?? this.visibleModels,
      hiddenModels: hiddenModels ?? this.hiddenModels,
      apiKeys: apiKeys ?? this.apiKeys,
      conflictOf: conflictOf ?? this.conflictOf,
      deletedAt: deletedAt ?? this.deletedAt,
      purgeAt: purgeAt ?? this.purgeAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (apiBaseUrl.present) {
      map['api_base_url'] = Variable<String>(apiBaseUrl.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (capabilities.present) {
      map['capabilities'] = Variable<String>(capabilities.value);
    }
    if (customConfig.present) {
      map['custom_config'] = Variable<String>(customConfig.value);
    }
    if (modelType.present) {
      map['model_type'] = Variable<String>(modelType.value);
    }
    if (visibleModels.present) {
      map['visible_models'] = Variable<String>(visibleModels.value);
    }
    if (hiddenModels.present) {
      map['hidden_models'] = Variable<String>(hiddenModels.value);
    }
    if (apiKeys.present) {
      map['api_keys'] = Variable<String>(apiKeys.value);
    }
    if (conflictOf.present) {
      map['conflict_of'] = Variable<String>(conflictOf.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (purgeAt.present) {
      map['purge_at'] = Variable<int>(purgeAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProvidersCompanion(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('apiBaseUrl: $apiBaseUrl, ')
          ..write('enabled: $enabled, ')
          ..write('capabilities: $capabilities, ')
          ..write('customConfig: $customConfig, ')
          ..write('modelType: $modelType, ')
          ..write('visibleModels: $visibleModels, ')
          ..write('hiddenModels: $hiddenModels, ')
          ..write('apiKeys: $apiKeys, ')
          ..write('conflictOf: $conflictOf, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('purgeAt: $purgeAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GroupMembersTable extends GroupMembers
    with TableInfo<$GroupMembersTable, GroupMember> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GroupMembersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _characterIdMeta = const VerificationMeta(
    'characterId',
  );
  @override
  late final GeneratedColumn<String> characterId = GeneratedColumn<String>(
    'character_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _talkativenessMeta = const VerificationMeta(
    'talkativeness',
  );
  @override
  late final GeneratedColumn<double> talkativeness = GeneratedColumn<double>(
    'talkativeness',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.5),
  );
  static const VerificationMeta _cooldownSecondsMeta = const VerificationMeta(
    'cooldownSeconds',
  );
  @override
  late final GeneratedColumn<int> cooldownSeconds = GeneratedColumn<int>(
    'cooldown_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _mutedMeta = const VerificationMeta('muted');
  @override
  late final GeneratedColumn<bool> muted = GeneratedColumn<bool>(
    'muted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("muted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _groupNicknameMeta = const VerificationMeta(
    'groupNickname',
  );
  @override
  late final GeneratedColumn<String> groupNickname = GeneratedColumn<String>(
    'group_nickname',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activityRatesJsonMeta = const VerificationMeta(
    'activityRatesJson',
  );
  @override
  late final GeneratedColumn<String> activityRatesJson =
      GeneratedColumn<String>(
        'activity_rates_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _isUserRoleMeta = const VerificationMeta(
    'isUserRole',
  );
  @override
  late final GeneratedColumn<bool> isUserRole = GeneratedColumn<bool>(
    'is_user_role',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_user_role" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    groupId,
    characterId,
    sortOrder,
    talkativeness,
    cooldownSeconds,
    muted,
    groupNickname,
    activityRatesJson,
    isUserRole,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'group_members';
  @override
  VerificationContext validateIntegrity(
    Insertable<GroupMember> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('character_id')) {
      context.handle(
        _characterIdMeta,
        characterId.isAcceptableOrUnknown(
          data['character_id']!,
          _characterIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_characterIdMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('talkativeness')) {
      context.handle(
        _talkativenessMeta,
        talkativeness.isAcceptableOrUnknown(
          data['talkativeness']!,
          _talkativenessMeta,
        ),
      );
    }
    if (data.containsKey('cooldown_seconds')) {
      context.handle(
        _cooldownSecondsMeta,
        cooldownSeconds.isAcceptableOrUnknown(
          data['cooldown_seconds']!,
          _cooldownSecondsMeta,
        ),
      );
    }
    if (data.containsKey('muted')) {
      context.handle(
        _mutedMeta,
        muted.isAcceptableOrUnknown(data['muted']!, _mutedMeta),
      );
    }
    if (data.containsKey('group_nickname')) {
      context.handle(
        _groupNicknameMeta,
        groupNickname.isAcceptableOrUnknown(
          data['group_nickname']!,
          _groupNicknameMeta,
        ),
      );
    }
    if (data.containsKey('activity_rates_json')) {
      context.handle(
        _activityRatesJsonMeta,
        activityRatesJson.isAcceptableOrUnknown(
          data['activity_rates_json']!,
          _activityRatesJsonMeta,
        ),
      );
    }
    if (data.containsKey('is_user_role')) {
      context.handle(
        _isUserRoleMeta,
        isUserRole.isAcceptableOrUnknown(
          data['is_user_role']!,
          _isUserRoleMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {groupId, characterId};
  @override
  GroupMember map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GroupMember(
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      characterId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}character_id'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      talkativeness: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}talkativeness'],
      )!,
      cooldownSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cooldown_seconds'],
      )!,
      muted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}muted'],
      )!,
      groupNickname: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_nickname'],
      ),
      activityRatesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity_rates_json'],
      ),
      isUserRole: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_user_role'],
      )!,
    );
  }

  @override
  $GroupMembersTable createAlias(String alias) {
    return $GroupMembersTable(attachedDatabase, alias);
  }
}

class GroupMember extends DataClass implements Insertable<GroupMember> {
  final String groupId;
  final String characterId;
  final int sortOrder;
  final double talkativeness;
  final int cooldownSeconds;
  final bool muted;
  final String? groupNickname;
  final String? activityRatesJson;
  final bool isUserRole;
  const GroupMember({
    required this.groupId,
    required this.characterId,
    required this.sortOrder,
    required this.talkativeness,
    required this.cooldownSeconds,
    required this.muted,
    this.groupNickname,
    this.activityRatesJson,
    required this.isUserRole,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['group_id'] = Variable<String>(groupId);
    map['character_id'] = Variable<String>(characterId);
    map['sort_order'] = Variable<int>(sortOrder);
    map['talkativeness'] = Variable<double>(talkativeness);
    map['cooldown_seconds'] = Variable<int>(cooldownSeconds);
    map['muted'] = Variable<bool>(muted);
    if (!nullToAbsent || groupNickname != null) {
      map['group_nickname'] = Variable<String>(groupNickname);
    }
    if (!nullToAbsent || activityRatesJson != null) {
      map['activity_rates_json'] = Variable<String>(activityRatesJson);
    }
    map['is_user_role'] = Variable<bool>(isUserRole);
    return map;
  }

  GroupMembersCompanion toCompanion(bool nullToAbsent) {
    return GroupMembersCompanion(
      groupId: Value(groupId),
      characterId: Value(characterId),
      sortOrder: Value(sortOrder),
      talkativeness: Value(talkativeness),
      cooldownSeconds: Value(cooldownSeconds),
      muted: Value(muted),
      groupNickname: groupNickname == null && nullToAbsent
          ? const Value.absent()
          : Value(groupNickname),
      activityRatesJson: activityRatesJson == null && nullToAbsent
          ? const Value.absent()
          : Value(activityRatesJson),
      isUserRole: Value(isUserRole),
    );
  }

  factory GroupMember.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GroupMember(
      groupId: serializer.fromJson<String>(json['groupId']),
      characterId: serializer.fromJson<String>(json['characterId']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      talkativeness: serializer.fromJson<double>(json['talkativeness']),
      cooldownSeconds: serializer.fromJson<int>(json['cooldownSeconds']),
      muted: serializer.fromJson<bool>(json['muted']),
      groupNickname: serializer.fromJson<String?>(json['groupNickname']),
      activityRatesJson: serializer.fromJson<String?>(
        json['activityRatesJson'],
      ),
      isUserRole: serializer.fromJson<bool>(json['isUserRole']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'groupId': serializer.toJson<String>(groupId),
      'characterId': serializer.toJson<String>(characterId),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'talkativeness': serializer.toJson<double>(talkativeness),
      'cooldownSeconds': serializer.toJson<int>(cooldownSeconds),
      'muted': serializer.toJson<bool>(muted),
      'groupNickname': serializer.toJson<String?>(groupNickname),
      'activityRatesJson': serializer.toJson<String?>(activityRatesJson),
      'isUserRole': serializer.toJson<bool>(isUserRole),
    };
  }

  GroupMember copyWith({
    String? groupId,
    String? characterId,
    int? sortOrder,
    double? talkativeness,
    int? cooldownSeconds,
    bool? muted,
    Value<String?> groupNickname = const Value.absent(),
    Value<String?> activityRatesJson = const Value.absent(),
    bool? isUserRole,
  }) => GroupMember(
    groupId: groupId ?? this.groupId,
    characterId: characterId ?? this.characterId,
    sortOrder: sortOrder ?? this.sortOrder,
    talkativeness: talkativeness ?? this.talkativeness,
    cooldownSeconds: cooldownSeconds ?? this.cooldownSeconds,
    muted: muted ?? this.muted,
    groupNickname: groupNickname.present
        ? groupNickname.value
        : this.groupNickname,
    activityRatesJson: activityRatesJson.present
        ? activityRatesJson.value
        : this.activityRatesJson,
    isUserRole: isUserRole ?? this.isUserRole,
  );
  GroupMember copyWithCompanion(GroupMembersCompanion data) {
    return GroupMember(
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      characterId: data.characterId.present
          ? data.characterId.value
          : this.characterId,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      talkativeness: data.talkativeness.present
          ? data.talkativeness.value
          : this.talkativeness,
      cooldownSeconds: data.cooldownSeconds.present
          ? data.cooldownSeconds.value
          : this.cooldownSeconds,
      muted: data.muted.present ? data.muted.value : this.muted,
      groupNickname: data.groupNickname.present
          ? data.groupNickname.value
          : this.groupNickname,
      activityRatesJson: data.activityRatesJson.present
          ? data.activityRatesJson.value
          : this.activityRatesJson,
      isUserRole: data.isUserRole.present
          ? data.isUserRole.value
          : this.isUserRole,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GroupMember(')
          ..write('groupId: $groupId, ')
          ..write('characterId: $characterId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('talkativeness: $talkativeness, ')
          ..write('cooldownSeconds: $cooldownSeconds, ')
          ..write('muted: $muted, ')
          ..write('groupNickname: $groupNickname, ')
          ..write('activityRatesJson: $activityRatesJson, ')
          ..write('isUserRole: $isUserRole')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    groupId,
    characterId,
    sortOrder,
    talkativeness,
    cooldownSeconds,
    muted,
    groupNickname,
    activityRatesJson,
    isUserRole,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GroupMember &&
          other.groupId == this.groupId &&
          other.characterId == this.characterId &&
          other.sortOrder == this.sortOrder &&
          other.talkativeness == this.talkativeness &&
          other.cooldownSeconds == this.cooldownSeconds &&
          other.muted == this.muted &&
          other.groupNickname == this.groupNickname &&
          other.activityRatesJson == this.activityRatesJson &&
          other.isUserRole == this.isUserRole);
}

class GroupMembersCompanion extends UpdateCompanion<GroupMember> {
  final Value<String> groupId;
  final Value<String> characterId;
  final Value<int> sortOrder;
  final Value<double> talkativeness;
  final Value<int> cooldownSeconds;
  final Value<bool> muted;
  final Value<String?> groupNickname;
  final Value<String?> activityRatesJson;
  final Value<bool> isUserRole;
  final Value<int> rowid;
  const GroupMembersCompanion({
    this.groupId = const Value.absent(),
    this.characterId = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.talkativeness = const Value.absent(),
    this.cooldownSeconds = const Value.absent(),
    this.muted = const Value.absent(),
    this.groupNickname = const Value.absent(),
    this.activityRatesJson = const Value.absent(),
    this.isUserRole = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GroupMembersCompanion.insert({
    required String groupId,
    required String characterId,
    this.sortOrder = const Value.absent(),
    this.talkativeness = const Value.absent(),
    this.cooldownSeconds = const Value.absent(),
    this.muted = const Value.absent(),
    this.groupNickname = const Value.absent(),
    this.activityRatesJson = const Value.absent(),
    this.isUserRole = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : groupId = Value(groupId),
       characterId = Value(characterId);
  static Insertable<GroupMember> custom({
    Expression<String>? groupId,
    Expression<String>? characterId,
    Expression<int>? sortOrder,
    Expression<double>? talkativeness,
    Expression<int>? cooldownSeconds,
    Expression<bool>? muted,
    Expression<String>? groupNickname,
    Expression<String>? activityRatesJson,
    Expression<bool>? isUserRole,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (groupId != null) 'group_id': groupId,
      if (characterId != null) 'character_id': characterId,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (talkativeness != null) 'talkativeness': talkativeness,
      if (cooldownSeconds != null) 'cooldown_seconds': cooldownSeconds,
      if (muted != null) 'muted': muted,
      if (groupNickname != null) 'group_nickname': groupNickname,
      if (activityRatesJson != null) 'activity_rates_json': activityRatesJson,
      if (isUserRole != null) 'is_user_role': isUserRole,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GroupMembersCompanion copyWith({
    Value<String>? groupId,
    Value<String>? characterId,
    Value<int>? sortOrder,
    Value<double>? talkativeness,
    Value<int>? cooldownSeconds,
    Value<bool>? muted,
    Value<String?>? groupNickname,
    Value<String?>? activityRatesJson,
    Value<bool>? isUserRole,
    Value<int>? rowid,
  }) {
    return GroupMembersCompanion(
      groupId: groupId ?? this.groupId,
      characterId: characterId ?? this.characterId,
      sortOrder: sortOrder ?? this.sortOrder,
      talkativeness: talkativeness ?? this.talkativeness,
      cooldownSeconds: cooldownSeconds ?? this.cooldownSeconds,
      muted: muted ?? this.muted,
      groupNickname: groupNickname ?? this.groupNickname,
      activityRatesJson: activityRatesJson ?? this.activityRatesJson,
      isUserRole: isUserRole ?? this.isUserRole,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (characterId.present) {
      map['character_id'] = Variable<String>(characterId.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (talkativeness.present) {
      map['talkativeness'] = Variable<double>(talkativeness.value);
    }
    if (cooldownSeconds.present) {
      map['cooldown_seconds'] = Variable<int>(cooldownSeconds.value);
    }
    if (muted.present) {
      map['muted'] = Variable<bool>(muted.value);
    }
    if (groupNickname.present) {
      map['group_nickname'] = Variable<String>(groupNickname.value);
    }
    if (activityRatesJson.present) {
      map['activity_rates_json'] = Variable<String>(activityRatesJson.value);
    }
    if (isUserRole.present) {
      map['is_user_role'] = Variable<bool>(isUserRole.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GroupMembersCompanion(')
          ..write('groupId: $groupId, ')
          ..write('characterId: $characterId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('talkativeness: $talkativeness, ')
          ..write('cooldownSeconds: $cooldownSeconds, ')
          ..write('muted: $muted, ')
          ..write('groupNickname: $groupNickname, ')
          ..write('activityRatesJson: $activityRatesJson, ')
          ..write('isUserRole: $isUserRole, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ConversationsTable conversations = $ConversationsTable(this);
  late final $MessagesTable messages = $MessagesTable(this);
  late final $MessageProjectionMappingsTable messageProjectionMappings =
      $MessageProjectionMappingsTable(this);
  late final $MessageBlocksTable messageBlocks = $MessageBlocksTable(this);
  late final $ProvidersTable providers = $ProvidersTable(this);
  late final $GroupMembersTable groupMembers = $GroupMembersTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    conversations,
    messages,
    messageProjectionMappings,
    messageBlocks,
    providers,
    groupMembers,
  ];
}

typedef $$ConversationsTableCreateCompanionBuilder =
    ConversationsCompanion Function({
      required String id,
      required String title,
      required String displayName,
      Value<String?> avatarUrl,
      Value<String?> characterImage,
      Value<String?> chatBackgroundImage,
      Value<double?> chatBackgroundMaskOpacity,
      Value<double?> chatBackgroundBlurSigma,
      Value<String?> chatBackgroundFraming,
      Value<String?> blurredBackground,
      Value<String?> selfAddress,
      Value<String?> addressUser,
      Value<String?> voiceFile,
      Value<String> personaPrompt,
      Value<String?> defaultProvider,
      Value<String?> sessionProvider,
      Value<bool> isPinned,
      Value<bool> isHidden,
      Value<bool> isFavorite,
      Value<bool> isMuted,
      Value<bool> notificationSound,
      Value<String?> enabledPlugins,
      Value<String?> recipeId,
      Value<String?> thinkingLevels,
      Value<String?> chatDisplayStyle,
      Value<double?> imagePreviewScale,
      Value<bool?> expandAudioText,
      Value<bool?> hideUserAvatar,
      Value<bool?> chunkEnabled,
      Value<bool?> filterPunctuation,
      Value<String?> chunkPunctuationSetId,
      Value<String?> agentMode,
      Value<String> kind,
      Value<String?> groupSettingsJson,
      Value<String?> lastMessage,
      Value<int?> lastMessageTime,
      Value<int> unreadCount,
      Value<String?> parentConversationId,
      Value<String?> forkFromMessageId,
      Value<String?> conflictOf,
      Value<String?> contextStartMessageId,
      Value<int?> deletedAt,
      Value<int?> purgeAt,
      required int createdAt,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$ConversationsTableUpdateCompanionBuilder =
    ConversationsCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String> displayName,
      Value<String?> avatarUrl,
      Value<String?> characterImage,
      Value<String?> chatBackgroundImage,
      Value<double?> chatBackgroundMaskOpacity,
      Value<double?> chatBackgroundBlurSigma,
      Value<String?> chatBackgroundFraming,
      Value<String?> blurredBackground,
      Value<String?> selfAddress,
      Value<String?> addressUser,
      Value<String?> voiceFile,
      Value<String> personaPrompt,
      Value<String?> defaultProvider,
      Value<String?> sessionProvider,
      Value<bool> isPinned,
      Value<bool> isHidden,
      Value<bool> isFavorite,
      Value<bool> isMuted,
      Value<bool> notificationSound,
      Value<String?> enabledPlugins,
      Value<String?> recipeId,
      Value<String?> thinkingLevels,
      Value<String?> chatDisplayStyle,
      Value<double?> imagePreviewScale,
      Value<bool?> expandAudioText,
      Value<bool?> hideUserAvatar,
      Value<bool?> chunkEnabled,
      Value<bool?> filterPunctuation,
      Value<String?> chunkPunctuationSetId,
      Value<String?> agentMode,
      Value<String> kind,
      Value<String?> groupSettingsJson,
      Value<String?> lastMessage,
      Value<int?> lastMessageTime,
      Value<int> unreadCount,
      Value<String?> parentConversationId,
      Value<String?> forkFromMessageId,
      Value<String?> conflictOf,
      Value<String?> contextStartMessageId,
      Value<int?> deletedAt,
      Value<int?> purgeAt,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> rowid,
    });

final class $$ConversationsTableReferences
    extends BaseReferences<_$AppDatabase, $ConversationsTable, Conversation> {
  $$ConversationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$MessagesTable, List<Message>> _messagesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.messages,
    aliasName: 'conversations__id__messages__conversation_id',
  );

  $$MessagesTableProcessedTableManager get messagesRefs {
    final manager = $$MessagesTableTableManager(
      $_db,
      $_db.messages,
    ).filter((f) => f.conversationId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_messagesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $MessageProjectionMappingsTable,
    List<MessageProjectionMapping>
  >
  _messageProjectionMappingsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.messageProjectionMappings,
        aliasName:
            'conversations__id__message_projection_mappings__conversation_id',
      );

  $$MessageProjectionMappingsTableProcessedTableManager
  get messageProjectionMappingsRefs {
    final manager = $$MessageProjectionMappingsTableTableManager(
      $_db,
      $_db.messageProjectionMappings,
    ).filter((f) => f.conversationId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _messageProjectionMappingsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ConversationsTableFilterComposer
    extends Composer<_$AppDatabase, $ConversationsTable> {
  $$ConversationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatarUrl => $composableBuilder(
    column: $table.avatarUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get characterImage => $composableBuilder(
    column: $table.characterImage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chatBackgroundImage => $composableBuilder(
    column: $table.chatBackgroundImage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get chatBackgroundMaskOpacity => $composableBuilder(
    column: $table.chatBackgroundMaskOpacity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get chatBackgroundBlurSigma => $composableBuilder(
    column: $table.chatBackgroundBlurSigma,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chatBackgroundFraming => $composableBuilder(
    column: $table.chatBackgroundFraming,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get blurredBackground => $composableBuilder(
    column: $table.blurredBackground,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get selfAddress => $composableBuilder(
    column: $table.selfAddress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get addressUser => $composableBuilder(
    column: $table.addressUser,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get voiceFile => $composableBuilder(
    column: $table.voiceFile,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get personaPrompt => $composableBuilder(
    column: $table.personaPrompt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defaultProvider => $composableBuilder(
    column: $table.defaultProvider,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sessionProvider => $composableBuilder(
    column: $table.sessionProvider,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPinned => $composableBuilder(
    column: $table.isPinned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isHidden => $composableBuilder(
    column: $table.isHidden,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isMuted => $composableBuilder(
    column: $table.isMuted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get notificationSound => $composableBuilder(
    column: $table.notificationSound,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get enabledPlugins => $composableBuilder(
    column: $table.enabledPlugins,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recipeId => $composableBuilder(
    column: $table.recipeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get thinkingLevels => $composableBuilder(
    column: $table.thinkingLevels,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chatDisplayStyle => $composableBuilder(
    column: $table.chatDisplayStyle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get imagePreviewScale => $composableBuilder(
    column: $table.imagePreviewScale,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get expandAudioText => $composableBuilder(
    column: $table.expandAudioText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hideUserAvatar => $composableBuilder(
    column: $table.hideUserAvatar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get chunkEnabled => $composableBuilder(
    column: $table.chunkEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get filterPunctuation => $composableBuilder(
    column: $table.filterPunctuation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chunkPunctuationSetId => $composableBuilder(
    column: $table.chunkPunctuationSetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get agentMode => $composableBuilder(
    column: $table.agentMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groupSettingsJson => $composableBuilder(
    column: $table.groupSettingsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastMessage => $composableBuilder(
    column: $table.lastMessage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastMessageTime => $composableBuilder(
    column: $table.lastMessageTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unreadCount => $composableBuilder(
    column: $table.unreadCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get parentConversationId => $composableBuilder(
    column: $table.parentConversationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get forkFromMessageId => $composableBuilder(
    column: $table.forkFromMessageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get conflictOf => $composableBuilder(
    column: $table.conflictOf,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contextStartMessageId => $composableBuilder(
    column: $table.contextStartMessageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get purgeAt => $composableBuilder(
    column: $table.purgeAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> messagesRefs(
    Expression<bool> Function($$MessagesTableFilterComposer f) f,
  ) {
    final $$MessagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.messages,
      getReferencedColumn: (t) => t.conversationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessagesTableFilterComposer(
            $db: $db,
            $table: $db.messages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> messageProjectionMappingsRefs(
    Expression<bool> Function($$MessageProjectionMappingsTableFilterComposer f)
    f,
  ) {
    final $$MessageProjectionMappingsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.messageProjectionMappings,
          getReferencedColumn: (t) => t.conversationId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MessageProjectionMappingsTableFilterComposer(
                $db: $db,
                $table: $db.messageProjectionMappings,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ConversationsTableOrderingComposer
    extends Composer<_$AppDatabase, $ConversationsTable> {
  $$ConversationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatarUrl => $composableBuilder(
    column: $table.avatarUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get characterImage => $composableBuilder(
    column: $table.characterImage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chatBackgroundImage => $composableBuilder(
    column: $table.chatBackgroundImage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get chatBackgroundMaskOpacity => $composableBuilder(
    column: $table.chatBackgroundMaskOpacity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get chatBackgroundBlurSigma => $composableBuilder(
    column: $table.chatBackgroundBlurSigma,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chatBackgroundFraming => $composableBuilder(
    column: $table.chatBackgroundFraming,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get blurredBackground => $composableBuilder(
    column: $table.blurredBackground,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get selfAddress => $composableBuilder(
    column: $table.selfAddress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get addressUser => $composableBuilder(
    column: $table.addressUser,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get voiceFile => $composableBuilder(
    column: $table.voiceFile,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get personaPrompt => $composableBuilder(
    column: $table.personaPrompt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultProvider => $composableBuilder(
    column: $table.defaultProvider,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sessionProvider => $composableBuilder(
    column: $table.sessionProvider,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPinned => $composableBuilder(
    column: $table.isPinned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isHidden => $composableBuilder(
    column: $table.isHidden,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isMuted => $composableBuilder(
    column: $table.isMuted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get notificationSound => $composableBuilder(
    column: $table.notificationSound,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get enabledPlugins => $composableBuilder(
    column: $table.enabledPlugins,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recipeId => $composableBuilder(
    column: $table.recipeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get thinkingLevels => $composableBuilder(
    column: $table.thinkingLevels,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chatDisplayStyle => $composableBuilder(
    column: $table.chatDisplayStyle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get imagePreviewScale => $composableBuilder(
    column: $table.imagePreviewScale,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get expandAudioText => $composableBuilder(
    column: $table.expandAudioText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hideUserAvatar => $composableBuilder(
    column: $table.hideUserAvatar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get chunkEnabled => $composableBuilder(
    column: $table.chunkEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get filterPunctuation => $composableBuilder(
    column: $table.filterPunctuation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chunkPunctuationSetId => $composableBuilder(
    column: $table.chunkPunctuationSetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get agentMode => $composableBuilder(
    column: $table.agentMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupSettingsJson => $composableBuilder(
    column: $table.groupSettingsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastMessage => $composableBuilder(
    column: $table.lastMessage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastMessageTime => $composableBuilder(
    column: $table.lastMessageTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unreadCount => $composableBuilder(
    column: $table.unreadCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parentConversationId => $composableBuilder(
    column: $table.parentConversationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get forkFromMessageId => $composableBuilder(
    column: $table.forkFromMessageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get conflictOf => $composableBuilder(
    column: $table.conflictOf,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contextStartMessageId => $composableBuilder(
    column: $table.contextStartMessageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get purgeAt => $composableBuilder(
    column: $table.purgeAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ConversationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ConversationsTable> {
  $$ConversationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get avatarUrl =>
      $composableBuilder(column: $table.avatarUrl, builder: (column) => column);

  GeneratedColumn<String> get characterImage => $composableBuilder(
    column: $table.characterImage,
    builder: (column) => column,
  );

  GeneratedColumn<String> get chatBackgroundImage => $composableBuilder(
    column: $table.chatBackgroundImage,
    builder: (column) => column,
  );

  GeneratedColumn<double> get chatBackgroundMaskOpacity => $composableBuilder(
    column: $table.chatBackgroundMaskOpacity,
    builder: (column) => column,
  );

  GeneratedColumn<double> get chatBackgroundBlurSigma => $composableBuilder(
    column: $table.chatBackgroundBlurSigma,
    builder: (column) => column,
  );

  GeneratedColumn<String> get chatBackgroundFraming => $composableBuilder(
    column: $table.chatBackgroundFraming,
    builder: (column) => column,
  );

  GeneratedColumn<String> get blurredBackground => $composableBuilder(
    column: $table.blurredBackground,
    builder: (column) => column,
  );

  GeneratedColumn<String> get selfAddress => $composableBuilder(
    column: $table.selfAddress,
    builder: (column) => column,
  );

  GeneratedColumn<String> get addressUser => $composableBuilder(
    column: $table.addressUser,
    builder: (column) => column,
  );

  GeneratedColumn<String> get voiceFile =>
      $composableBuilder(column: $table.voiceFile, builder: (column) => column);

  GeneratedColumn<String> get personaPrompt => $composableBuilder(
    column: $table.personaPrompt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get defaultProvider => $composableBuilder(
    column: $table.defaultProvider,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sessionProvider => $composableBuilder(
    column: $table.sessionProvider,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isPinned =>
      $composableBuilder(column: $table.isPinned, builder: (column) => column);

  GeneratedColumn<bool> get isHidden =>
      $composableBuilder(column: $table.isHidden, builder: (column) => column);

  GeneratedColumn<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isMuted =>
      $composableBuilder(column: $table.isMuted, builder: (column) => column);

  GeneratedColumn<bool> get notificationSound => $composableBuilder(
    column: $table.notificationSound,
    builder: (column) => column,
  );

  GeneratedColumn<String> get enabledPlugins => $composableBuilder(
    column: $table.enabledPlugins,
    builder: (column) => column,
  );

  GeneratedColumn<String> get recipeId =>
      $composableBuilder(column: $table.recipeId, builder: (column) => column);

  GeneratedColumn<String> get thinkingLevels => $composableBuilder(
    column: $table.thinkingLevels,
    builder: (column) => column,
  );

  GeneratedColumn<String> get chatDisplayStyle => $composableBuilder(
    column: $table.chatDisplayStyle,
    builder: (column) => column,
  );

  GeneratedColumn<double> get imagePreviewScale => $composableBuilder(
    column: $table.imagePreviewScale,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get expandAudioText => $composableBuilder(
    column: $table.expandAudioText,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get hideUserAvatar => $composableBuilder(
    column: $table.hideUserAvatar,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get chunkEnabled => $composableBuilder(
    column: $table.chunkEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get filterPunctuation => $composableBuilder(
    column: $table.filterPunctuation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get chunkPunctuationSetId => $composableBuilder(
    column: $table.chunkPunctuationSetId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get agentMode =>
      $composableBuilder(column: $table.agentMode, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get groupSettingsJson => $composableBuilder(
    column: $table.groupSettingsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastMessage => $composableBuilder(
    column: $table.lastMessage,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastMessageTime => $composableBuilder(
    column: $table.lastMessageTime,
    builder: (column) => column,
  );

  GeneratedColumn<int> get unreadCount => $composableBuilder(
    column: $table.unreadCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get parentConversationId => $composableBuilder(
    column: $table.parentConversationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get forkFromMessageId => $composableBuilder(
    column: $table.forkFromMessageId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get conflictOf => $composableBuilder(
    column: $table.conflictOf,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contextStartMessageId => $composableBuilder(
    column: $table.contextStartMessageId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get purgeAt =>
      $composableBuilder(column: $table.purgeAt, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> messagesRefs<T extends Object>(
    Expression<T> Function($$MessagesTableAnnotationComposer a) f,
  ) {
    final $$MessagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.messages,
      getReferencedColumn: (t) => t.conversationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessagesTableAnnotationComposer(
            $db: $db,
            $table: $db.messages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> messageProjectionMappingsRefs<T extends Object>(
    Expression<T> Function($$MessageProjectionMappingsTableAnnotationComposer a)
    f,
  ) {
    final $$MessageProjectionMappingsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.messageProjectionMappings,
          getReferencedColumn: (t) => t.conversationId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MessageProjectionMappingsTableAnnotationComposer(
                $db: $db,
                $table: $db.messageProjectionMappings,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ConversationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ConversationsTable,
          Conversation,
          $$ConversationsTableFilterComposer,
          $$ConversationsTableOrderingComposer,
          $$ConversationsTableAnnotationComposer,
          $$ConversationsTableCreateCompanionBuilder,
          $$ConversationsTableUpdateCompanionBuilder,
          (Conversation, $$ConversationsTableReferences),
          Conversation,
          PrefetchHooks Function({
            bool messagesRefs,
            bool messageProjectionMappingsRefs,
          })
        > {
  $$ConversationsTableTableManager(_$AppDatabase db, $ConversationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConversationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ConversationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ConversationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String?> avatarUrl = const Value.absent(),
                Value<String?> characterImage = const Value.absent(),
                Value<String?> chatBackgroundImage = const Value.absent(),
                Value<double?> chatBackgroundMaskOpacity = const Value.absent(),
                Value<double?> chatBackgroundBlurSigma = const Value.absent(),
                Value<String?> chatBackgroundFraming = const Value.absent(),
                Value<String?> blurredBackground = const Value.absent(),
                Value<String?> selfAddress = const Value.absent(),
                Value<String?> addressUser = const Value.absent(),
                Value<String?> voiceFile = const Value.absent(),
                Value<String> personaPrompt = const Value.absent(),
                Value<String?> defaultProvider = const Value.absent(),
                Value<String?> sessionProvider = const Value.absent(),
                Value<bool> isPinned = const Value.absent(),
                Value<bool> isHidden = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<bool> isMuted = const Value.absent(),
                Value<bool> notificationSound = const Value.absent(),
                Value<String?> enabledPlugins = const Value.absent(),
                Value<String?> recipeId = const Value.absent(),
                Value<String?> thinkingLevels = const Value.absent(),
                Value<String?> chatDisplayStyle = const Value.absent(),
                Value<double?> imagePreviewScale = const Value.absent(),
                Value<bool?> expandAudioText = const Value.absent(),
                Value<bool?> hideUserAvatar = const Value.absent(),
                Value<bool?> chunkEnabled = const Value.absent(),
                Value<bool?> filterPunctuation = const Value.absent(),
                Value<String?> chunkPunctuationSetId = const Value.absent(),
                Value<String?> agentMode = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String?> groupSettingsJson = const Value.absent(),
                Value<String?> lastMessage = const Value.absent(),
                Value<int?> lastMessageTime = const Value.absent(),
                Value<int> unreadCount = const Value.absent(),
                Value<String?> parentConversationId = const Value.absent(),
                Value<String?> forkFromMessageId = const Value.absent(),
                Value<String?> conflictOf = const Value.absent(),
                Value<String?> contextStartMessageId = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int?> purgeAt = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConversationsCompanion(
                id: id,
                title: title,
                displayName: displayName,
                avatarUrl: avatarUrl,
                characterImage: characterImage,
                chatBackgroundImage: chatBackgroundImage,
                chatBackgroundMaskOpacity: chatBackgroundMaskOpacity,
                chatBackgroundBlurSigma: chatBackgroundBlurSigma,
                chatBackgroundFraming: chatBackgroundFraming,
                blurredBackground: blurredBackground,
                selfAddress: selfAddress,
                addressUser: addressUser,
                voiceFile: voiceFile,
                personaPrompt: personaPrompt,
                defaultProvider: defaultProvider,
                sessionProvider: sessionProvider,
                isPinned: isPinned,
                isHidden: isHidden,
                isFavorite: isFavorite,
                isMuted: isMuted,
                notificationSound: notificationSound,
                enabledPlugins: enabledPlugins,
                recipeId: recipeId,
                thinkingLevels: thinkingLevels,
                chatDisplayStyle: chatDisplayStyle,
                imagePreviewScale: imagePreviewScale,
                expandAudioText: expandAudioText,
                hideUserAvatar: hideUserAvatar,
                chunkEnabled: chunkEnabled,
                filterPunctuation: filterPunctuation,
                chunkPunctuationSetId: chunkPunctuationSetId,
                agentMode: agentMode,
                kind: kind,
                groupSettingsJson: groupSettingsJson,
                lastMessage: lastMessage,
                lastMessageTime: lastMessageTime,
                unreadCount: unreadCount,
                parentConversationId: parentConversationId,
                forkFromMessageId: forkFromMessageId,
                conflictOf: conflictOf,
                contextStartMessageId: contextStartMessageId,
                deletedAt: deletedAt,
                purgeAt: purgeAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required String displayName,
                Value<String?> avatarUrl = const Value.absent(),
                Value<String?> characterImage = const Value.absent(),
                Value<String?> chatBackgroundImage = const Value.absent(),
                Value<double?> chatBackgroundMaskOpacity = const Value.absent(),
                Value<double?> chatBackgroundBlurSigma = const Value.absent(),
                Value<String?> chatBackgroundFraming = const Value.absent(),
                Value<String?> blurredBackground = const Value.absent(),
                Value<String?> selfAddress = const Value.absent(),
                Value<String?> addressUser = const Value.absent(),
                Value<String?> voiceFile = const Value.absent(),
                Value<String> personaPrompt = const Value.absent(),
                Value<String?> defaultProvider = const Value.absent(),
                Value<String?> sessionProvider = const Value.absent(),
                Value<bool> isPinned = const Value.absent(),
                Value<bool> isHidden = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<bool> isMuted = const Value.absent(),
                Value<bool> notificationSound = const Value.absent(),
                Value<String?> enabledPlugins = const Value.absent(),
                Value<String?> recipeId = const Value.absent(),
                Value<String?> thinkingLevels = const Value.absent(),
                Value<String?> chatDisplayStyle = const Value.absent(),
                Value<double?> imagePreviewScale = const Value.absent(),
                Value<bool?> expandAudioText = const Value.absent(),
                Value<bool?> hideUserAvatar = const Value.absent(),
                Value<bool?> chunkEnabled = const Value.absent(),
                Value<bool?> filterPunctuation = const Value.absent(),
                Value<String?> chunkPunctuationSetId = const Value.absent(),
                Value<String?> agentMode = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String?> groupSettingsJson = const Value.absent(),
                Value<String?> lastMessage = const Value.absent(),
                Value<int?> lastMessageTime = const Value.absent(),
                Value<int> unreadCount = const Value.absent(),
                Value<String?> parentConversationId = const Value.absent(),
                Value<String?> forkFromMessageId = const Value.absent(),
                Value<String?> conflictOf = const Value.absent(),
                Value<String?> contextStartMessageId = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int?> purgeAt = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ConversationsCompanion.insert(
                id: id,
                title: title,
                displayName: displayName,
                avatarUrl: avatarUrl,
                characterImage: characterImage,
                chatBackgroundImage: chatBackgroundImage,
                chatBackgroundMaskOpacity: chatBackgroundMaskOpacity,
                chatBackgroundBlurSigma: chatBackgroundBlurSigma,
                chatBackgroundFraming: chatBackgroundFraming,
                blurredBackground: blurredBackground,
                selfAddress: selfAddress,
                addressUser: addressUser,
                voiceFile: voiceFile,
                personaPrompt: personaPrompt,
                defaultProvider: defaultProvider,
                sessionProvider: sessionProvider,
                isPinned: isPinned,
                isHidden: isHidden,
                isFavorite: isFavorite,
                isMuted: isMuted,
                notificationSound: notificationSound,
                enabledPlugins: enabledPlugins,
                recipeId: recipeId,
                thinkingLevels: thinkingLevels,
                chatDisplayStyle: chatDisplayStyle,
                imagePreviewScale: imagePreviewScale,
                expandAudioText: expandAudioText,
                hideUserAvatar: hideUserAvatar,
                chunkEnabled: chunkEnabled,
                filterPunctuation: filterPunctuation,
                chunkPunctuationSetId: chunkPunctuationSetId,
                agentMode: agentMode,
                kind: kind,
                groupSettingsJson: groupSettingsJson,
                lastMessage: lastMessage,
                lastMessageTime: lastMessageTime,
                unreadCount: unreadCount,
                parentConversationId: parentConversationId,
                forkFromMessageId: forkFromMessageId,
                conflictOf: conflictOf,
                contextStartMessageId: contextStartMessageId,
                deletedAt: deletedAt,
                purgeAt: purgeAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ConversationsTable, Conversation>(table),
                  $$ConversationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({messagesRefs = false, messageProjectionMappingsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (messagesRefs) db.messages,
                    if (messageProjectionMappingsRefs)
                      db.messageProjectionMappings,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (messagesRefs)
                        await $_getPrefetchedDataByColumns<
                          Conversation,
                          $ConversationsTable,
                          Message,
                          $MessagesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ConversationsTableReferences
                              ._messagesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ConversationsTableReferences(
                                db,
                                table,
                                p0,
                              ).messagesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'conversation_id',
                          typedResults: items,
                        ),
                      if (messageProjectionMappingsRefs)
                        await $_getPrefetchedDataByColumns<
                          Conversation,
                          $ConversationsTable,
                          MessageProjectionMapping,
                          $MessageProjectionMappingsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ConversationsTableReferences
                              ._messageProjectionMappingsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ConversationsTableReferences(
                                db,
                                table,
                                p0,
                              ).messageProjectionMappingsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'conversation_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ConversationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ConversationsTable,
      Conversation,
      $$ConversationsTableFilterComposer,
      $$ConversationsTableOrderingComposer,
      $$ConversationsTableAnnotationComposer,
      $$ConversationsTableCreateCompanionBuilder,
      $$ConversationsTableUpdateCompanionBuilder,
      (Conversation, $$ConversationsTableReferences),
      Conversation,
      PrefetchHooks Function({
        bool messagesRefs,
        bool messageProjectionMappingsRefs,
      })
    >;
typedef $$MessagesTableCreateCompanionBuilder =
    MessagesCompanion Function({
      required String id,
      required String conversationId,
      required String role,
      required String content,
      Value<String> status,
      Value<bool> summarized,
      Value<int?> summarizedAt,
      Value<String?> replacedBy,
      Value<String?> sourceMessageId,
      Value<String?> rawPayload,
      Value<String?> senderId,
      Value<String?> conflictOf,
      Value<int?> deletedAt,
      Value<int?> purgeAt,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$MessagesTableUpdateCompanionBuilder =
    MessagesCompanion Function({
      Value<String> id,
      Value<String> conversationId,
      Value<String> role,
      Value<String> content,
      Value<String> status,
      Value<bool> summarized,
      Value<int?> summarizedAt,
      Value<String?> replacedBy,
      Value<String?> sourceMessageId,
      Value<String?> rawPayload,
      Value<String?> senderId,
      Value<String?> conflictOf,
      Value<int?> deletedAt,
      Value<int?> purgeAt,
      Value<int> createdAt,
      Value<int> rowid,
    });

final class $$MessagesTableReferences
    extends BaseReferences<_$AppDatabase, $MessagesTable, Message> {
  $$MessagesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ConversationsTable _conversationIdTable(_$AppDatabase db) => db
      .conversations
      .createAlias('messages__conversation_id__conversations__id');

  $$ConversationsTableProcessedTableManager get conversationId {
    final $_column = $_itemColumn<String>('conversation_id')!;

    final manager = $$ConversationsTableTableManager(
      $_db,
      $_db.conversations,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_conversationIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $MessageProjectionMappingsTable,
    List<MessageProjectionMapping>
  >
  _messageProjectionMappingsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.messageProjectionMappings,
        aliasName: 'messages__id__message_projection_mappings__raw_message_id',
      );

  $$MessageProjectionMappingsTableProcessedTableManager
  get messageProjectionMappingsRefs {
    final manager = $$MessageProjectionMappingsTableTableManager(
      $_db,
      $_db.messageProjectionMappings,
    ).filter((f) => f.rawMessageId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _messageProjectionMappingsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MessageBlocksTable, List<MessageBlock>>
  _messageBlocksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.messageBlocks,
    aliasName: 'messages__id__message_blocks__message_id',
  );

  $$MessageBlocksTableProcessedTableManager get messageBlocksRefs {
    final manager = $$MessageBlocksTableTableManager(
      $_db,
      $_db.messageBlocks,
    ).filter((f) => f.messageId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_messageBlocksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MessagesTableFilterComposer
    extends Composer<_$AppDatabase, $MessagesTable> {
  $$MessagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get summarized => $composableBuilder(
    column: $table.summarized,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get summarizedAt => $composableBuilder(
    column: $table.summarizedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get replacedBy => $composableBuilder(
    column: $table.replacedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceMessageId => $composableBuilder(
    column: $table.sourceMessageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rawPayload => $composableBuilder(
    column: $table.rawPayload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get senderId => $composableBuilder(
    column: $table.senderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get conflictOf => $composableBuilder(
    column: $table.conflictOf,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get purgeAt => $composableBuilder(
    column: $table.purgeAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ConversationsTableFilterComposer get conversationId {
    final $$ConversationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.conversationId,
      referencedTable: $db.conversations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConversationsTableFilterComposer(
            $db: $db,
            $table: $db.conversations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> messageProjectionMappingsRefs(
    Expression<bool> Function($$MessageProjectionMappingsTableFilterComposer f)
    f,
  ) {
    final $$MessageProjectionMappingsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.messageProjectionMappings,
          getReferencedColumn: (t) => t.rawMessageId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MessageProjectionMappingsTableFilterComposer(
                $db: $db,
                $table: $db.messageProjectionMappings,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> messageBlocksRefs(
    Expression<bool> Function($$MessageBlocksTableFilterComposer f) f,
  ) {
    final $$MessageBlocksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.messageBlocks,
      getReferencedColumn: (t) => t.messageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessageBlocksTableFilterComposer(
            $db: $db,
            $table: $db.messageBlocks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MessagesTableOrderingComposer
    extends Composer<_$AppDatabase, $MessagesTable> {
  $$MessagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get summarized => $composableBuilder(
    column: $table.summarized,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get summarizedAt => $composableBuilder(
    column: $table.summarizedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get replacedBy => $composableBuilder(
    column: $table.replacedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceMessageId => $composableBuilder(
    column: $table.sourceMessageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rawPayload => $composableBuilder(
    column: $table.rawPayload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get senderId => $composableBuilder(
    column: $table.senderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get conflictOf => $composableBuilder(
    column: $table.conflictOf,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get purgeAt => $composableBuilder(
    column: $table.purgeAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ConversationsTableOrderingComposer get conversationId {
    final $$ConversationsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.conversationId,
      referencedTable: $db.conversations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConversationsTableOrderingComposer(
            $db: $db,
            $table: $db.conversations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MessagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MessagesTable> {
  $$MessagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<bool> get summarized => $composableBuilder(
    column: $table.summarized,
    builder: (column) => column,
  );

  GeneratedColumn<int> get summarizedAt => $composableBuilder(
    column: $table.summarizedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get replacedBy => $composableBuilder(
    column: $table.replacedBy,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceMessageId => $composableBuilder(
    column: $table.sourceMessageId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rawPayload => $composableBuilder(
    column: $table.rawPayload,
    builder: (column) => column,
  );

  GeneratedColumn<String> get senderId =>
      $composableBuilder(column: $table.senderId, builder: (column) => column);

  GeneratedColumn<String> get conflictOf => $composableBuilder(
    column: $table.conflictOf,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get purgeAt =>
      $composableBuilder(column: $table.purgeAt, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ConversationsTableAnnotationComposer get conversationId {
    final $$ConversationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.conversationId,
      referencedTable: $db.conversations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConversationsTableAnnotationComposer(
            $db: $db,
            $table: $db.conversations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> messageProjectionMappingsRefs<T extends Object>(
    Expression<T> Function($$MessageProjectionMappingsTableAnnotationComposer a)
    f,
  ) {
    final $$MessageProjectionMappingsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.messageProjectionMappings,
          getReferencedColumn: (t) => t.rawMessageId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MessageProjectionMappingsTableAnnotationComposer(
                $db: $db,
                $table: $db.messageProjectionMappings,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> messageBlocksRefs<T extends Object>(
    Expression<T> Function($$MessageBlocksTableAnnotationComposer a) f,
  ) {
    final $$MessageBlocksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.messageBlocks,
      getReferencedColumn: (t) => t.messageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessageBlocksTableAnnotationComposer(
            $db: $db,
            $table: $db.messageBlocks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MessagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MessagesTable,
          Message,
          $$MessagesTableFilterComposer,
          $$MessagesTableOrderingComposer,
          $$MessagesTableAnnotationComposer,
          $$MessagesTableCreateCompanionBuilder,
          $$MessagesTableUpdateCompanionBuilder,
          (Message, $$MessagesTableReferences),
          Message,
          PrefetchHooks Function({
            bool conversationId,
            bool messageProjectionMappingsRefs,
            bool messageBlocksRefs,
          })
        > {
  $$MessagesTableTableManager(_$AppDatabase db, $MessagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MessagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MessagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MessagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> conversationId = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<bool> summarized = const Value.absent(),
                Value<int?> summarizedAt = const Value.absent(),
                Value<String?> replacedBy = const Value.absent(),
                Value<String?> sourceMessageId = const Value.absent(),
                Value<String?> rawPayload = const Value.absent(),
                Value<String?> senderId = const Value.absent(),
                Value<String?> conflictOf = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int?> purgeAt = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MessagesCompanion(
                id: id,
                conversationId: conversationId,
                role: role,
                content: content,
                status: status,
                summarized: summarized,
                summarizedAt: summarizedAt,
                replacedBy: replacedBy,
                sourceMessageId: sourceMessageId,
                rawPayload: rawPayload,
                senderId: senderId,
                conflictOf: conflictOf,
                deletedAt: deletedAt,
                purgeAt: purgeAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String conversationId,
                required String role,
                required String content,
                Value<String> status = const Value.absent(),
                Value<bool> summarized = const Value.absent(),
                Value<int?> summarizedAt = const Value.absent(),
                Value<String?> replacedBy = const Value.absent(),
                Value<String?> sourceMessageId = const Value.absent(),
                Value<String?> rawPayload = const Value.absent(),
                Value<String?> senderId = const Value.absent(),
                Value<String?> conflictOf = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int?> purgeAt = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => MessagesCompanion.insert(
                id: id,
                conversationId: conversationId,
                role: role,
                content: content,
                status: status,
                summarized: summarized,
                summarizedAt: summarizedAt,
                replacedBy: replacedBy,
                sourceMessageId: sourceMessageId,
                rawPayload: rawPayload,
                senderId: senderId,
                conflictOf: conflictOf,
                deletedAt: deletedAt,
                purgeAt: purgeAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MessagesTable, Message>(table),
                  $$MessagesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                conversationId = false,
                messageProjectionMappingsRefs = false,
                messageBlocksRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (messageProjectionMappingsRefs)
                      db.messageProjectionMappings,
                    if (messageBlocksRefs) db.messageBlocks,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (conversationId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.conversationId,
                                    referencedTable: $$MessagesTableReferences
                                        ._conversationIdTable(db),
                                    referencedColumn: $$MessagesTableReferences
                                        ._conversationIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (messageProjectionMappingsRefs)
                        await $_getPrefetchedDataByColumns<
                          Message,
                          $MessagesTable,
                          MessageProjectionMapping,
                          $MessageProjectionMappingsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MessagesTableReferences
                              ._messageProjectionMappingsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MessagesTableReferences(
                                db,
                                table,
                                p0,
                              ).messageProjectionMappingsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'raw_message_id',
                          typedResults: items,
                        ),
                      if (messageBlocksRefs)
                        await $_getPrefetchedDataByColumns<
                          Message,
                          $MessagesTable,
                          MessageBlock,
                          $MessageBlocksTable
                        >(
                          currentTable: table,
                          referencedTable: $$MessagesTableReferences
                              ._messageBlocksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MessagesTableReferences(
                                db,
                                table,
                                p0,
                              ).messageBlocksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'message_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$MessagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MessagesTable,
      Message,
      $$MessagesTableFilterComposer,
      $$MessagesTableOrderingComposer,
      $$MessagesTableAnnotationComposer,
      $$MessagesTableCreateCompanionBuilder,
      $$MessagesTableUpdateCompanionBuilder,
      (Message, $$MessagesTableReferences),
      Message,
      PrefetchHooks Function({
        bool conversationId,
        bool messageProjectionMappingsRefs,
        bool messageBlocksRefs,
      })
    >;
typedef $$MessageProjectionMappingsTableCreateCompanionBuilder =
    MessageProjectionMappingsCompanion Function({
      required String id,
      required String conversationId,
      required String rawMessageId,
      required String projectedMessageId,
      Value<String> projectionKind,
      Value<int> segmentIndex,
      Value<String?> projectionVersion,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$MessageProjectionMappingsTableUpdateCompanionBuilder =
    MessageProjectionMappingsCompanion Function({
      Value<String> id,
      Value<String> conversationId,
      Value<String> rawMessageId,
      Value<String> projectedMessageId,
      Value<String> projectionKind,
      Value<int> segmentIndex,
      Value<String?> projectionVersion,
      Value<int> createdAt,
      Value<int> rowid,
    });

final class $$MessageProjectionMappingsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $MessageProjectionMappingsTable,
          MessageProjectionMapping
        > {
  $$MessageProjectionMappingsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ConversationsTable _conversationIdTable(_$AppDatabase db) =>
      db.conversations.createAlias(
        'message_projection_mappings__conversation_id__conversations__id',
      );

  $$ConversationsTableProcessedTableManager get conversationId {
    final $_column = $_itemColumn<String>('conversation_id')!;

    final manager = $$ConversationsTableTableManager(
      $_db,
      $_db.conversations,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_conversationIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $MessagesTable _rawMessageIdTable(_$AppDatabase db) => db.messages
      .createAlias('message_projection_mappings__raw_message_id__messages__id');

  $$MessagesTableProcessedTableManager get rawMessageId {
    final $_column = $_itemColumn<String>('raw_message_id')!;

    final manager = $$MessagesTableTableManager(
      $_db,
      $_db.messages,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_rawMessageIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MessageProjectionMappingsTableFilterComposer
    extends Composer<_$AppDatabase, $MessageProjectionMappingsTable> {
  $$MessageProjectionMappingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectedMessageId => $composableBuilder(
    column: $table.projectedMessageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectionKind => $composableBuilder(
    column: $table.projectionKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get segmentIndex => $composableBuilder(
    column: $table.segmentIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectionVersion => $composableBuilder(
    column: $table.projectionVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ConversationsTableFilterComposer get conversationId {
    final $$ConversationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.conversationId,
      referencedTable: $db.conversations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConversationsTableFilterComposer(
            $db: $db,
            $table: $db.conversations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MessagesTableFilterComposer get rawMessageId {
    final $$MessagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.rawMessageId,
      referencedTable: $db.messages,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessagesTableFilterComposer(
            $db: $db,
            $table: $db.messages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MessageProjectionMappingsTableOrderingComposer
    extends Composer<_$AppDatabase, $MessageProjectionMappingsTable> {
  $$MessageProjectionMappingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectedMessageId => $composableBuilder(
    column: $table.projectedMessageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectionKind => $composableBuilder(
    column: $table.projectionKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get segmentIndex => $composableBuilder(
    column: $table.segmentIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectionVersion => $composableBuilder(
    column: $table.projectionVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ConversationsTableOrderingComposer get conversationId {
    final $$ConversationsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.conversationId,
      referencedTable: $db.conversations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConversationsTableOrderingComposer(
            $db: $db,
            $table: $db.conversations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MessagesTableOrderingComposer get rawMessageId {
    final $$MessagesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.rawMessageId,
      referencedTable: $db.messages,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessagesTableOrderingComposer(
            $db: $db,
            $table: $db.messages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MessageProjectionMappingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MessageProjectionMappingsTable> {
  $$MessageProjectionMappingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get projectedMessageId => $composableBuilder(
    column: $table.projectedMessageId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get projectionKind => $composableBuilder(
    column: $table.projectionKind,
    builder: (column) => column,
  );

  GeneratedColumn<int> get segmentIndex => $composableBuilder(
    column: $table.segmentIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get projectionVersion => $composableBuilder(
    column: $table.projectionVersion,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ConversationsTableAnnotationComposer get conversationId {
    final $$ConversationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.conversationId,
      referencedTable: $db.conversations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConversationsTableAnnotationComposer(
            $db: $db,
            $table: $db.conversations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MessagesTableAnnotationComposer get rawMessageId {
    final $$MessagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.rawMessageId,
      referencedTable: $db.messages,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessagesTableAnnotationComposer(
            $db: $db,
            $table: $db.messages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MessageProjectionMappingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MessageProjectionMappingsTable,
          MessageProjectionMapping,
          $$MessageProjectionMappingsTableFilterComposer,
          $$MessageProjectionMappingsTableOrderingComposer,
          $$MessageProjectionMappingsTableAnnotationComposer,
          $$MessageProjectionMappingsTableCreateCompanionBuilder,
          $$MessageProjectionMappingsTableUpdateCompanionBuilder,
          (
            MessageProjectionMapping,
            $$MessageProjectionMappingsTableReferences,
          ),
          MessageProjectionMapping,
          PrefetchHooks Function({bool conversationId, bool rawMessageId})
        > {
  $$MessageProjectionMappingsTableTableManager(
    _$AppDatabase db,
    $MessageProjectionMappingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MessageProjectionMappingsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$MessageProjectionMappingsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$MessageProjectionMappingsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> conversationId = const Value.absent(),
                Value<String> rawMessageId = const Value.absent(),
                Value<String> projectedMessageId = const Value.absent(),
                Value<String> projectionKind = const Value.absent(),
                Value<int> segmentIndex = const Value.absent(),
                Value<String?> projectionVersion = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MessageProjectionMappingsCompanion(
                id: id,
                conversationId: conversationId,
                rawMessageId: rawMessageId,
                projectedMessageId: projectedMessageId,
                projectionKind: projectionKind,
                segmentIndex: segmentIndex,
                projectionVersion: projectionVersion,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String conversationId,
                required String rawMessageId,
                required String projectedMessageId,
                Value<String> projectionKind = const Value.absent(),
                Value<int> segmentIndex = const Value.absent(),
                Value<String?> projectionVersion = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => MessageProjectionMappingsCompanion.insert(
                id: id,
                conversationId: conversationId,
                rawMessageId: rawMessageId,
                projectedMessageId: projectedMessageId,
                projectionKind: projectionKind,
                segmentIndex: segmentIndex,
                projectionVersion: projectionVersion,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $MessageProjectionMappingsTable,
                    MessageProjectionMapping
                  >(table),
                  $$MessageProjectionMappingsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({conversationId = false, rawMessageId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (conversationId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.conversationId,
                                referencedTable:
                                    $$MessageProjectionMappingsTableReferences
                                        ._conversationIdTable(db),
                                referencedColumn:
                                    $$MessageProjectionMappingsTableReferences
                                        ._conversationIdTable(db)
                                        .id,
                              )
                              as T;
                    }
                    if (rawMessageId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.rawMessageId,
                                referencedTable:
                                    $$MessageProjectionMappingsTableReferences
                                        ._rawMessageIdTable(db),
                                referencedColumn:
                                    $$MessageProjectionMappingsTableReferences
                                        ._rawMessageIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$MessageProjectionMappingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MessageProjectionMappingsTable,
      MessageProjectionMapping,
      $$MessageProjectionMappingsTableFilterComposer,
      $$MessageProjectionMappingsTableOrderingComposer,
      $$MessageProjectionMappingsTableAnnotationComposer,
      $$MessageProjectionMappingsTableCreateCompanionBuilder,
      $$MessageProjectionMappingsTableUpdateCompanionBuilder,
      (MessageProjectionMapping, $$MessageProjectionMappingsTableReferences),
      MessageProjectionMapping,
      PrefetchHooks Function({bool conversationId, bool rawMessageId})
    >;
typedef $$MessageBlocksTableCreateCompanionBuilder =
    MessageBlocksCompanion Function({
      required String id,
      required String messageId,
      Value<String?> sourceBlockId,
      required String type,
      Value<String> status,
      required String data,
      Value<int> sortOrder,
      Value<int?> deletedAt,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$MessageBlocksTableUpdateCompanionBuilder =
    MessageBlocksCompanion Function({
      Value<String> id,
      Value<String> messageId,
      Value<String?> sourceBlockId,
      Value<String> type,
      Value<String> status,
      Value<String> data,
      Value<int> sortOrder,
      Value<int?> deletedAt,
      Value<int> createdAt,
      Value<int> rowid,
    });

final class $$MessageBlocksTableReferences
    extends BaseReferences<_$AppDatabase, $MessageBlocksTable, MessageBlock> {
  $$MessageBlocksTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MessagesTable _messageIdTable(_$AppDatabase db) =>
      db.messages.createAlias('message_blocks__message_id__messages__id');

  $$MessagesTableProcessedTableManager get messageId {
    final $_column = $_itemColumn<String>('message_id')!;

    final manager = $$MessagesTableTableManager(
      $_db,
      $_db.messages,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_messageIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MessageBlocksTableFilterComposer
    extends Composer<_$AppDatabase, $MessageBlocksTable> {
  $$MessageBlocksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceBlockId => $composableBuilder(
    column: $table.sourceBlockId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$MessagesTableFilterComposer get messageId {
    final $$MessagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.messageId,
      referencedTable: $db.messages,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessagesTableFilterComposer(
            $db: $db,
            $table: $db.messages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MessageBlocksTableOrderingComposer
    extends Composer<_$AppDatabase, $MessageBlocksTable> {
  $$MessageBlocksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceBlockId => $composableBuilder(
    column: $table.sourceBlockId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$MessagesTableOrderingComposer get messageId {
    final $$MessagesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.messageId,
      referencedTable: $db.messages,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessagesTableOrderingComposer(
            $db: $db,
            $table: $db.messages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MessageBlocksTableAnnotationComposer
    extends Composer<_$AppDatabase, $MessageBlocksTable> {
  $$MessageBlocksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sourceBlockId => $composableBuilder(
    column: $table.sourceBlockId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get data =>
      $composableBuilder(column: $table.data, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$MessagesTableAnnotationComposer get messageId {
    final $$MessagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.messageId,
      referencedTable: $db.messages,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessagesTableAnnotationComposer(
            $db: $db,
            $table: $db.messages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MessageBlocksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MessageBlocksTable,
          MessageBlock,
          $$MessageBlocksTableFilterComposer,
          $$MessageBlocksTableOrderingComposer,
          $$MessageBlocksTableAnnotationComposer,
          $$MessageBlocksTableCreateCompanionBuilder,
          $$MessageBlocksTableUpdateCompanionBuilder,
          (MessageBlock, $$MessageBlocksTableReferences),
          MessageBlock,
          PrefetchHooks Function({bool messageId})
        > {
  $$MessageBlocksTableTableManager(_$AppDatabase db, $MessageBlocksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MessageBlocksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MessageBlocksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MessageBlocksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> messageId = const Value.absent(),
                Value<String?> sourceBlockId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> data = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MessageBlocksCompanion(
                id: id,
                messageId: messageId,
                sourceBlockId: sourceBlockId,
                type: type,
                status: status,
                data: data,
                sortOrder: sortOrder,
                deletedAt: deletedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String messageId,
                Value<String?> sourceBlockId = const Value.absent(),
                required String type,
                Value<String> status = const Value.absent(),
                required String data,
                Value<int> sortOrder = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => MessageBlocksCompanion.insert(
                id: id,
                messageId: messageId,
                sourceBlockId: sourceBlockId,
                type: type,
                status: status,
                data: data,
                sortOrder: sortOrder,
                deletedAt: deletedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MessageBlocksTable, MessageBlock>(table),
                  $$MessageBlocksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({messageId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (messageId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.messageId,
                                referencedTable: $$MessageBlocksTableReferences
                                    ._messageIdTable(db),
                                referencedColumn: $$MessageBlocksTableReferences
                                    ._messageIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$MessageBlocksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MessageBlocksTable,
      MessageBlock,
      $$MessageBlocksTableFilterComposer,
      $$MessageBlocksTableOrderingComposer,
      $$MessageBlocksTableAnnotationComposer,
      $$MessageBlocksTableCreateCompanionBuilder,
      $$MessageBlocksTableUpdateCompanionBuilder,
      (MessageBlock, $$MessageBlocksTableReferences),
      MessageBlock,
      PrefetchHooks Function({bool messageId})
    >;
typedef $$ProvidersTableCreateCompanionBuilder =
    ProvidersCompanion Function({
      required String id,
      required String displayName,
      required String apiBaseUrl,
      Value<bool> enabled,
      Value<String> capabilities,
      Value<String> customConfig,
      Value<String?> modelType,
      Value<String> visibleModels,
      Value<String> hiddenModels,
      Value<String> apiKeys,
      Value<String?> conflictOf,
      Value<int?> deletedAt,
      Value<int?> purgeAt,
      required int createdAt,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$ProvidersTableUpdateCompanionBuilder =
    ProvidersCompanion Function({
      Value<String> id,
      Value<String> displayName,
      Value<String> apiBaseUrl,
      Value<bool> enabled,
      Value<String> capabilities,
      Value<String> customConfig,
      Value<String?> modelType,
      Value<String> visibleModels,
      Value<String> hiddenModels,
      Value<String> apiKeys,
      Value<String?> conflictOf,
      Value<int?> deletedAt,
      Value<int?> purgeAt,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> rowid,
    });

class $$ProvidersTableFilterComposer
    extends Composer<_$AppDatabase, $ProvidersTable> {
  $$ProvidersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get apiBaseUrl => $composableBuilder(
    column: $table.apiBaseUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get capabilities => $composableBuilder(
    column: $table.capabilities,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customConfig => $composableBuilder(
    column: $table.customConfig,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modelType => $composableBuilder(
    column: $table.modelType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get visibleModels => $composableBuilder(
    column: $table.visibleModels,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hiddenModels => $composableBuilder(
    column: $table.hiddenModels,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get apiKeys => $composableBuilder(
    column: $table.apiKeys,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get conflictOf => $composableBuilder(
    column: $table.conflictOf,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get purgeAt => $composableBuilder(
    column: $table.purgeAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProvidersTableOrderingComposer
    extends Composer<_$AppDatabase, $ProvidersTable> {
  $$ProvidersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get apiBaseUrl => $composableBuilder(
    column: $table.apiBaseUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get capabilities => $composableBuilder(
    column: $table.capabilities,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customConfig => $composableBuilder(
    column: $table.customConfig,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modelType => $composableBuilder(
    column: $table.modelType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get visibleModels => $composableBuilder(
    column: $table.visibleModels,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hiddenModels => $composableBuilder(
    column: $table.hiddenModels,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get apiKeys => $composableBuilder(
    column: $table.apiKeys,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get conflictOf => $composableBuilder(
    column: $table.conflictOf,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get purgeAt => $composableBuilder(
    column: $table.purgeAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProvidersTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProvidersTable> {
  $$ProvidersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get apiBaseUrl => $composableBuilder(
    column: $table.apiBaseUrl,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<String> get capabilities => $composableBuilder(
    column: $table.capabilities,
    builder: (column) => column,
  );

  GeneratedColumn<String> get customConfig => $composableBuilder(
    column: $table.customConfig,
    builder: (column) => column,
  );

  GeneratedColumn<String> get modelType =>
      $composableBuilder(column: $table.modelType, builder: (column) => column);

  GeneratedColumn<String> get visibleModels => $composableBuilder(
    column: $table.visibleModels,
    builder: (column) => column,
  );

  GeneratedColumn<String> get hiddenModels => $composableBuilder(
    column: $table.hiddenModels,
    builder: (column) => column,
  );

  GeneratedColumn<String> get apiKeys =>
      $composableBuilder(column: $table.apiKeys, builder: (column) => column);

  GeneratedColumn<String> get conflictOf => $composableBuilder(
    column: $table.conflictOf,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get purgeAt =>
      $composableBuilder(column: $table.purgeAt, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ProvidersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProvidersTable,
          Provider,
          $$ProvidersTableFilterComposer,
          $$ProvidersTableOrderingComposer,
          $$ProvidersTableAnnotationComposer,
          $$ProvidersTableCreateCompanionBuilder,
          $$ProvidersTableUpdateCompanionBuilder,
          (Provider, BaseReferences<_$AppDatabase, $ProvidersTable, Provider>),
          Provider,
          PrefetchHooks Function()
        > {
  $$ProvidersTableTableManager(_$AppDatabase db, $ProvidersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProvidersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProvidersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProvidersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String> apiBaseUrl = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<String> capabilities = const Value.absent(),
                Value<String> customConfig = const Value.absent(),
                Value<String?> modelType = const Value.absent(),
                Value<String> visibleModels = const Value.absent(),
                Value<String> hiddenModels = const Value.absent(),
                Value<String> apiKeys = const Value.absent(),
                Value<String?> conflictOf = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int?> purgeAt = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProvidersCompanion(
                id: id,
                displayName: displayName,
                apiBaseUrl: apiBaseUrl,
                enabled: enabled,
                capabilities: capabilities,
                customConfig: customConfig,
                modelType: modelType,
                visibleModels: visibleModels,
                hiddenModels: hiddenModels,
                apiKeys: apiKeys,
                conflictOf: conflictOf,
                deletedAt: deletedAt,
                purgeAt: purgeAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String displayName,
                required String apiBaseUrl,
                Value<bool> enabled = const Value.absent(),
                Value<String> capabilities = const Value.absent(),
                Value<String> customConfig = const Value.absent(),
                Value<String?> modelType = const Value.absent(),
                Value<String> visibleModels = const Value.absent(),
                Value<String> hiddenModels = const Value.absent(),
                Value<String> apiKeys = const Value.absent(),
                Value<String?> conflictOf = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int?> purgeAt = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ProvidersCompanion.insert(
                id: id,
                displayName: displayName,
                apiBaseUrl: apiBaseUrl,
                enabled: enabled,
                capabilities: capabilities,
                customConfig: customConfig,
                modelType: modelType,
                visibleModels: visibleModels,
                hiddenModels: hiddenModels,
                apiKeys: apiKeys,
                conflictOf: conflictOf,
                deletedAt: deletedAt,
                purgeAt: purgeAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProvidersTable, Provider>(table),
                  BaseReferences<_$AppDatabase, $ProvidersTable, Provider>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProvidersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProvidersTable,
      Provider,
      $$ProvidersTableFilterComposer,
      $$ProvidersTableOrderingComposer,
      $$ProvidersTableAnnotationComposer,
      $$ProvidersTableCreateCompanionBuilder,
      $$ProvidersTableUpdateCompanionBuilder,
      (Provider, BaseReferences<_$AppDatabase, $ProvidersTable, Provider>),
      Provider,
      PrefetchHooks Function()
    >;
typedef $$GroupMembersTableCreateCompanionBuilder =
    GroupMembersCompanion Function({
      required String groupId,
      required String characterId,
      Value<int> sortOrder,
      Value<double> talkativeness,
      Value<int> cooldownSeconds,
      Value<bool> muted,
      Value<String?> groupNickname,
      Value<String?> activityRatesJson,
      Value<bool> isUserRole,
      Value<int> rowid,
    });
typedef $$GroupMembersTableUpdateCompanionBuilder =
    GroupMembersCompanion Function({
      Value<String> groupId,
      Value<String> characterId,
      Value<int> sortOrder,
      Value<double> talkativeness,
      Value<int> cooldownSeconds,
      Value<bool> muted,
      Value<String?> groupNickname,
      Value<String?> activityRatesJson,
      Value<bool> isUserRole,
      Value<int> rowid,
    });

class $$GroupMembersTableFilterComposer
    extends Composer<_$AppDatabase, $GroupMembersTable> {
  $$GroupMembersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get characterId => $composableBuilder(
    column: $table.characterId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get talkativeness => $composableBuilder(
    column: $table.talkativeness,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cooldownSeconds => $composableBuilder(
    column: $table.cooldownSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get muted => $composableBuilder(
    column: $table.muted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groupNickname => $composableBuilder(
    column: $table.groupNickname,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activityRatesJson => $composableBuilder(
    column: $table.activityRatesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isUserRole => $composableBuilder(
    column: $table.isUserRole,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GroupMembersTableOrderingComposer
    extends Composer<_$AppDatabase, $GroupMembersTable> {
  $$GroupMembersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get characterId => $composableBuilder(
    column: $table.characterId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get talkativeness => $composableBuilder(
    column: $table.talkativeness,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cooldownSeconds => $composableBuilder(
    column: $table.cooldownSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get muted => $composableBuilder(
    column: $table.muted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupNickname => $composableBuilder(
    column: $table.groupNickname,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activityRatesJson => $composableBuilder(
    column: $table.activityRatesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isUserRole => $composableBuilder(
    column: $table.isUserRole,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GroupMembersTableAnnotationComposer
    extends Composer<_$AppDatabase, $GroupMembersTable> {
  $$GroupMembersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get characterId => $composableBuilder(
    column: $table.characterId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<double> get talkativeness => $composableBuilder(
    column: $table.talkativeness,
    builder: (column) => column,
  );

  GeneratedColumn<int> get cooldownSeconds => $composableBuilder(
    column: $table.cooldownSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get muted =>
      $composableBuilder(column: $table.muted, builder: (column) => column);

  GeneratedColumn<String> get groupNickname => $composableBuilder(
    column: $table.groupNickname,
    builder: (column) => column,
  );

  GeneratedColumn<String> get activityRatesJson => $composableBuilder(
    column: $table.activityRatesJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isUserRole => $composableBuilder(
    column: $table.isUserRole,
    builder: (column) => column,
  );
}

class $$GroupMembersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GroupMembersTable,
          GroupMember,
          $$GroupMembersTableFilterComposer,
          $$GroupMembersTableOrderingComposer,
          $$GroupMembersTableAnnotationComposer,
          $$GroupMembersTableCreateCompanionBuilder,
          $$GroupMembersTableUpdateCompanionBuilder,
          (
            GroupMember,
            BaseReferences<_$AppDatabase, $GroupMembersTable, GroupMember>,
          ),
          GroupMember,
          PrefetchHooks Function()
        > {
  $$GroupMembersTableTableManager(_$AppDatabase db, $GroupMembersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GroupMembersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GroupMembersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GroupMembersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> groupId = const Value.absent(),
                Value<String> characterId = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<double> talkativeness = const Value.absent(),
                Value<int> cooldownSeconds = const Value.absent(),
                Value<bool> muted = const Value.absent(),
                Value<String?> groupNickname = const Value.absent(),
                Value<String?> activityRatesJson = const Value.absent(),
                Value<bool> isUserRole = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GroupMembersCompanion(
                groupId: groupId,
                characterId: characterId,
                sortOrder: sortOrder,
                talkativeness: talkativeness,
                cooldownSeconds: cooldownSeconds,
                muted: muted,
                groupNickname: groupNickname,
                activityRatesJson: activityRatesJson,
                isUserRole: isUserRole,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String groupId,
                required String characterId,
                Value<int> sortOrder = const Value.absent(),
                Value<double> talkativeness = const Value.absent(),
                Value<int> cooldownSeconds = const Value.absent(),
                Value<bool> muted = const Value.absent(),
                Value<String?> groupNickname = const Value.absent(),
                Value<String?> activityRatesJson = const Value.absent(),
                Value<bool> isUserRole = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GroupMembersCompanion.insert(
                groupId: groupId,
                characterId: characterId,
                sortOrder: sortOrder,
                talkativeness: talkativeness,
                cooldownSeconds: cooldownSeconds,
                muted: muted,
                groupNickname: groupNickname,
                activityRatesJson: activityRatesJson,
                isUserRole: isUserRole,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GroupMembersTable, GroupMember>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $GroupMembersTable,
                    GroupMember
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GroupMembersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GroupMembersTable,
      GroupMember,
      $$GroupMembersTableFilterComposer,
      $$GroupMembersTableOrderingComposer,
      $$GroupMembersTableAnnotationComposer,
      $$GroupMembersTableCreateCompanionBuilder,
      $$GroupMembersTableUpdateCompanionBuilder,
      (
        GroupMember,
        BaseReferences<_$AppDatabase, $GroupMembersTable, GroupMember>,
      ),
      GroupMember,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ConversationsTableTableManager get conversations =>
      $$ConversationsTableTableManager(_db, _db.conversations);
  $$MessagesTableTableManager get messages =>
      $$MessagesTableTableManager(_db, _db.messages);
  $$MessageProjectionMappingsTableTableManager get messageProjectionMappings =>
      $$MessageProjectionMappingsTableTableManager(
        _db,
        _db.messageProjectionMappings,
      );
  $$MessageBlocksTableTableManager get messageBlocks =>
      $$MessageBlocksTableTableManager(_db, _db.messageBlocks);
  $$ProvidersTableTableManager get providers =>
      $$ProvidersTableTableManager(_db, _db.providers);
  $$GroupMembersTableTableManager get groupMembers =>
      $$GroupMembersTableTableManager(_db, _db.groupMembers);
}
