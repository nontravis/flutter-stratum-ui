import 'package:flutter_stratum_ui/src/components/common/layout/card_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/card_layout/card_layout_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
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
import '../kit/slot_preset.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'card_layout_knobs.dart';

part 'card_layout.stories.g.dart';
part 'card_layout.stories.usage.g.dart';

@UsageExample.show(fill: true)
Widget _example(BuildContext context) =>
    CardLayout(top: Text('Title'), body: Text('Body'));

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=3274-37713',
  ),
  usage: _$usage,
  dos: [
    'Pass the title bar as top and a row of tabs as tab; leave either out '
        'and the card leaves no gap for it.',
    'Pass empty-state content as body for a card with nothing to show; the '
        'card has no empty mode.',
    'Pick round for a card that floats on a page and rectangle for one that '
        'runs edge to edge inside another surface.',
  ],
  donts: [
    'Make the card tappable; put each action in its own control inside it.',
    'Give it a height; its height follows its content, so a list of cards '
        'needs no height bound.',
  ],
  accessibility: [
    'The card is one group for a screen reader with no label of its own; '
        'let the title bar in top name it.',
    'The card takes no focus; Tab moves through the controls in top, tab, '
        'and body order.',
    'Larger text grows the card instead of clipping its content.',
  ],
);

const meta = Meta(CardLayout.new, argsType: CardLayoutKnobs.new);

final componentMeta = ComponentMeta(
  name: 'CardLayout',
  path: CatalogSection.layout.label,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The width the stories give the card, since a card fills the width it is
/// given.
const _width = 360.0;

/// A fresh set of knobs: one per constructor param, in constructor order.
CardLayoutKnobsArgs _knobs() =>
    CardLayoutKnobsArgs(customStyle: presetKnob('customStyle', _customStyles));

final _customStyles = <Preset<WidgetStyle>>[
  const Preset.none(),
  Preset(
    'Gray fill',
    (context) =>
        WidgetStyle(backgroundColor: context.theme.color.background.color.gray),
  ),
  Preset(
    'Padded',
    (context) => WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  ),
];

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
CardLayoutKnobsArgs _fixedKnobs() =>
    CardLayoutKnobsArgs.fixed(customStyle: _customStyles.first);

/// The card every frame story shows: a top, a tab, and a body slot.
const _sampleCard = CardLayout(
  top: StratumSlot(name: 'top navigation'),
  tab: StratumSlot(name: 'tab'),
  body: StratumSlot(name: 'body'),
);

/// [card] on a bounded width, left aligned.
Widget _frame(Widget card) => Align(
  alignment: AlignmentDirectional.topStart,
  heightFactor: 1,
  child: ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: _width),
    child: card,
  ),
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
CardLayout _frameChild(BuildContext context, CardLayoutKnobsArgs args) =>
    _sampleCard;

Widget _sample(BuildContext context) => _frame(_sampleCard);

final $Playground = _Story(
  args: _knobs(),
  setup: (context, child, args) => playgroundSetup(
    context,
    ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _width),
      child: child,
    ),
    args,
  ),
  builder: (context, args) => CardLayout(
    top: slotFor(context, args.top, name: 'top navigation'),
    tab: slotFor(context, args.tab, name: 'tab'),
    body: slotFor(context, args.body, name: 'body') ?? const SizedBox.shrink(),
    style: args.style,
    customStyle: args.customStyle.build(context),
  ),
);

/// The width of a Figma card variant, and the heights of its `NORMAL` and
/// `EMPTY` frames.
const _cellWidth = 276.0;
const _normalHeight = 112.0;
const _emptyHeight = 272.0;

/// The height of the title bar a Variants cell draws in its `top` slot.
const _topHeight = 56.0;

/// One Variants cell: a card of [style] at the Figma frame's width, with a
/// title bar and a body sized so the card is [height] tall, captioned with its
/// [value], Figma variant name, and node.
VariantCell _variantCell({
  required String value,
  required String figmaStyle,
  required String state,
  required String nodeId,
  required CardLayoutStyle style,
  required double height,
}) => VariantCell(
  caption: '$value (style=$figmaStyle, state=$state, node $nodeId)',
  child: ContainerLayout(
    style: WidgetStyle(width: _cellWidth),
    child: CardLayout(
      style: style,
      top: const StratumSlot(name: 'top navigation', height: _topHeight),
      body: StratumSlot(name: 'body', height: height - _topHeight),
    ),
  ),
);

/// The Figma variants of the card: each `style` at its normal height, and each
/// `state` on the round style.
Widget _variantsGrid() => VariantsGrid(
  sections: [
    VariantSection(
      title: 'style',
      cells: [
        _variantCell(
          value: 'ROUND',
          figmaStyle: 'ROUND',
          state: 'NORMAL',
          nodeId: '3274:37714',
          style: CardLayoutStyle.round,
          height: _normalHeight,
        ),
        _variantCell(
          value: 'RECTANGLE',
          figmaStyle: 'RECTANGLE',
          state: 'NORMAL',
          nodeId: '3279:5252',
          style: CardLayoutStyle.rectangle,
          height: _normalHeight,
        ),
      ],
    ),
    VariantSection(
      title: 'state',
      cells: [
        _variantCell(
          value: 'NORMAL',
          figmaStyle: 'ROUND',
          state: 'NORMAL',
          nodeId: '3274:37714',
          style: CardLayoutStyle.round,
          height: _normalHeight,
        ),
        _variantCell(
          value: 'EMPTY',
          figmaStyle: 'ROUND',
          state: 'EMPTY',
          nodeId: '40000539:6590',
          style: CardLayoutStyle.round,
          height: _emptyHeight,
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

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(build: _sample),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _accountScenario = 'Banking: account balance with its history tabs';
const _ordersScenario = 'Food delivery: no orders yet';
const _sprintScenario = 'Project management: sprint progress panel';

const _accountTitle = SampleText(
  th: 'บัญชีออมทรัพย์ •••• 4521',
  en: 'Savings •••• 4521',
);
const _accountBalance = SampleText(th: '฿48,250.75', en: '฿48,250.75');
const _accountCaption = SampleText(
  th: 'ยอดเงินที่ใช้ได้',
  en: 'Available balance',
);
const _accountTabs = 'history tabs';

const _ordersTitle = SampleText(th: 'ประวัติการสั่งอาหาร', en: 'Order history');
const _ordersEmpty = SampleText(th: 'ยังไม่มีออเดอร์', en: 'No orders yet');
const _ordersHint = SampleText(
  th: 'ออเดอร์แรกของคุณจะแสดงที่นี่',
  en: 'Your first order will show up here',
);

const _sprintTitle = SampleText(th: 'สปรินต์ 24', en: 'Sprint 24');
const _sprintDone = SampleText(
  th: 'เสร็จแล้ว 18 จาก 25 งาน',
  en: '18 of 25 tasks done',
);
const _sprintChart = 'burndown chart';

/// A balance card: the account name as top, the history tabs as tab, and the
/// balance as body.
Widget _accountScene(BuildContext context) => _frame(
  CardLayout(
    top: ContainerLayout(
      style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
      child: Text(_accountTitle.of(context)),
    ),
    tab: const StratumSlot(name: _accountTabs),
    body: ColumnLayout(
      crossAxisAlignment: CrossAxisAlignment.start,
      gap: context.theme.space.xs,
      style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
      children: [
        Text(_accountCaption.of(context)),
        Text(_accountBalance.of(context)),
      ],
    ),
  ),
);

/// A card with nothing to show: its empty-state content is the body.
Widget _ordersScene(BuildContext context) => _frame(
  CardLayout(
    top: ContainerLayout(
      style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
      child: Text(_ordersTitle.of(context)),
    ),
    body: ColumnLayout(
      crossAxisAlignment: CrossAxisAlignment.center,
      gap: context.theme.space.sm,
      style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.xl)),
      children: [
        const Icon(PhosphorIconsRegular.shoppingCart),
        Text(_ordersEmpty.of(context)),
        Text(_ordersHint.of(context)),
      ],
    ),
  ),
);

/// An edge-to-edge panel inside a page: a rectangle card with a chart.
Widget _sprintScene(BuildContext context) => _frame(
  CardLayout(
    style: CardLayoutStyle.rectangle,
    top: ContainerLayout(
      style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
      child: Text(_sprintTitle.of(context)),
    ),
    body: ColumnLayout(
      gap: context.theme.space.sm,
      style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
      children: [
        const StratumSlot(name: _sprintChart, height: 120),
        Text(_sprintDone.of(context)),
      ],
    ),
  ),
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _accountScenario, scene: _accountScene),
    ExampleScenario(name: _ordersScenario, scene: _ordersScene),
    ExampleScenario(name: _sprintScenario, scene: _sprintScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
