import 'dart:ui' show SemanticsAction, Tristate;

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_place.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_tooltip.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_share.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_card.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_controller.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_legend.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_read_layer.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/share_bar.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/focus_ring_probe.dart';
import 'chart_painted_text.dart';
import 'chart_reading_probe.dart';
import 'share_bar_probe.dart';

/// 24,000 in all. On a bar of 300 px the parts run from 0 to 146, 150 to
/// 237.6, and 241.6 to 300.
const _shares = [
  StratumShare(label: 'Rent', value: 12000, color: ColorEnum.violet),
  StratumShare(label: 'Food', value: 7200, color: ColorEnum.orange),
  StratumShare(label: 'Travel', value: 4800, color: ColorEnum.blue),
];
const _barWidth = 300.0;
const _centers = [73.0, 193.8, 270.8];

const StratumChartPlace _rent = StratumChartPlace.slice(0);
const StratumChartPlace _food = StratumChartPlace.slice(1);
const StratumChartPlace _travel = StratumChartPlace.slice(2);

/// What the app hears: the place of each part, null for a clear.
class _Heard {
  final List<StratumChartPlace?> places = [];

  void call(StratumChartHit? hit) => places.add(hit?.place);
}

Widget _bar({
  Key? key,
  List<StratumShare> shares = _shares,
  WidgetSize? size,
  String? periodLabel,
  String? readerLabel,
  StratumChartController? controller,
  StratumChartTooltip? tooltip = const StratumChartTooltip(),
  bool showHover = true,
  bool loading = false,
  ValueChanged<StratumChartHit?>? onHeard,
  ValueChanged<StratumChartHit?>? onPicked,
}) => SizedBox(
  width: _barWidth,
  child: StratumShareBar(
    key: key,
    shares: shares,
    size: size,
    periodLabel: periodLabel,
    readerLabel: readerLabel,
    controller: controller,
    tooltip: tooltip,
    showHover: showHover,
    loading: loading,
    onHighlightChanged: onHeard,
    onSelectionChanged: onPicked,
  ),
);

/// [child] on the one page of an app, with its default keys and focus.
Widget _app(
  Widget child, {
  StratumThemeData? theme,
  TextDirection direction = TextDirection.ltr,
  Alignment alignment = Alignment.center,
  bool hasRegion = true,
  bool isHighContrast = false,
}) {
  final app = WidgetsApp(
    color: const Color(0xFFFFFFFF),
    pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (context, _, _) => builder(context),
    ),
    home: Directionality(
      textDirection: direction,
      // A page has a ground, as the route's barrier would else take a touch
      // beside the bar.
      child: ColoredBox(
        color: const Color(0xFFFFFFFF),
        child: Align(alignment: alignment, child: child),
      ),
    ),
  );
  return StratumThemeApplication(
    themes: isHighContrast
        ? defaultThemeSet
        : StratumThemeSet(light: theme ?? fakeTheme),
    themeMode: ThemeMode.light,
    highContrast: isHighContrast
        ? StratumHighContrastMode.on
        : StratumHighContrastMode.off,
    child: hasRegion ? HitOnlyRegion(child: app) : app,
  );
}

Finder get _subject => find.byType(StratumShareBar);
final Finder _card = find.byType(ChartCard);

/// The lines of the card, top to bottom, its row from the start on.
List<String> _texts(WidgetTester tester) => [
  for (final text in tester.widgetList<Text>(
    find.descendant(of: _card, matching: find.byType(Text)),
  ))
    text.data!,
];

List<double> _alphas(WidgetTester tester, {Finder? bar}) => [
  for (final (_, color) in shareBarParts(tester, bar: bar)) color.a,
];

/// Every part but the one at [lit] faded; none for null.
Matcher _isLit(int? lit) => equals([
  for (var index = 0; index < _shares.length; index++)
    closeTo(lit == null || index == lit ? 1 : 0.4, 0.001),
]);

/// How far each part reaches above and below the bar.
List<(double, double)> _reaches(WidgetTester tester) => [
  for (final (part, _) in shareBarParts(tester))
    (-part.top, part.bottom - tester.getSize(_subject).height),
];

/// The point over the part at [index], [down] px from the bar's middle.
Offset _over(WidgetTester tester, int index, {double down = 0, Finder? bar}) {
  final box = tester.getRect(bar ?? _subject);
  return Offset(box.left + _centers[index], box.center.dy + down);
}

Future<TestGesture> _mouse(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  return mouse;
}

Future<void> _rest(WidgetTester tester, TestGesture mouse, Offset at) async {
  await mouse.moveTo(at);
  await tester.pumpAndSettle();
}

Future<void> _tapAt(WidgetTester tester, Offset at) async {
  await tester.tapAt(at);
  await tester.pumpAndSettle();
}

Future<void> _press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

Future<void> _act(
  WidgetTester tester,
  SemanticsNode node,
  SemanticsAction action,
) async {
  tester.binding.renderViews.first.owner!.semanticsOwner!.performAction(
    node.id,
    action,
  );
  await tester.pumpAndSettle();
}

SemanticsNode _partNode(WidgetTester tester, String label) =>
    tester.getSemantics(find.bySemanticsLabel(label));

StratumChartController _controller({StratumChartPlace? selected}) {
  final controller = StratumChartController(selected: selected);
  addTearDown(controller.dispose);
  return controller;
}

ScrollController _scrollController() {
  final controller = ScrollController();
  addTearDown(controller.dispose);
  return controller;
}

void main() {
  group('the look', () {
    testWidgets('a read part stays full and the others fade to 40 %, and a '
        'selected one is 2 px taller above and below with nothing around it '
        'moved', (tester) async {
      final controller = _controller();
      const below = Key('below');
      await tester.pumpWidget(
        _app(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _bar(controller: controller),
              const SizedBox(key: below, width: 10, height: 10),
            ],
          ),
        ),
      );
      final belowAtRest = tester.getRect(find.byKey(below));
      expect(_alphas(tester), _isLit(null));

      final mouse = await _mouse(tester);
      await _rest(tester, mouse, _over(tester, 1));
      expect(_alphas(tester), _isLit(1));
      expect(_reaches(tester), everyElement((0.0, 0.0)));

      await _rest(tester, mouse, Offset.zero);
      expect(_alphas(tester), _isLit(null));

      controller.selected = _food;
      await tester.pumpAndSettle();
      expect(_alphas(tester), _isLit(1));
      expect(_reaches(tester), [(0.0, 0.0), (2.0, 2.0), (0.0, 0.0)]);
      expect(tester.getRect(find.byKey(below)), belowAtRest);

      await _rest(tester, mouse, _over(tester, 2));
      expect(_alphas(tester), _isLit(2));
      expect(_reaches(tester), [(0.0, 0.0), (2.0, 2.0), (0.0, 0.0)]);
    });

    testWidgets('the parts fade on the fast motion', (tester) async {
      final theme = motionTheme(
        fast: const Duration(milliseconds: 400),
        normal: const Duration(seconds: 5),
      );
      final controller = _controller();
      await tester.pumpWidget(_app(_bar(controller: controller), theme: theme));
      controller.highlighted = _rent;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(_alphas(tester)[1], closeTo(0.7, 0.01));
      // A rebuild of the page does not start the fade over.
      await tester.pumpWidget(_app(_bar(controller: controller), theme: theme));
      await tester.pump(const Duration(milliseconds: 201));
      expect(_alphas(tester), _isLit(0));
    });

    for (final (source, app, platform) in [
      ('app', true, false),
      ('platform', false, true),
    ]) {
      testWidgets('reduced motion: with $source reduced motion the look of a '
          'read and of a selected part shows after one frame', (tester) async {
        final controller = _controller();
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(
              size: const Size(800, 600),
              disableAnimations: app,
              reduceMotion: platform,
            ),
            child: _app(
              _bar(controller: controller),
              theme: motionTheme(fast: const Duration(milliseconds: 400)),
            ),
          ),
        );
        controller
          ..highlighted = _rent
          ..selected = _food;
        await tester.pump();
        expect(_alphas(tester), _isLit(0));
        expect(_reaches(tester)[1], (2.0, 2.0));
      });
    }

    testWidgets('right to left reads the part under the pointer and turns the '
        'keys around', (tester) async {
      final heard = _Heard();
      await tester.pumpWidget(
        _app(_bar(onHeard: heard.call), direction: TextDirection.rtl),
      );
      final mouse = await _mouse(tester);
      // Travel stands at the left end.
      await _rest(tester, mouse, _over(tester, 0) - const Offset(60, 0));
      await _rest(tester, mouse, Offset.zero);
      expect(heard.places, [_travel, null]);

      heard.places.clear();
      await _press(tester, .tab);
      await _press(tester, .arrowLeft);
      await _press(tester, .arrowLeft);
      expect(heard.places, [_rent, _food]);
    });
  });

  group('the card', () {
    final reads = <String, Future<void> Function(WidgetTester)>{
      'a mouse': (tester) async =>
          _rest(tester, await _mouse(tester), _over(tester, 1)),
      'a finger': (tester) => _tapAt(tester, _over(tester, 1)),
      'a key': (tester) async {
        await _press(tester, .tab);
        await _press(tester, .home);
        await _press(tester, .arrowRight);
      },
    };
    for (final MapEntry(key: name, value: read) in reads.entries) {
      for (final (side, alignment) in [
        ('above the bar', Alignment.center),
        ('below it with no room above', Alignment.topCenter),
      ]) {
        testWidgets('for $name stands $side, centered on the part, and never '
            'covers the bar', (tester) async {
          final controller = _controller(selected: _food);
          await tester.pumpWidget(
            _app(_bar(controller: controller), alignment: alignment),
          );
          await read(tester);
          expect(controller.highlighted, _food);

          final card = tester.getRect(_card);
          final bar = tester.getRect(_subject);
          expect(card.center.dx, closeTo(bar.left + _centers[1], 0.01));
          // The selected part reaches 2 px past the bar.
          if (alignment == Alignment.center) {
            expect(card.bottom, lessThanOrEqualTo(bar.top - 2));
          } else {
            expect(card.top, greaterThanOrEqualTo(bar.bottom + 2));
          }
        });
      }
    }

    testWidgets('it shows the period, then the name and the value, and no '
        'share', (tester) async {
      final controller = _controller()..highlighted = _food;
      await tester.pumpWidget(
        _app(_bar(controller: controller, periodLabel: 'March 2026')),
      );
      await tester.pumpAndSettle();
      expect(_texts(tester), ['March 2026', 'Food', '7,200']);

      await tester.pumpWidget(_app(_bar(controller: controller)));
      await tester.pumpAndSettle();
      expect(_texts(tester), ['Food', '7,200']);

      await tester.pumpWidget(
        _app(_bar(controller: controller, tooltip: null)),
      );
      await tester.pumpAndSettle();
      expect(_card, findsNothing);
      expect(_alphas(tester), _isLit(1));
    });
  });

  group('the strip', () {
    testWidgets(
      'target size: the bar takes a touch in a strip of 44, 48, or '
      '24 px, which takes no room in the layout',
      (tester) async {
        final target = switch (defaultTargetPlatform) {
          TargetPlatform.iOS => 44.0,
          TargetPlatform.android => 48.0,
          _ => 24.0,
        };
        final heard = _Heard();
        await tester.pumpWidget(
          _app(_bar(size: WidgetSize.small, onPicked: heard.call)),
        );
        expect(tester.getSize(_subject), const Size(_barWidth, 8));

        for (final side in [-1, 1]) {
          await _tapAt(
            tester,
            _over(tester, 1, down: side * (target / 2 + 0.5)),
          );
          expect(heard.places, isEmpty);
          await _tapAt(
            tester,
            _over(tester, 1, down: side * (target / 2 - 0.5)),
          );
          await _tapAt(tester, _over(tester, 1));
          expect(heard.places, [_food, null], reason: 'side $side');
          heard.places.clear();
        }
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.iOS,
        TargetPlatform.android,
        TargetPlatform.macOS,
      }),
    );

    testWidgets('an entry inside the strip keeps its own tap, above the bar '
        'and below it, and the room between is the bar', (tester) async {
      final heard = _Heard();
      final taps = <String>[];
      Widget entry(String name) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => taps.add(name),
        child: SizedBox(key: ValueKey(name), width: _barWidth, height: 20),
      );
      await tester.pumpWidget(
        _app(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              entry('above'),
              const SizedBox(height: 4),
              _bar(size: WidgetSize.small, onPicked: heard.call),
              const SizedBox(height: 4),
              entry('below'),
            ],
          ),
        ),
      );

      await _tapAt(tester, _over(tester, 1, down: -10));
      await _tapAt(tester, _over(tester, 1, down: 10));
      expect(taps, ['above', 'below']);
      expect(heard.places, isEmpty);

      await _tapAt(tester, _over(tester, 0, down: -6));
      await _tapAt(tester, _over(tester, 2, down: 6));
      expect(taps, hasLength(2));
      expect(heard.places, [_rent, _travel]);
    });

    testWidgets('with no region above, a touch on the bar still reads, and one '
        'beside it does not', (tester) async {
      final heard = _Heard();
      await tester.pumpWidget(
        _app(
          _bar(size: WidgetSize.small, onHeard: heard.call),
          hasRegion: false,
        ),
      );
      expect(tester.takeException(), isNull);
      await _tapAt(tester, _over(tester, 1, down: 10));
      expect(heard.places, isEmpty);
      await _tapAt(tester, _over(tester, 1));
      expect(heard.places, [_food]);
    });

    testWidgets('a sideways drag from the strip reads across the parts, and a '
        'vertical one scrolls', (tester) async {
      final heard = _Heard();
      final scroll = _scrollController();
      await tester.pumpWidget(
        _app(
          ListView(
            controller: scroll,
            children: [
              const SizedBox(height: 300),
              Center(
                child: _bar(size: WidgetSize.small, onHeard: heard.call),
              ),
              const SizedBox(height: 2000),
            ],
          ),
        ),
      );
      final start = _over(tester, 0, down: 15);
      final finger = await tester.startGesture(start);
      await finger.moveBy(const Offset(25, 0));
      await finger.moveTo(_over(tester, 1, down: 15));
      // Out of the strip the finger still reads.
      await finger.moveTo(_over(tester, 2, down: 60));
      await finger.up();
      await tester.pumpAndSettle();
      expect(heard.places, [_rent, _food, _travel]);
      expect(scroll.offset, 0);

      await _tapAt(tester, const Offset(5, 5));
      heard.places.clear();
      await tester.timedDragFrom(
        start,
        const Offset(0, -120),
        const Duration(milliseconds: 200),
      );
      await tester.pumpAndSettle();
      expect(scroll.offset, greaterThan(60));
      expect(heard.places, isEmpty);
    });
  });

  group('one controller', () {
    double entryOpacity(WidgetTester tester, String label) =>
        tester
            .widgetList<Opacity>(
              find.ancestor(
                of: find.text(label),
                matching: find.byType(Opacity),
              ),
            )
            .firstOrNull
            ?.opacity ??
        1;

    testWidgets('the tied legend and the bar light and pick one part by the '
        "bar's callback", (tester) async {
      final read = _Heard();
      final picked = _Heard();
      final controller = _controller();
      await tester.pumpWidget(
        _app(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _bar(
                controller: controller,
                tooltip: null,
                onHeard: read.call,
                onPicked: picked.call,
              ),
              const SizedBox(height: 40),
              for (final (index, share) in _shares.indexed)
                StratumChartLegend(
                  label: share.label,
                  color: share.color,
                  controller: controller,
                  place: StratumChartPlace.slice(index),
                ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      final mouse = await _mouse(tester);
      await _rest(tester, mouse, tester.getCenter(find.text('Food')));
      expect(_alphas(tester), _isLit(1));
      await _rest(tester, mouse, _over(tester, 2));
      expect(entryOpacity(tester, 'Food'), closeTo(0.4, 0.001));
      expect(entryOpacity(tester, 'Travel'), 1);
      await _rest(tester, mouse, Offset.zero);
      expect(read.places, [_food, null, _travel, null]);

      await _tapAt(tester, tester.getCenter(find.text('Food')));
      expect(_reaches(tester)[1], (2.0, 2.0));
      expect(
        _partNode(tester, 'Food').flagsCollection.isSelected,
        Tristate.isTrue,
      );
      await _tapAt(tester, _over(tester, 1));
      expect(picked.places, [_food, null]);
    });

    testWidgets('one controller lights the same part in two bars', (
      tester,
    ) async {
      final controller = _controller();
      const first = Key('first');
      const second = Key('second');
      await tester.pumpWidget(
        _app(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _bar(key: first, controller: controller),
              const SizedBox(height: 100),
              _bar(key: second, controller: controller),
            ],
          ),
        ),
      );
      await _tapAt(tester, _over(tester, 1, bar: find.byKey(first)));
      for (final key in [first, second]) {
        expect(_alphas(tester, bar: find.byKey(key)), _isLit(1));
      }
    });
  });

  group('keys and screen reader', () {
    testWidgets('the keys read and pick along the parts, and Up and Down go on '
        'to the page while no screen reader is on', (tester) async {
      final read = _Heard();
      final picked = _Heard();
      final left = <LogicalKeyboardKey>[];
      await tester.pumpWidget(
        _app(
          Focus(
            canRequestFocus: false,
            skipTraversal: true,
            onKeyEvent: (_, event) {
              if (event is KeyDownEvent) left.add(event.logicalKey);
              return KeyEventResult.ignored;
            },
            child: _bar(onHeard: read.call, onPicked: picked.call),
          ),
        ),
      );
      await _press(tester, .tab);
      left.clear();
      await _press(tester, .arrowRight);
      await _press(tester, .end);
      await _press(tester, .arrowLeft);
      expect(read.places, [_rent, _travel, _food]);
      await _press(tester, .enter);
      expect(picked.places, [_food]);
      expect(left, isEmpty);

      await _press(tester, .arrowUp);
      await _press(tester, .arrowDown);
      expect(left, [LogicalKeyboardKey.arrowUp, LogicalKeyboardKey.arrowDown]);

      await _press(tester, .escape);
      await _press(tester, .escape);
      expect(read.places.last, isNull);
      expect(picked.places, [_food, null]);
    }, semanticsEnabled: false);

    testWidgets('screen reader: the adjustable node and the part nodes speak '
        'the name, value, and share, and pick', (tester) async {
      final read = _Heard();
      final picked = _Heard();
      await tester.pumpWidget(
        _app(
          _bar(
            readerLabel: 'Spending',
            onHeard: read.call,
            onPicked: picked.call,
          ),
        ),
      );
      SemanticsNode reader() => chartReaderNode(tester)!;
      expect(reader().label, 'Spending');
      expect(reader().value, 'Rent to Travel');
      expect(chartReadingPoints(tester), [
        'Rent, 12,000, 50%',
        'Food, 7,200, 30%',
        'Travel, 4,800, 20%',
      ]);

      await _act(tester, reader(), .increase);
      await _act(tester, reader(), .increase);
      await _act(tester, reader(), .increase);
      expect(reader().value, 'Travel, 4,800, 20%');
      expect(_alphas(tester), _isLit(2));
      expect(read.places, [_rent, _food, _travel]);
      await _act(tester, reader(), .tap);
      expect(reader().flagsCollection.isSelected, Tristate.isTrue);

      SemanticsNode rent() => _partNode(tester, 'Rent, 12,000, 50%');
      expect(rent().flagsCollection.isButton, isTrue);
      expect(rent().flagsCollection.isSelected, Tristate.isFalse);
      await _act(tester, rent(), .tap);
      expect(rent().flagsCollection.isSelected, Tristate.isTrue);
      expect(picked.places, [_travel, _rent]);
    });

    testWidgets('a part of 8 px is reached by the keys and by the reader', (
      tester,
    ) async {
      final heard = _Heard();
      await tester.pumpWidget(
        _app(
          _bar(
            shares: const [
              StratumShare(label: 'Rent', value: 1000, color: ColorEnum.red),
              StratumShare(label: 'Gum', value: 1, color: ColorEnum.blue),
            ],
            onHeard: heard.call,
          ),
        ),
      );
      expect(shareBarParts(tester).last.$1.width, closeTo(8, 0.001));
      await _press(tester, .tab);
      await _press(tester, .end);
      await _press(tester, .escape);
      await _act(tester, chartReaderNode(tester)!, .increase);
      await _act(tester, chartReaderNode(tester)!, .increase);
      expect(heard.places, [_food, null, _rent, _food]);
      expect(chartReaderNode(tester)!.value, 'Gum, 1, <1%');
    });

    testWidgets('with showHover off and a selection callback the keys and a '
        'tap still pick, with no card', (tester) async {
      final read = _Heard();
      final picked = _Heard();
      await tester.pumpWidget(
        _app(_bar(showHover: false, onHeard: read.call, onPicked: picked.call)),
      );
      final mouse = await _mouse(tester);
      await _rest(tester, mouse, _over(tester, 1));
      expect(_alphas(tester), _isLit(null));
      await _rest(tester, mouse, Offset.zero);

      await _press(tester, .tab);
      await _press(tester, .end);
      expect(_alphas(tester), _isLit(2));
      await _press(tester, .enter);
      await _tapAt(tester, _over(tester, 0));
      expect(picked.places, [_travel, _rent]);
      expect(_reaches(tester)[0], (2.0, 2.0));
      expect(read.places, isEmpty);
      expect(_card, findsNothing);
    });

    testWidgets('focus that leaves clears the part the keys read, and the '
        'selected one stays', (tester) async {
      final heard = _Heard();
      final next = FocusNode();
      addTearDown(next.dispose);
      await tester.pumpWidget(
        _app(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _bar(
                controller: _controller(selected: _rent),
                onHeard: heard.call,
              ),
              Focus(focusNode: next, child: const SizedBox(height: 40)),
            ],
          ),
        ),
      );
      await _press(tester, .tab);
      await _press(tester, .end);
      expect(_alphas(tester), _isLit(2));
      await _press(tester, .tab);
      expect(next.hasFocus, isTrue);
      expect(heard.places, [_travel, null]);
      expect(_alphas(tester), _isLit(0));
    });

    testWidgets('keyboard and focus: Tab reaches the bar as one stop and draws '
        'the ring around it', (tester) async {
      await tester.pumpWidget(_app(_bar()));
      expect(focusRingAlpha(tester, _subject), 0);
      await _press(tester, .tab);
      expect(focusRingAlpha(tester, _subject), greaterThan(0));
      expect(focusRingIsInside(tester, _subject), isFalse);
    });
  });

  group('data', () {
    testWidgets('new data without the part clears it, read or selected, and '
        'the app hears null', (tester) async {
      final read = _Heard();
      final picked = _Heard();
      Widget host(List<StratumShare> shares) =>
          _app(_bar(shares: shares, onHeard: read.call, onPicked: picked.call));
      await tester.pumpWidget(host(_shares));
      await _tapAt(tester, _over(tester, 1));
      expect(read.places, [_food]);

      const none = StratumShare(label: 'Food', value: 0, color: ColorEnum.red);
      await tester.pumpWidget(host([_shares.first, none, _shares.last]));
      await tester.pumpAndSettle();
      expect(read.places, [_food, null]);
      expect(picked.places, [_food, null]);
      expect(shareBarParts(tester), hasLength(2));
      expect(_alphas(tester), everyElement(1));
      expect(_card, findsNothing);
    });

    testWidgets('a loading or an empty bar is no stop and takes no pointer', (
      tester,
    ) async {
      final heard = _Heard();
      for (final (shares, loading) in [
        (_shares, true),
        (const <StratumShare>[], false),
      ]) {
        var taps = 0;
        await tester.pumpWidget(
          _app(
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => taps++,
              child: _bar(
                shares: shares,
                loading: loading,
                onHeard: heard.call,
                onPicked: heard.call,
              ),
            ),
          ),
        );
        await tester.tapAt(_over(tester, 1));
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.home);
        await tester.pump();
        expect(taps, 1);
        expect(heard.places, isEmpty);
        expect(focusRingAlpha(tester, _subject), 0);
        expect(chartReaderNode(tester), isNull);
      }
    });

    testWidgets('with no selection callback a tap reads the part and reaches '
        "the app's own parent; with one the bar keeps it", (tester) async {
      var taps = 0;
      final heard = _Heard();
      Widget host(ValueChanged<StratumChartHit?>? onPicked) => _app(
        GestureDetector(
          onTap: () => taps++,
          child: _bar(onHeard: heard.call, onPicked: onPicked),
        ),
      );
      await tester.pumpWidget(host(null));
      await _tapAt(tester, _over(tester, 1));
      expect(taps, 1);
      expect(heard.places, [_food]);
      expect(_reaches(tester), everyElement((0.0, 0.0)));

      await tester.pumpWidget(host((_) {}));
      await _tapAt(tester, _over(tester, 1));
      expect(taps, 1);
    });
  });

  testWidgets('pointer and drag: a tap reads what a sideways drag does', (
    tester,
  ) async {
    final heard = _Heard();
    await tester.pumpWidget(_app(_bar(onHeard: heard.call)));
    await _tapAt(tester, _over(tester, 2));
    expect(heard.places, [_travel]);
    expect(_alphas(tester), _isLit(2));
  });

  testWidgets('mouse cursor: a bar that can be picked shows the clickable '
      'cursor, one that only reads the arrow', (tester) async {
    MouseCursor? cursor() =>
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1);
    await tester.pumpWidget(_app(_bar(onPicked: (_) {})));
    final mouse = await _mouse(tester);
    await _rest(tester, mouse, _over(tester, 1));
    MouseCursor given() => tester
        .widget<MouseRegion>(
          find
              .descendant(
                of: find.byType(ChartReadLayer),
                matching: find.byType(MouseRegion),
              )
              .first,
        )
        .cursor;
    expect(given(), WidgetStateMouseCursor.adaptiveClickable);
    expect(
      cursor(),
      WidgetStateMouseCursor.adaptiveClickable.resolve(const {}),
    );
    await tester.pumpWidget(_app(_bar()));
    await _rest(tester, mouse, _over(tester, 2));
    expect(given(), SystemMouseCursors.basic);
    expect(cursor(), SystemMouseCursors.basic);
  });

  testWidgets('contrast and labels: every part that can be picked has a '
      'label', (tester) async {
    await tester.pumpWidget(_app(_bar(onPicked: (_) {})));
    for (final label in chartReadingPoints(tester)) {
      final node = tester.getSemantics(find.bySemanticsLabel(label));
      expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    }
    expect(chartReadingPoints(tester), hasLength(_shares.length));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  });

  testWidgets('color-only meaning: under high contrast a selected part is '
      'taller, and the card names it', (tester) async {
    await tester.pumpWidget(
      _app(
        _bar(controller: _controller(selected: _food)),
        isHighContrast: true,
      ),
    );
    await tester.pumpAndSettle();
    expect(_reaches(tester), [(0.0, 0.0), (2.0, 2.0), (0.0, 0.0)]);
    expect(_texts(tester), ['Food', '7,200']);
  });

  testWidgets('contrast in every theme: a faded part keeps the opacity of the '
      'design, under 3 to 1 for the palest color', (tester) async {
    final themes = {
      'light': defaultThemeSet.light,
      'dark': defaultThemeSet.dark!,
      'high-contrast light': defaultThemeSet.highContrastLight!,
      'high-contrast dark': defaultThemeSet.highContrastDark!,
    };
    const palest = {
      'light': 1.52,
      'dark': 1.94,
      'high-contrast light': 1.52,
      'high-contrast dark': 1.94,
    };
    final measured = <String, double>{};
    for (final MapEntry(key: name, value: theme) in themes.entries) {
      final page = theme.color.background.defaults.normal;
      final ratios = <double>[];
      for (final color in ColorEnum.values) {
        await tester.pumpWidget(
          _app(
            _bar(
              shares: [
                StratumShare(label: 'A', value: 1, color: color),
                StratumShare(label: 'B', value: 1, color: color),
              ],
              controller: _controller(selected: _food),
            ),
            theme: theme,
          ),
        );
        await tester.pumpAndSettle();
        final (_, faded) = shareBarParts(tester).first;
        ratios.add(contrastRatio(Color.alphaBlend(faded, page), page));
      }
      measured[name] = ratios.reduce((a, b) => a < b ? a : b);
    }
    expect(measured, {
      for (final MapEntry(key: name, value: ratio) in palest.entries)
        name: closeTo(ratio, 0.01),
    });
  });
}
