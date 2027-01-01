import 'dart:math' as math;
import 'dart:ui' show ImageByteFormat, Tristate;

import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/control/close_button/close_button.dart';
import 'package:flutter_stratum_ui/src/components/control/filter_button/filter_button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/control/sort_button/sort_button.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_actions.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_bars.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import 'top_navigation_harness.dart' show expectPaintedFocusRing;

const _buttonSide = 40.0;
const _caretWidth = 16.0;

/// How far two layout positions may differ and still count as equal.
const double _tolerance = 0.01;

/// The labels of the six buttons, in the order the row draws them.
const _labels = ['Search', 'Sort', 'Filter', 'Share', 'More', 'Close'];

void _noop() {}

Widget _stub(String name) =>
    SizedBox(key: Key(name), width: _buttonSide, height: _buttonSide);

Finder _byKey(String name) => find.byKey(Key(name));

Widget _icon(String label, IconData icon, {VoidCallback onPressed = _noop}) =>
    StratumIconButton(icon: icon, semanticLabel: label, onPressed: onPressed);

/// The actions with a real button in every part.
StratumTopNavigationActions _actions({
  VoidCallback onPressed = _noop,
  bool disabled = false,
  bool showSubMenu = true,
}) => StratumTopNavigationActions(
  disabled: disabled,
  searchButton: _icon('Search', Icons.search, onPressed: onPressed),
  sortButton: StratumSortButton(semanticLabel: 'Sort', onPressed: onPressed),
  filterButton: StratumFilterButton(
    semanticLabel: 'Filter',
    onPressed: onPressed,
  ),
  right: _icon('Share', Icons.share, onPressed: onPressed),
  moreButton: _icon('More', Icons.more_horiz, onPressed: onPressed),
  closeButton: StratumCloseButton(semanticLabel: 'Close', onPressed: onPressed),
  showSubMenu: showSubMenu,
);

/// [child] under the region a hit-only control needs, as an app places one.
Widget _host(
  Widget child, {
  StratumThemeData? theme,
  TextDirection textDirection = TextDirection.ltr,
}) => themedHost(
  HitOnlyRegion(child: child),
  theme: theme,
  textDirection: textDirection,
);

/// [child] under the app's default Tab and activation keys, in a focused
/// scope so the first Tab press reaches the keys.
Widget _keyboardHost(
  Widget child, {
  TextDirection textDirection = TextDirection.ltr,
}) => _host(
  textDirection: textDirection,
  Shortcuts(
    shortcuts: WidgetsApp.defaultShortcuts,
    child: Actions(
      actions: WidgetsApp.defaultActions,
      child: FocusScope(autofocus: true, child: child),
    ),
  ),
);

/// [child] on the page background of [theme].
Widget _pageHost(Widget child, {StratumThemeData? theme}) {
  final data = theme ?? fakeTheme;
  return _host(
    ColoredBox(color: data.color.background.defaults.normal, child: child),
    theme: data,
  );
}

List<StratumThemeData> get _bundledThemes => [
  defaultThemeSet.light,
  ?defaultThemeSet.dark,
  ?defaultThemeSet.highContrastLight,
  ?defaultThemeSet.highContrastDark,
];

/// The highest contrast against white that each icon of the [index]th actions
/// paints inside the box keyed [boundary], in row order.
Future<List<double>> _paintedInk(
  WidgetTester tester,
  Key boundary,
  int index,
) async {
  final box = tester.renderObject<RenderRepaintBoundary>(find.byKey(boundary));
  final bytes = (await tester.runAsync(() async {
    final image = await box.toImage();
    final data = await image.toByteData(format: ImageByteFormat.rawRgba);
    image.dispose();
    return data!;
  }))!;
  final width = box.size.width.round();
  double inkIn(Rect rect) {
    var ink = 1.0;
    for (var y = rect.top.floor(); y < rect.bottom.ceil(); y++) {
      for (var x = rect.left.floor(); x < rect.right.ceil(); x++) {
        final rgba = bytes.getUint32((y * width + x) * 4);
        final color = Color(0xFF000000 | rgba >> 8);
        ink = math.max(ink, contrastRatio(color, const Color(0xFFFFFFFF)));
      }
    }
    return ink;
  }

  final icons = find.descendant(
    of: find.byType(StratumTopNavigationActions).at(index),
    matching: find.byType(Icon),
  );
  final origin = box.localToGlobal(Offset.zero);
  return [
    for (var i = 0; i < icons.evaluate().length; i++)
      inkIn(tester.getRect(icons.at(i)).shift(-origin)),
  ];
}

/// The caret's painted glyph.
RenderObject _caretPaint(WidgetTester tester) => tester.renderObject(
  find.descendant(
    of: find.byType(StratumCaret),
    matching: find.byType(CustomPaint),
  ),
);

/// The center of the focused control after each of [count] Tab presses.
Future<List<Offset>> _tabCenters(WidgetTester tester, int count) async {
  final centers = <Offset>[];
  for (var index = 0; index < count; index++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    centers.add(FocusManager.instance.primaryFocus!.rect.center);
  }
  return centers;
}

Offset _buttonCenter(WidgetTester tester, String label) =>
    tester.getCenter(find.bySemanticsLabel(label));

void main() {
  group('StratumTopNavigationActions', () {
    for (final direction in TextDirection.values) {
      testWidgets(
        'the parts run search, sort, filter, the right slot, more, close, and '
        'the caret, and mirror in a right-to-left row (${direction.name})',
        (tester) async {
          await tester.pumpWidget(
            _host(
              StratumTopNavigationActions(
                searchButton: _stub('search'),
                sortButton: const StratumSortButton(
                  semanticLabel: 'Sort',
                  onPressed: _noop,
                ),
                filterButton: const StratumFilterButton(
                  semanticLabel: 'Filter',
                  onPressed: _noop,
                ),
                right: _stub('right'),
                moreButton: _stub('more'),
                closeButton: const StratumCloseButton(
                  semanticLabel: 'Close',
                  onPressed: _noop,
                ),
                showSubMenu: true,
              ),
              textDirection: direction,
            ),
          );

          final rects = [
            for (final part in [
              _byKey('search'),
              find.byType(StratumSortButton),
              find.byType(StratumFilterButton),
              _byKey('right'),
              _byKey('more'),
              find.byType(StratumCloseButton),
              find.byType(StratumCaret),
            ])
              tester.getRect(part),
          ];
          for (final rect in rects.take(rects.length - 1)) {
            expect(rect.size, const Size.square(_buttonSide));
          }
          expect(rects.last.width, _caretWidth);
          final row = tester.getRect(find.byType(StratumTopNavigationActions));
          expect(row.height, _buttonSide);
          expect(row.width, 6 * _buttonSide + _caretWidth);
          final isLtr = direction == TextDirection.ltr;
          expect(
            isLtr ? rects.first.left : rects.first.right,
            moreOrLessEquals(isLtr ? row.left : row.right, epsilon: _tolerance),
          );
          for (var index = 1; index < rects.length; index++) {
            expect(
              isLtr ? rects[index].left : rects[index].right,
              moreOrLessEquals(
                isLtr ? rects[index - 1].right : rects[index - 1].left,
                epsilon: _tolerance,
              ),
              reason: 'part $index',
            );
          }
        },
      );
    }

    testWidgets('a part left out takes no space', (tester) async {
      await tester.pumpWidget(
        _host(
          const StratumTopNavigationActions(
            closeButton: StratumCloseButton(
              semanticLabel: 'Close',
              onPressed: _noop,
            ),
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(StratumTopNavigationActions)).width,
        _buttonSide,
      );

      await tester.pumpWidget(_host(const StratumTopNavigationActions()));
      expect(tester.getSize(find.byType(StratumTopNavigationActions)).width, 0);
    });

    testWidgets("a bar's scope leaves out search, or sort and filter", (
      tester,
    ) async {
      for (final (hidesSearch, hidesSortAndFilter, hidden) in [
        (true, false, ['Search']),
        (false, true, ['Sort', 'Filter']),
      ]) {
        await tester.pumpWidget(
          _host(
            TopNavigationActionsScope(
              hidesSearch: hidesSearch,
              hidesSortAndFilter: hidesSortAndFilter,
              child: _actions(),
            ),
          ),
        );
        for (final label in _labels) {
          expect(
            find.bySemanticsLabel(label),
            hidden.contains(label) ? findsNothing : findsOneWidget,
            reason: label,
          );
        }
      }
    });

    testWidgets('the caret takes no press and no screen-reader node', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          StratumTopNavigationActions(right: _stub('right'), showSubMenu: true),
        ),
      );
      final caret = find.byType(StratumCaret);
      expect(caret, findsOneWidget);
      expect(
        tester.getRect(caret).left,
        greaterThanOrEqualTo(tester.getRect(_byKey('right')).right),
      );
      final widget = tester.widget<StratumCaret>(caret);
      expect(widget.direction, StratumCaretDirection.end);
      expect(widget.style, StratumCaretGlyph.light);
      expect(widget.customColor, fakeTheme.color.icon.defaults.secondary);

      await tester.tap(caret, warnIfMissed: false);
      await tester.pump();
      expect(
        find.descendant(of: caret, matching: find.byType(StratumInkWell)),
        findsNothing,
      );

      await tester.pumpWidget(_host(_actions(showSubMenu: false)));
      final without = tester.semantics.simulatedAccessibilityTraversal().length;
      await tester.pumpWidget(_host(_actions()));
      expect(
        tester.semantics.simulatedAccessibilityTraversal(),
        hasLength(without),
      );
      handle.dispose();
    });

    for (final disabled in [false, true]) {
      testWidgets(
        'screen reader: each ${disabled ? 'disabled' : 'enabled'} button reads '
        'as a button by its own name, in row order',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(_host(_actions(disabled: disabled)));
          expect(
            tester.semantics
                .simulatedAccessibilityTraversal()
                .map((node) => node.label)
                .where((label) => label.isNotEmpty),
            _labels,
          );
          for (final label in _labels) {
            expect(
              tester.getSemantics(find.bySemanticsLabel(label)),
              matchesSemantics(
                label: label,
                isButton: true,
                hasEnabledState: true,
                isEnabled: !disabled,
                isFocusable: !disabled,
                hasTapAction: !disabled,
                hasFocusAction: !disabled,
              ),
              reason: label,
            );
          }
          handle.dispose();
        },
      );
    }

    for (final direction in TextDirection.values) {
      testWidgets(
        'keyboard and focus: Tab runs through the buttons from start to end '
        '(${direction.name})',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            _keyboardHost(_actions(), textDirection: direction),
          );
          final centers = await _tabCenters(tester, _labels.length);
          expect(centers, [
            for (final label in _labels) _buttonCenter(tester, label),
          ]);
          handle.dispose();
        },
      );
    }

    testWidgets('keyboard and focus: in a bar the focused first and last '
        'buttons paint their whole ring, unlike idle', (tester) async {
      final bar = StratumTopNavigation(
        windowSize: WindowSize.mobile,
        right: _actions(),
      );
      for (final button in [StratumSortButton, StratumCloseButton]) {
        await expectPaintedFocusRing(tester, bar, find.byType(button));
      }
    });

    testWidgets('color-only meaning: under high contrast a disabled button '
        'paints fainter than an enabled one, shows the forbidden cursor, and '
        'reads as disabled', (tester) async {
      final handle = tester.ensureSemantics();
      const boundary = Key('boundary');
      await tester.pumpWidget(
        StratumThemeApplication(
          themes: defaultThemeSet,
          themeMode: ThemeMode.light,
          highContrast: StratumHighContrastMode.on,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: RepaintBoundary(
              key: boundary,
              child: ColoredBox(
                color: const Color(0xFFFFFFFF),
                child: Center(
                  child: HitOnlyRegion(
                    child: ColumnLayout(
                      mainAxisSize: MainAxisSize.min,
                      children: [_actions(), _actions(disabled: true)],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final enabled = await _paintedInk(tester, boundary, 0);
      final disabled = await _paintedInk(tester, boundary, 1);
      expect(enabled, hasLength(_labels.length));
      for (final (index, label) in _labels.indexed) {
        expect(disabled[index], lessThan(enabled[index]), reason: label);
      }

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      for (final label in _labels) {
        final button = find.bySemanticsLabel(label).last;
        await mouse.moveTo(tester.getCenter(button));
        await tester.pump();
        expect(
          RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
          SystemMouseCursors.forbidden,
          reason: label,
        );
        expect(
          tester.getSemantics(button).flagsCollection.isEnabled,
          Tristate.isFalse,
          reason: label,
        );
      }
      handle.dispose();
    });

    testWidgets('contrast and labels: every button is named', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_pageHost(_actions()));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('contrast in every theme: the caret takes its token', (
      tester,
    ) async {
      for (final theme in _bundledThemes) {
        await tester.pumpWidget(_pageHost(_actions(), theme: theme));
        await tester.pumpAndSettle();
        expect(
          _caretPaint(tester),
          paints..path(color: theme.color.icon.defaults.secondary),
        );
      }
    });

    testWidgets('target size: in the right slot of a phone bar each button '
        'keeps the platform hit area', (tester) async {
      final handle = tester.ensureSemantics();
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final (platform, guideline) in [
        (TargetPlatform.android, androidTapTargetGuideline),
        (TargetPlatform.iOS, iOSTapTargetGuideline),
        (
          TargetPlatform.macOS,
          const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
        ),
      ]) {
        debugDefaultTargetPlatformOverride = platform;
        await tester.pumpWidget(
          themedHost(
            StratumTopNavigation(
              windowSize: WindowSize.mobile,
              right: _actions(),
            ),
          ),
        );
        for (final label in _labels) {
          expect(find.bySemanticsLabel(label), findsOneWidget, reason: label);
        }
        await expectLater(tester, meetsGuideline(guideline));
      }
      debugDefaultTargetPlatformOverride = null;
      handle.dispose();
    });

    testWidgets('text scale: at 200 percent on a phone the row shows no '
        'overflow and each button keeps its size', (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Future<List<Size>> sizesAt(double scale) async {
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: _host(_actions()),
          ),
        );
        return [
          for (final label in _labels)
            tester.getSize(find.bySemanticsLabel(label)),
        ];
      }

      final handle = tester.ensureSemantics();
      final sizes = await sizesAt(1);
      expect(await sizesAt(2), sizes);
      expect(tester.takeException(), isNull);
      handle.dispose();
    });

    testWidgets(
      'keyboard and focus: disabled actions take no focus and no tap',
      (tester) async {
        var presses = 0;
        await tester.pumpWidget(
          _keyboardHost(_actions(onPressed: () => presses++, disabled: true)),
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        final focused = FocusManager.instance.primaryFocus?.context;
        expect(
          focused?.findAncestorWidgetOfExactType<StratumTopNavigationActions>(),
          isNull,
        );
        for (final button in [
          find.byType(StratumSortButton),
          find.byType(StratumFilterButton),
          find.byType(StratumCloseButton),
          find.byType(StratumIconButton).first,
        ]) {
          await tester.tap(button, warnIfMissed: false);
        }
        await tester.pumpAndSettle();
        expect(presses, 0);
      },
    );

    testWidgets('mouse cursor: an enabled button shows the adaptive clickable '
        'cursor, a disabled one the forbidden cursor, and the caret none', (
      tester,
    ) async {
      final tapSurface = await plainInkWellCursor(tester, themedHost);
      await tester.pumpWidget(_host(withCursorSentinel(_actions())));
      expect(
        await cursorAt(
          tester,
          tester.getCenter(find.byType(StratumSortButton)),
        ),
        tapSurface,
      );
      expect(
        await cursorAt(tester, tester.getCenter(find.byType(StratumCaret))),
        sentinelCursor,
      );

      await tester.pumpWidget(
        _host(withCursorSentinel(_actions(disabled: true))),
      );
      await tester.pumpAndSettle();
      expect(
        await cursorAt(
          tester,
          tester.getCenter(find.byType(StratumSortButton)),
        ),
        SystemMouseCursors.forbidden,
      );
    });

    testWidgets('theme look: the caret color follows the theme', (
      tester,
    ) async {
      final light = defaultThemeSet.light.color.icon.defaults.secondary;
      final dark = defaultThemeSet.dark!.color.icon.defaults.secondary;
      expect(light, isNot(dark));
      for (final (theme, color) in [
        (defaultThemeSet.light, light),
        (defaultThemeSet.dark!, dark),
      ]) {
        await tester.pumpWidget(_pageHost(_actions(), theme: theme));
        await tester.pumpAndSettle();
        expect(_caretPaint(tester), paints..path(color: color));
      }
    });
  });
}
