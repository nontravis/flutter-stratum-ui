import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/side_divider.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/split_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/focus_border/stratum_focus_border_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll.dart';
import 'package:flutter_stratum_ui/src/components/common/model/side_divider/stratum_side_divider_handle.dart';
import 'package:flutter_stratum_ui/src/components/common/model/split_layout/split_divider_state.dart';
import 'package:flutter_stratum_ui/src/components/common/model/split_layout/split_layout_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/split_layout/split_pane.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_setting/widget_setting_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../../kit/accessibility_scenarios.dart';
import '../../kit/custom_size_presets.dart';
import '../../kit/docs/catalog_docs.dart';
import '../../kit/docs/catalog_usage.dart';
import '../../kit/docs/stratum_docs.dart';
import '../../kit/docs/usage_example.dart';
import '../../kit/docs/usage_stand_ins.dart' show DetailPane, ListPane;
import '../../kit/example_scenario.dart';
import '../../kit/playground_frame.dart';
import '../../kit/preset.dart';
import '../../kit/sample_text.dart';
import '../../kit/scene_scale.dart';
import '../../kit/story_set.dart';
import '../../kit/style_presets.dart';
import '../../shell/catalog_section.dart';
import '../../layout/layout_page.dart';
import '../../layout/layout_slots.dart';
import '../../kit/variants_grid.dart';
import 'primitive_variants.dart';
import 'recipes.dart';
import 'split_layout_knobs.dart';

part 'split_layout.stories.g.dart';
part 'split_layout.stories.usage.g.dart';

@UsageExample.show(fill: true)
Widget _example(BuildContext context) => SplitLayout(
  panes: [
    SplitPane(child: ListPane(), size: 240),
    SplitPane(child: DetailPane()),
  ],
);

const _docs = CatalogDocs(
  figma: null,
  usage: _$usage,
  dos: [
    'Use it to split a page body, such as a list beside its detail.',
    'Give the split a bounded extent along its axis.',
    'Keep the fractions in a SplitLayoutController when the app restores '
        'them.',
    recipeWindowDo,
  ],
  donts: [
    'Pass a pane both a size and a flex; the pane asserts it.',
    'Expect a vertical divider to paint; it paints nothing unless '
        'dividerBuilder paints it, though its hit area always spans the '
        'platform target size.',
  ],
  accessibility: [
    'The divider is a Tab stop; the arrow keys step it, Shift makes the step '
        'larger, and Home and End go to the limits.',
    'A screen reader reads the divider as a slider valued by the start '
        'pane\'s share, with increase and decrease actions.',
  ],
);

const meta = Meta(SplitLayout.new, argsType: SplitLayoutKnobs.new);

final componentMeta = ComponentMeta(
  name: 'SplitLayout',
  path: CatalogFolder.layoutPrimitives,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The height the split stories give the split, since a vertical split
/// needs a bounded height.
const _height = 320.0;

/// A fresh set of knobs: one per constructor param, in constructor order.
SplitLayoutKnobsArgs _knobs() => SplitLayoutKnobsArgs(
  panes: slotCountKnob('panes', initial: 2, min: 2, max: 4),
  controller: presetKnob('controller', _controllers),
  dividerLabel: presetKnob('dividerLabel', _dividerLabels),
  dividerBuilder: presetKnob('dividerBuilder', _dividerBuilders),
  dividerThickness: requiredPresetKnob('dividerThickness', _thicknesses),
  dividerPaintedThickness: presetKnob(
    'dividerPaintedThickness',
    _paintedThicknesses,
  ),
  customStyle: presetKnob('customStyle', _customStyles),
  setting: presetKnob('setting', widgetSettingPresets),
);

final _controllers = <Preset<SplitLayoutController>>[
  const Preset.none(),
  Preset(
    'Start pane 30%',
    (context) => LayoutStoryScope.held(context, SplitLayoutController.new),
  ),
];

/// The share the `Start pane 30%` preset gives the first pane.
const _startShare = 0.3;

/// [controller] holding [_startShare] for the first of [panes] panes and an
/// even share of the rest for each other, so the preset keeps its meaning at
/// every pane count; a split discards a list whose length differs from its
/// panes'. Refits only when [panes] changed since the last fit, so a knob
/// change keeps the position the EndUser dragged the divider to.
SplitLayoutController? _fitToPanes(
  BuildContext context,
  SplitLayoutController? controller,
  int panes,
) {
  if (controller == null) return null;
  if (!LayoutStoryScope.changed(context, 'panes', panes)) return controller;
  final rest = (1 - _startShare) / (panes - 1);
  return controller
    ..fractions = [_startShare, for (var i = 1; i < panes; i++) rest];
}

final _dividerLabels = <Preset<String>>[
  const Preset.none(),
  Preset('Label', (context) => SampleTexts.label.of(context)),
  Preset('Title', (context) => SampleTexts.title.of(context)),
];

/// The side divider a horizontal split paints with no builder, with [handle].
Preset<SplitDividerBuilder> _sideDivider(
  String name,
  StratumSideDividerHandle handle,
) => Preset(
  name,
  (_) =>
      (context, state) => StratumSideDivider(state: state, handle: handle),
);

/// The layout space between two panes, in px; the first is the param's
/// default.
final _thicknesses = <RequiredPreset<double>>[
  for (final thickness in const [0.0, 8.0, 16.0, 24.0])
    RequiredPreset(
      thickness == 0 ? '0 (default)' : '${thickness.round()}',
      (context) => thickness,
    ),
];

/// `None`, which takes the layout space as the painted width, then three
/// widths in px.
final _paintedThicknesses = customSizePresets(const [2.0, 8.0, 16.0]);

final _dividerBuilders = <Preset<SplitDividerBuilder>>[
  const Preset.none(),
  _sideDivider('Center handle', StratumSideDividerHandle.center),
  _sideDivider(
    'Center handle, on interaction',
    StratumSideDividerHandle.centerHide,
  ),
  _sideDivider('Top and bottom handles', StratumSideDividerHandle.topBottom),
  _sideDivider(
    'Top and bottom handles, on interaction',
    StratumSideDividerHandle.topBottomHide,
  ),
  _sideDivider('Line', StratumSideDividerHandle.divider),
  Preset(
    'No divider',
    (_) =>
        (context, state) => const SizedBox.shrink(),
  ),
  Preset(
    'Outlined hit area',
    (_) =>
        (context, state) =>
            ContainerLayout(style: stylePreset('Outlined').build(context)),
  ),
];

final _customStyles = <Preset<SplitLayoutStyle>>[
  const Preset.none(),
  Preset(
    'Heavy focus ring',
    (context) => SplitLayoutStyle(
      focus: StratumFocusBorderStyle(
        width: WidgetStatePropertyAll(context.theme.focus.outsideWidth),
        color: WidgetStatePropertyAll(context.theme.color.border.color.gray),
      ),
    ),
  ),
];

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
SplitLayoutKnobsArgs _fixedKnobs() => SplitLayoutKnobsArgs.fixed(
  controller: _controllers.first,
  dividerLabel: _dividerLabels.first,
  dividerBuilder: _dividerBuilders.first,
  dividerThickness: _thicknesses.first,
  dividerPaintedThickness: _paintedThicknesses.first,
  customStyle: _customStyles.first,
  setting: widgetSettingPresets.first,
);

/// [count] panes, each holding one named slot.
List<SplitPane> _panes(int count) => [
  for (final child in slotChildren(count)) SplitPane(child: child),
];

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
SplitLayout _frameChild(BuildContext context, SplitLayoutKnobsArgs args) =>
    SplitLayout(panes: _panes(2));

/// A two pane split on a bounded height, the layout every frame story shows.
Widget _sample(BuildContext context) =>
    SizedBox(height: _height, child: _frameChild(context, _fixedKnobs()));

/// A bounded box for a split, which a Variants section lays out in a column
/// of unbounded height.
Widget _variantBox(Widget split) =>
    fixedBox(width: 280, height: 160, child: split);

/// One section per enum or bool prop, each value a split of two slots.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    enumSection(
      property: 'axis',
      values: Axis.values,
      cell: (value) => _variantBox(SplitLayout(panes: _panes(2), axis: value)),
    ),
    boolSection(
      property: 'resizable',
      cell: (value) =>
          _variantBox(SplitLayout(panes: _panes(2), resizable: value)),
    ),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  setup: (context, child, args) => LayoutStoryScope(
    withSettings: true,
    child: fillingPlaygroundSetup(context, child, args),
  ),
  builder: (context, args) => SplitLayout(
    panes: _panes(args.panes),
    axis: args.axis,
    resizable: args.resizable,
    controller: _fitToPanes(
      context,
      args.controller.build(context),
      args.panes,
    ),
    dividerLabel: args.dividerLabel.build(context),
    dividerBuilder: args.dividerBuilder.build(context),
    dividerThickness: args.dividerThickness.valueOf(context),
    dividerPaintedThickness: args.dividerPaintedThickness.build(context),
    customStyle: args.customStyle.build(context),
    setting: args.setting.build(context),
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

/// The divider's only gesture is the drag that resizes the panes.
const _dragAlternative = GestureAlternative(
  gesture: SampleText(
    th: 'ลากตัวแบ่งเพื่อปรับขนาดช่อง',
    en: 'Drag the divider',
  ),
  alternative: SampleText(
    th:
        'แตะตัวแบ่ง แล้วแตะปุ่มขยับปุ่มใดปุ่มหนึ่ง; แตะสองครั้งที่ตัวแบ่งเพื่อกลับ'
        'ไปขนาดเริ่มต้น',
    en:
        'tap the divider, then tap a step button; double tap the divider for '
        'the default size',
  ),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _sample,
    gestureAlternatives: const [_dragAlternative],
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _emailScenario = 'Email: inbox beside the open message';
const _videoScenario = 'Video streaming: player beside the live chat';
const _estateScenario = 'Real estate: map beside the listings';

const _emailSubject = SampleText(
  th: 'ใบเสนอราคางานออกแบบ',
  en: 'Design work quotation',
);
const _emailSender = SampleText(
  th: 'จาก ร้านสตูดิโอใบไม้ 13:05',
  en: 'From Baimai Studio 13:05',
);
const _emailBody = SampleText(
  th: 'ส่งใบเสนอราคา ฿18,000 ตามที่คุยกันไว้',
  en: 'Here is the ฿18,000 quotation we discussed',
);

const _chatLines = [
  SampleText(th: 'สมชาย: ไลฟ์วันนี้สนุกมาก', en: 'Somchai: Today is great'),
  SampleText(
    th: 'มะลิ: ขอสูตรน้ำจิ้มหน่อยค่ะ',
    en: 'Mali: Can I have the sauce recipe?',
  ),
];

const _listings = [
  SampleText(th: 'คอนโดอารีย์ ฿4.5M', en: 'Ari condo ฿4.5M'),
  SampleText(th: 'ทาวน์โฮมลาดพร้าว ฿3.2M', en: 'Lat Phrao townhome ฿3.2M'),
];

/// [panes] on a bounded height, the size a split needs, taller as the text
/// grows.
Widget _splitScene(BuildContext context, List<SplitPane> panes) => SizedBox(
  height: _height * sceneTextScale(context),
  child: SplitLayout(panes: panes),
);

/// A pane of text that scrolls when a narrow pane wraps it past its height.
Widget _textPane(BuildContext context, List<Widget> children) => ColumnLayout(
  scroll: const Scroll(),
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.sm,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.sm)),
  children: children,
);

Widget _emailScene(BuildContext context) => _splitScene(context, [
  const SplitPane(
    size: 160,
    min: 120,
    child: StratumSlot(name: 'message list'),
  ),
  SplitPane(
    child: _textPane(context, [
      Text(_emailSubject.of(context)),
      Text(_emailSender.of(context)),
      Text(_emailBody.of(context)),
    ]),
  ),
]);

Widget _videoScene(BuildContext context) => _splitScene(context, [
  const SplitPane(flex: 2, child: StratumSlot(name: 'live player')),
  SplitPane(
    min: 160,
    child: _textPane(context, [
      for (final line in _chatLines) Text(line.of(context)),
    ]),
  ),
]);

Widget _estateScene(BuildContext context) => _splitScene(context, [
  const SplitPane(flex: 2, child: StratumSlot(name: 'map')),
  SplitPane(
    min: 160,
    child: _textPane(context, [
      for (final listing in _listings) Text(listing.of(context)),
    ]),
  ),
]);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _emailScenario, scene: _emailScene),
    ExampleScenario(name: _videoScenario, scene: _videoScene),
    ExampleScenario(name: _estateScenario, scene: _estateScene),
    ...recipeScenarios(wholeStage: wholeStageRecipes),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
