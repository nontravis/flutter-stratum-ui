import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/filter_button/filter_button.dart';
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
import 'filter_button_knobs.dart';

part 'filter_button.stories.g.dart';
part 'filter_button.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) =>
    StratumFilterButton(semanticLabel: 'Filters', count: 3, onPressed: () {});

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=3734-4083',
  ),
  usage: _$usage,
  dos: [
    'Name the panel it opens, such as "Filters": no text shows, so the name '
        'is all a screen reader hears.',
    'Pass the number of filters that are on as the count, so the applied '
        'criteria stay visible after the panel closes.',
    'Show the panel from the press; the button opens nothing itself.',
  ],
  donts: [
    'Use it to reorder the list; that takes the SortButton.',
    'Use it when the options always sit inline with no panel.',
    'Put the count in the label; the counter is not read as part of the name, '
        'so the count reaches the screen reader as the value.',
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

const meta = Meta(StratumFilterButton.new, argsType: FilterButtonKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Filter button',
  path: CatalogFolder.buttons,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The styles the Figma FilterButton set draws.
const _filterStyles = [
  StratumButtonStyle.ghost,
  StratumButtonStyle.outline,
  StratumButtonStyle.shaded,
];

/// The sizes the Figma set draws; the button has no other step.
const _filterSizes = [WidgetSize.small, WidgetSize.medium, WidgetSize.large];

const _filterLabel = SampleText(th: 'ตัวกรอง', en: 'Filters');
const _shoesTitle = SampleText(th: 'รองเท้าวิ่ง', en: 'Running shoes');
const _shoesInfo = SampleText(th: 'พบ 128 รายการ', en: '128 results');
const _rolesTitle = SampleText(th: 'ตำแหน่งที่เปิดรับ', en: 'Open roles');
const _rolesInfo = SampleText(th: 'ทั้งหมด 24 ตำแหน่ง', en: '24 roles');
const _filesTitle = SampleText(th: 'สัญญา', en: 'Contracts');
const _filesInfo = SampleText(th: 'ไฟล์ PDF 9 ไฟล์', en: '9 PDF files');

const _tooltipDetail = SampleText(th: 'กรองรายการ', en: 'Narrow the list');

/// `None`, which shows the name, then a longer text, then an empty text that
/// turns the tooltip off.
final _tooltips = <Preset<String>>[
  const Preset.none(),
  Preset('Longer text', (context) => _tooltipDetail.of(context)),
  Preset('Off', (context) => ''),
];

/// A fresh set of knobs: one per constructor param, in constructor order.
FilterButtonKnobsArgs _knobs() => FilterButtonKnobsArgs(
  tooltip: presetKnob('tooltip', _tooltips),
  size: NullableEnumArg<WidgetSize>(null, name: 'size', values: _filterSizes),
  style: EnumArg<StratumButtonStyle>(
    StratumButtonStyle.ghost,
    name: 'style',
    values: _filterStyles,
  ),
  customSize: presetKnob('customSize', filterButtonCustomSizePresets),
  state: EnumArg<FullWidgetState>(
    FullWidgetState.normal,
    name: 'state',
    values: const [
      FullWidgetState.normal,
      FullWidgetState.hovered,
      FullWidgetState.pressed,
    ],
  ),
  customStyle: presetKnob('customStyle', filterButtonCustomStylePresets),
  metrics: presetKnob('metrics', filterButtonMetricsPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
FilterButtonKnobsArgs _fixedKnobs() => FilterButtonKnobsArgs.fixed(
  tooltip: _tooltips.first,
  customSize: filterButtonCustomSizePresets.first,
  customStyle: filterButtonCustomStylePresets.first,
  metrics: filterButtonMetricsPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumFilterButton _frameChild(
  BuildContext context,
  FilterButtonKnobsArgs args,
) => const StratumFilterButton(semanticLabel: 'Filters');

/// The button with a count, the Accessibility scenarios' component.
Widget _button(BuildContext context) => StratumFilterButton(
  semanticLabel: _filterLabel.of(context),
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
    build: (context) => StratumFilterButton(
      semanticLabel: _filterLabel.of(context),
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
    build: (context) => StratumFilterButton(
      semanticLabel: _filterLabel.of(context),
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
  build: (context, triggered) => StratumFilterButton(
    semanticLabel: _filterLabel.of(context),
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
    for (final style in _filterStyles)
      VariantSection(
        title: style.name,
        cells: [
          for (final count in const [0, 3])
            for (final size in _filterSizes)
              VariantCell(
                caption:
                    '${size.name}, ${count == 0 ? 'no count' : 'count $count'}',
                child: StratumFilterButton(
                  semanticLabel: _filterLabel.of(context),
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
  builder: (context, args) => StratumFilterButton(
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

const _shoesScenario = 'Shopping - narrowing a product list';
const _rolesScenario = 'Jobs - browsing open roles';
const _filesScenario = 'Documents - narrowing files by type';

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
  button: StratumFilterButton(
    semanticLabel: _filterLabel.of(context),
    count: 3,
    style: StratumButtonStyle.outline,
    showLeadingSpace: false,
    onPressed: () {},
  ),
);

Widget _rolesScene(BuildContext context) => _toolbar(
  context,
  title: _rolesTitle,
  info: _rolesInfo,
  button: StratumFilterButton(
    semanticLabel: _filterLabel.of(context),
    count: 0,
    style: StratumButtonStyle.ghost,
    showLeadingSpace: false,
    onPressed: () {},
  ),
);

Widget _filesScene(BuildContext context) => _toolbar(
  context,
  title: _filesTitle,
  info: _filesInfo,
  button: StratumFilterButton(
    semanticLabel: _filterLabel.of(context),
    count: 1,
    style: StratumButtonStyle.shaded,
    showLeadingSpace: false,
    onPressed: () {},
  ),
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _shoesScenario, scene: _shoesScene),
    ExampleScenario(name: _rolesScenario, scene: _rolesScene),
    ExampleScenario(name: _filesScenario, scene: _filesScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
