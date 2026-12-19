// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'video.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumVideo, StoryArgs<StratumVideo>>;
typedef _Scenario = StratumVideoScenario;
typedef _Defaults = StratumVideoDefaults;
typedef _Story = StratumVideoStory;
typedef _Args = VideoKnobsArgs;
final StratumVideoComponent = Component<StratumVideo, StoryArgs<StratumVideo>>(
  name: componentMeta.name ?? 'StratumVideo',
  path: componentMeta.path ?? 'display',
  docsBuilder: componentMeta.docsBuilder,
  docComment: r'''Holds a clip's poster in a box of one of the 11 Figma ratios, cropped to
cover the box, with a placeholder while the clip has no poster.

The box fills the parent's width and takes the height [ratio] gives, or
with an unbounded width, such as in a row, the parent's height and the
width [ratio] gives for it; [portrait] swaps the ratio's two sides, and a
square box stays square. It plays nothing on its own: a player goes in
[child]. With no [poster] the FilmStrip icon shows alone; once the poster
fails, the icon shows above [label], else the built-in text.

## Use when

- A card, message, or gallery shows a clip whose file varies per entry
- A player screen needs the clip's picture area

## Don't use when

- The slot holds a still picture or a QR code; use [StratumImage] or the
  planned MockQrCode instead

## Accessibility

- Reads the kind word, then [semanticLabel], as one image node; with a
  [child] it reads one group instead, so a screen reader and Tab reach the
  player's own controls after the name
- While the poster fails, reads the visible label after the name in the
  same node, whole at any text scale
- Give a name that says what the clip shows, and provide captions for its
  speech
- Keeps the box at the same size whether the poster loads, shows, is
  missing, or fails''',
  stories: [
    $Playground..$generatedName = 'Playground',
    $Variants..$generatedName = 'Variants',
    $Accessibility..$generatedName = 'Accessibility',
    $Example..$generatedName = 'Example',
  ],
);
typedef StratumVideoScenario = Scenario<StratumVideo, VideoKnobsArgs>;
typedef StratumVideoDefaults = Defaults<StratumVideo, VideoKnobsArgs>;

class StratumVideoStory extends Story<StratumVideo, VideoKnobsArgs> {
  StratumVideoStory({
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

class VideoKnobsArgs extends StoryArgs<StratumVideo> {
  VideoKnobsArgs({
    Arg<String>? semanticLabel,
    required Arg<Preset<ImageProvider<Object>>> poster,
    required Arg<Preset<String>> thumbHash,
    Arg<StratumMediaRatio>? ratio,
    Arg<bool>? portrait,
    Arg<bool>? showIcon,
    required Arg<Preset<String>> label,
    required Arg<Preset<String>> kindLabel,
    Arg<StratumMediaLoadingLook>? loadingLook,
    required Arg<Preset<String>> removeLabel,
    required Arg<Preset<Widget>> child,
    Arg<bool>? loading,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<StratumMediaStyle>> customStyle,
    required Arg<Preset<StratumMediaMetrics>> metrics,
    required Arg<Preset<StratumSpinnerMetrics>> spinnerMetrics,
    Arg<SampleLoad>? load,
    Arg<bool>? removable,
  }) : this.semanticLabelArg = $initArg(
         'semanticLabel',
         semanticLabel,
         StringArg('Product tour'),
       )!,
       this.posterArg = $initArg('poster', poster, null)!,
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
       this.showIconArg = $initArg('showIcon', showIcon, BoolArg(true))!,
       this.labelArg = $initArg('label', label, null)!,
       this.kindLabelArg = $initArg('kindLabel', kindLabel, null)!,
       this.loadingLookArg = $initArg(
         'loadingLook',
         loadingLook,
         EnumArg<StratumMediaLoadingLook>(
           StratumMediaLoadingLook.spinner,
           values: StratumMediaLoadingLook.values,
         ),
       )!,
       this.removeLabelArg = $initArg('removeLabel', removeLabel, null)!,
       this.childArg = $initArg('child', child, null)!,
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
       this.removableArg = $initArg('removable', removable, BoolArg(false))!;

  VideoKnobsArgs.fixed({
    String semanticLabel = 'Product tour',
    required Preset<ImageProvider<Object>> poster,
    required Preset<String> thumbHash,
    StratumMediaRatio ratio = StratumMediaRatio.square,
    bool portrait = false,
    bool showIcon = true,
    required Preset<String> label,
    required Preset<String> kindLabel,
    StratumMediaLoadingLook loadingLook = StratumMediaLoadingLook.spinner,
    required Preset<String> removeLabel,
    required Preset<Widget> child,
    bool loading = false,
    ThemeMode? themeMode = null,
    required Preset<StratumMediaStyle> customStyle,
    required Preset<StratumMediaMetrics> metrics,
    required Preset<StratumSpinnerMetrics> spinnerMetrics,
    SampleLoad load = SampleLoad.instant,
    bool removable = false,
  }) : this.semanticLabelArg = $initArg(
         'semanticLabel',
         Arg.fixed(semanticLabel),
         null,
       )!,
       this.posterArg = $initArg('poster', Arg.fixed(poster), null)!,
       this.thumbHashArg = $initArg('thumbHash', Arg.fixed(thumbHash), null)!,
       this.ratioArg = $initArg('ratio', Arg.fixed(ratio), null)!,
       this.portraitArg = $initArg('portrait', Arg.fixed(portrait), null)!,
       this.showIconArg = $initArg('showIcon', Arg.fixed(showIcon), null)!,
       this.labelArg = $initArg('label', Arg.fixed(label), null)!,
       this.kindLabelArg = $initArg('kindLabel', Arg.fixed(kindLabel), null)!,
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
       this.childArg = $initArg('child', Arg.fixed(child), null)!,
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
       this.removableArg = $initArg('removable', Arg.fixed(removable), null)!;

  final Arg<String> semanticLabelArg;

  final Arg<Preset<ImageProvider<Object>>> posterArg;

  final Arg<Preset<String>> thumbHashArg;

  final Arg<StratumMediaRatio> ratioArg;

  final Arg<bool> portraitArg;

  final Arg<bool> showIconArg;

  final Arg<Preset<String>> labelArg;

  final Arg<Preset<String>> kindLabelArg;

  final Arg<StratumMediaLoadingLook> loadingLookArg;

  final Arg<Preset<String>> removeLabelArg;

  final Arg<Preset<Widget>> childArg;

  final Arg<bool> loadingArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<StratumMediaStyle>> customStyleArg;

  final Arg<Preset<StratumMediaMetrics>> metricsArg;

  final Arg<Preset<StratumSpinnerMetrics>> spinnerMetricsArg;

  final Arg<SampleLoad> loadArg;

  final Arg<bool> removableArg;

  String get semanticLabel => semanticLabelArg.value;

  Preset<ImageProvider<Object>> get poster => posterArg.value;

  Preset<String> get thumbHash => thumbHashArg.value;

  StratumMediaRatio get ratio => ratioArg.value;

  bool get portrait => portraitArg.value;

  bool get showIcon => showIconArg.value;

  Preset<String> get label => labelArg.value;

  Preset<String> get kindLabel => kindLabelArg.value;

  StratumMediaLoadingLook get loadingLook => loadingLookArg.value;

  Preset<String> get removeLabel => removeLabelArg.value;

  Preset<Widget> get child => childArg.value;

  bool get loading => loadingArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<StratumMediaStyle> get customStyle => customStyleArg.value;

  Preset<StratumMediaMetrics> get metrics => metricsArg.value;

  Preset<StratumSpinnerMetrics> get spinnerMetrics => spinnerMetricsArg.value;

  SampleLoad get load => loadArg.value;

  bool get removable => removableArg.value;

  @override
  List<Arg?> get list => [
    semanticLabelArg,
    posterArg,
    thumbHashArg,
    ratioArg,
    portraitArg,
    showIconArg,
    labelArg,
    kindLabelArg,
    loadingLookArg,
    removeLabelArg,
    childArg,
    loadingArg,
    themeModeArg,
    customStyleArg,
    metricsArg,
    spinnerMetricsArg,
    loadArg,
    removableArg,
  ];
}
