import 'dart:ui' show Tristate;

import 'package:flutter/foundation.dart'
    show TargetPlatform, ValueListenable, debugDefaultTargetPlatformOverride;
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
import 'package:flutter_stratum_ui/src/components/control/link/link_text.dart';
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
import '../../common/fakes/scroll_keys.dart';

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
const _negative = 'Delete';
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
  String? negativeLabel,
  bool negativeClosesPopover = true,
  VoidCallback? onNegativePressed,
  Widget? content,
  double? customWidth,
}) => StratumPopover(
  title: title,
  description: _description,
  primaryLabel: primaryLabel,
  secondaryLabel: secondaryLabel,
  negativeLabel: negativeLabel,
  negativeClosesPopover: negativeClosesPopover,
  onPrimaryPressed: () {},
  onSecondaryPressed: () {},
  onNegativePressed: onNegativePressed,
  content: content,
  customWidth: customWidth,
);

/// A popover with a link, [content], and all four buttons, which stack and,
/// at twice the text scale in a 640 x 320 view, join the scroll.
StratumPopover _fourButtons({Widget? link, Widget? content}) => StratumPopover(
  title: _title,
  description: _description,
  link: link,
  content: content,
  primaryLabel: _primary,
  secondaryLabel: _secondary,
  tertiaryLabel: _tertiary,
  negativeLabel: _negative,
  onPrimaryPressed: () {},
  onSecondaryPressed: () {},
  onTertiaryPressed: () {},
  onNegativePressed: () {},
);

/// A focusable box that asks for focus by itself, while it is built or, when
/// [isAfterFirstFrame], once its first frame is done.
class _AsksFocus extends StatefulWidget {
  const new(this.node, {required this.isAfterFirstFrame});

  final FocusNode node;
  final bool isAfterFirstFrame;

  @override
  State<_AsksFocus> createState() => _AsksFocusState();
}

class _AsksFocusState extends State<_AsksFocus> {
  @override
  void initState() {
    super.initState();
    if (!widget.isAfterFirstFrame) return widget.node.requestFocus();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => widget.node.requestFocus(),
    );
  }

  @override
  Widget build(BuildContext context) => Focus(
    focusNode: widget.node,
    child: const SizedBox.square(dimension: 10),
  );
}

/// A bare text field for the popover's slot.
Widget _field(FocusNode node, TextEditingController text) => SizedBox(
  height: 40,
  child: EditableText(
    controller: text,
    focusNode: node,
    style: const TextStyle(fontSize: 14),
    cursorColor: const Color(0xFF000000),
    backgroundCursorColor: const Color(0xFF808080),
  ),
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
        expect(_hasFocusIn(_button(_secondary)), isTrue);
      },
    );

    testWidgets('a click opens the popover and moves focus to its first '
        'control', (tester) async {
      await tester.pumpWidget(
        _app(_container(_glyph(), controller: controller)),
      );

      await _click(tester, _trigger);

      expect(controller.isOpen, isTrue);
      expect(_hasFocusIn(_button(_secondary)), isTrue);
    });

    testWidgets('a popover set to reverse opens with focus on its primary '
        'button, drawn first', (tester) async {
      await tester.pumpWidget(
        _app(
          _container(
            _glyph(),
            popover: StratumPopover(
              title: _title,
              primaryLabel: _primary,
              secondaryLabel: _secondary,
              reverse: true,
              onPrimaryPressed: () {},
              onSecondaryPressed: () {},
            ),
            controller: controller,
          ),
        ),
      );

      await tester.tap(_trigger);
      await tester.pumpAndSettle();

      expect(_hasFocusIn(_button(_primary)), isTrue);
      expect(
        tester.getRect(_button(_primary)).left,
        lessThan(tester.getRect(_button(_secondary)).left),
      );
    });

    testWidgets('keyboard and focus: a popover drawn with its negative button '
        'first opens with focus on the next control, and Shift+Tab still '
        'reaches the negative', (tester) async {
      await tester.pumpWidget(
        _app(
          _container(
            _glyph(),
            popover: _popoverWith(
              negativeLabel: _negative,
              onNegativePressed: () {},
            ),
            controller: controller,
          ),
        ),
      );

      await tester.tap(_trigger);
      await tester.pumpAndSettle();
      expect(_hasFocusIn(_button(_secondary)), isTrue);

      await _shiftTab(tester);
      expect(_hasFocusIn(_button(_negative)), isTrue);
    });

    testWidgets('keyboard and focus: a popover whose only control is its '
        'negative button opens with focus on it', (tester) async {
      await tester.pumpWidget(
        _app(
          _container(
            _glyph(),
            popover: _popoverWith(
              primaryLabel: null,
              secondaryLabel: null,
              negativeLabel: _negative,
              onNegativePressed: () {},
            ),
            controller: controller,
          ),
        ),
      );

      await tester.tap(_trigger);
      await tester.pumpAndSettle();

      expect(_hasFocusIn(_button(_negative)), isTrue);
    });

    testWidgets('keyboard and focus: a reversed popover with a negative button '
        'opens with focus on its primary button, drawn first', (tester) async {
      await tester.pumpWidget(
        _app(
          _container(
            _glyph(),
            popover: StratumPopover(
              title: _title,
              primaryLabel: _primary,
              negativeLabel: _negative,
              reverse: true,
              onPrimaryPressed: () {},
              onNegativePressed: () {},
            ),
            controller: controller,
          ),
        ),
      );

      await tester.tap(_trigger);
      await tester.pumpAndSettle();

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
        expect(_hasFocusIn(_button(_secondary)), isTrue);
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

      await tester.tap(_trigger, warnIfMissed: false);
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
      expect(_hasFocusIn(_button(_secondary)), isTrue);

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
      expect(_hasFocusIn(_button(_secondary)), isTrue);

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
        // The popover draws tertiary, secondary, primary, and opens on the
        // first.
        for (var i = 0; i < 2 - press; i++) {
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

    testWidgets('a negative press closes the popover, then runs its handler, '
        'and focus returns to the trigger', (tester) async {
      final log = <String>[];
      await tester.pumpWidget(
        _app(
          _container(
            _glyph(),
            popover: _popoverWith(
              negativeLabel: _negative,
              onNegativePressed: () => log.add('negative ${controller.isOpen}'),
            ),
            controller: controller,
          ),
        ),
      );
      await tester.tap(_trigger);
      await tester.pumpAndSettle();

      await tester.tap(_button(_negative));
      await tester.pumpAndSettle();

      expect(log, ['negative false']);
      expect(controller.isOpen, isFalse);
      expect(_hasFocusIn(_trigger), isTrue);
    });

    testWidgets('a negative button set to stay open runs its handler and '
        'keeps focus', (tester) async {
      final log = <String>[];
      await tester.pumpWidget(
        _app(
          _container(
            _glyph(),
            popover: _popoverWith(
              negativeLabel: _negative,
              negativeClosesPopover: false,
              onNegativePressed: () => log.add('negative ${controller.isOpen}'),
            ),
            controller: controller,
          ),
        ),
      );
      await tester.tap(_trigger);
      await tester.pumpAndSettle();

      final negative = _button(_negative);
      await _shiftTab(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(log, ['negative true']);
      expect(controller.isOpen, isTrue);
      expect(_hasFocusIn(negative), isTrue);

      await tester.tap(_button(_primary));
      await tester.pumpAndSettle();

      expect(controller.isOpen, isFalse);
    });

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
      expect(_hasFocusIn(_button(_secondary)), isTrue);

      await _tab(tester);
      expect(_hasFocusIn(_button(_primary)), isTrue);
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
      expect(_hasFocusIn(_button(_secondary)), isTrue);

      await _shiftTab(tester);

      expect(controller.isOpen, isTrue);
      expect(_hasFocusIn(_trigger), isTrue);

      await _tab(tester);

      expect(controller.isOpen, isTrue);
      expect(_hasFocusIn(_button(_secondary)), isTrue);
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
            .last;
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

    testWidgets(
      'text scale: four stacked buttons at twice the text scale in a short '
      'landscape view show no overflow, scroll with the content, and open '
      'with the focused button in view',
      (tester) async {
        _view(tester, const Size(640, 320));
        await tester.pumpWidget(
          _app(
            _container(
              _glyph(),
              popover: StratumPopover(
                title: _title,
                description: _description,
                primaryLabel: _primary,
                secondaryLabel: _secondary,
                tertiaryLabel: _tertiary,
                negativeLabel: _negative,
                onPrimaryPressed: () {},
                onSecondaryPressed: () {},
                onTertiaryPressed: () {},
                onNegativePressed: () {},
              ),
              controller: controller,
            ),
            textScale: 2,
          ),
        );

        controller.open();
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        final popover = tester.getRect(_popover);
        expect(_hasFocusIn(_button(_tertiary)), isTrue);
        expect(
          popover.contains(tester.getRect(_button(_tertiary)).center),
          isTrue,
        );
        for (final label in [_primary, _secondary, _tertiary, _negative]) {
          await tester.ensureVisible(_button(label));
          await tester.pumpAndSettle();
          final button = tester.getRect(_button(label));
          expect(button.top, greaterThanOrEqualTo(popover.top));
          expect(button.bottom, lessThanOrEqualTo(popover.bottom));
        }

        await tester.ensureVisible(find.text(_title));
        await tester.pumpAndSettle();
        expect(find.text(_title).hitTestable(), findsOneWidget);
        expect(
          tester.getRect(find.text(_title)).bottom,
          lessThanOrEqualTo(tester.getRect(_button(_negative)).top),
        );
      },
    );

    testWidgets(
      'text scale: a short button row stays in place while long content '
      'scrolls above it',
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
        final before = tester.getRect(_button(_primary));

        await tester.drag(find.text(_title), const Offset(0, -300));
        await tester.pumpAndSettle();

        expect(find.text(_title).hitTestable(), findsNothing);
        expect(tester.getRect(_button(_primary)), before);
      },
    );

    testWidgets(
      'keyboard and focus: on desktop a popover whose buttons joined the '
      'scroll opens on the scroll that moves, whose keys scroll it, and Tab '
      'reaches every button',
      (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        _view(tester, const Size(640, 320));
        await tester.pumpWidget(
          _app(
            Theme(
              data: ThemeData(platform: TargetPlatform.macOS),
              child: _container(
                _glyph(),
                popover: StratumPopover(
                  title: _title,
                  description: _description,
                  primaryLabel: _primary,
                  secondaryLabel: _secondary,
                  tertiaryLabel: _tertiary,
                  negativeLabel: _negative,
                  onPrimaryPressed: () {},
                  onSecondaryPressed: () {},
                  onTertiaryPressed: () {},
                  onNegativePressed: () {},
                ),
                controller: controller,
              ),
            ),
            textScale: 2,
          ),
        );
        controller.open();
        await tester.pumpAndSettle();
        final scrolls = find.descendant(
          of: _popover,
          matching: find.byType(Scrollable),
        );
        final outer = tester.state<ScrollableState>(scrolls.first).position;
        final before = outer.pixels;

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();
        expect(outer.pixels, greaterThan(before));
        await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
        await tester.pumpAndSettle();
        expect(outer.pixels, greaterThan(before + 50));

        final reached = <String>{};
        for (var i = 0; i < 8 && controller.isOpen; i++) {
          await _tab(tester);
          for (final label in [_negative, _tertiary, _secondary, _primary]) {
            if (_button(label).evaluate().isNotEmpty &&
                _hasFocusIn(_button(label))) {
              reached.add(label);
            }
          }
        }
        expect(reached, {_negative, _tertiary, _secondary, _primary});
      },
    );

    testWidgets(
      'keyboard and focus: on desktop focus on the outer scroll moves to the '
      "content's scroll when a taller view pins the buttons again",
      (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        _view(tester, const Size(640, 320));
        await tester.pumpWidget(
          _app(
            _container(
              _glyph(),
              popover: StratumPopover(
                title: _title,
                description: _description,
                content: const SizedBox(height: 2000),
                primaryLabel: _primary,
                secondaryLabel: _secondary,
                tertiaryLabel: _tertiary,
                negativeLabel: _negative,
                onPrimaryPressed: () {},
                onSecondaryPressed: () {},
                onTertiaryPressed: () {},
                onNegativePressed: () {},
              ),
              controller: controller,
            ),
            textScale: 2,
          ),
        );
        controller.open();
        await tester.pumpAndSettle();
        final outer = FocusManager.instance.primaryFocus;
        expect(outer?.debugLabel, 'ScrollFocus');

        _view(tester, const Size(640, 1400));
        await tester.pumpAndSettle();

        final focused = FocusManager.instance.primaryFocus;
        expect(focused?.debugLabel, 'ScrollFocus');
        expect(focused, isNot(same(outer)));
        expect(_hasFocusIn(_popover), isTrue);
      },
    );

    for (final platform in [TargetPlatform.macOS, TargetPlatform.iOS]) {
      testWidgets(
        'keyboard and focus: on ${platform.name} a popover whose buttons '
        'joined the scroll lets Tab reach its link and slot field, and a tap '
        'focuses the field',
        (tester) async {
          debugDefaultTargetPlatformOverride = platform;
          addTearDown(() => debugDefaultTargetPlatformOverride = null);
          final field = FocusNode(debugLabel: 'field');
          addTearDown(field.dispose);
          final text = TextEditingController();
          addTearDown(text.dispose);
          _view(tester, const Size(640, 320));
          await tester.pumpWidget(
            _app(
              _container(
                _glyph(),
                popover: _fourButtons(
                  link: StratumLinkText(text: 'More', onPressed: () {}),
                  content: _field(field, text),
                ),
                controller: controller,
              ),
              textScale: 2,
            ),
          );
          controller.open();
          await tester.pumpAndSettle();

          var reachedLink = false;
          var reachedField = false;
          for (var i = 0; i < 10 && controller.isOpen; i++) {
            reachedLink =
                reachedLink || _hasFocusIn(find.byType(StratumLinkText));
            reachedField = reachedField || field.hasPrimaryFocus;
            await _tab(tester);
          }
          expect(reachedLink, isTrue);
          expect(reachedField, isTrue);

          controller.open();
          await tester.pumpAndSettle();
          await tester.ensureVisible(find.byType(EditableText));
          await tester.pumpAndSettle();
          await tester.tap(find.byType(EditableText));
          await tester.pumpAndSettle();
          expect(field.hasPrimaryFocus, isTrue);
        },
      );
    }

    testWidgets(
      'keyboard and focus: on a touch platform a popover whose buttons joined '
      'the scroll opens with focus on its link, the first control that is not '
      'the negative',
      (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        _view(tester, const Size(640, 320));
        await tester.pumpWidget(
          _app(
            _container(
              _glyph(),
              popover: _fourButtons(
                link: StratumLinkText(text: 'More', onPressed: () {}),
              ),
              controller: controller,
            ),
            textScale: 2,
          ),
        );
        controller.open();
        await tester.pumpAndSettle();

        expect(_hasFocusIn(find.byType(StratumLinkText)), isTrue);
      },
    );

    testWidgets(
      'keyboard and focus: on a touch platform a focused button keeps focus '
      'when a taller view pins the buttons again',
      (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        _view(tester, const Size(640, 320));
        await tester.pumpWidget(
          _app(
            _container(
              _glyph(),
              popover: _fourButtons(
                link: StratumLinkText(text: 'More', onPressed: () {}),
              ),
              controller: controller,
            ),
            textScale: 2,
          ),
        );
        controller.open();
        await tester.pumpAndSettle();
        for (var i = 0; i < 6 && !_hasFocusIn(_button(_negative)); i++) {
          await _tab(tester);
        }
        expect(_hasFocusIn(_button(_negative)), isTrue);

        _view(tester, const Size(640, 1400));
        await tester.pumpAndSettle();

        expect(_hasFocusIn(_button(_negative)), isTrue);
      },
    );

    testWidgets(
      'text scale: long content keeps its full height in the frame where a '
      'taller view pins the buttons again',
      (tester) async {
        _view(tester, const Size(640, 320));
        await tester.pumpWidget(
          _app(
            _container(
              _glyph(),
              popover: _fourButtons(content: const SizedBox(height: 2000)),
              controller: controller,
            ),
            textScale: 2,
          ),
        );
        controller.open();
        await tester.pumpAndSettle();
        final body = find
            .ancestor(
              of: find.byWidgetPredicate(
                (widget) => widget is SizedBox && widget.height == 2000,
              ),
              matching: find.byWidgetPredicate(
                (widget) => widget is KeyedSubtree && widget.key is GlobalKey,
              ),
            )
            .first;

        _view(tester, const Size(640, 1400));
        await tester.pump();

        expect(tester.takeException(), isNull);
        expect(tester.getSize(body).height, greaterThanOrEqualTo(2000));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );

    Future<void> flipPinnedFromOuterStop(
      WidgetTester tester,
      StratumPopover popover, {
      double height = 320,
      String? focusedBefore,
    }) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      _view(tester, Size(640, height));
      await tester.pumpWidget(
        _app(
          _container(_glyph(), popover: popover, controller: controller),
          textScale: 2,
        ),
      );
      controller.open();
      await tester.pumpAndSettle();
      if (focusedBefore != null) {
        // What focus falls back to if the flip hands it nowhere.
        Focus.of(tester.element(find.text(focusedBefore))).requestFocus();
        await tester.pumpAndSettle();
      }
      FocusManager.instance.rootScope.descendants
          .firstWhere(
            (node) =>
                node.debugLabel == 'ScrollFocus' &&
                node.canRequestFocus &&
                !node.skipTraversal,
          )
          .requestFocus();
      await tester.pumpAndSettle();
      expect(FocusManager.instance.primaryFocus?.debugLabel, 'ScrollFocus');
      expect(_hasFocusIn(_popover), isTrue);

      _view(tester, const Size(640, 1400));
      await tester.pumpAndSettle();
    }

    testWidgets(
      'keyboard and focus: on desktop focus on the outer scroll of a popover '
      'with only buttons moves to the first button but the negative when a '
      'taller view pins them again',
      (tester) async {
        await flipPinnedFromOuterStop(
          tester,
          StratumPopover(
            primaryLabel: _primary,
            secondaryLabel: _secondary,
            tertiaryLabel: _tertiary,
            negativeLabel: _negative,
            onPrimaryPressed: () {},
            onSecondaryPressed: () {},
            onTertiaryPressed: () {},
            onNegativePressed: () {},
          ),
        );

        expect(_hasFocusIn(_button(_tertiary)), isTrue);
      },
    );

    testWidgets(
      'keyboard and focus: on desktop focus on the outer scroll of a reversed '
      'popover with only buttons moves to its primary button when a taller '
      'view pins them again',
      (tester) async {
        await flipPinnedFromOuterStop(
          tester,
          StratumPopover(
            primaryLabel: _primary,
            secondaryLabel: _secondary,
            tertiaryLabel: _tertiary,
            negativeLabel: _negative,
            reverse: true,
            onPrimaryPressed: () {},
            onSecondaryPressed: () {},
            onTertiaryPressed: () {},
            onNegativePressed: () {},
          ),
        );

        expect(_hasFocusIn(_button(_primary)), isTrue);
      },
    );

    testWidgets(
      'keyboard and focus: on desktop focus on the outer scroll of a popover '
      'whose only control is its negative button moves to it when a taller '
      'view pins it again',
      (tester) async {
        await flipPinnedFromOuterStop(
          tester,
          StratumPopover(negativeLabel: _negative, onNegativePressed: () {}),
          height: 120,
        );

        expect(_hasFocusIn(_button(_negative)), isTrue);
      },
    );

    testWidgets(
      'keyboard and focus: a popover whose pinned body fits hands focus to '
      'its first button',
      (tester) async {
        await flipPinnedFromOuterStop(
          tester,
          _fourButtons(content: const SizedBox(height: 50)),
          focusedBefore: _primary,
        );

        expect(_hasFocusIn(_button(_tertiary)), isTrue);
      },
    );

    testWidgets(
      'keyboard and focus: on desktop a popover whose body shrank until it '
      'fits hands focus to its first button, which keeps it when the buttons '
      'join',
      (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        _view(tester, const Size(640, 900));
        Widget build(double bodyHeight) => _app(
          _container(
            _glyph(),
            popover: _fourButtons(content: SizedBox(height: bodyHeight)),
            controller: controller,
          ),
          alignment: Alignment.topCenter,
        );
        await tester.pumpWidget(build(2000));
        controller.open();
        await tester.pumpAndSettle();
        FocusManager.instance.rootScope.descendants
            .firstWhere(
              (node) => node.debugLabel == 'ScrollFocus' && !node.skipTraversal,
            )
            .requestFocus();
        await tester.pumpAndSettle();
        await tester.pumpWidget(build(40));
        await tester.pumpAndSettle();
        expect(_hasFocusIn(_button(_tertiary)), isTrue);

        _view(tester, const Size(640, 400));
        await tester.pumpAndSettle();

        expect(_hasFocusIn(_button(_tertiary)), isTrue);
      },
    );

    group('focus on the scrolls of the popover', () {
      Widget build(StratumPopover popover, {double textScale = 2}) => _app(
        _container(_glyph(), popover: popover, controller: controller),
        alignment: Alignment.topCenter,
        textScale: textScale,
      );

      /// Opens [popover] under the screen's top, in a view [height] tall.
      Future<void> openAt(
        WidgetTester tester,
        StratumPopover popover, {
        required double height,
        double textScale = 2,
      }) async {
        _view(tester, Size(640, height));
        await tester.pumpWidget(build(popover, textScale: textScale));
        controller.open();
        await tester.pumpAndSettle();
      }

      /// Focuses the popover's scroll that can move, and returns its node.
      Future<FocusNode> focusScroll(WidgetTester tester) async {
        final node = FocusManager.instance.rootScope.descendants.firstWhere(
          (node) => node.debugLabel == 'ScrollFocus' && !node.skipTraversal,
        )..requestFocus();
        await tester.pumpAndSettle();
        expect(node.hasPrimaryFocus, isTrue);
        return node;
      }

      /// Makes the view [height] tall, where [node] stays in the tree and can
      /// no longer move.
      Future<void> fitAt(
        WidgetTester tester,
        FocusNode node,
        double height,
      ) async {
        _view(tester, Size(640, height));
        await tester.pumpAndSettle();
        expect(node.context, isNotNull);
        expect(node.skipTraversal, isTrue);
      }

      testWidgets(
        'keyboard and focus: on desktop a resize that fits buttons still '
        'joined to the content moves focus to the first button, and a shorter '
        'view leaves it there',
        (tester) async {
          await openAt(
            tester,
            _fourButtons(content: const SizedBox(height: 20)),
            height: 320,
          );
          final scroll = await focusScroll(tester);

          await fitAt(tester, scroll, 560);

          expect(_hasFocusIn(_button(_tertiary)), isTrue);

          _view(tester, const Size(640, 320));
          await tester.pumpAndSettle();

          expect(scroll.skipTraversal, isFalse);
          expect(_hasFocusIn(_button(_tertiary)), isTrue);
        },
        variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      );

      testWidgets(
        'keyboard and focus: on desktop a resize that fits the body above '
        'pinned buttons moves focus from the body to the first button',
        (tester) async {
          await openAt(
            tester,
            _fourButtons(content: const SizedBox(height: 400)),
            height: 640,
          );
          final scroll = await focusScroll(tester);

          await fitAt(tester, scroll, 1000);

          expect(_hasFocusIn(_button(_tertiary)), isTrue);
        },
        variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      );

      testWidgets(
        'keyboard and focus: on desktop a resize that fits a popover with no '
        'buttons moves focus from its scroll to its link',
        (tester) async {
          await openAt(
            tester,
            StratumPopover(
              title: _title,
              link: StratumLinkText(text: 'More', onPressed: () {}),
              content: const SizedBox(height: 600),
            ),
            height: 400,
          );
          final scroll = await focusScroll(tester);

          await fitAt(tester, scroll, 1200);

          expect(_hasFocusIn(find.byType(StratumLinkText)), isTrue);
        },
        variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      );

      testWidgets(
        'keyboard and focus: on desktop a popover with no control keeps focus '
        'on its scroll when a resize fits it',
        (tester) async {
          await openAt(
            tester,
            const StratumPopover(content: SizedBox(height: 600)),
            height: 400,
          );
          final scroll = await focusScroll(tester);

          await fitAt(tester, scroll, 1200);

          expect(scroll.hasPrimaryFocus, isTrue);
        },
        variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      );

      testWidgets(
        'keyboard and focus: on desktop a popover that closes in the frame '
        'that fits its scroll leaves focus on the trigger',
        (tester) async {
          await openAt(
            tester,
            _fourButtons(content: const SizedBox(height: 20)),
            height: 320,
          );
          await focusScroll(tester);

          _view(tester, const Size(640, 560));
          controller.close();
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          expect(_popover, findsNothing);
          expect(_hasFocusIn(_trigger), isTrue);
        },
        variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      );

      testWidgets(
        'text scale: a popover that drops buttons joined to its content '
        'scrolls its body again, with no overflow',
        (tester) async {
          const content = SizedBox(height: 600);
          await openAt(tester, _fourButtons(content: content), height: 320);

          await tester.pumpWidget(
            build(const StratumPopover(content: content)),
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          expect(_popover, findsOneWidget);
        },
      );

      /// Expects focus on a scroll of the popover that can move.
      void expectOnMovableScroll() {
        final focused = FocusManager.instance.primaryFocus!;
        expect(focused.debugLabel, 'ScrollFocus');
        expect(focused.skipTraversal, isFalse);
        expect(_hasFocusIn(_popover), isTrue);
      }

      testWidgets(
        'keyboard and focus: on desktop focus on the body scroll of a popover '
        'whose buttons join moves to the outer scroll',
        (tester) async {
          await openAt(
            tester,
            _fourButtons(content: const SizedBox(height: 600)),
            height: 640,
          );
          final body = await focusScroll(tester);

          _view(tester, const Size(640, 320));
          await tester.pumpAndSettle();

          expectOnMovableScroll();
          expect(FocusManager.instance.primaryFocus, isNot(same(body)));
        },
        variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      );

      testWidgets(
        'keyboard and focus: on desktop a focused button that is not the first '
        'control keeps focus when a resize lets the popover fit',
        (tester) async {
          await openAt(
            tester,
            _fourButtons(content: const SizedBox(height: 20)),
            height: 320,
          );
          final scroll = await focusScroll(tester);
          await _tab(tester);
          expect(_hasFocusIn(_button(_negative)), isTrue);
          final focused = FocusManager.instance.primaryFocus;

          await fitAt(tester, scroll, 560);

          expect(FocusManager.instance.primaryFocus, same(focused));
        },
        variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      );

      testWidgets(
        'keyboard and focus: on desktop a list of the app inside the popover '
        'moves no focus when it gains a control',
        (tester) async {
          final isLoaded = ValueNotifier<bool>(false);
          addTearDown(isLoaded.dispose);
          final content = SizedBox(
            height: 600,
            child: ValueListenableBuilder<bool>(
              valueListenable: isLoaded,
              builder: (context, loaded, _) => Align(
                alignment: Alignment.topCenter,
                child: SizedBox(
                  height: 100,
                  child: ListView(
                    primary: false,
                    children: [
                      if (loaded) ...[
                        const Focus(child: SizedBox(height: 40)),
                        const SizedBox(height: 400),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          );
          await openAt(
            tester,
            StratumPopover(content: content),
            height: 400,
            textScale: 1,
          );
          final scroll = await focusScroll(tester);
          await fitAt(tester, scroll, 1200);

          isLoaded.value = true;
          await tester.pumpAndSettle();

          expect(scroll.hasPrimaryFocus, isTrue);
        },
        variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      );

      testWidgets(
        'keyboard and focus: on desktop buttons added to an open popover leave '
        'focus on its link',
        (tester) async {
          final link = StratumLinkText(text: 'More', onPressed: () {});
          await openAt(
            tester,
            StratumPopover(title: _title, link: link),
            height: 320,
          );
          expect(_hasFocusIn(find.byType(StratumLinkText)), isTrue);

          await tester.pumpWidget(build(_fourButtons(link: link)));
          await tester.pumpAndSettle();

          expect(_hasFocusIn(find.byType(StratumLinkText)), isTrue);
        },
        variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      );

      testWidgets(
        'keyboard and focus: on desktop buttons added back to an open popover '
        'leave focus on its link',
        (tester) async {
          final link = StratumLinkText(text: 'More', onPressed: () {});
          await openAt(tester, _fourButtons(link: link), height: 320);
          await tester.pumpWidget(
            build(StratumPopover(title: _title, link: link)),
          );
          await tester.pumpAndSettle();
          Focus.of(tester.element(find.text('More'))).requestFocus();
          await tester.pumpAndSettle();
          expect(_hasFocusIn(find.byType(StratumLinkText)), isTrue);

          await tester.pumpWidget(build(_fourButtons(link: link)));
          await tester.pumpAndSettle();

          expect(_hasFocusIn(find.byType(StratumLinkText)), isTrue);
        },
        variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      );

      testWidgets(
        'keyboard and focus: on desktop buttons added to an open popover move '
        'focus from its body scroll to the body scroll that replaces it',
        (tester) async {
          const content = SizedBox(height: 900);
          await openAt(
            tester,
            const StratumPopover(content: content),
            height: 640,
          );
          await focusScroll(tester);

          await tester.pumpWidget(build(_fourButtons(content: content)));
          await tester.pumpAndSettle();

          expectOnMovableScroll();
        },
        variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      );

      testWidgets(
        'keyboard and focus: on desktop buttons added to an open popover that '
        'join its scroll at once keep focus in the popover and move it to the '
        'outer scroll, at its top, never to a button',
        (tester) async {
          const content = SizedBox(height: 900);
          await openAt(
            tester,
            const StratumPopover(content: content),
            height: 320,
          );
          await focusScroll(tester);
          ScrollPosition scrolled() => tester
              .state<ScrollableState>(
                find.descendant(
                  of: _popover,
                  matching: find.byType(Scrollable),
                ),
              )
              .position;
          bool isOnButton() =>
              FocusManager.instance.primaryFocus?.context
                  ?.findAncestorWidgetOfExactType<StratumButton>() !=
              null;

          await tester.pumpWidget(build(_fourButtons(content: content)));
          expect(_hasFocusIn(_popover), isTrue);
          expect(isOnButton(), isFalse);
          while (tester.binding.hasScheduledFrame) {
            await tester.pump(_tick);
            expect(isOnButton(), isFalse);
          }

          expectOnMovableScroll();
          expect(scrolled().pixels, 0);
        },
        variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      );

      testWidgets(
        'keyboard and focus: on desktop a popover that closes before its added '
        'buttons join its scroll gives focus back to the trigger',
        (tester) async {
          const content = SizedBox(height: 900);
          await openAt(
            tester,
            const StratumPopover(content: content),
            height: 320,
          );
          await focusScroll(tester);
          await tester.pumpWidget(build(_fourButtons(content: content)));

          controller.close();
          await tester.pump(_tick);
          await tester.pump(_tick);

          expect(_popover, findsOneWidget);
          expect(_hasFocusIn(_trigger), isTrue);
        },
        variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      );

      for (final (moment, isAfterFirstFrame) in [
        ('while it is built', false),
        ('after its first frame', true),
      ]) {
        testWidgets(
          'keyboard and focus: on desktop a new field that asks for focus '
          '$moment '
          'keeps it when buttons added with it join the scroll',
          (tester) async {
            final asked = FocusNode(debugLabel: 'asked');
            addTearDown(asked.dispose);
            Widget content({required bool isAsking}) => SizedBox(
              height: 900,
              child: Align(
                alignment: Alignment.topCenter,
                child: isAsking
                    ? _AsksFocus(asked, isAfterFirstFrame: isAfterFirstFrame)
                    : null,
              ),
            );
            await openAt(
              tester,
              StratumPopover(content: content(isAsking: false)),
              height: 320,
            );
            await focusScroll(tester);

            await tester.pumpWidget(
              build(_fourButtons(content: content(isAsking: true))),
            );
            await tester.pumpAndSettle();

            expect(asked.hasPrimaryFocus, isTrue);
          },
          variant: TargetPlatformVariant.only(TargetPlatform.macOS),
        );
      }

      testWidgets(
        'keyboard and focus: on desktop focus that the app moves outside, '
        'before added buttons join the scroll, stays outside',
        (tester) async {
          final outside = FocusNode(debugLabel: 'outside');
          addTearDown(outside.dispose);
          const content = SizedBox(height: 900);
          Widget beside(StratumPopover popover) => _app(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _container(_glyph(), popover: popover, controller: controller),
                Focus(
                  focusNode: outside,
                  child: const SizedBox.square(dimension: 10),
                ),
              ],
            ),
            alignment: Alignment.topCenter,
            textScale: 2,
          );
          _view(tester, const Size(640, 320));
          await tester.pumpWidget(
            beside(const StratumPopover(content: content)),
          );
          controller.open();
          await tester.pumpAndSettle();
          await focusScroll(tester);

          await tester.pumpWidget(beside(_fourButtons(content: content)));
          outside.requestFocus();
          await tester.pumpAndSettle();

          expect(outside.hasPrimaryFocus, isTrue);
        },
        variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      );

      testWidgets(
        'keyboard and focus: on desktop a field of the page that asks for '
        'focus while it is built keeps it when buttons are added to the '
        'popover in the same frame',
        (tester) async {
          final asked = FocusNode(debugLabel: 'asked');
          addTearDown(asked.dispose);
          const content = SizedBox(height: 900);
          Widget below(StratumPopover popover, {required bool isAsking}) =>
              _app(
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox.square(
                      dimension: 10,
                      child: isAsking
                          ? _AsksFocus(asked, isAfterFirstFrame: false)
                          : null,
                    ),
                    _container(
                      _glyph(),
                      popover: popover,
                      controller: controller,
                    ),
                  ],
                ),
                alignment: Alignment.topCenter,
                textScale: 2,
              );
          _view(tester, const Size(640, 320));
          await tester.pumpWidget(
            below(const StratumPopover(content: content), isAsking: false),
          );
          controller.open();
          await tester.pumpAndSettle();
          await focusScroll(tester);

          await tester.pumpWidget(
            below(_fourButtons(content: content), isAsking: true),
          );
          await tester.pumpAndSettle();

          expect(asked.hasPrimaryFocus, isTrue);
        },
        variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      );

      testWidgets(
        'keyboard and focus: on desktop a new field that asks for focus after '
        'its first frame keeps it when a resize fits the popover in that frame',
        (tester) async {
          final asked = FocusNode(debugLabel: 'asked');
          addTearDown(asked.dispose);
          // The first box is the control the hand-over would pick.
          Widget content({required bool isAsking}) => SizedBox(
            height: 20,
            child: Column(
              children: [
                const Focus(child: SizedBox.square(dimension: 10)),
                if (isAsking) _AsksFocus(asked, isAfterFirstFrame: true),
              ],
            ),
          );
          await openAt(
            tester,
            _fourButtons(content: content(isAsking: false)),
            height: 320,
          );
          final scroll = await focusScroll(tester);

          _view(tester, const Size(640, 560));
          await tester.pumpWidget(
            build(_fourButtons(content: content(isAsking: true))),
          );
          await tester.pumpAndSettle();

          expect(scroll.skipTraversal, isTrue);
          expect(asked.hasPrimaryFocus, isTrue);
        },
        variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      );

      testWidgets(
        'keyboard and focus: on desktop a resize that fits the popover while '
        'the app is inactive pulls no focus into it',
        (tester) async {
          addTearDown(
            () => tester.binding.handleAppLifecycleStateChanged(
              AppLifecycleState.resumed,
            ),
          );
          await openAt(
            tester,
            _fourButtons(content: const SizedBox(height: 20)),
            height: 320,
          );
          final scroll = await focusScroll(tester);
          tester.binding.handleAppLifecycleStateChanged(
            AppLifecycleState.inactive,
          );
          await tester.pumpAndSettle();
          final rested = FocusManager.instance.primaryFocus;
          expect(rested, isNot(same(scroll)));

          await fitAt(tester, scroll, 560);

          expect(FocusManager.instance.primaryFocus, same(rested));
        },
        variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      );

      /// Opens [popover] on a page pushed over a home that keeps a navigator of
      /// its own, focuses its scroll, then pops a page of that navigator, which
      /// rewrites the focus history around the popover's page and moves no
      /// focus.
      Future<FocusNode> focusScrollOverANestedPop(
        WidgetTester tester,
        ValueListenable<StratumPopover> popover,
      ) async {
        final nested = GlobalKey<NavigatorState>();
        final root = GlobalKey<NavigatorState>();
        PageRoute<void> page(WidgetBuilder builder) => PageRouteBuilder<void>(
          pageBuilder: (context, _, _) => builder(context),
        );
        _view(tester, const Size(640, 320));
        await tester.pumpWidget(
          WidgetsApp(
            navigatorKey: root,
            color: const Color(0xFF000000),
            pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
              settings: settings,
              pageBuilder: (context, _, _) => builder(context),
            ),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(2)),
              child: StratumThemeApplication(
                themes: defaultThemeSet,
                themeMode: ThemeMode.light,
                child: child!,
              ),
            ),
            home: Navigator(
              key: nested,
              onGenerateRoute: (settings) => page((_) => const SizedBox()),
            ),
          ),
        );
        nested.currentState!.push(page((_) => const SizedBox()));
        await tester.pumpAndSettle();
        root.currentState!.push(
          page(
            (_) => Align(
              alignment: Alignment.topCenter,
              child: ValueListenableBuilder<StratumPopover>(
                valueListenable: popover,
                builder: (context, popover, _) => _container(
                  _glyph(),
                  popover: popover,
                  controller: controller,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        controller.open();
        await tester.pumpAndSettle();
        final scroll = await focusScroll(tester);

        nested.currentState!.pop();
        await tester.pumpAndSettle();

        expect(scroll.hasPrimaryFocus, isTrue);
        return scroll;
      }

      testWidgets(
        'keyboard and focus: on desktop a resize that fits the popover moves '
        'focus to its first button after a nested navigator under its page '
        'popped',
        (tester) async {
          final popover = ValueNotifier(
            _fourButtons(content: const SizedBox(height: 20)),
          );
          addTearDown(popover.dispose);
          final scroll = await focusScrollOverANestedPop(tester, popover);

          await fitAt(tester, scroll, 560);

          expect(_hasFocusIn(_button(_tertiary)), isTrue);
        },
        variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      );

      testWidgets(
        'keyboard and focus: on desktop buttons added to the popover move '
        'focus to the scroll that can move after a nested navigator under its '
        'page popped',
        (tester) async {
          const content = SizedBox(height: 900);
          final popover = ValueNotifier(const StratumPopover(content: content));
          addTearDown(popover.dispose);
          await focusScrollOverANestedPop(tester, popover);

          popover.value = _fourButtons(content: content);
          await tester.pumpAndSettle();

          expectOnMovableScroll();
        },
        variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      );

      testWidgets(
        'keyboard and focus: on desktop a popover with no container moves '
        'focus from its body scroll to the outer scroll when its buttons join',
        (tester) async {
          final outside = FocusNode(debugLabel: 'outside');
          addTearDown(outside.dispose);
          _view(tester, const Size(640, 640));
          await tester.pumpWidget(
            _app(
              Column(
                children: [
                  Focus(
                    focusNode: outside,
                    autofocus: true,
                    child: const SizedBox.square(dimension: 10),
                  ),
                  Expanded(
                    child: _fourButtons(content: const SizedBox(height: 600)),
                  ),
                ],
              ),
              textScale: 2,
            ),
          );
          await tester.pumpAndSettle();
          final body = await focusScroll(tester);

          _view(tester, const Size(640, 320));
          await tester.pumpAndSettle();

          expectOnMovableScroll();
          expect(FocusManager.instance.primaryFocus, isNot(same(body)));
        },
        variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      );

      for (final (name, height) in [
        ('outer scroll', 320.0),
        ('body scroll', 640.0),
      ]) {
        testWidgets(
          'keyboard and focus: on desktop removing every button moves focus '
          'from the $name to the scroll that remains',
          (tester) async {
            const content = SizedBox(height: 900);
            await openAt(
              tester,
              _fourButtons(content: content),
              height: height,
            );
            await focusScroll(tester);

            await tester.pumpWidget(
              build(const StratumPopover(content: content)),
            );
            await tester.pumpAndSettle();

            expectOnMovableScroll();
          },
          variant: TargetPlatformVariant.only(TargetPlatform.macOS),
        );
      }

      testWidgets(
        'keyboard and focus: on desktop removing every button from a popover '
        'that then fits moves focus from its scroll to its link',
        (tester) async {
          final link = StratumLinkText(text: 'More', onPressed: () {});
          final field = FocusNode(debugLabel: 'field');
          addTearDown(field.dispose);
          final text = TextEditingController();
          addTearDown(text.dispose);
          final content = SizedBox(
            height: 300,
            child: Align(
              alignment: Alignment.topCenter,
              child: _field(field, text),
            ),
          );
          await openAt(
            tester,
            _fourButtons(link: link, content: content),
            height: 640,
          );
          // The control focus would fall back to with no hand-over.
          field.requestFocus();
          await tester.pumpAndSettle();
          await focusScroll(tester);

          await tester.pumpWidget(
            build(StratumPopover(link: link, content: content)),
          );
          await tester.pumpAndSettle();

          expect(_hasFocusIn(find.byType(StratumLinkText)), isTrue);
        },
        variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      );

      testWidgets(
        'keyboard and focus: on desktop removing every button, which leaves no '
        'control, keeps focus in the popover',
        (tester) async {
          await openAt(tester, _fourButtons(), height: 320);
          await focusScroll(tester);

          await tester.pumpWidget(
            build(
              const StratumPopover(title: _title, description: _description),
            ),
          );
          await tester.pumpAndSettle();

          expect(
            FocusManager.instance.primaryFocus?.debugLabel,
            'PopoverTrigger popover',
          );
        },
        variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      );

      testWidgets(
        'keyboard and focus: on a touch platform a focused button keeps focus '
        'when a resize fits buttons still joined to the content',
        (tester) async {
          await openAt(
            tester,
            _fourButtons(content: const SizedBox(height: 20)),
            height: 320,
          );
          await _shiftTab(tester);
          expect(_hasFocusIn(_button(_negative)), isTrue);
          final focused = FocusManager.instance.primaryFocus;

          _view(tester, const Size(640, 560));
          await tester.pumpAndSettle();

          expect(FocusManager.instance.primaryFocus, same(focused));
          expect(_hasFocusIn(_button(_negative)), isTrue);
        },
        variant: const TargetPlatformVariant({
          TargetPlatform.android,
          TargetPlatform.iOS,
        }),
      );
    });

    testWidgets(
      'keyboard and focus: a popover that opens with a body that fits focuses '
      'a button',
      (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        await tester.pumpWidget(
          _app(
            _container(
              _glyph(),
              popover: _popoverWith(content: const SizedBox(height: 20)),
              controller: controller,
            ),
          ),
        );

        controller.open();
        await tester.pumpAndSettle();

        expect(
          FocusManager.instance.primaryFocus?.debugLabel,
          isNot('ScrollFocus'),
        );
        expect(_hasFocusIn(_popover), isTrue);
      },
    );

    testWidgets(
      'on iOS a drag on the title scrolls a popover whose buttons joined the '
      'scroll',
      (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        _view(tester, const Size(640, 320));
        await tester.pumpWidget(
          _app(
            _container(
              _glyph(),
              popover: StratumPopover(
                title: _title,
                description: _description,
                primaryLabel: _primary,
                secondaryLabel: _secondary,
                tertiaryLabel: _tertiary,
                negativeLabel: _negative,
                onPrimaryPressed: () {},
                onSecondaryPressed: () {},
                onTertiaryPressed: () {},
                onNegativePressed: () {},
              ),
              controller: controller,
            ),
            textScale: 2,
          ),
        );
        controller.open();
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text(_title));
        await tester.pumpAndSettle();
        final before = tester.getRect(_button(_primary)).top;

        await tester.drag(find.text(_title), const Offset(0, -100));
        await tester.pumpAndSettle();

        expect(tester.getRect(_button(_primary)).top, lessThan(before));
      },
    );

    testWidgets(
      'keyboard and focus: a focused button keeps focus when a shorter view '
      'moves the button row into the scroll',
      (tester) async {
        _view(tester, const Size(640, 900));
        await tester.pumpWidget(
          _app(
            _container(
              _glyph(),
              popover: StratumPopover(
                title: _title,
                description: _description,
                primaryLabel: _primary,
                secondaryLabel: _secondary,
                tertiaryLabel: _tertiary,
                negativeLabel: _negative,
                onPrimaryPressed: () {},
                onSecondaryPressed: () {},
                onTertiaryPressed: () {},
                onNegativePressed: () {},
              ),
              controller: controller,
            ),
            alignment: Alignment.topCenter,
          ),
        );
        controller.open();
        await tester.pumpAndSettle();
        final focused = FocusManager.instance.primaryFocus;
        expect(_hasFocusIn(_button(_tertiary)), isTrue);

        _view(tester, const Size(640, 260));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(FocusManager.instance.primaryFocus, same(focused));
        expect(_hasFocusIn(_button(_tertiary)), isTrue);
      },
    );

    testWidgets(
      'keyboard and focus: on desktop a focused button keeps focus when a '
      'shorter view moves the button row into the scroll',
      (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        _view(tester, const Size(640, 900));
        await tester.pumpWidget(
          _app(
            _container(
              _glyph(),
              popover: _fourButtons(),
              controller: controller,
            ),
            alignment: Alignment.topCenter,
          ),
        );
        controller.open();
        await tester.pumpAndSettle();
        final focused = FocusManager.instance.primaryFocus;
        expect(_hasFocusIn(_button(_tertiary)), isTrue);

        _view(tester, const Size(640, 260));
        await tester.pumpAndSettle();

        expect(FocusManager.instance.primaryFocus, same(focused));
      },
    );

    testWidgets(
      'keyboard and focus: on desktop a popover that joins its buttons without '
      'having taken focus leaves focus outside',
      (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        final outside = FocusNode(debugLabel: 'outside');
        addTearDown(outside.dispose);
        _view(tester, const Size(640, 320));
        await tester.pumpWidget(
          _app(
            Column(
              children: [
                Focus(
                  focusNode: outside,
                  autofocus: true,
                  child: const SizedBox(width: 10, height: 10),
                ),
                Expanded(child: _fourButtons()),
              ],
            ),
            textScale: 2,
          ),
        );
        await tester.pumpAndSettle();

        expect(
          FocusManager.instance.rootScope.descendants.where(
            (node) => node.debugLabel == 'ScrollFocus' && !node.skipTraversal,
          ),
          hasLength(1),
        );
        expect(outside.hasPrimaryFocus, isTrue);
      },
    );

    testWidgets(
      'on desktop a popover that drops its body and then joins its buttons '
      'throws nothing',
      (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        _view(tester, const Size(640, 900));
        Widget build(StratumPopover popover) => _app(
          _container(_glyph(), popover: popover, controller: controller),
          alignment: Alignment.topCenter,
        );
        await tester.pumpWidget(
          build(_fourButtons(content: const SizedBox(height: 40))),
        );
        controller.open();
        await tester.pumpAndSettle();

        await tester.pumpWidget(
          build(
            StratumPopover(
              primaryLabel: _primary,
              secondaryLabel: _secondary,
              tertiaryLabel: _tertiary,
              negativeLabel: _negative,
              onPrimaryPressed: () {},
              onSecondaryPressed: () {},
              onTertiaryPressed: () {},
              onNegativePressed: () {},
            ),
          ),
        );
        await tester.pumpAndSettle();
        _view(tester, const Size(640, 260));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(_popover, findsOneWidget);
      },
    );

    testWidgets(
      'a popover whose only control is an image widget lets focus reach it',
      (tester) async {
        _view(tester, const Size(400, 500));
        await tester.pumpWidget(
          _app(
            _container(
              _glyph(),
              popover: StratumPopover(
                title: _title,
                image: _glyph(key: _innerKey),
              ),
              controller: controller,
            ),
            alignment: Alignment.topCenter,
          ),
        );

        controller.open();
        await tester.pumpAndSettle();

        expect(_hasFocusIn(find.byKey(_innerKey)), isTrue);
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

    testWidgets('mouse cursor: a trigger with no cursor of its own shows the '
        'enabled tap cursor, a disabled trigger none, and a trigger '
        "child's own cursor wins", (tester) async {
      Future<MouseCursor> overTrigger(
        Widget trigger, {
        bool disabled = false,
      }) async {
        await tester.pumpWidget(
          _app(withCursorSentinel(_container(trigger, disabled: disabled))),
        );
        return cursorAt(tester, tester.getCenter(_trigger));
      }

      expect(await overTrigger(_plain()), enabledTapCursor);
      expect(await overTrigger(_plain(), disabled: true), sentinelCursor);
      expect(
        await overTrigger(
          const MouseRegion(
            key: _triggerKey,
            cursor: SystemMouseCursors.grab,
            child: SizedBox.square(dimension: 48),
          ),
        ),
        SystemMouseCursors.grab,
      );
    });

    testWidgets('hit test: a widget stacked behind a trigger that claims no '
        'hit of its own is still hit under it', (tester) async {
      const behindKey = Key('behind');
      await tester.pumpWidget(
        _app(
          Stack(
            alignment: Alignment.center,
            children: [
              const MouseRegion(
                key: behindKey,
                child: SizedBox.square(dimension: 48),
              ),
              _container(_plain()),
            ],
          ),
        ),
      );
      final hit = tester
          .hitTestOnBinding(tester.getCenter(_trigger))
          .path
          .map((entry) => entry.target);

      expect(hit, contains(tester.renderObject(find.byKey(behindKey))));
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

  group('StratumPopoverContainer inside a scrolling page', () {
    for (final (name, height) in [
      ('its body scroll', 900.0),
      ('a button', 20.0),
    ]) {
      testWidgets(
        'keyboard and focus: scroll keys in an open popover leave the page '
        'still with focus on $name',
        (tester) async {
          final page = ScrollController();
          addTearDown(page.dispose);
          await tester.pumpWidget(
            _app(
              listOf(
                controller: page,
                children: [
                  const SizedBox(height: 400),
                  Align(
                    child: _container(
                      _glyph(),
                      popover: _popoverWith(content: SizedBox(height: height)),
                      controller: controller,
                    ),
                  ),
                  const SizedBox(height: 3000),
                ],
              ),
            ),
          );
          page.jumpTo(200);
          await tester.pumpAndSettle();
          controller.open();
          await tester.pumpAndSettle();
          if (height > 100) {
            final scroll = tester
                .state<ScrollableState>(
                  find
                      .descendant(
                        of: _popover,
                        matching: find.byType(Scrollable),
                      )
                      .first,
                )
                .position;
            tester
                .widget<Focus>(
                  find
                      .descendant(
                        of: _popover,
                        matching: find.byWidgetPredicate(
                          (widget) =>
                              widget is Focus &&
                              widget.focusNode?.debugLabel == 'ScrollFocus',
                        ),
                      )
                      .first,
                )
                .focusNode!
                .requestFocus();
            scroll.jumpTo(scroll.maxScrollExtent);
            await tester.pumpAndSettle();
          }
          expect(_hasFocusIn(_popover), isTrue);

          for (final key in [
            LogicalKeyboardKey.pageDown,
            LogicalKeyboardKey.pageUp,
            LogicalKeyboardKey.home,
            LogicalKeyboardKey.end,
          ]) {
            await tester.sendKeyEvent(key);
            await tester.pumpAndSettle();
            expect(page.offset, 200, reason: key.keyLabel);
          }
        },
        variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      );
    }
  });
}
