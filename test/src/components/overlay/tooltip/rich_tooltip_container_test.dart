import 'dart:ui' show Tristate;

import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_setup.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_shortcut_hint_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_touch_trigger.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/tooltip_trigger.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_group.dart';
import 'package:flutter_stratum_ui/src/components/overlay/overlay_bubble_border.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/rich_tooltip.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/rich_tooltip_container.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';

const _triggerKey = Key('trigger');
const _afterKey = Key('after');
const _beforeKey = Key('before');
const _name = 'Share';
const _title = 'Share a view';
const _description = 'Send a read-only link.';
const _primary = 'Copy link';
const _secondary = 'Not now';
const _tick = Duration(milliseconds: 1);
const _minContrast = 4.5;
const _screenMargin = 8.0;

Finder get _trigger => find.byKey(_triggerKey);

Finder get _after => find.byKey(_afterKey);

Finder get _beforeFinder => find.byKey(_beforeKey);

Finder get _bubble => find.byType(StratumRichTooltip);

Finder _button(String label) => find.ancestor(
  of: find.descendant(of: _bubble, matching: find.text(label)),
  matching: find.byType(StratumButton),
);

/// A tap surface with no name of its own, 48 px square.
Widget _glyph() => StratumInkWell(
  key: _triggerKey,
  onTap: () {},
  child: const SizedBox.square(dimension: 48),
);

/// A trigger that is no tap surface, so the container names its node.
Widget _plain() =>
    const Focus(key: _triggerKey, child: SizedBox.square(dimension: 48));

/// The Tab stop before the trigger.
Widget _before() => StratumInkWell(
  key: _beforeKey,
  onTap: () {},
  child: const SizedBox.square(dimension: 48),
);

/// The next Tab stop after the trigger.
Widget _next() => StratumInkWell(
  key: _afterKey,
  onTap: () {},
  child: const SizedBox.square(dimension: 48),
);

StratumRichTooltip _tooltip({
  String? title = _title,
  String? description = _description,
  String? primaryActionLabel = _primary,
  String? secondaryActionLabel = _secondary,
  StratumKeyboardShortcut? shortcut,
  double? customWidth,
  VoidCallback? onPrimaryPressed,
  VoidCallback? onSecondaryPressed,
}) => StratumRichTooltip(
  title: title,
  shortcut: shortcut,
  description: description,
  primaryActionLabel: primaryActionLabel,
  secondaryActionLabel: secondaryActionLabel,
  customWidth: customWidth,
  onPrimaryPressed: onPrimaryPressed ?? () {},
  onSecondaryPressed: onSecondaryPressed ?? () {},
);

Widget _container(
  Widget child, {
  StratumRichTooltip? tooltip,
  StratumOverlaySide side = StratumOverlaySide.top,
  StratumTouchTrigger touchTrigger = StratumTouchTrigger.longPress,
  StratumOverlayController? controller,
}) => StratumRichTooltipContainer(
  triggerLabel: _name,
  tooltip: tooltip ?? _tooltip(),
  side: side,
  touchTrigger: touchTrigger,
  controller: controller,
  child: child,
);

/// [child] centered under the package default themes, in an app that owns
/// the overlay the bubble opens in.
Widget _app(
  Widget child, {
  double textScale = 1,
  ThemeMode mode = ThemeMode.light,
  StratumHighContrastMode highContrast = StratumHighContrastMode.off,
  StratumShortcutHintVisibility visibility = .always,
}) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  home: _themed(
    child,
    textScale: textScale,
    mode: mode,
    highContrast: highContrast,
    visibility: visibility,
  ),
);

/// The share shortcut a scope above the trigger declares.
StratumKeyboardShortcut _share() => StratumKeyboardShortcut(
  id: 'share',
  keys: const [StratumKey.primary(), StratumKey.character('K')],
  onInvoked: () {},
);

Widget _themed(
  Widget child, {
  double textScale = 1,
  ThemeMode mode = ThemeMode.light,
  StratumHighContrastMode highContrast = StratumHighContrastMode.off,
  StratumShortcutHintVisibility visibility = .always,
}) => Builder(
  builder: (context) => MediaQuery(
    data: MediaQuery.of(context)
        .copyWith(textScaler: TextScaler.linear(textScale)),
    child: StratumThemeApplication(
      themes: defaultThemeSet,
      themeMode: mode,
      highContrast: highContrast,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: ShortcutSetup(
          overrides: const {},
          hintVisibility: visibility,
          child: StratumShortcutScope(
            shortcuts: [_share()],
            child: Center(child: child),
          ),
        ),
      ),
    ),
  ),
);

/// Pushes a route showing [page] over the app's home.
void _pushPage(WidgetTester tester, WidgetBuilder page) {
  tester
      .state<NavigatorState>(find.byType(Navigator))
      .push(
        PageRouteBuilder<void>(pageBuilder: (context, _, _) => page(context)),
      );
}

/// The container above [_next], so Tab leaves the trigger onto it.
Widget _withNext(Widget container) => Column(
  mainAxisSize: MainAxisSize.min,
  children: [container, const SizedBox(height: 24), _next()],
);

Future<void> _tab(WidgetTester tester, {bool shift = false}) async {
  if (shift) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  if (shift) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
  await tester.pumpAndSettle();
}

/// Whether primary focus sits on or inside [target].
bool _hasFocusIn(Finder target) {
  final focused = FocusManager.instance.primaryFocus?.context;
  if (focused == null) return false;
  final element = target.evaluate().single;
  var found = identical(focused, element);
  focused.visitAncestorElements((ancestor) {
    found = found || identical(ancestor, element);
    return !found;
  });
  return found;
}

Future<TestGesture> _mouse(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: const Offset(700, 500));
  addTearDown(mouse.removePointer);
  return mouse;
}

/// Every semantics node of the screen, with its data and its ancestors' count.
List<SemanticsNode> _nodes(WidgetTester tester) {
  final found = <SemanticsNode>[];
  void visit(SemanticsNode node) {
    found.add(node);
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return found;
}

SemanticsNode _nodeLabelled(WidgetTester tester, String label) =>
    _nodes(tester).firstWhere((node) => node.getSemanticsData().label == label);

bool _isUnder(SemanticsNode node, SemanticsNode ancestor) {
  var parent = node.parent;
  while (parent != null) {
    if (identical(parent, ancestor)) return true;
    parent = parent.parent;
  }
  return false;
}

/// A hint: a bubble with no action.
StratumRichTooltip _hintOnly() =>
    _tooltip(primaryActionLabel: null, secondaryActionLabel: null);

/// The distance from the trigger's edge to the bubble's facing edge on the
/// physical edge [side] names, left to right.
double _distance(WidgetTester tester, StratumOverlaySide side) {
  final trigger = tester.getRect(_trigger);
  final bubble = tester.getRect(_bubble);
  return switch (side) {
    StratumOverlaySide.top => trigger.top - bubble.bottom,
    StratumOverlaySide.bottom => bubble.top - trigger.bottom,
    StratumOverlaySide.start => trigger.left - bubble.right,
    StratumOverlaySide.end => bubble.left - trigger.right,
  };
}

Finder get _shape => find.descendant(
  of: _bubble,
  matching: find.byWidgetPredicate(
    (widget) => widget is DecoratedBox && widget.decoration is ShapeDecoration,
  ),
);

OverlayBubbleBorder _border(WidgetTester tester) =>
    (tester.widget<DecoratedBox>(_shape.first).decoration as ShapeDecoration)
            .shape
        as OverlayBubbleBorder;

/// The contrast ratio of the title the open bubble draws against the fill
/// behind it, read from the painted widgets: a bubble in an overlay is out of
/// reach of the contrast guideline.
double _bubbleContrast(WidgetTester tester) {
  final page = StratumTheme.of(tester.element(_trigger))
      .color
      .background
      .defaults
      .normal;
  final fill = Color.alphaBlend(
    (tester.widget<DecoratedBox>(_shape.first).decoration as ShapeDecoration)
        .color!,
    page,
  );
  final text = Color.alphaBlend(
    tester
        .widget<Text>(find.descendant(of: _bubble, matching: find.text(_title)))
        .style!
        .color!,
    fill,
  );
  final lighter = text.computeLuminance() > fill.computeLuminance()
      ? text
      : fill;
  final darker = identical(lighter, text) ? fill : text;
  return (lighter.computeLuminance() + 0.05) /
      (darker.computeLuminance() + 0.05);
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

  group('StratumRichTooltipContainer', () {
    testWidgets('builds only the child while closed', (tester) async {
      await tester.pumpWidget(
        _app(_container(_glyph(), controller: controller)),
      );

      expect(_trigger, findsOneWidget);
      expect(_bubble, findsNothing);

      controller.open();
      await tester.pumpAndSettle();

      expect(_bubble, findsOneWidget);
    });

    for (final side in StratumOverlaySide.values) {
      testWidgets(
        'opens the bubble on the ${side.name} side with its body 12 px '
        'and its tail tip 6 px from the trigger',
        (tester) async {
          await tester.pumpWidget(
            _app(_container(_glyph(), side: side, controller: controller)),
          );
          controller.open();
          await tester.pumpAndSettle();

          const tailHeight = 6;
          expect(_distance(tester, side), moreOrLessEquals(6));
          expect(_distance(tester, side) + tailHeight, moreOrLessEquals(12));
        },
      );
    }

    testWidgets('without a side or touch trigger the bubble sits above and a '
        'long-press opens it', (tester) async {
      await tester.pumpWidget(
        _app(
          StratumRichTooltipContainer(
            triggerLabel: _name,
            tooltip: _tooltip(),
            controller: controller,
            child: _glyph(),
          ),
        ),
      );
      expect(controller.isOpen, isFalse);

      await tester.longPress(_trigger);
      await tester.pump();

      expect(controller.isOpen, isTrue);
      await tester.pumpAndSettle();
      expect(
        tester.getRect(_bubble).bottom,
        lessThan(tester.getRect(_trigger).top),
      );
    });

    testWidgets("hands a bubble with actions to the engine's interactive "
        'mode and one without to the hint mode', (tester) async {
      bool interactive() => tester
          .widget<TooltipTrigger>(find.byType(TooltipTrigger))
          .interactive;

      await tester.pumpWidget(_app(_container(_glyph())));
      expect(interactive(), isTrue);

      await tester.pumpWidget(_app(_container(_glyph(), tooltip: _hintOnly())));
      expect(interactive(), isFalse);
    });

    testWidgets('a named trigger keeps its name and reads a different hint '
        'as its description', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          _container(
            StratumInkWell(
              key: _triggerKey,
              onTap: () {},
              semantics: const SemanticsProperties(label: _name),
              child: const SizedBox.square(dimension: 48),
            ),
            tooltip: _hintOnly(),
          ),
        ),
      );

      final data = tester.getSemantics(_trigger).getSemanticsData();
      expect(data.label, _name);
      expect(data.tooltip, '$_title\n$_description');
      handle.dispose();
    });
  });

  group('StratumRichTooltipContainer with actions', () {
    testWidgets('stays open while the pointer moves from the trigger onto the '
        'bubble, and the actions answer it', (tester) async {
      var pressed = 0;
      await tester.pumpWidget(
        _app(
          _container(
            _glyph(),
            tooltip: _tooltip(onPrimaryPressed: () => pressed++),
            controller: controller,
          ),
        ),
      );
      final mouse = await _mouse(tester);
      await mouse.moveTo(tester.getCenter(_trigger));
      await tester.pump(tooltipHoverDelay + _tick);
      expect(controller.isOpen, isTrue);

      await mouse.moveTo(tester.getCenter(_button(_primary)));
      await tester.pump(tooltipLeaveDelay * 3);
      expect(controller.isOpen, isTrue);

      await mouse.down(tester.getCenter(_button(_primary)));
      await mouse.up();
      await tester.pump();
      expect(pressed, 1);
    });

    testWidgets('closes 100 ms after the pointer has left both the trigger '
        'and the bubble', (tester) async {
      await tester.pumpWidget(
        _app(_container(_glyph(), controller: controller)),
      );
      final mouse = await _mouse(tester);
      await mouse.moveTo(tester.getCenter(_trigger));
      await tester.pump(tooltipHoverDelay + _tick);
      await mouse.moveTo(tester.getCenter(_button(_primary)));
      await tester.pump(tooltipLeaveDelay * 3);

      await mouse.moveTo(const Offset(700, 500));
      await tester.pump(tooltipLeaveDelay - _tick);
      expect(controller.isOpen, isTrue);
      await tester.pump(_tick * 2);

      expect(controller.isOpen, isFalse);
    });

    for (final (name, tooltip) in [
      (
        'tailSide',
        const StratumRichTooltip(
          title: _title,
          tailSide: StratumOverlaySide.top,
        ),
      ),
      ('tailOffset', const StratumRichTooltip(title: _title, tailOffset: 0.2)),
    ]) {
      testWidgets('a tooltip that sets its own $name asserts in debug', (
        tester,
      ) async {
        await tester.pumpWidget(_app(_container(_glyph(), tooltip: tooltip)));

        expect(tester.takeException(), isA<AssertionError>());
      });
    }

    testWidgets('closes the tooltip and then runs the pressed action', (
      tester,
    ) async {
      var wasOpenInCallback = true;
      await tester.pumpWidget(
        _app(
          _container(
            _glyph(),
            tooltip: _tooltip(
              onPrimaryPressed: () => wasOpenInCallback = controller.isOpen,
            ),
            controller: controller,
          ),
        ),
      );
      controller.open();
      await tester.pumpAndSettle();

      await tester.tap(_button(_primary));
      await tester.pumpAndSettle();

      expect(wasOpenInCallback, isFalse);
      expect(controller.isOpen, isFalse);
      expect(_bubble, findsNothing);
    });

    testWidgets('closes on an outside click', (tester) async {
      await tester.pumpWidget(
        _app(_container(_glyph(), controller: controller)),
      );
      controller.open();
      await tester.pumpAndSettle();

      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();

      expect(controller.isOpen, isFalse);
    });

    testWidgets('stays open on a tap on the bubble that is no action', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(_container(_glyph(), controller: controller)),
      );
      controller.open();
      await tester.pumpAndSettle();

      await tester.tap(find.text(_description));
      await tester.pumpAndSettle();

      expect(controller.isOpen, isTrue);
    });

    testWidgets('Tab from the trigger moves focus to the first action and the '
        'tooltip stays open', (tester) async {
      await tester.pumpWidget(
        _app(_withNext(_container(_glyph(), controller: controller))),
      );

      await _tab(tester);
      expect(_hasFocusIn(_trigger), isTrue);
      expect(controller.isOpen, isTrue);

      await _tab(tester);
      expect(_hasFocusIn(_button(_primary)), isTrue);
      expect(controller.isOpen, isTrue);

      await _tab(tester);
      expect(_hasFocusIn(_button(_secondary)), isTrue);
      expect(controller.isOpen, isTrue);
    });

    testWidgets('Tab past the last action closes the tooltip and moves focus '
        'to the element after the trigger', (tester) async {
      await tester.pumpWidget(
        _app(_withNext(_container(_glyph(), controller: controller))),
      );
      await _tab(tester);
      await _tab(tester);
      await _tab(tester);

      await _tab(tester);

      expect(controller.isOpen, isFalse);
      expect(_bubble, findsNothing);
      expect(_hasFocusIn(_after), isTrue);
    });

    testWidgets('Shift+Tab from the first action returns focus to the trigger '
        'and keeps the tooltip open', (tester) async {
      await tester.pumpWidget(
        _app(_withNext(_container(_glyph(), controller: controller))),
      );
      await _tab(tester);
      await _tab(tester);

      await _tab(tester, shift: true);

      expect(_hasFocusIn(_trigger), isTrue);
      expect(controller.isOpen, isTrue);
    });

    testWidgets('Escape closes the tooltip and returns focus to the trigger '
        'from an action', (tester) async {
      await tester.pumpWidget(
        _app(_withNext(_container(_glyph(), controller: controller))),
      );
      await _tab(tester);
      await _tab(tester);
      expect(_hasFocusIn(_button(_primary)), isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(controller.isOpen, isFalse);
      expect(_hasFocusIn(_trigger), isTrue);
    });

    testWidgets('Escape from the second action closes the tooltip and returns '
        'focus to the trigger', (tester) async {
      await tester.pumpWidget(
        _app(_withNext(_container(_glyph(), controller: controller))),
      );
      await _tab(tester);
      await _tab(tester);
      await _tab(tester);
      expect(_hasFocusIn(_button(_secondary)), isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(controller.isOpen, isFalse);
      expect(_hasFocusIn(_trigger), isTrue);
    });

    testWidgets('Shift+Tab from the trigger closes the tooltip and moves focus '
        'to the element before it', (tester) async {
      await tester.pumpWidget(
        _app(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _before(),
              const SizedBox(height: 24),
              _container(_glyph(), controller: controller),
            ],
          ),
        ),
      );
      await _tab(tester);
      await _tab(tester);
      expect(_hasFocusIn(_trigger), isTrue);
      expect(controller.isOpen, isTrue);

      await _tab(tester, shift: true);

      expect(controller.isOpen, isFalse);
      expect(_hasFocusIn(_beforeFinder), isTrue);
    });

    testWidgets('back closes the tooltip first and keeps the route, and the '
        'next back pops it', (tester) async {
      await tester.pumpWidget(_app(const SizedBox()));
      _pushPage(
        tester,
        (context) => _themed(_container(_glyph(), controller: controller)),
      );
      await tester.pumpAndSettle();
      await tester.longPress(_trigger);
      await tester.pump();
      expect(controller.isOpen, isTrue);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(controller.isOpen, isFalse);
      expect(_trigger, findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(_trigger, findsNothing);
    });

    testWidgets('an action that pops the route pops it in one press', (
      tester,
    ) async {
      await tester.pumpWidget(_app(const SizedBox()));
      _pushPage(
        tester,
        (context) => _themed(
          Builder(
            builder: (context) => _container(
              _glyph(),
              tooltip: _tooltip(
                onPrimaryPressed: () => Navigator.maybePop(context),
              ),
              controller: controller,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.longPress(_trigger);
      await tester.pump();

      await tester.tap(_button(_primary));
      await tester.pumpAndSettle();

      expect(_trigger, findsNothing);
    });

    testWidgets('Escape returns focus to the trigger when focus reached an '
        'action without Tab', (tester) async {
      await tester.pumpWidget(
        _app(_withNext(_container(_glyph(), controller: controller))),
      );
      controller.open();
      await tester.pumpAndSettle();
      Focus.of(
        tester.element(
          find.descendant(of: _bubble, matching: find.text(_primary)),
        ),
      ).requestFocus();
      await tester.pump();
      expect(_hasFocusIn(_button(_primary)), isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(controller.isOpen, isFalse);
      expect(_hasFocusIn(_trigger), isTrue);
    });

    testWidgets('Tab reveals an action that sits below the fold of a tall '
        'bubble', (tester) async {
      tester.view.physicalSize = const Size(400, 500);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final long = List.filled(
        40,
        'A long sentence of tooltip text.',
      ).join(' ');
      await tester.pumpWidget(
        _app(
          _withNext(
            _container(
              _glyph(),
              tooltip: _tooltip(description: long),
              side: StratumOverlaySide.bottom,
              controller: controller,
            ),
          ),
          textScale: 2,
        ),
      );
      await _tab(tester);

      await _tab(tester);
      expect(_hasFocusIn(_button(_primary)), isTrue);
      var bubble = tester.getRect(_bubble);
      var action = tester.getRect(_button(_primary));
      expect(action.top, greaterThanOrEqualTo(bubble.top));
      expect(action.bottom, lessThanOrEqualTo(bubble.bottom));

      await _tab(tester);
      expect(_hasFocusIn(_button(_secondary)), isTrue);
      bubble = tester.getRect(_bubble);
      action = tester.getRect(_button(_secondary));
      expect(action.bottom, lessThanOrEqualTo(bubble.bottom));
    });

    testWidgets('moves focus back to the trigger when an action closes it by '
        'the keyboard', (tester) async {
      await tester.pumpWidget(
        _app(_withNext(_container(_glyph(), controller: controller))),
      );
      await _tab(tester);
      await _tab(tester);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(controller.isOpen, isFalse);
      expect(_hasFocusIn(_trigger), isTrue);
    });

    testWidgets('a touch long-press opens it with no timeout, and only an '
        'outside tap closes it', (tester) async {
      await tester.pumpWidget(
        _app(_container(_glyph(), controller: controller)),
      );

      await tester.longPress(_trigger);
      await tester.pump(const Duration(seconds: 30));
      expect(controller.isOpen, isTrue);

      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(controller.isOpen, isFalse);
    });

    testWidgets('a touch tap that opens it stays open until an outside tap', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          _container(
            _glyph(),
            touchTrigger: StratumTouchTrigger.tap,
            controller: controller,
          ),
        ),
      );

      await tester.tap(_trigger);
      await tester.pump(const Duration(seconds: 30));
      expect(controller.isOpen, isTrue);

      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(controller.isOpen, isFalse);
    });

    testWidgets('a touch long-press closes it by an action, which then runs', (
      tester,
    ) async {
      var pressed = false;
      await tester.pumpWidget(
        _app(
          _container(
            _glyph(),
            tooltip: _tooltip(onSecondaryPressed: () => pressed = true),
            controller: controller,
          ),
        ),
      );
      await tester.longPress(_trigger);
      await tester.pump();

      await tester.tap(_button(_secondary));
      await tester.pumpAndSettle();

      expect(pressed, isTrue);
      expect(controller.isOpen, isFalse);
    });

    testWidgets('on desktop, Tab from the trigger lands on the first action '
        'and never on the scroll box of a tall bubble', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      tester.view.physicalSize = const Size(400, 300);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app(
          _withNext(
            _container(
              _glyph(),
              tooltip: _tooltip(description: List.filled(30, 'word').join(' ')),
              side: StratumOverlaySide.bottom,
              controller: controller,
            ),
          ),
          textScale: 2,
        ),
      );
      await _tab(tester);

      await _tab(tester);
      expect(_hasFocusIn(_button(_primary)), isTrue);

      await _tab(tester);
      expect(_hasFocusIn(_button(_secondary)), isTrue);

      await _tab(tester);
      expect(controller.isOpen, isFalse);
      expect(_hasFocusIn(_after), isTrue);
    });
  });

  group('StratumRichTooltipContainer without actions', () {
    testWidgets('a hint with no action closes after the touch hold', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          _container(
            _glyph(),
            tooltip: _tooltip(
              primaryActionLabel: null,
              secondaryActionLabel: null,
            ),
            controller: controller,
          ),
        ),
      );

      await tester.longPress(_trigger);
      await tester.pump(tooltipTouchHold + _tick);
      await tester.pumpAndSettle();

      expect(controller.isOpen, isFalse);
    });

    testWidgets('a hint with no action takes no Tab stop', (tester) async {
      await tester.pumpWidget(
        _app(
          _withNext(
            _container(
              _glyph(),
              tooltip: _tooltip(
                primaryActionLabel: null,
                secondaryActionLabel: null,
              ),
              controller: controller,
            ),
          ),
        ),
      );
      await _tab(tester);
      expect(controller.isOpen, isTrue);

      await _tab(tester);

      expect(_hasFocusIn(_after), isTrue);
    });

    testWidgets(
      'screen reader: the trigger reads the title and the description as its '
      'description, and the bubble stays hidden',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _app(
            _container(
              _glyph(),
              tooltip: _tooltip(
                primaryActionLabel: null,
                secondaryActionLabel: null,
              ),
              controller: controller,
            ),
          ),
        );
        controller.open();
        await tester.pumpAndSettle();

        final data = tester.getSemantics(_trigger).getSemanticsData();
        expect(data.label, _name);
        expect(data.tooltip, '$_title\n$_description');
        expect(find.bySemanticsLabel(_title), findsNothing);
        expect(data.flagsCollection.isExpanded, Tristate.none);
        handle.dispose();
      },
    );
  });

  group('StratumRichTooltipContainer hint reading', () {
    testWidgets('screen reader: a title equal to the trigger label is read '
        'once, with the '
        'description alone as the trigger description', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          _container(
            _glyph(),
            tooltip: _tooltip(
              title: _name,
              primaryActionLabel: null,
              secondaryActionLabel: null,
            ),
            controller: controller,
          ),
        ),
      );

      final data = tester.getSemantics(_trigger).getSemanticsData();
      expect(data.label, _name);
      expect(data.tooltip, _description);
      handle.dispose();
    });

    testWidgets(
      'screen reader: a title and a description equal to the trigger label add '
      'no description',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _app(
            _container(
              _glyph(),
              tooltip: _tooltip(
                title: _name,
                description: null,
                primaryActionLabel: null,
                secondaryActionLabel: null,
              ),
              controller: controller,
            ),
          ),
        );

        final data = tester.getSemantics(_trigger).getSemanticsData();
        expect(data.label, _name);
        expect(data.tooltip, isEmpty);
        handle.dispose();
      },
    );
  });

  group('StratumRichTooltipContainer screen reader', () {
    testWidgets(
      'screen reader: a trigger with no tap surface reads its name and whether '
      'it is expanded',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _app(_container(_plain(), controller: controller)),
        );

        var data = tester.getSemantics(_trigger).getSemanticsData();
        expect(data.label, _name);
        expect(data.flagsCollection.isExpanded, Tristate.isFalse);

        controller.open();
        await tester.pumpAndSettle();
        data = tester.getSemantics(_trigger).getSemanticsData();
        expect(data.label, _name);
        expect(data.flagsCollection.isExpanded, Tristate.isTrue);

        controller.close();
        await tester.pumpAndSettle();
        data = tester.getSemantics(_trigger).getSemanticsData();
        expect(data.flagsCollection.isExpanded, Tristate.isFalse);
        handle.dispose();
      },
    );

    testWidgets(
      'screen reader: a tap-surface trigger reads its name and whether it is '
      'expanded on its one node',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _app(_container(_glyph(), controller: controller)),
        );

        var data = tester.getSemantics(_trigger).getSemanticsData();
        expect(data.label, _name);
        expect(data.flagsCollection.isExpanded, Tristate.isFalse);

        controller.open();
        await tester.pumpAndSettle();
        data = tester.getSemantics(_trigger).getSemanticsData();
        expect(data.label, _name);
        expect(data.flagsCollection.isExpanded, Tristate.isTrue);
        handle.dispose();
      },
    );

    testWidgets(
      'screen reader: a tap surface with no tooltip has no expanded state',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_app(_glyph()));

        final data = tester.getSemantics(_trigger).getSemanticsData();
        expect(data.flagsCollection.isExpanded, Tristate.none);
        handle.dispose();
      },
    );

    testWidgets(
      'screen reader: a bubble with a title reads as a region named by it that '
      'holds the actions',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _app(_container(_glyph(), controller: controller)),
        );
        controller.open();
        await tester.pumpAndSettle();

        final region = _nodeLabelled(tester, _title);
        expect(region.getSemanticsData().label, _title);
        for (final label in [_primary, _secondary]) {
          expect(_isUnder(_nodeLabelled(tester, label), region), isTrue);
        }
        expect(
          _nodes(tester).where((n) => n.getSemanticsData().label == _title),
          hasLength(1),
        );
        handle.dispose();
      },
    );

    testWidgets(
      'screen reader: a bubble with no title reads as a region named by the '
      "trigger's label",
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _app(
            _container(
              _glyph(),
              tooltip: _tooltip(title: null),
              controller: controller,
            ),
          ),
        );
        controller.open();
        await tester.pumpAndSettle();

        final region = _nodes(tester).firstWhere(
          (node) =>
              node.getSemanticsData().label == _name &&
              !identical(node, tester.getSemantics(_trigger)),
        );
        expect(_isUnder(_nodeLabelled(tester, _primary), region), isTrue);
        handle.dispose();
      },
    );
  });

  group('StratumRichTooltipContainer sizing', () {
    testWidgets(
      'text scale: at twice the text scale a tall bubble stops 8 px short of '
      'the open side and scrolls its text',
      (tester) async {
        tester.view.physicalSize = const Size(400, 500);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final long = List.filled(
          40,
          'A long sentence of tooltip text.',
        ).join(' ');
        await tester.pumpWidget(
          _app(
            _container(
              _glyph(),
              tooltip: _tooltip(description: long),
              side: StratumOverlaySide.bottom,
              controller: controller,
            ),
            textScale: 2,
          ),
        );
        controller.open();
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        final bubble = tester.getRect(_bubble);
        expect(bubble.bottom, moreOrLessEquals(500 - _screenMargin));
        final scrollable = find.descendant(
          of: _bubble,
          matching: find.byType(Scrollable),
        );
        final position = tester.state<ScrollableState>(scrollable).position;
        expect(position.maxScrollExtent, greaterThan(0));

        position.jumpTo(position.maxScrollExtent);
        await tester.pump();
        final last = tester.getRect(find.text(long));
        expect(last.bottom, lessThanOrEqualTo(bubble.bottom));
      },
    );

    testWidgets('a custom width wider than the screen shrinks to the safe '
        'area less 8 px on each side', (tester) async {
      tester.view.physicalSize = const Size(400, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app(
          _container(
            _glyph(),
            tooltip: _tooltip(customWidth: 1000),
            controller: controller,
          ),
        ),
      );
      controller.open();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final bubble = tester.getRect(_bubble);
      expect(bubble.left, greaterThanOrEqualTo(_screenMargin));
      expect(bubble.right, lessThanOrEqualTo(400 - _screenMargin));
    });
  });

  // Reduced motion and custom style have no row here: the container moves and
  // resizes nothing (the bubble's fade is the overlay engine's), and it takes
  // no customStyle; the bubble's own style is StratumRichTooltip's.
  group('StratumRichTooltipContainer accessibility gate', () {
    testWidgets(
      'contrast and labels: text contrast and labeled tap targets pass',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _app(_container(_glyph(), controller: controller)),
        );
        controller.open();
        await tester.pumpAndSettle();

        expect(_bubbleContrast(tester), greaterThanOrEqualTo(_minContrast));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      },
    );

    testWidgets('a tooltip holding only a shortcut opens a bubble of caps '
        'on focus', (tester) async {
      await tester.pumpWidget(
        _app(
          _container(
            _glyph(),
            tooltip: _tooltip(
              title: null,
              description: null,
              primaryActionLabel: null,
              secondaryActionLabel: null,
              shortcut: _share(),
            ),
            controller: controller,
          ),
        ),
      );

      await _tab(tester);

      expect(controller.isOpen, isTrue);
      expect(find.byType(StratumShortcutGroup), findsOneWidget);
    });

    testWidgets('a tooltip holding only a shortcut opens nothing on focus '
        'under hint visibility never', (tester) async {
      await tester.pumpWidget(
        _app(
          _container(
            _glyph(),
            tooltip: _tooltip(
              title: null,
              description: null,
              primaryActionLabel: null,
              secondaryActionLabel: null,
              shortcut: _share(),
            ),
            controller: controller,
          ),
          visibility: StratumShortcutHintVisibility.never,
        ),
      );

      await _tab(tester);

      expect(controller.isOpen, isFalse);
      expect(_bubble, findsNothing);
    });

    testWidgets('keyboard and focus: focus on the trigger opens the tooltip '
        'at once, Tab moves into the actions and past the last closes it, '
        'and Escape closes it and returns focus to the trigger', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(_withNext(_container(_glyph(), controller: controller))),
      );

      await _tab(tester);
      expect(controller.isOpen, isTrue);

      await _tab(tester);
      expect(_hasFocusIn(_button(_primary)), isTrue);

      await _tab(tester);
      await _tab(tester);
      expect(controller.isOpen, isFalse);
      expect(_hasFocusIn(_after), isTrue);

      await _tab(tester, shift: true);
      expect(controller.isOpen, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(controller.isOpen, isFalse);
      expect(_hasFocusIn(_trigger), isTrue);
    });

    testWidgets('target size: the trigger keeps its size and the actions '
        'meet the platform size', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(_glyph()));
      final bare = tester.getSize(_trigger);

      await tester.pumpWidget(
        _app(_container(_glyph(), controller: controller)),
      );
      controller.open();
      await tester.pumpAndSettle();

      expect(tester.getSize(_trigger), bare);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('screen reader: without actions one trigger node reads no '
        'popup or expanded state', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          _container(_glyph(), tooltip: _hintOnly(), controller: controller),
        ),
      );
      controller.open();
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel(_name), findsOneWidget);
      final data = tester.getSemantics(_trigger).getSemanticsData();
      expect(data.flagsCollection.isExpanded, Tristate.none);
      handle.dispose();
    });

    testWidgets(
      'contrast in every theme: text contrast passes in every bundled theme',
      (tester) async {
        for (final (mode, highContrast) in [
          (ThemeMode.light, StratumHighContrastMode.off),
          (ThemeMode.dark, StratumHighContrastMode.off),
          (ThemeMode.light, StratumHighContrastMode.on),
          (ThemeMode.dark, StratumHighContrastMode.on),
        ]) {
          await tester.pumpWidget(
            _app(
              _container(_glyph(), controller: controller),
              mode: mode,
              highContrast: highContrast,
            ),
          );
          controller.open();
          await tester.pumpAndSettle();
          expect(_bubbleContrast(tester), greaterThanOrEqualTo(_minContrast));
          controller.close();
          await tester.pumpAndSettle();
        }
      },
    );

    testWidgets('color-only meaning: the bubble shows by its presence and '
        'draws its outline under high contrast', (tester) async {
      await tester.pumpWidget(
        _app(
          _container(_glyph(), controller: controller),
          highContrast: StratumHighContrastMode.on,
        ),
      );
      expect(_bubble, findsNothing);

      controller.open();
      await tester.pumpAndSettle();

      expect(_bubble, findsOneWidget);
      final side = _border(tester).side;
      expect(side.width, greaterThan(0));
      expect(side.color.a, greaterThan(0));
    });

    testWidgets(
      'pointer and drag: the touch open completes by one press with no path',
      (tester) async {
        await tester.pumpWidget(
          _app(_container(_glyph(), controller: controller)),
        );
        await tester.longPress(_trigger);
        expect(controller.isOpen, isTrue);

        controller.close();
        await tester.pumpAndSettle();
        await tester.pumpWidget(
          _app(
            _container(
              _glyph(),
              touchTrigger: StratumTouchTrigger.tap,
              controller: controller,
            ),
          ),
        );
        await tester.tap(_trigger);
        await tester.pump();
        expect(controller.isOpen, isTrue);
      },
    );

    testWidgets("mouse cursor: the trigger's cursor is unchanged", (
      tester,
    ) async {
      await tester.pumpWidget(_app(withCursorSentinel(_glyph())));
      final bare = await cursorAt(tester, tester.getCenter(_trigger));

      await tester.pumpWidget(_app(withCursorSentinel(_container(_glyph()))));

      expect(await cursorAt(tester, tester.getCenter(_trigger)), bare);
    });

    testWidgets('theme look: the bubble outline follows the theme', (
      tester,
    ) async {
      Widget host(ThemeMode mode) =>
          _app(_container(_glyph(), controller: controller), mode: mode);
      await tester.pumpWidget(host(ThemeMode.light));
      controller.open();
      await tester.pumpAndSettle();
      final light = _border(tester).side.color;

      await tester.pumpWidget(host(ThemeMode.dark));
      await tester.pumpAndSettle();

      expect(_border(tester).side.color, isNot(isSameColorAs(light)));
    });
  });
}
