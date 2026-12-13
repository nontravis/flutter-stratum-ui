import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/list_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/scrollbar.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/docs/usage_stand_ins.dart' show SampleItem;
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'scrollbar_knobs.dart';

part 'scrollbar.stories.g.dart';
part 'scrollbar.stories.usage.g.dart';

/// The Developer's own scroll controller, held by their `State`.
final feedController = ScrollController();

@UsageExample.show()
Widget _example(BuildContext context) => SizedBox(
  height: 200,
  child: StratumScrollbar(
    controller: feedController,
    child: ListView.builder(
      controller: feedController,
      itemCount: 40,
      itemBuilder: (context, index) => SampleItem(index),
    ),
  ),
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=918-12954',
  ),
  usage: _$usage,
  dos: [
    'Pass the scroll view\'s own controller to both the scrollbar and the '
        'scroll view.',
    'Pick the macOS or Windows look only as a deliberate choice; the bar '
        'never follows the running platform.',
    'Give the scroll view a fixed height or width; the bar draws only while '
        'its content overflows.',
    'Leave the mode unset for the default, on-scroll: the thumb shows while '
        'the content scrolls and hides after it rests.',
    'Set `visibility` to `always` for dense content that needs a handle at '
        'once, such as a data table or terminal output.',
    'Point at the edge to reveal a hidden bar with a mouse; a touch press on '
        'a hidden bar reaches the content under it.',
  ],
  donts: [
    'Wrap a page that scrolls as a whole or a list that draws its own handle.',
    'Use it to set a value on a range; use a slider.',
    'Rely on dragging the thumb alone; keys, the wheel, and a track press '
        'scroll the same content.',
  ],
  accessibility: [
    'The bar takes no focus and adds no screen reader node; the scroll view '
        'reports its own position.',
    'Arrow keys, Page Up, Page Down, Home, and End scroll the focused scroll '
        'view.',
    'Pressing the track scrolls one viewport; a Windows arrow button scrolls '
        'one step and repeats while held.',
    'On-scroll hides the thumb at rest, so the clipped edge is the cue that '
        'content overflows; always mode keeps the thumb as that cue.',
    'Reduced motion keeps the fades and the wait; only the hover and drag '
        'change in thickness and color jumps.',
    'The 4 px thumb is under the 24 px target size; the keys and the track '
        'press scroll the same content.',
  ],
);

const meta = Meta(StratumScrollbar.new, argsType: ScrollbarKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Scrollbar',
  path: CatalogSection.control.label,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

const _alwaysVisible = StratumScrollbarStyle(
  visibility: StratumScrollbarVisibility.always,
);

const _onScroll = StratumScrollbarStyle(
  visibility: StratumScrollbarVisibility.onScroll,
);

const _itemWord = SampleText(th: 'รายการที่', en: 'Item');

/// The size of a scroll view in a Playground, Variants cell, or scenario
/// that takes no size of its own.
Size _viewportOf(Axis axis) =>
    axis == Axis.vertical ? const Size(240, 200) : const Size(280, 96);

/// One row of a list that overflows: a numbered label.
Widget _row(BuildContext context, int index, Axis axis) => ContainerLayout(
  style: WidgetStyle(
    width: axis == Axis.horizontal ? 88 : null,
    padding: EdgeInsets.all(context.theme.space.sm),
  ),
  child: Text('${_itemWord.of(context)} ${index + 1}'),
);

/// A scroll view of its own inside a [StratumScrollbar], the controller held
/// in its state.
class _BarDemo extends StatefulWidget {
  const _BarDemo({
    this.content = ScrollbarContent.verticalList,
    this.look = StratumScrollbarLook.custom,
    this.size,
    this.itemCount,
    this.itemBuilder,
    this.style = _alwaysVisible,
  });

  final ScrollbarContent content;
  final StratumScrollbarLook look;

  /// The bar's style; a still frame keeps its thumb at rest.
  final StratumScrollbarStyle style;

  /// The scroll view's box; null takes the default of its axis.
  final Size? size;

  /// How many rows the list holds; null takes the default of [content].
  final int? itemCount;

  /// Builds one row; null draws a numbered label.
  final IndexedWidgetBuilder? itemBuilder;

  @override
  State<_BarDemo> createState() => _BarDemoState();
}

class _BarDemoState extends State<_BarDemo> {
  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final axis = widget.content == ScrollbarContent.horizontalList
        ? Axis.horizontal
        : Axis.vertical;
    final size = widget.size ?? _viewportOf(axis);
    final count =
        widget.itemCount ??
        (widget.content == ScrollbarContent.fittingList ? 2 : 30);
    return SizedBox(
      width: size.width,
      height: size.height,
      child: StratumScrollbar(
        controller: _controller,
        look: widget.look,
        customStyle: widget.style,
        child: ListViewLayout.builder(
          controller: _controller,
          scrollDirection: axis,
          showScrollbar: false,
          itemCount: count,
          itemBuilder:
              widget.itemBuilder ?? (_, index) => _row(context, index, axis),
        ),
      ),
    );
  }
}

/// Gives the page the primary scroll controller a scrollbar with no
/// `controller` reads.
class _PrimaryController extends StatefulWidget {
  const _PrimaryController({required this.child});

  final Widget child;

  @override
  State<_PrimaryController> createState() => _PrimaryControllerState();
}

class _PrimaryControllerState extends State<_PrimaryController> {
  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      PrimaryScrollController(controller: _controller, child: widget.child);
}

/// A fresh set of knobs: one per constructor param but the controller.
ScrollbarKnobsArgs _knobs() => ScrollbarKnobsArgs(
  child: EnumArg<ScrollbarContent>(
    ScrollbarContent.verticalList,
    name: 'child',
    values: ScrollbarContent.values,
  ),
  look: EnumArg<StratumScrollbarLook>(
    StratumScrollbarLook.custom,
    name: 'look',
    values: StratumScrollbarLook.values,
  ),
  customWidth: presetKnob('customWidth', scrollbarCustomWidthPresets),
  customHeight: presetKnob('customHeight', scrollbarCustomHeightPresets),
  customStyle: presetKnob('customStyle', scrollbarCustomStylePresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
ScrollbarKnobsArgs _fixedKnobs() => ScrollbarKnobsArgs.fixed(
  child: ScrollbarContent.verticalList,
  look: StratumScrollbarLook.custom,
  customWidth: scrollbarCustomWidthPresets.first,
  customHeight: scrollbarCustomHeightPresets.first,
  customStyle: scrollbarCustomStylePresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumScrollbar _frameChild(BuildContext context, ScrollbarKnobsArgs args) =>
    const StratumScrollbar(child: SizedBox.shrink());

/// The scrollbar over a list that reads the page's primary controller.
StratumScrollbar _scrollbarOf(BuildContext context, ScrollbarKnobsArgs args) {
  final axis = args.child == ScrollbarContent.horizontalList
      ? Axis.horizontal
      : Axis.vertical;
  final size = _viewportOf(axis);
  return StratumScrollbar(
    look: args.look,
    customWidth: args.customWidth.build(context),
    customHeight: args.customHeight.build(context),
    customStyle: args.customStyle.build(context),
    child: SizedBox(
      width: size.width,
      height: size.height,
      child: ListViewLayout.builder(
        key: ValueKey(args.child),
        primary: true,
        scrollDirection: axis,
        showScrollbar: false,
        itemCount: args.child == ScrollbarContent.fittingList ? 2 : 30,
        itemBuilder: (context, index) => _row(context, index, axis),
      ),
    ),
  );
}

Widget _playgroundSetup(
  BuildContext context,
  Widget child,
  StoryArgs<Widget> args,
) => _PrimaryController(child: playgroundSetup(context, child, args));

/// The scrollbar at its defaults, the Accessibility scenarios' component.
Widget _bar(BuildContext context) => const _BarDemo();

const _overflowName = SampleText(
  th: 'เนื้อหาเกินกรอบ',
  en: 'Content overflows',
);
const _fitsName = SampleText(th: 'เนื้อหาพอดีกรอบ', en: 'Content fits');
const _onScrollName = SampleText(th: 'แสดงเมื่อเลื่อน', en: 'On scroll');

/// The states the High contrast scenario names, with the cue that carries
/// each beside the color.
final _contrastStates = [
  AccessibilityState(
    name: _overflowName,
    cue: const SampleText(
      th: 'แท่งเลื่อนที่ความยาวบอกส่วนที่เห็น',
      en: 'A thumb whose length shows the visible share',
    ),
    build: _bar,
  ),
  AccessibilityState(
    name: _fitsName,
    cue: const SampleText(
      th: 'ไม่มีแท่งเลื่อนและไม่มีราง',
      en: 'No thumb and no track',
    ),
    build: (context) => const _BarDemo(content: ScrollbarContent.fittingList),
  ),
  AccessibilityState(
    name: _onScrollName,
    cue: const SampleText(
      th: 'วางเมาส์ที่ขอบหรือเลื่อนเพื่อแสดงแท่งเลื่อน',
      en: 'Point at the edge or scroll to show the thumb',
    ),
    build: (context) => const _BarDemo(style: _onScroll),
  ),
];

/// The thumb's only gesture is the drag.
const _dragAlternative = GestureAlternative(
  gesture: SampleText(th: 'ลากแท่งเลื่อน', en: 'Drag the thumb'),
  alternative: SampleText(
    th: 'กดบนราง กดปุ่มลูกศรของแบบ Windows หรือกด Page Down',
    en: 'press the track, press a Windows arrow button, or press Page Down',
  ),
);

/// Every look on both axes, and a list that fits.
Widget _variantsGrid() => VariantsGrid(
  sections: [
    for (final look in StratumScrollbarLook.values)
      VariantSection(
        title: look.name,
        cells: [
          VariantCell(
            caption: 'vertical',
            child: _BarDemo(look: look, size: const Size(160, 140)),
          ),
          VariantCell(
            caption: 'horizontal',
            child: _BarDemo(
              look: look,
              content: ScrollbarContent.horizontalList,
              size: const Size(200, 80),
            ),
          ),
        ],
      ),
    VariantSection(
      title: 'content fits',
      cells: [
        VariantCell(
          caption: 'no thumb, no track',
          child: _BarDemo(
            content: ScrollbarContent.fittingList,
            size: const Size(160, 140),
          ),
        ),
      ],
    ),
  ],
);

const _devScenario = 'Developer tools: reading a build log';
const _bankScenario = 'Banking: a statement in a desktop app';
const _notesScenario = 'Notes: a long note on a Mac';

const _logTitle = SampleText(th: 'บันทึกการสร้างแอป', en: 'Build log');
const _logLines = [
  SampleText(th: 'ติดตั้งแพ็กเกจเสร็จแล้ว', en: 'Packages installed'),
  SampleText(th: 'คอมไพล์โมดูล checkout', en: 'Compiling module checkout'),
  SampleText(th: 'คอมไพล์โมดูล profile', en: 'Compiling module profile'),
  SampleText(th: 'คำเตือน: พบ API ที่เลิกใช้', en: 'Warning: deprecated API'),
  SampleText(th: 'ทดสอบผ่าน 128 รายการ', en: '128 tests passed'),
];

const _statementTitle = SampleText(
  th: 'รายการเดินบัญชีเดือนนี้',
  en: 'This month\'s statement',
);
const _transactions = [
  SampleText(
    th: 'ร้านข้าวมันไก่ป้าแดง -฿120.00',
    en: 'Pa Daeng Chicken Rice -฿120.00',
  ),
  SampleText(
    th: 'เงินเดือนเข้า +฿32,000.00',
    en: 'Salary received +฿32,000.00',
  ),
  SampleText(th: 'ค่าไฟฟ้า -฿1,480.50', en: 'Electricity bill -฿1,480.50'),
  SampleText(
    th: 'โอนให้คุณสมศรี -฿1,250.00',
    en: 'Transfer to Somsri -฿1,250.00',
  ),
  SampleText(th: 'ตลาดสดบางรัก -฿356.00', en: 'Bang Rak market -฿356.00'),
];

const _noteTitle = SampleText(
  th: 'แผนทริปเชียงใหม่',
  en: 'Chiang Mai trip plan',
);
const _noteLines = [
  SampleText(
    th: 'วันแรก: ดอยสุเทพและตลาดวโรรส',
    en: 'Day one: Doi Suthep and Warorot market',
  ),
  SampleText(
    th: 'วันที่สอง: คลาสทำอาหารเช้า',
    en: 'Day two: morning cooking class',
  ),
  SampleText(
    th: 'วันที่สาม: ปางช้างและน้ำพุร้อน',
    en: 'Day three: elephant sanctuary and hot springs',
  ),
  SampleText(
    th: 'จองโรงแรมใกล้ประตูท่าแพ',
    en: 'Book a hotel near Tha Phae gate',
  ),
];

/// A scene: [title], then a scroll view of [lines] drawn in [look].
Widget _scene(
  BuildContext context, {
  required SampleText title,
  required List<SampleText> lines,
  required StratumScrollbarLook look,
}) => ColumnLayout(
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.sm,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    Text(title.of(context)),
    _BarDemo(
      look: look,
      size: const Size(double.infinity, 220),
      itemCount: 24,
      itemBuilder: (context, index) => ContainerLayout(
        style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.sm)),
        child: Text(lines[index % lines.length].of(context)),
      ),
    ),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  setup: _playgroundSetup,
  builder: _scrollbarOf,
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => _variantsGrid(),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _bar,
    states: _contrastStates,
    gestureAlternatives: const [_dragAlternative],
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

final $Example = _Story(
  scenarios: [
    ExampleScenario(
      name: _devScenario,
      scene: (context) => _scene(
        context,
        title: _logTitle,
        lines: _logLines,
        look: StratumScrollbarLook.custom,
      ),
    ),
    ExampleScenario(
      name: _bankScenario,
      scene: (context) => _scene(
        context,
        title: _statementTitle,
        lines: _transactions,
        look: StratumScrollbarLook.windows,
      ),
    ),
    ExampleScenario(
      name: _notesScenario,
      scene: (context) => _scene(
        context,
        title: _noteTitle,
        lines: _noteLines,
        look: StratumScrollbarLook.macOs,
      ),
    ),
  ],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
