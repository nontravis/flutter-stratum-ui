import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/list_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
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
import '../kit/example_gallery.dart';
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
        'change in thickness jumps.',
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
    this.padding,
    this.initialFraction = 0,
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

  /// The space around the rows, which scrolls with them.
  final EdgeInsetsGeometry? padding;

  /// Where the view opens, as a share of its scrollable distance.
  final double initialFraction;

  @override
  State<_BarDemo> createState() => _BarDemoState();
}

class _BarDemoState extends State<_BarDemo> {
  final _controller = ScrollController();

  @override
  void initState() {
    super.initState();
    if (widget.initialFraction == 0) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_controller.hasClients) return;
      _controller.jumpTo(
        widget.initialFraction * _controller.position.maxScrollExtent,
      );
    });
  }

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
          style: WidgetStyle(padding: widget.padding),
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
  look: NullableEnumArg<StratumScrollbarLook>(
    null,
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

/// The size of each panel of the Figma examples.
const _panelSize = Size(180, 120);

const _mailboxes = [
  SampleText(th: 'กล่องจดหมาย', en: 'Inbox'),
  SampleText(th: 'ติดดาว', en: 'Starred'),
  SampleText(th: 'เลื่อนไว้', en: 'Snoozed'),
  SampleText(th: 'ส่งแล้ว', en: 'Sent'),
  SampleText(th: 'ฉบับร่าง', en: 'Drafts'),
  SampleText(th: 'ตั้งเวลาส่ง', en: 'Scheduled'),
  SampleText(th: 'เก็บถาวร', en: 'Archive'),
  SampleText(th: 'สแปม', en: 'Spam'),
  SampleText(th: 'ถังขยะ', en: 'Trash'),
  SampleText(th: 'อีเมลทั้งหมด', en: 'All mail'),
];

const _codeLines = [
  SampleText(
    th:
        'const total = items.reduce((sum, item) => sum + item.price * '
        'item.qty, 0);',
    en:
        'const total = items.reduce((sum, item) => sum + item.price * '
        'item.qty, 0);',
  ),
  SampleText(
    th:
        r'console.log(`ออเดอร์ ${order.id}: '
        r'${formatCurrency(total, order.currency)}`);',
    en:
        r'console.log(`Order ${order.id}: '
        r'${formatCurrency(total, order.currency)}`);',
  ),
  SampleText(
    th: 'await sendReceipt(order.customer.email, { total, items });',
    en: 'await sendReceipt(order.customer.email, { total, items });',
  ),
];

const _tripTitle = SampleText(th: 'ทริปเชียงใหม่', en: 'Trip to Chiang Mai');
const _tripNotes = [
  SampleText(
    th:
        'จองรถไฟตู้นอนจากกรุงเทพฯ สำหรับวันศุกร์ และขอเตียงล่าง '
        'เตรียมเสื้อกันหนาวบาง ๆ เพราะเช้าบนดอยสุเทพช่วงธันวาคมอากาศเย็น',
    en:
        'Book the night train from Bangkok for Friday and ask for a lower '
        'berth. Pack a light jacket: mornings on Doi Suthep get cold in '
        'December.',
  ),
  SampleText(
    th:
        'วันเสาร์: ถนนคนเดินวันอาทิตย์เปิดสี่โมงเย็น ให้เที่ยววัดในเมืองเก่า'
        'ก่อน และเตรียมเงินสดไว้ซื้อของในตลาด',
    en:
        'Saturday: Sunday Walking Street opens at 4 pm, so visit the old city '
        'temples first and keep cash for the market stalls.',
  ),
  SampleText(
    th: 'วันอาทิตย์: คลาสทำอาหาร 9 โมงเช้า แล้วนั่งรถไฟกลับ 6 โมงเย็น',
    en: 'Sunday: cooking class at 9 am, then the train back at 6 pm.',
  ),
];

const _regionHeader = SampleText(th: 'ภูมิภาค', en: 'Region');
const _totalHeader = SampleText(th: 'รวม', en: 'Total');
const _quarters = ['Q1', 'Q2', 'Q3', 'Q4'];

/// One row of the sales table: a region and its quarters and total.
class _SalesRow {
  const _SalesRow({required this.region, required this.values});

  final SampleText region;
  final List<String> values;
}

const _sales = [
  _SalesRow(
    region: SampleText(th: 'เหนือ', en: 'North'),
    values: ['12,400', '13,150', '14,020', '15,880', '55,450'],
  ),
  _SalesRow(
    region: SampleText(th: 'ใต้', en: 'South'),
    values: ['9,870', '10,240', '11,300', '12,010', '43,420'],
  ),
  _SalesRow(
    region: SampleText(th: 'ตะวันออก', en: 'East'),
    values: ['7,560', '8,130', '8,940', '9,720', '34,350'],
  ),
];

/// One file of the folder listing.
class _SharedFile {
  const _SharedFile({required this.name, required this.size});

  final SampleText name;
  final String size;
}

const _files = [
  _SharedFile(
    name: SampleText(th: 'งบประมาณ.xlsx', en: 'budget.xlsx'),
    size: '48 KB',
  ),
  _SharedFile(
    name: SampleText(th: 'สัญญา.docx', en: 'contract.docx'),
    size: '112 KB',
  ),
  _SharedFile(
    name: SampleText(th: 'ใบแจ้งหนี้-142.pdf', en: 'invoice-142.pdf'),
    size: '86 KB',
  ),
  _SharedFile(
    name: SampleText(th: 'โลโก้.svg', en: 'logo.svg'),
    size: '6 KB',
  ),
  _SharedFile(
    name: SampleText(th: 'บันทึก.docx', en: 'notes.docx'),
    size: '24 KB',
  ),
  _SharedFile(
    name: SampleText(th: 'รูปภาพ.zip', en: 'photos.zip'),
    size: '18 MB',
  ),
  _SharedFile(
    name: SampleText(th: 'รายงาน-q3.pdf', en: 'report-q3.pdf'),
    size: '1.2 MB',
  ),
  _SharedFile(
    name: SampleText(th: 'แผนงาน.pptx', en: 'roadmap.pptx'),
    size: '3.4 MB',
  ),
  _SharedFile(
    name: SampleText(th: 'รูปทีม.jpg', en: 'team-photo.jpg'),
    size: '2.1 MB',
  ),
  _SharedFile(
    name: SampleText(th: 'อ่านก่อน.txt', en: 'readme.txt'),
    size: '2 KB',
  ),
];

/// One line of the build log.
class _LogLine {
  const _LogLine(this.text, {this.isStep = false});

  final SampleText text;

  /// A task step line, drawn in the secondary color.
  final bool isStep;
}

/// The build log, in order.
const _buildLog = [
  _LogLine(
    SampleText(
      th: '> Task :app:compileReleaseKotlin',
      en: '> Task :app:compileReleaseKotlin',
    ),
    isStep: true,
  ),
  _LogLine(
    SampleText(
      th: '> Task :app:assembleRelease',
      en: '> Task :app:assembleRelease',
    ),
    isStep: true,
  ),
  _LogLine(
    SampleText(
      th:
          'BUILD SUCCESSFUL in 1m 42s: 128 actionable tasks: 37 executed, '
          '91 up-to-date',
      en:
          'BUILD SUCCESSFUL in 1m 42s: 128 actionable tasks: 37 executed, '
          '91 up-to-date',
    ),
  ),
  _LogLine(
    SampleText(
      th: r'C:\Users\dev\app\build\outputs\apk\release\app-release.apk',
      en: r'C:\Users\dev\app\build\outputs\apk\release\app-release.apk',
    ),
  ),
];

/// Figma's panel size, its height grown with the text scale so no line of a
/// sideways panel is cut off.
Size _panelSizeOf(BuildContext context) {
  final textScale = MediaQuery.textScalerOf(context).scale(12) / 12;
  return Size(_panelSize.width, _panelSize.height * math.max(1, textScale));
}

/// One Figma panel: [child] filling a bordered box of the panel size, the
/// border over the bar as Figma strokes a frame.
Widget _panel(BuildContext context, Widget child) => DecoratedBox(
  position: DecorationPosition.foreground,
  decoration: BoxDecoration(
    border: Border.all(color: context.theme.color.border.defaults.normal),
  ),
  child: SizedBox.fromSize(size: _panelSizeOf(context), child: child),
);

Widget _mailboxPanel(BuildContext context) => _panel(
  context,
  _BarDemo(
    padding: const EdgeInsetsDirectional.only(top: 4, end: 8, bottom: 4),
    itemCount: _mailboxes.length,
    itemBuilder: (context, index) => ContainerLayout(
      style: const WidgetStyle(
        padding: EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      ),
      child: Text(
        _mailboxes[index].of(context),
        style: StratumTextStyle.body.s12.medium.build(context),
      ),
    ),
  ),
);

/// A panel of code or log lines, which scrolls from the left and reads left to
/// right on a right-to-left page too.
Widget _linesPanel(BuildContext context, Widget child) => _panel(
  context,
  Directionality(textDirection: TextDirection.ltr, child: child),
);

/// A single block of code or log lines that does not wrap, scrolling sideways.
Widget _linesBlock(
  BuildContext context, {
  required EdgeInsets padding,
  required List<Widget> lines,
}) => ColumnLayout(
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: 4,
  style: WidgetStyle(padding: padding),
  children: lines,
);

Widget _codePanel(BuildContext context) => _linesPanel(
  context,
  _BarDemo(
    content: ScrollbarContent.horizontalList,
    itemCount: 1,
    itemBuilder: (context, _) => _linesBlock(
      context,
      padding: const EdgeInsets.all(12),
      lines: [
        for (final line in _codeLines)
          Text(
            line.of(context),
            style: StratumTextStyle.code.s12.build(context),
          ),
      ],
    ),
  ),
);

Widget _notePanel(BuildContext context) => _panel(
  context,
  _BarDemo(
    look: StratumScrollbarLook.macOs,
    initialFraction: 0.4,
    itemCount: 1,
    itemBuilder: (context, _) => ColumnLayout(
      crossAxisAlignment: CrossAxisAlignment.start,
      gap: 6,
      // The end inset adds the 15 px bar to the 12 px padding.
      style: const WidgetStyle(
        padding: EdgeInsetsDirectional.fromSTEB(12, 12, 27, 12),
      ),
      children: [
        Text(
          _tripTitle.of(context),
          style: StratumTextStyle.body.s14.semiBold.build(context),
        ),
        for (final note in _tripNotes)
          Text(
            note.of(context),
            style: StratumTextStyle.table.s12.build(context),
          ),
      ],
    ),
  ),
);

/// One table row: the region, then each value aligned to the end of its
/// column.
TableRow _tableRow(
  BuildContext context, {
  required String region,
  required List<String> values,
  required StratumTextStyle style,
}) {
  Widget cell(String text, TextAlign align) => ContainerLayout(
    style: const WidgetStyle(padding: EdgeInsets.symmetric(vertical: 3)),
    child: Text(text, textAlign: align, style: style.build(context)),
  );
  return TableRow(
    children: [
      cell(region, TextAlign.start),
      for (final value in values) cell(value, TextAlign.end),
    ],
  );
}

/// A column of Figma's [width], wider when a large text needs it.
TableColumnWidth _columnOf(BuildContext context, double width) =>
    MaxColumnWidth(
      FixedColumnWidth(MediaQuery.textScalerOf(context).scale(width)),
      const IntrinsicColumnWidth(),
    );

Widget _tablePanel(BuildContext context) => _panel(
  context,
  _BarDemo(
    look: StratumScrollbarLook.macOs,
    content: ScrollbarContent.horizontalList,
    itemCount: 1,
    itemBuilder: (context, _) => ContainerLayout(
      style: const WidgetStyle(
        padding: EdgeInsets.symmetric(vertical: 6, horizontal: 12),
        alignment: AlignmentDirectional.topStart,
      ),
      child: Table(
        columnWidths: {0: _columnOf(context, 64)},
        defaultColumnWidth: _columnOf(context, 60),
        children: [
          _tableRow(
            context,
            region: _regionHeader.of(context),
            values: [..._quarters, _totalHeader.of(context)],
            style: StratumTextStyle.body.s12.medium.colorSecondary,
          ),
          for (final row in _sales)
            _tableRow(
              context,
              region: row.region.of(context),
              values: row.values,
              style: StratumTextStyle.table.s12,
            ),
        ],
      ),
    ),
  ),
);

Widget _filesPanel(BuildContext context) => _panel(
  context,
  _BarDemo(
    look: StratumScrollbarLook.windows,
    initialFraction: 0.5,
    padding: const EdgeInsetsDirectional.only(top: 4, end: 16, bottom: 4),
    itemCount: _files.length,
    itemBuilder: (context, index) => WrapLayout(
      alignment: WrapAlignment.spaceBetween,
      gap: 8,
      style: const WidgetStyle(
        padding: EdgeInsets.symmetric(vertical: 5, horizontal: 10),
      ),
      children: [
        Text(
          _files[index].name.of(context),
          style: StratumTextStyle.table.s12.build(context),
        ),
        Text(
          _files[index].size,
          style: StratumTextStyle.table.s12.colorSecondary.build(context),
        ),
      ],
    ),
  ),
);

Widget _logPanel(BuildContext context) => _linesPanel(
  context,
  _BarDemo(
    look: StratumScrollbarLook.windows,
    content: ScrollbarContent.horizontalList,
    initialFraction: 0.3,
    itemCount: 1,
    itemBuilder: (context, _) => _linesBlock(
      context,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      lines: [
        for (final line in _buildLog)
          Text(
            line.text.of(context),
            style:
                (line.isStep
                        ? StratumTextStyle.code.s12.colorSecondary
                        : StratumTextStyle.code.s12)
                    .build(context),
          ),
      ],
    ),
  ),
);

/// The Figma examples, in Figma order.
const List<GalleryExample> _figmaExamples = [
  (caption: 'A sidebar list that outgrows its height', build: _mailboxPanel),
  (caption: 'A code block wider than its panel', build: _codePanel),
  (caption: 'A desktop tool that wants the macOS look', build: _notePanel),
  (caption: 'A wide table in a macOS desktop tool', build: _tablePanel),
  (caption: 'A Windows tool that wants arrow buttons', build: _filesPanel),
  (
    caption: 'A build log line wider than its panel on Windows',
    build: _logPanel,
  ),
];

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
  scenarios: [ExampleGalleryScenario(examples: _figmaExamples)],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
