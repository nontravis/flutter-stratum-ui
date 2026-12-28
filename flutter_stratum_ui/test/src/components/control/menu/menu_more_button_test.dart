import 'package:flutter/foundation.dart'
    show TargetPlatform, debugDefaultTargetPlatformOverride;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/tap_target_padding.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_item_row.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_list.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_more_button.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/popup_menu.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/popover.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';

const _triggerKey = Key('trigger');
const _label = 'More about Project';
const _detail = 'Project details';

Widget _host(Widget child, {TextDirection textDirection = TextDirection.ltr}) =>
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
          textDirection: textDirection,
          child: Align(alignment: AlignmentDirectional.topStart, child: child),
        ),
      ),
    );

Widget _menuApp({
  required StratumOverlayController controller,
  required List<String> pressed,
  TextDirection textDirection = TextDirection.ltr,
  WidgetSize? size,
  List<StratumMenuItem>? items,
}) => _host(
  textDirection: textDirection,
  StratumPopupMenu(
    triggerLabel: 'Edit',
    controller: controller,
    size: size,
    items:
        items ??
        [
          const StratumMenuItem.action(label: 'Alpha'),
          StratumMenuItem.action(
            label: 'Project',
            morePopover: const Text(_detail),
            moreButtonLabel: _label,
            onPressed: () => pressed.add('Project'),
          ),
          const StratumMenuItem.action(label: 'Omega'),
        ],
    child: StratumInkWell(
      key: _triggerKey,
      onTap: () {},
      child: const SizedBox.square(dimension: 48),
    ),
  ),
);

Finder _row(String label) => find.widgetWithText(MenuItemRow, label);

Finder get _button => find.byType(StratumIconButton);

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

void _platform(TargetPlatform platform) {
  debugDefaultTargetPlatformOverride = platform;
  addTearDown(() => debugDefaultTargetPlatformOverride = null);
}

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

/// Opens the menu and moves focus down to the 'Project' row.
Future<void> _focusProjectRow(WidgetTester tester) async {
  await tester.tap(find.byKey(_triggerKey));
  await tester.pumpAndSettle();
  await _key(tester, LogicalKeyboardKey.arrowDown);
  expect(_hasFocusIn(_row('Project')), isTrue);
}

/// Whether the 'Project' row paints the pointer's hover tint on its own face,
/// not the hover fill of the button inside it.
bool _isRowTinted(WidgetTester tester) => find
    .descendant(
      of: _row('Project'),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is DecoratedBox &&
            widget.decoration is StyleDecoration &&
            (widget.decoration as StyleDecoration).color ==
                fakeTheme.color.state.hoverLight,
      ),
    )
    .evaluate()
    .any(
      (face) => find
          .descendant(of: _button, matching: find.byWidget(face.widget))
          .evaluate()
          .isEmpty,
    );

/// The part of the button that paints, in screen space.
Rect _drawnRect(WidgetTester tester) {
  final box = tester.renderObject<RenderBox>(_button);
  final drawn = drawnRectOf(box);
  return box.localToGlobal(drawn.topLeft) & drawn.size;
}

Size _drawnSize(WidgetTester tester) => _drawnRect(tester).size;

/// The glyph the button draws.
Icon _glyph(WidgetTester tester) => tester.widget<Icon>(
  find.descendant(of: _button, matching: find.byType(Icon)),
);

void main() {
  late StratumOverlayController controller;
  late List<String> pressed;

  setUp(() {
    controller = StratumOverlayController();
    pressed = [];
    addTearDown(controller.dispose);
  });

  group('a more button on a menu row', () {
    testWidgets('draws three vertical dots', (tester) async {
      await tester.pumpWidget(
        _menuApp(controller: controller, pressed: pressed),
      );
      await tester.tap(find.byKey(_triggerKey));
      await tester.pumpAndSettle();

      expect(_glyph(tester).icon, PhosphorIconsRegular.dotsThreeVertical);
    });

    testWidgets('mouse cursor: a mouse on the button shows the enabled tap '
        'cursor', (tester) async {
      _platform(TargetPlatform.macOS);
      await tester.pumpWidget(
        withCursorSentinel(_menuApp(controller: controller, pressed: pressed)),
      );
      await tester.tap(find.byKey(_triggerKey));
      await tester.pumpAndSettle();

      expect(
        await cursorAt(tester, tester.getCenter(_button)),
        enabledTapCursor,
      );
    });

    testWidgets('Right Arrow moves focus to the button and opens no submenu, '
        'and Left Arrow moves it back to the row', (tester) async {
      await tester.pumpWidget(
        _menuApp(controller: controller, pressed: pressed),
      );
      await _focusProjectRow(tester);

      await _key(tester, LogicalKeyboardKey.arrowRight);

      expect(_hasFocusIn(_button), isTrue);
      expect(find.byType(MenuList), findsOneWidget);
      expect(find.text(_detail), findsNothing);

      await _key(tester, LogicalKeyboardKey.arrowLeft);

      expect(_hasFocusIn(_row('Project')), isTrue);
      expect(controller.isOpen, isTrue);
    });

    testWidgets('Right Arrow under right-to-left text does nothing, and Left '
        'Arrow reaches the button', (tester) async {
      await tester.pumpWidget(
        _menuApp(
          controller: controller,
          pressed: pressed,
          textDirection: TextDirection.rtl,
        ),
      );
      await _focusProjectRow(tester);

      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(_hasFocusIn(_button), isFalse);

      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(_hasFocusIn(_button), isTrue);
    });

    testWidgets('takes no Tab stop yet takes focus from the row', (
      tester,
    ) async {
      await tester.pumpWidget(
        _menuApp(controller: controller, pressed: pressed),
      );
      await tester.tap(find.byKey(_triggerKey));
      await tester.pumpAndSettle();

      final node = tester.widget<StratumIconButton>(_button).focusNode!;

      expect(node.skipTraversal, isTrue);
      expect(node.canRequestFocus, isTrue);
    });

    testWidgets('Down Arrow stays with the list: it moves focus to the next '
        'row and does not open the popover', (tester) async {
      await tester.pumpWidget(
        _menuApp(controller: controller, pressed: pressed),
      );
      await _focusProjectRow(tester);
      await _key(tester, LogicalKeyboardKey.arrowRight);

      await _key(tester, LogicalKeyboardKey.arrowDown);

      expect(_hasFocusIn(_row('Omega')), isTrue);
      expect(find.text(_detail), findsNothing);
    });

    for (final key in [LogicalKeyboardKey.enter, LogicalKeyboardKey.space]) {
      testWidgets('${key.keyLabel} on the button opens the popover, runs no '
          'row press, and keeps the menu open', (tester) async {
        await tester.pumpWidget(
          _menuApp(controller: controller, pressed: pressed),
        );
        await _focusProjectRow(tester);
        await _key(tester, LogicalKeyboardKey.arrowRight);

        await _key(tester, key);

        expect(find.text(_detail), findsOneWidget);
        expect(pressed, isEmpty);
        expect(controller.isOpen, isTrue);
      });
    }

    testWidgets('Esc closes the popover and returns focus to the button', (
      tester,
    ) async {
      await tester.pumpWidget(
        _menuApp(controller: controller, pressed: pressed),
      );
      await _focusProjectRow(tester);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      await _key(tester, LogicalKeyboardKey.enter);
      expect(find.text(_detail), findsOneWidget);

      await _key(tester, LogicalKeyboardKey.escape);

      expect(find.text(_detail), findsNothing);
      expect(_hasFocusIn(_button), isTrue);
      expect(controller.isOpen, isTrue);
    });

    testWidgets('a tap on the button opens the popover and presses no row', (
      tester,
    ) async {
      await tester.pumpWidget(
        _menuApp(controller: controller, pressed: pressed),
      );
      await tester.tap(find.byKey(_triggerKey));
      await tester.pumpAndSettle();

      await tester.tap(_button);
      await tester.pumpAndSettle();

      expect(find.text(_detail), findsOneWidget);
      expect(pressed, isEmpty);
      expect(controller.isOpen, isTrue);
    });

    testWidgets('keyboard and focus: Esc after a tap or a screen reader tap '
        'returns focus to the button', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _menuApp(controller: controller, pressed: pressed),
      );
      await tester.tap(find.byKey(_triggerKey));
      await tester.pumpAndSettle();

      for (final open in [
        () => tester.tap(_button),
        () async => tester.semantics.tap(find.semantics.byLabel(_label)),
      ]) {
        await _key(tester, LogicalKeyboardKey.arrowDown);
        expect(_hasFocusIn(_button), isFalse);
        await open();
        await tester.pumpAndSettle();
        expect(find.text(_detail), findsOneWidget);

        await _key(tester, LogicalKeyboardKey.escape);

        expect(find.text(_detail), findsNothing);
        expect(_hasFocusIn(_button), isTrue);
      }
      handle.dispose();
    });

    testWidgets('a tap inside the popover keeps the menu open', (tester) async {
      await tester.pumpWidget(
        _menuApp(controller: controller, pressed: pressed),
      );
      await tester.tap(find.byKey(_triggerKey));
      await tester.pumpAndSettle();
      await tester.tap(_button);
      await tester.pumpAndSettle();

      await tester.tap(find.text(_detail));
      await tester.pumpAndSettle();

      expect(controller.isOpen, isTrue);
      expect(find.text(_detail), findsOneWidget);
    });

    testWidgets('screen reader: reads as a button named by its label', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _menuApp(controller: controller, pressed: pressed),
      );
      await tester.tap(find.byKey(_triggerKey));
      await tester.pumpAndSettle();

      expect(
        tester.getSemantics(find.bySemanticsLabel(_label)),
        isSemantics(label: _label, isButton: true),
      );

      handle.dispose();
    });

    for (final (platform, side, inset, firstLine) in [
      (TargetPlatform.iOS, 44.0, 12.0, 24.0),
      (TargetPlatform.android, 48.0, 12.0, 24.0),
      (TargetPlatform.macOS, 24.0, 8.0, 20.0),
    ]) {
      testWidgets('target size: takes ${side.toInt()} px of tap area on '
          '${platform.name} inside the row and leaves the row height', (
        tester,
      ) async {
        _platform(platform);
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _menuApp(controller: controller, pressed: pressed),
        );
        await tester.tap(find.byKey(_triggerKey));
        await tester.pumpAndSettle();
        final withButton = tester.getSize(_row('Project')).height;
        final without = tester.getSize(_row('Alpha')).height;

        final area = tester.getSemantics(find.bySemanticsLabel(_label)).rect;

        expect(area.width, greaterThanOrEqualTo(side));
        expect(area.height, greaterThanOrEqualTo(side));
        expect(_drawnSize(tester), const Size.square(24));
        expect(withButton, without);

        handle.dispose();
      });

      testWidgets(
        'target size: the drawn button sits at the end inset of the row '
        'and on the first line on ${platform.name}',
        (tester) async {
          _platform(platform);
          await tester.pumpWidget(
            _menuApp(controller: controller, pressed: pressed),
          );
          await tester.tap(find.byKey(_triggerKey));
          await tester.pumpAndSettle();
          final row = tester.getRect(_row('Project'));

          final drawn = _drawnRect(tester);

          expect(drawn.right, row.right - inset);
          expect(drawn.center.dy, row.top + firstLine);
        },
      );
    }

    testWidgets('target size: a tap on iOS inside the tap area but outside '
        'the drawn button opens the popover and presses no row', (
      tester,
    ) async {
      _platform(TargetPlatform.iOS);
      await tester.pumpWidget(
        _menuApp(controller: controller, pressed: pressed),
      );
      await tester.tap(find.byKey(_triggerKey));
      await tester.pumpAndSettle();

      await tester.tapAt(_drawnRect(tester).center - const Offset(20, 0));
      await tester.pumpAndSettle();

      expect(find.text(_detail), findsOneWidget);
      expect(pressed, isEmpty);
    });

    testWidgets('the popover is drawn as a popover around the content', (
      tester,
    ) async {
      await tester.pumpWidget(
        _menuApp(controller: controller, pressed: pressed),
      );
      await tester.tap(find.byKey(_triggerKey));
      await tester.pumpAndSettle();
      await tester.tap(_button);
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byType(StratumPopover),
          matching: find.text(_detail),
        ),
        findsOneWidget,
      );
    });
  });

  group('a more button on a menu row, edge cases', () {
    Future<void> openMenu(
      WidgetTester tester,
      Widget app, {
      bool settles = true,
    }) async {
      await tester.pumpWidget(app);
      await tester.tap(find.byKey(_triggerKey));
      if (settles) {
        await tester.pumpAndSettle();
      } else {
        await tester.pump(const Duration(milliseconds: 500));
      }
    }

    testWidgets('keeps the row tint while the pointer moves from the row onto '
        'the button', (tester) async {
      await openMenu(
        tester,
        _menuApp(controller: controller, pressed: pressed),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);

      await mouse.moveTo(tester.getCenter(_row('Project')));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(_isRowTinted(tester), isTrue);

      await mouse.moveTo(_drawnRect(tester).center);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(_isRowTinted(tester), isTrue);

      await mouse.moveTo(Offset.zero);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(_isRowTinted(tester), isFalse);
    });

    testWidgets('moves focus to the row once the pointer has rested on it, '
        'also when it moved onto the button meanwhile', (tester) async {
      await openMenu(
        tester,
        _menuApp(controller: controller, pressed: pressed),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      expect(_hasFocusIn(_row('Alpha')), isTrue);

      await mouse.moveTo(tester.getCenter(_row('Project')));
      await tester.pump(menuHoverRest ~/ 2);
      await mouse.moveTo(_drawnRect(tester).center);
      await tester.pump(menuHoverRest);

      expect(_hasFocusIn(_row('Project')), isTrue);
    });

    for (final (name, disabled, loading) in [
      ('disabled', true, false),
      ('loading', false, true),
    ]) {
      testWidgets('a $name row draws no more button', (tester) async {
        await openMenu(
          settles: !loading,
          tester,
          _menuApp(
            controller: controller,
            pressed: pressed,
            items: [
              StratumMenuItem.action(
                label: 'Project',
                morePopover: const Text(_detail),
                moreButtonLabel: _label,
                disabled: disabled,
                loading: loading,
              ),
              const StratumMenuItem.action(label: 'Omega'),
            ],
          ),
        );

        expect(_button, findsNothing);
      });
    }

    testWidgets('the button sits at the start side of the row under '
        'right-to-left text', (tester) async {
      await openMenu(
        tester,
        _menuApp(
          controller: controller,
          pressed: pressed,
          textDirection: TextDirection.rtl,
        ),
      );
      final row = tester.getRect(_row('Project'));

      final drawn = _drawnRect(tester);

      expect(drawn.left, row.left + 12);
      expect(drawn.center.dy, row.top + 24);
    });

    testWidgets('at the small step keeps its drawn size and its tap area on '
        'desktop', (tester) async {
      _platform(TargetPlatform.macOS);
      final handle = tester.ensureSemantics();
      await openMenu(
        tester,
        _menuApp(
          controller: controller,
          pressed: pressed,
          size: WidgetSize.small,
        ),
      );

      final area = tester.getSemantics(find.bySemanticsLabel(_label)).rect;

      expect(_drawnSize(tester), const Size.square(24));
      expect(area.width, greaterThanOrEqualTo(24));
      expect(area.height, greaterThanOrEqualTo(24));
      expect(
        tester.getSize(_row('Project')).height,
        tester.getSize(_row('Alpha')).height,
      );

      handle.dispose();
    });

    testWidgets('a control inside the popover takes focus with the menu and '
        'popover open, and Esc returns focus to the button', (tester) async {
      var taps = 0;
      await openMenu(
        tester,
        _menuApp(
          controller: controller,
          pressed: pressed,
          items: [
            StratumMenuItem.action(
              label: 'Project',
              morePopover: StratumInkWell(
                key: const Key('inside'),
                onTap: () => taps++,
                child: const Text(_detail),
              ),
              moreButtonLabel: _label,
            ),
            const StratumMenuItem.action(label: 'Omega'),
          ],
        ),
      );
      await _key(tester, LogicalKeyboardKey.arrowRight);
      await _key(tester, LogicalKeyboardKey.enter);

      expect(_hasFocusIn(find.byKey(const Key('inside'))), isTrue);
      expect(controller.isOpen, isTrue);
      expect(find.text(_detail), findsOneWidget);

      await _key(tester, LogicalKeyboardKey.enter);
      expect(taps, 1);
      expect(controller.isOpen, isTrue);

      await _key(tester, LogicalKeyboardKey.escape);

      expect(find.text(_detail), findsNothing);
      expect(_hasFocusIn(_button), isTrue);
      expect(controller.isOpen, isTrue);
    });
  });

  group('a more button outside a menu row', () {
    Widget standalone() => _host(
      const MenuMoreButton(popover: Text(_detail), semanticLabel: _label),
    );

    testWidgets('draws three vertical dots', (tester) async {
      await tester.pumpWidget(standalone());

      expect(_glyph(tester).icon, PhosphorIconsRegular.dotsThreeVertical);
    });

    testWidgets(
      'draws its glyph in the secondary icon color, closed and open',
      (tester) async {
        await tester.pumpWidget(standalone());
        final secondary = fakeTheme.color.icon.defaults.secondary;
        expect(_glyph(tester).color, isSameColorAs(secondary));

        await tester.tap(_button);
        await tester.pumpAndSettle();

        expect(find.text(_detail), findsOneWidget);
        expect(_glyph(tester).color, isSameColorAs(secondary));
      },
    );

    testWidgets("rounds its corners by the theme's small radius", (
      tester,
    ) async {
      await tester.pumpWidget(standalone());

      final surface = tester.widget<ContainerLayout>(
        find.descendant(of: _button, matching: find.byType(ContainerLayout)),
      );
      expect(surface.style?.borderRadius, BorderRadius.circular(8));
    });

    testWidgets('mouse cursor: a mouse on the button shows the enabled tap '
        'cursor', (tester) async {
      _platform(TargetPlatform.macOS);
      await tester.pumpWidget(withCursorSentinel(standalone()));

      expect(
        await cursorAt(tester, tester.getCenter(_button)),
        enabledTapCursor,
      );
    });

    testWidgets('is a Tab stop, and Enter, Space, and Down Arrow open the '
        'popover', (tester) async {
      await tester.pumpWidget(standalone());
      await _key(tester, LogicalKeyboardKey.tab);
      expect(_hasFocusIn(_button), isTrue);

      for (final key in [
        LogicalKeyboardKey.enter,
        LogicalKeyboardKey.space,
        LogicalKeyboardKey.arrowDown,
      ]) {
        await _key(tester, key);
        expect(find.text(_detail), findsOneWidget, reason: key.keyLabel);

        await _key(tester, LogicalKeyboardKey.escape);
        expect(find.text(_detail), findsNothing);
        expect(_hasFocusIn(_button), isTrue);
      }
    });

    for (final (platform, side) in [
      (TargetPlatform.iOS, 44.0),
      (TargetPlatform.android, 48.0),
    ]) {
      testWidgets('target size: meets the ${platform.name} guideline with the '
          'drawn size unchanged', (tester) async {
        _platform(platform);
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(standalone());

        await expectLater(
          tester,
          meetsGuideline(
            platform == TargetPlatform.iOS
                ? iOSTapTargetGuideline
                : androidTapTargetGuideline,
          ),
        );
        expect(tester.getSize(_button), Size.square(side));
        expect(_drawnSize(tester), const Size.square(24));

        handle.dispose();
      });
    }

    testWidgets('takes a controller handed in later and a changed row flag '
        'without error, and still opens', (tester) async {
      Widget button({
        StratumOverlayController? controller,
        bool inRow = false,
      }) => _host(
        MenuMoreButton(
          popover: const Text(_detail),
          semanticLabel: _label,
          controller: controller,
          inMenuRow: inRow,
        ),
      );
      await tester.pumpWidget(button());

      await tester.pumpWidget(button(controller: controller, inRow: true));
      await tester.pumpAndSettle();
      controller.open();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text(_detail), findsOneWidget);
    });

    testWidgets('target size: takes 24 px of tap area on desktop', (
      tester,
    ) async {
      _platform(TargetPlatform.macOS);
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(standalone());

      await expectLater(
        tester,
        meetsGuideline(
          const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
        ),
      );
      expect(tester.getSize(_button), const Size.square(24));

      handle.dispose();
    });
  });
}
