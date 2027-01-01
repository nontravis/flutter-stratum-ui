import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/control/close_button/close_button.dart';
import 'package:flutter_stratum_ui/src/components/control/filter_button/filter_button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/control/sort_button/sort_button.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/counter.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_actions.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_options.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_bars.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import 'top_navigation_harness.dart';

const _field = StratumTextInput(placeholder: 'Search', size: WidgetSize.medium);

/// The gap between the cells of a desktop row.
const double _desktopGap = 12;

/// The width in px a center slot keeps before the start cell takes room.
const double _centerFloor = 200;

/// A brand wider than the room a phone row has beside three actions.
const double _wideBrand = 240;

/// The bar, or its brand constructor when [isBrand].
StratumTopNavigation _bar({
  required WindowSize window,
  bool isBrand = false,
  bool fullWidth = true,
  StratumTopNavigationAlign align = StratumTopNavigationAlign.start,
  StratumIconButton? minimizeButton,
  Widget? left,
  Widget? brand,
  Widget? center,
  Widget? right,
}) => isBrand
    ? StratumTopNavigation.brand(
        windowSize: window,
        fullWidth: fullWidth,
        minimizeButton: minimizeButton,
        brand: brand,
        center: center,
        right: right,
      )
    : StratumTopNavigation(
        windowSize: window,
        fullWidth: fullWidth,
        align: align,
        minimizeButton: minimizeButton,
        left: left,
        center: center,
        right: right,
      );

final Finder _barFinder = find.byType(StratumTopNavigation);

/// The bar's own semantics node.
Finder get _barNode => _in(find.byType(Semantics)).first;

Finder _in(Finder finder) => find.descendant(of: _barFinder, matching: finder);

Finder _byKey(String name) => _in(find.byKey(partKey(name)));

/// The names of [parts], ordered by where each one starts in the row.
List<String> _drawnOrder(WidgetTester tester, Map<String, Finder> parts) {
  final drawn = {
    for (final entry in parts.entries)
      if (entry.value.evaluate().isNotEmpty)
        entry.key: tester.getTopLeft(entry.value.first).dx,
  };
  return (drawn.keys.toList()..sort((a, b) => drawn[a]!.compareTo(drawn[b]!)));
}

/// A right or left slot that wraps at the space between its words, so it has a
/// least width below its own.
Widget _caption(String key) => Text(
  '${key[0].toUpperCase()}${key.substring(1)} slot caption words',
  key: Key(key),
);

const _wideCenter = SizedBox(key: Key('center'), width: 400, height: 40);

/// A bar the give-way sweep pumps, with the parts it never resizes and the
/// start part, which gives up room after the center and before the right slot.
class _SweepCase {
  const new({
    required this.row,
    required this.startPart,
    this.fixed = const [],
  });

  final SweepRow row;
  final String startPart;
  final List<String> fixed;
}

_SweepCase _sweepCase(
  String name, {
  required WindowSize window,
  bool isBrand = false,
  bool hasMinimize = false,
  StratumTopNavigationAlign align = StratumTopNavigationAlign.start,
}) {
  final startPart = isBrand ? 'brand' : 'left';
  return _SweepCase(
    row: SweepRow(
      name: name,
      bar: _bar(
        window: window,
        isBrand: isBrand,
        align: align,
        minimizeButton: hasMinimize ? barMinimizeButton : null,
        left: isBrand ? null : _caption('left'),
        brand: isBrand ? _caption('brand') : null,
        center: _wideCenter,
        right: _caption('right'),
      ),
      parts: {
        if (hasMinimize) 'minimize': _in(find.byWidget(barMinimizeButton)),
        startPart: _byKey(startPart),
        'center': _byKey('center'),
        'right': _byKey('right'),
      },
    ),
    startPart: startPart,
    fixed: [if (hasMinimize) 'minimize'],
  );
}

List<_SweepCase> _sweepCases() => [
  _sweepCase('desktop base', window: WindowSize.desktop, hasMinimize: true),
  _sweepCase(
    'desktop brand',
    window: WindowSize.desktop,
    isBrand: true,
    hasMinimize: true,
  ),
  _sweepCase('phone base', window: WindowSize.mobile),
  _sweepCase('phone brand', window: WindowSize.mobile, isBrand: true),
  _sweepCase(
    'phone base centered',
    window: WindowSize.mobile,
    align: StratumTopNavigationAlign.center,
  ),
];

/// Runs [check] on every sweep case in both directions and at two text scales,
/// at each sweep width, with the snapshot at the widest one.
Future<void> _sweep(
  WidgetTester tester,
  void Function(_SweepCase test, Snapshot wide, Snapshot shot, String reason)
  check,
) async {
  for (final test in _sweepCases()) {
    for (final direction in TextDirection.values) {
      for (final scale in const [1.0, 2.0]) {
        Future<Snapshot> at(double width) => takeSnapshot(
          tester,
          test.row,
          width: width,
          direction: direction,
          scale: scale,
        );
        final wide = await at(bareWidths.first);
        for (final width in bareWidths) {
          final reason = '${test.row.name} ${direction.name} x$scale at $width';
          check(test, wide, await at(width), reason);
        }
      }
    }
  }
}

const _green = Color(0xFF00FF00);
const _probe = Key('probe');

/// The x range of the pure green pixels of the probed bar, or null when it
/// shows none.
Future<(int, int)?> _greenSpan(WidgetTester tester) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_probe),
  );
  final (width, bytes) = (await tester.runAsync(() async {
    final image = await boundary.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    final width = image.width;
    image.dispose();
    return (width, bytes!);
  }))!;
  (int, int)? span;
  for (var index = 0; index < bytes.lengthInBytes ~/ 4; index++) {
    if (bytes.getUint32(index * 4) != 0x00FF00FF) continue;
    final x = index % width;
    span = span == null ? (x, x) : (math.min(span.$1, x), math.max(span.$2, x));
  }
  return span;
}

void main() {
  group('StratumTopNavigation part placement', () {
    testWidgets('a capped row with no room beside it keeps the minimize button '
        'clear of the left slot and of the brand', (tester) async {
      for (final width in [800.0, 1000.0]) {
        for (final direction in TextDirection.values) {
          for (final isBrand in [false, true]) {
            await pumpWide(
              tester,
              _bar(
                window: WindowSize.desktop,
                isBrand: isBrand,
                fullWidth: false,
                minimizeButton: barMinimizeButton,
                left: isBrand ? null : boxPart('left'),
                brand: isBrand ? boxPart('brand') : null,
              ),
              view: Size(width, 800),
              textDirection: direction,
            );
            final minimize = tester.getRect(
              _in(find.byWidget(barMinimizeButton)),
            );
            final neighbor = tester.getRect(_byKey(isBrand ? 'brand' : 'left'));
            expect(
              minimize.overlaps(neighbor),
              isFalse,
              reason: 'brand $isBrand $width ${direction.name}',
            );
          }
        }
      }
    });

    testWidgets('a bar draws its slots in order on a phone, and the minimize '
        'button before them on desktop', (tester) async {
      for (final window in [WindowSize.mobile, WindowSize.desktop]) {
        for (final isBrand in [false, true]) {
          final isDesktop = window == WindowSize.desktop;
          final startPart = isBrand ? 'brand' : 'left';
          await pumpWide(
            tester,
            _bar(
              window: window,
              isBrand: isBrand,
              minimizeButton: isDesktop ? barMinimizeButton : null,
              left: isBrand ? null : boxPart('left'),
              brand: isBrand ? boxPart('brand') : null,
              center: boxPart('center'),
              right: boxPart('right'),
            ),
          );
          final order = _drawnOrder(tester, {
            'minimize': _in(find.byWidget(barMinimizeButton)),
            startPart: _byKey(startPart),
            'center': _byKey('center'),
            'right': _byKey('right'),
          });
          expect(order, [
            if (isDesktop) 'minimize',
            startPart,
            'center',
            'right',
          ], reason: '${window.name} brand $isBrand');
        }
      }
    });

    testWidgets('a bar with a center slot hugs its height inside a loose tall '
        'parent', (tester) async {
      for (final (isBrand, floor) in [(false, 64.0), (true, 72.0)]) {
        await pumpWide(
          tester,
          Center(
            child: _bar(
              window: WindowSize.desktop,
              isBrand: isBrand,
              center: boxPart('center'),
            ),
          ),
        );
        expect(tester.getSize(_barFinder).height, floor);
      }
    });

    testWidgets('the brand sits at space.xs + space.pageSpace on desktop and '
        'at space.pageSpaceHalf on a phone, at its own size on both', (
      tester,
    ) async {
      const brand = SizedBox(key: Key('brand'), width: 120, height: 40);
      for (final window in [WindowSize.desktop, WindowSize.mobile]) {
        await pumpWide(
          tester,
          _bar(window: window, isBrand: true, brand: brand),
          view: window == WindowSize.mobile ? phoneView : wideView,
        );
        final space = StratumTheme.of(tester.element(_byKey('brand'))).space;
        expect(
          tester.getTopLeft(_byKey('brand')).dx,
          window == WindowSize.mobile
              ? space.pageSpaceHalf
              : space.xs + space.pageSpace,
          reason: window.name,
        );
        expect(tester.getSize(_byKey('brand')), const Size(120, 40));
      }
    });

    testWidgets('a full desktop-look bar draws the minimize button 18 px from '
        'its start edge and the next part one page space after it', (
      tester,
    ) async {
      const filling = SizedBox(
        key: Key('center'),
        width: double.infinity,
        height: 40,
      );
      // 18 + the 48 px button + page space, 32 on desktop and 20 on tablet.
      for (final (window, view, nextStart) in [
        (WindowSize.desktop, wideView, 98),
        (WindowSize.tablet, const Size(800, 800), 86),
      ]) {
        for (final (name, isBrand, left, brand, center, direction) in [
          for (final direction in TextDirection.values) ...[
            ('left', false, boxPart('left'), null, null, direction),
            ('brand', true, null, boxPart('brand'), null, direction),
            ('center', false, null, null, filling, direction),
          ],
        ]) {
          await pumpWide(
            tester,
            _bar(
              window: window,
              isBrand: isBrand,
              minimizeButton: barMinimizeButton,
              left: left,
              brand: brand,
              center: center,
            ),
            view: view,
            textDirection: direction,
          );
          final bar = tester.getRect(_barFinder);
          double startOf(Finder finder) {
            final rect = tester.getRect(finder);
            return direction == TextDirection.ltr
                ? rect.left - bar.left
                : bar.right - rect.right;
          }

          final reason = '${window.name} $name ${direction.name}';
          expect(
            startOf(_in(find.byWidget(barMinimizeButton))),
            18,
            reason: reason,
          );
          expect(startOf(_byKey(name)), nextStart, reason: reason);
        }
      }
    });

    testWidgets('a minimize button that is not ghost and large asserts', (
      tester,
    ) async {
      const filled = StratumIconButton(
        icon: Icons.minimize,
        semanticLabel: 'Minimize',
        size: WidgetSize.large,
        onPressed: noop,
      );
      const small = StratumIconButton(
        icon: Icons.minimize,
        semanticLabel: 'Minimize',
        style: StratumButtonStyle.ghost,
        size: WidgetSize.medium,
        onPressed: noop,
      );
      const unsized = StratumIconButton(
        icon: Icons.minimize,
        semanticLabel: 'Minimize',
        style: StratumButtonStyle.ghost,
        onPressed: noop,
      );
      final reports = captureReports('StratumTopNavigation');
      for (final isBrand in [false, true]) {
        await pumpWide(
          tester,
          _bar(
            window: WindowSize.desktop,
            isBrand: isBrand,
            minimizeButton: barMinimizeButton,
          ),
        );
        expect(reports, isEmpty);
        for (final (button, wrong) in [
          (filled, 'style'),
          (small, 'size'),
          (unsized, 'size'),
        ]) {
          await pumpWide(
            tester,
            _bar(
              window: WindowSize.desktop,
              isBrand: isBrand,
              minimizeButton: button,
            ),
          );
          expect(
            reports.join(),
            allOf(contains('minimizeButton'), contains(wrong)),
          );
          expect(find.byWidget(button), findsOneWidget);
          reports.clear();
        }
      }
    });

    testWidgets('contrast in every theme: the brand draws icon.color.brand and '
        'the desktop hairline border.default.normal', (tester) async {
      final themes = [
        defaultThemeSet.light,
        defaultThemeSet.dark,
        defaultThemeSet.highContrastLight,
        defaultThemeSet.highContrastDark,
      ].nonNulls;
      for (final theme in themes) {
        await pumpWide(
          tester,
          _bar(
            window: WindowSize.desktop,
            isBrand: true,
            brand: const Icon(Icons.star, key: Key('brand')),
          ),
          theme: theme,
        );
        expect(
          IconTheme.of(tester.element(_byKey('brand'))).color,
          theme.color.icon.color.brand,
        );
        expect(
          contrastRatio(
            tester
                .widget<RichText>(
                  find.descendant(
                    of: _byKey('brand'),
                    matching: find.byType(RichText),
                  ),
                )
                .text
                .style!
                .color!,
            paintedFill(tester, _barFinder),
          ),
          greaterThanOrEqualTo(3),
        );
        expect(
          tester
              .widget<ContainerLayout>(_in(find.byType(ContainerLayout)).first)
              .style!
              .border,
          Border(
            bottom: BorderSide(
              color: theme.color.border.defaults.normal,
              width: 0.5,
            ),
          ),
        );
      }
    });
  });

  group('StratumTopNavigation slot row yields in order', () {
    for (final (name, build) in <(String, Widget Function(Widget))>[
      (
        'desktop base',
        (center) => _bar(
          window: WindowSize.desktop,
          left: boxPart('left'),
          center: center,
          right: boxPart('right'),
        ),
      ),
      (
        'desktop brand',
        (center) => _bar(
          window: WindowSize.desktop,
          isBrand: true,
          brand: boxPart('brand'),
          center: center,
          right: boxPart('right'),
        ),
      ),
      (
        'phone brand',
        (center) => _bar(
          window: WindowSize.mobile,
          isBrand: true,
          brand: boxPart('brand'),
          center: center,
          right: boxPart('right'),
        ),
      ),
      (
        'phone centered',
        (center) => StratumTopNavigation(
          windowSize: WindowSize.mobile,
          align: StratumTopNavigationAlign.center,
          left: boxPart('left'),
          center: center,
          right: boxPart('right'),
        ),
      ),
    ]) {
      testWidgets(
        'keyboard and focus: a center squeezed to nothing takes no focus and '
        'no screen reader node, and comes back with its state ($name)',
        (tester) => expectSqueezedCenterLeaves(tester, build),
      );
    }

    testWidgets(
      'a full-width center field keeps the left slot at its own width '
      'and fills the rest',
      (tester) async {
        for (final direction in TextDirection.values) {
          await pumpWide(
            tester,
            _bar(
              window: WindowSize.desktop,
              fullWidth: false,
              left: const SizedBox(key: Key('left'), width: 300, height: 40),
              center: _field,
              right: const SizedBox(key: Key('right'), width: 120, height: 40),
            ),
            view: const Size(900, 800),
            textDirection: direction,
          );
          expect(tester.takeException(), isNull, reason: direction.name);
          expect(tester.getSize(_byKey('left')).width, 300);
          expect(tester.getSize(_byKey('right')).width, 120);
          expectCenterFills(
            slotRowOf(tester, direction, bar: _barFinder),
            gap: _desktopGap,
            reason: direction.name,
          );
        }
      },
    );

    testWidgets('a left slot that answers no intrinsic size lays out beside a '
        'center', (tester) async {
      final lefts = {
        'layout builder': LayoutBuilder(
          builder: (context, constraints) =>
              const SizedBox(key: Key('left'), width: 100, height: 40),
        ),
        'list view': SizedBox(
          key: const Key('left'),
          width: 240,
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (var index = 0; index < 4; index++)
                const SizedBox(width: 80, height: 40),
            ],
          ),
        ),
      };
      for (final direction in TextDirection.values) {
        for (final MapEntry(key: name, value: left) in lefts.entries) {
          final reason = '${direction.name} $name';
          await pumpWide(
            tester,
            _bar(
              window: WindowSize.desktop,
              left: left,
              center: boxPart('center'),
              right: boxPart('right'),
            ),
            view: const Size(900, 800),
            textDirection: direction,
          );
          expect(tester.takeException(), isNull, reason: reason);
          expect(_byKey('left'), findsOneWidget, reason: reason);
          expect(
            tester.getSize(_byKey('center')).width,
            greaterThan(0),
            reason: reason,
          );
        }
      }
    });

    testWidgets('when every cell fits the center sits on the bar middle, and a '
        'capped row beside the minimize button stays centred', (tester) async {
      for (final direction in TextDirection.values) {
        await pumpWide(
          tester,
          _bar(
            window: WindowSize.desktop,
            left: boxPart('left'),
            center: const SizedBox(key: Key('center'), width: 200, height: 40),
            right: const SizedBox(key: Key('right'), width: 120, height: 40),
          ),
          textDirection: direction,
        );
        expect(
          tester.getRect(_byKey('center')).center.dx,
          closeTo(tester.getRect(_barFinder).center.dx, layoutTolerance),
          reason: direction.name,
        );

        await pumpWide(
          tester,
          _bar(
            window: WindowSize.desktop,
            fullWidth: false,
            minimizeButton: barMinimizeButton,
            left: boxPart('left'),
            right: boxPart('right'),
          ),
          textDirection: direction,
        );
        final outer = slotRowOf(
          tester,
          direction,
          bar: _barFinder,
          innermost: false,
        );
        expect(
          outer.center.center.dx,
          closeTo(tester.getRect(_barFinder).center.dx, layoutTolerance),
          reason: '${direction.name} capped',
        );
      }
    });

    testWidgets('mobile base draws its left, center, and right slots with the '
        'center on the bar middle', (tester) async {
      final reports = captureReports('StratumTopNavigation');
      for (final direction in TextDirection.values) {
        await pumpWide(
          tester,
          _bar(
            window: WindowSize.mobile,
            left: boxPart('left'),
            center: boxPart('center'),
            right: boxPart('right'),
          ),
          view: phoneView,
          textDirection: direction,
        );
        expect(reports, isEmpty, reason: direction.name);
        for (final name in ['left', 'center', 'right']) {
          expect(_byKey(name), findsOneWidget, reason: name);
        }
        expect(
          tester.getRect(_byKey('center')).center.dx,
          closeTo(tester.getRect(_barFinder).center.dx, layoutTolerance),
          reason: direction.name,
        );
      }
    });

    testWidgets(
      'a row too narrow for the center floor shrinks the center below '
      'it and keeps the left and right slots whole',
      (tester) async {
        await pumpWide(
          tester,
          _bar(
            window: WindowSize.desktop,
            left: boxPart('left'),
            center: _field,
            right: const SizedBox(key: Key('right'), width: 120, height: 40),
          ),
          view: const Size(300, 800),
        );

        final slots = slotRowOf(tester, TextDirection.ltr, bar: _barFinder);
        expect(tester.takeException(), isNull);
        expect(slots.start.width, 40);
        expect(slots.end.width, 120);
        expect(
          slots.center.width,
          closeTo(
            slots.row.width - 40 - 120 - 2 * _desktopGap,
            layoutTolerance,
          ),
        );
        expect(slots.center.width, lessThan(_centerFloor));
      },
    );

    testWidgets('a base look with a wide left slot and a center gives the '
        'center up first, then the left slot, while the right slot stays '
        'whole', (tester) async {
      await pumpWide(
        tester,
        _bar(
          window: WindowSize.desktop,
          left: const SizedBox(key: Key('left'), width: 2000, height: 40),
          center: _field,
          right: boxPart('right'),
        ),
        view: const Size(900, 800),
      );

      final slots = slotRowOf(tester, TextDirection.ltr, bar: _barFinder);
      expect(tester.takeException(), isNull);
      expect(slots.center.width, 0);
      expect(slots.end.width, 40);
      expect(slots.start.width, lessThan(2000));
      expect(slots.start.right, lessThanOrEqualTo(slots.end.left));
    });

    testWidgets('a mobile base bar with a left slot and a center keeps its '
        'floor height with no center floor', (tester) async {
      await pumpWide(
        tester,
        _bar(
          window: WindowSize.mobile,
          left: const SizedBox(key: Key('left'), width: 160, height: 40),
          center: _field,
          right: boxPart('right'),
        ),
        view: phoneView,
      );

      final slots = slotRowOf(tester, TextDirection.ltr, bar: _barFinder);
      expect(tester.takeException(), isNull);
      expect(slots.start.width, 160);
      expect(tester.getSize(_barFinder).height, 72);
    });
  });

  group('StratumTopNavigation give-way order', () {
    testWidgets('width sweep: no two parts paint over each other and the '
        'minimize button keeps its size, at every width down to 0', (
      tester,
    ) async {
      await _sweep(tester, (test, wide, shot, reason) {
        final names = test.row.parts.keys.toList();
        for (var first = 0; first < names.length; first++) {
          for (var second = first + 1; second < names.length; second++) {
            final a = shot.painted[names[first]]!;
            final b = shot.painted[names[second]]!;
            if (a.width <= layoutTolerance || b.width <= layoutTolerance) {
              continue;
            }
            expect(
              a.deflate(layoutTolerance).overlaps(b.deflate(layoutTolerance)),
              isFalse,
              reason: '$reason: ${names[first]} over ${names[second]}',
            );
          }
        }
        for (final name in test.fixed) {
          expect(
            shot.laidOut[name]!.size,
            wide.laidOut[name]!.size,
            reason: '$reason: $name keeps its size',
          );
        }
      });
    });

    testWidgets('width sweep: the center gives up room first, then the start '
        'part, then the right slot, each down to nothing before the next '
        'moves', (tester) async {
      await _sweep(tester, (test, wide, shot, reason) {
        final centerGone = shot.paintedWidth('center') <= sweepTolerance;
        final startGone = shot.paintedWidth(test.startPart) <= sweepTolerance;
        final startMoved =
            shot.paintedWidth(test.startPart) <
            wide.paintedWidth(test.startPart) - sweepTolerance;
        final rightMoved =
            shot.paintedWidth('right') <
            wide.paintedWidth('right') - sweepTolerance;
        if (startMoved) {
          expect(centerGone, isTrue, reason: '$reason: start before center');
        }
        if (rightMoved) {
          expect(
            centerGone && startGone,
            isTrue,
            reason: '$reason: right before the center and the start part',
          );
        }
      });
    });

    testWidgets('a left slot that fills the width it is given gives up its own '
        'room, and the right slot keeps all of its width', (tester) async {
      await pumpWide(
        tester,
        inRow(
          _bar(
            window: WindowSize.desktop,
            left: Row(key: const Key('row'), children: [boxPart('left')]),
            center: const SizedBox(key: Key('center'), width: 300, height: 40),
            right: const SizedBox(key: Key('right'), width: 120, height: 40),
          ),
          900,
        ),
        view: const Size(1200, 800),
      );
      expect(tester.takeException(), isNull);
      expect(
        paintedRect(tester.renderObject(_byKey('center'))).width,
        lessThan(sweepTolerance),
      );
      expect(
        paintedRect(tester.renderObject(_byKey('right'))).width,
        closeTo(120, sweepTolerance),
      );
      final row = paintedRect(tester.renderObject(_byKey('row')));
      expect(row.width, greaterThan(40));
      expect(
        row.right,
        lessThanOrEqualTo(tester.getRect(_byKey('right')).left),
      );
    });

    testWidgets('a left slot that answers no intrinsic size lays out in a row '
        'with room, on every look', (tester) async {
      final builder = LayoutBuilder(
        builder: (context, constraints) =>
            const SizedBox(key: Key('left'), width: 100, height: 40),
      );
      for (final window in [WindowSize.mobile, WindowSize.desktop]) {
        await pumpWide(
          tester,
          _bar(window: window, left: builder, right: boxPart('right')),
          view: const Size(900, 800),
        );
        expect(tester.takeException(), isNull, reason: window.name);
        expect(tester.getSize(_byKey('left')).width, 100, reason: window.name);
      }
    });

    testWidgets('a left slot clipped to nothing leaves the focus order and the '
        'semantics tree, and one clipped in part keeps both', (tester) async {
      final handle = tester.ensureSemantics();
      final node = FocusNode(debugLabel: 'left');
      addTearDown(node.dispose);
      final row = SweepRow(
        name: 'desktop base',
        bar: _bar(
          window: WindowSize.desktop,
          left: Semantics(
            label: 'Left control',
            button: true,
            child: Focus(
              key: const Key('left'),
              focusNode: node,
              child: const SizedBox(width: 120, height: 40),
            ),
          ),
          center: const SizedBox(width: 400, height: 40),
          right: const SizedBox(width: 80, height: 40),
        ),
        parts: {'left': _byKey('left')},
      );
      Future<Snapshot> at(double width) async {
        final shot = await takeSnapshot(
          tester,
          row,
          width: width,
          direction: TextDirection.ltr,
          scale: 1,
        );
        await tester.pump();
        return shot;
      }

      var partialWidth = -1.0;
      for (final width in bareWidths) {
        final shot = await at(width);
        if (shot.paintedWidth('left') > sweepTolerance &&
            shot.laidOut['left']!.width - shot.paintedWidth('left') > 1) {
          partialWidth = width;
          break;
        }
      }
      expect(partialWidth, greaterThanOrEqualTo(0));
      node.requestFocus();
      await tester.pump();
      expect(node.hasFocus, isTrue);

      await at(partialWidth);
      expect(node.hasFocus, isTrue, reason: 'clipped in part');
      expect(_in(find.bySemanticsLabel('Left control')), findsOneWidget);

      var hiddenWidth = -1.0;
      for (final width in bareWidths) {
        final shot = await at(width);
        if (shot.laidOut['left']!.width > sweepTolerance &&
            shot.paintedWidth('left') <= sweepTolerance) {
          hiddenWidth = width;
          break;
        }
      }
      expect(hiddenWidth, greaterThanOrEqualTo(0));
      expect(node.hasFocus, isFalse, reason: 'clipped to nothing');
      expect(_in(find.bySemanticsLabel('Left control')), findsNothing);
      handle.dispose();
    });

    testWidgets(
      'keyboard and focus: a start part the row clips or squeezes to nothing '
      'takes no focus, and one that shows any of itself takes it, in both '
      'directions',
      (tester) => sweepStartFocus(tester, [
        StartFocusLook(
          name: 'desktop brand',
          bar: _bar(
            window: WindowSize.desktop,
            isBrand: true,
            minimizeButton: barMinimizeButton,
            brand: focusPart('brand'),
          ),
          parts: {
            'minimize': _in(find.byWidget(barMinimizeButton)),
            'brand': _byKey('brand'),
          },
        ),
        StartFocusLook(
          name: 'desktop base',
          bar: _bar(
            window: WindowSize.desktop,
            minimizeButton: barMinimizeButton,
            left: stopRow('left'),
            right: stopRow('right'),
          ),
          parts: {
            'minimize': _in(find.byWidget(barMinimizeButton)),
            'left': _byKey('left'),
            'right': _byKey('right'),
          },
          gapped: const {'left', 'right'},
        ),
      ], bar: _barFinder),
    );

    for (final width in [320.0, 360.0]) {
      for (final direction in TextDirection.values) {
        testWidgets(
          'on a ${width.toInt()} px phone with ${direction.name} text '
          'a wide brand gives up room before any action',
          (tester) async {
            final handle = tester.ensureSemantics();
            const wide = SizedBox(
              key: Key('wide'),
              width: _wideBrand,
              height: 40,
            );
            const actions = StratumTopNavigationActions(
              sortButton: barSortButton,
              filterButton: barFilterButton,
              closeButton: barCloseButton,
            );
            for (final isBrand in [true, false]) {
              final reason = isBrand ? 'brand' : 'left';
              await pumpHost(
                tester,
                localizedHost(
                  _bar(
                    window: WindowSize.mobile,
                    isBrand: isBrand,
                    brand: wide,
                    left: wide,
                    right: actions,
                  ),
                  textDirection: direction,
                ),
                view: Size(width, 800),
              );
              await tester.pump();

              expect(tester.takeException(), isNull, reason: reason);
              final barRect = tester.getRect(_barFinder);
              final start = paintedRect(tester.renderObject(_byKey('wide')));
              expect(start.width, greaterThan(0), reason: reason);
              expect(start.width, lessThan(_wideBrand), reason: reason);
              final painted = [start];
              for (final (name, type) in [
                ('Sort', StratumSortButton),
                ('Filter', StratumFilterButton),
                ('Close', StratumCloseButton),
              ]) {
                final button = _in(find.byType(type));
                final rect = paintedRect(tester.renderObject(button));
                expect(rect.size, const Size(40, 40), reason: '$reason $name');
                expect(
                  barRect.contains(rect.topLeft) &&
                      barRect.contains(rect.bottomRight - const Offset(1, 1)),
                  isTrue,
                  reason: '$reason $name',
                );
                expect(
                  focusableIn(tester, button),
                  isNotEmpty,
                  reason: '$reason $name',
                );
                expect(
                  find.bySemanticsLabel(name),
                  findsOneWidget,
                  reason: '$reason $name',
                );
                for (final other in painted) {
                  expect(
                    rect.deflate(layoutTolerance).overlaps(other),
                    isFalse,
                    reason: '$reason $name',
                  );
                }
                painted.add(rect);
              }
            }
            handle.dispose();
          },
        );
      }
    }

    testWidgets("actions inside an app's own padding still leave the focus "
        'order one by one', (tester) async {
      final handle = tester.ensureSemantics();
      final buttons = {
        'Sort': _in(find.byType(StratumSortButton)),
        'Filter': _in(find.byType(StratumFilterButton)),
        'Close': _in(find.byType(StratumCloseButton)),
      };
      final bar = _bar(
        window: WindowSize.mobile,
        right: const Padding(
          padding: EdgeInsets.all(4),
          child: StratumTopNavigationActions(
            sortButton: barSortButton,
            filterButton: barFilterButton,
            closeButton: barCloseButton,
          ),
        ),
      );
      var sawSomeHidden = false;
      for (var width = 200.0; width >= 16; width -= 8) {
        await pumpStartFocus(tester, bar, width, TextDirection.ltr);
        final shown = <String>[];
        for (final MapEntry(key: name, value: button) in buttons.entries) {
          final reason = '$name at $width';
          final shows =
              paintedRect(tester.renderObject(button)).width > sweepTolerance;
          if (shows) shown.add(name);
          final element = tester.element(button);
          final nodes = [
            for (final node in FocusManager.instance.rootScope.descendants)
              if (node.context is Element &&
                  isWithin(node.context! as Element, element) &&
                  !node.skipTraversal)
                node,
          ];
          expect(
            nodes.any((node) => node.canRequestFocus),
            shows,
            reason: reason,
          );
          expect(
            nodesUnder(tester.getSemantics(_barNode))
                .where((node) => node.label == name),
            hasLength(shows ? 1 : 0),
            reason: reason,
          );
        }
        if (shown.isNotEmpty && shown.length < buttons.length) {
          sawSomeHidden = true;
        }
      }
      expect(sawSomeHidden, isTrue);
      handle.dispose();
    });
  });

  testWidgets('a center of fixed-size controls in a row too short for them '
      'paints nothing past its cell', (tester) async {
    for (final isBrand in [false, true]) {
      for (final direction in TextDirection.values) {
        // A row reports its overflow once, so each case builds its own.
        await tester.pumpWidget(const SizedBox.shrink());
        await pumpWide(
          tester,
          RepaintBoundary(
            key: _probe,
            child: _bar(
              window: WindowSize.tablet,
              isBrand: isBrand,
              left: isBrand ? null : const SizedBox(width: 200, height: 40),
              brand: isBrand ? const SizedBox(width: 200, height: 40) : null,
              center: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var index = 0; index < 3; index++)
                    const ColoredBox(
                      color: _green,
                      child: SizedBox(width: 80, height: 40),
                    ),
                ],
              ),
              right: const SizedBox(key: Key('right'), width: 200, height: 40),
            ),
          ),
          view: const Size(600, 800),
          textDirection: direction,
        );
        final reason = '${isBrand ? 'brand' : 'base'} ${direction.name}';
        expect(tester.takeException(), isFlutterError, reason: reason);

        final right = tester.getRect(_byKey('right'));
        final (start, end) = (await _greenSpan(tester))!;
        final space = StratumTheme.of(tester.element(_byKey('right'))).space;
        final side = space.xs + space.pageSpace + 200 + _desktopGap;
        expect(start, greaterThanOrEqualTo(side), reason: reason);
        expect(end, lessThan(600 - side), reason: reason);
        expect(right.width, 200, reason: reason);
      }
    }
  });

  testWidgets('a center that fits keeps the shadow it paints past its box', (
    tester,
  ) async {
    await pumpWide(
      tester,
      RepaintBoundary(
        key: _probe,
        child: _bar(
          window: WindowSize.tablet,
          // The row of the center fills the cell, so its box ends at the
          // cell's sides.
          center: const Row(
            children: [
              Expanded(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    boxShadow: [BoxShadow(color: _green, spreadRadius: 4)],
                  ),
                  child: ColoredBox(
                    color: Color(0xFF000000),
                    child: SizedBox(height: 32),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      view: const Size(600, 800),
    );

    final space = StratumTheme.of(tester.element(_in(find.byType(Row)).last))
        .space;
    final side = space.xs + space.pageSpace;
    final (start, end) = (await _greenSpan(tester))!;
    expect(start, lessThan(side + _desktopGap));
    expect(end, greaterThanOrEqualTo(600 - side - _desktopGap));
  });

  testWidgets('a center that fits paints the whole counter that overhangs its '
      'end', (tester) async {
    for (final direction in TextDirection.values) {
      await pumpWide(
        tester,
        _bar(
          window: WindowSize.desktop,
          center: const Row(
            key: Key('center'),
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(width: 80, height: 32),
              StratumFilterButton(
                semanticLabel: 'Filters',
                size: WidgetSize.small,
                count: 12,
                onPressed: noop,
              ),
            ],
          ),
        ),
        textDirection: direction,
      );

      final counter = tester.renderObject<RenderBox>(
        _in(find.byType(StratumCounter)),
      );
      final drawn = boxRect(counter);
      final center = tester.getRect(_byKey('center'));
      expect(
        direction == TextDirection.ltr
            ? drawn.right - center.right
            : center.left - drawn.left,
        greaterThan(0),
        reason: 'the counter overhangs, ${direction.name}',
      );
      expect(paintedRect(counter), drawn, reason: direction.name);
      for (final text in tester.renderObjectList<RenderBox>(
        _in(find.text('12')),
      )) {
        expect(paintedRect(text), boxRect(text), reason: direction.name);
      }
    }
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
}
