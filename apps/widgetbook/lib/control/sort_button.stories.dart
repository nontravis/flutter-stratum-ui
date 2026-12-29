import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/sort_button/sort_button.dart';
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
import 'sort_button_knobs.dart';

part 'sort_button.stories.g.dart';
part 'sort_button.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) =>
    StratumSortButton(semanticLabel: 'Sort', count: 3, onPressed: () {});

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=3783-16121',
  ),
  usage: _$usage,
  dos: [
    'Name the current order, such as "Sort, newest first": the marker alone '
        'does not say which order is on.',
    'Pass 1 as the count while the order differs from the default, so the '
        'chosen order stays visible after the options close.',
    'Show the options from the press; the button opens nothing itself.',
  ],
  donts: [
    'Use it to narrow the results; that takes the FilterButton.',
    'Use it when only one order exists and there is nothing to choose.',
    'Rely on the counter alone to say which order is on; the label names it.',
  ],
  accessibility: [
    'A screen reader reads the semantic label as the name of one button '
        'node, with its enabled, disabled, and focused states, and the count '
        'as its value.',
    'The counter adds no node of its own: the number is the value of the '
        'button.',
    'A pointer rest, keyboard focus, or a long press shows the name, never '
        'the count, as a tooltip, even while disabled; a set tooltip text '
        'replaces it and reads after the name, and an empty one shows none.',
    'Tab reaches the button; Enter and Space run the action; the focus ring '
        'draws outside the button.',
    'The target grows to the platform minimum around the drawn size, and '
        'the glyph and the counter keep their size at any text scale.',
    'The hover and press change jumps when motion is reduced.',
  ],
);

const meta = Meta(StratumSortButton.new, argsType: SortButtonKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Sort button',
  path: CatalogFolder.buttons,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The styles the Figma SortButton set draws.
const _sortStyles = [
  StratumButtonStyle.ghost,
  StratumButtonStyle.outline,
  StratumButtonStyle.shaded,
];

/// The sizes the Figma set draws; the button has no other step.
const _sortSizes = [WidgetSize.small, WidgetSize.medium, WidgetSize.large];

const _sortLabel = SampleText(th: 'เรียงลำดับ', en: 'Sort');
const _priceLabel = SampleText(
  th: 'เรียงลำดับ ราคาต่ำไปสูง',
  en: 'Sort, price low to high',
);
const _newestLabel = SampleText(
  th: 'เรียงลำดับ ใหม่สุดก่อน',
  en: 'Sort, newest first',
);
const _dueLabel = SampleText(
  th: 'เรียงลำดับ ตามวันครบกำหนด',
  en: 'Sort, due date',
);
const _shoesTitle = SampleText(th: 'รองเท้าวิ่ง', en: 'Running shoes');
const _shoesInfo = SampleText(th: 'พบ 128 รายการ', en: '128 results');
const _commentsTitle = SampleText(th: 'ความคิดเห็น', en: 'Comments');
const _commentsInfo = SampleText(th: '56 ความคิดเห็น', en: '56 comments');
const _tasksTitle = SampleText(th: 'งานวันนี้', en: 'Today');
const _tasksInfo = SampleText(th: '7 งานที่ต้องทำ', en: '7 open tasks');

const _tooltipDetail = SampleText(
  th: 'จัดเรียงรายการใหม่',
  en: 'Reorder the list',
);

/// `None`, which shows the name, then a longer text, then an empty text that
/// turns the tooltip off.
final _tooltips = <Preset<String>>[
  const Preset.none(),
  Preset('Longer text', (context) => _tooltipDetail.of(context)),
  Preset('Off', (context) => ''),
];

/// A fresh set of knobs: one per constructor param, in constructor order.
SortButtonKnobsArgs _knobs() => SortButtonKnobsArgs(
  tooltip: presetKnob('tooltip', _tooltips),
  size: NullableEnumArg<WidgetSize>(null, name: 'size', values: _sortSizes),
  style: EnumArg<StratumButtonStyle>(
    StratumButtonStyle.ghost,
    name: 'style',
    values: _sortStyles,
  ),
  customSize: presetKnob('customSize', sortButtonCustomSizePresets),
  state: EnumArg<FullWidgetState>(
    FullWidgetState.normal,
    name: 'state',
    values: const [
      FullWidgetState.normal,
      FullWidgetState.hovered,
      FullWidgetState.pressed,
    ],
  ),
  customStyle: presetKnob('customStyle', sortButtonCustomStylePresets),
  metrics: presetKnob('metrics', sortButtonMetricsPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
SortButtonKnobsArgs _fixedKnobs() => SortButtonKnobsArgs.fixed(
  tooltip: _tooltips.first,
  customSize: sortButtonCustomSizePresets.first,
  customStyle: sortButtonCustomStylePresets.first,
  metrics: sortButtonMetricsPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumSortButton _frameChild(BuildContext context, SortButtonKnobsArgs args) =>
    const StratumSortButton(semanticLabel: 'Sort');

/// The button with a count, the Accessibility scenarios' component.
Widget _button(BuildContext context) => StratumSortButton(
  semanticLabel: _sortLabel.of(context),
  count: 3,
  onPressed: () {},
);

/// The looks the High contrast scenario names, with the cue that carries each
/// beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'มีจำนวน', en: 'Counted'),
    cue: const SampleText(
      th: 'ตัวเลขในตัวนับและชื่อของปุ่ม',
      en: 'The number in the counter and the button name',
    ),
    build: (context) => StratumSortButton(
      semanticLabel: _sortLabel.of(context),
      count: 3,
      style: StratumButtonStyle.outline,
      onPressed: () {},
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ปิดใช้งาน', en: 'Disabled'),
    cue: const SampleText(
      th: 'ความโปร่งใสครึ่งหนึ่ง และไม่มีวงโฟกัส',
      en: 'Half opacity and no focus ring',
    ),
    build: (context) => StratumSortButton(
      semanticLabel: _sortLabel.of(context),
      count: 3,
      disabled: true,
      onPressed: () {},
    ),
  ),
];

final _hoverTrigger = MotionTrigger(
  label: const SampleText(
    th: 'วางตัวชี้บนปุ่ม',
    en: 'Rest the pointer on the button',
  ),
  build: (context, triggered) => StratumSortButton(
    semanticLabel: _sortLabel.of(context),
    count: 3,
    style: StratumButtonStyle.outline,
    state: triggered ? FullWidgetState.hovered : FullWidgetState.normal,
    onPressed: () {},
  ),
);

/// Every style at every size, one section per style, each cell with and
/// without a count.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    for (final style in _sortStyles)
      VariantSection(
        title: style.name,
        cells: [
          for (final count in const [0, 3])
            for (final size in _sortSizes)
              VariantCell(
                caption:
                    '${size.name}, ${count == 0 ? 'no count' : 'count $count'}',
                child: StratumSortButton(
                  semanticLabel: _sortLabel.of(context),
                  count: count,
                  size: size,
                  style: style,
                  onPressed: () {},
                ),
              ),
        ],
      ),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumSortButton(
    semanticLabel: args.semanticLabel,
    count: args.count,
    size: args.size,
    style: args.style,
    showLeadingSpace: args.showLeadingSpace,
    showTrailingSpace: args.showTrailingSpace,
    tooltip: args.tooltip.build(context),
    customSize: args.customSize.build(context),
    state: args.state,
    disabled: args.disabled,
    themeMode: args.themeMode,
    onPressed: reportCallback(context, 'onPressed'),
    customStyle: args.customStyle.build(context),
    metrics: args.metrics.build(context),
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _button,
    motionTrigger: _hoverTrigger,
    states: _contrastStates,
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _shoesScenario = 'Shopping - ordering a product list';
const _commentsScenario = 'Social - ordering comments';
const _tasksScenario = 'Tasks - ordering a to-do list';

/// One toolbar of a screen: its [title] and [info] beside the [button].
Widget _toolbar(
  BuildContext context, {
  required SampleText title,
  required SampleText info,
  required Widget button,
}) => RowLayout(
  crossAxisAlignment: CrossAxisAlignment.center,
  gap: context.theme.space.sm,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    Expanded(
      child: ColumnLayout(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        gap: context.theme.space.xs2,
        children: [Text(title.of(context)), Text(info.of(context))],
      ),
    ),
    button,
  ],
);

Widget _shoesScene(BuildContext context) => _toolbar(
  context,
  title: _shoesTitle,
  info: _shoesInfo,
  button: StratumSortButton(
    semanticLabel: _priceLabel.of(context),
    count: 1,
    style: StratumButtonStyle.outline,
    showLeadingSpace: false,
    onPressed: () {},
  ),
);

Widget _commentsScene(BuildContext context) => _toolbar(
  context,
  title: _commentsTitle,
  info: _commentsInfo,
  button: StratumSortButton(
    semanticLabel: _newestLabel.of(context),
    count: 0,
    style: StratumButtonStyle.ghost,
    showLeadingSpace: false,
    onPressed: () {},
  ),
);

Widget _tasksScene(BuildContext context) => _toolbar(
  context,
  title: _tasksTitle,
  info: _tasksInfo,
  button: StratumSortButton(
    semanticLabel: _dueLabel.of(context),
    count: 1,
    style: StratumButtonStyle.shaded,
    showLeadingSpace: false,
    onPressed: () {},
  ),
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _shoesScenario, scene: _shoesScene),
    ExampleScenario(name: _commentsScenario, scene: _commentsScene),
    ExampleScenario(name: _tasksScenario, scene: _tasksScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
