import '../kit/figma_variant.dart';

import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_place.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_tooltip.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_pie_center.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_pie_detail.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_pie_slice.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_controller.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/pie_chart.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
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
import '../layout/layout_page.dart';
import '../shell/catalog_section.dart';
import 'chart_figma_examples.dart';
import 'pie_chart_knobs.dart';

part 'pie_chart.stories.g.dart';
part 'pie_chart.stories.usage.g.dart';

/// Slices named by their number, such as `Part 1`, one hue each from
/// [colors].
List<StratumPieSlice> _slices(
  BuildContext context,
  List<num> values,
  List<ColorEnum> colors,
) => [
  for (var part = 0; part < values.length; part++)
    StratumPieSlice(
      label: SampleText(
        th: 'ส่วนที่ ${part + 1}',
        en: 'Part ${part + 1}',
      ).of(context),
      value: values[part],
      color: colors[part % colors.length],
    ),
];

const _hues = [
  ColorEnum.red,
  ColorEnum.green,
  ColorEnum.blue,
  ColorEnum.amber,
  ColorEnum.violet,
];

@UsageExample.show()
Widget _example(BuildContext context) => const StratumPieChart(
  slices: [
    StratumPieSlice(label: 'Direct', value: 28, color: ColorEnum.red),
    StratumPieSlice(label: 'Organic', value: 22, color: ColorEnum.green),
    StratumPieSlice(label: 'Referral', value: 50, color: ColorEnum.blue),
  ],
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=40000541-16422',
  ),
  usage: _$usage,
  dos: [
    'Keep to a few slices, each with a distinct `label`; the chart reads '
        'each label and share aloud.',
    'Make the slices add up to the whole the reader expects.',
    'To show what each category is made of, give its slice `parts`. The outer '
        'ring holds the main categories, and each ring inward holds the parts '
        'of the ring outside it, inside the same angles. A usual sunburst '
        'chart has its categories inside; this chart has them outside.',
    'Pair each slice with a `StratumChartLegend` entry or a text label, '
        'since the angles carry no numbers, and tie the legend to the chart '
        'by one `StratumChartController`.',
  ],
  donts: [
    'Use it when the values do not add up to one whole; the bar chart takes '
        'that.',
    'Use it when the reader follows change over a sequence; the line chart '
        'takes that.',
    'Rely on `color` alone to tell slices apart.',
  ],
  accessibility: [
    'A screen reader reads one image named `Pie chart`, then steps through '
        'the slices with a swipe up or down, and reaches a node for each, '
        'such as `Food, 12,000, 50%`, formatted for the locale.',
    'A loading chart reads `Loading`, or its `loadingLabel`; an empty ring '
        'reads `No data`, or its `noDataLabel`.',
    'A part reads the names from its category down, such as `Food, Eating '
        'out, 4,080, 17%`.',
    'Every main category color meets 3:1 against the page in every bundled '
        'theme. The lighter shades of parts fall under it, so the center or '
        'the card names each part.',
    'Tab stops once at the chart. Left, Right, Home, and End read a slice on '
        'one ring, Down reads a part and Up what it is a part of, and Escape '
        'clears it.',
    'A mouse reads the slice it rests on, and a finger reads it with a tap '
        'or a sideways drag.',
    'The slices move and fade at once, and the loading shimmer stops, while '
        'reduced motion is on.',
    'The chart keeps its size at 200% text scale; the center takes a smaller '
        'size, then gives way to the card.',
  ],
);

const meta = Meta(StratumPieChart.new, argsType: PieChartKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Pie chart',
  path: CatalogFolder.chartAndGraphs,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

final _slicesPresets = <RequiredPreset<List<StratumPieSlice>>>[
  RequiredPreset(
    'Five slices',
    (context) => _slices(context, [28, 22, 18, 17, 15], _hues),
  ),
  RequiredPreset('Two slices', (context) => _slices(context, [60, 40], _hues)),
  RequiredPreset('One slice', (context) => _slices(context, [100], _hues)),
  RequiredPreset(
    'A zero slice',
    (context) => _slices(context, [50, 0, 30, 20], _hues),
  ),
  RequiredPreset('All zero', (context) => _slices(context, [0, 0, 0], _hues)),
  RequiredPreset('No slices', (context) => const []),
  RequiredPreset('With an icon', spendingPieSlices),
  RequiredPreset('Two rings', (context) => nestedSpending(context, depth: 2)),
  RequiredPreset('Three rings', nestedSpending),
];

final _styles = <Preset<WidgetStyle>>[
  const Preset.none(),
  Preset('Padded', _padded),
];

WidgetStyle _padded(BuildContext context) =>
    WidgetStyle(padding: SpaceDirectional.insetAll(context.theme.space.md));

/// A fresh set of knobs: one per constructor param, in constructor order.
PieChartKnobsArgs _knobs() => PieChartKnobsArgs(
  slices: requiredPresetKnob('slices', _slicesPresets),
  periodLabel: presetKnob('periodLabel', pieChartPeriodLabelPresets),
  formatValue: presetKnob('formatValue', pieChartFormatValuePresets),
  readerLabel: presetKnob('readerLabel', pieChartReaderLabelPresets),
  controller: presetKnob('controller', pieChartControllerPresets),
  center: presetKnob('center', pieChartCenterPresets),
  tooltip: presetKnob('tooltip', pieChartTooltipPresets),
  customSize: presetKnob('customSize', pieChartCustomSizePresets),
  loadingLabel: presetKnob('loadingLabel', pieChartLoadingLabelPresets),
  noDataLabel: presetKnob('noDataLabel', pieChartNoDataLabelPresets),
  chartTypeLabel: presetKnob('chartTypeLabel', pieChartChartTypeLabelPresets),
  semanticsLabel: presetKnob('semanticsLabel', pieChartSemanticsLabelPresets),
  customStyle: presetKnob('customStyle', _styles),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
PieChartKnobsArgs _fixedKnobs() => PieChartKnobsArgs.fixed(
  slices: _slicesPresets.first,
  periodLabel: pieChartPeriodLabelPresets.first,
  formatValue: pieChartFormatValuePresets.first,
  readerLabel: pieChartReaderLabelPresets.first,
  controller: pieChartControllerPresets.first,
  center: pieChartCenterPresets.first,
  tooltip: pieChartTooltipPresets.first,
  customSize: pieChartCustomSizePresets.first,
  loadingLabel: pieChartLoadingLabelPresets.first,
  noDataLabel: pieChartNoDataLabelPresets.first,
  chartTypeLabel: pieChartChartTypeLabelPresets.first,
  semanticsLabel: pieChartSemanticsLabelPresets.first,
  customStyle: _styles.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumPieChart _frameChild(BuildContext context, PieChartKnobsArgs args) =>
    StratumPieChart(slices: _slices(context, [1, 2, 3], _hues));

final $Playground = _Story(
  args: _knobs(),
  setup: (context, child, args) =>
      LayoutStoryScope(child: playgroundSetup(context, child, args)),
  builder: (context, args) => StratumPieChart(
    slices: args.slices.valueOf(context),
    periodLabel: args.periodLabel.build(context),
    formatValue: args.formatValue.build(context),
    readerLabel: args.readerLabel.build(context),
    controller: args.controller.build(context),
    showHover: args.showHover,
    detail: args.detail,
    center: args.center.build(context)!,
    tooltip: args.tooltip.build(context),
    onHighlightChanged: reportValue(context, 'onHighlightChanged'),
    onSelectionChanged: args.selectable
        ? reportValue(context, 'onSelectionChanged')
        : null,
    customSize: args.customSize.build(context),
    loading: args.loading,
    themeMode: args.themeMode,
    loadingLabel: args.loadingLabel.build(context),
    noDataLabel: args.noDataLabel.build(context),
    chartTypeLabel: args.chartTypeLabel.build(context),
    semanticsLabel: args.semanticsLabel.build(context),
    customStyle: args.customStyle.build(context),
  ),
);

/// [chart] showing one state, so no pointer or key changes it.
Widget _still(Widget chart) => ExcludeFocus(child: IgnorePointer(child: chart));

/// A 120 px chart of [values].
Widget _small(List<num> values, List<ColorEnum> colors) => _still(
  Builder(
    builder: (context) => StratumPieChart(
      slices: _slices(context, values, colors),
      customSize: 120,
    ),
  ),
);

/// A hue to sit beside [color] that is not [color] itself.
ColorEnum _partner(ColorEnum color) =>
    color == ColorEnum.gray ? ColorEnum.brand : ColorEnum.gray;

/// The hues of the five arcs Figma draws, in order.
const _figmaHues = [
  ColorEnum.red,
  ColorEnum.green,
  ColorEnum.amber,
  ColorEnum.blue,
  ColorEnum.teal,
];

/// A cell of a Figma variant, at its 350 px side.
VariantCell _figmaCell(String caption, Widget chart) => VariantCell(
  caption: caption,
  child: FigmaFrame(width: 350, child: _still(chart)),
);

/// A 350 px chart of [values], as a Figma variant draws it.
Widget _figmaChart(
  List<num> values,
  List<ColorEnum> colors, {
  bool loading = false,
}) => Builder(
  builder: (context) => StratumPieChart(
    slices: _slices(context, values, colors),
    customSize: 350,
    loading: loading,
  ),
);

/// The slices of one Figma `example`, and the node of each of its looks.
class _Example {
  const _Example({
    required this.number,
    required this.values,
    required this.colors,
    required this.normal,
    required this.hovered,
    required this.selected,
  });

  final int number;
  final List<num> values;
  final List<ColorEnum> colors;
  final String normal;

  /// One node for each slice, in slice order.
  final List<String> hovered;
  final List<String> selected;

  VariantCell normalCell() => _figmaCell(
    '🚦 state=NORMAL, 🔖 example=$number · $normal',
    _figmaChart(values, colors),
  );

  /// Every slice read, then every slice selected.
  List<VariantCell> heldCells() => [
    for (final (state, nodes) in [('HOVERED', hovered), ('SELECTED', selected)])
      for (final (index, node) in nodes.indexed)
        _figmaCell(
          '🚦 state=$state, 🔖 example=$number, '
          '🔖 slice=${index + 1} · $node',
          _HeldPie(
            slices: (context) => _slices(context, values, colors),
            place: StratumChartPlace.slice(index),
            selected: state == 'SELECTED',
          ),
        ),
  ];
}

const _examples = [
  _Example(
    number: 1,
    values: [20, 20, 20, 20, 20],
    colors: _figmaHues,
    normal: '40000548:331',
    hovered: [
      '40002796:61707',
      '40002796:61726',
      '40002796:61745',
      '40002796:61764',
      '40002796:61783',
    ],
    selected: [
      '40002796:61802',
      '40002796:61821',
      '40002796:61840',
      '40002796:61859',
      '40002796:61878',
    ],
  ),
  _Example(
    number: 2,
    values: [50, 30, 20],
    colors: [ColorEnum.blue, ColorEnum.teal, ColorEnum.violet],
    normal: '40001321:301078',
    hovered: ['40002796:61897', '40002796:61914', '40002796:61931'],
    selected: ['40002796:61948', '40002796:61965', '40002796:61982'],
  ),
  _Example(
    number: 3,
    values: [40, 25, 20, 15],
    colors: [ColorEnum.green, ColorEnum.amber, ColorEnum.red, ColorEnum.blue],
    normal: '40001321:301087',
    hovered: [
      '40002796:61999',
      '40002796:62017',
      '40002796:62035',
      '40002796:62053',
    ],
    selected: [
      '40002796:62071',
      '40002796:62089',
      '40002796:62107',
      '40002796:62125',
    ],
  ),
  _Example(
    number: 4,
    values: [25, 20, 18, 15, 12, 10],
    colors: [
      ColorEnum.blue,
      ColorEnum.teal,
      ColorEnum.violet,
      ColorEnum.green,
      ColorEnum.amber,
      ColorEnum.red,
    ],
    normal: '40001321:301097',
    hovered: [
      '40002796:62143',
      '40002796:62163',
      '40002796:62183',
      '40002796:62203',
      '40002796:62223',
      '40002796:62243',
    ],
    selected: [
      '40002796:62263',
      '40002796:62283',
      '40002796:62303',
      '40002796:62323',
      '40002796:62343',
      '40002796:62363',
    ],
  ),
  _Example(
    number: 5,
    values: [70, 30],
    colors: [ColorEnum.brand, ColorEnum.teal],
    normal: '40001321:301109',
    hovered: ['40002796:62383', '40002796:62399'],
    selected: ['40002796:62415', '40002796:62431'],
  ),
];

/// One Figma variant with more than one ring. Example 1 picks a category, and
/// example 2 a part of the first one.
class _RingVariant {
  const _RingVariant(
    this.state,
    this.example,
    this.slice,
    this.ring,
    this.nodeId,
  );

  final String state;
  final int example;

  /// The number of the picked item, or null for a look with none.
  final int? slice;
  final int ring;
  final String nodeId;

  VariantCell cell() {
    final place = switch (slice) {
      null => null,
      final slice when example == 1 => StratumChartPlace.slice(slice - 1),
      final slice => StratumChartPlace.slice(0, part: slice - 1),
    };
    final picked = slice == null ? '' : '🔖 slice=$slice, ';
    return _figmaCell(
      '🚦 state=$state, 🔖 example=$example, $picked🔢 ring=$ring · $nodeId',
      _HeldPie(
        slices: (context) => nestedSpending(context, depth: ring),
        place: place,
        selected: state == 'SELECTED',
      ),
    );
  }
}

const _ringVariants = <_RingVariant>[
  _RingVariant('NORMAL', 1, null, 2, '40002796:73395'),
  _RingVariant('HOVERED', 1, 1, 2, '40002796:73432'),
  _RingVariant('SELECTED', 1, 1, 2, '40002796:73469'),
  _RingVariant('NORMAL', 2, null, 2, '40002796:73506'),
  _RingVariant('HOVERED', 2, 2, 2, '40002796:73545'),
  _RingVariant('SELECTED', 2, 2, 2, '40002796:73584'),
  _RingVariant('NORMAL', 1, null, 3, '40002796:73623'),
];

/// The node of each size of the Figma `ChartPieCenter` set.
const _centerNodes = {
  WidgetSize.large: '40002783:491957',
  WidgetSize.medium: '40002783:492646',
  WidgetSize.small: '40002783:492653',
};

/// A 350 px chart that holds the item at [place] read, or selected; null
/// holds none.
class _HeldPie extends StatefulWidget {
  const _HeldPie({
    required this.slices,
    required this.place,
    this.selected = false,
    this.center = const StratumPieCenter(),
  });

  final List<StratumPieSlice> Function(BuildContext context) slices;
  final StratumChartPlace? place;
  final bool selected;
  final StratumPieCenter center;

  @override
  State<_HeldPie> createState() => _HeldPieState();
}

class _HeldPieState extends State<_HeldPie> {
  late final StratumChartController _controller = widget.selected
      ? StratumChartController(selected: widget.place)
      : (StratumChartController()..highlighted = widget.place);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => StratumPieChart(
    slices: widget.slices(context),
    controller: _controller,
    center: widget.center,
    customSize: 350,
  );
}

/// The Variants story: each hue, each look, and each size of the center.
Widget _variantsGrid() {
  final [first, ...others] = _examples;
  return VariantsGrid(
    sections: [
      VariantSection(
        title: 'color',
        cells: [
          for (final color in ColorEnum.values)
            VariantCell(
              caption: color.name,
              child: _small(const [60, 40], [color, _partner(color)]),
            ),
        ],
      ),
      VariantSection(
        title: 'look',
        cells: [
          first.normalCell(),
          VariantCell(caption: 'one slice', child: _small(const [100], _hues)),
          VariantCell(
            caption: 'a zero slice',
            child: _small(const [50, 0, 30, 20], _hues),
          ),
          _figmaCell(
            '🚦 state=EMPTY, 🔖 example=-- · 40000541:16425',
            _figmaChart(const [0, 0], _figmaHues),
          ),
          _figmaCell(
            '🚦 state=LOADING, 🔖 example=-- · 40000541:123393',
            _figmaChart(const [1, 2], _figmaHues, loading: true),
          ),
        ],
      ),
      VariantSection(title: 'example 1', cells: first.heldCells()),
      for (final example in others)
        VariantSection(
          title: 'example ${example.number}',
          cells: [example.normalCell(), ...example.heldCells()],
        ),
      VariantSection(
        title: 'rings',
        cells: [for (final variant in _ringVariants) variant.cell()],
      ),
      VariantSection(
        title: 'center size',
        cells: [
          for (final MapEntry(key: size, value: node) in _centerNodes.entries)
            _figmaCell(
              '📐 size=${size.name.toUpperCase()} · $node',
              _HeldPie(
                slices: spendingPieSlices,
                place: const StratumChartPlace.slice(0),
                center: StratumPieCenter(size: size),
              ),
            ),
        ],
      ),
    ],
  );
}

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => _variantsGrid(),
);

const _loadingWord = SampleText(th: 'กำลังโหลด', en: 'Loading');

/// The sideways drag that reads slice after slice has a tap and keys beside
/// it.
const _tapAlternative = GestureAlternative(
  gesture: SampleText(
    th: 'ลากนิ้วไปด้านข้างบนวงแหวน',
    en: 'Drag sideways across the ring',
  ),
  alternative: SampleText(
    th: 'แตะชิ้นที่ต้องการ หรือกด Tab ไปที่กราฟแล้วกดลูกศรซ้ายหรือขวา',
    en: 'Tap the slice you want, or Tab to the chart and press Left or Right',
  ),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: (context) =>
        StratumPieChart(slices: _slices(context, [28, 22, 18, 17, 15], _hues)),
    gestureAlternatives: const [_tapAlternative],
    states: [
      AccessibilityState(
        name: _loadingWord,
        cue: const SampleText(
          th: 'หน้าจออ่านว่ากำลังโหลด และวงแหวนเป็นเงาวิบวับ',
          en: 'A screen reader reads Loading, and the ring is a shimmer',
        ),
        build: (context) => StratumPieChart(
          slices: _slices(context, [1, 2], _hues),
          loading: true,
        ),
      ),
    ],
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

final $Example = _Story(
  scenarios: [ExampleGalleryScenario(examples: pieChartExamples)],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
