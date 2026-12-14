// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'chat_message_input.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumChatMessageInput, StoryArgs<StratumChatMessageInput>>;
typedef _Scenario = StratumChatMessageInputScenario;
typedef _Defaults = StratumChatMessageInputDefaults;
typedef _Story = StratumChatMessageInputStory;
typedef _Args = ChatMessageInputKnobsArgs;
final StratumChatMessageInputComponent =
    Component<StratumChatMessageInput, StoryArgs<StratumChatMessageInput>>(
      name: componentMeta.name ?? 'StratumChatMessageInput',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''The composer of a chat thread: a text field that grows with its text, the
tools row under it, and the attachment chips under that, all in one box.

Also called: Chat input, Message composer.

It takes the width its parent gives and sends nothing itself: [onSend]
gets the typed text, and the app puts the message in the thread. The field
grows from one line to five, then scrolls inside, and the box takes the
text area's border, hover, focus, and disabled looks. The composer clears
the field after [onSend] and keeps focus in it. Send runs when the field
holds text that is not blank, or [uploads] holds a finished one, and no
upload is still on its way. [errorText] draws the error look with its text
under the box. The [above] slot sits over the box, where a reply bar goes.

## Use when

- A chat thread lets the user write text and attach files or images

## Don't use when

- The thread is read-only; leave it out or pass [disabled]
- The user needs formatted text; use a rich text editor instead

## Accessibility

- Reads the field as a multiline text field named "Message" and the
  [thread]; [fieldLabel] replaces the name, [placeholder] the hint
- Reads each chip as an image named by its file, with Loading after the
  name while it uploads, and its remove button as "Remove" and the file
- Tab moves from the field to the tools, then to the chips; on a hardware
  keyboard Enter sends, Shift+Enter adds a line, and Esc calls
  [onCancelled]; a touch keyboard's Enter adds a line
- Keeps focus in the field after a send
- Announces [errorText] when it appears and draws a glyph with it
- Grows the field at once while motion is reduced
- Draws no remove button without [onUploadRemoved], and no tool without its
  callback''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumChatMessageInputScenario =
    Scenario<StratumChatMessageInput, ChatMessageInputKnobsArgs>;
typedef StratumChatMessageInputDefaults =
    Defaults<StratumChatMessageInput, ChatMessageInputKnobsArgs>;

class StratumChatMessageInputStory
    extends Story<StratumChatMessageInput, ChatMessageInputKnobsArgs> {
  StratumChatMessageInputStory({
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

class ChatMessageInputKnobsArgs extends StoryArgs<StratumChatMessageInput> {
  ChatMessageInputKnobsArgs({
    required Arg<RequiredPreset<String>> thread,
    required Arg<Preset<List<StratumChatUpload>>> uploads,
    Arg<SlotPreset>? above,
    Arg<String?>? placeholder,
    Arg<String?>? fieldLabel,
    required Arg<Preset<String>> errorText,
    Arg<String?>? attachFileLabel,
    Arg<String?>? takePhotoLabel,
    Arg<String?>? addMediaLabel,
    Arg<String?>? addEmojiLabel,
    Arg<String?>? sendLabel,
    Arg<String?>? stopLabel,
    required Arg<Preset<String Function(String)>> removeUploadLabel,
    required Arg<Preset<String Function(String)>> uploadingLabel,
    Arg<bool>? streaming,
    Arg<bool>? disabled,
    required Arg<Preset<StratumChatMessageInputCustomStyle>> customStyle,
    Arg<bool>? removable,
  }) : this.threadArg = $initArg('thread', thread, null)!,
       this.uploadsArg = $initArg('uploads', uploads, null)!,
       this.aboveArg = $initArg(
         'above',
         above,
         EnumArg<SlotPreset>(SlotPreset.none, values: SlotPreset.values),
       )!,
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
       this.errorTextArg = $initArg('errorText', errorText, null)!,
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
       this.removeUploadLabelArg = $initArg(
         'removeUploadLabel',
         removeUploadLabel,
         null,
       )!,
       this.uploadingLabelArg = $initArg(
         'uploadingLabel',
         uploadingLabel,
         null,
       )!,
       this.streamingArg = $initArg('streaming', streaming, BoolArg(false))!,
       this.disabledArg = $initArg('disabled', disabled, BoolArg(false))!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!,
       this.removableArg = $initArg('removable', removable, BoolArg(true))!;

  ChatMessageInputKnobsArgs.fixed({
    required RequiredPreset<String> thread,
    required Preset<List<StratumChatUpload>> uploads,
    SlotPreset above = SlotPreset.none,
    String? placeholder = null,
    String? fieldLabel = null,
    required Preset<String> errorText,
    String? attachFileLabel = null,
    String? takePhotoLabel = null,
    String? addMediaLabel = null,
    String? addEmojiLabel = null,
    String? sendLabel = null,
    String? stopLabel = null,
    required Preset<String Function(String)> removeUploadLabel,
    required Preset<String Function(String)> uploadingLabel,
    bool streaming = false,
    bool disabled = false,
    required Preset<StratumChatMessageInputCustomStyle> customStyle,
    bool removable = true,
  }) : this.threadArg = $initArg('thread', Arg.fixed(thread), null)!,
       this.uploadsArg = $initArg('uploads', Arg.fixed(uploads), null)!,
       this.aboveArg = $initArg('above', Arg.fixed(above), null)!,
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
       this.errorTextArg = $initArg('errorText', Arg.fixed(errorText), null)!,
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
       this.removeUploadLabelArg = $initArg(
         'removeUploadLabel',
         Arg.fixed(removeUploadLabel),
         null,
       )!,
       this.uploadingLabelArg = $initArg(
         'uploadingLabel',
         Arg.fixed(uploadingLabel),
         null,
       )!,
       this.streamingArg = $initArg('streaming', Arg.fixed(streaming), null)!,
       this.disabledArg = $initArg('disabled', Arg.fixed(disabled), null)!,
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!,
       this.removableArg = $initArg('removable', Arg.fixed(removable), null)!;

  final Arg<RequiredPreset<String>> threadArg;

  final Arg<Preset<List<StratumChatUpload>>> uploadsArg;

  final Arg<SlotPreset> aboveArg;

  final Arg<String?>? placeholderArg;

  final Arg<String?>? fieldLabelArg;

  final Arg<Preset<String>> errorTextArg;

  final Arg<String?>? attachFileLabelArg;

  final Arg<String?>? takePhotoLabelArg;

  final Arg<String?>? addMediaLabelArg;

  final Arg<String?>? addEmojiLabelArg;

  final Arg<String?>? sendLabelArg;

  final Arg<String?>? stopLabelArg;

  final Arg<Preset<String Function(String)>> removeUploadLabelArg;

  final Arg<Preset<String Function(String)>> uploadingLabelArg;

  final Arg<bool> streamingArg;

  final Arg<bool> disabledArg;

  final Arg<Preset<StratumChatMessageInputCustomStyle>> customStyleArg;

  final Arg<bool> removableArg;

  RequiredPreset<String> get thread => threadArg.value;

  Preset<List<StratumChatUpload>> get uploads => uploadsArg.value;

  SlotPreset get above => aboveArg.value;

  String? get placeholder => placeholderArg?.value;

  String? get fieldLabel => fieldLabelArg?.value;

  Preset<String> get errorText => errorTextArg.value;

  String? get attachFileLabel => attachFileLabelArg?.value;

  String? get takePhotoLabel => takePhotoLabelArg?.value;

  String? get addMediaLabel => addMediaLabelArg?.value;

  String? get addEmojiLabel => addEmojiLabelArg?.value;

  String? get sendLabel => sendLabelArg?.value;

  String? get stopLabel => stopLabelArg?.value;

  Preset<String Function(String)> get removeUploadLabel =>
      removeUploadLabelArg.value;

  Preset<String Function(String)> get uploadingLabel => uploadingLabelArg.value;

  bool get streaming => streamingArg.value;

  bool get disabled => disabledArg.value;

  Preset<StratumChatMessageInputCustomStyle> get customStyle =>
      customStyleArg.value;

  bool get removable => removableArg.value;

  @override
  List<Arg?> get list => [
    threadArg,
    uploadsArg,
    aboveArg,
    placeholderArg,
    fieldLabelArg,
    errorTextArg,
    attachFileLabelArg,
    takePhotoLabelArg,
    addMediaLabelArg,
    addEmojiLabelArg,
    sendLabelArg,
    stopLabelArg,
    removeUploadLabelArg,
    uploadingLabelArg,
    streamingArg,
    disabledArg,
    customStyleArg,
    removableArg,
  ];
}
