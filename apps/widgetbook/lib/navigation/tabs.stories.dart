import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tab_icon_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tab_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tabs_direction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tabs_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tabs_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/counter.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tabs/tabs.dart';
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
import 'tabs_figma_examples.dart';
import 'tabs_knobs.dart';
import '../kit/sideways_sample.dart';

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
  equalWidth: BoolArg(false),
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
          equalWidth: args.equalWidth,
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

/// The sizes Figma draws, in the order a [_VariantRow] lists its frames.
const _variantSizes = [WidgetSize.large, WidgetSize.medium, WidgetSize.small];

/// One Figma look of a tab set, with the node id and frame width it draws at
/// each of [_variantSizes].
final class _VariantRow {
  const _VariantRow(
    this.direction,
    this.iconPosition,
    this.style, {
    required this.nodes,
    required this.widths,
  });

  final StratumTabsDirection direction;
  final StratumTabIconPosition iconPosition;
  final StratumTabsStyle style;
  final List<String> nodes;
  final List<double> widths;

  bool get hasIcons => iconPosition == StratumTabIconPosition.top;
}

const _variantRows = [
  _VariantRow(
    StratumTabsDirection.horizontal,
    StratumTabIconPosition.start,
    StratumTabsStyle.filled,
    nodes: ['56423:14775', '56423:16345', '56423:16367'],
    widths: [328, 255, 230],
  ),
  _VariantRow(
    StratumTabsDirection.horizontal,
    StratumTabIconPosition.start,
    StratumTabsStyle.underline,
    nodes: ['56423:15091', '56423:16310', '56423:16322'],
    widths: [288, 280, 212],
  ),
  _VariantRow(
    StratumTabsDirection.horizontal,
    StratumTabIconPosition.start,
    StratumTabsStyle.outline,
    nodes: ['56423:15114', '56423:16378', '56423:16389'],
    widths: [306, 249, 228],
  ),
  _VariantRow(
    StratumTabsDirection.horizontal,
    StratumTabIconPosition.start,
    StratumTabsStyle.shaded,
    nodes: ['56423:15103', '56423:16334', '56423:16356'],
    widths: [320, 259, 234],
  ),
  _VariantRow(
    StratumTabsDirection.horizontal,
    StratumTabIconPosition.top,
    StratumTabsStyle.filled,
    nodes: ['56426:16056', '56426:16078', '56426:16100'],
    widths: [304, 255, 206],
  ),
  _VariantRow(
    StratumTabsDirection.horizontal,
    StratumTabIconPosition.top,
    StratumTabsStyle.underline,
    nodes: ['56426:16009', '56426:16021', '56426:16033'],
    widths: [256, 227, 198],
  ),
  _VariantRow(
    StratumTabsDirection.horizontal,
    StratumTabIconPosition.top,
    StratumTabsStyle.outline,
    nodes: ['56426:16111', '56426:16122', '56426:16133'],
    widths: [282, 237, 192],
  ),
  _VariantRow(
    StratumTabsDirection.horizontal,
    StratumTabIconPosition.top,
    StratumTabsStyle.shaded,
    nodes: ['56426:16045', '56426:16067', '56426:16089'],
    widths: [296, 247, 198],
  ),
  _VariantRow(
    StratumTabsDirection.vertical,
    StratumTabIconPosition.start,
    StratumTabsStyle.filled,
    nodes: ['56423:72879', '56423:72901', '56423:72923'],
    widths: [128, 128, 128],
  ),
  _VariantRow(
    StratumTabsDirection.vertical,
    StratumTabIconPosition.start,
    StratumTabsStyle.outline,
    nodes: ['56423:72934', '56423:72945', '56423:72956'],
    widths: [128, 128, 128],
  ),
  _VariantRow(
    StratumTabsDirection.vertical,
    StratumTabIconPosition.start,
    StratumTabsStyle.shaded,
    nodes: ['56423:72868', '56423:72890', '56423:72912'],
    widths: [128, 128, 128],
  ),
  _VariantRow(
    StratumTabsDirection.vertical,
    StratumTabIconPosition.top,
    StratumTabsStyle.filled,
    nodes: ['56426:24387', '56426:24398', '56426:24409'],
    widths: [88, 88, 88],
  ),
  _VariantRow(
    StratumTabsDirection.vertical,
    StratumTabIconPosition.top,
    StratumTabsStyle.outline,
    nodes: ['56426:24453', '56426:24464', '56426:24475'],
    widths: [88, 88, 88],
  ),
  _VariantRow(
    StratumTabsDirection.vertical,
    StratumTabIconPosition.top,
    StratumTabsStyle.shaded,
    nodes: ['56426:24420', '56426:24431', '56426:24442'],
    widths: [88, 88, 88],
  ),
];

const _tabText = SampleText(th: 'แท็บ', en: 'Tab text');

/// The Figma variants of the four tab sets, then the disabled tab they do not
/// draw.
Widget _variantsGrid() => Builder(
  builder: (context) => VariantsGrid(
    sections: [
      for (final row in _variantRows) _variantSection(context, row),
      _disabledSection(context),
      _equalWidthSection(context),
    ],
  ),
);

VariantSection _variantSection(BuildContext context, _VariantRow row) =>
    VariantSection(
      title:
          '${row.direction.name} ${row.hasIcons ? 'icon ' : ''}'
          '${row.style.name}',
      cells: [
        for (final (index, size) in _variantSizes.indexed)
          VariantCell(
            caption:
                '🕶️ style=${row.style.name.toUpperCase()}, '
                '📐 size=${size.name.toUpperCase()}, 🔢 tab=3 · '
                '${row.nodes[index]}',
            child: _frame(context, row, size: size, width: row.widths[index]),
          ),
      ],
    );

VariantSection _disabledSection(BuildContext context) => VariantSection(
  title: 'disabled',
  cells: [
    for (final row in _variantRows)
      if (row.direction == StratumTabsDirection.horizontal && !row.hasIcons)
        VariantCell(
          caption: '${row.style.name}: disabled',
          child: _frame(
            context,
            row,
            size: WidgetSize.large,
            width: row.widths.first,
            lastDisabled: true,
          ),
        ),
  ],
);

/// The looks an equal width bar is shown in: each style with the icons before
/// the labels, then one with the icons above them.
const _equalWidthLooks = [
  (StratumTabsStyle.filled, StratumTabIconPosition.start),
  (StratumTabsStyle.underline, StratumTabIconPosition.start),
  (StratumTabsStyle.outline, StratumTabIconPosition.start),
  (StratumTabsStyle.shaded, StratumTabIconPosition.start),
  (StratumTabsStyle.filled, StratumTabIconPosition.top),
];

VariantSection _equalWidthSection(BuildContext context) => VariantSection(
  title: 'equal width',
  cells: [
    for (final (style, iconPosition) in _equalWidthLooks)
      VariantCell(
        caption: iconPosition == StratumTabIconPosition.top
            ? '${style.name}, icon above: equal width'
            : '${style.name}: equal width',
        child: SidewaysSample(
          child: StratumTabs(
            equalWidth: true,
            style: style,
            iconPosition: iconPosition,
            items: [
              for (final label in const [_overview, _activity, _settings])
                StratumTabItem(
                  label: label.of(context),
                  icon: iconPosition == StratumTabIconPosition.top
                      ? const Icon(PhosphorIconsRegular.gear)
                      : null,
                ),
            ],
            selectedIndex: 0,
          ),
        ),
      ),
  ],
);

/// A bar of three tabs, the first selected, in a box of the frame [width] that
/// scrolls where the window is narrower.
Widget _frame(
  BuildContext context,
  _VariantRow row, {
  required WidgetSize size,
  required double width,
  bool lastDisabled = false,
}) => SidewaysSample(
  child: ContainerLayout(
    style: WidgetStyle(width: width),
    child: StratumTabs(
      direction: row.direction,
      iconPosition: row.iconPosition,
      style: row.style,
      size: size,
      items: [
        for (var index = 0; index < 3; index++)
          StratumTabItem(
            label: _tabText.of(context),
            icon: row.hasIcons ? const Icon(PhosphorIconsRegular.gear) : null,
            disabled: lastDisabled && index == 2,
          ),
      ],
      selectedIndex: 0,
    ),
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

final $Example = _Story(
  scenarios: [
    ExampleGalleryScenario(
      examples: [
        ...horizontalTabsExamples,
        ...verticalTabsExamples,
        ...equalWidthTabsExamples,
      ],
      scrollsSideways: false,
    ),
  ],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
