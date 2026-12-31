import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chip_style/stratum_chip_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/counter/stratum_counter_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/counter/stratum_counter_variant.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/counter.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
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
import 'counter_knobs.dart';

part 'counter.stories.g.dart';
part 'counter.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) =>
    StratumCounter(count: 3, semanticsLabel: '3 unread messages');

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55651-41289',
  ),
  usage: _$usage,
  dos: [
    'Give `semanticsLabel` the count with what it counts, such as '
        '`3 unread messages`, so a screen reader hears more than a bare '
        'number.',
    'Let the count pass `max` and read `99+`; the counter shows no number '
        'wider than that.',
    'Set `customStyle` to a label color that passes where the gray outline or '
        'subtle text, or the primary-on-color text of a filled hue, falls '
        'under 4.5:1.',
  ],
  donts: [
    'Show a status as text in a counter; the badge takes text.',
    'Show a value the user picked and can remove; the tag takes those.',
    'Show a counter where only the presence of something new matters; the '
        'status dot takes that.',
  ],
  accessibility: [
    'A screen reader reads the shown text, such as `99+`; `semanticsLabel` '
        'replaces it with what the number counts.',
    'The counter takes no focus and no tap, so it adds no Tab stop.',
    'The digits carry the meaning, never the color; the number stays visible '
        'under high contrast.',
    'At 200% text scale the pill widens to hold the digits.',
  ],
);

const meta = Meta(StratumCounter.new, argsType: CounterKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Counter',
  path: CatalogFolder.badgesAndTags,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

const _unreadLabel = SampleText(
  th: '3 ข้อความที่ยังไม่ได้อ่าน',
  en: '3 unread messages',
);

final _semanticsLabels = <Preset<String>>[
  const Preset.none(),
  Preset('Unread', (context) => _unreadLabel.of(context)),
];

final _styles = <Preset<StratumChipStyle>>[
  const Preset.none(),
  Preset(
    'Dark text',
    (context) =>
        StratumChipStyle(labelColor: context.theme.color.text.defaults.primary),
  ),
  Preset(
    'Square',
    (context) => StratumChipStyle(
      box: WidgetStyle(
        borderRadius: BorderRadius.circular(context.theme.radius.sm),
      ),
    ),
  ),
];

/// A fresh set of knobs: one per constructor param, in constructor order.
CounterKnobsArgs _knobs() => CounterKnobsArgs(
  size: NullableEnumArg<WidgetSize>(
    null,
    values: const [WidgetSize.small, WidgetSize.medium, WidgetSize.large],
  ),
  customHeight: presetKnob('customHeight', counterCustomHeightPresets),
  customWidth: presetKnob('customWidth', counterCustomWidthPresets),
  semanticsLabel: presetKnob('semanticsLabel', _semanticsLabels),
  metrics: presetKnob('metrics', counterMetricsPresets),
  customStyle: presetKnob('customStyle', _styles),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
CounterKnobsArgs _fixedKnobs() => CounterKnobsArgs.fixed(
  customHeight: counterCustomHeightPresets.first,
  customWidth: counterCustomWidthPresets.first,
  semanticsLabel: _semanticsLabels.first,
  metrics: counterMetricsPresets.first,
  customStyle: _styles.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumCounter _frameChild(BuildContext context, CounterKnobsArgs args) =>
    const StratumCounter(count: 3);

/// The counter of an Accessibility scenario: a labeled count.
Widget _labeled(BuildContext context) =>
    StratumCounter(count: 3, semanticsLabel: _unreadLabel.of(context));

const _sizes = [WidgetSize.small, WidgetSize.medium, WidgetSize.large];

/// Whether a counter of [color] and [variant] is a white light look, which
/// paints for a dark or colored surface.
bool _paintsOnColor(StratumBadgeColor color, StratumCounterVariant variant) =>
    color == StratumBadgeColor.white && variant != StratumCounterVariant.filled;

/// The counters of one variant: every hue, black, and white, each size, then
/// one, two, and three shown characters.
List<VariantSection> _variantSections(StratumCounterVariant variant) => [
  VariantSection(
    title: '${variant.name} color',
    cells: [
      for (final color in StratumBadgeColor.values)
        VariantCell(
          caption: color.name,
          onColor: _paintsOnColor(color, variant),
          child: StratumCounter(count: 12, variant: variant, color: color),
        ),
    ],
  ),
  VariantSection(
    title: '${variant.name} size',
    cells: [
      for (final size in _sizes)
        VariantCell(
          caption: size.name,
          child: StratumCounter(count: 3, variant: variant, size: size),
        ),
    ],
  ),
  VariantSection(
    title: '${variant.name} count',
    cells: [
      for (final count in const [7, 42, 100])
        VariantCell(
          caption: '$count',
          child: StratumCounter(count: count, variant: variant),
        ),
    ],
  ),
];

Widget _variantsGrid() => VariantsGrid(
  sections: [
    for (final variant in StratumCounterVariant.values)
      ..._variantSections(variant),
  ],
);

/// The Playground's setup: [playgroundSetup] with a white counter of a light
/// look on the brand surface. It reads the knobs, for [child] is Widgetbook's
/// own builder, not the counter.
Widget _playgroundSetup(
  BuildContext context,
  Widget child,
  CounterKnobsArgs args,
) => playgroundSetup(
  context,
  _paintsOnColor(args.color, args.variant)
      ? onBrandSurface(context, child)
      : child,
  args,
);

final $Playground = _Story(
  args: _knobs(),
  setup: _playgroundSetup,
  builder: (context, args) => StratumCounter(
    count: args.count,
    max: args.max,
    variant: args.variant,
    color: args.color,
    size: args.size,
    customWidth: args.customWidth.build(context),
    customHeight: args.customHeight.build(context),
    themeMode: args.themeMode,
    semanticsLabel: args.semanticsLabel.build(context),
    metrics: args.metrics.build(context),
    customStyle: args.customStyle.build(context),
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => _variantsGrid(),
);

const _unread = SampleText(th: 'ยังไม่ได้อ่าน', en: 'Unread');
const _pending = SampleText(th: 'รออนุมัติ', en: 'Pending approvals');

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _labeled,
    states: [
      AccessibilityState(
        name: _unread,
        cue: const SampleText(
          th: 'ตัวเลข 12 ในตัวนับสีแดง',
          en: 'The digits 12 in a red counter',
        ),
        build: (context) =>
            const StratumCounter(count: 12, color: StratumBadgeColor.red),
      ),
      AccessibilityState(
        name: _pending,
        cue: const SampleText(
          th: 'ตัวเลข 5 และเส้นขอบของตัวนับแบบเส้นขอบ',
          en: 'The digit 5 and the outline of the counter',
        ),
        build: (context) => const StratumCounter(
          count: 5,
          variant: StratumCounterVariant.outline,
          color: StratumBadgeColor.amber,
        ),
      ),
      AccessibilityState(
        name: const SampleText(
          th: 'เกินจำนวนที่แสดง',
          en: 'Past the shown max',
        ),
        cue: const SampleText(
          th: 'ข้อความ 99+ ในตัวนับแบบอ่อน',
          en: 'The text 99+ in a subtle counter',
        ),
        build: (context) => const StratumCounter(
          count: 120,
          variant: StratumCounterVariant.subtle,
        ),
      ),
    ],
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _chatScenario = 'Chat - unread messages per conversation';
const _shopScenario = 'E-commerce - items in the cart';
const _bankScenario = 'Banking - transfers waiting for approval';

const _chatTitle = SampleText(th: 'การสนทนา', en: 'Conversations');
const _chatFamily = SampleText(th: 'กลุ่มครอบครัว', en: 'Family group');
const _chatShop = SampleText(
  th: 'ร้านข้าวมันไก่เจ๊อ้อย',
  en: 'Auntie Oi Chicken Rice',
);
const _chatFriend = SampleText(th: 'สมชาย', en: 'Somchai');

const _family12 = SampleText(
  th: '12 ข้อความที่ยังไม่ได้อ่าน',
  en: '12 unread messages',
);
const _shop1 = SampleText(
  th: '1 ข้อความที่ยังไม่ได้อ่าน',
  en: '1 unread message',
);
const _friendMany = SampleText(
  th: 'มากกว่า 99 ข้อความที่ยังไม่ได้อ่าน',
  en: 'More than 99 unread messages',
);
const _cartItems = SampleText(th: '4 ชิ้นในตะกร้า', en: '4 items in the cart');
const _transfersWaiting = SampleText(
  th: '7 รายการโอนรออนุมัติ',
  en: '7 transfers waiting for approval',
);

const _cart = SampleText(th: 'ตะกร้าสินค้า', en: 'Cart');
const _cartTotal = SampleText(th: 'รวม ฿1,290', en: 'Total ฿1,290');

const _bonus = SampleText(th: 'แต้มสะสมวันนี้', en: 'Points today');

const _transfers = SampleText(
  th: 'รายการโอนรออนุมัติ',
  en: 'Pending transfers',
);
const _transferLine = SampleText(
  th: 'โอนเงินเดือนพนักงาน ฿85,000',
  en: 'Payroll transfer ฿85,000',
);

/// A surface the scene draws its rows on.
Widget _card(BuildContext context, {required List<Widget> children}) =>
    ContainerLayout(
      style: WidgetStyle(
        backgroundColor: context.theme.color.background.defaults.surface,
        borderRadius: BorderRadius.circular(context.theme.radius.lg),
        padding: SpaceDirectional.insetAll(context.theme.space.md),
      ),
      child: ColumnLayout(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        gap: context.theme.space.sm,
        children: children,
      ),
    );

/// One row: [title] at the start and [counter] at the end.
Widget _row(BuildContext context, Widget title, Widget counter) => RowLayout(
  mainAxisAlignment: MainAxisAlignment.spaceBetween,
  crossAxisAlignment: CrossAxisAlignment.center,
  gap: 8,
  children: [
    Flexible(child: title),
    counter,
  ],
);

Widget _chatScene(BuildContext context) => _card(
  context,
  children: [
    Text(_chatTitle.of(context)),
    _row(
      context,
      Text(_chatFamily.of(context)),
      StratumCounter(count: 12, semanticsLabel: _family12.of(context)),
    ),
    _row(
      context,
      Text(_chatShop.of(context)),
      StratumCounter(
        count: 1,
        color: StratumBadgeColor.green,
        semanticsLabel: _shop1.of(context),
      ),
    ),
    _row(
      context,
      Text(_chatFriend.of(context)),
      StratumCounter(count: 140, semanticsLabel: _friendMany.of(context)),
    ),
  ],
);

Widget _shopScene(BuildContext context) => _card(
  context,
  children: [
    _row(
      context,
      Text(_cart.of(context)),
      StratumCounter(
        count: 4,
        variant: StratumCounterVariant.outline,
        semanticsLabel: _cartItems.of(context),
      ),
    ),
    Text(_cartTotal.of(context)),
    onBrandSurface(
      context,
      WrapLayout(
        gap: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            _bonus.of(context),
            style: StratumTextStyle.body.colorPrimaryOnColor.build(context),
          ),
          const StratumCounter(
            count: 12,
            variant: StratumCounterVariant.subtle,
            color: StratumBadgeColor.white,
          ),
          const StratumCounter(
            count: 5,
            variant: StratumCounterVariant.outline,
            color: StratumBadgeColor.white,
          ),
        ],
      ),
    ),
  ],
);

Widget _bankScene(BuildContext context) => _card(
  context,
  children: [
    _row(
      context,
      Text(_transfers.of(context)),
      StratumCounter(
        count: 7,
        variant: StratumCounterVariant.subtle,
        color: StratumBadgeColor.amber,
        semanticsLabel: _transfersWaiting.of(context),
      ),
    ),
    Text(_transferLine.of(context)),
  ],
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _chatScenario, scene: _chatScene),
    ExampleScenario(name: _shopScenario, scene: _shopScene),
    ExampleScenario(name: _bankScenario, scene: _bankScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
