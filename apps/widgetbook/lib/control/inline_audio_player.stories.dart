import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_failure.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_value.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_player_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_inline_audio_player_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_inline_audio_player_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/inline_audio_player.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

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
import 'inline_audio_player_knobs.dart';
import 'media_player_presets.dart';

part 'inline_audio_player.stories.g.dart';
part 'inline_audio_player.stories.usage.g.dart';

/// Stands for the Developer's controller in the Docs preview, which plays
/// nothing real: the Playground alone plays the sample file.
final articleAudio = SamplePlaybackController(sampleReady);

@UsageExample.show()
Widget _example(BuildContext context) => StratumInlineAudioPlayer(
  controller: articleAudio,
  semanticLabel: 'Article audio',
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55848-89041',
  ),
  usage: _$usage,
  dos: [
    'Use it when an article or post has a short or mid-length audio version '
        'that sits beside its text.',
    'Make the controller in your `State` and dispose of it there; the player '
        'does neither, and never starts playback by itself.',
    'Word `semanticLabel` after what the player plays, such as "Article '
        'audio", so that the players of one page are told apart.',
  ],
  donts: [
    'Use it when playback must go on as the person moves to another page.',
    'Use it for a clip with a picture.',
  ],
  accessibility: [
    'The player is one group named `semanticLabel`; the load and a failure '
        'are each announced once.',
    'The play button reads what the next press does: Play, Pause, or Replay, '
        'and the volume button Mute or Unmute.',
    'With the focus inside, Space or K plays and pauses, M mutes, Left and '
        'Right seek 5 s, and Up and Down change the volume.',
    'The track is one slider named "Playback position"; it stays left to '
        'right under right-to-left text, while the row mirrors.',
    'A drag of the track or the volume has a tap on the track and the keys.',
    'A failure shows a message, with a Retry button where a retry can help.',
  ],
);

const meta = Meta(
  StratumInlineAudioPlayer.new,
  argsType: InlineAudioPlayerKnobs.new,
);

final componentMeta = ComponentMeta(
  name: 'Inline audio player',
  path: CatalogFolder.mediaPlayer,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

const _articleName = SampleText(th: 'เสียงบทความ', en: 'Article audio');
const _voiceName = SampleText(th: 'ข้อความเสียง', en: 'Voice note');
const _firstName = SampleText(th: 'บันทึกเสียงแรก', en: 'First recording');
const _secondName = SampleText(th: 'บันทึกเสียงที่สอง', en: 'Second recording');

final _names = <RequiredPreset<String>>[
  RequiredPreset(_articleName.en, _articleName.of),
  RequiredPreset(_voiceName.en, _voiceName.of),
];

final _labelPresets = <Preset<MediaPlayerLabels>>[
  const Preset.none(),
  Preset(
    'Custom words',
    (context) => MediaPlayerLabels(
      play: const SampleText(
        th: 'ฟังบทความ',
        en: 'Listen to the article',
      ).of(context),
    ),
  ),
];

final _widthPresets = customSizePresets(const [200.0, 280.0, 480.0]);
final _heightPresets = customSizePresets(const [80.0, 120.0]);

final _customStylePresets = <Preset<StratumInlineAudioPlayerCustomStyle>>[
  const Preset.none(),
  Preset(
    'Brand colors',
    (context) => StratumInlineAudioPlayerCustomStyle(
      background: context.theme.color.background.muted.brand,
      border: context.theme.color.border.color.brand,
      borderRadius: BorderRadius.circular(context.theme.radius.lg),
    ),
  ),
];

final _metricsPresets = <Preset<StratumInlineAudioPlayerMetrics>>[
  const Preset.none(),
  Preset(
    'Tall box',
    (context) =>
        StratumInlineAudioPlayerMetrics.of(WidgetSize.medium)
            .copyWith(height: 72),
  ),
];

/// A fresh set of knobs, one per constructor param.
InlineAudioPlayerKnobsArgs _knobs() => InlineAudioPlayerKnobsArgs(
  controller: presetKnob('controller', playbackStatePresets),
  semanticLabel: requiredPresetKnob('semanticLabel', _names),
  labels: presetKnob('labels', _labelPresets),
  size: NullableEnumArg<WidgetSize>(
    null,
    name: 'size',
    values: StratumInlineAudioPlayerMetrics.steps,
  ),
  customWidth: presetKnob('customWidth', _widthPresets),
  customHeight: presetKnob('customHeight', _heightPresets),
  customStyle: presetKnob('customStyle', _customStylePresets),
  metrics: presetKnob('metrics', _metricsPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
InlineAudioPlayerKnobsArgs _fixedKnobs() => InlineAudioPlayerKnobsArgs.fixed(
  controller: playbackStatePresets.first,
  semanticLabel: _names.first,
  labels: _labelPresets.first,
  customWidth: _widthPresets.first,
  customHeight: _heightPresets.first,
  customStyle: _customStylePresets.first,
  metrics: _metricsPresets.first,
);

/// A player over a controller of its own, which starts in [value].
Widget _player(
  MediaPlaybackValue value,
  SampleText name, {
  StratumFieldStyle style = StratumFieldStyle.outline,
  WidgetSize? size,
  bool disabled = false,
}) => SamplePlaybackHost(
  value: value,
  builder: (context, controller) => StratumInlineAudioPlayer(
    controller: controller,
    semanticLabel: name.of(context),
    style: style,
    size: size,
    disabled: disabled,
  ),
);

/// The page widget Widgetbook's builder must return; the stories show their
/// own players through `setup`, which drops this child.
StratumInlineAudioPlayer _frameChild(
  BuildContext context,
  InlineAudioPlayerKnobsArgs args,
) => StratumInlineAudioPlayer(
  controller: articleAudio,
  semanticLabel: _articleName.of(context),
);

Widget _playgroundSetup(
  BuildContext context,
  Widget child,
  InlineAudioPlayerKnobsArgs args,
) => playgroundSetup(
  context,
  SamplePlaybackHost(
    value: args.controller.build(context),
    builder: (context, controller) => StratumInlineAudioPlayer(
      controller: controller,
      semanticLabel: args.semanticLabel.valueOf(context),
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

/// The frame width of each variant of the set.
const _frameWidth = 280.0;

/// The variants of the Figma set, with their node ids.
const _variants = <(StratumFieldStyle, WidgetSize, String)>[
  (StratumFieldStyle.outline, WidgetSize.large, '55848:89034'),
  (StratumFieldStyle.outline, WidgetSize.medium, '55848:89042'),
  (StratumFieldStyle.outline, WidgetSize.small, '55848:89071'),
  (StratumFieldStyle.shaded, WidgetSize.large, '55853:89591'),
  (StratumFieldStyle.shaded, WidgetSize.medium, '55853:89598'),
  (StratumFieldStyle.shaded, WidgetSize.small, '55853:89605'),
];

VariantSection _section(StratumFieldStyle style) => VariantSection(
  title: style.name.toUpperCase(),
  cells: [
    for (final (variantStyle, size, id) in _variants)
      if (variantStyle == style)
        VariantCell(
          caption:
              '🕶️ style=${style.name.toUpperCase()}, '
              '📐 size=${size.name.toUpperCase()} · $id',
          child: ContainerLayout(
            style: const WidgetStyle(width: _frameWidth),
            child: _player(sampleReady, _articleName, style: style, size: size),
          ),
        ),
  ],
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => VariantsGrid(
    sections: [for (final s in StratumFieldStyle.values) _section(s)],
  ),
);

Widget _interactive(BuildContext context) => _player(sampleReady, _articleName);

/// The looks the High contrast scenario names, with the cue that carries each
/// beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'กำลังโหลด', en: 'Loading'),
    cue: const SampleText(
      th: 'วงหมุนแทนไอคอนเล่น',
      en: 'A spinner in place of the play icon',
    ),
    build: (context) => _player(
      const MediaPlaybackValue(
        phase: MediaPlaybackPhase.loading,
        isPlaying: true,
      ),
      _articleName,
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'เล่นไม่ได้', en: 'Failed'),
    cue: const SampleText(
      th: 'ข้อความ และปุ่มลองอีกครั้ง',
      en: 'A message and a Retry button',
    ),
    build: (context) => _player(
      const MediaPlaybackValue(
        phase: MediaPlaybackPhase.failed,
        failure: MediaPlaybackFailure(canRetry: true),
      ),
      _articleName,
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'เล่นจบ', en: 'Ended'),
    cue: const SampleText(th: 'ไอคอนเล่นซ้ำ', en: 'A replay icon'),
    build: (context) => _player(
      sampleReady.copyWith(isEnded: true, position: sampleLength),
      _articleName,
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ปิดใช้งาน', en: 'Disabled'),
    cue: const SampleText(
      th: 'ความโปร่งใสครึ่งหนึ่ง และไม่มีจุดหยุดของ Tab',
      en: 'Half opacity and no Tab stop',
    ),
    build: (context) => _player(sampleReady, _articleName, disabled: true),
  ),
];

final _positionTrigger = MotionTrigger(
  label: const SampleText(th: 'ข้ามไปที่ 40 วินาที', en: 'Jump to 40 seconds'),
  build: (context, triggered) => _player(
    sampleReady.copyWith(
      position: triggered ? const Duration(seconds: 40) : samplePosition,
    ),
    _articleName,
  ),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _interactive,
    motionTrigger: _positionTrigger,
    states: _contrastStates,
    gestureAlternatives: const [
      GestureAlternative(
        gesture: SampleText(th: 'ลากแถบเวลา', en: 'Drag the track'),
        alternative: SampleText(
          th: 'แตะราง หรือกดปุ่มลูกศร',
          en: 'Tap the track, or press an arrow key',
        ),
      ),
      GestureAlternative(
        gesture: SampleText(th: 'ลากแถบเสียง', en: 'Drag the volume'),
        alternative: SampleText(
          th: 'แตะราง หรือกดปุ่มขึ้นและลง',
          en: 'Tap the track, or press Up or Down',
        ),
      ),
    ],
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

/// The gap between the two recordings.
const _recordingGap = 16.0;

Widget _recording(SampleText name) => SamplePlaybackHost(
  value: sampleReady,
  pausesOthers: true,
  builder: (context, controller) => StratumInlineAudioPlayer(
    controller: controller,
    semanticLabel: name.of(context),
    size: WidgetSize.medium,
  ),
);

/// The two Figma examples, then two players that take turns.
final List<GalleryExample> _examples = [
  (
    caption: 'An article read aloud',
    build: (context) => ContainerLayout(
      style: const WidgetStyle(width: _frameWidth),
      child: _player(sampleReady, _articleName, size: WidgetSize.large),
    ),
  ),
  (
    caption: 'A voice note in a dense list',
    build: (context) => ContainerLayout(
      style: const WidgetStyle(width: _frameWidth),
      child: _player(
        sampleReady,
        _voiceName,
        style: StratumFieldStyle.shaded,
        size: WidgetSize.small,
      ),
    ),
  ),
  (
    caption: 'Two recordings',
    build: (context) => ContainerLayout(
      style: const WidgetStyle(width: _frameWidth),
      child: ColumnLayout(
        mainAxisSize: MainAxisSize.min,
        gap: _recordingGap,
        children: [_recording(_firstName), _recording(_secondName)],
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
