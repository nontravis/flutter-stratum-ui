import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/rendering.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/breadcrumb/stratum_breadcrumb_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/back_button.dart';
import 'package:flutter_stratum_ui/src/components/control/back_forward_button/back_forward_button.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/close_button/close_button.dart';
import 'package:flutter_stratum_ui/src/components/control/close_drawer_button/close_drawer_button.dart';
import 'package:flutter_stratum_ui/src/components/control/filter_button/filter_button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/control/sort_button/sort_button.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb.dart';
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb_trailing_separator.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/title_top_navigation.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_actions.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_options.dart';
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/typography/dimension.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import 'top_navigation_harness.dart';

const _hairline = 0.5;

/// How far outside a drawn 40 px control a tap still runs it: one px short of
/// the platform's reach past the drawn box.
double get _justOutside => _reach - 1;

/// How far the platform's tap target reaches past each side of a drawn 40 px
/// control.
double get _reach => (TapTargetSize.currentMinimum.height - 40) / 2;

/// [node]'s rect in logical pixels of the screen, [pixelRatio] undone.
Rect _globalRect(SemanticsNode node, double pixelRatio) {
  var rect = node.rect;
  for (SemanticsNode? n = node; n != null; n = n.parent) {
    final transform = n.transform;
    if (transform != null) rect = MatrixUtils.transformRect(transform, rect);
  }
  return Rect.fromLTRB(
    rect.left / pixelRatio,
    rect.top / pixelRatio,
    rect.right / pixelRatio,
    rect.bottom / pixelRatio,
  );
}

const _touch = TargetPlatformVariant({
  TargetPlatform.android,
  TargetPlatform.iOS,
});

AccessibilityGuideline get _guideline =>
    defaultTargetPlatform == TargetPlatform.iOS
    ? iOSTapTargetGuideline
    : androidTapTargetGuideline;

/// A mobile title bar with none but [sort], [filter], and [close] given.
Widget _actionsBar({
  StratumSortButton? sort,
  StratumFilterButton? filter,
  StratumCloseButton? close,
  VoidCallback? onBack,
}) => StratumTitleTopNavigation(
  windowSize: WindowSize.mobile,
  fullWidth: true,
  onBack: onBack,
  actions: StratumTopNavigationActions(
    sortButton: sort,
    filterButton: filter,
    closeButton: close,
  ),
);

typedef _Lone = ({
  String name,
  Widget Function(VoidCallback tap) bar,
  Finder finder,
  Size size,
});

final List<_Lone> _loneControls = [
  (
    name: 'the mobile back control',
    bar: (tap) => _actionsBar(onBack: tap),
    finder: find.byType(StratumBackButton),
    size: const Size(40, 40),
  ),
  (
    name: 'the close drawer control',
    bar: (tap) => StratumTitleTopNavigation(
      windowSize: WindowSize.desktop,
      position: StratumTopNavigationPosition.rightSide,
      fullWidth: true,
      onBack: tap,
    ),
    finder: find.byType(StratumCloseDrawerButton),
    size: const Size(40, 40),
  ),
  (
    name: 'the sort button',
    bar: (tap) => _actionsBar(
      sort: StratumSortButton(semanticLabel: 'Sort', onPressed: tap),
    ),
    finder: find.byType(StratumSortButton),
    size: const Size(40, 40),
  ),
  (
    name: 'the filter button',
    bar: (tap) => _actionsBar(
      filter: StratumFilterButton(semanticLabel: 'Filter', onPressed: tap),
    ),
    finder: find.byType(StratumFilterButton),
    size: const Size(40, 40),
  ),
  (
    name: 'the close button',
    bar: (tap) => _actionsBar(
      close: StratumCloseButton(semanticLabel: 'Close', onPressed: tap),
    ),
    finder: find.byType(StratumCloseButton),
    size: const Size(40, 40),
  ),
];

Widget _pairBar({
  required VoidCallback onBack,
  required VoidCallback onForward,
}) => StratumTitleTopNavigation(
  windowSize: WindowSize.desktop,
  fullWidth: true,
  backLabel: 'Previous',
  forwardLabel: 'Following',
  onBack: onBack,
  onForward: onForward,
);

Finder _boxes() =>
    find.descendant(of: barFinder, matching: find.byType(ContainerLayout));

WidgetStyle _barStyle(WidgetTester tester) =>
    tester.widget<ContainerLayout>(_boxes().first).style!;

StratumTheme _tokens(WidgetTester tester) => StratumTheme.of(
  tester.element(
    find.descendant(of: barFinder, matching: find.byType(RowLayout)).first,
  ),
);

const _minimizeSide = 48.0;

/// Where the drawn minimize button's center sits from its cell's start.
const double _minimizeDrawnCenter = 8 + _minimizeSide / 2;

/// The parts a mobile or right side title look draws.
const _roomyTitleParts = {
  'title',
  'back',
  'icon',
  'badge',
  'info',
  'search',
  'sort',
  'filter',
  'more',
  'close',
};

/// The parts a desktop title look at the normal position draws.
const _desktopTitleParts = {
  'title',
  'back',
  'icon',
  'badge',
  'info',
  'breadcrumbs',
  'minimize',
};

double _startOf(WidgetTester tester, Finder finder) =>
    tester.getTopLeft(finder).dx;

/// The names of [parts], ordered by where each one starts in the row.
List<String> _drawnOrder(WidgetTester tester, Map<String, Finder> parts) {
  final drawn = {
    for (final entry in parts.entries)
      if (entry.value.evaluate().isNotEmpty)
        entry.key: _startOf(tester, entry.value.first),
  };
  return (drawn.keys.toList()..sort((a, b) => drawn[a]!.compareTo(drawn[b]!)));
}

Map<String, Finder> _namedParts() => {
  'minimize': inBar(find.byWidget(barMinimizeButton)),
  'icon': byKeyInBar('icon'),
  'title': inBar(find.text(pageTitle)),
  'badge': inBar(find.byType(StratumBadge)),
  'info': byKeyInBar('info'),
  'breadcrumbs': inBar(find.byType(StratumBreadcrumb)),
  'center': byKeyInBar('center'),
  'right': byKeyInBar('right'),
  'search': byKeyInBar('search'),
  'sort': inBar(find.byType(StratumSortButton)),
  'filter': inBar(find.byType(StratumFilterButton)),
  'more': byKeyInBar('more'),
  'close': inBar(find.byType(StratumCloseButton)),
  'caret': inBar(find.byType(StratumCaret)),
};

StratumTitleTopNavigation _plain({
  WindowSize window = WindowSize.mobile,
  StratumTopNavigationPosition position = StratumTopNavigationPosition.normal,
  bool fullWidth = false,
  bool primary = true,
  String? title,
  VoidCallback? onBack,
}) => StratumTitleTopNavigation(
  windowSize: window,
  position: position,
  fullWidth: fullWidth,
  primary: primary,
  title: title,
  onBack: onBack,
);

Widget _inBoundedParent(Widget bar) => SizedBox(
  height: 400,
  child: Align(alignment: Alignment.topCenter, child: bar),
);

Widget _inColumn(Widget bar) =>
    Column(mainAxisSize: MainAxisSize.min, children: [bar]);

void main() {
  testWidgets('a bar that is not primary draws the mobile title bar 64 high '
      'with its row 12 from the top, and primary stays 72 high', (
    tester,
  ) async {
    Widget bar({required bool primary}) => StratumTitleTopNavigation(
      title: 'Filters',
      windowSize: WindowSize.mobile,
      fullWidth: true,
      primary: primary,
      onBack: () {},
    );
    final back = find.byType(StratumBackButton);

    await pumpBar(tester, bar(primary: true));
    expect(tester.getSize(barFinder).height, 72);
    expect(tester.getSize(back), const Size(40, 40));

    await pumpBar(tester, bar(primary: false));
    expect(tester.getSize(barFinder).height, 64);
    expect(tester.getTopLeft(back).dy - tester.getTopLeft(barFinder).dy, 12);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets(
    'the bar keeps the insets Figma draws, so the drawn 40 px Back and pair '
    'sit at the same place on every platform',
    (tester) async {
      Widget titleBar({required bool primary}) => StratumTitleTopNavigation(
        title: 'Filters',
        windowSize: WindowSize.mobile,
        fullWidth: true,
        primary: primary,
        onBack: () {},
      );
      final back = find.byType(StratumBackButton);

      for (final primary in [true, false]) {
        await pumpBar(tester, titleBar(primary: primary));
        expect(tester.getSize(barFinder).height, primary ? 72 : 64);
        expect(
          tester.getTopLeft(back).dy - tester.getTopLeft(barFinder).dy,
          primary ? 20 : 12,
          reason: 'primary $primary',
        );
        expect(tester.getSize(back), const Size(40, 40));
      }

      await pumpBar(
        tester,
        StratumTitleTopNavigation(
          title: 'Filters',
          windowSize: WindowSize.desktop,
          onBack: () {},
          onForward: () {},
        ),
      );
      final pair = find.byType(StratumBackForwardButton);
      expect(tester.getSize(barFinder).height, 64);
      expect(tester.getTopLeft(pair).dy - tester.getTopLeft(barFinder).dy, 12);
      expect(tester.getSize(pair), const Size(80, 40));
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    }),
  );

  group('hit-only controls', () {
    for (final control in _loneControls) {
      testWidgets(
        '${control.name} lays out at its drawn size and a tap just outside '
        'each side runs it',
        (tester) async {
          var taps = 0;
          await pumpBar(
            tester,
            control.bar(() => taps++),
            view: const Size(1600, 800),
          );
          final rect = tester.getRect(control.finder);

          expect(rect.size, control.size);
          for (final point in [
            rect.topCenter - Offset(0, _justOutside),
            rect.bottomCenter + Offset(0, _justOutside),
            rect.centerLeft - Offset(_justOutside, 0),
            rect.centerRight + Offset(_justOutside, 0),
          ]) {
            await tester.tapAt(point);
          }
          expect(taps, 4);

          await tester.tapAt(rect.topCenter - Offset(0, _reach + 2));
          expect(taps, 4);
        },
        variant: _touch,
      );
    }

    testWidgets(
      'the pair lays out at its drawn 80 x 40 and a tap just outside its '
      'outer edges runs the nearer half',
      (tester) async {
        var previous = 0;
        var next = 0;
        await pumpBar(
          tester,
          _pairBar(onBack: () => previous++, onForward: () => next++),
          view: const Size(1600, 800),
        );
        final rect = tester.getRect(find.byType(StratumBackForwardButton));

        expect(rect.size, const Size(80, 40));
        await tester.tapAt(rect.centerLeft - Offset(_justOutside, 0));
        expect((previous, next), (1, 0));
        await tester.tapAt(rect.centerRight + Offset(_justOutside, 0));
        expect((previous, next), (1, 1));
        await tester.tapAt(Offset(rect.left + 20, rect.top - _justOutside));
        expect((previous, next), (2, 1));
        await tester.tapAt(Offset(rect.right - 20, rect.bottom + _justOutside));
        expect((previous, next), (2, 2));
      },
      variant: _touch,
    );

    testWidgets('a tap on the seam of the pair runs the nearer half only', (
      tester,
    ) async {
      var previous = 0;
      var next = 0;
      await pumpBar(
        tester,
        _pairBar(onBack: () => previous++, onForward: () => next++),
        view: const Size(1600, 800),
      );
      final rect = tester.getRect(find.byType(StratumBackForwardButton));
      final seam = rect.center.dx;

      await tester.tapAt(Offset(seam - 1, rect.center.dy));
      expect((previous, next), (1, 0));
      await tester.tapAt(Offset(seam + 1, rect.center.dy));
      expect((previous, next), (1, 1));
      await tester.tapAt(Offset(seam - 1, rect.top - _justOutside));
      expect((previous, next), (2, 1));
      await tester.tapAt(Offset(seam + 1, rect.top - _justOutside));
      expect((previous, next), (2, 2));
    }, variant: _touch);

    testWidgets(
      'a tap on the strip between two abutting end buttons runs the nearer '
      'one only',
      (tester) async {
        var sort = 0;
        var filter = 0;
        var close = 0;
        await pumpBar(
          tester,
          _actionsBar(
            sort: StratumSortButton(
              semanticLabel: 'Sort',
              onPressed: () => sort++,
            ),
            filter: StratumFilterButton(
              semanticLabel: 'Filter',
              onPressed: () => filter++,
            ),
            close: StratumCloseButton(
              semanticLabel: 'Close',
              onPressed: () => close++,
            ),
          ),
          view: const Size(1600, 800),
        );
        final sortRect = tester.getRect(find.byType(StratumSortButton));
        final filterRect = tester.getRect(find.byType(StratumFilterButton));
        final closeRect = tester.getRect(find.byType(StratumCloseButton));
        expect(sortRect.right, filterRect.left);
        expect(filterRect.right, closeRect.left);

        for (final (boundary, y) in [
          (sortRect.right, sortRect.center.dy),
          (filterRect.right, sortRect.center.dy),
          (sortRect.right, sortRect.top - _justOutside),
          (filterRect.right, sortRect.top - _justOutside),
        ]) {
          await tester.tapAt(Offset(boundary - 1, y));
          await tester.tapAt(Offset(boundary + 1, y));
        }

        expect((sort, filter, close), (2, 4, 2));
      },
      variant: _touch,
    );

    testWidgets(
      'target size: each control meets the platform guideline and the '
      "pair's halves grow only away from the seam",
      (tester) async {
        final handle = tester.ensureSemantics();
        final reach = _reach;
        await pumpBar(
          tester,
          _actionsBar(
            onBack: noop,
            sort: const StratumSortButton(
              semanticLabel: 'Sort',
              onPressed: noop,
            ),
            filter: const StratumFilterButton(
              semanticLabel: 'Filter',
              onPressed: noop,
            ),
            close: const StratumCloseButton(
              semanticLabel: 'Close',
              onPressed: noop,
            ),
          ),
          view: const Size(400, 800),
        );
        await expectLater(tester, meetsGuideline(_guideline));

        await pumpBar(
          tester,
          const StratumTitleTopNavigation(
            windowSize: WindowSize.desktop,
            position: StratumTopNavigationPosition.rightSide,
            fullWidth: true,
            onBack: noop,
          ),
          view: const Size(1600, 800),
        );
        await expectLater(tester, meetsGuideline(_guideline));

        await pumpBar(
          tester,
          _pairBar(onBack: noop, onForward: noop),
          view: const Size(1600, 800),
        );
        await expectLater(tester, meetsGuideline(_guideline));
        final pair = tester.getRect(find.byType(StratumBackForwardButton));
        final previous = _globalRect(
          tester.getSemantics(find.bySemanticsLabel('Previous')),
          tester.view.devicePixelRatio,
        );
        final next = _globalRect(
          tester.getSemantics(find.bySemanticsLabel('Following')),
          tester.view.devicePixelRatio,
        );
        expect(previous.left, pair.left - 2 * reach);
        expect(previous.right, pair.center.dx);
        expect(next.left, pair.center.dx);
        expect(next.right, pair.right + 2 * reach);
        expect(previous.height, 40 + 2 * reach);
        handle.dispose();
      },
      variant: _touch,
    );
  });

  group('controls outside the hit-only scope', () {
    testWidgets('a button passed in right keeps its own platform target', (
      tester,
    ) async {
      await pumpBar(
        tester,
        const StratumTitleTopNavigation(
          windowSize: WindowSize.mobile,
          fullWidth: true,
          actions: StratumTopNavigationActions(
            right: StratumButton(label: 'Save', onPressed: noop),
          ),
        ),
        view: const Size(400, 800),
      );

      expect(
        tester.getSize(find.byType(StratumButton)).height,
        greaterThanOrEqualTo(48),
      );
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));
  });

  group('Figma sizes', () {
    const iconKey = Key('icon');

    Widget titleBar(
      WindowSize windowSize, {
      StratumTopNavigationPosition position =
          StratumTopNavigationPosition.normal,
      bool withBack = true,
    }) => StratumTitleTopNavigation(
      windowSize: windowSize,
      position: position,
      fullWidth: true,
      title: 'Title',
      icon: const Icon(Icons.home, key: iconKey),
      onBack: withBack ? noop : null,
    );

    testWidgets('the right-side container keeps an 8 px inset on each side', (
      tester,
    ) async {
      await pumpBar(
        tester,
        titleBar(
          WindowSize.desktop,
          position: StratumTopNavigationPosition.rightSide,
        ),
        view: const Size(380, 800),
      );

      expect(tester.getTopLeft(find.byType(StratumCloseDrawerButton)).dx, 8);
    });

    testWidgets('the mobile title icon sits 54 px from the start edge', (
      tester,
    ) async {
      await pumpBar(
        tester,
        titleBar(WindowSize.mobile),
        view: const Size(380, 800),
      );

      expect(tester.getTopLeft(find.byKey(iconKey)).dx, 54);
      expect(tester.getSize(find.byKey(iconKey)), const Size(24, 24));
      expect(tester.getTopLeft(find.text('Title')).dx, 90);
    });

    testWidgets('the right-side title icon sits 54 px from the start edge', (
      tester,
    ) async {
      await pumpBar(
        tester,
        titleBar(
          WindowSize.desktop,
          position: StratumTopNavigationPosition.rightSide,
        ),
        view: const Size(380, 800),
      );

      expect(tester.getTopLeft(find.byKey(iconKey)).dx, 54);
      expect(tester.getSize(find.byKey(iconKey)), const Size(24, 24));
      expect(tester.getTopLeft(find.text('Title')).dx, 90);
    });

    testWidgets('a phone or right-side title with no icon starts 10 px after '
        'the way back', (tester) async {
      for (final direction in TextDirection.values) {
        for (final (window, position, control) in [
          (
            WindowSize.mobile,
            StratumTopNavigationPosition.normal,
            StratumBackButton,
          ),
          (
            WindowSize.desktop,
            StratumTopNavigationPosition.rightSide,
            StratumCloseDrawerButton,
          ),
        ]) {
          await pumpWide(
            tester,
            StratumTitleTopNavigation(
              windowSize: window,
              position: position,
              title: 'Title',
              onBack: noop,
            ),
            view: const Size(380, 800),
            textDirection: direction,
          );
          final back = tester.getRect(find.byType(control));
          final title = tester.getRect(find.text('Title'));
          expect(
            direction == TextDirection.ltr
                ? title.left - back.right
                : back.left - title.right,
            _tokens(tester).space.xs,
            reason: '${window.name} ${direction.name}',
          );
        }
      }
    });

    testWidgets('the right-side inset follows the mobile page-space-half', (
      tester,
    ) async {
      final theme = fakeTheme.copyWith(
        space: {
          ...fakeTheme.space,
          'page-space-half': StratumByWindowSize(const {
            WindowSize.mobile: FixedDimension(12),
            WindowSize.desktop: FixedDimension(24),
          }),
        },
      );
      await pumpBar(
        tester,
        titleBar(
          WindowSize.desktop,
          position: StratumTopNavigationPosition.rightSide,
        ),
        view: const Size(380, 800),
        theme: theme,
      );

      expect(tester.getTopLeft(find.byType(StratumCloseDrawerButton)).dx, 12);
    });

    testWidgets('a mobile bar with an icon and no title keeps the icon 54 px '
        'from the start edge', (tester) async {
      await pumpBar(
        tester,
        const StratumTitleTopNavigation(
          windowSize: WindowSize.mobile,
          fullWidth: true,
          icon: Icon(Icons.home, key: iconKey),
          onBack: noop,
        ),
        view: const Size(380, 800),
      );

      expect(tester.getTopLeft(find.byKey(iconKey)).dx, 54);
    });

    testWidgets('the desktop title text sits 10 px after the icon box', (
      tester,
    ) async {
      for (final direction in TextDirection.values) {
        await pumpBar(
          tester,
          titleBar(WindowSize.desktop, withBack: false),
          view: const Size(1200, 800),
          textDirection: direction,
        );

        final icon = tester.getRect(find.byKey(iconKey));
        final text = tester.getRect(find.text('Title'));
        final gap = direction == TextDirection.ltr
            ? text.left - icon.right
            : icon.left - text.right;
        expect(gap, 10, reason: direction.name);
      }
    });

    testWidgets(
      'the desktop title keeps 12 px between the pair and the trail',
      (tester) async {
        await pumpBar(
          tester,
          const StratumTitleTopNavigation(
            windowSize: WindowSize.desktop,
            fullWidth: true,
            title: 'Title',
            onBack: noop,
            onForward: noop,
            breadcrumbs: StratumBreadcrumb(
              items: [
                StratumBreadcrumbItem(label: 'One', onPressed: noop),
                StratumBreadcrumbItem(label: 'Two', onPressed: noop),
              ],
            ),
          ),
          view: const Size(1200, 800),
        );

        final pair = tester.getRect(find.byType(StratumBackForwardButton));
        final trail = tester.getRect(find.byType(StratumBreadcrumb));
        expect(trail.left - pair.right, 12);
      },
    );

    testWidgets(
      'the desktop trail keeps its separator flush and 18 px before a title '
      'with no icon',
      (tester) async {
        for (final direction in TextDirection.values) {
          await pumpBar(
            tester,
            const StratumTitleTopNavigation(
              windowSize: WindowSize.desktop,
              fullWidth: true,
              title: 'Title',
              breadcrumbs: StratumBreadcrumb(
                items: [
                  StratumBreadcrumbItem(label: 'One', onPressed: noop),
                  StratumBreadcrumbItem(label: 'Two', onPressed: noop),
                ],
              ),
            ),
            view: const Size(1200, 800),
            textDirection: direction,
          );

          final trail = tester.getRect(find.byType(StratumBreadcrumb));
          final separator = tester.getRect(
            find.byType(BreadcrumbTrailingSeparator),
          );
          final title = tester.getRect(find.text('Title'));
          final isLtr = direction == TextDirection.ltr;
          expect(
            isLtr ? separator.left - trail.right : trail.left - separator.right,
            0,
            reason: direction.name,
          );
          expect(
            isLtr ? title.left - separator.right : separator.left - title.right,
            // The 12 px row gap, then the title frame's 6 px.
            18,
            reason: direction.name,
          );
        }
      },
    );

    testWidgets('the desktop title icon box is 20 px square', (tester) async {
      await pumpBar(
        tester,
        titleBar(WindowSize.desktop, withBack: false),
        view: const Size(1200, 800),
      );

      expect(tester.getSize(find.byKey(iconKey)), const Size(20, 20));
    });
  });

  group('focus on the back control', () {
    const phone = (WindowSize.mobile, StratumTopNavigationPosition.normal);
    const desktop = (WindowSize.desktop, StratumTopNavigationPosition.normal);
    const drawer = (WindowSize.desktop, StratumTopNavigationPosition.rightSide);

    Widget bar(
      (WindowSize, StratumTopNavigationPosition) look, {
      Widget? right,
    }) => StratumTitleTopNavigation(
      windowSize: look.$1,
      position: look.$2,
      title: 'Filters',
      onBack: noop,
      onForward: look == desktop ? noop : null,
      actions: StratumTopNavigationActions(right: right),
    );

    Finder glyphs((WindowSize, StratumTopNavigationPosition) look) =>
        find.descendant(
          of: find.byType(switch (look) {
            phone => StratumBackButton,
            desktop => StratumBackForwardButton,
            _ => StratumCloseDrawerButton,
          }),
          matching: find.byType(Icon),
        );

    FocusNode nodeOf(WidgetTester tester, Finder glyph) {
      final node = Focus.of(tester.element(glyph));
      return [node, ...node.ancestors].firstWhere((n) => n.canRequestFocus);
    }

    for (final (from, to) in [
      (phone, desktop),
      (desktop, phone),
      (phone, drawer),
      (drawer, phone),
      (desktop, drawer),
      (drawer, desktop),
    ]) {
      testWidgets('stays on it when the ${from.$1.name} ${from.$2.name} look '
          'turns into the ${to.$1.name} ${to.$2.name} one', (tester) async {
        await pumpBar(tester, bar(from));
        nodeOf(tester, glyphs(from).first).requestFocus();
        await tester.pump();

        await pumpBar(tester, bar(to));
        await tester.pump();

        expect(nodeOf(tester, glyphs(to).first).hasPrimaryFocus, isTrue);
      });
    }

    testWidgets('takes it from the forward half the phone look does not draw', (
      tester,
    ) async {
      await pumpBar(tester, bar(desktop));
      nodeOf(tester, glyphs(desktop).last).requestFocus();
      await tester.pump();

      await pumpBar(tester, bar(phone));
      await tester.pump();

      expect(nodeOf(tester, glyphs(phone)).hasPrimaryFocus, isTrue);
    });

    testWidgets('does not take focus the back control did not hold', (
      tester,
    ) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      final other = Focus(
        focusNode: focus,
        child: const SizedBox.square(dimension: 40),
      );
      await pumpBar(tester, bar(phone, right: other));
      expect(nodeOf(tester, glyphs(phone)).hasFocus, isFalse);
      focus.requestFocus();
      await tester.pump();

      await pumpBar(tester, bar(desktop, right: other));
      await tester.pump();

      expect(focus.hasPrimaryFocus, isTrue);
    });
  });

  group('StratumTitleTopNavigation part placement', () {
    testWidgets(
      'mobile title draws the icon and title with badge and info, then the '
      'actions and the caret',
      (tester) async {
        await pumpWide(
          tester,
          partsBar(
            window: WindowSize.mobile,
            parts: _roomyTitleParts,
            right: boxPart('right'),
            showSubMenu: true,
          ),
          view: const Size(1000, 800),
        );
        expect(_drawnOrder(tester, _namedParts()), [
          'icon',
          'title',
          'badge',
          'info',
          'search',
          'sort',
          'filter',
          'right',
          'more',
          'close',
          'caret',
        ]);
      },
    );

    testWidgets(
      'desktop title draws the minimize button, breadcrumbs, icon, title, '
      'badge, and info',
      (tester) async {
        await pumpWide(
          tester,
          partsBar(
            window: WindowSize.desktop,
            parts: _desktopTitleParts,
            right: boxPart('right'),
          ),
        );
        expect(_drawnOrder(tester, _namedParts()), [
          'minimize',
          'breadcrumbs',
          'icon',
          'title',
          'badge',
          'info',
          'right',
        ]);
      },
    );

    testWidgets(
      'desktop title with a capped row draws the minimize button at the bar '
      'start outside the row, and with a full row inside it',
      (tester) async {
        final capped = partsBar(
          window: WindowSize.desktop,
          parts: _desktopTitleParts,
          fullWidth: false,
        );
        await pumpWide(tester, capped);
        final cap = StratumTheme.of(tester.element(barFinder))
            .layouts
            .maxWidthContent;
        final rowStart = (wideView.width - cap) / 2;
        final minimize = inBar(find.byWidget(barMinimizeButton));
        expect(_startOf(tester, minimize), lessThan(rowStart));
        expect(tester.getCenter(minimize).dx, _minimizeDrawnCenter);

        await pumpWide(
          tester,
          partsBar(window: WindowSize.desktop, parts: _desktopTitleParts),
        );
        expect(
          _startOf(tester, inBar(find.byWidget(barMinimizeButton))),
          lessThan(_startOf(tester, byKeyInBar('icon'))),
        );
      },
    );

    testWidgets(
      'the minimize button draws 8 px in from the bar start edge when the row '
      'is capped, leads the row when it is full, and centres in height',
      (tester) async {
        for (final direction in TextDirection.values) {
          final insets = <double>[];
          for (final fullWidth in [false, true]) {
            await pumpWide(
              tester,
              partsBar(
                window: WindowSize.desktop,
                parts: const {'title', 'minimize'},
                fullWidth: fullWidth,
              ),
              textDirection: direction,
            );
            final bar = tester.getRect(barFinder);
            final minimize = tester.getRect(
              inBar(find.byWidget(barMinimizeButton)),
            );
            expect(minimize.size, const Size.square(_minimizeSide));
            expect(bar.height, 64, reason: '${direction.name} $fullWidth');
            expect(
              minimize.center.dy,
              closeTo(bar.center.dy, layoutTolerance),
              reason: '${direction.name} fullWidth $fullWidth',
            );
            insets.add(
              direction == TextDirection.ltr
                  ? minimize.left - bar.left
                  : bar.right - minimize.right,
            );
          }
          final space = StratumTheme.of(tester.element(barFinder)).space;
          expect(
            insets.first,
            closeTo(8, layoutTolerance),
            reason: direction.name,
          );
          expect(
            insets.last,
            closeTo(space.xs + 8, layoutTolerance),
            reason: direction.name,
          );
        }
      },
    );

    testWidgets(
      'a minimize button on a full-width bar beside a long title keeps the '
      'title ellipsized with no overlap, in both directions',
      (tester) async {
        for (final direction in TextDirection.values) {
          await pumpWide(
            tester,
            titleBar(title: longPageTitle, minimizeButton: barMinimizeButton),
            view: const Size(420, 800),
            textDirection: direction,
          );
          expect(tester.takeException(), isNull);
          final bar = tester.getRect(barFinder);
          final minimize = tester.getRect(
            inBar(find.byWidget(barMinimizeButton)),
          );
          final titleFinder = inBar(find.text(longPageTitle));
          final title = tester.getRect(titleFinder);
          expect(
            tester.renderObject<RenderParagraph>(titleFinder).didExceedMaxLines,
            isTrue,
            reason: direction.name,
          );
          expect(minimize.overlaps(title), isFalse, reason: direction.name);
          expect(bar.contains(title.topLeft), isTrue, reason: direction.name);
          expect(
            bar.contains(title.bottomRight),
            isTrue,
            reason: direction.name,
          );
        }
      },
    );

    testWidgets(
      'searchButton infoButton and moreButton render in their drawn spots and '
      'nothing renders when null',
      (tester) async {
        await pumpWide(
          tester,
          partsBar(
            window: WindowSize.mobile,
            parts: _roomyTitleParts,
            right: boxPart('right'),
          ),
          view: const Size(1000, 800),
        );
        expect(
          _startOf(tester, byKeyInBar('info')),
          greaterThan(_startOf(tester, inBar(find.text(pageTitle)))),
        );
        expect(
          _startOf(tester, byKeyInBar('info')),
          lessThan(_startOf(tester, byKeyInBar('right'))),
        );
        expect(
          _startOf(tester, byKeyInBar('search')),
          lessThan(_startOf(tester, byKeyInBar('right'))),
        );
        expect(
          _startOf(tester, byKeyInBar('more')),
          greaterThan(_startOf(tester, byKeyInBar('right'))),
        );

        await pumpWide(
          tester,
          partsBar(window: WindowSize.mobile, parts: const {'title', 'back'}),
        );
        for (final name in ['search', 'info', 'more']) {
          expect(byKeyInBar(name), findsNothing, reason: name);
        }
        expect(inBar(find.byType(StratumCaret)), findsNothing);
      },
    );
  });

  group('StratumTitleTopNavigation right side look', () {
    testWidgets(
      'desktop title at the right side draws the icon, title, badge, and '
      'info, then the actions and the caret',
      (tester) async {
        await pumpWide(
          tester,
          partsBar(
            window: WindowSize.desktop,
            position: StratumTopNavigationPosition.rightSide,
            parts: _roomyTitleParts,
            right: boxPart('right'),
            showSubMenu: true,
          ),
        );
        expect(_drawnOrder(tester, _namedParts()), [
          'icon',
          'title',
          'badge',
          'info',
          'search',
          'sort',
          'filter',
          'right',
          'more',
          'close',
          'caret',
        ]);
        expect(find.byType(StratumCloseDrawerButton), findsOneWidget);
        expect(tester.getSize(barFinder).height, greaterThanOrEqualTo(72));
      },
    );

    testWidgets(
      'mobile and right side end controls run search, sort, filter, the right '
      'slot, more, close, and the caret, mirrored in a right-to-left row',
      (tester) async {
        final looks = {
          'mobile title': partsBar(
            window: WindowSize.mobile,
            parts: _roomyTitleParts,
            right: boxPart('right'),
            showSubMenu: true,
          ),
          'right side title': partsBar(
            window: WindowSize.desktop,
            position: StratumTopNavigationPosition.rightSide,
            parts: _roomyTitleParts,
            right: boxPart('right'),
            showSubMenu: true,
          ),
        };
        const order = [
          'search',
          'sort',
          'filter',
          'right',
          'more',
          'close',
          'caret',
        ];
        for (final entry in looks.entries) {
          for (final direction in TextDirection.values) {
            await pumpWide(
              tester,
              entry.value,
              view: const Size(1000, 800),
              textDirection: direction,
            );
            final isLtr = direction == TextDirection.ltr;
            final ends = [
              for (final name in order)
                if (isLtr)
                  tester.getTopLeft(_namedParts()[name]!).dx
                else
                  -tester.getTopRight(_namedParts()[name]!).dx,
            ];
            expect(
              ends,
              orderedEquals([...ends]..sort()),
              reason: '${entry.key} ${direction.name}',
            );
          }
        }
      },
    );
  });

  testWidgets('bottom hairline renders on the desktop title bar only', (
    tester,
  ) async {
    final cases = <({Widget bar, bool drawn})>[
      (bar: _plain(window: WindowSize.desktop), drawn: true),
      (
        bar: _plain(
          window: WindowSize.desktop,
          position: StratumTopNavigationPosition.rightSide,
        ),
        drawn: false,
      ),
      (bar: _plain(), drawn: false),
      (bar: _plain(fullWidth: true), drawn: false),
    ];
    for (final (index, entry) in cases.indexed) {
      await pumpBar(tester, entry.bar);
      expect(
        _barStyle(tester).border,
        entry.drawn
            ? Border(
                bottom: BorderSide(
                  color: _tokens(tester).color.border.defaults.normal,
                  width: _hairline,
                ),
              )
            : null,
        reason: 'case $index',
      );
    }
  });

  testWidgets('a title bar with every part left out draws bare at its floor', (
    tester,
  ) async {
    final cases = <({Widget bar, double floor})>[
      (bar: _plain(window: WindowSize.desktop), floor: 64),
      (bar: _plain(), floor: 72),
      (
        bar: _plain(
          window: WindowSize.desktop,
          position: StratumTopNavigationPosition.rightSide,
        ),
        floor: 72,
      ),
    ];
    for (final (index, entry) in cases.indexed) {
      await pumpBar(tester, entry.bar);
      expect(
        tester.getSize(barFinder).height,
        entry.floor,
        reason: 'case $index',
      );
    }
  });

  testWidgets(
    'every look keeps the heights and paddings Figma draws, trimming no inset '
    'for a tap target',
    (tester) async {
      const normal = StratumTopNavigationPosition.normal;
      const rightSide = StratumTopNavigationPosition.rightSide;
      for (final (window, position) in [
        (WindowSize.mobile, normal),
        (WindowSize.desktop, normal),
        (WindowSize.desktop, rightSide),
      ]) {
        for (final primary in [true, false]) {
          final isTall = window == WindowSize.mobile || position == rightSide;
          final reason = '${window.name} ${position.name} primary $primary';
          await pumpBar(
            tester,
            _plain(
              window: window,
              position: position,
              primary: primary,
              fullWidth: true,
            ),
          );
          final space = _tokens(tester).space;
          final rowStyle = tester
              .widget<ContainerLayout>(_boxes().at(1))
              .style!;

          expect(rowStyle.minHeight, 40, reason: reason);
          if (isTall) {
            expect(
              _barStyle(tester).padding,
              EdgeInsetsDirectional.only(
                top: primary ? space.lg : space.sm,
                bottom: space.sm,
              ),
              reason: reason,
            );
            expect(
              rowStyle.padding,
              EdgeInsetsDirectional.symmetric(
                horizontal: position == rightSide ? 8 : space.pageSpaceHalf,
              ),
              reason: reason,
            );
            expect(
              tester.getSize(barFinder).height,
              primary ? 72 : 64,
              reason: reason,
            );
          } else {
            expect(
              rowStyle.padding,
              EdgeInsetsDirectional.symmetric(
                horizontal: space.pageSpace,
                vertical: 12,
              ),
              reason: reason,
            );
            expect(tester.getSize(barFinder).height, 64, reason: reason);
          }
        }
      }
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );

  testWidgets(
    'the desktop side inset is space.xs at both widths, and the right side '
    'keeps its own',
    (tester) async {
      for (final fullWidth in [false, true]) {
        await pumpBar(
          tester,
          _plain(window: WindowSize.desktop, fullWidth: fullWidth),
        );
        final space = _tokens(tester).space;
        expect(
          _barStyle(tester).padding,
          EdgeInsetsDirectional.symmetric(horizontal: space.xs),
          reason: 'fullWidth $fullWidth',
        );
      }
      await pumpBar(
        tester,
        _plain(
          window: WindowSize.desktop,
          position: StratumTopNavigationPosition.rightSide,
        ),
      );
      final space = _tokens(tester).space;
      expect(
        _barStyle(tester).padding,
        EdgeInsetsDirectional.only(top: space.lg, bottom: space.sm),
      );
      expect(
        tester.widget<ContainerLayout>(_boxes().at(1)).style!.padding,
        const EdgeInsetsDirectional.symmetric(horizontal: 8),
      );
    },
  );

  testWidgets(
    'a filling center child leaves the desktop title bar at its floor in a '
    'bounded parent and in a Column',
    (tester) async {
      const bar = StratumTitleTopNavigation(
        windowSize: WindowSize.desktop,
        center: Center(child: SizedBox(width: 40, height: 40)),
      );
      for (final parent in [_inBoundedParent, _inColumn]) {
        await pumpBar(tester, parent(bar));
        expect(tester.getSize(barFinder).height, 64);
      }
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets(
    'content that wraps in the desktop center grows the title bar, as high in '
    'a bounded parent as in a Column',
    (tester) async {
      const bar = StratumTitleTopNavigation(
        windowSize: WindowSize.desktop,
        center: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(width: 40, height: 50),
            SizedBox(width: 40, height: 50),
          ],
        ),
      );
      await pumpBar(tester, _inColumn(bar));
      final inColumn = tester.getSize(barFinder).height;
      await pumpBar(tester, _inBoundedParent(bar));

      expect(inColumn, greaterThan(64));
      expect(tester.getSize(barFinder).height, inColumn);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets(
    'a center child that forces infinite height errors in the desktop title '
    'bar',
    (tester) async {
      const bar = StratumTitleTopNavigation(
        windowSize: WindowSize.desktop,
        center: SizedBox(width: 40, height: double.infinity),
      );
      for (final parent in [_inColumn, _inBoundedParent]) {
        final reported = <Object>[];
        final original = FlutterError.onError;
        FlutterError.onError = (details) => reported.add(details.exception);
        await pumpBar(tester, parent(bar));
        FlutterError.onError = original;

        expect(
          reported.firstOrNull.toString(),
          contains('infinite size'),
          reason: '$parent',
        );
        await tester.pumpWidget(const SizedBox.shrink());
      }
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets(
    'a mobile title bar given a 48 px platform-target search control grows by '
    'its excess and clips nothing',
    (tester) async {
      await pumpBar(
        tester,
        const StratumTitleTopNavigation(
          windowSize: WindowSize.mobile,
          fullWidth: true,
          title: 'Filters',
          actions: StratumTopNavigationActions(
            searchButton: StratumIconButton(
              icon: Icons.search,
              semanticLabel: 'Search',
              style: StratumButtonStyle.ghost,
              onPressed: noop,
            ),
          ),
        ),
        view: const Size(400, 800),
      );
      final control = tester.getRect(find.byType(StratumIconButton));
      final barRect = tester.getRect(barFinder);

      expect(control.height, 48);
      expect(barRect.height, 72 + 8);
      expect(barRect.contains(control.topLeft), isTrue);
      expect(barRect.contains(control.bottomRight), isTrue);
      expect(tester.takeException(), isNull);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets('a capped row with no room beside it keeps the minimize button '
      'clear of the back control', (tester) async {
    for (final width in [800.0, 1000.0]) {
      for (final direction in TextDirection.values) {
        await pumpWide(
          tester,
          partsBar(
            window: WindowSize.desktop,
            parts: const {'back', 'title', 'minimize'},
            fullWidth: false,
          ),
          view: Size(width, 800),
          textDirection: direction,
        );
        expect(
          tester
              .getRect(inBar(find.byWidget(barMinimizeButton)))
              .overlaps(
                tester.getRect(inBar(find.byType(StratumBackForwardButton))),
              ),
          isFalse,
          reason: '$width ${direction.name}',
        );
      }
    }
  });

  testWidgets('a minimize button that is not ghost and large asserts', (
    tester,
  ) async {
    final reports = titleReports();
    Widget bar(StratumIconButton button) => StratumTitleTopNavigation(
      windowSize: WindowSize.desktop,
      title: pageTitle,
      minimizeButton: button,
    );
    await pumpWide(tester, bar(barMinimizeButton));
    expect(reports, isEmpty);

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
    for (final (button, wrong) in [
      (filled, 'style'),
      (small, 'size'),
      (unsized, 'size'),
    ]) {
      await pumpWide(tester, bar(button));
      expect(
        reports.join(),
        allOf(contains('minimizeButton'), contains(wrong)),
      );
      expect(find.byWidget(button), findsOneWidget);
      reports.clear();
    }
  });

  testWidgets('a desktop title bar draws its actions at the end of its row', (
    tester,
  ) async {
    const order = [
      'back',
      'breadcrumbs',
      'icon',
      'title',
      'badge',
      'info',
      'center',
      'search',
      'sort',
      'filter',
      'right',
      'more',
      'close',
      'caret',
    ];
    for (final direction in TextDirection.values) {
      await pumpWide(
        tester,
        partsBar(
          window: WindowSize.desktop,
          parts: const {
            'back',
            'title',
            'icon',
            'badge',
            'info',
            'breadcrumbs',
            'search',
            'sort',
            'filter',
            'more',
            'close',
          },
          center: boxPart('center'),
          right: boxPart('right'),
          showSubMenu: true,
        ),
        textDirection: direction,
      );
      final parts = {
        ..._namedParts(),
        'back': inBar(find.byType(StratumBackForwardButton)),
      };
      final drawn = _drawnOrder(tester, {
        for (final name in order) name: parts[name]!,
      });
      expect(
        direction == TextDirection.ltr ? drawn : drawn.reversed.toList(),
        order,
        reason: direction.name,
      );
    }
  });

  testWidgets('a phone window ignores the position', (tester) async {
    final reports = titleReports();
    await pumpBar(
      tester,
      _plain(position: StratumTopNavigationPosition.rightSide, onBack: noop),
      view: const Size(400, 800),
    );

    expect(find.byType(StratumBackButton), findsOneWidget);
    expect(find.byType(StratumCloseDrawerButton), findsNothing);
    expect(reports, isEmpty);
  });

  testWidgets('a part the window does not draw is left out with no report', (
    tester,
  ) async {
    final reports = titleReports();
    const crumbs = StratumBreadcrumb(
      items: [StratumBreadcrumbItem(label: 'Home', onPressed: noop)],
    );
    const center = SizedBox(key: Key('center'), width: 40, height: 40);
    final cases = <({String name, Widget bar, Finder absent})>[
      for (final (window, position) in [
        (WindowSize.mobile, StratumTopNavigationPosition.normal),
        (WindowSize.desktop, StratumTopNavigationPosition.rightSide),
      ]) ...[
        (
          name: 'breadcrumbs ${window.name}',
          bar: StratumTitleTopNavigation(
            windowSize: window,
            position: position,
            breadcrumbs: crumbs,
          ),
          absent: find.byType(StratumBreadcrumb),
        ),
        (
          name: 'center ${window.name}',
          bar: StratumTitleTopNavigation(
            windowSize: window,
            position: position,
            center: center,
          ),
          absent: find.byKey(const Key('center')),
        ),
        (
          name: 'minimizeButton ${window.name}',
          bar: StratumTitleTopNavigation(
            windowSize: window,
            position: position,
            minimizeButton: barMinimizeButton,
          ),
          absent: find.byType(StratumIconButton),
        ),
      ],
      (
        name: 'onForward and forwardLabel with no onBack',
        bar: const StratumTitleTopNavigation(
          windowSize: WindowSize.desktop,
          forwardLabel: 'Ahead',
          onForward: noop,
        ),
        absent: find.byType(StratumBackForwardButton),
      ),
    ];
    for (final entry in cases) {
      await pumpBar(tester, entry.bar, view: const Size(1200, 800));
      expect(entry.absent, findsNothing, reason: entry.name);
      expect(reports, isEmpty, reason: entry.name);
      expect(tester.takeException(), isNull, reason: entry.name);
    }
  });

  testWidgets(
    'a centered phone title names a sort or filter button it does not show',
    (tester) async {
      final reports = titleReports();
      Widget bar(WindowSize window) => StratumTitleTopNavigation(
        windowSize: window,
        align: StratumTopNavigationAlign.center,
        title: pageTitle,
        actions: const StratumTopNavigationActions(
          sortButton: barSortButton,
          filterButton: barFilterButton,
        ),
      );
      await pumpBar(tester, bar(WindowSize.mobile), view: const Size(400, 800));

      expect(find.byType(StratumSortButton), findsNothing);
      expect(find.byType(StratumFilterButton), findsNothing);
      expect(
        reports.single,
        allOf(
          startsWith('StratumTitleTopNavigation: '),
          contains('sortButton is not shown'),
          contains('filterButton is not shown'),
        ),
      );
      reports.clear();

      await pumpBar(
        tester,
        bar(WindowSize.desktop),
        view: const Size(1200, 800),
      );

      expect(find.byType(StratumSortButton), findsOneWidget);
      expect(find.byType(StratumFilterButton), findsOneWidget);
      expect(reports, isEmpty);

      await pumpBar(tester, bar(WindowSize.mobile), view: const Size(400, 800));

      expect(find.byType(StratumSortButton), findsNothing);
      expect(find.byType(StratumFilterButton), findsNothing);
      expect(reports.single, contains('sortButton'));
    },
  );

  testWidgets('disabled actions stay disabled in the bar', (tester) async {
    for (final (window, disabled) in [
      for (final window in [WindowSize.mobile, WindowSize.desktop])
        for (final disabled in [false, true]) (window, disabled),
    ]) {
      var taps = 0;
      await pumpBar(
        tester,
        StratumTitleTopNavigation(
          windowSize: window,
          title: pageTitle,
          actions: StratumTopNavigationActions(
            disabled: disabled,
            sortButton: StratumSortButton(
              semanticLabel: 'Sort',
              onPressed: () => taps++,
            ),
          ),
        ),
        view: const Size(1200, 800),
      );
      expect(tester.takeException(), isNull, reason: window.name);

      await tester.tap(find.byType(StratumSortButton), warnIfMissed: false);

      expect(
        taps,
        disabled ? 0 : 1,
        reason: '${window.name} disabled $disabled',
      );
    }
  });

  testWidgets('focus in the center and the actions stays while the minimize '
      'button comes and goes', (tester) async {
    final center = FocusNode(debugLabel: 'center');
    final right = FocusNode(debugLabel: 'right');
    addTearDown(center.dispose);
    addTearDown(right.dispose);
    Widget bar(StratumIconButton? minimizeButton) => keyboardHost(
      StratumTitleTopNavigation(
        windowSize: WindowSize.desktop,
        minimizeButton: minimizeButton,
        title: pageTitle,
        center: focusStop(center),
        actions: StratumTopNavigationActions(right: focusStop(right)),
      ),
    );
    for (final node in [center, right]) {
      await tester.pumpWidget(const SizedBox.shrink());
      await pumpHost(tester, bar(null), view: wideView);
      node.requestFocus();
      await tester.pump();

      for (final button in [barMinimizeButton, null]) {
        await tester.pumpWidget(bar(button));
        await tester.pumpAndSettle();

        expect(node.hasPrimaryFocus, isTrue, reason: node.debugLabel);
      }
    }
  });

  testWidgets('focus in the actions stays while a minimize button title bar '
      'crosses the phone breakpoint', (tester) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    final bar = StratumTitleTopNavigation(
      minimizeButton: barMinimizeButton,
      title: pageTitle,
      actions: StratumTopNavigationActions(right: focusStop(focus)),
    );
    await pumpHost(tester, keyboardHost(bar), view: wideView);
    focus.requestFocus();
    await tester.pump();

    for (final view in [phoneView, wideView]) {
      tester.view.physicalSize = view;
      await tester.pumpAndSettle();

      expect(focus.hasPrimaryFocus, isTrue, reason: '$view');
    }
  });
}
