import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/tap_target_padding.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/back_button.dart';
import 'package:flutter_stratum_ui/src/components/control/back_forward_button/back_forward_button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_options.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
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
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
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
    'the bar measures its insets to the drawn 40 px controls, so the height '
    'and the drawn Back stay put whatever the platform tap target',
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
      double drawnTop() {
        final box = tester.renderObject<RenderBox>(back);
        return box.localToGlobal(Offset.zero).dy +
            drawnRectOf(box).top -
            tester.getTopLeft(_barFinder).dy;
      }

      for (final primary in [true, false]) {
        await _pump(tester, titleBar(primary: primary));
        final reason = 'primary $primary';
        expect(tester.getSize(_barFinder).height, primary ? 72 : 64);
        expect(drawnTop(), primary ? 20 : 12, reason: reason);
        final minimum = TapTargetSize.currentMinimum;
        expect(
          tester.getSize(back).height,
          greaterThanOrEqualTo(minimum.height),
        );
        expect(tester.getSize(back).width, greaterThanOrEqualTo(minimum.width));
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
      expect(
        tester.getTopLeft(pair).dy - tester.getTopLeft(_barFinder).dy,
        12 - math.max(0, (TapTargetSize.currentMinimum.height - 40) / 2),
      );
      expect(
        tester.getSize(pair).height,
        greaterThanOrEqualTo(TapTargetSize.currentMinimum.height),
      );
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
      TargetPlatform.macOS,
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

  testWidgets('padding rows follow the variant: brand start, title width, '
      'right side', (tester) async {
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
            barPadding: (t) =>
                EdgeInsetsDirectional.only(top: t.space.lg, bottom: t.space.sm),
            rowPadding: (t) => EdgeInsetsDirectional.symmetric(
              horizontal: t.space.pageSpaceHalf,
            ),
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
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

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
}
