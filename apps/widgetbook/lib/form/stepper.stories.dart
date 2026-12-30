import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/form/stepper/stepper.dart';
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
import 'select_tooltip_editor_knobs.dart';
import 'stepper_knobs.dart';

part 'stepper.stories.g.dart';
part 'stepper.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumStepper(
  value: 2,
  min: 1,
  max: 10,
  unit: 'guests',
  onChanged: (value) {},
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=915-12623',
  ),
  usage: _$usage,
  dos: [
    'Pass label, the name of what it changes, so a screen reader names the '
        'value and both buttons by it.',
    'Name what it counts with unit, such as "guests", so the buttons read '
        '"Increase guests" and the value reads "3 guests".',
    'Start it at the most common value, not always zero.',
    'Set min, max, and step to what the app accepts; at a bound only the '
        'button for that direction dims.',
    'Pass onRemovePressed in a cart row, so the minus becomes the trash at '
        'the lowest count.',
  ],
  donts: [
    'Use it when the range is wide or the number is mostly typed; use the '
        'number input.',
    'Use it to show progress through steps.',
    'Draw a label of its own; it draws none, so name the target on the page '
        'around it.',
  ],
  accessibility: [
    'A screen reader reads the number as a text field with the number and '
        'the unit, and the number an increase or a decrease would give; a '
        'click on the number places the caret for typing.',
    'The buttons read "Increase guests" and "Decrease guests"; the trash '
        'reads "Remove guests", never a decrease.',
    'Tab reaches the stepper as one stop and the buttons take none; Up and '
        'Down step by one step, Left and Right move the caret, Home and End '
        'jump to the bounds, and Page Up and Page Down step ten times.',
    'At a bound the matching button dims, stays visible, and reads '
        'unavailable; holding a button repeats its step.',
    'A status message is announced when it appears and carries a glyph '
        'beside its text.',
  ],
);

const meta = Meta(StratumStepper.new, argsType: StepperKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Stepper',
  path: CatalogSection.form.label,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

const _unitText = SampleText(th: 'คน', en: 'guests');
const _labelText = SampleText(th: 'ผู้ใหญ่', en: 'Adults');
const _errorText = SampleText(
  th: 'เกินจำนวนที่ห้องรับได้',
  en: 'Over what the room sleeps',
);
const _warningText = SampleText(th: 'ใกล้เต็มแล้ว', en: 'Almost full');
const _successText = SampleText(
  th: 'จำนวนนี้ยืนยันแล้ว',
  en: 'This number is confirmed',
);

Preset<String> _sample(SampleText text) =>
    Preset(text.en, (context) => text.of(context));

final _units = <Preset<String>>[_sample(_unitText), const Preset.none()];
final _labels = <Preset<String>>[const Preset.none(), _sample(_labelText)];
final _errors = <Preset<String>>[const Preset.none(), _sample(_errorText)];
final _warnings = <Preset<String>>[const Preset.none(), _sample(_warningText)];
final _successes = <Preset<String>>[const Preset.none(), _sample(_successText)];

num _within(num value, num? min, num? max) {
  var result = value;
  if (min != null && result < min) result = min;
  if (max != null && result > max) result = max;
  return result;
}

/// Keeps the number a stepper shows, as an app does, and hands it to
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

/// A stepper that starts at [value], counting [unit].
Widget _counter({
  num value = 3,
  num? min,
  num? max,
  num step = 1,
  SampleText unit = _unitText,
  bool deletable = false,
  WidgetSize? size,
  StratumFieldStyle style = StratumFieldStyle.outline,
  bool disabled = false,
  SampleText? error,
  SampleText? warning,
  SampleText? success,
  double? customWidth,
  double? customHeight,
}) => _Controlled(
  initial: value,
  builder: (context, current, onChanged) => StratumStepper(
    value: current,
    onChanged: onChanged,
    min: min,
    max: max,
    step: step,
    unit: unit.of(context),
    onRemovePressed: deletable ? () {} : null,
    size: size,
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
StepperKnobsArgs _knobs() => StepperKnobsArgs(
  min: presetKnob('min', stepperMinPresets),
  max: presetKnob('max', stepperMaxPresets),
  step: requiredPresetKnob('step', stepperStepPresets),
  unit: presetKnob('unit', _units),
  label: presetKnob('label', _labels),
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
  customWidth: presetKnob('customWidth', stepperCustomWidthPresets),
  customHeight: presetKnob('customHeight', stepperCustomHeightPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
StepperKnobsArgs _fixedKnobs() => StepperKnobsArgs.fixed(
  min: stepperMinPresets.first,
  max: stepperMaxPresets.first,
  step: stepperStepPresets.first,
  unit: _units.first,
  label: _labels.first,
  errorText: _errors.first,
  warningText: _warnings.first,
  successText: _successes.first,
  selectionActionsBuilder: selectionActionsBuilderPresets.first,
  contextMenuBuilder: contextMenuBuilderPresets.first,
  customWidth: stepperCustomWidthPresets.first,
  customHeight: stepperCustomHeightPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumStepper _frameChild(BuildContext context, StepperKnobsArgs args) =>
    const StratumStepper(value: 3);

/// The stepper at its defaults, the Accessibility scenarios' component.
Widget _area(BuildContext context) => _counter(min: 0, max: 10);

final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'ข้อผิดพลาด', en: 'Error'),
    cue: const SampleText(
      th: 'สัญลักษณ์ ⚠ และข้อความใต้กล่อง',
      en: 'The ⚠ glyph and a message under the box',
    ),
    build: (context) => _counter(error: _errorText),
  ),
  AccessibilityState(
    name: const SampleText(th: 'คำเตือน', en: 'Warning'),
    cue: const SampleText(
      th: 'สัญลักษณ์ ⚠ และข้อความใต้กล่อง',
      en: 'The ⚠ glyph and a message under the box',
    ),
    build: (context) => _counter(warning: _warningText),
  ),
  AccessibilityState(
    name: const SampleText(th: 'สำเร็จ', en: 'Success'),
    cue: const SampleText(
      th: 'สัญลักษณ์ ✓ และข้อความใต้กล่อง',
      en: 'The ✓ glyph and a message under the box',
    ),
    build: (context) => _counter(success: _successText),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ปิดใช้งาน', en: 'Disabled'),
    cue: const SampleText(
      th: 'กล่องจางลงและโฟกัสไม่เข้า',
      en: 'A dimmed box that takes no focus',
    ),
    build: (context) => _counter(disabled: true),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ถึงค่าต่ำสุด', en: 'At the minimum'),
    cue: const SampleText(
      th: 'ปุ่มลบจางลงและยังอยู่ในหน้าจอ',
      en: 'The minus button dims and stays visible',
    ),
    build: (context) => _counter(value: 0, min: 0, max: 10),
  ),
  AccessibilityState(
    name: const SampleText(th: 'โหมดลบ', en: 'Delete mode'),
    cue: const SampleText(
      th: 'ปุ่มถังขยะแทนปุ่มลบ ที่ค่าต่ำสุด',
      en: 'A trash glyph in place of the minus at the minimum',
    ),
    build: (context) => _counter(value: 1, min: 1, deletable: true),
  ),
];

/// The buttons' only gesture is the press and hold.
const _holdAlternative = GestureAlternative(
  gesture: SampleText(
    th: 'กดปุ่มค้างเพื่อเปลี่ยนซ้ำ',
    en: 'Press and hold a button',
  ),
  alternative: SampleText(
    th: 'กดปุ่มหนึ่งครั้ง หรือกดปุ่มลูกศรขึ้นลง เปลี่ยนทีละหนึ่งขั้น',
    en: 'a single press, or the Up and Down keys, steps once',
  ),
);

/// Both styles in every state, a bound at each end, delete mode, and sizes.
Widget _variantsGrid() => VariantsGrid(
  sections: [
    for (final style in StratumFieldStyle.values)
      VariantSection(
        title: style.name,
        cells: [
          VariantCell(
            caption: 'hover and focus follow the pointer and Tab',
            child: _counter(style: style, min: 0, max: 10),
          ),
          VariantCell(
            caption: 'error',
            child: _counter(style: style, error: _errorText),
          ),
          VariantCell(
            caption: 'warning',
            child: _counter(style: style, warning: _warningText),
          ),
          VariantCell(
            caption: 'success',
            child: _counter(style: style, success: _successText),
          ),
          VariantCell(
            caption: 'disabled',
            child: _counter(style: style, disabled: true),
          ),
          VariantCell(
            caption: 'delete mode at the minimum',
            child: _counter(style: style, value: 1, min: 1, deletable: true),
          ),
        ],
      ),
    VariantSection(
      title: 'range',
      cells: [
        VariantCell(
          caption: 'at the minimum',
          child: _counter(value: 0, min: 0, max: 10),
        ),
        VariantCell(
          caption: 'at the maximum',
          child: _counter(value: 10, min: 0, max: 10),
        ),
        VariantCell(
          caption: 'a step of 0.5',
          child: _counter(value: 1.5, step: 0.5),
        ),
        VariantCell(
          caption: 'a long number widens the box',
          child: _counter(value: 1000000000),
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
            child: _counter(size: size),
          ),
        VariantCell(caption: 'width 240', child: _counter(customWidth: 240)),
      ],
    ),
  ],
);

const _cartScenario = 'E-commerce: quantity in a cart row';
const _travelScenario = 'Travel: guests on a booking';
const _officeScenario = 'Office: nights in a room booking';

const _cartTitle = SampleText(
  th: 'เสื้อยืดผ้าฝ้าย ฿390',
  en: 'Cotton t-shirt, ฿390',
);
const _cartLine = SampleText(
  th: 'ลดจนเหลือ 0 เพื่อเอาออกจากตะกร้า',
  en: 'Step down from 1 to remove it from the cart',
);
const _cartUnit = SampleText(th: 'ชิ้น', en: 'items');
const _travelTitle = SampleText(
  th: 'ห้องพักริมทะเล เกาะเสม็ด',
  en: 'Seaside room, Koh Samet',
);
const _travelLine = SampleText(
  th: 'พักได้สูงสุด 4 คนต่อห้อง',
  en: 'Sleeps up to 4 guests',
);
const _travelUnit = SampleText(th: 'คน', en: 'guests');
const _officeTitle = SampleText(
  th: 'ห้องประชุมใหญ่ ชั้น 3',
  en: 'Large meeting room, floor 3',
);
const _officeLine = SampleText(
  th: 'จองได้ตั้งแต่ 1 ถึง 14 คืน',
  en: 'Book 1 to 14 nights',
);
const _officeUnit = SampleText(th: 'คืน', en: 'nights');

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

/// The Playground's stepper, drawn from [args] at [value].
StratumStepper _playgroundField(
  BuildContext context,
  StepperKnobsArgs args, {
  required num value,
  required ValueChanged<num> onChanged,
  required VoidCallback onRemovePressed,
}) => StratumStepper(
  value: value,
  onChanged: onChanged,
  min: args.min.build(context),
  max: args.max.build(context),
  step: args.step.valueOf(context),
  unit: args.unit.build(context),
  label: args.label.build(context),
  onRemovePressed: args.removable ? onRemovePressed : null,
  size: args.size,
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

/// The Playground's stage: a host that keeps the number the user steps to
/// until a knob changes `value`, so the buttons and keys work as an app's
/// would, with the callback report line under it.
Widget _playgroundSetup(
  BuildContext context,
  Widget child,
  StepperKnobsArgs args,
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
      final reportRemove = reportCallback(context, 'onRemovePressed');
      return _playgroundField(
        context,
        args,
        value: value,
        onChanged: (next) {
          onChanged(next);
          report(next);
        },
        onRemovePressed: reportRemove,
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
    onRemovePressed: () {},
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
        field: _counter(
          value: 1,
          min: 1,
          unit: _cartUnit,
          deletable: true,
          style: StratumFieldStyle.shaded,
          size: WidgetSize.small,
        ),
      ),
    ),
    ExampleScenario(
      name: _travelScenario,
      scene: (context) => _scene(
        context,
        title: _travelTitle,
        line: _travelLine,
        field: _counter(
          value: 2,
          min: 1,
          max: 4,
          unit: _travelUnit,
          size: WidgetSize.medium,
        ),
      ),
    ),
    ExampleScenario(
      name: _officeScenario,
      scene: (context) => _scene(
        context,
        title: _officeTitle,
        line: _officeLine,
        field: _counter(
          value: 3,
          min: 1,
          max: 14,
          unit: _officeUnit,
          size: WidgetSize.large,
        ),
      ),
    ),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
