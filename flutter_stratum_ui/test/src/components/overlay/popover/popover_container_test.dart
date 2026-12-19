import 'dart:ui' show Tristate;

import 'package:flutter/foundation.dart'
    show TargetPlatform, debugDefaultTargetPlatformOverride;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_touch_trigger.dart';
import 'package:flutter_stratum_ui/src/components/common/model/popover/stratum_popover_type.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/popover_trigger.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/tooltip_trigger.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/overlay/overlay_bubble_border.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/popover.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/popover_container.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/rich_tooltip.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/rich_tooltip_container.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip_container.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';

const _triggerKey = Key('trigger');
const _otherKey = Key('other');
const _innerKey = Key('inner');
const _afterKey = Key('after');
const _name = 'Filters';
const _title = 'Narrow the list';
const _description = 'Pick what to show.';
const _primary = 'Apply';
const _secondary = 'Reset';
const _tertiary = 'Skip';
const _innerName = 'More';
const _hint = 'Opens the filter panel';
const _tick = Duration(milliseconds: 1);
const _screenMargin = 8.0;
const _minContrast = 4.5;

Finder get _trigger => find.byKey(_triggerKey);

Finder get _popover => find.byType(StratumPopover);

Finder _button(String label) => find.ancestor(
  of: find.descendant(of: _popover, matching: find.text(label)),
  matching: find.byType(StratumButton),
);

/// A tap surface with no name of its own, 48 px square.
Widget _glyph({Key key = _triggerKey, VoidCallback? onTap}) => StratumInkWell(
  key: key,
  onTap: onTap ?? () {},
  child: const SizedBox.square(dimension: 48),
);

/// A trigger that is no tap surface, so the container names its node.
Widget _plain() =>
    const Focus(key: _triggerKey, child: SizedBox.square(dimension: 48));

StratumPopover _popoverWith({
  String? title = _title,
  String? primaryLabel = _primary,
  String? secondaryLabel = _secondary,
  Widget? content,
  double? customWidth,
}) => StratumPopover(
  title: title,
  description: _description,
  primaryLabel: primaryLabel,
  secondaryLabel: secondaryLabel,
  onPrimaryPressed: () {},
  onSecondaryPressed: () {},
  content: content,
  customWidth: customWidth,
);

Widget _container(
  Widget child, {
  StratumPopover? popover,
  StratumOverlaySide side = StratumOverlaySide.bottom,
  StratumTouchTrigger touchTrigger = StratumTouchTrigger.tap,
  bool disabled = false,
  StratumOverlayController? controller,
  String triggerLabel = _name,
}) => StratumPopoverContainer(
  triggerLabel: triggerLabel,
  popover: popover ?? _popoverWith(),
  side: side,
  touchTrigger: touchTrigger,
  disabled: disabled,
  controller: controller,
  child: child,
);

/// [child] centered under the package default themes, in an app that owns
/// the overlay the popover opens in.
Widget _app(
  Widget child, {
  double textScale = 1,
  bool disableAnimations = false,
  Alignment alignment = Alignment.center,
  ThemeMode mode = ThemeMode.light,
  StratumHighContrastMode highContrast = StratumHighContrastMode.off,
  TextDirection textDirection = TextDirection.ltr,
}) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  home: Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(textScale),
        disableAnimations: disableAnimations,
      ),
      child: StratumThemeApplication(
        themes: defaultThemeSet,
        themeMode: mode,
        highContrast: highContrast,
        child: Directionality(
          textDirection: textDirection,
          child: Align(alignment: alignment, child: child),
        ),
      ),
    ),
  ),
);

void _view(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> _tab(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  await tester.pumpAndSettle();
}

Future<void> _shiftTab(WidgetTester tester) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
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
  await mouse.addPointer(location: const Offset(780, 580));
  addTearDown(mouse.removePointer);
  return mouse;
}

Future<void> _click(
  WidgetTester tester,
  Finder target, {
  TestGesture? mouse,
}) async {
  mouse ??= await _mouse(tester);
  await mouse.moveTo(tester.getCenter(target));
  await mouse.down(tester.getCenter(target));
  await mouse.up();
  await tester.pumpAndSettle();
}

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

/// The distance from the trigger's edge to the popover's facing edge on the
/// physical edge [side] names, left to right.
double _distance(WidgetTester tester, StratumOverlaySide side) {
  final trigger = tester.getRect(_trigger);
  final popover = tester.getRect(_popover);
  return switch (side) {
    StratumOverlaySide.top => trigger.top - popover.bottom,
    StratumOverlaySide.bottom => popover.top - trigger.bottom,
    StratumOverlaySide.start => trigger.left - popover.right,
    StratumOverlaySide.end => popover.left - trigger.right,
  };
}

Finder get _shape => find.descendant(
  of: _popover,
  matching: find.byWidgetPredicate(
    (widget) => widget is DecoratedBox && widget.decoration is ShapeDecoration,
  ),
);

OverlayBubbleBorder _border(WidgetTester tester) =>
    (tester.widget<DecoratedBox>(_shape.first).decoration as ShapeDecoration)
            .shape
        as OverlayBubbleBorder;

/// The contrast ratio of the title the open popover draws against the fill
/// behind it, read from the painted widgets: a popover in an overlay is out of
/// reach of the contrast guideline.
double _popoverContrast(WidgetTester tester) {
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
        .widget<Text>(
          find.descendant(of: _popover, matching: find.text(_title)),
        )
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

/// The side of the popover its tail points out of for a popover opened on
/// [side] of the trigger: the one facing the trigger.
StratumOverlaySide _facing(StratumOverlaySide side) => switch (side) {
  StratumOverlaySide.top => StratumOverlaySide.bottom,
  StratumOverlaySide.bottom => StratumOverlaySide.top,
  StratumOverlaySide.start => StratumOverlaySide.end,
  StratumOverlaySide.end => StratumOverlaySide.start,
};

/// The popover with a second popover inside its slot, opened by [_innerKey].
StratumPopover _outerHoldingInner(StratumOverlayController inner) =>
    _popoverWith(
      content: StratumPopoverContainer(
        triggerLabel: _innerName,
        controller: inner,
        popover: const StratumPopover(
          type: StratumPopoverType.compact,
          content: SizedBox.square(dimension: 80),
        ),
        child: _glyph(key: _innerKey),
      ),
    );

/// A popover whose slot holds the trigger of [inner], opened by [controller].
StratumPopover _holding(
  Key key,
  StratumOverlayController controller,
  StratumPopover inner,
) => _popoverWith(
  primaryLabel: null,
  secondaryLabel: null,
  content: StratumPopoverContainer(
    triggerLabel: 'More',
    controller: controller,
    popover: inner,
    child: _glyph(key: key),
  ),
);

void main() {
  late StratumOverlayController controller;

  setUp(() {
    controller = StratumOverlayController();
    addTearDown(controller.dispose);
  });

  group('StratumPopoverContainer opening', () {
    testWidgets(
      'a tap opens the popover and moves focus to its first control',
      (tester) async {
        await tester.pumpWidget(
          _app(_container(_glyph(), controller: controller)),
        );
        expect(_popover, findsNothing);

        await tester.tap(_trigger);
        await tester.pumpAndSettle();

        expect(controller.isOpen, isTrue);
        expect(_popover, findsOneWidget);
        expect(_hasFocusIn(_button(_primary)), isTrue);
      },
    );

    testWidgets('a click opens the popover and moves focus to its first '
        'control', (tester) async {
      await tester.pumpWidget(
        _app(_container(_glyph(), controller: controller)),
      );

      await _click(tester, _trigger);

      expect(controller.isOpen, isTrue);
      expect(_hasFocusIn(_button(_primary)), isTrue);
    });

    for (final key in [LogicalKeyboardKey.enter, LogicalKeyboardKey.space]) {
      testWidgets('${key.keyLabel.trim().isEmpty ? 'Space' : key.keyLabel} on '
          'the focused trigger opens the popover and moves focus into it', (
        tester,
      ) async {
        await tester.pumpWidget(
          _app(_container(_glyph(), controller: controller)),
        );
        await _tab(tester);
        expect(_hasFocusIn(_trigger), isTrue);

        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();

        expect(controller.isOpen, isTrue);
        expect(_hasFocusIn(_button(_primary)), isTrue);
      });
    }

    testWidgets('a click that overlaps a held Space press on a plain trigger '
        'opens the popover once when the click is released first', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(_container(_plain(), controller: controller)),
      );
      await _tab(tester);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
      final click = await tester.startGesture(tester.getCenter(_trigger));
      await click.up();
      await tester.pumpAndSettle();
      expect(controller.isOpen, isTrue);

      await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();

      expect(controller.isOpen, isTrue);
    });

    testWidgets("the trigger's own tap handler still runs", (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _app(_container(_glyph(onTap: () => taps++), controller: controller)),
      );

      await tester.tap(_trigger);
      await tester.pumpAndSettle();

      expect(taps, 1);
      expect(controller.isOpen, isTrue);
    });

    testWidgets('a press on a control nested in the trigger runs that control '
        'and leaves the popover as it was, while a press on the trigger '
        'toggles it', (tester) async {
      var nested = 0;
      await tester.pumpWidget(
        _app(
          _container(
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _glyph(),
                _glyph(key: _innerKey, onTap: () => nested++),
              ],
            ),
            controller: controller,
          ),
        ),
      );

      await tester.tap(find.byKey(_innerKey));
      await tester.pumpAndSettle();
      expect(nested, 1);
      expect(controller.isOpen, isFalse);

      await tester.tap(_trigger);
      await tester.pumpAndSettle();
      expect(controller.isOpen, isTrue);

      await tester.tap(find.byKey(_innerKey));
      await tester.pumpAndSettle();
      expect(nested, 2);
      expect(controller.isOpen, isTrue);
    });

    testWidgets('a pointer resting on the trigger leaves the popover closed', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(_container(_glyph(), controller: controller)),
      );
      final mouse = await _mouse(tester);

      await mouse.moveTo(tester.getCenter(_trigger));
      await tester.pump(const Duration(seconds: 3));

      expect(controller.isOpen, isFalse);
      expect(_popover, findsNothing);
    });

    testWidgets('a second tap on the trigger closes the open popover', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(_container(_glyph(), controller: controller)),
      );
      await tester.tap(_trigger);
      await tester.pumpAndSettle();

      await tester.tap(_trigger);
      await tester.pumpAndSettle();

      expect(controller.isOpen, isFalse);
    });

    testWidgets('a long-press set in place of the tap opens only on the '
        'long-press', (tester) async {
      await tester.pumpWidget(
        _app(
          _container(
            _glyph(),
            touchTrigger: StratumTouchTrigger.longPress,
            controller: controller,
          ),
        ),
      );

      await tester.tap(_trigger);
      await tester.pumpAndSettle();
      expect(controller.isOpen, isFalse);

      await tester.longPress(_trigger);
      await tester.pumpAndSettle();
      expect(controller.isOpen, isTrue);
    });

    testWidgets('a long-press set in place of the tap lets the gesture arena '
        'decide a hold of a control nested in the trigger: the hold opens the '
        'popover and the control gets no tap', (tester) async {
      var nested = 0;
      await tester.pumpWidget(
        _app(
          _container(
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _glyph(),
                _glyph(key: _innerKey, onTap: () => nested++),
              ],
            ),
            touchTrigger: StratumTouchTrigger.longPress,
            controller: controller,
          ),
        ),
      );

      await tester.tap(find.byKey(_innerKey));
      await tester.pumpAndSettle();
      expect(nested, 1);
      expect(controller.isOpen, isFalse);

      await tester.longPress(find.byKey(_innerKey));
      await tester.pumpAndSettle();
      expect(nested, 1);
      expect(controller.isOpen, isTrue);
    });

    testWidgets('a long-press set in place of the tap still opens on a click '
        'and on Enter', (tester) async {
      await tester.pumpWidget(
        _app(
          _container(
            _glyph(),
            touchTrigger: StratumTouchTrigger.longPress,
            controller: controller,
          ),
        ),
      );

      await _click(tester, _trigger);
      expect(controller.isOpen, isTrue);

      controller.close();
      await tester.pumpAndSettle();
      await _tab(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(controller.isOpen, isTrue);
    });

    testWidgets('a popover with no control takes focus itself', (tester) async {
      await tester.pumpWidget(
        _app(
          _container(
            _glyph(),
            popover: const StratumPopover(
              type: StratumPopoverType.compact,
              content: SizedBox.square(dimension: 80),
            ),
            controller: controller,
          ),
        ),
      );

      await tester.tap(_trigger);
      await tester.pumpAndSettle();

      expect(controller.isOpen, isTrue);
      expect(_hasFocusIn(_trigger), isFalse);
      expect(
        FocusManager.instance.primaryFocus?.debugLabel,
        'PopoverTrigger popover',
      );
    });

    testWidgets('keyboard and focus: Tab reaches the trigger, and the closed '
        'popover adds no Tab stop of its own', (tester) async {
      await tester.pumpWidget(
        _app(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _container(_glyph(), controller: controller),
              _glyph(key: _afterKey),
            ],
          ),
        ),
      );

      await _tab(tester);
      expect(_hasFocusIn(_trigger), isTrue);

      await _tab(tester);
      expect(_hasFocusIn(find.byKey(_afterKey)), isTrue);
    });
  });

  group('StratumPopoverContainer one at a time', () {
    testWidgets('opening a second popover closes the first', (tester) async {
      final other = StratumOverlayController();
      addTearDown(other.dispose);
      await tester.pumpWidget(
        _app(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _container(_glyph(), controller: controller),
              _container(_glyph(key: _otherKey), controller: other),
            ],
          ),
        ),
      );
      await tester.tap(_trigger);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(_otherKey));
      await tester.pumpAndSettle();

      expect(other.isOpen, isTrue);
      expect(controller.isOpen, isFalse);
    });

    testWidgets('opening a popover inside an open popover keeps the outer one '
        'open', (tester) async {
      final inner = StratumOverlayController();
      addTearDown(inner.dispose);
      await tester.pumpWidget(
        _app(
          _container(
            _glyph(),
            popover: _outerHoldingInner(inner),
            controller: controller,
          ),
        ),
      );
      await tester.tap(_trigger);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(_innerKey));
      await tester.pumpAndSettle();

      expect(inner.isOpen, isTrue);
      expect(controller.isOpen, isTrue);

      controller.close();
      await tester.pumpAndSettle();
      expect(inner.isOpen, isFalse);
    });

    testWidgets('opening an unrelated popover closes a nested chain', (
      tester,
    ) async {
      final inner = StratumOverlayController();
      final other = StratumOverlayController();
      addTearDown(inner.dispose);
      addTearDown(other.dispose);
      await tester.pumpWidget(
        _app(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _container(
                _glyph(),
                popover: _outerHoldingInner(inner),
                controller: controller,
              ),
              _container(_glyph(key: _otherKey), controller: other),
            ],
          ),
          alignment: Alignment.topLeft,
        ),
      );
      await tester.tap(_trigger);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(_innerKey));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(_otherKey));
      await tester.pumpAndSettle();

      expect(other.isOpen, isTrue);
      expect(controller.isOpen, isFalse);
      expect(inner.isOpen, isFalse);
    });

    testWidgets('opening a popover closes an open tooltip', (tester) async {
      final tip = StratumOverlayController();
      addTearDown(tip.dispose);
      await tester.pumpWidget(
        _app(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _container(_glyph(), controller: controller),
              StratumSimpleTooltipContainer(
                triggerLabel: 'Help',
                text: _hint,
                controller: tip,
                child: _glyph(key: _otherKey),
              ),
            ],
          ),
        ),
      );
      tip.open();
      await tester.pumpAndSettle();
      expect(tip.isOpen, isTrue);

      await tester.tap(_trigger);
      await tester.pumpAndSettle();

      expect(controller.isOpen, isTrue);
      expect(tip.isOpen, isFalse);
    });

    testWidgets('a tooltip trigger inside an open popover paints its bubble '
        'above the popover and inside the screen', (tester) async {
      _view(tester, const Size(400, 600));
      await tester.pumpWidget(
        _app(
          _container(
            _glyph(),
            popover: _popoverWith(
              primaryLabel: null,
              secondaryLabel: null,
              content: StratumSimpleTooltipContainer(
                triggerLabel: 'Help',
                text: _hint,
                child: _glyph(key: _innerKey),
              ),
            ),
            controller: controller,
          ),
          alignment: Alignment.topLeft,
        ),
      );
      await tester.tap(_trigger);
      await tester.pumpAndSettle();
      final mouse = await _mouse(tester);

      await mouse.moveTo(tester.getCenter(find.byKey(_innerKey)));
      await tester.pump(tooltipHoverDelay + _tick);
      await tester.pumpAndSettle();

      final bubble = find.byType(StratumSimpleTooltip);
      expect(bubble, findsOneWidget);
      final bubbleRect = tester.getRect(bubble);
      final overlap = bubbleRect.intersect(tester.getRect(_popover));
      expect(overlap.isEmpty, isFalse);
      final hit = tester.hitTestOnBinding(overlap.center);
      final front = hit.path.first.target as RenderObject;
      final bubbleObject = tester.renderObject(bubble);
      var node = front;
      var isBubbleFront = identical(node, bubbleObject);
      while (!isBubbleFront && node.parent != null) {
        node = node.parent!;
        isBubbleFront = identical(node, bubbleObject);
      }
      expect(isBubbleFront, isTrue);
      final safe = (Offset.zero & const Size(400, 600)).deflate(_screenMargin);
      expect(safe.contains(bubbleRect.topLeft), isTrue);
      expect(safe.contains(bubbleRect.bottomRight), isTrue);
    });
  });

  group('StratumPopoverContainer disabled', () {
    testWidgets('a disabled container stays closed on a tap, a click, Enter, '
        'and Space, and a tooltip on the same trigger still opens on hover', (
      tester,
    ) async {
      final tip = StratumOverlayController();
      addTearDown(tip.dispose);
      await tester.pumpWidget(
        _app(
          StratumSimpleTooltipContainer(
            triggerLabel: _name,
            text: _hint,
            controller: tip,
            child: _container(_glyph(), disabled: true, controller: controller),
          ),
        ),
      );

      await tester.tap(_trigger);
      await tester.pumpAndSettle();
      expect(controller.isOpen, isFalse);

      final mouse = await _mouse(tester);
      await _click(tester, _trigger, mouse: mouse);
      expect(controller.isOpen, isFalse);

      await _tab(tester);
      for (final key in [LogicalKeyboardKey.enter, LogicalKeyboardKey.space]) {
        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();
        expect(controller.isOpen, isFalse);
      }

      await mouse.moveTo(Offset.zero);
      await tester.pump();
      await mouse.moveTo(tester.getCenter(_trigger));
      await tester.pump(tooltipHoverDelay + _tick);
      await tester.pumpAndSettle();
      expect(tip.isOpen, isTrue);
    });

    testWidgets('a disabled popover trigger stays closed on a tap, a click, '
        'Enter, and Space with no base wrapper above it', (tester) async {
      await tester.pumpWidget(
        _app(
          PopoverTrigger(
            controller: controller,
            side: StratumOverlaySide.bottom,
            triggerLabel: _name,
            disabled: true,
            popoverBuilder: (context, side, arrowOffset) =>
                const SizedBox.square(dimension: 40),
            child: _glyph(),
          ),
        ),
      );

      await tester.tap(_trigger);
      await tester.pumpAndSettle();
      await _click(tester, _trigger);
      await _tab(tester);
      for (final key in [LogicalKeyboardKey.enter, LogicalKeyboardKey.space]) {
        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();
      }

      expect(_hasFocusIn(_trigger), isTrue);
      expect(controller.isOpen, isFalse);
    });

    testWidgets('a trigger disabled while its popover is open closes it', (
      tester,
    ) async {
      Widget host({required bool disabled}) => _app(
        _container(_glyph(), disabled: disabled, controller: controller),
      );
      await tester.pumpWidget(host(disabled: false));
      await tester.tap(_trigger);
      await tester.pumpAndSettle();
      expect(controller.isOpen, isTrue);

      await tester.pumpWidget(host(disabled: true));
      await tester.pumpAndSettle();
      expect(controller.isOpen, isFalse);
    });
  });

  group('StratumPopoverContainer screen reader', () {
    testWidgets('screen reader: the trigger reads its name, not expanded while '
        'closed and expanded while open', (tester) async {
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

      controller.close();
      await tester.pumpAndSettle();
      data = tester.getSemantics(_trigger).getSemanticsData();
      expect(data.flagsCollection.isExpanded, Tristate.isFalse);
      handle.dispose();
    });

    for (final (label, trigger) in [
      ('a tap-surface trigger', _glyph),
      ('a trigger with no tap surface', _plain),
    ]) {
      testWidgets('screen reader: a double tap on $label opens the popover', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _app(_container(trigger(), controller: controller)),
        );

        tester.semantics.tap(find.semantics.byLabel(_name));
        await tester.pumpAndSettle();

        expect(controller.isOpen, isTrue);
        handle.dispose();
      });
    }

    testWidgets('screen reader: a double tap opens a popover whose trigger '
        'is a tooltip container, and its own control tap runs once', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var taps = 0;
      await tester.pumpWidget(
        _app(
          _container(
            StratumSimpleTooltipContainer(
              triggerLabel: _name,
              text: _hint,
              child: _glyph(onTap: () => taps++),
            ),
            controller: controller,
          ),
        ),
      );

      tester.semantics.tap(find.semantics.byLabel(_name));
      await tester.pumpAndSettle();

      expect(controller.isOpen, isTrue);
      expect(taps, 1);
      handle.dispose();
    });

    testWidgets('screen reader: a popover trigger holding an interactive '
        'tooltip reads the popover state', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          _container(
            StratumRichTooltipContainer(
              triggerLabel: _name,
              tooltip: const StratumRichTooltip(
                title: 'Tip',
                primaryActionLabel: 'Got it',
              ),
              child: _glyph(),
            ),
            controller: controller,
          ),
        ),
      );
      var data = tester.getSemantics(_trigger).getSemanticsData();
      expect(data.flagsCollection.isExpanded, Tristate.isFalse);

      controller.open();
      await tester.pumpAndSettle();

      data = tester.getSemantics(_trigger).getSemanticsData();
      expect(data.flagsCollection.isExpanded, Tristate.isTrue);
      handle.dispose();
    });

    testWidgets('screen reader: a trigger with no tap surface reads its name '
        'and whether it is expanded', (tester) async {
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
      expect(data.flagsCollection.isExpanded, Tristate.isTrue);
      handle.dispose();
    });

    testWidgets('screen reader: an open popover with a title reads as one '
        'region named by it that holds its controls', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(_container(_glyph(), controller: controller)),
      );
      controller.open();
      await tester.pumpAndSettle();

      final region = _nodeLabelled(tester, _title);
      expect(region.getSemanticsData().role, SemanticsRole.region);
      expect(_isUnder(_nodeLabelled(tester, _primary), region), isTrue);
      expect(
        _nodes(tester)
            .where((n) => n.getSemanticsData().role == SemanticsRole.region),
        hasLength(1),
      );
      handle.dispose();
    });

    testWidgets('screen reader: a popover with no title reads as a region '
        "named by the trigger's label", (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          _container(
            _glyph(),
            popover: _popoverWith(title: null),
            controller: controller,
          ),
        ),
      );
      controller.open();
      await tester.pumpAndSettle();

      final triggerNode = tester.getSemantics(_trigger);
      final region = _nodes(tester).firstWhere(
        (node) =>
            node.getSemanticsData().label == _name &&
            !identical(node, triggerNode),
      );
      expect(region.getSemanticsData().role, SemanticsRole.region);
      expect(_isUnder(_nodeLabelled(tester, _primary), region), isTrue);
      handle.dispose();
    });

    testWidgets('screen reader: a control inside the popover keeps its own '
        'name', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          _container(
            _glyph(),
            popover: _popoverWith(content: _glyph(key: _innerKey)),
            controller: controller,
          ),
        ),
      );
      controller.open();
      await tester.pumpAndSettle();

      expect(
        tester.getSemantics(find.byKey(_innerKey)).getSemanticsData().label,
        isNot(_name),
      );
      handle.dispose();
    });
  });

  group('StratumPopoverContainer closing', () {
    testWidgets('an outside tap closes the popover and focus returns to the '
        'trigger', (tester) async {
      await tester.pumpWidget(
        _app(_container(_glyph(), controller: controller)),
      );
      await tester.tap(_trigger);
      await tester.pumpAndSettle();
      expect(_hasFocusIn(_button(_primary)), isTrue);

      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();

      expect(controller.isOpen, isFalse);
      expect(_popover, findsNothing);
      expect(_hasFocusIn(_trigger), isTrue);
    });

    testWidgets('a tap inside the popover leaves it open', (tester) async {
      await tester.pumpWidget(
        _app(_container(_glyph(), controller: controller)),
      );
      await tester.tap(_trigger);
      await tester.pumpAndSettle();

      await tester.tap(find.text(_description));
      await tester.pumpAndSettle();

      expect(controller.isOpen, isTrue);
    });

    testWidgets('Escape closes the popover and focus returns to the trigger', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(_container(_glyph(), controller: controller)),
      );
      await tester.tap(_trigger);
      await tester.pumpAndSettle();
      expect(_hasFocusIn(_button(_primary)), isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(controller.isOpen, isFalse);
      expect(_hasFocusIn(_trigger), isTrue);
    });

    for (final (label, press) in [
      ('primary', 0),
      ('secondary', 1),
      ('tertiary', 2),
    ]) {
      testWidgets('the $label button closes the popover, then runs its '
          'callback, and focus returns to the trigger', (tester) async {
        final log = <String>[];
        void run(String name) => log.add('$name ${controller.isOpen}');
        await tester.pumpWidget(
          _app(
            _container(
              _glyph(),
              popover: StratumPopover(
                title: _title,
                primaryLabel: _primary,
                secondaryLabel: _secondary,
                tertiaryLabel: _tertiary,
                onPrimaryPressed: () => run('primary'),
                onSecondaryPressed: () => run('secondary'),
                onTertiaryPressed: () => run('tertiary'),
              ),
              controller: controller,
            ),
          ),
        );
        await tester.tap(_trigger);
        await tester.pumpAndSettle();

        await tester.tap(_button([_primary, _secondary, _tertiary][press]));
        await tester.pumpAndSettle();

        expect(log, ['$label false']);
        expect(controller.isOpen, isFalse);
        expect(_hasFocusIn(_trigger), isTrue);
      });
    }

    for (final (label, press) in [
      ('primary', 0),
      ('secondary', 1),
      ('tertiary', 2),
    ]) {
      testWidgets('the $label button set to keep the popover open runs its '
          'callback once, leaves it open, and keeps focus on the button, '
          'while the other buttons still close it', (tester) async {
        final log = <String>[];
        void run(String name) => log.add('$name ${controller.isOpen}');
        await tester.pumpWidget(
          _app(
            _container(
              _glyph(),
              popover: StratumPopover(
                title: _title,
                primaryLabel: _primary,
                secondaryLabel: _secondary,
                tertiaryLabel: _tertiary,
                primaryClosesPopover: press != 0,
                secondaryClosesPopover: press != 1,
                tertiaryClosesPopover: press != 2,
                onPrimaryPressed: () => run('primary'),
                onSecondaryPressed: () => run('secondary'),
                onTertiaryPressed: () => run('tertiary'),
              ),
              controller: controller,
            ),
          ),
        );
        await tester.tap(_trigger);
        await tester.pumpAndSettle();

        final kept = _button([_primary, _secondary, _tertiary][press]);
        for (var i = 0; i < press; i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        }
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();

        expect(log, ['$label true']);
        expect(controller.isOpen, isTrue);
        expect(_hasFocusIn(kept), isTrue);

        final other = _button(
          [_primary, _secondary, _tertiary][(press + 1) % 3],
        );
        await tester.tap(other);
        await tester.pumpAndSettle();

        expect(controller.isOpen, isFalse);
      });
    }

    testWidgets('a button with no callback leaves the popover open', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          _container(
            _glyph(),
            popover: const StratumPopover(
              title: _title,
              primaryLabel: _primary,
            ),
            controller: controller,
          ),
        ),
      );
      await tester.tap(_trigger);
      await tester.pumpAndSettle();

      await tester.tap(_button(_primary));
      await tester.pumpAndSettle();

      expect(controller.isOpen, isTrue);
    });

    testWidgets('Tab past the last control closes the popover and focuses the '
        'element after the trigger', (tester) async {
      await tester.pumpWidget(
        _app(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _container(_glyph(), controller: controller),
              _glyph(key: _afterKey),
            ],
          ),
        ),
      );
      await tester.tap(_trigger);
      await tester.pumpAndSettle();
      expect(_hasFocusIn(_button(_primary)), isTrue);

      await _tab(tester);
      expect(_hasFocusIn(_button(_secondary)), isTrue);
      expect(controller.isOpen, isTrue);

      await _tab(tester);

      expect(controller.isOpen, isFalse);
      expect(_hasFocusIn(find.byKey(_afterKey)), isTrue);
    });

    testWidgets('Shift+Tab on the first control returns focus to the trigger '
        'with the popover still open, and Tab goes back in', (tester) async {
      await tester.pumpWidget(
        _app(_container(_glyph(), controller: controller)),
      );
      await tester.tap(_trigger);
      await tester.pumpAndSettle();
      expect(_hasFocusIn(_button(_primary)), isTrue);

      await _shiftTab(tester);

      expect(controller.isOpen, isTrue);
      expect(_hasFocusIn(_trigger), isTrue);

      await _tab(tester);

      expect(controller.isOpen, isTrue);
      expect(_hasFocusIn(_button(_primary)), isTrue);
    });

    testWidgets('Shift+Tab on the trigger of an open popover closes it and '
        'focuses the element before the trigger', (tester) async {
      await tester.pumpWidget(
        _app(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _glyph(key: _afterKey),
              _container(_glyph(), controller: controller),
            ],
          ),
        ),
      );
      await tester.tap(_trigger);
      await tester.pumpAndSettle();
      await _shiftTab(tester);
      expect(_hasFocusIn(_trigger), isTrue);

      await _shiftTab(tester);

      expect(controller.isOpen, isFalse);
      expect(_hasFocusIn(find.byKey(_afterKey)), isTrue);
    });

    testWidgets('Escape over an open tooltip closes only the tooltip, and the '
        'next Escape closes the popover', (tester) async {
      final tip = StratumOverlayController();
      addTearDown(tip.dispose);
      await tester.pumpWidget(
        _app(
          _container(
            _glyph(),
            popover: _popoverWith(
              content: StratumSimpleTooltipContainer(
                triggerLabel: 'Help',
                text: _hint,
                controller: tip,
                child: _glyph(key: _innerKey),
              ),
            ),
            controller: controller,
          ),
        ),
      );
      await tester.tap(_trigger);
      await tester.pumpAndSettle();
      tip.open();
      await tester.pumpAndSettle();
      expect(tip.isOpen, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(tip.isOpen, isFalse);
      expect(controller.isOpen, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(controller.isOpen, isFalse);
      expect(_hasFocusIn(_trigger), isTrue);
    });

    testWidgets('a tap inside a popover opened from another popover leaves '
        'both open', (tester) async {
      final inner = StratumOverlayController();
      addTearDown(inner.dispose);
      await tester.pumpWidget(
        _app(
          _container(
            _glyph(),
            popover: _outerHoldingInner(inner),
            controller: controller,
          ),
        ),
      );
      await tester.tap(_trigger);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(_innerKey));
      await tester.pumpAndSettle();
      final innerPopover = find.byType(StratumPopover).last;

      await tester.tapAt(tester.getCenter(innerPopover));
      await tester.pumpAndSettle();

      expect(inner.isOpen, isTrue);
      expect(controller.isOpen, isTrue);
    });
  });

  group('StratumPopoverContainer back and nested tooltips', () {
    testWidgets('back closes an open popover first and keeps the route, and '
        'the next back pops it', (tester) async {
      await tester.pumpWidget(_app(const SizedBox()));
      final navigator = tester.state<NavigatorState>(find.byType(Navigator))
        ..push<void>(
          PageRouteBuilder<void>(
            pageBuilder: (context, _, _) => StratumThemeApplication(
              themes: defaultThemeSet,
              themeMode: ThemeMode.light,
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Align(
                  child: _container(_glyph(), controller: controller),
                ),
              ),
            ),
          ),
        );
      await tester.pumpAndSettle();
      await tester.tap(_trigger);
      await tester.pumpAndSettle();
      expect(controller.isOpen, isTrue);

      navigator.maybePop();
      await tester.pumpAndSettle();

      expect(controller.isOpen, isFalse);
      expect(_trigger, findsOneWidget);

      navigator.maybePop();
      await tester.pumpAndSettle();

      expect(_trigger, findsNothing);
    });

    testWidgets('a tap on a rich tooltip opened inside the popover leaves the '
        'popover open', (tester) async {
      final tip = StratumOverlayController();
      addTearDown(tip.dispose);
      await tester.pumpWidget(
        _app(
          _container(
            _glyph(),
            popover: _popoverWith(
              primaryLabel: null,
              secondaryLabel: null,
              content: StratumRichTooltipContainer(
                triggerLabel: 'Help',
                side: StratumOverlaySide.end,
                controller: tip,
                tooltip: StratumRichTooltip(
                  title: 'Tip',
                  description: List.filled(40, 'Words').join(' '),
                  primaryActionLabel: 'Got it',
                ),
                child: _glyph(key: _innerKey),
              ),
            ),
            controller: controller,
          ),
        ),
      );
      await tester.tap(_trigger);
      await tester.pumpAndSettle();
      tip.open();
      await tester.pumpAndSettle();
      final bubble = tester.getRect(find.byType(StratumRichTooltip));
      final beyond = Offset(bubble.right - 4, bubble.center.dy);
      expect(tester.getRect(_popover).contains(beyond), isFalse);

      await tester.tapAt(beyond);
      await tester.pumpAndSettle();

      expect(tip.isOpen, isTrue);
      expect(controller.isOpen, isTrue);
    });
    group('three nested popovers', () {
      const keyB = Key('b');
      const keyC = Key('c');
      late StratumOverlayController b;
      late StratumOverlayController c;

      Future<void> openChain(WidgetTester tester) async {
        b = StratumOverlayController();
        c = StratumOverlayController();
        addTearDown(b.dispose);
        addTearDown(c.dispose);
        await tester.pumpWidget(
          _app(
            _container(
              _glyph(),
              popover: _holding(
                keyB,
                b,
                _holding(
                  keyC,
                  c,
                  const StratumPopover(
                    type: StratumPopoverType.compact,
                    content: SizedBox.square(dimension: 80),
                  ),
                ),
              ),
              controller: controller,
            ),
            alignment: Alignment.topLeft,
          ),
        );
        await tester.tap(_trigger);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(keyB));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(keyC));
        await tester.pumpAndSettle();
        expect([controller.isOpen, b.isOpen, c.isOpen], [true, true, true]);
      }

      testWidgets('a tap inside the innermost leaves all three open', (
        tester,
      ) async {
        await openChain(tester);

        await tester.tapAt(tester.getCenter(find.byType(StratumPopover).at(2)));
        await tester.pumpAndSettle();

        expect([controller.isOpen, b.isOpen, c.isOpen], [true, true, true]);
      });

      testWidgets('a tap inside the outermost alone closes the two inside it', (
        tester,
      ) async {
        await openChain(tester);
        final popovers = find.byType(StratumPopover);
        final a = tester.getRect(popovers.at(0));
        final spot = a.topLeft + const Offset(4, 4);
        expect(a.contains(spot), isTrue);
        expect(tester.getRect(popovers.at(1)).contains(spot), isFalse);
        expect(tester.getRect(popovers.at(2)).contains(spot), isFalse);

        await tester.tapAt(spot);
        await tester.pumpAndSettle();

        expect([controller.isOpen, b.isOpen, c.isOpen], [true, false, false]);
      });

      testWidgets('a tap on a rich tooltip opened from the innermost leaves '
          'all three open', (tester) async {
        final tip = StratumOverlayController();
        addTearDown(tip.dispose);
        b = StratumOverlayController();
        addTearDown(b.dispose);
        await tester.pumpWidget(
          _app(
            _container(
              _glyph(),
              popover: _holding(
                keyB,
                b,
                StratumPopover(
                  type: StratumPopoverType.compact,
                  content: StratumRichTooltipContainer(
                    triggerLabel: 'Help',
                    side: StratumOverlaySide.end,
                    controller: tip,
                    tooltip: StratumRichTooltip(
                      title: 'Tip',
                      description: List.filled(40, 'Words').join(' '),
                      primaryActionLabel: 'Got it',
                    ),
                    child: _glyph(key: _innerKey),
                  ),
                ),
              ),
              controller: controller,
            ),
          ),
        );
        await tester.tap(_trigger);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(keyB));
        await tester.pumpAndSettle();
        tip.open();
        await tester.pumpAndSettle();
        final bubble = tester.getRect(find.byType(StratumRichTooltip));
        final beyond = Offset(bubble.right - 4, bubble.center.dy);
        final popovers = find.byType(StratumPopover);
        expect(tester.getRect(popovers.at(0)).contains(beyond), isFalse);
        expect(tester.getRect(popovers.at(1)).contains(beyond), isFalse);

        await tester.tapAt(beyond);
        await tester.pumpAndSettle();

        expect([controller.isOpen, b.isOpen, tip.isOpen], [true, true, true]);
      });
    });

    /// Pushes a page holding the container, its popover holding [content].
    NavigatorState pushContainerPage(WidgetTester tester, Widget? content) =>
        tester.state<NavigatorState>(find.byType(Navigator))..push<void>(
          PageRouteBuilder<void>(
            pageBuilder: (context, _, _) => StratumThemeApplication(
              themes: defaultThemeSet,
              themeMode: ThemeMode.light,
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Align(
                  child: _container(
                    _glyph(),
                    popover: _popoverWith(
                      primaryLabel: null,
                      secondaryLabel: null,
                      content: content,
                    ),
                    controller: controller,
                  ),
                ),
              ),
            ),
          ),
        );

    for (final (name, isBack) in [('Escape', false), ('back', true)]) {
      testWidgets('$name closes the topmost overlay each time: a tooltip '
          'inside the popover, then the popover', (tester) async {
        final tip = StratumOverlayController();
        addTearDown(tip.dispose);
        await tester.pumpWidget(_app(const SizedBox()));
        final navigator = pushContainerPage(
          tester,
          StratumRichTooltipContainer(
            triggerLabel: 'Help',
            controller: tip,
            tooltip: const StratumRichTooltip(
              title: 'Tip',
              primaryActionLabel: 'Got it',
            ),
            child: _glyph(key: _innerKey),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(_trigger);
        await tester.pumpAndSettle();
        tip.open();
        await tester.pumpAndSettle();

        Future<void> press() async {
          if (isBack) {
            navigator.maybePop();
          } else {
            await tester.sendKeyEvent(LogicalKeyboardKey.escape);
          }
          await tester.pumpAndSettle();
        }

        await press();
        expect([tip.isOpen, controller.isOpen], [false, true]);

        await press();
        expect([tip.isOpen, controller.isOpen], [false, false]);
        expect(_trigger, findsOneWidget);

        navigator.maybePop();
        await tester.pumpAndSettle();
        expect(_trigger, findsNothing);
      });
    }

    testWidgets('two back presses in one frame close the popover, then pop '
        'the route', (tester) async {
      await tester.pumpWidget(_app(const SizedBox()));
      final navigator = pushContainerPage(tester, null);
      await tester.pumpAndSettle();
      await tester.tap(_trigger);
      await tester.pumpAndSettle();

      navigator
        ..maybePop()
        ..maybePop();
      await tester.pumpAndSettle();

      expect(controller.isOpen, isFalse);
      expect(_trigger, findsNothing);
    });
  });

  group('StratumPopoverContainer sizing', () {
    testWidgets('a custom width wider than the screen shrinks to the screen '
        'less 8 px on each side', (tester) async {
      _view(tester, const Size(400, 800));
      await tester.pumpWidget(
        _app(
          _container(
            _glyph(),
            popover: _popoverWith(customWidth: 600),
            controller: controller,
          ),
        ),
      );

      controller.open();
      await tester.pumpAndSettle();

      final rect = tester.getRect(_popover);
      expect(rect.width, 400 - 2 * _screenMargin);
      expect(rect.left, greaterThanOrEqualTo(_screenMargin));
      expect(rect.right, lessThanOrEqualTo(400 - _screenMargin));
    });

    testWidgets(
      'text scale: at twice the text scale a tall popover stops 8 px short of '
      'the open side, scrolls its content, and keeps its buttons on screen',
      (tester) async {
        _view(tester, const Size(400, 500));
        await tester.pumpWidget(
          _app(
            _container(
              _glyph(),
              popover: _popoverWith(content: const SizedBox(height: 2000)),
              controller: controller,
            ),
            textScale: 2,
            alignment: Alignment.topCenter,
          ),
        );

        controller.open();
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(
          tester.getRect(_popover).bottom,
          lessThanOrEqualTo(500 - _screenMargin),
        );
        final scroller = find
            .descendant(of: _popover, matching: find.byType(Scrollable))
            .first;
        expect(
          tester.state<ScrollableState>(scroller).position.maxScrollExtent,
          greaterThan(0),
        );
        for (final label in [_primary, _secondary]) {
          expect(
            tester.getRect(_button(label)).bottom,
            lessThanOrEqualTo(tester.getRect(_popover).bottom),
          );
        }
      },
    );

    testWidgets(
      'on desktop a popover with no control gives its scroll box no focus',
      (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        _view(tester, const Size(400, 500));
        await tester.pumpWidget(
          _app(
            _container(
              _glyph(),
              popover: StratumPopover(
                title: _title,
                description: List.filled(300, 'Words').join(' '),
                primaryLabel: null,
                secondaryLabel: null,
              ),
              controller: controller,
            ),
            alignment: Alignment.topCenter,
          ),
        );

        controller.open();
        await tester.pumpAndSettle();

        expect(
          FocusManager.instance.primaryFocus?.debugLabel,
          'PopoverTrigger popover',
        );
      },
    );

    for (final source in ['app', 'platform']) {
      testWidgets('reduced motion: with $source reduced motion one frame after '
          'opening the popover is at its settled position and size', (
        tester,
      ) async {
        if (source == 'platform') {
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(reduceMotion: true);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
        }
        await tester.pumpWidget(
          _app(
            _container(_glyph(), controller: controller),
            disableAnimations: source == 'app',
          ),
        );

        controller.open();
        await tester.pump();
        final first = tester.getRect(_popover);
        await tester.pumpAndSettle();

        expect(tester.getRect(_popover), first);
      });
    }
  });

  group('StratumPopoverContainer placement', () {
    testWidgets('builds only the child while closed', (tester) async {
      await tester.pumpWidget(
        _app(_container(_glyph(), controller: controller)),
      );

      expect(_trigger, findsOneWidget);
      expect(_popover, findsNothing);

      controller.open();
      await tester.pumpAndSettle();

      expect(_popover, findsOneWidget);
    });

    for (final side in StratumOverlaySide.values) {
      testWidgets('opens the popover on the ${side.name} side with its body '
          '12 px and its tail tip 4 px from the trigger', (tester) async {
        await tester.pumpWidget(
          _app(_container(_glyph(), side: side, controller: controller)),
        );
        controller.open();
        await tester.pumpAndSettle();

        const tailHeight = 8;
        expect(_distance(tester, side), moreOrLessEquals(4));
        expect(_distance(tester, side) + tailHeight, moreOrLessEquals(12));
      });

      testWidgets('draws the tail out of the edge facing the trigger when '
          'opened on the ${side.name} side', (tester) async {
        await tester.pumpWidget(
          _app(_container(_glyph(), side: side, controller: controller)),
        );
        controller.open();
        await tester.pumpAndSettle();

        final border = _border(tester);
        expect(border.tailSide, _facing(side));
        expect(border.tailOffset, moreOrLessEquals(0.5, epsilon: 0.01));
        expect(border.tailWidth, 18);
        expect(border.tailHeight, 8);
      });
    }

    testWidgets('a trigger near the edge slides the tail along the popover '
        'edge to stay under it', (tester) async {
      await tester.pumpWidget(
        _app(
          _container(_glyph(), controller: controller),
          alignment: Alignment.topLeft,
        ),
      );
      controller.open();
      await tester.pumpAndSettle();

      expect(_border(tester).tailOffset, lessThan(0.5));
    });

    testWidgets('a trigger near the left edge puts the tail tip under the '
        'trigger centre', (tester) async {
      await tester.pumpWidget(
        _app(
          _container(_glyph(), controller: controller),
          alignment: Alignment.topLeft,
        ),
      );
      controller.open();
      await tester.pumpAndSettle();

      final popover = tester.getRect(_popover);
      final tip = popover.left + _border(tester).tailOffset * popover.width;
      expect(tip, moreOrLessEquals(tester.getCenter(_trigger).dx, epsilon: 1));
    });

    testWidgets('a trigger near the right edge puts the tail tip under the '
        'trigger centre', (tester) async {
      await tester.pumpWidget(
        _app(
          _container(_glyph(), controller: controller),
          alignment: Alignment.bottomRight,
        ),
      );
      controller.open();
      await tester.pumpAndSettle();

      final popover = tester.getRect(_popover);
      final tip = popover.left + _border(tester).tailOffset * popover.width;
      expect(tip, moreOrLessEquals(tester.getCenter(_trigger).dx, epsilon: 1));
    });

    testWidgets('a trigger near the top edge puts a side tail tip level with '
        'the trigger centre', (tester) async {
      await tester.pumpWidget(
        _app(
          _container(
            _glyph(),
            side: StratumOverlaySide.end,
            controller: controller,
          ),
          alignment: Alignment.topLeft,
        ),
      );
      controller.open();
      await tester.pumpAndSettle();

      final popover = tester.getRect(_popover);
      final tip = popover.top + _border(tester).tailOffset * popover.height;
      expect(tip, moreOrLessEquals(tester.getCenter(_trigger).dy, epsilon: 1));
    });

    testWidgets('right to left: the start side opens right of the trigger and '
        'draws the tail out of its end edge', (tester) async {
      await tester.pumpWidget(
        _app(
          _container(
            _glyph(),
            side: StratumOverlaySide.start,
            controller: controller,
          ),
          textDirection: TextDirection.rtl,
        ),
      );
      controller.open();
      await tester.pumpAndSettle();

      expect(
        tester.getRect(_popover).left,
        greaterThan(tester.getRect(_trigger).right),
      );
      expect(_border(tester).tailSide, StratumOverlaySide.end);
    });

    testWidgets('a popover that sets its own tail asserts in debug', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          _container(
            _glyph(),
            popover: const StratumPopover(
              title: _title,
              tailSide: StratumOverlaySide.top,
            ),
          ),
        ),
      );

      expect(tester.takeException(), isA<AssertionError>());
    });

    testWidgets('screen reader: a compact popover with a title reads no node '
        'named by that title', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          _container(
            _glyph(),
            controller: controller,
            popover: const StratumPopover(
              title: _title,
              type: StratumPopoverType.compact,
              content: SizedBox.square(dimension: 80),
            ),
          ),
        ),
      );
      controller.open();
      await tester.pumpAndSettle();

      expect(
        _nodes(tester).where((node) => node.getSemanticsData().label == _title),
        isEmpty,
      );
      handle.dispose();
    });

    testWidgets('screen reader: a popover inside the content of another '
        'reads its own title once', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          _container(
            _glyph(),
            controller: controller,
            popover: _popoverWith(
              content: const StratumPopover(title: _innerName),
            ),
          ),
        ),
      );
      controller.open();
      await tester.pumpAndSettle();

      List<SemanticsNode> labelled(String label) =>
          _nodes(tester)
              .where((node) => node.getSemanticsData().label == label)
              .toList();
      expect(labelled(_innerName), hasLength(1));
      expect(labelled(_title), hasLength(1));
      handle.dispose();
    });

    testWidgets('screen reader: a popover with a title reads that title once, '
        'as its region name', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(_container(_glyph(), controller: controller)),
      );
      controller.open();
      await tester.pumpAndSettle();

      expect(
        _nodes(tester).where((node) => node.getSemanticsData().label == _title),
        hasLength(1),
      );
      handle.dispose();
    });
  });

  group('StratumPopoverContainer accessibility gate', () {
    testWidgets(
      'contrast and labels: text contrast and labeled tap targets pass',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _app(_container(_glyph(), controller: controller)),
        );
        controller.open();
        await tester.pumpAndSettle();

        expect(_popoverContrast(tester), greaterThanOrEqualTo(_minContrast));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      },
    );

    testWidgets('keyboard and focus: Enter and Space on the trigger open the '
        'popover and move focus into it, and Escape closes it and returns '
        'focus to the trigger', (tester) async {
      await tester.pumpWidget(
        _app(_container(_glyph(), controller: controller)),
      );
      await _tab(tester);

      for (final key in [LogicalKeyboardKey.enter, LogicalKeyboardKey.space]) {
        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();
        expect(controller.isOpen, isTrue, reason: key.keyLabel);
        expect(_hasFocusIn(_popover), isTrue, reason: key.keyLabel);

        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(controller.isOpen, isFalse, reason: key.keyLabel);
        expect(_hasFocusIn(_trigger), isTrue, reason: key.keyLabel);
      }
    });

    testWidgets('target size: the trigger keeps its size and the buttons '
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
          expect(
            _popoverContrast(tester),
            greaterThanOrEqualTo(_minContrast),
            reason: '$mode $highContrast',
          );
          controller.close();
          await tester.pumpAndSettle();
        }
      },
    );

    testWidgets('color-only meaning: the popover shows by its presence and '
        'draws its outline under high contrast', (tester) async {
      await tester.pumpWidget(
        _app(
          _container(_glyph(), controller: controller),
          highContrast: StratumHighContrastMode.on,
        ),
      );
      expect(_popover, findsNothing);

      controller.open();
      await tester.pumpAndSettle();

      expect(_popover, findsOneWidget);
      final side = _border(tester).side;
      expect(side.width, greaterThan(0));
      expect(side.color.a, greaterThan(0));
    });

    testWidgets('pointer and drag: a tap opens it with no path', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(_container(_glyph(), controller: controller)),
      );

      await tester.tap(_trigger);
      await tester.pump();

      expect(controller.isOpen, isTrue);
    });

    testWidgets("mouse cursor: the trigger's cursor is unchanged", (
      tester,
    ) async {
      await tester.pumpWidget(_app(withCursorSentinel(_glyph())));
      final bare = await cursorAt(tester, tester.getCenter(_trigger));

      await tester.pumpWidget(_app(withCursorSentinel(_container(_glyph()))));

      expect(await cursorAt(tester, tester.getCenter(_trigger)), bare);
    });

    testWidgets('theme look: the popover outline follows the theme', (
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

    // custom style: n/a. The container has no customStyle; the popover's look
    // is the one Figma draws.
  });
}
