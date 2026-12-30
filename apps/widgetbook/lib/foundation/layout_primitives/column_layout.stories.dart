import 'package:flutter/semantics.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/focus_group.dart';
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
import '../../kit/example_scenario.dart';
import '../../kit/playground_frame.dart';
import '../../kit/preset.dart';
import '../../kit/sample_text.dart';
import '../../kit/style_presets.dart';
import '../../kit/variants_grid.dart';
import '../../shell/catalog_section.dart';
import 'flex_axis_knobs.dart';
import '../../layout/layout_page.dart';
import '../../layout/layout_slots.dart';
import 'primitive_variants.dart';
import 'recipes.dart';

part 'column_layout.stories.g.dart';
part 'column_layout.stories.usage.g.dart';

@UsageExample.show(fill: true)
Widget _example(BuildContext context) =>
    ColumnLayout(gap: 8, children: [Text('Title'), Text('Body')]);

const _docs = CatalogDocs(
  figma: null,
  usage: _$usage,
  dos: [
    'Use it for every vertical stack; it takes the same style, interaction, '
        'and scroll as the other box layouts.',
    'Set gap for the space between children instead of a spacer widget.',
    recipeWindowDo,
  ],
  donts: [
    'Build a column from a raw Column; the layout carries the style, '
        'semantics, and focus group.',
    'Set a height in style and expect mainAxisSize.min; a height forces '
        'MainAxisSize.max.',
  ],
  accessibility: [
    'Its children keep their own semantics; the semantics knob adds a '
        'label to the whole column.',
    'A focus group makes the arrow keys move between its children.',
  ],
);

const meta = Meta(ColumnLayout.new, argsType: FlexAxisKnobs.new);

final componentMeta = ComponentMeta(
  name: 'ColumnLayout',
  path: CatalogFolder.layoutPrimitives,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A fresh set of knobs: one per constructor param, in constructor order.
FlexAxisKnobsArgs _knobs() => FlexAxisKnobsArgs(
  style: styleKnob(),
  transform: transformKnob(),
  transformAlignment: transformAlignmentKnob(),
  semantics: semanticsKnob(),
  interaction: interactionKnob(),
  scroll: scrollKnob(),
  focusGroup: focusGroupKnob(),
  children: slotCountKnob('children', initial: 3),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
FlexAxisKnobsArgs _fixedKnobs() => FlexAxisKnobsArgs.fixed(
  style: widgetStylePresets.first,
  transform: transformPresets.first,
  transformAlignment: alignmentPresets().first,
  semantics: semanticsPresets.first,
  interaction: interactionPresets.first,
  scroll: scrollPresets.first,
  focusGroup: focusGroupPresets.first,
);

/// Three named slots in a column, the layout every frame story shows.
ColumnLayout _sample(BuildContext context) =>
    ColumnLayout(gap: context.theme.space.sm, children: slotChildren(3));

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
ColumnLayout _frameChild(BuildContext context, FlexAxisKnobsArgs args) =>
    _sample(context);

final $Playground = _Story(
  args: _knobs(),
  setup: fillingPlaygroundSetup,
  builder: (context, args) => ColumnLayout(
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
    mainAxisAlignment: args.mainAxisAlignment,
    mainAxisSize: args.mainAxisSize,
    crossAxisAlignment: args.crossAxisAlignment,
    textDirection: args.textDirection,
    verticalDirection: args.verticalDirection,
    textBaseline: baselineFor(args.crossAxisAlignment, args.textBaseline),
    crossAxisIntrinsic: args.crossAxisIntrinsic,
    gap: args.gap,
    focusGroup: args.focusGroup.build(context),
    children: slotChildren(args.children),
  ),
);

/// A box that gives a column of slots the room its alignments need to show.
Widget _variantBox(BuildContext context, Widget column) =>
    scaledBox(context, width: 160, height: 220, child: column);

/// One section per enum or bool prop, each value a column of three slots.
Widget _variantsGrid(BuildContext context) {
  final gap = context.theme.space.sm;
  return VariantsGrid(
    sections: [
      boolSection(
        property: 'keepAlive',
        cell: (value) => _variantBox(
          context,
          ColumnLayout(keepAlive: value, gap: gap, children: slotChildren(3)),
        ),
      ),
      boolSection(
        property: 'repaintBoundary',
        cell: (value) => _variantBox(
          context,
          ColumnLayout(
            repaintBoundary: value,
            gap: gap,
            children: slotChildren(3),
          ),
        ),
      ),
      enumSection(
        property: 'mainAxisAlignment',
        values: MainAxisAlignment.values,
        cell: (value) => _variantBox(
          context,
          ColumnLayout(mainAxisAlignment: value, children: slotChildren(3)),
        ),
      ),
      enumSection(
        property: 'mainAxisSize',
        values: MainAxisSize.values,
        cell: (value) => looseBox(
          context,
          width: 160,
          height: 220,
          layout: ColumnLayout(
            mainAxisSize: value,
            gap: gap,
            children: slotChildren(3),
          ),
        ),
      ),
      enumSection(
        property: 'crossAxisAlignment',
        values: CrossAxisAlignment.values,
        cell: (value) {
          final cell = _variantBox(
            context,
            ColumnLayout(
              crossAxisAlignment: value,
              textBaseline: baselineFor(value, null),
              gap: gap,
              children: slotChildren(3),
            ),
          );
          return value == CrossAxisAlignment.baseline
              ? withBaselineNote(context, cell)
              : cell;
        },
      ),
      enumSection(
        property: 'textDirection',
        values: TextDirection.values,
        cell: (value) => _variantBox(
          context,
          ColumnLayout(
            textDirection: value,
            crossAxisAlignment: CrossAxisAlignment.start,
            gap: gap,
            children: slotChildren(3),
          ),
        ),
      ),
      enumSection(
        property: 'verticalDirection',
        values: VerticalDirection.values,
        cell: (value) => _variantBox(
          context,
          ColumnLayout(
            verticalDirection: value,
            gap: gap,
            children: slotChildren(3),
          ),
        ),
      ),
      enumSection(
        property: 'textBaseline',
        values: TextBaseline.values,
        cell: (value) => withBaselineNote(
          context,
          _variantBox(
            context,
            ColumnLayout(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: value,
              gap: gap,
              children: slotChildren(3),
            ),
          ),
        ),
      ),
      boolSection(
        property: 'crossAxisIntrinsic',
        cell: (value) => _variantBox(
          context,
          ColumnLayout(
            crossAxisIntrinsic: value,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            gap: gap,
            children: slotChildren(3),
          ),
        ),
      ),
    ],
  );
}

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

const _foodScenario = 'Food delivery: order status steps';
const _bankScenario = 'Banking: transfer receipt';
const _travelScenario = 'Travel: boarding pass';

const _orderedStep = SampleText(
  th: 'สั่งอาหารแล้ว 14:30',
  en: 'Order placed 14:30',
);
const _cookingStep = SampleText(
  th: 'ร้านกำลังทำอาหาร 14:38',
  en: 'Kitchen is cooking 14:38',
);
const _onTheWayStep = SampleText(
  th: 'ไรเดอร์กำลังไปส่ง 14:52',
  en: 'Rider is on the way 14:52',
);

const _transferDone = SampleText(th: 'โอนเงินสำเร็จ', en: 'Transfer complete');
const _transferAmount = SampleText(th: '฿1,250', en: '฿1,250');
const _transferRecipient = SampleText(
  th: 'ถึง คุณสมศรี ใจดี',
  en: 'To Somsri Jaidee',
);
const _transferReference = SampleText(
  th: 'เลขอ้างอิง 202611281430',
  en: 'Reference 202611281430',
);
const _transferTime = SampleText(th: 'วันนี้ 14:30', en: 'Today 14:30');

const _flightRoute = SampleText(
  th: 'เที่ยวบิน 102 กรุงเทพ - เชียงใหม่',
  en: 'Flight 102 Bangkok - Chiang Mai',
);
const _gateAndSeat = SampleText(
  th: 'ประตู B7 ที่นั่ง 14A',
  en: 'Gate B7 seat 14A',
);
const _boardingTime = SampleText(th: 'ขึ้นเครื่อง 14:30', en: 'Boarding 14:30');

/// One order step: its icon beside its text.
Widget _step(BuildContext context, IconData icon, SampleText text) => RowLayout(
  gap: context.theme.space.sm,
  children: [
    Icon(icon),
    Flexible(child: Text(text.of(context))),
  ],
);

/// The steps of an order stacked in time order, over the rider's map.
Widget _foodScene(BuildContext context) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.md,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    _step(context, PhosphorIconsRegular.check, _orderedStep),
    _step(context, PhosphorIconsRegular.forkKnife, _cookingStep),
    _step(context, PhosphorIconsRegular.motorcycle, _onTheWayStep),
    const StratumSlot(name: 'rider map', height: 80),
  ],
);

/// A receipt: the amount first, then who, which transfer, and when.
Widget _bankScene(BuildContext context) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.sm,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    const StratumSlot(name: 'bank logo', width: 96, height: 32),
    const Icon(PhosphorIconsRegular.checkCircle),
    Text(_transferDone.of(context)),
    Text(_transferAmount.of(context)),
    Text(_transferRecipient.of(context)),
    Text(_transferReference.of(context)),
    Text(_transferTime.of(context)),
  ],
);

/// A boarding pass: the trip facts above the code to scan.
Widget _travelScene(BuildContext context) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.sm,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    Text(_flightRoute.of(context)),
    Text(_gateAndSeat.of(context)),
    Text(_boardingTime.of(context)),
    const StratumSlot(name: 'QR code', width: 120, height: 120),
  ],
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _foodScenario, scene: _foodScene),
    ExampleScenario(name: _bankScenario, scene: _bankScene),
    ExampleScenario(name: _travelScenario, scene: _travelScene),
    ...recipeScenarios(wholeStage: wholeStageRecipes),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
