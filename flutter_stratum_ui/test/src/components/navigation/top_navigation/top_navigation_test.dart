import 'dart:typed_data' show Uint8List;
import 'dart:ui' show Tristate;

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_stratum_ui/src/animations/page_transition.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_picture.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/checkbox/checkbox_group.dart';
import 'package:flutter_stratum_ui/src/components/control/checkbox/left_checkbox.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_failure_line.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/horizontal_slider.dart';
import 'package:flutter_stratum_ui/src/components/disclosure/accordion/accordion.dart';
import 'package:flutter_stratum_ui/src/components/display/media/media_placeholder.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_preview_look.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_preview_surface.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/qr_code.dart';
import 'package:flutter_stratum_ui/src/components/display/step/step.dart';
import 'package:flutter_stratum_ui/src/components/display/step/steps.dart';
import 'package:flutter_stratum_ui/src/components/feedback/progress_bar/progress_bar.dart';
import 'package:flutter_stratum_ui/src/components/form/file_uploader/drop_zone.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/pin_input.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/title_top_navigation.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_actions.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_options.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/popover.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/popover_container.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip_container.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import 'top_navigation_harness.dart';

const _hairline = 0.5;

void _ignore(bool? _) {}

bool _isBar(Widget widget) =>
    widget is StratumTopNavigation || widget is StratumTitleTopNavigation;

/// The bar, or its brand constructor when [isBrand].
StratumTopNavigation _bar({
  WindowSize? windowSize,
  bool isBrand = false,
  bool fullWidth = false,
  bool primary = true,
  StratumIconButton? minimizeButton,
  Widget? left,
  Widget? brand,
  Widget? center,
  Widget? right,
}) => isBrand
    ? StratumTopNavigation.brand(
        windowSize: windowSize,
        fullWidth: fullWidth,
        primary: primary,
        minimizeButton: minimizeButton,
        brand: brand,
        center: center,
        right: right,
      )
    : StratumTopNavigation(
        windowSize: windowSize,
        fullWidth: fullWidth,
        primary: primary,
        minimizeButton: minimizeButton,
        left: left,
        center: center,
        right: right,
      );

const _touch = TargetPlatformVariant({
  TargetPlatform.android,
  TargetPlatform.iOS,
});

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
  for (final (window, floor) in <(WindowSize, double)>[
    (WindowSize.desktop, 72),
    (WindowSize.mobile, 72),
  ])
    (
      name: 'brand slot on ${window.name}',
      floor: floor,
      bar: (slot) => _bar(windowSize: window, isBrand: true, brand: slot),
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
        onPressed: noop,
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

/// The bar's own semantics node.
Finder get _barNode =>
    find.descendant(of: _barFinder, matching: find.byType(Semantics)).first;

Finder _boxes() =>
    find.descendant(of: _barFinder, matching: find.byType(ContainerLayout));

WidgetStyle _barStyle(WidgetTester tester) =>
    tester.widget<ContainerLayout>(_boxes().first).style!;

StratumTheme _tokens(WidgetTester tester) =>
    StratumTheme.of(tester.element(_barFinder));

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
            topNavigationLookOf(entry.key) == TopNavigationLook.phone;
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
    Color painted() => paintedFill(tester, _barFinder);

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
      (bar: _bar(windowSize: WindowSize.desktop, isBrand: true), drawn: true),
      (bar: _bar(windowSize: WindowSize.mobile, fullWidth: true), drawn: true),
      (bar: _bar(windowSize: WindowSize.mobile), drawn: false),
      (
        bar: _bar(
          windowSize: WindowSize.mobile,
          isBrand: true,
          fullWidth: true,
        ),
        drawn: false,
      ),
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
      (bar: _bar(windowSize: WindowSize.desktop), floor: 64),
      (bar: _bar(windowSize: WindowSize.desktop, isBrand: true), floor: 72),
      (bar: _bar(windowSize: WindowSize.mobile), floor: 72),
      (bar: _bar(windowSize: WindowSize.mobile, isBrand: true), floor: 72),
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

  testWidgets(
    'every look keeps the heights and paddings Figma draws, trimming no inset '
    'for a tap target',
    (tester) async {
      for (final window in [WindowSize.mobile, WindowSize.desktop]) {
        for (final isBrand in [false, true]) {
          for (final primary in [true, false]) {
            final isMobile = window == WindowSize.mobile;
            final reason = '${window.name} brand $isBrand primary $primary';
            await _pump(
              tester,
              _bar(
                windowSize: window,
                isBrand: isBrand,
                primary: primary,
                fullWidth: true,
              ),
            );
            final space = _tokens(tester).space;
            final rowStyle = tester
                .widget<ContainerLayout>(_boxes().at(1))
                .style!;

            expect(rowStyle.minHeight, 40, reason: reason);
            expect(
              _barStyle(tester).padding,
              isMobile
                  ? EdgeInsetsDirectional.only(
                      top: primary ? space.lg : space.sm,
                      bottom: space.sm,
                    )
                  : EdgeInsetsDirectional.symmetric(horizontal: space.xs),
              reason: reason,
            );
            expect(
              rowStyle.padding,
              isMobile
                  ? EdgeInsetsDirectional.symmetric(
                      horizontal: space.pageSpaceHalf,
                    )
                  : EdgeInsetsDirectional.symmetric(
                      horizontal: space.pageSpace,
                      vertical: 12,
                    ),
              reason: reason,
            );
            expect(
              tester.getSize(_barFinder).height,
              isMobile ? (primary ? 72 : 64) : (isBrand ? 72 : 64),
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
    'a bar with no content holds its lowest height alike in a Column and in '
    'a bounded parent',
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
  });

  group('controls outside the hit-only scope', () {
    Widget platformSearch() => const StratumIconButton(
      icon: Icons.search,
      semanticLabel: 'Search',
      style: StratumButtonStyle.ghost,
      onPressed: noop,
    );

    testWidgets(
      'a mobile look given a 48 px platform-target search control grows by its '
      'excess and clips nothing',
      (tester) async {
        final cases = <String, Widget>{
          for (final isBrand in [false, true])
            'brand $isBrand': _bar(
              windowSize: WindowSize.mobile,
              isBrand: isBrand,
              fullWidth: true,
              right: StratumTopNavigationActions(
                searchButton: platformSearch(),
              ),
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
  });

  group('Figma sizes', () {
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
            onPressed: noop,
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
  });

  testWidgets('a phone brand bar draws the brand, the center, and the right '
      'slot, with no hairline and no heading', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      _bar(
        windowSize: WindowSize.mobile,
        isBrand: true,
        fullWidth: true,
        brand: boxPart('brand'),
        center: boxPart('center'),
        right: boxPart('right'),
      ),
      view: phoneView,
    );

    for (final name in ['brand', 'center', 'right']) {
      expect(find.byKey(partKey(name)), findsOneWidget, reason: name);
    }
    expect(_barStyle(tester).border, isNull);
    expect(
      nodesUnder(tester.getSemantics(_barNode))
          .where((node) => node.getSemanticsData().flagsCollection.isHeader),
      isEmpty,
    );
    handle.dispose();
  });

  testWidgets('a phone bar leaves out the minimize button, and a desktop bar '
      'ignores the center align, with no report', (tester) async {
    final reports = captureReports('StratumTopNavigation');
    for (final isBrand in [false, true]) {
      await _pump(
        tester,
        _bar(
          windowSize: WindowSize.mobile,
          isBrand: isBrand,
          minimizeButton: barMinimizeButton,
        ),
        view: phoneView,
      );
      expect(find.byWidget(barMinimizeButton), findsNothing);
    }

    // A center that takes a share of the room it is given shows whether the
    // bar holds the center at its desktop width or lets it hug.
    const center = FractionallySizedBox(
      widthFactor: 0.5,
      child: SizedBox(key: Key('center'), height: 40),
    );
    final rects = <List<Rect>>[];
    for (final align in StratumTopNavigationAlign.values) {
      await _pump(
        tester,
        StratumTopNavigation(
          windowSize: WindowSize.desktop,
          align: align,
          left: boxPart('left'),
          center: center,
          right: boxPart('right'),
        ),
        view: const Size(600, 800),
      );
      rects.add([
        for (final name in ['left', 'center', 'right'])
          tester.getRect(find.byKey(partKey(name))),
      ]);
    }
    expect(rects.last, rects.first);
    expect(reports, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('screen reader: the bar reads as one container with its controls '
      'in row order', (tester) async {
    final handle = tester.ensureSemantics();
    Widget button(String name) => StratumIconButton(
      icon: Icons.star,
      semanticLabel: name,
      style: StratumButtonStyle.ghost,
      onPressed: noop,
    );
    await _pump(
      tester,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _bar(
            windowSize: WindowSize.desktop,
            fullWidth: true,
            minimizeButton: barMinimizeButton,
            left: button('Catalog'),
            center: button('Search'),
            right: button('Profile'),
          ),
          const Text('After the bar'),
        ],
      ),
      view: wideView,
    );

    final bar = tester.getSemantics(_barNode);
    final buttons = nodesUnder(bar).where(isButtonNode).toList();
    expect(
      [for (final node in buttons) node.label],
      ['Minimize', 'Catalog', 'Search', 'Profile'],
    );
    expect([
      for (final node in buttons)
        node.getSemanticsData().flagsCollection.isEnabled,
    ], everyElement(Tristate.isTrue));
    expect(bar.label, isEmpty);
    expect(
      nodesUnder(bar).where((node) => node.label == 'After the bar'),
      isEmpty,
    );
    handle.dispose();
  });

  testWidgets('keyboard and focus: Tab runs minimize, left, center, right', (
    tester,
  ) async {
    final nodes = [
      for (final name in ['left', 'center', 'right'])
        FocusNode(debugLabel: name),
    ];
    addTearDown(() {
      for (final node in nodes) {
        node.dispose();
      }
    });
    for (final direction in TextDirection.values) {
      await tester.pumpWidget(const SizedBox());
      await pumpHost(
        tester,
        keyboardHost(
          _bar(
            windowSize: WindowSize.desktop,
            fullWidth: true,
            minimizeButton: barMinimizeButton,
            left: focusStop(nodes[0]),
            center: focusStop(nodes[1]),
            right: focusStop(nodes[2]),
          ),
          textDirection: direction,
        ),
        view: wideView,
      );

      await tabLabels(tester, 1);
      expect(
        isWithin(
          FocusManager.instance.primaryFocus!.context! as Element,
          tester.element(find.byWidget(barMinimizeButton)),
        ),
        isTrue,
      );
      expect(await tabLabels(tester, 3), ['left', 'center', 'right']);
    }
  });

  testWidgets('contrast and labels: a brand bar with a menu text and actions '
      'passes text contrast and names each control', (tester) async {
    final handle = tester.ensureSemantics();
    Widget text(String value) => Builder(
      builder: (context) => Text(
        value,
        style: TextStyle(
          color: StratumTheme.of(context).color.text.defaults.primary,
        ),
      ),
    );
    for (final window in [WindowSize.mobile, WindowSize.desktop]) {
      await _pump(
        tester,
        _bar(
          windowSize: window,
          isBrand: true,
          brand: text('Stratum'),
          center: text('Menu'),
          right: const StratumTopNavigationActions(
            sortButton: barSortButton,
            filterButton: barFilterButton,
            closeButton: barCloseButton,
          ),
        ),
        view: window == WindowSize.mobile ? phoneView : wideView,
      );
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    }
    handle.dispose();
  });

  testWidgets('text scale: at 200 percent a phone brand bar and a desktop bar '
      'show no overflow', (tester) async {
    const caption = Text('A long caption of the brand and the menu');
    for (final (window, view) in [
      (WindowSize.mobile, phoneView),
      (WindowSize.desktop, wideView),
    ]) {
      await pumpWide(
        tester,
        _bar(
          windowSize: window,
          isBrand: window == WindowSize.mobile,
          brand: caption,
          left: caption,
          center: caption,
          right: const StratumTopNavigationActions(
            sortButton: barSortButton,
            filterButton: barFilterButton,
            closeButton: barCloseButton,
          ),
        ),
        view: view,
        textScale: 2,
      );
      expect(tester.takeException(), isNull, reason: window.name);
    }
  });

  group('slot text', () {
    const long = 'A long caption of the brand and the menu';
    const narrowView = Size(240, 800);
    const sentence =
        'A long sentence an overlay wraps over several lines because it does '
        'not fit on one line of a narrow window of the app';

    void expectOneCutLine(WidgetTester tester, String data) {
      final paragraph = tester.renderObject<RenderParagraph>(find.text(data));
      expect(paragraph.maxLines, 1);
      expect(paragraph.overflow, TextOverflow.ellipsis);
      expect(paragraph.didExceedMaxLines, isTrue);
    }

    /// The drawn lines of the text [finder] finds.
    int drawnLines(WidgetTester tester, Finder finder) {
      final paragraph = tester.renderObject<RenderParagraph>(finder);
      final boxes = paragraph.getBoxesForSelection(
        TextSelection(
          baseOffset: 0,
          extentOffset: paragraph.text.toPlainText().length,
        ),
      );
      return {for (final box in boxes) box.top}.length;
    }

    /// The text around [finder] is back to the app's own lines and overflow.
    void expectUncut(WidgetTester tester, Finder finder) {
      final defaults = DefaultTextStyle.of(tester.element(finder));
      expect(defaults.maxLines, isNull);
      expect(defaults.overflow, isNot(TextOverflow.ellipsis));
    }

    /// [pumpWide] under a `MaterialApp`, for the surfaces that push a route.
    Future<void> pumpApp(WidgetTester tester, Widget bar, Size view) {
      tester.view.physicalSize = view;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      return tester.pumpWidget(
        MaterialApp(
          home: StratumThemeApplication(
            themes: StratumThemeSet(light: fakeTheme),
            themeMode: ThemeMode.light,
            child: Center(child: bar),
          ),
        ),
      );
    }

    for (final (slotName, build) in <(String, Widget Function(Widget))>[
      ('left', (slot) => _bar(windowSize: WindowSize.mobile, left: slot)),
      (
        'brand',
        (slot) =>
            _bar(windowSize: WindowSize.mobile, isBrand: true, brand: slot),
      ),
      (
        'center',
        (slot) => _bar(
          windowSize: WindowSize.mobile,
          isBrand: true,
          brand: const Text('Acme'),
          center: slot,
        ),
      ),
      ('right', (slot) => _bar(windowSize: WindowSize.mobile, right: slot)),
      (
        'a tappable brand',
        (slot) => _bar(
          windowSize: WindowSize.mobile,
          isBrand: true,
          brand: StratumInkWell(onTap: noop, child: slot),
        ),
      ),
      (
        'a tappable center',
        (slot) => _bar(
          windowSize: WindowSize.mobile,
          isBrand: true,
          brand: const Text('Acme'),
          center: StratumInkWell(onTap: noop, child: slot),
        ),
      ),
      (
        'actions right',
        (slot) => _bar(
          windowSize: WindowSize.mobile,
          right: StratumTopNavigationActions(right: slot),
        ),
      ),
      (
        'title center',
        (slot) => StratumTitleTopNavigation(
          windowSize: WindowSize.desktop,
          center: slot,
        ),
      ),
    ]) {
      testWidgets('a long text in $slotName draws on one line with an ellipsis '
          'and keeps the bar height', (tester) async {
        for (final direction in TextDirection.values) {
          for (final scale in [1.0, 2.0]) {
            Future<double> heightWith(String data) async {
              await pumpWide(
                tester,
                build(Text(data)),
                view: narrowView,
                textScale: scale,
                textDirection: direction,
              );
              return tester.getSize(find.byWidgetPredicate(_isBar)).height;
            }

            final short = await heightWith('Ab');
            final reason = '${direction.name} at $scale';
            expect(await heightWith(long), short, reason: reason);
            expectOneCutLine(tester, long);
          }
        }
      });
    }

    testWidgets('an app text with its own maxLines still wraps', (
      tester,
    ) async {
      await pumpWide(
        tester,
        _bar(
          windowSize: WindowSize.mobile,
          isBrand: true,
          center: const Text(long, maxLines: 2),
        ),
        view: narrowView,
      );
      final paragraph = tester.renderObject<RenderParagraph>(find.text(long));
      final lines = paragraph.getBoxesForSelection(
        const TextSelection(baseOffset: 0, extentOffset: long.length),
      );
      expect({for (final box in lines) box.top}, hasLength(2));
    });

    testWidgets('a tooltip opened from a slot wraps its own text', (
      tester,
    ) async {
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      await pumpWide(
        tester,
        _bar(
          windowSize: WindowSize.mobile,
          left: StratumSimpleTooltipContainer(
            triggerLabel: 'Help',
            text: sentence,
            controller: controller,
            child: const Text('Help'),
          ),
        ),
        view: phoneView,
      );
      controller.open();
      await tester.pumpAndSettle();
      expectUncut(tester, find.text(sentence));
    });

    testWidgets('a popover opened from a slot wraps its own text', (
      tester,
    ) async {
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      await pumpWide(
        tester,
        _bar(
          windowSize: WindowSize.mobile,
          left: StratumPopoverContainer(
            triggerLabel: 'Open',
            controller: controller,
            popover: const StratumPopover(description: sentence),
            child: const Text('Open'),
          ),
        ),
        view: phoneView,
      );
      controller.open();
      await tester.pumpAndSettle();
      expect(drawnLines(tester, find.text(sentence)), greaterThan(1));
    });

    testWidgets("a pin input's error in a slot wraps", (tester) async {
      await pumpWide(
        tester,
        _bar(
          windowSize: WindowSize.mobile,
          isBrand: true,
          center: const StratumPinInput(
            semanticLabel: 'Code',
            errorText: sentence,
          ),
        ),
        view: phoneView,
      );
      await tester.pumpAndSettle();
      expect(drawnLines(tester, find.text(sentence)), greaterThan(1));
    });

    testWidgets("an app's own one-line default around a field outside a bar "
        'still holds', (tester) async {
      await pumpWide(
        tester,
        DefaultTextStyle.merge(
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          child: const SizedBox(
            width: 300,
            child: StratumTextInput(errorText: sentence),
          ),
        ),
        view: phoneView,
      );
      await tester.pumpAndSettle();
      expect(drawnLines(tester, find.text(sentence)), 1);
    });

    testWidgets('a page pushed from a slot with its themes wraps its text', (
      tester,
    ) async {
      late BuildContext slotContext;
      await pumpApp(
        tester,
        _bar(
          windowSize: WindowSize.mobile,
          left: Builder(
            builder: (context) {
              slotContext = context;
              return const Text('Open');
            },
          ),
        ),
        phoneView,
      );
      // The push completes only when the page pops.
      Navigator.of(slotContext)
          .push(
            PageTransition<void>(
              type: ScreenTransitionType.fade,
              inheritTheme: true,
              ctx: slotContext,
              child: const Align(child: Text(sentence)),
            ),
          )
          .ignore();
      await tester.pumpAndSettle();
      expect(drawnLines(tester, find.text(sentence)), greaterThan(1));
    });

    for (final (name, control, message) in <(String, Widget, String)>[
      (
        'checkbox error',
        const StratumLeftCheckbox(
          value: false,
          label: long,
          errorText: sentence,
          onChanged: _ignore,
        ),
        sentence,
      ),
      (
        'checkbox helper',
        const StratumLeftCheckbox(
          value: false,
          label: long,
          helperText: sentence,
          onChanged: _ignore,
        ),
        sentence,
      ),
      (
        'drop zone error',
        const StratumDropZone(errorText: sentence, onPressed: noop),
        sentence,
      ),
      (
        'drop zone helper',
        const StratumDropZone(helperText: sentence, onPressed: noop),
        sentence,
      ),
      (
        'accordion helper',
        const StratumAccordion.text(
          label: 'Row',
          content: 'Body',
          helperText: sentence,
        ),
        sentence,
      ),
      (
        'step description',
        const StratumSteps(
          axis: Axis.vertical,
          steps: [
            StratumStep(title: 'Step', description: sentence, onPressed: noop),
          ],
        ),
        sentence,
      ),
      (
        'checkbox group helper',
        const StratumCheckboxGroup(
          groupLabel: 'Group',
          groupHelperText: sentence,
          children: [],
        ),
        sentence,
      ),
      (
        'slider helper',
        const StratumHorizontalSlider(
          value: 1,
          helperText: sentence,
          semanticLabel: 'Volume',
        ),
        sentence,
      ),
      (
        'progress bar helper',
        const StratumProgressBar(value: 0.5, helperText: sentence),
        sentence,
      ),
      (
        'progress bar outcome',
        const StratumProgressBar(
          feedbackState: FeedbackState.negative,
          errorMessage: sentence,
        ),
        sentence,
      ),
      (
        'media failure line',
        const SizedBox(
          width: 200,
          child: MediaFailureLine(
            message: sentence,
            messageStyle: TextStyle(fontSize: 14),
            retryLabel: 'Retry',
            gap: 4,
            size: WidgetSize.small,
            onRetry: null,
          ),
        ),
        sentence,
      ),
      (
        'code state message',
        const StratumQrCode(data: 'a', expired: true, expiredText: sentence),
        sentence,
      ),
      (
        'media placeholder label',
        const SizedBox(
          width: 200,
          height: 200,
          child: MediaPlaceholder(
            icon: Icons.image,
            showIcon: false,
            label: sentence,
          ),
        ),
        sentence,
      ),
      (
        'cannot preview message',
        SizedBox(
          width: 320,
          height: 320,
          child: MediaPreviewSurface(
            look: MediaPreviewLook.image,
            item: MediaViewerItem.image(MemoryImage(Uint8List(0))),
            tag: 'slot',
            ground: MediaGroundPictureLink(),
            isFailed: true,
            cannotPreviewLabel: sentence,
          ),
        ),
        sentence,
      ),
    ]) {
      testWidgets('the $name of a control in a slot wraps', (tester) async {
        await pumpWide(
          tester,
          _bar(windowSize: WindowSize.mobile, isBrand: true, center: control),
          view: phoneView,
        );
        await tester.pumpAndSettle();
        expect(drawnLines(tester, find.text(message)), greaterThan(1));
        if (control is StratumLeftCheckbox) {
          expect(drawnLines(tester, find.text(long)), 1);
        }
      });
    }

    testWidgets('a button label in a slot draws one line', (tester) async {
      await pumpWide(
        tester,
        _bar(
          windowSize: WindowSize.mobile,
          isBrand: true,
          center: const StratumButton(label: long, onPressed: noop),
        ),
        view: phoneView,
      );
      await tester.pumpAndSettle();
      expect(drawnLines(tester, find.text(long)), 1);
    });

    testWidgets('the message of a text field in center stays whole', (
      tester,
    ) async {
      await pumpWide(
        tester,
        _bar(
          windowSize: WindowSize.mobile,
          isBrand: true,
          center: const StratumTextInput(errorText: sentence),
        ),
        view: phoneView,
      );
      await tester.pumpAndSettle();
      expectUncut(tester, find.text(sentence));
      await tester.enterText(find.byType(EditableText), 'abc');
      expect(find.text('abc'), findsOneWidget);
    });
  });

  testWidgets(
    'target size: the minimize button of a desktop bar meets the platform '
    'guideline',
    (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        _bar(
          windowSize: WindowSize.desktop,
          fullWidth: true,
          minimizeButton: barMinimizeButton,
        ),
        view: wideView,
      );
      await expectLater(
        tester,
        meetsGuideline(guidelineOf(defaultTargetPlatform)),
      );
      handle.dispose();
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    }),
  );

  testWidgets('mouse cursor: the minimize button shows the adaptive clickable '
      'cursor and the bar itself none', (tester) async {
    final tapSurface = await plainInkWellCursor(tester, themedHost);
    await _pump(
      tester,
      withCursorSentinel(
        _bar(
          windowSize: WindowSize.desktop,
          fullWidth: true,
          minimizeButton: barMinimizeButton,
        ),
      ),
      view: wideView,
    );
    expect(
      await cursorAt(
        tester,
        tester.getCenter(find.byWidget(barMinimizeButton)),
      ),
      tapSurface,
    );
    expect(
      await cursorAt(tester, tester.getCenter(_barFinder)),
      sentinelCursor,
    );
  });

  testWidgets(
    'system bar icons: on a phone page the status bar icons hold 3:1 on the '
    'bar in light and dark mode',
    (tester) => expectStatusIconsHold(
      tester,
      const StratumTopNavigation.brand(windowSize: WindowSize.mobile),
      _barFinder,
    ),
  );

  testWidgets('typed text and focus in the center stay while a minimize button '
      'bar crosses the phone breakpoint', (tester) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    final bar = _bar(
      minimizeButton: barMinimizeButton,
      center: StratumTextInput(focusNode: focus),
    );
    await pumpHost(tester, keyboardHost(bar), view: wideView);
    await tester.enterText(find.byType(EditableText), 'typed');
    focus.requestFocus();
    await tester.pump();

    for (final view in [phoneView, wideView]) {
      tester.view.physicalSize = view;
      await tester.pumpAndSettle();

      expect(find.text('typed'), findsOneWidget, reason: '$view');
      expect(focus.hasFocus, isTrue, reason: '$view');
    }
  });

  testWidgets('typed text and focus in every part stay while the minimize '
      'button comes and goes', (tester) async {
    for (final isBrand in [false, true]) {
      for (final part in ['start', 'center', 'right']) {
        final focus = FocusNode();
        addTearDown(focus.dispose);
        final field = SizedBox(
          width: 160,
          child: StratumTextInput(focusNode: focus),
        );
        Widget bar(StratumIconButton? minimizeButton) => keyboardHost(
          _bar(
            windowSize: WindowSize.desktop,
            isBrand: isBrand,
            minimizeButton: minimizeButton,
            left: part == 'start' ? field : null,
            brand: part == 'start' ? field : null,
            center: part == 'center' ? field : null,
            right: part == 'right' ? field : null,
          ),
        );
        final reason = '${isBrand ? 'brand' : 'base'} $part';
        await tester.pumpWidget(const SizedBox.shrink());
        await pumpHost(tester, bar(null), view: wideView);
        await tester.enterText(find.byType(EditableText), 'typed');
        focus.requestFocus();
        await tester.pump();

        for (final button in [barMinimizeButton, null]) {
          await tester.pumpWidget(bar(button));
          await tester.pumpAndSettle();

          expect(find.text('typed'), findsOneWidget, reason: reason);
          expect(focus.hasFocus, isTrue, reason: reason);
        }
      }
    }
  });

  testWidgets('keyboard and focus: the focused minimize button paints its '
      'whole ring, unlike idle, in a capped and a full bar', (tester) async {
    for (final fullWidth in [false, true]) {
      await expectPaintedFocusRing(
        tester,
        _bar(
          windowSize: WindowSize.desktop,
          fullWidth: fullWidth,
          minimizeButton: barMinimizeButton,
        ),
        find.byWidget(barMinimizeButton),
      );
    }
  });
}
