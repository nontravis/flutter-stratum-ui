import 'package:flutter/semantics.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/indexed_stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../../kit/accessibility_scenarios.dart';
import '../../kit/callback_report.dart';
import '../../kit/docs/catalog_docs.dart';
import '../../kit/docs/catalog_usage.dart';
import '../../kit/docs/stratum_docs.dart';
import '../../kit/docs/usage_example.dart';
import '../../kit/docs/usage_stand_ins.dart' show HomeView, SearchView;
import '../../kit/example_scenario.dart';
import '../../kit/playground_frame.dart';
import '../../kit/preset.dart';
import '../../kit/sample_text.dart';
import '../../kit/story_set.dart';
import '../../kit/style_presets.dart';
import '../../shell/catalog_section.dart';
import 'indexed_stack_layout_knobs.dart';
import '../../layout/layout_page.dart';
import '../../layout/layout_slots.dart';
import '../../kit/variants_grid.dart';
import 'primitive_variants.dart';
import 'recipes.dart';

part 'indexed_stack_layout.stories.g.dart';
part 'indexed_stack_layout.stories.usage.g.dart';

@UsageExample.show(fill: true)
Widget _example(BuildContext context) =>
    IndexedStackLayout(index: 1, children: [HomeView(), SearchView()]);

const _docs = CatalogDocs(
  figma: null,
  usage: _$usage,
  dos: [
    'Use it to switch between views that must keep their state while hidden.',
    'Wrap the content in an AnimatedSwitcher when the switch needs a '
        'cross-fade; the layout switches at once.',
    recipeWindowDo,
  ],
  donts: [
    'Pass an index at or past the child count; the Playground keeps the '
        'index inside the count.',
    'Expect a hidden view to take focus or appear to a screen reader; only '
        'the shown child does.',
  ],
  accessibility: [
    'When the index changes while focus sits in the old view, focus moves to '
        'the first item of the new view.',
    'Focus outside the stack, such as on the tab bar, stays where it is.',
  ],
);

const meta = Meta(
  IndexedStackLayout.new,
  argsType: IndexedStackLayoutKnobs.new,
);

final componentMeta = ComponentMeta(
  name: 'IndexedStackLayout',
  path: CatalogFolder.layoutPrimitives,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A fresh set of knobs: one per constructor param, in constructor order.
IndexedStackLayoutKnobsArgs _knobs() => IndexedStackLayoutKnobsArgs(
  style: styleKnob(),
  transform: transformKnob(),
  transformAlignment: transformAlignmentKnob(),
  semantics: semanticsKnob(),
  interaction: interactionKnob(),
  scroll: scrollKnob(),
  index: NullableIntArg(
    0,
    name: 'index',
    style: const SliderIntArgStyle(min: 0, max: 7, divisions: 7),
  ),
  alignment: stackAlignmentKnob(),
  children: slotCountKnob('children', initial: 3),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
IndexedStackLayoutKnobsArgs _fixedKnobs() => IndexedStackLayoutKnobsArgs.fixed(
  style: widgetStylePresets.first,
  transform: transformPresets.first,
  transformAlignment: alignmentPresets().first,
  semantics: semanticsPresets.first,
  interaction: interactionPresets.first,
  scroll: scrollPresets.first,
  alignment: alignmentPresets(initial: AlignmentDirectional.topStart).first,
);

/// Three named slots in a stack, the layout every frame story shows.
IndexedStackLayout _sample(BuildContext context) =>
    IndexedStackLayout(children: slotChildren(3));

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
IndexedStackLayout _frameChild(
  BuildContext context,
  IndexedStackLayoutKnobsArgs args,
) => _sample(context);

/// [index] kept inside the [count] children, since the stack asserts an index
/// past its last child; null shows none.
int? _shownIndex(int? index, int count) {
  if (index == null) return null;
  return index >= count ? count - 1 : index;
}

final $Playground = _Story(
  args: _knobs(),
  setup: fillingPlaygroundSetup,
  builder: (context, args) => IndexedStackLayout(
    style: args.style.build(context),
    ratio: args.ratio,
    rotate: args.rotate,
    transform: args.transform.build(context),
    transformAlignment: args.transformAlignment.build(context),
    keepAlive: args.keepAlive,
    repaintBoundary: args.repaintBoundary,
    semantics: args.semantics.build(context),
    onEndAnimate: reportCallback(context, 'onEndAnimate'),
    interaction: args.interaction.build(context),
    scroll: args.scroll.build(context),
    index: _shownIndex(args.index, args.children),
    alignment: args.alignment.build(context) ?? AlignmentDirectional.topStart,
    sizing: args.sizing,
    textDirection: args.textDirection,
    clipBehavior: args.clipBehavior,
    children: slotChildren(args.children),
  ),
);

/// An indexed stack of three slots with the given props, each left at its
/// default unless named, in a box that gives it room.
Widget _variantStack({
  bool keepAlive = false,
  bool repaintBoundary = false,
  StackFit sizing = StackFit.loose,
  TextDirection? textDirection,
  Clip clipBehavior = Clip.hardEdge,
}) => fixedBox(
  width: 240,
  height: 140,
  child: IndexedStackLayout(
    index: 0,
    alignment: AlignmentDirectional.topStart,
    keepAlive: keepAlive,
    repaintBoundary: repaintBoundary,
    sizing: sizing,
    textDirection: textDirection,
    clipBehavior: clipBehavior,
    children: slotChildren(3),
  ),
);

/// One section per enum or bool prop, each value an indexed stack of three
/// slots.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    boolSection(
      property: 'keepAlive',
      cell: (value) => _variantStack(keepAlive: value),
    ),
    boolSection(
      property: 'repaintBoundary',
      cell: (value) => _variantStack(repaintBoundary: value),
    ),
    enumSection(
      property: 'sizing',
      values: StackFit.values,
      cell: (value) => _variantStack(sizing: value),
    ),
    enumSection(
      property: 'textDirection',
      values: TextDirection.values,
      cell: (value) => _variantStack(textDirection: value),
    ),
    enumSection(
      property: 'clipBehavior',
      values: Clip.values,
      cell: (value) => _variantStack(clipBehavior: value),
    ),
  ],
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(build: _sample),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _bankScenario = "Banking: bottom tabs keep each tab's place";
const _checkoutScenario = 'E-commerce: checkout steps keep what was typed';
const _musicScenario = 'Music streaming: switch between lyrics and queue';

const _balance = SampleText(
  th: 'ยอดเงินคงเหลือ ฿12,480',
  en: 'Balance ฿12,480',
);
const _debitCard = SampleText(
  th: 'บัตรเดบิตลงท้าย 4821',
  en: 'Debit card ending 4821',
);
const _accountOwner = SampleText(th: 'คุณสมศรี ใจดี', en: 'Somsri Jaidee');

const _address = SampleText(
  th: 'ที่อยู่จัดส่ง ซอยอารีย์ 1',
  en: 'Deliver to Soi Ari 1',
);
const _payment = SampleText(
  th: 'ชำระด้วยบัตรลงท้าย 4821',
  en: 'Pay with the card ending 4821',
);
const _reviewTotal = SampleText(
  th: 'รวมทั้งหมด ฿1,240',
  en: 'Order total ฿1,240',
);

const _quantityLabel = SampleText(th: 'จำนวน', en: 'Quantity');

const _lyrics = [
  SampleText(th: 'ฝนตกทุกคืนวันอาทิตย์', en: 'Rain falls every Sunday night'),
  SampleText(th: 'เธอยังนั่งฟังเพลงเดิม', en: 'You still play the same song'),
];
const _nextTrack = SampleText(
  th: 'เพลงถัดไป: ลมหนาวที่ริมโขง 3:42',
  en: 'Up next: Winter Wind by the Mekong 3:42',
);

/// A row of equal-width tabs over [views], showing the view of the tab last
/// tapped; the stack keeps every other view alive, so each keeps its state.
/// The active tab is bold and reads as selected to a screen reader. A
/// [header] sits above the stack.
class _TabbedViews extends StatefulWidget {
  const _TabbedViews({required this.tabs, required this.views, this.header});

  final List<SampleText> tabs;
  final List<Widget> views;
  final Widget? header;

  @override
  State<_TabbedViews> createState() => _TabbedViewsState();
}

class _TabbedViewsState extends State<_TabbedViews> {
  int _index = 0;

  @override
  Widget build(BuildContext context) => ColumnLayout(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    gap: context.theme.space.md,
    style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
    children: [
      ?widget.header,
      IndexedStackLayout(index: _index, children: widget.views),
      RowLayout(
        children: [
          for (final (i, tab) in widget.tabs.indexed)
            Expanded(
              child: StratumInkWell(
                semantics: SemanticsProperties(selected: i == _index),
                onTap: () => setState(() => _index = i),
                child: Padding(
                  padding: EdgeInsets.all(context.theme.space.sm),
                  child: Text(
                    tab.of(context),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: i == _index
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ],
  );
}

/// A quantity the shopper raises with the plus tap target; its count lives in
/// this widget's state, so it survives a switch to another view.
class _Quantity extends StatefulWidget {
  const _Quantity();

  @override
  State<_Quantity> createState() => _QuantityState();
}

class _QuantityState extends State<_Quantity> {
  int _count = 1;

  @override
  Widget build(BuildContext context) => RowLayout(
    gap: context.theme.space.sm,
    children: [
      Flexible(child: Text('${_quantityLabel.of(context)} $_count')),
      StratumInkWell(
        onTap: () => setState(() => _count++),
        child: Padding(
          padding: EdgeInsets.all(context.theme.space.sm),
          child: const Icon(PhosphorIconsRegular.plus),
        ),
      ),
    ],
  );
}

/// One view: its text above the part with no built component.
Widget _view(BuildContext context, List<Widget> children) => ColumnLayout(
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.sm,
  children: children,
);

Widget _bankScene(BuildContext context) => _TabbedViews(
  tabs: const [
    SampleText(th: 'หน้าหลัก', en: 'Home'),
    SampleText(th: 'บัตร', en: 'Cards'),
    SampleText(th: 'โปรไฟล์', en: 'Profile'),
  ],
  views: [
    _view(context, [
      Text(_balance.of(context)),
      const StratumSlot(name: 'spending chart', height: 80),
    ]),
    _view(context, [
      Text(_debitCard.of(context)),
      const StratumSlot(name: 'card art', height: 80),
    ]),
    _view(context, [
      Text(_accountOwner.of(context)),
      const StratumSlot(name: 'profile photo', height: 80),
    ]),
  ],
);

Widget _checkoutScene(BuildContext context) => _TabbedViews(
  tabs: const [
    SampleText(th: 'ที่อยู่', en: 'Address'),
    SampleText(th: 'ชำระเงิน', en: 'Payment'),
    SampleText(th: 'ตรวจสอบ', en: 'Review'),
  ],
  views: [
    _view(context, [
      Text(_address.of(context)),
      const _Quantity(),
      const StratumSlot(name: 'address field'),
    ]),
    _view(context, [
      Text(_payment.of(context)),
      const StratumSlot(name: 'card number field'),
    ]),
    _view(context, [
      Text(_reviewTotal.of(context)),
      const StratumSlot(name: 'order items', height: 80),
    ]),
  ],
);

Widget _musicScene(BuildContext context) => _TabbedViews(
  header: const StratumSlot(name: 'album art', height: 80),
  tabs: const [
    SampleText(th: 'เนื้อเพลง', en: 'Lyrics'),
    SampleText(th: 'คิว', en: 'Queue'),
  ],
  views: [
    _view(context, [for (final line in _lyrics) Text(line.of(context))]),
    _view(context, [Text(_nextTrack.of(context))]),
  ],
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _bankScenario, scene: _bankScene),
    ExampleScenario(name: _checkoutScenario, scene: _checkoutScene),
    ExampleScenario(name: _musicScenario, scene: _musicScene),
    ...recipeScenarios(wholeStage: wholeStageRecipes),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
