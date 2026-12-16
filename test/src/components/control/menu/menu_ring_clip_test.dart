import 'package:flutter/foundation.dart'
    show TargetPlatform, debugDefaultTargetPlatformOverride;
import 'package:flutter/rendering.dart';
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

Widget _app({bool isLazy = true, double? customHeight, int count = 5}) =>
    WidgetsApp(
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
          matchesTriggerWidth: isLazy,
          customHeight: customHeight,
          items: [
            for (var i = 0; i < count; i++)
              StratumMenuItem.action(label: 'City $i', onPressed: () {}),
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
  testWidgets('a lazy menu sheet keeps the whole outside ring of the '
      'keyboard-focused first row inside its list viewport', (tester) async {
    _desktop(tester, const Size(390, 844));
    await tester.pumpWidget(_app());
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    final focused = [
      for (var i = 0; i < _rows.evaluate().length; i++)
        if (tester
                .widget<StratumFocusBorder>(
                  find
                      .descendant(
                        of: _rows.at(i),
                        matching: find.byType(StratumFocusBorder),
                      )
                      .first,
                )
                .state ==
            FullWidgetState.focused)
          i,
    ];
    expect(focused, isNotEmpty);

    final cut = _cut(tester, _rows.at(focused.first));

    expect(cut.left, lessThanOrEqualTo(0), reason: 'left cut');
    expect(cut.right, lessThanOrEqualTo(0), reason: 'right cut');
    expect(cut.top, lessThanOrEqualTo(0), reason: 'top cut');
  });

  for (final isLazy in [false, true]) {
    testWidgets('a ${isLazy ? 'lazy' : 'plain'} menu box keeps the whole '
        'outside ring of a row revealed past the viewport bottom', (
      tester,
    ) async {
      _desktop(tester, const Size(1280, 800));
      await tester.pumpWidget(
        _app(isLazy: isLazy, customHeight: 160, count: 12),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      for (var i = 0; i < 7; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();
      }
      final focused = [
        for (var i = 0; i < _rows.evaluate().length; i++)
          if (find
              .descendant(
                of: _rows.at(i),
                matching: find.byType(StratumFocusBorder),
              )
              .evaluate()
              .isNotEmpty)
            if (tester
                    .widget<StratumFocusBorder>(
                      find
                          .descendant(
                            of: _rows.at(i),
                            matching: find.byType(StratumFocusBorder),
                          )
                          .first,
                    )
                    .state ==
                FullWidgetState.focused)
              i,
      ];
      expect(focused, hasLength(1));

      final cut = _cut(tester, _rows.at(focused.single));

      expect(cut.bottom, lessThanOrEqualTo(0), reason: 'bottom cut');
      expect(cut.top, lessThanOrEqualTo(0), reason: 'top cut');
    });
  }
}
