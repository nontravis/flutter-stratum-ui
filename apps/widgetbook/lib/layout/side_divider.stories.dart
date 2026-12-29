import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/page_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/side_divider.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/split_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/page_layout/page_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/responsive/responsive.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll.dart';
import 'package:flutter_stratum_ui/src/components/common/model/side_divider/stratum_side_divider_handle.dart';
import 'package:flutter_stratum_ui/src/components/common/model/split_layout/split_divider_state.dart';
import 'package:flutter_stratum_ui/src/components/common/model/split_layout/split_pane.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/docs/usage_stand_ins.dart' show DetailPane, ListPane;
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/scene_scale.dart';
import '../kit/story_set.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'side_divider_knobs.dart';

part 'side_divider.stories.g.dart';
part 'side_divider.stories.usage.g.dart';

@UsageExample.show(fill: true)
Widget _example(BuildContext context) => PageLayout(
  inlinePanes: Responsive(true),
  left: ListPane(),
  leftSide: PageSide(dividerHandle: StratumSideDividerHandle.centerHide),
  body: DetailPane(),
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=40001322-435612',
  ),
  usage: _$usage,
  dos: [
    'Pick its handle with a page side\'s `dividerHandle`, so the page '
        'paints it from the state its split computes.',
    'Pick a Hide handle when the seam should stay quiet until the pointer '
        'or focus reaches it.',
  ],
  donts: [
    'Use it to separate rows or fields inside a card or list.',
    'Expect it to take a drag, a key, or focus; the split owns them.',
  ],
  accessibility: [
    'It adds nothing to the semantics tree; the split reads as the slider.',
    'A Hide handle shows its pills while hovered, dragged, or focused, so '
        'the shape marks the state as well as the color.',
    'A state change jumps instead of fading under reduced motion.',
  ],
);

const meta = Meta(StratumSideDivider.new, argsType: SideDividerKnobs.new);

final componentMeta = ComponentMeta(
  name: 'SideDivider',
  path: CatalogSection.layout.label,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The height of the seam the stories draw.
const _height = 320.0;

/// The width of the Playground's split, which has no size of its own.
const _playgroundWidth = 320.0;

/// A fresh set of knobs: one per constructor param, in constructor order; the
/// `None` preset of `state` leaves the state to the split.
SideDividerKnobsArgs _knobs() => SideDividerKnobsArgs(
  state: presetKnob('state', _states),
  customStyle: presetKnob('customStyle', _customStyles),
);

final _states = <Preset<SplitDividerState>>[
  const Preset.none(),
  Preset('Hovered', (context) => const SplitDividerState(hovered: true)),
  Preset('Dragging', (context) => const SplitDividerState(dragging: true)),
  Preset('Focused', (context) => const SplitDividerState(focused: true)),
];

final _customStyles = <Preset<WidgetStyle>>[
  const Preset.none(),
  Preset(
    'Tinted pill',
    (context) =>
        WidgetStyle(backgroundColor: context.theme.color.border.color.brand),
  ),
];

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
SideDividerKnobsArgs _fixedKnobs() => SideDividerKnobsArgs.fixed(
  state: _states.first,
  customStyle: _customStyles.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumSideDivider _frameChild(
  BuildContext context,
  SideDividerKnobsArgs args,
) => const StratumSideDivider(state: SplitDividerState());

/// A side pane and a main pane with [divider] on the seam between them, as
/// wide as the Figma divider, as tall as its parent allows. A picture of a
/// state: the divider takes no hover, drag, or focus here.
Widget _seamRow(Widget divider) => RowLayout(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    const Expanded(child: StratumSlot(name: 'side pane')),
    SizedBox(width: StratumSideDivider.thickness, child: divider),
    const Expanded(flex: 2, child: StratumSlot(name: 'main content')),
  ],
);

/// [_seamRow] on the fixed height the frame stories draw.
Widget _seam(BuildContext context, Widget divider) => SizedBox(
  height: _height * sceneTextScale(context),
  child: _seamRow(divider),
);

/// The divider of [handle] in [state], the picture the Accessibility state
/// rows draw.
Widget _sample(
  BuildContext context, {
  SplitDividerState state = const SplitDividerState(),
}) => _seam(
  context,
  StratumSideDivider(state: state, handle: StratumSideDividerHandle.centerHide),
);

/// The width of the side pane the Playground opens at, in logical pixels.
const _sidePaneWidth = 240.0;

/// The narrowest either pane of the Playground's split takes.
const _paneMinWidth = 120.0;

/// A resizable split of a side pane and a main content that paints a side
/// divider of [handle] on its seam, so a hover, a drag, Tab, and the arrow
/// keys show the divider's real states, unless [pinned] holds one.
Widget _liveSplit(
  BuildContext context,
  StratumSideDividerHandle handle,
  WidgetStyle? customStyle, [
  SplitDividerState? pinned,
]) => SplitLayout(
  panes: const [
    SplitPane(
      child: StratumSlot(name: 'side pane'),
      size: _sidePaneWidth,
      min: _paneMinWidth,
    ),
    SplitPane(
      child: StratumSlot(name: 'main content'),
      min: _paneMinWidth,
    ),
  ],
  dividerThickness: StratumSideDivider.thickness,
  dividerBuilder: (context, state) => StratumSideDivider(
    state: pinned ?? state,
    handle: handle,
    customStyle: customStyle,
  ),
);

/// The live split on the fixed height the frame stories draw, with a Hide
/// handle: the base sample the Accessibility scenarios put through Tab, the
/// arrow keys, and a screen reader.
Widget _liveSample(BuildContext context) => SizedBox(
  height: _height * sceneTextScale(context),
  child: _liveSplit(context, StratumSideDividerHandle.centerHide, null),
);

final $Playground = _Story(
  args: _knobs(),
  setup: (context, child, args) => playgroundSetup(
    context,
    fixedBox(
      width: _playgroundWidth,
      height: _height * sceneTextScale(context),
      child: _liveSplit(
        context,
        args.handle,
        args.customStyle.build(context),
        args.state.build(context),
      ),
    ),
    args,
  ),
  builder: _frameChild,
);

/// The widths of one Variants cell, and its height.
const _cellWidth = 220.0;
const _cellHeight = 160.0;

/// The handles whose pills show only while hovered, dragged, or focused: the
/// only ones a focused state changes.
const _hidingHandles = {
  StratumSideDividerHandle.centerHide,
  StratumSideDividerHandle.topBottomHide,
};

/// One Variants cell: [handle] in [state] on a seam between two panes.
VariantCell _variantCell(
  String caption,
  StratumSideDividerHandle handle,
  SplitDividerState state,
) => VariantCell(
  caption: caption,
  child: fixedBox(
    width: _cellWidth,
    height: _cellHeight,
    child: _seamRow(StratumSideDivider(state: state, handle: handle)),
  ),
);

/// Every handle in every state it looks different in.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    for (final handle in StratumSideDividerHandle.values)
      VariantSection(
        title: handle.name,
        cells: [
          _variantCell('normal', handle, const SplitDividerState()),
          _variantCell(
            'hovered',
            handle,
            const SplitDividerState(hovered: true),
          ),
          _variantCell(
            'pressed',
            handle,
            const SplitDividerState(dragging: true),
          ),
          if (_hidingHandles.contains(handle))
            _variantCell(
              'focused',
              handle,
              const SplitDividerState(focused: true),
            ),
        ],
      ),
  ],
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

const _motionTrigger = MotionTrigger(
  label: SampleText(th: 'ชี้ที่ตัวแบ่ง', en: 'Hover the divider'),
  build: _motionScene,
);

Widget _motionScene(BuildContext context, bool triggered) =>
    _sample(context, state: SplitDividerState(hovered: triggered));

const _normalState = SampleText(th: 'ปกติ', en: 'Normal');
const _normalCue = SampleText(
  th: 'ไม่มีแคปซูลที่ตัวแบ่ง',
  en: 'No pill shows on the divider',
);
const _hoveredState = SampleText(th: 'ชี้เมาส์', en: 'Hovered');
const _hoveredCue = SampleText(
  th: 'แคปซูลปรากฏกลางตัวแบ่ง',
  en: 'A pill appears at the center of the divider',
);
const _pressedState = SampleText(th: 'กดลาก', en: 'Pressed');
const _pressedCue = SampleText(
  th: 'แคปซูลปรากฏกลางตัวแบ่ง และเข้มขึ้น',
  en: 'A darker pill appears at the center of the divider',
);
const _focusedState = SampleText(th: 'โฟกัส', en: 'Focused');
const _focusedCue = SampleText(
  th: 'แคปซูลปรากฏกลางตัวแบ่ง',
  en: 'A pill appears at the center of the divider',
);

final _dividerStates = [
  AccessibilityState(
    name: _normalState,
    cue: _normalCue,
    build: (context) => _sample(context),
  ),
  AccessibilityState(
    name: _hoveredState,
    cue: _hoveredCue,
    build: (context) =>
        _sample(context, state: const SplitDividerState(hovered: true)),
  ),
  AccessibilityState(
    name: _pressedState,
    cue: _pressedCue,
    build: (context) =>
        _sample(context, state: const SplitDividerState(dragging: true)),
  ),
  AccessibilityState(
    name: _focusedState,
    cue: _focusedCue,
    build: (context) =>
        _sample(context, state: const SplitDividerState(focused: true)),
  ),
];

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _liveSample,
    motionTrigger: _motionTrigger,
    states: _dividerStates,
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _emailScenario = 'Email: folder list beside the inbox';
const _adminScenario = 'Admin console: filters beside the order table';
const _travelScenario = 'Travel: itinerary beside the map';

const _folders = [
  SampleText(th: 'กล่องจดหมายเข้า', en: 'Inbox'),
  SampleText(th: 'ฉบับร่าง', en: 'Drafts'),
  SampleText(th: 'ส่งแล้ว', en: 'Sent'),
];
const _inboxMail = [
  SampleText(
    th: 'ใบแจ้งหนี้เดือนธันวาคม ฿2,450',
    en: 'December invoice ฿2,450',
  ),
  SampleText(th: 'นัดประชุมวันพฤหัสบดี 10:00', en: 'Meeting on Thursday 10:00'),
];
const _filters = [
  SampleText(th: 'สถานะ: รอจัดส่ง', en: 'Status: awaiting shipment'),
  SampleText(th: 'ช่วงราคา ฿500 - ฿2,000', en: 'Price range ฿500 - ฿2,000'),
];
const _orders = [
  SampleText(
    th: 'คำสั่งซื้อ #1042 สมชาย ฿1,290',
    en: 'Order #1042 Somchai ฿1,290',
  ),
  SampleText(th: 'คำสั่งซื้อ #1043 มะลิ ฿780', en: 'Order #1043 Mali ฿780'),
];
const _itinerary = [
  SampleText(th: '08:30 ท่าเรือเกาะล้าน', en: '08:30 Koh Larn pier'),
  SampleText(th: '12:00 อาหารกลางวันริมหาด', en: '12:00 Beach lunch'),
];

/// The side pane's width bounds in an Example page, and the width it opens at:
/// narrow enough that the seam has room to move on the catalog's mobile
/// window, where the page's default center minimum would pin it.
const _pageSideMin = 100.0;
const _pageSideMax = 360.0;
const _pageSideOpen = 150.0;
const _pageCenterMin = 120.0;

/// A page whose start pane holds [side], with [handle] on its divider.
Widget _pageScene(
  BuildContext context, {
  required StratumSideDividerHandle handle,
  required Widget side,
  required Widget body,
}) => SizedBox(
  height: _height * sceneTextScale(context),
  child: _PageScene(handle: handle, side: side, body: body),
);

/// A [PageLayout] that opens its side pane at [_pageSideOpen].
class _PageScene extends StatefulWidget {
  const _PageScene({
    required this.handle,
    required this.side,
    required this.body,
  });

  final StratumSideDividerHandle handle;
  final Widget side;
  final Widget body;

  @override
  State<_PageScene> createState() => _PageSceneState();
}

class _PageSceneState extends State<_PageScene> {
  final _controller = PageLayoutController(leftWidth: _pageSideOpen);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PageLayout(
    controller: _controller,
    inlinePanes: const Responsive(true),
    minCenterWidth: _pageCenterMin,
    leftSide: PageSide(
      minWidth: _pageSideMin,
      maxWidth: _pageSideMax,
      dividerHandle: widget.handle,
    ),
    left: widget.side,
    body: widget.body,
  );
}

/// A pane of text that scrolls when a narrow pane wraps it past its height.
Widget _textPane(BuildContext context, List<SampleText> lines) => ColumnLayout(
  scroll: const Scroll(),
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.sm,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.sm)),
  children: [for (final line in lines) Text(line.of(context))],
);

Widget _emailScene(BuildContext context) => _pageScene(
  context,
  handle: StratumSideDividerHandle.center,
  side: _textPane(context, _folders),
  body: _textPane(context, _inboxMail),
);

Widget _adminScene(BuildContext context) => _pageScene(
  context,
  handle: StratumSideDividerHandle.topBottomHide,
  side: _textPane(context, _filters),
  body: _textPane(context, _orders),
);

Widget _travelScene(BuildContext context) => _pageScene(
  context,
  handle: StratumSideDividerHandle.divider,
  side: _textPane(context, _itinerary),
  body: const StratumSlot(name: 'map'),
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _emailScenario, scene: _emailScene),
    ExampleScenario(name: _adminScenario, scene: _adminScene),
    ExampleScenario(name: _travelScenario, scene: _travelScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
