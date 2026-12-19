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
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_group.dart';
import 'package:flutter_stratum_ui/src/components/overlay/overlay_bubble_border.dart';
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
const _name = 'Save';
const _hint = 'Save and close';
const _longHint = 'A long hint that wraps at a larger text scale';
const _tick = Duration(milliseconds: 1);
const _minContrast = 4.5;

Finder get _trigger => find.byKey(_triggerKey);

Finder get _bubble => find.byType(StratumSimpleTooltip);

Finder get _shape => find.descendant(
  of: _bubble,
  matching: find.byWidgetPredicate(
    (widget) => widget is DecoratedBox && widget.decoration is ShapeDecoration,
  ),
);

/// A tap surface with no name of its own, 48 px square.
Widget _glyph() => StratumInkWell(
  key: _triggerKey,
  onTap: () {},
  child: const SizedBox.square(dimension: 48),
);

/// The same surface, named by its own semantics.
Widget _named() => StratumInkWell(
  key: _triggerKey,
  onTap: () {},
  semantics: const SemanticsProperties(label: _name),
  child: const SizedBox.square(dimension: 48),
);

Widget _container(
  Widget child, {
  String triggerLabel = _name,
  String? text = _hint,
  StratumKeyboardShortcut? shortcut,
  StratumOverlaySide side = StratumOverlaySide.top,
  StratumTouchTrigger touchTrigger = StratumTouchTrigger.longPress,
  StratumOverlayController? controller,
}) => StratumSimpleTooltipContainer(
  triggerLabel: triggerLabel,
  text: text,
  shortcut: shortcut,
  side: side,
  touchTrigger: touchTrigger,
  controller: controller,
  child: child,
);

/// [child] centered under the package default themes in [mode], in an app
/// that owns the overlay the bubble opens in.
Widget _app(
  Widget child, {
  ThemeMode mode = ThemeMode.light,
  StratumHighContrastMode highContrast = StratumHighContrastMode.off,
  double textScale = 1,
  StratumShortcutHintVisibility visibility = .always,
}) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  home: Builder(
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
              shortcuts: [_save()],
              child: Center(child: child),
            ),
          ),
        ),
      ),
    ),
  ),
);

/// The save shortcut a scope above the trigger declares.
StratumKeyboardShortcut _save() => StratumKeyboardShortcut(
  id: 'save',
  keys: const [StratumKey.primary(), StratumKey.character('S')],
  onInvoked: () {},
);

Future<void> _open(
  WidgetTester tester,
  StratumOverlayController controller,
) async {
  controller.open();
  await tester.pumpAndSettle();
}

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

/// Every semantics node of the screen that carries a label or a tooltip.
List<SemanticsData> _nodes(WidgetTester tester) {
  final found = <SemanticsData>[];
  void visit(SemanticsNode node) {
    final data = node.getSemanticsData();
    if (data.label.isNotEmpty || data.tooltip.isNotEmpty) found.add(data);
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

/// The focus nodes that can take focus, beyond the scopes.
int _focusStops() => FocusManager.instance.rootScope.traversalDescendants
    .where((node) => node is! FocusScopeNode)
    .length;

OverlayBubbleBorder _border(WidgetTester tester) =>
    (tester.widget<DecoratedBox>(_shape).decoration as ShapeDecoration).shape
        as OverlayBubbleBorder;

/// The contrast ratio of the text the open bubble draws against the fill
/// behind it, read from the painted widgets: the bubble is hidden from
/// semantics, so no guideline reads it.
double _bubbleContrast(WidgetTester tester) {
  final page = StratumTheme.of(tester.element(_trigger))
      .color
      .background
      .defaults
      .normal;
  final fill = Color.alphaBlend(
    (tester.widget<DecoratedBox>(_shape).decoration as ShapeDecoration).color!,
    page,
  );
  final text = Color.alphaBlend(
    tester
        .widget<Text>(find.descendant(of: _bubble, matching: find.text(_hint)))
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

  group('StratumSimpleTooltipContainer', () {
    testWidgets('draws the declared shortcut in the open bubble only while '
        'the hint visibility shows it', (tester) async {
      await tester.pumpWidget(
        _app(_container(_glyph(), shortcut: _save(), controller: controller)),
      );
      expect(find.byType(StratumShortcutGroup), findsNothing);
      await _open(tester, controller);
      expect(find.byType(StratumShortcutGroup), findsOneWidget);

      await tester.pumpWidget(
        _app(
          _container(_glyph(), shortcut: _save(), controller: controller),
          visibility: StratumShortcutHintVisibility.never,
        ),
      );
      await tester.pumpAndSettle();
      expect(_bubble, findsOneWidget);
      expect(find.byType(StratumShortcutGroup), findsNothing);
    });

    testWidgets('builds only the child while closed', (tester) async {
      await tester.pumpWidget(
        _app(_container(_glyph(), controller: controller)),
      );

      expect(_trigger, findsOneWidget);
      expect(_bubble, findsNothing);

      await _open(tester, controller);

      expect(_bubble, findsOneWidget);
    });

    for (final side in StratumOverlaySide.values) {
      testWidgets(
        'opens the bubble on the ${side.name} side with its body 8 px '
        'and its tail tip 3 px from the trigger',
        (tester) async {
          await tester.pumpWidget(
            _app(_container(_glyph(), side: side, controller: controller)),
          );
          await _open(tester, controller);

          const tailHeight = 5;
          expect(_distance(tester, side), moreOrLessEquals(3));
          expect(_distance(tester, side) + tailHeight, moreOrLessEquals(8));
        },
      );
    }

    testWidgets('without a side or touch trigger the bubble sits above and a '
        'long-press opens it', (tester) async {
      await tester.pumpWidget(
        _app(
          StratumSimpleTooltipContainer(
            triggerLabel: _name,
            text: _hint,
            controller: controller,
            child: _glyph(),
          ),
        ),
      );
      expect(controller.isOpen, isFalse);

      await tester.longPress(_trigger);
      await tester.pump();

      expect(controller.isOpen, isTrue);
      expect(
        tester.getRect(_bubble).bottom,
        lessThan(tester.getRect(_trigger).top),
      );
      await tester.pump(tooltipTouchHold + _tick);
      await tester.pumpAndSettle();
    });

    testWidgets('pointer and drag: a long-press on a control with a long press '
        'of its own runs that long press, opens nothing, and runs no tap', (
      tester,
    ) async {
      var taps = 0;
      var longPresses = 0;
      await tester.pumpWidget(
        _app(
          _container(
            StratumInkWell(
              key: _triggerKey,
              onTap: () => taps++,
              onLongPress: () => longPresses++,
              child: const SizedBox.square(dimension: 48),
            ),
            controller: controller,
          ),
        ),
      );

      await tester.longPress(_trigger);
      await tester.pump();

      expect(longPresses, 1);
      expect(taps, 0);
      expect(controller.isOpen, isFalse);
      await tester.pump(tooltipTouchHold + _tick);
      await tester.pumpAndSettle();
    });

    testWidgets('an icon-only trigger reads the hint as its name', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(_container(_glyph(), triggerLabel: 'Delete', text: 'Delete')),
      );

      expect(find.bySemanticsLabel('Delete'), findsOneWidget);
      final reading = _nodes(tester);
      expect(reading, hasLength(1));
      expect(reading.single.label, 'Delete');
      expect(reading.single.tooltip, isEmpty);
      handle.dispose();
    });

    testWidgets('a named trigger keeps its name and reads a different hint '
        'as its description', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(_container(_named())));

      final reading = _nodes(tester);
      expect(reading, hasLength(1));
      expect(reading.single.label, _name);
      expect(reading.single.tooltip, _hint);
      handle.dispose();
    });

    testWidgets('adds no focus node of its own', (tester) async {
      await tester.pumpWidget(_app(_glyph()));
      final bare = _focusStops();

      await tester.pumpWidget(_app(_container(_glyph())));

      expect(bare, greaterThan(0));
      expect(_focusStops(), bare);
    });

    for (final text in <String?>[null, '']) {
      testWidgets('a ${text == null ? 'null' : 'empty'} text gives the child '
          'alone', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_app(_named()));
        final bare = _nodes(tester);
        final size = tester.getSize(_trigger);

        await tester.pumpWidget(
          _app(_container(_named(), text: text, controller: controller)),
        );
        controller.open();
        await tester.pumpAndSettle();

        expect(_bubble, findsNothing);
        expect(tester.getSize(_trigger), size);
        final reading = _nodes(tester);
        expect(reading, hasLength(bare.length));
        expect(reading.single.label, _name);
        expect(reading.single.tooltip, isEmpty);
        handle.dispose();
      });
    }
  });

  // Reduced motion and custom style have no row here: the container moves and
  // resizes nothing (the bubble's fade is the overlay engine's), and it takes
  // no customStyle; the bubble's own style is StratumSimpleTooltip's.
  group('StratumSimpleTooltipContainer accessibility gate', () {
    testWidgets(
      'contrast and labels: text contrast and labeled tap targets pass',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _app(_container(_glyph(), controller: controller)),
        );
        await _open(tester, controller);

        expect(_bubbleContrast(tester), greaterThanOrEqualTo(_minContrast));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      },
    );

    testWidgets('keyboard and focus: Tab opens the tooltip at once, Escape '
        'closes it without moving focus, and the Tab stop stays the '
        "trigger's own", (tester) async {
      await tester.pumpWidget(_app(_glyph()));
      final bareStops = _focusStops();
      await tester.pumpWidget(
        _app(_container(_glyph(), controller: controller)),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(controller.isOpen, isTrue);
      expect(_bubble, findsOneWidget);
      final focused = FocusManager.instance.primaryFocus;
      expect(focused, isNotNull);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(controller.isOpen, isFalse);
      expect(_bubble, findsNothing);
      expect(FocusManager.instance.primaryFocus, same(focused));
      expect(_focusStops(), bareStops);
    });

    testWidgets('text scale: twice the text size shows no overflow and grows '
        'the bubble', (tester) async {
      Widget host(double scale) => _app(
        SizedBox(
          width: 140,
          child: _container(
            _glyph(),
            text: _longHint,
            side: StratumOverlaySide.bottom,
            controller: controller,
          ),
        ),
        textScale: scale,
      );
      await tester.pumpWidget(host(1));
      await _open(tester, controller);
      final normal = tester.getSize(_bubble).height;

      await tester.pumpWidget(host(2));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(tester.getSize(_bubble).height, greaterThan(normal));
    });

    testWidgets('target size: the trigger keeps its size and meets the '
        'platform size', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(_glyph()));
      final bare = tester.getSize(_trigger);

      await tester.pumpWidget(
        _app(_container(_glyph(), controller: controller)),
      );
      await _open(tester, controller);

      expect(tester.getSize(_trigger), bare);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(
        tester,
        meetsGuideline(
          const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
        ),
      );
      handle.dispose();
    });

    testWidgets('screen reader: one trigger node is named by the label and '
        'the bubble owns none', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(_container(_glyph(), controller: controller)),
      );
      await _open(tester, controller);

      expect(find.bySemanticsLabel(_name), findsOneWidget);
      expect(find.bySemanticsLabel(_hint), findsNothing);
      final reading = _nodes(tester);
      expect(reading, hasLength(1));
      expect(reading.single.label, _name);
      expect(reading.single.tooltip, _hint);
      handle.dispose();
    });

    testWidgets(
      'contrast in every theme: text contrast passes in every bundled theme',
      (tester) async {
        final handle = tester.ensureSemantics();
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
          await _open(tester, controller);
          expect(_bubbleContrast(tester), greaterThanOrEqualTo(_minContrast));
          controller.close();
          await tester.pumpAndSettle();
        }
        handle.dispose();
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

      await _open(tester, controller);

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
        await tester.pump(tooltipTouchHold + _tick);
        await tester.pumpAndSettle();
        expect(controller.isOpen, isFalse);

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
        await tester.pump(tooltipTouchHold + _tick);
        await tester.pumpAndSettle();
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
      await _open(tester, controller);
      final light = _border(tester).side.color;

      await tester.pumpWidget(host(ThemeMode.dark));
      await tester.pumpAndSettle();

      expect(_border(tester).side.color, isNot(isSameColorAs(light)));
    });
  });
}
