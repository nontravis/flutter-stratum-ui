import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/radio/left_radio.dart';
import 'package:flutter_stratum_ui/src/components/control/radio/radio_card.dart';
import 'package:flutter_stratum_ui/src/components/control/radio/radio_group.dart';
import 'package:flutter_stratum_ui/src/components/control/radio/radio_tile.dart';
import 'package:flutter_stratum_ui/src/components/control/radio/right_radio.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/callback_report.dart';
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
import 'radio_group_knobs.dart';

part 'radio_group.stories.g.dart';
part 'radio_group.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumRadioGroup<String>(
  groupValue: 'express',
  onChanged: (value) {},
  groupLabel: 'Shipping method',
  groupHelperText: 'Pick one',
  children: const [
    StratumLeftRadio<String>(value: 'express', label: 'Express shipping'),
    StratumLeftRadio<String>(value: 'standard', label: 'Standard shipping'),
  ],
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55596-48763',
  ),
  usage: _$usage,
  dos: [
    'Put the question in groupLabel in sentence case, such as "Shipping '
        'method": a screen reader reads it as the name of the group.',
    'Hold the pick in groupValue and update it in onChanged; every row '
        'below the group draws as picked while its value equals it.',
    'Use groupHelperText for a hint and groupErrorText for what is wrong '
        'with the group as a whole, such as no pick yet.',
    'Mix any radio rows of one value type in one group, at least two; each '
        'row takes the group\'s style and size unless it sets its own.',
  ],
  donts: [
    'Use it for one option alone; use a checkbox row instead.',
    'Use it when several answers may hold at once; use a checkbox group '
        'instead.',
    'Use it for settings that apply the moment they are switched; use a '
        'toggle group instead.',
    'Pass a null onChanged to hide a pick; a null onChanged reads every row '
        'as not enabled.',
  ],
  accessibility: [
    'A screen reader reads the group label as the name of the radio group, '
        'with the helper text, then the error text, as its hint, and then '
        'each radio inside it.',
    'Tab enters the group on the picked row, else the first enabled one, and '
        'leaves it in one stop; the arrow keys move the pick and Space picks '
        'the focused row.',
    'A disabled group, or one with a null onChanged, reads every row as not '
        'enabled and takes no input.',
    'The group wraps its texts at any text scale, and the group error draws '
        'a warning glyph beside its line, so nothing rests on color alone.',
  ],
);

const meta = Meta(StratumRadioGroup.new, argsType: RadioGroupKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Radio group',
  path: CatalogFolder.radio,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The three steps the Figma RadioGroup set draws.
const _groupSizes = [WidgetSize.small, WidgetSize.medium, WidgetSize.large];

/// The width a group gets in a story, a phone's content width.
const _groupWidth = 360.0;

const _groupLabelText = SampleText(
  th: 'ให้ติดต่อคุณทางไหน',
  en: 'How should we reach you?',
);
const _groupHelperText = SampleText(th: 'เลือกได้ข้อเดียว', en: 'Pick one');
const _groupErrorText = SampleText(
  th: 'เลือกวิธีติดต่อก่อนไปต่อ',
  en: 'Pick a way to continue',
);

/// One option a group row offers: the label, a line under it, and its icon.
typedef _Option = ({SampleText label, SampleText helper, IconData icon});

const _options = <_Option>[
  (
    label: SampleText(th: 'อีเมล', en: 'Email'),
    helper: SampleText(th: 'ใบเสร็จและข่าวสาร', en: 'Receipts and news'),
    icon: PhosphorIconsRegular.envelope,
  ),
  (
    label: SampleText(th: 'ข้อความ', en: 'Text message'),
    helper: SampleText(th: 'รหัสยืนยันเท่านั้น', en: 'Codes only'),
    icon: PhosphorIconsRegular.chatCircle,
  ),
  (
    label: SampleText(th: 'การแจ้งเตือนในแอป', en: 'Push notification'),
    helper: SampleText(th: 'เมื่อมีความคืบหน้า', en: 'When something changes'),
    icon: PhosphorIconsRegular.bell,
  ),
  (
    label: SampleText(th: 'โทรศัพท์', en: 'Phone call'),
    helper: SampleText(th: 'เฉพาะเรื่องด่วน', en: 'Urgent matters only'),
    icon: PhosphorIconsRegular.headset,
  ),
];

/// The group value the [index]th row reports on a pick.
String _valueOf(int index) => 'row $index';

Preset<String> _sample(SampleText text) =>
    Preset(text.en, (context) => text.of(context));

final _helpers = <Preset<String>>[
  const Preset.none(),
  _sample(_groupHelperText),
];
final _errors = <Preset<String>>[const Preset.none(), _sample(_groupErrorText)];

/// `None`, then one preset per row of the default mix that picks it.
final _picks = <Preset<String>>[
  const Preset.none(),
  for (var i = 0; i < _options.length; i++)
    Preset('Row ${i + 1}', (context) => _valueOf(i)),
];

/// A fresh set of knobs: one per constructor param, in constructor order.
RadioGroupKnobsArgs _knobs() => RadioGroupKnobsArgs(
  groupValue: presetKnob('groupValue', _picks),
  groupHelperText: presetKnob('groupHelperText', _helpers),
  groupErrorText: presetKnob('groupErrorText', _errors),
  size: NullableEnumArg<WidgetSize>(null, name: 'size', values: _groupSizes),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
RadioGroupKnobsArgs _fixedKnobs() => RadioGroupKnobsArgs.fixed(
  groupValue: _picks.first,
  groupHelperText: _helpers.first,
  groupErrorText: _errors.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumRadioGroup<String> _frameChild(
  BuildContext context,
  RadioGroupKnobsArgs args,
) => StratumRadioGroup<String>(
  groupValue: null,
  onChanged: null,
  groupLabel: 'How should we reach you?',
  children: const <Widget>[],
);

/// Gives [child] the width of a phone's content, as a group fills its parent.
Widget _inRow(Widget child) => ContainerLayout(
  style: WidgetStyle(width: _groupWidth),
  child: child,
);

/// The [index]th row of a mix that cycles left, right, card, and tile rows,
/// each offering the option at the same index.
Widget _row(BuildContext context, int index) {
  final option = _options[index % _options.length];
  final value = _valueOf(index);
  return switch (index % 4) {
    0 => StratumLeftRadio<String>(
      value: value,
      label: option.label.of(context),
      helperText: option.helper.of(context),
    ),
    1 => StratumRightRadio<String>(
      value: value,
      label: option.label.of(context),
    ),
    2 => StratumRadioCard<String>(
      value: value,
      label: option.label.of(context),
      helperText: option.helper.of(context),
      icon: Icon(option.icon),
    ),
    _ => StratumRadioTile<String>(
      value: value,
      label: option.label.of(context),
      icon: Icon(option.icon),
    ),
  };
}

/// [count] rows of the mix.
List<Widget> _rows(BuildContext context, int count) => [
  for (var i = 0; i < count; i++) _row(context, i),
];

/// Holds the pick a story's group shows and sets it on each change, so the
/// group answers a tap; a new [initial] under a new key starts it again.
class _Live extends StatefulWidget {
  const _Live({
    super.key,
    required this.initial,
    this.onChanged,
    required this.builder,
  });

  final String? initial;
  final ValueChanged<String?>? onChanged;
  final Widget Function(
    BuildContext context,
    String? pick,
    ValueChanged<String?> set,
  )
  builder;

  @override
  State<_Live> createState() => _LiveState();
}

class _LiveState extends State<_Live> {
  late String? _pick = widget.initial;

  @override
  Widget build(BuildContext context) => widget.builder(context, _pick, (next) {
    widget.onChanged?.call(next);
    setState(() => _pick = next);
  });
}

/// The group with two rows, the first picked: the Accessibility scenarios'
/// component.
Widget _group(BuildContext context) => _Live(
  initial: _valueOf(0),
  builder: (context, pick, set) => _inRow(
    StratumRadioGroup<String>(
      groupValue: pick,
      onChanged: set,
      groupLabel: _groupLabelText.of(context),
      groupHelperText: _groupHelperText.of(context),
      children: _rows(context, 2),
    ),
  ),
);

/// The looks the High contrast scenario names, with the cue that carries each
/// beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'มีข้อผิดพลาด', en: 'Error'),
    cue: const SampleText(
      th: 'ข้อความข้อผิดพลาดพร้อมสัญลักษณ์เตือน',
      en: 'The error line with a warning glyph',
    ),
    build: (context) => _inRow(
      StratumRadioGroup<String>(
        groupValue: null,
        onChanged: (_) {},
        groupLabel: _groupLabelText.of(context),
        groupErrorText: _groupErrorText.of(context),
        children: _rows(context, 3),
      ),
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ปิดใช้งาน', en: 'Disabled'),
    cue: const SampleText(
      th: 'สีจางของทุกแถวและไม่มีวงโฟกัส',
      en: 'Faded rows and no focus ring',
    ),
    build: (context) => _inRow(
      StratumRadioGroup<String>(
        groupValue: _valueOf(0),
        onChanged: (_) {},
        groupLabel: _groupLabelText.of(context),
        disabled: true,
        children: _rows(context, 3),
      ),
    ),
  ),
];

final _changeTrigger = MotionTrigger(
  label: const SampleText(th: 'กดที่แถวแรก', en: 'Press the first row'),
  build: (context, triggered) => _inRow(
    StratumRadioGroup<String>(
      groupValue: triggered ? _valueOf(0) : null,
      onChanged: (_) {},
      groupLabel: _groupLabelText.of(context),
      children: _rows(context, 2),
    ),
  ),
);

/// The group texts one Variants section draws, with the caption beside each.
typedef _Texts = ({String name, bool helper, bool error});

const _texts = <_Texts>[
  (name: 'label only', helper: false, error: false),
  (name: 'helper text', helper: true, error: false),
  (name: 'error text', helper: false, error: true),
  (name: 'helper and error text', helper: true, error: true),
];

/// One group cell: four mixed rows, the first picked, under the chosen texts,
/// look, and size.
Widget _groupCell(
  BuildContext context, {
  bool helper = false,
  bool error = false,
  StratumFieldStyle? style,
  WidgetSize? size,
  bool disabled = false,
  bool readOnly = false,
}) => _inRow(
  StratumRadioGroup<String>(
    groupValue: _valueOf(0),
    onChanged: readOnly ? null : (_) {},
    groupLabel: _groupLabelText.of(context),
    groupHelperText: helper ? _groupHelperText.of(context) : null,
    groupErrorText: error ? _groupErrorText.of(context) : null,
    style: style,
    size: size,
    disabled: disabled,
    children: _rows(context, 4),
  ),
);

/// Per style, one section of the group texts, one of the sizes, and one of
/// the disabled and read-only groups.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    for (final style in StratumFieldStyle.values) ...[
      VariantSection(
        title: '${style.name} texts',
        cells: [
          for (final texts in _texts)
            VariantCell(
              caption: texts.name,
              child: _groupCell(
                context,
                helper: texts.helper,
                error: texts.error,
                style: style,
              ),
            ),
        ],
      ),
      VariantSection(
        title: '${style.name} sizes',
        cells: [
          for (final size in _groupSizes)
            VariantCell(
              caption: size.name,
              child: _groupCell(
                context,
                helper: true,
                style: style,
                size: size,
              ),
            ),
        ],
      ),
      VariantSection(
        title: '${style.name} disabled',
        cells: [
          VariantCell(
            caption: 'disabled',
            child: _groupCell(
              context,
              helper: true,
              style: style,
              disabled: true,
            ),
          ),
          VariantCell(
            caption: 'read-only',
            child: _groupCell(
              context,
              helper: true,
              style: style,
              readOnly: true,
            ),
          ),
        ],
      ),
    ],
  ],
);

/// The Playground's group, drawn from [args] at [pick].
StratumRadioGroup<String> _playgroundField(
  BuildContext context,
  RadioGroupKnobsArgs args, {
  required String? pick,
  required ValueChanged<String?>? onChanged,
}) => StratumRadioGroup<String>(
  groupValue: pick,
  onChanged: onChanged,
  groupLabel: args.groupLabel,
  groupHelperText: args.groupHelperText.build(context),
  groupErrorText: args.groupErrorText.build(context),
  style: args.style,
  size: args.size,
  disabled: args.disabled,
  children: _rows(context, args.children),
);

/// The Playground's stage: a host that keeps the pick the user makes until a
/// knob changes `groupValue`, with the callback report line under it.
Widget _playgroundSetup(
  BuildContext context,
  Widget child,
  RadioGroupKnobsArgs args,
) => playgroundSetup(
  context,
  Builder(
    builder: (context) {
      final initial = args.groupValue.build(context);
      return _Live(
        key: ValueKey(initial),
        initial: initial,
        onChanged: reportValue<String?>(context, 'onChanged'),
        builder: (context, pick, set) =>
            _inRow(_playgroundField(context, args, pick: pick, onChanged: set)),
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
    pick: args.groupValue.build(context),
    onChanged: (_) {},
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _group,
    motionTrigger: _changeTrigger,
    states: _contrastStates,
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _placeLabel = SampleText(th: 'ประเภทที่พัก', en: 'Type of place');
const _selectOnlyOne = SampleText(
  th: 'เลือกได้เพียงหนึ่งตัวเลือก',
  en: 'Select only one option',
);
const _entirePlaceLabel = SampleText(th: 'ทั้งหลัง', en: 'Entire place');
const _entirePlaceHelper = SampleText(
  th: 'ที่พักทั้งหลังสำหรับคุณคนเดียว',
  en: 'A place all to yourself',
);
const _sharedRoomLabel = SampleText(th: 'ห้องรวม', en: 'Shared room');
const _sharedRoomHelper = SampleText(
  th: 'พื้นที่นอนและพื้นที่ส่วนกลางที่อาจใช้ร่วมกับผู้อื่น',
  en: 'A sleeping space and common areas that may be shared with others',
);
const _privateRoomLabel = SampleText(th: 'ห้องส่วนตัว', en: 'Private room');
const _privateRoomHelper = SampleText(
  th: 'ห้องของคุณเองในบ้านหรือโรงแรม พร้อมพื้นที่ส่วนกลางบางส่วน',
  en: 'Your own room in a home or a hotel, plus some shared common spaces',
);
const _speedLabel = SampleText(th: 'ความเร็วในการจัดส่ง', en: 'Delivery speed');
const _speedError = SampleText(
  th: 'เลือกความเร็วในการจัดส่ง',
  en: 'Choose a delivery speed',
);
const _standardLabel = SampleText(th: 'มาตรฐาน', en: 'Standard');
const _expressLabel = SampleText(th: 'ด่วน', en: 'Express');
const _sameDayLabel = SampleText(th: 'ภายในวันเดียวกัน', en: 'Same day');
const _paymentLabel = SampleText(th: 'วิธีชำระเงิน', en: 'Payment method');
const _paymentHelper = SampleText(
  th: 'ล็อกไว้ขณะกำลังชำระเงิน',
  en: 'Locked while your payment is processing',
);
const _cardLabel = SampleText(
  th: 'บัตรลงท้ายด้วย 4242',
  en: 'Card ending in 4242',
);
const _paypalLabel = SampleText(th: 'PayPal', en: 'PayPal');
const _bankLabel = SampleText(th: 'โอนผ่านธนาคาร', en: 'Bank transfer');

const _figmaWidth = 280.0;

Widget _radioRow(
  BuildContext context,
  String value,
  SampleText label, {
  SampleText? helper,
}) => StratumLeftRadio<String>(
  value: value,
  label: label.of(context),
  helperText: helper?.of(context),
);

final List<GalleryExample> _figmaExamples = [
  (
    caption: 'Type of place',
    build: (context) => SizedBox(
      width: _figmaWidth,
      child: _Live(
        initial: 'shared',
        builder: (context, pick, set) => StratumRadioGroup<String>(
          groupValue: pick,
          onChanged: set,
          size: WidgetSize.large,
          groupLabel: _placeLabel.of(context),
          groupHelperText: _selectOnlyOne.of(context),
          children: [
            _radioRow(
              context,
              'entire',
              _entirePlaceLabel,
              helper: _entirePlaceHelper,
            ),
            _radioRow(
              context,
              'shared',
              _sharedRoomLabel,
              helper: _sharedRoomHelper,
            ),
            _radioRow(
              context,
              'private',
              _privateRoomLabel,
              helper: _privateRoomHelper,
            ),
          ],
        ),
      ),
    ),
  ),
  (
    caption: 'Delivery speed, nothing picked',
    build: (context) => SizedBox(
      width: _figmaWidth,
      child: _Live(
        initial: null,
        builder: (context, pick, set) => StratumRadioGroup<String>(
          groupValue: pick,
          onChanged: set,
          size: WidgetSize.large,
          groupLabel: _speedLabel.of(context),
          groupErrorText: _speedError.of(context),
          children: [
            _radioRow(context, 'standard', _standardLabel),
            _radioRow(context, 'express', _expressLabel),
            _radioRow(context, 'same day', _sameDayLabel),
          ],
        ),
      ),
    ),
  ),
  (
    caption: 'Payment method, locked',
    build: (context) => SizedBox(
      width: _figmaWidth,
      child: _Live(
        initial: 'card',
        builder: (context, pick, set) => StratumRadioGroup<String>(
          groupValue: pick,
          onChanged: set,
          size: WidgetSize.large,
          groupLabel: _paymentLabel.of(context),
          groupHelperText: _paymentHelper.of(context),
          disabled: true,
          children: [
            _radioRow(context, 'card', _cardLabel),
            _radioRow(context, 'paypal', _paypalLabel),
            _radioRow(context, 'bank', _bankLabel),
          ],
        ),
      ),
    ),
  ),
];

final $Example = _Story(
  scenarios: [ExampleGalleryScenario(examples: _figmaExamples)],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
