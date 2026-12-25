import 'package:flutter/foundation.dart'
    show TargetPlatform, debugDefaultTargetPlatformOverride;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_item_row.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_list.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/popup_menu.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _triggerKey = Key('trigger');

/// One menu under test: a row, a heading, a text field, a divider, then a
/// checkbox row and an action row.
class _Menu {
  final StratumOverlayController controller = StratumOverlayController();
  final TextEditingController text = TextEditingController();
  final List<String> pressed = [];

  List<StratumMenuItem> get items => [
    const StratumMenuItem.action(label: 'Alpha'),
    const StratumMenuItem.groupHeading('Favorites'),
    StratumMenuItem.textField(controller: text, semanticLabel: 'Search'),
    const StratumMenuItem.divider(),
    StratumMenuItem.checkbox(
      label: 'Pin',
      value: false,
      onChanged: (_) => pressed.add('Pin'),
    ),
    StratumMenuItem.action(
      label: 'Omega',
      onPressed: () => pressed.add('Omega'),
    ),
  ];

  void dispose() {
    controller.dispose();
    text.dispose();
  }
}

Widget _app(_Menu menu) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  builder: (context, child) => StratumThemeApplication(
    themes: defaultThemeSet,
    themeMode: ThemeMode.light,
    child: child!,
  ),
  home: Align(
    alignment: Alignment.topLeft,
    child: StratumPopupMenu(
      triggerLabel: 'Edit',
      controller: menu.controller,
      items: menu.items,
      child: StratumInkWell(
        key: _triggerKey,
        onTap: () {},
        child: const SizedBox.square(dimension: 48),
      ),
    ),
  ),
);

/// Opens the menu in a window of [size] on a desktop, where a press outside a
/// text field takes its focus, and types 'a' in the field.
Future<_Menu> _openAndType(WidgetTester tester, Size size) async {
  debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(() {
    debugDefaultTargetPlatformOverride = null;
    tester.view.reset();
  });
  final menu = _Menu();
  addTearDown(menu.dispose);
  await tester.pumpWidget(_app(menu));
  await tester.tap(find.byKey(_triggerKey));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(EditableText), 'a');
  await tester.pumpAndSettle();
  expect(_isFieldFocused(tester), isTrue);
  return menu;
}

bool _isFieldFocused(WidgetTester tester) =>
    tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus;

Finder _row(String label) => find.widgetWithText(MenuItemRow, label);

Finder get _divider => find.byWidgetPredicate(
  (widget) => widget is MenuItemRow && widget.item is StratumMenuItemDivider,
);

/// Whether primary focus sits inside [target].
bool _hasFocusIn(Finder target) {
  final element = target.evaluate().single;
  var found = false;
  FocusManager.instance.primaryFocus?.context?.visitAncestorElements((
    ancestor,
  ) {
    found = identical(ancestor, element);
    return !found;
  });
  return found;
}

/// A spot near the corner of [rect], where a row draws nothing.
Offset _cornerOf(Rect rect) => rect.topLeft + const Offset(3, 3);

void main() {
  for (final (place, size) in [
    ('an anchored menu', const Size(1280, 800)),
    ('a sheet', const Size(390, 844)),
  ]) {
    group('the text field of $place', () {
      for (final (gesture, kind) in [
        ('click', PointerDeviceKind.mouse),
        ('tap', PointerDeviceKind.touch),
      ]) {
        for (final (part, spotOf) in <(String, Offset Function(WidgetTester))>[
          ('a heading', (tester) => tester.getCenter(find.text('Favorites'))),
          (
            "a heading's padding",
            (tester) => _cornerOf(tester.getRect(_row('Favorites'))),
          ),
          ('a divider', (tester) => tester.getCenter(_divider)),
          (
            'the edge of the list',
            (tester) => _cornerOf(tester.getRect(find.byType(MenuList))),
          ),
        ]) {
          testWidgets('keyboard and focus: keeps focus after a $gesture on '
              '$part, so typing and the arrows go on from it', (tester) async {
            final menu = await _openAndType(tester, size);

            await tester.tapAt(spotOf(tester), kind: kind);
            await tester.pumpAndSettle();

            expect(menu.controller.isOpen, isTrue);
            expect(_isFieldFocused(tester), isTrue);
            tester.testTextInput.enterText('ab');
            await tester.pump();
            expect(menu.text.text, 'ab');

            await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
            await tester.pumpAndSettle();

            expect(_hasFocusIn(_row('Pin')), isTrue);
          });
        }
      }

      testWidgets('leaves a press outside the menu to close it', (
        tester,
      ) async {
        final menu = await _openAndType(tester, size);

        await tester.tapAt(size.topRight(const Offset(-5, 5)));
        await tester.pumpAndSettle();

        expect(menu.controller.isOpen, isFalse);
        expect(find.byType(MenuList), findsNothing);
        expect(menu.pressed, isEmpty);
      });

      testWidgets('leaves a click on a row to run it', (tester) async {
        final menu = await _openAndType(tester, size);

        await tester.tap(_row('Pin'), kind: PointerDeviceKind.mouse);
        await tester.pumpAndSettle();
        expect(menu.pressed, ['Pin']);
        expect(menu.controller.isOpen, isTrue);

        await tester.tap(_row('Omega'), kind: PointerDeviceKind.mouse);
        await tester.pumpAndSettle();

        expect(menu.pressed, ['Pin', 'Omega']);
        expect(menu.controller.isOpen, isFalse);
      });
    });
  }
}
