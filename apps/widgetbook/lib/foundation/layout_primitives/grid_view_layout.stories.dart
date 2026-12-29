import 'package:flutter/gestures.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/grid_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll_focus/scroll_focus_style.dart';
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
import '../../kit/docs/usage_stand_ins.dart' show PhotoTile, photos;
import '../../kit/example_scenario.dart';
import '../../kit/playground_frame.dart';
import '../../kit/preset.dart';
import '../../kit/sample_text.dart';
import '../../kit/scene_scale.dart';
import '../../kit/story_set.dart';
import '../../kit/style_presets.dart';
import '../../shell/catalog_section.dart';
import 'grid_view_layout_knobs.dart';
import '../../layout/layout_page.dart';
import '../../kit/variants_grid.dart';
import '../../layout/layout_slots.dart';
import 'primitive_variants.dart';
import 'recipes.dart';

part 'grid_view_layout.stories.g.dart';
part 'grid_view_layout.stories.usage.g.dart';

@UsageExample.show(fill: true)
Widget _example(BuildContext context) => GridViewLayout.builder(
  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3),
  itemCount: photos.length,
  itemBuilder: (context, index) => PhotoTile(photos[index]),
);

const _docs = CatalogDocs(
  figma: null,
  usage: _$usage,
  dos: [
    'Use it for a photo grid or a card grid; it builds only the cells near '
        'the viewport.',
    'Pick the gridDelegate by the use: a fixed column count for tiles, a '
        'max extent so the count follows the width.',
    recipeWindowDo,
  ],
  donts: [
    'Build a grid from a raw GridView; the layout carries the style, the '
        'scroll behavior, and the keyboard scrolling.',
    'Set primary beside an explicit controller or semanticChildCount above '
        'itemCount; the builders assert on each, so the Playground drops or '
        'clamps the losing knob.',
    'Give the grid an unbounded cross axis; it needs a bounded width for a '
        'vertical scroll and a bounded height for a horizontal one.',
  ],
  accessibility: [
    'On web and desktop the grid is a Tab stop while it can scroll; its '
        'arrows, Page Up, Page Down, Home, and End scroll it.',
    'The semanticsLabel knob names the grid for a screen reader.',
  ],
);

const meta = Meta(GridViewLayout.builder, argsType: GridViewLayoutKnobs.new);

final componentMeta = ComponentMeta(
  name: 'GridViewLayout',
  path: CatalogFolder.layoutPrimitives,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The grid delegates a grid page offers: two columns first, then wider
/// and adaptive choices.
final _gridDelegates = <RequiredPreset<SliverGridDelegate>>[
  const RequiredPreset('2 columns', _twoColumns),
  const RequiredPreset('4 columns', _fourColumns),
  const RequiredPreset('Max 120 px', _max120),
];

SliverGridDelegate _twoColumns(BuildContext context) =>
    const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2);
SliverGridDelegate _fourColumns(BuildContext context) =>
    const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4);
SliverGridDelegate _max120(BuildContext context) =>
    const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 120);

/// A fresh set of knobs: one per constructor param, in constructor order.
GridViewLayoutKnobsArgs _knobs() => GridViewLayoutKnobsArgs(
  style: styleKnob(),
  gridDelegate: requiredPresetKnob('gridDelegate', _gridDelegates),
  controller: presetKnob('controller', scrollControllerPresets),
  physics: presetKnob('physics', scrollPhysicsPresets),
  itemCount: slotCountKnob('itemCount', initial: 3),
  itemBuilder: presetKnob('itemBuilder', slotItemBuilders),
  findChildIndexCallback: presetKnob(
    'findChildIndexCallback',
    findChildIndexPresets,
  ),
  scrollCacheExtent: presetKnob('scrollCacheExtent', scrollCacheExtentPresets),
  semanticsLabel: presetKnob('semanticsLabel', scrollSemanticsLabelPresets),
  scrollFocusStyle: presetKnob('scrollFocusStyle', scrollFocusStylePresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
GridViewLayoutKnobsArgs _fixedKnobs() => GridViewLayoutKnobsArgs.fixed(
  style: widgetStylePresets.first,
  gridDelegate: _gridDelegates.first,
  controller: scrollControllerPresets.first,
  physics: scrollPhysicsPresets.first,
  itemBuilder: slotItemBuilders.first,
  findChildIndexCallback: findChildIndexPresets.first,
  scrollCacheExtent: scrollCacheExtentPresets.first,
  semanticsLabel: scrollSemanticsLabelPresets.first,
  scrollFocusStyle: scrollFocusStylePresets.first,
);

/// The height the scroll stories give the view, since a vertical scroll
/// needs a bounded height.
const _height = 320.0;

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
GridViewLayout _frameChild(
  BuildContext context,
  GridViewLayoutKnobsArgs args,
) => GridViewLayout.builder(
  gridDelegate: _gridDelegates.first.valueOf(context),
  itemCount: 6,
  itemBuilder: (context, index) =>
      slotItemBuilders.first.valueOf(context)(context, index),
);

/// A two-column grid of six slots in a bounded height, the layout every
/// frame story shows.
Widget _sample(BuildContext context) =>
    SizedBox(height: _height, child: _frameChild(context, _fixedKnobs()));

final $Playground = _BuilderStory(
  args: _knobs(),
  setup: (context, child, args) =>
      LayoutStoryScope(child: fillingPlaygroundSetup(context, child, args)),
  builder: (context, args) {
    final controller = args.controller.build(context);
    return GridViewLayout.builder(
      style: args.style.build(context),
      gridDelegate: args.gridDelegate.valueOf(context),
      scrollDirection: args.scrollDirection,
      reverse: args.reverse,
      controller: controller,
      primary: ScrollKnobGuards.primary(
        primary: args.primary,
        controller: controller,
      ),
      physics: args.physics.build(context),
      showScrollbar: args.showScrollbar,
      shrinkWrap: args.shrinkWrap,
      itemCount: args.itemCount,
      itemBuilder: args.itemBuilder.build(context) ?? (_, _) => null,
      findChildIndexCallback: args.findChildIndexCallback.build(context),
      addAutomaticKeepAlives: args.addAutomaticKeepAlives,
      addRepaintBoundaries: args.addRepaintBoundaries,
      addSemanticIndexes: args.addSemanticIndexes,
      scrollCacheExtent: args.scrollCacheExtent.build(context),
      semanticChildCount: ScrollKnobGuards.semanticChildCount(
        count: args.semanticChildCount,
        itemCount: args.itemCount,
      ),
      dragStartBehavior: args.dragStartBehavior,
      keyboardDismissBehavior: args.keyboardDismissBehavior,
      restorationId: args.restorationId,
      clipBehavior: args.clipBehavior,
      focusable: args.focusable,
      semanticsLabel: args.semanticsLabel.build(context),
      scrollFocusStyle: args.scrollFocusStyle.build(context),
    );
  },
);

/// A two-column grid of four slots with the given props, each left at its
/// default unless named.
GridViewLayout _variantGrid(
  BuildContext context, {
  Axis scrollDirection = Axis.vertical,
  bool reverse = false,
  bool? primary,
  bool? showScrollbar,
  bool shrinkWrap = false,
  bool addAutomaticKeepAlives = true,
  bool addRepaintBoundaries = true,
  bool addSemanticIndexes = true,
  DragStartBehavior dragStartBehavior = DragStartBehavior.start,
  ScrollViewKeyboardDismissBehavior? keyboardDismissBehavior,
  Clip clipBehavior = Clip.hardEdge,
  bool? focusable,
}) {
  final slots = slotChildren(4);
  return GridViewLayout.builder(
    gridDelegate: _gridDelegates.first.valueOf(context),
    scrollDirection: scrollDirection,
    reverse: reverse,
    primary: primary,
    showScrollbar: showScrollbar,
    shrinkWrap: shrinkWrap,
    itemCount: slots.length,
    itemBuilder: (_, index) => slots[index],
    addAutomaticKeepAlives: addAutomaticKeepAlives,
    addRepaintBoundaries: addRepaintBoundaries,
    addSemanticIndexes: addSemanticIndexes,
    dragStartBehavior: dragStartBehavior,
    keyboardDismissBehavior: keyboardDismissBehavior,
    clipBehavior: clipBehavior,
    focusable: focusable,
  );
}

/// A bounded box for a grid, which a Variants section lays out in a column of
/// unbounded height.
Widget _variantBox(Widget grid) =>
    fixedBox(width: 300, height: 200, child: grid);

/// One section per enum or bool prop, each value a grid of four slots.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    enumSection(
      property: 'scrollDirection',
      values: Axis.values,
      cell: (value) =>
          _variantBox(_variantGrid(context, scrollDirection: value)),
    ),
    boolSection(
      property: 'reverse',
      cell: (value) => _variantBox(_variantGrid(context, reverse: value)),
    ),
    boolSection(
      property: 'primary',
      cell: (value) => _variantBox(_variantGrid(context, primary: value)),
    ),
    boolSection(
      property: 'showScrollbar',
      cell: (value) => _variantBox(_variantGrid(context, showScrollbar: value)),
    ),
    boolSection(
      property: 'shrinkWrap',
      cell: (value) => _variantBox(_variantGrid(context, shrinkWrap: value)),
    ),
    boolSection(
      property: 'addAutomaticKeepAlives',
      cell: (value) =>
          _variantBox(_variantGrid(context, addAutomaticKeepAlives: value)),
    ),
    boolSection(
      property: 'addRepaintBoundaries',
      cell: (value) =>
          _variantBox(_variantGrid(context, addRepaintBoundaries: value)),
    ),
    boolSection(
      property: 'addSemanticIndexes',
      cell: (value) =>
          _variantBox(_variantGrid(context, addSemanticIndexes: value)),
    ),
    enumSection(
      property: 'dragStartBehavior',
      values: DragStartBehavior.values,
      cell: (value) =>
          _variantBox(_variantGrid(context, dragStartBehavior: value)),
    ),
    enumSection(
      property: 'keyboardDismissBehavior',
      values: ScrollViewKeyboardDismissBehavior.values,
      cell: (value) =>
          _variantBox(_variantGrid(context, keyboardDismissBehavior: value)),
    ),
    enumSection(
      property: 'clipBehavior',
      values: Clip.values,
      cell: (value) => _variantBox(_variantGrid(context, clipBehavior: value)),
    ),
    boolSection(
      property: 'focusable',
      cell: (value) => _variantBox(_variantGrid(context, focusable: value)),
    ),
  ],
);

final $Variants = _BuilderStory(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

final $Accessibility = _BuilderStory(
  scenarios: accessibilityScenarios(build: _sample),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _photoScenario = 'Photo gallery: recent photos';
const _shopScenario = 'E-commerce: products in a category';
const _cuisineScenario = 'Food delivery: choose a cuisine';

/// The height every Example scene gives its grid, since a vertical scroll
/// needs a bounded height.
const _sceneHeight = 360.0;

const _titleStyle = TextStyle(fontWeight: FontWeight.w600);

/// A scene: [title] over [grid], which takes the rest of the height.
Widget _titled(BuildContext context, SampleText title, Widget grid) => SizedBox(
  height: _sceneHeight * sceneTextScale(context),
  child: ColumnLayout(
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: context.theme.space.sm,
    style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
    children: [
      Text(title.of(context), style: _titleStyle),
      Expanded(child: grid),
    ],
  ),
);

const _photoTitle = SampleText(th: 'ภาพล่าสุด', en: 'Recent photos');

const _photoDates = [
  SampleText(th: 'วันนี้ 14:30', en: 'Today 14:30'),
  SampleText(th: 'วันนี้ 09:12', en: 'Today 09:12'),
  SampleText(th: 'เมื่อวาน 18:45', en: 'Yesterday 18:45'),
  SampleText(th: 'เมื่อวาน 12:03', en: 'Yesterday 12:03'),
  SampleText(th: '24 พ.ย. 16:20', en: '24 Nov 16:20'),
  SampleText(th: '24 พ.ย. 08:55', en: '24 Nov 08:55'),
  SampleText(th: '22 พ.ย. 19:40', en: '22 Nov 19:40'),
  SampleText(th: '22 พ.ย. 11:15', en: '22 Nov 11:15'),
];

Widget _photoScene(BuildContext context) => _titled(
  context,
  _photoTitle,
  GridViewLayout.builder(
    gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: 150,
      mainAxisExtent: 180 * sceneTextScale(context),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
    ),
    itemCount: _photoDates.length,
    itemBuilder: (context, index) => ColumnLayout(
      crossAxisAlignment: CrossAxisAlignment.start,
      gap: context.theme.space.sm,
      children: [
        const StratumSlot(name: 'photo', height: 88),
        Text(_photoDates[index].of(context)),
      ],
    ),
  ),
);

const _shopTitle = SampleText(th: 'เสื้อผ้าผู้ชาย', en: 'Menswear');

class _Product {
  const _Product({required this.name, required this.price});

  final SampleText name;
  final SampleText price;
}

const _products = [
  _Product(
    name: SampleText(th: 'เสื้อยืดคอกลม', en: 'Crew-neck T-shirt'),
    price: SampleText(th: '฿250', en: '฿250'),
  ),
  _Product(
    name: SampleText(th: 'กางเกงยีนส์ขายาว', en: 'Slim jeans'),
    price: SampleText(th: '฿1,250', en: '฿1,250'),
  ),
  _Product(
    name: SampleText(th: 'รองเท้าผ้าใบ', en: 'Canvas sneakers'),
    price: SampleText(th: '฿990', en: '฿990'),
  ),
  _Product(
    name: SampleText(th: 'กระเป๋าผ้าสะพาย', en: 'Canvas tote bag'),
    price: SampleText(th: '฿390', en: '฿390'),
  ),
  _Product(
    name: SampleText(th: 'หมวกแก๊ป', en: 'Baseball cap'),
    price: SampleText(th: '฿320', en: '฿320'),
  ),
  _Product(
    name: SampleText(th: 'ถุงเท้า 3 คู่', en: 'Socks, 3 pairs'),
    price: SampleText(th: '฿150', en: '฿150'),
  ),
];

Widget _shopScene(BuildContext context) => _titled(
  context,
  _shopTitle,
  GridViewLayout.builder(
    gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: 170,
      mainAxisExtent: 208 * sceneTextScale(context),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
    ),
    itemCount: _products.length,
    itemBuilder: (context, index) {
      final product = _products[index];
      return ColumnLayout(
        crossAxisAlignment: CrossAxisAlignment.start,
        gap: context.theme.space.sm,
        children: [
          const StratumSlot(name: 'product photo', height: 88),
          Text(product.name.of(context), maxLines: 2),
          Text(product.price.of(context), style: _titleStyle),
        ],
      );
    },
  ),
);

const _cuisineTitle = SampleText(
  th: 'วันนี้กินอะไรดี',
  en: 'What to eat today',
);

class _Cuisine {
  const _Cuisine({required this.name, required this.shops});

  final SampleText name;
  final SampleText shops;
}

const _cuisines = [
  _Cuisine(
    name: SampleText(th: 'อาหารไทย', en: 'Thai'),
    shops: SampleText(th: '48 ร้าน', en: '48 shops'),
  ),
  _Cuisine(
    name: SampleText(th: 'อาหารญี่ปุ่น', en: 'Japanese'),
    shops: SampleText(th: '31 ร้าน', en: '31 shops'),
  ),
  _Cuisine(
    name: SampleText(th: 'อาหารอิตาเลียน', en: 'Italian'),
    shops: SampleText(th: '17 ร้าน', en: '17 shops'),
  ),
  _Cuisine(
    name: SampleText(th: 'อาหารเกาหลี', en: 'Korean'),
    shops: SampleText(th: '24 ร้าน', en: '24 shops'),
  ),
];

Widget _cuisineTile(BuildContext context, _Cuisine cuisine) => StratumInkWell(
  onTap: reportCallback(context, 'onTap'),
  child: ContainerLayout(
    style: WidgetStyle(
      padding: EdgeInsets.all(context.theme.space.md),
      backgroundColor: context.theme.color.background.color.gray,
    ),
    child: ColumnLayout(
      crossAxisAlignment: CrossAxisAlignment.start,
      gap: context.theme.space.sm,
      children: [
        const Icon(PhosphorIconsRegular.forkKnife),
        Text(cuisine.name.of(context), style: _titleStyle),
        Text(cuisine.shops.of(context)),
      ],
    ),
  ),
);

Widget _cuisineScene(BuildContext context) => _titled(
  context,
  _cuisineTitle,
  GridViewLayout.builder(
    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 2,
      mainAxisExtent: 160 * sceneTextScale(context),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
    ),
    itemCount: _cuisines.length,
    itemBuilder: (context, index) => _cuisineTile(context, _cuisines[index]),
  ),
);

final $Example = _BuilderStory(
  scenarios: exampleScenarios([
    ExampleScenario(
      name: _photoScenario,
      scene: _photoScene,
      needsWholeStage: true,
    ),
    ExampleScenario(
      name: _shopScenario,
      scene: _shopScene,
      needsWholeStage: true,
    ),
    ExampleScenario(
      name: _cuisineScenario,
      scene: _cuisineScene,
      needsWholeStage: true,
    ),
    ...recipeScenarios(wholeStage: wholeStageRecipes),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
