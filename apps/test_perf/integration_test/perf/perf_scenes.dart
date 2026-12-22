// ignore_for_file: implementation_imports
import 'package:flutter_stratum_ui/src/src.dart';
import 'package:flutter_test/flutter_test.dart';

import '../widgets/animating_boxes.dart';
import '../widgets/glass_cards.dart';
import '../widgets/loading_indicators.dart';
import 'budget_scenes.dart';
import 'perf_host.dart';
import 'perf_kit.dart';
import 'perf_scene.dart';

const _rowCount = 1000;

/// S1-fast's scroll distance per traced second half: more than one new
/// row per frame at 144 Hz (111 px per frame).
const _fastDistance = 16000.0;

const _cardStyle = WidgetStyle(
  padding: EdgeInsets.all(12),
  margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
  backgroundColor: Color(0xFFFFFFFF),
  borderRadius: BorderRadius.all(Radius.circular(12)),
  dropShadow: [
    BoxShadow(color: Color(0x22000000), blurRadius: 8, offset: Offset(0, 2)),
  ],
  innerShadow: [BoxShadow(color: Color(0x11000000), blurRadius: 4)],
);

List<Widget> _rowChildren(PerfKit kit, int index) {
  return [
    kit.column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [Text('Item $index'), const Text('Subtitle')],
    ),
    kit.column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [Text('${index * 3}'), const Text('units')],
    ),
  ];
}

/// S1's two columns as plain Flutter [Column]s, so a row's box is the only
/// layout box in S2-box and S2-plain.
List<Widget> _plainChildren(int index) {
  return [
    Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [Text('Item $index'), const Text('Subtitle')],
    ),
    Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [Text('${index * 3}'), const Text('units')],
    ),
  ];
}

/// S1: a row of two columns with text, no style.
Widget _row(PerfKit kit, int index) {
  return kit.row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: _rowChildren(kit, index),
  );
}

/// S2: S1 with fill, radius, drop shadow, and inner shadow.
Widget _styledRow(PerfKit kit, int index) {
  return kit.row(
    style: _cardStyle,
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: _rowChildren(kit, index),
  );
}

/// S2-box: S2's styled row around plain columns.
Widget _boxRow(PerfKit kit, int index) {
  return kit.row(
    style: _cardStyle,
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: _plainChildren(index),
  );
}

/// S3: S2 with a tap callback and the theme's `fast` level style
/// animation.
Widget _tappableRow(PerfKit kit, int index) {
  return kit.row(
    style: _cardStyle,
    onTap: () {},
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: _rowChildren(kit, index),
  );
}

/// S2-plain: the S2-box row drawn without [AnimatedStyledBox] and without
/// a kit, so both sides run the same code (the null control).
///
/// The same margin, decoration, padding, and children as S2-box.
/// `_cardStyle` sets no size and no `clipBehavior`, so S2-box builds no
/// `RenderConstrainedBox` and no `RenderClipRRect`; S2-plain builds both as
/// pass-through render objects.
Widget _plainRow(int index) {
  return Padding(
    padding: _cardStyle.margin!,
    child: ConstrainedBox(
      constraints: const BoxConstraints(),
      child: DecoratedBox(
        decoration: StyleDecoration(
          color: _cardStyle.backgroundColor,
          borderRadius: _cardStyle.borderRadius,
          dropShadow: _cardStyle.dropShadow,
          innerShadow: _cardStyle.innerShadow,
        ),
        child: ClipRRect(
          borderRadius: _cardStyle.borderRadius!,
          clipBehavior: Clip.none,
          child: Padding(
            padding: _cardStyle.padding!,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: _plainChildren(index),
            ),
          ),
        ),
      ),
    ),
  );
}

/// A button-like box styled around [label], with no cross size of its own.
Widget _button(PerfKit kit, String label) {
  return kit.container(
    style: const WidgetStyle(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      backgroundColor: Color(0xFFEFEFEF),
      borderRadius: BorderRadius.all(Radius.circular(6)),
    ),
    child: Text(label),
  );
}

/// S6-intrinsic: a product card whose "Buy" and "Add to cart" buttons sit
/// in a `crossAxisIntrinsic` column, stretched to the widest button, with
/// no style cross size, so the intrinsic wrapper runs on every row.
Widget _intrinsicRow(PerfKit kit, int index) {
  return kit.row(
    style: _cardStyle,
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      kit.column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [Text('Item $index'), const Text('Subtitle')],
      ),
      kit.column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        crossAxisIntrinsic: true,
        children: [_button(kit, 'Buy'), _button(kit, 'Add to cart')],
      ),
    ],
  );
}

/// How many tags each S9-wrap row holds, more than its limits show.
const _tagCount = 14;

/// The most tags an S9-wrap row shows.
const _tagLimit = 9;

/// An S9-wrap cut row: tags in a wrap cut to two runs and nine tags, with
/// a "+N" child, so the row runs the cut and builds the overflow child.
Widget _wrapRow(PerfKit kit, int index) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    child: kit.wrap(
      gap: 8,
      maxRuns: 2,
      maxChildren: _tagLimit,
      overflowBuilder: (context, hiddenCount) => Text('+$hiddenCount'),
      children: [for (var i = 0; i < _tagCount; i++) Text('Tag $index.$i')],
    ),
  );
}

/// How many tags an S9-wrap extra-count row holds, all fitting one run.
const _extraTagCount = 5;

/// The items an S9-wrap extra-count row counts but was not given.
const _extraHidden = 3;

/// An S9-wrap extra-count row's width: its five 40 px tags with 8 px gaps
/// take 232 px.
const _extraRowWidth = 300.0;

/// An S9-wrap extra-count row: one run of tags that all fit, with an extra
/// hidden count of 3. A [wide] "+N" child (80 px) misses the run cap and
/// hides one more tag, so the row runs the trial loop; a narrow one (40 px)
/// fits beside the tags.
Widget _extraWrapRow(PerfKit kit, int index, {required bool wide}) {
  final moreWidth = wide ? 80.0 : 40.0;
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: SizedBox(
        width: _extraRowWidth,
        child: kit.extraCountWrap(
          gap: 8,
          maxRuns: 1,
          extraHiddenCount: _extraHidden,
          overflowBuilder: (context, hiddenCount) =>
              SizedBox(width: moreWidth, child: Text('+$hiddenCount')),
          children: [
            for (var i = 0; i < _extraTagCount; i++)
              SizedBox(width: 40, child: Text('$index.$i')),
          ],
        ),
      ),
    ),
  );
}

/// S9-wrap's row [index]: even rows cut their own tags with no extra count;
/// odd rows alternate a narrow and a wide "+N" over an extra count.
Widget _s9Row(PerfKit kit, int index) {
  if (index.isEven) return _wrapRow(kit, index);
  return _extraWrapRow(kit, index, wide: index % 4 == 3);
}

Widget _list(Widget Function(int index) row) {
  return ListView.builder(
    itemCount: _rowCount,
    itemBuilder: (context, index) => row(index),
  );
}

/// The position of the first [Scrollable].
ScrollPosition _position(WidgetTester tester) {
  return tester.state<ScrollableState>(find.byType(Scrollable).first).position;
}

/// Scrolls one traced window down [distance] and back.
Future<void> Function(WidgetTester tester) _scroll({double distance = 4000}) {
  return (tester) => scrollFor(tester, traceWindow, distance: distance);
}

/// The scenes in run order, plus `S6-intrinsic` for the crossAxisIntrinsic ABBA
/// follow-up, `S7`, a reorder list at rest, for the identity sliver's ABBA, and
/// `S8-loading`, the running Loading indicators, which ignores the kit: both
/// sides draw the same widgets, so the scene reads frame cost, not a change.
/// `S9-wrap` scrolls wraps in overflow mode for the wrap limit's ABBA,
/// with and without items the "+N" counts but the wrap was not given.
/// The S2-plain null control runs first, so each run measures its own noise before
/// the scenes it judges.
/// `tools/perf_abba.dart` lists the same keys in its `catalog`.
final perfScenes = <PerfScene>[
  PerfScene(
    'S2-plain',
    build: (_) => _list(_plainRow),
    drive: _scroll(),
    check: (tester, _) async {
      // Equal row heights give equal list extents, so S2-plain scrolls the
      // same rows as S2-box. The current kit draws S2-box on both sides, so
      // the null control's two sides do identical work before every trace.
      final plainExtent = _position(tester).maxScrollExtent;
      await tester.pumpWidget(
        perfHost(_list((index) => _boxRow(const CurrentKit(), index))),
      );
      final boxExtent = _position(tester).maxScrollExtent;
      await tester.pumpWidget(perfHost(_list(_plainRow)));
      expect(plainExtent, closeTo(boxExtent, 0.5));
    },
  ),
  PerfScene(
    'S1',
    build: (kit) => _list((index) => _row(kit, index)),
    drive: _scroll(),
  ),
  PerfScene(
    'S1-fast',
    build: (kit) => _list((index) => _row(kit, index)),
    drive: _scroll(distance: _fastDistance),
    check: (tester, kit) async {
      // The list holds rows only, so its extent divided by the row count
      // is the row height.
      final position = _position(tester);
      final rowHeight =
          (position.maxScrollExtent + position.viewportDimension) / _rowCount;
      expect(rowHeight, lessThan(_fastDistance / 144));
    },
  ),
  PerfScene(
    'S2',
    build: (kit) => _list((index) => _styledRow(kit, index)),
    drive: _scroll(),
  ),
  PerfScene(
    'S2-box',
    build: (kit) => _list((index) => _boxRow(kit, index)),
    drive: _scroll(),
  ),
  PerfScene(
    'S3',
    build: (kit) => _list((index) => _tappableRow(kit, index)),
    drive: _scroll(),
  ),
  PerfScene(
    'S4',
    build: (kit) => AnimatingBoxes(kit: kit),
    drive: (tester) => tester.pump(traceWindow),
  ),
  PerfScene(
    'S5',
    build: (kit) => GlassCards(kit: kit),
    drive: _scroll(distance: 2000),
  ),
  PerfScene(
    'S6-intrinsic',
    build: (kit) => _list((index) => _intrinsicRow(kit, index)),
    drive: _scroll(),
  ),
  PerfScene(
    'S7',
    build: (kit) => kit.reorderList(
      itemCount: _rowCount,
      itemBuilder: (context, index) =>
          KeyedSubtree(key: ValueKey(index), child: _row(kit, index)),
    ),
    drive: _scroll(),
  ),
  PerfScene(
    'S8-loading',
    build: (_) => const LoadingIndicators(),
    drive: (tester) => tester.pump(traceWindow),
  ),
  PerfScene(
    'S9-wrap',
    build: (kit) => _list((index) => _s9Row(kit, index)),
    drive: _scroll(),
    check: (tester, kit) async {
      // Every row shows a "+N": cut tags, extra items that fit, and extra
      // items that hide one more tag.
      expect(find.text('+${_tagCount - _tagLimit}'), findsWidgets);
      expect(find.text('+$_extraHidden'), findsWidgets);
      expect(find.text('+${_extraHidden + 1}'), findsWidgets);
    },
  ),
];

/// The scene named [key].
PerfScene perfScene(String key) {
  return perfScenes.singleWhere((scene) => scene.key == key);
}

/// The scenes named in [names], a comma-separated list such as
/// `PERF_SCENES` holds, in catalog order and then budget order; the catalog
/// alone when [names] is empty.
/// Throws an [ArgumentError] for a name that is in neither list.
List<PerfScene> perfScenesNamed(String names) {
  if (names.isEmpty) return perfScenes;
  final keys = names.split(',');
  final all = [...perfScenes, ...budgetScenes];
  for (final key in keys) {
    if (!all.any((scene) => scene.key == key)) {
      throw ArgumentError.value(key, 'names', 'no such scene');
    }
  }
  return [
    for (final scene in all)
      if (keys.contains(scene.key)) scene,
  ];
}
