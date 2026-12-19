import 'dart:async' show FutureOr;

import 'package:flutter/foundation.dart'
    show TargetPlatform, debugDefaultTargetPlatformOverride;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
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

/// How far the outside ring of [row] reaches past the nearest clipping
/// viewport on each side; at most 0 when the whole ring shows.
({double left, double right, double top, double bottom}) _cut(
  WidgetTester tester,
  Finder row,
) {
  RenderObject? node = tester.renderObject(row);
  bool clips(RenderObject node) =>
      node is RenderViewportBase && node.clipBehavior != Clip.none ||
      node is RenderClipRect ||
      node is RenderClipRRect ||
      node is RenderClipPath ||
      node.runtimeType.toString().contains('SingleChildViewport');
  while (node != null && !clips(node)) {
    node = node.parent;
  }
  final viewport = node! as RenderBox;
  final box = viewport.localToGlobal(Offset.zero) & viewport.size;
  final rect = tester
      .getRect(row)
      .inflate(focusBorderOutsideReach(tester.element(row)));
  return (
    left: box.left - rect.left,
    right: rect.right - box.right,
    top: box.top - rect.top,
    bottom: rect.bottom - box.bottom,
  );
}

void main() {
  for (final (name, size) in [
    ('sheet', const Size(390, 844)),
    ('box', const Size(1280, 800)),
  ]) {
    testWidgets('a combobox $name keeps the whole outside ring of the '
        'keyboard-highlighted first row inside its list viewport', (
      tester,
    ) async {
      _desktop(tester, size);
      await tester.pumpWidget(_app());
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      final row = find.byType(MenuItemRow).first;
      expect(
        tester
            .widget<StratumFocusBorder>(
              find
                  .descendant(
                    of: row,
                    matching: find.byType(StratumFocusBorder),
                  )
                  .first,
            )
            .state,
        FullWidgetState.focused,
      );

      final cut = _cut(tester, row);

      expect(cut.left, lessThanOrEqualTo(0), reason: 'left cut');
      expect(cut.right, lessThanOrEqualTo(0), reason: 'right cut');
      expect(cut.top, lessThanOrEqualTo(0), reason: 'top cut');
    });
  }

  /// The index of the row whose focus ring shows.
  int focusedIndex(WidgetTester tester) {
    final rows = find.byType(MenuItemRow);
    for (var i = 0; i < rows.evaluate().length; i++) {
      final ring = find.descendant(
        of: rows.at(i),
        matching: find.byType(StratumFocusBorder),
      );
      if (ring.evaluate().isNotEmpty &&
          tester.widget<StratumFocusBorder>(ring.first).state ==
              FullWidgetState.focused) {
        return i;
      }
    }
    return -1;
  }

  for (final (name, size) in [
    ('sheet', const Size(390, 424)),
    ('box', const Size(1280, 800)),
  ]) {
    testWidgets('a combobox $name keeps the whole outside ring of a middle '
        'row revealed past the viewport bottom', (tester) async {
      _desktop(tester, size);
      await tester.pumpWidget(_app());
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      for (var i = 0; i < 5; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      }
      await tester.pumpAndSettle();
      final index = focusedIndex(tester);
      expect(index, 5);

      final cut = _cut(tester, find.byType(MenuItemRow).at(index));

      expect(cut.bottom, lessThanOrEqualTo(0), reason: 'bottom cut');
      expect(cut.top, lessThanOrEqualTo(0), reason: 'top cut');
    });

    testWidgets('a combobox $name keeps the whole outside ring of the last '
        'row', (tester) async {
      _desktop(tester, size);
      await tester.pumpWidget(_app());
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      for (var i = 0; i < 6; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      }
      await tester.pumpAndSettle();
      final index = focusedIndex(tester);
      expect(index, find.byType(MenuItemRow).evaluate().length - 1);

      final cut = _cut(tester, find.byType(MenuItemRow).at(index));

      expect(cut.bottom, lessThanOrEqualTo(0), reason: 'bottom cut');
      expect(cut.left, lessThanOrEqualTo(0), reason: 'left cut');
    });
  }
}
