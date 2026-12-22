import 'dart:async' show FutureOr;
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/foundation.dart'
    show TargetPlatform, debugDefaultTargetPlatformOverride;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_visibility.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_item_row.dart';
import 'package:flutter_stratum_ui/src/components/form/combobox/combobox.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../../common/fakes/fake_stratum_theme.dart';

const _cities = [
  'Bangkok',
  'Berlin',
  'Bern',
  'Bogota',
  'Boston',
  'Chiang Mai',
  'Chicago',
];

FutureOr<Iterable<String>> _matching(String query) => [
  for (final city in _cities)
    if (city.toLowerCase().contains(query.toLowerCase())) city,
];

Widget _app() => WidgetsApp(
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
  home: const Align(
    alignment: Alignment.topCenter,
    child: StratumCombobox<String>(optionsBuilder: _matching, label: 'City'),
  ),
);

/// A desktop platform in a window of [size], so a key press counts as
/// keyboard input and a sheet or a box shows by the width.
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

Finder get _arrow => find.ancestor(
  of: find.byType(StratumCaret),
  matching: find.byType(StratumInkWell),
);

FullWidgetState _ringOf(WidgetTester tester, int index) => tester
    .widget<StratumFocusBorder>(
      find
          .descendant(
            of: _rows.at(index),
            matching: find.byType(StratumFocusBorder),
          )
          .first,
    )
    .state;

Future<TestGesture> _openByMouse(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  final at = tester.getCenter(_arrow);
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
    group('combobox $name hover ring', () {
      testWidgets('a mouse hover on a row after a key press draws the hover '
          'fill and no focus ring', (tester) async {
        _desktop(tester, size);
        await tester.pumpWidget(_app());
        final mouse = await _openByMouse(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyB, character: 'b');
        await tester.pumpAndSettle();

        await mouse.moveTo(tester.getCenter(_rows.at(2)));
        await tester.pumpAndSettle();

        expect(tester.widget<MenuItemRow>(_rows.at(2)).isHighlighted, isTrue);
        expect(_ringOf(tester, 2), FullWidgetState.normal);
      });

      testWidgets('an arrow key after a hover draws the focus ring on the '
          'newly highlighted row', (tester) async {
        _desktop(tester, size);
        await tester.pumpWidget(_app());
        final mouse = await _openByMouse(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyB, character: 'b');
        await tester.pumpAndSettle();
        await mouse.moveTo(tester.getCenter(_rows.at(2)));
        await tester.pumpAndSettle();

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();

        expect(tester.widget<MenuItemRow>(_rows.at(3)).isHighlighted, isTrue);
        expect(_ringOf(tester, 3), FullWidgetState.focused);
        expect(_ringOf(tester, 2), FullWidgetState.normal);
      });
    });
  }

  testWidgets('a sheet opened by the mouse draws no focus ring on a hovered '
      'row', (tester) async {
    _desktop(tester, const Size(390, 844));
    await tester.pumpWidget(_app());
    final mouse = await _openByMouse(tester);

    await mouse.moveTo(tester.getCenter(_rows.at(2)));
    await tester.pumpAndSettle();

    expect(find.byType(ModalLayout), findsOneWidget);
    expect(_ringOf(tester, 2), FullWidgetState.normal);
  });

  testWidgets('a key that moves no highlight leaves a hovered row without a '
      'ring', (tester) async {
    _desktop(tester, const Size(390, 844));
    await tester.pumpWidget(_app());
    final mouse = await _openByMouse(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyB, character: 'b');
    await tester.pumpAndSettle();
    await mouse.moveTo(tester.getCenter(_rows.at(2)));
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pumpAndSettle();

    expect(_ringOf(tester, 2), FullWidgetState.normal);
  });
}
