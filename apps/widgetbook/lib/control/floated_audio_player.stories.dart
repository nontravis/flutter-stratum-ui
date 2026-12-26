import 'dart:async';

import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_value.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_player_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_floated_audio_player_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_floated_audio_player_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_floated_audio_player_platform.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/floated_audio_player.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../display/image_knobs.dart';
import '../kit/accessibility_scenarios.dart';
import '../kit/callback_report.dart';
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
import 'floated_audio_player_knobs.dart';
import 'media_player_presets.dart';

part 'floated_audio_player.stories.g.dart';
part 'floated_audio_player.stories.usage.g.dart';

/// Stands for the Developer's controller in the Docs preview, which plays
/// nothing real: the Playground alone plays the sample file.
final podcastAudio = SamplePlaybackController(sampleReady);

@UsageExample.show()
Widget _example(BuildContext context) => StratumFloatedAudioPlayer(
  controller: podcastAudio,
  semanticLabel: 'Podcast player',
  track: 'The story behind Inter',
  artist: 'Changelog',
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55848-88666',
  ),
  usage: _$usage,
  dos: [
    'Use it when a podcast episode or long talk must keep playing as the '
        'person moves between pages.',
    'Place it yourself over your pages; the player pins itself nowhere.',
    'Keep the track title to one line, and name the publication or channel in '
        '`artist`, never a genre.',
    'Make the controller in your `State` and dispose of it there.',
  ],
  donts: [
    'Use it when the audio belongs to one article or post: use the inline '
        'audio player.',
    'Use it where a bar over the screen would cover content a person must '
        'reach on a phone.',
  ],
  accessibility: [
    'The player is one group named `semanticLabel`; the load and a failure '
        'are each announced once, as is a new track title.',
    'A long title stays on one line, and a screen reader reads it whole.',
    'With the focus inside, Space or K plays and pauses, M mutes, Left and '
        'Right seek 5 s, and Up and Down change the volume.',
    'Tab follows the drawn order; Retry takes the place of play.',
    'Both tracks stay left to right under right-to-left text, while the bar '
        'mirrors.',
    'The unplayed part of a track has low contrast, as the design draws it; '
        'the times say the same.',
  ],
);

const meta = Meta(
  StratumFloatedAudioPlayer.new,
  argsType: FloatedAudioPlayerKnobs.new,
);

final componentMeta = ComponentMeta(
  name: 'Floated audio player',
  path: CatalogFolder.mediaPlayer,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

const _podcastName = SampleText(
  th: 'เครื่องเล่นพอดแคสต์',
  en: 'Podcast player',
);
const _talkName = SampleText(th: 'เครื่องเล่นการบรรยาย', en: 'Talk player');
const _plainName = SampleText(th: 'เครื่องเล่น', en: 'Player');
const _title = SampleText(
  th: 'เรื่องราวเบื้องหลัง Inter',
  en: 'The story behind Inter',
);
const _longTitle = SampleText(
  th: 'เรื่องราวเบื้องหลัง Inter และทุกการตัดสินใจของผู้ออกแบบตลอดทาง',
  en: 'The story behind Inter, and every choice its designers made on the way',
);
const _channel = SampleText(th: 'บันทึกการเปลี่ยนแปลง', en: 'Changelog');

final _names = <RequiredPreset<String>>[
  RequiredPreset(_podcastName.en, _podcastName.of),
  RequiredPreset(_talkName.en, _talkName.of),
];

final _trackPresets = <Preset<String>>[
  Preset('Sample title', _title.of),
  Preset('Long title', _longTitle.of),
  const Preset.none(),
];

final _artistPresets = <Preset<String>>[
  Preset('Sample channel', _channel.of),
  const Preset.none(),
];

const _coverPicture = AssetImage(sampleOceanPath);

/// A cover that never arrives, so its ThumbHash blur stays on screen. Its key
/// never comes, so no load of it stands in the image cache for the rest of the
/// process.
class _NeverArrivingPicture extends ImageProvider<Object> {
  const _NeverArrivingPicture();

  @override
  Future<Object> obtainKey(ImageConfiguration configuration) =>
      Completer<Object>().future;
}

final _coverPresets = <Preset<ImageProvider>>[
  const Preset.none(),
  Preset('Ocean picture', (context) => _coverPicture),
];

final _widthPresets = customSizePresets(const [320.0, 480.0, 900.0]);

final _customStylePresets = <Preset<StratumFloatedAudioPlayerCustomStyle>>[
  const Preset.none(),
  Preset(
    'Brand colors',
    (context) => StratumFloatedAudioPlayerCustomStyle(
      background: context.theme.color.background.muted.brand,
      border: context.theme.color.border.color.brand,
      borderRadius: BorderRadius.circular(context.theme.radius.lg),
    ),
  ),
];

final _metricsPresets = <Preset<StratumFloatedAudioPlayerMetrics>>[
  const Preset.none(),
  Preset(
    'Small play button',
    (context) => StratumFloatedAudioPlayerMetrics.of(
      StratumFloatedAudioPlayerPlatform.mobile,
    ).copyWith(playButtonSize: WidgetSize.medium),
  ),
];

/// A fresh set of knobs, one per constructor param, then the helper knobs.
FloatedAudioPlayerKnobsArgs _knobs() => FloatedAudioPlayerKnobsArgs(
  controller: presetKnob('controller', playbackStatePresets),
  semanticLabel: requiredPresetKnob('semanticLabel', _names),
  track: presetKnob('track', _trackPresets),
  artist: presetKnob('artist', _artistPresets),
  cover: presetKnob('cover', _coverPresets),
  thumbHash: presetKnob('thumbHash', thumbHashPresets),
  platform: NullableEnumArg<StratumFloatedAudioPlayerPlatform>(
    null,
    name: 'platform',
    values: StratumFloatedAudioPlayerPlatform.values,
  ),
  labels: presetKnob('labels', mediaLabelPresets),
  customWidth: presetKnob('customWidth', _widthPresets),
  customStyle: presetKnob('customStyle', _customStylePresets),
  metrics: presetKnob('metrics', _metricsPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
FloatedAudioPlayerKnobsArgs _fixedKnobs() => FloatedAudioPlayerKnobsArgs.fixed(
  controller: playbackStatePresets.first,
  semanticLabel: _names.first,
  track: _trackPresets.first,
  artist: _artistPresets.first,
  cover: _coverPresets.first,
  thumbHash: thumbHashPresets.first,
  labels: mediaLabelPresets.first,
  customWidth: _widthPresets.first,
  customStyle: _customStylePresets.first,
  metrics: _metricsPresets.first,
);

/// A player over a controller of its own, which starts in [value], with a
/// report line under it for its callbacks.
Widget _player(
  MediaPlaybackValue value, {
  SampleText name = _podcastName,
  String? track,
  bool hasArtist = true,
  ImageProvider? cover = _coverPicture,
  String? thumbHash,
  bool showVolume = true,
  StratumFloatedAudioPlayerPlatform? platform,
  bool disabled = false,
  bool hasSkips = true,
  bool closable = false,
}) => SamplePlaybackHost(
  value: value,
  builder: (context, controller) => CallbackReport(
    child: Builder(
      builder: (context) => StratumFloatedAudioPlayer(
        controller: controller,
        semanticLabel: name.of(context),
        track: track ?? _title.of(context),
        artist: hasArtist ? _channel.of(context) : null,
        cover: cover,
        thumbHash: thumbHash,
        showVolume: showVolume,
        platform: platform,
        disabled: disabled,
        onBack: hasSkips ? reportCallback(context, 'onBack') : null,
        onNext: hasSkips ? reportCallback(context, 'onNext') : null,
        onClose: closable ? reportCallback(context, 'onClose') : null,
      ),
    ),
  ),
);

/// The frame widths of the two Figma variants.
const _desktopWidth = 1366.0;
const _mobileWidth = 320.0;

/// [player] at the desktop frame width, in a row that scrolls: shrunk to a
/// narrower window it would turn into the mobile layout.
Widget _atDesktopWidth(Widget player) => RowLayout(
  scroll: const Scroll(),
  children: [
    ContainerLayout(
      style: const WidgetStyle(width: _desktopWidth),
      child: player,
    ),
  ],
);

Widget _atMobileWidth(Widget player) => ContainerLayout(
  style: const WidgetStyle(width: _mobileWidth),
  child: player,
);

/// The page widget Widgetbook's builder must return; the stories show their
/// own players through `setup`, which drops this child.
StratumFloatedAudioPlayer _frameChild(
  BuildContext context,
  FloatedAudioPlayerKnobsArgs args,
) => StratumFloatedAudioPlayer(
  controller: podcastAudio,
  semanticLabel: _podcastName.of(context),
);

Widget _playgroundSetup(
  BuildContext context,
  Widget child,
  FloatedAudioPlayerKnobsArgs args,
) => playgroundSetup(
  context,
  SamplePlaybackHost(
    value: args.controller.build(context),
    builder: (context, controller) => StratumFloatedAudioPlayer(
      controller: controller,
      semanticLabel: args.semanticLabel.valueOf(context),
      track: args.track.build(context),
      artist: args.artist.build(context),
      cover: args.cover.build(context),
      thumbHash: args.thumbHash.build(context),
      showVolume: args.showVolume,
      platform: args.platform,
      labels: args.labels.build(context),
      customWidth: args.customWidth.build(context),
      disabled: args.disabled,
      themeMode: args.themeMode,
      onBack: args.hasBack ? reportCallback(context, 'onBack') : null,
      onNext: args.hasNext ? reportCallback(context, 'onNext') : null,
      onClose: args.closable ? reportCallback(context, 'onClose') : null,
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
      VariantSection(
        title: 'DESKTOP',
        cells: [
          VariantCell(
            caption: '🖥️ platform=DESKTOP · 55848:88647',
            child: _atDesktopWidth(
              _player(
                sampleReady,
                platform: StratumFloatedAudioPlayerPlatform.desktop,
              ),
            ),
          ),
        ],
      ),
      VariantSection(
        title: 'MOBILE',
        cells: [
          VariantCell(
            caption: '🖥️ platform=MOBILE · 55848:88646',
            child: _atMobileWidth(
              _player(
                sampleReady,
                platform: StratumFloatedAudioPlayerPlatform.mobile,
              ),
            ),
          ),
        ],
      ),
    ],
  ),
);

Widget _interactive(BuildContext context) =>
    _player(sampleReady, closable: true);

Widget _state(MediaPlaybackValue value, {bool disabled = false}) =>
    _player(value, disabled: disabled);

final _states = [
  ...mediaPlaybackStates(_state),
  AccessibilityState(
    name: const SampleText(th: 'รูปปกกำลังโหลด', en: 'Cover loading'),
    cue: const SampleText(
      th: 'ภาพเบลอแทนรูปปก ไม่มีวงหมุน',
      en: 'A blur in place of the cover, with no spinner',
    ),
    build: (context) => _atDesktopWidth(
      _player(
        sampleReady,
        cover: const _NeverArrivingPicture(),
        thumbHash: thumbHashPresets.last.build(context),
        platform: StratumFloatedAudioPlayerPlatform.desktop,
      ),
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

/// The three examples of the design.
final List<GalleryExample> _examples = [
  (
    caption: 'A podcast episode on a desktop',
    build: (context) => _atDesktopWidth(
      _player(
        sampleReady,
        track: 'HUMBLE.',
        platform: StratumFloatedAudioPlayerPlatform.desktop,
      ),
    ),
  ),
  (
    caption: 'One talk with a way to dismiss',
    build: (context) => _atMobileWidth(
      _player(
        sampleReady,
        name: _talkName,
        track: const SampleText(
          th: 'โทเคนการออกแบบ',
          en: 'Design tokens',
        ).of(context),
        hasArtist: false,
        hasSkips: false,
        closable: true,
      ),
    ),
  ),
  (
    caption: 'A forced small layout',
    build: (context) => _atMobileWidth(
      _player(
        sampleReady,
        name: _plainName,
        hasArtist: false,
        platform: StratumFloatedAudioPlayerPlatform.mobile,
        showVolume: false,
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
