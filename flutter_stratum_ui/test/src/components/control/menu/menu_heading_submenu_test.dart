import 'package:flutter/foundation.dart'
    show TargetPlatform, debugDefaultTargetPlatformOverride, kIsWeb;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_content.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item_badge.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/tap_target_padding.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_item_row.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_list.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_more_button.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/popup_menu.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/counter.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/stratum_icon.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_bars.dart'
    show contrastRatio;
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/item_icon_probes.dart';

const _triggerKey = Key('trigger');
const _slotKey = Key('right-slot');

/// The contrast of the label over the hover and the press fill in the light
/// theme, under 4.5: the design draws those colors, so they are kept and
/// pinned.
const _lightHoverRatio = 3.94;
const _lightPressRatio = 3.91;

/// What the popover of a heading with a more button shows.
const _detail = 'Group details';

const _submenu = [
  StratumMenuItem.action(label: 'Mail'),
  StratumMenuItem.action(label: 'Chat'),
];
const _alpha = StratumMenuItem.action(label: 'Alpha');
const _omega = StratumMenuItem.action(label: 'Omega');
const _favorites = StratumMenuItem.groupHeading('Favorites', submenu: _submenu);
const _plain = StratumMenuItem.groupHeading('Favorites');
const _both = StratumMenuItem.groupHeading(
  'Favorites',
  submenu: _submenu,
  morePopover: Text(_detail),
  moreButtonLabel: 'More about Favorites',
);
const _moreButton = MenuMoreButton(
  popover: Text(_detail),
  semanticLabel: 'More about Favorites',
);

/// One menu under test: its controller and the rows it shows.
class _Menu {
  new(List<StratumMenuItem> items) : items = ValueNotifier(items);

  final StratumOverlayController controller = StratumOverlayController();
  final ValueNotifier<List<StratumMenuItem>> items;

  void dispose() {
    controller.dispose();
    items.dispose();
  }
}

Widget _app(
  _Menu menu, {
  TextDirection textDirection = TextDirection.ltr,
  WidgetSize? size,
  double? customWidth,
  double textScale = 1,
  bool isLazy = false,
}) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context)
        .copyWith(textScaler: TextScaler.linear(textScale)),
    child: child!,
  ),
  home: StratumThemeApplication(
    themes: defaultThemeSet,
    themeMode: ThemeMode.light,
    child: Directionality(
      textDirection: textDirection,
      child: Align(
        alignment: AlignmentDirectional.topStart,
        child: ValueListenableBuilder(
          valueListenable: menu.items,
          builder: (context, items, _) => StratumPopupMenu(
            triggerLabel: 'Edit',
            controller: menu.controller,
            size: size,
            customWidth: customWidth,
            matchesTriggerWidth: isLazy,
            items: items,
            child: StratumInkWell(
              key: _triggerKey,
              onTap: () {},
              child: const SizedBox(width: 300, height: 48),
            ),
          ),
        ),
      ),
    ),
  ),
);

/// Opens a menu of [items] anchored to its trigger.
Future<_Menu> _open(
  WidgetTester tester, {
  List<StratumMenuItem> items = const [_alpha, _favorites, _omega],
  TextDirection textDirection = TextDirection.ltr,
  WidgetSize? size,
  double? customWidth,
  double textScale = 1,
  bool isLazy = false,
}) async {
  final menu = _Menu(items);
  addTearDown(menu.dispose);
  await tester.pumpWidget(
    _app(
      menu,
      textDirection: textDirection,
      size: size,
      customWidth: customWidth,
      textScale: textScale,
      isLazy: isLazy,
    ),
  );
  await tester.tap(find.byKey(_triggerKey));
  await tester.pumpAndSettle();
  expect(menu.controller.isOpen, isTrue);
  return menu;
}

/// The row of [item] outside a menu, 320 px wide.
Widget _rowHost(
  StratumMenuItem item, {
  WidgetSize size = WidgetSize.large,
  Widget? moreButton,
  bool disableAnimations = false,
  StratumThemeData? theme,
}) => themedHost(
  theme: theme,
  MediaQuery(
    data: MediaQueryData(disableAnimations: disableAnimations),
    child: SizedBox(
      width: 320,
      child: MenuItemRow(item: item, size: size, moreButton: moreButton),
    ),
  ),
);

Finder _row(String label) => find.widgetWithText(MenuItemRow, label);

Finder get _heading => _row('Favorites');

/// The more button of the heading.
Finder get _button => find.byWidgetPredicate(
  (widget) =>
      widget is StratumIconButton &&
      widget.semanticLabel == 'More about Favorites',
);

int get _openMenus => find.byType(MenuList).evaluate().length;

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

/// Whether focus is on the heading itself, not on its more button.
bool get _isHeadingFocused =>
    _hasFocusIn(_heading) &&
    (_button.evaluate().isEmpty || !_hasFocusIn(_button));

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

/// Moves focus from 'Alpha' to the heading below it.
Future<void> _focusHeading(WidgetTester tester) async {
  await _key(tester, LogicalKeyboardKey.arrowDown);
  expect(_isHeadingFocused, isTrue);
}

void _platform(TargetPlatform platform) {
  debugDefaultTargetPlatformOverride = platform;
  addTearDown(() => debugDefaultTargetPlatformOverride = null);
}

/// The part of the more button that paints, in screen space.
Rect _drawnRect(WidgetTester tester) {
  final box = tester.renderObject<RenderBox>(_button);
  final drawn = drawnRectOf(box);
  return box.localToGlobal(drawn.topLeft) & drawn.size;
}

/// The color of the focus ring [row] paints; transparent at rest.
Color _ringColor(WidgetTester tester, Finder row) {
  late Color color;
  expect(
    tester.renderObject(
      find.descendant(of: row, matching: find.byType(StratumFocusBorder)).first,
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

/// The arrow key toward the end of the text.
LogicalKeyboardKey _towardEnd(TextDirection direction) =>
    direction == TextDirection.ltr
    ? LogicalKeyboardKey.arrowRight
    : LogicalKeyboardKey.arrowLeft;

/// The arrow key toward the start of the text.
LogicalKeyboardKey _towardStart(TextDirection direction) =>
    direction == TextDirection.ltr
    ? LogicalKeyboardKey.arrowLeft
    : LogicalKeyboardKey.arrowRight;

void main() {
  group('a heading with a submenu', () {
    for (final (name, direction, press)
        in <(String, TextDirection, Future<void> Function(WidgetTester))>[
          (
            'a tap',
            TextDirection.ltr,
            (tester) => tester.tap(find.text('Favorites')),
          ),
          (
            'Enter',
            TextDirection.ltr,
            (tester) async {
              await _focusHeading(tester);
              await tester.sendKeyEvent(LogicalKeyboardKey.enter);
            },
          ),
          (
            'Space',
            TextDirection.ltr,
            (tester) async {
              await _focusHeading(tester);
              await tester.sendKeyEvent(LogicalKeyboardKey.space);
            },
          ),
          for (final direction in TextDirection.values)
            (
              'the arrow toward the end, ${direction.name},',
              direction,
              (tester) async {
                await _focusHeading(tester);
                await tester.sendKeyEvent(_towardEnd(direction));
              },
            ),
        ]) {
      testWidgets('$name opens the submenu beside the heading', (tester) async {
        await _open(tester, textDirection: direction);

        await press(tester);
        await tester.pumpAndSettle();

        expect(_openMenus, 2);
        expect(_hasFocusIn(_row('Mail')), isTrue);
        final heading = tester.getRect(_heading);
        final submenu = tester.getRect(_row('Mail'));
        expect(
          direction == TextDirection.ltr
              ? submenu.left >= heading.right
              : submenu.right <= heading.left,
          isTrue,
        );
      });
    }

    testWidgets('a pointer that rests on the heading opens the submenu', (
      tester,
    ) async {
      _platform(TargetPlatform.macOS);
      await _open(tester);
      await hoverOver(tester, _heading);
      expect(_openMenus, 1);

      await tester.pump(menuSubmenuOpenDelay);
      await tester.pumpAndSettle();

      expect(_openMenus, 2);
      expect(_isHeadingFocused, isTrue);
    });

    for (final (name, direction, key) in [
      ('Esc', TextDirection.ltr, LogicalKeyboardKey.escape),
      for (final direction in TextDirection.values)
        (
          'the arrow toward the start, ${direction.name},',
          direction,
          _towardStart(direction),
        ),
    ]) {
      testWidgets('$name closes the submenu and returns focus to the heading', (
        tester,
      ) async {
        final menu = await _open(tester, textDirection: direction);
        await tester.tap(find.text('Favorites'));
        await tester.pumpAndSettle();
        expect(_openMenus, 2);

        await _key(tester, key);

        expect(_openMenus, 1);
        expect(_isHeadingFocused, isTrue);
        expect(menu.controller.isOpen, isTrue);
      });
    }

    testWidgets('a pick in the submenu closes the whole menu', (tester) async {
      final menu = await _open(tester);
      await tester.tap(find.text('Favorites'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Chat'));
      await tester.pumpAndSettle();

      expect(menu.controller.isOpen, isFalse);
      expect(_openMenus, 0);
    });

    testWidgets('a press on the heading leaves a text field for the opened '
        'submenu', (tester) async {
      _platform(TargetPlatform.macOS);
      await _open(
        tester,
        items: const [
          StratumMenuItem.textField(semanticLabel: 'Search'),
          _favorites,
        ],
      );
      await tester.tap(find.byType(EditableText));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Favorites'));
      await tester.pumpAndSettle();

      expect(_openMenus, 2);
      expect(_hasFocusIn(_row('Mail')), isTrue);
    });

    testWidgets('keyboard and focus: Up and Down Arrow stop on the heading '
        'itself', (tester) async {
      await _open(tester);
      expect(_hasFocusIn(_row('Alpha')), isTrue);

      for (final (key, stop) in [
        (LogicalKeyboardKey.arrowDown, 'Favorites'),
        (LogicalKeyboardKey.arrowDown, 'Omega'),
        (LogicalKeyboardKey.arrowUp, 'Favorites'),
        (LogicalKeyboardKey.arrowUp, 'Alpha'),
      ]) {
        await _key(tester, key);

        expect(_hasFocusIn(_row(stop)), isTrue, reason: stop);
      }
      expect(_openMenus, 1);
    });

    testWidgets('keyboard and focus: opening and Home reach a first heading', (
      tester,
    ) async {
      await _open(tester, items: const [_favorites, _alpha, _omega]);
      expect(_isHeadingFocused, isTrue);

      await _key(tester, LogicalKeyboardKey.end);
      expect(_hasFocusIn(_row('Omega')), isTrue);
      await _key(tester, LogicalKeyboardKey.home);

      expect(_isHeadingFocused, isTrue);
    });

    for (final (name, key) in [
      ('End', LogicalKeyboardKey.end),
      ('a typed character', LogicalKeyboardKey.keyF),
    ]) {
      testWidgets('keyboard and focus: $name reaches a last heading', (
        tester,
      ) async {
        await _open(tester, items: const [_alpha, _omega, _favorites]);
        expect(_hasFocusIn(_row('Alpha')), isTrue);

        await _key(tester, key);

        expect(_isHeadingFocused, isTrue);
      });
    }

    testWidgets('keyboard and focus: Down Arrow reaches a heading a lazy list '
        'has not built', (tester) async {
      await _open(
        tester,
        isLazy: true,
        items: [
          _alpha,
          for (var i = 0; i < 40; i++)
            StratumMenuItem.action(label: 'Row $i', disabled: true),
          _favorites,
          _omega,
        ],
      );
      expect(_heading, findsNothing);

      await _key(tester, LogicalKeyboardKey.arrowDown);

      expect(_isHeadingFocused, isTrue);
      expect(
        tester
            .getRect(find.byType(MenuList))
            .contains(tester.getCenter(_heading)),
        isTrue,
      );
    });

    testWidgets('keyboard and focus: a heading that loses its submenu while '
        'focused gives focus to a row', (tester) async {
      final menu = await _open(tester);
      await _focusHeading(tester);

      menu.items.value = const [_alpha, _plain, _omega];
      await tester.pumpAndSettle();

      expect(_hasFocusIn(_row('Alpha')), isTrue);
      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(_hasFocusIn(_row('Omega')), isTrue);
    });

    testWidgets('screen reader: reads one menu item with its badge, collapsed, '
        'then expanded', (tester) async {
      final handle = tester.ensureSemantics();
      await _open(
        tester,
        items: const [
          _alpha,
          StratumMenuItem.groupHeading(
            'Favorites',
            badge: StratumMenuItemBadge.text('New'),
            submenu: _submenu,
            morePopover: Text(_detail),
            moreButtonLabel: 'More about Favorites',
          ),
        ],
      );
      Matcher headingNode({required bool isExpanded}) => isSemantics(
        label: 'Favorites',
        value: 'New',
        role: SemanticsRole.menuItem,
        isHeader: false,
        hasTapAction: true,
        hasExpandedState: true,
        isExpanded: isExpanded,
      );

      expect(
        tester.getSemantics(find.bySemanticsLabel('Favorites')),
        headingNode(isExpanded: false),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('More about Favorites')),
        isSemantics(label: 'More about Favorites', isButton: true),
      );
      expect(
        tester.semantics.simulatedAccessibilityTraversal().map(
          (node) => node.label,
        ),
        containsAllInOrder(['Alpha', 'Favorites', 'More about Favorites']),
      );
      expect(find.bySemanticsLabel('New'), findsNothing);

      await tester.tap(find.text('Favorites'));
      await tester.pumpAndSettle();

      expect(
        tester.getSemantics(find.bySemanticsLabel('Favorites').first),
        headingNode(isExpanded: true),
      );
      handle.dispose();
    });

    testWidgets('screen reader: reads nothing of the right slot', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _open(
        tester,
        items: const [
          _alpha,
          StratumMenuItem.groupHeading(
            'Favorites',
            right: Text('Live'),
            submenu: _submenu,
          ),
        ],
      );

      expect(find.text('Live'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('Live')), findsNothing);
      handle.dispose();
    });

    testWidgets('mouse cursor: a mouse on the heading shows the enabled tap '
        'cursor', (tester) async {
      _platform(TargetPlatform.macOS);
      final menu = _Menu(const [_alpha, _favorites, _omega]);
      addTearDown(menu.dispose);
      await tester.pumpWidget(withCursorSentinel(_app(menu)));
      await tester.tap(find.byKey(_triggerKey));
      await tester.pumpAndSettle();

      expect(
        await cursorAt(tester, tester.getCenter(_heading)),
        enabledTapCursor,
      );
      await tester.pumpAndSettle();
    });
  });

  group('a heading with a submenu and a more button', () {
    const items = [_alpha, _both, _omega];

    testWidgets('keyboard and focus: Up and Down Arrow pass the button', (
      tester,
    ) async {
      await _open(tester, items: items);
      await _focusHeading(tester);

      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(_hasFocusIn(_row('Omega')), isTrue);
      await _key(tester, LogicalKeyboardKey.arrowUp);

      expect(_isHeadingFocused, isTrue);
    });

    for (final direction in TextDirection.values) {
      testWidgets('keyboard and focus: the arrow toward the end goes from the '
          'heading to its button, then opens the submenu, and the arrow toward '
          'the start goes back, ${direction.name}', (tester) async {
        await _open(tester, items: items, textDirection: direction);
        await _focusHeading(tester);

        await _key(tester, _towardEnd(direction));
        expect(_hasFocusIn(_button), isTrue);
        await _key(tester, _towardStart(direction));
        expect(_isHeadingFocused, isTrue);
        expect(_openMenus, 1);

        await _key(tester, _towardEnd(direction));
        await _key(tester, _towardEnd(direction));
        expect(_openMenus, 2);
        expect(_hasFocusIn(_row('Mail')), isTrue);
        await _key(tester, _towardStart(direction));

        expect(_openMenus, 1);
        expect(_isHeadingFocused, isTrue);
      });
    }

    testWidgets('keyboard and focus: inside a submenu, the arrow toward the '
        'start goes from the button to the heading, and the next press closes '
        'the submenu', (tester) async {
      await _open(
        tester,
        items: const [
          StratumMenuItem.action(label: 'Share', submenu: [_both]),
        ],
      );
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(_isHeadingFocused, isTrue);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(_hasFocusIn(_button), isTrue);

      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(_isHeadingFocused, isTrue);
      expect(_openMenus, 2);
      await _key(tester, LogicalKeyboardKey.arrowLeft);

      expect(_openMenus, 1);
      expect(_hasFocusIn(_row('Share')), isTrue);
    });
  });

  group('the look of a heading with a submenu', () {
    testWidgets('takes the hover and press fills of an action row', (
      tester,
    ) async {
      _platform(TargetPlatform.macOS);
      final fills = <String, List<Color?>>{};
      for (final label in ['Alpha', 'Favorites']) {
        await _open(tester);
        final center = tester.getCenter(_row(label));
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        await mouse.moveTo(center);
        await tester.pump();
        await tester.pump(menuHoverRest ~/ 2);
        final hover = paintedFill(tester, _row(label));
        await mouse.down(center);
        await tester.pump();
        await tester.pump(menuHoverRest ~/ 2);
        fills[label] = [hover, paintedFill(tester, _row(label))];
        await mouse.cancel();
        await mouse.removePointer();
        await tester.pumpWidget(const SizedBox());
      }

      final state = defaultThemeSet.light.color.state;
      expect(fills['Alpha'], [state.hoverLight, state.pressLight]);
      expect(fills['Favorites'], fills['Alpha']);
    });

    testWidgets('keyboard and focus: a focused heading draws the focus ring of '
        'an action row', (tester) async {
      _platform(TargetPlatform.macOS);
      await _open(tester);
      await _key(tester, LogicalKeyboardKey.arrowDown);
      await _key(tester, LogicalKeyboardKey.arrowUp);
      final idle = _ringColor(tester, _heading);
      final action = _ringColor(tester, _row('Alpha'));

      await _focusHeading(tester);

      expect(_ringColor(tester, _heading), isNot(isSameColorAs(idle)));
      expect(_ringColor(tester, _heading), isSameColorAs(action));
    });

    for (final isReduced in [true, false]) {
      testWidgets(
        isReduced
            ? 'reduced motion: the tint shows at once'
            : 'the tint eases in with no reduced motion',
        (tester) async {
          await tester.pumpWidget(
            _rowHost(
              _favorites,
              disableAnimations: isReduced,
              theme: motionTheme(),
            ),
          );

          await hoverOver(tester, _heading);

          final tint = fakeTheme.color.state.hoverLight;
          expect(paintedFill(tester, _heading), isReduced ? tint : isNot(tint));
        },
      );
    }

    testWidgets("keeps the heading's text style and label place", (
      tester,
    ) async {
      for (final size in [
        WidgetSize.small,
        WidgetSize.medium,
        WidgetSize.large,
      ]) {
        final looks = <(TextStyle?, Offset)>[];
        for (final item in [_plain, _favorites]) {
          await tester.pumpWidget(_rowHost(item, size: size));
          await tester.pumpAndSettle();
          final label = find.text('Favorites');
          looks.add((
            tester.widget<Text>(label).style,
            tester.getTopLeft(label) - tester.getTopLeft(_heading),
          ));
        }

        expect(looks.last, looks.first, reason: size.name);
      }
    });

    for (final (platform, alone, withButton) in [
      (TargetPlatform.macOS, 46.0, 46.0),
      (TargetPlatform.windows, 46.0, 46.0),
      (TargetPlatform.linux, 46.0, 46.0),
      // A browser keeps the desktop heights on every platform.
      (TargetPlatform.iOS, kIsWeb ? 46.0 : 48.0, kIsWeb ? 46.0 : 50.0),
      (TargetPlatform.android, kIsWeb ? 46.0 : 48.0, kIsWeb ? 46.0 : 52.0),
    ]) {
      testWidgets('is ${alone.toInt()} px high at large on ${platform.name}, '
          'and ${withButton.toInt()} px with a more button', (tester) async {
        _platform(platform);
        for (final (item, height) in [
          (_favorites, alone),
          (_both, withButton),
        ]) {
          await _open(tester, items: [_alpha, item], size: WidgetSize.large);

          expect(tester.getSize(_heading).height, height);
          await tester.pumpWidget(const SizedBox());
        }
      });
    }

    for (final (size, height) in [
      (WidgetSize.medium, 40.0),
      (WidgetSize.small, 32.0),
    ]) {
      testWidgets('is ${height.toInt()} px high at ${size.name} on macOS, with '
          'or without a more button', (tester) async {
        _platform(TargetPlatform.macOS);
        for (final item in [_favorites, _both]) {
          await _open(tester, items: [_alpha, item], size: size);

          expect(tester.getSize(_heading).height, height);
          await tester.pumpWidget(const SizedBox());
        }
      });
    }

    for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
      testWidgets('target size: the heading is ${kIsWeb ? 32 : 48} px high '
          "or more on ${platform.name}, and the button's area lies inside it", (
        tester,
      ) async {
        _platform(platform);
        for (final (size, minimum) in [
          (WidgetSize.small, kIsWeb ? 32 : 48),
          (WidgetSize.medium, kIsWeb ? 40 : 48),
          (WidgetSize.large, kIsWeb ? 46 : 48),
        ]) {
          await tester.pumpWidget(_rowHost(_favorites, size: size));
          expect(
            tester.getSize(_heading).height,
            greaterThanOrEqualTo(minimum),
            reason: size.name,
          );

          await tester.pumpWidget(
            _rowHost(_favorites, size: size, moreButton: _moreButton),
          );
          final heading = tester.getRect(_heading);
          expect(
            heading.height,
            greaterThanOrEqualTo(minimum),
            reason: size.name,
          );
          expect(
            heading.expandToInclude(tester.getRect(_button)),
            heading,
            reason: size.name,
          );
          expect(
            _drawnRect(tester).center.dy,
            tester.getCenter(find.text('Favorites')).dy,
            reason: size.name,
          );
        }
      });
    }

    for (final direction in TextDirection.values) {
      testWidgets('draws its parts in order, the caret last in the secondary '
          'icon color, ${direction.name}', (tester) async {
        await _open(
          tester,
          textDirection: direction,
          customWidth: 400,
          items: const [
            StratumMenuItem.groupHeading(
              'Favorites',
              lead: StratumIconContent.emoji('🎉'),
              badge: StratumMenuItemBadge.count(3),
              right: SizedBox(key: _slotKey, width: 40, height: 24),
              submenu: _submenu,
              morePopover: Text(_detail),
              moreButtonLabel: 'More about Favorites',
            ),
            _alpha,
          ],
        );
        final theme = StratumTheme.of(tester.element(_heading));
        final heading = tester.getRect(_heading);
        final caret = find.byType(StratumCaret);
        final parts = [
          tester.getRect(
            find
                .descendant(of: _heading, matching: find.byType(StratumIcon))
                .first,
          ),
          tester.getRect(find.text('Favorites')),
          tester.getRect(find.byType(StratumCounter)),
          tester.getRect(find.byKey(_slotKey)),
          _drawnRect(tester),
          tester.getRect(caret),
        ];
        final isLtr = direction == TextDirection.ltr;

        for (var i = 1; i < parts.length; i++) {
          expect(
            isLtr
                ? parts[i].left - parts[i - 1].right
                : parts[i - 1].left - parts[i].right,
            theme.space.xs2,
            reason: 'the gap before part $i',
          );
          expect(parts[i].center.dy, parts.first.center.dy, reason: 'part $i');
        }
        expect(
          isLtr
              ? heading.right - parts.last.right
              : parts.last.left - heading.left,
          theme.space.md,
        );
        expect(
          tester.widget<StratumCaret>(caret).customColor,
          theme.color.icon.defaults.secondary,
        );
      });
    }

    testWidgets('a tap on the right slot opens the submenu and never runs a '
        'button placed there', (tester) async {
      var taps = 0;
      await _open(
        tester,
        items: [
          _alpha,
          StratumMenuItem.groupHeading(
            'Favorites',
            right: StratumInkWell(
              key: _slotKey,
              onTap: () => taps++,
              child: const SizedBox(width: 40, height: 24),
            ),
            submenu: _submenu,
          ),
        ],
      );

      await tester.tapAt(tester.getCenter(find.byKey(_slotKey)));
      await tester.pumpAndSettle();

      expect(_openMenus, 2);
      expect(taps, 0);
    });

    testWidgets('contrast in every theme: the label over the hover and press '
        'fills', (tester) async {
      final themes = [
        defaultThemeSet.light,
        defaultThemeSet.dark,
        defaultThemeSet.highContrastLight,
        defaultThemeSet.highContrastDark,
      ].nonNulls;
      expect(themes, hasLength(4));
      for (final (index, theme) in themes.indexed) {
        await tester.pumpWidget(_rowHost(_favorites, theme: theme));
        await tester.pumpAndSettle();
        final color = StratumTheme.of(tester.element(_heading)).color;
        final popover = color.background.control.popover;
        for (final (name, tint, lightRatio) in [
          ('hover', color.state.hoverLight, _lightHoverRatio),
          ('press', color.state.pressLight, _lightPressRatio),
        ]) {
          final fill = Color.alphaBlend(tint, popover);
          final label = Color.alphaBlend(
            tester.widget<Text>(find.text('Favorites')).style!.color!,
            fill,
          );

          expect(
            contrastRatio(label, fill),
            theme == defaultThemeSet.light
                ? closeTo(lightRatio, 0.01)
                : greaterThanOrEqualTo(4.5),
            reason: 'theme $index, $name',
          );
        }
      }
    });

    testWidgets('text scale: a heading with every part overflows nothing at '
        'twice the text size', (tester) async {
      await _open(
        tester,
        customWidth: 320,
        textScale: 2,
        items: const [
          StratumMenuItem.groupHeading(
            'Favorite people and teams',
            lead: StratumIconContent.emoji('🎉'),
            badge: StratumMenuItemBadge.text('Recently updated by your team'),
            right: Text('Edit'),
            submenu: _submenu,
            morePopover: Text(_detail),
            moreButtonLabel: 'More about Favorites',
          ),
          _alpha,
        ],
      );
      final heading = tester.getRect(_row('Favorite people and teams'));

      expect(tester.takeException(), isNull);
      for (final part in [_button, find.byType(StratumCaret)]) {
        expect(heading.expandToInclude(tester.getRect(part)), heading);
      }
    });
  });
}
