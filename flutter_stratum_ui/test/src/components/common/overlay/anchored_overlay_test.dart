import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/list_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/anchored_overlay.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_fade.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_host_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_placement.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_registry.dart';
import 'package:flutter_stratum_ui/src/components/common/tap_target_padding.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../fakes/fake_stratum_theme.dart';

const _black = Color(0xFF000000);
const _triggerKey = Key('trigger');
const _bubbleKey = Key('bubble');
const _bubbleSize = Size(120, 40);
const _triggerSize = Size(60, 40);
const _gap = 6.0;
const _phone = Size(400, 800);

Widget _trigger() => SizedBox.fromSize(key: _triggerKey, size: _triggerSize);

Widget _bubble(
  BuildContext context,
  StratumOverlaySide side,
  double arrowOffset,
) => SizedBox.fromSize(key: _bubbleKey, size: _bubbleSize);

AnchoredOverlay _anchored(
  StratumOverlayController controller, {
  StratumOverlaySide side = StratumOverlaySide.bottom,
  OverlayKind kind = OverlayKind.tooltip,
  OverlayChildBuilder builder = _bubble,
  VoidCallback? onEscape,
  Widget? child,
  bool matchTriggerWidth = false,
}) => AnchoredOverlay(
  controller: controller,
  side: side,
  kind: kind,
  gap: _gap,
  matchTriggerWidth: matchTriggerWidth,
  overlayBuilder: builder,
  onEscape: onEscape,
  child: child ?? _trigger(),
);

Widget _app(
  Widget home, {
  ThemeMode mode = ThemeMode.light,
  TextDirection? direction,
}) => WidgetsApp(
  color: _black,
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  builder: (context, child) {
    final themed = StratumThemeApplication(
      themes: defaultThemeSet,
      themeMode: mode,
      child: child!,
    );
    return direction == null
        ? themed
        : Directionality(textDirection: direction, child: themed);
  },
  home: Focus(autofocus: true, child: home),
);

void _view(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Finder get _bubbleFinder => find.byKey(_bubbleKey);

/// The placement the shared rules give the bubble for the trigger now on
/// screen, in a view of the test's current size.
OverlayPlacement _expected(WidgetTester tester, StratumOverlaySide side) =>
    placeOverlay(
      trigger: tester.getRect(find.byKey(_triggerKey)),
      content: _bubbleSize,
      safeArea: Offset.zero & tester.view.physicalSize,
      preferred: side,
      direction: TextDirection.ltr,
      gap: _gap,
    );

void main() {
  late StratumOverlayController controller;

  setUp(() {
    controller = StratumOverlayController();
    addTearDown(controller.dispose);
  });

  testWidgets('a tooltip hidden with its control does not come back over one '
      'that opened meanwhile', (tester) async {
    final other = StratumOverlayController();
    addTearDown(other.dispose);
    const otherKey = Key('other bubble');
    Future<void> pump({required bool isShown}) async {
      await tester.pumpWidget(
        _app(
          Column(
            children: [
              OverlayHostVisibility(
                isShown: isShown,
                child: _anchored(controller),
              ),
              _anchored(
                other,
                builder: (_, _, _) =>
                    SizedBox.fromSize(key: otherKey, size: _bubbleSize),
                child: const SizedBox(width: 60, height: 40),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await pump(isShown: true);
    controller.open();
    await tester.pumpAndSettle();
    expect(_bubbleFinder, findsOneWidget);

    await pump(isShown: false);
    expect(_bubbleFinder, findsNothing);
    other.open();
    await tester.pumpAndSettle();
    await pump(isShown: true);

    expect(find.byKey(otherKey), findsOneWidget);
    expect(_bubbleFinder, findsNothing);
    expect(controller.isOpen, isFalse);
  });

  for (final kind in [OverlayKind.popover, OverlayKind.menu]) {
    testWidgets('a tooltip hidden with its control stays closed once a '
        '${kind.name} opened meanwhile, also after that one closed', (
      tester,
    ) async {
      final panel = StratumOverlayController();
      addTearDown(panel.dispose);
      Future<void> pump({required bool isShown}) async {
        await tester.pumpWidget(
          _app(
            Column(
              children: [
                OverlayHostVisibility(
                  isShown: isShown,
                  child: _anchored(controller),
                ),
                _anchored(
                  panel,
                  kind: kind,
                  builder: (_, _, _) => const SizedBox(width: 120, height: 40),
                  child: const SizedBox(width: 60, height: 40),
                ),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      await pump(isShown: true);
      controller.open();
      await tester.pumpAndSettle();
      await pump(isShown: false);
      panel.open();
      await tester.pumpAndSettle();
      panel.close();
      await tester.pumpAndSettle();
      await pump(isShown: true);

      expect(_bubbleFinder, findsNothing);
      expect(controller.isOpen, isFalse);
    });
  }

  group('placement', () {
    testWidgets('hands the builder the side and pointer offset and places '
        'the bubble at the origin', (tester) async {
      _view(tester, _phone);
      StratumOverlaySide? seenSide;
      double? seenOffset;
      await tester.pumpWidget(
        _app(
          Center(
            child: _anchored(
              controller,
              builder: (context, side, arrowOffset) {
                seenSide = side;
                seenOffset = arrowOffset;
                return _bubble(context, side, arrowOffset);
              },
            ),
          ),
        ),
      );

      controller.open();
      await tester.pump();

      final expected = _expected(tester, StratumOverlaySide.bottom);
      expect(seenSide, expected.side);
      expect(seenOffset, expected.arrowOffset);
      expect(tester.getTopLeft(_bubbleFinder), expected.origin);
    });

    testWidgets('flips to the opposite side on the first frame when the '
        'preferred side lacks room', (tester) async {
      _view(tester, _phone);
      final sides = <StratumOverlaySide>[];
      await tester.pumpWidget(
        _app(
          Align(
            alignment: Alignment.topCenter,
            child: _anchored(
              controller,
              side: StratumOverlaySide.top,
              builder: (context, side, arrowOffset) {
                sides.add(side);
                return _bubble(context, side, arrowOffset);
              },
            ),
          ),
        ),
      );

      controller.open();
      await tester.pump();

      expect(sides.last, StratumOverlaySide.bottom);
      expect(
        tester.getTopLeft(_bubbleFinder).dy,
        tester.getBottomLeft(find.byKey(_triggerKey)).dy + _gap,
      );
    });

    testWidgets('matchTriggerWidth gives the overlay the width the trigger '
        'draws', (tester) async {
      _view(tester, _phone);
      await tester.pumpWidget(
        _app(
          Center(
            child: _anchored(
              controller,
              kind: OverlayKind.menu,
              matchTriggerWidth: true,
            ),
          ),
        ),
      );

      controller.open();
      await tester.pumpAndSettle();

      expect(tester.getSize(_bubbleFinder).width, _triggerSize.width);
      expect(
        tester.getTopLeft(_bubbleFinder).dx,
        tester.getTopLeft(find.byKey(_triggerKey)).dx,
      );
    });

    testWidgets('matchTriggerWidth keeps the overlay inside the window edge '
        'when the trigger is wider than the window', (tester) async {
      _view(tester, _phone);
      await tester.pumpWidget(
        _app(
          Center(
            child: _anchored(
              controller,
              kind: OverlayKind.menu,
              matchTriggerWidth: true,
              child: const SizedBox(key: _triggerKey, width: 500, height: 40),
            ),
          ),
        ),
      );

      controller.open();
      await tester.pumpAndSettle();

      final bubble = tester.getRect(_bubbleFinder);
      expect(bubble.left, greaterThanOrEqualTo(overlayScreenMargin));
      expect(
        bubble.right,
        lessThanOrEqualTo(_phone.width - overlayScreenMargin),
      );
    });

    testWidgets('matchTriggerWidth leaves the width alone on a start or end '
        'side', (tester) async {
      _view(tester, _phone);
      await tester.pumpWidget(
        _app(
          Center(
            child: _anchored(
              controller,
              side: StratumOverlaySide.end,
              kind: OverlayKind.menu,
              matchTriggerWidth: true,
            ),
          ),
        ),
      );

      controller.open();
      await tester.pumpAndSettle();

      expect(tester.getSize(_bubbleFinder).width, _bubbleSize.width);
    });

    testWidgets('follows a trigger that scrolls', (tester) async {
      _view(tester, _phone);
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await tester.pumpWidget(
        _app(
          SingleChildScrollView(
            controller: scroll,
            child: Column(
              textDirection: TextDirection.ltr,
              children: [
                const SizedBox(height: 300),
                _anchored(controller),
                const SizedBox(height: 2000),
              ],
            ),
          ),
        ),
      );
      controller.open();
      await tester.pump();
      final before = tester.getTopLeft(_bubbleFinder);

      scroll.jumpTo(100);
      await tester.pump();

      expect(tester.getTopLeft(_bubbleFinder), before - const Offset(0, 100));
    });

    for (final (kind, closes) in [
      (OverlayKind.tooltip, true),
      (OverlayKind.popover, false),
    ]) {
      testWidgets(
        'a ${kind.name} ${closes ? 'closes' : 'stays open'} once its trigger '
        'scrolls off the screen',
        (tester) async {
          _view(tester, _phone);
          final scroll = ScrollController();
          addTearDown(scroll.dispose);
          await tester.pumpWidget(
            _app(
              SingleChildScrollView(
                controller: scroll,
                child: Column(
                  textDirection: TextDirection.ltr,
                  children: [
                    const SizedBox(height: 300),
                    _anchored(controller, kind: kind),
                    const SizedBox(height: 2000),
                  ],
                ),
              ),
            ),
          );
          controller.open();
          await tester.pump();
          expect(controller.isOpen, isTrue);

          scroll.jumpTo(600);
          await tester.pump();
          await tester.pump();

          expect(controller.isOpen, !closes);
        },
      );
    }

    testWidgets('inside a modal layout the bubble paints above the sheet and '
        'inside the screen', (tester) async {
      _view(tester, _phone);
      await tester.pumpWidget(
        _app(
          Align(
            alignment: Alignment.bottomCenter,
            child: ModalLayout(
              body: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: _anchored(
                  controller,
                  builder: (context, side, arrowOffset) => ColoredBox(
                    key: _bubbleKey,
                    color: _black,
                    child: SizedBox.fromSize(size: _bubbleSize),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      controller.open();
      await tester.pump();

      final bubble = tester.getRect(_bubbleFinder);
      expect(bubble.overlaps(tester.getRect(find.byType(ModalLayout))), isTrue);
      expect(_bubbleFinder.hitTestable(), findsOneWidget);
      expect(
        Offset.zero & _phone,
        predicate<Rect>(
          (screen) =>
              screen.contains(bubble.topLeft) &&
              screen.contains(bubble.bottomRight),
        ),
      );
    });

    testWidgets('a bubble that wraps narrower stays centred on the trigger and '
        'inside the margin', (tester) async {
      _view(tester, _phone);
      await tester.pumpWidget(
        _app(
          Center(
            child: _anchored(
              controller,
              side: StratumOverlaySide.end,
              builder: (context, side, arrowOffset) => Wrap(
                key: _bubbleKey,
                textDirection: TextDirection.ltr,
                children: [
                  for (var i = 0; i < 4; i++)
                    const SizedBox(width: 60, height: 20),
                ],
              ),
            ),
          ),
        ),
      );

      controller.open();
      await tester.pump();

      final bubble = tester.getRect(_bubbleFinder);
      final trigger = tester.getRect(find.byKey(_triggerKey));
      expect(bubble.width, lessThan(240));
      expect(bubble.center.dy, trigger.center.dy);
      expect(bubble.right, lessThanOrEqualTo(_phone.width - 8));
    });

    testWidgets('places the open bubble again by the same rules after a '
        'rotation and a narrower width', (tester) async {
      _view(tester, _phone);
      await tester.pumpWidget(
        _app(
          Align(alignment: Alignment.topRight, child: _anchored(controller)),
        ),
      );
      controller.open();
      await tester.pump();

      for (final size in const [Size(800, 400), Size(150, 400)]) {
        tester.view.physicalSize = size;
        await tester.pump();

        final expected = _expected(tester, StratumOverlaySide.bottom);
        expect(tester.getTopLeft(_bubbleFinder), expected.origin);
        expect(controller.isOpen, isTrue);
      }
    });
  });

  group('tap target', () {
    const grown = Size(48, 48);

    testWidgets('a trigger grown to its tap target places the bubble the gap '
        'from the box it draws', (tester) async {
      _view(tester, _phone);
      await tester.pumpWidget(
        _app(
          Center(
            child: _anchored(
              controller,
              child: TapTargetPadding(minSize: grown, child: _trigger()),
            ),
          ),
        ),
      );

      controller.open();
      await tester.pump();

      expect(tester.getSize(find.byType(TapTargetPadding)), const Size(60, 48));
      expect(
        tester.getTopLeft(_bubbleFinder),
        _expected(tester, StratumOverlaySide.bottom).origin,
      );
    });

    testWidgets('a tap target inside a larger trigger leaves the bubble the '
        'gap from the whole trigger', (tester) async {
      _view(tester, _phone);
      const wholeKey = Key('whole');
      await tester.pumpWidget(
        _app(
          Center(
            child: _anchored(
              controller,
              child: SizedBox(
                key: wholeKey,
                width: 200,
                height: 100,
                child: Align(
                  alignment: Alignment.topLeft,
                  child: TapTargetPadding(minSize: grown, child: _trigger()),
                ),
              ),
            ),
          ),
        ),
      );

      controller.open();
      await tester.pump();

      expect(
        tester.getTopLeft(_bubbleFinder).dy,
        tester.getRect(find.byKey(wholeKey)).bottom + _gap,
      );
    });
  });

  group('screen insets', () {
    const insets = EdgeInsets.only(top: 47, bottom: 34);
    const probeKey = Key('probe');
    const listKey = Key('list');
    const rowKey = Key('first row');

    Widget insetApp(Widget home, {EdgeInsets keyboard = EdgeInsets.zero}) =>
        WidgetsApp(
          color: _black,
          pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (context, _, _) => builder(context),
          ),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              padding: insets,
              viewPadding: insets,
              viewInsets: keyboard,
            ),
            child: StratumThemeApplication(
              themes: defaultThemeSet,
              themeMode: ThemeMode.light,
              child: child!,
            ),
          ),
          home: home,
        );

    testWidgets('the content reads zero screen padding on all four sides', (
      tester,
    ) async {
      _view(tester, _phone);
      EdgeInsets? seen;
      await tester.pumpWidget(
        insetApp(
          Center(
            child: _anchored(
              controller,
              builder: (context, side, arrowOffset) => Builder(
                key: probeKey,
                builder: (context) {
                  seen = MediaQuery.paddingOf(context);
                  return const SizedBox.square(dimension: 40);
                },
              ),
            ),
          ),
        ),
      );

      controller.open();
      await tester.pump();

      expect(seen, EdgeInsets.zero);
    });

    testWidgets('a trigger inside a safe area flips below rather than drawing '
        'under the status bar', (tester) async {
      _view(tester, _phone);
      await tester.pumpWidget(
        insetApp(
          SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.only(top: 10),
                child: _anchored(controller, side: StratumOverlaySide.top),
              ),
            ),
          ),
        ),
      );

      controller.open();
      await tester.pump();

      final trigger = tester.getRect(find.byKey(_triggerKey));
      expect(trigger.top, insets.top + 10);
      expect(tester.getTopLeft(_bubbleFinder).dy, trigger.bottom + _gap);
    });

    testWidgets('a trigger whose host resizes above the keyboard and hides its '
        'inset stays clear of the keyboard', (tester) async {
      _view(tester, _phone);
      const keyboard = EdgeInsets.only(bottom: 300);
      await tester.pumpWidget(
        insetApp(
          keyboard: keyboard,
          Builder(
            builder: (context) => Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.viewInsetsOf(context).bottom,
              ),
              child: MediaQuery.removeViewInsets(
                context: context,
                removeBottom: true,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: _anchored(controller),
                ),
              ),
            ),
          ),
        ),
      );

      controller.open();
      await tester.pump();

      final keyboardTop = _phone.height - keyboard.bottom;
      final trigger = tester.getRect(find.byKey(_triggerKey));
      expect(trigger.bottom, lessThanOrEqualTo(keyboardTop));
      expect(
        tester.getBottomLeft(_bubbleFinder).dy,
        lessThanOrEqualTo(keyboardTop),
      );
    });

    testWidgets('a list in the content puts its first row at the content '
        'top', (tester) async {
      _view(tester, _phone);
      await tester.pumpWidget(
        insetApp(
          Center(
            child: _anchored(
              controller,
              builder: (context, side, arrowOffset) => SizedBox(
                key: listKey,
                width: 120,
                height: 90,
                child: ListViewLayout.builder(
                  itemCount: 3,
                  itemBuilder: (context, index) =>
                      SizedBox(key: index == 0 ? rowKey : null, height: 30),
                ),
              ),
            ),
          ),
        ),
      );

      controller.open();
      await tester.pump();

      expect(
        tester.getTopLeft(find.byKey(rowKey)).dy,
        tester.getTopLeft(find.byKey(listKey)).dy,
      );
    });
  });

  group('lifecycle', () {
    testWidgets('leaves the controller closed when disposed while open, so a '
        'remount does not reopen it', (tester) async {
      _view(tester, _phone);
      await tester.pumpWidget(_app(Center(child: _anchored(controller))));
      controller.open();
      await tester.pump();

      await tester.pumpWidget(_app(const SizedBox()));
      expect(controller.isOpen, isFalse);

      await tester.pumpWidget(_app(Center(child: _anchored(controller))));
      await tester.pump();
      expect(_bubbleFinder, findsNothing);
    });
  });

  group('lifecycle listeners', () {
    testWidgets('unmounting the host while open notifies no listener during '
        'the unmount and the remount stays closed', (tester) async {
      _view(tester, _phone);
      Widget tree({required bool hasHost}) => _app(
        Column(
          textDirection: TextDirection.ltr,
          children: [
            ListenableBuilder(
              listenable: controller,
              builder: (context, _) => Text(
                controller.isOpen ? 'open' : 'closed',
                textDirection: TextDirection.ltr,
              ),
            ),
            if (hasHost) _anchored(controller) else const SizedBox(),
          ],
        ),
      );
      await tester.pumpWidget(tree(hasHost: true));
      controller.open();
      await tester.pump();

      await tester.pumpWidget(tree(hasHost: false));

      expect(tester.takeException(), isNull);
      await tester.pump();
      expect(find.text('closed'), findsOneWidget);

      await tester.pumpWidget(tree(hasHost: true));
      await tester.pump();
      expect(_bubbleFinder, findsNothing);
    });
  });

  group('controller handover', () {
    testWidgets('a host that unmounts while open does not close a host that '
        'took the controller in the same frame', (tester) async {
      _view(tester, _phone);
      await tester.pumpWidget(
        _app(
          Center(
            child: KeyedSubtree(
              key: const Key('a'),
              child: _anchored(controller),
            ),
          ),
        ),
      );
      controller.open();
      await tester.pump();

      await tester.pumpWidget(
        _app(
          Center(
            child: KeyedSubtree(
              key: const Key('b'),
              child: _anchored(controller),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(controller.isOpen, isTrue);
      expect(_bubbleFinder, findsOneWidget);
    });

    testWidgets('one controller on two live hosts fails an assert naming '
        'one host per controller', (tester) async {
      _view(tester, _phone);
      await tester.pumpWidget(
        _app(
          Column(
            textDirection: TextDirection.ltr,
            mainAxisSize: MainAxisSize.min,
            children: [_anchored(controller), _anchored(controller)],
          ),
        ),
      );

      final error = tester.takeException();
      expect(error, isAssertionError);
      expect('$error', contains('one host'));
    });

    test('a disposed controller reads closed', () {
      final disposed = StratumOverlayController()
        ..open()
        ..dispose();

      expect(disposed.isOpen, isFalse);
    });
  });

  group('steady bubble', () {
    testWidgets('a scrolling trigger moves the bubble without building it '
        'again', (tester) async {
      _view(tester, _phone);
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      var builds = 0;
      await tester.pumpWidget(
        _app(
          SingleChildScrollView(
            controller: scroll,
            child: Column(
              textDirection: TextDirection.ltr,
              children: [
                const SizedBox(height: 300),
                _anchored(
                  controller,
                  builder: (context, side, arrowOffset) {
                    builds++;
                    return _bubble(context, side, arrowOffset);
                  },
                ),
                const SizedBox(height: 2000),
              ],
            ),
          ),
        ),
      );
      controller.open();
      await tester.pump();
      final before = tester.getTopLeft(_bubbleFinder);
      final built = builds;

      for (final offset in [20.0, 60.0, 100.0]) {
        scroll.jumpTo(offset);
        await tester.pump();
      }

      expect(tester.getTopLeft(_bubbleFinder), before - const Offset(0, 100));
      expect(builds, built);
    });
  });

  group('measuring bubble', () {
    testWidgets('a bubble that holds a LayoutBuilder opens with no exception '
        'and is placed for its real size', (tester) async {
      _view(tester, _phone);
      await tester.pumpWidget(
        _app(
          Center(
            child: _anchored(
              controller,
              builder: (context, side, arrowOffset) => LayoutBuilder(
                builder: (context, constraints) =>
                    _bubble(context, side, arrowOffset),
              ),
            ),
          ),
        ),
      );
      controller.open();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final placed = _expected(tester, StratumOverlaySide.bottom);
      expect(tester.getTopLeft(_bubbleFinder), placed.origin);
    });
  });

  group('tall bubble', () {
    testWidgets('a bubble that fills the room of the preferred side flips to '
        'the side with more room', (tester) async {
      _view(tester, _phone);
      await tester.pumpWidget(
        _app(
          Align(
            alignment: const Alignment(0, 0.4),
            child: _anchored(
              controller,
              builder: (context, side, arrowOffset) => const SizedBox(
                key: _bubbleKey,
                width: 120,
                child: SingleChildScrollView(
                  child: SizedBox(width: 120, height: 2000),
                ),
              ),
            ),
          ),
        ),
      );
      controller.open();
      await tester.pumpAndSettle();

      final trigger = tester.getRect(find.byKey(_triggerKey));
      final bubble = tester.getRect(_bubbleFinder);
      expect(bubble.bottom, trigger.top - _gap);
      expect(bubble.height, greaterThan(trigger.top / 2));
    });
  });

  group('scrolling bubble', () {
    testWidgets('a bubble scrolled to its end keeps its offset when the '
        'trigger moves', (tester) async {
      _view(tester, const Size(400, 500));
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      Widget tall(
        BuildContext context,
        StratumOverlaySide side,
        double arrowOffset,
      ) => SizedBox(
        key: _bubbleKey,
        width: 120,
        child: SingleChildScrollView(
          controller: scroll,
          child: const SizedBox(width: 120, height: 2000),
        ),
      );
      Widget host(double shift) => _app(
        Center(
          child: Padding(
            padding: EdgeInsets.only(left: shift),
            child: _anchored(controller, builder: tall),
          ),
        ),
      );
      await tester.pumpWidget(host(0));
      controller.open();
      await tester.pumpAndSettle();
      scroll.jumpTo(scroll.position.maxScrollExtent);
      await tester.pump();
      final atEnd = scroll.offset;
      expect(atEnd, greaterThan(0));

      await tester.pumpWidget(host(10));
      await tester.pumpAndSettle();

      expect(scroll.offset, atEnd);
    });
  });

  group('reopen', () {
    testWidgets('opening again during the fade-out keeps the bubble and shows '
        'it fully', (tester) async {
      _view(tester, _phone);
      await tester.pumpWidget(_app(Center(child: _anchored(controller))));
      controller.open();
      await tester.pump();
      await tester.pump(
        overlayFadeInDuration + const Duration(milliseconds: 1),
      );

      controller.close();
      await tester.pump();
      await tester.pump(overlayFadeOutDuration ~/ 2);
      controller.open();
      await tester.pump();
      await tester.pump(
        overlayFadeInDuration + const Duration(milliseconds: 1),
      );
      await tester.pump();

      expect(controller.isOpen, isTrue);
      expect(_bubbleFinder, findsOneWidget);
      expect(
        tester
            .widget<FadeTransition>(find.byType(FadeTransition))
            .opacity
            .value,
        1,
      );
    });
  });

  group('theme', () {
    testWidgets('a theme-mode switch repaints a theme-reading bubble and '
        'leaves it open', (tester) async {
      _view(tester, _phone);
      Widget bubble(
        BuildContext context,
        StratumOverlaySide side,
        double arrowOffset,
      ) => Builder(
        builder: (context) => ColoredBox(
          key: _bubbleKey,
          color: StratumTheme.of(context).color.background.defaults.normal,
          child: const SizedBox(width: 120, height: 40),
        ),
      );
      final home = Center(child: _anchored(controller, builder: bubble));
      await tester.pumpWidget(_app(home));
      controller.open();
      await tester.pump();
      Color fill() => tester.widget<ColoredBox>(_bubbleFinder).color;
      final light = fill();

      await tester.pumpWidget(_app(home, mode: ThemeMode.dark));
      await tester.pump();

      expect(fill(), isNot(light));
      expect(controller.isOpen, isTrue);
      expect(_bubbleFinder, findsOneWidget);
    });
  });

  group('menu fade', () {
    for (final (side, direction, alignment) in [
      (StratumOverlaySide.top, TextDirection.ltr, Alignment.bottomCenter),
      (StratumOverlaySide.bottom, TextDirection.ltr, Alignment.topCenter),
      (StratumOverlaySide.start, TextDirection.ltr, Alignment.centerRight),
      (StratumOverlaySide.end, TextDirection.ltr, Alignment.centerLeft),
      (StratumOverlaySide.start, TextDirection.rtl, Alignment.centerLeft),
      (StratumOverlaySide.end, TextDirection.rtl, Alignment.centerRight),
    ]) {
      testWidgets(
        'a menu on the ${side.name} side in ${direction.name} starts at the '
        'menu scale from the edge facing the trigger',
        (tester) async {
          _view(tester, _phone);
          await tester.pumpWidget(
            _app(
              Center(
                child: _anchored(
                  controller,
                  side: side,
                  kind: OverlayKind.menu,
                ),
              ),
              direction: direction,
            ),
          );

          controller.open();
          await tester.pump();

          final scale = tester.widget<ScaleTransition>(
            find.ancestor(
              of: _bubbleFinder,
              matching: find.byType(ScaleTransition),
            ),
          );
          expect(scale.scale.value, menuFadeFromScale);
          expect(scale.alignment, alignment);
        },
      );
    }
  });

  group('a route pushed over the host', () {
    for (final (kind, closes) in [
      (OverlayKind.menu, true),
      (OverlayKind.popover, false),
    ]) {
      testWidgets(
        'a ${kind.name} ${closes ? 'closes' : 'stays open'} when a route is '
        'pushed over its host',
        (tester) async {
          await tester.pumpWidget(
            _app(Center(child: _anchored(controller, kind: kind))),
          );
          controller.open();
          await tester.pumpAndSettle();

          Navigator.of(tester.element(find.byKey(_triggerKey))).push<void>(
            PageRouteBuilder<void>(
              pageBuilder: (context, _, _) => const SizedBox.expand(),
            ),
          );
          await tester.pumpAndSettle();

          expect(controller.isOpen, !closes);
        },
      );
    }
  });

  group('overlay kinds', () {
    const room = SizedBox(width: 60, height: 40);

    Widget host(StratumOverlayController c, OverlayKind kind) =>
        _anchored(c, kind: kind, child: room);

    Widget twoHosts(
      StratumOverlayController first,
      OverlayKind firstKind,
      StratumOverlayController second,
      OverlayKind secondKind,
    ) => Column(
      textDirection: TextDirection.ltr,
      children: [host(first, firstKind), host(second, secondKind)],
    );

    late StratumOverlayController other;

    setUp(() {
      other = StratumOverlayController();
      addTearDown(other.dispose);
    });

    testWidgets('opening a menu closes an open tooltip', (tester) async {
      _view(tester, _phone);
      await tester.pumpWidget(
        _app(
          twoHosts(controller, OverlayKind.tooltip, other, OverlayKind.menu),
        ),
      );
      controller.open();
      await tester.pump();

      other.open();
      await tester.pump();

      expect(controller.isOpen, isFalse);
      expect(other.isOpen, isTrue);
    });

    testWidgets('opening a menu replaces a popover it does not sit inside', (
      tester,
    ) async {
      _view(tester, _phone);
      await tester.pumpWidget(
        _app(
          twoHosts(controller, OverlayKind.popover, other, OverlayKind.menu),
        ),
      );
      controller.open();
      await tester.pump();

      other.open();
      await tester.pump();

      expect(controller.isOpen, isFalse);
      expect(other.isOpen, isTrue);
    });

    testWidgets('opening a menu replaces another menu it does not sit inside', (
      tester,
    ) async {
      _view(tester, _phone);
      await tester.pumpWidget(
        _app(twoHosts(controller, OverlayKind.menu, other, OverlayKind.menu)),
      );
      controller.open();
      await tester.pump();

      other.open();
      await tester.pump();

      expect(controller.isOpen, isFalse);
      expect(other.isOpen, isTrue);
    });

    testWidgets('a menu opened from inside a menu leaves its parent open', (
      tester,
    ) async {
      _view(tester, _phone);
      await tester.pumpWidget(
        _app(
          Center(
            child: _anchored(
              controller,
              kind: OverlayKind.menu,
              child: room,
              builder: (context, side, arrowOffset) => SizedBox(
                width: 120,
                height: 80,
                child: Center(child: host(other, OverlayKind.menu)),
              ),
            ),
          ),
        ),
      );
      controller.open();
      await tester.pump();

      other.open();
      await tester.pump();

      expect(controller.isOpen, isTrue);
      expect(other.isOpen, isTrue);
    });
  });

  group('escape', () {
    testWidgets('closes the overlay and tells its owner', (tester) async {
      var escapes = 0;
      await tester.pumpWidget(
        _app(
          Center(
            child: _anchored(
              controller,
              kind: OverlayKind.popover,
              onEscape: () => escapes++,
            ),
          ),
        ),
      );
      controller.open();
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();

      expect(controller.isOpen, isFalse);
      expect(escapes, 1);
    });
  });
}
