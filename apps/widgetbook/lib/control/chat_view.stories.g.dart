// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'chat_view.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumChatView, StoryArgs<StratumChatView>>;
typedef _Scenario = StratumChatViewScenario;
typedef _Defaults = StratumChatViewDefaults;
typedef _Story = StratumChatViewStory;
typedef _Args = ChatViewKnobsArgs;
final StratumChatViewComponent =
    Component<StratumChatView, StoryArgs<StratumChatView>>(
      name: componentMeta.name ?? 'StratumChatView',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Shows a conversation: the messages in a list that opens at the newest one,
and the composer under it.

Also called: Chat screen, Message list.

The view takes [messages] oldest first and [currentUser], whose messages
sit at the end edge. It owns the scrolling and none of the data: it asks
the app for older messages with [onLoadOlder] while [hasOlder], and the
app answers by passing a longer [messages] list. The list opens at the
newest message, follows a message that arrives while it sits at the bottom
and one the reader sends from anywhere, and holds its place while the
reader looks back: a pill then counts the messages from others and a tap on
it jumps to the first of them. A jump button returns to the newest message
once the list sits more than one viewport above it.

Consecutive messages of one sender within 5 minutes form a group that
shows its avatar and time on its last message, and a divider reads Today,
Yesterday, or a short date where the day changes. A bubble hugs its content
up to 75% of the content width, which stays near 720 px and centred in a
wide window; in a sheet or side panel the view fills its parent, and the
composer sits above the keyboard and the safe area. Times and day words
read again as they age while [now] is null.

Pass a new [messages] list on each change; the view compares by message id,
so ids must be unique and stay the same for one message. [firstLoad] shows a
skeleton while the first messages load and an error text with Retry when
that load failed. The composer sends nothing itself: [onSend] gets the typed
text, and the app puts the message in [messages].

[onReply] starts a reply by a Reply button, a swipe of the bubble, or the
screen reader's Reply action, and a bar over the composer shows the quoted
message until Esc, its ×, or the send; [onReply] fires with that message
right before [onSend]. A message whose reply target is loaded shows a quote
that jumps to it. Chips show [StratumChatMessageData.reactions] and
[onReactionPressed] reports a tap. [typingUsers] names who types, [editing]
loads a message into the composer for [onEditSubmitted], and [onLongPress]
and [onSecondaryTap] report where a menu belongs: the view draws none.

A message with [StratumChatMessageData.isAssistant] draws its text as
markdown with Copy and Regenerate buttons ([onCopyPressed],
[onRegeneratePressed]), and reveals it at a steady pace while it
[StratumChatMessageData.streaming]. While any message streams, the send
button reads Stop and [onStopPressed] reports its press.

## Use when

- A screen holds one thread the user reads and writes in

## Don't use when

- Only one message shows; use the chat message instead
- Replies to a post show as a thread under it; use the comments block
  instead

## Accessibility

- Each message reads as its own node, with its pictures, files, time, and
  status after it
- A message from another person is announced politely as "sender: text"
  when it arrives, never the reader's own, and a send that turns failed is
  announced at once, assertively, as "Message not sent. Retry"; neither
  moves the focus, and both reach the reader whether or not the message is
  in the built part of the list
- The pill reads its count as text, such as "3 new messages", and both it
  and the jump button are buttons the keyboard reaches before the composer
- The loading skeleton reads as one busy node, and the failed first load
  announces its error text
- A button shows only when its callback is set, so none is dead; the view
  keeps only the state of the open reply bar and of an edit it ended, and
  tells the app of the second through [onEditCancelled]
- The list scrolls, jumps, and pops its buttons at once while motion is
  reduced''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumChatViewScenario = Scenario<StratumChatView, ChatViewKnobsArgs>;
typedef StratumChatViewDefaults = Defaults<StratumChatView, ChatViewKnobsArgs>;

class StratumChatViewStory extends Story<StratumChatView, ChatViewKnobsArgs> {
  StratumChatViewStory({
    super.name,
    super.designLink,
    super.setup,
    super.modes,
    required super.args,
    required super.builder,
    super.scenarios,
    super.excludeFromTests,
  });
}

class ChatViewKnobsArgs extends StoryArgs<StratumChatView> {
  ChatViewKnobsArgs({
    required Arg<RequiredPreset<List<StratumChatMessageData>>> messages,
    required Arg<RequiredPreset<StratumChatUser>> currentUser,
    required Arg<RequiredPreset<String>> thread,
    required Arg<Preset<List<StratumChatUpload>>> uploads,
    required Arg<Preset<List<StratumChatUser>>> typingUsers,
    required Arg<Preset<StratumChatMessageData>> editing,
    Arg<StratumChatFirstLoad>? firstLoad,
    Arg<bool>? hasOlder,
    required Arg<Preset<DateTime>> now,
    required Arg<Preset<String>> errorText,
    Arg<String?>? placeholder,
    Arg<String?>? fieldLabel,
    Arg<String?>? emptyLabel,
    Arg<String?>? loadErrorText,
    Arg<String?>? retryLabel,
    Arg<String?>? jumpToLatestLabel,
    required Arg<Preset<String Function(int)>> newMessagesLabel,
    required Arg<Preset<String Function(String)>> typingLabel,
    Arg<String?>? replyLabel,
    Arg<String?>? editedLabel,
    Arg<String?>? deletedLabel,
    required Arg<Preset<String Function(String)>> replyToLabel,
    Arg<String?>? closeLabel,
    Arg<String?>? originalMessageLabel,
    Arg<String?>? messageOptionsLabel,
    Arg<String?>? stopLabel,
    Arg<String?>? copyLabel,
    Arg<String?>? regenerateLabel,
    Arg<String?>? alertNoteLabel,
    Arg<String?>? alertTipLabel,
    Arg<String?>? alertImportantLabel,
    Arg<String?>? alertWarningLabel,
    Arg<String?>? alertCautionLabel,
    required Arg<Preset<StratumChatViewCustomStyle>> customStyle,
    Arg<bool>? pressable,
  }) : this.messagesArg = $initArg('messages', messages, null)!,
       this.currentUserArg = $initArg('currentUser', currentUser, null)!,
       this.threadArg = $initArg('thread', thread, null)!,
       this.uploadsArg = $initArg('uploads', uploads, null)!,
       this.typingUsersArg = $initArg('typingUsers', typingUsers, null)!,
       this.editingArg = $initArg('editing', editing, null)!,
       this.firstLoadArg = $initArg(
         'firstLoad',
         firstLoad,
         EnumArg<StratumChatFirstLoad>(
           StratumChatFirstLoad.done,
           values: StratumChatFirstLoad.values,
         ),
       )!,
       this.hasOlderArg = $initArg('hasOlder', hasOlder, BoolArg(false))!,
       this.nowArg = $initArg('now', now, null)!,
       this.errorTextArg = $initArg('errorText', errorText, null)!,
       this.placeholderArg = $initArg(
         'placeholder',
         placeholder,
         NullableStringArg(null),
       )!,
       this.fieldLabelArg = $initArg(
         'fieldLabel',
         fieldLabel,
         NullableStringArg(null),
       )!,
       this.emptyLabelArg = $initArg(
         'emptyLabel',
         emptyLabel,
         NullableStringArg(null),
       )!,
       this.loadErrorTextArg = $initArg(
         'loadErrorText',
         loadErrorText,
         NullableStringArg(null),
       )!,
       this.retryLabelArg = $initArg(
         'retryLabel',
         retryLabel,
         NullableStringArg(null),
       )!,
       this.jumpToLatestLabelArg = $initArg(
         'jumpToLatestLabel',
         jumpToLatestLabel,
         NullableStringArg(null),
       )!,
       this.newMessagesLabelArg = $initArg(
         'newMessagesLabel',
         newMessagesLabel,
         null,
       )!,
       this.typingLabelArg = $initArg('typingLabel', typingLabel, null)!,
       this.replyLabelArg = $initArg(
         'replyLabel',
         replyLabel,
         NullableStringArg(null),
       )!,
       this.editedLabelArg = $initArg(
         'editedLabel',
         editedLabel,
         NullableStringArg(null),
       )!,
       this.deletedLabelArg = $initArg(
         'deletedLabel',
         deletedLabel,
         NullableStringArg(null),
       )!,
       this.replyToLabelArg = $initArg('replyToLabel', replyToLabel, null)!,
       this.closeLabelArg = $initArg(
         'closeLabel',
         closeLabel,
         NullableStringArg(null),
       )!,
       this.originalMessageLabelArg = $initArg(
         'originalMessageLabel',
         originalMessageLabel,
         NullableStringArg(null),
       )!,
       this.messageOptionsLabelArg = $initArg(
         'messageOptionsLabel',
         messageOptionsLabel,
         NullableStringArg(null),
       )!,
       this.stopLabelArg = $initArg(
         'stopLabel',
         stopLabel,
         NullableStringArg(null),
       )!,
       this.copyLabelArg = $initArg(
         'copyLabel',
         copyLabel,
         NullableStringArg(null),
       )!,
       this.regenerateLabelArg = $initArg(
         'regenerateLabel',
         regenerateLabel,
         NullableStringArg(null),
       )!,
       this.alertNoteLabelArg = $initArg(
         'alertNoteLabel',
         alertNoteLabel,
         NullableStringArg(null),
       )!,
       this.alertTipLabelArg = $initArg(
         'alertTipLabel',
         alertTipLabel,
         NullableStringArg(null),
       )!,
       this.alertImportantLabelArg = $initArg(
         'alertImportantLabel',
         alertImportantLabel,
         NullableStringArg(null),
       )!,
       this.alertWarningLabelArg = $initArg(
         'alertWarningLabel',
         alertWarningLabel,
         NullableStringArg(null),
       )!,
       this.alertCautionLabelArg = $initArg(
         'alertCautionLabel',
         alertCautionLabel,
         NullableStringArg(null),
       )!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!,
       this.pressableArg = $initArg('pressable', pressable, BoolArg(true))!;

  ChatViewKnobsArgs.fixed({
    required RequiredPreset<List<StratumChatMessageData>> messages,
    required RequiredPreset<StratumChatUser> currentUser,
    required RequiredPreset<String> thread,
    required Preset<List<StratumChatUpload>> uploads,
    required Preset<List<StratumChatUser>> typingUsers,
    required Preset<StratumChatMessageData> editing,
    StratumChatFirstLoad firstLoad = StratumChatFirstLoad.done,
    bool hasOlder = false,
    required Preset<DateTime> now,
    required Preset<String> errorText,
    String? placeholder = null,
    String? fieldLabel = null,
    String? emptyLabel = null,
    String? loadErrorText = null,
    String? retryLabel = null,
    String? jumpToLatestLabel = null,
    required Preset<String Function(int)> newMessagesLabel,
    required Preset<String Function(String)> typingLabel,
    String? replyLabel = null,
    String? editedLabel = null,
    String? deletedLabel = null,
    required Preset<String Function(String)> replyToLabel,
    String? closeLabel = null,
    String? originalMessageLabel = null,
    String? messageOptionsLabel = null,
    String? stopLabel = null,
    String? copyLabel = null,
    String? regenerateLabel = null,
    String? alertNoteLabel = null,
    String? alertTipLabel = null,
    String? alertImportantLabel = null,
    String? alertWarningLabel = null,
    String? alertCautionLabel = null,
    required Preset<StratumChatViewCustomStyle> customStyle,
    bool pressable = true,
  }) : this.messagesArg = $initArg('messages', Arg.fixed(messages), null)!,
       this.currentUserArg = $initArg(
         'currentUser',
         Arg.fixed(currentUser),
         null,
       )!,
       this.threadArg = $initArg('thread', Arg.fixed(thread), null)!,
       this.uploadsArg = $initArg('uploads', Arg.fixed(uploads), null)!,
       this.typingUsersArg = $initArg(
         'typingUsers',
         Arg.fixed(typingUsers),
         null,
       )!,
       this.editingArg = $initArg('editing', Arg.fixed(editing), null)!,
       this.firstLoadArg = $initArg('firstLoad', Arg.fixed(firstLoad), null)!,
       this.hasOlderArg = $initArg('hasOlder', Arg.fixed(hasOlder), null)!,
       this.nowArg = $initArg('now', Arg.fixed(now), null)!,
       this.errorTextArg = $initArg('errorText', Arg.fixed(errorText), null)!,
       this.placeholderArg = $initArg(
         'placeholder',
         placeholder == null ? null : Arg.fixed(placeholder),
         null,
       ),
       this.fieldLabelArg = $initArg(
         'fieldLabel',
         fieldLabel == null ? null : Arg.fixed(fieldLabel),
         null,
       ),
       this.emptyLabelArg = $initArg(
         'emptyLabel',
         emptyLabel == null ? null : Arg.fixed(emptyLabel),
         null,
       ),
       this.loadErrorTextArg = $initArg(
         'loadErrorText',
         loadErrorText == null ? null : Arg.fixed(loadErrorText),
         null,
       ),
       this.retryLabelArg = $initArg(
         'retryLabel',
         retryLabel == null ? null : Arg.fixed(retryLabel),
         null,
       ),
       this.jumpToLatestLabelArg = $initArg(
         'jumpToLatestLabel',
         jumpToLatestLabel == null ? null : Arg.fixed(jumpToLatestLabel),
         null,
       ),
       this.newMessagesLabelArg = $initArg(
         'newMessagesLabel',
         Arg.fixed(newMessagesLabel),
         null,
       )!,
       this.typingLabelArg = $initArg(
         'typingLabel',
         Arg.fixed(typingLabel),
         null,
       )!,
       this.replyLabelArg = $initArg(
         'replyLabel',
         replyLabel == null ? null : Arg.fixed(replyLabel),
         null,
       ),
       this.editedLabelArg = $initArg(
         'editedLabel',
         editedLabel == null ? null : Arg.fixed(editedLabel),
         null,
       ),
       this.deletedLabelArg = $initArg(
         'deletedLabel',
         deletedLabel == null ? null : Arg.fixed(deletedLabel),
         null,
       ),
       this.replyToLabelArg = $initArg(
         'replyToLabel',
         Arg.fixed(replyToLabel),
         null,
       )!,
       this.closeLabelArg = $initArg(
         'closeLabel',
         closeLabel == null ? null : Arg.fixed(closeLabel),
         null,
       ),
       this.originalMessageLabelArg = $initArg(
         'originalMessageLabel',
         originalMessageLabel == null ? null : Arg.fixed(originalMessageLabel),
         null,
       ),
       this.messageOptionsLabelArg = $initArg(
         'messageOptionsLabel',
         messageOptionsLabel == null ? null : Arg.fixed(messageOptionsLabel),
         null,
       ),
       this.stopLabelArg = $initArg(
         'stopLabel',
         stopLabel == null ? null : Arg.fixed(stopLabel),
         null,
       ),
       this.copyLabelArg = $initArg(
         'copyLabel',
         copyLabel == null ? null : Arg.fixed(copyLabel),
         null,
       ),
       this.regenerateLabelArg = $initArg(
         'regenerateLabel',
         regenerateLabel == null ? null : Arg.fixed(regenerateLabel),
         null,
       ),
       this.alertNoteLabelArg = $initArg(
         'alertNoteLabel',
         alertNoteLabel == null ? null : Arg.fixed(alertNoteLabel),
         null,
       ),
       this.alertTipLabelArg = $initArg(
         'alertTipLabel',
         alertTipLabel == null ? null : Arg.fixed(alertTipLabel),
         null,
       ),
       this.alertImportantLabelArg = $initArg(
         'alertImportantLabel',
         alertImportantLabel == null ? null : Arg.fixed(alertImportantLabel),
         null,
       ),
       this.alertWarningLabelArg = $initArg(
         'alertWarningLabel',
         alertWarningLabel == null ? null : Arg.fixed(alertWarningLabel),
         null,
       ),
       this.alertCautionLabelArg = $initArg(
         'alertCautionLabel',
         alertCautionLabel == null ? null : Arg.fixed(alertCautionLabel),
         null,
       ),
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!,
       this.pressableArg = $initArg('pressable', Arg.fixed(pressable), null)!;

  final Arg<RequiredPreset<List<StratumChatMessageData>>> messagesArg;

  final Arg<RequiredPreset<StratumChatUser>> currentUserArg;

  final Arg<RequiredPreset<String>> threadArg;

  final Arg<Preset<List<StratumChatUpload>>> uploadsArg;

  final Arg<Preset<List<StratumChatUser>>> typingUsersArg;

  final Arg<Preset<StratumChatMessageData>> editingArg;

  final Arg<StratumChatFirstLoad> firstLoadArg;

  final Arg<bool> hasOlderArg;

  final Arg<Preset<DateTime>> nowArg;

  final Arg<Preset<String>> errorTextArg;

  final Arg<String?>? placeholderArg;

  final Arg<String?>? fieldLabelArg;

  final Arg<String?>? emptyLabelArg;

  final Arg<String?>? loadErrorTextArg;

  final Arg<String?>? retryLabelArg;

  final Arg<String?>? jumpToLatestLabelArg;

  final Arg<Preset<String Function(int)>> newMessagesLabelArg;

  final Arg<Preset<String Function(String)>> typingLabelArg;

  final Arg<String?>? replyLabelArg;

  final Arg<String?>? editedLabelArg;

  final Arg<String?>? deletedLabelArg;

  final Arg<Preset<String Function(String)>> replyToLabelArg;

  final Arg<String?>? closeLabelArg;

  final Arg<String?>? originalMessageLabelArg;

  final Arg<String?>? messageOptionsLabelArg;

  final Arg<String?>? stopLabelArg;

  final Arg<String?>? copyLabelArg;

  final Arg<String?>? regenerateLabelArg;

  final Arg<String?>? alertNoteLabelArg;

  final Arg<String?>? alertTipLabelArg;

  final Arg<String?>? alertImportantLabelArg;

  final Arg<String?>? alertWarningLabelArg;

  final Arg<String?>? alertCautionLabelArg;

  final Arg<Preset<StratumChatViewCustomStyle>> customStyleArg;

  final Arg<bool> pressableArg;

  RequiredPreset<List<StratumChatMessageData>> get messages =>
      messagesArg.value;

  RequiredPreset<StratumChatUser> get currentUser => currentUserArg.value;

  RequiredPreset<String> get thread => threadArg.value;

  Preset<List<StratumChatUpload>> get uploads => uploadsArg.value;

  Preset<List<StratumChatUser>> get typingUsers => typingUsersArg.value;

  Preset<StratumChatMessageData> get editing => editingArg.value;

  StratumChatFirstLoad get firstLoad => firstLoadArg.value;

  bool get hasOlder => hasOlderArg.value;

  Preset<DateTime> get now => nowArg.value;

  Preset<String> get errorText => errorTextArg.value;

  String? get placeholder => placeholderArg?.value;

  String? get fieldLabel => fieldLabelArg?.value;

  String? get emptyLabel => emptyLabelArg?.value;

  String? get loadErrorText => loadErrorTextArg?.value;

  String? get retryLabel => retryLabelArg?.value;

  String? get jumpToLatestLabel => jumpToLatestLabelArg?.value;

  Preset<String Function(int)> get newMessagesLabel =>
      newMessagesLabelArg.value;

  Preset<String Function(String)> get typingLabel => typingLabelArg.value;

  String? get replyLabel => replyLabelArg?.value;

  String? get editedLabel => editedLabelArg?.value;

  String? get deletedLabel => deletedLabelArg?.value;

  Preset<String Function(String)> get replyToLabel => replyToLabelArg.value;

  String? get closeLabel => closeLabelArg?.value;

  String? get originalMessageLabel => originalMessageLabelArg?.value;

  String? get messageOptionsLabel => messageOptionsLabelArg?.value;

  String? get stopLabel => stopLabelArg?.value;

  String? get copyLabel => copyLabelArg?.value;

  String? get regenerateLabel => regenerateLabelArg?.value;

  String? get alertNoteLabel => alertNoteLabelArg?.value;

  String? get alertTipLabel => alertTipLabelArg?.value;

  String? get alertImportantLabel => alertImportantLabelArg?.value;

  String? get alertWarningLabel => alertWarningLabelArg?.value;

  String? get alertCautionLabel => alertCautionLabelArg?.value;

  Preset<StratumChatViewCustomStyle> get customStyle => customStyleArg.value;

  bool get pressable => pressableArg.value;

  @override
  List<Arg?> get list => [
    messagesArg,
    currentUserArg,
    threadArg,
    uploadsArg,
    typingUsersArg,
    editingArg,
    firstLoadArg,
    hasOlderArg,
    nowArg,
    errorTextArg,
    placeholderArg,
    fieldLabelArg,
    emptyLabelArg,
    loadErrorTextArg,
    retryLabelArg,
    jumpToLatestLabelArg,
    newMessagesLabelArg,
    typingLabelArg,
    replyLabelArg,
    editedLabelArg,
    deletedLabelArg,
    replyToLabelArg,
    closeLabelArg,
    originalMessageLabelArg,
    messageOptionsLabelArg,
    stopLabelArg,
    copyLabelArg,
    regenerateLabelArg,
    alertNoteLabelArg,
    alertTipLabelArg,
    alertImportantLabelArg,
    alertWarningLabelArg,
    alertCautionLabelArg,
    customStyleArg,
    pressableArg,
  ];
}
