import 'dart:ui' show CheckedState, PointerDeviceKind, Tristate;

import 'package:flutter/foundation.dart'
    show TargetPlatform, debugDefaultTargetPlatformOverride;
import 'package:flutter/semantics.dart'
    show SemanticsNode, SemanticsProperties, SemanticsRole;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_content.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item_badge.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/anchored_overlay.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_registry.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/scrollbar.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_item_row.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_list.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/point_menu_controller.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/popup_menu.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/popover.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/popover_container.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip_container.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/scroll_keys.dart';

/// An app's own bar, which needs the position of an attached controller.
class _PositionReadingBehavior extends ScrollBehavior {
  const new();

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    details.controller!.position;
    return child;
  }
}

const _triggerKey = Key('trigger');
const _afterKey = Key('after');
const _name = 'Edit';

Finder get _trigger => find.byKey(_triggerKey);

Finder _row(String label) => find.widgetWithText(MenuItemRow, label);

/// A tap surface, 48 px square; a trigger takes its name from the menu, and
/// the one after it from [label].
Widget _glyph({Key key = _triggerKey, String? label}) => StratumInkWell(
  key: key,
  onTap: () {},
  semantics: label == null ? null : SemanticsProperties(label: label),
  child: const SizedBox.square(dimension: 48),
);

/// The rows of the menu under test: a disabled first row, then two actions.
List<StratumMenuItem> _items(List<String> pressed) => [
  const StratumMenuItem.action(label: 'Cut', disabled: true),
  StratumMenuItem.action(label: 'Copy', onPressed: () => pressed.add('Copy')),
  StratumMenuItem.action(label: 'Paste', onPressed: () => pressed.add('Paste')),
];

/// The menu with the trigger first, [trigger] else a glyph, and a tab stop
/// after it, in an app that owns the overlay the menu opens in.
Widget _app({
  required List<String> pressed,
  required StratumOverlayController controller,
  bool disabled = false,
  List<StratumMenuItem>? items,
  WidgetSize? size,
  double? customWidth,
  double? customHeight,
  ThemeMode themeMode = ThemeMode.light,
  StratumHighContrastMode highContrast = StratumHighContrastMode.system,
  Alignment alignment = Alignment.topLeft,
  Widget? trigger,
  bool underCursorSentinel = false,
  Widget? behindTrigger,
  StratumScrollbarLook? scrollbarLook,
  ScrollBehavior? scrollBehavior,
  bool insideTooltip = false,
}) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  home: StratumThemeApplication(
    themes: scrollBehavior == null
        ? defaultThemeSet
        : StratumThemeSet(
            light: defaultThemeSet.light.copyWith(
              scrollBehavior: scrollBehavior,
            ),
          ),
    themeMode: themeMode,
    highContrast: highContrast,
    componentPartDefaults: (_) => {
      StratumScrollbar: StratumScrollbarStyle(look: scrollbarLook),
    },
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: _sentinelIf(
        underCursorSentinel,
        Align(
          alignment: alignment,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _stackedOver(
                behindTrigger,
                _tooltipIf(
                  insideTooltip,
                  StratumPopupMenu(
                    triggerLabel: _name,
                    items: items ?? _items(pressed),
                    controller: controller,
                    disabled: disabled,
                    size: size,
                    customWidth: customWidth,
                    customHeight: customHeight,
                    child: trigger ?? _glyph(),
                  ),
                ),
              ),
              _glyph(key: _afterKey, label: 'After'),
            ],
          ),
        ),
      ),
    ),
  ),
);

/// [menu] in a tooltip of its own, when [isOn].
Widget _tooltipIf(bool isOn, Widget menu) => isOn
    ? StratumSimpleTooltipContainer(
        triggerLabel: _name,
        text: 'Edit the text',
        child: menu,
      )
    : menu;

/// [menu] in front of [behind], which fills the menu's box, when given.
Widget _stackedOver(Widget? behind, Widget menu) => behind == null
    ? menu
    : Stack(
        children: [
          Positioned.fill(child: behind),
          menu,
        ],
      );

/// [child] under a cursor sentinel inside the page, in front of the route's
/// modal barrier, when [isOn].
Widget _sentinelIf(bool isOn, Widget child) =>
    isOn ? withCursorSentinel(child) : child;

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

Future<void> _focusTrigger(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  await tester.pumpAndSettle();
  expect(_hasFocusIn(_trigger), isTrue);
}

Future<void> _openByTap(WidgetTester tester, {bool warnIfMissed = true}) async {
  await tester.tap(_trigger, warnIfMissed: warnIfMissed);
  await tester.pumpAndSettle();
}

/// The box the open menu draws its fill, border, and shadow on.
Finder get _surface => find
    .descendant(
      of: find.byType(MenuList),
      matching: find.byType(ContainerLayout),
    )
    .first;

WidgetStyle _surfaceStyle(WidgetTester tester) =>
    tester.widget<ContainerLayout>(_surface).style!;

StratumTheme _themeAtMenu(WidgetTester tester) =>
    StratumTheme.of(tester.element(find.byType(MenuList)));

void _view(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void _platform(TargetPlatform platform) {
  debugDefaultTargetPlatformOverride = platform;
  addTearDown(() => debugDefaultTargetPlatformOverride = null);
}

List<StratumMenuItem> _plainRows([int count = 3]) => [
  for (var i = 0; i < count; i++) StratumMenuItem.action(label: 'Row $i'),
];

double _opacityAtMenu(WidgetTester tester) => tester
    .widget<FadeTransition>(
      find
          .ancestor(
            of: find.byType(MenuList),
            matching: find.byType(FadeTransition),
          )
          .first,
    )
    .opacity
    .value;

double _scaleAtMenu(WidgetTester tester) => tester
    .widget<ScaleTransition>(
      find
          .ancestor(
            of: find.byType(MenuList),
            matching: find.byType(ScaleTransition),
          )
          .first,
    )
    .scale
    .value;

Duration _fastLevel(WidgetTester tester) =>
    _themeAtMenu(tester).animation.fast.duration!;

/// The first semantics node under the root where [test] holds, else null.
SemanticsNode? _findNode(
  WidgetTester tester,
  bool Function(SemanticsNode node) test,
) {
  SemanticsNode? found;
  void visit(SemanticsNode node) {
    if (found != null) return;
    if (test(node)) {
      found = node;
      return;
    }
    node.visitChildren((child) {
      visit(child);
      return found == null;
    });
  }

  visit(
    tester.binding.renderViews.single.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return found;
}

/// The node that reads [label] under [role].
SemanticsNode _readNode(
  WidgetTester tester,
  String label, {
  SemanticsRole role = SemanticsRole.none,
}) {
  final node = _findNode(
    tester,
    (node) => node.label == label && node.getSemanticsData().role == role,
  );
  expect(node, isNotNull, reason: 'no $role node reads "$label"');
  return node!;
}

/// The nodes under the root with [role], top to bottom.
List<SemanticsNode> _nodesWithRole(WidgetTester tester, SemanticsRole role) {
  final nodes = <SemanticsNode>[];
  void visit(SemanticsNode node) {
    if (node.getSemanticsData().role == role) nodes.add(node);
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(
    tester.binding.renderViews.single.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return nodes;
}

/// The height Figma draws a label-only row at [size].
double _labelRowHeight(WidgetSize size) => switch (size) {
  WidgetSize.small => 32,
  WidgetSize.medium => 40,
  _ => 48,
};

/// Rows for the key tests: a disabled row between two enabled ones, a divider
/// and a heading that take no focus, two rows that share a first letter, and a
/// disabled last row.
List<StratumMenuItem> _keyRows() => const [
  StratumMenuItem.action(label: 'Apple'),
  StratumMenuItem.action(label: 'Banana', disabled: true),
  StratumMenuItem.action(label: 'Cherry'),
  StratumMenuItem.divider(),
  StratumMenuItem.groupHeading('Nuts'),
  StratumMenuItem.action(label: 'Almond'),
  StratumMenuItem.action(label: 'Apricot'),
  StratumMenuItem.action(label: 'Date', disabled: true),
];

/// Presses [letter] as a typed character.
Future<void> _type(WidgetTester tester, String letter) =>
    tester.sendKeyEvent(switch (letter) {
      'a' => LogicalKeyboardKey.keyA,
      'b' => LogicalKeyboardKey.keyB,
      'c' => LogicalKeyboardKey.keyC,
      'd' => LogicalKeyboardKey.keyD,
      'p' => LogicalKeyboardKey.keyP,
      _ => throw ArgumentError.value(letter),
    }, character: letter);

void main() {
  late StratumOverlayController controller;
  late List<String> pressed;

  setUp(() {
    controller = StratumOverlayController();
    pressed = [];
    addTearDown(controller.dispose);
  });

  group('StratumPopupMenu opening', () {
    testWidgets('a tap opens the menu and moves focus to the first enabled '
        'row, past a disabled first row', (tester) async {
      await tester.pumpWidget(_app(pressed: pressed, controller: controller));
      expect(_row('Copy'), findsNothing);

      await _openByTap(tester);

      expect(controller.isOpen, isTrue);
      expect(_row('Copy'), findsOneWidget);
      expect(_hasFocusIn(_row('Copy')), isTrue);
      expect(_hasFocusIn(_row('Cut')), isFalse);
      expect(pressed, isEmpty);
    });

    for (final key in [
      LogicalKeyboardKey.enter,
      LogicalKeyboardKey.space,
      LogicalKeyboardKey.arrowDown,
    ]) {
      testWidgets('${key.debugName} on the focused trigger opens the menu '
          'and moves focus to the first enabled row', (tester) async {
        await tester.pumpWidget(_app(pressed: pressed, controller: controller));
        await _focusTrigger(tester);

        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();

        expect(controller.isOpen, isTrue);
        expect(_hasFocusIn(_row('Copy')), isTrue);
        expect(pressed, isEmpty);
      });
    }

    testWidgets('a click and a Space press that overlap open the menu once, '
        'the key release first', (tester) async {
      await tester.pumpWidget(_app(pressed: pressed, controller: controller));
      await _focusTrigger(tester);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
      final click = await tester.startGesture(tester.getCenter(_trigger));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(controller.isOpen, isTrue);

      await click.up();
      await tester.pumpAndSettle();

      expect(controller.isOpen, isTrue);
    });

    testWidgets('a click and a Space press that overlap open the menu once, '
        'the click release first', (tester) async {
      await tester.pumpWidget(_app(pressed: pressed, controller: controller));
      await _focusTrigger(tester);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
      final click = await tester.startGesture(tester.getCenter(_trigger));
      await click.up();
      await tester.pumpAndSettle();
      expect(controller.isOpen, isTrue);

      await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();

      expect(controller.isOpen, isTrue);
    });

    testWidgets('a click that overlaps a held Space press on a plain trigger '
        'opens the menu once when the click is released first', (tester) async {
      await tester.pumpWidget(
        WidgetsApp(
          color: const Color(0xFF000000),
          pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (context, _, _) => builder(context),
          ),
          home: StratumThemeApplication(
            themes: defaultThemeSet,
            themeMode: ThemeMode.light,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Align(
                alignment: Alignment.topLeft,
                child: StratumPopupMenu(
                  triggerLabel: _name,
                  items: _items(pressed),
                  controller: controller,
                  child: const Focus(
                    key: _triggerKey,
                    child: SizedBox.square(dimension: 48),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
      final click = await tester.startGesture(tester.getCenter(_trigger));
      await click.up();
      await tester.pumpAndSettle();
      expect(controller.isOpen, isTrue);

      await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();

      expect(controller.isOpen, isTrue);
    });

    for (final (name, trigger) in [
      ('a tap surface that names its own node', _glyph()),
      ('a plain child', const SizedBox.square(dimension: 48)),
    ]) {
      testWidgets('a disabled menu around $name reads as disabled on every '
          'node that carries its name', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _app(
            pressed: pressed,
            controller: controller,
            disabled: true,
            trigger: trigger,
          ),
        );

        final nodes = <SemanticsNode>[];
        void visit(SemanticsNode node) {
          if (node.label == _name) nodes.add(node);
          node.visitChildren((child) {
            visit(child);
            return true;
          });
        }

        visit(
          tester
              .binding
              .renderViews
              .first
              .owner!
              .semanticsOwner!
              .rootSemanticsNode!,
        );

        expect(nodes, isNotEmpty);
        for (final node in nodes) {
          expect(
            node.getSemanticsData().flagsCollection.isEnabled,
            Tristate.isFalse,
          );
        }
        handle.dispose();
      });
    }

    testWidgets('a disabled menu stays closed on a tap', (tester) async {
      await tester.pumpWidget(
        _app(pressed: pressed, controller: controller, disabled: true),
      );

      await _openByTap(tester, warnIfMissed: false);
      expect(controller.isOpen, isFalse);
    });

    testWidgets('a press on a control nested in the trigger runs that control '
        'and leaves the menu as it was, while a press on the trigger toggles '
        'it', (tester) async {
      final calls = <String>[];
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        WidgetsApp(
          color: const Color(0xFF000000),
          pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (context, _, _) => builder(context),
          ),
          home: StratumThemeApplication(
            themes: defaultThemeSet,
            themeMode: ThemeMode.light,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Align(
                alignment: Alignment.topLeft,
                child: StratumPopupMenu(
                  triggerLabel: _name,
                  items: _items(calls),
                  controller: controller,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _glyph(),
                      StratumInkWell(
                        key: const Key('nested'),
                        onTap: () => calls.add('nested'),
                        semantics: const SemanticsProperties(label: 'Nested'),
                        child: const SizedBox.square(dimension: 48),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('nested')));
      await tester.pumpAndSettle();
      expect(calls, ['nested']);
      expect(controller.isOpen, isFalse);

      await tester.tap(_trigger);
      await tester.pumpAndSettle();
      expect(controller.isOpen, isTrue);

      await tester.tap(find.byKey(const Key('nested')));
      await tester.pumpAndSettle();
      expect(calls, ['nested', 'nested']);
      expect(controller.isOpen, isTrue);
    });

    testWidgets('a trigger child with its own plain tap keeps its press and '
        'leaves the menu as it was', (tester) async {
      var taps = 0;
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        WidgetsApp(
          color: const Color(0xFF000000),
          pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (context, _, _) => builder(context),
          ),
          home: StratumThemeApplication(
            themes: defaultThemeSet,
            themeMode: ThemeMode.light,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Align(
                alignment: Alignment.topLeft,
                child: StratumPopupMenu(
                  triggerLabel: _name,
                  items: _items([]),
                  controller: controller,
                  child: GestureDetector(
                    key: const Key('plain'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () => taps++,
                    child: const SizedBox.square(dimension: 48),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('plain')));
      await tester.pumpAndSettle();

      expect(taps, 1);
      expect(controller.isOpen, isFalse);
    });

    testWidgets('a second tap on the trigger closes the open menu', (
      tester,
    ) async {
      await tester.pumpWidget(_app(pressed: pressed, controller: controller));
      await _openByTap(tester);

      await _openByTap(tester);

      expect(controller.isOpen, isFalse);
      expect(pressed, isEmpty);
    });
  });

  group('StratumPopupMenu opening on a desktop platform', () {
    for (final platform in [TargetPlatform.macOS, TargetPlatform.windows]) {
      testWidgets('a tap on ${platform.name} moves focus to the first enabled '
          'row, past a disabled first row', (tester) async {
        _platform(platform);
        await tester.pumpWidget(_app(pressed: pressed, controller: controller));

        await _openByTap(tester);

        expect(_hasFocusIn(_row('Copy')), isTrue);
        expect(pressed, isEmpty);
      });

      testWidgets('a first row with no press callback takes the opening '
          'focus on ${platform.name}', (tester) async {
        _platform(platform);
        await tester.pumpWidget(
          _app(pressed: pressed, controller: controller, items: _plainRows()),
        );

        await _openByTap(tester);

        expect(_hasFocusIn(_row('Row 0')), isTrue);
      });

      for (final key in [
        LogicalKeyboardKey.enter,
        LogicalKeyboardKey.space,
        LogicalKeyboardKey.arrowDown,
      ]) {
        testWidgets('${key.debugName} on ${platform.name} moves focus to the '
            'first enabled row', (tester) async {
          _platform(platform);
          await tester.pumpWidget(
            _app(pressed: pressed, controller: controller),
          );
          await _focusTrigger(tester);

          await tester.sendKeyEvent(key);
          await tester.pumpAndSettle();

          expect(_hasFocusIn(_row('Copy')), isTrue);
        });

        testWidgets('${key.debugName} on ${platform.name} moves focus to a '
            'first row with no press callback', (tester) async {
          _platform(platform);
          await tester.pumpWidget(
            _app(pressed: pressed, controller: controller, items: _plainRows()),
          );
          await _focusTrigger(tester);

          await tester.sendKeyEvent(key);
          await tester.pumpAndSettle();

          expect(_hasFocusIn(_row('Row 0')), isTrue);
        });
      }
    }
  });

  group('StratumPopupMenu closing with no change', () {
    testWidgets('Esc closes the menu with no callback and returns focus to '
        'the trigger', (tester) async {
      await tester.pumpWidget(_app(pressed: pressed, controller: controller));
      await _focusTrigger(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(_hasFocusIn(_row('Copy')), isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(controller.isOpen, isFalse);
      expect(_row('Copy'), findsNothing);
      expect(_hasFocusIn(_trigger), isTrue);
      expect(pressed, isEmpty);
    });

    testWidgets('a controller swapped for a closed one while the menu is '
        'open closes it and returns focus to the trigger', (tester) async {
      final other = StratumOverlayController();
      addTearDown(other.dispose);
      await tester.pumpWidget(_app(pressed: pressed, controller: controller));
      await _openByTap(tester);
      expect(_hasFocusIn(_row('Copy')), isTrue);

      await tester.pumpWidget(_app(pressed: pressed, controller: other));
      await tester.pumpAndSettle();

      expect(_row('Copy'), findsNothing);
      expect(_hasFocusIn(_trigger), isTrue);
    });

    testWidgets('a trigger taken out of the tree while its menu is open '
        'closes the controller and throws nothing', (tester) async {
      await tester.pumpWidget(_app(pressed: pressed, controller: controller));
      await _openByTap(tester);
      expect(controller.isOpen, isTrue);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(controller.isOpen, isFalse);
    });

    testWidgets('an outside tap closes the menu with no callback and returns '
        'focus to the trigger', (tester) async {
      await tester.pumpWidget(_app(pressed: pressed, controller: controller));
      await _openByTap(tester);
      expect(_hasFocusIn(_row('Copy')), isTrue);

      await tester.tapAt(const Offset(700, 500));
      await tester.pumpAndSettle();

      expect(controller.isOpen, isFalse);
      expect(_hasFocusIn(_trigger), isTrue);
      expect(pressed, isEmpty);
    });

    testWidgets('Tab closes the menu with no callback and moves focus to the '
        'next stop after the trigger', (tester) async {
      await tester.pumpWidget(_app(pressed: pressed, controller: controller));
      await _openByTap(tester);
      expect(_hasFocusIn(_row('Copy')), isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      expect(controller.isOpen, isFalse);
      expect(_hasFocusIn(find.byKey(_afterKey)), isTrue);
      expect(pressed, isEmpty);
    });

    testWidgets('a route pop closes the menu with no callback', (tester) async {
      await tester.pumpWidget(_app(pressed: pressed, controller: controller));
      await _openByTap(tester);
      final navigator = Navigator.of(tester.element(_trigger));

      await navigator.maybePop();
      await tester.pumpAndSettle();

      expect(controller.isOpen, isFalse);
      expect(_row('Copy'), findsNothing);
      expect(pressed, isEmpty);
    });

    testWidgets('Shift+Tab closes the menu with no callback and returns focus '
        'to the trigger', (tester) async {
      await tester.pumpWidget(_app(pressed: pressed, controller: controller));
      await _openByTap(tester);
      expect(_hasFocusIn(_row('Copy')), isTrue);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pumpAndSettle();

      expect(controller.isOpen, isFalse);
      expect(_hasFocusIn(_trigger), isTrue);
      expect(pressed, isEmpty);
    });

    testWidgets('a route pushed over the menu closes it with no callback', (
      tester,
    ) async {
      await tester.pumpWidget(_app(pressed: pressed, controller: controller));
      await _openByTap(tester);
      Navigator.of(tester.element(_trigger)).push<void>(
        PageRouteBuilder<void>(
          pageBuilder: (context, _, _) => const SizedBox.expand(),
        ),
      );
      await tester.pumpAndSettle();

      expect(controller.isOpen, isFalse);
      expect(pressed, isEmpty);
    });
  });

  group('StratumPopupMenu surface', () {
    for (final (mode, data) in [
      (ThemeMode.light, defaultThemeSet.light),
      (ThemeMode.dark, defaultThemeSet.dark!),
    ]) {
      testWidgets('draws the popover fill, the 0.5 px default border, the 2xl '
          'radius, and the level 3 shadow in ${mode.name}', (tester) async {
        await tester.pumpWidget(
          _app(pressed: pressed, controller: controller, themeMode: mode),
        );
        await _openByTap(tester);

        final style = _surfaceStyle(tester);
        expect(style.backgroundColor, data.color.background.control.popover);
        expect(
          style.border,
          Border.all(color: data.color.border.defaults.normal, width: 0.5),
        );
        expect(
          style.borderRadius,
          BorderRadius.circular(_themeAtMenu(tester).radius.xl2),
        );
        expect(style.dropShadow, data.shadow.level3);
      });
    }

    test('the light and dark themes differ in popover fill and border', () {
      final light = defaultThemeSet.light.color;
      final dark = defaultThemeSet.dark!.color;
      expect(
        dark.background.control.popover,
        isNot(light.background.control.popover),
      );
      expect(dark.border.defaults.normal, isNot(light.border.defaults.normal));
    });

    for (final (size, padding, radius) in [
      (
        WidgetSize.large,
        (StratumTheme t) => t.space.xs2,
        (StratumTheme t) => t.radius.xl2,
      ),
      (
        WidgetSize.medium,
        (StratumTheme t) => t.space.xs3,
        (StratumTheme t) => t.radius.xl2,
      ),
      (
        WidgetSize.small,
        (StratumTheme t) => t.space.xs4,
        (StratumTheme t) => t.radius.lg,
      ),
    ]) {
      testWidgets('the menu box takes the drawn padding and radius at the '
          '${size.name} size', (tester) async {
        _platform(TargetPlatform.macOS);
        await tester.pumpWidget(
          _app(pressed: pressed, controller: controller, size: size),
        );
        await _openByTap(tester);

        final theme = _themeAtMenu(tester);
        final style = _surfaceStyle(tester);
        expect(style.padding, EdgeInsetsDirectional.all(padding(theme)));
        expect(style.borderRadius, BorderRadius.circular(radius(theme)));
      });
    }

    testWidgets('a touch platform lifts the surface padding and radius to the '
        'large step along with its rows', (tester) async {
      _platform(TargetPlatform.iOS);
      await tester.pumpWidget(
        _app(pressed: pressed, controller: controller, size: WidgetSize.small),
      );
      await _openByTap(tester);

      final theme = _themeAtMenu(tester);
      final style = _surfaceStyle(tester);
      expect(style.padding, EdgeInsetsDirectional.all(theme.space.xs2));
      expect(style.borderRadius, BorderRadius.circular(theme.radius.xl2));
    });
  });

  group('StratumPopupMenu width', () {
    for (final (platform, size, width) in const [
      (TargetPlatform.macOS, WidgetSize.large, 200.0),
      (TargetPlatform.macOS, WidgetSize.medium, 180.0),
      (TargetPlatform.macOS, WidgetSize.small, 160.0),
      (TargetPlatform.iOS, WidgetSize.small, 200.0),
    ]) {
      testWidgets('a ${size.name} menu of narrow rows on ${platform.name} is '
          '${width.round()} px wide', (tester) async {
        _platform(platform);
        await tester.pumpWidget(
          _app(
            pressed: pressed,
            controller: controller,
            items: _plainRows(),
            size: size,
          ),
        );
        await _openByTap(tester);

        expect(tester.getSize(_surface).width, width);
      });
    }

    testWidgets('a menu grows to its widest row', (tester) async {
      await tester.pumpWidget(
        _app(
          pressed: pressed,
          controller: controller,
          items: [
            const StratumMenuItem.action(label: 'Short'),
            const StratumMenuItem.groupHeading(
              'Wide',
              right: SizedBox(width: 400, height: 8),
            ),
          ],
        ),
      );
      await _openByTap(tester);

      final menu = tester.getSize(_surface).width;
      expect(menu, greaterThan(400));
      expect(menu, lessThan(800));
      expect(tester.getSize(_row('Short')).width, lessThan(menu));
      expect(
        tester.getSize(_row('Short')).width,
        tester.getSize(_row('Wide')).width,
      );
    });

    for (final width in [150.0, 500.0]) {
      testWidgets('a custom width of $width sets the menu width, under the '
          'minimum or past its rows', (tester) async {
        await tester.pumpWidget(
          _app(
            pressed: pressed,
            controller: controller,
            items: _plainRows(),
            customWidth: width,
          ),
        );
        await _openByTap(tester);

        expect(tester.getSize(_surface).width, width);
      });
    }

    testWidgets('a custom height caps the menu height and scrolls the rows '
        'past it', (tester) async {
      await tester.pumpWidget(
        _app(
          pressed: pressed,
          controller: controller,
          items: _plainRows(30),
          customHeight: 120,
        ),
      );
      await _openByTap(tester);

      expect(tester.getSize(_surface).height, 120);
    });

    for (final (look, size, padding) in [
      for (final look in StratumScrollbarLook.values)
        for (final (size, padding) in const [
          (WidgetSize.large, 8.0),
          (WidgetSize.medium, 6.0),
          (WidgetSize.small, 4.0),
        ])
          (look, size, padding),
    ]) {
      testWidgets('the ${look.name} scrollbar has the room it needs beside the '
          'rows of a ${size.name} menu', (tester) async {
        _platform(TargetPlatform.macOS);
        await tester.pumpWidget(
          _app(
            pressed: pressed,
            controller: controller,
            items: _plainRows(30),
            size: size,
            scrollbarLook: look,
          ),
        );
        await _openByTap(tester);

        final bar = tester.getRect(find.byType(StratumScrollbar));
        final row = tester.getRect(find.byType(MenuItemRow).first);
        expect(row.left - bar.left, padding);
        expect(row.top - bar.top, padding);
        expect(
          bar.right - row.right,
          look == StratumScrollbarLook.custom
              ? padding
              : StratumScrollbarMetrics.of(look).barThickness,
        );
      });
    }

    testWidgets('a menu opens under an app bar that reads the scroll position '
        'when the look takes no room', (tester) async {
      await tester.pumpWidget(
        _app(
          pressed: pressed,
          controller: controller,
          scrollBehavior: const _PositionReadingBehavior(),
        ),
      );
      await _openByTap(tester);

      expect(tester.takeException(), isNull);
      expect(_row('Copy'), findsOneWidget);
    });

    testWidgets('the windows look adds no room beside the rows of a menu on a '
        'touch platform, where no bar draws', (tester) async {
      _platform(TargetPlatform.android);
      await tester.pumpWidget(
        _app(
          pressed: pressed,
          controller: controller,
          items: _plainRows(30),
          scrollbarLook: StratumScrollbarLook.windows,
        ),
      );
      await _openByTap(tester);

      final surface = tester.getRect(_surface);
      final row = tester.getRect(find.byType(MenuItemRow).first);
      expect(find.byType(StratumScrollbar), findsNothing);
      expect(surface.right - row.right, row.left - surface.left);
    });

    testWidgets('rows past the window edge scroll inside the menu in the '
        'Stratum scrollbar', (tester) async {
      _platform(TargetPlatform.macOS);
      await tester.pumpWidget(
        _app(pressed: pressed, controller: controller, items: _plainRows(30)),
      );
      await _openByTap(tester);

      final window = Offset.zero & tester.view.physicalSize / 3;
      expect(find.byType(StratumScrollbar), findsOneWidget);
      expect(tester.getRect(_surface).bottom, lessThanOrEqualTo(window.bottom));
      expect(
        tester.getRect(_row('Row 29')).top,
        greaterThan(window.bottom),
        reason: 'the last row starts past the window edge',
      );

      await tester.scrollUntilVisible(
        _row('Row 29'),
        100,
        scrollable: find
            .descendant(of: _surface, matching: find.byType(Scrollable))
            .first,
      );

      expect(
        tester.getRect(_row('Row 29')).bottom,
        lessThanOrEqualTo(window.bottom),
      );
    });
  });

  group('StratumPopupMenu placement', () {
    testWidgets('opens above a trigger near the bottom of a desktop as the '
        'same popup, with no sheet', (tester) async {
      _view(tester, const Size(1280, 800));
      await tester.pumpWidget(
        _app(
          pressed: pressed,
          controller: controller,
          items: _plainRows(),
          alignment: Alignment.bottomLeft,
        ),
      );
      await _openByTap(tester);

      expect(find.byType(MenuList), findsOneWidget);
      expect(
        tester.getRect(_surface).bottom,
        lessThanOrEqualTo(tester.getRect(_trigger).top),
      );
      expect(tester.getRect(_surface).top, greaterThanOrEqualTo(0));
    });

    testWidgets('sits 4 px below its trigger', (tester) async {
      await tester.pumpWidget(
        _app(pressed: pressed, controller: controller, items: _plainRows()),
      );
      await _openByTap(tester);

      expect(tester.getRect(_surface).top - tester.getRect(_trigger).bottom, 4);
    });

    testWidgets('sits 4 px above a trigger near the bottom of the window', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          pressed: pressed,
          controller: controller,
          items: _plainRows(),
          alignment: Alignment.bottomLeft,
        ),
      );
      await _openByTap(tester);

      expect(tester.getRect(_trigger).top - tester.getRect(_surface).bottom, 4);
    });

    testWidgets('a menu opened at a point keeps its start corner at the '
        'point', (tester) async {
      final pointController = StratumPointMenuController();
      addTearDown(pointController.dispose);
      await tester.pumpWidget(
        WidgetsApp(
          color: const Color(0xFF000000),
          pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (context, _, _) => builder(context),
          ),
          home: StratumThemeApplication(
            themes: defaultThemeSet,
            themeMode: ThemeMode.light,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: StratumPopupMenu.atPoint(
                label: _name,
                items: _plainRows(),
                controller: pointController,
              ),
            ),
          ),
        ),
      );
      pointController.openAt(const Offset(400, 200));
      await tester.pumpAndSettle();

      expect(tester.getRect(_surface).topLeft, const Offset(400, 200));
    });
  });

  group('StratumPopupMenu size step', () {
    for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
      for (final size in [WidgetSize.small, WidgetSize.medium]) {
        testWidgets('on ${platform.name} a ${size.name} menu draws rows at '
            'the 48 px step, label-only and with a description', (
          tester,
        ) async {
          _platform(platform);
          await tester.pumpWidget(
            _app(
              pressed: pressed,
              controller: controller,
              size: size,
              items: const [
                StratumMenuItem.action(label: 'Plain'),
                StratumMenuItem.action(label: 'Described', description: 'More'),
              ],
            ),
          );
          await _openByTap(tester);

          expect(tester.getSize(_row('Plain')).height, 48);
          expect(tester.getSize(_row('Described')).height, 66);
        });
      }
    }

    testWidgets('on android a list lifts a small row to the 48 px step, and '
        'one that holds its step keeps the small row', (tester) async {
      _platform(TargetPlatform.android);
      final scope = FocusScopeNode();
      addTearDown(scope.dispose);
      Widget list({required bool holdsStep}) => themedHost(
        SizedBox(
          width: 320,
          child: MenuList(
            items: const [StratumMenuItem.action(label: 'Plain')],
            size: WidgetSize.small,
            scopeNode: scope,
            semanticLabel: 'Edit',
            holdsStep: holdsStep,
            onClose: () {},
          ),
        ),
      );

      await tester.pumpWidget(list(holdsStep: false));
      expect(tester.getSize(_row('Plain')).height, 48);

      await tester.pumpWidget(list(holdsStep: true));
      await tester.pumpAndSettle();
      expect(tester.getSize(_row('Plain')).height, 32);
    });

    for (final size in [
      WidgetSize.small,
      WidgetSize.medium,
      WidgetSize.large,
    ]) {
      testWidgets('on desktop a ${size.name} menu draws rows at the size '
          'the Developer sets', (tester) async {
        _platform(TargetPlatform.macOS);
        await tester.pumpWidget(
          _app(
            pressed: pressed,
            controller: controller,
            size: size,
            items: _plainRows(),
          ),
        );
        await _openByTap(tester);

        expect(tester.getSize(_row('Row 0')).height, _labelRowHeight(size));
      });
    }

    testWidgets('with no size set, desktop rows take the theme size and '
        'touch rows take 48 px at least', (tester) async {
      _platform(TargetPlatform.macOS);
      await tester.pumpWidget(
        _app(pressed: pressed, controller: controller, items: _plainRows()),
      );
      await _openByTap(tester);
      final menu = tester.widget<StratumPopupMenu>(
        find.byType(StratumPopupMenu),
      );
      final themed = menu.resolveDefaultSize(
        tester.element(find.byType(MenuList)),
      );
      expect(tester.getSize(_row('Row 0')).height, _labelRowHeight(themed));

      _platform(TargetPlatform.iOS);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        _app(pressed: pressed, controller: controller, items: _plainRows()),
      );
      controller.close();
      await _openByTap(tester);

      expect(tester.getSize(_row('Row 0')).height, 48);
    });

    testWidgets('an open menu that hugs its rows draws a long text badge with '
        'no layout error', (tester) async {
      await tester.pumpWidget(
        _app(
          pressed: pressed,
          controller: controller,
          items: const [
            StratumMenuItem.action(
              label: 'Copy',
              badge: StratumMenuItemBadge.text(
                'Waiting for a second review from the team',
              ),
            ),
          ],
        ),
      );
      await _openByTap(tester);

      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(StratumBadge)).width,
        lessThanOrEqualTo(tester.getSize(_row('Copy')).width / 2),
      );
    });

    testWidgets('Tab closes a scrolling desktop menu and moves focus to the '
        'next stop after the trigger', (tester) async {
      _platform(TargetPlatform.macOS);
      await tester.pumpWidget(
        _app(pressed: pressed, controller: controller, items: _plainRows(30)),
      );
      await _focusTrigger(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(controller.isOpen, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      expect(controller.isOpen, isFalse);
      expect(_hasFocusIn(find.byKey(_afterKey)), isTrue);
    });
  });

  group('StratumPopupMenu fade', () {
    testWidgets('fades in while scaling from 0.95 to 1 on the theme fast '
        'level, and fades out on close', (tester) async {
      await tester.pumpWidget(_app(pressed: pressed, controller: controller));
      await tester.tap(_trigger);
      await tester.pump();
      expect(_opacityAtMenu(tester), 0);
      expect(_scaleAtMenu(tester), 0.95);
      final fast = _fastLevel(tester);

      await tester.pump(fast ~/ 2);
      expect(_opacityAtMenu(tester), inExclusiveRange(0, 1));
      expect(_scaleAtMenu(tester), inExclusiveRange(0.95, 1));

      await tester.pump(fast);
      expect(_opacityAtMenu(tester), 1);
      expect(_scaleAtMenu(tester), 1);

      await tester.tap(_trigger);
      await tester.pump();
      await tester.pump(fast ~/ 2);
      expect(_row('Copy'), findsOneWidget);
      expect(_opacityAtMenu(tester), inExclusiveRange(0, 1));

      await tester.pumpAndSettle();
      expect(_row('Copy'), findsNothing);
    });

    for (final (name, features) in const [
      (
        'app disableAnimations',
        FakeAccessibilityFeatures(disableAnimations: true),
      ),
      ('platform reduceMotion', FakeAccessibilityFeatures(reduceMotion: true)),
    ]) {
      testWidgets('reduced motion: under $name the menu holds its settled '
          'size and place after one frame, and goes at once', (tester) async {
        tester.platformDispatcher.accessibilityFeaturesTestValue = features;
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        await tester.pumpWidget(_app(pressed: pressed, controller: controller));

        await tester.tap(_trigger);
        await tester.pump();
        expect(_scaleAtMenu(tester), 1);
        final first = tester.getRect(find.byType(MenuList));
        await tester.pumpAndSettle();
        expect(tester.getRect(find.byType(MenuList)), first);

        await tester.tap(_trigger);
        await tester.pump();
        await tester.pump();
        expect(_row('Copy'), findsNothing);
      });
    }
  });

  for (final platform in [null, TargetPlatform.macOS, TargetPlatform.windows]) {
    group(
      'StratumPopupMenu keys on ${platform?.name ?? 'the default platform'}',
      () {
        Future<void> openKeyRows(WidgetTester tester) async {
          if (platform != null) _platform(platform);
          await tester.pumpWidget(
            _app(pressed: pressed, controller: controller, items: _keyRows()),
          );
          await _openByTap(tester);
          expect(_hasFocusIn(_row('Apple')), isTrue);
        }

        Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
          await tester.sendKeyEvent(key);
          await tester.pumpAndSettle();
        }

        testWidgets(
          'Down Arrow skips a disabled row, a divider, and a heading, '
          'and Up Arrow walks back',
          (tester) async {
            await openKeyRows(tester);

            await press(tester, LogicalKeyboardKey.arrowDown);
            expect(_hasFocusIn(_row('Cherry')), isTrue);

            await press(tester, LogicalKeyboardKey.arrowDown);
            expect(_hasFocusIn(_row('Almond')), isTrue);

            await press(tester, LogicalKeyboardKey.arrowUp);
            expect(_hasFocusIn(_row('Cherry')), isTrue);

            await press(tester, LogicalKeyboardKey.arrowUp);
            expect(_hasFocusIn(_row('Apple')), isTrue);
          },
        );

        testWidgets('arrow keys pass over a heading with a lead, a right slot, '
            'and no submenu', (tester) async {
          if (platform != null) _platform(platform);
          await tester.pumpWidget(
            _app(
              pressed: pressed,
              controller: controller,
              items: [
                const StratumMenuItem.action(label: 'Copy'),
                StratumMenuItem.groupHeading(
                  'Nuts',
                  lead: const StratumIconContent.icon(
                    PhosphorIconsRegular.copy,
                  ),
                  right: StratumInkWell(
                    onTap: () {},
                    child: const SizedBox.square(dimension: 24),
                  ),
                ),
                const StratumMenuItem.action(label: 'Paste'),
              ],
            ),
          );
          await _openByTap(tester);
          expect(_hasFocusIn(_row('Copy')), isTrue);

          await press(tester, LogicalKeyboardKey.arrowDown);

          expect(_hasFocusIn(_row('Paste')), isTrue);
        });

        testWidgets(
          'Down Arrow past the last enabled row and Up Arrow past the '
          'first wrap round',
          (tester) async {
            await openKeyRows(tester);

            await press(tester, LogicalKeyboardKey.arrowUp);
            expect(_hasFocusIn(_row('Apricot')), isTrue);

            await press(tester, LogicalKeyboardKey.arrowDown);
            expect(_hasFocusIn(_row('Apple')), isTrue);
          },
        );

        testWidgets('End goes to the last enabled row and Home to the first, '
            'past a disabled row at either end', (tester) async {
          await openKeyRows(tester);

          await press(tester, LogicalKeyboardKey.end);
          expect(_hasFocusIn(_row('Apricot')), isTrue);

          await press(tester, LogicalKeyboardKey.home);
          expect(_hasFocusIn(_row('Apple')), isTrue);
        });

        testWidgets('Home skips a disabled first row', (tester) async {
          if (platform != null) _platform(platform);
          await tester.pumpWidget(
            _app(pressed: pressed, controller: controller),
          );
          await _openByTap(tester);
          await press(tester, LogicalKeyboardKey.end);
          expect(_hasFocusIn(_row('Paste')), isTrue);

          await press(tester, LogicalKeyboardKey.home);

          expect(_hasFocusIn(_row('Copy')), isTrue);
        });

        testWidgets('a typed letter moves focus to the next enabled row that '
            'starts with it, skipping a disabled one', (tester) async {
          await openKeyRows(tester);

          await _type(tester, 'c');
          expect(_hasFocusIn(_row('Cherry')), isTrue);

          await tester.pump(menuTypeAheadReset);
          await _type(tester, 'b');
          expect(_hasFocusIn(_row('Cherry')), isTrue);

          await tester.pump(menuTypeAheadReset);
          await _type(tester, 'd');
          expect(_hasFocusIn(_row('Cherry')), isTrue);
        });

        testWidgets('the same letter typed again moves on to the next match '
            'and wraps', (tester) async {
          await openKeyRows(tester);

          await _type(tester, 'a');
          expect(_hasFocusIn(_row('Almond')), isTrue);

          await _type(tester, 'a');
          expect(_hasFocusIn(_row('Apricot')), isTrue);

          await _type(tester, 'a');
          expect(_hasFocusIn(_row('Apple')), isTrue);
        });

        testWidgets('letters typed in quick succession match as a prefix, and '
            'a pause starts a new one', (tester) async {
          await openKeyRows(tester);
          await _type(tester, 'a');
          expect(_hasFocusIn(_row('Almond')), isTrue);

          await _type(tester, 'p');
          expect(_hasFocusIn(_row('Apricot')), isTrue);

          await tester.pump(menuTypeAheadReset);
          await _type(tester, 'a');
          expect(_hasFocusIn(_row('Apple')), isTrue);
        });

        testWidgets('Space after a typed letter presses the focused row', (
          tester,
        ) async {
          if (platform != null) _platform(platform);
          await tester.pumpWidget(
            _app(pressed: pressed, controller: controller),
          );
          await _openByTap(tester);

          await _type(tester, 'p');
          expect(_hasFocusIn(_row('Paste')), isTrue);
          await tester.sendKeyEvent(LogicalKeyboardKey.space, character: ' ');
          await tester.pumpAndSettle();

          expect(pressed, ['Paste']);
          expect(controller.isOpen, isFalse);
        });

        testWidgets('a letter held with Ctrl moves nothing', (tester) async {
          await openKeyRows(tester);

          await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
          await tester.sendKeyEvent(LogicalKeyboardKey.keyC, character: 'c');
          await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
          await tester.pumpAndSettle();

          expect(_hasFocusIn(_row('Apple')), isTrue);
        });
      },
    );
  }

  for (final platform in [TargetPlatform.macOS, TargetPlatform.windows]) {
    group('StratumPopupMenu text field row on ${platform.name}', () {
      final field = find.byType(StratumTextInput);

      Future<void> openWithField(WidgetTester tester) async {
        _platform(platform);
        await tester.pumpWidget(
          _app(
            pressed: pressed,
            controller: controller,
            items: const [
              StratumMenuItem.action(label: 'Apple'),
              StratumMenuItem.textField(semanticLabel: 'Search'),
              StratumMenuItem.action(label: 'Cherry'),
            ],
          ),
        );
        await _openByTap(tester);
        await tester.tap(field);
        await tester.pumpAndSettle();
        expect(_hasFocusIn(field), isTrue);
      }

      testWidgets('Down Arrow and Up Arrow move focus from the field to the '
          'row below and above it', (tester) async {
        await openWithField(tester);

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();
        expect(_hasFocusIn(_row('Cherry')), isTrue);

        await tester.tap(field);
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
        await tester.pumpAndSettle();
        expect(_hasFocusIn(_row('Apple')), isTrue);
      });

      testWidgets('Home and End stay with the field', (tester) async {
        await openWithField(tester);

        await tester.sendKeyEvent(LogicalKeyboardKey.home);
        await tester.sendKeyEvent(LogicalKeyboardKey.end);
        await tester.pumpAndSettle();

        expect(_hasFocusIn(field), isTrue);
      });
    });
  }

  group('StratumPopupMenu screen reader', () {
    List<StratumMenuItem> kinds() => [
      const StratumMenuItem.groupHeading(
        'Favorites',
        badge: StratumMenuItemBadge.count(3),
      ),
      const StratumMenuItem.action(
        label: 'Copy',
        badge: StratumMenuItemBadge.count(7),
      ),
      StratumMenuItem.checkbox(label: 'Core', value: true, onChanged: (_) {}),
      StratumMenuItem.radio(label: 'Newest', value: false, onChanged: (_) {}),
      StratumMenuItem.toggle(
        label: 'Dark mode',
        value: true,
        onChanged: (_) {},
      ),
    ];

    testWidgets('screen reader: the trigger reads a button named by its label '
        'that is collapsed, then expanded once the menu opens', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(pressed: pressed, controller: controller));

      expect(
        tester.getSemantics(_trigger),
        isSemantics(
          label: _name,
          isButton: true,
          hasExpandedState: true,
          isExpanded: false,
        ),
      );

      await _openByTap(tester);

      expect(
        tester.getSemantics(_trigger),
        isSemantics(
          label: _name,
          isButton: true,
          hasExpandedState: true,
          isExpanded: true,
        ),
      );
      expect(tester.takeException(), isNull);
      handle.dispose();
    });

    testWidgets('screen reader: the open menu reads as a menu named by the '
        'trigger label, never as a combo box', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(pressed: pressed, controller: controller, items: kinds()),
      );
      await _openByTap(tester);

      final menus = _nodesWithRole(tester, SemanticsRole.menu);
      expect(menus.map((menu) => menu.label), [_name]);
      expect(_nodesWithRole(tester, SemanticsRole.comboBox), isEmpty);
      expect(tester.takeException(), isNull);
      handle.dispose();
    });

    testWidgets('screen reader: each row reads as a menu item, a menu item '
        'checkbox, or a menu item radio with its checked state, and a toggle '
        'row with its on state', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(pressed: pressed, controller: controller, items: kinds()),
      );
      await _openByTap(tester);

      final action = _readNode(tester, 'Copy', role: SemanticsRole.menuItem);
      expect(
        action.getSemanticsData().flagsCollection.isChecked,
        CheckedState.none,
      );
      final checkbox = _readNode(
        tester,
        'Core',
        role: SemanticsRole.menuItemCheckbox,
      );
      expect(
        checkbox.getSemanticsData().flagsCollection.isChecked,
        CheckedState.isTrue,
      );
      final radio = _readNode(
        tester,
        'Newest',
        role: SemanticsRole.menuItemRadio,
      );
      expect(
        radio.getSemanticsData().flagsCollection.isChecked,
        CheckedState.isFalse,
      );
      final toggle = _readNode(
        tester,
        'Dark mode',
        role: SemanticsRole.menuItem,
      );
      expect(
        toggle.getSemanticsData().flagsCollection.isToggled,
        Tristate.isTrue,
      );
      expect(tester.takeException(), isNull);
      handle.dispose();
    });

    testWidgets('screen reader: a disabled row reads as a disabled menu item', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(pressed: pressed, controller: controller));
      await _openByTap(tester);

      final cut = _readNode(tester, 'Cut', role: SemanticsRole.menuItem);

      expect(
        cut.getSemanticsData().flagsCollection.isEnabled,
        Tristate.isFalse,
      );
      handle.dispose();
    });

    testWidgets('screen reader: a row reads its badge count as its value, and '
        'a heading reads its count the same way', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(pressed: pressed, controller: controller, items: kinds()),
      );
      await _openByTap(tester);

      expect(
        _readNode(tester, 'Copy', role: SemanticsRole.menuItem).value,
        '7',
      );
      expect(_readNode(tester, 'Favorites').value, '3');
      handle.dispose();
    });

    testWidgets('screen reader: a run of loading rows reads as one busy node '
        'with the loading label, inside the menu', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          pressed: pressed,
          controller: controller,
          items: const [
            StratumMenuItem.action(label: 'Cut', loading: true),
            StratumMenuItem.action(label: 'Undo', loading: true),
            StratumMenuItem.action(label: 'Paste'),
          ],
        ),
      );
      await tester.tap(_trigger);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      final busy = _nodesWithRole(tester, SemanticsRole.loadingSpinner);
      expect(busy.map((node) => node.label), ['Loading']);
      expect(tester.takeException(), isNull);
      handle.dispose();
    });

    testWidgets('screen reader: a submenu reads as a menu named by its row', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          pressed: pressed,
          controller: controller,
          items: const [
            StratumMenuItem.action(
              label: 'Recent',
              submenu: [StratumMenuItem.action(label: 'Report')],
            ),
          ],
        ),
      );
      await _openByTap(tester);
      await tester.tap(_row('Recent'));
      await tester.pumpAndSettle();

      final menus = _nodesWithRole(tester, SemanticsRole.menu);
      expect(menus.map((menu) => menu.label), containsAll([_name, 'Recent']));
      expect(tester.takeException(), isNull);
      handle.dispose();
    });

    testWidgets('screen reader: a submenu row reads collapsed, then expanded '
        'once the end arrow opens its submenu', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          pressed: pressed,
          controller: controller,
          items: const [
            StratumMenuItem.action(
              label: 'Recent',
              submenu: [StratumMenuItem.action(label: 'Report')],
            ),
            StratumMenuItem.action(label: 'Paste'),
          ],
        ),
      );
      await _openByTap(tester);

      Tristate expanded(String label) => _readNode(
        tester,
        label,
        role: SemanticsRole.menuItem,
      ).getSemanticsData().flagsCollection.isExpanded;

      expect(expanded('Recent'), Tristate.isFalse);
      expect(expanded('Paste'), Tristate.none);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();

      expect(expanded('Recent'), Tristate.isTrue);
      expect(tester.takeException(), isNull);
      handle.dispose();
    });

    testWidgets('screen reader: a menu of slot rows with no press and no name '
        'takes no menu role and opens with no semantics error', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          pressed: pressed,
          controller: controller,
          items: const [
            StratumMenuItem.slot(child: SizedBox(width: 40, height: 20)),
          ],
        ),
      );

      await _openByTap(tester);

      expect(_nodesWithRole(tester, SemanticsRole.menu), isEmpty);
      expect(tester.takeException(), isNull);
      handle.dispose();
    });

    testWidgets('screen reader: a menu with nothing to read opens with no '
        'semantics error', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          pressed: pressed,
          controller: controller,
          items: const [StratumMenuItem.divider()],
        ),
      );

      await _openByTap(tester);

      expect(controller.isOpen, isTrue);
      expect(tester.takeException(), isNull);
      handle.dispose();
    });
  });

  group('StratumPopupMenu accessibility gate', () {
    List<StratumMenuItem> rows() => [
      StratumMenuItem.action(label: 'Copy', onPressed: () => pressed.add('C')),
      StratumMenuItem.checkbox(label: 'Core', value: true, onChanged: (_) {}),
      StratumMenuItem.radio(label: 'Newest', value: false, onChanged: (_) {}),
      const StratumMenuItem.action(
        label: 'Delete',
        lead: StratumIconContent.icon(PhosphorIconsRegular.trash),
        isDestructive: true,
      ),
    ];

    Future<void> open(
      WidgetTester tester, {
      StratumHighContrastMode highContrast = StratumHighContrastMode.system,
    }) async {
      await tester.pumpWidget(
        _app(
          pressed: pressed,
          controller: controller,
          items: rows(),
          highContrast: highContrast,
        ),
      );
      await _openByTap(tester);
    }

    testWidgets('contrast and labels: the open menu passes the text contrast '
        'and labeled tap target guidelines', (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester);

      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('keyboard and focus: Tab reaches the trigger, opening focuses '
        'the first row, and only that row draws the focus ring', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(pressed: pressed, controller: controller, items: rows()),
      );
      await _focusTrigger(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      Color ring(String label) {
        late Color color;
        expect(
          tester.renderObject(
            find
                .descendant(
                  of: _row(label),
                  matching: find.byType(StratumFocusBorder),
                )
                .first,
          ),
          paints..everything((method, arguments) {
            if (method == #drawDRRect) {
              color = arguments.whereType<Paint>().single.color;
            }
            return true;
          }),
        );
        return color;
      }

      expect(_hasFocusIn(_row('Copy')), isTrue);
      expect(ring('Copy'), isNot(isSameColorAs(ring('Core'))));
    });

    for (final (name, mode, contrast) in [
      ('light', ThemeMode.light, StratumHighContrastMode.off),
      ('dark', ThemeMode.dark, StratumHighContrastMode.off),
      ('high contrast light', ThemeMode.light, StratumHighContrastMode.on),
      ('high contrast dark', ThemeMode.dark, StratumHighContrastMode.on),
    ]) {
      testWidgets('contrast in every theme: the open menu passes the text '
          'contrast guideline in the $name theme', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _app(
            pressed: pressed,
            controller: controller,
            items: rows(),
            themeMode: mode,
            highContrast: contrast,
          ),
        );
        await _openByTap(tester);

        await expectLater(tester, meetsGuideline(textContrastGuideline));
        handle.dispose();
      });
    }

    testWidgets('text scale: the open menu renders at twice the text size '
        'with no overflow', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      _view(tester, const Size(800, 1600));
      await open(tester);

      expect(tester.takeException(), isNull);
    });

    for (final (platform, guideline) in [
      (TargetPlatform.iOS, iOSTapTargetGuideline),
      (TargetPlatform.android, androidTapTargetGuideline),
    ]) {
      testWidgets('target size: every row meets the ${platform.name} tap '
          'target guideline', (tester) async {
        _platform(platform);
        final handle = tester.ensureSemantics();
        await open(tester);

        await expectLater(tester, meetsGuideline(guideline));
        handle.dispose();
      });
    }

    testWidgets('color-only meaning: a destructive row keeps its verb label '
        'and icon under high contrast', (tester) async {
      await open(tester, highContrast: StratumHighContrastMode.on);

      expect(find.text('Delete'), findsOneWidget);
      expect(
        find.descendant(
          of: _row('Delete'),
          matching: find.byIcon(PhosphorIconsRegular.trash),
        ),
        findsOneWidget,
      );
    });

    testWidgets('pointer and drag: a single tap opens the menu and a single '
        'tap on a row presses it, with no drag', (tester) async {
      await tester.pumpWidget(
        _app(pressed: pressed, controller: controller, items: rows()),
      );
      await _openByTap(tester);

      await tester.tap(_row('Copy'));
      await tester.pumpAndSettle();

      expect(pressed, ['C']);
      expect(controller.isOpen, isFalse);
    });

    testWidgets('mouse cursor: an enabled row shows the cursor a plain tap '
        'surface shows, a disabled row none of its own', (tester) async {
      final plain = await plainInkWellCursor(tester, themedHost);
      await tester.pumpWidget(
        withCursorSentinel(
          _app(
            pressed: pressed,
            controller: controller,
            items: _items(pressed),
          ),
        ),
      );
      await _openByTap(tester);

      expect(await cursorAt(tester, tester.getCenter(_row('Copy'))), plain);
      expect(
        await cursorAt(tester, tester.getCenter(_row('Cut'))),
        sentinelCursor,
      );
    });

    testWidgets('mouse cursor: a trigger with no cursor of its own shows the '
        "enabled tap cursor, a disabled trigger none, and a trigger child's "
        'own cursor wins', (tester) async {
      Future<MouseCursor> overTrigger({
        bool disabled = false,
        Widget? trigger,
      }) async {
        await tester.pumpWidget(
          _app(
            pressed: pressed,
            controller: controller,
            disabled: disabled,
            trigger: trigger,
            underCursorSentinel: true,
          ),
        );
        return cursorAt(tester, tester.getCenter(_trigger));
      }

      const bare = Focus(
        key: _triggerKey,
        child: SizedBox.square(dimension: 48),
      );

      expect(await overTrigger(trigger: bare), enabledTapCursor);
      expect(await overTrigger(disabled: true, trigger: bare), sentinelCursor);
      expect(
        await overTrigger(
          trigger: const MouseRegion(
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
          pressed: pressed,
          controller: controller,
          trigger: const Focus(
            key: _triggerKey,
            child: SizedBox.square(dimension: 48),
          ),
          behindTrigger: const MouseRegion(key: behindKey),
        ),
      );
      final hit = tester
          .hitTestOnBinding(tester.getCenter(_trigger))
          .path
          .map((entry) => entry.target);

      expect(hit, contains(tester.renderObject(find.byKey(behindKey))));
    });

    testWidgets('theme look: the menu surface fill differs between the light '
        'and dark themes', (tester) async {
      await tester.pumpWidget(_app(pressed: pressed, controller: controller));
      await _openByTap(tester);
      final light = _surfaceStyle(tester).backgroundColor;
      controller.close();
      await tester.pumpAndSettle();

      await tester.pumpWidget(
        _app(
          pressed: pressed,
          controller: controller,
          themeMode: ThemeMode.dark,
        ),
      );
      await _openByTap(tester);

      expect(_surfaceStyle(tester).backgroundColor, isNot(light));
    });
  });

  group('StratumPopupMenu inside a scrolling page', () {
    for (final (name, count) in [('overflows', 40), ('fits', 3)]) {
      testWidgets(
        'keyboard and focus: Page Down in an open menu that $name scrolls the '
        'menu at most, never the page',
        (tester) async {
          final page = ScrollController();
          final controller = StratumOverlayController();
          addTearDown(page.dispose);
          addTearDown(controller.dispose);
          await tester.pumpWidget(
            WidgetsApp(
              color: const Color(0xFF000000),
              pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
                settings: settings,
                pageBuilder: (context, _, _) => builder(context),
              ),
              home: StratumThemeApplication(
                themes: defaultThemeSet,
                themeMode: ThemeMode.light,
                child: listOf(
                  controller: page,
                  children: [
                    const SizedBox(height: 400),
                    Align(
                      alignment: Alignment.topLeft,
                      child: StratumPopupMenu(
                        triggerLabel: _name,
                        controller: controller,
                        items: [
                          for (var i = 0; i < count; i++)
                            StratumMenuItem.action(
                              label: 'Row $i',
                              onPressed: () {},
                            ),
                        ],
                        child: _glyph(),
                      ),
                    ),
                    const SizedBox(height: 3000),
                  ],
                ),
              ),
            ),
          );
          page.jumpTo(200);
          await tester.pumpAndSettle();
          controller.open();
          await tester.pumpAndSettle();
          final menu = tester
              .state<ScrollableState>(
                find.descendant(
                  of: find.byType(MenuList),
                  matching: find.byType(Scrollable),
                ),
              )
              .position;

          await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
          await tester.pumpAndSettle();
          expect(menu.pixels, count > 3 ? greaterThan(0) : 0);
          expect(page.offset, 200);

          menu.jumpTo(menu.maxScrollExtent);
          await tester.pumpAndSettle();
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

  group('the tooltip of the button that opens it', () {
    /// A resting mouse on a named button, which then presses it.
    Future<TestGesture> pressByRestingMouse(
      WidgetTester tester,
      StratumOverlayController controller, {
      required bool bySemantics,
    }) async {
      await tester.pumpWidget(
        _app(
          pressed: [],
          controller: controller,
          trigger: StratumIconButton(
            key: _triggerKey,
            semanticLabel: _name,
            icon: Icons.edit,
            onPressed: () {},
          ),
        ),
      );
      final at = tester.getCenter(_trigger);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: const Offset(600, 500));
      addTearDown(mouse.removePointer);
      await mouse.moveTo(at);
      await tester.pump(const Duration(milliseconds: 300));
      if (bySemantics) {
        // As the web sends a press while its semantics are on.
        tester.semantics.tap(find.semantics.byLabel(_name));
      } else {
        await mouse.down(at);
        await tester.pump(const Duration(milliseconds: 80));
        await mouse.up();
      }
      await tester.pump();
      return mouse;
    }

    for (final (name, bySemantics) in [
      ('a semantics tap', true),
      ('a real pointer', false),
    ]) {
      testWidgets('does not open over the menu after $name', (tester) async {
        final semantics = tester.ensureSemantics();
        final controller = StratumOverlayController();
        addTearDown(controller.dispose);

        await pressByRestingMouse(tester, controller, bySemantics: bySemantics);
        await tester.pump(const Duration(seconds: 1));

        expect(controller.isOpen, isTrue);
        expect(OverlayRegistry.instance.isSkipWindowOpen, isFalse);
        semantics.dispose();
      });
    }

    /// A mouse that has rested on [target] for less than the hover delay.
    Future<TestGesture> rest(WidgetTester tester, Finder target) async {
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: const Offset(600, 500));
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(target));
      await tester.pump(const Duration(milliseconds: 300));
      return mouse;
    }

    for (final (name, insideTooltip) in [
      ('of the button', false),
      ('around the menu', true),
    ]) {
      testWidgets('that waits $name is dropped as code opens the menu', (
        tester,
      ) async {
        final controller = StratumOverlayController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          _app(
            pressed: [],
            controller: controller,
            insideTooltip: insideTooltip,
            trigger: insideTooltip
                ? null
                : StratumIconButton(
                    key: _triggerKey,
                    semanticLabel: _name,
                    icon: Icons.edit,
                    onPressed: () {},
                  ),
          ),
        );
        await rest(tester, _trigger);
        controller.open();
        await tester.pump(const Duration(seconds: 1));

        expect(controller.isOpen, isTrue);
        expect(find.byType(StratumSimpleTooltip), findsNothing);
      });
    }

    testWidgets('comes back on a new hover once the menu closed', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      final mouse = await pressByRestingMouse(
        tester,
        controller,
        bySemantics: true,
      );
      await tester.pump(const Duration(seconds: 1));
      await mouse.moveTo(const Offset(600, 500));
      // A press outside gives no focus back, which would show the name.
      await tester.tapAt(const Offset(600, 500));
      await tester.pumpAndSettle(const Duration(seconds: 1));
      expect(controller.isOpen, isFalse);
      expect(find.byType(StratumSimpleTooltip), findsNothing);

      await mouse.moveTo(tester.getCenter(_trigger));
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(StratumSimpleTooltip), findsOneWidget);
      semantics.dispose();
    });

    Widget page(Widget child) => MaterialApp(
      home: StratumThemeApplication(
        themes: defaultThemeSet,
        themeMode: ThemeMode.light,
        child: Align(alignment: Alignment.topLeft, child: child),
      ),
    );

    Widget button(String name) => StratumIconButton(
      semanticLabel: name,
      icon: Icons.edit,
      onPressed: () {},
    );

    Finder shown(String name) => find.descendant(
      of: find.byType(StratumSimpleTooltip),
      matching: find.text(name),
    );

    testWidgets("of a button inside an open popover's trigger still opens", (
      tester,
    ) async {
      final popover = StratumOverlayController();
      addTearDown(popover.dispose);
      await tester.pumpWidget(
        page(
          StratumPopoverContainer(
            controller: popover,
            triggerLabel: 'Card',
            popover: const StratumPopover(title: 'About'),
            child: button('More'),
          ),
        ),
      );
      popover.open();
      await tester.pumpAndSettle();

      await rest(tester, find.byType(StratumIconButton));
      await tester.pump(const Duration(seconds: 1));

      expect(popover.isOpen, isTrue);
      expect(shown('More'), findsOneWidget);
    });

    testWidgets('around a toolbar still opens beside an open menu in it', (
      tester,
    ) async {
      final menu = StratumOverlayController();
      addTearDown(menu.dispose);
      await tester.pumpWidget(
        page(
          StratumSimpleTooltipContainer(
            triggerLabel: 'Toolbar',
            text: 'Text tools',
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                StratumPopupMenu(
                  triggerLabel: _name,
                  items: _items([]),
                  controller: menu,
                  child: _glyph(),
                ),
                const SizedBox(width: 400, height: 48, key: _afterKey),
              ],
            ),
          ),
        ),
      );
      menu.open();
      await tester.pumpAndSettle();

      await rest(tester, find.byKey(_afterKey));
      await tester.pump(const Duration(seconds: 1));

      expect(menu.isOpen, isTrue);
      expect(shown('Text tools'), findsOneWidget);
    });

    testWidgets('that waits stays for a panel that keeps the name, as the '
        'volume slider does', (tester) async {
      final panel = StratumOverlayController();
      addTearDown(panel.dispose);
      await tester.pumpWidget(
        page(
          AnchoredOverlay(
            controller: panel,
            kind: OverlayKind.popover,
            side: StratumOverlaySide.end,
            keepsTriggerTooltip: true,
            overlayBuilder: (context, side, arrowOffset) =>
                const SizedBox.square(dimension: 40),
            child: button('Mute'),
          ),
        ),
      );
      await rest(tester, find.byType(StratumIconButton));
      panel.open();
      await tester.pump(const Duration(seconds: 1));

      expect(panel.isOpen, isTrue);
      expect(shown('Mute'), findsOneWidget);
    });

    testWidgets('that waits is not dropped by another tooltip that opens', (
      tester,
    ) async {
      final other = StratumOverlayController();
      addTearDown(other.dispose);
      await tester.pumpWidget(
        page(
          Row(
            children: [
              button('Waits'),
              StratumSimpleTooltipContainer(
                controller: other,
                triggerLabel: 'Other',
                text: 'Other hint',
                child: _glyph(),
              ),
            ],
          ),
        ),
      );
      await rest(tester, find.byType(StratumIconButton));
      other.open();
      await tester.pump(const Duration(seconds: 1));

      expect(shown('Waits'), findsOneWidget);
    });
  });
}
