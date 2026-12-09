import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/list_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/scrollbar.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../fakes/fake_stratum_theme.dart';

const _viewport = 200.0;
const _itemCount = 20;
const _itemExtent = 50.0;

/// The scroll view the scrollbar decorates: 1000 px of content in a 200 px
/// viewport, or [fits] items that all fit.
Widget _scrollbar(
  ScrollController controller, {
  StratumScrollbarLook? look,
  StratumScrollbarStyle? customStyle,
  double? customWidth,
  double? customHeight,
  bool fits = false,
  Axis axis = Axis.vertical,
  bool reverse = false,
  ScrollPhysics? physics,
}) {
  final list = ListView(
    controller: controller,
    scrollDirection: axis,
    reverse: reverse,
    physics: physics,
    children: [
      for (var i = 0; i < (fits ? 2 : _itemCount); i++)
        SizedBox(
          width: axis == Axis.horizontal ? _itemExtent : null,
          height: axis == Axis.vertical ? _itemExtent : null,
        ),
    ],
  );
  return SizedBox(
    width: _viewport,
    height: _viewport,
    child: look == null
        ? StratumScrollbar(
            controller: controller,
            customWidth: customWidth,
            customHeight: customHeight,
            customStyle: customStyle,
            child: list,
          )
        : StratumScrollbar(
            controller: controller,
            look: look,
            customWidth: customWidth,
            customHeight: customHeight,
            customStyle: customStyle,
            child: list,
          ),
  );
}

/// The foreground painter of the scrollbar, whose canvas holds the thumb.
final Finder _bar = find
    .byWidgetPredicate(
      (widget) =>
          widget is CustomPaint && widget.foregroundPainter is ScrollbarPainter,
    )
    .first;

/// The thumb the scrollbar paints now, in the painter's own coordinates, or
/// null when it paints none; [bar] picks the painter, else the first.
({RRect rrect, Color color})? _thumb(WidgetTester tester, {Finder? bar}) {
  RRect? rrect;
  Color? color;
  final pattern = paints
    ..something((method, arguments) {
      if (method != #drawRRect) return false;
      rrect = arguments[0] as RRect;
      color = (arguments[1] as Paint).color;
      return true;
    });
  if (!(pattern as Matcher).matches(tester.renderObject(bar ?? _bar), {})) {
    return null;
  }
  return (rrect: rrect!, color: color!);
}

Offset _thumbCenter(WidgetTester tester) =>
    tester.getTopLeft(_bar) + _thumb(tester)!.rrect.center;

/// [controller] under [host], pumped so the painter has read the metrics.
Future<void> _pump(
  WidgetTester tester,
  ScrollController controller, {
  StratumScrollbarLook? look,
  StratumScrollbarStyle? customStyle,
  double? customWidth,
  double? customHeight,
  bool fits = false,
  Axis axis = Axis.vertical,
  bool reverse = false,
  ScrollPhysics? physics,
  Widget Function(Widget child) host = themedHost,
}) async {
  await tester.pumpWidget(
    host(
      _scrollbar(
        controller,
        look: look,
        customStyle: customStyle,
        customWidth: customWidth,
        customHeight: customHeight,
        fits: fits,
        axis: axis,
        reverse: reverse,
        physics: physics,
      ),
    ),
  );
  await tester.pump();
}

ScrollController _controller() {
  final controller = ScrollController();
  addTearDown(controller.dispose);
  return controller;
}

Future<TestGesture> _mouse(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  return mouse;
}

/// [child] in a left-to-right host.
Widget _ltrHost(Widget child) => themedHost(child);

/// [child] in a right-to-left host.
Widget _rtlHost(Widget child) =>
    themedHost(child, textDirection: TextDirection.rtl);

/// [child] under the package default's high-contrast light theme.
Widget _highContrastHost(Widget child) => StratumThemeApplication(
  themes: defaultThemeSet,
  themeMode: ThemeMode.light,
  highContrast: StratumHighContrastMode.on,
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Center(child: child),
  ),
);

/// A focusable Stratum list of the same content, sized as the viewport, with
/// a scrollbar of [look] when [look] is not null.
Widget _focusableList(
  ScrollController controller, {
  StratumScrollbarLook? look,
}) {
  final list = ListViewLayout.builder(
    controller: controller,
    focusable: true,
    showScrollbar: false,
    itemCount: _itemCount,
    itemBuilder: (context, index) => const SizedBox(height: _itemExtent),
  );
  return SizedBox(
    width: _viewport,
    height: _viewport,
    child: look == null
        ? list
        : StratumScrollbar(controller: controller, look: look, child: list),
  );
}

int _semanticsNodes(WidgetTester tester) {
  var count = 0;
  void visit(SemanticsNode node) {
    count++;
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  final root = tester.binding.renderViews.single.owner!.semanticsOwner!;
  visit(root.rootSemanticsNode!);
  return count;
}

void main() {
  group('StratumScrollbar', () {
    testWidgets(
      'a scrollbar with no look draws the custom thumb on every platform',
      (tester) async {
        final controller = _controller();
        await _pump(tester, controller);
        final thumb = _thumb(tester)!.rrect;
        expect(
          thumb.width,
          StratumScrollbarMetrics.of(StratumScrollbarLook.custom)
              .thumbThickness,
        );
        expect(
          thumb.tlRadiusX,
          StratumScrollbarMetrics.of(StratumScrollbarLook.custom).thumbRadius,
        );
      },
      variant: TargetPlatformVariant.all(),
    );

    testWidgets('the macOS and Windows looks draw only when passed', (
      tester,
    ) async {
      final controller = _controller();
      for (final look in [
        StratumScrollbarLook.macOs,
        StratumScrollbarLook.windows,
      ]) {
        await _pump(tester, controller, look: look);
        expect(
          _thumb(tester)!.rrect.width,
          StratumScrollbarMetrics.of(look).thumbThickness,
        );
      }
    });

    testWidgets(
      'overflowing content keeps its thumb with no fade after five seconds',
      (tester) async {
        final controller = _controller();
        await _pump(tester, controller);
        await tester.pump(const Duration(seconds: 5));
        expect(
          _thumb(tester)!.color,
          isSameColorAs(fakeTheme.color.misc.scrollbar),
        );
      },
    );

    testWidgets('content that fits paints no thumb and no track', (
      tester,
    ) async {
      final controller = _controller();
      await _pump(tester, controller, fits: true);
      expect(
        _bar,
        paints..everything(
          (method, arguments) =>
              !const {#drawRect, #drawRRect, #drawLine}.contains(method),
        ),
      );
    });

    testWidgets(
      'hovering the thumb darkens and thickens it, dragging darkens more',
      (tester) async {
        final controller = _controller();
        await _pump(tester, controller);
        final rest = _thumb(tester)!;
        final mouse = await _mouse(tester);
        await mouse.moveTo(_thumbCenter(tester));
        await tester.pumpAndSettle();
        final hovered = _thumb(tester)!;
        expect(hovered.rrect.width, greaterThan(rest.rrect.width));
        expect(hovered.color.a, greaterThan(rest.color.a));
        await mouse.down(_thumbCenter(tester));
        await mouse.moveBy(const Offset(0, 20));
        await tester.pumpAndSettle();
        expect(_thumb(tester)!.color.a, greaterThan(hovered.color.a));
        await mouse.up();
      },
    );

    testWidgets('pressing the track below the thumb scrolls one viewport', (
      tester,
    ) async {
      final controller = _controller();
      await _pump(tester, controller);
      final barBox = tester.getRect(_bar);
      await tester.tapAt(Offset(barBox.right - 4, barBox.top + 150));
      await tester.pumpAndSettle();
      expect(controller.offset, _viewport);
      await tester.tapAt(Offset(barBox.right - 4, barBox.top + 10));
      await tester.pumpAndSettle();
      expect(controller.offset, 0);
    });

    testWidgets('customWidth sets the bar thickness and the thumb follows', (
      tester,
    ) async {
      final controller = _controller();
      await _pump(tester, controller, customWidth: 12);
      expect(_thumb(tester)!.rrect.width, 8);
    });

    testWidgets('customHeight shortens the bar along the scroll axis', (
      tester,
    ) async {
      final controller = _controller();
      await _pump(tester, controller, customHeight: 120);
      controller.jumpTo(controller.position.maxScrollExtent);
      await tester.pump();
      expect(_thumb(tester)!.rrect.bottom, lessThanOrEqualTo(120));
    });

    testWidgets('a cancelled thumb drag returns the thumb to its hover look', (
      tester,
    ) async {
      final controller = _controller();
      await _pump(tester, controller);
      final mouse = await _mouse(tester);
      await mouse.moveTo(_thumbCenter(tester));
      await tester.pumpAndSettle();
      final hovered = _thumb(tester)!.color.a;
      await mouse.down(_thumbCenter(tester));
      await mouse.moveBy(const Offset(0, 20));
      await tester.pumpAndSettle();
      expect(_thumb(tester)!.color.a, greaterThan(hovered));
      await mouse.cancel();
      await tester.pumpAndSettle();
      expect(_thumb(tester)!.color.a, moreOrLessEquals(hovered));
    });

    testWidgets(
      'a pointer resting on the empty track keeps the thumb at rest',
      (tester) async {
        final controller = _controller();
        await _pump(tester, controller);
        final rest = _thumb(tester)!;
        final box = tester.getRect(_bar);
        final mouse = await _mouse(tester);
        await mouse.moveTo(Offset(box.right - 1, box.top + 150));
        await tester.pumpAndSettle();
        expect(_thumb(tester)!.rrect.width, rest.rrect.width);
        expect(_thumb(tester)!.color.a, rest.color.a);
      },
    );

    testWidgets('a track press on a reversed bar scrolls toward the press', (
      tester,
    ) async {
      final controller = _controller();
      await _pump(tester, controller, reverse: true);
      final box = tester.getRect(_bar);
      await tester.tapAt(Offset(box.right - 4, box.top + 10));
      await tester.pumpAndSettle();
      expect(controller.offset, _viewport);
      await tester.tapAt(Offset(box.right - 4, box.bottom - 10));
      await tester.pumpAndSettle();
      expect(controller.offset, 0);
    });

    for (final rtl in [false, true]) {
      final text = rtl ? 'right-to-left' : 'left-to-right';
      final host = rtl ? _rtlHost : _ltrHost;

      testWidgets(
        'a track press on a horizontal bar pages one viewport, $text',
        (tester) async {
          final controller = _controller();
          await _pump(tester, controller, axis: Axis.horizontal, host: host);
          final box = tester.getRect(_bar);
          final y = box.bottom - 4;
          await tester.tapAt(Offset(rtl ? box.left + 30 : box.right - 30, y));
          await tester.pumpAndSettle();
          expect(controller.offset, _viewport);
          await tester.tapAt(Offset(rtl ? box.right - 10 : box.left + 10, y));
          await tester.pumpAndSettle();
          expect(controller.offset, 0);
        },
      );

      testWidgets('Windows arrows on a horizontal bar keep their side, $text', (
        tester,
      ) async {
        final controller = _controller();
        await _pump(
          tester,
          controller,
          look: StratumScrollbarLook.windows,
          axis: Axis.horizontal,
          host: host,
        );
        final box = tester.getRect(_bar);
        final left = Offset(box.left + 9, box.bottom - 8);
        final right = Offset(box.right - 9, box.bottom - 8);
        final step = StratumScrollbarMetrics.of(StratumScrollbarLook.windows)
            .arrowStep;
        await tester.tapAt(rtl ? left : right);
        await tester.pump();
        expect(controller.offset, step);
        await tester.tapAt(rtl ? right : left);
        await tester.pump();
        expect(controller.offset, 0);
      });

      testWidgets(
        'customHeight shortens a horizontal bar from its start, $text',
        (tester) async {
          final controller = _controller();
          await _pump(
            tester,
            controller,
            customHeight: 120,
            axis: Axis.horizontal,
            host: host,
          );
          controller.jumpTo(controller.position.maxScrollExtent);
          await tester.pump();
          final thumb = _thumb(tester)!.rrect;
          if (rtl) {
            expect(thumb.left, greaterThanOrEqualTo(_viewport - 120));
          } else {
            expect(thumb.right, lessThanOrEqualTo(120));
          }
        },
      );
    }

    testWidgets(
      'a null controller on desktop draws nothing and raises nothing when the '
      'scroll view reads no primary controller',
      (tester) async {
        await tester.pumpWidget(
          themedHost(
            SizedBox(
              width: _viewport,
              height: _viewport,
              child: StratumScrollbar(
                child: ListView(
                  children: [
                    for (var i = 0; i < _itemCount; i++)
                      const SizedBox(height: _itemExtent),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(_thumb(tester), isNull);
      },
      variant: TargetPlatformVariant.desktop(),
    );

    testWidgets(
      'a null controller on desktop reads the primary controller when one '
      'exists',
      (tester) async {
        final controller = _controller();
        await tester.pumpWidget(
          themedHost(
            PrimaryScrollController(
              controller: controller,
              child: SizedBox(
                width: _viewport,
                height: _viewport,
                child: StratumScrollbar(
                  child: ListView(
                    primary: true,
                    children: [
                      for (var i = 0; i < _itemCount; i++)
                        const SizedBox(height: _itemExtent),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(_thumb(tester), isNotNull);
      },
      variant: TargetPlatformVariant.desktop(),
    );

    for (final sharesPrimary in [false, true]) {
      final other = sharesPrimary
          ? 'another scroll view holds the primary controller'
          : 'no scroll view holds the primary controller';
      testWidgets(
        'a null controller under a route draws nothing and raises nothing '
        'when the scroll view uses its own controller and $other',
        (tester) async {
          final own = _controller();
          await tester.pumpWidget(
            themedHost(
              SizedBox(
                width: _viewport,
                height: _viewport,
                child: Navigator(
                  onGenerateRoute: (_) => PageRouteBuilder<void>(
                    pageBuilder: (context, _, _) => Column(
                      children: [
                        if (sharesPrimary)
                          SizedBox(
                            height: 40,
                            child: ListView(
                              primary: true,
                              children: [
                                for (var i = 0; i < _itemCount; i++)
                                  const SizedBox(height: _itemExtent),
                              ],
                            ),
                          ),
                        Expanded(
                          child: StratumScrollbar(
                            child: ListView(
                              controller: own,
                              children: [
                                for (var i = 0; i < _itemCount; i++)
                                  const SizedBox(height: _itemExtent),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pump();
          own.jumpTo(100);
          await tester.pump();
          expect(tester.takeException(), isNull);
          expect(
            _thumb(
              tester,
              bar: find
                  .descendant(
                    of: find.byType(StratumScrollbar),
                    matching: find.byWidgetPredicate(
                      (widget) =>
                          widget is CustomPaint &&
                          widget.foregroundPainter is ScrollbarPainter,
                    ),
                  )
                  .first,
            ),
            isNull,
          );
        },
        variant: TargetPlatformVariant.desktop(),
      );
    }

    testWidgets(
      'a null controller on mobile draws nothing and raises nothing when the '
      'primary controller holds two scroll views',
      (tester) async {
        Widget list() => ListView(
          children: [
            for (var i = 0; i < _itemCount; i++)
              const SizedBox(height: _itemExtent),
          ],
        );
        await tester.pumpWidget(
          themedHost(
            SizedBox(
              width: _viewport,
              height: _viewport,
              child: Navigator(
                onGenerateRoute: (_) => PageRouteBuilder<void>(
                  pageBuilder: (context, _, _) => Column(
                    children: [
                      SizedBox(height: 40, child: list()),
                      Expanded(child: StratumScrollbar(child: list())),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(
          _thumb(
            tester,
            bar: find
                .descendant(
                  of: find.byType(StratumScrollbar),
                  matching: find.byWidgetPredicate(
                    (widget) =>
                        widget is CustomPaint &&
                        widget.foregroundPainter is ScrollbarPainter,
                  ),
                )
                .first,
          ),
          isNull,
        );
      },
      variant: TargetPlatformVariant.mobile(),
    );

    testWidgets(
      'Windows arrows on a shortened right-to-left horizontal bar sit at the '
      'ends of the track',
      (tester) async {
        final controller = _controller();
        await _pump(
          tester,
          controller,
          look: StratumScrollbarLook.windows,
          customHeight: 120,
          axis: Axis.horizontal,
          host: _rtlHost,
        );
        final box = tester.getRect(_bar);
        final step = StratumScrollbarMetrics.of(StratumScrollbarLook.windows)
            .arrowStep;
        await tester.tapAt(Offset(box.left + 80 + 9, box.bottom - 8));
        await tester.pump();
        expect(controller.offset, step);
        await tester.tapAt(Offset(box.right - 9, box.bottom - 8));
        await tester.pump();
        expect(controller.offset, 0);
      },
    );

    testWidgets('an arrow press scrolls nothing when the view refuses input', (
      tester,
    ) async {
      final controller = _controller();
      await _pump(
        tester,
        controller,
        look: StratumScrollbarLook.windows,
        physics: const NeverScrollableScrollPhysics(),
      );
      final box = tester.getRect(_bar);
      await tester.tapAt(Offset(box.right - 8, box.bottom - 9));
      await tester.pump();
      expect(controller.offset, 0);
    });

    testWidgets('content that comes to fit mid-drag ends the drag look', (
      tester,
    ) async {
      final controller = _controller();
      await _pump(tester, controller);
      final mouse = await _mouse(tester);
      await mouse.moveTo(_thumbCenter(tester));
      await mouse.down(_thumbCenter(tester));
      await mouse.moveBy(const Offset(0, 20));
      await tester.pumpAndSettle();
      final dragged = _thumb(tester)!.color.a;
      await _pump(tester, controller, fits: true);
      await mouse.up();
      await _pump(tester, controller);
      await tester.pumpAndSettle();
      expect(_thumb(tester)!.color.a, lessThan(dragged));
    });

    group('Windows arrow buttons', () {
      final step = StratumScrollbarMetrics.of(StratumScrollbarLook.windows)
          .arrowStep;
      final delay = StratumScrollbarMetrics.of(StratumScrollbarLook.windows)
          .arrowRepeatDelay;
      final interval = StratumScrollbarMetrics.of(StratumScrollbarLook.windows)
          .arrowRepeatInterval;

      Offset bottomArrow(WidgetTester tester) {
        final rect = tester.getRect(_bar);
        return Offset(rect.right - 8, rect.bottom - 9);
      }

      Offset topArrow(WidgetTester tester) {
        final rect = tester.getRect(_bar);
        return Offset(rect.right - 8, rect.top + 9);
      }

      testWidgets('one press scrolls one step toward the arrow', (
        tester,
      ) async {
        final controller = _controller();
        await _pump(tester, controller, look: StratumScrollbarLook.windows);
        await tester.tapAt(bottomArrow(tester));
        await tester.pump();
        expect(controller.offset, step);
        await tester.tapAt(topArrow(tester));
        await tester.pump();
        expect(controller.offset, 0);
      });

      testWidgets('holding repeats the step until release', (tester) async {
        final controller = _controller();
        await _pump(tester, controller, look: StratumScrollbarLook.windows);
        final hold = await tester.startGesture(bottomArrow(tester));
        await tester.pump();
        expect(controller.offset, step);
        await tester.pump(delay + interval * 3);
        expect(controller.offset, step * 5);
        await hold.up();
        final released = controller.offset;
        await tester.pump(interval * 10);
        expect(controller.offset, released);
      });

      testWidgets('a look changed in place gains its arrows', (tester) async {
        final controller = _controller();
        await _pump(tester, controller);
        await _pump(tester, controller, look: StratumScrollbarLook.windows);
        await tester.tapAt(bottomArrow(tester));
        await tester.pump();
        expect(controller.offset, step);
      });

      testWidgets('content that starts to overflow keeps the scroll view', (
        tester,
      ) async {
        final controller = _controller();
        await _pump(
          tester,
          controller,
          look: StratumScrollbarLook.windows,
          fits: true,
        );
        final before = tester.state<ScrollableState>(find.byType(Scrollable));
        await _pump(tester, controller, look: StratumScrollbarLook.windows);
        expect(
          tester.state<ScrollableState>(find.byType(Scrollable)),
          same(before),
        );
      });
    });

    group('accessibility gate', () {
      testWidgets(
        'contrast and labels: the Windows arrows add no unlabeled tap target',
        (tester) async {
          final handle = tester.ensureSemantics();
          final controller = _controller();
          await _pump(tester, controller, look: StratumScrollbarLook.windows);
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          handle.dispose();
        },
      );

      for (final look in StratumScrollbarLook.values) {
        final name = look.name;
        testWidgets(
          'keyboard and focus: the $name bar adds no Tab stop, keys work',
          (tester) async {
            final controller = _controller();
            Widget app(StratumScrollbarLook? look) => MaterialApp(
              home: Material(
                child: themedHost(_focusableList(controller, look: look)),
              ),
            );
            await tester.pumpWidget(app(null));
            await tester.pump();
            final stops = tester
                .binding
                .focusManager
                .rootScope
                .traversalDescendants
                .length;
            await tester.pumpWidget(app(look));
            await tester.pump();
            expect(
              tester.binding.focusManager.rootScope.traversalDescendants.length,
              stops,
            );
            await tester.sendKeyEvent(LogicalKeyboardKey.tab);
            await tester.pump();
            await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
            await tester.pumpAndSettle();
            expect(controller.offset, greaterThan(0));
            await tester.sendKeyEvent(LogicalKeyboardKey.end);
            await tester.pumpAndSettle();
            expect(controller.offset, controller.position.maxScrollExtent);
          },
        );
      }

      for (final (source, app, platform) in [
        ('no', false, false),
        ('app', true, false),
        ('platform', false, true),
      ]) {
        final reduced = app || platform;
        final result = reduced ? 'lands in one frame' : 'still grows';
        testWidgets(
          'reduced motion: with $source reduced motion hover $result',
          (tester) async {
            if (platform) {
              tester.platformDispatcher.accessibilityFeaturesTestValue =
                  const FakeAccessibilityFeatures(reduceMotion: true);
              addTearDown(
                tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
              );
            }
            final controller = _controller();
            final mouse = await _mouse(tester);
            Widget host() => MediaQuery(
              data: MediaQueryData(disableAnimations: app),
              child: themedHost(_scrollbar(controller)),
            );
            Future<double> hoverThickness({required bool settle}) async {
              await tester.pumpWidget(host());
              await tester.pump();
              await mouse.moveTo(_thumbCenter(tester));
              settle ? await tester.pumpAndSettle() : await tester.pump();
              return _thumb(tester)!.rrect.width;
            }

            final target = await hoverThickness(settle: true);
            await tester.pumpWidget(const SizedBox.shrink());
            final oneFrame = await hoverThickness(settle: false);
            final settled = moreOrLessEquals(target);
            expect(oneFrame, reduced ? settled : isNot(settled));
          },
        );
      }

      testWidgets('text scale: twice the text size leaves the thumb as drawn', (
        tester,
      ) async {
        final controller = _controller();
        Widget host(double scale) => MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: themedHost(_scrollbar(controller)),
        );
        await tester.pumpWidget(host(1));
        await tester.pump();
        final rest = _thumb(tester)!.rrect;
        await tester.pumpWidget(host(2));
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(_thumb(tester)!.rrect, rest);
      });

      testWidgets(
        'target size: a thumb under 24 px has the track press as its path',
        (tester) async {
          final controller = _controller();
          await _pump(tester, controller);
          expect(_thumb(tester)!.rrect.width, lessThan(24));
          final barBox = tester.getRect(_bar);
          await tester.tapAt(Offset(barBox.right - 4, barBox.top + 150));
          await tester.pumpAndSettle();
          expect(controller.offset, greaterThan(0));
        },
      );

      for (final look in StratumScrollbarLook.values) {
        final name = look.name;
        testWidgets(
          "screen reader: the scroll view's nodes read unchanged under $name",
          (tester) async {
            final handle = tester.ensureSemantics();
            final controller = _controller();
            await tester.pumpWidget(
              themedHost(
                SizedBox(
                  width: _viewport,
                  height: _viewport,
                  child: ListView(
                    controller: controller,
                    children: [
                      for (var i = 0; i < _itemCount; i++)
                        const SizedBox(height: _itemExtent),
                    ],
                  ),
                ),
              ),
            );
            await tester.pump();
            final without = _semanticsNodes(tester);
            await _pump(tester, controller, look: look);
            await tester.pump();
            expect(_semanticsNodes(tester), without);
            handle.dispose();
          },
        );
      }

      testWidgets(
        'contrast in every theme: exception, a custom color replaces the token',
        (tester) async {
          final controller = _controller();
          const accessible = Color(0xFF000000);
          await _pump(
            tester,
            controller,
            customStyle: const StratumScrollbarStyle(thumbColor: accessible),
          );
          expect(_thumb(tester)!.color, isSameColorAs(accessible));
        },
      );

      testWidgets(
        'color-only meaning: hover grows the thumb under high contrast',
        (tester) async {
          final controller = _controller();
          await _pump(tester, controller, host: _highContrastHost);
          final rest = _thumb(tester)!.rrect.width;
          final mouse = await _mouse(tester);
          await mouse.moveTo(_thumbCenter(tester));
          await tester.pumpAndSettle();
          expect(_thumb(tester)!.rrect.width, greaterThan(rest));
        },
      );

      testWidgets('pointer and drag: a track press scrolls with no drag', (
        tester,
      ) async {
        final controller = _controller();
        await _pump(tester, controller);
        final barBox = tester.getRect(_bar);
        await tester.tapAt(Offset(barBox.right - 4, barBox.top + 150));
        await tester.pumpAndSettle();
        expect(controller.offset, _viewport);
      });

      testWidgets(
        'theme look: the thumb color follows the theme without a custom style',
        (tester) async {
          final controller = _controller();
          await _pump(
            tester,
            controller,
            host: (child) => themedHost(child, theme: defaultThemeSet.light),
          );
          final light = _thumb(tester)!.color;
          await _pump(
            tester,
            controller,
            host: (child) => themedHost(child, theme: defaultThemeSet.dark),
          );
          expect(_thumb(tester)!.color, isNot(isSameColorAs(light)));
        },
      );

      testWidgets(
        'custom style: one field shows and a second keeps the theme default',
        (tester) async {
          final controller = _controller();
          const thumbColor = Color(0xFF123456);
          await _pump(
            tester,
            controller,
            customStyle: const StratumScrollbarStyle(thumbColor: thumbColor),
          );
          final thumb = _thumb(tester)!;
          expect(thumb.color, isSameColorAs(thumbColor));
          expect(
            thumb.rrect.tlRadiusX,
            StratumScrollbarMetrics.of(StratumScrollbarLook.custom).thumbRadius,
          );
        },
      );
    });
  });
}
