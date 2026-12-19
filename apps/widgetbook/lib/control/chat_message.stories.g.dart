// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'chat_message.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumChatMessage, StoryArgs<StratumChatMessage>>;
typedef _Scenario = StratumChatMessageScenario;
typedef _Defaults = StratumChatMessageDefaults;
typedef _Story = StratumChatMessageStory;
typedef _Args = ChatMessageKnobsArgs;
final StratumChatMessageComponent =
    Component<StratumChatMessage, StoryArgs<StratumChatMessage>>(
      name: componentMeta.name ?? 'StratumChatMessage',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Shows one sent or received message of a conversation: its text and files in
one bubble and its pictures under it, with the time and, for a sent
message, how far it has got.

Also called: Chat bubble, Message bubble.

An incoming message draws its [avatar] at the start edge, the bubble to
the avatar's side with the tail at its bottom start, and the time under the
bubble. An outgoing message ([outgoing]) draws no avatar, a blue bubble at
the end edge with the tail at its bottom end, white text, and the time with
its [status] under it. Tails and sides mirror in right-to-left.

The bubble holds, from the top, the [cover], the [title] over a divider,
the [above] slot, the text, the files, and the [actions]. The bubble hugs
its content up to 75% of the message's width, and the text wraps past that.
The text shows whole, never cut. The pictures draw in one row 8 px under
the bubble, as wide as it, at least 216 px, with no bubble of their own when
the message holds nothing else; the [below] slot follows the pictures.
[textBuilder] draws the text in place of [text]. The time reads "5 min
ago" and "3 hr ago" until a day has passed, then the short date and clock
time of the locale; [now] sets the moment it counts from (null reads the
clock). [edited] adds the edited word to the time, and [deleted] replaces
the text with the deleted word and drops the attachments.

[onReplyPressed] adds a Reply button first in the action bar, the screen
reader's Reply action, and a swipe of the bubble toward the start edge that
settles back; a deleted message offers none. [onLongPress] and
[onSecondaryTap] report the global position on the bubble and draw no menu.

A picture is a button only when [onMediaPressed] is set, a file name is a
link only when [onFilePressed] is set, and Retry and the discard icon show
only for a failed [status] with [onRetryPressed] or [onDiscardPressed] set,
so no control is dead. The package never opens a file or resends: the app
does.

## Use when

- Each message of a one-to-one or group thread needs its text, files, or
  images in one bubble

## Don't use when

- A system event such as "User joined" shows; use the inline alert instead
- The scrolling conversation container is built; use the chat view instead

## Accessibility

- The message is one node that reads the [sender], the title, and the text
  as "Anna: Title. Text", or [semanticsLabel] in their place; the files,
  actions, pictures, time, and status follow as its own nodes in that
  order, so each control stays reachable
- The avatar adds no node of its own; the sender reads once
- The Reply action rides on the message's own node, and the swipe and the
  long press add no node
- Tab moves through the file names, the actions, the pictures, and Retry
  in reading order; Enter or Space presses the focused one
- Pictures, file names, and actions keep the platform's smallest tap target
  (48 px on Android, 44 px on iOS, 24 px on desktop and web)
- Under 200% text scale the text, the title, and the time wrap; the avatar
  and icons keep their size
- A failed message shows the Retry text and an icon, never color alone
- The outgoing bubble's white text on the brand blue reads 3.76:1 in the
  light theme and 5.25:1 in the dark theme, as the design draws it; under
  high contrast a stronger blue lifts the light theme to 5.25:1. A
  [customStyle] `textColor` or `bubbleColor` replaces the pair for a
  contrast exception''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumChatMessageScenario =
    Scenario<StratumChatMessage, ChatMessageKnobsArgs>;
typedef StratumChatMessageDefaults =
    Defaults<StratumChatMessage, ChatMessageKnobsArgs>;

class StratumChatMessageStory
    extends Story<StratumChatMessage, ChatMessageKnobsArgs> {
  StratumChatMessageStory({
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

class ChatMessageKnobsArgs extends StoryArgs<StratumChatMessage> {
  ChatMessageKnobsArgs({
    required Arg<RequiredPreset<String>> sender,
    required Arg<Preset<ImageProvider<Object>>> avatar,
    Arg<String?>? title,
    required Arg<Preset<String>> text,
    Arg<SlotPreset>? textBuilder,
    required Arg<Preset<List<StratumChatAttachment>>> attachments,
    required Arg<Preset<DateTime>> time,
    required Arg<Preset<DateTime>> now,
    required Arg<Preset<StratumChatSendStatus>> status,
    Arg<String?>? badge,
    required Arg<Preset<Widget>> cover,
    required Arg<Preset<List<Widget>>> actions,
    Arg<SlotPreset>? above,
    Arg<SlotPreset>? below,
    Arg<bool>? outgoing,
    Arg<bool>? edited,
    Arg<bool>? deleted,
    Arg<bool>? showAvatar,
    Arg<bool>? showTime,
    Arg<String?>? semanticsLabel,
    Arg<String?>? editedLabel,
    Arg<String?>? deletedLabel,
    Arg<String?>? replyLabel,
    Arg<String?>? messageOptionsLabel,
    required Arg<Preset<StratumChatMessageCustomStyle>> customStyle,
    Arg<bool>? pressable,
  }) : this.senderArg = $initArg('sender', sender, null)!,
       this.avatarArg = $initArg('avatar', avatar, null)!,
       this.titleArg = $initArg('title', title, NullableStringArg(null))!,
       this.textArg = $initArg('text', text, null)!,
       this.textBuilderArg = $initArg(
         'textBuilder',
         textBuilder,
         EnumArg<SlotPreset>(SlotPreset.none, values: SlotPreset.values),
       )!,
       this.attachmentsArg = $initArg('attachments', attachments, null)!,
       this.timeArg = $initArg('time', time, null)!,
       this.nowArg = $initArg('now', now, null)!,
       this.statusArg = $initArg('status', status, null)!,
       this.badgeArg = $initArg('badge', badge, NullableStringArg(null))!,
       this.coverArg = $initArg('cover', cover, null)!,
       this.actionsArg = $initArg('actions', actions, null)!,
       this.aboveArg = $initArg(
         'above',
         above,
         EnumArg<SlotPreset>(SlotPreset.none, values: SlotPreset.values),
       )!,
       this.belowArg = $initArg(
         'below',
         below,
         EnumArg<SlotPreset>(SlotPreset.none, values: SlotPreset.values),
       )!,
       this.outgoingArg = $initArg('outgoing', outgoing, BoolArg(false))!,
       this.editedArg = $initArg('edited', edited, BoolArg(false))!,
       this.deletedArg = $initArg('deleted', deleted, BoolArg(false))!,
       this.showAvatarArg = $initArg('showAvatar', showAvatar, BoolArg(true))!,
       this.showTimeArg = $initArg('showTime', showTime, BoolArg(true))!,
       this.semanticsLabelArg = $initArg(
         'semanticsLabel',
         semanticsLabel,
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
       this.replyLabelArg = $initArg(
         'replyLabel',
         replyLabel,
         NullableStringArg(null),
       )!,
       this.messageOptionsLabelArg = $initArg(
         'messageOptionsLabel',
         messageOptionsLabel,
         NullableStringArg(null),
       )!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!,
       this.pressableArg = $initArg('pressable', pressable, BoolArg(true))!;

  ChatMessageKnobsArgs.fixed({
    required RequiredPreset<String> sender,
    required Preset<ImageProvider<Object>> avatar,
    String? title = null,
    required Preset<String> text,
    SlotPreset textBuilder = SlotPreset.none,
    required Preset<List<StratumChatAttachment>> attachments,
    required Preset<DateTime> time,
    required Preset<DateTime> now,
    required Preset<StratumChatSendStatus> status,
    String? badge = null,
    required Preset<Widget> cover,
    required Preset<List<Widget>> actions,
    SlotPreset above = SlotPreset.none,
    SlotPreset below = SlotPreset.none,
    bool outgoing = false,
    bool edited = false,
    bool deleted = false,
    bool showAvatar = true,
    bool showTime = true,
    String? semanticsLabel = null,
    String? editedLabel = null,
    String? deletedLabel = null,
    String? replyLabel = null,
    String? messageOptionsLabel = null,
    required Preset<StratumChatMessageCustomStyle> customStyle,
    bool pressable = true,
  }) : this.senderArg = $initArg('sender', Arg.fixed(sender), null)!,
       this.avatarArg = $initArg('avatar', Arg.fixed(avatar), null)!,
       this.titleArg = $initArg(
         'title',
         title == null ? null : Arg.fixed(title),
         null,
       ),
       this.textArg = $initArg('text', Arg.fixed(text), null)!,
       this.textBuilderArg = $initArg(
         'textBuilder',
         Arg.fixed(textBuilder),
         null,
       )!,
       this.attachmentsArg = $initArg(
         'attachments',
         Arg.fixed(attachments),
         null,
       )!,
       this.timeArg = $initArg('time', Arg.fixed(time), null)!,
       this.nowArg = $initArg('now', Arg.fixed(now), null)!,
       this.statusArg = $initArg('status', Arg.fixed(status), null)!,
       this.badgeArg = $initArg(
         'badge',
         badge == null ? null : Arg.fixed(badge),
         null,
       ),
       this.coverArg = $initArg('cover', Arg.fixed(cover), null)!,
       this.actionsArg = $initArg('actions', Arg.fixed(actions), null)!,
       this.aboveArg = $initArg('above', Arg.fixed(above), null)!,
       this.belowArg = $initArg('below', Arg.fixed(below), null)!,
       this.outgoingArg = $initArg('outgoing', Arg.fixed(outgoing), null)!,
       this.editedArg = $initArg('edited', Arg.fixed(edited), null)!,
       this.deletedArg = $initArg('deleted', Arg.fixed(deleted), null)!,
       this.showAvatarArg = $initArg(
         'showAvatar',
         Arg.fixed(showAvatar),
         null,
       )!,
       this.showTimeArg = $initArg('showTime', Arg.fixed(showTime), null)!,
       this.semanticsLabelArg = $initArg(
         'semanticsLabel',
         semanticsLabel == null ? null : Arg.fixed(semanticsLabel),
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
       this.replyLabelArg = $initArg(
         'replyLabel',
         replyLabel == null ? null : Arg.fixed(replyLabel),
         null,
       ),
       this.messageOptionsLabelArg = $initArg(
         'messageOptionsLabel',
         messageOptionsLabel == null ? null : Arg.fixed(messageOptionsLabel),
         null,
       ),
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!,
       this.pressableArg = $initArg('pressable', Arg.fixed(pressable), null)!;

  final Arg<RequiredPreset<String>> senderArg;

  final Arg<Preset<ImageProvider<Object>>> avatarArg;

  final Arg<String?>? titleArg;

  final Arg<Preset<String>> textArg;

  final Arg<SlotPreset> textBuilderArg;

  final Arg<Preset<List<StratumChatAttachment>>> attachmentsArg;

  final Arg<Preset<DateTime>> timeArg;

  final Arg<Preset<DateTime>> nowArg;

  final Arg<Preset<StratumChatSendStatus>> statusArg;

  final Arg<String?>? badgeArg;

  final Arg<Preset<Widget>> coverArg;

  final Arg<Preset<List<Widget>>> actionsArg;

  final Arg<SlotPreset> aboveArg;

  final Arg<SlotPreset> belowArg;

  final Arg<bool> outgoingArg;

  final Arg<bool> editedArg;

  final Arg<bool> deletedArg;

  final Arg<bool> showAvatarArg;

  final Arg<bool> showTimeArg;

  final Arg<String?>? semanticsLabelArg;

  final Arg<String?>? editedLabelArg;

  final Arg<String?>? deletedLabelArg;

  final Arg<String?>? replyLabelArg;

  final Arg<String?>? messageOptionsLabelArg;

  final Arg<Preset<StratumChatMessageCustomStyle>> customStyleArg;

  final Arg<bool> pressableArg;

  RequiredPreset<String> get sender => senderArg.value;

  Preset<ImageProvider<Object>> get avatar => avatarArg.value;

  String? get title => titleArg?.value;

  Preset<String> get text => textArg.value;

  SlotPreset get textBuilder => textBuilderArg.value;

  Preset<List<StratumChatAttachment>> get attachments => attachmentsArg.value;

  Preset<DateTime> get time => timeArg.value;

  Preset<DateTime> get now => nowArg.value;

  Preset<StratumChatSendStatus> get status => statusArg.value;

  String? get badge => badgeArg?.value;

  Preset<Widget> get cover => coverArg.value;

  Preset<List<Widget>> get actions => actionsArg.value;

  SlotPreset get above => aboveArg.value;

  SlotPreset get below => belowArg.value;

  bool get outgoing => outgoingArg.value;

  bool get edited => editedArg.value;

  bool get deleted => deletedArg.value;

  bool get showAvatar => showAvatarArg.value;

  bool get showTime => showTimeArg.value;

  String? get semanticsLabel => semanticsLabelArg?.value;

  String? get editedLabel => editedLabelArg?.value;

  String? get deletedLabel => deletedLabelArg?.value;

  String? get replyLabel => replyLabelArg?.value;

  String? get messageOptionsLabel => messageOptionsLabelArg?.value;

  Preset<StratumChatMessageCustomStyle> get customStyle => customStyleArg.value;

  bool get pressable => pressableArg.value;

  @override
  List<Arg?> get list => [
    senderArg,
    avatarArg,
    titleArg,
    textArg,
    textBuilderArg,
    attachmentsArg,
    timeArg,
    nowArg,
    statusArg,
    badgeArg,
    coverArg,
    actionsArg,
    aboveArg,
    belowArg,
    outgoingArg,
    editedArg,
    deletedArg,
    showAvatarArg,
    showTimeArg,
    semanticsLabelArg,
    editedLabelArg,
    deletedLabelArg,
    replyLabelArg,
    messageOptionsLabelArg,
    customStyleArg,
    pressableArg,
  ];
}
