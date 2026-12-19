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
[ImageProvider]: an asset, bytes in memory, or another source. A picture
from a web address goes through `StratumNetworkImage`, which keeps it on
the device.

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
    Arg<String>? semanticLabel,
    required Arg<Preset<String>> thumbHash,
    Arg<StratumMediaRatio>? ratio,
    Arg<bool>? portrait,
    required Arg<Preset<String>> label,
    Arg<bool>? showLabel,
    Arg<bool>? showIcon,
    Arg<SlotPreset>? placeholder,
    Arg<StratumMediaLoadingLook>? loadingLook,
    required Arg<Preset<String>> removeLabel,
    Arg<bool>? loading,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<StratumMediaStyle>> customStyle,
    required Arg<Preset<StratumMediaMetrics>> metrics,
    required Arg<Preset<StratumSpinnerMetrics>> spinnerMetrics,
    Arg<SampleLoad>? load,
    Arg<bool>? decorative,
    Arg<bool>? removable,
  }) : this.imageArg = $initArg('image', image, null)!,
       this.semanticLabelArg = $initArg(
         'semanticLabel',
         semanticLabel,
         StringArg('Beach at dusk'),
       )!,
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
       this.removeLabelArg = $initArg('removeLabel', removeLabel, null)!,
       this.loadingArg = $initArg('loading', loading, BoolArg(false))!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!,
       this.metricsArg = $initArg('metrics', metrics, null)!,
       this.spinnerMetricsArg = $initArg(
         'spinnerMetrics',
         spinnerMetrics,
         null,
       )!,
       this.loadArg = $initArg(
         'load',
         load,
         EnumArg<SampleLoad>(SampleLoad.instant, values: SampleLoad.values),
       )!,
       this.decorativeArg = $initArg('decorative', decorative, BoolArg(false))!,
       this.removableArg = $initArg('removable', removable, BoolArg(false))!;

  ImageKnobsArgs.fixed({
    required Preset<ImageProvider<Object>> image,
    String semanticLabel = 'Beach at dusk',
    required Preset<String> thumbHash,
    StratumMediaRatio ratio = StratumMediaRatio.square,
    bool portrait = false,
    required Preset<String> label,
    bool showLabel = true,
    bool showIcon = true,
    SlotPreset placeholder = SlotPreset.none,
    StratumMediaLoadingLook loadingLook = StratumMediaLoadingLook.spinner,
    required Preset<String> removeLabel,
    bool loading = false,
    ThemeMode? themeMode = null,
    required Preset<StratumMediaStyle> customStyle,
    required Preset<StratumMediaMetrics> metrics,
    required Preset<StratumSpinnerMetrics> spinnerMetrics,
    SampleLoad load = SampleLoad.instant,
    bool decorative = false,
    bool removable = false,
  }) : this.imageArg = $initArg('image', Arg.fixed(image), null)!,
       this.semanticLabelArg = $initArg(
         'semanticLabel',
         Arg.fixed(semanticLabel),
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
       this.removeLabelArg = $initArg(
         'removeLabel',
         Arg.fixed(removeLabel),
         null,
       )!,
       this.loadingArg = $initArg('loading', Arg.fixed(loading), null)!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode == null ? null : Arg.fixed(themeMode),
         null,
       ),
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!,
       this.metricsArg = $initArg('metrics', Arg.fixed(metrics), null)!,
       this.spinnerMetricsArg = $initArg(
         'spinnerMetrics',
         Arg.fixed(spinnerMetrics),
         null,
       )!,
       this.loadArg = $initArg('load', Arg.fixed(load), null)!,
       this.decorativeArg = $initArg(
         'decorative',
         Arg.fixed(decorative),
         null,
       )!,
       this.removableArg = $initArg('removable', Arg.fixed(removable), null)!;

  final Arg<Preset<ImageProvider<Object>>> imageArg;

  final Arg<String> semanticLabelArg;

  final Arg<Preset<String>> thumbHashArg;

  final Arg<StratumMediaRatio> ratioArg;

  final Arg<bool> portraitArg;

  final Arg<Preset<String>> labelArg;

  final Arg<bool> showLabelArg;

  final Arg<bool> showIconArg;

  final Arg<SlotPreset> placeholderArg;

  final Arg<StratumMediaLoadingLook> loadingLookArg;

  final Arg<Preset<String>> removeLabelArg;

  final Arg<bool> loadingArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<StratumMediaStyle>> customStyleArg;

  final Arg<Preset<StratumMediaMetrics>> metricsArg;

  final Arg<Preset<StratumSpinnerMetrics>> spinnerMetricsArg;

  final Arg<SampleLoad> loadArg;

  final Arg<bool> decorativeArg;

  final Arg<bool> removableArg;

  Preset<ImageProvider<Object>> get image => imageArg.value;

  String get semanticLabel => semanticLabelArg.value;

  Preset<String> get thumbHash => thumbHashArg.value;

  StratumMediaRatio get ratio => ratioArg.value;

  bool get portrait => portraitArg.value;

  Preset<String> get label => labelArg.value;

  bool get showLabel => showLabelArg.value;

  bool get showIcon => showIconArg.value;

  SlotPreset get placeholder => placeholderArg.value;

  StratumMediaLoadingLook get loadingLook => loadingLookArg.value;

  Preset<String> get removeLabel => removeLabelArg.value;

  bool get loading => loadingArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<StratumMediaStyle> get customStyle => customStyleArg.value;

  Preset<StratumMediaMetrics> get metrics => metricsArg.value;

  Preset<StratumSpinnerMetrics> get spinnerMetrics => spinnerMetricsArg.value;

  SampleLoad get load => loadArg.value;

  bool get decorative => decorativeArg.value;

  bool get removable => removableArg.value;

  @override
  List<Arg?> get list => [
    imageArg,
    semanticLabelArg,
    thumbHashArg,
    ratioArg,
    portraitArg,
    labelArg,
    showLabelArg,
    showIconArg,
    placeholderArg,
    loadingLookArg,
    removeLabelArg,
    loadingArg,
    themeModeArg,
    customStyleArg,
    metricsArg,
    spinnerMetricsArg,
    loadArg,
    decorativeArg,
    removableArg,
  ];
}
