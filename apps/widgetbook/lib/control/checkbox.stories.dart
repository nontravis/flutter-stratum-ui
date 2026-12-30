import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/checkbox/stratum_checkbox_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/checkbox/stratum_checkbox_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/checkbox/checkbox.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/callback_report.dart';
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
import 'checkbox_knobs.dart';

part 'checkbox.stories.g.dart';
part 'checkbox.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumCheckbox(
  value: true,
  semanticLabel: 'Select Invoice 42',
  onChanged: (value) {},
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=889-18832',
  ),
  usage: _$usage,
  dos: [
    'Name the exact option in semanticLabel, such as "Select Invoice 42": no '
        'text shows, so the name is all a screen reader hears.',
    'Pass null as the value for a header box when only some rows below it '
        'are ticked, and set it again from the rows.',
    'Pass null as onChanged for a box the user may see but not change.',
  ],
  donts: [
    'Use it when the option needs a visible text label; use a '
        'LeftCheckbox instead.',
    'Use it for one choice among several; use a radio instead.',
    'Use it for a setting that applies at once; use a toggle instead.',
  ],
  accessibility: [
    'A screen reader reads the semantic label as the name of one node, with '
        'checked, unchecked, or mixed, and enabled or not.',
    'Tab reaches the box; Enter and Space run onChanged; the focus ring '
        'draws outside the box.',
    'The target grows to the platform minimum around the drawn box, and the '
        'box keeps its size at any text scale.',
    'A mixed box draws a dash and a ticked box a checkmark, so the value '
        'never rests on color alone; a box with an error draws a thicker '
        'border.',
    'The change jumps to its end look when motion is reduced.',
  ],
);

const meta = Meta(StratumCheckbox.new, argsType: CheckboxKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Checkbox',
  path: CatalogFolder.checkbox,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The three steps the Figma Checkbox set draws.
const _checkboxSizes = [WidgetSize.small, WidgetSize.medium, WidgetSize.large];

const _invoiceLabel = SampleText(
  th: 'เลือกใบแจ้งหนี้ 42',
  en: 'Select Invoice 42',
);

/// `None`, which keeps the themed colors, then one set of brand colors.
final _customStyles = <Preset<StratumCheckboxCustomStyle>>[
  const Preset.none(),
  Preset(
    'Brand colors',
    (context) => StratumCheckboxCustomStyle(
      background: context.theme.color.background.subtle.brand,
      borderColor: context.theme.color.border.color.brand,
      markColor: context.theme.color.icon.color.brand,
    ),
  ),
];

/// A fresh set of knobs: one per constructor param, in constructor order.
CheckboxKnobsArgs _knobs() => CheckboxKnobsArgs(
  value: NullableBoolArg(false, name: 'value'),
  feedbackState: NullableEnumArg<FeedbackState>(
    null,
    name: 'feedbackState',
    values: const [FeedbackState.negative],
  ),
  size: NullableEnumArg<WidgetSize>(null, name: 'size', values: _checkboxSizes),
  customSize: presetKnob('customSize', checkboxCustomSizePresets),
  state: EnumArg<FullWidgetState>(
    FullWidgetState.normal,
    name: 'state',
    values: const [
      FullWidgetState.normal,
      FullWidgetState.hovered,
      FullWidgetState.pressed,
    ],
  ),
  customStyle: presetKnob('customStyle', _customStyles),
  metrics: presetKnob('metrics', checkboxMetricsPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
CheckboxKnobsArgs _fixedKnobs() => CheckboxKnobsArgs.fixed(
  customSize: checkboxCustomSizePresets.first,
  customStyle: _customStyles.first,
  metrics: checkboxMetricsPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumCheckbox _frameChild(BuildContext context, CheckboxKnobsArgs args) =>
    const StratumCheckbox(
      value: false,
      semanticLabel: 'Select Invoice 42',
      onChanged: null,
    );

/// Holds the value a box shows and sets it on each change, so a story's box
/// answers a tap; a new [initial] under a new key starts it again.
class _Live extends StatefulWidget {
  const _Live({super.key, required this.initial, required this.builder});

  final bool? initial;
  final Widget Function(
    BuildContext context,
    bool? value,
    ValueChanged<bool?> set,
  )
  builder;

  @override
  State<_Live> createState() => _LiveState();
}

class _LiveState extends State<_Live> {
  late bool? _value = widget.initial;

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _value, (next) => setState(() => _value = next));
}

/// The box at its defaults, the Accessibility scenarios' component.
Widget _box(BuildContext context) => _Live(
  initial: false,
  builder: (context, value, set) => StratumCheckbox(
    value: value,
    semanticLabel: _invoiceLabel.of(context),
    onChanged: set,
  ),
);

/// The looks the High contrast scenario names, with the cue that carries each
/// beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'ติ๊กแล้ว', en: 'Checked'),
    cue: const SampleText(th: 'เครื่องหมายถูก', en: 'The checkmark'),
    build: (context) => StratumCheckbox(
      value: true,
      semanticLabel: _invoiceLabel.of(context),
      onChanged: (_) {},
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ติ๊กบางส่วน', en: 'Mixed'),
    cue: const SampleText(
      th: 'เส้นขีดกลางกล่อง',
      en: 'The dash across the box',
    ),
    build: (context) => StratumCheckbox(
      value: null,
      semanticLabel: _invoiceLabel.of(context),
      onChanged: (_) {},
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'มีข้อผิดพลาด', en: 'Error'),
    cue: const SampleText(th: 'เส้นขอบที่หนาขึ้น', en: 'A thicker border'),
    build: (context) => StratumCheckbox(
      value: false,
      semanticLabel: _invoiceLabel.of(context),
      feedbackState: FeedbackState.negative,
      onChanged: (_) {},
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ปิดใช้งาน', en: 'Disabled'),
    cue: const SampleText(
      th: 'ความโปร่งใสครึ่งหนึ่ง และไม่มีวงโฟกัส',
      en: 'Half opacity and no focus ring',
    ),
    build: (context) => StratumCheckbox(
      value: true,
      semanticLabel: _invoiceLabel.of(context),
      disabled: true,
      onChanged: (_) {},
    ),
  ),
];

final _changeTrigger = MotionTrigger(
  label: const SampleText(th: 'กดที่กล่อง', en: 'Press the box'),
  build: (context, triggered) => StratumCheckbox(
    value: triggered,
    semanticLabel: _invoiceLabel.of(context),
    onChanged: (_) {},
  ),
);

/// The states one Variants section draws, with the label beside each.
typedef _VariantState = ({
  String name,
  FullWidgetState state,
  FeedbackState? feedbackState,
  bool disabled,
  bool readOnly,
});

const _variantStates = <_VariantState>[
  (
    name: 'normal',
    state: FullWidgetState.normal,
    feedbackState: null,
    disabled: false,
    readOnly: false,
  ),
  (
    name: 'hovered',
    state: FullWidgetState.hovered,
    feedbackState: null,
    disabled: false,
    readOnly: false,
  ),
  (
    name: 'pressed',
    state: FullWidgetState.pressed,
    feedbackState: null,
    disabled: false,
    readOnly: false,
  ),
  (
    name: 'negative',
    state: FullWidgetState.normal,
    feedbackState: FeedbackState.negative,
    disabled: false,
    readOnly: false,
  ),
  (
    name: 'disabled',
    state: FullWidgetState.normal,
    feedbackState: null,
    disabled: true,
    readOnly: false,
  ),
  (
    name: 'read-only',
    state: FullWidgetState.normal,
    feedbackState: null,
    disabled: false,
    readOnly: true,
  ),
];

/// The values one Variants row draws, with the label beside each.
const _variantValues = <(String, bool?)>[
  ('off', false),
  ('on', true),
  ('mixed', null),
];

/// Every style at every size and value, one section per style and state.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    for (final style in StratumFieldStyle.values)
      for (final variant in _variantStates)
        VariantSection(
          title: '${style.name} ${variant.name}',
          cells: [
            for (final size in _checkboxSizes)
              for (final (name, value) in _variantValues)
                VariantCell(
                  caption: '${size.name} $name',
                  child: StratumCheckbox(
                    value: value,
                    semanticLabel: _invoiceLabel.of(context),
                    style: style,
                    size: size,
                    state: variant.state,
                    feedbackState: variant.feedbackState,
                    disabled: variant.disabled,
                    onChanged: variant.readOnly ? null : (_) {},
                  ),
                ),
          ],
        ),
  ],
);

/// The Playground's box, drawn from [args] at [value].
StratumCheckbox _playgroundField(
  BuildContext context,
  CheckboxKnobsArgs args, {
  required bool? value,
  required ValueChanged<bool?> onChanged,
}) => StratumCheckbox(
  value: value,
  semanticLabel: args.semanticLabel,
  feedbackState: args.feedbackState,
  style: args.style,
  size: args.size,
  customSize: args.customSize.build(context),
  state: args.state,
  disabled: args.disabled,
  themeMode: args.themeMode,
  onChanged: onChanged,
  customStyle: args.customStyle.build(context),
  metrics: args.metrics.build(context),
);

/// The Playground's stage: a host that keeps the value the user ticks until a
/// knob changes `value`, with the callback report line under it.
Widget _playgroundSetup(
  BuildContext context,
  Widget child,
  CheckboxKnobsArgs args,
) => playgroundSetup(
  context,
  _Live(
    key: ValueKey(args.value),
    initial: args.value,
    builder: (context, value, set) {
      final report = reportValue<bool?>(context, 'onChanged');
      return _playgroundField(
        context,
        args,
        value: value,
        onChanged: (next) {
          report(next);
          set(next);
        },
      );
    },
  ),
  args,
);

final $Playground = _Story(
  args: _knobs(),
  setup: _playgroundSetup,
  builder: (context, args) =>
      _playgroundField(context, args, value: args.value, onChanged: (_) {}),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _box,
    motionTrigger: _changeTrigger,
    states: _contrastStates,
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _billingScenario = 'Billing: choosing invoices to pay';
const _filesScenario = 'Files: clearing out old exports';
const _signupScenario = 'Sign-up: agreeing to the terms';

const _invoiceNames = [
  SampleText(th: 'ใบแจ้งหนี้ 41', en: 'Invoice 41'),
  SampleText(th: 'ใบแจ้งหนี้ 42', en: 'Invoice 42'),
  SampleText(th: 'ใบแจ้งหนี้ 43', en: 'Invoice 43'),
];
const _selectAllLabel = SampleText(th: 'เลือกทั้งหมด', en: 'Select all');
const _fileNames = [
  SampleText(th: 'รายงานเดือนมีนาคม.csv', en: 'march-report.csv'),
  SampleText(th: 'รายงานเดือนเมษายน.csv', en: 'april-report.csv'),
];
const _lockedFile = SampleText(
  th: 'รายงานที่กำลังส่งออก.csv',
  en: 'export-in-progress.csv',
);
const _termsText = SampleText(
  th: 'ฉันยอมรับข้อกำหนดการใช้งาน',
  en: 'I accept the terms of use',
);
const _termsLabel = SampleText(
  th: 'ยอมรับข้อกำหนดการใช้งาน',
  en: 'Accept the terms of use',
);

/// A header box over [rows]: ticked when every row is, mixed when some are.
bool? _headerValue(List<bool> rows) {
  if (rows.every((row) => row)) return true;
  if (rows.any((row) => row)) return null;
  return false;
}

Widget _billingScene(BuildContext context) => _BillingTable(
  names: [for (final name in _invoiceNames) name.of(context)],
  selectAll: _selectAllLabel.of(context),
);

class _BillingTable extends StatefulWidget {
  const _BillingTable({required this.names, required this.selectAll});

  final List<String> names;
  final String selectAll;

  @override
  State<_BillingTable> createState() => _BillingTableState();
}

class _BillingTableState extends State<_BillingTable> {
  late List<bool> _ticked = [true, false, false];

  @override
  Widget build(BuildContext context) => ColumnLayout(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: context.theme.space.sm,
    style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
    children: [
      RowLayout(
        gap: context.theme.space.sm,
        children: [
          StratumCheckbox(
            value: _headerValue(_ticked),
            semanticLabel: widget.selectAll,
            onChanged: (next) => setState(
              () => _ticked = [for (final _ in _ticked) next ?? false],
            ),
          ),
          Expanded(child: Text(widget.selectAll)),
        ],
      ),
      for (var i = 0; i < _ticked.length; i++)
        RowLayout(
          gap: context.theme.space.sm,
          children: [
            StratumCheckbox(
              value: _ticked[i],
              semanticLabel: widget.names[i],
              onChanged: (next) => setState(
                () => _ticked = [
                  for (var j = 0; j < _ticked.length; j++)
                    j == i ? (next ?? false) : _ticked[j],
                ],
              ),
            ),
            Expanded(child: Text(widget.names[i])),
          ],
        ),
    ],
  );
}

Widget _filesScene(BuildContext context) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.sm,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    for (final name in _fileNames)
      _Live(
        initial: false,
        builder: (context, value, set) => RowLayout(
          gap: context.theme.space.sm,
          children: [
            StratumCheckbox(
              value: value,
              semanticLabel: name.of(context),
              size: WidgetSize.small,
              onChanged: set,
            ),
            Expanded(child: Text(name.of(context))),
          ],
        ),
      ),
    RowLayout(
      gap: context.theme.space.sm,
      children: [
        StratumCheckbox(
          value: false,
          semanticLabel: _lockedFile.of(context),
          size: WidgetSize.small,
          onChanged: null,
        ),
        Expanded(child: Text(_lockedFile.of(context))),
      ],
    ),
  ],
);

Widget _signupScene(BuildContext context) => Padding(
  padding: EdgeInsets.all(context.theme.space.md),
  child: _Live(
    initial: false,
    builder: (context, value, set) => RowLayout(
      gap: context.theme.space.sm,
      children: [
        StratumCheckbox(
          value: value,
          semanticLabel: _termsLabel.of(context),
          feedbackState: value == true ? null : FeedbackState.negative,
          onChanged: set,
        ),
        Expanded(child: Text(_termsText.of(context))),
      ],
    ),
  ),
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _billingScenario, scene: _billingScene),
    ExampleScenario(name: _filesScenario, scene: _filesScene),
    ExampleScenario(name: _signupScenario, scene: _signupScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
