import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/foundation.dart'
    show TargetPlatform, debugDefaultTargetPlatformOverride;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_visibility.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_item_row.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/popup_menu.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../../common/fakes/fake_stratum_theme.dart';

const _cities = ['Bangkok', 'Berlin', 'Bern', 'Bogota', 'Boston'];

Widget _app({List<StratumMenuItem>? items}) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  builder: (context, child) => StratumThemeApplication(
    themes: defaultThemeSet,
    themeMode: ThemeMode.light,
    child: Directionality(textDirection: TextDirection.ltr, child: child!),
  ),
  home: Align(
    alignment: Alignment.topCenter,
    child: StratumPopupMenu(
      triggerLabel: 'Open',
      items:
          items ??
          [
            for (final city in _cities)
              StratumMenuItem.action(label: city, onPressed: () {}),
          ],
      child: StratumInkWell(
        onTap: () {},
        child: const SizedBox(width: 120, height: 40, child: Text('Open')),
      ),
    ),
  ),
);

void _desktop(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
  FocusVisibility.resetForTesting();
  addTearDown(() {
    tester.view.reset();
    debugDefaultTargetPlatformOverride = null;
  });
}

Finder get _rows => find.byType(MenuItemRow);

/// The state of the focus ring the row draws; normal when it draws none.
FullWidgetState _ringOf(WidgetTester tester, int index) {
  final ring = find.descendant(
    of: _rows.at(index),
    matching: find.byType(StratumFocusBorder),
  );
  if (ring.evaluate().isEmpty) return FullWidgetState.normal;
  return tester.widget<StratumFocusBorder>(ring.first).state;
}

Future<TestGesture> _openByMouse(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  final at = tester.getCenter(find.text('Open'));
  await mouse.moveTo(at);
  await mouse.down(at);
  await mouse.up();
  await tester.pumpAndSettle();
  return mouse;
}

void main() {
  for (final (name, size) in [
    ('sheet', const Size(390, 844)),
    ('box', const Size(1280, 800)),
  ]) {
    group('popup menu $name hover ring', () {
      testWidgets('a mouse hover on a row after a key press draws no focus '
          'ring', (tester) async {
        _desktop(tester, size);
        await tester.pumpWidget(_app());
        final mouse = await _openByMouse(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();

        await mouse.moveTo(tester.getCenter(_rows.at(3)));
        await tester.pump(const Duration(seconds: 1));
        await tester.pumpAndSettle();

        expect(_ringOf(tester, 3), FullWidgetState.normal);
      });

      testWidgets('an arrow key after a hover draws the focus ring on the '
          'newly focused row', (tester) async {
        _desktop(tester, size);
        await tester.pumpWidget(_app());
        final mouse = await _openByMouse(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();
        await mouse.moveTo(tester.getCenter(_rows.at(3)));
        await tester.pump(const Duration(seconds: 1));
        await tester.pumpAndSettle();

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();

        expect(_ringOf(tester, 4), FullWidgetState.focused);
        expect(_ringOf(tester, 3), FullWidgetState.normal);
      });
    });
  }

  testWidgets('a mouse hover on a submenu row after a key press draws no '
      'focus ring until an arrow key moves focus', (tester) async {
    _desktop(tester, const Size(1280, 800));
    await tester.pumpWidget(
      _app(
        items: const [
          StratumMenuItem.action(label: 'Cut'),
          StratumMenuItem.action(
            label: 'Share',
            submenu: [StratumMenuItem.action(label: 'Mail')],
          ),
          StratumMenuItem.action(label: 'Paste'),
        ],
      ),
    );
    final mouse = await _openByMouse(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();

    await mouse.moveTo(tester.getCenter(find.text('Share')));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(_ringOf(tester, 1), FullWidgetState.normal);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(_ringOf(tester, 2), FullWidgetState.focused);
  });

  testWidgets('a key that moves no focus leaves a hovered row without a '
      'ring', (tester) async {
    _desktop(tester, const Size(1280, 800));
    await tester.pumpWidget(_app());
    final mouse = await _openByMouse(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await mouse.moveTo(tester.getCenter(_rows.at(3)));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pumpAndSettle();

    expect(_ringOf(tester, 3), FullWidgetState.normal);
  });
}
