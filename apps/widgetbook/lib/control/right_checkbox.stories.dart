import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/checkbox/stratum_checkbox_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/checkbox/right_checkbox.dart';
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
import 'right_checkbox_knobs.dart';

part 'right_checkbox.stories.g.dart';
part 'right_checkbox.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumRightCheckbox(
  value: true,
  label: 'Email me the receipt',
  helperText: 'Sent to the address on your account',
  onChanged: (value) {},
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55588-37451',
  ),
  usage: _$usage,
  dos: [
    'Put the option in label, such as "Email me the receipt": the label is '
        'the name a screen reader reads, and a tap on it ticks the box.',
    'Use helperText for a short description and errorText for what to fix; '
        'errorText draws the box and its line in the negative look.',
    'Pass null as the value for a header row when only some rows below it '
        'are ticked, and set it again from the rows.',
    'Pass null as onChanged for a row the user may see but not change.',
    'Turn on showSplit and pass onContentPressed when the text should open '
        'something, such as a detail screen: the row then has two targets, '
        'one that ticks it and one that calls onContentPressed.',
  ],
  donts: [
    'Use it when the box must lead and the label follow; use LeftCheckbox '
        'instead.',
    'Use it for a table cell that a column already names; use the bare '
        'checkbox instead.',
    'Use it for one choice among several; use a radio row instead.',
    'Use it for a setting that applies at once; use a toggle row instead.',
  ],
  accessibility: [
    'A screen reader reads the label as the name of one node, with checked, '
        'unchecked, or mixed, and enabled or not; the helper text, then the '
        'error text, read after it.',
    'Without showSplit the whole row is one Tab stop; Enter and Space run '
        'onChanged and the focus ring draws around the row.',
    'The row wraps its text at any text scale and the box keeps its size on '
        'the first label line.',
    'A mixed box draws a dash, a ticked box a checkmark, and an error draws '
        'a thicker border and a warning glyph, so nothing rests on color '
        'alone.',
    'The change jumps to its end look when motion is reduced.',
    'With showSplit the row has two Tab stops: the box side reads as the control '
        'and the content side as a button, both named by the label and both '
        'reading the helper and error text.',
  ],
);

const meta = Meta(StratumRightCheckbox.new, argsType: RightCheckboxKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Right checkbox',
  path: CatalogFolder.checkbox,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The three steps the Figma RightCheckbox set draws.
const _rowSizes = [WidgetSize.small, WidgetSize.medium, WidgetSize.large];

/// The width a row gets in a story, a phone's content width.
const _rowWidth = 360.0;

const _receiptLabel = SampleText(
  th: 'ส่งใบเสร็จให้ทางอีเมล',
  en: 'Email me the receipt',
);
const _receiptHelper = SampleText(
  th: 'ส่งไปยังอีเมลของบัญชีคุณ',
  en: 'Sent to the address on your account',
);
const _receiptError = SampleText(
  th: 'ต้องเลือกก่อนไปต่อ',
  en: 'Tick this to continue',
);

Preset<String> _sample(SampleText text) =>
    Preset(text.en, (context) => text.of(context));

final _helpers = <Preset<String>>[const Preset.none(), _sample(_receiptHelper)];
final _errors = <Preset<String>>[const Preset.none(), _sample(_receiptError)];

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
RightCheckboxKnobsArgs _knobs() => RightCheckboxKnobsArgs(
  value: NullableBoolArg(false, name: 'value'),
  helperText: presetKnob('helperText', _helpers),
  errorText: presetKnob('errorText', _errors),
  feedbackState: NullableEnumArg<FeedbackState>(
    null,
    name: 'feedbackState',
    values: const [FeedbackState.negative],
  ),
  size: NullableEnumArg<WidgetSize>(null, name: 'size', values: _rowSizes),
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
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
RightCheckboxKnobsArgs _fixedKnobs() => RightCheckboxKnobsArgs.fixed(
  helperText: _helpers.first,
  errorText: _errors.first,
  customStyle: _customStyles.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumRightCheckbox _frameChild(
  BuildContext context,
  RightCheckboxKnobsArgs args,
) => const StratumRightCheckbox(
  value: false,
  label: 'Select Invoice 42',
  onChanged: null,
);

/// Gives [child] the width of a phone's content, as a row fills its parent.
Widget _inRow(Widget child) => ContainerLayout(
  style: WidgetStyle(width: _rowWidth),
  child: child,
);

/// Holds the value a row shows and sets it on each change, so a story's row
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

/// The row at its defaults, the Accessibility scenarios' component.
Widget _row(BuildContext context) => _Live(
  initial: false,
  builder: (context, value, set) => _inRow(
    StratumRightCheckbox(
      value: value,
      label: _receiptLabel.of(context),
      helperText: _receiptHelper.of(context),
      onChanged: set,
    ),
  ),
);

/// The looks the High contrast scenario names, with the cue that carries each
/// beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'ติ๊กแล้ว', en: 'Checked'),
    cue: const SampleText(th: 'เครื่องหมายถูก', en: 'The checkmark'),
    build: (context) => _inRow(
      StratumRightCheckbox(
        value: true,
        label: _receiptLabel.of(context),
        onChanged: (_) {},
      ),
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ติ๊กบางส่วน', en: 'Mixed'),
    cue: const SampleText(
      th: 'เส้นขีดกลางกล่อง',
      en: 'The dash across the box',
    ),
    build: (context) => _inRow(
      StratumRightCheckbox(
        value: null,
        label: _receiptLabel.of(context),
        onChanged: (_) {},
      ),
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'มีข้อผิดพลาด', en: 'Error'),
    cue: const SampleText(
      th: 'เส้นขอบที่หนาขึ้นและข้อความข้อผิดพลาดพร้อมสัญลักษณ์เตือน',
      en: 'A thicker border and the error line with a warning glyph',
    ),
    build: (context) => _inRow(
      StratumRightCheckbox(
        value: false,
        label: _receiptLabel.of(context),
        errorText: _receiptError.of(context),
        onChanged: (_) {},
      ),
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ปิดใช้งาน', en: 'Disabled'),
    cue: const SampleText(
      th: 'ความโปร่งใสครึ่งหนึ่ง และไม่มีวงโฟกัส',
      en: 'Half opacity and no focus ring',
    ),
    build: (context) => _inRow(
      StratumRightCheckbox(
        value: true,
        label: _receiptLabel.of(context),
        disabled: true,
        onChanged: (_) {},
      ),
    ),
  ),
];

final _changeTrigger = MotionTrigger(
  label: const SampleText(th: 'กดที่แถว', en: 'Press the row'),
  build: (context, triggered) => _inRow(
    StratumRightCheckbox(
      value: triggered,
      label: _receiptLabel.of(context),
      onChanged: (_) {},
    ),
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

/// The text lines one Variants section draws, with the label beside each.
typedef _TextLines = ({String name, bool helper, bool error, bool split});

const _textLines = <_TextLines>[
  (name: 'label only', helper: false, error: false, split: false),
  (name: 'helper text', helper: true, error: false, split: false),
  (name: 'error text', helper: false, error: true, split: false),
  (name: 'helper and error text', helper: true, error: true, split: false),
  (name: 'split', helper: true, error: false, split: true),
];

/// Every style at every size and value, one section per style and state, then
/// one section per style of the text lines.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    for (final style in StratumFieldStyle.values)
      for (final variant in _variantStates)
        VariantSection(
          title: '${style.name} ${variant.name}',
          cells: [
            for (final size in _rowSizes)
              for (final (name, value) in _variantValues)
                VariantCell(
                  caption: '${size.name} $name',
                  child: _inRow(
                    StratumRightCheckbox(
                      value: value,
                      label: _receiptLabel.of(context),
                      style: style,
                      size: size,
                      state: variant.state,
                      feedbackState: variant.feedbackState,
                      disabled: variant.disabled,
                      onChanged: variant.readOnly ? null : (_) {},
                    ),
                  ),
                ),
          ],
        ),
    for (final style in StratumFieldStyle.values)
      VariantSection(
        title: '${style.name} text lines',
        cells: [
          for (final lines in _textLines)
            VariantCell(
              caption: lines.name,
              child: _inRow(
                StratumRightCheckbox(
                  value: true,
                  label: _receiptLabel.of(context),
                  helperText: lines.helper ? _receiptHelper.of(context) : null,
                  errorText: lines.error ? _receiptError.of(context) : null,
                  showSplit: lines.split,
                  style: style,
                  onChanged: (_) {},
                  onContentPressed: lines.split ? () {} : null,
                ),
              ),
            ),
        ],
      ),
  ],
);

/// The Playground's row, drawn from [args] at [value].
StratumRightCheckbox _playgroundField(
  BuildContext context,
  RightCheckboxKnobsArgs args, {
  required bool? value,
  required ValueChanged<bool?> onChanged,
  required VoidCallback onContentPressed,
}) => StratumRightCheckbox(
  value: value,
  label: args.label,
  helperText: args.helperText.build(context),
  errorText: args.errorText.build(context),
  showSplit: args.showSplit,
  feedbackState: args.feedbackState,
  style: args.style,
  size: args.size,
  state: args.state,
  disabled: args.disabled,
  themeMode: args.themeMode,
  onChanged: onChanged,
  onContentPressed: args.showSplit ? onContentPressed : null,
  customStyle: args.customStyle.build(context),
);

/// The Playground's stage: a host that keeps the value the user ticks until a
/// knob changes `value`, with the callback report line under it.
Widget _playgroundSetup(
  BuildContext context,
  Widget child,
  RightCheckboxKnobsArgs args,
) => playgroundSetup(
  context,
  _Live(
    key: ValueKey(args.value),
    initial: args.value,
    builder: (context, value, set) {
      final report = reportValue<bool?>(context, 'onChanged');
      return _inRow(
        _playgroundField(
          context,
          args,
          value: value,
          onChanged: (next) {
            report(next);
            set(next);
          },
          onContentPressed: reportCallback(context, 'onContentPressed'),
        ),
      );
    },
  ),
  args,
);

final $Playground = _Story(
  args: _knobs(),
  setup: _playgroundSetup,
  builder: (context, args) => _playgroundField(
    context,
    args,
    value: args.value,
    onChanged: (_) {},
    onContentPressed: () {},
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _row,
    motionTrigger: _changeTrigger,
    states: _contrastStates,
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _billingScenario = 'Billing - choosing invoices to pay';
const _signupScenario = 'Sign-up - agreeing to the terms';
const _filesScenario = 'Files - clearing out old exports';

const _invoiceNames = [
  SampleText(th: 'ใบแจ้งหนี้ 41', en: 'Invoice 41'),
  SampleText(th: 'ใบแจ้งหนี้ 42', en: 'Invoice 42'),
  SampleText(th: 'ใบแจ้งหนี้ 43', en: 'Invoice 43'),
];
const _invoiceNotes = [
  SampleText(th: 'ครบกำหนด 5 มี.ค.', en: 'Due 5 Mar'),
  SampleText(th: 'ครบกำหนด 12 มี.ค.', en: 'Due 12 Mar'),
  SampleText(th: 'ครบกำหนด 19 มี.ค.', en: 'Due 19 Mar'),
];
const _selectAllLabel = SampleText(th: 'เลือกทั้งหมด', en: 'Select all');
const _termsLabel = SampleText(
  th: 'ฉันยอมรับข้อกำหนดการใช้งาน',
  en: 'I accept the terms of use',
);
const _termsHelper = SampleText(
  th: 'อ่านข้อกำหนดก่อนสมัคร',
  en: 'Read the terms before you join',
);
const _termsError = SampleText(
  th: 'ต้องยอมรับข้อกำหนดก่อนสมัคร',
  en: 'Accept the terms to join',
);
const _fileNames = [
  SampleText(th: 'รายงานเดือนมีนาคม.csv', en: 'march-report.csv'),
  SampleText(th: 'รายงานเดือนเมษายน.csv', en: 'april-report.csv'),
];
const _lockedFile = SampleText(
  th: 'รายงานที่กำลังส่งออก.csv',
  en: 'export-in-progress.csv',
);
const _lockedNote = SampleText(
  th: 'ลบไม่ได้ขณะส่งออก',
  en: 'Cannot be removed while it exports',
);

/// A header row over [rows]: ticked when every row is, mixed when some are.
bool? _headerValue(List<bool> rows) {
  if (rows.every((row) => row)) return true;
  if (rows.any((row) => row)) return null;
  return false;
}

Widget _billingScene(BuildContext context) => _BillingList(
  names: [for (final name in _invoiceNames) name.of(context)],
  notes: [for (final note in _invoiceNotes) note.of(context)],
  selectAll: _selectAllLabel.of(context),
);

class _BillingList extends StatefulWidget {
  const _BillingList({
    required this.names,
    required this.notes,
    required this.selectAll,
  });

  final List<String> names;
  final List<String> notes;
  final String selectAll;

  @override
  State<_BillingList> createState() => _BillingListState();
}

class _BillingListState extends State<_BillingList> {
  late List<bool> _ticked = [true, false, false];

  @override
  Widget build(BuildContext context) => ColumnLayout(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: context.theme.space.md,
    style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
    children: [
      StratumRightCheckbox(
        value: _headerValue(_ticked),
        label: widget.selectAll,
        onChanged: (next) =>
            setState(() => _ticked = [for (final _ in _ticked) next ?? false]),
      ),
      for (var i = 0; i < _ticked.length; i++)
        StratumRightCheckbox(
          value: _ticked[i],
          label: widget.names[i],
          helperText: widget.notes[i],
          size: WidgetSize.medium,
          onChanged: (next) => setState(
            () => _ticked = [
              for (var j = 0; j < _ticked.length; j++)
                j == i ? (next ?? false) : _ticked[j],
            ],
          ),
        ),
    ],
  );
}

Widget _signupScene(BuildContext context) => Padding(
  padding: EdgeInsets.all(context.theme.space.md),
  child: _Live(
    initial: false,
    builder: (context, value, set) => StratumRightCheckbox(
      value: value,
      label: _termsLabel.of(context),
      helperText: _termsHelper.of(context),
      errorText: value == true ? null : _termsError.of(context),
      onChanged: set,
    ),
  ),
);

Widget _filesScene(BuildContext context) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.sm,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    for (final name in _fileNames)
      _Live(
        initial: false,
        builder: (context, value, set) => StratumRightCheckbox(
          value: value,
          label: name.of(context),
          size: WidgetSize.small,
          onChanged: set,
        ),
      ),
    StratumRightCheckbox(
      value: false,
      label: _lockedFile.of(context),
      helperText: _lockedNote.of(context),
      size: WidgetSize.small,
      onChanged: null,
    ),
  ],
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _billingScenario, scene: _billingScene),
    ExampleScenario(name: _signupScenario, scene: _signupScene),
    ExampleScenario(name: _filesScenario, scene: _filesScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
