import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import 'media_viewer_clip_host.dart';

const _sides = ['Previous', 'Next'];

void main() {
  const center = Offset(400, 422);

  Future<void> open(
    WidgetTester tester, {
    int count = 5,
    int initialIndex = 2,
  }) async {
    final poster = await readyPicture(tester);
    await openClips(tester, [
      for (var i = 0; i < count; i++) MediaViewerItem.image(poster),
    ], initialIndex: initialIndex);
  }

  void setFeatures(
    WidgetTester tester, {
    bool accessibleNavigation = false,
    bool disableAnimations = false,
  }) {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(
          accessibleNavigation: accessibleNavigation,
          disableAnimations: disableAnimations,
        );
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }

  /// How opaque the button named [label] is painted.
  double paintedOf(WidgetTester tester, String label) {
    var opacity = 1.0;
    for (
      RenderObject? node = tester.renderObject(iconButton(label));
      node != null;
      node = node.parent
    ) {
      if (node is RenderOpacity) opacity *= node.opacity;
      if (node is RenderAnimatedOpacity) opacity *= node.opacity.value;
    }
    return opacity;
  }

  bool takesTap(String label) =>
      iconButton(label).hitTestable().evaluate().isNotEmpty;

  void expectShown(WidgetTester tester, {String? reason}) {
    for (final side in _sides) {
      expect(paintedOf(tester, side), 1, reason: '$side $reason');
      expect(takesTap(side), isTrue, reason: '$side $reason');
    }
  }

  void expectHidden(WidgetTester tester, {String? reason}) {
    for (final side in _sides) {
      expect(paintedOf(tester, side), 0, reason: '$side $reason');
      expect(takesTap(side), isFalse, reason: '$side $reason');
    }
  }

  Future<TestGesture> mouseAt(WidgetTester tester, Offset position) async {
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: position);
    await mouse.moveTo(position + const Offset(1, 0));
    await settleClips(tester);
    return mouse;
  }

  Future<void> rest(WidgetTester tester, [int seconds = 4]) async {
    await tester.pump(Duration(seconds: seconds));
    await settleClips(tester);
  }

  String? focusedSide(WidgetTester tester) {
    final context = FocusManager.instance.primaryFocus?.context;
    final button = context?.findAncestorWidgetOfExactType<StratumIconButton>();
    final label = button?.semanticLabel;
    return _sides.contains(label) ? label : null;
  }

  Future<void> tabTo(WidgetTester tester, String label) async {
    for (var i = 0; i < 30 && focusedSide(tester) != label; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    expect(focusedSide(tester), label);
    await settleClips(tester);
  }

  testWidgets('touch: no side button shows, at open or after a tap, and a tap '
      'where one stands pages nothing', (tester) async {
    await open(tester);
    expectHidden(tester, reason: 'at open');

    await tester.tapAt(tester.getCenter(iconButton('Next')));
    await rest(tester, 1);

    expectHidden(tester, reason: 'after a tap');
    expect(viewerOf(tester).index, 2);
  });

  testWidgets('a stylus counts as touch: hovering shows no side button', (
    tester,
  ) async {
    await open(tester);
    final stylus = await tester.createGesture(kind: PointerDeviceKind.stylus);
    addTearDown(stylus.removePointer);
    await stylus.addPointer(location: center);
    await stylus.moveTo(center + const Offset(5, 0));
    await settleClips(tester);

    expectHidden(tester);
  });

  testWidgets('a touch after a mouse hides the side buttons', (tester) async {
    await open(tester);
    await mouseAt(tester, center);

    final finger = await tester.startGesture(center);
    await settleClips(tester);

    expectHidden(tester);
    await finger.up();
    await rest(tester, 1);
  });

  testWidgets('mouse: a move shows both, and 3 s of rest fades them out', (
    tester,
  ) async {
    await open(tester);
    expectHidden(tester, reason: 'before a move');
    final mouse = await mouseAt(tester, center);
    expectShown(tester, reason: 'after a move');

    await tester.pump(const Duration(milliseconds: 2000));
    await mouse.moveTo(center + const Offset(20, 0));
    await tester.pump(const Duration(milliseconds: 2900));
    expectShown(tester, reason: 'under 3 s after the last move');

    await rest(tester, 1);
    expectHidden(tester, reason: 'after the rest');
  });

  testWidgets('a trackpad counts as a mouse', (tester) async {
    await open(tester);

    await tester.sendEventToBinding(
      const PointerHoverEvent(
        kind: PointerDeviceKind.trackpad,
        position: center,
      ),
    );
    await settleClips(tester);

    expectShown(tester);
    await rest(tester);
  });

  testWidgets('a mouse that leaves the viewer fades them out at once', (
    tester,
  ) async {
    await open(tester);
    final mouse = await mouseAt(tester, center);

    await mouse.moveTo(const Offset(-20, 422));
    await settleClips(tester);

    expectHidden(tester);
  });

  testWidgets('a mouse that rests on a side button keeps both', (tester) async {
    await open(tester);
    final mouse = await mouseAt(tester, center);
    await mouse.moveTo(tester.getCenter(iconButton('Next')));
    await rest(tester, 10);
    expectShown(tester, reason: 'on the button');

    await mouse.moveTo(center);
    await settleClips(tester);
    expectShown(tester, reason: 'just off it');
    await rest(tester);
    expectHidden(tester, reason: 'at rest off it');
  });

  testWidgets('a mouse that moves again on a button after a touch holds it '
      'again, even before the next frame', (tester) async {
    await open(tester);
    final mouse = await mouseAt(tester, center);
    final next = tester.getCenter(iconButton('Next'));
    await mouse.moveTo(next);
    await settleClips(tester);

    // No frame between the two, so the mouse tells no new enter. A cancelled
    // touch toggles no chrome.
    final finger = await tester.startGesture(center);
    await mouse.moveTo(next + const Offset(1, 0));
    await finger.cancel();
    await rest(tester, 10);

    expectShown(tester, reason: 'at rest on the button');
  });

  testWidgets('paging by a press keeps both while the mouse rests on the '
      'button', (tester) async {
    await open(tester, initialIndex: 1);
    final mouse = await mouseAt(tester, center);
    final next = tester.getCenter(iconButton('Next'));
    await mouse.moveTo(next);
    await mouse.down(next);
    await rest(tester, 5);
    expectShown(tester, reason: 'held down');
    await mouse.up();
    await rest(tester, 10);

    expect(viewerOf(tester).index, 2);
    expectShown(tester, reason: 'after the page');
  });

  testWidgets('a press that leaves its side button still keeps both', (
    tester,
  ) async {
    await open(tester);
    final mouse = await mouseAt(tester, center);
    final next = tester.getCenter(iconButton('Next'));
    await mouse.moveTo(next);
    await mouse.down(next);
    await mouse.moveTo(center);
    await rest(tester, 10);

    expectShown(tester);
    await mouse.up();
    await rest(tester);
    expectHidden(tester, reason: 'released off the button');
  });

  testWidgets('a button that goes from under the mouse holds the other no '
      'longer than the rest', (tester) async {
    await open(tester, count: 3, initialIndex: 1);
    final mouse = await mouseAt(tester, center);
    final next = tester.getCenter(iconButton('Next'));
    await mouse.moveTo(next);
    await mouse.down(next);
    await mouse.up();
    await settleClips(tester);
    expect(iconButton('Next'), findsNothing);
    expect(paintedOf(tester, 'Previous'), 1);

    await rest(tester);
    expect(paintedOf(tester, 'Previous'), 0);
  });

  testWidgets('keyboard: Tab reaches a hidden button and both show until the '
      'focus leaves', (tester) async {
    await open(tester);

    await tabTo(tester, 'Previous');
    await rest(tester, 10);
    expectShown(tester, reason: 'focus on one');

    await tabTo(tester, 'Next');
    expectShown(tester, reason: 'focus on the other');

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await settleClips(tester);
    expect(focusedSide(tester), isNull);
    expectHidden(tester, reason: 'focus gone');
  });

  testWidgets('keyboard: arrow keys page and show no side button', (
    tester,
  ) async {
    await open(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await settleClips(tester);

    expect(viewerOf(tester).index, 3);
    expectHidden(tester);
  });

  testWidgets('keyboard: paging to the last item by a focused button keeps '
      'the other one shown', (tester) async {
    await open(tester, count: 3, initialIndex: 1);
    await tabTo(tester, 'Next');

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    await tester.pump();
    expect(paintedOf(tester, 'Previous'), 1);
    await rest(tester, 10);

    expect(focusedSide(tester), 'Previous');
    expect(paintedOf(tester, 'Previous'), 1);
  });

  testWidgets('focus a mouse click left on a button does not hold them', (
    tester,
  ) async {
    await open(tester);
    final mouse = await mouseAt(tester, center);
    final next = tester.getCenter(iconButton('Next'));
    await mouse.moveTo(next);
    await mouse.down(next);
    await mouse.up();
    await mouse.moveTo(center);
    await settleClips(tester);

    await rest(tester);

    expectHidden(tester);
  });

  testWidgets('screen reader: with accessible navigation they always show', (
    tester,
  ) async {
    setFeatures(tester, accessibleNavigation: true);
    await open(tester);
    expectShown(tester, reason: 'at open');

    await tester.tapAt(center);
    await rest(tester, 10);

    expectShown(tester, reason: 'after a touch and a rest');
  });

  testWidgets('screen reader: a hidden button stays in the semantics tree', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await open(tester);
    expectHidden(tester);

    for (final side in _sides) {
      expect(find.semantics.byLabel(side), findsOne, reason: side);
    }
    handle.dispose();
  });

  testWidgets('switch access: a hidden button still takes a semantic press '
      'where accessible navigation is off', (tester) async {
    final handle = tester.ensureSemantics();
    await open(tester);
    expectHidden(tester);

    tester.semantics.tap(find.semantics.byLabel('Next'));
    await settleClips(tester);

    expect(viewerOf(tester).index, 3);
    handle.dispose();
  });

  testWidgets('a chrome that a tap hid keeps the side buttons hidden under a '
      'mouse that moves', (tester) async {
    await open(tester);
    await tester.tapAt(center);
    await rest(tester, 1);

    await mouseAt(tester, center);

    expectHidden(tester);
  });

  for (final isReduced in [false, true]) {
    testWidgets(
      'reduced motion: the side buttons ${isReduced ? 'jump' : 'fade'}, and '
      'do not move',
      (tester) async {
        setFeatures(tester, disableAnimations: isReduced);
        await open(tester);
        final place = tester.getRect(iconButton('Next'));
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        addTearDown(mouse.removePointer);
        await mouse.addPointer(location: center);
        await mouse.moveTo(center + const Offset(1, 0));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 40));

        expect(
          paintedOf(tester, 'Next'),
          isReduced ? 1 : allOf(greaterThan(0), lessThan(1)),
        );
        expect(tester.getRect(iconButton('Next')), place);
        await rest(tester);
      },
    );
  }

  testWidgets('a mouse that moves rebuilds no page', (tester) async {
    await open(tester);
    var rebuilds = 0;
    debugOnRebuildDirtyWidget = (element, _) {
      if (element.widget is MediaViewerPage) rebuilds++;
    };
    addTearDown(() => debugOnRebuildDirtyWidget = null);

    await mouseAt(tester, center);
    await rest(tester);
    debugOnRebuildDirtyWidget = null;

    expect(rebuilds, 0);
  });

  testWidgets('a viewer that goes while they show leaves no timer', (
    tester,
  ) async {
    await open(tester);
    await mouseAt(tester, center);

    await tester.pumpWidget(const SizedBox());

    expect(tester.takeException(), isNull);
  });
}
