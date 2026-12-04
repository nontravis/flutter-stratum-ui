// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'image.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumImage, StoryArgs<StratumImage>>;
typedef _Scenario = StratumImageScenario;
typedef _Defaults = StratumImageDefaults;
typedef _Story = StratumImageStory;
typedef _Args = ImageKnobsArgs;
final StratumImageComponent = Component<StratumImage, StoryArgs<StratumImage>>(
  name: componentMeta.name ?? 'StratumImage',
  path: componentMeta.path ?? 'display',
  docsBuilder: componentMeta.docsBuilder,
  docComment:
      r'''Shows a picture from any image source in a box of one of the 11 Figma
ratios, cropped to cover the box.

The box fills the parent's width and takes the height [ratio] gives, or
with an unbounded width, such as in a row, the parent's height and the
width [ratio] gives for it; [portrait] swaps the ratio's two sides, and a
square box stays square. The picture decodes at the box's size in device
pixels, so a large photo in a small box stays cheap in a list. Pass any
[ImageProvider]: an asset, a network address, bytes in memory, or a
caching source the app picks.

## Use when

- A card, message, or gallery shows a photo whose file varies per entry

## Don't use when

- The slot holds a playable clip or a QR code; use [StratumVideo] or the
  planned MockQrCode instead
- The picture is a person's profile photo; use [StratumCircleAvatar] or
  [StratumSquaredAvatar] instead

## Accessibility

- Reads [semanticLabel] as one image node; give alt text that says what
  the picture shows
- While the box shows its empty look, reads [label] after [semanticLabel]
  in the same node, whether or not [showLabel] draws it; the failed look
  draws and reads its text, whole at any text scale
- Beside a [placeholder], names the node [semanticLabel] with no look label
  after it; the placeholder adds no node, focus stop, or tap
- Adds no image node for [StratumImage.decorative]; an empty
  [semanticLabel] stops a debug build
- Keeps the box at the same size whether the picture loads, shows, is
  missing, or fails''',
  stories: [
    $Playground..$generatedName = 'Playground',
    $Variants..$generatedName = 'Variants',
    $Accessibility..$generatedName = 'Accessibility',
    $Example..$generatedName = 'Example',
  ],
);
typedef StratumImageScenario = Scenario<StratumImage, ImageKnobsArgs>;
typedef StratumImageDefaults = Defaults<StratumImage, ImageKnobsArgs>;

class StratumImageStory extends Story<StratumImage, ImageKnobsArgs> {
  StratumImageStory({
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

class ImageKnobsArgs extends StoryArgs<StratumImage> {
  ImageKnobsArgs({
    required Arg<Preset<ImageProvider<Object>>> image,
    Arg<SampleLoad>? load,
    Arg<String>? semanticLabel,
    Arg<bool>? decorative,
    required Arg<Preset<String>> thumbHash,
    Arg<StratumMediaRatio>? ratio,
    Arg<bool>? portrait,
    required Arg<Preset<String>> label,
    Arg<bool>? showLabel,
    Arg<bool>? showIcon,
    Arg<SlotPreset>? placeholder,
    Arg<StratumMediaLoadingLook>? loadingLook,
    Arg<bool>? loading,
    Arg<bool>? removable,
    required Arg<Preset<String>> removeLabel,
    required Arg<Preset<StratumMediaMetrics>> metrics,
    required Arg<Preset<StratumSpinnerMetrics>> spinnerMetrics,
    required Arg<Preset<StratumMediaStyle>> customStyle,
  }) : this.imageArg = $initArg('image', image, null)!,
       this.loadArg = $initArg(
         'load',
         load,
         EnumArg<SampleLoad>(SampleLoad.instant, values: SampleLoad.values),
       )!,
       this.semanticLabelArg = $initArg(
         'semanticLabel',
         semanticLabel,
         StringArg('Beach at dusk'),
       )!,
       this.decorativeArg = $initArg('decorative', decorative, BoolArg(false))!,
       this.thumbHashArg = $initArg('thumbHash', thumbHash, null)!,
       this.ratioArg = $initArg(
         'ratio',
         ratio,
         EnumArg<StratumMediaRatio>(
           StratumMediaRatio.square,
           values: StratumMediaRatio.values,
         ),
       )!,
       this.portraitArg = $initArg('portrait', portrait, BoolArg(false))!,
       this.labelArg = $initArg('label', label, null)!,
       this.showLabelArg = $initArg('showLabel', showLabel, BoolArg(true))!,
       this.showIconArg = $initArg('showIcon', showIcon, BoolArg(true))!,
       this.placeholderArg = $initArg(
         'placeholder',
         placeholder,
         EnumArg<SlotPreset>(SlotPreset.none, values: SlotPreset.values),
       )!,
       this.loadingLookArg = $initArg(
         'loadingLook',
         loadingLook,
         EnumArg<StratumMediaLoadingLook>(
           StratumMediaLoadingLook.spinner,
           values: StratumMediaLoadingLook.values,
         ),
       )!,
       this.loadingArg = $initArg('loading', loading, BoolArg(false))!,
       this.removableArg = $initArg('removable', removable, BoolArg(false))!,
       this.removeLabelArg = $initArg('removeLabel', removeLabel, null)!,
       this.metricsArg = $initArg('metrics', metrics, null)!,
       this.spinnerMetricsArg = $initArg(
         'spinnerMetrics',
         spinnerMetrics,
         null,
       )!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!;

  ImageKnobsArgs.fixed({
    required Preset<ImageProvider<Object>> image,
    SampleLoad load = SampleLoad.instant,
    String semanticLabel = 'Beach at dusk',
    bool decorative = false,
    required Preset<String> thumbHash,
    StratumMediaRatio ratio = StratumMediaRatio.square,
    bool portrait = false,
    required Preset<String> label,
    bool showLabel = true,
    bool showIcon = true,
    SlotPreset placeholder = SlotPreset.none,
    StratumMediaLoadingLook loadingLook = StratumMediaLoadingLook.spinner,
    bool loading = false,
    bool removable = false,
    required Preset<String> removeLabel,
    required Preset<StratumMediaMetrics> metrics,
    required Preset<StratumSpinnerMetrics> spinnerMetrics,
    required Preset<StratumMediaStyle> customStyle,
  }) : this.imageArg = $initArg('image', Arg.fixed(image), null)!,
       this.loadArg = $initArg('load', Arg.fixed(load), null)!,
       this.semanticLabelArg = $initArg(
         'semanticLabel',
         Arg.fixed(semanticLabel),
         null,
       )!,
       this.decorativeArg = $initArg(
         'decorative',
         Arg.fixed(decorative),
         null,
       )!,
       this.thumbHashArg = $initArg('thumbHash', Arg.fixed(thumbHash), null)!,
       this.ratioArg = $initArg('ratio', Arg.fixed(ratio), null)!,
       this.portraitArg = $initArg('portrait', Arg.fixed(portrait), null)!,
       this.labelArg = $initArg('label', Arg.fixed(label), null)!,
       this.showLabelArg = $initArg('showLabel', Arg.fixed(showLabel), null)!,
       this.showIconArg = $initArg('showIcon', Arg.fixed(showIcon), null)!,
       this.placeholderArg = $initArg(
         'placeholder',
         Arg.fixed(placeholder),
         null,
       )!,
       this.loadingLookArg = $initArg(
         'loadingLook',
         Arg.fixed(loadingLook),
         null,
       )!,
       this.loadingArg = $initArg('loading', Arg.fixed(loading), null)!,
       this.removableArg = $initArg('removable', Arg.fixed(removable), null)!,
       this.removeLabelArg = $initArg(
         'removeLabel',
         Arg.fixed(removeLabel),
         null,
       )!,
       this.metricsArg = $initArg('metrics', Arg.fixed(metrics), null)!,
       this.spinnerMetricsArg = $initArg(
         'spinnerMetrics',
         Arg.fixed(spinnerMetrics),
         null,
       )!,
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!;

  final Arg<Preset<ImageProvider<Object>>> imageArg;

  final Arg<SampleLoad> loadArg;

  final Arg<String> semanticLabelArg;

  final Arg<bool> decorativeArg;

  final Arg<Preset<String>> thumbHashArg;

  final Arg<StratumMediaRatio> ratioArg;

  final Arg<bool> portraitArg;

  final Arg<Preset<String>> labelArg;

  final Arg<bool> showLabelArg;

  final Arg<bool> showIconArg;

  final Arg<SlotPreset> placeholderArg;

  final Arg<StratumMediaLoadingLook> loadingLookArg;

  final Arg<bool> loadingArg;

  final Arg<bool> removableArg;

  final Arg<Preset<String>> removeLabelArg;

  final Arg<Preset<StratumMediaMetrics>> metricsArg;

  final Arg<Preset<StratumSpinnerMetrics>> spinnerMetricsArg;

  final Arg<Preset<StratumMediaStyle>> customStyleArg;

  Preset<ImageProvider<Object>> get image => imageArg.value;

  SampleLoad get load => loadArg.value;

  String get semanticLabel => semanticLabelArg.value;

  bool get decorative => decorativeArg.value;

  Preset<String> get thumbHash => thumbHashArg.value;

  StratumMediaRatio get ratio => ratioArg.value;

  bool get portrait => portraitArg.value;

  Preset<String> get label => labelArg.value;

  bool get showLabel => showLabelArg.value;

  bool get showIcon => showIconArg.value;

  SlotPreset get placeholder => placeholderArg.value;

  StratumMediaLoadingLook get loadingLook => loadingLookArg.value;

  bool get loading => loadingArg.value;

  bool get removable => removableArg.value;

  Preset<String> get removeLabel => removeLabelArg.value;

  Preset<StratumMediaMetrics> get metrics => metricsArg.value;

  Preset<StratumSpinnerMetrics> get spinnerMetrics => spinnerMetricsArg.value;

  Preset<StratumMediaStyle> get customStyle => customStyleArg.value;

  @override
  List<Arg?> get list => [
    imageArg,
    loadArg,
    semanticLabelArg,
    decorativeArg,
    thumbHashArg,
    ratioArg,
    portraitArg,
    labelArg,
    showLabelArg,
    showIconArg,
    placeholderArg,
    loadingLookArg,
    loadingArg,
    removableArg,
    removeLabelArg,
    metricsArg,
    spinnerMetricsArg,
    customStyleArg,
  ];
}
