// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'floated_audio_player.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumFloatedAudioPlayer, StoryArgs<StratumFloatedAudioPlayer>>;
typedef _Scenario = StratumFloatedAudioPlayerScenario;
typedef _Defaults = StratumFloatedAudioPlayerDefaults;
typedef _Story = StratumFloatedAudioPlayerStory;
typedef _Args = FloatedAudioPlayerKnobsArgs;
final StratumFloatedAudioPlayerComponent =
    Component<StratumFloatedAudioPlayer, StoryArgs<StratumFloatedAudioPlayer>>(
      name: componentMeta.name ?? 'StratumFloatedAudioPlayer',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Plays one long track in a bar that the app places over its pages: the
title, back and next, play, a seek track with the time, the volume, and
close.

The app decides where the bar sits; the player takes the box its parent
gives and opens no overlay of its own. At its own width of 840 px or more
it draws the desktop layout, one row with the [cover] and the volume, else
the mobile layout, which draws neither; [platform] forces one. A desktop
layout in a narrow box gives up the volume track, the title's least width,
the cover, and the volume button, in that order, and then puts the scrubber
on a line of its own; a title with less than 48 px there is not drawn. The
keys still work the volume. The app
makes [controller] and disposes of it; the player does neither, and starts
playback only on a press. It fills the width its parent bounds, else takes
the width of its metrics (320 px, or 1366 px where [platform] forces the
desktop layout), and [customWidth] sets it. Its height is a least height,
which grows with its text.

The app needs a `StratumApplication`, or a `HitOnlyRegion` of its own,
above the player: a debug build stops on an assertion without one, and a
release build gets no grown touch area.

## Use when

- A podcast episode or a long talk must keep playing while the user moves
  between pages

## Don't use when

- The audio belongs to one article or post: use
  `StratumInlineAudioPlayer`
- A bar over the screen would cover content the user must reach on a phone

## Accessibility

- The player is one group named [semanticLabel]; the load and a failure are
  each announced once, as is a new [track], not the first one
- A long title stays on one line, and a screen reader reads it whole, also
  where a narrow desktop layout has no room to draw it
- With the focus inside, Space or K plays and pauses, M mutes, Left and
  Right seek 5 s, and Up and Down change the volume by 5%
- Tab follows the drawn order, and Retry takes the place of play
- Both tracks stay left to right under right-to-left text, while the bar
  mirrors''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumFloatedAudioPlayerScenario =
    Scenario<StratumFloatedAudioPlayer, FloatedAudioPlayerKnobsArgs>;
typedef StratumFloatedAudioPlayerDefaults =
    Defaults<StratumFloatedAudioPlayer, FloatedAudioPlayerKnobsArgs>;

class StratumFloatedAudioPlayerStory
    extends Story<StratumFloatedAudioPlayer, FloatedAudioPlayerKnobsArgs> {
  StratumFloatedAudioPlayerStory({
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

class FloatedAudioPlayerKnobsArgs extends StoryArgs<StratumFloatedAudioPlayer> {
  FloatedAudioPlayerKnobsArgs({
    required Arg<Preset<MediaPlaybackValue>> controller,
    required Arg<RequiredPreset<String>> semanticLabel,
    required Arg<Preset<String>> track,
    required Arg<Preset<String>> artist,
    required Arg<Preset<ImageProvider<Object>>> cover,
    required Arg<Preset<String>> thumbHash,
    Arg<bool>? showVolume,
    Arg<StratumFloatedAudioPlayerPlatform?>? platform,
    required Arg<Preset<MediaPlayerLabels>> labels,
    required Arg<Preset<double>> customWidth,
    Arg<bool>? disabled,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<StratumFloatedAudioPlayerCustomStyle>> customStyle,
    required Arg<Preset<StratumFloatedAudioPlayerMetrics>> metrics,
    Arg<bool>? hasBack,
    Arg<bool>? hasNext,
    Arg<bool>? closable,
  }) : this.controllerArg = $initArg('controller', controller, null)!,
       this.semanticLabelArg = $initArg('semanticLabel', semanticLabel, null)!,
       this.trackArg = $initArg('track', track, null)!,
       this.artistArg = $initArg('artist', artist, null)!,
       this.coverArg = $initArg('cover', cover, null)!,
       this.thumbHashArg = $initArg('thumbHash', thumbHash, null)!,
       this.showVolumeArg = $initArg('showVolume', showVolume, BoolArg(true))!,
       this.platformArg = $initArg(
         'platform',
         platform,
         NullableEnumArg<StratumFloatedAudioPlayerPlatform>(
           null,
           values: StratumFloatedAudioPlayerPlatform.values,
         ),
       )!,
       this.labelsArg = $initArg('labels', labels, null)!,
       this.customWidthArg = $initArg('customWidth', customWidth, null)!,
       this.disabledArg = $initArg('disabled', disabled, BoolArg(false))!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!,
       this.metricsArg = $initArg('metrics', metrics, null)!,
       this.hasBackArg = $initArg('hasBack', hasBack, BoolArg(true))!,
       this.hasNextArg = $initArg('hasNext', hasNext, BoolArg(true))!,
       this.closableArg = $initArg('closable', closable, BoolArg(false))!;

  FloatedAudioPlayerKnobsArgs.fixed({
    required Preset<MediaPlaybackValue> controller,
    required RequiredPreset<String> semanticLabel,
    required Preset<String> track,
    required Preset<String> artist,
    required Preset<ImageProvider<Object>> cover,
    required Preset<String> thumbHash,
    bool showVolume = true,
    StratumFloatedAudioPlayerPlatform? platform = null,
    required Preset<MediaPlayerLabels> labels,
    required Preset<double> customWidth,
    bool disabled = false,
    ThemeMode? themeMode = null,
    required Preset<StratumFloatedAudioPlayerCustomStyle> customStyle,
    required Preset<StratumFloatedAudioPlayerMetrics> metrics,
    bool hasBack = true,
    bool hasNext = true,
    bool closable = false,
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
       this.trackArg = $initArg('track', Arg.fixed(track), null)!,
       this.artistArg = $initArg('artist', Arg.fixed(artist), null)!,
       this.coverArg = $initArg('cover', Arg.fixed(cover), null)!,
       this.thumbHashArg = $initArg('thumbHash', Arg.fixed(thumbHash), null)!,
       this.showVolumeArg = $initArg(
         'showVolume',
         Arg.fixed(showVolume),
         null,
       )!,
       this.platformArg = $initArg(
         'platform',
         platform == null ? null : Arg.fixed(platform),
         null,
       ),
       this.labelsArg = $initArg('labels', Arg.fixed(labels), null)!,
       this.customWidthArg = $initArg(
         'customWidth',
         Arg.fixed(customWidth),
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
       this.metricsArg = $initArg('metrics', Arg.fixed(metrics), null)!,
       this.hasBackArg = $initArg('hasBack', Arg.fixed(hasBack), null)!,
       this.hasNextArg = $initArg('hasNext', Arg.fixed(hasNext), null)!,
       this.closableArg = $initArg('closable', Arg.fixed(closable), null)!;

  final Arg<Preset<MediaPlaybackValue>> controllerArg;

  final Arg<RequiredPreset<String>> semanticLabelArg;

  final Arg<Preset<String>> trackArg;

  final Arg<Preset<String>> artistArg;

  final Arg<Preset<ImageProvider<Object>>> coverArg;

  final Arg<Preset<String>> thumbHashArg;

  final Arg<bool> showVolumeArg;

  final Arg<StratumFloatedAudioPlayerPlatform?>? platformArg;

  final Arg<Preset<MediaPlayerLabels>> labelsArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<bool> disabledArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<StratumFloatedAudioPlayerCustomStyle>> customStyleArg;

  final Arg<Preset<StratumFloatedAudioPlayerMetrics>> metricsArg;

  final Arg<bool> hasBackArg;

  final Arg<bool> hasNextArg;

  final Arg<bool> closableArg;

  Preset<MediaPlaybackValue> get controller => controllerArg.value;

  RequiredPreset<String> get semanticLabel => semanticLabelArg.value;

  Preset<String> get track => trackArg.value;

  Preset<String> get artist => artistArg.value;

  Preset<ImageProvider<Object>> get cover => coverArg.value;

  Preset<String> get thumbHash => thumbHashArg.value;

  bool get showVolume => showVolumeArg.value;

  StratumFloatedAudioPlayerPlatform? get platform => platformArg?.value;

  Preset<MediaPlayerLabels> get labels => labelsArg.value;

  Preset<double> get customWidth => customWidthArg.value;

  bool get disabled => disabledArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<StratumFloatedAudioPlayerCustomStyle> get customStyle =>
      customStyleArg.value;

  Preset<StratumFloatedAudioPlayerMetrics> get metrics => metricsArg.value;

  bool get hasBack => hasBackArg.value;

  bool get hasNext => hasNextArg.value;

  bool get closable => closableArg.value;

  @override
  List<Arg?> get list => [
    controllerArg,
    semanticLabelArg,
    trackArg,
    artistArg,
    coverArg,
    thumbHashArg,
    showVolumeArg,
    platformArg,
    labelsArg,
    customWidthArg,
    disabledArg,
    themeModeArg,
    customStyleArg,
    metricsArg,
    hasBackArg,
    hasNextArg,
    closableArg,
  ];
}
