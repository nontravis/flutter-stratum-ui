import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_type.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/style_presets.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'loading_feedback_knob.dart';
import 'loading_range_knob.dart';
import 'spinner_knobs.dart';

part 'spinner.stories.g.dart';
part 'spinner.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) =>
    StratumSpinner(label: 'Saving', showLabel: true, size: WidgetSize.small);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55676-46760',
  ),
  usage: _$usage,
  dos: [
    'Put it beside the element whose work runs, such as an upload or a save.',
    'Keep the label to a few words that name the work.',
  ],
  donts: [
    'Use it inside a small control with no outcome; that takes the spinner '
        'indeterminate.',
    'Use it to lock the whole screen; that takes the planned full loading '
        'modal.',
  ],
  accessibility: [
    'A screen reader hears the label once when the spinner shows, the '
        'built-in loading label when there is none, and once more when the '
        'outcome turns, with the success or error message or the built-in '
        'done or failed label.',
    'The success and error looks add a check or warning glyph, so color '
        'never carries the outcome alone.',
    'The arc stops on a still frame when motion is reduced.',
    'The label wraps at 200% text scale and the arc keeps its size.',
  ],
);

const meta = Meta(StratumSpinner.new, argsType: SpinnerKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Spinner',
  path: CatalogFolder.loading,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A fresh set of knobs: one per constructor param, in constructor order.
SpinnerKnobsArgs _knobs() => SpinnerKnobsArgs(
  size: NullableEnumArg<WidgetSize>(null, values: WidgetSize.values),
  customSize: presetKnob('customSize', spinnerCustomSizePresets),
  customStyle: presetKnob('customStyle', widgetStylePresets),
  metrics: presetKnob('metrics', spinnerMetricsPresets),
  value: loadingValueKnob(),
  feedbackState: loadingFeedbackKnob(),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
SpinnerKnobsArgs _fixedKnobs() => SpinnerKnobsArgs.fixed(
  customSize: spinnerCustomSizePresets.first,
  customStyle: widgetStylePresets.first,
  metrics: spinnerMetricsPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumSpinner _frameChild(BuildContext context, SpinnerKnobsArgs args) =>
    const StratumSpinner();

/// A spinner with the sample label, the story's own.
Widget _labelled(BuildContext context) =>
    StratumSpinner(label: SampleTexts.label.of(context), showLabel: true);

const _failedLabel = SampleText(th: 'ผิดพลาด', en: 'Error');
const _doneLabel = SampleText(th: 'สำเร็จ', en: 'Success');

/// The error and success looks, as the Variants grid draws them.
final _outcomeStates = [
  AccessibilityState(
    name: _failedLabel,
    cue: const SampleText(
      th: 'ไอคอนเตือนแทนวงโค้ง',
      en: 'A warning glyph in place of the arc',
    ),
    build: (context) => StratumSpinner(
      label: SampleTexts.label.of(context),
      showLabel: true,
      feedbackState: FeedbackState.negative,
    ),
  ),
  AccessibilityState(
    name: _doneLabel,
    cue: const SampleText(
      th: 'ไอคอนเครื่องหมายถูกแทนวงโค้ง',
      en: 'A check glyph in place of the arc',
    ),
    build: (context) => StratumSpinner(
      label: SampleTexts.label.of(context),
      showLabel: true,
      feedbackState: FeedbackState.positive,
    ),
  ),
];

/// One spinner look of the Figma grid: its column name and how it builds.
typedef _SpinnerLook = ({
  String name,
  StratumSpinnerType type,
  FeedbackState? feedbackState,
});

const _looks = <_SpinnerLook>[
  (
    name: 'indeterminate',
    type: StratumSpinnerType.indeterminate,
    feedbackState: null,
  ),
  (name: 'progress', type: StratumSpinnerType.progress, feedbackState: null),
  (name: 'pieFill', type: StratumSpinnerType.pieFill, feedbackState: null),
  (
    name: 'negative',
    type: StratumSpinnerType.indeterminate,
    feedbackState: FeedbackState.negative,
  ),
  (
    name: 'positive',
    type: StratumSpinnerType.indeterminate,
    feedbackState: FeedbackState.positive,
  ),
];

/// The seven sizes the Figma spinner set draws.
const _spinnerSizes = [
  WidgetSize.extraTiny,
  WidgetSize.tiny,
  WidgetSize.small,
  WidgetSize.medium,
  WidgetSize.large,
  WidgetSize.huge,
  WidgetSize.extraHuge,
];

/// The value the progress and pie looks show in the grid.
const _gridValue = 0.6;

/// The label every labelled spinner of the grid shows.
const _gridLabel = 'Loading…';

/// Every look at every Figma size, plain then colored, then the label below
/// the arc at every size.
Widget _variantsGrid() => VariantsGrid(
  sections: [
    for (final colored in [false, true])
      for (final look in _looks)
        VariantSection(
          title: '${colored ? 'Colored' : 'Plain'}, ${look.name}',
          cells: [
            for (final size in _spinnerSizes)
              VariantCell(
                caption: size.name,
                child: StratumSpinner(
                  size: size,
                  type: look.type,
                  value: _gridValue,
                  colored: colored,
                  feedbackState: look.feedbackState,
                ),
              ),
          ],
        ),
    VariantSection(
      title: 'Labelled, indeterminate',
      cells: [
        for (final size in _spinnerSizes)
          VariantCell(
            caption: size.name,
            child: StratumSpinner(
              size: size,
              label: _gridLabel,
              showLabel: true,
            ),
          ),
      ],
    ),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumSpinner(
    size: args.size,
    customSize: args.customSize.build(context),
    customStyle: args.customStyle.build(context),
    metrics: args.metrics.build(context),
    themeMode: args.themeMode,
    type: args.type,
    value: args.value,
    label: _textOrNull(args.label),
    showLabel: args.showLabel,
    colored: args.colored,
    feedbackState: args.feedbackState,
    successMessage: _textOrNull(args.successMessage),
    errorMessage: _textOrNull(args.errorMessage),
  ),
);

/// A cleared text knob reads `''`; the widget takes null for no text.
String? _textOrNull(String? value) => value?.isEmpty ?? true ? null : value;

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => _variantsGrid(),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(build: _labelled, states: _outcomeStates),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _notesScenario = 'Notes: saving a draft';
const _bankScenario = 'Banking: confirming a transfer';
const _foodScenario = 'Food delivery: finding a rider';

const _noteTitle = SampleText(th: 'บันทึกประชุมทีม', en: 'Team meeting notes');
const _noteBody = SampleText(
  th: 'สรุปงานสัปดาห์นี้และสิ่งที่ต้องทำต่อ',
  en: "This week's summary and what to do next",
);
const _saving = SampleText(th: 'กำลังบันทึก', en: 'Saving');

const _transferTitle = SampleText(th: 'โอนเงิน', en: 'Transfer');
const _transferAmount = SampleText(
  th: '฿1,250 ถึง คุณสมศรี',
  en: '฿1,250 to Somsri',
);
const _confirming = SampleText(
  th: 'กำลังยืนยันการโอน',
  en: 'Confirming the transfer',
);

const _shopName = SampleText(
  th: 'ร้านข้าวมันไก่ป้าแดง',
  en: 'Pa Daeng Chicken Rice',
);
const _shopOrder = SampleText(
  th: 'ข้าวมันไก่ 2 กล่อง',
  en: '2 chicken rice boxes',
);
const _finding = SampleText(th: 'กำลังหาไรเดอร์', en: 'Finding a rider');

Widget _notesScene(BuildContext context) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.md,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    Text(_noteTitle.of(context)),
    Text(_noteBody.of(context)),
    StratumSpinner(
      size: WidgetSize.small,
      label: _saving.of(context),
      showLabel: true,
    ),
  ],
);

Widget _bankScene(BuildContext context) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  gap: context.theme.space.md,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    Text(_transferTitle.of(context)),
    Text(_transferAmount.of(context)),
    StratumSpinner(
      size: WidgetSize.large,
      label: _confirming.of(context),
      showLabel: true,
    ),
  ],
);

Widget _foodScene(BuildContext context) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.md,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    Text(_shopName.of(context)),
    Text(_shopOrder.of(context)),
    StratumSpinner(
      size: WidgetSize.medium,
      colored: true,
      label: _finding.of(context),
      showLabel: true,
    ),
  ],
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _notesScenario, scene: _notesScene),
    ExampleScenario(name: _bankScenario, scene: _bankScene),
    ExampleScenario(name: _foodScenario, scene: _foodScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
