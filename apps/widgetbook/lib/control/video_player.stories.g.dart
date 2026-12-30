// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'video_player.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumVideoPlayer, StoryArgs<StratumVideoPlayer>>;
typedef _Scenario = StratumVideoPlayerScenario;
typedef _Defaults = StratumVideoPlayerDefaults;
typedef _Story = StratumVideoPlayerStory;
typedef _Args = VideoPlayerKnobsArgs;
final StratumVideoPlayerComponent =
    Component<StratumVideoPlayer, StoryArgs<StratumVideoPlayer>>(
      name: componentMeta.name ?? 'StratumVideoPlayer',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Plays a video inside a box of its own: the picture whole on black, with the
faded bar, the floating bar, or no controls.

The app makes [controller] and disposes of it; the player does neither, and
starts playback only on a press. It fills the width its parent bounds, else
takes the width of its metrics, and its height follows [ratio].
[customWidth] sets the width, and [customHeight] the height of the box in
place of the ratio's. The faded style keeps its scrubber in the box from a
height of 50 px at the small size and 70 px at the large one, at the
default text size.

The full screen button opens the player over the whole app window, with the
same controller, so the clip plays on; the button, Escape, and the system's
back leave it. The web also asks the browser for full screen, and Android
and iOS hide the system bars and turn a wide video to landscape. Full screen
closes with its player, its controller, or a disabled state.

Before its first play the picture has one play button in its middle and no
bar; the button shows the spinner until the clip moves, and the bar comes
then. A clip that has moved past its start, or ended, has its bar at once,
and full screen has one from the start.

With the bar there, a tap by finger shows or hides it, and a click by mouse
plays or pauses. With no bar, both play or pause. Once the clip has played,
a double click opens or leaves full screen, and so does a double tap on the
middle third; one on the left third seeks 10 s back, and one on the right
third 10 s on. Neither changes whether the clip plays. With no controls a
double press is two single ones.

The settings button opens a menu of [speeds] and [captionTracks]; with no
track and one speed it is left out. The caption of the track the controller
has on shows above the controls, and moves down as they hide.

While the clip plays, the controls hide after 3 s with no pointer move,
tap, or key, or at once as the mouse leaves the player, and a move, a tap,
or a key brings them back. Once there, they stay while the clip does not
play, while the volume slider or the settings menu is open, while a control
has the focus that keys moved there, while a screen reader runs, and on a
disabled player. The scrubber takes the platform's minimum target above and
below its rail.

The app needs a `StratumApplication`, or a `HitOnlyRegion` of its own,
above the player: a debug build stops on an assertion without one, and a
release build gets no grown touch area.

## Use when

- A tutorial, demo, or featured clip is the main content

## Don't use when

- The clip has no picture
- The picture area never plays; use `StratumVideo`

## Accessibility

- The player is one group named [semanticLabel]; the load and a failure are
  each announced once
- With no controls, and before the first play, the picture is one button
  named by what the next press does, then the player's name; as the bar
  comes, its play button takes the focus
- The play button reads what the next press does: Play, Pause, or Replay,
  and the volume button Mute or Unmute
- Focus that Tab or an arrow key moved to a control, and a screen reader,
  keep the controls shown, and hidden controls keep their place and their
  actions for both; reduced motion shows and hides them at once
- With the focus inside, Space or K plays and pauses, M mutes, F enters or
  leaves full screen, C turns captions on or off, Left and Right seek 5 s,
  and Up and Down change the volume by 5%
- Tab goes to the play button, the track, the volume button, the settings
  button, then the full screen button; a narrower player drops the volume
  button first, then the settings button, then the duration, and one too
  narrow even then shrinks its whole bar
- Leaving full screen gives the focus back to where it was; reduced motion
  brings it and takes it at once
- A caption grows with the text size, and is not announced
- A failure shows as a message, with a Retry button where a retry can help''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumVideoPlayerScenario =
    Scenario<StratumVideoPlayer, VideoPlayerKnobsArgs>;
typedef StratumVideoPlayerDefaults =
    Defaults<StratumVideoPlayer, VideoPlayerKnobsArgs>;

class StratumVideoPlayerStory
    extends Story<StratumVideoPlayer, VideoPlayerKnobsArgs> {
  StratumVideoPlayerStory({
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

class VideoPlayerKnobsArgs extends StoryArgs<StratumVideoPlayer> {
  VideoPlayerKnobsArgs({
    required Arg<Preset<MediaPlaybackValue>> controller,
    required Arg<RequiredPreset<String>> semanticLabel,
    required Arg<Preset<ImageProvider<Object>>> poster,
    required Arg<Preset<String>> thumbHash,
    Arg<StratumMediaRatio>? ratio,
    Arg<bool>? portrait,
    required Arg<Preset<List<MediaCaptionTrack>>> captionTracks,
    required Arg<Preset<List<double>>> speeds,
    required Arg<Preset<MediaPlayerLabels>> labels,
    Arg<StratumVideoPlayerStyle>? style,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customWidth,
    required Arg<Preset<double>> customHeight,
    Arg<bool>? disabled,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<StratumVideoPlayerCustomStyle>> customStyle,
    required Arg<Preset<StratumVideoPlayerMetrics>> metrics,
  }) : this.controllerArg = $initArg('controller', controller, null)!,
       this.semanticLabelArg = $initArg('semanticLabel', semanticLabel, null)!,
       this.posterArg = $initArg('poster', poster, null)!,
       this.thumbHashArg = $initArg('thumbHash', thumbHash, null)!,
       this.ratioArg = $initArg(
         'ratio',
         ratio,
         EnumArg<StratumMediaRatio>(
           StratumMediaRatio.r4x3,
           values: StratumMediaRatio.values,
         ),
       )!,
       this.portraitArg = $initArg('portrait', portrait, BoolArg(false))!,
       this.captionTracksArg = $initArg('captionTracks', captionTracks, null)!,
       this.speedsArg = $initArg('speeds', speeds, null)!,
       this.labelsArg = $initArg('labels', labels, null)!,
       this.styleArg = $initArg(
         'style',
         style,
         EnumArg<StratumVideoPlayerStyle>(
           StratumVideoPlayerStyle.faded,
           values: StratumVideoPlayerStyle.values,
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

  VideoPlayerKnobsArgs.fixed({
    required Preset<MediaPlaybackValue> controller,
    required RequiredPreset<String> semanticLabel,
    required Preset<ImageProvider<Object>> poster,
    required Preset<String> thumbHash,
    StratumMediaRatio ratio = StratumMediaRatio.r4x3,
    bool portrait = false,
    required Preset<List<MediaCaptionTrack>> captionTracks,
    required Preset<List<double>> speeds,
    required Preset<MediaPlayerLabels> labels,
    StratumVideoPlayerStyle style = StratumVideoPlayerStyle.faded,
    WidgetSize? size = null,
    required Preset<double> customWidth,
    required Preset<double> customHeight,
    bool disabled = false,
    ThemeMode? themeMode = null,
    required Preset<StratumVideoPlayerCustomStyle> customStyle,
    required Preset<StratumVideoPlayerMetrics> metrics,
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
       this.posterArg = $initArg('poster', Arg.fixed(poster), null)!,
       this.thumbHashArg = $initArg('thumbHash', Arg.fixed(thumbHash), null)!,
       this.ratioArg = $initArg('ratio', Arg.fixed(ratio), null)!,
       this.portraitArg = $initArg('portrait', Arg.fixed(portrait), null)!,
       this.captionTracksArg = $initArg(
         'captionTracks',
         Arg.fixed(captionTracks),
         null,
       )!,
       this.speedsArg = $initArg('speeds', Arg.fixed(speeds), null)!,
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

  final Arg<Preset<ImageProvider<Object>>> posterArg;

  final Arg<Preset<String>> thumbHashArg;

  final Arg<StratumMediaRatio> ratioArg;

  final Arg<bool> portraitArg;

  final Arg<Preset<List<MediaCaptionTrack>>> captionTracksArg;

  final Arg<Preset<List<double>>> speedsArg;

  final Arg<Preset<MediaPlayerLabels>> labelsArg;

  final Arg<StratumVideoPlayerStyle> styleArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<bool> disabledArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<StratumVideoPlayerCustomStyle>> customStyleArg;

  final Arg<Preset<StratumVideoPlayerMetrics>> metricsArg;

  Preset<MediaPlaybackValue> get controller => controllerArg.value;

  RequiredPreset<String> get semanticLabel => semanticLabelArg.value;

  Preset<ImageProvider<Object>> get poster => posterArg.value;

  Preset<String> get thumbHash => thumbHashArg.value;

  StratumMediaRatio get ratio => ratioArg.value;

  bool get portrait => portraitArg.value;

  Preset<List<MediaCaptionTrack>> get captionTracks => captionTracksArg.value;

  Preset<List<double>> get speeds => speedsArg.value;

  Preset<MediaPlayerLabels> get labels => labelsArg.value;

  StratumVideoPlayerStyle get style => styleArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customWidth => customWidthArg.value;

  Preset<double> get customHeight => customHeightArg.value;

  bool get disabled => disabledArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<StratumVideoPlayerCustomStyle> get customStyle => customStyleArg.value;

  Preset<StratumVideoPlayerMetrics> get metrics => metricsArg.value;

  @override
  List<Arg?> get list => [
    controllerArg,
    semanticLabelArg,
    posterArg,
    thumbHashArg,
    ratioArg,
    portraitArg,
    captionTracksArg,
    speedsArg,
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
