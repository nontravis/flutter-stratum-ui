import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/form/number_input/number_input.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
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
import 'number_input_knobs.dart';
import 'select_tooltip_editor_knobs.dart';

part 'number_input.stories.g.dart';
part 'number_input.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumNumberInput(
  value: 1,
  min: 1,
  max: 100,
  label: 'Seats',
  onChanged: (value) {},
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55533-32137',
  ),
  usage: _$usage,
  dos: [
    'Name the field by the value, such as "Quantity", never by the action.',
    'Lead the status message with the broken rule, such as "Enter 1 to 100".',
    'Set min, max, and step to what the app accepts; a typed number outside '
        'the range clamps when the user leaves the field.',
  ],
  donts: [
    'Use it for free text with no range or step, such as a phone number.',
    'Use it when the value only steps within a narrow fixed range and is '
        'never typed.',
    'Rely on the step chips alone; the typed field and the arrow keys reach '
        'the same action.',
  ],
  accessibility: [
    'A screen reader reads an adjustable value with its label, its number, '
        'and the number an increase or a decrease would give.',
    'Tab reaches the field as one stop and the step chips take none; Up and '
        'Down step by one step, Home and End jump to the bounds, and Page Up '
        'and Page Down step ten times.',
    'The step chips keep their drawn size, under 24 px; the typed field and '
        'the keys are the equivalent control.',
    'At a bound the matching chip dims, stays visible, and reads unavailable.',
    'The mouse wheel never changes the value, and a status message is '
        'announced when it appears and carries a glyph beside its text.',
  ],
);

const meta = Meta(StratumNumberInput.new, argsType: NumberInputKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Number input',
  path: CatalogSection.form.label,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

const _labelText = SampleText(th: 'จำนวน', en: 'Quantity');
const _helperText = SampleText(
  th: 'ถ้าเกิน 1,000 ชุด ระบบอาจช้าลง',
  en: 'More than 1,000 copies may slow the system',
);
const _errorText = SampleText(
  th: 'เหลือในสต็อกเพียง 12 ชิ้น',
  en: 'Only 12 in stock',
);
const _warningText = SampleText(
  th: 'ใกล้ถึงจำนวนสูงสุดแล้ว',
  en: 'You are near the maximum',
);
const _successText = SampleText(
  th: 'จำนวนนี้มีในสต็อก',
  en: 'This quantity is in stock',
);

Preset<String> _sample(SampleText text) =>
    Preset(text.en, (context) => text.of(context));

final _labels = <Preset<String>>[_sample(_labelText), const Preset.none()];
final _helpers = <Preset<String>>[const Preset.none(), _sample(_helperText)];
final _errors = <Preset<String>>[const Preset.none(), _sample(_errorText)];
final _warnings = <Preset<String>>[const Preset.none(), _sample(_warningText)];
final _successes = <Preset<String>>[const Preset.none(), _sample(_successText)];

num _within(num value, num? min, num? max) {
  var result = value;
  if (min != null && result < min) result = min;
  if (max != null && result > max) result = max;
  return result;
}

/// Keeps the number a number input shows, as an app does, and hands it to
/// [builder]; a changed [initial] replaces the number.
class _Controlled extends StatefulWidget {
  const _Controlled({required this.initial, required this.builder});

  final num initial;
  final Widget Function(
    BuildContext context,
    num value,
    ValueChanged<num> onChanged,
  )
  builder;

  @override
  State<_Controlled> createState() => _ControlledState();
}

class _ControlledState extends State<_Controlled> {
  late num _value = widget.initial;

  @override
  void didUpdateWidget(_Controlled oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initial != oldWidget.initial) _value = widget.initial;
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _value, (next) => setState(() => _value = next));
}

/// A number input that starts at [value], with its own label.
Widget _field({
  num value = 5,
  num? min,
  num? max,
  num step = 1,
  bool isLoading = false,
  WidgetSize? size,
  StratumFieldStyle style = StratumFieldStyle.outline,
  bool disabled = false,
  bool helper = false,
  SampleText? error,
  SampleText? warning,
  SampleText? success,
  SampleText label = _labelText,
  double? customWidth,
  double? customHeight,
}) => _Controlled(
  initial: value,
  builder: (context, current, onChanged) => StratumNumberInput(
    value: current,
    onChanged: onChanged,
    min: min,
    max: max,
    step: step,
    isLoading: isLoading,
    size: size,
    label: label.of(context),
    helperText: helper ? _helperText.of(context) : null,
    errorText: error?.of(context),
    warningText: warning?.of(context),
    successText: success?.of(context),
    style: style,
    disabled: disabled,
    customWidth: customWidth,
    customHeight: customHeight,
  ),
);

/// A fresh set of knobs: one per constructor param but the change callback.
NumberInputKnobsArgs _knobs() => NumberInputKnobsArgs(
  min: presetKnob('min', numberInputMinPresets),
  max: presetKnob('max', numberInputMaxPresets),
  step: requiredPresetKnob('step', numberInputStepPresets),
  label: presetKnob('label', _labels),
  helperText: presetKnob('helperText', _helpers),
  errorText: presetKnob('errorText', _errors),
  warningText: presetKnob('warningText', _warnings),
  successText: presetKnob('successText', _successes),
  selectionActionsBuilder: presetKnob(
    'selectionActionsBuilder',
    selectionActionsBuilderPresets,
  ),
  contextMenuBuilder: presetKnob(
    'contextMenuBuilder',
    contextMenuBuilderPresets,
  ),
  customWidth: presetKnob('customWidth', numberInputCustomWidthPresets),
  customHeight: presetKnob('customHeight', numberInputCustomHeightPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
NumberInputKnobsArgs _fixedKnobs() => NumberInputKnobsArgs.fixed(
  min: numberInputMinPresets.first,
  max: numberInputMaxPresets.first,
  step: numberInputStepPresets.first,
  label: _labels.first,
  helperText: _helpers.first,
  errorText: _errors.first,
  warningText: _warnings.first,
  successText: _successes.first,
  selectionActionsBuilder: selectionActionsBuilderPresets.first,
  contextMenuBuilder: contextMenuBuilderPresets.first,
  customWidth: numberInputCustomWidthPresets.first,
  customHeight: numberInputCustomHeightPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumNumberInput _frameChild(
  BuildContext context,
  NumberInputKnobsArgs args,
) => const StratumNumberInput(value: 5);

/// The number input at its defaults, the Accessibility scenarios' component.
Widget _area(BuildContext context) => _field(min: 0, max: 10, helper: true);

final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'ข้อผิดพลาด', en: 'Error'),
    cue: const SampleText(
      th: 'สัญลักษณ์ ⚠ และข้อความใต้ช่อง',
      en: 'The ⚠ glyph and a message under the box',
    ),
    build: (context) => _field(error: _errorText),
  ),
  AccessibilityState(
    name: const SampleText(th: 'คำเตือน', en: 'Warning'),
    cue: const SampleText(
      th: 'สัญลักษณ์ ⚠ และข้อความใต้ช่อง',
      en: 'The ⚠ glyph and a message under the box',
    ),
    build: (context) => _field(warning: _warningText),
  ),
  AccessibilityState(
    name: const SampleText(th: 'สำเร็จ', en: 'Success'),
    cue: const SampleText(
      th: 'สัญลักษณ์ ✓ และข้อความใต้ช่อง',
      en: 'The ✓ glyph and a message under the box',
    ),
    build: (context) => _field(success: _successText),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ปิดใช้งาน', en: 'Disabled'),
    cue: const SampleText(
      th: 'ช่องจางลงและโฟกัสไม่เข้า',
      en: 'A dimmed box that takes no focus',
    ),
    build: (context) => _field(disabled: true),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ถึงค่าต่ำสุด', en: 'At the minimum'),
    cue: const SampleText(
      th: 'ปุ่มลดจางลงและยังอยู่ในหน้าจอ',
      en: 'The decrease chip dims and stays visible',
    ),
    build: (context) => _field(value: 0, min: 0, max: 10),
  ),
];

/// The chips' only gesture is the press and hold.
const _holdAlternative = GestureAlternative(
  gesture: SampleText(
    th: 'กดปุ่มค้างเพื่อเปลี่ยนซ้ำ',
    en: 'Press and hold a chip',
  ),
  alternative: SampleText(
    th: 'กดปุ่มหนึ่งครั้ง หรือกดปุ่มลูกศรขึ้นลง เปลี่ยนทีละหนึ่งขั้น',
    en: 'a single press, or the Up and Down keys, steps once',
  ),
);

/// Both styles in every state, a bound at each end, decimals, and sizes.
Widget _variantsGrid() => VariantsGrid(
  sections: [
    for (final style in StratumFieldStyle.values)
      VariantSection(
        title: style.name,
        cells: [
          VariantCell(
            caption: 'hint',
            child: _field(style: style, helper: true),
          ),
          VariantCell(
            caption: 'hover and focus follow the pointer and Tab',
            child: _field(style: style, min: 0, max: 10),
          ),
          VariantCell(
            caption: 'loading',
            child: _field(style: style, isLoading: true),
          ),
          VariantCell(
            caption: 'error',
            child: _field(style: style, error: _errorText),
          ),
          VariantCell(
            caption: 'warning',
            child: _field(style: style, warning: _warningText),
          ),
          VariantCell(
            caption: 'success',
            child: _field(style: style, success: _successText),
          ),
          VariantCell(
            caption: 'disabled',
            child: _field(style: style, disabled: true),
          ),
        ],
      ),
    VariantSection(
      title: 'range',
      cells: [
        VariantCell(
          caption: 'at the minimum',
          child: _field(value: 0, min: 0, max: 10),
        ),
        VariantCell(
          caption: 'at the maximum',
          child: _field(value: 10, min: 0, max: 10),
        ),
        VariantCell(
          caption: 'a step of 0.5',
          child: _field(value: 1.5, step: 0.5),
        ),
      ],
    ),
    VariantSection(
      title: 'size',
      cells: [
        for (final size in [
          WidgetSize.large,
          WidgetSize.medium,
          WidgetSize.small,
        ])
          VariantCell(
            caption: size.name,
            child: _field(size: size),
          ),
        VariantCell(caption: 'width 200', child: _field(customWidth: 200)),
      ],
    ),
  ],
);

const _cartScenario = 'E-commerce: seats in a cart';
const _travelScenario = 'Travel: guests on a booking';
const _officeScenario = 'Office: copies to print';

const _cartTitle = SampleText(
  th: 'ตั๋วคอนเสิร์ต ฿1,200 ต่อที่นั่ง',
  en: 'Concert ticket, ฿1,200 a seat',
);
const _cartLine = SampleText(
  th: 'เลือกได้สูงสุด 6 ที่นั่งต่อคำสั่งซื้อ',
  en: 'Up to 6 seats per order',
);
const _cartLabel = SampleText(th: 'จำนวนที่นั่ง', en: 'Seats');
const _travelTitle = SampleText(
  th: 'ห้องพักริมทะเล เกาะเสม็ด',
  en: 'Seaside room, Koh Samet',
);
const _travelLine = SampleText(
  th: 'พักได้สูงสุด 4 คนต่อห้อง',
  en: 'Sleeps up to 4 guests',
);
const _travelLabel = SampleText(th: 'ผู้เข้าพัก', en: 'Guests');
const _officeTitle = SampleText(
  th: 'พิมพ์เอกสารประชุมไตรมาส',
  en: 'Print the quarterly meeting pack',
);
const _officeLine = SampleText(
  th: 'ชั้น 3 ห้องพิมพ์กลาง',
  en: 'Floor 3, shared print room',
);
const _officeLabel = SampleText(th: 'จำนวนชุด', en: 'Number of copies');

/// A scene: [title], a line of [context], then [field] under it.
Widget _scene(
  BuildContext context, {
  required SampleText title,
  required SampleText line,
  required Widget field,
}) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.sm,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [Text(title.of(context)), Text(line.of(context)), field],
);

/// The Playground's field, drawn from [args] at [value].
StratumNumberInput _playgroundField(
  BuildContext context,
  NumberInputKnobsArgs args, {
  required num value,
  required ValueChanged<num> onChanged,
}) => StratumNumberInput(
  value: value,
  onChanged: onChanged,
  min: args.min.build(context),
  max: args.max.build(context),
  step: args.step.valueOf(context),
  isLoading: args.isLoading,
  size: args.size,
  label: args.label.build(context),
  helperText: args.helperText.build(context),
  errorText: args.errorText.build(context),
  warningText: args.warningText.build(context),
  successText: args.successText.build(context),
  selectionActionsBuilder: args.selectionActionsBuilder.build(context),
  contextMenuBuilder: args.contextMenuBuilder.build(context),
  style: args.style,
  disabled: args.disabled,
  customWidth: args.customWidth.build(context),
  customHeight: args.customHeight.build(context),
);

/// The Playground's stage: a host that keeps the number the user steps or
/// types to until a knob changes `value`, so the chips and keys work as an
/// app's would, with the callback report line under it.
Widget _playgroundSetup(
  BuildContext context,
  Widget child,
  NumberInputKnobsArgs args,
) => playgroundSetup(
  context,
  _Controlled(
    initial: _within(
      args.value,
      args.min.build(context),
      args.max.build(context),
    ),
    builder: (context, value, onChanged) {
      final report = reportValue<num>(context, 'onChanged');
      return _playgroundField(
        context,
        args,
        value: value,
        onChanged: (next) {
          onChanged(next);
          report(next);
        },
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
    value: _within(
      args.value,
      args.min.build(context),
      args.max.build(context),
    ),
    onChanged: (_) {},
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => _variantsGrid(),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _area,
    states: _contrastStates,
    gestureAlternatives: const [_holdAlternative],
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(
      name: _cartScenario,
      scene: (context) => _scene(
        context,
        title: _cartTitle,
        line: _cartLine,
        field: _field(
          value: 2,
          min: 1,
          max: 6,
          label: _cartLabel,
          style: StratumFieldStyle.shaded,
          size: WidgetSize.medium,
        ),
      ),
    ),
    ExampleScenario(
      name: _travelScenario,
      scene: (context) => _scene(
        context,
        title: _travelTitle,
        line: _travelLine,
        field: _field(
          value: 2,
          min: 1,
          max: 4,
          label: _travelLabel,
          size: WidgetSize.large,
        ),
      ),
    ),
    ExampleScenario(
      name: _officeScenario,
      scene: (context) => _scene(
        context,
        title: _officeTitle,
        line: _officeLine,
        field: _field(
          value: 10,
          min: 1,
          label: _officeLabel,
          helper: true,
          size: WidgetSize.medium,
        ),
      ),
    ),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
