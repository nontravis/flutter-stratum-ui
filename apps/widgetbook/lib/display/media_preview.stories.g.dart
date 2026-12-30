// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'media_preview.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumMediaPreview, StoryArgs<StratumMediaPreview>>;
typedef _Scenario = StratumMediaPreviewScenario;
typedef _Defaults = StratumMediaPreviewDefaults;
typedef _Story = StratumMediaPreviewStory;
typedef _Args = MediaPreviewKnobsArgs;
final StratumMediaPreviewComponent =
    Component<StratumMediaPreview, StoryArgs<StratumMediaPreview>>(
      name: componentMeta.name ?? 'StratumMediaPreview',
      path: componentMeta.path ?? 'display',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Shows one picture, clip, or file at a small size, from the same item the
media viewer takes, and opens the viewer on it when pressed.

The item decides the look: a picture, or a file with a cover, draws cropped
to cover the box; a video adds a play glyph; an audio file draws a music
glyph; a text file whose bytes are in memory draws its first lines; any
other file draws its format's mark. A file on a path or behind a loader is
never read for its look. The preview fills the parent's width and takes the
height [ratio] gives, or fills a box whose sides are both set.

While [loading], or while the picture still decodes, it shows the loading
look; a picture that cannot be shown draws the cannot-preview look. In
both a press opens nothing.

With a [playbackFactory], a press on a video or audio item opens the viewer
and its clip starts at once. With none, a clip does not play there.

## Use when

- An upload row shows a file before it is sent
- A popover, rich tooltip, or marketing modal shows a picture or a clip

## Don't use when

- A sent message shows an attachment; use the chat attachments instead
- Page content shows a picture that never opens; use [StratumImage] or
  [StratumVideo] instead

## Accessibility

- Reads one button, "Open picture, `name`", with the word of the item's
  real kind; with [opensViewer] false it reads one image named `name`
- A press that starts a clip reads "Play video, `name`" or "Play audio,
  `name`", so sound never comes unasked
- The name is [semanticLabel], else the item's label, else the shown
  [fileName], else the file's name; name a picture by what it shows
- While loading or failed, the button reads as disabled and its name ends in
  the loading word, with the percent, or in the cannot-preview word
- The remove button follows the preview for Tab and a screen reader, and
  reads "Remove `name`"; over a picture it takes the look that reads there
- An item with no `tag` still enlarges from the preview when the viewer
  draws what the preview draws, else the viewer fades in; an app that opens
  the viewer from [onPressed] sets the item's `tag` for the enlarge, and
  two previews on one screen must not share a tag''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumMediaPreviewScenario =
    Scenario<StratumMediaPreview, MediaPreviewKnobsArgs>;
typedef StratumMediaPreviewDefaults =
    Defaults<StratumMediaPreview, MediaPreviewKnobsArgs>;

class StratumMediaPreviewStory
    extends Story<StratumMediaPreview, MediaPreviewKnobsArgs> {
  StratumMediaPreviewStory({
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

class MediaPreviewKnobsArgs extends StoryArgs<StratumMediaPreview> {
  MediaPreviewKnobsArgs({
    required Arg<RequiredPreset<MediaViewerItem>> item,
    required Arg<Preset<String>> semanticLabel,
    required Arg<Preset<String>> fileName,
    Arg<bool>? opensViewer,
    required Arg<Preset<MediaPlaybackFactory>> playbackFactory,
    required Arg<Preset<String>> openLabel,
    required Arg<Preset<String>> removeLabel,
    required Arg<Preset<String>> loadingLabel,
    required Arg<Preset<String>> cannotPreviewLabel,
    required Arg<Preset<double>> progress,
    Arg<StratumMediaRatio>? ratio,
    required Arg<Preset<double>> customWidth,
    required Arg<Preset<double>> customHeight,
    Arg<FullWidgetState>? state,
    Arg<bool>? loading,
    Arg<bool>? removable,
    Arg<bool>? replacesOpening,
  }) : this.itemArg = $initArg('item', item, null)!,
       this.semanticLabelArg = $initArg('semanticLabel', semanticLabel, null)!,
       this.fileNameArg = $initArg('fileName', fileName, null)!,
       this.opensViewerArg = $initArg(
         'opensViewer',
         opensViewer,
         BoolArg(true),
       )!,
       this.playbackFactoryArg = $initArg(
         'playbackFactory',
         playbackFactory,
         null,
       )!,
       this.openLabelArg = $initArg('openLabel', openLabel, null)!,
       this.removeLabelArg = $initArg('removeLabel', removeLabel, null)!,
       this.loadingLabelArg = $initArg('loadingLabel', loadingLabel, null)!,
       this.cannotPreviewLabelArg = $initArg(
         'cannotPreviewLabel',
         cannotPreviewLabel,
         null,
       )!,
       this.progressArg = $initArg('progress', progress, null)!,
       this.ratioArg = $initArg(
         'ratio',
         ratio,
         EnumArg<StratumMediaRatio>(
           StratumMediaRatio.square,
           values: StratumMediaRatio.values,
         ),
       )!,
       this.customWidthArg = $initArg('customWidth', customWidth, null)!,
       this.customHeightArg = $initArg('customHeight', customHeight, null)!,
       this.stateArg = $initArg(
         'state',
         state,
         EnumArg<FullWidgetState>(
           FullWidgetState.normal,
           values: FullWidgetState.values,
         ),
       )!,
       this.loadingArg = $initArg('loading', loading, BoolArg(false))!,
       this.removableArg = $initArg('removable', removable, BoolArg(false))!,
       this.replacesOpeningArg = $initArg(
         'replacesOpening',
         replacesOpening,
         BoolArg(false),
       )!;

  MediaPreviewKnobsArgs.fixed({
    required RequiredPreset<MediaViewerItem> item,
    required Preset<String> semanticLabel,
    required Preset<String> fileName,
    bool opensViewer = true,
    required Preset<MediaPlaybackFactory> playbackFactory,
    required Preset<String> openLabel,
    required Preset<String> removeLabel,
    required Preset<String> loadingLabel,
    required Preset<String> cannotPreviewLabel,
    required Preset<double> progress,
    StratumMediaRatio ratio = StratumMediaRatio.square,
    required Preset<double> customWidth,
    required Preset<double> customHeight,
    FullWidgetState state = FullWidgetState.normal,
    bool loading = false,
    bool removable = false,
    bool replacesOpening = false,
  }) : this.itemArg = $initArg('item', Arg.fixed(item), null)!,
       this.semanticLabelArg = $initArg(
         'semanticLabel',
         Arg.fixed(semanticLabel),
         null,
       )!,
       this.fileNameArg = $initArg('fileName', Arg.fixed(fileName), null)!,
       this.opensViewerArg = $initArg(
         'opensViewer',
         Arg.fixed(opensViewer),
         null,
       )!,
       this.playbackFactoryArg = $initArg(
         'playbackFactory',
         Arg.fixed(playbackFactory),
         null,
       )!,
       this.openLabelArg = $initArg('openLabel', Arg.fixed(openLabel), null)!,
       this.removeLabelArg = $initArg(
         'removeLabel',
         Arg.fixed(removeLabel),
         null,
       )!,
       this.loadingLabelArg = $initArg(
         'loadingLabel',
         Arg.fixed(loadingLabel),
         null,
       )!,
       this.cannotPreviewLabelArg = $initArg(
         'cannotPreviewLabel',
         Arg.fixed(cannotPreviewLabel),
         null,
       )!,
       this.progressArg = $initArg('progress', Arg.fixed(progress), null)!,
       this.ratioArg = $initArg('ratio', Arg.fixed(ratio), null)!,
       this.customWidthArg = $initArg(
         'customWidth',
         Arg.fixed(customWidth),
         null,
       )!,
       this.customHeightArg = $initArg(
         'customHeight',
         Arg.fixed(customHeight),
         null,
       )!,
       this.stateArg = $initArg('state', Arg.fixed(state), null)!,
       this.loadingArg = $initArg('loading', Arg.fixed(loading), null)!,
       this.removableArg = $initArg('removable', Arg.fixed(removable), null)!,
       this.replacesOpeningArg = $initArg(
         'replacesOpening',
         Arg.fixed(replacesOpening),
         null,
       )!;

  final Arg<RequiredPreset<MediaViewerItem>> itemArg;

  final Arg<Preset<String>> semanticLabelArg;

  final Arg<Preset<String>> fileNameArg;

  final Arg<bool> opensViewerArg;

  final Arg<Preset<MediaPlaybackFactory>> playbackFactoryArg;

  final Arg<Preset<String>> openLabelArg;

  final Arg<Preset<String>> removeLabelArg;

  final Arg<Preset<String>> loadingLabelArg;

  final Arg<Preset<String>> cannotPreviewLabelArg;

  final Arg<Preset<double>> progressArg;

  final Arg<StratumMediaRatio> ratioArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<FullWidgetState> stateArg;

  final Arg<bool> loadingArg;

  final Arg<bool> removableArg;

  final Arg<bool> replacesOpeningArg;

  RequiredPreset<MediaViewerItem> get item => itemArg.value;

  Preset<String> get semanticLabel => semanticLabelArg.value;

  Preset<String> get fileName => fileNameArg.value;

  bool get opensViewer => opensViewerArg.value;

  Preset<MediaPlaybackFactory> get playbackFactory => playbackFactoryArg.value;

  Preset<String> get openLabel => openLabelArg.value;

  Preset<String> get removeLabel => removeLabelArg.value;

  Preset<String> get loadingLabel => loadingLabelArg.value;

  Preset<String> get cannotPreviewLabel => cannotPreviewLabelArg.value;

  Preset<double> get progress => progressArg.value;

  StratumMediaRatio get ratio => ratioArg.value;

  Preset<double> get customWidth => customWidthArg.value;

  Preset<double> get customHeight => customHeightArg.value;

  FullWidgetState get state => stateArg.value;

  bool get loading => loadingArg.value;

  bool get removable => removableArg.value;

  bool get replacesOpening => replacesOpeningArg.value;

  @override
  List<Arg?> get list => [
    itemArg,
    semanticLabelArg,
    fileNameArg,
    opensViewerArg,
    playbackFactoryArg,
    openLabelArg,
    removeLabelArg,
    loadingLabelArg,
    cannotPreviewLabelArg,
    progressArg,
    ratioArg,
    customWidthArg,
    customHeightArg,
    stateArg,
    loadingArg,
    removableArg,
    replacesOpeningArg,
  ];
}
