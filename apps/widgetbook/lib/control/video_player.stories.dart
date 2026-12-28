import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/video_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_ratio.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_caption_track.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_failure.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_value.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_player_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_player.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../display/image_knobs.dart';
import '../kit/accessibility_scenarios.dart';
import '../kit/custom_size_presets.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/example_gallery.dart';
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'media_player_presets.dart';
import 'video_player_knobs.dart';

part 'video_player.stories.g.dart';
part 'video_player.stories.usage.g.dart';

/// Stands for the Developer's controller in the Docs preview, which plays
/// nothing real: the Playground alone plays the sample clip.
final lessonVideo = SampleVideoController(sampleReady);

@UsageExample.show()
Widget _example(BuildContext context) =>
    StratumVideoPlayer(controller: lessonVideo, semanticLabel: 'Lesson 1');

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55858-88669',
  ),
  usage: _$usage,
  dos: [
    'Use it when a tutorial, demo, or featured clip is the main content and '
        'needs visible controls.',
    'Use its no-controls style when the picture alone should play and pause.',
    'Make the controller in your `State` and dispose of it there.',
    'Pass caption tracks for every video with speech.',
  ],
  donts: [
    'Use it for audio: use the inline or the floated audio player.',
    'Use it for a picture area with no playback: use the video placeholder.',
    'Start it with sound on its own.',
  ],
  accessibility: [
    'The player is one group named `semanticLabel`; the load and a failure '
        'are each announced once.',
    'The play and volume buttons are named by what the next press does.',
    'With the focus inside, Space or K plays and pauses, M mutes, F enters or '
        'leaves full screen, C turns captions on or off, Left and Right seek '
        '5 s, and Up and Down change the volume.',
    'Keyboard focus and a screen reader keep the controls shown; reduced '
        'motion shows and hides them at once.',
    'The row of controls mirrors under right-to-left text, while both tracks '
        'stay left to right.',
    'A narrow player drops the volume button, then the settings button, then '
        'the duration, before it shrinks one.',
  ],
);

const meta = Meta(StratumVideoPlayer.new, argsType: VideoPlayerKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Video player',
  path: CatalogFolder.mediaPlayer,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

const _lessonName = SampleText(th: 'บทเรียนที่ 1', en: 'Lesson 1');
const _interviewName = SampleText(th: 'บทสัมภาษณ์', en: 'Interview');
const _storyName = SampleText(th: 'เรื่องราว', en: 'Story');
const _demoName = SampleText(th: 'สาธิตสินค้า', en: 'Product demo');

final _names = <RequiredPreset<String>>[
  RequiredPreset(_lessonName.en, _lessonName.of),
  RequiredPreset(_interviewName.en, _interviewName.of),
];

final _posterPresets = <Preset<ImageProvider>>[
  const Preset.none(),
  Preset('Sunset picture', (context) => const AssetImage(sampleSunsetPath)),
  Preset('Ocean picture', (context) => const AssetImage(sampleOceanPath)),
  Preset('Never arrives', (context) => const NeverArrivingPicture()),
];

final _captionPresets = <Preset<List<MediaCaptionTrack>>>[
  Preset('English and Thai', (context) => sampleCaptionTracks),
  const Preset.none(),
];

final _speedPresets = <Preset<List<double>>>[
  const Preset.none(),
  Preset('Half and double', (context) => const [0.5, 1, 2]),
  Preset('Normal only', (context) => const [1]),
];

final _widthPresets = customSizePresets(const [320.0, 480.0, 900.0]);

final _heightPresets = customSizePresets(const [180.0, 270.0, 400.0]);

final _customStylePresets = <Preset<StratumVideoPlayerCustomStyle>>[
  const Preset.none(),
  Preset(
    'Brand colors',
    (context) => StratumVideoPlayerCustomStyle(
      controlsBackground: context.theme.color.background.muted.brand,
      foreground: context.theme.color.text.color.brand,
      border: context.theme.color.border.color.brand,
      borderRadius: BorderRadius.circular(context.theme.radius.lg),
    ),
  ),
];

final _metricsPresets = <Preset<StratumVideoPlayerMetrics>>[
  const Preset.none(),
  Preset(
    'Large badge',
    (context) =>
        StratumVideoPlayerMetrics.of(WidgetSize.large)
            .copyWith(badgeSide: 56, badgeRadius: 28, badgeGlyphSide: 32),
  ),
];

/// A fresh set of knobs, one per constructor param.
VideoPlayerKnobsArgs _knobs() => VideoPlayerKnobsArgs(
  controller: presetKnob('controller', playbackStatePresets),
  semanticLabel: requiredPresetKnob('semanticLabel', _names),
  poster: presetKnob('poster', _posterPresets),
  thumbHash: presetKnob('thumbHash', thumbHashPresets),
  ratio: EnumArg<StratumMediaRatio>(
    StratumMediaRatio.r4x3,
    name: 'ratio',
    values: StratumMediaRatio.values,
  ),
  captionTracks: presetKnob('captionTracks', _captionPresets),
  speeds: presetKnob('speeds', _speedPresets),
  labels: presetKnob('labels', mediaLabelPresets),
  style: EnumArg<StratumVideoPlayerStyle>(
    StratumVideoPlayerStyle.faded,
    name: 'style',
    values: StratumVideoPlayerStyle.values,
  ),
  size: NullableEnumArg<WidgetSize>(
    null,
    name: 'size',
    values: StratumVideoPlayerMetrics.steps,
  ),
  customWidth: presetKnob('customWidth', _widthPresets),
  customHeight: presetKnob('customHeight', _heightPresets),
  customStyle: presetKnob('customStyle', _customStylePresets),
  metrics: presetKnob('metrics', _metricsPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
VideoPlayerKnobsArgs _fixedKnobs() => VideoPlayerKnobsArgs.fixed(
  controller: playbackStatePresets.first,
  semanticLabel: _names.first,
  poster: _posterPresets.first,
  thumbHash: thumbHashPresets.first,
  captionTracks: _captionPresets.first,
  speeds: _speedPresets.first,
  labels: mediaLabelPresets.first,
  customWidth: _widthPresets.first,
  customHeight: _heightPresets.first,
  customStyle: _customStylePresets.first,
  metrics: _metricsPresets.first,
);

/// A player over a sample controller of its own, which starts in [value].
Widget _player(
  MediaPlaybackValue value, {
  SampleText name = _lessonName,
  StratumVideoPlayerStyle style = StratumVideoPlayerStyle.faded,
  WidgetSize size = WidgetSize.large,
  StratumMediaRatio ratio = StratumMediaRatio.r4x3,
  bool portrait = false,
  ImageProvider? poster,
  String? thumbHash,
  List<MediaCaptionTrack> captionTracks = const [],
  MediaCaptionTrack? captionTrack,
  double? customWidth,
  double? customHeight,
  bool disabled = false,
}) => SamplePlaybackHost<VideoPlaybackController>(
  value: value,
  create: (value, {required pausesOthers}) => SampleVideoController(
    value!,
    pausesOthers: pausesOthers,
    captionTrack: captionTrack,
  ),
  builder: (context, controller) => StratumVideoPlayer(
    controller: controller,
    semanticLabel: name.of(context),
    style: style,
    size: size,
    ratio: ratio,
    portrait: portrait,
    poster: poster,
    thumbHash: thumbHash,
    captionTracks: captionTracks,
    customWidth: customWidth,
    customHeight: customHeight,
    disabled: disabled,
  ),
);

/// The frame widths of the Figma variants.
double _frameWidth(WidgetSize size) => size == WidgetSize.large ? 480 : 280;

/// [player] at [width], in a row that scrolls in a narrower window.
Widget _atWidth(double width, Widget player) => RowLayout(
  scroll: const Scroll(),
  children: [
    ContainerLayout(
      style: WidgetStyle(width: width),
      child: player,
    ),
  ],
);

/// The set the variants belong to.
const _setNode = '55858:88669';

const _idle = MediaPlaybackValue();

const _loading = MediaPlaybackValue(
  phase: MediaPlaybackPhase.loading,
  isPlaying: true,
);

final _playing = sampleReady.copyWith(isPlaying: true);

const _failedValue = MediaPlaybackValue(
  phase: MediaPlaybackPhase.failed,
  failure: MediaPlaybackFailure(canRetry: true),
);

const _figmaStyles = {
  StratumVideoPlayerStyle.noControl: 'NO_CONTROL',
  StratumVideoPlayerStyle.faded: 'FADED',
  StratumVideoPlayerStyle.float: 'FLOAT',
};

/// The cells of one state of the Figma set, a style and a size each.
///
/// [keepsBar] says the screen reader runs, which keeps the bar of a playing
/// clip on screen as a resting pointer does.
VariantSection _stateSection(
  String state,
  MediaPlaybackValue value, {
  bool keepsBar = false,
}) => VariantSection(
  title: '🚦 state=$state',
  cells: [
    for (final MapEntry(key: style, value: name) in _figmaStyles.entries)
      for (final size in const [WidgetSize.large, WidgetSize.small])
        VariantCell(
          caption:
              '🕶️ style=$name, 📐 size=${size.name.toUpperCase()}, '
              '🚦 state=$state · $_setNode',
          child: Builder(
            builder: (context) {
              final player = _atWidth(
                _frameWidth(size),
                _player(value, style: style, size: size),
              );
              if (!keepsBar) return player;
              return MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(accessibleNavigation: true),
                child: player,
              );
            },
          ),
        ),
  ],
);

/// What the Owner looks at beyond the Figma variants.
VariantSection _edgeSection() => VariantSection(
  title: 'Narrow and small',
  cells: [
    VariantCell(
      caption: 'A narrow faded player, whose controls drop',
      child: _atWidth(220, _player(sampleReady, size: WidgetSize.small)),
    ),
    VariantCell(
      caption: 'A narrow floating player, whose controls drop',
      child: _atWidth(
        200,
        _player(
          sampleReady,
          style: StratumVideoPlayerStyle.float,
          size: WidgetSize.small,
        ),
      ),
    ),
    VariantCell(
      caption: 'A failure in a small box',
      child: _player(
        _failedValue,
        size: WidgetSize.small,
        customWidth: 200,
        customHeight: 120,
      ),
    ),
    VariantCell(
      caption: 'A poster that loads under its hash',
      child: Builder(
        builder: (context) => _atWidth(
          _frameWidth(WidgetSize.small),
          _player(
            _idle,
            size: WidgetSize.small,
            poster: const NeverArrivingPicture(),
            thumbHash: thumbHashPresets.last.build(context),
          ),
        ),
      ),
    ),
  ],
);

/// The page widget Widgetbook's builder must return; the stories show their
/// own players through `setup`, which drops this child.
StratumVideoPlayer _frameChild(
  BuildContext context,
  VideoPlayerKnobsArgs args,
) => StratumVideoPlayer(
  controller: lessonVideo,
  semanticLabel: _lessonName.of(context),
);

Widget _playgroundSetup(
  BuildContext context,
  Widget child,
  VideoPlayerKnobsArgs args,
) => playgroundSetup(
  context,
  SamplePlaybackHost<VideoPlaybackController>(
    value: args.controller.build(context),
    pausesOthers: true,
    create: makeSampleVideo,
    builder: (context, controller) => StratumVideoPlayer(
      controller: controller,
      semanticLabel: args.semanticLabel.valueOf(context),
      poster: args.poster.build(context),
      thumbHash: args.thumbHash.build(context),
      ratio: args.ratio,
      portrait: args.portrait,
      captionTracks: args.captionTracks.build(context) ?? const [],
      speeds: args.speeds.build(context) ?? StratumVideoPlayer.defaultSpeeds,
      labels: args.labels.build(context),
      style: args.style,
      size: args.size,
      customWidth: args.customWidth.build(context),
      customHeight: args.customHeight.build(context),
      disabled: args.disabled,
      themeMode: args.themeMode,
      customStyle: args.customStyle.build(context),
      metrics: args.metrics.build(context),
    ),
  ),
  args,
);

final $Playground = _Story(
  args: _knobs(),
  setup: _playgroundSetup,
  builder: _frameChild,
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => VariantsGrid(
    sections: [
      _stateSection('NORMAL', _idle),
      _stateSection('LOADING', _loading),
      _stateSection('PLAYING', _playing),
      _stateSection('HOVERED', _playing, keepsBar: true),
      _stateSection('PAUSED', sampleReady),
      _stateSection('FAILED', _failedValue),
      _edgeSection(),
    ],
  ),
);

Widget _interactive(BuildContext context) => _player(sampleReady);

Widget _state(MediaPlaybackValue value, {bool disabled = false}) =>
    _player(value, disabled: disabled);

final _states = [
  ...mediaPlaybackStates(_state),
  AccessibilityState(
    name: const SampleText(th: 'รูปปกกำลังโหลด', en: 'Poster loading'),
    cue: const SampleText(
      th: 'ภาพเบลอแทนรูปปก ไม่มีวงหมุน',
      en: 'A blur in place of the poster, with no spinner',
    ),
    build: (context) => _player(
      _idle,
      poster: const NeverArrivingPicture(),
      thumbHash: thumbHashPresets.last.build(context),
    ),
  ),
];

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _interactive,
    motionTrigger: mediaPositionTrigger(_state),
    states: _states,
    gestureAlternatives: mediaGestureAlternatives,
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

/// The four examples of the design.
final List<GalleryExample> _examples = [
  (
    caption: 'A lesson clip with floating controls',
    build: (context) => _atWidth(
      480,
      _player(
        sampleReady,
        style: StratumVideoPlayerStyle.float,
        ratio: StratumMediaRatio.r16x10,
      ),
    ),
  ),
  (
    caption: 'A portrait clip with small buttons',
    build: (context) => _atWidth(
      210,
      _player(
        sampleReady,
        name: _storyName,
        size: WidgetSize.small,
        portrait: true,
      ),
    ),
  ),
  (
    caption: 'A poster with a play badge',
    build: (context) => _atWidth(
      480,
      _player(
        _idle,
        name: _demoName,
        style: StratumVideoPlayerStyle.noControl,
        poster: const AssetImage(sampleSunsetPath),
      ),
    ),
  ),
  (
    caption: 'A clip with captions',
    build: (context) => _atWidth(
      480,
      _player(
        _playing.copyWith(position: const Duration(seconds: 8)),
        name: _interviewName,
        captionTracks: sampleCaptionTracks,
        captionTrack: sampleCaptionTracks.first,
      ),
    ),
  ),
];

final $Example = _Story(
  scenarios: [ExampleGalleryScenario(examples: _examples)],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
