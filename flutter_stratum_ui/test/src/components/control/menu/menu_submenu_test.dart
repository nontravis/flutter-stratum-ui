import 'dart:math' as math;

import 'package:flutter/foundation.dart'
    show TargetPlatform, debugDefaultTargetPlatformOverride;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_item_row.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_list.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/popup_menu.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _triggerKey = Key('trigger');

Finder _row(String label) => find.widgetWithText(MenuItemRow, label);

List<StratumMenuItem> _items(List<String> pressed) => [
  const StratumMenuItem.action(label: 'Cut'),
  StratumMenuItem.action(
    label: 'Share',
    submenu: [
      StratumMenuItem.action(
        label: 'Mail',
        onPressed: () => pressed.add('Mail'),
      ),
      const StratumMenuItem.action(label: 'Chat'),
      StratumMenuItem.checkbox(
        label: 'Pin',
        value: false,
        onChanged: (value) => pressed.add('Pin'),
      ),
      const StratumMenuItem.textField(semanticLabel: 'Find'),
    ],
  ),
  const StratumMenuItem.action(label: 'Paste'),
];

Widget _app({
  required List<String> pressed,
  required StratumOverlayController controller,
  TextDirection textDirection = TextDirection.ltr,
  WidgetSize? size,
}) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  home: StratumThemeApplication(
    themes: defaultThemeSet,
    themeMode: ThemeMode.light,
    child: Directionality(
      textDirection: textDirection,
      child: Align(
        alignment: AlignmentDirectional.topStart,
        child: StratumPopupMenu(
          triggerLabel: 'Edit',
          items: _items(pressed),
          controller: controller,
          size: size,
          child: StratumInkWell(
            key: _triggerKey,
            onTap: () {},
            child: const SizedBox.square(dimension: 48),
          ),
        ),
      ),
    ),
  ),
);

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

/// Opens the menu; focus lands on its first row, 'Cut'.
Future<void> _openMenu(WidgetTester tester) async {
  await tester.tap(find.byKey(_triggerKey));
  await tester.pumpAndSettle();
}

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

/// Opens the menu and moves focus down to the 'Share' row.
Future<void> _focusShare(WidgetTester tester) async {
  await _openMenu(tester);
  await _key(tester, LogicalKeyboardKey.arrowDown);
  expect(_hasFocusIn(_row('Share')), isTrue);
}

/// Moves the one test mouse onto [label]'s row and rests it there.
Future<void> _hover(
  WidgetTester tester,
  TestGesture mouse,
  String label,
) async {
  await mouse.moveTo(tester.getCenter(_row(label)));
  await tester.pump(menuSubmenuOpenDelay);
  await tester.pumpAndSettle();
}

Future<TestGesture> _mouse(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  return mouse;
}

void _platform(TargetPlatform platform) {
  debugDefaultTargetPlatformOverride = platform;
  addTearDown(() => debugDefaultTargetPlatformOverride = null);
}

int get _openMenus => find.byType(MenuList).evaluate().length;

/// The angle the submenu caret is drawn at, clockwise from pointing down.
double _caretAngle(WidgetTester tester) {
  final caret = find.descendant(
    of: _row('Share'),
    matching: find.byWidgetPredicate(
      (widget) =>
          widget is CustomPaint && widget.foregroundPainter is CaretPainter,
    ),
  );
  final paint = tester.widget<CustomPaint>(caret);
  return (paint.foregroundPainter! as CaretPainter).angle;
}

void main() {
  late StratumOverlayController controller;
  late List<String> pressed;

  setUp(() {
    controller = StratumOverlayController();
    pressed = [];
    addTearDown(controller.dispose);
  });

  for (final platform in [TargetPlatform.android, TargetPlatform.macOS]) {
    group('a submenu row on $platform', () {
      testWidgets('hovering opens the submenu beside the row and leaves '
          'the parent menu open with no press run', (tester) async {
        _platform(platform);
        await tester.pumpWidget(_app(pressed: pressed, controller: controller));
        await _openMenu(tester);

        await _hover(tester, await _mouse(tester), 'Share');

        expect(_openMenus, 2);
        expect(_row('Mail'), findsOneWidget);
        expect(
          tester.getTopLeft(_row('Mail')).dx,
          greaterThanOrEqualTo(tester.getTopRight(_row('Share')).dx),
        );
        expect(pressed, isEmpty);
        expect(controller.isOpen, isTrue);
      });

      testWidgets('a tap opens the submenu with focus on its first row and '
          'keeps the parent menu open', (tester) async {
        _platform(platform);
        await tester.pumpWidget(_app(pressed: pressed, controller: controller));
        await _openMenu(tester);

        await tester.tap(_row('Share'));
        await tester.pumpAndSettle();

        expect(_openMenus, 2);
        expect(_hasFocusIn(_row('Mail')), isTrue);
        expect(controller.isOpen, isTrue);
      });

      testWidgets('Right Arrow opens the submenu with focus on its first '
          'row', (tester) async {
        _platform(platform);
        await tester.pumpWidget(_app(pressed: pressed, controller: controller));
        await _focusShare(tester);

        await _key(tester, LogicalKeyboardKey.arrowRight);

        expect(_openMenus, 2);
        expect(_hasFocusIn(_row('Mail')), isTrue);
        expect(pressed, isEmpty);
      });

      testWidgets('Left Arrow closes the submenu and returns focus to its '
          'row', (tester) async {
        _platform(platform);
        await tester.pumpWidget(_app(pressed: pressed, controller: controller));
        await _focusShare(tester);
        await _key(tester, LogicalKeyboardKey.arrowRight);
        expect(_openMenus, 2);
        expect(_hasFocusIn(_row('Mail')), isTrue);

        await _key(tester, LogicalKeyboardKey.arrowLeft);

        expect(_openMenus, 1);
        expect(_hasFocusIn(_row('Share')), isTrue);
        expect(controller.isOpen, isTrue);
      });

      testWidgets('Esc with a submenu open closes only the submenu and '
          'returns focus to its row, then closes the parent', (tester) async {
        _platform(platform);
        await tester.pumpWidget(_app(pressed: pressed, controller: controller));
        await _focusShare(tester);
        await _key(tester, LogicalKeyboardKey.arrowRight);

        await _key(tester, LogicalKeyboardKey.escape);

        expect(_openMenus, 1);
        expect(controller.isOpen, isTrue);
        expect(_hasFocusIn(_row('Share')), isTrue);

        await _key(tester, LogicalKeyboardKey.escape);

        expect(controller.isOpen, isFalse);
      });

      testWidgets('pressing a submenu row runs its press and closes both '
          'menus', (tester) async {
        _platform(platform);
        await tester.pumpWidget(_app(pressed: pressed, controller: controller));
        await _openMenu(tester);
        await tester.tap(_row('Share'));
        await tester.pumpAndSettle();

        await tester.tap(_row('Mail'));
        await tester.pumpAndSettle();

        expect(pressed, ['Mail']);
        expect(controller.isOpen, isFalse);
        expect(_openMenus, 0);
      });

      testWidgets('resting the pointer on another row closes the '
          'submenu', (tester) async {
        _platform(platform);
        await tester.pumpWidget(_app(pressed: pressed, controller: controller));
        await _openMenu(tester);
        final mouse = await _mouse(tester);
        await _hover(tester, mouse, 'Share');
        expect(_openMenus, 2);

        await _hover(tester, mouse, 'Paste');

        expect(_openMenus, 1);
        expect(controller.isOpen, isTrue);
      });

      testWidgets('a pointer that leaves the row before the delay opens '
          'nothing', (tester) async {
        _platform(platform);
        await tester.pumpWidget(_app(pressed: pressed, controller: controller));
        await _openMenu(tester);
        final mouse = await _mouse(tester);

        await mouse.moveTo(tester.getCenter(_row('Share')));
        await tester.pump(
          menuSubmenuOpenDelay - const Duration(milliseconds: 50),
        );
        await mouse.moveTo(const Offset(700, 500));
        await tester.pump(menuSubmenuOpenDelay * 2);
        await tester.pumpAndSettle();

        expect(_openMenus, 1);
      });

      testWidgets('a tap on a checkbox row in the submenu keeps both menus '
          'open', (tester) async {
        _platform(platform);
        await tester.pumpWidget(_app(pressed: pressed, controller: controller));
        await _openMenu(tester);
        await tester.tap(_row('Share'));
        await tester.pumpAndSettle();

        await tester.tap(_row('Pin'));
        await tester.pumpAndSettle();

        expect(pressed, ['Pin']);
        expect(_openMenus, 2);
        expect(controller.isOpen, isTrue);
      });

      testWidgets('the start arrow key in a text field row moves its caret '
          'and leaves the submenu open', (tester) async {
        _platform(platform);
        await tester.pumpWidget(_app(pressed: pressed, controller: controller));
        await _openMenu(tester);
        await tester.tap(_row('Share'));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(EditableText));
        await tester.pumpAndSettle();

        await _key(tester, LogicalKeyboardKey.arrowLeft);

        expect(_openMenus, 2);
      });

      testWidgets('under right-to-left text the caret points left and the '
          'submenu opens to the left, and Left Arrow opens it', (tester) async {
        _platform(platform);
        await tester.pumpWidget(
          _app(
            pressed: pressed,
            controller: controller,
            textDirection: TextDirection.rtl,
          ),
        );
        await _focusShare(tester);
        expect(_caretAngle(tester), math.pi / 2);

        await _key(tester, LogicalKeyboardKey.arrowLeft);

        expect(_openMenus, 2);
        expect(
          tester.getTopRight(_row('Mail')).dx,
          lessThanOrEqualTo(tester.getTopLeft(_row('Share')).dx),
        );

        await _key(tester, LogicalKeyboardKey.arrowRight);

        expect(_openMenus, 1);
        expect(_hasFocusIn(_row('Share')), isTrue);
      });
    });
  }

  for (final (size, width) in const [
    (WidgetSize.large, 200.0),
    (WidgetSize.medium, 180.0),
    (WidgetSize.small, 160.0),
  ]) {
    testWidgets('a ${size.name} submenu of narrow rows is '
        '${width.round()} px wide', (tester) async {
      _platform(TargetPlatform.macOS);
      await tester.pumpWidget(
        _app(pressed: pressed, controller: controller, size: size),
      );
      await _focusShare(tester);

      await _key(tester, LogicalKeyboardKey.arrowRight);

      expect(_openMenus, 2);
      expect(tester.getSize(find.byType(MenuList).last).width, width);
    });
  }
}
