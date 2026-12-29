import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/progress_bar/stratum_progress_bar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/feedback/indeterminate_progress_bar/indeterminate_progress_bar.dart';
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
import 'indeterminate_progress_bar_knobs.dart';
import 'loading_feedback_knob.dart';
import 'loading_range_knob.dart';

part 'indeterminate_progress_bar.stories.g.dart';
part 'indeterminate_progress_bar.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumIndeterminateProgressBar(
  label: 'Scanning files',
  showLabel: true,
  size: WidgetSize.medium,
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55688-46664',
  ),
  usage: _$usage,
  dos: [
    'Name the work in the label, such as "Scanning files", and set the '
        'outcome when it ends, with the error or success message beside it.',
  ],
  donts: [
    'Use it when a percent is known; that takes the progress bar.',
    'Use it for whole countable steps; that takes the segmented bar.',
    'Use it for a wait in one spot, such as beside a field; that takes the '
        'spinner.',
  ],
  accessibility: [
    'A screen reader reads a busy loading indicator with the label and no '
        'value, hears the label once when the bar shows, and hears once more '
        'when the outcome turns, with the success or error message or the '
        'built-in done or failed label.',
    'The error and success looks add a warning or check glyph and the '
        'message, so color never carries the outcome alone.',
    'The moving fill becomes a still band across the track when motion is '
        'reduced.',
    'The label, helper text, and message wrap at 200% text scale and the '
        'bar keeps its thickness.',
  ],
);

const meta = Meta(
  StratumIndeterminateProgressBar.new,
  argsType: IndeterminateProgressBarKnobs.new,
);

final componentMeta = ComponentMeta(
  name: 'Indeterminate progress bar',
  path: CatalogFolder.loading,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A fresh set of knobs: one per constructor param, in constructor order.
IndeterminateProgressBarKnobsArgs _knobs() => IndeterminateProgressBarKnobsArgs(
  customHeight: presetKnob('customHeight', barCustomHeights),
  customWidth: presetKnob('customWidth', barCustomWidths),
  metrics: presetKnob('metrics', barMetricsPresets),
  cycle: barCycleKnob(defaultIndeterminateCycleMilliseconds),
  feedbackState: loadingFeedbackKnob(),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
IndeterminateProgressBarKnobsArgs _fixedKnobs() =>
    IndeterminateProgressBarKnobsArgs.fixed(
      customHeight: barCustomHeights.first,
      customWidth: barCustomWidths.first,
      metrics: barMetricsPresets.first,
    );

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumIndeterminateProgressBar _frameChild(
  BuildContext context,
  IndeterminateProgressBarKnobsArgs args,
) => const StratumIndeterminateProgressBar();

/// A bar with the sample label and helper text, the story's own.
Widget _labelled(BuildContext context) => StratumIndeterminateProgressBar(
  label: SampleTexts.label.of(context),
  showLabel: true,
  helperText: SampleTexts.message.of(context),
);

const _failedLabel = SampleText(th: 'ผิดพลาด', en: 'Error');
const _doneLabel = SampleText(th: 'สำเร็จ', en: 'Success');
const _failedMessage = SampleText(th: 'สแกนไม่สำเร็จ', en: 'Scan failed');
const _doneMessage = SampleText(th: 'สแกนเสร็จแล้ว', en: 'Scan complete');

/// The error and success outcomes, as the Variants grid draws them.
final _outcomeStates = [
  AccessibilityState(
    name: _failedLabel,
    cue: const SampleText(
      th: 'ไอคอนเตือนและข้อความแจ้งความผิดพลาดใต้แถบ',
      en: 'A warning glyph and the failure message under the bar',
    ),
    build: (context) => StratumIndeterminateProgressBar(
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
    build: (context) => StratumIndeterminateProgressBar(
      label: SampleTexts.label.of(context),
      showLabel: true,
      feedbackState: FeedbackState.positive,
      successMessage: _doneMessage.of(context),
    ),
  ),
];

/// Every thickness step, plain then colored, then the error
/// and success outcomes.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: barVariantSections(
    bar: (size, colored, outcome) => StratumIndeterminateProgressBar(
      size: size,
      colored: colored,
      feedbackState: outcome,
      label: '${size.name} ${SampleTexts.label.of(context)}',
      showLabel: true,
      errorMessage: 'Scan failed',
      successMessage: 'Scan complete',
    ),
  ),
);

/// A cleared text knob reads `''`; the widget takes null for no text.
String? _textOrNull(String? value) => value?.isEmpty ?? true ? null : value;

final $Playground = _Story(
  args: _knobs(),
  builder: (context, args) => StratumIndeterminateProgressBar(
    size: args.size,
    customWidth: args.customWidth.build(context),
    customHeight: args.customHeight.build(context),
    themeMode: args.themeMode,
    metrics: args.metrics.build(context),
    cycle: Duration(milliseconds: args.cycle),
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
    child: loopingStorySetup(context, child, args, animated: true),
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(build: _labelled, states: _outcomeStates),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _scanScenario = 'Security app: scanning the phone';
const _searchScenario = 'Travel: searching for flights';
const _syncScenario = 'Health: syncing a smartwatch';

const _scanTitle = SampleText(
  th: 'ความปลอดภัยของเครื่อง',
  en: 'Device security',
);
const _scanLabel = SampleText(th: 'กำลังสแกนแอป', en: 'Scanning apps');
const _scanHelper = SampleText(
  th: 'อาจใช้เวลาสักครู่',
  en: 'This can take a moment',
);

const _searchTitle = SampleText(
  th: 'กรุงเทพฯ ไป เชียงใหม่',
  en: 'Bangkok to Chiang Mai',
);
const _searchLabel = SampleText(
  th: 'กำลังค้นหาเที่ยวบิน',
  en: 'Searching flights',
);
const _searchHelper = SampleText(
  th: 'กำลังเปรียบเทียบราคาจาก 12 สายการบิน',
  en: 'Comparing prices from 12 airlines',
);

const _syncTitle = SampleText(th: 'นาฬิกาของฉัน', en: 'My watch');
const _syncLabel = SampleText(th: 'กำลังซิงก์ข้อมูล', en: 'Syncing data');
const _syncHelper = SampleText(
  th: 'ก้าวเดินและการนอนหลับของสัปดาห์นี้',
  en: 'Steps and sleep from this week',
);

Widget _screen(
  BuildContext context, {
  required SampleText title,
  required SampleText label,
  required SampleText helper,
}) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.md,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    Text(title.of(context)),
    StratumIndeterminateProgressBar(
      label: label.of(context),
      showLabel: true,
      helperText: helper.of(context),
    ),
  ],
);

Widget _scanScene(BuildContext context) =>
    _screen(context, title: _scanTitle, label: _scanLabel, helper: _scanHelper);

Widget _searchScene(BuildContext context) => _screen(
  context,
  title: _searchTitle,
  label: _searchLabel,
  helper: _searchHelper,
);

Widget _syncScene(BuildContext context) =>
    _screen(context, title: _syncTitle, label: _syncLabel, helper: _syncHelper);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _scanScenario, scene: _scanScene),
    ExampleScenario(name: _searchScenario, scene: _searchScene),
    ExampleScenario(name: _syncScenario, scene: _syncScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
