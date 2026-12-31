import 'dart:async' show Completer, StreamSubscription, Timer, unawaited;
import 'dart:math' as math;

import 'package:clock/clock.dart';
import 'package:flutter/rendering.dart'
    show
        RenderProxyBox,
        RenderSliver,
        RenderSliverMultiBoxAdaptor,
        RenderViewportBase;
import 'package:flutter/scheduler.dart' show SchedulerBinding, SchedulerPhase;
import 'package:flutter/semantics.dart' show Assertiveness, SemanticsService;
import 'package:flutter_chat_core/flutter_chat_core.dart' as core;
import 'package:flutter_chat_ui/flutter_chat_ui.dart' as engine;
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/date_words.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/stratum_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_attachment.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_first_load.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_message_data.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_reaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_send_status.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_upload.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_user.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat_view/stratum_chat_view_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/device_window.dart';
import 'package:flutter_stratum_ui/src/components/common/style/conversation_motion.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_divider.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_fill.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_grouping.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_message.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_message_input.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_reactions.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_reply_bar.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_send_flight.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_stream_reveal.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_typing_indicator.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/markdown/chat_markdown.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/markdown/chat_markdown_speech.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/view/chat_core_mapping.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/view/chat_scroll_controller.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/view/chat_view_scope.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/loading_more/loading_more.dart';
import 'package:flutter_stratum_ui/src/components/feedback/skeleton/skeleton.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// How far from the end, in logical px, the list still counts as sitting at
/// the bottom.
const double _bottomTolerance = 2;

/// The words a skeleton message draws its shapes from; nothing reads them.
const String _boneText =
    'A message that wraps onto a second line of its bubble';

/// The sender a skeleton message draws; nothing reads it.
const String _boneSender = 'Placeholder';

/// Which side each skeleton message sits on, from the top.
const List<bool> _boneSides = [false, true, false, true, false];

/// The scale a pill or button starts from when it pops in.
const double _popFrom = 0.8;

/// The widest the list content grows on a wide window, in logical px.
const double _contentWidth = 720;

/// Shows a conversation: the messages in a list that opens at the newest one,
/// and the composer under it.
///
/// Also called: Chat screen, Message list.
///
/// The view takes [messages] oldest first and [currentUser], whose messages
/// sit at the end edge. It owns the scrolling and none of the data: it asks
/// the app for older messages with [onLoadOlder] while [hasOlder], and the
/// app answers by passing a longer [messages] list. The list opens at the
/// newest message, follows a message that arrives while it sits at the bottom
/// and one the reader sends from anywhere, and holds its place while the
/// reader looks back: a pill then counts the messages from others and a tap on
/// it jumps to the first of them. A jump button returns to the newest message
/// once the list sits more than one viewport above it.
///
/// Consecutive messages of one sender within 5 minutes form a group that
/// shows its avatar and time on its last message, and a divider reads Today,
/// Yesterday, or a short date where the day changes. A bubble hugs its content
/// up to 75% of the content width, which stays near 720 px and centred in a
/// wide window; in a sheet or side panel the view fills its parent, and the
/// composer sits above the keyboard and the safe area. Times and day words
/// read again as they age while [now] is null.
///
/// Pass a new [messages] list on each change; the view compares by message id,
/// so ids must be unique and stay the same for one message. [firstLoad] shows a
/// skeleton while the first messages load and an error text with Retry when
/// that load failed. The composer sends nothing itself: [onSend] gets the typed
/// text, and the app puts the message in [messages].
///
/// [onReply] starts a reply by a Reply button, a swipe of the bubble, or the
/// screen reader's Reply action, and a bar over the composer shows the quoted
/// message until Esc, its ×, or the send; [onReply] fires with that message
/// right before [onSend]. A message whose reply target is loaded shows a quote
/// that jumps to it. Chips show [StratumChatMessageData.reactions] and
/// [onReactionPressed] reports a tap. [typingUsers] names who types, [editing]
/// loads a message into the composer for [onEditSubmitted], and [onLongPress]
/// and [onSecondaryTap] report where a menu belongs: the view draws none.
///
/// A message with [StratumChatMessageData.isAssistant] draws its text as
/// markdown with Copy and Regenerate buttons ([onCopyPressed],
/// [onRegeneratePressed]), and reveals it at a steady pace while it
/// [StratumChatMessageData.streaming]. While any message streams, the send
/// button reads Stop and [onStopPressed] reports its press.
///
/// ## Use when
///
/// - A screen holds one thread the user reads and writes in
///
/// ## Don't use when
///
/// - Only one message shows; use the chat message instead
/// - Replies to a post show as a thread under it; use the comments block
///   instead
///
/// ## Accessibility
///
/// - Each message reads as its own node, with its pictures, files, time, and
///   status after it
/// - A message from another person is announced politely as "sender: text"
///   when it arrives, never the reader's own, and a send that turns failed is
///   announced at once, assertively, as "Message not sent. Retry"; neither
///   moves the focus, and both reach the reader whether or not the message is
///   in the built part of the list
/// - The pill reads its count as text, such as "3 new messages", and both it
///   and the jump button are buttons the keyboard reaches before the composer
/// - The loading skeleton reads as one busy node, and the failed first load
///   announces its error text
/// - A button shows only when its callback is set, so none is dead; the view
///   keeps only the state of the open reply bar and of an edit it ended, and
///   tells the app of the second through [onEditCancelled]
/// - The list scrolls, jumps, and pops its buttons at once while motion is
///   reduced
class StratumChatView extends StratumStatefulWidget {
  const new({
    super.key,
    required this.messages,
    required this.currentUser,
    required this.thread,
    this.uploads = const [],
    this.typingUsers = const [],
    this.editing,
    this.firstLoad = StratumChatFirstLoad.done,
    this.hasOlder = false,
    this.now,
    this.errorText,
    this.placeholder,
    this.fieldLabel,
    this.emptyLabel,
    this.loadErrorText,
    this.retryLabel,
    this.jumpToLatestLabel,
    this.newMessagesLabel,
    this.typingLabel,
    this.replyLabel,
    this.editedLabel,
    this.deletedLabel,
    this.replyToLabel,
    this.closeLabel,
    this.originalMessageLabel,
    this.messageOptionsLabel,
    this.stopLabel,
    this.copyLabel,
    this.regenerateLabel,
    this.alertNoteLabel,
    this.alertTipLabel,
    this.alertImportantLabel,
    this.alertWarningLabel,
    this.alertCautionLabel,
    this.onSend,
    this.onLoadOlder,
    this.onLoadRetryPressed,
    this.onJumpToUnreadPressed,
    this.onRetryPressed,
    this.onDiscardPressed,
    this.onReply,
    this.onReactionPressed,
    this.onEditSubmitted,
    this.onEditCancelled,
    this.onQuotedMessageRequested,
    this.onStopPressed,
    this.onCopyPressed,
    this.onRegeneratePressed,
    this.onCodeCopyPressed,
    this.onLinkOpened,
    this.onLongPress,
    this.onSecondaryTap,
    this.onMediaPressed,
    this.onFilePressed,
    this.onUploadRemoved,
    this.onAttachFilePressed,
    this.onTakePhotoPressed,
    this.onAddMediaPressed,
    this.onAddEmojiPressed,
    this.customStyle,
  }) : assert(
         emptyLabel != '' &&
             loadErrorText != '' &&
             retryLabel != '' &&
             jumpToLatestLabel != '',
         'StratumChatView labels must not be empty.',
       ),
       assert(
         placeholder != '' && fieldLabel != '' && errorText != '',
         'StratumChatView composer labels must not be empty.',
       ),
       assert(
         replyLabel != '' &&
             editedLabel != '' &&
             deletedLabel != '' &&
             closeLabel != '' &&
             originalMessageLabel != '' &&
             messageOptionsLabel != '',
         'StratumChatView message labels must not be empty.',
       ),
       assert(
         stopLabel != '' && copyLabel != '' && regenerateLabel != '',
         'StratumChatView assistant labels must not be empty.',
       ),
       assert(
         alertNoteLabel != '' &&
             alertTipLabel != '' &&
             alertImportantLabel != '' &&
             alertWarningLabel != '' &&
             alertCautionLabel != '',
         'StratumChatView alert labels must not be empty.',
       );

  /// The messages of the thread, oldest first. Pass a new list on each change;
  /// message ids must be unique.
  final List<StratumChatMessageData> messages;

  /// Who the reader is; their messages sit at the end edge and never count as
  /// unread.
  final StratumChatUser currentUser;

  /// The name of the thread, which names the composer's field for a screen
  /// reader. A different name means another conversation: the view starts over
  /// with the new [messages], opens at the newest message, and drops the draft,
  /// the reply, and the unread count of the old thread.
  final String thread;

  /// The files attached to the message the reader is writing, one chip each in
  /// the composer.
  final List<StratumChatUpload> uploads;

  /// Who is typing; the indicator under the list names each of them, and shows
  /// nothing while the list is empty.
  ///
  /// Its three dots loop while anyone types, so `pumpAndSettle` in a test never
  /// settles; pump a fixed duration instead.
  final List<StratumChatUser> typingUsers;

  /// The message in edit mode. A non-null value loads its text into the
  /// composer, and a send then calls [onEditSubmitted]. Esc ends the edit
  /// inside the view, clears the composer, and leaves the message as it was;
  /// pass null to end it from the app, and a different message to start
  /// another.
  final StratumChatMessageData? editing;

  /// Where the first load of messages stands; the view shows its messages only
  /// once it is [StratumChatFirstLoad.done].
  final StratumChatFirstLoad firstLoad;

  /// Whether the app holds messages older than the first of [messages]; only
  /// then does reaching the top call [onLoadOlder] and show the spinner row.
  final bool hasOlder;

  /// The moment each message's time and day label count from. Null reads the
  /// clock, and the view words them again when a minute, an hour, or the day
  /// turns; a passed value is never refreshed by the view, so the app passes a
  /// new one to move it on.
  final DateTime? now;

  /// The error text under the composer's field; non-null draws its error
  /// look. Must not be empty.
  final String? errorText;

  /// The hint of the composer's field; null reads the built-in one. Must not
  /// be empty.
  final String? placeholder;

  /// The name of the composer's field for a screen reader; null reads
  /// "Message" and [thread]. Must not be empty.
  final String? fieldLabel;

  /// The text of an empty thread; null reads the built-in one. Must not be
  /// empty.
  final String? emptyLabel;

  /// The error text of a failed first load; null reads the built-in one. Must
  /// not be empty.
  final String? loadErrorText;

  /// The label of the Retry button of a failed first load; null reads the
  /// built-in one. Must not be empty.
  final String? retryLabel;

  /// The name of the jump-to-latest button; null reads the built-in one. Must
  /// not be empty.
  final String? jumpToLatestLabel;

  /// The text of the unread pill, given how many messages are unread; null
  /// reads the built-in one.
  final String Function(int count)? newMessagesLabel;

  /// The text of the typing indicator, given the names of everyone who types
  /// joined by commas; null reads the built-in one.
  final String Function(String names)? typingLabel;

  /// The name of the Reply button and the screen reader's Reply action; null
  /// reads the built-in one. Must not be empty.
  final String? replyLabel;

  /// The word beside the time of an edited message; null reads the built-in
  /// one. Must not be empty.
  final String? editedLabel;

  /// The text in place of a deleted message; null reads the built-in one. Must
  /// not be empty.
  final String? deletedLabel;

  /// The first line of the reply bar, given the name of the author the reply
  /// answers; null reads the built-in "Reply to" and the name.
  final String Function(String author)? replyToLabel;

  /// The name of the reply bar's × button; null reads the built-in one. Must
  /// not be empty.
  final String? closeLabel;

  /// The author a quote shows while its message is not in [messages]; null
  /// reads the built-in one. Must not be empty.
  final String? originalMessageLabel;

  /// The name of the screen reader's action that asks for a message's menu;
  /// null reads the built-in "Message options". Must not be empty.
  final String? messageOptionsLabel;

  /// The name of the send button while a response streams; null reads the
  /// built-in "Stop". Must not be empty.
  final String? stopLabel;

  /// The name of an assistant message's Copy button and of each code block's
  /// copy button; null reads the built-in "Copy". Must not be empty.
  final String? copyLabel;

  /// The name of an assistant message's Regenerate button; null reads the
  /// built-in "Regenerate". Must not be empty.
  final String? regenerateLabel;

  /// The title of a note alert in an assistant message; null reads the
  /// built-in word. Must not be empty.
  final String? alertNoteLabel;

  /// The title of a tip alert in an assistant message; null reads the
  /// built-in word. Must not be empty.
  final String? alertTipLabel;

  /// The title of an important alert in an assistant message; null reads the
  /// built-in word. Must not be empty.
  final String? alertImportantLabel;

  /// The title of a warning alert in an assistant message; null reads the
  /// built-in word. Must not be empty.
  final String? alertWarningLabel;

  /// The title of a caution alert in an assistant message; null reads the
  /// built-in word. Must not be empty.
  final String? alertCautionLabel;

  /// Called with the typed text when the reader sends; null leaves send
  /// disabled.
  final ValueChanged<String>? onSend;

  /// Called when the reader reaches the top while [hasOlder]; the spinner row
  /// shows until the app passes a longer [messages] list or ends [hasOlder].
  final VoidCallback? onLoadOlder;

  /// Called when Retry of a failed first load is pressed; null shows no Retry.
  final VoidCallback? onLoadRetryPressed;

  /// Called when the pill is tapped, once the list starts to jump to the first
  /// unread message.
  final VoidCallback? onJumpToUnreadPressed;

  /// Called with the failed message when its Retry is pressed; null shows no
  /// Retry.
  final ValueChanged<StratumChatMessageData>? onRetryPressed;

  /// Called with the failed message when its discard icon is pressed; null
  /// shows none.
  final ValueChanged<StratumChatMessageData>? onDiscardPressed;

  /// Called with the message a reader answers, when the reply is sent: right
  /// before [onSend], so the app attaches the quote to the message it makes.
  /// A reply the reader dropped with Esc or the × calls nothing.
  ///
  /// Null offers no way to start a reply: no Reply button, no swipe, no
  /// screen reader action. The reply bar shows over the composer from the
  /// moment the reader starts one, until the send or the drop.
  final ValueChanged<StratumChatMessageData>? onReply;

  /// Called with the message and the reaction whose chip is pressed; the app
  /// toggles it and passes the new [messages] back. Null makes each chip
  /// plain.
  final void Function(
    StratumChatMessageData message,
    StratumChatReaction reaction,
  )?
  onReactionPressed;

  /// Called with the new text when the reader sends while [editing] is set;
  /// null leaves send disabled in edit mode.
  final ValueChanged<String>? onEditSubmitted;

  /// Called when the view ends the edit of [editing] by Esc, or when a reply
  /// starts over it; the app must then set [editing] to null. Passing the same
  /// message again with no null in between does not restart the edit: the edit
  /// starts again when [editing] holds another message or follows a null.
  final VoidCallback? onEditCancelled;

  /// Called with the id of the quoted message when the reader taps a quote
  /// whose message is not in [messages], so the app can load it; null makes
  /// such a quote plain.
  final ValueChanged<String>? onQuotedMessageRequested;

  /// Called when the reader presses Stop, which the send button turns into
  /// while any message of [messages] streams; null keeps the send button.
  final VoidCallback? onStopPressed;

  /// Called with the assistant message whose Copy button was pressed; the app
  /// writes the clipboard, the view never does. Null shows no Copy button.
  final ValueChanged<StratumChatMessageData>? onCopyPressed;

  /// Called with the finished assistant message whose Regenerate button was
  /// pressed; a message that still streams offers none. Null shows no
  /// Regenerate button.
  final ValueChanged<StratumChatMessageData>? onRegeneratePressed;

  /// Called with the code of the block whose copy button was pressed in an
  /// assistant message, also while its fence is still open; null draws no
  /// copy button on a code block.
  final ValueChanged<String>? onCodeCopyPressed;

  /// Called with the URL of a link of an assistant message that the reader
  /// activated. Only an absolute http, https, or mailto URL is a link; any
  /// other URL, and every link while this is null, reads as plain text.
  final ValueChanged<String>? onLinkOpened;

  /// Called with the message and the global position of a long press on it;
  /// the view draws no menu, the app draws its own there.
  final void Function(StratumChatMessageData message, Offset globalPosition)?
  onLongPress;

  /// Called with the message and the global position of a click on it with the
  /// secondary button; the view draws no menu, the app draws its own there.
  final void Function(StratumChatMessageData message, Offset globalPosition)?
  onSecondaryTap;

  /// Called with the picture a reader taps; null leaves each picture plain.
  /// The "+N" count of the pictures a message does not show is plain text in
  /// the view, so the app opens the whole set from a picture that shows.
  final ValueChanged<StratumChatAttachmentMedia>? onMediaPressed;

  /// Called with the file a reader taps; null leaves each file name plain.
  /// The "+N" count of the files a message does not show is plain text in the
  /// view, so the app opens the whole set from a file that shows.
  final ValueChanged<StratumChatAttachmentFile>? onFilePressed;

  /// Called with the upload whose remove button is pressed; null draws no
  /// remove button.
  final ValueChanged<StratumChatUpload>? onUploadRemoved;

  /// Called when the composer's file tool is pressed; null hides the tool.
  final VoidCallback? onAttachFilePressed;

  /// Called when the composer's camera tool is pressed; null hides the tool.
  final VoidCallback? onTakePhotoPressed;

  /// Called when the composer's media tool is pressed; null hides the tool.
  final VoidCallback? onAddMediaPressed;

  /// Called when the composer's emoji tool is pressed; null hides the tool.
  final VoidCallback? onAddEmojiPressed;

  /// The looks of what the view itself paints over the theme's: the empty and
  /// error text, the unread pill, and the jump button.
  final StratumChatViewCustomStyle? customStyle;

  @override
  State<StratumChatView> createState() => _StratumChatViewState();
}

class _StratumChatViewState extends State<StratumChatView> {
  late final core.InMemoryChatController _controller;
  late Map<String, StratumChatMessageData> _index;
  late Map<String, ChatRow> _rows;
  Timer? _refresh;
  final Map<String, BuildContext> _anchors = {};
  final List<String> _unread = [];
  Completer<void>? _olderArrival;
  late final StreamSubscription<core.ChatOperation> _operations;
  final ChatScrollController _scroll = ChatScrollController();
  final Set<String> _followIds = {};
  final Set<String> _heldIds = {};
  bool _following = false;

  /// Counts the runs to the newest message, so only the latest one ends
  /// [_following].
  int _followRun = 0;

  /// What to do with the reader's place when the next set of the whole list
  /// arrives; the list lays out only after the engine has taken the set, so
  /// the place is dealt with when the set arrives.
  VoidCallback? _placeOnSet;
  bool _loadingOlder = false;
  final TextEditingController _input = TextEditingController();
  final FocusNode _focus = FocusNode();
  String? _replyId;
  double _typingHeight = 0;
  bool _editEnded = false;
  final Map<String, double> _revealed = {};

  /// The messages on screen whose first reaction arrived with the last update.
  /// A message takes its id out when it builds the chips, so only that build
  /// pops them in; a message scrolled off screen, or back on screen later,
  /// shows them at once.
  final Set<String> _poppedIn = {};
  final GlobalKey _bodyKey = GlobalKey();
  final GlobalKey _composerKey = GlobalKey();
  final List<OverlayEntry> _flights = [];

  @override
  void initState() {
    super.initState();
    assert(() {
      _assertIdsUnique(widget.messages);
      return true;
    }(), 'StratumChatView.messages must have unique ids');
    _index = indexChatMessages(widget.messages);
    _rows = _rowsOf(widget.messages);
    _controller = core.InMemoryChatController(
      messages: [for (final data in widget.messages) toChatCoreMessage(data)],
    );
    _operations = _controller.operationsStream.listen(_onOperation);
    final editing = widget.editing;
    if (editing != null) _loadEdit(editing);
    _scheduleRefresh();
  }

  @override
  void didUpdateWidget(StratumChatView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final loaded = widget.firstLoad != oldWidget.firstLoad;
    final switched = widget.thread != oldWidget.thread;
    if (_repeatsIdInDebug) return;
    if (switched) _startOver();
    _syncEditing(oldWidget.editing);
    _keepPlaceThroughTyping(oldWidget);
    if (!identical(oldWidget.messages, widget.messages)) {
      _syncMessages(
        oldWidget.messages,
        announce: !loaded && !switched,
        switched: switched,
      );
    }
    if (loaded) _restart();
    if (!widget.hasOlder) _finishOlderLoad();
    if (loaded ||
        widget.now != oldWidget.now ||
        !identical(oldWidget.messages, widget.messages)) {
      _scheduleRefresh();
    }
  }

  @override
  void dispose() {
    for (final flight in _flights) {
      flight
        ..remove()
        ..dispose();
    }
    _flights.clear();
    _refresh?.cancel();
    _finishOlderLoad();
    unawaited(_operations.cancel());
    _controller.dispose();
    _scroll.dispose();
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// Whether a debug build holds a repeated id; [build] raises it, because an
  /// error thrown from [didUpdateWidget] leaves the element tree half-swapped.
  bool get _repeatsIdInDebug {
    var repeats = false;
    assert(() {
      final seen = <String>{};
      repeats = widget.messages.any((data) => !seen.add(data.id));
      return true;
    }(), 'the debug check for a repeated id');
    return repeats;
  }

  bool get _editActive => widget.editing != null && !_editEnded;

  StratumChatMessageData? get _replyTarget {
    final id = _replyId;
    return id == null ? null : _index[id];
  }

  /// Loads the text of a message the app put in edit mode, or empties the
  /// composer when the app ended it, and starts the Esc state over.
  void _syncEditing(StratumChatMessageData? previous) {
    final now = widget.editing;
    if (previous?.id == now?.id) return;
    _editEnded = false;
    if (now == null) {
      _input.clear();
    } else {
      _loadEdit(now);
    }
  }

  void _loadEdit(StratumChatMessageData message) {
    final text = message.text ?? '';
    _input.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    _focus.requestFocus();
  }

  /// Keeps a reader who looks back where they are while the typing line shows
  /// or goes: the line takes its height from the list, and the list is
  /// reversed, so its content moves with the offset and the offset follows by
  /// that height in the same layout.
  void _keepPlaceThroughTyping(StratumChatView oldWidget) {
    final shows = widget.typingUsers.isNotEmpty;
    if (shows == oldWidget.typingUsers.isNotEmpty || _nearBottom) return;
    _scroll.keepPlaceOnLayout(() => shows ? _typingHeight : -_typingHeight);
  }

  void _startReply(StratumChatMessageData message) {
    if (_editActive) _endEdit();
    setState(() => _replyId = message.id);
    _focus.requestFocus();
  }

  /// Ends the edit inside the view, clears the composer, and tells the app.
  void _endEdit() {
    setState(() => _editEnded = true);
    _input.clear();
    widget.onEditCancelled?.call();
  }

  /// Esc or the × of the bar: ends the edit when one is live, else drops the
  /// reply, and keeps the focus in the field, where the × is gone.
  void _cancelCompose() {
    if (_editActive) {
      _endEdit();
    } else {
      setState(() => _replyId = null);
    }
    _focus.requestFocus();
  }

  void _send(String text) {
    if (_editActive) {
      setState(() => _editEnded = true);
      widget.onEditSubmitted?.call(text);
      return;
    }
    final target = _replyTarget;
    if (target != null) {
      widget.onReply?.call(target);
      setState(() => _replyId = null);
    }
    _flySend(text);
    widget.onSend?.call(text);
  }

  /// Flies a bubble with [text] from the composer to the list's newest
  /// position over the app's overlay, unless motion is reduced, the text is
  /// blank, or there is no overlay or no laid-out view to fly across.
  void _flySend(String text) {
    final vertical = conversationMotion(
      context,
      ConversationMoment.sendFlightVertical,
    );
    if (text.trim().isEmpty || vertical.duration == Duration.zero) return;
    final overlay = Overlay.maybeOf(context);
    final box = overlay?.context.findRenderObject();
    final composer = _composerKey.currentContext?.findRenderObject();
    final body = _bodyKey.currentContext?.findRenderObject();
    if (overlay == null ||
        box is! RenderBox ||
        composer is! RenderBox ||
        body is! RenderBox ||
        !composer.attached ||
        !body.attached) {
      return;
    }
    final theme = StratumTheme.of(context);
    Rect rectOf(RenderBox target) => Rect.fromPoints(
      box.globalToLocal(target.localToGlobal(Offset.zero)),
      box.globalToLocal(
        target.localToGlobal(target.size.bottomRight(Offset.zero)),
      ),
    );
    final from = rectOf(composer);
    final to = rectOf(body).deflate(theme.space.md);
    final horizontal = conversationMotion(
      context,
      ConversationMoment.sendFlightHorizontal,
    );
    final direction = Directionality.of(context);
    final padding = EdgeInsetsDirectional.symmetric(
      horizontal: theme.space.md,
      vertical: theme.space.sm,
    );
    final style = StratumTextStyle.paragraph.s14.regular.colorPrimary
        .build(context)
        .copyWith(color: theme.color.text.defaults.primaryOnColor);
    late final OverlayEntry entry;
    entry = OverlayEntry(
      // The app's overlay gives its entries no text style of their own.
      builder: (_) => Material(
        type: MaterialType.transparency,
        child: ChatSendFlight(
          text: text,
          from: from,
          to: to,
          vertical: vertical,
          horizontal: horizontal,
          direction: direction,
          fill: outgoingChatFill(context, theme),
          textStyle: style,
          padding: padding,
          radius: theme.radius.md,
          onDone: () {
            _flights.remove(entry);
            entry
              ..remove()
              ..dispose();
          },
        ),
      ),
    );
    _flights.add(entry);
    overlay.insert(entry);
  }

  /// Fails a debug build, naming the id, when two of [messages] share an id,
  /// at the call that passed them rather than as an error of the list engine
  /// later.
  void _assertIdsUnique(List<StratumChatMessageData> messages) {
    final seen = <String>{};
    for (final data in messages) {
      assert(
        seen.add(data.id),
        'StratumChatView.messages: two messages share the id "${data.id}"; '
        'each id must be unique and stay the same for one message.',
      );
    }
  }

  /// Drops what belongs to the thread the view showed, for another thread: the
  /// reply, the unread count, the draft, an ended edit, and the reveals.
  void _startOver() {
    _restart();
    _input.clear();
    _editEnded = false;
    _revealed.clear();
  }

  void _restart() {
    _replyId = null;
    _followIds.clear();
    _heldIds.clear();
    _unread.clear();
  }

  /// Whether the list sits at its newest message, is on its way there, or has
  /// no list yet. The list is reversed, so its newest message is offset 0.
  bool get _nearBottom =>
      _followIds.isNotEmpty ||
      _following ||
      !_scroll.hasClients ||
      _scroll.position.extentBefore <= _bottomTolerance;

  void _syncMessages(
    List<StratumChatMessageData> previous, {
    required bool announce,
    required bool switched,
  }) {
    final next = widget.messages;
    final before = _index;
    _index = indexChatMessages(next);
    _poppedIn
      ..clear()
      ..addAll([
        for (final data in next)
          if (data.reactions.isNotEmpty &&
              (before[data.id]?.reactions.isEmpty ?? false) &&
              _anchors.containsKey(data.id))
            data.id,
      ]);
    _rows = _rowsOf(next);
    if (!_index.containsKey(_replyId)) _replyId = null;
    _revealed.removeWhere((id, _) => _index[id]?.deleted ?? true);
    if (announce && widget.firstLoad == StratumChatFirstLoad.done) {
      _announceChanges(before, next);
    }
    final start = switched ? null : _startOfPrevious(previous, next);
    if (start == null) {
      _replaceAll(next, switched: switched);
    } else {
      _applyEdits(previous, next, start);
    }
  }

  Map<String, ChatRow> _rowsOf(List<StratumChatMessageData> messages) => {
    for (final row in groupMessages(messages)) row.message.id: row,
  };

  /// Words the times and day labels again when the next of them would change,
  /// on a timer set for that moment; none while [StratumChatView.now] is
  /// passed or no message shows.
  void _scheduleRefresh() {
    _refresh?.cancel();
    _refresh = null;
    final messages = widget.messages;
    if (widget.now != null ||
        widget.firstLoad != StratumChatFirstLoad.done ||
        messages.isEmpty) {
      return;
    }
    final now = clock.now();
    var soonest = _rows.values.any((row) => row.dayBreak != null)
        ? untilNextDay(now)
        : null;
    for (final data in messages.reversed) {
      final wait = untilWordingChanges(data.time, now);
      if (wait == null) break;
      if (soonest == null || wait < soonest) soonest = wait;
    }
    if (soonest != null) _refresh = Timer(soonest, _refreshWords);
  }

  void _refreshWords() {
    if (!mounted) return;
    setState(() {});
    _scheduleRefresh();
  }

  /// Tells a screen reader what changed between [before] and the new
  /// messages: each new message from another person, politely, and each send
  /// that turned failed, assertively. The list builds only what is in view, so
  /// the view announces rather than the widgets it builds.
  ///
  /// Several messages that share none with [before] are a load, such as a
  /// thread the app swapped in, and announce nothing; one such message is an
  /// arrival, the first of an empty conversation included.
  void _announceChanges(
    Map<String, StratumChatMessageData> before,
    List<StratumChatMessageData> next,
  ) {
    final newest = next.lastIndexWhere((data) => before.containsKey(data.id));
    final replaced = newest < 0 && next.length > 1;
    final labels = builtInLabelsOf(context);
    for (var i = 0; i < next.length; i++) {
      final data = next[i];
      final old = before[data.id];
      if (old == null) {
        if (!replaced && i > newest) _announceArrival(data, labels);
        continue;
      }
      final failed =
          data.status == StratumChatSendStatus.failed &&
          old.status != StratumChatSendStatus.failed;
      if (failed) _announce(_failureText(labels), Assertiveness.assertive);
      if (old.streaming) _announceArrival(data, labels);
    }
  }

  /// Announces [data] when another person wrote it and its words are whole.
  void _announceArrival(StratumChatMessageData data, StratumLabels labels) {
    if (data.author.id == widget.currentUser.id || data.streaming) return;
    final body = data.deleted
        ? widget.deletedLabel ?? labels.messageDeletedLabel
        : _plainWords(data);
    final spoken = body == null || body.isEmpty
        ? data.author.name
        : '${data.author.name}: $body';
    _announce(spoken, Assertiveness.polite);
  }

  /// The words of [data] a screen reader and a quote show: an assistant's
  /// markdown reduced to plain words, any other message's text as it is.
  String? _plainWords(StratumChatMessageData data) =>
      data.isAssistant && data.text != null
      ? markdownToSpeech(data.text!)
      : data.text;

  /// The failure text: "Message not sent. Retry" when the view offers Retry or
  /// discard, else the plain failed word, so the text never names an action
  /// that is not there.
  String _failureText(StratumLabels labels) {
    final hasAction =
        widget.onRetryPressed != null || widget.onDiscardPressed != null;
    return hasAction ? labels.sendFailedAnnouncement : labels.failedLabel;
  }

  void _announce(String text, Assertiveness assertiveness) {
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        text,
        Directionality.of(context),
        assertiveness: assertiveness,
      ),
    );
  }

  /// Where [previous] sits in [next] as one unbroken run of the same ids, or
  /// null when [next] reorders, drops, or splits it.
  int? _startOfPrevious(
    List<StratumChatMessageData> previous,
    List<StratumChatMessageData> next,
  ) {
    if (previous.isEmpty) return 0;
    final start = next.indexWhere((data) => data.id == previous.first.id);
    if (start < 0 || start + previous.length > next.length) return null;
    for (var i = 0; i < previous.length; i++) {
      if (next[start + i].id != previous[i].id) return null;
    }
    return start;
  }

  void _replaceAll(
    List<StratumChatMessageData> next, {
    required bool switched,
  }) {
    final ids = {for (final data in next) data.id};
    _unread.removeWhere((id) => !ids.contains(id));
    _placeOnSet = switched ? _moveToNewest : _keepPlaceWhileLookingBack;
    unawaited(
      _controller.setMessages([
        for (final data in next) toChatCoreMessage(data),
      ], animated: false),
    );
    _finishOlderLoad();
  }

  void _applyEdits(
    List<StratumChatMessageData> previous,
    List<StratumChatMessageData> next,
    int start,
  ) {
    final end = start + previous.length;
    for (var i = 0; i < previous.length; i++) {
      final changed = next[start + i];
      if (previous[i] == changed) continue;
      _keepPlaceWhileLookingBack();
      unawaited(
        _controller.updateMessage(
          toChatCoreMessage(previous[i]),
          toChatCoreMessage(changed),
        ),
      );
    }
    if (start > 0) _insertOlder(next.sublist(0, start));
    if (end < next.length) _insertNewer(next.sublist(end));
  }

  void _insertOlder(List<StratumChatMessageData> older) {
    unawaited(
      _controller.insertAllMessages(
        [for (final data in older) toChatCoreMessage(data)],
        index: 0,
        animated: false,
      ),
    );
    _finishOlderLoad();
  }

  void _insertNewer(List<StratumChatMessageData> arrived) {
    final own = arrived.any((data) => data.author.id == widget.currentUser.id);
    final follow = own || _nearBottom;
    final counted = widget.firstLoad == StratumChatFirstLoad.done;
    final hold = counted && !follow;
    if (hold) {
      _heldIds.addAll([for (final data in arrived) data.id]);
      _keepPlace();
    }
    unawaited(
      _controller.insertAllMessages([
        for (final data in arrived) toChatCoreMessage(data),
      ], animated: !hold),
    );
    if (!counted) return;
    if (follow) {
      _followIds.addAll([for (final data in arrived) data.id]);
      return;
    }
    _unread.addAll([for (final data in arrived) data.id]);
  }

  Future<void> _loadOlder() {
    final arrival = _olderArrival = Completer<void>();
    setState(() => _loadingOlder = true);
    widget.onLoadOlder?.call();
    return arrival.future;
  }

  void _finishOlderLoad() {
    final arrival = _olderArrival;
    if (arrival != null && !arrival.isCompleted) arrival.complete();
    _olderArrival = null;
    _loadingOlder = false;
  }

  /// Follows a batch the view appended, or keeps the reader's place while it
  /// joins the bottom of the list.
  ///
  /// A batch that joins the bottom of the reversed list renumbers every built
  /// row, and the list moves those rows by extents only its layout knows. So
  /// the reader's place is kept during that layout, from a built message: the
  /// offset follows it in the same frame, and no frame shows it moved. The
  /// frame before, when the batch was passed, was kept the same way, for the
  /// newest message then drops its time line to the batch.
  ///
  /// Each operation is judged by the messages it carries: a batch the view
  /// appended at the bottom is kept or followed, while one inserted at the far
  /// older end of the reversed list moves no offset the reader looks at.
  void _onOperation(core.ChatOperation operation) {
    if (operation.type == core.ChatOperationType.set) {
      _placeOnSet?.call();
      _placeOnSet = null;
      return;
    }
    if (operation.type != core.ChatOperationType.insertAll) return;
    final ids = {
      for (final message in operation.messages ?? <core.Message>[]) message.id,
    };
    final held = ids.where(_heldIds.remove).toList();
    final followed = ids.where(_followIds.remove).toList();
    if (held.isNotEmpty) _keepPlace();
    if (followed.isNotEmpty) {
      SchedulerBinding.instance.addPostFrameCallback((_) => _scrollToEnd());
    }
  }

  /// Keeps the reader's place while a streamed message grows, when the list
  /// does not sit at its newest message.
  void _keepPlaceWhileLookingBack() {
    if (!_nearBottom) _keepPlace();
  }

  /// Takes the list to its newest message in the next layout, with no motion:
  /// the offset follows by its own distance from the newest message.
  void _moveToNewest() {
    if (!_scroll.hasClients) return;
    final offset = _scroll.position.pixels;
    _scroll.keepPlaceOnLayout(() => -offset);
  }

  /// Keeps the built messages where they sit through the next layout, judged
  /// by the one nearest the middle of the list that stays laid out; nothing
  /// when none is built.
  ///
  /// The layout lays every row out again from the first one it keeps, so all
  /// rows it keeps move by the same distance, and any of them can tell it. The
  /// one nearest the middle may itself drop out of the layout when a tall
  /// message joins the bottom.
  void _keepPlace() {
    final tops = _rowTopsFromMiddle();
    if (tops.isEmpty) return;
    _scroll.keepPlaceOnLayout(() {
      for (final MapEntry(key: id, value: before) in tops.entries) {
        final after = _rowTop(id);
        if (after != null) return after - before;
      }
      return null;
    });
  }

  /// The top of each built message's row in the scroll content, from the one
  /// nearest the middle of the list outward.
  Map<String, double> _rowTopsFromMiddle() {
    final box = context.findRenderObject();
    if (!_scroll.hasClients || box is! RenderBox || !box.hasSize) return {};
    final middle = box.localToGlobal(Offset.zero).dy + box.size.height / 2;
    final gaps = <String, double>{};
    for (final MapEntry(key: id, value: anchor) in _anchors.entries) {
      final dy = _anchorTop(anchor);
      if (dy != null) gaps[id] = (dy - middle).abs();
    }
    final ids = gaps.keys.toList()
      ..sort((a, b) => gaps[a]!.compareTo(gaps[b]!));
    return {for (final id in ids) id: ?_rowTop(id)};
  }

  double? _anchorTop(BuildContext anchor) {
    final box = anchor.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero).dy;
  }

  /// Where the top of message [id]'s row sits in the list's scroll content,
  /// as the last layout placed it: the start of the row above it, the list
  /// being reversed. Null when either row is not laid out.
  ///
  /// The top holds the words the reader looks at, while the bottom of the
  /// newest message drops its time line when the next one joins its group.
  /// It reads no size, so the list may ask it in the middle of its layout.
  double? _rowTop(String id) {
    var row = _anchors[id]?.findRenderObject();
    while (row != null && row.parent is! RenderSliverMultiBoxAdaptor) {
      row = row.parent;
    }
    final list = row?.parent;
    final viewport = list?.parent;
    if (row is! RenderBox ||
        !row.attached ||
        list is! RenderSliverMultiBoxAdaptor ||
        viewport is! RenderViewportBase) {
      return null;
    }
    final above = list.childAfter(row);
    final offset = above == null ? null : list.childScrollOffset(above);
    return offset == null ? null : offset + _extentBefore(viewport, list);
  }

  /// The scroll extent of the slivers [viewport] lays out before [sliver].
  double _extentBefore(RenderViewportBase viewport, RenderSliver sliver) {
    var extent = 0.0;
    for (
      var before = viewport.childBefore(sliver);
      before != null;
      before = viewport.childBefore(before)
    ) {
      extent += before.geometry?.scrollExtent ?? 0;
    }
    return extent;
  }

  bool _onNotification(Notification notification) {
    if (notification is ScrollNotification &&
        notification.depth == 0 &&
        _unread.isNotEmpty &&
        notification.metrics.extentBefore <= _bottomTolerance) {
      _unread.clear();
      _rebuild();
    }
    return false;
  }

  /// Takes the list to its newest message on the theme's list shift motion, or
  /// at once while motion is reduced. The newest message is offset 0 of the
  /// reversed list, a position that never moves, so one move is enough and a
  /// reader who drags meanwhile keeps their drag.
  void _scrollToEnd() {
    if (!mounted || !_scroll.hasClients) return;
    final motion = conversationMotion(context, ConversationMoment.listShift);
    final duration = motion.duration;
    if (duration == Duration.zero) {
      _scroll.jumpTo(0);
      _moveToNewest();
      return;
    }
    _following = true;
    final run = ++_followRun;
    unawaited(
      _scroll.animateTo(0, duration: duration, curve: motion.curve)
      // A run that another run cut short must not end the following that
      // the newer run still does.
      .whenComplete(() {
        if (run == _followRun) _following = false;
      }),
    );
  }

  /// Rebuilds now, or after the frame when a scroll notification came in the
  /// middle of one.
  void _rebuild() {
    if (SchedulerBinding.instance.schedulerPhase !=
        SchedulerPhase.persistentCallbacks) {
      setState(() {});
      return;
    }
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  void _jumpToUnread() {
    final first = _unread.first;
    final offset = _unreadOffset();
    final motion = conversationMotion(context, ConversationMoment.listShift);
    setState(_unread.clear);
    unawaited(
      _controller.scrollToMessage(
        first,
        duration: motion.duration,
        curve: motion.curve,
        offset: offset,
      ),
    );
    widget.onJumpToUnreadPressed?.call();
  }

  /// How far past the bottom edge the list moves the first unread message: to
  /// the top edge, so the unread messages read downward from it. The list is
  /// reversed, so the jump puts the message at the bottom edge unless this
  /// moves it up by the viewport less the message's own height.
  double _unreadOffset() {
    if (!_scroll.hasClients) return 0;
    final position = _scroll.position;
    final count = _controller.messages.length;
    if (count == 0) return position.viewportDimension;
    final padding = 2 * StratumTheme.of(context).space.sm;
    final content =
        position.maxScrollExtent + position.viewportDimension - padding;
    return position.viewportDimension - content / count;
  }

  @override
  Widget build(BuildContext context) {
    assert(() {
      _assertIdsUnique(widget.messages);
      return true;
    }(), 'StratumChatView.messages must have unique ids');
    final theme = StratumTheme.of(context);
    return ChatViewScope(
      child: ColumnLayout(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: KeyedSubtree(key: _bodyKey, child: _body(context, theme)),
          ),
          _typing(theme),
          KeyedSubtree(
            key: _composerKey,
            child: _ComposerArea(child: _composer()),
          ),
        ],
      ),
    );
  }

  Widget _body(BuildContext context, StratumTheme theme) =>
      switch (widget.firstLoad) {
        StratumChatFirstLoad.loading => _skeleton(theme),
        StratumChatFirstLoad.failed => _failed(context, theme),
        StratumChatFirstLoad.done => _thread(context),
      };

  Widget _typing(StratumTheme theme) => widget.typingUsers.isEmpty
      ? const SizedBox.shrink()
      : _HeightProbe(
          onHeight: (height) => _typingHeight = height,
          child: ContainerLayout(
            style: WidgetStyle(
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: theme.space.md + theme.radius.md,
                vertical: theme.space.xs3,
              ),
            ),
            child: StratumChatTypingIndicator(
              users: widget.typingUsers,
              label: widget.typingLabel,
            ),
          ),
        );

  Widget _composer() {
    final editing = _editActive;
    final target = editing ? null : _replyTarget;
    final sendable = editing
        ? widget.onEditSubmitted != null
        : widget.onSend != null;
    final labels = builtInLabelsOf(context);
    return StratumChatMessageInput(
      controller: _input,
      focusNode: _focus,
      above: target == null
          ? null
          : StratumChatReplyBar(
              author: target.author.name,
              text: target.deleted
                  ? widget.deletedLabel ?? labels.messageDeletedLabel
                  : _plainWords(target),
              title: widget.replyToLabel?.call(target.author.name),
              closeLabel: widget.closeLabel,
              onClosed: _cancelCompose,
            ),
      onSend: sendable ? _send : null,
      onCancelled: editing || target != null ? _cancelCompose : null,
      streaming: widget.messages.any((data) => data.streaming),
      stopLabel: widget.stopLabel,
      onStopPressed: widget.onStopPressed,
      thread: widget.thread,
      uploads: widget.uploads,
      placeholder: widget.placeholder,
      fieldLabel: widget.fieldLabel,
      errorText: widget.errorText,
      onUploadRemoved: widget.onUploadRemoved,
      onAttachFilePressed: widget.onAttachFilePressed,
      onTakePhotoPressed: widget.onTakePhotoPressed,
      onAddMediaPressed: widget.onAddMediaPressed,
      onAddEmojiPressed: widget.onAddEmojiPressed,
    );
  }

  Widget _skeleton(StratumTheme theme) => ClipRect(
    child: OverflowBox(
      alignment: AlignmentDirectional.bottomCenter,
      maxHeight: double.infinity,
      child: StratumSkeleton(
        child: ColumnLayout(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          gap: theme.space.sm,
          style: WidgetStyle(
            padding: SpaceDirectional.insetAll(theme.space.md),
          ),
          children: [
            for (final outgoing in _boneSides)
              StratumChatMessage(
                sender: _boneSender,
                text: _boneText,
                outgoing: outgoing,
              ),
          ],
        ),
      ),
    ),
  );

  Widget _failed(BuildContext context, StratumTheme theme) {
    final labels = builtInLabelsOf(context);
    final retry = widget.onLoadRetryPressed;
    return Center(
      child: ColumnLayout(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        gap: theme.space.sm,
        children: [
          Semantics(
            container: true,
            liveRegion: true,
            child: Text(
              widget.loadErrorText ?? labels.chatLoadErrorText,
              textAlign: TextAlign.center,
              style: _textStyle(context),
            ),
          ),
          if (retry != null)
            StratumButton(
              label: widget.retryLabel ?? labels.retryLabel,
              style: StratumButtonStyle.outline,
              onPressed: retry,
            ),
        ],
      ),
    );
  }

  Widget _thread(BuildContext context) => NotificationListener<Notification>(
    onNotification: _onNotification,
    child: Stack(
      children: [
        Positioned.fill(child: _chat()),
        Positioned.fill(child: _pill(context)),
      ],
    ),
  );

  Widget _chat() => engine.Chat(
    currentUserId: widget.currentUser.id,
    resolveUser: (id) async => null,
    chatController: _controller,
    backgroundColor: const Color(0x00000000),
    builders: core.Builders(
      textMessageBuilder: _message,
      textStreamMessageBuilder: _message,
      imageMessageBuilder: _message,
      fileMessageBuilder: _message,
      composerBuilder: _noComposer,
      chatMessageBuilder: _item,
      chatAnimatedListBuilder: _list,
      scrollToBottomBuilder: _jumpButton,
      loadMoreBuilder: _spinnerRow,
      emptyChatListBuilder: _empty,
    ),
  );

  Widget _list(BuildContext context, core.ChatItem itemBuilder) {
    final theme = StratumTheme.of(context);
    final insert = conversationMotion(context, ConversationMoment.listInsert);
    final shift = conversationMotion(context, ConversationMoment.listShift);
    return LayoutBuilder(
      builder: (context, constraints) => engine.ChatAnimatedList(
        itemBuilder: itemBuilder,
        reversed: true,
        scrollController: _scroll,
        shouldScrollToEndWhenSendingMessage: false,
        scrollToEndAnimationDuration: shift.duration,
        insertAnimationDuration: insert.duration,
        removeAnimationDuration: Duration.zero,
        scrollToBottomAppearanceThreshold: constraints.maxHeight,
        topPadding: theme.space.sm,
        bottomPadding: theme.space.sm,
        handleSafeArea: false,
        onEndReached: widget.hasOlder && widget.onLoadOlder != null
            ? _loadOlder
            : null,
      ),
    );
  }

  Widget _item(
    BuildContext context,
    core.Message message,
    int index,
    Animation<double> animation,
    Widget child, {
    bool? isRemoved,
    required bool isSentByMe,
    core.MessageGroupStatus? groupStatus,
  }) {
    final theme = StratumTheme.of(context);
    final motion = conversationMotion(context, ConversationMoment.listInsert);
    final curved = animation.drive(CurveTween(curve: motion.curve));
    final dayBreak = _rows[message.id]?.dayBreak;
    return SizeTransition(
      sizeFactor: curved,
      child: FadeTransition(
        opacity: curved,
        child: Align(
          alignment: AlignmentDirectional.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _contentWidth),
            child: ContainerLayout(
              style: WidgetStyle(
                padding: SpaceDirectional.insetSymmetric(
                  horizontal: theme.space.md,
                  vertical: theme.space.xs2,
                ),
              ),
              child: ColumnLayout(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (dayBreak != null)
                    StratumChatDivider(day: dayBreak, now: widget.now),
                  _Anchor(id: message.id, anchors: _anchors, child: child),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _message(
    BuildContext context,
    core.Message message,
    int index, {
    required bool isSentByMe,
    core.MessageGroupStatus? groupStatus,
  }) {
    final data = findChatMessage(_index, message.id);
    final row = _rows[message.id];
    if (data == null || row == null) return const Offstage();
    final retry = widget.onRetryPressed;
    final discard = widget.onDiscardPressed;
    final reply = widget.onReply;
    final press = widget.onLongPress;
    final secondary = widget.onSecondaryTap;
    return StratumChatMessage(
      sender: data.author.name,
      avatar: data.author.avatar,
      text: data.text,
      textBuilder: _markdown(data),
      attachments: data.attachments,
      time: data.time,
      now: widget.now,
      status: data.status,
      outgoing: isSentByMe,
      showAvatar: row.showAvatar,
      showTime: row.showTime,
      edited: data.editedAt != null,
      deleted: data.deleted,
      editedLabel: widget.editedLabel,
      deletedLabel: widget.deletedLabel,
      replyLabel: widget.replyLabel,
      messageOptionsLabel: widget.messageOptionsLabel,
      actions: _assistantActions(data),
      above: _quote(data, isSentByMe),
      below: _reactions(data),
      onReplyPressed: reply == null ? null : () => _startReply(data),
      onLongPress: press == null ? null : (at) => press(data, at),
      onSecondaryTap: secondary == null ? null : (at) => secondary(data, at),
      onMediaPressed: widget.onMediaPressed,
      onFilePressed: widget.onFilePressed,
      onRetryPressed: retry == null ? null : () => retry(data),
      onDiscardPressed: discard == null ? null : () => discard(data),
    );
  }

  /// The markdown body of an assistant message, shown a little at a time while
  /// it streams; null for any other message, which keeps its plain text.
  Widget? _markdown(StratumChatMessageData data) {
    final text = data.text;
    if (!data.isAssistant || data.deleted || text == null) return null;
    if (!data.streaming) _revealed.remove(data.id);
    return ChatStreamReveal(
      key: ValueKey('reveal:${data.id}'),
      text: text,
      streaming: data.streaming,
      initialRevealed: _revealed[data.id] ?? 0,
      onProgress: (width) => _revealed[data.id] = width,
      style: StratumTextStyle.paragraph.s16.regular.colorPrimary.build(context),
      onWillGrow: _keepPlaceWhileLookingBack,
      builder: (context, revealed) => ChatMarkdown(
        text: revealed,
        copyLabel: widget.copyLabel,
        onCopyPressed: widget.onCodeCopyPressed,
        onLinkOpened: widget.onLinkOpened,
        alertNoteLabel: widget.alertNoteLabel,
        alertTipLabel: widget.alertTipLabel,
        alertImportantLabel: widget.alertImportantLabel,
        alertWarningLabel: widget.alertWarningLabel,
        alertCautionLabel: widget.alertCautionLabel,
      ),
    );
  }

  /// Copy and Regenerate of an assistant message, each only with its
  /// callback; Regenerate waits until the message is finished.
  List<Widget> _assistantActions(StratumChatMessageData data) {
    if (!data.isAssistant || data.deleted) return const [];
    final labels = builtInLabelsOf(context);
    final copy = widget.onCopyPressed;
    final regenerate = widget.onRegeneratePressed;
    return [
      if (copy != null)
        StratumButton(
          label: widget.copyLabel ?? labels.copyLabel,
          style: StratumButtonStyle.outline,
          size: WidgetSize.small,
          onPressed: () => copy(data),
        ),
      if (regenerate != null && !data.streaming)
        StratumButton(
          label: widget.regenerateLabel ?? labels.regenerateLabel,
          style: StratumButtonStyle.outline,
          size: WidgetSize.small,
          onPressed: () => regenerate(data),
        ),
    ];
  }

  /// The quote of the message [data] answers; null when it answers none.
  ///
  /// A quote whose message is loaded jumps to it, one whose message is not
  /// asks the app to load it, and with no callback for that it stays plain.
  Widget? _quote(StratumChatMessageData data, bool outgoing) {
    final id = data.replyTo;
    if (id == null) return null;
    final quoted = _index[id];
    final onRequested = widget.onQuotedMessageRequested;
    final press = quoted != null
        ? () => _jumpToQuoted(id)
        : onRequested == null
        ? null
        : () => onRequested(id);
    final labels = builtInLabelsOf(context);
    return StratumChatQuote(
      author:
          quoted?.author.name ??
          widget.originalMessageLabel ??
          labels.originalMessageLabel,
      text: quoted == null
          ? null
          : quoted.deleted
          ? widget.deletedLabel ?? labels.messageDeletedLabel
          : _plainWords(quoted),
      outgoing: outgoing,
      onPressed: press,
    );
  }

  /// Takes the list to a quoted message on the theme's list shift motion, or
  /// at once while motion is reduced.
  void _jumpToQuoted(String id) {
    final motion = conversationMotion(context, ConversationMoment.listShift);
    unawaited(
      _controller.scrollToMessage(
        id,
        duration: motion.duration,
        curve: motion.curve,
      ),
    );
  }

  /// The chips of a message's reactions; null for none, and for a deleted
  /// message, which shows none.
  Widget? _reactions(StratumChatMessageData data) {
    if (data.deleted || data.reactions.isEmpty) return null;
    final press = widget.onReactionPressed;
    return StratumChatReactionChips(
      reactions: data.reactions,
      popIn: _poppedIn.remove(data.id),
      onPressed: press == null ? null : (reaction) => press(data, reaction),
    );
  }

  /// The view draws its own composer under the list, so the engine draws none.
  Widget _noComposer(BuildContext context) => const SizedBox.shrink();

  Widget _spinnerRow(BuildContext context) =>
      _loadingOlder ? const StratumLoadingMore() : const SizedBox.shrink();

  Widget _empty(BuildContext context) => Center(
    child: Text(
      widget.emptyLabel ?? builtInLabelsOf(context).emptyChatLabel,
      textAlign: TextAlign.center,
      style: _textStyle(context),
    ),
  );

  TextStyle _textStyle(BuildContext context) => StratumTextStyle
      .body
      .s14
      .colorPrimary
      .build(context)
      .copyWith(color: widget.customStyle?.textColor);

  Widget _jumpButton(
    BuildContext context,
    Animation<double> animation,
    VoidCallback _,
  ) {
    final theme = StratumTheme.of(context);
    final label =
        widget.jumpToLatestLabel ?? builtInLabelsOf(context).jumpToLatestLabel;
    return PositionedDirectional(
      end: theme.space.md,
      bottom: theme.space.md,
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, _) {
          final shown =
              animation.status == AnimationStatus.forward ||
              animation.status == AnimationStatus.completed;
          return _popped(
            context,
            ConversationMoment.jumpButtonAppear,
            shown
                ? StratumIconButton(
                    key: const ValueKey('jump'),
                    icon: PhosphorIconsRegular.arrowDown,
                    semanticLabel: label,
                    style: StratumButtonStyle.outline,
                    customStyle: widget.customStyle?.jumpButtonStyle,
                    onPressed: _scrollToEnd,
                  )
                : const SizedBox.shrink(key: ValueKey('none')),
          );
        },
      ),
    );
  }

  Widget _pill(BuildContext context) {
    final theme = StratumTheme.of(context);
    final labels = builtInLabelsOf(context);
    final count = _unread.length;
    return Align(
      alignment: AlignmentDirectional.bottomCenter,
      child: Padding(
        padding: EdgeInsetsDirectional.only(bottom: theme.space.md),
        child: _popped(
          context,
          ConversationMoment.badgeAppear,
          count == 0
              ? const SizedBox.shrink(key: ValueKey('none'))
              : StratumButton(
                  key: const ValueKey('pill'),
                  label: (widget.newMessagesLabel ?? labels.newMessagesLabel)(
                    count,
                  ),
                  style: StratumButtonStyle.outline,
                  size: WidgetSize.small,
                  customStyle: widget.customStyle?.pillStyle,
                  onPressed: _jumpToUnread,
                ),
        ),
      ),
    );
  }

  Widget _popped(
    BuildContext context,
    ConversationMoment moment,
    Widget child,
  ) {
    final motion = conversationMotion(context, moment);
    return AnimatedSwitcher(
      duration: motion.duration,
      reverseDuration: motion.reverseDuration,
      switchInCurve: motion.curve,
      switchOutCurve: motion.reverseCurve,
      transitionBuilder: (child, animation) => ScaleTransition(
        scale: animation.drive(Tween<double>(begin: _popFrom, end: 1)),
        child: FadeTransition(opacity: animation, child: child),
      ),
      layoutBuilder: _stackLeavingInert,
      child: child,
    );
  }

  /// Stacks the looks centered, with the ones that leave out of the semantics
  /// tree, deaf to taps, and out of focus, so a fading button takes no press
  /// or key for an action that has run or no longer applies.
  Widget _stackLeavingInert(Widget? current, List<Widget> previous) => Stack(
    alignment: Alignment.center,
    children: [
      for (final leaving in previous)
        ExcludeSemantics(
          key: leaving.key,
          child: ExcludeFocus(child: IgnorePointer(child: leaving)),
        ),
      ?current,
    ],
  );
}

/// The padded slot of the composer: it sits above the keyboard and the safe
/// area that no ancestor consumed, and rebuilds alone as they change.
class _ComposerArea extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    final window = context.deviceWindow;
    final inset = math.max(window.keyboardHeight, window.safeArea.bottom);
    return ContainerLayout(
      style: WidgetStyle(
        padding: EdgeInsetsDirectional.fromSTEB(
          theme.space.md,
          theme.space.md,
          theme.space.md,
          theme.space.md + inset,
        ),
      ),
      child: child,
    );
  }
}

/// Lists its message's context in [anchors] while it is in the tree, so the
/// view can measure where the message sits.
class _Anchor extends StatefulWidget {
  const new({required this.id, required this.anchors, required this.child});

  final String id;
  final Map<String, BuildContext> anchors;
  final Widget child;

  @override
  State<_Anchor> createState() => _AnchorState();
}

class _AnchorState extends State<_Anchor> {
  @override
  void initState() {
    super.initState();
    widget.anchors[widget.id] = context;
  }

  @override
  void activate() {
    super.activate();
    widget.anchors[widget.id] = context;
  }

  @override
  void deactivate() {
    if (widget.anchors[widget.id] == context) widget.anchors.remove(widget.id);
    super.deactivate();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Reports the height its child takes each time it lays out, in the same
/// layout and before the list below it lays out.
class _HeightProbe extends SingleChildRenderObjectWidget {
  const new({required this.onHeight, required super.child});

  final ValueChanged<double> onHeight;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderHeightProbe(onHeight);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderHeightProbe renderObject,
  ) => renderObject.onHeight = onHeight;
}

class _RenderHeightProbe extends RenderProxyBox {
  new(this.onHeight);

  ValueChanged<double> onHeight;

  @override
  void performLayout() {
    super.performLayout();
    onHeight(size.height);
  }
}
