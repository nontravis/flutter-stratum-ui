import 'package:flutter/gestures.dart'
    show PointerDeviceKind, PointerScrollEvent;
import 'package:flutter/semantics.dart'
    show SemanticsNode, SemanticsProperties, SemanticsRole;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_item_row.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_list.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/point_menu_controller.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/popup_menu.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _holderKey = Key('holder');
const _label = 'Message actions';
const _window = Size(800, 600);

Finder _row(String label) => find.widgetWithText(MenuItemRow, label);

Finder get _surface => find.byType(MenuList);

List<StratumMenuItem> _rows(List<String> pressed) => [
  const StratumMenuItem.action(label: 'Cut', disabled: true),
  StratumMenuItem.action(label: 'Copy', onPressed: () => pressed.add('Copy')),
  StratumMenuItem.action(label: 'Paste', onPressed: () => pressed.add('Paste')),
];

/// A focusable widget that holds focus before the menu opens, and the menu
/// beside it with no trigger of its own.
Widget _app({
  required StratumPointMenuController controller,
  required List<String> pressed,
  EdgeInsets overlayInset = EdgeInsets.zero,
  TextDirection direction = TextDirection.ltr,
  List<StratumMenuItem>? items,
}) => WidgetsApp(
  color: const Color(0xFF000000),
  builder: (context, child) => Padding(padding: overlayInset, child: child),
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  home: StratumThemeApplication(
    themes: defaultThemeSet,
    themeMode: ThemeMode.light,
    child: Directionality(
      textDirection: direction,
      child: Stack(
        children: [
          Positioned(
            left: 20,
            top: 20,
            child: StratumInkWell(
              key: _holderKey,
              onTap: () {},
              semantics: const SemanticsProperties(label: 'Holder'),
              child: const SizedBox.square(dimension: 48),
            ),
          ),
          StratumPopupMenu.atPoint(
            label: _label,
            items: items ?? _rows(pressed),
            controller: controller,
          ),
        ],
      ),
    ),
  ),
);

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

void _view(WidgetTester tester) {
  tester.view.physicalSize = _window;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> _openAt(
  WidgetTester tester,
  StratumPointMenuController controller,
  Offset point,
) async {
  controller.openAt(point);
  await tester.pumpAndSettle();
}

/// Focuses the holder, as the widget that held focus before the menu opened.
Future<void> _focusHolder(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  await tester.pumpAndSettle();
  expect(_hasFocusIn(find.byKey(_holderKey)), isTrue);
}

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

void main() {
  late StratumPointMenuController controller;
  late List<String> pressed;

  setUp(() {
    controller = StratumPointMenuController();
    pressed = [];
    addTearDown(controller.dispose);
  });

  group('StratumPopupMenu.atPoint placement', () {
    testWidgets('opens below the point when there is room, with no trigger '
        'on screen', (tester) async {
      _view(tester);
      await tester.pumpWidget(_app(controller: controller, pressed: pressed));
      expect(_surface, findsNothing);

      await _openAt(tester, controller, const Offset(400, 200));

      final rect = tester.getRect(_surface);
      expect(rect.topLeft, const Offset(400, 200));
    });

    testWidgets('on a phone-sized window it opens anchored at the point, '
        'with no sheet', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_app(controller: controller, pressed: pressed));

      await _openAt(tester, controller, const Offset(100, 200));

      expect(find.byType(ModalLayout), findsNothing);
      expect(tester.getRect(_surface).topLeft, const Offset(100, 200));
    });

    testWidgets('on a phone-sized window a submenu row keeps it anchored at '
        'the point, with no sheet', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app(
          controller: controller,
          pressed: pressed,
          items: const [
            StratumMenuItem.action(
              label: 'Share',
              submenu: [StratumMenuItem.action(label: 'Email')],
            ),
          ],
        ),
      );

      await _openAt(tester, controller, const Offset(100, 200));

      expect(find.byType(ModalLayout), findsNothing);
      expect(tester.getRect(_surface).topLeft, const Offset(100, 200));
    });

    testWidgets('puts the top-right corner at the point in a right-to-left '
        'layout', (tester) async {
      _view(tester);
      await tester.pumpWidget(
        _app(
          controller: controller,
          pressed: pressed,
          direction: TextDirection.rtl,
        ),
      );

      await _openAt(tester, controller, const Offset(500, 200));

      expect(tester.getRect(_surface).topRight, const Offset(500, 200));
    });

    testWidgets('puts the top-left corner at the point when the overlay '
        'sits inside the window', (tester) async {
      _view(tester);
      await tester.pumpWidget(
        _app(
          controller: controller,
          pressed: pressed,
          overlayInset: const EdgeInsets.only(left: 30, top: 50),
        ),
      );

      await _openAt(tester, controller, const Offset(400, 200));

      expect(tester.getRect(_surface).topLeft, const Offset(400, 200));
    });

    testWidgets('opens above the point when the room below is short', (
      tester,
    ) async {
      _view(tester);
      await tester.pumpWidget(_app(controller: controller, pressed: pressed));

      await _openAt(tester, controller, const Offset(400, 570));

      final rect = tester.getRect(_surface);
      expect(rect.bottomLeft, const Offset(400, 570));
    });

    for (final (edge, point, expected) in [
      ('left', const Offset(2, 200), const Offset(8, 200)),
      ('right', const Offset(798, 200), null),
      ('top', const Offset(400, 2), const Offset(400, 2)),
    ]) {
      testWidgets('keeps the menu inside the window at the $edge edge', (
        tester,
      ) async {
        _view(tester);
        await tester.pumpWidget(_app(controller: controller, pressed: pressed));

        await _openAt(tester, controller, point);

        final rect = tester.getRect(_surface);
        if (expected != null) expect(rect.topLeft, expected);
        expect(rect.right, edge == 'right' ? 792 : lessThanOrEqualTo(792));
        expect(rect.top, point.dy);
      });
    }

    testWidgets('opens at the point it is given each time', (tester) async {
      _view(tester);
      await tester.pumpWidget(_app(controller: controller, pressed: pressed));

      await _openAt(tester, controller, const Offset(300, 100));
      expect(tester.getRect(_surface).top, 100);
      controller.close();
      await tester.pumpAndSettle();

      await _openAt(tester, controller, const Offset(500, 250));
      expect(tester.getRect(_surface).top, 250);
    });
  });

  group('StratumPopupMenu.atPoint reopened during the close fade', () {
    testWidgets('opens at the new point and returns focus to the widget that '
        'held it', (tester) async {
      _view(tester);
      await tester.pumpWidget(_app(controller: controller, pressed: pressed));
      await _focusHolder(tester);
      await _openAt(tester, controller, const Offset(300, 100));

      controller.close();
      await tester.pump(const Duration(milliseconds: 10));
      controller.openAt(const Offset(500, 250));
      await tester.pumpAndSettle();

      expect(tester.getRect(_surface).top, 250);
      expect(_hasFocusIn(_row('Copy')), isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(_hasFocusIn(find.byKey(_holderKey)), isTrue);
    });
  });

  group('StratumPopupMenu.atPoint focus and closing', () {
    testWidgets('moves focus to the first enabled row, past a disabled one', (
      tester,
    ) async {
      _view(tester);
      await tester.pumpWidget(_app(controller: controller, pressed: pressed));

      await _openAt(tester, controller, const Offset(400, 200));

      expect(_hasFocusIn(_row('Copy')), isTrue);
      expect(_hasFocusIn(_row('Cut')), isFalse);
    });

    testWidgets('Esc closes with no callback and returns focus to the widget '
        'that held it', (tester) async {
      _view(tester);
      await tester.pumpWidget(_app(controller: controller, pressed: pressed));
      await _focusHolder(tester);
      await _openAt(tester, controller, const Offset(400, 200));
      expect(_hasFocusIn(_row('Copy')), isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(controller.isOpen, isFalse);
      expect(_surface, findsNothing);
      expect(_hasFocusIn(find.byKey(_holderKey)), isTrue);
      expect(pressed, isEmpty);
    });

    testWidgets('an outside tap closes with no callback and returns focus to '
        'the widget that held it', (tester) async {
      _view(tester);
      await tester.pumpWidget(_app(controller: controller, pressed: pressed));
      await _focusHolder(tester);
      await _openAt(tester, controller, const Offset(400, 200));

      await tester.tapAt(const Offset(700, 500));
      await tester.pumpAndSettle();

      expect(controller.isOpen, isFalse);
      expect(_hasFocusIn(find.byKey(_holderKey)), isTrue);
      expect(pressed, isEmpty);
    });

    testWidgets('Tab closes with no callback and returns focus to the widget '
        'that held it', (tester) async {
      _view(tester);
      await tester.pumpWidget(_app(controller: controller, pressed: pressed));
      await _focusHolder(tester);
      await _openAt(tester, controller, const Offset(400, 200));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      expect(controller.isOpen, isFalse);
      expect(_hasFocusIn(find.byKey(_holderKey)), isTrue);
      expect(pressed, isEmpty);
    });

    testWidgets('Shift+Tab closes with no callback and returns focus to the '
        'widget that held it', (tester) async {
      _view(tester);
      await tester.pumpWidget(_app(controller: controller, pressed: pressed));
      await _focusHolder(tester);
      await _openAt(tester, controller, const Offset(400, 200));

      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pumpAndSettle();

      expect(controller.isOpen, isFalse);
      expect(_hasFocusIn(find.byKey(_holderKey)), isTrue);
      expect(pressed, isEmpty);
    });

    testWidgets('a pressed row runs its callback, closes the menu, and '
        'returns focus to the widget that held it', (tester) async {
      _view(tester);
      await tester.pumpWidget(_app(controller: controller, pressed: pressed));
      await _focusHolder(tester);
      await _openAt(tester, controller, const Offset(400, 200));

      await tester.tap(_row('Paste'));
      await tester.pumpAndSettle();

      expect(pressed, ['Paste']);
      expect(controller.isOpen, isFalse);
      expect(_hasFocusIn(find.byKey(_holderKey)), isTrue);
    });

    testWidgets('a route pushed over the menu closes it with no callback', (
      tester,
    ) async {
      _view(tester);
      await tester.pumpWidget(_app(controller: controller, pressed: pressed));
      await _openAt(tester, controller, const Offset(400, 200));

      Navigator.of(tester.element(find.byKey(_holderKey))).push<void>(
        PageRouteBuilder<void>(
          pageBuilder: (context, _, _) => const SizedBox.expand(),
        ),
      );
      await tester.pumpAndSettle();

      expect(controller.isOpen, isFalse);
      expect(pressed, isEmpty);
    });
  });

  group('StratumPopupMenu.atPoint screen reader', () {
    testWidgets('screen reader: the menu reads as a menu named by the label '
        'its caller gives, with no trigger node', (tester) async {
      _view(tester);
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(controller: controller, pressed: pressed));
      await _openAt(tester, controller, const Offset(400, 200));

      final menus = _nodesWithRole(tester, SemanticsRole.menu);
      expect(menus.map((menu) => menu.label), [_label]);
      expect(
        find.bySemanticsLabel(_label),
        findsOneWidget,
        reason: 'only the menu carries the name; no trigger repeats it',
      );
      expect(tester.takeException(), isNull);
      handle.dispose();
    });
  });

  group('StratumPopupMenu.atPoint under a still pointer', () {
    Future<TestGesture> mouseAt(WidgetTester tester, Offset at) async {
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: at);
      addTearDown(mouse.removePointer);
      return mouse;
    }

    Future<void> rest(WidgetTester tester) async {
      await tester.pump(menuHoverRest);
      await tester.pumpAndSettle();
    }

    testWidgets('keyboard and focus: a menu that opens under the pointer keeps '
        'focus on its first row until the pointer moves, which then opens the '
        'submenu it rests on', (tester) async {
      _view(tester);
      await tester.pumpWidget(
        _app(
          controller: controller,
          pressed: pressed,
          items: const [
            StratumMenuItem.action(label: 'Copy'),
            StratumMenuItem.action(
              label: 'Share',
              submenu: [StratumMenuItem.action(label: 'Email')],
            ),
          ],
        ),
      );
      const point = Offset(300, 200);
      await _openAt(tester, controller, point);
      final share = tester.getCenter(_row('Share'));
      controller.close();
      await tester.pumpAndSettle();
      final mouse = await mouseAt(tester, share);

      await _openAt(tester, controller, point);
      await rest(tester);

      expect(_hasFocusIn(_row('Copy')), isTrue);
      expect(_surface, findsOneWidget);

      await mouse.moveBy(const Offset(1, 0));
      await rest(tester);

      expect(_hasFocusIn(_row('Share')), isTrue);
      expect(_surface, findsNWidgets(2));
      expect(_row('Email'), findsOneWidget);
    });

    testWidgets('keyboard and focus: a list that scrolls under the pointer '
        'leaves focus on its row until the pointer moves', (tester) async {
      _view(tester);
      await tester.pumpWidget(
        _app(
          controller: controller,
          pressed: pressed,
          items: [
            for (var i = 10; i < 50; i++)
              StratumMenuItem.action(label: 'Row $i'),
          ],
        ),
      );
      await _openAt(tester, controller, const Offset(300, 20));
      final mouse = await mouseAt(tester, Offset.zero);
      final at = tester.getCenter(_row('Row 13'));
      await mouse.moveTo(at);
      await rest(tester);
      expect(_hasFocusIn(_row('Row 13')), isTrue);
      final rowHeight = tester.getSize(_row('Row 13')).height;

      await tester.sendEventToBinding(
        PointerScrollEvent(
          position: at,
          kind: PointerDeviceKind.mouse,
          scrollDelta: Offset(0, 2 * rowHeight),
        ),
      );
      await tester.pumpAndSettle();
      await rest(tester);

      expect(tester.getCenter(_row('Row 15')), at);
      expect(_hasFocusIn(_row('Row 13')), isTrue);

      await mouse.moveBy(const Offset(1, 0));
      await rest(tester);

      expect(_hasFocusIn(_row('Row 15')), isTrue);
    });
  });

  group('StratumPopupMenu.atPoint misuse', () {
    test('opening a point controller before any point asserts', () {
      expect(controller.open, throwsAssertionError);
    });

    test('the trigger constructor refuses a point controller', () {
      expect(
        () => StratumPopupMenu(
          triggerLabel: _label,
          items: const [],
          controller: controller,
          child: const SizedBox(),
        ),
        throwsAssertionError,
      );
    });
  });
}
