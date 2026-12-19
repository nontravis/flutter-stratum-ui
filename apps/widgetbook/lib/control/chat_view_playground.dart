part of 'chat_view.stories.dart';

/// A view the reader can type into and act on as in an app: a sent message goes
/// from sending to sent to read, then an assistant shows typing and streams one
/// of [_replies]; a long press or a right click opens a menu; older messages
/// load at the top; and every other callback of the view does its job.
class _PlaygroundChat extends StatefulWidget {
  const _PlaygroundChat({super.key, required this.args});

  final ChatViewKnobsArgs args;

  @override
  State<_PlaygroundChat> createState() => _PlaygroundChatState();
}

class _PlaygroundChatState extends State<_PlaygroundChat> {
  static const _sentAfter = Duration(milliseconds: 400);
  static const _readAfter = Duration(seconds: 1);
  static const _typingAfter = Duration(seconds: 1);
  static const _streamAfter = Duration(seconds: 2);
  static const _streamTick = Duration(milliseconds: 100);
  static const _streamTicks = 20;
  static const _loadAfter = Duration(milliseconds: 800);
  static const _olderBatch = 10;
  static const _olderBatches = 3;
  static const _earlierAge = Duration(days: 40);

  final GlobalKey _stageKey = GlobalKey();
  late List<StratumChatMessageData> _messages = widget.args.messages.valueOf(
    context,
  );
  late bool _hasOlder = _messages.isNotEmpty;
  final List<Timer> _timers = [];
  final List<Timer> _streams = [];
  final Set<String> _removedUploads = {};
  final List<StratumChatUpload> _attached = [];
  List<ChatMenuItem>? _menuItems;
  Offset _menuAt = Offset.zero;
  StratumChatMessageData? _editing;
  StratumChatFirstLoad? _recoveredFrom;
  String? _pendingReply;
  String? _note;
  bool _failNext = false;
  bool _retryingLoad = false;
  bool _loadingOlder = false;
  int _typing = 0;
  int _sent = 0;
  int _answered = 0;
  int _received = 0;
  int _olderLoads = 0;

  @override
  void dispose() {
    _cancelTimers();
    super.dispose();
  }

  void _cancelTimers() {
    _cancelStreams();
    for (final timer in _timers) {
      timer.cancel();
    }
    _timers.clear();
  }

  void _cancelStreams() {
    for (final timer in _streams) {
      timer.cancel();
    }
    _streams.clear();
  }

  void _later(Duration delay, VoidCallback action) => _timers.add(
    Timer(delay, () {
      if (mounted) setState(action);
    }),
  );

  void _report(String name) => CallbackReport.report(context, name);

  void _say(String note) => setState(() => _note = note);

  StratumChatUser get _me => widget.args.currentUser.valueOf(context);

  // MARK: Sending

  void _send(String text) {
    _report('onSend');
    final id = 'sent${_sent++}';
    final message = StratumChatMessageData(
      id: id,
      author: _me,
      time: DateTime.now(),
      text: text,
      status: StratumChatSendStatus.sending,
      replyTo: _pendingReply,
    );
    _pendingReply = null;
    var fail = false;
    setState(() {
      _messages = [..._messages, message];
      fail = _takeFail();
      _forgetUploads();
    });
    _deliver(id, fail: fail);
  }

  bool _takeFail() {
    final fail = _failNext;
    _failNext = false;
    return fail;
  }

  /// Plays the answer of a server: sent after a moment, then, unless the send
  /// fails, read, an assistant typing, and its streamed reply.
  void _deliver(String id, {required bool fail}) {
    _later(
      _sentAfter,
      () => _setStatus(
        id,
        fail ? StratumChatSendStatus.failed : StratumChatSendStatus.sent,
      ),
    );
    if (fail) return;
    final reply = _replies[_answered++ % _replies.length].of(context);
    _later(_readAfter, () => _setStatus(id, StratumChatSendStatus.read));
    _later(_typingAfter, () => _typing++);
    _later(_streamAfter, () {
      _typing--;
      _beginStream('reply$id', reply);
    });
  }

  void _setStatus(String id, StratumChatSendStatus status) {
    _replace(id, (message) => message.copyWith(status: status));
  }

  void _retry(StratumChatMessageData message) {
    _report('onRetryPressed');
    var fail = false;
    setState(() {
      _setStatus(message.id, StratumChatSendStatus.sending);
      fail = _takeFail();
    });
    _deliver(message.id, fail: fail);
  }

  void _discard(StratumChatMessageData message) {
    _report('onDiscardPressed');
    setState(() => _messages = _without(message.id));
  }

  // MARK: Streaming

  /// Shows [reply] in the message [id], a little at a time, adding the message
  /// when the thread has none by that id.
  void _beginStream(String id, String reply) {
    final step = (reply.length / _streamTicks).ceil();
    _put(_replyMessage(id, reply.substring(0, step)));
    var shown = step;
    _streams.add(
      Timer.periodic(_streamTick, (timer) {
        shown += step;
        final done = shown >= reply.length;
        if (done) timer.cancel();
        if (!mounted) return;
        setState(
          () => _put(
            _replyMessage(
              id,
              reply.substring(0, done ? reply.length : shown),
              streaming: !done,
            ),
          ),
        );
      }),
    );
  }

  StratumChatMessageData _replyMessage(
    String id,
    String text, {
    bool streaming = true,
  }) => StratumChatMessageData(
    id: id,
    author: _assistant,
    time: DateTime.now(),
    text: text,
    streaming: streaming,
    isAssistant: true,
  );

  void _stop() {
    _report('onStopPressed');
    setState(() {
      _cancelStreams();
      _messages = [
        for (final message in _messages)
          if (message.streaming)
            message.copyWith(streaming: false)
          else
            message,
      ];
    });
  }

  void _regenerate(StratumChatMessageData message) {
    _report('onRegeneratePressed');
    final reply = _replies[_answered++ % _replies.length].of(context);
    setState(() => _beginStream(message.id, reply));
  }

  // MARK: Messages

  void _put(StratumChatMessageData message) {
    final exists = _messages.any((other) => other.id == message.id);
    _messages = exists
        ? [
            for (final other in _messages)
              if (other.id == message.id) message else other,
          ]
        : [..._messages, message];
  }

  void _replace(
    String id,
    StratumChatMessageData Function(StratumChatMessageData message) update,
  ) {
    _messages = [
      for (final message in _messages)
        if (message.id == id) update(message) else message,
    ];
  }

  List<StratumChatMessageData> _without(String id) => [
    for (final message in _messages)
      if (message.id != id) message,
  ];

  void _delete(StratumChatMessageData message) => setState(
    () => _replace(message.id, (other) => other.copyWith(deleted: true)),
  );

  void _submitEdit(String text) {
    _report('onEditSubmitted');
    final target = _editing ?? widget.args.editing.build(context);
    setState(() {
      _editing = null;
      if (target == null) return;
      _replace(
        target.id,
        (message) => message.copyWith(text: text, editedAt: DateTime.now()),
      );
    });
  }

  void _cancelEdit() {
    _report('onEditCancelled');
    setState(() => _editing = null);
  }

  void _toggleReaction(String id, String emoji) => setState(
    () => _replace(
      id,
      (message) =>
          message.copyWith(reactions: _toggled(message.reactions, emoji)),
    ),
  );

  List<StratumChatReaction> _toggled(
    List<StratumChatReaction> reactions,
    String emoji,
  ) {
    final current = reactions.where((r) => r.emoji == emoji).firstOrNull;
    if (current == null) {
      return [
        ...reactions,
        StratumChatReaction(emoji: emoji, count: 1, mine: true),
      ];
    }
    final count = current.count + (current.mine ? -1 : 1);
    return [
      for (final reaction in reactions)
        if (reaction.emoji != emoji)
          reaction
        else if (count > 0)
          reaction.copyWith(count: count, mine: !current.mine),
    ];
  }

  void _addReaction(StratumChatMessageData message) {
    final mine = {
      for (final reaction in message.reactions)
        if (reaction.mine) reaction.emoji,
    };
    final emoji = _emojis.where((e) => !mine.contains(e)).firstOrNull;
    if (emoji != null) _toggleReaction(message.id, emoji);
  }

  void _copy(String? text) {
    unawaited(Clipboard.setData(ClipboardData(text: text ?? '')));
    _say(_copiedNote.of(context));
  }

  // MARK: Older messages and incoming ones

  void _loadOlder() {
    _report('onLoadOlder');
    if (_loadingOlder) return;
    _loadingOlder = true;
    _later(_loadAfter, () {
      final first = sampleChatFirstNumber - _olderBatch * (_olderLoads + 1);
      _messages = [
        ...sampleChatThread(context, _olderBatch, first: first),
        ..._messages,
      ];
      _loadingOlder = false;
      if (++_olderLoads >= _olderBatches) _hasOlder = false;
    });
  }

  StratumChatFirstLoad get _firstLoad {
    if (_retryingLoad) return StratumChatFirstLoad.loading;
    final knob = widget.args.firstLoad;
    return _recoveredFrom == knob ? StratumChatFirstLoad.done : knob;
  }

  void _retryFirstLoad() {
    _report('onLoadRetryPressed');
    final knob = widget.args.firstLoad;
    setState(() => _retryingLoad = true);
    _later(_loadAfter, () {
      _retryingLoad = false;
      _recoveredFrom = knob;
    });
  }

  void _receive() {
    final number = _received++;
    final kind = number % _incoming.length;
    final message = StratumChatMessageData(
      id: 'in$number',
      author: sampleChatOther(context),
      time: DateTime.now(),
      text: _incoming[kind].of(context),
      attachments: kind == 1
          ? [...sampleMedia(context, 2), ...sampleFiles(context, 1)]
          : const [],
      replyTo: kind == 2 ? _earlierId : null,
    );
    setState(() => _messages = [..._messages, message]);
  }

  void _loadQuoted(String id) {
    _report('onQuotedMessageRequested');
    if (id != _earlierId || _messages.any((message) => message.id == id)) {
      return;
    }
    final earlier = StratumChatMessageData(
      id: _earlierId,
      author: sampleChatOther(context),
      time: sampleChatNow.subtract(_earlierAge),
      text: _earlierText.of(context),
    );
    setState(() => _messages = [earlier, ..._messages]);
  }

  // MARK: Uploads

  List<StratumChatUpload> get _uploads {
    final preset = widget.args.uploads.build(context) ?? const [];
    return [
      for (final upload in preset)
        if (!_removedUploads.contains(upload.id)) upload,
      ..._attached,
    ];
  }

  void _attachFile() {
    _report('onAttachFilePressed');
    final file = sampleFileUpload(context);
    if (_uploads.any((upload) => upload.id == file.id)) return;
    setState(() => _attached.add(file));
  }

  void _removeUpload(StratumChatUpload upload) {
    _report('onUploadRemoved');
    setState(() {
      _removedUploads.add(upload.id);
      _attached.removeWhere((other) => other.id == upload.id);
    });
  }

  /// A sent message takes the composer's files with it.
  void _forgetUploads() {
    _removedUploads.addAll(_uploads.map((upload) => upload.id));
    _attached.clear();
  }

  // MARK: Menu

  void _openMenu(StratumChatMessageData message, Offset globalPosition) {
    final stage = _stageKey.currentContext?.findRenderObject();
    final items = _menuFor(message);
    if (stage is! RenderBox || items.isEmpty) return;
    setState(() {
      _menuAt = stage.globalToLocal(globalPosition);
      _menuItems = items;
    });
  }

  List<ChatMenuItem> _menuFor(StratumChatMessageData message) {
    if (message.deleted) return const [];
    final text = message.text;
    final canEdit =
        text != null && !message.streaming && message.author.id == _me.id;
    return [
      if (text != null)
        ChatMenuItem(
          label: _copyItem.of(context),
          onPressed: () => _copy(text),
        ),
      if (canEdit)
        ChatMenuItem(
          label: _editItem.of(context),
          onPressed: () => setState(() => _editing = message),
        ),
      if (!message.streaming)
        ChatMenuItem(
          label: _deleteItem.of(context),
          onPressed: () => _delete(message),
        ),
      ChatMenuItem(
        label: _reactItem.of(context),
        onPressed: () => _addReaction(message),
      ),
    ];
  }

  void _closeMenu() => setState(() => _menuItems = null);

  // MARK: Toolbar

  void _clear() => setState(() {
    _cancelTimers();
    _typing = 0;
    _hasOlder = false;
    _loadingOlder = false;
    _menuItems = null;
    _editing = null;
    _messages = const [];
  });

  void _reset() => setState(() {
    _cancelTimers();
    _typing = 0;
    _sent = 0;
    _answered = 0;
    _received = 0;
    _olderLoads = 0;
    _loadingOlder = false;
    _failNext = false;
    _retryingLoad = false;
    _recoveredFrom = null;
    _pendingReply = null;
    _note = null;
    _menuItems = null;
    _editing = null;
    _removedUploads.clear();
    _attached.clear();
    _messages = widget.args.messages.valueOf(context);
    _hasOlder = _messages.isNotEmpty;
  });

  Widget _toolbar(BuildContext context) => Padding(
    padding: const EdgeInsets.all(8),
    child: WrapLayout(
      alignment: WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.center,
      gap: 8,
      runGap: 8,
      children: [
        if (_note case final note?)
          Semantics(liveRegion: true, child: Text(note)),
        _action(_receiveLabel.of(context), _receive),
        StratumButton(
          label: (_failNext ? _failArmedLabel : _failNextLabel).of(context),
          style: _failNext
              ? StratumButtonStyle.filledBrand
              : StratumButtonStyle.outline,
          onPressed: () => setState(() => _failNext = !_failNext),
        ),
        _action(_clearLabel.of(context), _clear),
        _action(_resetLabel.of(context), _reset),
      ],
    ),
  );

  Widget _action(String label, VoidCallback onPressed) => StratumButton(
    label: label,
    style: StratumButtonStyle.outline,
    onPressed: onPressed,
  );

  @override
  Widget build(BuildContext context) {
    final args = widget.args;
    final pressable = args.pressable;
    return ColumnLayout(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _toolbar(context),
        Expanded(
          child: Stack(
            key: _stageKey,
            children: [
              Positioned.fill(child: _view(context, args, pressable)),
              if (_menuItems case final items?)
                Positioned.fill(
                  child: ChatMessageMenu(
                    position: _menuAt,
                    items: items,
                    onClose: _closeMenu,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _view(BuildContext context, ChatViewKnobsArgs args, bool pressable) =>
      StratumChatView(
        messages: _messages,
        currentUser: args.currentUser.valueOf(context),
        thread: args.thread.valueOf(context),
        uploads: _uploads,
        typingUsers: _typing > 0
            ? const [_assistant]
            : args.typingUsers.build(context) ?? const [],
        editing: _editing ?? args.editing.build(context),
        firstLoad: _firstLoad,
        hasOlder: args.hasOlder || _hasOlder,
        now: args.now.build(context),
        errorText: args.errorText.build(context),
        placeholder: args.placeholder,
        fieldLabel: args.fieldLabel,
        emptyLabel: args.emptyLabel,
        loadErrorText: args.loadErrorText,
        retryLabel: args.retryLabel,
        jumpToLatestLabel: args.jumpToLatestLabel,
        newMessagesLabel: args.newMessagesLabel.build(context),
        typingLabel: args.typingLabel.build(context),
        replyLabel: args.replyLabel,
        editedLabel: args.editedLabel,
        deletedLabel: args.deletedLabel,
        replyToLabel: args.replyToLabel.build(context),
        closeLabel: args.closeLabel,
        originalMessageLabel: args.originalMessageLabel,
        messageOptionsLabel: args.messageOptionsLabel,
        stopLabel: args.stopLabel,
        copyLabel: args.copyLabel,
        regenerateLabel: args.regenerateLabel,
        alertNoteLabel: args.alertNoteLabel,
        alertTipLabel: args.alertTipLabel,
        alertImportantLabel: args.alertImportantLabel,
        alertWarningLabel: args.alertWarningLabel,
        alertCautionLabel: args.alertCautionLabel,
        onSend: _send,
        onLoadOlder: _loadOlder,
        onLoadRetryPressed: _retryFirstLoad,
        onJumpToUnreadPressed: reportCallback(context, 'onJumpToUnreadPressed'),
        onRetryPressed: pressable ? _retry : null,
        onDiscardPressed: pressable ? _discard : null,
        onReply: pressable ? _onReply : null,
        onReactionPressed: pressable ? _onReactionPressed : null,
        onEditSubmitted: _submitEdit,
        onEditCancelled: _cancelEdit,
        onQuotedMessageRequested: _loadQuoted,
        onStopPressed: _stop,
        onCopyPressed: pressable ? _onCopyPressed : null,
        onRegeneratePressed: pressable ? _regenerate : null,
        onCodeCopyPressed: _onCodeCopyPressed,
        onLinkOpened: _onLinkOpened,
        onLongPress: pressable ? _onLongPress : null,
        onSecondaryTap: pressable ? _onSecondaryTap : null,
        onMediaPressed: pressable ? _onMediaPressed : null,
        onFilePressed: pressable ? _onFilePressed : null,
        onUploadRemoved: _removeUpload,
        onAttachFilePressed: _attachFile,
        onTakePhotoPressed: () => _tool('onTakePhotoPressed', _cameraNote),
        onAddMediaPressed: () => _tool('onAddMediaPressed', _mediaNote),
        onAddEmojiPressed: () => _tool('onAddEmojiPressed', _emojiNote),
        customStyle: args.customStyle.build(context),
      );

  void _onReply(StratumChatMessageData message) {
    _report('onReply');
    _pendingReply = message.id;
  }

  void _onReactionPressed(
    StratumChatMessageData message,
    StratumChatReaction reaction,
  ) {
    _report('onReactionPressed');
    _toggleReaction(message.id, reaction.emoji);
  }

  void _onCopyPressed(StratumChatMessageData message) {
    _report('onCopyPressed');
    _copy(message.text);
  }

  void _onCodeCopyPressed(String code) {
    _report('onCodeCopyPressed');
    _copy(code);
  }

  void _onLinkOpened(String url) {
    _report('onLinkOpened');
    _say('${_openedNote.of(context)} $url');
  }

  void _onLongPress(StratumChatMessageData message, Offset at) {
    _report('onLongPress');
    _openMenu(message, at);
  }

  void _onSecondaryTap(StratumChatMessageData message, Offset at) {
    _report('onSecondaryTap');
    _openMenu(message, at);
  }

  void _onMediaPressed(StratumChatAttachmentMedia media) {
    _report('onMediaPressed');
    _say('${_openedNote.of(context)} ${media.name ?? media.id}');
  }

  void _onFilePressed(StratumChatAttachmentFile file) {
    _report('onFilePressed');
    _say('${_openedNote.of(context)} ${file.name}');
  }

  void _tool(String name, SampleText note) {
    _report(name);
    _say(note.of(context));
  }
}
