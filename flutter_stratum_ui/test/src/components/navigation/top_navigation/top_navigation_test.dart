import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/semantics.dart' show SemanticsNode;

import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/breadcrumb/stratum_breadcrumb_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/back_button.dart';
import 'package:flutter_stratum_ui/src/components/control/back_forward_button/back_forward_button.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/close_button/close_button.dart';
import 'package:flutter_stratum_ui/src/components/control/close_drawer_button/close_drawer_button.dart';
import 'package:flutter_stratum_ui/src/components/control/filter_button/filter_button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/control/sort_button/sort_button.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb.dart';
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb_trailing_separator.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_options.dart';
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/typography/dimension.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _hairline = 0.5;

Widget _bar({
  WindowSize? windowSize,
  StratumTopNavigationType type = StratumTopNavigationType.base,
  StratumTopNavigationPosition position = StratumTopNavigationPosition.normal,
  bool fullWidth = false,
  bool primary = true,
  Widget? left,
  Widget? center,
  Widget? right,
}) => StratumTopNavigation(
  windowSize: windowSize,
  type: type,
  position: position,
  fullWidth: fullWidth,
  primary: primary,
  left: left,
  center: center,
  right: right,
);

void _noop() {}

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
}) => StratumTopNavigation(
  windowSize: WindowSize.mobile,
  type: StratumTopNavigationType.title,
  fullWidth: true,
  onBack: onBack,
  sortButton: sort,
  filterButton: filter,
  closeButton: close,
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
    bar: (tap) => StratumTopNavigation(
      windowSize: WindowSize.desktop,
      type: StratumTopNavigationType.title,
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
}) => StratumTopNavigation(
  windowSize: WindowSize.desktop,
  type: StratumTopNavigationType.title,
  fullWidth: true,
  backLabel: 'Previous',
  forwardLabel: 'Following',
  onBack: onBack,
  onForward: onForward,
);

typedef _Slot = Widget Function(WindowSize window, Widget slot);

/// One layout path of the bar: `bar` puts a slot child in the slot that path
/// draws, and `floor` is the height the look floors the bar at.
typedef _Path = ({String name, double floor, Widget Function(Widget) bar});

final List<_Path> _paths = [
  for (final (slotName, build) in <(String, _Slot)>[
    ('left', (window, slot) => _bar(windowSize: window, left: slot)),
    ('center', (window, slot) => _bar(windowSize: window, center: slot)),
    ('right', (window, slot) => _bar(windowSize: window, right: slot)),
  ])
    for (final (window, floor) in <(WindowSize, double)>[
      (WindowSize.desktop, 64),
      (WindowSize.mobile, 72),
    ])
      (
        name: 'base $slotName on ${window.name}',
        floor: floor,
        bar: (slot) => build(window, slot),
      ),
  (
    name: 'desktop title center',
    floor: 64,
    bar: (slot) => _bar(
      windowSize: WindowSize.desktop,
      type: StratumTopNavigationType.title,
      center: slot,
    ),
  ),
  (
    name: 'mobile search right',
    floor: 72,
    bar: (slot) => StratumTopNavigation(
      windowSize: WindowSize.mobile,
      type: StratumTopNavigationType.search,
      searchField: const StratumTextInput(
        placeholder: 'Search',
        size: WidgetSize.medium,
      ),
      right: slot,
    ),
  ),
  (
    name: 'capped base with minimizeButton left',
    floor: 64,
    bar: (slot) => StratumTopNavigation(
      windowSize: WindowSize.desktop,
      minimizeButton: const StratumIconButton(
        icon: Icons.minimize,
        semanticLabel: 'Minimize',
        style: StratumButtonStyle.ghost,
        size: WidgetSize.large,
        onPressed: _noop,
      ),
      left: slot,
    ),
  ),
];

const _filling = Center(child: SizedBox(width: 40, height: 40));
const _unboundedHeight = SizedBox(width: 40, height: double.infinity);
const _boundedHeight = 400.0;

Widget _inBoundedParent(Widget bar) => SizedBox(
  height: _boundedHeight,
  child: Align(alignment: Alignment.topCenter, child: bar),
);

Widget _inColumn(Widget bar) =>
    Column(mainAxisSize: MainAxisSize.min, children: [bar]);

final Finder _barFinder = find.byType(StratumTopNavigation);

Finder _boxes() =>
    find.descendant(of: _barFinder, matching: find.byType(ContainerLayout));

WidgetStyle _barStyle(WidgetTester tester) =>
    tester.widget<ContainerLayout>(_boxes().first).style!;

StratumTheme _tokens(WidgetTester tester) => StratumTheme.of(
  tester.element(
    find.descendant(of: _barFinder, matching: find.byType(RowLayout)).first,
  ),
);

Future<void> _pump(
  WidgetTester tester,
  Widget bar, {
  Size? view,
  TextDirection textDirection = TextDirection.ltr,
  StratumThemeData? theme,
}) async {
  if (view != null) {
    tester.view.physicalSize = view;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }
  await tester.pumpWidget(
    themedHost(bar, textDirection: textDirection, theme: theme),
  );
}

/// Every exception the framework reports while [bar] builds and lays out.
Future<List<Object>> _reportedBy(WidgetTester tester, Widget bar) async {
  final reported = <Object>[];
  final original = FlutterError.onError;
  FlutterError.onError = (details) => reported.add(details.exception);
  try {
    await _pump(tester, bar);
  } finally {
    FlutterError.onError = original;
  }
  return reported;
}

void main() {
  testWidgets(
    'windowSize maps watch and mobile to the mobile row and tablet up to the '
    'desktop row',
    (tester) async {
      const floors = {
        WindowSize.watch: 72.0,
        WindowSize.mobile: 72.0,
        WindowSize.tablet: 64.0,
        WindowSize.desktop: 64.0,
        WindowSize.bigDesktop: 64.0,
      };
      for (final entry in floors.entries) {
        await _pump(tester, _bar(windowSize: entry.key));
        final space = _tokens(tester).space;
        final isMobile =
            topNavigationPlatformOf(entry.key) == TopNavigationPlatform.mobile;
        expect(tester.getSize(_barFinder).height, entry.value);
        expect(
          _barStyle(tester).padding,
          isMobile
              ? EdgeInsetsDirectional.only(top: space.lg, bottom: space.sm)
              : EdgeInsetsDirectional.symmetric(horizontal: space.xs),
          reason: '${entry.key}',
        );
      }
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    }),
  );

  testWidgets(
    'fullWidth false caps the inner row at maxWidthContent and centres it',
    (tester) async {
      await _pump(tester, _bar(), view: const Size(1600, 900));
      final cap = _tokens(tester).layouts.maxWidthContent;
      final inner = _boxes().at(1);
      expect(tester.getSize(_barFinder).width, 1600);
      expect(tester.getSize(inner).width, cap);
      expect(tester.getTopLeft(inner).dx, (1600 - cap) / 2);
    },
  );

  testWidgets(
    'fullWidth false on a window narrower than the cap fills the bar less its '
    'padding',
    (tester) async {
      await _pump(tester, _bar(), view: const Size(800, 900));
      final inset = _tokens(tester).space.xs;
      final inner = _boxes().at(1);
      expect(tester.getSize(_barFinder).width, 800);
      expect(tester.getSize(inner).width, 800 - 2 * inset);
      expect(tester.getTopLeft(inner).dx, inset);
    },
  );

  testWidgets('theme look: the bar background follows the theme', (
    tester,
  ) async {
    Color painted() => tester
        .widgetList<DecoratedBox>(
          find.descendant(of: _barFinder, matching: find.byType(DecoratedBox)),
        )
        .map((box) => box.decoration)
        .whereType<StyleDecoration>()
        .map((decoration) => decoration.color)
        .whereType<Color>()
        .first;

    await _pump(tester, _bar(), theme: defaultThemeSet.light);
    final light = painted();
    await _pump(tester, _bar(), theme: defaultThemeSet.dark);
    await tester.pumpAndSettle();

    expect(painted(), isNot(isSameColorAs(light)));
  });

  testWidgets('fullWidth true fills the inner row', (tester) async {
    await _pump(tester, _bar(fullWidth: true), view: const Size(1600, 900));
    final inset = _tokens(tester).space.xs;
    final inner = _boxes().at(1);
    expect(tester.getSize(inner).width, 1600 - 2 * inset);
    expect(tester.getTopLeft(inner).dx, inset);
  });

  testWidgets('bottom hairline renders only on the variants that draw it', (
    tester,
  ) async {
    final cases = <({Widget bar, bool drawn})>[
      (bar: _bar(windowSize: WindowSize.desktop), drawn: true),
      (
        bar: _bar(
          windowSize: WindowSize.desktop,
          type: StratumTopNavigationType.title,
          position: StratumTopNavigationPosition.rightSide,
        ),
        drawn: false,
      ),
      (
        bar: _bar(
          windowSize: WindowSize.mobile,
          type: StratumTopNavigationType.title,
        ),
        drawn: false,
      ),
      (bar: _bar(windowSize: WindowSize.mobile, fullWidth: true), drawn: true),
      (bar: _bar(windowSize: WindowSize.mobile), drawn: false),
    ];
    for (final (index, entry) in cases.indexed) {
      await _pump(tester, entry.bar);
      final border = _barStyle(tester).border;
      if (entry.drawn) {
        expect(
          border,
          Border(
            bottom: BorderSide(
              color: _tokens(tester).color.border.defaults.normal,
              width: _hairline,
            ),
          ),
          reason: 'case $index',
        );
      } else {
        expect(border, isNull, reason: 'case $index');
      }
    }
  });

  testWidgets('null slots render an empty bar at the variant floor', (
    tester,
  ) async {
    final cases = <({Widget bar, double floor})>[
      for (final type in StratumTopNavigationType.values) ...[
        (
          bar: _bar(
            windowSize: WindowSize.desktop,
            type: type,
            position: type == StratumTopNavigationType.search
                ? StratumTopNavigationPosition.rightSide
                : StratumTopNavigationPosition.normal,
          ),
          floor:
              type == StratumTopNavigationType.brand ||
                  type == StratumTopNavigationType.search
              ? 72
              : 64,
        ),
        (bar: _bar(windowSize: WindowSize.mobile, type: type), floor: 72),
      ],
      (
        bar: _bar(
          windowSize: WindowSize.desktop,
          type: StratumTopNavigationType.title,
          position: StratumTopNavigationPosition.rightSide,
        ),
        floor: 72,
      ),
    ];
    for (final (index, entry) in cases.indexed) {
      await _pump(tester, entry.bar);
      expect(
        tester.getSize(_barFinder).height,
        entry.floor,
        reason: 'case $index',
      );
    }
  });

  testWidgets('a bar that is not primary draws the mobile title bar 64 high '
      'with its row 12 from the top, and primary stays 72 high', (
    tester,
  ) async {
    Widget bar({required bool primary}) => StratumTopNavigation(
      title: 'Filters',
      windowSize: WindowSize.mobile,
      type: StratumTopNavigationType.title,
      fullWidth: true,
      primary: primary,
      onBack: () {},
    );
    final back = find.byType(StratumBackButton);

    await _pump(tester, bar(primary: true));
    expect(tester.getSize(_barFinder).height, 72);
    expect(tester.getSize(back), const Size(40, 40));

    await _pump(tester, bar(primary: false));
    expect(tester.getSize(_barFinder).height, 64);
    expect(tester.getTopLeft(back).dy - tester.getTopLeft(_barFinder).dy, 12);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets(
    'the bar keeps the insets Figma draws, so the drawn 40 px Back and pair '
    'sit at the same place on every platform',
    (tester) async {
      Widget titleBar({required bool primary}) => StratumTopNavigation(
        title: 'Filters',
        windowSize: WindowSize.mobile,
        type: StratumTopNavigationType.title,
        fullWidth: true,
        primary: primary,
        onBack: () {},
      );
      final back = find.byType(StratumBackButton);

      for (final primary in [true, false]) {
        await _pump(tester, titleBar(primary: primary));
        expect(tester.getSize(_barFinder).height, primary ? 72 : 64);
        expect(
          tester.getTopLeft(back).dy - tester.getTopLeft(_barFinder).dy,
          primary ? 20 : 12,
          reason: 'primary $primary',
        );
        expect(tester.getSize(back), const Size(40, 40));
      }

      await _pump(
        tester,
        StratumTopNavigation(
          title: 'Filters',
          type: StratumTopNavigationType.title,
          windowSize: WindowSize.desktop,
          onBack: () {},
          onForward: () {},
        ),
      );
      final pair = find.byType(StratumBackForwardButton);
      expect(tester.getSize(_barFinder).height, 64);
      expect(tester.getTopLeft(pair).dy - tester.getTopLeft(_barFinder).dy, 12);
      expect(tester.getSize(pair), const Size(80, 40));
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    }),
  );

  testWidgets(
    'every look keeps the heights and paddings Figma draws, trimming no inset '
    'for a tap target',
    (tester) async {
      const normal = StratumTopNavigationPosition.normal;
      const rightSide = StratumTopNavigationPosition.rightSide;
      final looks = [
        for (final type in StratumTopNavigationType.values)
          (type, WindowSize.mobile, normal),
        (StratumTopNavigationType.base, WindowSize.desktop, normal),
        (StratumTopNavigationType.brand, WindowSize.desktop, normal),
        (StratumTopNavigationType.title, WindowSize.desktop, normal),
        (StratumTopNavigationType.title, WindowSize.desktop, rightSide),
        (StratumTopNavigationType.search, WindowSize.desktop, rightSide),
      ];
      for (final (type, window, position) in looks) {
        for (final primary in [true, false]) {
          final isMobile = window == WindowSize.mobile;
          final isTall =
              isMobile || position == StratumTopNavigationPosition.rightSide;
          final reason =
              '${type.name} ${window.name} ${position.name} '
              'primary $primary';
          await _pump(
            tester,
            _bar(
              windowSize: window,
              type: type,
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
                start: isMobile && type == StratumTopNavigationType.brand
                    ? space.pageSpaceHalf
                    : 0,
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
              tester.getSize(_barFinder).height,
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
            expect(
              tester.getSize(_barFinder).height,
              type == StratumTopNavigationType.brand ? 72 : 64,
              reason: reason,
            );
          }
        }
      }
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );

  testWidgets('primary changes nothing on a desktop bar', (tester) async {
    await _pump(tester, _bar(windowSize: WindowSize.desktop, primary: false));
    expect(tester.getSize(_barFinder).height, 64);
  });

  testWidgets('each slot keeps its own place whichever others are null', (
    tester,
  ) async {
    Widget slot(String name) => SizedBox(key: Key(name), width: 40, height: 40);
    const combos = [
      {'right'},
      {'center'},
      {'left', 'center'},
      {'left', 'right'},
      {'left', 'center', 'right'},
    ];
    for (final direction in TextDirection.values) {
      final isLtr = direction == TextDirection.ltr;
      for (final combo in combos) {
        await _pump(
          tester,
          _bar(
            windowSize: WindowSize.desktop,
            type: StratumTopNavigationType.base,
            fullWidth: true,
            left: combo.contains('left') ? slot('left') : null,
            center: combo.contains('center') ? slot('center') : null,
            right: combo.contains('right') ? slot('right') : null,
          ),
          view: const Size(400, 800),
          textDirection: direction,
        );
        final space = _tokens(tester).space;
        final inset = space.xs + space.pageSpace;
        final reason = '$direction $combo';
        for (final name in combo) {
          final box = find.byKey(Key(name));
          final startEdge = isLtr
              ? tester.getTopLeft(box).dx
              : 400 - tester.getTopRight(box).dx;
          final endEdge = isLtr
              ? 400 - tester.getTopRight(box).dx
              : tester.getTopLeft(box).dx;
          switch (name) {
            case 'left':
              expect(startEdge, inset, reason: reason);
            case 'right':
              expect(endEdge, inset, reason: reason);
            case 'center':
              expect(tester.getTopLeft(box).dx, 180, reason: reason);
          }
        }
      }
    }
  });

  testWidgets(
    'padding rows follow the variant: brand start, title width, '
    'right side',
    (tester) async {
      final cases =
          <
            ({
              Widget bar,
              EdgeInsetsDirectional Function(StratumTheme) barPadding,
              EdgeInsetsDirectional Function(StratumTheme) rowPadding,
            })
          >[
            (
              bar: _bar(
                windowSize: WindowSize.mobile,
                type: StratumTopNavigationType.brand,
              ),
              barPadding: (t) => EdgeInsetsDirectional.only(
                top: t.space.lg,
                bottom: t.space.sm,
                start: t.space.pageSpaceHalf,
              ),
              rowPadding: (t) => EdgeInsetsDirectional.symmetric(
                horizontal: t.space.pageSpaceHalf,
              ),
            ),
            (
              bar: _bar(
                windowSize: WindowSize.desktop,
                type: StratumTopNavigationType.title,
              ),
              barPadding: (t) =>
                  EdgeInsetsDirectional.symmetric(horizontal: t.space.xs2),
              rowPadding: (t) => EdgeInsetsDirectional.symmetric(
                horizontal: t.space.pageSpace,
                vertical: 12,
              ),
            ),
            (
              bar: _bar(
                windowSize: WindowSize.desktop,
                type: StratumTopNavigationType.title,
                fullWidth: true,
              ),
              barPadding: (t) =>
                  EdgeInsetsDirectional.symmetric(horizontal: t.space.xs),
              rowPadding: (t) => EdgeInsetsDirectional.symmetric(
                horizontal: t.space.pageSpace,
                vertical: 12,
              ),
            ),
            (
              bar: _bar(
                windowSize: WindowSize.desktop,
                type: StratumTopNavigationType.title,
                position: StratumTopNavigationPosition.rightSide,
              ),
              barPadding: (t) => EdgeInsetsDirectional.only(
                top: t.space.lg,
                bottom: t.space.sm,
              ),
              rowPadding: (t) =>
                  const EdgeInsetsDirectional.symmetric(horizontal: 8),
            ),
          ];
      for (final (index, entry) in cases.indexed) {
        await _pump(tester, entry.bar);
        final theme = _tokens(tester);
        expect(
          _barStyle(tester).padding,
          entry.barPadding(theme),
          reason: 'bar $index',
        );
        expect(
          tester.widget<ContainerLayout>(_boxes().at(1)).style!.padding,
          entry.rowPadding(theme),
          reason: 'row $index',
        );
      }
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    }),
  );

  testWidgets('scrolling a sibling list leaves the bar decoration unchanged', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await _pump(
      tester,
      Column(
        children: [
          _bar(windowSize: WindowSize.desktop),
          Expanded(
            child: ListView.builder(
              controller: controller,
              itemCount: 100,
              itemBuilder: (_, index) =>
                  SizedBox(height: 40, child: Text('$index')),
            ),
          ),
        ],
      ),
    );
    List<Decoration> decorations() => [
      for (final box in tester.widgetList<DecoratedBox>(
        find.descendant(of: _barFinder, matching: find.byType(DecoratedBox)),
      ))
        box.decoration,
    ];
    final styleBefore = _barStyle(tester);
    final decorationsBefore = decorations();

    controller.jumpTo(500);
    await tester.pump();

    expect(controller.offset, 500);
    expect(_barStyle(tester), styleBefore);
    expect(decorations(), decorationsBefore);
    expect(tester.binding.transientCallbackCount, 0);
  });

  testWidgets(
    'a filling slot child leaves the bar at its floor in a bounded parent',
    (tester) async {
      for (final path in _paths) {
        await _pump(tester, _inBoundedParent(path.bar(_filling)));
        expect(
          tester.getSize(_barFinder).height,
          path.floor,
          reason: path.name,
        );
      }
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets('the bar is as high in a Column as in a bounded parent', (
    tester,
  ) async {
    for (final path in _paths) {
      await _pump(tester, _inColumn(path.bar(_filling)));
      final inColumn = tester.getSize(_barFinder).height;
      await _pump(tester, _inBoundedParent(path.bar(_filling)));
      expect(tester.getSize(_barFinder).height, inColumn, reason: path.name);
    }
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('content that wraps still grows the bar in a bounded parent', (
    tester,
  ) async {
    const twoLines = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(width: 40, height: 50),
        SizedBox(width: 40, height: 50),
      ],
    );
    for (final path in _paths) {
      await _pump(tester, _inColumn(path.bar(twoLines)));
      final inColumn = tester.getSize(_barFinder).height;
      await _pump(tester, _inBoundedParent(path.bar(twoLines)));
      final bounded = tester.getSize(_barFinder).height;
      expect(bounded, greaterThan(path.floor), reason: path.name);
      expect(bounded, inColumn, reason: path.name);
    }
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('a slot child that forces infinite height errors on every path', (
    tester,
  ) async {
    for (final path in _paths) {
      for (final parent in [_inColumn, _inBoundedParent]) {
        final reported = await _reportedBy(
          tester,
          parent(path.bar(_unboundedHeight)),
        );
        expect(
          reported.firstOrNull,
          isA<FlutterError>().having(
            (error) => error.toString(),
            'message',
            contains('infinite size'),
          ),
          reason: path.name,
        );
      }
    }
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets(
    'a tight parent below the content gets an overflow report and no clip',
    (tester) async {
      await _pump(
        tester,
        SizedBox(height: 40, child: _bar(windowSize: WindowSize.desktop)),
      );
      expect(tester.getSize(_barFinder).height, 40);
      expect(tester.getSize(_boxes().first).height, 64);
      expect(
        tester.takeException(),
        isA<FlutterError>().having(
          (error) => error.toString(),
          'message',
          contains('overflowed'),
        ),
      );
      expect(
        find.descendant(of: _barFinder, matching: find.byType(ClipRect)),
        findsNothing,
      );
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets(
    'a tight parent taller than the content keeps the bar at its floor at the '
    'top',
    (tester) async {
      await _pump(
        tester,
        SizedBox(height: 100, child: _bar(windowSize: WindowSize.desktop)),
      );
      final drawn = _boxes().first;
      expect(tester.getSize(drawn).height, 64);
      expect(tester.getTopLeft(drawn).dy, tester.getTopLeft(_barFinder).dy);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets(
    'a tight parent taller than the content gives the container node the '
    'drawn bar height',
    (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        SizedBox(height: 100, child: _bar(windowSize: WindowSize.desktop)),
      );
      final node = tester.getSemantics(
        find.descendant(of: _barFinder, matching: find.byType(Semantics)).first,
      );
      expect(node.rect.height, tester.getSize(_boxes().first).height);
      expect(tester.getSize(_barFinder).height, 100);
      handle.dispose();
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets(
    'the empty state of the UX states row holds alike in a Column and in a '
    'bounded parent',
    (tester) async {
      for (final window in [WindowSize.desktop, WindowSize.mobile]) {
        final floor = window == WindowSize.desktop ? 64.0 : 72.0;
        await _pump(tester, _inColumn(_bar(windowSize: window)));
        expect(tester.getSize(_barFinder).height, floor);
        await _pump(tester, _inBoundedParent(_bar(windowSize: window)));
        expect(tester.getSize(_barFinder).height, floor);
      }
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  group('hit-only controls', () {
    for (final control in _loneControls) {
      testWidgets(
        '${control.name} lays out at its drawn size and a tap just outside '
        'each side runs it',
        (tester) async {
          var taps = 0;
          await _pump(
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
      'a ghost large minimize button keeps its drawn 48 px, needs no growth, '
      'and keeps the bar at 64',
      (tester) async {
        var taps = 0;
        await _pump(
          tester,
          StratumTopNavigation(
            windowSize: WindowSize.desktop,
            fullWidth: true,
            minimizeButton: StratumIconButton(
              icon: Icons.minimize,
              semanticLabel: 'Minimize',
              style: StratumButtonStyle.ghost,
              size: WidgetSize.large,
              onPressed: () => taps++,
            ),
          ),
          view: const Size(1600, 800),
        );
        final rect = tester.getRect(find.byType(StratumIconButton));

        expect(rect.size, const Size(48, 48));
        expect(tester.getSize(find.byType(StratumTopNavigation)).height, 64);
        await tester.tapAt(rect.center);
        await tester.tapAt(rect.topCenter - const Offset(0, 1));
        expect(taps, 1);
      },
      variant: _touch,
    );

    testWidgets(
      'the pair lays out at its drawn 80 x 40 and a tap just outside its '
      'outer edges runs the nearer half',
      (tester) async {
        var previous = 0;
        var next = 0;
        await _pump(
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
      await _pump(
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
        await _pump(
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
        await _pump(
          tester,
          _actionsBar(
            onBack: _noop,
            sort: const StratumSortButton(
              semanticLabel: 'Sort',
              onPressed: _noop,
            ),
            filter: const StratumFilterButton(
              semanticLabel: 'Filter',
              onPressed: _noop,
            ),
            close: const StratumCloseButton(
              semanticLabel: 'Close',
              onPressed: _noop,
            ),
          ),
          view: const Size(400, 800),
        );
        await expectLater(tester, meetsGuideline(_guideline));

        await _pump(
          tester,
          const StratumTopNavigation(
            windowSize: WindowSize.desktop,
            type: StratumTopNavigationType.title,
            position: StratumTopNavigationPosition.rightSide,
            fullWidth: true,
            onBack: _noop,
          ),
          view: const Size(1600, 800),
        );
        await expectLater(tester, meetsGuideline(_guideline));

        await _pump(
          tester,
          _pairBar(onBack: _noop, onForward: _noop),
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
    Widget platformSearch() => const StratumIconButton(
      icon: Icons.search,
      semanticLabel: 'Search',
      style: StratumButtonStyle.ghost,
      onPressed: _noop,
    );

    testWidgets(
      'a mobile look given a 48 px platform-target search control grows by its '
      'excess and clips nothing',
      (tester) async {
        final cases = <String, StratumTopNavigation>{
          'title': StratumTopNavigation(
            windowSize: WindowSize.mobile,
            type: StratumTopNavigationType.title,
            fullWidth: true,
            title: 'Filters',
            searchButton: platformSearch(),
          ),
          'search': StratumTopNavigation(
            windowSize: WindowSize.mobile,
            type: StratumTopNavigationType.search,
            fullWidth: true,
            searchField: const StratumTextInput(
              placeholder: 'Search',
              size: WidgetSize.medium,
            ),
            right: platformSearch(),
          ),
        };
        for (final MapEntry(key: name, value: bar) in cases.entries) {
          await _pump(tester, bar, view: const Size(400, 800));
          final control = tester.getRect(find.byType(StratumIconButton));
          final barRect = tester.getRect(_barFinder);

          expect(control.height, 48, reason: name);
          expect(barRect.height, 72 + 8, reason: name);
          expect(barRect.contains(control.topLeft), isTrue, reason: name);
          expect(barRect.contains(control.bottomRight), isTrue, reason: name);
          expect(tester.takeException(), isNull, reason: name);
        }
      },
      variant: TargetPlatformVariant.only(TargetPlatform.android),
    );

    testWidgets('a button passed in right keeps its own platform target', (
      tester,
    ) async {
      await _pump(
        tester,
        const StratumTopNavigation(
          windowSize: WindowSize.mobile,
          type: StratumTopNavigationType.title,
          fullWidth: true,
          right: StratumButton(label: 'Save', onPressed: _noop),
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
    }) => StratumTopNavigation(
      windowSize: windowSize,
      type: StratumTopNavigationType.title,
      position: position,
      fullWidth: true,
      title: 'Title',
      icon: const Icon(Icons.home, key: iconKey),
      onBack: withBack ? _noop : null,
    );

    testWidgets('the right-side container keeps an 8 px inset on each side', (
      tester,
    ) async {
      await _pump(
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
      await _pump(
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
      await _pump(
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
      await _pump(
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
      await _pump(
        tester,
        const StratumTopNavigation(
          windowSize: WindowSize.mobile,
          type: StratumTopNavigationType.title,
          fullWidth: true,
          icon: Icon(Icons.home, key: iconKey),
          onBack: _noop,
        ),
        view: const Size(380, 800),
      );

      expect(tester.getTopLeft(find.byKey(iconKey)).dx, 54);
    });

    testWidgets('the desktop title text sits 10 px after the icon box', (
      tester,
    ) async {
      for (final direction in TextDirection.values) {
        await _pump(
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
      'the search field fills the room the fixed parts leave on a 380 px row',
      (tester) async {
        for (final window in [WindowSize.mobile, WindowSize.desktop]) {
          await _pump(
            tester,
            StratumTopNavigation(
              windowSize: window,
              type: StratumTopNavigationType.search,
              position: window == WindowSize.mobile
                  ? StratumTopNavigationPosition.normal
                  : StratumTopNavigationPosition.rightSide,
              fullWidth: true,
              onBack: _noop,
              searchField: const StratumTextInput(),
              sortButton: const StratumSortButton(
                semanticLabel: 'Sort',
                onPressed: _noop,
              ),
              filterButton: const StratumFilterButton(
                semanticLabel: 'Filter',
                onPressed: _noop,
              ),
              right: const SizedBox(key: Key('right'), width: 77, height: 40),
            ),
            view: const Size(380, 800),
          );

          final right = tester.getRect(find.byKey(const Key('right')));
          expect(
            tester.getSize(find.byType(StratumTextInput)).width,
            149,
            reason: window.name,
          );
          expect(right.left, 295, reason: window.name);
          expect(right.right, 372, reason: window.name);
        }
      },
    );

    testWidgets(
      'the desktop title keeps 12 px between the pair and the trail',
      (tester) async {
        await _pump(
          tester,
          const StratumTopNavigation(
            windowSize: WindowSize.desktop,
            type: StratumTopNavigationType.title,
            fullWidth: true,
            title: 'Title',
            onBack: _noop,
            onForward: _noop,
            breadcrumbs: StratumBreadcrumb(
              items: [
                StratumBreadcrumbItem(label: 'One', onPressed: _noop),
                StratumBreadcrumbItem(label: 'Two', onPressed: _noop),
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

    testWidgets('the mobile brand title sits 12 px after the logo', (
      tester,
    ) async {
      await _pump(
        tester,
        const StratumTopNavigation(
          windowSize: WindowSize.mobile,
          type: StratumTopNavigationType.brand,
          fullWidth: true,
          title: 'Title',
          brand: SizedBox(key: Key('logo'), width: 40, height: 40),
        ),
        view: const Size(380, 800),
      );

      final logo = tester.getRect(find.byKey(const Key('logo')));
      expect(tester.getRect(find.text('Title')).left - logo.right, 12);
    });

    testWidgets('the minimize glyph draws at the theme tertiary icon color', (
      tester,
    ) async {
      await _pump(
        tester,
        const StratumTopNavigation(
          windowSize: WindowSize.desktop,
          fullWidth: true,
          minimizeButton: StratumIconButton(
            icon: Icons.minimize,
            semanticLabel: 'Minimize',
            style: StratumButtonStyle.ghost,
            size: WidgetSize.large,
            onPressed: _noop,
          ),
        ),
        view: const Size(1200, 800),
      );

      final icon = tester.widget<Icon>(
        find.descendant(
          of: find.byType(StratumIconButton),
          matching: find.byType(Icon),
        ),
      );
      final theme = StratumTheme.of(
        tester.element(find.byType(StratumIconButton)),
      );
      expect(icon.color, theme.color.icon.defaults.tertiary);
    });

    testWidgets(
      'the desktop trail keeps its separator flush and 12 px before the title',
      (tester) async {
        for (final direction in TextDirection.values) {
          await _pump(
            tester,
            const StratumTopNavigation(
              windowSize: WindowSize.desktop,
              type: StratumTopNavigationType.title,
              fullWidth: true,
              title: 'Title',
              breadcrumbs: StratumBreadcrumb(
                items: [
                  StratumBreadcrumbItem(label: 'One', onPressed: _noop),
                  StratumBreadcrumbItem(label: 'Two', onPressed: _noop),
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
            12,
            reason: direction.name,
          );
        }
      },
    );

    testWidgets('the desktop title icon box is 20 px square', (tester) async {
      await _pump(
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
    }) => StratumTopNavigation(
      windowSize: look.$1,
      position: look.$2,
      type: StratumTopNavigationType.title,
      title: 'Filters',
      right: right,
      onBack: _noop,
      onForward: look == desktop ? _noop : null,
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
        await _pump(tester, bar(from));
        nodeOf(tester, glyphs(from).first).requestFocus();
        await tester.pump();

        await _pump(tester, bar(to));
        await tester.pump();

        expect(nodeOf(tester, glyphs(to).first).hasPrimaryFocus, isTrue);
      });
    }

    testWidgets('takes it from the forward half the phone look does not draw', (
      tester,
    ) async {
      await _pump(tester, bar(desktop));
      nodeOf(tester, glyphs(desktop).last).requestFocus();
      await tester.pump();

      await _pump(tester, bar(phone));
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
      await _pump(tester, bar(phone, right: other));
      expect(nodeOf(tester, glyphs(phone)).hasFocus, isFalse);
      focus.requestFocus();
      await tester.pump();

      await _pump(tester, bar(desktop, right: other));
      await tester.pump();

      expect(focus.hasPrimaryFocus, isTrue);
    });
  });
}
