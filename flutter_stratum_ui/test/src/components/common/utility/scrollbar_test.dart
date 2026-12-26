import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/list_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/scrollbar.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../fakes/fake_stratum_theme.dart';
import '../fakes/windows_arrow_finder.dart';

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
  VoidCallback? onItemTap,
  Key? listKey,
}) {
  final list = ListView(
    key: listKey,
    controller: controller,
    scrollDirection: axis,
    reverse: reverse,
    physics: physics,
    children: [
      for (var i = 0; i < (fits ? 2 : _itemCount); i++)
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onItemTap,
          child: SizedBox(
            width: axis == Axis.horizontal ? _itemExtent : null,
            height: axis == Axis.vertical ? _itemExtent : null,
          ),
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

/// The thumb the scrollbar paints with some opacity, or null when it paints
/// none or paints it fully transparent.
({RRect rrect, Color color})? _shownThumb(WidgetTester tester) {
  final thumb = _thumb(tester);
  return thumb != null && thumb.color.a > 0 ? thumb : null;
}

/// The colors of every [method] call [finder]'s painter makes, each read from
/// the paint at argument [paintAt].
List<Color> _paintedColors(
  WidgetTester tester,
  Finder finder,
  Symbol method,
  int paintAt,
) {
  final colors = <Color>[];
  final pattern = paints
    ..something((name, arguments) {
      if (name == method) colors.add((arguments[paintAt] as Paint).color);
      return false;
    });
  (pattern as Matcher).matches(tester.renderObject(finder), {});
  return colors;
}

/// The track the scrollbar paints now, on the screen, or null when it paints
/// none.
Rect? _track(WidgetTester tester) {
  Rect? track;
  final pattern = paints
    ..something((method, arguments) {
      if (method != #drawRect) return false;
      track = arguments[0] as Rect;
      return true;
    });
  (pattern as Matcher).matches(tester.renderObject(_bar), {});
  return track?.shift(tester.getTopLeft(_bar));
}

/// The two Windows arrow buttons on the screen, top or left first.
List<Rect> _arrowRects(WidgetTester tester) => [
  for (final arrow in windowsArrowPainters.evaluate())
    tester.getRect(find.byElementPredicate((element) => element == arrow)),
]..sort((a, b) => (a.top + a.left).compareTo(b.top + b.left));

/// The first Windows arrow button's painter.
final Finder _arrowButton = windowsArrowPainters.first;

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
  VoidCallback? onItemTap,
  Key? listKey,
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
        onItemTap: onItemTap,
        listKey: listKey,
      ),
    ),
  );
  await tester.pump();
}

/// How long an on-scroll bar stays shown after the scroll stops.
const _hideWait = Duration(milliseconds: 1200);

/// A style that keeps the thumb shown at rest, for tests that read the look.
const _always = StratumScrollbarStyle(
  visibility: StratumScrollbarVisibility.always,
);

/// Scrolls [controller] away and back so a default bar shows, then lets the
/// fade in finish, leaving the bar inside its wait before hiding.
Future<void> _wake(WidgetTester tester, ScrollController controller) async {
  controller.jumpTo(1);
  await tester.pump();
  controller.jumpTo(0);
  await tester.pump();
  await tester.pump(fakeTheme.animation.fast.duration);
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
  StratumScrollbarStyle? customStyle,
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
        : StratumScrollbar(
            controller: controller,
            look: look,
            customStyle: customStyle,
            child: list,
          ),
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
        await _pump(tester, controller, customStyle: _always);
        expect(_shownThumb(tester), isNotNull);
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

    testWidgets('a bar with no mode runs on-scroll: hidden at rest, '
        'shown while scrolling', (tester) async {
      final controller = _controller();
      await _pump(tester, controller);
      expect(_shownThumb(tester), isNull);
      controller.jumpTo(100);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(_shownThumb(tester), isNotNull);
      await tester.pump(_hideWait);
      await tester.pump(fakeTheme.animation.slow.duration);
      expect(_shownThumb(tester), isNull);
    }, variant: TargetPlatformVariant.mobile());

    testWidgets('the macOS and Windows looks draw only when passed', (
      tester,
    ) async {
      final controller = _controller();
      for (final look in [
        StratumScrollbarLook.macOs,
        StratumScrollbarLook.windows,
      ]) {
        await _pump(tester, controller, look: look, customStyle: _always);
        expect(_shownThumb(tester), isNotNull);
        expect(
          _thumb(tester)!.rrect.width,
          StratumScrollbarMetrics.of(look).thumbThickness,
        );
      }
    });

    testWidgets('the default mode hides an idle bar after the wait', (
      tester,
    ) async {
      final controller = _controller();
      await _pump(tester, controller);
      await _wake(tester, controller);
      expect(_shownThumb(tester), isNotNull);
      await tester.pump(_hideWait);
      await tester.pump(fakeTheme.animation.slow.duration);
      expect(_shownThumb(tester), isNull);
    });

    testWidgets('the always mode keeps the thumb at rest after a long idle', (
      tester,
    ) async {
      final controller = _controller();
      await _pump(tester, controller, customStyle: _always);
      await tester.pump(const Duration(seconds: 5));
      expect(
        _thumb(tester)!.color,
        isSameColorAs(fakeTheme.color.misc.scrollbar),
      );
    });

    for (final mode in StratumScrollbarVisibility.values) {
      testWidgets(
        'fitting content paints an empty bar in the ${mode.name} mode',
        (tester) async {
          final controller = _controller();
          await _pump(
            tester,
            controller,
            customStyle: StratumScrollbarStyle(visibility: mode),
            fits: true,
          );
          if (mode == StratumScrollbarVisibility.onScroll) {
            final mouse = await _mouse(tester);
            final box = tester.getRect(_bar);
            await mouse.moveTo(Offset(box.right - 4, box.top + 100));
            await tester.pump();
            await tester.pump(const Duration(seconds: 1));
          }
          expect(
            _bar,
            paints..everything(
              (method, arguments) =>
                  !const {#drawRect, #drawRRect, #drawLine}.contains(method),
            ),
          );
        },
      );
    }

    testWidgets(
      'hovering the thumb darkens and thickens it, dragging darkens more',
      (tester) async {
        final controller = _controller();
        await _pump(tester, controller, customStyle: _always);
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

    for (final (mode, theme, look, hover, drag)
        in <(String, StratumThemeData, StratumScrollbarLook, Color, Color)>[
          (
            'light',
            defaultThemeSet.light,
            StratumScrollbarLook.windows,
            const Color(0xFF919191),
            const Color(0xFF616161),
          ),
          (
            'light',
            defaultThemeSet.light,
            StratumScrollbarLook.macOs,
            const Color(0x6E000000),
            const Color(0x9E000000),
          ),
          (
            'light',
            defaultThemeSet.light,
            StratumScrollbarLook.custom,
            const Color(0x66000000),
            const Color(0x99000000),
          ),
          (
            'dark',
            defaultThemeSet.dark!,
            StratumScrollbarLook.windows,
            const Color(0xFF8E8E8E),
            const Color(0xFFB4B4B4),
          ),
          (
            'dark',
            defaultThemeSet.dark!,
            StratumScrollbarLook.macOs,
            const Color(0xFF909090),
            const Color(0xFFB5B5B5),
          ),
          (
            'dark',
            defaultThemeSet.dark!,
            StratumScrollbarLook.custom,
            const Color(0x66FFFFFF),
            const Color(0x99FFFFFF),
          ),
        ]) {
      testWidgets(
        'hover and drag strengthen the ${look.name} thumb in $mode mode',
        (tester) async {
          final controller = _controller();
          await _pump(
            tester,
            controller,
            look: look,
            customStyle: _always,
            host: (child) => themedHost(child, theme: theme),
          );
          final mouse = await _mouse(tester);
          await mouse.moveTo(_thumbCenter(tester));
          await tester.pumpAndSettle();
          expect(_thumb(tester)!.color, isSameColorAs(hover));
          await mouse.down(_thumbCenter(tester));
          await mouse.moveBy(const Offset(0, 20));
          await tester.pumpAndSettle();
          expect(_thumb(tester)!.color, isSameColorAs(drag));
          await mouse.up();
        },
      );
    }

    testWidgets('pressing the track below the thumb scrolls one viewport', (
      tester,
    ) async {
      final controller = _controller();
      await _pump(tester, controller);
      await _wake(tester, controller);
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
      await _pump(tester, controller, customWidth: 12, customStyle: _always);
      expect(_shownThumb(tester), isNotNull);
      expect(_thumb(tester)!.rrect.width, 8);
    });

    testWidgets('customHeight shortens the bar along the scroll axis', (
      tester,
    ) async {
      final controller = _controller();
      await _pump(tester, controller, customHeight: 120, customStyle: _always);
      controller.jumpTo(controller.position.maxScrollExtent);
      await tester.pump();
      expect(_thumb(tester)!.rrect.bottom, lessThanOrEqualTo(120));
    });

    testWidgets('a cancelled thumb drag returns the thumb to its hover look', (
      tester,
    ) async {
      final controller = _controller();
      await _pump(tester, controller, customStyle: _always);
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
        await _pump(tester, controller, customStyle: _always);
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
      await _wake(tester, controller);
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
          await _wake(tester, controller);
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
          customStyle: _always,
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
            customStyle: _always,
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
                  customStyle: _always,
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
        expect(_shownThumb(tester), isNotNull);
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
          customStyle: _always,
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

    for (final (name, axis, host) in [
      ('vertical', Axis.vertical, _ltrHost),
      ('horizontal', Axis.horizontal, _ltrHost),
      ('horizontal right-to-left', Axis.horizontal, _rtlHost),
    ]) {
      testWidgets('Windows arrows sit at the ends of the track of a $name '
          'scroll view with padding around it', (tester) async {
        final controller = _controller();
        await tester.pumpWidget(
          host(
            SizedBox.square(
              dimension: _viewport,
              child: StratumScrollbar(
                controller: controller,
                look: StratumScrollbarLook.windows,
                customStyle: _always,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: ListView(
                    controller: controller,
                    scrollDirection: axis,
                    children: const [SizedBox.square(dimension: 1000)],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        final track = _track(tester)!;
        final [first, last] = _arrowRects(tester);
        expect(first.topLeft, track.topLeft);
        expect(last.bottomRight, track.bottomRight);
      });
    }

    for (final (name, axis, host) in [
      ('vertical', Axis.vertical, _ltrHost),
      ('horizontal', Axis.horizontal, _ltrHost),
      ('horizontal right-to-left', Axis.horizontal, _rtlHost),
    ]) {
      testWidgets('a $name track too short for a thumb is split between the '
          'Windows arrows, which still scroll', (tester) async {
        final controller = _controller();
        await _pump(
          tester,
          controller,
          look: StratumScrollbarLook.windows,
          customStyle: _always,
          customHeight: 32,
          axis: axis,
          host: host,
        );
        await tester.pump();

        final [first, last] = _arrowRects(tester);
        final (firstSize, lastSize) = axis == Axis.vertical
            ? (first.height, last.height)
            : (first.width, last.width);
        expect((firstSize, lastSize), (16.0, 16.0));
        expect(
          axis == Axis.vertical ? first.bottomLeft : first.topRight,
          last.topLeft,
        );
        expect(_thumb(tester), isNull);

        final rtl = host == _rtlHost;
        await tester.tapAt((rtl ? first : last).center);
        await tester.pump();
        expect(
          controller.offset,
          StratumScrollbarMetrics.of(StratumScrollbarLook.windows).arrowStep,
        );
      });
    }

    testWidgets('a Windows bar draws a thumb from the length that holds its '
        'arrows and the least thumb', (tester) async {
      final controller = _controller();
      Future<void> pumpLength(double length) => _pump(
        tester,
        controller,
        look: StratumScrollbarLook.windows,
        customStyle: _always,
        customHeight: length,
      );
      await pumpLength(53);
      expect(_thumb(tester), isNull);
      expect(_arrowRects(tester).first.height, 26.5);

      await pumpLength(54);
      expect(_thumb(tester)!.rrect.height, 18);
      expect(_arrowRects(tester).first.height, 18);
    });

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
      await _pump(tester, controller, customStyle: _always);
      final mouse = await _mouse(tester);
      await mouse.moveTo(_thumbCenter(tester));
      await mouse.down(_thumbCenter(tester));
      await mouse.moveBy(const Offset(0, 20));
      await tester.pumpAndSettle();
      final dragged = _thumb(tester)!.color.a;
      await _pump(tester, controller, customStyle: _always, fits: true);
      await mouse.up();
      await _pump(tester, controller, customStyle: _always);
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
        await _pump(
          tester,
          controller,
          look: StratumScrollbarLook.windows,
          customStyle: _always,
        );
        await tester.tapAt(bottomArrow(tester));
        await tester.pump();
        expect(controller.offset, step);
        await tester.tapAt(topArrow(tester));
        await tester.pump();
        expect(controller.offset, 0);
      });

      testWidgets('holding repeats the step until release', (tester) async {
        final controller = _controller();
        await _pump(
          tester,
          controller,
          look: StratumScrollbarLook.windows,
          customStyle: _always,
        );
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

      const onScroll = StratumScrollbarStyle(
        visibility: StratumScrollbarVisibility.onScroll,
      );
      const wait = _hideWait;
      final fast = fakeTheme.animation.fast.duration!;
      final slow = fakeTheme.animation.slow.duration!;

      /// The alpha the top arrow's triangle paints with now.
      double arrowAlpha(WidgetTester tester) {
        Color? color;
        final pattern = paints
          ..something((method, arguments) {
            if (method != #drawPath) return false;
            color = (arguments[1] as Paint).color;
            return true;
          });
        (pattern as Matcher).matches(tester.renderObject(_arrowButton), {});
        return color!.a;
      }

      testWidgets('an on-scroll Windows bar hides and shows its arrows with '
          'the bar', (tester) async {
        final controller = _controller();
        await _pump(
          tester,
          controller,
          look: StratumScrollbarLook.windows,
          customStyle: onScroll,
        );
        expect(arrowAlpha(tester), 0);
        controller.jumpTo(100);
        await tester.pump();
        await tester.pump(fast);
        expect(arrowAlpha(tester), 1);
        await tester.pump(wait);
        await tester.pump(slow);
        expect(arrowAlpha(tester), 0);
      });

      testWidgets('hovering a hidden arrow cell reveals the bar and holds it', (
        tester,
      ) async {
        final controller = _controller();
        await _pump(
          tester,
          controller,
          look: StratumScrollbarLook.windows,
          customStyle: onScroll,
        );
        expect(_shownThumb(tester), isNull);
        final mouse = await _mouse(tester);
        await mouse.moveTo(topArrow(tester));
        await tester.pump();
        await tester.pump(fast);
        expect(_shownThumb(tester), isNotNull);
        expect(arrowAlpha(tester), 1);
        await tester.pump(wait * 2);
        await tester.pump(slow);
        expect(_shownThumb(tester), isNotNull);
        await mouse.moveTo(Offset.zero);
        await tester.pump(wait);
        await tester.pump(slow);
        expect(_shownThumb(tester), isNull);
        expect(arrowAlpha(tester), 0);
      });

      testWidgets(
        'arrows that go away under a resting mouse let the bar hide',
        (tester) async {
          final controller = _controller();
          await _pump(
            tester,
            controller,
            look: StratumScrollbarLook.windows,
            customStyle: onScroll,
          );
          final mouse = await _mouse(tester);
          await mouse.moveTo(topArrow(tester));
          await tester.pump();
          await tester.pump(fast);
          expect(arrowAlpha(tester), 1);
          await _pump(
            tester,
            controller,
            look: StratumScrollbarLook.windows,
            customStyle: onScroll,
            fits: true,
          );
          await tester.pump(wait);
          await tester.pump(slow);
          await _pump(
            tester,
            controller,
            look: StratumScrollbarLook.windows,
            customStyle: onScroll,
          );
          expect(_shownThumb(tester), isNull);
          expect(arrowAlpha(tester), 0);
        },
      );

      testWidgets(
        'a pen hovering a hidden arrow cell does not reveal the bar',
        (tester) async {
          final controller = _controller();
          await _pump(
            tester,
            controller,
            look: StratumScrollbarLook.windows,
            customStyle: onScroll,
          );
          final pen = await tester.createGesture(
            kind: PointerDeviceKind.stylus,
          );
          await pen.addPointer(location: Offset.zero);
          addTearDown(pen.removePointer);
          await pen.moveTo(topArrow(tester));
          await tester.pump();
          await tester.pump(fast);
          expect(_shownThumb(tester), isNull);
          expect(arrowAlpha(tester), 0);
        },
      );

      testWidgets('a look changed in place gains its arrows', (tester) async {
        final controller = _controller();
        await _pump(tester, controller);
        await _pump(
          tester,
          controller,
          look: StratumScrollbarLook.windows,
          customStyle: _always,
        );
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

    group('on-scroll mode', () {
      const onScroll = StratumScrollbarStyle(
        visibility: StratumScrollbarVisibility.onScroll,
      );
      const wait = _hideWait;
      const oneMs = Duration(milliseconds: 1);
      final fast = fakeTheme.animation.fast.duration!;
      final slow = fakeTheme.animation.slow.duration!;

      Future<void> pumpOnScroll(
        WidgetTester tester,
        ScrollController controller,
      ) => _pump(tester, controller, customStyle: onScroll);

      /// Lets the fade-in finish after a scroll that just happened.
      Future<void> settleShown(WidgetTester tester) async {
        await tester.pump();
        await tester.pump(fast);
      }

      /// Runs the hide timer, then the fade-out, from [elapsed] after the end
      /// of the scroll.
      Future<void> passWaitAndFade(
        WidgetTester tester, {
        Duration elapsed = Duration.zero,
      }) async {
        await tester.pump(wait - elapsed);
        await tester.pump(slow);
      }

      testWidgets('an on-scroll bar hides at rest', (tester) async {
        final controller = _controller();
        await pumpOnScroll(tester, controller);
        expect(_shownThumb(tester), isNull);
      });

      testWidgets('a scroll shows the bar on the fast level', (tester) async {
        final controller = _controller();
        await pumpOnScroll(tester, controller);
        final drag = await tester.startGesture(
          tester.getCenter(find.byType(ListView)),
        );
        await drag.moveBy(const Offset(0, -60));
        await tester.pump();
        await tester.pump(fast ~/ 2);
        final halfway = _thumb(tester)!.color.a;
        expect(halfway, greaterThan(0));
        await tester.pump(fast);
        expect(
          _thumb(tester)!.color,
          isSameColorAs(fakeTheme.color.misc.scrollbar),
        );
        await drag.up();
      });

      testWidgets('the bar waits, then fades out on the slow level', (
        tester,
      ) async {
        final controller = _controller();
        await pumpOnScroll(tester, controller);
        controller.jumpTo(100);
        await settleShown(tester);
        await tester.pump(wait - fast - oneMs);
        expect(_shownThumb(tester), isNotNull);
        await tester.pump(oneMs);
        await tester.pump(slow ~/ 2);
        final fading = _thumb(tester)!.color.a;
        expect(fading, greaterThan(0));
        expect(fading, lessThan(fakeTheme.color.misc.scrollbar.a));
        await tester.pump(slow);
        expect(_shownThumb(tester), isNull);
      });

      testWidgets(
        'a scroll in the frame the wait expires keeps the bar shown',
        (tester) async {
          final controller = _controller();
          await pumpOnScroll(tester, controller);
          controller.jumpTo(100);
          await settleShown(tester);
          await tester.pump(wait - fast);
          controller.jumpTo(200);
          await tester.pump(fast);
          expect(
            _thumb(tester)!.color,
            isSameColorAs(fakeTheme.color.misc.scrollbar),
          );
        },
      );

      testWidgets(
        'scrolling mid-fade reverses to shown in one frame and waits anew',
        (tester) async {
          final controller = _controller();
          await pumpOnScroll(tester, controller);
          controller.jumpTo(100);
          await settleShown(tester);
          await tester.pump(wait - fast);
          await tester.pump(slow ~/ 2);
          final fading = _thumb(tester)!.color.a;
          expect(fading, greaterThan(0));
          expect(fading, lessThan(fakeTheme.color.misc.scrollbar.a));
          controller.jumpTo(200);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 16));
          expect(_thumb(tester)!.color.a, greaterThan(fading));
          await tester.pump(fast);
          expect(
            _thumb(tester)!.color,
            isSameColorAs(fakeTheme.color.misc.scrollbar),
          );
          await tester.pump(
            wait - fast - oneMs - const Duration(milliseconds: 16),
          );
          expect(_shownThumb(tester), isNotNull);
          await tester.pump(oneMs);
          await tester.pump(slow);
          expect(_shownThumb(tester), isNull);
        },
      );

      for (final (input, scroll)
          in <(String, Future<void> Function(WidgetTester, ScrollController))>[
            ('code', (tester, controller) async => controller.jumpTo(100)),
            (
              'mouse wheel',
              (tester, controller) async {
                await tester.sendEventToBinding(
                  PointerScrollEvent(
                    position: tester.getCenter(find.byType(ListView)),
                    scrollDelta: const Offset(0, 100),
                  ),
                );
              },
            ),
            (
              'track press',
              (tester, controller) async {
                controller.jumpTo(100);
                await settleShown(tester);
                final barBox = tester.getRect(_bar);
                await tester.tapAt(Offset(barBox.right - 4, barBox.top + 150));
              },
            ),
          ]) {
        testWidgets('a $input scroll shows the bar', (tester) async {
          final controller = _controller();
          await pumpOnScroll(tester, controller);
          await scroll(tester, controller);
          await settleShown(tester);
          expect(_shownThumb(tester), isNotNull);
          await tester.pump(wait - fast - oneMs);
          expect(_shownThumb(tester), isNotNull);
          await tester.pump(wait);
          await tester.pump(slow);
          expect(_shownThumb(tester), isNull);
        });
      }

      testWidgets('a Page Down scroll shows the bar', (tester) async {
        final controller = _controller();
        await tester.pumpWidget(
          MaterialApp(
            home: Material(
              child: themedHost(
                _focusableList(
                  controller,
                  look: StratumScrollbarLook.custom,
                  customStyle: onScroll,
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(_shownThumb(tester), isNull);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
        await settleShown(tester);
        expect(controller.offset, greaterThan(0));
        expect(_shownThumb(tester), isNotNull);
      });

      testWidgets('changing the mode in place follows at once', (tester) async {
        final controller = _controller();
        await pumpOnScroll(tester, controller);
        expect(_shownThumb(tester), isNull);
        await _pump(
          tester,
          controller,
          customStyle: const StratumScrollbarStyle(
            visibility: StratumScrollbarVisibility.always,
          ),
        );
        expect(_shownThumb(tester), isNotNull);
        await pumpOnScroll(tester, controller);
        await tester.pump(wait - oneMs);
        expect(_shownThumb(tester), isNotNull);
        await tester.pump(oneMs);
        await tester.pump(slow);
        expect(_shownThumb(tester), isNull);
      });

      testWidgets('unmounting mid-wait leaves no pending timer', (
        tester,
      ) async {
        final controller = _controller();
        await pumpOnScroll(tester, controller);
        controller.jumpTo(100);
        await settleShown(tester);
        await tester.pumpWidget(const SizedBox());
      });

      /// A point on the bar's strip, away from the thumb.
      Offset stripPoint(WidgetTester tester) {
        final box = tester.getRect(_bar);
        return Offset(box.right - 4, box.top + 150);
      }

      testWidgets('hovering a hidden strip reveals the bar and holds it', (
        tester,
      ) async {
        final controller = _controller();
        await pumpOnScroll(tester, controller);
        expect(_shownThumb(tester), isNull);
        final mouse = await _mouse(tester);
        await mouse.moveTo(stripPoint(tester));
        await settleShown(tester);
        expect(_shownThumb(tester), isNotNull);
        await tester.pump(wait * 2);
        await tester.pump(slow);
        expect(_shownThumb(tester), isNotNull);
      });

      for (final (name, axis, host, band)
          in <(String, Axis, Widget Function(Widget), Offset Function(Rect))>[
            (
              'vertical left-to-right',
              Axis.vertical,
              _ltrHost,
              (box) => Offset(box.right - 4, box.top + 100),
            ),
            (
              'vertical right-to-left',
              Axis.vertical,
              _rtlHost,
              (box) => Offset(box.left + 4, box.top + 100),
            ),
            (
              'horizontal left-to-right',
              Axis.horizontal,
              _ltrHost,
              (box) => Offset(box.left + 100, box.bottom - 4),
            ),
            (
              'horizontal right-to-left',
              Axis.horizontal,
              _rtlHost,
              (box) => Offset(box.left + 100, box.bottom - 4),
            ),
          ]) {
        testWidgets('hovering the band of a hidden $name bar reveals it', (
          tester,
        ) async {
          final controller = _controller();
          await _pump(
            tester,
            controller,
            customStyle: onScroll,
            axis: axis,
            host: host,
          );
          expect(_shownThumb(tester), isNull);
          final mouse = await _mouse(tester);
          await mouse.moveTo(band(tester.getRect(_bar)));
          await settleShown(tester);
          expect(_shownThumb(tester), isNotNull);
        });
      }

      testWidgets('hovering the band of a hidden bar with a custom length '
          'reveals it only along that length', (tester) async {
        final controller = _controller();
        await _pump(
          tester,
          controller,
          customStyle: onScroll,
          customHeight: 100,
        );
        final box = tester.getRect(_bar);
        final mouse = await _mouse(tester);
        await mouse.moveTo(Offset(box.right - 4, box.top + 150));
        await settleShown(tester);
        expect(_shownThumb(tester), isNull);
        await mouse.moveTo(Offset(box.right - 4, box.top + 50));
        await settleShown(tester);
        expect(_shownThumb(tester), isNotNull);
      });

      testWidgets('hovering the band of a hidden horizontal bar with a custom '
          'length reveals it only along that length', (tester) async {
        final controller = _controller();
        await _pump(
          tester,
          controller,
          customStyle: onScroll,
          customHeight: 100,
          axis: Axis.horizontal,
        );
        final box = tester.getRect(_bar);
        final mouse = await _mouse(tester);
        await mouse.moveTo(Offset(box.left + 150, box.bottom - 4));
        await settleShown(tester);
        expect(_shownThumb(tester), isNull);
        await mouse.moveTo(Offset(box.left + 50, box.bottom - 4));
        await settleShown(tester);
        expect(_shownThumb(tester), isNotNull);
      });

      testWidgets('leaving the strip starts the wait', (tester) async {
        final controller = _controller();
        await pumpOnScroll(tester, controller);
        final mouse = await _mouse(tester);
        await mouse.moveTo(stripPoint(tester));
        await settleShown(tester);
        await mouse.moveTo(Offset.zero);
        await tester.pump(wait - oneMs);
        expect(_shownThumb(tester), isNotNull);
        await tester.pump(oneMs);
        await tester.pump(slow);
        expect(_shownThumb(tester), isNull);
      });

      testWidgets('a mouse onto the strip mid-fade reveals the bar and holds '
          'it', (tester) async {
        final controller = _controller();
        await pumpOnScroll(tester, controller);
        controller.jumpTo(100);
        await settleShown(tester);
        await tester.pump(wait - fast);
        await tester.pump(slow ~/ 2);
        final fading = _thumb(tester)!.color.a;
        expect(fading, greaterThan(0));
        final mouse = await _mouse(tester);
        await mouse.moveTo(stripPoint(tester));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 16));
        expect(_thumb(tester)!.color.a, greaterThan(fading));
        await tester.pump(fast);
        expect(
          _thumb(tester)!.color,
          isSameColorAs(fakeTheme.color.misc.scrollbar),
        );
        await tester.pump(wait * 2);
        await tester.pump(slow);
        expect(
          _thumb(tester)!.color,
          isSameColorAs(fakeTheme.color.misc.scrollbar),
        );
      });

      testWidgets('a thumb drag longer than the wait keeps the bar shown until '
          'release', (tester) async {
        final controller = _controller();
        await pumpOnScroll(tester, controller);
        controller.jumpTo(100);
        await settleShown(tester);
        final mouse = await _mouse(tester);
        await mouse.down(_thumbCenter(tester));
        for (var i = 0; i < 4; i++) {
          await mouse.moveBy(const Offset(0, 10));
          await tester.pump(wait);
        }
        // A wheel notch ends a scroll mid-drag, which starts the wait.
        await tester.sendEventToBinding(
          PointerScrollEvent(
            position: tester.getCenter(find.byType(ListView)),
            scrollDelta: const Offset(0, 10),
          ),
        );
        await tester.pump(wait);
        await tester.pump(slow);
        expect(_shownThumb(tester), isNotNull);
        await mouse.up();
        await mouse.moveTo(Offset.zero);
        await tester.pump(wait);
        await tester.pump(slow);
        expect(_shownThumb(tester), isNull);
      });

      testWidgets('a scroll view replaced mid-scroll still lets the bar hide', (
        tester,
      ) async {
        final controller = _controller();
        await _pump(
          tester,
          controller,
          customStyle: onScroll,
          listKey: const ValueKey('first'),
        );
        final animation = controller.animateTo(
          500,
          duration: const Duration(seconds: 1),
          curve: Curves.linear,
        );
        await tester.pump();
        await tester.pump(fast);
        expect(_shownThumb(tester), isNotNull);
        await _pump(
          tester,
          controller,
          customStyle: onScroll,
          listKey: const ValueKey('second'),
        );
        await tester.pump(wait);
        await tester.pump(slow);
        expect(_shownThumb(tester), isNull);
        await animation;
      });

      testWidgets('a controller swapped mid-drag releases the thumb hold', (
        tester,
      ) async {
        final first = _controller();
        final second = _controller();
        await pumpOnScroll(tester, first);
        first.jumpTo(100);
        await settleShown(tester);
        final mouse = await _mouse(tester);
        await mouse.down(_thumbCenter(tester));
        await mouse.moveBy(const Offset(0, 10));
        await tester.pump();
        await pumpOnScroll(tester, second);
        await mouse.up();
        await mouse.moveTo(Offset.zero);
        await tester.pump(wait);
        await tester.pump(slow);
        expect(_shownThumb(tester), isNull);
      });

      testWidgets('a scroll that ends under a resting pointer keeps the bar '
          'shown', (tester) async {
        final controller = _controller();
        await pumpOnScroll(tester, controller);
        final mouse = await _mouse(tester);
        await mouse.moveTo(stripPoint(tester));
        await settleShown(tester);
        controller.jumpTo(100);
        await tester.pump();
        await tester.pump(wait);
        await tester.pump(slow);
        expect(_shownThumb(tester), isNotNull);
      });

      /// Scrolls to [offset] and waits until the bar has faded out again.
      Future<void> scrollThenHide(
        WidgetTester tester,
        ScrollController controller,
        double offset,
      ) async {
        controller.jumpTo(offset);
        await settleShown(tester);
        await passWaitAndFade(tester, elapsed: fast);
        expect(_shownThumb(tester), isNull);
      }

      testWidgets('a touch tap on a hidden track keeps the offset and reaches '
          'the item beneath', (tester) async {
        final controller = _controller();
        var taps = 0;
        await _pump(
          tester,
          controller,
          customStyle: onScroll,
          onItemTap: () => taps++,
        );
        await tester.tapAt(stripPoint(tester));
        await tester.pump(fast);
        expect(controller.offset, 0);
        expect(taps, 1);
        expect(_shownThumb(tester), isNull);
      });

      testWidgets('a touch drag on a hidden thumb drags the content instead', (
        tester,
      ) async {
        final controller = _controller();
        await pumpOnScroll(tester, controller);
        await scrollThenHide(tester, controller, 200);
        await tester.dragFrom(_thumbCenter(tester), const Offset(0, 50));
        await tester.pump();
        expect(controller.offset, lessThan(200));
      });

      testWidgets('a pen press on a hidden Windows arrow steps nothing and '
          'reaches the item beneath', (tester) async {
        final controller = _controller();
        var taps = 0;
        await _pump(
          tester,
          controller,
          look: StratumScrollbarLook.windows,
          customStyle: onScroll,
          onItemTap: () => taps++,
        );
        final rect = tester.getRect(_bar);
        final pen = await tester.createGesture(kind: PointerDeviceKind.stylus);
        await pen.down(Offset(rect.right - 8, rect.bottom - 9));
        await pen.up();
        await tester.pump(fast);
        expect(controller.offset, 0);
        expect(taps, 1);
      });

      testWidgets('a touch press on a Windows arrow cell takes no step after '
          'the bar has shown and faded', (tester) async {
        final controller = _controller();
        var taps = 0;
        await _pump(
          tester,
          controller,
          look: StratumScrollbarLook.windows,
          customStyle: onScroll,
          onItemTap: () => taps++,
        );
        await scrollThenHide(tester, controller, 100);
        final rect = tester.getRect(_bar);
        await tester.tapAt(Offset(rect.right - 8, rect.bottom - 9));
        await tester.pump(fast);
        expect(controller.offset, 100);
        expect(taps, 1);
      });

      testWidgets('a shown bar takes a touch track tap as before', (
        tester,
      ) async {
        final controller = _controller();
        var taps = 0;
        await _pump(
          tester,
          controller,
          customStyle: onScroll,
          onItemTap: () => taps++,
        );
        controller.jumpTo(100);
        await settleShown(tester);
        await tester.tapAt(stripPoint(tester));
        await tester.pump();
        await tester.pump(fast);
        expect(controller.offset, 100 + _viewport);
        expect(taps, 0);
      });

      testWidgets('a mouse reveals a hidden bar before its press acts', (
        tester,
      ) async {
        final controller = _controller();
        var taps = 0;
        await _pump(
          tester,
          controller,
          customStyle: onScroll,
          onItemTap: () => taps++,
        );
        final mouse = await _mouse(tester);
        await mouse.moveTo(stripPoint(tester));
        await settleShown(tester);
        await mouse.down(stripPoint(tester));
        await mouse.up();
        await tester.pump();
        await tester.pump(fast);
        expect(controller.offset, _viewport);
        expect(taps, 0);
      });
    });

    group('app-wide style', () {
      const onScroll = StratumScrollbarStyle(
        visibility: StratumScrollbarVisibility.onScroll,
      );
      const always = StratumScrollbarStyle(
        visibility: StratumScrollbarVisibility.always,
      );
      const wait = _hideWait;
      final slow = fakeTheme.animation.slow.duration!;

      /// [child] under an app-wide scrollbar style of [appWide].
      Widget appWideHost(StratumScrollbarStyle appWide, Widget child) =>
          themedHost(
            StratumComponentDefaults(
              styles: const {},
              parts: {StratumScrollbar: appWide},
              child: child,
            ),
          );

      testWidgets(
        'the app-wide mode applies to a bar with no mode of its own',
        (tester) async {
          final controller = _controller();
          await _pump(
            tester,
            controller,
            host: (child) => appWideHost(always, child),
          );
          expect(_shownThumb(tester), isNotNull);
        },
      );

      testWidgets("the bar's own mode wins over the app-wide one", (
        tester,
      ) async {
        final controller = _controller();
        await _pump(
          tester,
          controller,
          customStyle: always,
          host: (child) => appWideHost(onScroll, child),
        );
        expect(_shownThumb(tester), isNotNull);
      });

      testWidgets("an app-wide thumb color applies, and the bar's own color "
          'wins', (tester) async {
        final controller = _controller();
        const appColor = Color(0xFF123456);
        const ownColor = Color(0xFF654321);
        const appWide = StratumScrollbarStyle(
          thumbColor: appColor,
          visibility: StratumScrollbarVisibility.always,
        );
        await _pump(
          tester,
          controller,
          host: (child) => appWideHost(appWide, child),
        );
        expect(_thumb(tester)!.color, isSameColorAs(appColor));
        await _pump(
          tester,
          controller,
          customStyle: const StratumScrollbarStyle(thumbColor: ownColor),
          host: (child) => appWideHost(appWide, child),
        );
        expect(_thumb(tester)!.color, isSameColorAs(ownColor));
      });

      for (final look in [
        StratumScrollbarLook.macOs,
        StratumScrollbarLook.windows,
      ]) {
        testWidgets("a bar's own thumb and track colors win on ${look.name}", (
          tester,
        ) async {
          final controller = _controller();
          const thumbColor = Color(0xFF123456);
          const trackColor = Color(0xFF654321);
          await _pump(
            tester,
            controller,
            look: look,
            customStyle: const StratumScrollbarStyle(
              thumbColor: thumbColor,
              trackColor: trackColor,
              visibility: StratumScrollbarVisibility.always,
            ),
          );
          expect(_thumb(tester)!.color, isSameColorAs(thumbColor));
          expect(
            _paintedColors(tester, _bar, #drawRect, 1).single,
            isSameColorAs(trackColor),
          );
        });
      }

      testWidgets('an app-wide mode changed at run time reaches a mounted '
          'bar', (tester) async {
        final controller = _controller();
        await _pump(
          tester,
          controller,
          host: (child) => appWideHost(always, child),
        );
        expect(_shownThumb(tester), isNotNull);
        await _pump(
          tester,
          controller,
          host: (child) => appWideHost(onScroll, child),
        );
        await tester.pump(wait - const Duration(milliseconds: 1));
        expect(_shownThumb(tester), isNotNull);
        await tester.pump(const Duration(milliseconds: 1));
        await tester.pump(slow);
        expect(_shownThumb(tester), isNull);
        await _pump(
          tester,
          controller,
          host: (child) => appWideHost(always, child),
        );
        expect(_shownThumb(tester), isNotNull);
      });

      testWidgets("one bar's own mode leaves its neighbors on the app-wide "
          'mode', (tester) async {
        final plain = _controller();
        final pinned = _controller();
        await tester.pumpWidget(
          appWideHost(
            always,
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _scrollbar(plain),
                _scrollbar(pinned, customStyle: onScroll),
              ],
            ),
          ),
        );
        await tester.pump();
        final bars = find.byWidgetPredicate(
          (widget) =>
              widget is CustomPaint &&
              widget.foregroundPainter is ScrollbarPainter,
        );
        final first = _thumb(tester, bar: bars.at(0));
        final second = _thumb(tester, bar: bars.at(1));
        expect(first != null && first.color.a > 0, isTrue);
        expect(second == null || second.color.a == 0, isTrue);
      });

      double thumbWidth(WidgetTester tester) => _thumb(tester)!.rrect.width;
      double widthOf(StratumScrollbarLook look) =>
          StratumScrollbarMetrics.of(look).thumbThickness;
      StratumScrollbarStyle styled(StratumScrollbarLook look) =>
          StratumScrollbarStyle(
            look: look,
            visibility: StratumScrollbarVisibility.always,
          );

      testWidgets('an app-wide look applies to a bar with none', (
        tester,
      ) async {
        final controller = _controller();
        await _pump(
          tester,
          controller,
          host: (child) =>
              appWideHost(styled(StratumScrollbarLook.macOs), child),
        );
        expect(thumbWidth(tester), widthOf(StratumScrollbarLook.macOs));
      });

      testWidgets("the look of a bar's custom style wins over the app-wide "
          'one', (tester) async {
        final controller = _controller();
        await _pump(
          tester,
          controller,
          customStyle: const StratumScrollbarStyle(
            look: StratumScrollbarLook.windows,
          ),
          host: (child) =>
              appWideHost(styled(StratumScrollbarLook.macOs), child),
        );
        expect(thumbWidth(tester), widthOf(StratumScrollbarLook.windows));
      });

      testWidgets("a bar's own look wins over its custom style and the "
          'app-wide one', (tester) async {
        final controller = _controller();
        await _pump(
          tester,
          controller,
          look: StratumScrollbarLook.custom,
          customStyle: const StratumScrollbarStyle(
            look: StratumScrollbarLook.windows,
          ),
          host: (child) =>
              appWideHost(styled(StratumScrollbarLook.macOs), child),
        );
        expect(thumbWidth(tester), widthOf(StratumScrollbarLook.custom));
      });

      testWidgets(
        'no look at any level draws the custom look on every desktop platform',
        (tester) async {
          final controller = _controller();
          await _pump(
            tester,
            controller,
            host: (child) => appWideHost(always, child),
          );
          expect(thumbWidth(tester), widthOf(StratumScrollbarLook.custom));
          expect(windowsArrowPainters, findsNothing);
        },
        variant: const TargetPlatformVariant({
          TargetPlatform.macOS,
          TargetPlatform.windows,
        }),
      );

      testWidgets('an app-wide look changed at run time reaches a mounted '
          'bar', (tester) async {
        final controller = _controller();
        await _pump(
          tester,
          controller,
          host: (child) =>
              appWideHost(styled(StratumScrollbarLook.macOs), child),
        );
        expect(windowsArrowPainters, findsNothing);
        await _pump(
          tester,
          controller,
          host: (child) =>
              appWideHost(styled(StratumScrollbarLook.windows), child),
        );
        expect(thumbWidth(tester), widthOf(StratumScrollbarLook.windows));
        expect(windowsArrowPainters, findsNWidgets(2));
      });

      testWidgets('a widget style under the scrollbar in the styles map '
          'fails loudly', (tester) async {
        final controller = _controller();
        await tester.pumpWidget(
          themedHost(
            StratumComponentDefaults(
              styles: const {StratumScrollbar: WidgetStyle(width: 300)},
              child: _scrollbar(controller),
            ),
          ),
        );
        expect(tester.takeException(), isA<FlutterError>());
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

      /// The cursor the one mouse shows now.
      MouseCursor cursorNow() =>
          RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1)!;

      /// [child] inside a text-cursor region, as a field is.
      Widget textHost(Widget child) => themedHost(
        MouseRegion(cursor: SystemMouseCursors.text, child: child),
      );

      for (final (target, look, spot)
          in <(String, StratumScrollbarLook, Offset Function(WidgetTester))>[
            ('thumb', StratumScrollbarLook.custom, _thumbCenter),
            (
              'track',
              StratumScrollbarLook.custom,
              (tester) {
                final rect = tester.getRect(_bar);
                return Offset(rect.right - 4, rect.top + 150);
              },
            ),
            (
              'Windows arrow',
              StratumScrollbarLook.windows,
              (tester) {
                final rect = tester.getRect(_bar);
                return Offset(rect.right - 8, rect.bottom - 9);
              },
            ),
          ]) {
        for (final visibility in StratumScrollbarVisibility.values) {
          testWidgets(
            'mouse cursor: a mouse on the $target shows the arrow under '
            '${visibility.name}',
            (tester) async {
              final controller = _controller();
              await _pump(
                tester,
                controller,
                look: look,
                customStyle: StratumScrollbarStyle(visibility: visibility),
                host: textHost,
              );
              if (visibility == StratumScrollbarVisibility.onScroll) {
                await _wake(tester, controller);
              }
              final mouse = await _mouse(tester);
              await mouse.moveTo(spot(tester));
              await tester.pump();
              expect(cursorNow(), SystemMouseCursors.basic);
            },
          );
        }
      }

      testWidgets('keyboard and focus: the bar adds no Tab stop, keys work', (
        tester,
      ) async {
        final controller = _controller();
        Widget app(StratumScrollbarLook? look) => MaterialApp(
          home: Material(
            child: themedHost(_focusableList(controller, look: look)),
          ),
        );
        await tester.pumpWidget(app(null));
        await tester.pump();
        final stops =
            tester.binding.focusManager.rootScope.traversalDescendants.length;
        await tester.pumpWidget(app(StratumScrollbarLook.custom));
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
      });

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
              child: themedHost(_scrollbar(controller, customStyle: _always)),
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

      for (final input in ['hover', 'drag']) {
        testWidgets('reduced motion: a $input thickens the thumb at once while '
            'its color fades', (tester) async {
          final fast = fakeTheme.animation.fast.duration!;
          final controller = _controller();
          await tester.pumpWidget(
            MediaQuery(
              data: const MediaQueryData(disableAnimations: true),
              child: themedHost(_scrollbar(controller, customStyle: _always)),
            ),
          );
          await tester.pump();
          final rest = _thumb(tester)!;
          final gesture = input == 'hover'
              ? await _mouse(tester)
              : await tester.startGesture(_thumbCenter(tester));
          if (input == 'hover') {
            await gesture.moveTo(_thumbCenter(tester));
          } else {
            await gesture.moveBy(const Offset(0, 20));
          }
          await tester.pump();
          final oneFrame = _thumb(tester)!.rrect.width;
          await tester.pump(fast ~/ 2);
          final fading = _thumb(tester)!.color.a;
          await tester.pumpAndSettle();
          final settled = _thumb(tester)!;

          expect(settled.rrect.width, greaterThan(rest.rrect.width));
          expect(oneFrame, settled.rrect.width);
          expect(fading, greaterThan(rest.color.a));
          expect(fading, lessThan(settled.color.a));
          if (input == 'drag') await gesture.up();
        });
      }

      for (final (source, app, platform) in [
        ('app', true, false),
        ('platform', false, true),
      ]) {
        testWidgets(
          'reduced motion: with $source reduced motion the bar keeps its '
          'geometry in one frame and still fades',
          (tester) async {
            if (platform) {
              tester.platformDispatcher.accessibilityFeaturesTestValue =
                  const FakeAccessibilityFeatures(reduceMotion: true);
              addTearDown(
                tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
              );
            }
            const wait = _hideWait;
            final fast = fakeTheme.animation.fast.duration!;
            final slow = fakeTheme.animation.slow.duration!;
            final full = fakeTheme.color.misc.scrollbar.a;
            final controller = _controller();
            await tester.pumpWidget(
              MediaQuery(
                data: MediaQueryData(disableAnimations: app),
                child: themedHost(
                  _scrollbar(
                    controller,
                    customStyle: const StratumScrollbarStyle(
                      visibility: StratumScrollbarVisibility.onScroll,
                    ),
                  ),
                ),
              ),
            );
            await tester.pump();
            controller.jumpTo(100);
            await tester.pump();
            final oneFrame = _thumb(tester)!;
            expect(oneFrame.color.a, lessThan(full));
            await tester.pump(fast);
            final settled = _thumb(tester)!;
            expect(oneFrame.rrect, settled.rrect);
            expect(
              settled.color,
              isSameColorAs(fakeTheme.color.misc.scrollbar),
            );
            await tester.pump(wait - fast);
            await tester.pump(slow ~/ 2);
            final hiding = _thumb(tester)!.color.a;
            expect(hiding, greaterThan(0));
            expect(hiding, lessThan(full * 0.9));
            await tester.pump(slow);
            expect(_shownThumb(tester), isNull);
          },
        );
      }

      testWidgets('reduced motion: with the platform animations off the fades '
          'keep their length', (tester) async {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        const wait = _hideWait;
        final fast = fakeTheme.animation.fast.duration!;
        final slow = fakeTheme.animation.slow.duration!;
        final full = fakeTheme.color.misc.scrollbar.a;
        final controller = _controller();
        await _pump(
          tester,
          controller,
          customStyle: const StratumScrollbarStyle(
            visibility: StratumScrollbarVisibility.onScroll,
          ),
        );
        controller.jumpTo(100);
        await tester.pump();
        await tester.pump(fast ~/ 2);
        final fadingIn = _thumb(tester)!.color.a;
        expect(fadingIn, greaterThan(0));
        expect(fadingIn, lessThan(full * 0.9));
        await tester.pump(fast ~/ 2);
        await tester.pump(wait - fast);
        await tester.pump(slow ~/ 2);
        final fadingOut = _thumb(tester)!.color.a;
        expect(fadingOut, greaterThan(0));
        expect(fadingOut, lessThan(full * 0.9));
      });

      testWidgets('text scale: twice the text size leaves the thumb as drawn', (
        tester,
      ) async {
        final controller = _controller();
        Widget host(double scale) => MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: themedHost(_scrollbar(controller, customStyle: _always)),
        );
        await tester.pumpWidget(host(1));
        await tester.pump();
        expect(_shownThumb(tester), isNotNull);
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
          await _wake(tester, controller);
          expect(_thumb(tester)!.rrect.width, lessThan(24));
          final barBox = tester.getRect(_bar);
          await tester.tapAt(Offset(barBox.right - 4, barBox.top + 150));
          await tester.pumpAndSettle();
          expect(controller.offset, greaterThan(0));
        },
      );

      testWidgets(
        "screen reader: the scroll view's nodes read unchanged under the bar",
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
          await _pump(tester, controller, look: StratumScrollbarLook.custom);
          await tester.pump();
          expect(_semanticsNodes(tester), without);
          handle.dispose();
        },
      );

      testWidgets(
        'contrast in every theme: exception, a custom color replaces the token',
        (tester) async {
          final controller = _controller();
          const accessible = Color(0xFF000000);
          await _pump(
            tester,
            controller,
            customStyle: const StratumScrollbarStyle(
              thumbColor: accessible,
              visibility: StratumScrollbarVisibility.always,
            ),
          );
          expect(_thumb(tester)!.color, isSameColorAs(accessible));
        },
      );

      testWidgets(
        'color-only meaning: hover grows the thumb under high contrast',
        (tester) async {
          final controller = _controller();
          await _pump(
            tester,
            controller,
            customStyle: _always,
            host: _highContrastHost,
          );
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
        await _wake(tester, controller);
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
            customStyle: _always,
            host: (child) => themedHost(child, theme: defaultThemeSet.light),
          );
          final light = _shownThumb(tester)!.color;
          await _pump(
            tester,
            controller,
            customStyle: _always,
            host: (child) => themedHost(child, theme: defaultThemeSet.dark),
          );
          expect(_shownThumb(tester)!.color, isNot(isSameColorAs(light)));
        },
      );

      final dark = defaultThemeSet.dark!;
      for (final (mode, theme, thumbMac, edge, thumbWin, track, arrow)
          in <(String, StratumThemeData, Color, Color, Color, Color, Color)>[
            (
              'light',
              defaultThemeSet.light,
              const Color(0x3D000000),
              const Color(0xFFDEDEDE),
              const Color(0xFFC1C1C1),
              const Color(0xFFF1F1F1),
              const Color(0xFF505050),
            ),
            (
              'dark',
              dark,
              dark.color.misc.scrollbarMacosThumb,
              dark.color.misc.scrollbarMacosBorder,
              dark.color.misc.scrollbarWindowsThumb,
              dark.color.misc.scrollbarWindowsTrack,
              dark.color.misc.scrollbarWindowsArrow,
            ),
          ]) {
        testWidgets(
          'theme look: the macOS and Windows parts follow the theme roles in '
          '$mode',
          (tester) async {
            final controller = _controller();
            Widget host(Widget child) => themedHost(child, theme: theme);
            await _pump(
              tester,
              controller,
              look: StratumScrollbarLook.macOs,
              customStyle: _always,
              host: host,
            );
            expect(_thumb(tester)!.color, isSameColorAs(thumbMac));
            expect(
              _paintedColors(tester, _bar, #drawLine, 2).single,
              isSameColorAs(edge),
            );
            await _pump(
              tester,
              controller,
              look: StratumScrollbarLook.windows,
              customStyle: _always,
              host: host,
            );
            expect(_thumb(tester)!.color, isSameColorAs(thumbWin));
            expect(
              _paintedColors(tester, _bar, #drawRect, 1).single,
              isSameColorAs(track),
            );
            expect(
              _paintedColors(tester, _arrowButton, #drawRect, 1).single,
              isSameColorAs(track),
            );
            expect(
              _paintedColors(tester, _arrowButton, #drawPath, 1).single,
              isSameColorAs(arrow),
            );
          },
        );
      }

      for (final (name, look, trackColor) in const [
        ('the Windows look', StratumScrollbarLook.windows, null),
        (
          'a custom bar with a track color',
          StratumScrollbarLook.custom,
          Color(0xFF654321),
        ),
      ]) {
        testWidgets('theme look: $name paints no track edge', (tester) async {
          final controller = _controller();
          await _pump(
            tester,
            controller,
            look: look,
            customStyle: StratumScrollbarStyle(
              trackColor: trackColor,
              visibility: StratumScrollbarVisibility.always,
            ),
          );
          expect(
            _paintedColors(tester, _bar, #drawLine, 2).where((c) => c.a > 0),
            isEmpty,
          );
        });
      }

      testWidgets(
        'custom style: one field shows and a second keeps the theme default',
        (tester) async {
          final controller = _controller();
          const thumbColor = Color(0xFF123456);
          await _pump(
            tester,
            controller,
            customStyle: const StratumScrollbarStyle(
              thumbColor: thumbColor,
              visibility: StratumScrollbarVisibility.always,
            ),
          );
          final thumb = _thumb(tester)!;
          expect(thumb.color, isSameColorAs(thumbColor));
          expect(
            thumb.rrect.tlRadiusX,
            StratumScrollbarMetrics.of(StratumScrollbarLook.custom).thumbRadius,
          );
          await _pump(
            tester,
            controller,
            customStyle: const StratumScrollbarStyle(
              look: StratumScrollbarLook.macOs,
              visibility: StratumScrollbarVisibility.always,
            ),
          );
          expect(
            _thumb(tester)!.rrect.width,
            StratumScrollbarMetrics.of(StratumScrollbarLook.macOs)
                .thumbThickness,
          );
          expect(
            _thumb(tester)!.color,
            isSameColorAs(defaultThemeSet.light.color.misc.scrollbarMacosThumb),
          );
        },
      );
    });
  });

  for (final axis in Axis.values) {
    testWidgets('a Windows arrow press turns a ${axis.name} page view by one '
        'page and stops at the ends', (tester) async {
      final controller = PageController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _ltrHost(
          SizedBox(
            width: _viewport,
            height: _viewport,
            child: StratumScrollbar(
              controller: controller,
              look: StratumScrollbarLook.windows,
              customStyle: _always,
              child: PageView(
                controller: controller,
                scrollDirection: axis,
                children: const [SizedBox(), SizedBox()],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final [back, forward] = _arrowRects(tester);

      await tester.tapAt(forward.center);
      await tester.pump();
      expect(controller.page, 1);
      await tester.tapAt(forward.center);
      await tester.pump();
      expect(controller.page, 1);
      await tester.tapAt(back.center);
      await tester.pump();
      expect(controller.page, 0);
    });
  }

  testWidgets('a Windows arrow held on a page view turns one page', (
    tester,
  ) async {
    final controller = PageController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _ltrHost(
        SizedBox(
          width: _viewport,
          height: _viewport,
          child: StratumScrollbar(
            controller: controller,
            look: StratumScrollbarLook.windows,
            customStyle: _always,
            child: PageView(
              controller: controller,
              scrollDirection: Axis.horizontal,
              children: const [SizedBox(), SizedBox(), SizedBox(), SizedBox()],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final [_, forward] = _arrowRects(tester);

    final press = await tester.startGesture(forward.center);
    await tester.pump(const Duration(seconds: 1));
    await press.up();
    await tester.pump();

    expect(controller.page, 1);
  });
}
