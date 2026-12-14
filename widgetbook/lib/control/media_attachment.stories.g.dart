// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'media_attachment.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumMediaAttachment, StoryArgs<StratumMediaAttachment>>;
typedef _Scenario = StratumMediaAttachmentScenario;
typedef _Defaults = StratumMediaAttachmentDefaults;
typedef _Story = StratumMediaAttachmentStory;
typedef _Args = MediaAttachmentKnobsArgs;
final StratumMediaAttachmentComponent =
    Component<StratumMediaAttachment, StoryArgs<StratumMediaAttachment>>(
      name: componentMeta.name ?? 'StratumMediaAttachment',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Previews the pictures attached to one chat message in a compact row, with
a "+N" tile for the pictures it does not show.

Also called: Photo strip, Image attachment.

Each picture draws in a box reserved from its `aspectRatio`, as tall as the
design gives the count of the message: 125 px for one picture, 100 px for
two or three, and 73 px for four or more, or shorter when the parent is
narrower than the box, so the box always keeps its ratio. The box keeps its
size before and after the picture loads; a wrong ratio crops the picture to
cover the box and never overflows. The first [visible] pictures show in a
row, 8 px apart, that wraps 8 px below when the parent is too narrow; the
count of the rest follows as "+2", with no space and no spelled-out word, in
a square tile as tall as the pictures. A load error draws the image's
unavailable look in the same box.

A picture is a button only when [onMediaPressed] is set, and the tile only
when [onOverflowPressed] is set; with none, each reads as an image or as
text, so no control is dead. The package never opens a picture: the app
does. [customStyle] restyles the pictures and the tile.

## Use when

- One or more images are attached to a single chat message

## Don't use when

- The attachments are documents or other files; use the file attachment
  instead
- The user must browse the images at full size; open an image viewer from
  [onMediaPressed] instead

## Accessibility

- Each picture reads its caption, else its file name, else the word
  "image", as alt text; a pressable one reads it as an image button
- The tile shows "+2" and reads "2 more images", in English or Thai, or
  [moreImagesLabel]
- Tab moves across the pictures in reading order and then the tile; Enter,
  Space, or a tap runs the callback
- Each button keeps the platform's smallest tap target (48 px on Android,
  44 px on iOS, 24 px on desktop and web), growing around a picture too
  narrow for it and around the tile
- The tile carries the count as text, never by color alone; its label draws
  in the tertiary text color, and in the primary one under high contrast''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumMediaAttachmentScenario =
    Scenario<StratumMediaAttachment, MediaAttachmentKnobsArgs>;
typedef StratumMediaAttachmentDefaults =
    Defaults<StratumMediaAttachment, MediaAttachmentKnobsArgs>;

class StratumMediaAttachmentStory
    extends Story<StratumMediaAttachment, MediaAttachmentKnobsArgs> {
  StratumMediaAttachmentStory({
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

class MediaAttachmentKnobsArgs extends StoryArgs<StratumMediaAttachment> {
  MediaAttachmentKnobsArgs({
    required Arg<RequiredPreset<List<StratumChatAttachmentMedia>>> media,
    Arg<int>? visible,
    required Arg<Preset<String Function(int)>> moreImagesLabel,
    required Arg<Preset<StratumMediaAttachmentCustomStyle>> customStyle,
    Arg<bool>? pressable,
    Arg<bool>? expandable,
  }) : this.mediaArg = $initArg('media', media, null)!,
       this.visibleArg = $initArg('visible', visible, IntArg(3))!,
       this.moreImagesLabelArg = $initArg(
         'moreImagesLabel',
         moreImagesLabel,
         null,
       )!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!,
       this.pressableArg = $initArg('pressable', pressable, BoolArg(true))!,
       this.expandableArg = $initArg('expandable', expandable, BoolArg(true))!;

  MediaAttachmentKnobsArgs.fixed({
    required RequiredPreset<List<StratumChatAttachmentMedia>> media,
    int visible = 3,
    required Preset<String Function(int)> moreImagesLabel,
    required Preset<StratumMediaAttachmentCustomStyle> customStyle,
    bool pressable = true,
    bool expandable = true,
  }) : this.mediaArg = $initArg('media', Arg.fixed(media), null)!,
       this.visibleArg = $initArg('visible', Arg.fixed(visible), null)!,
       this.moreImagesLabelArg = $initArg(
         'moreImagesLabel',
         Arg.fixed(moreImagesLabel),
         null,
       )!,
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!,
       this.pressableArg = $initArg('pressable', Arg.fixed(pressable), null)!,
       this.expandableArg = $initArg(
         'expandable',
         Arg.fixed(expandable),
         null,
       )!;

  final Arg<RequiredPreset<List<StratumChatAttachmentMedia>>> mediaArg;

  final Arg<int> visibleArg;

  final Arg<Preset<String Function(int)>> moreImagesLabelArg;

  final Arg<Preset<StratumMediaAttachmentCustomStyle>> customStyleArg;

  final Arg<bool> pressableArg;

  final Arg<bool> expandableArg;

  RequiredPreset<List<StratumChatAttachmentMedia>> get media => mediaArg.value;

  int get visible => visibleArg.value;

  Preset<String Function(int)> get moreImagesLabel => moreImagesLabelArg.value;

  Preset<StratumMediaAttachmentCustomStyle> get customStyle =>
      customStyleArg.value;

  bool get pressable => pressableArg.value;

  bool get expandable => expandableArg.value;

  @override
  List<Arg?> get list => [
    mediaArg,
    visibleArg,
    moreImagesLabelArg,
    customStyleArg,
    pressableArg,
    expandableArg,
  ];
}
