import 'dart:math' as math;

import 'package:animations/animations.dart' show SharedAxisTransition;
import 'package:flutter/rendering.dart' show ClipRectLayer, RenderProxyBox;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/list_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/window_size_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/swap.dart';
import 'package:flutter_stratum_ui/src/themes/content_transitions.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../fakes/fake_stratum_theme.dart';

const ValueKey<String> _a = ValueKey('a');
const ValueKey<String> _b = ValueKey('b');
const ValueKey<String> _c = ValueKey('c');

/// Half of the 100 ms default swap, where the default curve reads 0.5.
const _half = Duration(microseconds: 50000);

/// A box of [width] by [height] that paints nothing.
Widget _box(Key key, {double width = 100, double height = 40}) =>
    SizedBox(key: key, width: width, height: height);

/// [swap] centered in a themed host; [reduced] asks for reduced motion and
/// [scaler] sets the text scale.
Widget _host(
  Widget swap, {
  StratumThemeData? theme,
  TextDirection direction = TextDirection.ltr,
  bool reduced = false,
  TextScaler scaler = TextScaler.noScaling,
  bool platformReduced = false,
}) => MediaQuery(
  data: MediaQueryData(
    disableAnimations: reduced,
    reduceMotion: platformReduced,
    textScaler: scaler,
  ),
  child: themedHost(swap, theme: theme, textDirection: direction),
);

/// Pumps [from], settles it, then pumps [to] with no further pump, so a
/// caller's own pumps read the motion from its first frame.
Future<void> _swap(WidgetTester tester, Widget from, Widget to) async {
  await tester.pumpWidget(from);
  await tester.pumpAndSettle();
  await tester.pumpWidget(to);
}

/// The opacity the fades above the child with [key] give it together.
double _opacity(WidgetTester tester, Key key) {
  final fades = find.ancestor(
    of: find.byKey(key),
    matching: find.byType(FadeTransition),
  );
  return tester
      .widgetList<FadeTransition>(fades)
      .fold(1.0, (value, fade) => value * fade.opacity.value);
}

/// Where the child with [key] paints its top left corner.
Offset _at(WidgetTester tester, Key key) => tester.getTopLeft(find.byKey(key));

/// The width the child with [key] paints, under any scale above it.
double _paintedWidth(WidgetTester tester, Key key) =>
    (tester.getBottomRight(find.byKey(key)) - _at(tester, key)).dx.abs();

Size _size(WidgetTester tester) => tester.getSize(find.byType(Swap));

/// What the outgoing child `_a` and the incoming child `_b` show now.
List<double> _frame(WidgetTester tester) => [
  _opacity(tester, _a),
  _opacity(tester, _b),
  _at(tester, _a).dx,
  _at(tester, _a).dy,
  _at(tester, _b).dx,
  _at(tester, _b).dy,
  _paintedWidth(tester, _a),
  _paintedWidth(tester, _b),
];

/// The frames at three points of a swap from `_a` to `_b`.
Future<List<List<double>>> _frames(
  WidgetTester tester, {
  required SwapTransition transition,
  required bool reverse,
}) async {
  await _swap(
    tester,
    _host(Swap(transition: transition, reverse: reverse, child: _box(_a))),
    _host(Swap(transition: transition, reverse: reverse, child: _box(_b))),
  );
  final frames = <List<double>>[];
  for (final step in const [
    Duration(milliseconds: 20),
    Duration(milliseconds: 30),
    Duration(milliseconds: 40),
  ]) {
    await tester.pump(step);
    frames.add(_frame(tester));
  }
  return frames;
}

/// Expects each value of [actual] to lie within 0.5 of [expected]'s.
void _expectClose(
  List<double> actual,
  List<double> expected, {
  String? reason,
}) {
  expect(actual, hasLength(expected.length), reason: reason);
  for (var i = 0; i < actual.length; i++) {
    expect(actual[i], closeTo(expected[i], 0.5), reason: '$reason value $i');
  }
}

/// The default theme with its swap transition set to [swap].
StratumThemeData _themeWith(SwapTransition swap) =>
    fakeTheme.copyWith(animation: fakeTheme.animation.copyWith(swap: swap));

/// A stateful child, to see whether a rebuild keeps its State.
class _Probe extends StatefulWidget {
  const new();

  @override
  State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends State<_Probe> {
  @override
  Widget build(BuildContext context) => const SizedBox(width: 100, height: 40);
}

/// The label and value of every node in the live semantics tree, in order.
List<String> _semanticsNodes(WidgetTester tester) {
  final nodes = <String>[];
  void visit(SemanticsNode node) {
    nodes.add('${node.label}|${node.value}');
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  final root =
      tester.binding.renderViews.first.owner?.semanticsOwner?.rootSemanticsNode;
  expect(root, isNotNull, reason: 'semantics are on and a frame has run');
  visit(root!);
  return nodes;
}

/// The focus nodes of the swap's entries, oldest first.
List<FocusNode> _entryNodes(WidgetTester tester) => [
  for (final focus in tester.widgetList<Focus>(find.byType(Focus)))
    if (focus.focusNode?.debugLabel == 'Swap entry') focus.focusNode!,
];

/// Whether [node] is disposed, which a listener on it reveals.
bool _isDisposed(FocusNode node) {
  void listener() {}
  final disposed = throwsFlutterError.matches(
    () => node.addListener(listener),
    {},
  );
  if (!disposed) node.removeListener(listener);
  return disposed;
}

/// Counts its own layouts in `layouts[0]`, to see what a child's relayout
/// reaches.
class _CountLayouts extends SingleChildRenderObjectWidget {
  const new({required this.layouts, super.child});

  final List<int> layouts;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderCountLayouts(layouts);
}

class _RenderCountLayouts extends RenderProxyBox {
  new(this.layouts);

  final List<int> layouts;

  @override
  void performLayout() {
    layouts[0]++;
    super.performLayout();
  }
}

/// A focus node that the test disposes.
FocusNode _node(String label) {
  final node = FocusNode(debugLabel: label);
  addTearDown(node.dispose);
  return node;
}

/// A 100 by 40 child keyed [key] that reads as the semantics label of its
/// key's name, adds that name to [taps] when tapped, and takes focus on
/// [node].
Widget _pane(Key key, FocusNode node, List<String> taps, {double width = 100}) {
  final name = (key as ValueKey<String>).value;
  return Semantics(
    key: key,
    label: name,
    container: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => taps.add(name),
      child: Focus(
        focusNode: node,
        child: SizedBox(width: width, height: 40),
      ),
    ),
  );
}

/// A focusable 100 by 40 box on [node], to put in a column.
Widget _stop(FocusNode node) =>
    Focus(focusNode: node, child: const SizedBox(width: 100, height: 40));

/// [swap] between a focusable box on [before] and, when given, one on
/// [after], under the app's default Tab keys.
Widget _keyboardHost(
  Widget swap, {
  required FocusNode before,
  FocusNode? after,
}) => _host(
  Shortcuts(
    shortcuts: WidgetsApp.defaultShortcuts,
    child: Actions(
      actions: WidgetsApp.defaultActions,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Focus(
            focusNode: before,
            child: const SizedBox(width: 10, height: 10),
          ),
          swap,
          if (after != null)
            Focus(
              focusNode: after,
              child: const SizedBox(width: 10, height: 10),
            ),
        ],
      ),
    ),
  ),
);

/// The label of the node that holds primary focus.
String? _focused() => FocusManager.instance.primaryFocus?.debugLabel;

/// Taps the swap [dx] from its left edge, in the middle of its height.
Future<void> _tapSwap(WidgetTester tester, double dx) =>
    tester.tapAt(tester.getTopLeft(find.byType(Swap)) + Offset(dx, 20));

void main() {
  group('Swap when nothing swaps', () {
    testWidgets('the first build and a rebuild with an equal key and type '
        'start no ticker', (tester) async {
      await tester.pumpWidget(_host(Swap(child: _box(_a))));
      expect(tester.binding.transientCallbackCount, 0);

      await tester.pumpWidget(_host(Swap(child: _box(_a))));
      expect(tester.binding.transientCallbackCount, 0);
    });

    testWidgets('a child that keeps its key and type and grows sets the box '
        'to its new size in the next frame, with no ticker', (tester) async {
      await tester.pumpWidget(_host(Swap(child: _box(_a))));
      await tester.pumpWidget(_host(Swap(child: _box(_a, width: 160))));
      await tester.pump();

      expect(_size(tester), const Size(160, 40));
      expect(tester.binding.transientCallbackCount, 0);
    });

    testWidgets('a count keyed by its value, set back to the value it shows, '
        'starts no motion', (tester) async {
      Widget count(int value) =>
          Swap(child: Text('$value', key: ValueKey(value)));
      await tester.pumpWidget(_host(count(1)));
      await tester.pumpWidget(_host(count(1)));
      expect(tester.binding.transientCallbackCount, 0);

      await tester.pumpWidget(_host(count(2)));
      await tester.pump(_half);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
    });
  });

  group('Swap by transition', () {
    for (final transition in SwapTransition.values) {
      testWidgets('${transition.name} moves both children and paints nothing '
          'behind them mid-swap', (tester) async {
        await tester.pumpWidget(
          _host(Swap(transition: transition, child: _box(_a))),
        );
        final rest = _at(tester, _a);
        await _swap(
          tester,
          _host(Swap(transition: transition, child: _box(_a))),
          _host(Swap(transition: transition, child: _box(_b))),
        );
        await tester.pump(_half);

        expect(find.byKey(_a), findsOneWidget);
        expect(find.byKey(_b), findsOneWidget);
        final out = _at(tester, _a) - rest;
        final into = _at(tester, _b) - rest;
        switch (transition) {
          case SwapTransition.crossFade:
            expect(_opacity(tester, _a), closeTo(0.5, 0.02));
            expect(_opacity(tester, _b), closeTo(0.5, 0.02));
            expect([out, into], everyElement(Offset.zero));
          case SwapTransition.fadeThrough:
            expect(_opacity(tester, _a), 0);
            expect(_opacity(tester, _b), inExclusiveRange(0, 1));
            expect(_paintedWidth(tester, _b), inExclusiveRange(90, 100));
          case SwapTransition.sharedAxisHorizontal:
            expect(into.dx, greaterThan(0));
            expect(out.dx, lessThan(0));
            expect([out.dy, into.dy], everyElement(0));
            expect(_opacity(tester, _b), inExclusiveRange(0, 1));
          case SwapTransition.sharedAxisVertical:
            expect(into.dy, greaterThan(0));
            expect(out.dy, lessThan(0));
            expect([out.dx, into.dx], everyElement(0));
          case SwapTransition.sharedAxisScaled:
            expect(_paintedWidth(tester, _b), lessThan(100));
            expect(_paintedWidth(tester, _a), greaterThan(100));
          case SwapTransition.scale:
            expect(_opacity(tester, _a), closeTo(0.5, 0.02));
            expect(_opacity(tester, _b), closeTo(0.5, 0.02));
            expect(_paintedWidth(tester, _a), closeTo(90, 0.5));
            expect(_paintedWidth(tester, _b), closeTo(90, 0.5));
        }
        final painted = find.descendant(
          of: find.byType(Swap),
          matching: find.byWidgetPredicate(
            (widget) =>
                (widget is ColoredBox && widget.color.a > 0) ||
                (widget is Material && (widget.color?.a ?? 0) > 0),
          ),
        );
        expect(painted, findsNothing);

        await tester.pumpAndSettle();
        expect(find.byKey(_a), findsNothing);
        expect(_at(tester, _b), rest);
      });
    }

    testWidgets("theme look: no transition takes the theme's pick, and a named "
        'transition replaces it', (tester) async {
      final theme = _themeWith(SwapTransition.sharedAxisVertical);
      await tester.pumpWidget(_host(Swap(child: _box(_a)), theme: theme));
      final rest = _at(tester, _a);
      await _swap(
        tester,
        _host(Swap(child: _box(_a)), theme: theme),
        _host(Swap(child: _box(_b)), theme: theme),
      );
      await tester.pump(_half);
      expect(_at(tester, _a).dy, isNot(rest.dy));
      expect(_at(tester, _b).dy, isNot(rest.dy));
      expect(_at(tester, _a).dx, rest.dx);
      expect(_at(tester, _b).dx, rest.dx);
      await tester.pumpAndSettle();

      await tester.pumpWidget(
        _host(
          Swap(transition: SwapTransition.crossFade, child: _box(_c)),
          theme: theme,
        ),
      );
      await tester.pump(_half);
      expect(_at(tester, _b), rest);
      expect(_at(tester, _c), rest);
      expect(_opacity(tester, _c), closeTo(0.5, 0.02));
    });
  });

  group('Swap shared axis under text direction and reverse', () {
    for (final direction in TextDirection.values) {
      for (final reverse in [false, true]) {
        testWidgets('horizontal, $direction, reverse $reverse: the incoming '
            'child comes from the mirrored edge with its text unmirrored', (
          tester,
        ) async {
          Widget swap(Key key) => _host(
            Swap(
              transition: SwapTransition.sharedAxisHorizontal,
              reverse: reverse,
              child: Text('in', key: key),
            ),
            direction: direction,
          );
          await tester.pumpWidget(swap(_a));
          final rest = _at(tester, _a);
          await _swap(tester, swap(_a), swap(_b));

          final rtl = direction == TextDirection.rtl;
          // Forward the incoming child comes from the end edge, backward
          // from the start edge; right-to-left text mirrors both.
          final fromRight = reverse == rtl;
          var moved = false;
          for (var i = 0; i < 4; i++) {
            await tester.pump(const Duration(milliseconds: 30));
            final incoming = tester.renderObject(find.byKey(_b));
            expect(incoming.getTransformTo(null).storage[0], greaterThan(0));
            final dx = _at(tester, _b).dx - rest.dx;
            if (dx != 0) expect(dx > 0, fromRight);
            moved = moved || dx != 0;
          }
          expect(moved, isTrue);
          await tester.pumpAndSettle();
        });
      }
    }
  });

  group('Swap run backward', () {
    testWidgets('vertical and scaled shared axes come from the top and from '
        'a larger scale', (tester) async {
      Widget swap(Key key, SwapTransition transition) =>
          _host(Swap(transition: transition, reverse: true, child: _box(key)));
      await tester.pumpWidget(swap(_a, SwapTransition.sharedAxisVertical));
      final rest = _at(tester, _a);
      await _swap(
        tester,
        swap(_a, SwapTransition.sharedAxisVertical),
        swap(_b, SwapTransition.sharedAxisVertical),
      );
      await tester.pump(_half);
      expect(_at(tester, _b).dy, lessThan(rest.dy));
      await tester.pumpAndSettle();

      await _swap(
        tester,
        swap(_a, SwapTransition.sharedAxisScaled),
        swap(_b, SwapTransition.sharedAxisScaled),
      );
      await tester.pump(_half);
      expect(_paintedWidth(tester, _b), greaterThan(100));
      await tester.pumpAndSettle();
    });

    for (final transition in [
      SwapTransition.crossFade,
      SwapTransition.fadeThrough,
      SwapTransition.scale,
    ]) {
      testWidgets('${transition.name} ignores the flag', (tester) async {
        final forward = await _frames(
          tester,
          transition: transition,
          reverse: false,
        );
        await tester.pumpAndSettle();
        final backward = await _frames(
          tester,
          transition: transition,
          reverse: true,
        );
        for (var i = 0; i < forward.length; i++) {
          _expectClose(backward[i], forward[i], reason: 'frame $i');
        }
      });
    }
  });

  group('Swap with a new child mid-swap', () {
    testWidgets('under right-to-left text running backward, no child jumps '
        'when the third arrives or after', (tester) async {
      Widget swap(Key key) => _host(
        Swap(
          transition: SwapTransition.sharedAxisHorizontal,
          reverse: true,
          child: _box(key),
        ),
        direction: TextDirection.rtl,
      );
      await _swap(tester, swap(_a), swap(_b));
      var steepest = 0.0;
      var lastEntry = _opacity(tester, _b);
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        final now = _opacity(tester, _b);
        steepest = math.max(steepest, (now - lastEntry).abs());
        lastEntry = now;
      }
      await tester.pumpAndSettle();
      await _swap(tester, swap(_a), swap(_b));
      await tester.pump(const Duration(milliseconds: 50));
      final before = [
        _opacity(tester, _a),
        _opacity(tester, _b),
        _at(tester, _a).dx,
        _at(tester, _b).dx,
      ];

      await tester.pumpWidget(swap(_c));
      final after = [
        _opacity(tester, _a),
        _opacity(tester, _b),
        _at(tester, _a).dx,
        _at(tester, _b).dx,
      ];
      _expectClose(after, before);

      var lastB = _at(tester, _b).dx;
      var lastC = _at(tester, _c).dx;
      var lastOpacityB = _opacity(tester, _b);
      var lastOpacityC = _opacity(tester, _c);
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        final nowB = _at(tester, _b).dx;
        final nowC = _at(tester, _c).dx;
        // The slide is 30 px over 100 ms, so a frame of 16 ms moves it
        // under 18 px.
        expect((nowB - lastB).abs(), lessThan(18));
        expect((nowC - lastC).abs(), lessThan(18));
        // The fade-in of the package eases steeply; no frame may jump
        // further than the undisturbed entry's own steepest frame.
        final nowOpacityB = _opacity(tester, _b);
        final nowOpacityC = _opacity(tester, _c);
        expect((nowOpacityB - lastOpacityB).abs(), lessThan(steepest + 0.1));
        expect((nowOpacityC - lastOpacityC).abs(), lessThan(steepest + 0.1));
        lastB = nowB;
        lastC = nowC;
        lastOpacityB = nowOpacityB;
        lastOpacityC = nowOpacityC;
      }
      await tester.pumpAndSettle();
      expect(find.byKey(_a), findsNothing);
      expect(find.byKey(_b), findsNothing);
      expect(find.byKey(_c), findsOneWidget);
    });

    testWidgets('a cross-fade hands a half-entered child over at its '
        'opacity', (tester) async {
      Widget swap(Key key) => _host(Swap(child: _box(key)));
      await _swap(tester, swap(_a), swap(_b));
      await tester.pump(const Duration(milliseconds: 50));
      final entering = _opacity(tester, _b);

      await tester.pumpWidget(swap(_c));
      expect(_opacity(tester, _b), closeTo(entering, 0.02));
      expect(_opacity(tester, _c), 0);
      await tester.pumpAndSettle();
    });

    for (final transition in [SwapTransition.crossFade, SwapTransition.scale]) {
      for (final reverse in [false, true]) {
        testWidgets('${transition.name}, reverse $reverse: a child that was '
            'entering only leaves, from where it is, once a newer child '
            'arrives', (tester) async {
          Widget swap(Key key) => _host(
            Swap(transition: transition, reverse: reverse, child: _box(key)),
          );
          await _swap(tester, swap(_a), swap(_b));
          await tester.pump(const Duration(milliseconds: 50));
          var opacity = _opacity(tester, _b);
          var width = _paintedWidth(tester, _b);

          await tester.pumpWidget(swap(_c));
          expect(_opacity(tester, _b), closeTo(opacity, 0.02));
          for (var i = 0; i < 13; i++) {
            await tester.pump(const Duration(milliseconds: 10));
            if (find.byKey(_b).evaluate().isEmpty) break;
            final nowOpacity = _opacity(tester, _b);
            final nowWidth = _paintedWidth(tester, _b);
            expect(nowOpacity, lessThanOrEqualTo(opacity), reason: 'frame $i');
            expect(nowWidth, lessThanOrEqualTo(width + 1e-6));
            opacity = nowOpacity;
            width = nowWidth;
          }
          await tester.pumpAndSettle();
          expect(find.byKey(_b), findsNothing);
        });
      }
    }
  });

  group('Swap duration and curve', () {
    testWidgets('a caller duration replaces only the duration', (tester) async {
      await _swap(
        tester,
        _host(Swap(child: _box(_a))),
        _host(
          Swap(duration: const Duration(milliseconds: 500), child: _box(_b)),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byKey(_a), findsOneWidget);
      // The theme's sine curve at a quarter of the swap.
      await tester.pumpAndSettle();
      await tester.pumpWidget(
        _host(
          Swap(duration: const Duration(milliseconds: 500), child: _box(_c)),
        ),
      );
      await tester.pump(const Duration(milliseconds: 125));
      expect(_opacity(tester, _c), closeTo(0.1464, 0.02));
      await tester.pumpAndSettle();
      expect(find.byKey(_b), findsNothing);
    });

    testWidgets('a caller curve replaces only the curve', (tester) async {
      await _swap(
        tester,
        _host(Swap(child: _box(_a))),
        _host(Swap(curve: Curves.linear, child: _box(_b))),
      );
      await tester.pump(const Duration(microseconds: 25000));
      expect(_opacity(tester, _b), closeTo(0.25, 0.02));
      await tester.pump(const Duration(microseconds: 75000));
      await tester.pump(const Duration(milliseconds: 1));
      expect(find.byKey(_a), findsNothing);
    });

    for (final transition in [
      SwapTransition.fadeThrough,
      SwapTransition.sharedAxisHorizontal,
      SwapTransition.sharedAxisVertical,
      SwapTransition.sharedAxisScaled,
    ]) {
      testWidgets('an overshooting curve: ${transition.name} builds every '
          'frame of the swap with no error', (tester) async {
        Widget swap(Key key) => _host(
          Swap(
            transition: transition,
            curve: Curves.easeOutBack,
            child: _box(key),
          ),
        );
        await _swap(tester, swap(_a), swap(_b));
        for (var i = 0; i < 13; i++) {
          await tester.pump(const Duration(milliseconds: 10));
          expect(tester.takeException(), isNull, reason: 'frame $i');
        }
        await tester.pumpAndSettle();
        expect(find.byKey(_a), findsNothing);
        expect(find.byKey(_b), findsOneWidget);
      });
    }

    testWidgets('reverse with an asymmetric curve keeps both children in '
        'step with the box', (tester) async {
      Widget swap(Key key, double width) => _host(
        Swap(
          curve: Curves.easeOut,
          reverse: true,
          child: _box(key, width: width),
        ),
      );
      await _swap(tester, swap(_a, 100), swap(_b, 60));
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(milliseconds: 30));
        final progress = (100 - _size(tester).width) / 40;
        expect(_opacity(tester, _b), closeTo(progress, 0.02), reason: '$i');
        expect(_opacity(tester, _a), closeTo(1 - progress, 0.02));
      }
      await tester.pumpAndSettle();
    });

    testWidgets('reverse turned on by a child that arrives mid-swap keeps the '
        'new child in step with the box', (tester) async {
      Widget swap(Key key, double width, {bool reverse = false}) => _host(
        Swap(
          curve: Curves.easeOut,
          reverse: reverse,
          child: _box(key, width: width),
        ),
      );
      await _swap(tester, swap(_a, 60), swap(_b, 100));
      await tester.pump(const Duration(milliseconds: 30));

      await tester.pumpWidget(swap(_c, 20, reverse: true));
      final from = _size(tester).width;
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 25));
        final progress = (from - _size(tester).width) / (from - 20);
        expect(_opacity(tester, _c), closeTo(progress, 0.02), reason: '$i');
      }
      await tester.pumpAndSettle();
    });

    // Reduced motion turned on in the same build applies at once, and the
    // reverse flag with it, so the swap of the third child runs backward.
    for (final reduced in [false, true]) {
      testWidgets('reverse turned on by a child that arrives mid-swap, '
          'reduced motion turned on $reduced: the child that was entering '
          'only leaves, from where it is', (tester) async {
        Widget swap(Key key, {bool reverse = false, bool reduced = false}) =>
            _host(
              Swap(reverse: reverse, child: _box(key)),
              reduced: reduced,
            );
        await _swap(tester, swap(_a), swap(_b));
        await tester.pump(const Duration(milliseconds: 50));
        var opacity = _opacity(tester, _b);

        await tester.pumpWidget(swap(_c, reverse: true, reduced: reduced));
        expect(_opacity(tester, _b), closeTo(opacity, 0.02));
        for (var i = 0; i < 13; i++) {
          await tester.pump(const Duration(milliseconds: 10));
          if (find.byKey(_b).evaluate().isEmpty) break;
          final now = _opacity(tester, _b);
          expect(now, lessThanOrEqualTo(opacity), reason: 'frame $i');
          opacity = now;
        }
        await tester.pumpAndSettle();
        expect(find.byKey(_b), findsNothing);
      });
    }

    testWidgets('a transition or curve change mid-swap moves no child, and '
        'the next swap takes it', (tester) async {
      Widget swap(
        Key key, {
        SwapTransition transition = SwapTransition.crossFade,
        Curve? curve,
      }) => _host(
        Swap(
          transition: transition,
          curve: curve,
          child: _box(key, width: key == _a ? 100 : 60),
        ),
      );
      List<double> now() => [
        _opacity(tester, _a),
        _opacity(tester, _b),
        _at(tester, _a).dx,
        _at(tester, _b).dx,
        _size(tester).width,
      ];
      await _swap(tester, swap(_a), swap(_b));
      await tester.pump(const Duration(milliseconds: 25));
      final before = now();

      await tester.pumpWidget(
        swap(
          _b,
          transition: SwapTransition.sharedAxisHorizontal,
          curve: Curves.linear,
        ),
      );
      final after = now();
      for (var i = 0; i < before.length; i++) {
        expect(after[i], closeTo(before[i], 0.01), reason: 'value $i');
      }
      await tester.pumpAndSettle();

      await tester.pumpWidget(
        swap(_c, transition: SwapTransition.sharedAxisHorizontal),
      );
      await tester.pump(_half);
      expect(find.byType(SharedAxisTransition), findsWidgets);
      await tester.pumpAndSettle();
    });
  });

  group('Swap under reduced motion', () {
    testWidgets('every transition cross-fades in place over the full '
        'duration, and the box takes the new size at once', (tester) async {
      Widget swap(Key key, {double width = 100}) => _host(
        Swap(
          transition: SwapTransition.sharedAxisHorizontal,
          child: _box(key, width: width, height: width / 5),
        ),
        reduced: true,
      );
      await _swap(tester, swap(_a), swap(_b, width: 60));
      await tester.pump();

      expect(find.byType(SharedAxisTransition), findsNothing);
      expect(_size(tester), const Size(60, 12));
      await tester.pump(_half);
      expect(_opacity(tester, _a), closeTo(0.5, 0.02));
      expect(_opacity(tester, _b), closeTo(0.5, 0.02));
      expect(_at(tester, _a), _at(tester, _b));
      await tester.pump(_half);
      await tester.pump(const Duration(milliseconds: 1));
      expect(find.byKey(_a), findsNothing);
    });

    testWidgets('the larger leaving child paints only inside the new box', (
      tester,
    ) async {
      Widget swap(Key key, double width) => _host(
        Swap(
          child: _box(key, width: width, height: width / 5),
        ),
        reduced: true,
      );
      await _swap(tester, swap(_a, 100), swap(_b, 60));
      await tester.pump(const Duration(milliseconds: 30));

      expect(find.byKey(_a), findsOneWidget);
      final clips = [
        for (final layer in tester.layers.whereType<ClipRectLayer>())
          layer.clipRect?.size,
      ];
      expect(clips, contains(const Size(60, 12)));
      await tester.pumpAndSettle();
      expect(tester.layers.whereType<ClipRectLayer>(), isEmpty);
    });
  });

  group('Swap box size', () {
    testWidgets('eases between the two sizes, then holds the smaller with '
        'no ticker', (tester) async {
      await _swap(
        tester,
        _host(Swap(child: _box(_a))),
        _host(Swap(child: _box(_b, width: 60, height: 20))),
      );
      await tester.pump(_half);
      expect(_size(tester).width, inExclusiveRange(60, 100));
      expect(_size(tester).height, inExclusiveRange(20, 40));

      await tester.pumpAndSettle();
      expect(_size(tester), const Size(60, 20));
      expect(tester.binding.transientCallbackCount, 0);
    });

    testWidgets('grows to the larger child through the swap', (tester) async {
      await _swap(
        tester,
        _host(Swap(child: _box(_a, width: 60, height: 20))),
        _host(Swap(child: _box(_b))),
      );
      await tester.pump(_half);
      expect(_size(tester).width, inExclusiveRange(60, 100));
      await tester.pumpAndSettle();
      expect(_size(tester), const Size(100, 40));
    });

    testWidgets('a center alignment anchors both children and the box at the '
        "style's center", (tester) async {
      const style = WidgetStyle(
        width: 200,
        height: 100,
        alignment: Alignment.center,
      );
      await _swap(
        tester,
        _host(Swap(style: style, child: _box(_a))),
        _host(Swap(style: style, child: _box(_b, width: 60, height: 20))),
      );
      final center = tester.getCenter(find.byType(Swap));
      for (final step in [_half, _half]) {
        await tester.pump(step ~/ 2);
        expect(tester.getCenter(find.byKey(_a)), center);
        expect(tester.getCenter(find.byKey(_b)), center);
      }
      await tester.pumpAndSettle();
      expect(tester.getCenter(find.byKey(_b)), center);
    });

    testWidgets('an aligned style with no size hugs the child and resizes '
        'through the swap', (tester) async {
      const style = WidgetStyle(
        alignment: Alignment.center,
        backgroundColor: Color(0xFFEEEEEE),
      );
      await _swap(
        tester,
        _host(Swap(style: style, child: _box(_a))),
        _host(Swap(style: style, child: _box(_b, width: 60, height: 20))),
      );
      expect(_size(tester), const Size(100, 40));
      await tester.pump(_half);
      expect(_size(tester).width, inExclusiveRange(60, 100));
      expect(_size(tester).height, inExclusiveRange(20, 40));
      final center = tester.getCenter(find.byType(Swap));
      expect(tester.getCenter(find.byKey(_b)), center);

      await tester.pumpAndSettle();
      expect(_size(tester), const Size(60, 20));
    });

    testWidgets('an alignment set only in a window-size override anchors '
        'both children at that size', (tester) async {
      tester.view
        ..physicalSize = const Size(1300, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final style = const WidgetStyle(
        width: 200,
        height: 100,
      ).at(desktop: const WidgetStyle(alignment: Alignment.center));
      Widget swap(Widget child) => WindowSizeScope(
        child: _host(Swap(style: style, child: child)),
      );
      await _swap(
        tester,
        swap(_box(_a)),
        swap(_box(_b, width: 60, height: 20)),
      );
      final center = tester.getCenter(find.byType(Swap));
      await tester.pump(_half);
      expect(tester.getCenter(find.byKey(_a)), center);
      expect(tester.getCenter(find.byKey(_b)), center);
      await tester.pumpAndSettle();
      expect(tester.getCenter(find.byKey(_b)), center);
    });

    testWidgets('parent constraints that narrow mid-swap clamp the box at '
        'once, and ones that widen let it ease on', (tester) async {
      Widget swap(Key key, double maxWidth) => _host(
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Swap(child: _box(key, width: key == _a ? 60 : 100)),
        ),
      );
      await _swap(tester, swap(_a, 400), swap(_b, 400));
      await tester.pump(const Duration(milliseconds: 30));
      expect(_size(tester).width, inExclusiveRange(60, 100));

      await tester.pumpWidget(swap(_b, 50));
      expect(_size(tester).width, 50);
      await tester.pumpWidget(swap(_b, 400));
      expect(_size(tester).width, lessThan(100));
      await tester.pumpAndSettle();
      expect(_size(tester).width, 100);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'custom style: a style with fill, border, and padding paints around the '
      'content, and the padding stays fixed while the size moves',
      (tester) async {
        final style = WidgetStyle(
          padding: const EdgeInsets.all(8),
          backgroundColor: const Color(0xFFEEEEEE),
          border: Border.all(color: const Color(0xFF000000)),
        );
        await _swap(
          tester,
          _host(Swap(style: style, child: _box(_a))),
          _host(Swap(style: style, child: _box(_b, width: 60, height: 20))),
        );
        final swap = find.byType(Swap);
        for (var i = 0; i < 3; i++) {
          await tester.pump(const Duration(milliseconds: 30));
          // The padding, on each side; the border paints inside it.
          const inset = Offset(8, 8);
          expect(
            tester.getTopLeft(find.byKey(_b)) - tester.getTopLeft(swap),
            inset,
          );
          expect(
            tester.getTopLeft(find.byKey(_a)) - tester.getTopLeft(swap),
            inset,
          );
        }
        await tester.pumpAndSettle();
        expect(_size(tester), const Size(60 + 16, 20 + 16));
        final box = tester.renderObject(swap);
        expect(
          box,
          paints
            ..rect(color: const Color(0xFFEEEEEE))
            ..rect(color: const Color(0xFF000000)),
          reason: 'the fill, then the border',
        );
      },
    );

    testWidgets('text scale: at twice the text size the box grows to the '
        'incoming child with no overflow', (tester) async {
      Widget swap(Key key, String text, TextScaler scaler) => _host(
        Swap(child: Text(text, key: key)),
        scaler: scaler,
      );
      await tester.pumpWidget(swap(_a, 'AAAA', TextScaler.noScaling));
      final unscaled = _size(tester);

      await _swap(
        tester,
        swap(_a, 'A', const TextScaler.linear(2)),
        swap(_b, 'AAAA', const TextScaler.linear(2)),
      );
      await tester.pumpAndSettle();
      expect(_size(tester), unscaled * 2);
      expect(tester.takeException(), isNull);
    });
  });

  group('Swap at rest keeps its child', () {
    Future<void> expectKept(
      WidgetTester tester,
      Widget before,
      Widget after,
    ) async {
      await tester.pumpWidget(before);
      await tester.pumpAndSettle();
      final state = tester.state(find.byType(_Probe));
      await tester.pumpWidget(after);
      await tester.pumpAndSettle();
      expect(tester.state(find.byType(_Probe)), same(state));
    }

    testWidgets('the child keeps its State across a reduced-motion toggle', (
      tester,
    ) async {
      Widget swap({required bool reduced}) => _host(
        const Swap(
          transition: SwapTransition.sharedAxisHorizontal,
          child: _Probe(),
        ),
        reduced: reduced,
      );
      await expectKept(tester, swap(reduced: false), swap(reduced: true));
    });

    testWidgets('the child keeps its State across a transition change', (
      tester,
    ) async {
      Widget swap(SwapTransition transition) =>
          _host(Swap(transition: transition, child: const _Probe()));
      await expectKept(
        tester,
        swap(SwapTransition.crossFade),
        swap(SwapTransition.sharedAxisHorizontal),
      );
    });

    testWidgets('the child keeps its State across a text direction change', (
      tester,
    ) async {
      Widget swap(TextDirection direction) => _host(
        const Swap(
          transition: SwapTransition.sharedAxisHorizontal,
          child: _Probe(),
        ),
        direction: direction,
      );
      await expectKept(
        tester,
        swap(TextDirection.ltr),
        swap(TextDirection.rtl),
      );
    });
  });

  group('Swap build gate', () {
    testWidgets("screen reader: the child's node reads unchanged under Swap, "
        'with no node or label added', (tester) async {
      final handle = tester.ensureSemantics();
      final child = Semantics(
        label: 'Total',
        value: '3',
        child: const SizedBox(width: 100, height: 40),
      );
      await tester.pumpWidget(themedHost(child));
      final bare = _semanticsNodes(tester);

      await tester.pumpWidget(_host(Swap(child: child)));
      expect(_semanticsNodes(tester), bare);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Total')),
        matchesSemantics(label: 'Total', value: '3'),
      );
      handle.dispose();
    });

    for (final leg in ['app disableAnimations', 'platform reduceMotion']) {
      testWidgets('reduced motion: after one pump the box and the incoming '
          'child sit at the settled target under $leg', (tester) async {
        final app = leg.startsWith('app');
        Widget swap(Key key, {double width = 100}) => _host(
          Swap(
            transition: SwapTransition.sharedAxisHorizontal,
            child: _box(key, width: width, height: width / 5),
          ),
          reduced: app,
          platformReduced: !app,
        );
        await _swap(tester, swap(_a), swap(_b, width: 60));
        await tester.pump();
        final size = _size(tester);
        final at = _at(tester, _b);

        await tester.pumpAndSettle();
        expect(size, const Size(60, 12));
        expect(_size(tester), size);
        expect(_at(tester, _b), at);
      });
    }
  });

  group('Swap relayout', () {
    Future<int> layoutsOver(
      WidgetTester tester, {
      required double toWidth,
      double minWidth = 0,
    }) async {
      final layouts = [0];
      Widget swap(Key key, double width) => _host(
        _CountLayouts(
          layouts: layouts,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: minWidth),
            child: Swap(child: _box(key, width: width)),
          ),
        ),
      );
      await _swap(tester, swap(_a, 100), swap(_b, toWidth));
      final started = layouts[0];
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      return layouts[0] - started;
    }

    testWidgets('a swap between equal sizes lays its parent out no more', (
      tester,
    ) async {
      expect(await layoutsOver(tester, toWidth: 100), 0);
    });

    testWidgets('a swap between children that fill the same minimum width '
        'lays its parent out no more', (tester) async {
      expect(await layoutsOver(tester, toWidth: 120, minWidth: 300), 0);
    });

    testWidgets('a swap between unequal sizes lays its parent out each '
        'frame', (tester) async {
      expect(await layoutsOver(tester, toWidth: 60), greaterThanOrEqualTo(5));
    });

    testWidgets('reduced motion turned on mid-swap gives the box the new size '
        'at once', (tester) async {
      Widget swap(Key key, {required bool reduced}) => _host(
        Swap(child: _box(key, width: key == _a ? 100 : 60)),
        reduced: reduced,
      );
      await _swap(tester, swap(_a, reduced: false), swap(_b, reduced: false));
      await tester.pump(const Duration(milliseconds: 30));
      expect(_size(tester).width, inExclusiveRange(60, 100));

      await tester.pumpWidget(swap(_b, reduced: true));
      await tester.pump();
      expect(_size(tester).width, 60);
    });
  });

  group('Swap outgoing child leaves input', () {
    for (final reverse in [false, true]) {
      testWidgets('pointer: reverse $reverse: from the first frame the '
          'outgoing child takes no tap, focus, or semantics and the '
          'incoming child takes all three', (tester) async {
        final handle = tester.ensureSemantics();
        final taps = <String>[];
        final before = _node('before');
        final aNode = _node('a');
        final bNode = _node('b');
        Widget host(Key key, FocusNode node, double width) => _keyboardHost(
          Swap(
            reverse: reverse,
            child: _pane(key, node, taps, width: width),
          ),
          before: before,
        );
        await _swap(tester, host(_a, aNode, 100), host(_b, bNode, 40));

        // The box still has the old size, so the right part of it holds
        // only the outgoing child.
        await _tapSwap(tester, 80);
        expect(taps, isEmpty);
        await _tapSwap(tester, 20);
        expect(taps, ['b']);
        expect(find.semantics.byLabel('a'), findsNothing);
        aNode.requestFocus();
        await tester.pump();
        expect(aNode.hasFocus, isFalse);

        await tester.pump(const Duration(milliseconds: 30));
        expect(find.semantics.byLabel('a'), findsNothing);
        expect(find.semantics.byLabel('b'), findsOneWidget);
        before.requestFocus();
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        expect(bNode.hasFocus, isTrue);
        await tester.pumpAndSettle();
        handle.dispose();
      });
    }

    testWidgets('keyboard: Tab never lands in the outgoing child', (
      tester,
    ) async {
      final taps = <String>[];
      final before = _node('before');
      final after = _node('after');
      final aNode = _node('a');
      final bNode = _node('b');
      Widget host(Key key, FocusNode node) => _keyboardHost(
        Swap(child: _pane(key, node, taps)),
        before: before,
        after: after,
      );
      await _swap(tester, host(_a, aNode), host(_b, bNode));
      before.requestFocus();
      await tester.pump();
      final visited = <String?>[];
      for (var i = 0; i < 3; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        visited.add(_focused());
      }

      expect(visited, ['b', 'after', 'before']);
      await tester.pumpAndSettle();
    });

    testWidgets('a child that was entering leaves input in the frame a newer '
        'swap starts', (tester) async {
      final handle = tester.ensureSemantics();
      final taps = <String>[];
      final bNode = _node('b');
      final cNode = _node('c');
      Widget host(Key key, FocusNode node, double width) =>
          _host(Swap(child: _pane(key, node, taps, width: width)));
      await _swap(tester, host(_a, _node('a'), 100), host(_b, bNode, 100));
      await tester.pump(const Duration(milliseconds: 60));
      await tester.pumpWidget(host(_c, cNode, 40));

      await _tapSwap(tester, 80);
      expect(taps, isEmpty);
      await _tapSwap(tester, 20);
      expect(taps, ['c']);
      bNode.requestFocus();
      await tester.pump();
      expect(bNode.hasFocus, isFalse);
      expect(find.semantics.byLabel('a'), findsNothing);
      expect(find.semantics.byLabel('b'), findsNothing);
      await tester.pumpAndSettle();
      handle.dispose();
    });

    testWidgets('a rebuild of the swap keeps the incoming child live', (
      tester,
    ) async {
      final taps = <String>[];
      Widget host(Key key, FocusNode node) =>
          _host(Swap(child: _pane(key, node, taps)));
      final bNode = _node('b');
      await _swap(tester, host(_a, _node('a')), host(_b, bNode));
      await tester.pumpAndSettle();
      await tester.pumpWidget(host(_b, bNode));

      await _tapSwap(tester, 50);
      expect(taps, ['b']);
    });

    testWidgets('reverse: a third child that arrives mid-swap is the only one '
        'of the three to take tap, focus, and semantics', (tester) async {
      final handle = tester.ensureSemantics();
      final taps = <String>[];
      final nodes = {
        for (final key in [_a, _b, _c]) key: _node('node'),
      };
      Widget host(Key key, double width) => _host(
        Swap(reverse: true, child: _pane(key, nodes[key]!, taps, width: width)),
      );
      await _swap(tester, host(_a, 100), host(_b, 100));
      await tester.pump(const Duration(milliseconds: 30));
      await tester.pumpWidget(host(_c, 40));

      await _tapSwap(tester, 80);
      expect(taps, isEmpty);
      await _tapSwap(tester, 20);
      expect(taps, ['c']);
      for (final key in [_a, _b, _c]) {
        nodes[key]!.requestFocus();
        await tester.pump();
        expect(nodes[key]!.hasFocus, key == _c);
      }
      await tester.pump(const Duration(milliseconds: 30));
      expect(find.semantics.byLabel('a'), findsNothing);
      expect(find.semantics.byLabel('b'), findsNothing);
      expect(find.semantics.byLabel('c'), findsOneWidget);
      await tester.pumpAndSettle();
      handle.dispose();
    });
  });

  group('Swap hands focus to the incoming child', () {
    Widget stops(Key key, List<FocusNode> nodes) => Column(
      key: key,
      mainAxisSize: MainAxisSize.min,
      children: [for (final node in nodes) _stop(node)],
    );

    testWidgets('keyboard: focus held in a child that was entering moves on to '
        'the child of a newer swap', (tester) async {
      final before = _node('before');
      final inB = _node('in b');
      final inC = _node('in c');
      Widget host(Widget child) =>
          _keyboardHost(Swap(child: child), before: before);
      await tester.pumpWidget(host(stops(_a, [_node('out')])));
      await tester.pumpAndSettle();
      await tester.pumpWidget(host(stops(_b, [inB])));
      await tester.pump();
      inB.requestFocus();
      await tester.pump(const Duration(milliseconds: 30));
      expect(_focused(), 'in b');

      await tester.pumpWidget(host(stops(_c, [inC])));
      await tester.pump();

      expect(_focused(), 'in c');
      await tester.pumpAndSettle();
    });

    for (final reverse in [false, true]) {
      testWidgets('keyboard: reverse $reverse: focus held in the outgoing '
          "child moves a frame later to the incoming child's first Tab stop", (
        tester,
      ) async {
        final before = _node('before');
        final out = _node('out');
        final first = _node('in first');
        final second = _node('in second');
        Widget host(Widget child) => _keyboardHost(
          Swap(reverse: reverse, child: child),
          before: before,
        );
        await tester.pumpWidget(host(stops(_a, [out])));
        await tester.pumpAndSettle();
        out.requestFocus();
        await tester.pump();

        await tester.pumpWidget(host(stops(_b, [first, second])));
        await tester.pump();

        expect(_focused(), 'in first');
        await tester.pumpAndSettle();
        expect(_focused(), 'in first');
      });
    }

    testWidgets('keyboard: with no focusable node in the incoming child focus '
        "moves to the swap's own node, and Tab moves on from there", (
      tester,
    ) async {
      final before = _node('before');
      final after = _node('after');
      final out = _node('out');
      Widget host(Widget child) => _keyboardHost(
        Swap(child: child),
        before: before,
        after: after,
      );
      await tester.pumpWidget(host(stops(_a, [out])));
      await tester.pumpAndSettle();
      out.requestFocus();
      await tester.pump();

      await tester.pumpWidget(host(const Text('none', key: _b)));
      await tester.pump();
      expect(_focused(), 'Swap');

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      expect(_focused(), 'after');
      await tester.pumpAndSettle();
    });

    testWidgets('keyboard: focus outside the swap stays put', (tester) async {
      final before = _node('before');
      Widget host(Widget child) =>
          _keyboardHost(Swap(child: child), before: before);
      await tester.pumpWidget(host(stops(_a, [_node('out')])));
      await tester.pumpAndSettle();
      before.requestFocus();
      await tester.pump();

      await tester.pumpWidget(host(stops(_b, [_node('in')])));
      await tester.pump();

      expect(_focused(), 'before');
      await tester.pumpAndSettle();
    });

    testWidgets('keyboard: an incoming first node inside a scrolling area is '
        'revealed', (tester) async {
      final before = _node('before');
      final out = _node('out');
      final controller = ScrollController(initialScrollOffset: 400);
      addTearDown(controller.dispose);
      final list = SizedBox(
        key: _b,
        width: 200,
        height: 300,
        child: ListViewLayout.builder(
          controller: controller,
          focusable: false,
          itemCount: 100,
          itemBuilder: (context, i) =>
              Focus(debugLabel: 'row $i', child: const SizedBox(height: 40)),
        ),
      );
      Widget host(Widget child) =>
          _keyboardHost(Swap(child: child), before: before);
      await tester.pumpWidget(host(stops(_a, [out])));
      await tester.pumpAndSettle();
      out.requestFocus();
      await tester.pump();

      await tester.pumpWidget(host(list));
      await tester.pump();

      expect(_focused(), 'row 3');
      final view = tester.getRect(find.byType(Scrollable));
      final rect = FocusManager.instance.primaryFocus!.rect;
      expect(view.intersect(rect), rect);
      await tester.pumpAndSettle();
    });
  });

  group('Swap entry nodes', () {
    testWidgets('after a swap ends and one more frame pumps, the node of the '
        'entry that left is disposed and the other is not', (tester) async {
      Widget host(Key key) => _host(Swap(child: _box(key)));
      await _swap(tester, host(_a), host(_b));
      final nodes = _entryNodes(tester);
      expect(nodes, hasLength(2));
      expect(nodes.map(_isDisposed), [false, false]);

      await tester.pumpAndSettle();
      await tester.pump();
      expect(_entryNodes(tester), hasLength(1));
      expect(nodes.map(_isDisposed), [true, false]);
    });

    testWidgets('a swap removed mid-swap, with focus in its outgoing child, '
        'disposes every entry node with no error', (tester) async {
      final out = _node('out');
      Widget host(Widget child) => _host(Swap(child: child));
      await tester.pumpWidget(
        host(Focus(key: _a, focusNode: out, child: _box(_c))),
      );
      await tester.pumpAndSettle();
      out.requestFocus();
      await tester.pump();
      await tester.pumpWidget(host(_box(_b)));
      final nodes = _entryNodes(tester);
      expect(nodes, hasLength(2));

      await tester.pumpWidget(_host(const SizedBox()));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(nodes.map(_isDisposed), everyElement(isTrue));
    });
  });
}
