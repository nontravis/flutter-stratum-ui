import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_place.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_tooltip.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_share.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_controller.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/share_bar.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/callback_report.dart';
import '../kit/custom_size_presets.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/example_gallery.dart';
import '../kit/example_scenario.dart';
import '../kit/figma_variant.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/style_presets.dart';
import '../kit/variants_grid.dart';
import '../layout/layout_page.dart';
import '../shell/catalog_section.dart';
import 'chart_figma_examples.dart';
import 'share_bar_knobs.dart';

part 'share_bar.stories.g.dart';
part 'share_bar.stories.usage.g.dart';

@UsageExample.show()
Widget _spendingSplit(BuildContext context) => const SizedBox(
  width: 320,
  child: StratumShareBar(
    shares: [
      StratumShare(label: 'Rent', value: 8400, color: ColorEnum.violet),
      StratumShare(label: 'Family', value: 7200, color: ColorEnum.orange),
      StratumShare(label: 'Food', value: 4800, color: ColorEnum.blue),
      StratumShare(label: 'Travel', value: 3600, color: ColorEnum.teal),
    ],
    periodLabel: 'March 2026',
  ),
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=40002796-94192',
  ),
  usage: _$usage,
  dos: [
    'Use it where a card or a phone screen has no room for a pie chart.',
    'Give 2 to 6 parts, and group the smallest into one named `Other`.',
    'Give a share `parts` to show what it is made of: the top row holds the '
        'categories, the second row the parts of each, and the third row the '
        'parts of those parts.',
    'Put a tied `StratumChartLegend` entry for each share under it, since '
        'color alone names no part.',
    'Give it a parent with a bounded width, or set `customWidth`.',
  ],
  donts: [
    'Use it for progress towards a goal or for the stage reached; '
        '`StratumSegmentedBar`, the stage progress bar, fills one stage at a '
        'time, while this bar splits one whole.',
    'Use it to compare several wholes, such as two months; the bar chart '
        'takes that.',
    'Write inside the parts, since a small share has no room for text.',
  ],
  accessibility: [
    'A screen reader reads `Share bar`, then one adjustable node, `Read '
        'values` or its `readerLabel`, that steps through the parts with a '
        'swipe up or down, then one node per part with its name, value, and '
        'share, such as `Food, 4,800, 20%`.',
    'A loading bar reads `Loading`, or its `loadingLabel`; an empty one reads '
        '`No data`, or its `noDataLabel`.',
    'Tab stops once at the bar. Left, Right, Home, and End read a part, Down '
        'reads a part and Up what it is a part of, and Escape closes its card.',
    'With `onSelectionChanged`, a double tap on the adjustable node or on a '
        'part node, or Enter or Space, selects the part.',
    'A mouse reads the part it rests on, and a finger reads it with a tap or '
        'a sideways drag.',
    'The part read is told apart by the fade and the card, not by color '
        'alone.',
    'The parts move to new widths at once, and the shimmer stops, while '
        'reduced motion is on.',
  ],
);

const meta = Meta(StratumShareBar.new, argsType: ShareBarKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Share bar',
  path: CatalogFolder.chartAndGraphs,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The parts of a sample, in order; a count of parts takes that many.
const _parts = [
  (SampleText(th: 'ค่าเช่า', en: 'Rent'), ColorEnum.violet),
  (SampleText(th: 'ครอบครัว', en: 'Family'), ColorEnum.orange),
  (SampleText(th: 'อาหาร', en: 'Food'), ColorEnum.blue),
  (SampleText(th: 'เดินทาง', en: 'Travel'), ColorEnum.teal),
  (SampleText(th: 'ช้อปปิง', en: 'Shopping'), ColorEnum.pink),
  (SampleText(th: 'อื่นๆ', en: 'Other'), ColorEnum.yellow),
];

/// The shares Figma draws, by the count of parts.
const _figmaValues = <int, List<num>>{
  2: [65, 35],
  3: [50, 30, 20],
  4: [35, 30, 20, 15],
  5: [35, 25, 20, 12, 8],
  6: [34, 26, 18, 12, 8, 2],
};

/// One share for each of [values], named and colored in the order of the
/// sample parts.
List<StratumShare> _shares(BuildContext context, List<num> values) => [
  for (var part = 0; part < values.length; part++)
    StratumShare(
      label: _parts[part].$1.of(context),
      value: values[part],
      color: _parts[part].$2,
    ),
];

final _sharePresets = <RequiredPreset<List<StratumShare>>>[
  RequiredPreset(
    'Four parts',
    (context) => _shares(context, [8400, 7200, 4800, 3600]),
  ),
  RequiredPreset('Two rows', (context) => nestedShares(context, depth: 2)),
  RequiredPreset('Three rows', nestedShares),
  RequiredPreset('Two parts', (context) => _shares(context, [65, 35])),
  RequiredPreset('Six parts', (context) => _shares(context, _figmaValues[6]!)),
  RequiredPreset('A tiny part', (context) => _shares(context, [900, 99, 1])),
  RequiredPreset('A zero part', (context) => _shares(context, [50, 0, 50])),
  RequiredPreset('All zero', (context) => _shares(context, [0, 0])),
  RequiredPreset('No parts', (context) => const []),
];

final _periodLabels = <Preset<String>>[
  const Preset.none(),
  Preset(
    'Sample word',
    const SampleText(th: 'มีนาคม 2569', en: 'March 2026').of,
  ),
];

final _formatValues = <Preset<String Function(num value)>>[
  const Preset.none(),
  Preset('With a unit', (context) {
    final unit = const SampleText(th: 'บาท', en: 'baht').of(context);
    return (value) => '${value.round()} $unit';
  }),
];

/// `None`, then a word to read in place of a built-in one.
List<Preset<String>> _words(SampleText word) => [
  const Preset.none(),
  Preset('Sample word', word.of),
];

final _loadingLabels = _words(
  const SampleText(th: 'รอสักครู่', en: 'Please wait'),
);
final _noDataLabels = _words(
  const SampleText(th: 'ไม่มีอะไรแสดง', en: 'Nothing to show'),
);
final _chartTypeLabels = _words(const SampleText(th: 'สัดส่วน', en: 'Split'));
final _semanticsLabels = _words(
  const SampleText(th: 'รายจ่ายเดือนมีนาคม', en: 'Spending in March'),
);
final _readerLabels = _words(const SampleText(th: 'อ่านค่า', en: 'Values'));

final _controllers = <Preset<StratumChartController>>[
  const Preset.none(),
  Preset(
    'Reads the second part',
    (context) => LayoutStoryScope.held(
      context,
      () =>
          StratumChartController()
            ..highlighted = const StratumChartPlace.slice(1),
    ),
  ),
];

final _customWidths = customSizePresets(const [160.0, 320.0]);

final _customHeights = customSizePresets(const [8.0, 24.0]);

/// A fresh set of knobs: one per constructor param, in constructor order.
ShareBarKnobsArgs _knobs() => ShareBarKnobsArgs(
  shares: requiredPresetKnob('shares', _sharePresets),
  periodLabel: presetKnob('periodLabel', _periodLabels),
  formatValue: presetKnob('formatValue', _formatValues),
  loadingLabel: presetKnob('loadingLabel', _loadingLabels),
  noDataLabel: presetKnob('noDataLabel', _noDataLabels),
  chartTypeLabel: presetKnob('chartTypeLabel', _chartTypeLabels),
  semanticsLabel: presetKnob('semanticsLabel', _semanticsLabels),
  readerLabel: presetKnob('readerLabel', _readerLabels),
  controller: presetKnob('controller', _controllers),
  tooltip: presetKnob('tooltip', shareBarTooltipPresets),
  customWidth: presetKnob('customWidth', _customWidths),
  customHeight: presetKnob('customHeight', _customHeights),
  customStyle: presetKnob('customStyle', widgetStylePresets),
  selectable: BoolArg(false),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
ShareBarKnobsArgs _fixedKnobs() => ShareBarKnobsArgs.fixed(
  shares: _sharePresets.first,
  periodLabel: _periodLabels.first,
  formatValue: _formatValues.first,
  loadingLabel: _loadingLabels.first,
  noDataLabel: _noDataLabels.first,
  chartTypeLabel: _chartTypeLabels.first,
  semanticsLabel: _semanticsLabels.first,
  readerLabel: _readerLabels.first,
  controller: _controllers.first,
  tooltip: shareBarTooltipPresets.first,
  customWidth: _customWidths.first,
  customHeight: _customHeights.first,
  customStyle: widgetStylePresets.first,
);

/// Gives a bar the bounded width it needs.
Widget _sized(Widget bar) => SizedBox(width: 320, child: bar);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumShareBar _frameChild(BuildContext context, ShareBarKnobsArgs args) =>
    StratumShareBar(shares: _shares(context, _figmaValues[3]!));

final $Playground = _Story(
  args: _knobs(),
  setup: (context, child, args) =>
      LayoutStoryScope(child: playgroundSetup(context, child, args)),
  builder: (context, args) => StratumShareBar(
    shares: args.shares.valueOf(context),
    periodLabel: args.periodLabel.build(context),
    formatValue: args.formatValue.build(context),
    loadingLabel: args.loadingLabel.build(context),
    noDataLabel: args.noDataLabel.build(context),
    chartTypeLabel: args.chartTypeLabel.build(context),
    semanticsLabel: args.semanticsLabel.build(context),
    readerLabel: args.readerLabel.build(context),
    controller: args.controller.build(context),
    showHover: args.showHover,
    tooltip: args.tooltip.build(context),
    size: args.size,
    customWidth: args.customWidth.build(context),
    customHeight: args.customHeight.build(context),
    loading: args.loading,
    themeMode: args.themeMode,
    onHighlightChanged: reportValue(context, 'onHighlightChanged'),
    onSelectionChanged: args.selectable
        ? reportValue(context, 'onSelectionChanged')
        : null,
    customStyle: args.customStyle.build(context),
  ),
);

/// What the Figma `state` property of a variant says.
enum _State { normal, empty, loading, hovered, selected }

/// One variant of the Figma `ShareBar` set.
class _Variant {
  const _Variant(
    this.size,
    this.state,
    this.parts,
    this.nodeId, {
    this.rows = 1,
  });

  final WidgetSize size;
  final _State state;

  /// The count of parts, or null for a look with none.
  final int? parts;
  final String nodeId;

  /// How many levels of parts the variant draws.
  final int rows;

  VariantCell cell() => VariantCell(
    caption:
        '📐 size=${size.name.toUpperCase()}, '
        '🚦 state=${state.name.toUpperCase()}, '
        '🔢 part=${parts ?? '--'}, '
        '🔢 row=$rows · $nodeId',
    child: FigmaFrame(
      width: 320,
      // A cell shows one state, so it takes no pointer and no focus.
      child: ExcludeFocus(
        child: IgnorePointer(child: _HeldBar(variant: this)),
      ),
    ),
  );
}

/// The bar of [variant], holding the part Figma reads or selects.
class _HeldBar extends StatefulWidget {
  const _HeldBar({required this.variant});

  final _Variant variant;

  @override
  State<_HeldBar> createState() => _HeldBarState();
}

class _HeldBarState extends State<_HeldBar> {
  /// The second part of the first category.
  static const _place = StratumChartPlace.slice(0, part: 1);

  late final StratumChartController? _controller =
      switch (widget.variant.state) {
        _State.hovered => StratumChartController()..highlighted = _place,
        _State.selected => StratumChartController(selected: _place),
        _State.normal || _State.empty || _State.loading => null,
      };

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final _Variant(:size, :state, :parts, :rows) = widget.variant;
    return StratumShareBar(
      shares: switch (state) {
        _State.empty => const [],
        _ when rows > 1 => nestedShares(context, depth: rows),
        _ => _shares(context, _figmaValues[parts ?? 3]!),
      },
      size: size,
      loading: state == _State.loading,
      controller: _controller,
    );
  }
}

const _variants = <_Variant>[
  _Variant(WidgetSize.small, _State.normal, 2, '40002796:94045'),
  _Variant(WidgetSize.small, _State.normal, 3, '40002796:94050'),
  _Variant(WidgetSize.small, _State.normal, 4, '40002796:94057'),
  _Variant(WidgetSize.small, _State.normal, 5, '40002796:94066'),
  _Variant(WidgetSize.small, _State.normal, 6, '40002796:94077'),
  _Variant(WidgetSize.small, _State.empty, null, '40002796:94090'),
  _Variant(WidgetSize.small, _State.loading, null, '40002796:94092'),
  _Variant(WidgetSize.small, _State.normal, 3, '40002809:493007', rows: 2),
  _Variant(WidgetSize.medium, _State.normal, 2, '40002796:94094'),
  _Variant(WidgetSize.medium, _State.normal, 3, '40002796:94099'),
  _Variant(WidgetSize.medium, _State.normal, 4, '40002796:94106'),
  _Variant(WidgetSize.medium, _State.normal, 5, '40002796:94115'),
  _Variant(WidgetSize.medium, _State.normal, 6, '40002796:94126'),
  _Variant(WidgetSize.medium, _State.empty, null, '40002796:94139'),
  _Variant(WidgetSize.medium, _State.loading, null, '40002796:94141'),
  _Variant(WidgetSize.medium, _State.normal, 3, '40002809:493031', rows: 2),
  _Variant(WidgetSize.medium, _State.hovered, 3, '40002809:493079', rows: 2),
  _Variant(WidgetSize.medium, _State.selected, 3, '40002809:493103', rows: 2),
  _Variant(WidgetSize.medium, _State.normal, 3, '40002809:493127', rows: 3),
  _Variant(WidgetSize.large, _State.normal, 2, '40002796:94143'),
  _Variant(WidgetSize.large, _State.normal, 3, '40002796:94148'),
  _Variant(WidgetSize.large, _State.normal, 4, '40002796:94155'),
  _Variant(WidgetSize.large, _State.normal, 5, '40002796:94164'),
  _Variant(WidgetSize.large, _State.normal, 6, '40002796:94175'),
  _Variant(WidgetSize.large, _State.empty, null, '40002796:94188'),
  _Variant(WidgetSize.large, _State.loading, null, '40002796:94190'),
  _Variant(WidgetSize.large, _State.normal, 3, '40002809:493055', rows: 2),
];

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => VariantsGrid(
    sections: [
      for (final size in const [
        WidgetSize.small,
        WidgetSize.medium,
        WidgetSize.large,
      ])
        VariantSection(
          title: size.name.toUpperCase(),
          cells: [
            for (final variant in _variants)
              if (variant.size == size) variant.cell(),
          ],
        ),
    ],
  ),
);

/// The bar of an Accessibility scenario.
Widget _split(BuildContext context) =>
    _sized(StratumShareBar(shares: _shares(context, _figmaValues[4]!)));

/// The sideways drag that reads part after part has a tap and keys beside it.
const _tapAlternative = GestureAlternative(
  gesture: SampleText(
    th: 'ลากนิ้วไปด้านข้างบนแถบ',
    en: 'Drag sideways across the bar',
  ),
  alternative: SampleText(
    th: 'แตะส่วนที่ต้องการ หรือกด Tab ไปที่แถบแล้วกดลูกศรซ้ายหรือขวา',
    en: 'Tap the part you want, or Tab to the bar and press Left or Right',
  ),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _split,
    gestureAlternatives: const [_tapAlternative],
    states: [
      AccessibilityState(
        name: const SampleText(th: 'กำลังโหลด', en: 'Loading'),
        cue: const SampleText(
          th: 'หน้าจออ่านว่ากำลังโหลด และแถบเป็นเงาวิบวับ',
          en: 'A screen reader reads Loading, and the bar is a shimmer',
        ),
        build: (context) => _sized(
          StratumShareBar(
            shares: _shares(context, _figmaValues[3]!),
            loading: true,
          ),
        ),
      ),
      AccessibilityState(
        name: const SampleText(th: 'ไม่มีข้อมูล', en: 'No data'),
        cue: const SampleText(
          th: 'หน้าจออ่านว่าไม่มีข้อมูล และแถบเป็นสีเทาแถบเดียว',
          en: 'A screen reader reads No data, and the bar is one gray row',
        ),
        build: (context) => _sized(const StratumShareBar(shares: [])),
      ),
    ],
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

final $Example = _Story(
  scenarios: [ExampleGalleryScenario(examples: shareBarExamples)],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
