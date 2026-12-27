import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_touch_trigger.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/tooltip_trigger.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/back_button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/show_media_viewer.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../display/media/fake_picture.dart';
import '../fakes/fake_stratum_theme.dart';

const _triggerKey = Key('trigger');
const _slotKey = Key('slot');
const _siblingKey = Key('sibling');
const _outside = Offset(20, 20);
const _away = Offset(700, 500);
const _viewerCenter = Offset(400, 300);
const _actionLabels = ['One', 'Two', 'Three'];
const _tick = Duration(milliseconds: 1);

PageRoute<T> _route<T>(RouteSettings settings, WidgetBuilder builder) =>
    PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (context, _, _) => builder(context),
    );

Widget _target(Key key, {FocusNode? node}) => Focus(
  key: key,
  focusNode: node,
  child: const ColoredBox(
    color: Color(0xFF808080),
    child: SizedBox.square(dimension: 48),
  ),
);

TooltipTrigger _trigger({
  required StratumOverlayController controller,
  required Widget child,
  required Widget bubble,
  bool isHeld = false,
}) => TooltipTrigger(
  controller: controller,
  side: StratumOverlaySide.bottom,
  triggerLabel: 'Preview',
  touchTrigger: StratumTouchTrigger.longPress,
  interactive: true,
  staysOpenUnderRoute: isHeld,
  overlayBuilder: (context, side, arrowOffset) => bubble,
  child: child,
);

/// A tooltip whose bubble opens the viewer, under the default themes in an
/// 800 x 600 view; [nested] puts it inside a second navigator, and [sibling]
/// adds a second tooltip to the same page.
Future<void> _pumpHost(
  WidgetTester tester,
  StratumOverlayController controller, {
  bool nested = false,
  bool isHeld = true,
  FocusNode? triggerNode,
  FocusNode? slotNode,
  StratumOverlayController? sibling,
}) async {
  tester.view.physicalSize = const Size(800, 600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final picture = ReadyPicture(await pictureOf(tester));
  final host = Center(
    child: _trigger(
      controller: controller,
      isHeld: isHeld,
      bubble: Builder(
        builder: (context) => StratumInkWell(
          key: _slotKey,
          focusNode: slotNode,
          onTap: () => unawaited(
            showMediaViewer(
              context,
              items: [MediaViewerItem.image(picture)],
              actions: [
                for (final label in _actionLabels)
                  MediaViewerAction(
                    icon: Icons.star,
                    label: label,
                    onPressed: (_) {},
                  ),
              ],
            ),
          ),
          child: const SizedBox.square(dimension: 48),
        ),
      ),
      child: _target(_triggerKey, node: triggerNode),
    ),
  );
  final page = sibling == null
      ? host
      : Stack(
          children: [
            host,
            Align(
              alignment: Alignment.topLeft,
              child: _trigger(
                controller: sibling,
                bubble: const SizedBox.square(dimension: 40),
                child: _target(_siblingKey),
              ),
            ),
          ],
        );
  await tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: <T>(settings, builder) => _route<T>(settings, builder),
      home: StratumThemeApplication(
        themes: defaultThemeSet,
        themeMode: ThemeMode.light,
        child: nested
            ? Navigator(
                onGenerateRoute: (settings) =>
                    _route<void>(settings, (_) => page),
              )
            : page,
      ),
    ),
  );
}

Future<TestGesture> _mouse(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: _away);
  addTearDown(mouse.removePointer);
  return mouse;
}

/// Rests [mouse] on the trigger until the bubble opens, then clicks the
/// control in it.
Future<void> _openViewerByMouse(WidgetTester tester, TestGesture mouse) async {
  await mouse.moveTo(tester.getCenter(find.byKey(_triggerKey)));
  await tester.pump(tooltipHoverDelay);
  await tester.pumpAndSettle();
  final slot = tester.getCenter(find.byKey(_slotKey));
  await mouse.moveTo(slot);
  await mouse.down(slot);
  await mouse.up();
  await tester.pump(const Duration(milliseconds: 200));
  await tester.pumpAndSettle();
  expect(find.byType(MediaViewer), findsOneWidget);
}

/// Opens the bubble by a touch long press, so neither pointer nor focus holds
/// it, then taps the control in it.
Future<void> _openViewerByTouch(WidgetTester tester) async {
  await tester.longPress(find.byKey(_triggerKey));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(_slotKey));
  await tester.pumpAndSettle();
  expect(find.byType(MediaViewer), findsOneWidget);
}

Future<void> _escape(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.escape);
  await tester.pumpAndSettle();
}

Future<void> _closeViewer(WidgetTester tester) async {
  await _escape(tester);
  expect(find.byType(MediaViewer), findsNothing);
}

Finder _iconButton(String label) => find.byWidgetPredicate(
  (widget) => widget is StratumIconButton && widget.semanticLabel == label,
);

/// Covers the whole app with a route that holds one more tooltip.
Future<void> _pushCoveringTooltip(
  WidgetTester tester,
  StratumOverlayController covering,
) async {
  Navigator.of(
    tester.element(find.byKey(_triggerKey)),
    rootNavigator: true,
  ).push(
    _route<void>(
      const RouteSettings(),
      (_) => Center(
        child: _trigger(
          controller: covering,
          bubble: const SizedBox.square(dimension: 40),
          child: _target(_siblingKey),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  late StratumOverlayController controller;

  setUp(() {
    controller = StratumOverlayController();
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(() {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic;
      controller.dispose();
    });
  });

  testWidgets('a mouse press that opens the viewer leaves the bubble open', (
    tester,
  ) async {
    await _pumpHost(tester, controller);
    final mouse = await _mouse(tester);

    await _openViewerByMouse(tester, mouse);
    expect(controller.isOpen, isTrue);

    await _closeViewer(tester);
    expect(controller.isOpen, isTrue);
  });

  testWidgets('an Enter press that opens the viewer leaves the bubble open '
      'and gets focus back', (tester) async {
    final triggerNode = FocusNode();
    final slotNode = FocusNode();
    addTearDown(triggerNode.dispose);
    addTearDown(slotNode.dispose);
    await _pumpHost(
      tester,
      controller,
      triggerNode: triggerNode,
      slotNode: slotNode,
    );
    triggerNode.requestFocus();
    await tester.pumpAndSettle();
    slotNode.requestFocus();
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.byType(MediaViewer), findsOneWidget);
    expect(controller.isOpen, isTrue);

    await _closeViewer(tester);
    expect(controller.isOpen, isTrue);
    expect(slotNode.hasPrimaryFocus, isTrue);
  });

  testWidgets('a press in the viewer leaves the bubble of a nested navigator '
      'open', (tester) async {
    await _pumpHost(tester, controller, nested: true);
    await _openViewerByTouch(tester);

    await tester.tapAt(_viewerCenter);
    await tester.pumpAndSettle();
    expect(controller.isOpen, isTrue);

    await _closeViewer(tester);
    expect(controller.isOpen, isTrue);
  });

  testWidgets("a tooltip of the viewer's own buttons leaves the bubble open", (
    tester,
  ) async {
    await _pumpHost(tester, controller);
    final mouse = await _mouse(tester);
    await _openViewerByMouse(tester, mouse);

    await mouse.moveTo(tester.getCenter(find.byType(StratumBackButton)));
    await tester.pump(tooltipHoverDelay);
    await tester.pumpAndSettle();
    expect(find.text('Close'), findsOneWidget);
    expect(controller.isOpen, isTrue);

    await mouse.moveTo(_away);
    await tester.pump(tooltipLeaveDelay);
    await tester.pumpAndSettle();
    await _closeViewer(tester);
    expect(controller.isOpen, isTrue);
  });

  testWidgets("the viewer's More menu leaves the bubble open", (tester) async {
    await _pumpHost(tester, controller);
    await _openViewerByTouch(tester);

    await tester.tap(_iconButton('More'));
    await tester.pumpAndSettle();
    expect(find.text(_actionLabels.last), findsOneWidget);
    expect(controller.isOpen, isTrue);

    await _escape(tester);
    await tester.tap(find.byType(StratumBackButton));
    await tester.pumpAndSettle();
    expect(find.byType(MediaViewer), findsNothing);
    expect(controller.isOpen, isTrue);
  });

  testWidgets('a close already waiting closes nothing once a route covers the '
      'bubble', (tester) async {
    final covering = StratumOverlayController();
    addTearDown(covering.dispose);
    await _pumpHost(tester, controller);
    final mouse = await _mouse(tester);
    await mouse.moveTo(tester.getCenter(find.byKey(_triggerKey)));
    await tester.pump(tooltipHoverDelay);
    await tester.pumpAndSettle();

    await mouse.moveTo(_away);
    await _pushCoveringTooltip(tester, covering);
    await tester.pump(tooltipLeaveDelay);

    expect(controller.isOpen, isTrue);
  });

  testWidgets('a covered bubble leaves the next tooltip its full hover delay', (
    tester,
  ) async {
    await _pumpHost(tester, controller);
    await _openViewerByTouch(tester);
    final mouse = await _mouse(tester);

    await mouse.moveTo(tester.getCenter(find.byType(StratumBackButton)));
    await tester.pump(tooltipHoverDelay - _tick);
    expect(find.text('Close'), findsNothing);

    await tester.pump(_tick * 2);
    await tester.pumpAndSettle();
    expect(find.text('Close'), findsOneWidget);
    expect(controller.isOpen, isTrue);
  });

  testWidgets('the bubble closes 100 ms after the pointer enters and leaves it '
      'once the viewer is gone', (tester) async {
    await _pumpHost(tester, controller);
    await _openViewerByTouch(tester);
    await _closeViewer(tester);
    final mouse = await _mouse(tester);

    await mouse.moveTo(tester.getCenter(find.byKey(_slotKey)));
    await tester.pump();
    await mouse.moveTo(_away);
    await tester.pump(tooltipLeaveDelay - _tick);
    expect(controller.isOpen, isTrue);
    await tester.pump(_tick * 2);

    expect(controller.isOpen, isFalse);
  });

  testWidgets('an outside press closes the bubble once the viewer is gone', (
    tester,
  ) async {
    await _pumpHost(tester, controller, nested: true);
    await _openViewerByTouch(tester);
    await _closeViewer(tester);

    await tester.tapAt(_outside);
    await tester.pumpAndSettle();

    expect(controller.isOpen, isFalse);
  });

  testWidgets('Escape over the viewer closes the viewer, and the next one the '
      'bubble', (tester) async {
    await _pumpHost(tester, controller);
    await _openViewerByTouch(tester);

    await _closeViewer(tester);
    expect(controller.isOpen, isTrue);

    await _escape(tester);
    expect(controller.isOpen, isFalse);
  });

  testWidgets('a bubble without the flag closes when a route covers it', (
    tester,
  ) async {
    await _pumpHost(tester, controller, isHeld: false);
    final mouse = await _mouse(tester);

    await _openViewerByMouse(tester, mouse);

    expect(controller.isOpen, isFalse);
  });

  testWidgets('a tooltip in the covering route dismisses a bubble without the '
      'flag', (tester) async {
    final covering = StratumOverlayController();
    addTearDown(covering.dispose);
    await _pumpHost(tester, controller, isHeld: false);
    await tester.longPress(find.byKey(_triggerKey));
    await tester.pumpAndSettle();
    await _pushCoveringTooltip(tester, covering);
    expect(controller.isOpen, isTrue);

    await tester.longPress(find.byKey(_siblingKey));
    await tester.pumpAndSettle();

    expect(covering.isOpen, isTrue);
    expect(controller.isOpen, isFalse);
  });

  testWidgets('another tooltip on the same route still closes the bubble', (
    tester,
  ) async {
    final sibling = StratumOverlayController();
    addTearDown(sibling.dispose);
    await _pumpHost(tester, controller, sibling: sibling);
    await tester.longPress(find.byKey(_triggerKey));
    await tester.pumpAndSettle();

    sibling.open();
    await tester.pumpAndSettle();

    expect(controller.isOpen, isFalse);
  });
}
