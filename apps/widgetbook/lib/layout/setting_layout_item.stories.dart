import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/setting_layout_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll.dart';
import 'package:flutter_stratum_ui/src/components/common/model/setting_layout_item/setting_layout_item_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/setting_layout_item/setting_layout_item_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/docs/usage_stand_ins.dart' show Content;
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/slot_preset.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'setting_layout_item_knobs.dart';

part 'setting_layout_item.stories.g.dart';
part 'setting_layout_item.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => SettingLayoutItem(
  title: 'Notifications',
  description: 'Get a message when there is new activity',
  body: Content(),
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=40000536-3792',
  ),
  usage: _$usage,
  dos: [
    'Write the title as a short noun phrase that names the setting, and use '
        'the description for the effect of changing it.',
    'Leave the control in `body` without a label of its own; the row title '
        'labels it, so a screen reader reads the setting name once with its '
        'value.',
    'Leave `layout` on responsive, so one row follows the width it is given '
        'on a phone and on a desktop.',
  ],
  donts: [
    'Repeat the title in the description; a screen reader reads both.',
    'Put several controls in `body`; the row labels one setting.',
    'Clip or shorten the title; it wraps at large text sizes.',
  ],
  accessibility: [
    'The title, the control, and the description read as one item: the '
        'title, then the control role and value, then the description.',
    'A required row shows an asterisk and says the required label with the '
        'title; pass `requiredLabel` to word it yourself.',
    'The row takes no focus of its own; Tab goes straight to the control.',
    'The default description color measures under 4.5:1 in some themes; set '
        '`customStyle.description` where that ratio is needed.',
    'Larger text wraps the title onto more lines instead of cutting it.',
  ],
);

const meta = Meta(SettingLayoutItem.new, argsType: SettingLayoutItemKnobs.new);

final componentMeta = ComponentMeta(
  name: 'SettingLayoutItem',
  path: CatalogSection.layout.label,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The widest a story lets the row grow, wide enough for a responsive row to
/// put its control beside the label.
const _width = 640.0;

const _notifications = SampleText(th: 'การแจ้งเตือน', en: 'Notifications');
const _notificationsHint = SampleText(
  th: 'รับข้อความเมื่อมีกิจกรรมใหม่ในบัญชีของคุณ',
  en: 'Get a message when there is new activity on your account',
);
const _longTitle = SampleText(
  th: 'ส่งข้อความเตือนล่วงหน้าก่อนถึงเวลานัดหมายของคุณทุกครั้ง',
  en: 'Send me a reminder before each appointment starts, every time',
);
const _mustFill = SampleText(th: 'ต้องกรอก', en: 'Must fill in');

final _titles = <RequiredPreset<String>>[
  RequiredPreset('Title', (context) => _notifications.of(context)),
  RequiredPreset('Long title', (context) => _longTitle.of(context)),
];

final _descriptions = <Preset<String>>[
  Preset('Sample', (context) => _notificationsHint.of(context)),
  const Preset.none(),
];

final _requiredLabels = <Preset<String>>[
  const Preset.none(),
  Preset('Sample', (context) => _mustFill.of(context)),
];

final _customStyles = <Preset<SettingLayoutItemStyle>>[
  const Preset.none(),
  Preset(
    'Description above 4.5:1',
    (context) => SettingLayoutItemStyle(
      description: TextStyle(color: context.theme.color.text.defaults.primary),
    ),
  ),
  Preset(
    'Brand divider',
    (context) => SettingLayoutItemStyle(
      row: WidgetStyle(
        border: Border(
          bottom: BorderSide(color: context.theme.color.border.color.brand),
        ),
      ),
    ),
  ),
];

/// A fresh set of knobs: one per constructor param, in constructor order.
SettingLayoutItemKnobsArgs _knobs() => SettingLayoutItemKnobsArgs(
  title: requiredPresetKnob('title', _titles),
  description: presetKnob('description', _descriptions),
  requiredLabel: presetKnob('requiredLabel', _requiredLabels),
  customStyle: presetKnob('customStyle', _customStyles),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
SettingLayoutItemKnobsArgs _fixedKnobs() => SettingLayoutItemKnobsArgs.fixed(
  title: _titles.first,
  description: _descriptions.first,
  requiredLabel: _requiredLabels.first,
  customStyle: _customStyles.first,
);

/// A control that fills the width its column allows, so the cap of a row
/// that does not fill shows.
const _control = StratumSlot(name: 'control', width: double.infinity);

/// One row of the stories: [layout] and [fillsWidth] as given, titled and
/// described with the sample texts.
Widget _item(
  BuildContext context, {
  SettingLayoutItemLayout layout = SettingLayoutItemLayout.responsive,
  bool fillsWidth = false,
  bool isRequired = false,
}) => SettingLayoutItem(
  title: _notifications.of(context),
  description: _notificationsHint.of(context),
  body: _control,
  layout: layout,
  fillsWidth: fillsWidth,
  isRequired: isRequired,
);

/// [item] on a bounded width, left aligned.
Widget _frame(Widget item) => Align(
  alignment: AlignmentDirectional.topStart,
  heightFactor: 1,
  child: ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: _width),
    child: item,
  ),
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
SettingLayoutItem _frameChild(
  BuildContext context,
  SettingLayoutItemKnobsArgs args,
) => const SettingLayoutItem(title: '', body: _control);

final $Playground = _Story(
  args: _knobs(),
  setup: (context, child, args) => playgroundSetup(
    context,
    ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _width),
      child: child,
    ),
    args,
  ),
  builder: (context, args) => SettingLayoutItem(
    title: args.title.valueOf(context),
    description: args.description.build(context),
    body: slotFor(context, args.body, name: 'control') ?? const SizedBox(),
    layout: args.layout,
    fillsWidth: args.fillsWidth,
    isRequired: args.isRequired,
    requiredLabel: args.requiredLabel.build(context),
    customStyle: args.customStyle.build(context),
  ),
);

/// The five combinations of the Figma set.
const _combinations = [
  (SettingLayoutItemLayout.responsive, false),
  (SettingLayoutItemLayout.horizontal, false),
  (SettingLayoutItemLayout.horizontal, true),
  (SettingLayoutItemLayout.responsive, true),
  (SettingLayoutItemLayout.vertical, true),
];

/// Every combination of `layout` and `fillsWidth` the Figma set draws.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    VariantSection(
      title: 'layout and fillsWidth',
      cells: [
        for (final (layout, fillsWidth) in _combinations)
          VariantCell(
            caption: '${layout.name}, fillsWidth $fillsWidth',
            child: SizedBox(
              width: _width,
              child: _item(context, layout: layout, fillsWidth: fillsWidth),
            ),
          ),
      ],
    ),
    VariantSection(
      title: 'isRequired',
      cells: [
        VariantCell(
          caption: 'required',
          child: SizedBox(
            width: _width,
            child: _item(context, isRequired: true),
          ),
        ),
      ],
    ),
  ],
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

/// The row every Accessibility scene shows: required, so the asterisk and the
/// required label show too.
Widget _sample(BuildContext context) =>
    _frame(_item(context, isRequired: true));

const _requiredState = SampleText(th: 'จำเป็น', en: 'Required');
const _requiredCue = SampleText(
  th: 'เครื่องหมายดอกจันต่อท้ายหัวข้อ และคำว่า "จำเป็น" ที่โปรแกรมอ่านหน้าจออ่าน',
  en:
      'An asterisk after the title, and the word "Required" a screen reader '
      'says',
);

/// The one state that differs from a plain row: a required row.
final _states = [
  AccessibilityState(name: _requiredState, cue: _requiredCue, build: _sample),
];

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(build: _sample, states: _states),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _musicScenario = 'Music streaming: playback settings';
const _bankScenario = 'Banking: card controls';
const _deliveryScenario = 'Food delivery: delivery preferences';

const _quality = SampleText(th: 'คุณภาพเสียง', en: 'Streaming quality');
const _qualityHint = SampleText(
  th: 'คุณภาพสูงใช้ข้อมูลอินเทอร์เน็ตมากขึ้น',
  en: 'Higher quality uses more mobile data',
);
const _download = SampleText(
  th: 'ดาวน์โหลดผ่านเน็ตมือถือ',
  en: 'Download on mobile data',
);
const _equalizer = SampleText(th: 'อีควอไลเซอร์', en: 'Equalizer');
const _equalizerHint = SampleText(
  th: 'ปรับเสียงเบส เสียงกลาง และเสียงแหลมให้เข้ากับหูฟัง',
  en: 'Tune the bass, mids, and treble to your headphones',
);

const _freeze = SampleText(th: 'ระงับบัตรชั่วคราว', en: 'Freeze card');
const _freezeHint = SampleText(
  th: 'ปิดการใช้จ่ายทุกช่องทางจนกว่าคุณจะเปิดอีกครั้ง',
  en: 'Stops every payment until you turn it back on',
);
const _online = SampleText(th: 'จ่ายออนไลน์', en: 'Online payments');
const _limit = SampleText(th: 'วงเงินต่อวัน', en: 'Daily spending limit');
const _limitHint = SampleText(
  th: 'สูงสุด ฿50,000 ต่อวัน',
  en: 'Up to ฿50,000 a day',
);

const _address = SampleText(th: 'ที่อยู่จัดส่ง', en: 'Delivery address');
const _dropOff = SampleText(th: 'จุดส่งอาหาร', en: 'Drop-off spot');
const _dropOffHint = SampleText(
  th: 'บอกไรเดอร์ว่าให้วางอาหารไว้ที่ไหนเมื่อไม่มีคนรับ ถ้าไม่ระบุ ไรเดอร์จะโทรหาคุณก่อน',
  en:
      'Tell the rider where to leave your order when no one answers; '
      'without one, the rider calls you first',
);
const _contactless = SampleText(
  th: 'ส่งแบบไม่สัมผัส',
  en: 'Contactless delivery',
);
const _cutlery = SampleText(
  th: 'ไม่รับช้อนส้อมพลาสติก',
  en: 'No plastic cutlery',
);

/// A settings screen's rows in one bounded column that scrolls, as the
/// screen does when large text makes the rows taller than the window.
Widget _screen(List<Widget> rows) => _frame(
  ColumnLayout(
    scroll: const Scroll(),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: rows,
  ),
);

Widget _musicScene(BuildContext context) => _screen([
  SettingLayoutItem(
    title: _quality.of(context),
    description: _qualityHint.of(context),
    body: _control,
  ),
  SettingLayoutItem(
    title: _download.of(context),
    body: _control,
    layout: SettingLayoutItemLayout.horizontal,
  ),
  SettingLayoutItem(
    title: _equalizer.of(context),
    description: _equalizerHint.of(context),
    body: _control,
    layout: SettingLayoutItemLayout.vertical,
  ),
]);

Widget _bankScene(BuildContext context) => _screen([
  SettingLayoutItem(
    title: _freeze.of(context),
    description: _freezeHint.of(context),
    body: _control,
  ),
  SettingLayoutItem(title: _online.of(context), body: _control),
  SettingLayoutItem(
    title: _limit.of(context),
    description: _limitHint.of(context),
    body: _control,
    fillsWidth: true,
  ),
]);

Widget _deliveryScene(BuildContext context) => _screen([
  SettingLayoutItem(
    title: _address.of(context),
    body: _control,
    fillsWidth: true,
    isRequired: true,
    requiredLabel: _mustFill.of(context),
  ),
  SettingLayoutItem(
    title: _dropOff.of(context),
    description: _dropOffHint.of(context),
    body: _control,
    fillsWidth: true,
  ),
  SettingLayoutItem(title: _contactless.of(context), body: _control),
  SettingLayoutItem(title: _cutlery.of(context), body: _control),
]);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _musicScenario, scene: _musicScene),
    ExampleScenario(name: _bankScenario, scene: _bankScene),
    ExampleScenario(name: _deliveryScenario, scene: _deliveryScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
