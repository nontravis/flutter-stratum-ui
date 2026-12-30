// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'inline_audio_player.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumInlineAudioPlayer, StoryArgs<StratumInlineAudioPlayer>>;
typedef _Scenario = StratumInlineAudioPlayerScenario;
typedef _Defaults = StratumInlineAudioPlayerDefaults;
typedef _Story = StratumInlineAudioPlayerStory;
typedef _Args = InlineAudioPlayerKnobsArgs;
final StratumInlineAudioPlayerComponent =
    Component<StratumInlineAudioPlayer, StoryArgs<StratumInlineAudioPlayer>>(
      name: componentMeta.name ?? 'StratumInlineAudioPlayer',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Plays one piece of audio inside the content that holds it: a play button, a
seek track with the time, and a volume button, in one row.

The app makes [controller] and disposes of it; the player does neither, and
starts playback only on a press. It fills the width its parent bounds, else
takes the width of its metrics, and [customWidth] sets it.
[customHeight] sets the least height of its box, which grows with its text.

The app needs a `StratumApplication`, or a `HitOnlyRegion` of its own,
above the player: a debug build stops on an assertion without one, and a
release build gets no grown touch area.

## Use when

- An article or post has an audio version beside its text

## Don't use when

- Playback must go on as the user moves to another page
- The clip has a picture

## Accessibility

- The player is one group named [semanticLabel]; the load and a failure are
  each announced once
- The play button reads what the next press does: Play, Pause, or Replay,
  and the volume button Mute or Unmute
- With the focus inside, Space or K plays and pauses, M mutes, Left and
  Right seek 5 s, and Up and Down change the volume by 5%
- Tab goes to the play button, the track, the volume button, and the volume
  slider that opens on a desktop or the web
- The track is one slider named "Playback position", whose arrows seek 5 s;
  it stays left to right under right-to-left text, while the row mirrors
- A failure shows as a message, with a Retry button where a retry can help''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumInlineAudioPlayerScenario =
    Scenario<StratumInlineAudioPlayer, InlineAudioPlayerKnobsArgs>;
typedef StratumInlineAudioPlayerDefaults =
    Defaults<StratumInlineAudioPlayer, InlineAudioPlayerKnobsArgs>;

class StratumInlineAudioPlayerStory
    extends Story<StratumInlineAudioPlayer, InlineAudioPlayerKnobsArgs> {
  StratumInlineAudioPlayerStory({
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

class InlineAudioPlayerKnobsArgs extends StoryArgs<StratumInlineAudioPlayer> {
  InlineAudioPlayerKnobsArgs({
    required Arg<Preset<MediaPlaybackValue>> controller,
    required Arg<RequiredPreset<String>> semanticLabel,
    required Arg<Preset<MediaPlayerLabels>> labels,
    Arg<StratumFieldStyle>? style,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customWidth,
    required Arg<Preset<double>> customHeight,
    Arg<bool>? disabled,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<StratumInlineAudioPlayerCustomStyle>> customStyle,
    required Arg<Preset<StratumInlineAudioPlayerMetrics>> metrics,
  }) : this.controllerArg = $initArg('controller', controller, null)!,
       this.semanticLabelArg = $initArg('semanticLabel', semanticLabel, null)!,
       this.labelsArg = $initArg('labels', labels, null)!,
       this.styleArg = $initArg(
         'style',
         style,
         EnumArg<StratumFieldStyle>(
           StratumFieldStyle.outline,
           values: StratumFieldStyle.values,
         ),
       )!,
       this.sizeArg = $initArg(
         'size',
         size,
         NullableEnumArg<WidgetSize>(null, values: WidgetSize.values),
       )!,
       this.customWidthArg = $initArg('customWidth', customWidth, null)!,
       this.customHeightArg = $initArg('customHeight', customHeight, null)!,
       this.disabledArg = $initArg('disabled', disabled, BoolArg(false))!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!,
       this.metricsArg = $initArg('metrics', metrics, null)!;

  InlineAudioPlayerKnobsArgs.fixed({
    required Preset<MediaPlaybackValue> controller,
    required RequiredPreset<String> semanticLabel,
    required Preset<MediaPlayerLabels> labels,
    StratumFieldStyle style = StratumFieldStyle.outline,
    WidgetSize? size = null,
    required Preset<double> customWidth,
    required Preset<double> customHeight,
    bool disabled = false,
    ThemeMode? themeMode = null,
    required Preset<StratumInlineAudioPlayerCustomStyle> customStyle,
    required Preset<StratumInlineAudioPlayerMetrics> metrics,
  }) : this.controllerArg = $initArg(
         'controller',
         Arg.fixed(controller),
         null,
       )!,
       this.semanticLabelArg = $initArg(
         'semanticLabel',
         Arg.fixed(semanticLabel),
         null,
       )!,
       this.labelsArg = $initArg('labels', Arg.fixed(labels), null)!,
       this.styleArg = $initArg('style', Arg.fixed(style), null)!,
       this.sizeArg = $initArg(
         'size',
         size == null ? null : Arg.fixed(size),
         null,
       ),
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
       this.disabledArg = $initArg('disabled', Arg.fixed(disabled), null)!,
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
       this.metricsArg = $initArg('metrics', Arg.fixed(metrics), null)!;

  final Arg<Preset<MediaPlaybackValue>> controllerArg;

  final Arg<RequiredPreset<String>> semanticLabelArg;

  final Arg<Preset<MediaPlayerLabels>> labelsArg;

  final Arg<StratumFieldStyle> styleArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<bool> disabledArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<StratumInlineAudioPlayerCustomStyle>> customStyleArg;

  final Arg<Preset<StratumInlineAudioPlayerMetrics>> metricsArg;

  Preset<MediaPlaybackValue> get controller => controllerArg.value;

  RequiredPreset<String> get semanticLabel => semanticLabelArg.value;

  Preset<MediaPlayerLabels> get labels => labelsArg.value;

  StratumFieldStyle get style => styleArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customWidth => customWidthArg.value;

  Preset<double> get customHeight => customHeightArg.value;

  bool get disabled => disabledArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<StratumInlineAudioPlayerCustomStyle> get customStyle =>
      customStyleArg.value;

  Preset<StratumInlineAudioPlayerMetrics> get metrics => metricsArg.value;

  @override
  List<Arg?> get list => [
    controllerArg,
    semanticLabelArg,
    labelsArg,
    styleArg,
    sizeArg,
    customWidthArg,
    customHeightArg,
    disabledArg,
    themeModeArg,
    customStyleArg,
    metricsArg,
  ];
}
