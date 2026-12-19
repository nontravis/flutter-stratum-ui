// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'chat_tools.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumChatTools, StoryArgs<StratumChatTools>>;
typedef _Scenario = StratumChatToolsScenario;
typedef _Defaults = StratumChatToolsDefaults;
typedef _Story = StratumChatToolsStory;
typedef _Args = ChatToolsKnobsArgs;
final StratumChatToolsComponent =
    Component<StratumChatTools, StoryArgs<StratumChatTools>>(
      name: componentMeta.name ?? 'StratumChatTools',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''The control row of a chat message input: file, camera, media, and emoji
tools, then the send button.

Also called: Chat tools, Composer tools.

A dumb row the composer drives: it reads no field, so [canSend] comes from
the composer, which owns the rule for when a message can go. Each tool is
an icon button that shows only when its show flag is on and its callback is
set, so none is a dead control. The tools sit side by side at the start and
send sits at the end edge. Send always shows. It is disabled while
[canSend] is false or [onSendPressed] is null, and while [streaming] with
[onStopPressed] set it becomes the stop button over the theme's send and
stop morph, at once while motion is reduced.

The row draws its own inset, 8 px at the start and 4 px at the end.

## Use when

- Building the control row of a chat message input

## Don't use when

- Placing a chat input in a product screen; use the chat message input
  instead

## Accessibility

- Each control is icon-only, so it reads its label as the name of a button:
  [attachFileLabel], [takePhotoLabel], [addMediaLabel], [addEmojiLabel],
  [sendLabel], and [stopLabel], else the built-in words in English or Thai
- Tab moves across file, camera, media, emoji, and send; Enter or Space
  presses the focused one
- Each control grows to the platform's tap target minimum: 48 by 48 on
  Android, 44 by 44 on iOS, 24 by 24 on desktop and web
- A disabled row fades to half, draws the tools in the primary icon color,
  reads each control as a disabled button, and runs no callback
- Under high contrast every icon draws at full primary strength; a
  [customStyle] color replaces an icon color for a contrast exception''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumChatToolsScenario =
    Scenario<StratumChatTools, ChatToolsKnobsArgs>;
typedef StratumChatToolsDefaults =
    Defaults<StratumChatTools, ChatToolsKnobsArgs>;

class StratumChatToolsStory
    extends Story<StratumChatTools, ChatToolsKnobsArgs> {
  StratumChatToolsStory({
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

class ChatToolsKnobsArgs extends StoryArgs<StratumChatTools> {
  ChatToolsKnobsArgs({
    Arg<bool>? showFile,
    Arg<bool>? showCamera,
    Arg<bool>? showMedia,
    Arg<bool>? showEmoji,
    Arg<bool>? canSend,
    Arg<bool>? streaming,
    Arg<String?>? attachFileLabel,
    Arg<String?>? takePhotoLabel,
    Arg<String?>? addMediaLabel,
    Arg<String?>? addEmojiLabel,
    Arg<String?>? sendLabel,
    Arg<String?>? stopLabel,
    Arg<bool>? disabled,
    required Arg<Preset<StratumChatToolsCustomStyle>> customStyle,
  }) : this.showFileArg = $initArg('showFile', showFile, BoolArg(true))!,
       this.showCameraArg = $initArg('showCamera', showCamera, BoolArg(true))!,
       this.showMediaArg = $initArg('showMedia', showMedia, BoolArg(true))!,
       this.showEmojiArg = $initArg('showEmoji', showEmoji, BoolArg(true))!,
       this.canSendArg = $initArg('canSend', canSend, BoolArg(true))!,
       this.streamingArg = $initArg('streaming', streaming, BoolArg(false))!,
       this.attachFileLabelArg = $initArg(
         'attachFileLabel',
         attachFileLabel,
         NullableStringArg(null),
       )!,
       this.takePhotoLabelArg = $initArg(
         'takePhotoLabel',
         takePhotoLabel,
         NullableStringArg(null),
       )!,
       this.addMediaLabelArg = $initArg(
         'addMediaLabel',
         addMediaLabel,
         NullableStringArg(null),
       )!,
       this.addEmojiLabelArg = $initArg(
         'addEmojiLabel',
         addEmojiLabel,
         NullableStringArg(null),
       )!,
       this.sendLabelArg = $initArg(
         'sendLabel',
         sendLabel,
         NullableStringArg(null),
       )!,
       this.stopLabelArg = $initArg(
         'stopLabel',
         stopLabel,
         NullableStringArg(null),
       )!,
       this.disabledArg = $initArg('disabled', disabled, BoolArg(false))!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!;

  ChatToolsKnobsArgs.fixed({
    bool showFile = true,
    bool showCamera = true,
    bool showMedia = true,
    bool showEmoji = true,
    bool canSend = true,
    bool streaming = false,
    String? attachFileLabel = null,
    String? takePhotoLabel = null,
    String? addMediaLabel = null,
    String? addEmojiLabel = null,
    String? sendLabel = null,
    String? stopLabel = null,
    bool disabled = false,
    required Preset<StratumChatToolsCustomStyle> customStyle,
  }) : this.showFileArg = $initArg('showFile', Arg.fixed(showFile), null)!,
       this.showCameraArg = $initArg(
         'showCamera',
         Arg.fixed(showCamera),
         null,
       )!,
       this.showMediaArg = $initArg('showMedia', Arg.fixed(showMedia), null)!,
       this.showEmojiArg = $initArg('showEmoji', Arg.fixed(showEmoji), null)!,
       this.canSendArg = $initArg('canSend', Arg.fixed(canSend), null)!,
       this.streamingArg = $initArg('streaming', Arg.fixed(streaming), null)!,
       this.attachFileLabelArg = $initArg(
         'attachFileLabel',
         attachFileLabel == null ? null : Arg.fixed(attachFileLabel),
         null,
       ),
       this.takePhotoLabelArg = $initArg(
         'takePhotoLabel',
         takePhotoLabel == null ? null : Arg.fixed(takePhotoLabel),
         null,
       ),
       this.addMediaLabelArg = $initArg(
         'addMediaLabel',
         addMediaLabel == null ? null : Arg.fixed(addMediaLabel),
         null,
       ),
       this.addEmojiLabelArg = $initArg(
         'addEmojiLabel',
         addEmojiLabel == null ? null : Arg.fixed(addEmojiLabel),
         null,
       ),
       this.sendLabelArg = $initArg(
         'sendLabel',
         sendLabel == null ? null : Arg.fixed(sendLabel),
         null,
       ),
       this.stopLabelArg = $initArg(
         'stopLabel',
         stopLabel == null ? null : Arg.fixed(stopLabel),
         null,
       ),
       this.disabledArg = $initArg('disabled', Arg.fixed(disabled), null)!,
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!;

  final Arg<bool> showFileArg;

  final Arg<bool> showCameraArg;

  final Arg<bool> showMediaArg;

  final Arg<bool> showEmojiArg;

  final Arg<bool> canSendArg;

  final Arg<bool> streamingArg;

  final Arg<String?>? attachFileLabelArg;

  final Arg<String?>? takePhotoLabelArg;

  final Arg<String?>? addMediaLabelArg;

  final Arg<String?>? addEmojiLabelArg;

  final Arg<String?>? sendLabelArg;

  final Arg<String?>? stopLabelArg;

  final Arg<bool> disabledArg;

  final Arg<Preset<StratumChatToolsCustomStyle>> customStyleArg;

  bool get showFile => showFileArg.value;

  bool get showCamera => showCameraArg.value;

  bool get showMedia => showMediaArg.value;

  bool get showEmoji => showEmojiArg.value;

  bool get canSend => canSendArg.value;

  bool get streaming => streamingArg.value;

  String? get attachFileLabel => attachFileLabelArg?.value;

  String? get takePhotoLabel => takePhotoLabelArg?.value;

  String? get addMediaLabel => addMediaLabelArg?.value;

  String? get addEmojiLabel => addEmojiLabelArg?.value;

  String? get sendLabel => sendLabelArg?.value;

  String? get stopLabel => stopLabelArg?.value;

  bool get disabled => disabledArg.value;

  Preset<StratumChatToolsCustomStyle> get customStyle => customStyleArg.value;

  @override
  List<Arg?> get list => [
    showFileArg,
    showCameraArg,
    showMediaArg,
    showEmojiArg,
    canSendArg,
    streamingArg,
    attachFileLabelArg,
    takePhotoLabelArg,
    addMediaLabelArg,
    addEmojiLabelArg,
    sendLabelArg,
    stopLabelArg,
    disabledArg,
    customStyleArg,
  ];
}
