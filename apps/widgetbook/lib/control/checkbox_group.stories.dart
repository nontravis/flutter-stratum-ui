import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/checkbox/checkbox_card.dart';
import 'package:flutter_stratum_ui/src/components/control/checkbox/checkbox_group.dart';
import 'package:flutter_stratum_ui/src/components/control/checkbox/checkbox_tile.dart';
import 'package:flutter_stratum_ui/src/components/control/checkbox/left_checkbox.dart';
import 'package:flutter_stratum_ui/src/components/control/checkbox/right_checkbox.dart';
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
import 'checkbox_group_knobs.dart';

part 'checkbox_group.stories.g.dart';
part 'checkbox_group.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumCheckboxGroup(
  groupLabel: 'How should we reach you?',
  groupHelperText: 'Select all that apply',
  children: [
    StratumLeftCheckbox(value: true, label: 'Email', onChanged: (value) {}),
    StratumLeftCheckbox(
      value: false,
      label: 'Text message',
      onChanged: (value) {},
    ),
  ],
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55593-33874',
  ),
  usage: _$usage,
  dos: [
    'Put the question in groupLabel in sentence case, such as "How should we '
        'reach you?": a screen reader reads it as the name of the group.',
    'Use groupHelperText for a hint such as "Select all that apply" and '
        'groupErrorText for what is wrong with the group as a whole.',
    'Mix any checkbox rows in one group; each row keeps its own value and '
        'callback, and takes the group\'s style and size unless it sets its '
        'own.',
    'Set disabled on the group to disable every row at once.',
  ],
  donts: [
    'Use it for one option alone; use a checkbox row instead.',
    'Use it when only one option may be picked; use a radio group instead.',
    'Use it for settings that apply the moment they are switched; use a '
        'toggle group instead.',
    'Put the group error on a row; the group error leaves each row\'s own '
        'look as it is, so mark a row with its own errorText.',
  ],
  accessibility: [
    'A screen reader reads the group label as the name of the group, with '
        'the helper text, then the error text, as its hint, and then each '
        'row inside it.',
    'The group takes no Tab stop of its own: Tab reaches each enabled row in '
        'turn, and Space or Enter ticks the focused one.',
    'A disabled group reads every row as not enabled and takes no input.',
    'The group wraps its texts at any text scale, and the group error draws '
        'a warning glyph beside its line, so nothing rests on color alone.',
  ],
);

const meta = Meta(StratumCheckboxGroup.new, argsType: CheckboxGroupKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Checkbox group',
  path: CatalogFolder.checkbox,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The three steps the Figma CheckboxGroup set draws.
const _groupSizes = [WidgetSize.small, WidgetSize.medium, WidgetSize.large];

/// The width a group gets in a story, a phone's content width.
const _groupWidth = 360.0;

const _groupLabelText = SampleText(
  th: 'ให้ติดต่อคุณทางไหน',
  en: 'How should we reach you?',
);
const _groupHelperText = SampleText(
  th: 'เลือกได้หลายข้อ',
  en: 'Select all that apply',
);
const _groupErrorText = SampleText(
  th: 'เลือกอย่างน้อยหนึ่งวิธี',
  en: 'Pick at least one way',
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

Preset<String> _sample(SampleText text) =>
    Preset(text.en, (context) => text.of(context));

final _helpers = <Preset<String>>[
  const Preset.none(),
  _sample(_groupHelperText),
];
final _errors = <Preset<String>>[const Preset.none(), _sample(_groupErrorText)];

/// A fresh set of knobs: one per constructor param, in constructor order.
CheckboxGroupKnobsArgs _knobs() => CheckboxGroupKnobsArgs(
  groupHelperText: presetKnob('groupHelperText', _helpers),
  groupErrorText: presetKnob('groupErrorText', _errors),
  size: NullableEnumArg<WidgetSize>(null, name: 'size', values: _groupSizes),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
CheckboxGroupKnobsArgs _fixedKnobs() => CheckboxGroupKnobsArgs.fixed(
  groupHelperText: _helpers.first,
  groupErrorText: _errors.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumCheckboxGroup _frameChild(
  BuildContext context,
  CheckboxGroupKnobsArgs args,
) => const StratumCheckboxGroup(
  groupLabel: 'How should we reach you?',
  children: <Widget>[],
);

/// Gives [child] the width of a phone's content, as a group fills its parent.
Widget _inRow(Widget child) => ContainerLayout(
  style: WidgetStyle(width: _groupWidth),
  child: child,
);

/// Holds the value a row shows and sets it on each change, so a story's row
/// answers a tap.
class _Live extends StatefulWidget {
  const _Live({super.key, required this.initial, required this.builder});

  final bool initial;
  final Widget Function(
    BuildContext context,
    bool value,
    ValueChanged<bool> set,
  )
  builder;

  @override
  State<_Live> createState() => _LiveState();
}

class _LiveState extends State<_Live> {
  late bool _value = widget.initial;

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _value, (next) => setState(() => _value = next));
}

/// The [index]th row of a mix that cycles left, right, card, and tile rows,
/// each offering the option at the same index.
Widget _row(
  BuildContext context,
  int index, {
  required bool value,
  required ValueChanged<bool>? onChanged,
}) {
  final option = _options[index % _options.length];
  return switch (index % 4) {
    0 => StratumLeftCheckbox(
      value: value,
      label: option.label.of(context),
      helperText: option.helper.of(context),
      onChanged: onChanged == null ? null : (next) => onChanged(next ?? false),
    ),
    1 => StratumRightCheckbox(
      value: value,
      label: option.label.of(context),
      onChanged: onChanged == null ? null : (next) => onChanged(next ?? false),
    ),
    2 => StratumCheckboxCard(
      value: value,
      label: option.label.of(context),
      helperText: option.helper.of(context),
      icon: Icon(option.icon),
      onChanged: onChanged,
    ),
    _ => StratumCheckboxTile(
      value: value,
      label: option.label.of(context),
      icon: Icon(option.icon),
      onChanged: onChanged,
    ),
  };
}

/// [count] rows of the mix, each holding its own value.
List<Widget> _liveRows(
  BuildContext context,
  int count, {
  ValueChanged<bool>? report,
}) => [
  for (var i = 0; i < count; i++)
    _Live(
      key: ValueKey(i),
      initial: i == 0,
      builder: (context, value, set) => _row(
        context,
        i,
        value: value,
        onChanged: (next) {
          report?.call(next);
          set(next);
        },
      ),
    ),
];

/// [count] rows of the mix that answer no input, for a cell that only draws.
List<Widget> _staticRows(BuildContext context, int count) => [
  for (var i = 0; i < count; i++)
    _row(context, i, value: i == 0, onChanged: (_) {}),
];

/// The group with two rows, the Accessibility scenarios' component.
Widget _group(BuildContext context) => _inRow(
  StratumCheckboxGroup(
    groupLabel: _groupLabelText.of(context),
    groupHelperText: _groupHelperText.of(context),
    children: _liveRows(context, 2),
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
      StratumCheckboxGroup(
        groupLabel: _groupLabelText.of(context),
        groupErrorText: _groupErrorText.of(context),
        children: _staticRows(context, 3),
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
      StratumCheckboxGroup(
        groupLabel: _groupLabelText.of(context),
        disabled: true,
        children: _staticRows(context, 3),
      ),
    ),
  ),
];

final _changeTrigger = MotionTrigger(
  label: const SampleText(th: 'กดที่แถวแรก', en: 'Press the first row'),
  build: (context, triggered) => _inRow(
    StratumCheckboxGroup(
      groupLabel: _groupLabelText.of(context),
      children: [
        _row(context, 0, value: triggered, onChanged: (_) {}),
        _row(context, 1, value: false, onChanged: (_) {}),
      ],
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

/// One group cell: four mixed rows under the chosen texts, look, and size.
Widget _groupCell(
  BuildContext context, {
  bool helper = false,
  bool error = false,
  StratumFieldStyle? style,
  WidgetSize? size,
  bool disabled = false,
}) => _inRow(
  StratumCheckboxGroup(
    groupLabel: _groupLabelText.of(context),
    groupHelperText: helper ? _groupHelperText.of(context) : null,
    groupErrorText: error ? _groupErrorText.of(context) : null,
    style: style,
    size: size,
    disabled: disabled,
    children: _staticRows(context, 4),
  ),
);

/// Per style, one section of the group texts, one of the sizes, and one of the
/// disabled group.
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
        ],
      ),
    ],
  ],
);

/// The Playground's group, drawn from [args] with [rows] rows.
StratumCheckboxGroup _playgroundField(
  BuildContext context,
  CheckboxGroupKnobsArgs args, {
  required List<Widget> rows,
}) => StratumCheckboxGroup(
  groupLabel: args.groupLabel,
  groupHelperText: args.groupHelperText.build(context),
  groupErrorText: args.groupErrorText.build(context),
  style: args.style,
  size: args.size,
  disabled: args.disabled,
  children: rows,
);

/// The Playground's stage: rows that keep the value the user ticks, with the
/// callback report line under the group.
Widget _playgroundSetup(
  BuildContext context,
  Widget child,
  CheckboxGroupKnobsArgs args,
) => playgroundSetup(
  context,
  Builder(
    builder: (context) => _inRow(
      _playgroundField(
        context,
        args,
        rows: _liveRows(
          context,
          args.children,
          report: reportValue<bool>(context, 'onChanged'),
        ),
      ),
    ),
  ),
  args,
);

final $Playground = _Story(
  args: _knobs(),
  setup: _playgroundSetup,
  builder: (context, args) => _playgroundField(
    context,
    args,
    rows: _staticRows(context, args.children),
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
const _selectAtLeastOne = SampleText(
  th: 'เลือกอย่างน้อยหนึ่งข้อ',
  en: 'Select at least one',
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
const _dietLabel = SampleText(th: 'ความต้องการด้านอาหาร', en: 'Dietary needs');
const _vegetarianLabel = SampleText(th: 'มังสวิรัติ', en: 'Vegetarian');
const _veganLabel = SampleText(th: 'วีแกน', en: 'Vegan');
const _glutenFreeLabel = SampleText(th: 'ปราศจากกลูเตน', en: 'Gluten-free');
const _addOnsLabel = SampleText(th: 'ส่วนเสริม', en: 'Add-ons');
const _addOnsHelper = SampleText(
  th: 'ล็อกไว้ขณะกำลังเปลี่ยนแผน',
  en: 'Locked while your plan is changing',
);
const _storageLabel = SampleText(
  th: 'พื้นที่เก็บข้อมูลเพิ่ม',
  en: 'Extra storage',
);
const _supportLabel = SampleText(
  th: 'บริการช่วยเหลือเร่งด่วน',
  en: 'Priority support',
);
const _backupsLabel = SampleText(th: 'สำรองข้อมูลรายวัน', en: 'Daily backups');

const _figmaWidth = 280.0;

Widget _liveRow(SampleText label, {SampleText? helper, bool ticked = false}) =>
    _Live(
      initial: ticked,
      builder: (context, value, set) => StratumLeftCheckbox(
        value: value,
        label: label.of(context),
        helperText: helper?.of(context),
        onChanged: (next) => set(next ?? false),
      ),
    );

Widget _lockedRow(
  BuildContext context,
  SampleText label, {
  bool ticked = false,
}) => StratumLeftCheckbox(
  value: ticked,
  label: label.of(context),
  onChanged: (_) {},
);

final List<GalleryExample> _figmaExamples = [
  (
    caption: 'Type of place',
    build: (context) => SizedBox(
      width: _figmaWidth,
      child: StratumCheckboxGroup(
        size: WidgetSize.large,
        groupLabel: _placeLabel.of(context),
        groupHelperText: _selectAtLeastOne.of(context),
        children: [
          _liveRow(_entirePlaceLabel, helper: _entirePlaceHelper),
          _liveRow(_sharedRoomLabel, helper: _sharedRoomHelper, ticked: true),
          _liveRow(_privateRoomLabel, helper: _privateRoomHelper),
        ],
      ),
    ),
  ),
  (
    caption: 'Dietary needs, nothing picked',
    build: (context) => SizedBox(
      width: _figmaWidth,
      child: StratumCheckboxGroup(
        size: WidgetSize.large,
        groupLabel: _dietLabel.of(context),
        groupErrorText: _selectAtLeastOne.of(context),
        children: [
          _liveRow(_vegetarianLabel),
          _liveRow(_veganLabel),
          _liveRow(_glutenFreeLabel),
        ],
      ),
    ),
  ),
  (
    caption: 'Add-ons, locked',
    build: (context) => SizedBox(
      width: _figmaWidth,
      child: StratumCheckboxGroup(
        size: WidgetSize.large,
        groupLabel: _addOnsLabel.of(context),
        groupHelperText: _addOnsHelper.of(context),
        disabled: true,
        children: [
          _lockedRow(context, _storageLabel, ticked: true),
          _lockedRow(context, _supportLabel),
          _lockedRow(context, _backupsLabel),
        ],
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
