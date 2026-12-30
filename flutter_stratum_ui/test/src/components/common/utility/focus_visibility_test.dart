import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_visibility.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_item_row.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/popup_menu.dart';
import 'package:flutter_stratum_ui/src/themes/constant/focus_type.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/fake_stratum_theme.dart';
import '../fakes/focus_ring_probe.dart';
import '../fakes/shortcut_keys.dart';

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

/// Two buttons, `clicked` and `target`, on a page whose Command K runs
/// [onInvoked].
Future<void> _pumpButtons(
  WidgetTester tester, {
  required VoidCallback onInvoked,
  bool isDeclared = true,
  Widget? beside,
}) async {
  final buttons = Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final label in ['clicked', 'target'])
        _focusHost(StratumButton(label: label, onPressed: () {})),
      ?beside,
    ],
  );
  await tester.pumpWidget(
    themedHost(
      Navigator(
        onGenerateRoute: (_) => PageRouteBuilder<void>(
          pageBuilder: (_, _, _) => Center(
            child: StratumShortcutScope(
              shortcuts: [
                if (isDeclared)
                  StratumKeyboardShortcut(
                    id: 'find',
                    keys: const [
                      StratumKey.primary(),
                      StratumKey.character('K'),
                    ],
                    onInvoked: onInvoked,
                  ),
              ],
              child: buttons,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// [button] below a node that takes no focus, from which [_nodeOf] reads the
/// button's own.
Widget _focusHost(Widget button) =>
    Focus(canRequestFocus: false, skipTraversal: true, child: button);

FocusNode _nodeOf(WidgetTester tester, String label) =>
    Focus.of(tester.element(_button(label))).traversalDescendants.first;

Finder _button(String label) => find.widgetWithText(StratumButton, label);

/// Clicks the button [label] with a mouse.
Future<void> _click(WidgetTester tester, String label) async {
  await tester.tap(_button(label), kind: PointerDeviceKind.mouse);
  await tester.pumpAndSettle();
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

  group('a shortcut its keys ran', () {
    testWidgets('shows the ring of the button it focuses after a click, until '
        'the next press', (tester) async {
      await _pumpButtons(
        tester,
        onInvoked: () => _nodeOf(tester, 'target').requestFocus(),
      );
      await _click(tester, 'clicked');
      expect(focusRingAlpha(tester, _button('clicked')), 0);

      await pressCommandK(tester);
      await tester.pumpAndSettle();
      expect(_nodeOf(tester, 'target').hasPrimaryFocus, isTrue);
      expect(focusRingAlpha(tester, _button('target')), greaterThan(0));

      await _press(tester, PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      expect(_nodeOf(tester, 'target').hasPrimaryFocus, isTrue);
      expect(focusRingAlpha(tester, _button('target')), 0);
    }, variant: _macOS);

    testWidgets('changes no ring when the focus stays on the clicked button', (
      tester,
    ) async {
      var runs = 0;
      await _pumpButtons(tester, onInvoked: () => runs++);
      await _click(tester, 'target');
      // A click moves no focus to a button, so the test gives it.
      _nodeOf(tester, 'target').requestFocus();
      await tester.pumpAndSettle();

      await pressCommandK(tester);
      await tester.pumpAndSettle();

      expect(runs, 1);
      expect(_nodeOf(tester, 'target').hasPrimaryFocus, isTrue);
      expect(focusRingAlpha(tester, _button('target')), 0);

      // The run is over, so a later move by code follows the click.
      FocusManager.instance.primaryFocus!.nextFocus();
      await tester.pumpAndSettle();
      expect(_nodeOf(tester, 'target').hasPrimaryFocus, isFalse);
      expect(FocusVisibility.instance.value, isFalse);
    }, variant: _macOS);

    testWidgets('changes no ring when the clicked button gets the focus back', (
      tester,
    ) async {
      await _pumpButtons(
        tester,
        onInvoked: () {
          final target = _nodeOf(tester, 'target')..unfocus();
          tester.binding.addPostFrameCallback((_) => target.requestFocus());
        },
      );
      await _click(tester, 'clicked');
      _nodeOf(tester, 'target').requestFocus();
      await tester.pumpAndSettle();

      await pressCommandK(tester);
      await tester.pumpAndSettle();

      expect(_nodeOf(tester, 'target').hasPrimaryFocus, isTrue);
      expect(focusRingAlpha(tester, _button('target')), 0);
    }, variant: _macOS);

    testWidgets('counts no focus a press moves before the next frame', (
      tester,
    ) async {
      await _pumpButtons(tester, onInvoked: () {});
      await _click(tester, 'clicked');

      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      await tester.tap(_button('target'), kind: PointerDeviceKind.mouse);
      _nodeOf(tester, 'target').requestFocus();
      await tester.pumpAndSettle();

      expect(_nodeOf(tester, 'target').hasPrimaryFocus, isTrue);
      expect(focusRingAlpha(tester, _button('target')), 0);
    }, variant: _macOS);

    testWidgets('shows the ring in a dialog it opens', (tester) async {
      final inDialog = FocusNode();
      addTearDown(inDialog.dispose);
      await _pumpButtons(
        tester,
        onInvoked: () => showGeneralDialog<void>(
          context: tester.element(_button('clicked')),
          pageBuilder: (_, _, _) => Center(
            child: StratumInkWell(
              autofocus: true,
              focusNode: inDialog,
              onTap: () {},
              child: const SizedBox(width: 20, height: 20),
            ),
          ),
        ),
      );
      await _click(tester, 'clicked');

      await pressCommandK(tester);
      await tester.pumpAndSettle();

      expect(inDialog.hasPrimaryFocus, isTrue);
      expect(
        focusRingAlpha(
          tester,
          find.byWidgetPredicate(
            (widget) =>
                widget is StratumInkWell && widget.focusNode == inDialog,
          ),
        ),
        greaterThan(0),
      );
    }, variant: _macOS);

    testWidgets('shows the ring in a menu it opens', (tester) async {
      final menu = StratumOverlayController();
      addTearDown(menu.dispose);
      await _pumpButtons(
        tester,
        onInvoked: menu.open,
        beside: StratumPopupMenu(
          controller: menu,
          triggerLabel: 'More',
          items: [StratumMenuItem.action(label: 'Copy', onPressed: () {})],
          child: const SizedBox(width: 20, height: 20),
        ),
      );
      await _click(tester, 'clicked');

      await pressCommandK(tester);
      await tester.pumpAndSettle();

      expect(
        focusRingAlpha(tester, find.widgetWithText(MenuItemRow, 'Copy')),
        greaterThan(0),
      );
    }, variant: _macOS);

    testWidgets('shows no ring where always-touch rules', (tester) async {
      _useStrategy(FocusHighlightStrategy.alwaysTouch);
      await _pumpButtons(
        tester,
        onInvoked: () => _nodeOf(tester, 'target').requestFocus(),
      );

      await pressCommandK(tester);
      await tester.pumpAndSettle();

      expect(_nodeOf(tester, 'target').hasPrimaryFocus, isTrue);
      expect(focusRingAlpha(tester, _button('target')), 0);
    }, variant: _macOS);

    testWidgets('shows the ring of the trigger after a run from a menu a click '
        'opened', (tester) async {
      final menu = StratumOverlayController();
      addTearDown(menu.dispose);
      var runs = 0;
      await _pumpButtons(
        tester,
        onInvoked: () => runs++,
        beside: StratumPopupMenu(
          controller: menu,
          triggerLabel: 'More',
          items: [StratumMenuItem.action(label: 'Copy', onPressed: () {})],
          child: _focusHost(StratumButton(label: 'trigger', onPressed: () {})),
        ),
      );
      await _click(tester, 'trigger');
      expect(menu.isOpen, isTrue);

      await pressCommandK(tester);
      await tester.pumpAndSettle();

      expect(runs, 1);
      expect(menu.isOpen, isFalse);
      expect(_nodeOf(tester, 'trigger').hasPrimaryFocus, isTrue);
      expect(focusRingAlpha(tester, _button('trigger')), 1);
    }, variant: _macOS);

    testWidgets('shows the ring of the button that gets the focus when the '
        'action removes the focused one', (tester) async {
      final isGone = ValueNotifier(false);
      addTearDown(isGone.dispose);
      await _pumpButtons(
        tester,
        onInvoked: () => isGone.value = true,
        beside: ValueListenableBuilder(
          valueListenable: isGone,
          builder: (_, gone, _) => gone
              ? const SizedBox()
              : _focusHost(StratumButton(label: 'mine', onPressed: () {})),
        ),
      );
      _nodeOf(tester, 'target').requestFocus();
      await tester.pumpAndSettle();
      await _click(tester, 'mine');
      _nodeOf(tester, 'mine').requestFocus();
      await tester.pumpAndSettle();

      await pressCommandK(tester);
      await tester.pumpAndSettle();

      expect(_nodeOf(tester, 'target').hasPrimaryFocus, isTrue);
      expect(focusRingAlpha(tester, _button('target')), 1);
    }, variant: _macOS);
  });

  testWidgets('a chord no scope declares shows no ring where its handler moves '
      'the focus', (tester) async {
    await _pumpButtons(
      tester,
      isDeclared: false,
      onInvoked: () {},
      beside: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.keyK, meta: true): () =>
              _nodeOf(tester, 'target').requestFocus(),
        },
        child: _focusHost(StratumButton(label: 'handler', onPressed: () {})),
      ),
    );
    await _click(tester, 'handler');
    _nodeOf(tester, 'handler').requestFocus();
    await tester.pumpAndSettle();

    await pressCommandK(tester);
    await tester.pumpAndSettle();

    expect(_nodeOf(tester, 'target').hasPrimaryFocus, isTrue);
    expect(focusRingAlpha(tester, _button('target')), 0);
  }, variant: _macOS);
}
