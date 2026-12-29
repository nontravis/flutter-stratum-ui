import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/progress_bar/stratum_progress_bar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/feedback/buffering_bar/buffering_bar.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/bar_variants.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'buffering_bar_knobs.dart';
import 'loading_feedback_knob.dart';
import 'loading_range_knob.dart';

part 'buffering_bar.stories.g.dart';
part 'buffering_bar.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumBufferingBar(
  value: 0.3,
  label: 'Loading the video',
  showLabel: true,
  size: WidgetSize.medium,
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55687-47756',
  ),
  usage: _$usage,
  dos: [
    'Announce a stall that pauses playback, such as "Buffering", from the '
        'player, not each change of the buffered amount.',
    'Set the outcome when loading ends, with the error or success message '
        'beside it.',
  ],
  donts: [
    'Use it for the progress of an upload or download; that takes the '
        'progress bar.',
    'Use it when no buffered amount is known and nothing plays; that takes '
        'the indeterminate bar.',
  ],
  accessibility: [
    'A screen reader hears the label once when the bar shows, the built-in '
        'loading label when there is none, and once more when the outcome '
        'turns, with the success or error message or the built-in done or '
        'failed label.',
    'It reads the rounded percent on request and never announces a change '
        'of the buffered amount.',
    'The error and success looks add a warning or check glyph and the '
        'message, so color never carries the outcome alone.',
    'The stripes stop, still drawn, and the fill jumps to a new value when '
        'motion is reduced.',
    'The label, helper text, and message wrap at 200% text scale and the '
        'bar keeps its thickness.',
  ],
);

const meta = Meta(StratumBufferingBar.new, argsType: BufferingBarKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Buffering bar',
  path: CatalogFolder.loading,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A fresh set of knobs: one per constructor param, in constructor order.
BufferingBarKnobsArgs _knobs() => BufferingBarKnobsArgs(
  customHeight: presetKnob('customHeight', barCustomHeights),
  customWidth: presetKnob('customWidth', barCustomWidths),
  metrics: presetKnob('metrics', barMetricsPresets),
  cycle: barCycleKnob(defaultBufferingCycleMilliseconds),
  value: loadingValueKnob(),
  feedbackState: loadingFeedbackKnob(),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
BufferingBarKnobsArgs _fixedKnobs() => BufferingBarKnobsArgs.fixed(
  customHeight: barCustomHeights.first,
  customWidth: barCustomWidths.first,
  metrics: barMetricsPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumBufferingBar _frameChild(
  BuildContext context,
  BufferingBarKnobsArgs args,
) => const StratumBufferingBar(value: 0.4);

/// A bar at 0.4 with the sample label and helper text, the story's own.
Widget _labelled(BuildContext context) => StratumBufferingBar(
  value: 0.4,
  label: SampleTexts.label.of(context),
  showLabel: true,
  helperText: SampleTexts.message.of(context),
);

const _failedLabel = SampleText(th: 'ผิดพลาด', en: 'Error');
const _doneLabel = SampleText(th: 'สำเร็จ', en: 'Success');
const _failedMessage = SampleText(th: 'โหลดไม่สำเร็จ', en: 'Loading failed');
const _doneMessage = SampleText(th: 'โหลดเสร็จแล้ว', en: 'Loaded');

/// The error and success outcomes, as the Variants grid draws them.
final _outcomeStates = [
  AccessibilityState(
    name: _failedLabel,
    cue: const SampleText(
      th: 'ไอคอนเตือนและข้อความแจ้งความผิดพลาดใต้แถบ',
      en: 'A warning glyph and the failure message under the bar',
    ),
    build: (context) => StratumBufferingBar(
      value: 0.4,
      label: SampleTexts.label.of(context),
      showLabel: true,
      feedbackState: FeedbackState.negative,
      errorMessage: _failedMessage.of(context),
    ),
  ),
  AccessibilityState(
    name: _doneLabel,
    cue: const SampleText(
      th: 'ไอคอนเครื่องหมายถูกและข้อความแจ้งความสำเร็จใต้แถบ',
      en: 'A check glyph and the success message under the bar',
    ),
    build: (context) => StratumBufferingBar(
      value: 0.4,
      label: SampleTexts.label.of(context),
      showLabel: true,
      feedbackState: FeedbackState.positive,
      successMessage: _doneMessage.of(context),
    ),
  ),
];

/// The Reduced motion trigger: the bar's value changes on each press of the
/// scenario's button.
final _valueTrigger = MotionTrigger(
  label: const SampleText(
    th: 'เปลี่ยนปริมาณที่บัฟเฟอร์',
    en: 'Change the buffered amount',
  ),
  build: (context, triggered) => StratumBufferingBar(
    value: triggered ? 0.9 : 0.4,
    label: SampleTexts.label.of(context),
    showLabel: true,
    helperText: SampleTexts.message.of(context),
  ),
);

/// Every thickness step, plain then colored, then the error
/// and success outcomes.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: barVariantSections(
    bar: (size, colored, outcome) => StratumBufferingBar(
      size: size,
      value: 0.25,
      colored: colored,
      feedbackState: outcome,
      label: '${size.name} ${SampleTexts.label.of(context)}',
      showLabel: true,
      errorMessage: 'Loading failed',
      successMessage: 'Loaded',
    ),
  ),
);

/// A cleared text knob reads `''`; the widget takes null for no text.
String? _textOrNull(String? value) => value?.isEmpty ?? true ? null : value;

final $Playground = _Story(
  args: _knobs(),
  builder: (context, args) => StratumBufferingBar(
    size: args.size,
    customWidth: args.customWidth.build(context),
    customHeight: args.customHeight.build(context),
    themeMode: args.themeMode,
    metrics: args.metrics.build(context),
    cycle: Duration(milliseconds: args.cycle),
    value: args.value,
    label: _textOrNull(args.label),
    showLabel: args.showLabel,
    helperText: _textOrNull(args.helperText),
    errorMessage: _textOrNull(args.errorMessage),
    successMessage: _textOrNull(args.successMessage),
    showErrorText: args.showErrorText,
    showSuccessText: args.showSuccessText,
    colored: args.colored,
    feedbackState: args.feedbackState,
  ),
  setup: (context, child, args) => PlaygroundFrame(
    child: loopingStorySetup(context, child, args, animated: args.animated),
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _labelled,
    motionTrigger: _valueTrigger,
    states: _outcomeStates,
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _videoScenario = 'Video: buffering a movie';
const _musicScenario = 'Music: buffering a stream';
const _podcastScenario = 'Podcast: buffering an episode';

const _videoTitle = SampleText(th: 'ภาพยนตร์ตอนที่ 1', en: 'Movie, part 1');
const _videoLabel = SampleText(th: 'กำลังโหลดวิดีโอ', en: 'Buffering video');
const _videoHelper = SampleText(
  th: 'โหลดล่วงหน้าอีก 30 วินาที',
  en: '30 seconds buffered ahead',
);

const _musicTitle = SampleText(th: 'เพลงวันฝนพรำ', en: 'Rainy Day Song');
const _musicLabel = SampleText(th: 'กำลังโหลดเพลง', en: 'Buffering song');
const _musicHelper = SampleText(
  th: 'สัญญาณอ่อน กำลังโหลดต่อ',
  en: 'Weak signal, still loading',
);

const _podcastTitle = SampleText(th: 'พอดแคสต์เช้านี้', en: 'Morning podcast');
const _podcastLabel = SampleText(th: 'กำลังโหลดตอน', en: 'Buffering episode');
const _podcastHelper = SampleText(
  th: 'เล่นต่อได้ใน 5 วินาที',
  en: 'Plays again in 5 seconds',
);

Widget _screen(
  BuildContext context, {
  required SampleText title,
  required SampleText label,
  required SampleText helper,
  required double value,
}) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.md,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    Text(title.of(context)),
    StratumBufferingBar(
      value: value,
      colored: true,
      label: label.of(context),
      showLabel: true,
      helperText: helper.of(context),
    ),
  ],
);

Widget _videoScene(BuildContext context) => _screen(
  context,
  title: _videoTitle,
  label: _videoLabel,
  helper: _videoHelper,
  value: 0.6,
);

Widget _musicScene(BuildContext context) => _screen(
  context,
  title: _musicTitle,
  label: _musicLabel,
  helper: _musicHelper,
  value: 0.3,
);

Widget _podcastScene(BuildContext context) => _screen(
  context,
  title: _podcastTitle,
  label: _podcastLabel,
  helper: _podcastHelper,
  value: 0.45,
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _videoScenario, scene: _videoScene),
    ExampleScenario(name: _musicScenario, scene: _musicScene),
    ExampleScenario(name: _podcastScenario, scene: _podcastScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
