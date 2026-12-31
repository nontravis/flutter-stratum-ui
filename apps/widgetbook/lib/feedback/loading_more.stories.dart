import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/components/feedback/loading_more/loading_more.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/docs/usage_stand_ins.dart' show isFetching, items;
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/story_set.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'loading_more_knobs.dart';
import 'loading_range_knob.dart';

part 'loading_more.stories.g.dart';
part 'loading_more.stories.usage.g.dart';

@UsageExample.show(fill: true)
Widget _example(BuildContext context) =>
    ListView(children: [...items, if (isFetching) const StratumLoadingMore()]);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=4189-1182',
  ),
  usage: _$usage,
  dos: [
    'Show it at the end of a list while the app fetches the next items, and '
        'remove it when they arrive.',
    'Announce the number of new items from the app when they arrive.',
  ],
  donts: [
    'Expect it to fetch: it takes no callback and listens to no scroll; the '
        'app decides when to fetch.',
    'Use it for a page or a single spot that loads from scratch; that takes '
        'the spinner.',
  ],
  accessibility: [
    'The spinner inside reads as a loading spinner and announces once when '
        'the row shows, with the label you set or else the built-in one; the '
        'row adds no node of its own.',
    'The arc shows a still frame when motion is reduced.',
  ],
);

const meta = Meta(StratumLoadingMore.new, argsType: LoadingMoreKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Loading more',
  path: CatalogFolder.loading,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A fresh set of knobs: one per constructor param, in constructor order.
LoadingMoreKnobsArgs _knobs() => LoadingMoreKnobsArgs(
  customHeight: presetKnob('customHeight', loadingMoreCustomHeightPresets),
  customWidth: presetKnob('customWidth', loadingMoreCustomWidthPresets),
  spinnerMetrics: presetKnob('spinnerMetrics', spinnerMetricsPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
LoadingMoreKnobsArgs _fixedKnobs() => LoadingMoreKnobsArgs.fixed(
  customHeight: loadingMoreCustomHeightPresets.first,
  customWidth: loadingMoreCustomWidthPresets.first,
  spinnerMetrics: spinnerMetricsPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumLoadingMore _frameChild(
  BuildContext context,
  LoadingMoreKnobsArgs args,
) => const StratumLoadingMore();

/// The row as wide as the frame the story gives it, as it sits at a list's end.
Widget _row(BuildContext context) =>
    fixedBox(width: 320, height: 48, child: const StratumLoadingMore());

/// The width of one row of the Variants story, in px.
const _variantWidth = 320.0;

/// The three sizes of the Figma set, plain then colored.
Widget _variantsGrid() => VariantsGrid(
  sections: [
    for (final colored in [false, true])
      VariantSection(
        title: colored ? 'Colored' : 'Plain',
        cells: [
          for (final size in const [
            WidgetSize.small,
            WidgetSize.medium,
            WidgetSize.large,
          ])
            VariantCell(
              caption: size.name,
              child: SizedBox(
                width: _variantWidth,
                child: StratumLoadingMore(size: size, colored: colored),
              ),
            ),
        ],
      ),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => switch (args.size) {
    // An empty size knob omits `size:`, so the row keeps its own default.
    null => StratumLoadingMore(
      customWidth: args.customWidth.build(context),
      customHeight: args.customHeight.build(context),
      themeMode: args.themeMode,
      colored: args.colored,
      label: _textOrNull(args.label),
      spinnerMetrics: args.spinnerMetrics.build(context),
    ),
    final size => StratumLoadingMore(
      size: size,
      customWidth: args.customWidth.build(context),
      customHeight: args.customHeight.build(context),
      themeMode: args.themeMode,
      colored: args.colored,
      label: _textOrNull(args.label),
      spinnerMetrics: args.spinnerMetrics.build(context),
    ),
  },
);

/// A cleared text knob reads `''`; the widget takes null for no text.
String? _textOrNull(String? value) => value?.isEmpty ?? true ? null : value;

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => _variantsGrid(),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(build: _row),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _socialScenario = 'Social: end of a feed';
const _newsScenario = 'News: end of a headline list';
const _shopScenario = 'Shopping: end of search results';

const _posts = [
  SampleText(th: 'วันหยุดที่ทะเล', en: 'A day off at the beach'),
  SampleText(th: 'อาหารเช้าวันนี้', en: 'Breakfast today'),
  SampleText(th: 'เดินป่าตอนเช้า', en: 'A morning hike'),
];
const _headlines = [
  SampleText(th: 'ราคาน้ำมันปรับลง', en: 'Fuel prices go down'),
  SampleText(th: 'ฝนตกหนักทั่วภาคเหนือ', en: 'Heavy rain across the north'),
  SampleText(th: 'รถไฟฟ้าสายใหม่เปิดให้บริการ', en: 'A new rail line opens'),
];
const _products = [
  SampleText(th: 'หูฟังไร้สาย ฿1,290', en: 'Wireless earbuds ฿1,290'),
  SampleText(th: 'สายชาร์จ USB-C ฿199', en: 'USB-C cable ฿199'),
  SampleText(th: 'ที่ชาร์จเร็ว 30 วัตต์ ฿450', en: '30 W fast charger ฿450'),
];

/// The [items] of a list with the loading row at its end.
Widget _listEnd(BuildContext context, List<SampleText> items) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    for (final item in items)
      Padding(
        padding: EdgeInsets.all(context.theme.space.md),
        child: Text(item.of(context)),
      ),
    const StratumLoadingMore(),
  ],
);

Widget _socialScene(BuildContext context) => _listEnd(context, _posts);

Widget _newsScene(BuildContext context) => _listEnd(context, _headlines);

Widget _shopScene(BuildContext context) => _listEnd(context, _products);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _socialScenario, scene: _socialScene),
    ExampleScenario(name: _newsScenario, scene: _newsScene),
    ExampleScenario(name: _shopScenario, scene: _shopScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
