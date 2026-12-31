import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/progress_bar/stratum_progress_bar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/feedback/progress_bar/progress_bar.dart';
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
import 'progress_bar_knobs.dart';

part 'progress_bar.stories.g.dart';
part 'progress_bar.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) =>
    StratumProgressBar(value: 0.3, label: 'Uploading', size: WidgetSize.medium);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55686-46732',
  ),
  usage: _$usage,
  dos: [
    'Name the work in the label and show the amount done or left, such as '
        '"Uploading 3 of 8 files".',
    'Set the outcome when the work ends, with the error or success message '
        'beside it.',
  ],
  donts: [
    'Use it when no percent is known; that takes the indeterminate bar.',
    'Use it for whole countable steps; that takes the segmented bar.',
  ],
  accessibility: [
    'A screen reader hears the label once when the bar shows, the built-in '
        'loading label when there is none, and once more when the outcome '
        'turns, with the success or error message or the built-in done or '
        'failed label.',
    'It reads the rounded percent on request and never announces a change '
        'of value.',
    'The error and success looks add a warning or check glyph and the '
        'message, so color never carries the outcome alone.',
    'The fill jumps to a new value when motion is reduced.',
    'The label, helper text, and message wrap at 200% text scale and the '
        'bar keeps its thickness.',
  ],
);

const meta = Meta(StratumProgressBar.new, argsType: ProgressBarKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Progress bar',
  path: CatalogFolder.loading,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A fresh set of knobs: one per constructor param, in constructor order.
ProgressBarKnobsArgs _knobs() => ProgressBarKnobsArgs(
  customHeight: presetKnob('customHeight', barCustomHeights),
  customWidth: presetKnob('customWidth', barCustomWidths),
  metrics: presetKnob('metrics', barMetricsPresets),
  value: loadingValueKnob(),
  feedbackState: loadingFeedbackKnob(),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
ProgressBarKnobsArgs _fixedKnobs() => ProgressBarKnobsArgs.fixed(
  customHeight: barCustomHeights.first,
  customWidth: barCustomWidths.first,
  metrics: barMetricsPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumProgressBar _frameChild(
  BuildContext context,
  ProgressBarKnobsArgs args,
) => const StratumProgressBar(value: 0.4);

/// A bar at 0.4 with the sample label, the story's own.
Widget _labelled(BuildContext context) => StratumProgressBar(
  value: 0.4,
  label: SampleTexts.label.of(context),
  showLabel: true,
  helperText: SampleTexts.message.of(context),
);

const _failedLabel = SampleText(th: 'ผิดพลาด', en: 'Error');
const _doneLabel = SampleText(th: 'สำเร็จ', en: 'Success');
const _failedMessage = SampleText(th: 'ส่งไม่สำเร็จ', en: 'Upload failed');
const _doneMessage = SampleText(th: 'ส่งสำเร็จ', en: 'Uploaded');

/// The error and success outcomes, as the Variants grid draws them.
final _outcomeStates = [
  AccessibilityState(
    name: _failedLabel,
    cue: const SampleText(
      th: 'ไอคอนเตือนและข้อความแจ้งความผิดพลาดใต้แถบ',
      en: 'A warning glyph and the failure message under the bar',
    ),
    build: (context) => StratumProgressBar(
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
    build: (context) => StratumProgressBar(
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
    th: 'เปลี่ยนค่าความคืบหน้า',
    en: 'Change the progress',
  ),
  build: (context, triggered) => StratumProgressBar(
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
    bar: (size, colored, outcome) => StratumProgressBar(
      size: size,
      value: 0.25,
      colored: colored,
      feedbackState: outcome,
      label: '${size.name} ${SampleTexts.label.of(context)}',
      showLabel: true,
      errorMessage: 'Upload failed',
      successMessage: 'Uploaded',
    ),
  ),
);

/// A cleared text knob reads `''`; the widget takes null for no text.
String? _textOrNull(String? value) => value?.isEmpty ?? true ? null : value;

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumProgressBar(
    size: args.size,
    customWidth: args.customWidth.build(context),
    customHeight: args.customHeight.build(context),
    themeMode: args.themeMode,
    metrics: args.metrics.build(context),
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

const _formScenario = 'Government form: uploading a document';
const _cloudScenario = 'Cloud storage: backing up photos';
const _gameScenario = 'Game: downloading an update';

const _formTitle = SampleText(
  th: 'ยื่นคำร้องออนไลน์',
  en: 'Online application',
);
const _uploadLabel = SampleText(
  th: 'อัปโหลดสำเนาบัตร',
  en: 'Uploading ID copy',
);
const _uploadHelper = SampleText(
  th: 'อัปโหลดแล้ว 1.2 จาก 2 MB',
  en: '1.2 of 2 MB uploaded',
);

const _cloudTitle = SampleText(th: 'สำรองรูปภาพ', en: 'Photo backup');
const _backupLabel = SampleText(th: 'กำลังสำรองข้อมูล', en: 'Backing up');
const _backupHelper = SampleText(th: 'เหลืออีก 148 รูป', en: '148 photos left');

const _gameTitle = SampleText(th: 'อัปเดตเกม', en: 'Game update');
const _downloadLabel = SampleText(th: 'กำลังดาวน์โหลด', en: 'Downloading');
const _downloadHelper = SampleText(
  th: 'เหลือประมาณ 4 นาที',
  en: 'About 4 minutes left',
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
    StratumProgressBar(
      value: value,
      label: label.of(context),
      showLabel: true,
      helperText: helper.of(context),
    ),
  ],
);

Widget _formScene(BuildContext context) => _screen(
  context,
  title: _formTitle,
  label: _uploadLabel,
  helper: _uploadHelper,
  value: 0.6,
);

Widget _cloudScene(BuildContext context) => _screen(
  context,
  title: _cloudTitle,
  label: _backupLabel,
  helper: _backupHelper,
  value: 0.35,
);

Widget _gameScene(BuildContext context) => _screen(
  context,
  title: _gameTitle,
  label: _downloadLabel,
  helper: _downloadHelper,
  value: 0.8,
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _formScenario, scene: _formScene),
    ExampleScenario(name: _cloudScenario, scene: _cloudScene),
    ExampleScenario(name: _gameScenario, scene: _gameScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
