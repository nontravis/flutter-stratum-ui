import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/toggle/card_toggle.dart';
import 'package:flutter_stratum_ui/src/components/control/toggle/left_toggle.dart';
import 'package:flutter_stratum_ui/src/components/control/toggle/right_toggle.dart';
import 'package:flutter_stratum_ui/src/components/control/toggle/tile_toggle.dart';
import 'package:flutter_stratum_ui/src/components/control/toggle/toggle_group.dart';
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
import 'toggle_group_knobs.dart';

part 'toggle_group.stories.g.dart';
part 'toggle_group.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumToggleGroup(
  groupLabel: 'Alerts',
  groupHelperText: 'Applied as soon as you switch',
  children: [
    StratumLeftToggle(value: true, label: 'Email', onChanged: (value) {}),
    StratumLeftToggle(value: false, label: 'Push', onChanged: (value) {}),
  ],
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55600-42171',
  ),
  usage: _$usage,
  dos: [
    'Put the category in groupLabel in sentence case, such as "Alerts": a '
        'screen reader reads it as the name of the group, so each switch is '
        'read with it.',
    'Use groupHelperText for a hint and groupErrorText for what is wrong '
        'with the group as a whole.',
    'Mix any toggle rows in one group; each row keeps its own value, loading '
        'state, and callback, and takes the group\'s style and size unless it '
        'sets its own.',
    'Set disabled on the group to disable every row at once.',
  ],
  donts: [
    'Use it when only one option may be on at a time; use a radio group '
        'instead.',
    'Use it for choices sent together with a form; use a checkbox group '
        'instead.',
    'Use it for one switch alone; use a toggle row instead.',
    'Put the group error on a row; the group error leaves each row\'s own '
        'look as it is, so mark a row with its own errorText.',
  ],
  accessibility: [
    'A screen reader reads the group label as the name of the group, with '
        'the helper text, then the error text, as its hint, and then each '
        'switch inside it.',
    'The group takes no Tab stop of its own: Tab reaches each enabled switch '
        'in turn, and Space or Enter switches the focused one.',
    'A disabled group reads every row as not enabled and takes no input.',
    'The group wraps its texts at any text scale, and the group error draws '
        'a warning glyph beside its line, so nothing rests on color alone.',
  ],
);

const meta = Meta(StratumToggleGroup.new, argsType: ToggleGroupKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Toggle group',
  path: CatalogFolder.toggle,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The three steps the Figma ToggleGroup set draws.
const _groupSizes = [WidgetSize.small, WidgetSize.medium, WidgetSize.large];

/// The width a group gets in a story, a phone's content width.
const _groupWidth = 360.0;

const _groupLabelText = SampleText(th: 'การแจ้งเตือน', en: 'Alerts');
const _groupHelperText = SampleText(
  th: 'มีผลทันทีที่สลับ',
  en: 'Applied as soon as you switch',
);
const _groupErrorText = SampleText(
  th: 'บันทึกการตั้งค่าไม่สำเร็จ',
  en: 'Could not save the settings',
);

/// One setting a group row offers: the label, a line under it, and its icon.
typedef _Option = ({SampleText label, SampleText helper, IconData icon});

const _options = <_Option>[
  (
    label: SampleText(th: 'อีเมล', en: 'Email'),
    helper: SampleText(th: 'สรุปรายสัปดาห์', en: 'A weekly summary'),
    icon: PhosphorIconsRegular.envelope,
  ),
  (
    label: SampleText(th: 'การแจ้งเตือนในแอป', en: 'Push notification'),
    helper: SampleText(th: 'เมื่อมีคนตอบกลับ', en: 'When someone replies'),
    icon: PhosphorIconsRegular.bell,
  ),
  (
    label: SampleText(th: 'ข้อความ', en: 'Text message'),
    helper: SampleText(th: 'รหัสยืนยันเท่านั้น', en: 'Codes only'),
    icon: PhosphorIconsRegular.chatCircle,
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
ToggleGroupKnobsArgs _knobs() => ToggleGroupKnobsArgs(
  groupHelperText: presetKnob('groupHelperText', _helpers),
  groupErrorText: presetKnob('groupErrorText', _errors),
  size: NullableEnumArg<WidgetSize>(null, name: 'size', values: _groupSizes),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
ToggleGroupKnobsArgs _fixedKnobs() => ToggleGroupKnobsArgs.fixed(
  groupHelperText: _helpers.first,
  groupErrorText: _errors.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumToggleGroup _frameChild(
  BuildContext context,
  ToggleGroupKnobsArgs args,
) => const StratumToggleGroup(groupLabel: 'Alerts', children: <Widget>[]);

/// Gives [child] the width of a phone's content, as a group fills its parent.
Widget _inRow(Widget child) => ContainerLayout(
  style: WidgetStyle(width: _groupWidth),
  child: child,
);

/// Holds the value a row shows and sets it on each change, so a story's row
/// answers a tap.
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

/// The [index]th row of a mix that cycles left, right, card, and tile rows,
/// each offering the setting at the same index.
Widget _row(
  BuildContext context,
  int index, {
  required bool? value,
  required ValueChanged<bool?>? onChanged,
}) {
  final option = _options[index % _options.length];
  return switch (index % 4) {
    0 => StratumLeftToggle(
      value: value,
      label: option.label.of(context),
      helperText: option.helper.of(context),
      onChanged: onChanged,
    ),
    1 => StratumRightToggle(
      value: value,
      label: option.label.of(context),
      onChanged: onChanged,
    ),
    2 => StratumCardToggle(
      value: value,
      label: option.label.of(context),
      helperText: option.helper.of(context),
      icon: Icon(option.icon),
      onChanged: onChanged,
    ),
    _ => StratumTileToggle(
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
  ValueChanged<bool?>? report,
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

/// The group with three rows, the Accessibility scenarios' component.
Widget _group(BuildContext context) => _inRow(
  StratumToggleGroup(
    groupLabel: _groupLabelText.of(context),
    groupHelperText: _groupHelperText.of(context),
    children: _liveRows(context, 3),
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
      StratumToggleGroup(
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
      StratumToggleGroup(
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
    StratumToggleGroup(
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
  StratumToggleGroup(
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
StratumToggleGroup _playgroundField(
  BuildContext context,
  ToggleGroupKnobsArgs args, {
  required List<Widget> rows,
}) => StratumToggleGroup(
  groupLabel: args.groupLabel,
  groupHelperText: args.groupHelperText.build(context),
  groupErrorText: args.groupErrorText.build(context),
  style: args.style,
  size: args.size,
  disabled: args.disabled,
  children: rows,
);

/// The Playground's stage: rows that keep the value the user switches to,
/// with the callback report line under the group.
Widget _playgroundSetup(
  BuildContext context,
  Widget child,
  ToggleGroupKnobsArgs args,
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
          report: reportValue<bool?>(context, 'onChanged'),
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

const _notificationsLabel = SampleText(th: 'การแจ้งเตือน', en: 'Notifications');
const _savesRightAway = SampleText(
  th: 'บันทึกทันทีที่เปลี่ยน',
  en: 'Changes save right away',
);
const _orderUpdatesLabel = SampleText(
  th: 'ความคืบหน้าคำสั่งซื้อ',
  en: 'Order updates',
);
const _orderUpdatesHelper = SampleText(
  th: 'สถานะการจัดส่งและการส่งมอบของคำสั่งซื้อ',
  en: 'Shipping and delivery status for your orders',
);
const _messagesLabel = SampleText(th: 'ข้อความ', en: 'Messages');
const _messagesHelper = SampleText(
  th: 'คำตอบจากผู้ขายและฝ่ายสนับสนุน',
  en: 'Replies from sellers and support',
);
const _promotionsLabel = SampleText(th: 'โปรโมชัน', en: 'Promotions');
const _promotionsHelper = SampleText(
  th: 'ดีลและสินค้าใหม่ที่คัดมาให้คุณ',
  en: 'Deals and new arrivals picked for you',
);
const _privacyLabel = SampleText(th: 'ความเป็นส่วนตัว', en: 'Privacy');
const _saveFailed = SampleText(
  th: 'บันทึกการเปลี่ยนแปลงไม่สำเร็จ ลองอีกครั้ง',
  en: 'Couldn\'t save your changes. Try again.',
);
const _showProfileLabel = SampleText(
  th: 'แสดงโปรไฟล์ของฉัน',
  en: 'Show my profile',
);
const _showActivityLabel = SampleText(
  th: 'แสดงกิจกรรมของฉัน',
  en: 'Show my activity',
);
const _allowMessagesLabel = SampleText(
  th: 'อนุญาตให้ส่งข้อความ',
  en: 'Allow messages',
);
const _securityLabel = SampleText(th: 'ความปลอดภัย', en: 'Security');
const _managedByOrganization = SampleText(
  th: 'จัดการโดยองค์กรของคุณ',
  en: 'Managed by your organization',
);
const _twoStepLabel = SampleText(
  th: 'การยืนยันสองขั้นตอน',
  en: 'Two-step verification',
);
const _signInAlertsLabel = SampleText(
  th: 'แจ้งเตือนการเข้าสู่ระบบ',
  en: 'Sign-in alerts',
);
const _rememberDevicesLabel = SampleText(
  th: 'จดจำอุปกรณ์',
  en: 'Remember devices',
);

const _figmaWidth = 280.0;

Widget _liveRow(SampleText label, {SampleText? helper, bool on = false}) =>
    _Live(
      initial: on,
      builder: (context, value, set) => StratumLeftToggle(
        value: value,
        label: label.of(context),
        helperText: helper?.of(context),
        onChanged: set,
      ),
    );

Widget _lockedRow(BuildContext context, SampleText label, {bool on = false}) =>
    StratumLeftToggle(value: on, label: label.of(context), onChanged: (_) {});

final List<GalleryExample> _figmaExamples = [
  (
    caption: 'Notifications',
    build: (context) => SizedBox(
      width: _figmaWidth,
      child: StratumToggleGroup(
        size: WidgetSize.large,
        groupLabel: _notificationsLabel.of(context),
        groupHelperText: _savesRightAway.of(context),
        children: [
          _liveRow(_orderUpdatesLabel, helper: _orderUpdatesHelper),
          _liveRow(_messagesLabel, helper: _messagesHelper, on: true),
          _liveRow(_promotionsLabel, helper: _promotionsHelper),
        ],
      ),
    ),
  ),
  (
    caption: 'Privacy, save failed',
    build: (context) => SizedBox(
      width: _figmaWidth,
      child: StratumToggleGroup(
        size: WidgetSize.large,
        groupLabel: _privacyLabel.of(context),
        groupErrorText: _saveFailed.of(context),
        children: [
          _liveRow(_showProfileLabel),
          _liveRow(_showActivityLabel, on: true),
          _liveRow(_allowMessagesLabel),
        ],
      ),
    ),
  ),
  (
    caption: 'Security, managed',
    build: (context) => SizedBox(
      width: _figmaWidth,
      child: StratumToggleGroup(
        size: WidgetSize.large,
        groupLabel: _securityLabel.of(context),
        groupHelperText: _managedByOrganization.of(context),
        disabled: true,
        children: [
          _lockedRow(context, _twoStepLabel, on: true),
          _lockedRow(context, _signInAlertsLabel, on: true),
          _lockedRow(context, _rememberDevicesLabel),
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
