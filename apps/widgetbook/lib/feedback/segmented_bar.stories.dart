import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/progress_bar/stratum_progress_bar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/feedback/segmented_bar/segmented_bar.dart';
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
import 'loading_feedback_knob.dart';
import 'loading_range_knob.dart';
import 'segmented_bar_knobs.dart';

part 'segmented_bar.stories.g.dart';
part 'segmented_bar.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumSegmentedBar(
  segmentCount: 5,
  completedCount: 2,
  label: 'Stage 2 of 5: Review',
  showLabel: true,
  size: WidgetSize.medium,
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55687-47176',
  ),
  usage: _$usage,
  dos: [
    'Say the count in the label, such as "Stage 2 of 5: Review".',
    'Set the outcome when the work ends, with the error or success message '
        'beside it.',
  ],
  donts: [
    'Use it when progress is a smooth percent; that takes the progress bar.',
    'Use it when the task has no known end; that takes the indeterminate '
        'bar.',
  ],
  accessibility: [
    'A screen reader hears the label once when the bar shows, the built-in '
        'loading label when there is none, and once more when the outcome '
        'turns, with the success or error message or the built-in done or '
        'failed label.',
    'It reads the count of completed segments, such as "2 of 6", on '
        'request and never announces a change of count; the '
        'progressCountLabel prop swaps the words.',
    'The error and success looks add a warning or check glyph and the '
        'message, so color never carries the outcome alone.',
    'A segment changes color at once when motion is reduced.',
    'The label, helper text, and message wrap at 200% text scale and the '
        'bar keeps its thickness.',
  ],
);

const meta = Meta(StratumSegmentedBar.new, argsType: SegmentedBarKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Segmented bar',
  path: CatalogFolder.loading,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The count labels this page offers: the built-in one, then one in the
/// caller's own words.
final _countLabels = <Preset<String Function(int completed, int total)>>[
  const Preset.none(),
  Preset(
    'Stages done',
    (context) =>
        (completed, total) => '$completed stages done of $total',
  ),
];

/// A fresh set of knobs: one per constructor param, in constructor order.
SegmentedBarKnobsArgs _knobs() => SegmentedBarKnobsArgs(
  customHeight: presetKnob('customHeight', barCustomHeights),
  customWidth: presetKnob('customWidth', barCustomWidths),
  metrics: presetKnob('metrics', barMetricsPresets),
  segmentCount: segmentCountKnob(),
  completedCount: completedCountKnob(),
  feedbackState: loadingFeedbackKnob(),
  progressCountLabel: presetKnob('progressCountLabel', _countLabels),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
SegmentedBarKnobsArgs _fixedKnobs() => SegmentedBarKnobsArgs.fixed(
  customHeight: barCustomHeights.first,
  customWidth: barCustomWidths.first,
  metrics: barMetricsPresets.first,
  progressCountLabel: _countLabels.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumSegmentedBar _frameChild(
  BuildContext context,
  SegmentedBarKnobsArgs args,
) => const StratumSegmentedBar(completedCount: 2);

/// A bar at 2 of 6 with the sample label and helper text, the story's own.
Widget _labelled(BuildContext context) => StratumSegmentedBar(
  completedCount: 2,
  label: SampleTexts.label.of(context),
  showLabel: true,
  helperText: SampleTexts.message.of(context),
);

const _failedLabel = SampleText(th: 'ผิดพลาด', en: 'Error');
const _doneLabel = SampleText(th: 'สำเร็จ', en: 'Success');
const _failedMessage = SampleText(th: 'ตั้งค่าไม่สำเร็จ', en: 'Setup failed');
const _doneMessage = SampleText(th: 'ตั้งค่าเสร็จแล้ว', en: 'Setup complete');

/// The error and success outcomes, as the Variants grid draws them.
final _outcomeStates = [
  AccessibilityState(
    name: _failedLabel,
    cue: const SampleText(
      th: 'ไอคอนเตือนและข้อความแจ้งความผิดพลาดใต้แถบ',
      en: 'A warning glyph and the failure message under the bar',
    ),
    build: (context) => StratumSegmentedBar(
      completedCount: 2,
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
    build: (context) => StratumSegmentedBar(
      completedCount: 2,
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
    th: 'เพิ่มจำนวนขั้นที่เสร็จ',
    en: 'Complete more stages',
  ),
  build: (context, triggered) => StratumSegmentedBar(
    completedCount: triggered ? 5 : 2,
    label: SampleTexts.label.of(context),
    showLabel: true,
    helperText: SampleTexts.message.of(context),
  ),
);

/// Every thickness step, plain then colored, then the error
/// and success outcomes.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: barVariantSections(
    bar: (size, colored, outcome) => StratumSegmentedBar(
      size: size,
      completedCount: 3,
      colored: colored,
      feedbackState: outcome,
      label: '${size.name} ${SampleTexts.label.of(context)}',
      showLabel: true,
      errorMessage: 'Setup failed',
      successMessage: 'Setup complete',
    ),
  ),
);

/// A cleared text knob reads `''`; the widget takes null for no text.
String? _textOrNull(String? value) => value?.isEmpty ?? true ? null : value;

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumSegmentedBar(
    size: args.size,
    customWidth: args.customWidth.build(context),
    customHeight: args.customHeight.build(context),
    themeMode: args.themeMode,
    metrics: args.metrics.build(context),
    segmentCount: args.segmentCount,
    completedCount: args.completedCount,
    label: _textOrNull(args.label),
    showLabel: args.showLabel,
    helperText: _textOrNull(args.helperText),
    errorMessage: _textOrNull(args.errorMessage),
    successMessage: _textOrNull(args.successMessage),
    showErrorText: args.showErrorText,
    showSuccessText: args.showSuccessText,
    colored: args.colored,
    progressCountLabel: args.progressCountLabel.build(context),
    feedbackState: args.feedbackState,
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

const _setupScenario = 'Smart home: setting up a device';
const _courseScenario = 'Learning: finishing a course';
const _checkoutScenario = 'Shopping: checking out';

const _setupTitle = SampleText(th: 'เพิ่มกล้องวงจรปิด', en: 'Add a camera');
const _setupLabel = SampleText(th: 'ขั้นตอนการตั้งค่า', en: 'Setup steps');
const _setupHelper = SampleText(
  th: 'ต่อไป: เชื่อมต่อ Wi-Fi',
  en: 'Next: connect to Wi-Fi',
);

const _courseTitle = SampleText(
  th: 'ภาษาอังกฤษเพื่อการทำงาน',
  en: 'Business English',
);
const _courseLabel = SampleText(
  th: 'บทเรียนที่เรียนจบ',
  en: 'Lessons completed',
);
const _courseHelper = SampleText(
  th: 'อีก 3 บทจะได้ใบประกาศนียบัตร',
  en: '3 more lessons to the certificate',
);

const _checkoutTitle = SampleText(th: 'ชำระเงิน', en: 'Checkout');
const _checkoutLabel = SampleText(th: 'ขั้นตอนการสั่งซื้อ', en: 'Order steps');
const _checkoutHelper = SampleText(
  th: 'ต่อไป: เลือกวิธีชำระเงิน',
  en: 'Next: choose a payment method',
);

Widget _screen(
  BuildContext context, {
  required SampleText title,
  required SampleText label,
  required SampleText helper,
  required int segmentCount,
  required int completedCount,
}) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.md,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    Text(title.of(context)),
    StratumSegmentedBar(
      segmentCount: segmentCount,
      completedCount: completedCount,
      label: label.of(context),
      showLabel: true,
      helperText: helper.of(context),
    ),
  ],
);

Widget _setupScene(BuildContext context) => _screen(
  context,
  title: _setupTitle,
  label: _setupLabel,
  helper: _setupHelper,
  segmentCount: 4,
  completedCount: 2,
);

Widget _courseScene(BuildContext context) => _screen(
  context,
  title: _courseTitle,
  label: _courseLabel,
  helper: _courseHelper,
  segmentCount: 8,
  completedCount: 5,
);

Widget _checkoutScene(BuildContext context) => _screen(
  context,
  title: _checkoutTitle,
  label: _checkoutLabel,
  helper: _checkoutHelper,
  segmentCount: 3,
  completedCount: 1,
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _setupScenario, scene: _setupScene),
    ExampleScenario(name: _courseScenario, scene: _courseScene),
    ExampleScenario(name: _checkoutScenario, scene: _checkoutScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
