import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/feedback/skeleton/skeleton.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/docs/usage_stand_ins.dart' show ProfileCard, isLoading, profile;
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/sample_text.dart';
import '../kit/slot_preset.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'loading_range_knob.dart';
import 'skeleton_knobs.dart';

part 'skeleton.stories.g.dart';
part 'skeleton.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumSkeleton(
  enabled: isLoading,
  child: ProfileCard(profile: profile),
);

final _docs = CatalogDocs(
  figma: null,
  usage: _$usage,
  dos: [
    'Give the child its real layout and placeholder data, so the skeleton '
        'keeps the shape of the screen that arrives.',
    'Put a Figma skeleton shape inside it for a picture or block the tree '
        'cannot draw; it joins the one shimmer.',
    'Flip `enabled` off when the data arrives; the child shows as normal.',
  ],
  donts: [
    'Use it for one placeholder; that takes the square, oval, text, or list '
        'skeleton.',
    'Use it to show a load failure; show the failure in the child instead.',
    'Put the only way to act on the screen inside it; taps are ignored '
        'while it is enabled.',
  ],
  accessibility: [
    'A screen reader hears one busy node with the built-in loading label '
        'and none of the child text while it is enabled.',
    'The child leaves the Tab order and ignores taps while it is enabled, '
        'and returns in its own order once disabled.',
    'The shimmer stops on the base color when motion is reduced.',
  ],
);

const meta = Meta(StratumSkeleton.new, argsType: SkeletonKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Skeleton',
  path: CatalogFolder.loading,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The slot name of the `child` param.
const _childSlot = 'child';

/// A fresh set of knobs: one per constructor param, in constructor order.
SkeletonKnobsArgs _knobs() => SkeletonKnobsArgs(
  child: EnumArg<SlotPreset>(
    SlotPreset.text,
    name: 'child',
    values: SlotPreset.values,
  ),
  shimmerDuration: shimmerDurationKnob(),
  shimmerBand: shimmerBandKnob(),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
SkeletonKnobsArgs _fixedKnobs() =>
    SkeletonKnobsArgs.fixed(child: SlotPreset.text);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumSkeleton _frameChild(BuildContext context, SkeletonKnobsArgs args) =>
    const StratumSkeleton(child: SizedBox.shrink());

/// A profile row of an icon, a title, and a short label.
class _ProfileCard extends StatelessWidget {
  const _ProfileCard();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 240,
      child: RowLayout(
        gap: 12,
        children: [
          const Icon(PhosphorIconsRegular.star, size: 40),
          Expanded(
            child: ColumnLayout(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(SampleTexts.title.of(context)),
                Text(SampleTexts.label.of(context)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// [_ProfileCard] with the skeleton mode on or off.
Widget _card({required bool enabled}) =>
    StratumSkeleton(enabled: enabled, child: const _ProfileCard());

const _loadedLabel = SampleText(th: 'โหลดเสร็จแล้ว', en: 'Loaded');

/// The skeleton mode off: the card shows as it is.
final _loadedStates = [
  AccessibilityState(
    name: _loadedLabel,
    cue: const SampleText(
      th: 'ข้อความจริงของการ์ดแทนแถบสีเทา',
      en: 'The real text of the card in place of grey blocks',
    ),
    build: (_) => _card(enabled: false),
  ),
];

/// The skeleton mode on and off around the same card.
Widget _variantsGrid() => VariantsGrid(
  sections: [
    VariantSection(
      title: 'mode',
      cells: [
        for (final enabled in const [true, false])
          VariantCell(
            caption: enabled ? 'enabled' : 'disabled',
            child: _card(enabled: enabled),
          ),
      ],
    ),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  builder: (context, args) => StratumSkeleton(
    themeMode: args.themeMode,
    enabled: args.enabled,
    child:
        slotFor(
          context,
          args.child,
          name: _childSlot,
          text: SampleTexts.message,
        ) ??
        const SizedBox.shrink(),
  ),
  setup: (context, child, args) => PlaygroundFrame(
    child: skeletonStorySetup(
      context,
      child,
      args,
      milliseconds: args.shimmerDuration,
      band: args.shimmerBand,
    ),
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => _variantsGrid(),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: (_) => _card(enabled: true),
    states: _loadedStates,
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _socialScenario = 'Social: loading a profile';
const _shopScenario = 'Shopping: loading a product';
const _bankScenario = 'Banking: loading a receipt';

const _productName = SampleText(
  th: 'กาแฟดริปเอธิโอเปีย',
  en: 'Ethiopian drip coffee',
);
const _productPrice = SampleText(
  th: '฿290 ต่อถุง 250 กรัม',
  en: '฿290 per 250 g bag',
);
const _receiptTitle = SampleText(th: 'ใบเสร็จการโอน', en: 'Transfer receipt');
const _receiptLine = SampleText(
  th: '฿1,250 ถึง คุณสมศรี ใจดี',
  en: '฿1,250 to Somsri Jaidee',
);

Widget _socialScene(BuildContext context) => Align(
  alignment: Alignment.topCenter,
  heightFactor: 1,
  child: _card(enabled: true),
);

/// [lines] of text with a leading [icon], inside the skeleton mode.
Widget _loadingTile(
  BuildContext context, {
  required IconData icon,
  required List<SampleText> lines,
}) => StratumSkeleton(
  child: RowLayout(
    gap: context.theme.space.md,
    style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
    children: [
      Icon(icon, size: 40),
      Expanded(
        child: ColumnLayout(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [for (final line in lines) Text(line.of(context))],
        ),
      ),
    ],
  ),
);

Widget _shopScene(BuildContext context) => _loadingTile(
  context,
  icon: PhosphorIconsRegular.shoppingCart,
  lines: const [_productName, _productPrice],
);

Widget _bankScene(BuildContext context) => _loadingTile(
  context,
  icon: PhosphorIconsRegular.wallet,
  lines: const [_receiptTitle, _receiptLine],
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _socialScenario, scene: _socialScene),
    ExampleScenario(name: _shopScenario, scene: _shopScene),
    ExampleScenario(name: _bankScenario, scene: _bankScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
