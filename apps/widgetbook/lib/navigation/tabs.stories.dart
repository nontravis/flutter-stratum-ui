import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tab_icon_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tab_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tabs_direction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tabs_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tabs_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/counter.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tabs/tabs.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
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
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'tabs_knobs.dart';

part 'tabs.stories.g.dart';
part 'tabs.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => const StratumTabs(
  items: [
    StratumTabItem(label: 'Overview'),
    StratumTabItem(label: 'Activity'),
    StratumTabItem(label: 'Settings'),
  ],
  selectedIndex: 0,
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=902-1944',
  ),
  usage: _$usage,
  dos: [
    'Keep `selectedIndex` in your own state and place the selected tab\'s '
        'content yourself; the bar draws only itself.',
    'Give every tab a short label.',
  ],
  donts: [
    'Use tabs for steps in a fixed order; a stepper takes those.',
    'Pass an empty label; a debug build stops on it.',
  ],
  accessibility: [
    'A screen reader reads the bar as a tab bar and each tab as one tab: its '
        'label, its place such as "tab 2 of 3", and its badge, with the '
        'selected and enabled states. The positionLabel knob replaces the '
        'place text; None reads the built-in one.',
    'A screen reader reads each close button apart from its tab, by the '
        'built-in close label; the closeButtonLabel knob sets that text and '
        'empty reads the built-in one.',
    'An empty list draws nothing and adds no node.',
  ],
);

const meta = Meta(StratumTabs.new, argsType: TabsKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Tabs',
  path: CatalogSection.navigation.label,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

const _overview = SampleText(th: 'ภาพรวม', en: 'Overview');
const _activity = SampleText(th: 'กิจกรรม', en: 'Activity');
const _settings = SampleText(th: 'การตั้งค่า', en: 'Settings');

final _items = <RequiredPreset<List<StratumTabItem>>>[
  RequiredPreset(
    'Three tabs',
    (context) => [
      StratumTabItem(label: _overview.of(context)),
      StratumTabItem(label: _activity.of(context)),
      StratumTabItem(label: _settings.of(context)),
    ],
  ),
  RequiredPreset(
    'Three closable tabs',
    (context) => [
      StratumTabItem(label: _overview.of(context), closable: true),
      StratumTabItem(label: _activity.of(context), closable: true),
      StratumTabItem(label: _settings.of(context), closable: true),
    ],
  ),
  RequiredPreset(
    'Only the middle tab closable',
    (context) => [
      StratumTabItem(label: _overview.of(context)),
      StratumTabItem(label: _activity.of(context), closable: true),
      StratumTabItem(label: _settings.of(context)),
    ],
  ),
  RequiredPreset('Empty', (context) => const []),
];

/// [items] with a counter in the badge slot of the first tab.
List<StratumTabItem> _withBadge(List<StratumTabItem> items) => [
  for (final (index, item) in items.indexed)
    index == 0 ? item.copyWith(badge: const StratumCounter(count: 3)) : item,
];

/// [items] with the Playground's icon and disabled knobs applied; a tab that
/// hides its label keeps an icon, as a tab needs one of the two.
List<StratumTabItem> _decorated(
  List<StratumTabItem> items, {
  required bool showIcon,
  required bool showDisabled,
  required bool showLabel,
  required String? semanticsLabel,
}) => [
  for (final (index, item) in items.indexed)
    item.copyWith(
      icon: showIcon || !showLabel
          ? const Icon(PhosphorIconsRegular.gear)
          : null,
      disabled: showDisabled && index == items.length - 1,
      showLabel: showLabel,
      semanticsLabel: showLabel
          ? _textOrNull(semanticsLabel)
          : _textOrNull(semanticsLabel) ?? item.label,
    ),
];

String? _textOrNull(String? value) => value?.isEmpty ?? true ? null : value;

/// A fresh set of knobs: one per constructor param, in constructor order.
TabsKnobsArgs _knobs() {
  final showLabel = BoolArg(true);
  return _tabsKnobs(showLabel, _ShowIconArg(() => showLabel.value));
}

/// The `showIcon` knob: offers only `on` while the label is off, since a tab
/// needs a label or an icon.
class _ShowIconArg extends BoolArg {
  _ShowIconArg(this._showLabel) : super(false, name: 'showIcon');

  final bool Function() _showLabel;

  @override
  Field<bool> get field => _showLabel()
      ? super.field
      : ObjectDropdownField<bool>(
          name: 'value',
          values: const [true],
          initialValue: true,
          labelBuilder: (value) => 'true',
        );
}

TabsKnobsArgs _tabsKnobs(BoolArg showLabel, BoolArg showIcon) => TabsKnobsArgs(
  items: requiredPresetKnob('items', _items),
  direction: EnumArg<StratumTabsDirection>(
    StratumTabsDirection.horizontal,
    values: StratumTabsDirection.values,
  ),
  iconPosition: EnumArg<StratumTabIconPosition>(
    StratumTabIconPosition.start,
    values: StratumTabIconPosition.values,
  ),
  positionLabel: presetKnob('positionLabel', tabsPositionLabelPresets),
  style: EnumArg<StratumTabsStyle>(
    StratumTabsStyle.filled,
    values: StratumTabsStyle.values,
  ),
  size: NullableEnumArg<WidgetSize>(null, values: WidgetSize.values),
  customWidth: presetKnob('customWidth', tabsCustomWidthPresets),
  customHeight: presetKnob('customHeight', tabsCustomHeightPresets),
  metrics: presetKnob('metrics', tabsMetricsPresets),
  showBadge: BoolArg(false),
  showIcon: showIcon,
  showDisabled: BoolArg(false),
  showLabel: showLabel,
);

final $Playground = _Story(
  args: _knobs(),
  setup: (context, child, args) => playgroundSetup(
    context,
    _refusesBar(args) ? _notice(context) : child,
    args,
  ),
  builder: (context, args) => _refusesBar(args)
      ? _frameChild(context, args)
      : StratumTabs(
          items: _decorated(
            args.showBadge
                ? _withBadge(args.items.valueOf(context))
                : args.items.valueOf(context),
            showIcon: args.showIcon,
            showDisabled: args.showDisabled,
            showLabel: args.showLabel,
            semanticsLabel: args.semanticsLabel,
          ),
          selectedIndex: args.selectedIndex,
          direction: args.direction,
          iconPosition: args.iconPosition,
          closeButtonLabel: _textOrNull(args.closeButtonLabel),
          positionLabel: args.positionLabel.build(context),
          style: args.style,
          size: args.size,
          customWidth: args.customWidth.build(context),
          customHeight: args.customHeight.build(context),
          onSelected: reportValue(context, 'onSelected'),
          onClose: reportValue(context, 'onClose'),
          metrics: args.metrics.build(context),
        ),
);

/// Whether the knobs pick a vertical bar of the underline style, which the
/// widget refuses; the Playground shows a notice in place of the bar.
bool _refusesBar(TabsKnobsArgs args) =>
    args.style == StratumTabsStyle.underline &&
    args.direction == StratumTabsDirection.vertical;

Widget _notice(BuildContext context) => ContainerLayout(
  style: const WidgetStyle(width: 320),
  child: Text(
    _noUnderlineNotice.of(context),
    style: StratumTextStyle.body.s14.build(context),
  ),
);

const _noUnderlineNotice = SampleText(
  th: 'แถบแนวตั้งไม่มีสไตล์ขีดเส้นใต้ เลือกสไตล์อื่นหรือแนวนอน',
  en:
      'A vertical bar has no underline style. Pick another style or the '
      'horizontal direction.',
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
TabsKnobsArgs _fixedKnobs() => TabsKnobsArgs.fixed(
  items: _items.first,
  positionLabel: tabsPositionLabelPresets.first,
  customWidth: tabsCustomWidthPresets.first,
  customHeight: tabsCustomHeightPresets.first,
  metrics: tabsMetricsPresets.first,
);

/// The component of a story that draws its own layout through `setup`, which
/// drops this child.
StratumTabs _frameChild(BuildContext context, TabsKnobsArgs args) =>
    const StratumTabs(items: [], selectedIndex: 0);

/// The styles a vertical bar draws.
const _verticalStyles = [
  StratumTabsStyle.filled,
  StratumTabsStyle.outline,
  StratumTabsStyle.shaded,
];

/// The sizes a vertical bar draws.
const _variantSizes = [WidgetSize.small, WidgetSize.medium, WidgetSize.large];

/// Each vertical style at each size, as a bar whose first tab is selected,
/// second is idle, and last is disabled, once with the icon before the label
/// and once with it above.
Widget _variantsGrid() => Builder(
  builder: (context) => VariantsGrid(
    sections: [
      for (final icons in [false, true])
        for (final style in _verticalStyles)
          VariantSection(
            title: 'vertical ${icons ? 'icon ' : ''}${style.name}',
            cells: [
              for (final size in _variantSizes)
                VariantCell(
                  caption: '${size.name}: selected, idle, disabled',
                  child: StratumTabs(
                    direction: StratumTabsDirection.vertical,
                    iconPosition: icons
                        ? StratumTabIconPosition.top
                        : StratumTabIconPosition.start,
                    style: style,
                    size: size,
                    items: [
                      StratumTabItem(
                        label: _overview.of(context),
                        icon: icons
                            ? const Icon(PhosphorIconsRegular.gear)
                            : null,
                      ),
                      StratumTabItem(
                        label: _activity.of(context),
                        icon: icons
                            ? const Icon(PhosphorIconsRegular.gear)
                            : null,
                      ),
                      StratumTabItem(
                        label: _settings.of(context),
                        icon: icons
                            ? const Icon(PhosphorIconsRegular.gear)
                            : null,
                        disabled: true,
                      ),
                    ],
                    selectedIndex: 0,
                  ),
                ),
            ],
          ),
    ],
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => _variantsGrid(),
);

/// A bar of three tabs with [selected] marked, a count on the first when
/// [badge] is set, and a close button on the second when [closable] is set.
Widget _barOf(
  BuildContext context, {
  int selected = 0,
  bool badge = false,
  bool closable = false,
}) => StratumTabs(
  items: [
    StratumTabItem(
      label: _overview.of(context),
      badge: badge ? const StratumCounter(count: 3) : null,
    ),
    StratumTabItem(label: _activity.of(context), closable: closable),
    StratumTabItem(label: _settings.of(context)),
  ],
  selectedIndex: selected,
  onSelected: (_) {},
  onClose: (_) {},
);

/// The bar the Accessibility scenarios draw: a count on the first tab and a
/// close button on the second.
Widget _bar(BuildContext context, {int selected = 0}) =>
    _barOf(context, selected: selected, badge: true, closable: true);

final _selectTrigger = MotionTrigger(
  label: const SampleText(
    th: 'เลือกแท็บกิจกรรม',
    en: 'Select the Activity tab',
  ),
  build: (context, triggered) => _bar(context, selected: triggered ? 1 : 0),
);

const _keyAlternatives = [
  GestureAlternative(
    gesture: SampleText(th: 'แตะแท็บ', en: 'Tap a tab'),
    alternative: SampleText(
      th: 'ลูกศร Home และ End ย้ายระหว่างแท็บ',
      en: 'the arrow keys, Home, and End move between tabs',
    ),
  ),
  GestureAlternative(
    gesture: SampleText(th: 'แตะปุ่มปิด', en: 'Tap a close button'),
    alternative: SampleText(
      th: 'กด Delete บนแท็บที่โฟกัสอยู่',
      en: 'Delete on the focused tab',
    ),
  ),
];

/// The looks the High contrast scenario names, with the cue that carries each
/// beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'แท็บที่เลือก', en: 'Selected tab'),
    cue: const SampleText(
      th: 'ขอบและพื้นหลังของแท็บ และการอ่านว่าเลือกอยู่',
      en: 'A border and fill on the tab, read as selected',
    ),
    build: _barOf,
  ),
  AccessibilityState(
    name: const SampleText(th: 'แท็บที่ปิดใช้งาน', en: 'Disabled tab'),
    cue: const SampleText(
      th: 'ความโปร่งใสครึ่งหนึ่ง และไม่มีวงโฟกัส',
      en: 'Half opacity and no focus ring',
    ),
    build: (context) => StratumTabs(
      items: [
        StratumTabItem(label: _overview.of(context)),
        StratumTabItem(label: _activity.of(context)),
        StratumTabItem(label: _settings.of(context), disabled: true),
      ],
      selectedIndex: 0,
      onSelected: (_) {},
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'แท็บที่มีตัวนับ', en: 'Tab with a count'),
    cue: const SampleText(
      th: 'ตัวเลขในตัวนับข้างชื่อแท็บ',
      en: 'The number in the counter beside the label',
    ),
    build: (context) => _barOf(context, badge: true),
  ),
  AccessibilityState(
    name: const SampleText(th: 'แท็บที่ปิดได้', en: 'Closable tab'),
    cue: const SampleText(
      th: 'ปุ่มปิดรูปกากบาทท้ายแท็บ',
      en: 'The cross-shaped close button at the end of the tab',
    ),
    build: (context) => _barOf(context, closable: true),
  ),
  AccessibilityState(
    name: const SampleText(th: 'สไตล์ขีดเส้นใต้', en: 'Underline style'),
    cue: const SampleText(
      th: 'เส้นใต้ชื่อแท็บที่เลือก',
      en: 'A line under the selected tab',
    ),
    build: (context) => StratumTabs(
      style: StratumTabsStyle.underline,
      items: [
        StratumTabItem(label: _overview.of(context)),
        StratumTabItem(label: _activity.of(context)),
        StratumTabItem(label: _settings.of(context)),
      ],
      selectedIndex: 0,
      onSelected: (_) {},
    ),
  ),
];

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _bar,
    motionTrigger: _selectTrigger,
    states: _contrastStates,
    gestureAlternatives: _keyAlternatives,
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _settingsScenario = 'Banking: sections of a settings page';
const _documentsScenario = 'Code editor: open documents the user can close';
const _ordersScenario = 'E-commerce: orders with a count of new items';
const _bookingScenario = 'Travel: a booking section that is not available now';
const _mailScenario = 'Email: a side rail of app areas';
const _musicScenario = 'Music player: a compact icon rail';
const _fitnessScenario = 'Fitness: an area not available now';

const _settingsLabels = [
  SampleText(th: 'บัญชี', en: 'Account'),
  SampleText(th: 'การแจ้งเตือน', en: 'Notifications'),
  SampleText(th: 'ความเป็นส่วนตัว', en: 'Privacy'),
  SampleText(th: 'บัตร', en: 'Cards'),
  SampleText(th: 'ช่วยเหลือ', en: 'Help'),
];

const _documentLabels = [
  SampleText(th: 'งบประมาณ.xlsx', en: 'budget.xlsx'),
  SampleText(th: 'รายงาน.docx', en: 'report.docx'),
  SampleText(th: 'แผนงาน.md', en: 'plan.md'),
  SampleText(th: 'บันทึก.txt', en: 'notes.txt'),
];

const _orderLabels = [
  SampleText(th: 'คำสั่งซื้อใหม่', en: 'New orders'),
  SampleText(th: 'กำลังจัดส่ง', en: 'Shipping'),
  SampleText(th: 'จัดส่งแล้ว', en: 'Delivered'),
];

const _bookingLabels = [
  SampleText(th: 'เที่ยวบิน', en: 'Flights'),
  SampleText(th: 'โรงแรม', en: 'Hotels'),
  SampleText(th: 'รถเช่า', en: 'Car rental'),
  SampleText(th: 'ประกันการเดินทาง', en: 'Travel insurance'),
];

const _mailLabels = [
  SampleText(th: 'กล่องจดหมาย', en: 'Inbox'),
  SampleText(th: 'ปฏิทิน', en: 'Calendar'),
  SampleText(th: 'รายชื่อ', en: 'Contacts'),
];

const _mailIcons = [
  PhosphorIconsRegular.tray,
  PhosphorIconsRegular.calendar,
  PhosphorIconsRegular.addressBook,
];

const _musicLabels = [
  SampleText(th: 'หน้าแรก', en: 'Home'),
  SampleText(th: 'ค้นหา', en: 'Search'),
  SampleText(th: 'คลังเพลง', en: 'Library'),
  SampleText(th: 'การตั้งค่า', en: 'Settings'),
];

const _musicIcons = [
  PhosphorIconsRegular.house,
  PhosphorIconsRegular.magnifyingGlass,
  PhosphorIconsRegular.books,
  PhosphorIconsRegular.gear,
];

const _fitnessLabels = [
  SampleText(th: 'ออกกำลังกาย', en: 'Workouts'),
  SampleText(th: 'มื้ออาหาร', en: 'Meals'),
  SampleText(th: 'โค้ช', en: 'Coaching'),
];

const _fitnessIcons = [
  PhosphorIconsRegular.barbell,
  PhosphorIconsRegular.forkKnife,
  PhosphorIconsRegular.heartbeat,
];

/// A vertical bar beside the label of its selected tab, as an app places it;
/// with [icons] the bar draws each icon above its label.
class _TabsScene extends StatefulWidget {
  const _TabsScene({
    required this.labels,
    required this.style,
    required this.size,
    this.icons,
    this.hideLabels = false,
    this.closable = false,
    this.badgeOnFirst = false,
    this.disabledLast = false,
  });

  final List<SampleText> labels;
  final StratumTabsStyle style;
  final WidgetSize size;
  final List<IconData>? icons;
  final bool hideLabels;
  final bool closable;
  final bool badgeOnFirst;
  final bool disabledLast;

  @override
  State<_TabsScene> createState() => _TabsSceneState();
}

class _TabsSceneState extends State<_TabsScene> {
  /// The indexes of the labels still open, in order.
  late final List<int> _open = [
    for (var i = 0; i < widget.labels.length; i++) i,
  ];
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    final lastLabel = widget.labels.length - 1;
    final selected = _selected.clamp(0, _open.length - 1);
    return RowLayout(
      crossAxisAlignment: CrossAxisAlignment.start,
      gap: context.theme.space.md,
      style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
      children: [
        StratumTabs(
          direction: StratumTabsDirection.vertical,
          iconPosition: widget.icons == null
              ? StratumTabIconPosition.start
              : StratumTabIconPosition.top,
          style: widget.style,
          size: widget.size,
          items: [
            for (final (position, label) in _open.indexed)
              StratumTabItem(
                label: widget.labels[label].of(context),
                icon: widget.icons == null ? null : Icon(widget.icons![label]),
                showLabel: !widget.hideLabels,
                semanticsLabel: widget.hideLabels
                    ? widget.labels[label].of(context)
                    : null,
                closable: widget.closable,
                badge: widget.badgeOnFirst && position == 0
                    ? const StratumCounter(count: 12)
                    : null,
                disabled: widget.disabledLast && label == lastLabel,
              ),
          ],
          selectedIndex: selected,
          onSelected: (index) => setState(() => _selected = index),
          onClose: (index) => setState(() => _open.removeAt(index)),
        ),
        Flexible(
          child: Text(
            widget.labels[_open[selected]].of(context),
            style: StratumTextStyle.header.s20.build(context),
          ),
        ),
      ],
    );
  }
}

Widget _settingsScene(BuildContext context) => const _TabsScene(
  labels: _settingsLabels,
  style: StratumTabsStyle.shaded,
  size: WidgetSize.medium,
);

Widget _documentsScene(BuildContext context) => const _TabsScene(
  labels: _documentLabels,
  style: StratumTabsStyle.outline,
  size: WidgetSize.small,
  closable: true,
);

Widget _ordersScene(BuildContext context) => const _TabsScene(
  labels: _orderLabels,
  style: StratumTabsStyle.filled,
  size: WidgetSize.large,
  badgeOnFirst: true,
);

Widget _bookingScene(BuildContext context) => const _TabsScene(
  labels: _bookingLabels,
  style: StratumTabsStyle.shaded,
  size: WidgetSize.large,
  disabledLast: true,
);

Widget _mailScene(BuildContext context) => const _TabsScene(
  labels: _mailLabels,
  icons: _mailIcons,
  style: StratumTabsStyle.shaded,
  size: WidgetSize.medium,
);

Widget _musicScene(BuildContext context) => const _TabsScene(
  labels: _musicLabels,
  icons: _musicIcons,
  hideLabels: true,
  style: StratumTabsStyle.filled,
  size: WidgetSize.small,
);

Widget _fitnessScene(BuildContext context) => const _TabsScene(
  labels: _fitnessLabels,
  icons: _fitnessIcons,
  style: StratumTabsStyle.outline,
  size: WidgetSize.large,
  disabledLast: true,
);

final $Example = _Story(
  scenarios: [
    ExampleScenario(name: _settingsScenario, scene: _settingsScene),
    ExampleScenario(name: _documentsScenario, scene: _documentsScene),
    ExampleScenario(name: _ordersScenario, scene: _ordersScene),
    ExampleScenario(name: _bookingScenario, scene: _bookingScene),
    ExampleScenario(name: _mailScenario, scene: _mailScene),
    ExampleScenario(name: _musicScenario, scene: _musicScene),
    ExampleScenario(name: _fitnessScenario, scene: _fitnessScene),
  ],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
