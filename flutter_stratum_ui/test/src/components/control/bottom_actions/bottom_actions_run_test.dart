import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/control/bottom_actions/bottom_actions_run.dart';
import 'package:flutter_test/flutter_test.dart';

const double _innerWidth = 388;
const double _spacing = 16;
const double _runSpacing = 16;
const double _leastWidth = 100;

Future<void> _pump(
  WidgetTester tester, {
  required List<Widget> children,
  required List<bool> fills,
  TextDirection textDirection = TextDirection.ltr,
  double spacing = _spacing,
  double leastWidth = _leastWidth,
  bool stacks = false,
  Key? runKey,
}) => tester.pumpWidget(
  Directionality(
    textDirection: textDirection,
    child: Align(
      alignment: AlignmentDirectional.topStart,
      child: SizedBox(
        width: _innerWidth,
        child: BottomActionsRun(
          key: runKey,
          fills: fills,
          spacing: spacing,
          runSpacing: _runSpacing,
          leastWidth: leastWidth,
          stacks: stacks,
          children: children,
        ),
      ),
    ),
  ),
);

Widget _host(Widget child) => Directionality(
  textDirection: TextDirection.ltr,
  child: Align(
    alignment: AlignmentDirectional.topStart,
    child: SizedBox(
      width: _innerWidth,
      child: Align(
        alignment: AlignmentDirectional.topStart,
        heightFactor: 1,
        child: child,
      ),
    ),
  ),
);

Widget _box(Key key, double width, [double height = 48]) =>
    SizedBox(key: key, width: width, height: height);

Rect _rectOf(WidgetTester tester, Key key) => tester
    .getRect(find.byKey(key))
    .shift(-tester.getTopLeft(find.byType(BottomActionsRun)));

void main() {
  const a = ValueKey('a');
  const b = ValueKey('b');
  const c = ValueKey('c');
  const d = ValueKey('d');

  group('BottomActionsRun', () {
    testWidgets('two fill children split one row in equal parts', (
      tester,
    ) async {
      await _pump(
        tester,
        children: [_box(a, 0), _box(b, 0)],
        fills: [true, true],
      );

      expect(_rectOf(tester, a), const Rect.fromLTWH(0, 0, 186, 48));
      expect(_rectOf(tester, b), const Rect.fromLTWH(202, 0, 186, 48));
    });

    testWidgets('fill children share what a hugging child leaves', (
      tester,
    ) async {
      await _pump(
        tester,
        children: [_box(a, 120), _box(b, 0), _box(c, 0)],
        fills: [false, true, true],
      );

      expect(_rectOf(tester, a).width, 120);
      expect(_rectOf(tester, b), const Rect.fromLTWH(136, 0, 118, 48));
      expect(_rectOf(tester, c), const Rect.fromLTWH(270, 0, 118, 48));
    });

    testWidgets('a hugging child narrower than the least width takes it', (
      tester,
    ) async {
      await _pump(
        tester,
        children: [_box(a, 60), _box(b, 0)],
        fills: [false, true],
      );

      expect(_rectOf(tester, a).width, 100);
      expect(_rectOf(tester, b).width, 388 - 100 - 16);
    });

    testWidgets('one fill child takes the width a hugging child leaves', (
      tester,
    ) async {
      await _pump(
        tester,
        children: [_box(a, 0), _box(b, 120)],
        fills: [true, false],
      );

      expect(_rectOf(tester, a).width, 252);
      expect(_rectOf(tester, b), const Rect.fromLTWH(268, 0, 120, 48));
    });

    testWidgets('children wrap in order and each row shares its own width', (
      tester,
    ) async {
      await _pump(
        tester,
        children: [_box(a, 150), _box(b, 150), _box(c, 150), _box(d, 150)],
        fills: [true, true, true, true],
      );

      expect(_rectOf(tester, a), const Rect.fromLTWH(0, 0, 186, 48));
      expect(_rectOf(tester, b), const Rect.fromLTWH(202, 0, 186, 48));
      expect(_rectOf(tester, c), const Rect.fromLTWH(0, 64, 186, 48));
      expect(_rectOf(tester, d), const Rect.fromLTWH(202, 64, 186, 48));
      expect(tester.getSize(find.byType(BottomActionsRun)).height, 112);
    });

    testWidgets('a wrapped row of hugging children keeps them at the start', (
      tester,
    ) async {
      await _pump(
        tester,
        children: [_box(a, 150), _box(b, 150), _box(c, 120), _box(d, 120)],
        fills: [true, true, false, false],
      );

      expect(_rectOf(tester, c), const Rect.fromLTWH(0, 64, 120, 48));
      expect(_rectOf(tester, d), const Rect.fromLTWH(136, 64, 120, 48));
    });

    testWidgets(
      'a label wider than the row at double text scale wraps without ellipsis',
      (tester) async {
        const label = Key('label');
        await _pump(
          tester,
          children: const [
            Text(
              'Continue with the selected plan and confirm',
              key: label,
              textScaler: TextScaler.linear(2),
            ),
          ],
          fills: [true],
        );

        expect(tester.takeException(), isNull);
        expect(tester.getSize(find.byKey(label)).width, _innerWidth);
        final paragraph = tester.renderObject<RenderParagraph>(
          find.byKey(label),
        );
        final lines = paragraph.getBoxesForSelection(
          TextSelection(
            baseOffset: 0,
            extentOffset: paragraph.text.toPlainText().length,
          ),
        );
        expect(lines.length, greaterThan(1));
      },
    );

    testWidgets('under right-to-left text the first child sits at the right', (
      tester,
    ) async {
      await _pump(
        tester,
        textDirection: TextDirection.rtl,
        children: [_box(a, 0), _box(b, 0)],
        fills: [true, true],
      );

      expect(_rectOf(tester, a), const Rect.fromLTWH(202, 0, 186, 48));
      expect(_rectOf(tester, b), const Rect.fromLTWH(0, 0, 186, 48));
    });

    testWidgets('under right-to-left text a hugging-only row starts at the '
        'right edge', (tester) async {
      await _pump(
        tester,
        textDirection: TextDirection.rtl,
        children: [_box(a, 120), _box(b, 120)],
        fills: [false, false],
      );

      expect(_rectOf(tester, a), const Rect.fromLTWH(268, 0, 120, 48));
      expect(_rectOf(tester, b), const Rect.fromLTWH(132, 0, 120, 48));
    });

    testWidgets('the intrinsic height equals the laid-out height', (
      tester,
    ) async {
      await _pump(
        tester,
        children: [_box(a, 150), _box(b, 150), _box(c, 150, 60)],
        fills: [true, true, true],
      );

      final render = tester.renderObject<RenderBox>(
        find.byType(BottomActionsRun),
      );
      expect(render.size.height, 48 + 16 + 60);
      expect(render.getMinIntrinsicHeight(_innerWidth), render.size.height);
      expect(render.getMaxIntrinsicHeight(_innerWidth), render.size.height);
    });

    testWidgets('changing fills or spacing on rebuild lays out again', (
      tester,
    ) async {
      final children = [_box(a, 0), _box(b, 0)];
      await _pump(tester, children: children, fills: [true, true]);
      expect(_rectOf(tester, b), const Rect.fromLTWH(202, 0, 186, 48));

      await _pump(tester, children: children, fills: [false, false]);
      expect(_rectOf(tester, b), const Rect.fromLTWH(116, 0, 100, 48));

      await _pump(
        tester,
        children: children,
        fills: [false, false],
        spacing: 32,
      );
      expect(_rectOf(tester, b), const Rect.fromLTWH(132, 0, 100, 48));
    });

    testWidgets('a minimum width above the content mirrors inside the '
        'constrained size under right-to-left text', (tester) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.rtl,
          child: Align(
            alignment: Alignment.topLeft,
            child: OverflowBox(
              alignment: Alignment.topLeft,
              minWidth: 500,
              maxWidth: double.infinity,
              child: BottomActionsRun(
                fills: const [false, false],
                spacing: _spacing,
                runSpacing: _runSpacing,
                leastWidth: _leastWidth,
                children: [_box(a, 120), _box(b, 120)],
              ),
            ),
          ),
        ),
      );

      expect(tester.getSize(find.byType(BottomActionsRun)).width, 500);
      expect(_rectOf(tester, a), const Rect.fromLTWH(380, 0, 120, 48));
      expect(_rectOf(tester, b), const Rect.fromLTWH(244, 0, 120, 48));
    });

    testWidgets('the intrinsic widths are the widest child floor and the sum '
        'of the child widths plus gaps', (tester) async {
      await _pump(
        tester,
        children: [_box(a, 40), _box(b, 60)],
        fills: [false, false],
      );
      final render = tester.renderObject<RenderBox>(
        find.byType(BottomActionsRun),
      );
      expect(render.getMinIntrinsicWidth(48), _leastWidth);
      expect(render.getMaxIntrinsicWidth(48), _leastWidth * 2 + _spacing);

      await _pump(
        tester,
        children: [_box(a, 40), _box(b, 150)],
        fills: [false, false],
      );
      final wider = tester.renderObject<RenderBox>(
        find.byType(BottomActionsRun),
      );
      expect(wider.getMinIntrinsicWidth(48), 150);
      expect(wider.getMaxIntrinsicWidth(48), _leastWidth + 150 + _spacing);
    });

    testWidgets('a fill child wider than the equal share keeps its own width', (
      tester,
    ) async {
      await _pump(
        tester,
        children: [_box(a, 250), _box(b, 100)],
        fills: [true, true],
      );

      expect(_rectOf(tester, a), const Rect.fromLTWH(0, 0, 250, 48));
      expect(_rectOf(tester, b), const Rect.fromLTWH(266, 0, 122, 48));
    });

    testWidgets('children of different heights share a center line', (
      tester,
    ) async {
      await _pump(
        tester,
        children: [_box(a, 0, 48), _box(b, 0, 72)],
        fills: [true, true],
      );

      expect(_rectOf(tester, a).top, 12);
      expect(_rectOf(tester, b).top, 0);
      expect(tester.getSize(find.byType(BottomActionsRun)).height, 72);
    });

    testWidgets('pinning one fill child can pin the next in a cascade', (
      tester,
    ) async {
      await _pump(
        tester,
        children: [_box(a, 130), _box(b, 114), _box(c, 100)],
        fills: [true, true, true],
      );

      expect(_rectOf(tester, a), const Rect.fromLTWH(0, 0, 130, 48));
      expect(_rectOf(tester, b), const Rect.fromLTWH(146, 0, 114, 48));
      expect(_rectOf(tester, c), const Rect.fromLTWH(276, 0, 112, 48));
    });

    testWidgets('a pinned fill child leaves the rest to the other fill beside '
        'a hugging child', (tester) async {
      await _pump(
        tester,
        children: [_box(a, 120), _box(b, 130), _box(c, 100)],
        fills: [false, true, true],
      );

      expect(_rectOf(tester, a), const Rect.fromLTWH(0, 0, 120, 48));
      expect(_rectOf(tester, b), const Rect.fromLTWH(136, 0, 130, 48));
      expect(_rectOf(tester, c), const Rect.fromLTWH(282, 0, 106, 48));
    });

    testWidgets('an odd height gap centers on a whole pixel', (tester) async {
      await _pump(
        tester,
        children: [_box(a, 0, 49), _box(b, 0, 72)],
        fills: [true, true],
      );

      expect(_rectOf(tester, a).top, 12);
    });

    testWidgets('under right-to-left text the short child is centered too', (
      tester,
    ) async {
      await _pump(
        tester,
        textDirection: TextDirection.rtl,
        children: [_box(a, 0, 48), _box(b, 0, 72)],
        fills: [true, true],
      );

      expect(_rectOf(tester, a), const Rect.fromLTWH(202, 12, 186, 48));
      expect(_rectOf(tester, b), const Rect.fromLTWH(0, 0, 186, 72));
    });

    testWidgets('a wrapped row centers its short child in its own row', (
      tester,
    ) async {
      await _pump(
        tester,
        children: [
          _box(a, 150, 72),
          _box(b, 150, 72),
          _box(c, 150, 48),
          _box(d, 150, 72),
        ],
        fills: [true, true, true, true],
      );

      expect(_rectOf(tester, a).top, 0);
      expect(_rectOf(tester, c).top, 88 + 12);
      expect(_rectOf(tester, d).top, 88);
    });

    testWidgets('stacking children that do not fit one row lays each at the '
        'full width, one per line, in child order', (tester) async {
      await _pump(
        tester,
        children: [_box(a, 150), _box(b, 150), _box(c, 150, 60)],
        fills: [false, true, true],
        leastWidth: 0,
        stacks: true,
      );

      expect(_rectOf(tester, a), const Rect.fromLTWH(0, 0, 388, 48));
      expect(_rectOf(tester, b), const Rect.fromLTWH(0, 64, 388, 48));
      expect(_rectOf(tester, c), const Rect.fromLTWH(0, 128, 388, 60));
      final render = tester.renderObject<RenderBox>(
        find.byType(BottomActionsRun),
      );
      expect(render.size.height, 188);
      expect(render.getMaxIntrinsicHeight(_innerWidth), render.size.height);
    });

    testWidgets('stacking children whose fill child is wider than the equal '
        'share stacks them though they fit one row', (tester) async {
      await _pump(
        tester,
        children: [_box(a, 300), _box(b, 50)],
        fills: [true, true],
        leastWidth: 0,
        stacks: true,
      );

      expect(_rectOf(tester, a), const Rect.fromLTWH(0, 0, 388, 48));
      expect(_rectOf(tester, b), const Rect.fromLTWH(0, 64, 388, 48));
    });

    testWidgets('stacking children that fit one row keeps them on it', (
      tester,
    ) async {
      await _pump(
        tester,
        children: [_box(a, 120), _box(b, 0)],
        fills: [false, true],
        leastWidth: 0,
        stacks: true,
      );

      expect(_rectOf(tester, a), const Rect.fromLTWH(0, 0, 120, 48));
      expect(_rectOf(tester, b), const Rect.fromLTWH(136, 0, 252, 48));
    });

    testWidgets('lastOnTop puts the last child at the top of a stack, the '
        'stack gap between them', (tester) async {
      await tester.pumpWidget(
        _host(
          BottomActionsRun(
            fills: const [true, true],
            spacing: _spacing,
            runSpacing: _runSpacing,
            stackSpacing: 4,
            leastWidth: 0,
            stacks: true,
            lastOnTop: true,
            children: [_box(a, 300), _box(b, 50)],
          ),
        ),
      );

      expect(_rectOf(tester, b), const Rect.fromLTWH(0, 0, 388, 48));
      expect(_rectOf(tester, a), const Rect.fromLTWH(0, 52, 388, 48));
    });

    testWidgets('the widest intrinsic width of equal parts keeps them on one '
        'row', (tester) async {
      await tester.pumpWidget(
        _host(
          IntrinsicWidth(
            child: BottomActionsRun(
              fills: const [false, true, true],
              spacing: _spacing,
              runSpacing: _runSpacing,
              leastWidth: 0,
              stacks: true,
              children: [_box(a, 40), _box(b, 50), _box(c, 120)],
            ),
          ),
        ),
      );

      expect(tester.getSize(find.byType(BottomActionsRun)).width, 312);
      expect(_rectOf(tester, c), const Rect.fromLTWH(192, 0, 120, 48));
    });

    testWidgets('a column is at most its width, centred, and answers that as '
        'its intrinsic width', (tester) async {
      await tester.pumpWidget(
        _host(
          BottomActionsRun(
            fills: const [false, false],
            spacing: _spacing,
            runSpacing: _runSpacing,
            stackSpacing: 4,
            leastWidth: 0,
            columnWidth: 200,
            children: [_box(a, 40), _box(b, 300)],
          ),
        ),
      );

      expect(_rectOf(tester, a), const Rect.fromLTWH(94, 0, 200, 48));
      expect(_rectOf(tester, b), const Rect.fromLTWH(94, 52, 200, 48));
      final render = tester.renderObject<RenderBox>(
        find.byType(BottomActionsRun),
      );
      expect(render.getMaxIntrinsicWidth(double.infinity), 200);
      expect(render.getMinIntrinsicWidth(double.infinity), 200);
    });

    testWidgets('the baseline, dry and laid out, is the first line one', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          Baseline(
            baseline: 100,
            baselineType: TextBaseline.alphabetic,
            child: BottomActionsRun(
              fills: const [false, false],
              spacing: _spacing,
              runSpacing: _runSpacing,
              leastWidth: 0,
              columnWidth: 200,
              children: const [Text('one'), Text('two')],
            ),
          ),
        ),
      );

      final run = find.byType(BottomActionsRun);
      final render = tester.renderObject<RenderBox>(run);
      final first = tester.renderObject<RenderBox>(find.text('one'));
      final expected = first.getDryBaseline(
        first.constraints,
        TextBaseline.alphabetic,
      )!;
      expect(
        render.getDryBaseline(render.constraints, TextBaseline.alphabetic),
        expected,
      );
      final host = tester.getTopLeft(find.byType(Baseline));
      expect(tester.getTopLeft(run).dy - host.dy, 100 - expected);
    });
  });
}
