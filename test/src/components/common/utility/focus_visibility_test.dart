import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_visibility.dart';
import 'package:flutter_stratum_ui/src/themes/constant/focus_type.dart';
import 'package:flutter_test/flutter_test.dart';

final _macOS = TargetPlatformVariant.only(TargetPlatform.macOS);
const _blank = Offset(5, 5);

Future<void> _press(WidgetTester tester, PointerDeviceKind kind) async {
  tester.binding.handlePointerEvent(
    PointerDownEvent(kind: kind, position: _blank),
  );
  tester.binding.handlePointerEvent(
    PointerUpEvent(kind: kind, position: _blank),
  );
  await tester.pump();
}

Future<void> _pumpFocusable(
  WidgetTester tester, {
  FocusNode? node,
  bool semantics = false,
}) {
  // A ring reads the instance at its first build, before any input.
  FocusVisibility.instance;
  Widget child = const SizedBox(width: 20, height: 20);
  if (semantics) {
    child = Semantics(label: 'target', onTap: () {}, child: child);
  }
  return tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Focus(autofocus: true, focusNode: node, child: child),
    ),
  );
}

void _useStrategy(FocusHighlightStrategy strategy) {
  FocusManager.instance.highlightStrategy = strategy;
  addTearDown(
    () => FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.automatic,
  );
}

void main() {
  setUp(FocusVisibility.resetForTesting);

  testWidgets('a Tab key shows a focused-visible ring', (tester) async {
    await _pumpFocusable(tester);
    await _press(tester, PointerDeviceKind.mouse);
    expect(FocusVisibility.instance.value, isFalse);
    var calls = 0;
    FocusVisibility.instance.addListener(() => calls++);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);

    expect(FocusVisibility.instance.value, isTrue);
    expect(calls, 1);
  }, variant: _macOS);

  group('a press of any pointer kind hides it', () {
    for (final kind in [
      PointerDeviceKind.mouse,
      PointerDeviceKind.touch,
      PointerDeviceKind.stylus,
      PointerDeviceKind.invertedStylus,
      PointerDeviceKind.unknown,
    ]) {
      testWidgets(kind.name, (tester) async {
        await _pumpFocusable(tester);
        var calls = 0;
        FocusVisibility.instance.addListener(() => calls++);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        expect(FocusVisibility.instance.value, isTrue);

        await _press(tester, kind);

        expect(FocusVisibility.instance.value, isFalse);
        expect(calls, 1);
      }, variant: _macOS);
    }
  });

  testWidgets('a key after a press shows it with no focus move', (
    tester,
  ) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    await _pumpFocusable(tester, node: node);
    await _press(tester, PointerDeviceKind.mouse);
    expect(FocusVisibility.instance.value, isFalse);
    var calls = 0;
    FocusVisibility.instance.addListener(() => calls++);

    await tester.sendKeyEvent(LogicalKeyboardKey.keyA);

    expect(FocusVisibility.instance.value, isTrue);
    expect(calls, 1);
    expect(node.hasPrimaryFocus, isTrue);
  }, variant: _macOS);

  testWidgets('a held key repeating after a press shows it', (tester) async {
    await _pumpFocusable(tester);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyA);
    await _press(tester, PointerDeviceKind.mouse);
    expect(FocusVisibility.instance.value, isFalse);

    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.keyA);

    expect(FocusVisibility.instance.value, isTrue);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyA);
  }, variant: _macOS);

  testWidgets('bare modifiers and Control or Meta chords keep the state', (
    tester,
  ) async {
    await _pumpFocusable(tester);
    await _press(tester, PointerDeviceKind.mouse);

    for (final modifier in [
      LogicalKeyboardKey.shiftLeft,
      LogicalKeyboardKey.controlLeft,
      LogicalKeyboardKey.altLeft,
      LogicalKeyboardKey.metaLeft,
    ]) {
      await tester.sendKeyEvent(modifier);
      expect(FocusVisibility.instance.value, isFalse, reason: '$modifier');
    }
    for (final chord in [
      LogicalKeyboardKey.metaLeft,
      LogicalKeyboardKey.controlLeft,
    ]) {
      await tester.sendKeyDownEvent(chord);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyC);
      await tester.sendKeyUpEvent(chord);
      expect(FocusVisibility.instance.value, isFalse, reason: '$chord + C');
    }

    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);

    expect(FocusVisibility.instance.value, isTrue);
  }, variant: _macOS);

  testWidgets('hover, move, scroll and pan-zoom keep the state', (
    tester,
  ) async {
    await _pumpFocusable(tester);
    await _press(tester, PointerDeviceKind.mouse);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    var calls = 0;
    FocusVisibility.instance.addListener(() => calls++);

    tester.binding.handlePointerEvent(
      const PointerHoverEvent(position: _blank),
    );
    tester.binding.handlePointerEvent(
      const PointerScrollEvent(position: _blank, scrollDelta: Offset(0, 10)),
    );
    tester.binding.handlePointerEvent(
      const PointerPanZoomStartEvent(device: 2, position: _blank),
    );
    tester.binding.handlePointerEvent(
      const PointerPanZoomUpdateEvent(
        device: 2,
        position: _blank,
        pan: Offset(3, 3),
      ),
    );
    tester.binding.handlePointerEvent(
      const PointerPanZoomEndEvent(device: 2, position: _blank),
    );
    await tester.pump();

    expect(FocusVisibility.instance.value, isTrue);
    expect(calls, 0);
  }, variant: _macOS);

  testWidgets('synthesized key down keeps the state', (tester) async {
    await _pumpFocusable(tester);
    await _press(tester, PointerDeviceKind.mouse);

    HardwareKeyboard.instance.handleKeyEvent(
      const KeyDownEvent(
        physicalKey: PhysicalKeyboardKey.keyA,
        logicalKey: LogicalKeyboardKey.keyA,
        timeStamp: Duration.zero,
        synthesized: true,
      ),
    );

    expect(FocusVisibility.instance.value, isFalse);
  }, variant: _macOS);

  group("the first read follows the platform's default mode", () {
    testWidgets('shows on a desktop platform', (tester) async {
      expect(FocusVisibility.instance.value, isTrue);
    }, variant: TargetPlatformVariant.desktop());

    testWidgets('hides on a mobile platform until a mouse is seen', (
      tester,
    ) async {
      expect(FocusVisibility.instance.value, isFalse);
      var calls = 0;
      FocusVisibility.instance.addListener(() => calls++);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer();

      expect(FocusVisibility.instance.value, isTrue);
      expect(calls, 1);
    }, variant: TargetPlatformVariant.mobile());
  });

  testWidgets('always-traditional and always-touch win', (tester) async {
    await _pumpFocusable(tester);
    _useStrategy(FocusHighlightStrategy.alwaysTraditional);
    await _press(tester, PointerDeviceKind.mouse);
    expect(FocusVisibility.instance.value, isTrue);

    _useStrategy(FocusHighlightStrategy.alwaysTouch);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    expect(FocusVisibility.instance.value, isFalse);
  }, variant: _macOS);

  testWidgets('a strategy flip shows at the next read', (tester) async {
    await _pumpFocusable(tester);
    await _press(tester, PointerDeviceKind.mouse);
    expect(FocusVisibility.instance.value, isFalse);

    _useStrategy(FocusHighlightStrategy.alwaysTouch);
    expect(FocusVisibility.instance.value, isFalse);

    _useStrategy(FocusHighlightStrategy.alwaysTraditional);
    expect(FocusVisibility.instance.value, isTrue);

    _useStrategy(FocusHighlightStrategy.automatic);
    expect(FocusVisibility.instance.value, isFalse);
  }, variant: _macOS);

  testWidgets('a strategy change that flips the default mode notifies once', (
    tester,
  ) async {
    expect(FocusVisibility.instance.value, isFalse);
    var calls = 0;
    FocusVisibility.instance.addListener(() => calls++);

    _useStrategy(FocusHighlightStrategy.alwaysTraditional);

    expect(FocusVisibility.instance.value, isTrue);
    expect(calls, 1);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('refresh shows a key the framework skipped', (tester) async {
    expect(FocusVisibility.instance.value, isFalse);
    var calls = 0;
    FocusVisibility.instance.addListener(() => calls++);
    _useStrategy(FocusHighlightStrategy.alwaysTouch);
    // Only the keyboard's own handlers see it, as a key the framework skips.
    HardwareKeyboard.instance.handleKeyEvent(
      const KeyDownEvent(
        physicalKey: PhysicalKeyboardKey.keyA,
        logicalKey: LogicalKeyboardKey.keyA,
        timeStamp: Duration.zero,
      ),
    );
    _useStrategy(FocusHighlightStrategy.automatic);
    expect(calls, 0);

    FocusVisibility.instance.refresh();

    expect(FocusVisibility.instance.value, isTrue);
    expect(calls, 1);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyA);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  group('a screen reader action keeps the state', () {
    Future<void> act(WidgetTester tester) async {
      final owner = tester.binding.rootPipelineOwner.semanticsOwner!;
      final id = tester.getSemantics(find.byType(SizedBox)).id;
      owner
        ..performAction(id, SemanticsAction.tap)
        ..performAction(id, SemanticsAction.focus);
      await tester.pump();
    }

    testWidgets('after a press', (tester) async {
      final handle = tester.ensureSemantics();
      await _pumpFocusable(tester, semantics: true);
      await _press(tester, PointerDeviceKind.mouse);

      await act(tester);

      expect(FocusVisibility.instance.value, isFalse);
      handle.dispose();
    }, variant: _macOS);

    testWidgets('after a key', (tester) async {
      final handle = tester.ensureSemantics();
      await _pumpFocusable(tester, semantics: true);
      await _press(tester, PointerDeviceKind.mouse);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);

      await act(tester);

      expect(FocusVisibility.instance.value, isTrue);
      handle.dispose();
    }, variant: _macOS);
  });

  testWidgets('showsRing follows the focus type', (tester) async {
    await _pumpFocusable(tester);
    await _press(tester, PointerDeviceKind.mouse);
    final visibility = FocusVisibility.instance;

    expect(visibility.showsRing(FocusType.focused), isTrue);
    expect(visibility.showsRing(FocusType.focusedVisible), isFalse);
    expect(visibility.showsRing(FocusType.none), isFalse);
    expect(visibility.showsRing(FocusType.invisible), isFalse);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);

    expect(visibility.showsRing(FocusType.focusedVisible), isTrue);
  }, variant: _macOS);

  testWidgets('reset forgets the last input', (tester) async {
    await _pumpFocusable(tester);
    await _press(tester, PointerDeviceKind.mouse);
    expect(FocusVisibility.instance.value, isFalse);

    FocusVisibility.resetForTesting();

    expect(FocusVisibility.instance.value, isTrue);
  }, variant: _macOS);

  group('hooks live in the next test', () {
    Future<void> expectHooksLive(WidgetTester tester) async {
      await _pumpFocusable(tester);
      var calls = 0;
      FocusVisibility.instance.addListener(() => calls++);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      expect(FocusVisibility.instance.value, isTrue);

      await _press(tester, PointerDeviceKind.mouse);

      expect(FocusVisibility.instance.value, isFalse);
      expect(calls, 1);
    }

    testWidgets('part 1', expectHooksLive, variant: _macOS);
    testWidgets('part 2', expectHooksLive, variant: _macOS);
  });

  testWidgets('a new focus manager with no reset forgets the last input and '
      'still hears a key', (tester) async {
    await _pumpFocusable(tester);
    await _press(tester, PointerDeviceKind.mouse);
    expect(FocusVisibility.instance.value, isFalse);

    // What the test binding does between two tests.
    await tester.pumpWidget(const SizedBox());
    final owner = tester.binding.buildOwner!;
    owner.focusManager.dispose();
    owner.focusManager = FocusManager()..registerGlobalHandlers();
    HardwareKeyboard.instance.clearState();

    expect(FocusVisibility.instance.value, isTrue);
    await _pumpFocusable(tester);
    await _press(tester, PointerDeviceKind.mouse);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    expect(FocusVisibility.instance.value, isTrue);
  }, variant: _macOS);
}
