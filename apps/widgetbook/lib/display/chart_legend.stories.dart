import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_bar.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_place.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_point.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_series.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/bar_chart.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_controller.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_legend.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/line_chart.dart';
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
import 'chart_legend_knobs.dart';

part 'chart_legend.stories.g.dart';
part 'chart_legend.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) =>
    const StratumChartLegend(label: 'Direct', value: '28%');

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=40000541-4123',
  ),
  usage: _$usage,
  dos: [
    'Give the legend the same `color` the chart draws its series in.',
    'Keep the label to short, parallel terms from the data, such as '
        '`Orders` and `Returns`.',
    'List the legends in the same order as the series.',
    'Set `loading` while the series names arrive, so the key keeps its '
        'place.',
    'Give the legend the chart\'s `controller` and a `place`, so a mouse on '
        'either lights both.',
  ],
  donts: [
    'Use it when every series is labeled directly on the chart.',
    'Rely on the dot color alone; the label names the series.',
    'Use it for a status that stands alone; the status indicator takes '
        'that.',
  ],
  accessibility: [
    'A screen reader reads one node, the label then the value, such as '
        '`Direct, 28%`; the dot adds none.',
    'A loading legend reads `Loading`.',
    'An entry tied to a chart that takes a selection is a button that says '
        '`selected`; Tab stops at it, and Enter or Space picks. Any other '
        'entry takes no focus and no tap.',
    'The loading shimmer stops while reduced motion is on.',
    'A long text wraps at 200% text scale and never overflows.',
  ],
);

const meta = Meta(StratumChartLegend.new, argsType: ChartLegendKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Chart legend',
  path: CatalogFolder.chartAndGraphs,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

const _other = SampleText(th: 'อื่นๆ', en: 'Other');
const _direct = SampleText(th: 'ทางตรง', en: 'Direct');
const _orders = SampleText(th: 'คำสั่งซื้อ', en: 'Orders');
const _long = SampleText(
  th: 'ค้นหาทางธรรมชาติจากเครื่องมือค้นหา',
  en: 'Organic search from every engine',
);

final _labels = <RequiredPreset<String>>[
  RequiredPreset('Short', (context) => _direct.of(context)),
  RequiredPreset('Orders', (context) => _orders.of(context)),
  RequiredPreset('Long', (context) => _long.of(context)),
];

final _values = <Preset<String>>[
  Preset('Percent', (context) => '28%'),
  Preset('Count', (context) => '1,240'),
  const Preset.none(),
];

final _styles = <Preset<WidgetStyle>>[
  const Preset.none(),
  Preset('Padded', _padded),
];

WidgetStyle _padded(BuildContext context) => WidgetStyle(
  padding: SpaceDirectional.insetSymmetric(
    horizontal: context.theme.space.sm,
    vertical: context.theme.space.xs,
  ),
);

/// A fresh set of knobs: one per constructor param, in constructor order.
ChartLegendKnobsArgs _knobs() => ChartLegendKnobsArgs(
  label: requiredPresetKnob('label', _labels),
  value: presetKnob('value', _values),
  controller: presetKnob('controller', chartLegendControllerPresets),
  place: presetKnob('place', chartLegendPlacePresets),
  size: NullableEnumArg<WidgetSize>(
    null,
    values: const [WidgetSize.small, WidgetSize.medium],
  ),
  customWidth: presetKnob('customWidth', chartLegendCustomWidthPresets),
  customHeight: presetKnob('customHeight', chartLegendCustomHeightPresets),
  customStyle: presetKnob('customStyle', _styles),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
ChartLegendKnobsArgs _fixedKnobs() => ChartLegendKnobsArgs.fixed(
  label: _labels.first,
  value: _values.first,
  controller: chartLegendControllerPresets.first,
  place: chartLegendPlacePresets.first,
  customWidth: chartLegendCustomWidthPresets.first,
  customHeight: chartLegendCustomHeightPresets.first,
  customStyle: _styles.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumChartLegend _frameChild(
  BuildContext context,
  ChartLegendKnobsArgs args,
) => const StratumChartLegend(label: 'Direct', value: '28%');

/// [legend] under a chart of two lines on [controller].
Widget _underChart(
  BuildContext context,
  StratumChartController controller,
  Widget legend, {
  required ThemeMode? themeMode,
}) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  gap: context.theme.space.sm,
  children: [
    SizedBox(
      width: 360,
      child: StratumLineChart(
        themeMode: themeMode,
        controller: controller,
        series: [
          for (final (color, values) in const [
            (ColorEnum.brand, [12, 30, 24, 40]),
            (ColorEnum.amber, [20, 18, 26, 22]),
          ])
            StratumLineSeries(
              color: color,
              points: [
                for (final (day, value) in values.indexed)
                  StratumLinePoint(
                    date: DateTime(2026, 1, 1 + day),
                    value: value,
                  ),
              ],
            ),
        ],
        from: DateTime(2026),
        to: DateTime(2026, 1, 4),
        onSelectionChanged: reportValue(context, 'onSelectionChanged'),
      ),
    ),
    legend,
  ],
);

final $Playground = _Story(
  args: _knobs(),
  setup: (context, child, args) => LayoutStoryScope(
    child: playgroundSetup(
      context,
      Builder(
        builder: (context) => switch (args.controller.build(context)) {
          final controller? => _underChart(
            context,
            controller,
            child,
            themeMode: args.themeMode,
          ),
          null => child,
        },
      ),
      args,
    ),
  ),
  builder: (context, args) {
    final controller = args.controller.build(context);
    final place = args.place.build(context);
    // The legend takes both or neither.
    final isTied = controller != null && place != null;
    return StratumChartLegend(
      color: args.color,
      label: args.label.valueOf(context),
      value: args.value.build(context),
      controller: isTied ? controller : null,
      place: isTied ? place : null,
      size: args.size,
      customWidth: args.customWidth.build(context),
      customHeight: args.customHeight.build(context),
      loading: args.loading,
      themeMode: args.themeMode,
      customStyle: args.customStyle.build(context),
    );
  },
);

/// Figma's name of the legend variant that draws a green dot.
const _normalVariant = '📐 size=SMALL, 🚦 state=NORMAL · 40000541:4124';

/// A state a tied entry takes from its chart, by Figma's name for it.
enum _TiedState {
  hovered(readBar: 0),
  selected(pickedBar: 0),
  faded(readBar: 1);

  const _TiedState({this.readBar, this.pickedBar});

  /// The bar the chart reads, and the one it has picked.
  final int? readBar;
  final int? pickedBar;
}

/// An entry of [size] in [state], tied to a small chart of two bars, beside the
/// entry of the other bar.
class _TiedLegend extends StatefulWidget {
  const _TiedLegend({required this.size, required this.state});

  final WidgetSize size;
  final _TiedState state;

  @override
  State<_TiedLegend> createState() => _TiedLegendState();
}

class _TiedLegendState extends State<_TiedLegend> {
  late final StratumChartController _controller = StratumChartController(
    selected: _barAt(widget.state.pickedBar),
  )..highlighted = _barAt(widget.state.readBar);

  static StratumChartPlace? _barAt(int? index) =>
      index == null ? null : StratumChartPlace.bar(index);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ColumnLayout(
    mainAxisSize: MainAxisSize.min,
    gap: context.theme.space.xs,
    children: [
      SizedBox(
        width: 200,
        child: StratumBarChart(
          controller: _controller,
          bars: [
            const StratumBar(
              label: 'Legend',
              value: 30,
              color: ColorEnum.green,
            ),
            StratumBar(
              label: _other.of(context),
              value: 70,
              color: ColorEnum.gray,
            ),
          ],
          from: DateTime(2026),
          to: DateTime(2026, 1, 2),
          layout: StratumChartLayout.compact,
          showTopDates: false,
          showBottomDates: false,
          customHeight: 60,
          tooltip: null,
          onSelectionChanged: (_) {},
        ),
      ),
      WrapLayout(
        gap: context.theme.space.sm,
        children: [
          for (final (index, color, label, value) in [
            (0, ColorEnum.green, 'Legend', '30%'),
            (1, ColorEnum.gray, _other.of(context), '70%'),
          ])
            StratumChartLegend(
              controller: _controller,
              place: StratumChartPlace.bar(index),
              color: color,
              label: label,
              value: value,
              size: widget.size,
            ),
        ],
      ),
    ],
  );
}

/// The Variants story: each hue, and each look.
Widget _variantsGrid() => VariantsGrid(
  sections: [
    VariantSection(
      title: 'color',
      cells: [
        for (final color in ColorEnum.values)
          VariantCell(
            caption: color == ColorEnum.green ? _normalVariant : color.name,
            child: StratumChartLegend(
              color: color,
              label: 'Legend',
              value: '30%',
            ),
          ),
      ],
    ),
    const VariantSection(
      title: 'look',
      cells: [
        VariantCell(
          caption: _normalVariant,
          child: StratumChartLegend(
            color: ColorEnum.green,
            label: 'Legend',
            value: '30%',
          ),
        ),
        VariantCell(
          caption: 'label only',
          child: StratumChartLegend(label: 'Legend'),
        ),
        VariantCell(
          caption: '📐 size=SMALL, 🚦 state=LOADING · 40000541:4128',
          child: StratumChartLegend(
            color: ColorEnum.green,
            label: 'Legend',
            value: '30%',
            loading: true,
          ),
        ),
        VariantCell(
          caption: '📐 size=MEDIUM, 🚦 state=NORMAL · 40002783:492580',
          child: StratumChartLegend(
            color: ColorEnum.green,
            label: 'Legend',
            value: '30%',
            size: WidgetSize.medium,
          ),
        ),
        VariantCell(
          caption: '📐 size=MEDIUM, 🚦 state=LOADING · 40002783:492584',
          child: StratumChartLegend(
            color: ColorEnum.green,
            label: 'Legend',
            value: '30%',
            size: WidgetSize.medium,
            loading: true,
          ),
        ),
      ],
    ),
    VariantSection(
      title: 'tied to a chart',
      cells: [
        for (final (name, size) in const [
          ('SMALL', WidgetSize.small),
          ('MEDIUM', WidgetSize.medium),
        ])
          for (final state in _TiedState.values)
            VariantCell(
              caption: '📐 size=$name, 🚦 state=${state.name.toUpperCase()}',
              // A cell shows one state, so no pointer or key changes it.
              child: ExcludeFocus(
                child: IgnorePointer(
                  child: _TiedLegend(size: size, state: state),
                ),
              ),
            ),
      ],
    ),
  ],
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => _variantsGrid(),
);

const _loadingWord = SampleText(th: 'กำลังโหลด', en: 'Loading');

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: (context) =>
        StratumChartLegend(label: _direct.of(context), value: '28%'),
    states: [
      AccessibilityState(
        name: _loadingWord,
        cue: const SampleText(
          th: 'หน้าจออ่านว่ากำลังโหลด และจุดกับข้อความเป็นเงาวิบวับ',
          en:
              'A screen reader reads Loading, and the dot and text are a '
              'shimmer',
        ),
        build: (context) =>
            StratumChartLegend(label: _direct.of(context), loading: true),
      ),
    ],
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

final $Example = _Story(
  scenarios: [ExampleGalleryScenario(examples: chartLegendExamples)],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
