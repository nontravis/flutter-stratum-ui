// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'chat_status.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumChatStatus, StoryArgs<StratumChatStatus>>;
typedef _Scenario = StratumChatStatusScenario;
typedef _Defaults = StratumChatStatusDefaults;
typedef _Story = StratumChatStatusStory;
typedef _Args = ChatStatusKnobsArgs;
final StratumChatStatusComponent =
    Component<StratumChatStatus, StoryArgs<StratumChatStatus>>(
      name: componentMeta.name ?? 'StratumChatStatus',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Shows how far a sent message has got: sending, sent, read, or failed with
Retry and discard.

Also called: Delivery status, Send status.

Sits under a sent message's bubble, never under a received one. Sending
draws a spinner, sent one check, and read two checks in the
secondary icon color. Failed draws a Retry button and a discard icon
button in the destructive style, each only when its callback is set, so
none is a dead control; a failed status with neither callback draws a
failure icon. The status follows what the app passes in [status]: the app
resends or removes the message, then changes it. A change between looks
swaps the glyph over the theme's status tick motion, and at once while
motion is reduced.

## Use when

- A message the user sent must show whether it is sending, sent, read, or
  failed
- A failed message needs a one-tap retry or discard

## Don't use when

- The message was received, or a system actor sent it

## Accessibility

- Sending, sent, and read read as the text [statusLabel], else the
  built-in word in English or Thai; sent and read differ by one check
  against two, never by color alone
- A change into failed announces [failedAnnouncement], else "Message not
  sent. Retry", once and assertively; a rebuild that stays failed, and a
  status that starts failed, announce nothing; inside a chat view the view
  announces it, so this status stays silent
- Retry and discard are buttons named [retryLabel] and [discardLabel], else
  the built-in words; Tab moves from Retry to discard, and Enter or Space
  presses the focused one
- Under high contrast the checks draw at full strength; a [customStyle]
  `checkColor` replaces the check color for a contrast exception''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumChatStatusScenario =
    Scenario<StratumChatStatus, ChatStatusKnobsArgs>;
typedef StratumChatStatusDefaults =
    Defaults<StratumChatStatus, ChatStatusKnobsArgs>;

class StratumChatStatusStory
    extends Story<StratumChatStatus, ChatStatusKnobsArgs> {
  StratumChatStatusStory({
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

class ChatStatusKnobsArgs extends StoryArgs<StratumChatStatus> {
  ChatStatusKnobsArgs({
    Arg<StratumChatSendStatus>? status,
    Arg<String?>? statusLabel,
    Arg<String?>? retryLabel,
    Arg<String?>? discardLabel,
    Arg<String?>? failedAnnouncement,
    required Arg<Preset<StratumChatStatusCustomStyle>> customStyle,
    Arg<bool>? retryable,
    Arg<bool>? discardable,
  }) : this.statusArg = $initArg(
         'status',
         status,
         EnumArg<StratumChatSendStatus>(
           StratumChatSendStatus.sent,
           values: StratumChatSendStatus.values,
         ),
       )!,
       this.statusLabelArg = $initArg(
         'statusLabel',
         statusLabel,
         NullableStringArg(null),
       )!,
       this.retryLabelArg = $initArg(
         'retryLabel',
         retryLabel,
         NullableStringArg(null),
       )!,
       this.discardLabelArg = $initArg(
         'discardLabel',
         discardLabel,
         NullableStringArg(null),
       )!,
       this.failedAnnouncementArg = $initArg(
         'failedAnnouncement',
         failedAnnouncement,
         NullableStringArg(null),
       )!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!,
       this.retryableArg = $initArg('retryable', retryable, BoolArg(true))!,
       this.discardableArg = $initArg(
         'discardable',
         discardable,
         BoolArg(true),
       )!;

  ChatStatusKnobsArgs.fixed({
    StratumChatSendStatus status = StratumChatSendStatus.sent,
    String? statusLabel = null,
    String? retryLabel = null,
    String? discardLabel = null,
    String? failedAnnouncement = null,
    required Preset<StratumChatStatusCustomStyle> customStyle,
    bool retryable = true,
    bool discardable = true,
  }) : this.statusArg = $initArg('status', Arg.fixed(status), null)!,
       this.statusLabelArg = $initArg(
         'statusLabel',
         statusLabel == null ? null : Arg.fixed(statusLabel),
         null,
       ),
       this.retryLabelArg = $initArg(
         'retryLabel',
         retryLabel == null ? null : Arg.fixed(retryLabel),
         null,
       ),
       this.discardLabelArg = $initArg(
         'discardLabel',
         discardLabel == null ? null : Arg.fixed(discardLabel),
         null,
       ),
       this.failedAnnouncementArg = $initArg(
         'failedAnnouncement',
         failedAnnouncement == null ? null : Arg.fixed(failedAnnouncement),
         null,
       ),
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!,
       this.retryableArg = $initArg('retryable', Arg.fixed(retryable), null)!,
       this.discardableArg = $initArg(
         'discardable',
         Arg.fixed(discardable),
         null,
       )!;

  final Arg<StratumChatSendStatus> statusArg;

  final Arg<String?>? statusLabelArg;

  final Arg<String?>? retryLabelArg;

  final Arg<String?>? discardLabelArg;

  final Arg<String?>? failedAnnouncementArg;

  final Arg<Preset<StratumChatStatusCustomStyle>> customStyleArg;

  final Arg<bool> retryableArg;

  final Arg<bool> discardableArg;

  StratumChatSendStatus get status => statusArg.value;

  String? get statusLabel => statusLabelArg?.value;

  String? get retryLabel => retryLabelArg?.value;

  String? get discardLabel => discardLabelArg?.value;

  String? get failedAnnouncement => failedAnnouncementArg?.value;

  Preset<StratumChatStatusCustomStyle> get customStyle => customStyleArg.value;

  bool get retryable => retryableArg.value;

  bool get discardable => discardableArg.value;

  @override
  List<Arg?> get list => [
    statusArg,
    statusLabelArg,
    retryLabelArg,
    discardLabelArg,
    failedAnnouncementArg,
    customStyleArg,
    retryableArg,
    discardableArg,
  ];
}
