import 'package:flutter/foundation.dart'
    show TargetPlatform, debugDefaultTargetPlatformOverride, kIsWeb;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart' show LogicalKeyboardKey, TextInputAction;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_content.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item_badge.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/tap_target_padding.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_item_row.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_list.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_more_button.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/popup_menu.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/counter.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';

const _triggerKey = Key('trigger');
const _afterKey = Key('after');
const _slotKey = Key('right-slot');

/// What the popover of every heading here shows.
const _detail = 'Group details';

const _alpha = StratumMenuItem.action(label: 'Alpha');
const _omega = StratumMenuItem.action(label: 'Omega');
const _favorites = StratumMenuItem.groupHeading(
  'Favorites',
  morePopover: Text(_detail),
  moreButtonLabel: 'More about Favorites',
);
const _teams = StratumMenuItem.groupHeading(
  'Teams',
  morePopover: Text(_detail),
  moreButtonLabel: 'More about Teams',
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ValueListenableBuilder(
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
            StratumInkWell(
              key: _afterKey,
              onTap: () {},
              child: const SizedBox.square(dimension: 48),
            ),
          ],
        ),
      ),
    ),
  ),
);

/// Opens a menu of [items] anchored to its trigger; a loading row never
/// settles, so a menu with one passes false for [settles].
Future<_Menu> _open(
  WidgetTester tester, {
  List<StratumMenuItem> items = const [_alpha, _favorites, _omega],
  TextDirection textDirection = TextDirection.ltr,
  WidgetSize? size,
  double? customWidth,
  double textScale = 1,
  bool isLazy = false,
  bool settles = true,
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
  if (settles) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump(const Duration(milliseconds: 500));
  }
  expect(menu.controller.isOpen, isTrue);
  return menu;
}

Finder _row(String label) => find.widgetWithText(MenuItemRow, label);

/// The more button of the heading [label].
Finder _buttonOf(String label) => find.byWidgetPredicate(
  (widget) =>
      widget is StratumIconButton &&
      widget.semanticLabel == 'More about $label',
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

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

void _platform(TargetPlatform platform) {
  debugDefaultTargetPlatformOverride = platform;
  addTearDown(() => debugDefaultTargetPlatformOverride = null);
}

/// The part of the more button of [label] that paints, in screen space.
Rect _drawnRect(WidgetTester tester, String label) {
  final box = tester.renderObject<RenderBox>(_buttonOf(label));
  final drawn = drawnRectOf(box);
  return box.localToGlobal(drawn.topLeft) & drawn.size;
}

/// The arrow key toward the start of the text.
LogicalKeyboardKey _towardStart(TextDirection direction) =>
    direction == TextDirection.ltr
    ? LogicalKeyboardKey.arrowLeft
    : LogicalKeyboardKey.arrowRight;

/// The arrow key toward the end of the text.
LogicalKeyboardKey _towardEnd(TextDirection direction) =>
    direction == TextDirection.ltr
    ? LogicalKeyboardKey.arrowRight
    : LogicalKeyboardKey.arrowLeft;

void main() {
  group('the more button of a group heading', () {
    for (final (name, press) in <(String, Future<void> Function(WidgetTester))>[
      ('a tap', (tester) => tester.tap(_buttonOf('Favorites'))),
      (
        'Enter',
        (tester) async {
          await _key(tester, LogicalKeyboardKey.arrowDown);
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        },
      ),
      (
        'Space',
        (tester) async {
          await _key(tester, LogicalKeyboardKey.arrowDown);
          await tester.sendKeyEvent(LogicalKeyboardKey.space);
        },
      ),
    ]) {
      testWidgets('$name on the button opens the popover and keeps the menu '
          'open', (tester) async {
        final menu = await _open(tester);

        await press(tester);
        await tester.pumpAndSettle();

        expect(find.text(_detail), findsOneWidget);
        expect(menu.controller.isOpen, isTrue);
      });
    }

    testWidgets('Esc closes the popover and returns focus to the button', (
      tester,
    ) async {
      final menu = await _open(tester);
      await _key(tester, LogicalKeyboardKey.arrowDown);
      await _key(tester, LogicalKeyboardKey.enter);
      expect(find.text(_detail), findsOneWidget);

      await _key(tester, LogicalKeyboardKey.escape);

      expect(find.text(_detail), findsNothing);
      expect(_hasFocusIn(_buttonOf('Favorites')), isTrue);
      expect(menu.controller.isOpen, isTrue);
    });

    testWidgets('keyboard and focus: Esc after a click on the button returns '
        'focus to the button', (tester) async {
      await _open(tester);

      await tester.tap(_buttonOf('Favorites'), kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      expect(find.text(_detail), findsOneWidget);
      await _key(tester, LogicalKeyboardKey.escape);

      expect(find.text(_detail), findsNothing);
      expect(_hasFocusIn(_buttonOf('Favorites')), isTrue);
    });

    testWidgets('keyboard and focus: Up and Down Arrow stop on the button, '
        'then move on', (tester) async {
      await _open(tester);
      expect(_hasFocusIn(_row('Alpha')), isTrue);

      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(_hasFocusIn(_buttonOf('Favorites')), isTrue);
      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(_hasFocusIn(_row('Omega')), isTrue);

      await _key(tester, LogicalKeyboardKey.arrowUp);
      expect(_hasFocusIn(_buttonOf('Favorites')), isTrue);
      await _key(tester, LogicalKeyboardKey.arrowUp);
      expect(_hasFocusIn(_row('Alpha')), isTrue);
    });

    testWidgets('keyboard and focus: Down Arrow on the button of a last '
        'heading wraps to the first row', (tester) async {
      await _open(tester, items: const [_alpha, _favorites]);

      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(_hasFocusIn(_buttonOf('Favorites')), isTrue);
      await _key(tester, LogicalKeyboardKey.arrowDown);

      expect(_hasFocusIn(_row('Alpha')), isTrue);
    });

    for (final (key, heading) in [
      (LogicalKeyboardKey.arrowUp, 'Favorites'),
      (LogicalKeyboardKey.arrowDown, 'Teams'),
    ]) {
      testWidgets('keyboard and focus: ${key.keyLabel} leaves a text field for '
          'the button of the heading beside it', (tester) async {
        await _open(
          tester,
          items: const [
            _alpha,
            _favorites,
            StratumMenuItem.textField(semanticLabel: 'Search'),
            _teams,
            _omega,
          ],
        );
        await tester.tap(find.byType(EditableText));
        await tester.pumpAndSettle();

        await _key(tester, key);

        expect(_hasFocusIn(_buttonOf(heading)), isTrue);
      });
    }

    testWidgets('keyboard and focus: opening, Home, End, and a typed character '
        'skip the button', (tester) async {
      await _open(tester, items: const [_favorites, _alpha, _omega, _teams]);
      expect(_hasFocusIn(_row('Alpha')), isTrue);

      await _key(tester, LogicalKeyboardKey.end);
      expect(_hasFocusIn(_row('Omega')), isTrue);
      await _key(tester, LogicalKeyboardKey.home);
      expect(_hasFocusIn(_row('Alpha')), isTrue);
      await _key(tester, LogicalKeyboardKey.keyF);
      expect(_hasFocusIn(_row('Alpha')), isTrue);
    });

    for (final (name, key, target) in [
      ('Home', LogicalKeyboardKey.home, 'Alpha'),
      ('End', LogicalKeyboardKey.end, 'Omega'),
      ('a typed character', LogicalKeyboardKey.keyO, 'Olive'),
    ]) {
      testWidgets('keyboard and focus: $name on the button moves to the row '
          '$target', (tester) async {
        await _open(
          tester,
          items: const [
            _alpha,
            StratumMenuItem.action(label: 'Orange'),
            _favorites,
            StratumMenuItem.action(label: 'Olive'),
            _omega,
          ],
        );
        await _key(tester, LogicalKeyboardKey.arrowDown);
        await _key(tester, LogicalKeyboardKey.arrowDown);
        expect(_hasFocusIn(_buttonOf('Favorites')), isTrue);

        await _key(tester, key);

        expect(_hasFocusIn(_row(target)), isTrue);
      });
    }

    testWidgets('keyboard and focus: a heading with no submenu takes no focus '
        'and no press itself', (tester) async {
      final menu = await _open(tester);

      await tester.tap(find.text('Favorites'));
      await tester.pumpAndSettle();

      expect(find.text(_detail), findsNothing);
      expect(_hasFocusIn(_row('Alpha')), isTrue);
      expect(menu.controller.isOpen, isTrue);
    });

    testWidgets('keyboard and focus: Tab from the button closes an anchored '
        'menu', (tester) async {
      final menu = await _open(tester);
      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(_hasFocusIn(_buttonOf('Favorites')), isTrue);

      await _key(tester, LogicalKeyboardKey.tab);

      expect(menu.controller.isOpen, isFalse);
      expect(_hasFocusIn(find.byKey(_afterKey)), isTrue);
    });

    for (final direction in TextDirection.values) {
      testWidgets('keyboard and focus: Left and Right Arrow on the button of a '
          'menu with nothing to close move nothing (${direction.name})', (
        tester,
      ) async {
        final menu = await _open(tester, textDirection: direction);
        await _key(tester, LogicalKeyboardKey.arrowDown);

        for (final key in [_towardStart(direction), _towardEnd(direction)]) {
          await _key(tester, key);

          expect(_hasFocusIn(_buttonOf('Favorites')), isTrue);
          expect(menu.controller.isOpen, isTrue);
        }
      });
    }
  });

  group('a menu with only disabled rows and headings with a more button', () {
    const items = [
      StratumMenuItem.action(label: 'Alpha', disabled: true),
      _favorites,
      _teams,
    ];

    testWidgets('keyboard and focus: an anchored menu opens on the first '
        "heading's button", (tester) async {
      await _open(tester, items: items);

      expect(_hasFocusIn(_buttonOf('Favorites')), isTrue);
    });

    testWidgets("keyboard and focus: a submenu opens on the first heading's "
        'button', (tester) async {
      await _open(
        tester,
        items: const [StratumMenuItem.action(label: 'Share', submenu: items)],
      );

      await _key(tester, LogicalKeyboardKey.arrowRight);

      expect(find.byType(MenuList), findsNWidgets(2));
      expect(_hasFocusIn(_buttonOf('Favorites')), isTrue);
    });

    testWidgets('keyboard and focus: Home, End, and a typed character on the '
        'button move nothing', (tester) async {
      await _open(tester, items: items);

      for (final key in [
        LogicalKeyboardKey.home,
        LogicalKeyboardKey.end,
        LogicalKeyboardKey.keyT,
      ]) {
        await _key(tester, key);

        expect(_hasFocusIn(_buttonOf('Favorites')), isTrue);
      }
    });

    for (final (cause, before) in [
      ('the focused row turns disabled', const [_alpha, _favorites]),
      ('the headings first arrive', [items.first]),
    ]) {
      testWidgets('keyboard and focus: when $cause, focus moves to the first '
          "heading's button", (tester) async {
        final menu = await _open(tester, items: before);

        menu.items.value = items;
        await tester.pumpAndSettle();

        expect(_hasFocusIn(_buttonOf('Favorites')), isTrue);
      });
    }
  });

  testWidgets('keyboard and focus: rows that finish loading leave focus on the '
      "heading's button, and Down Arrow goes to the first row after it", (
    tester,
  ) async {
    final menu = await _open(
      tester,
      settles: false,
      items: const [
        StratumMenuItem.action(label: 'Alpha', loading: true),
        _favorites,
        StratumMenuItem.action(label: 'Omega', loading: true),
      ],
    );
    expect(_hasFocusIn(_buttonOf('Favorites')), isTrue);

    menu.items.value = const [_alpha, _favorites, _omega];
    await tester.pumpAndSettle();
    expect(_hasFocusIn(_buttonOf('Favorites')), isTrue);

    await _key(tester, LogicalKeyboardKey.arrowDown);
    expect(_hasFocusIn(_row('Omega')), isTrue);
  });

  testWidgets('a click on a heading leaves a scrolled lazy menu with a text '
      'field where it was, with focus on no row', (tester) async {
    await _open(
      tester,
      isLazy: true,
      items: [
        for (var i = 0; i < 20; i++) StratumMenuItem.action(label: 'Row $i'),
        const StratumMenuItem.textField(semanticLabel: 'Search'),
        _favorites,
        for (var i = 20; i < 40; i++) StratumMenuItem.action(label: 'Row $i'),
      ],
    );
    final position =
        tester
            .state<ScrollableState>(
              find
                  .descendant(
                    of: find.byType(MenuList),
                    matching: find.byType(Scrollable),
                  )
                  .first,
            )
            .position
          ..jumpTo(800);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(EditableText));
    await tester.pumpAndSettle();
    final offset = position.pixels;
    expect(offset, greaterThan(500));

    await tester.tap(find.text('Favorites'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();

    expect(position.pixels, offset);
    expect(
      FocusManager.instance.primaryFocus?.debugLabel,
      isNot('MenuList row'),
    );
  });

  testWidgets('Done on a text field in a menu with no other row closes the '
      'keyboard and leaves it closed', (tester) async {
    await _open(
      tester,
      items: const [
        StratumMenuItem.textField(semanticLabel: 'Search'),
        _favorites,
      ],
    );
    await tester.tap(find.byType(EditableText));
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isTrue);

    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(tester.testTextInput.isVisible, isFalse);
  });

  testWidgets('keyboard and focus: an anchored menu with only disabled rows '
      'keeps focus inside it', (tester) async {
    final menu = await _open(
      tester,
      items: const [StratumMenuItem.action(label: 'Alpha', disabled: true)],
    );

    expect(_hasFocusIn(find.byKey(_triggerKey)), isFalse);
    expect(_hasFocusIn(find.byKey(_afterKey)), isFalse);

    await _key(tester, LogicalKeyboardKey.escape);

    expect(menu.controller.isOpen, isFalse);
    expect(_hasFocusIn(find.byKey(_triggerKey)), isTrue);
  });

  for (final direction in TextDirection.values) {
    testWidgets('keyboard and focus: the arrow toward the start on the button '
        'closes the submenu it sits in (${direction.name})', (tester) async {
      final menu = await _open(
        tester,
        textDirection: direction,
        items: const [
          StratumMenuItem.action(label: 'Share', submenu: [_alpha, _favorites]),
        ],
      );
      await _key(tester, _towardEnd(direction));
      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(_hasFocusIn(_buttonOf('Favorites')), isTrue);

      await _key(tester, _towardStart(direction));

      expect(find.byType(MenuList), findsOneWidget);
      expect(_hasFocusIn(_row('Share')), isTrue);
      expect(menu.controller.isOpen, isTrue);
    });
  }

  testWidgets('keyboard and focus: two headings that swap places keep their '
      'own buttons', (tester) async {
    final menu = await _open(tester, items: const [_alpha, _favorites, _teams]);
    await _key(tester, LogicalKeyboardKey.arrowDown);
    expect(_hasFocusIn(_buttonOf('Favorites')), isTrue);

    menu.items.value = const [_alpha, _teams, _favorites];
    await tester.pumpAndSettle();

    expect(
      tester.getTopLeft(_row('Teams')).dy,
      lessThan(tester.getTopLeft(_row('Favorites')).dy),
    );
    expect(_hasFocusIn(_buttonOf('Favorites')), isTrue);
  });

  testWidgets('keyboard and focus: Down Arrow reaches the button of a heading '
      'a lazy list has not built', (tester) async {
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
    expect(_row('Favorites'), findsNothing);

    await _key(tester, LogicalKeyboardKey.arrowDown);

    expect(_hasFocusIn(_buttonOf('Favorites')), isTrue);
    expect(
      tester
          .getRect(find.byType(MenuList))
          .contains(tester.getCenter(_buttonOf('Favorites'))),
      isTrue,
    );
  });

  testWidgets('screen reader: reads the heading, then a button named by its '
      'label', (tester) async {
    final handle = tester.ensureSemantics();
    for (final direction in TextDirection.values) {
      await _open(
        tester,
        textDirection: direction,
        items: const [
          _alpha,
          StratumMenuItem.groupHeading(
            'Favorites',
            badge: StratumMenuItemBadge.count(3),
            morePopover: Text(_detail),
            moreButtonLabel: 'More about Favorites',
          ),
          _omega,
        ],
      );

      expect(
        tester.getSemantics(find.bySemanticsLabel('Favorites')),
        matchesSemantics(label: 'Favorites', value: '3', isHeader: true),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('More about Favorites')),
        isSemantics(label: 'More about Favorites', isButton: true),
      );
      expect(
        tester.semantics
            .simulatedAccessibilityTraversal()
            .map((node) => node.label)
            .where((label) => label.contains('Favorites')),
        ['Favorites', 'More about Favorites'],
        reason: direction.name,
      );
      await tester.pumpWidget(const SizedBox());
    }
    handle.dispose();
  });

  group('the place of the more button in a group heading', () {
    for (final (platform, side, height) in [
      // A browser keeps the desktop size and height on every platform.
      (TargetPlatform.iOS, kIsWeb ? 24.0 : 44.0, kIsWeb ? 46.0 : 50.0),
      (TargetPlatform.android, kIsWeb ? 24.0 : 48.0, kIsWeb ? 46.0 : 52.0),
      (TargetPlatform.macOS, 24.0, 46.0),
    ]) {
      testWidgets('target size: takes ${side.toInt()} px on ${platform.name} '
          'inside the heading', (tester) async {
        _platform(platform);
        final handle = tester.ensureSemantics();
        await _open(tester, size: WidgetSize.large);

        final area = tester
            .getSemantics(find.bySemanticsLabel('More about Favorites'))
            .rect;
        final box = tester.getRect(_buttonOf('Favorites'));
        final heading = tester.getRect(_row('Favorites'));
        final drawn = _drawnRect(tester, 'Favorites');

        expect(area.size, Size.square(side));
        expect(box.size, Size.square(side));
        expect(heading.expandToInclude(box), heading);
        expect(drawn.size, const Size.square(24));
        expect(drawn.center.dy, tester.getCenter(find.text('Favorites')).dy);
        handle.dispose();
      });

      testWidgets('a large heading with a more button is ${height.toInt()} px '
          'high on ${platform.name}', (tester) async {
        _platform(platform);

        await _open(tester, size: WidgetSize.large);

        expect(tester.getSize(_row('Favorites')).height, height);
      });
    }

    testWidgets('target size: a tap on iOS inside the native tap area but '
        'outside the drawn button opens '
        '${kIsWeb ? 'nothing in a browser' : 'the popover'}', (tester) async {
      _platform(TargetPlatform.iOS);
      await _open(tester);

      await tester.tapAt(
        _drawnRect(tester, 'Favorites').center + const Offset(-20, 20),
      );
      await tester.pumpAndSettle();

      expect(find.text(_detail), kIsWeb ? findsNothing : findsOneWidget);
    });

    for (final (size, height) in [
      (WidgetSize.medium, 40.0),
      (WidgetSize.small, 32.0),
    ]) {
      testWidgets('a ${size.name} heading with a more button is '
          '${height.toInt()} px high on macOS, with the button on its line', (
        tester,
      ) async {
        _platform(TargetPlatform.macOS);

        await _open(tester, size: size);

        final drawn = _drawnRect(tester, 'Favorites');
        expect(tester.getSize(_row('Favorites')).height, height);
        expect(drawn.size, const Size.square(24));
        expect(drawn.center.dy, tester.getCenter(find.text('Favorites')).dy);
      });
    }

    for (final (platform, native) in [
      (TargetPlatform.iOS, 44.0),
      (TargetPlatform.android, 48.0),
    ]) {
      for (final (size, webHeight) in [
        (WidgetSize.small, 32.0),
        (WidgetSize.medium, 40.0),
      ]) {
        final side = kIsWeb ? 24.0 : native;
        testWidgets('target size: a ${size.name} heading outside a menu takes '
            '${side.toInt()} px on ${platform.name}, with the drawn button on '
            'its line', (tester) async {
          _platform(platform);
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            themedHost(
              SizedBox(
                width: 320,
                child: MenuItemRow(
                  item: _favorites,
                  size: size,
                  moreButton: const MenuMoreButton(
                    popover: Text(_detail),
                    semanticLabel: 'More about Favorites',
                  ),
                ),
              ),
            ),
          );

          final area = tester
              .getSemantics(find.bySemanticsLabel('More about Favorites'))
              .rect;
          final drawn = _drawnRect(tester, 'Favorites');
          expect(area.size, Size.square(side));
          expect(
            tester.getSize(_row('Favorites')).height,
            kIsWeb ? webHeight : side,
          );
          expect(drawn.size, const Size.square(24));
          expect(drawn.center.dy, tester.getCenter(find.text('Favorites')).dy);
          handle.dispose();
        });
      }
    }

    for (final direction in TextDirection.values) {
      testWidgets('sits at the end after the badge and the right slot '
          '(${direction.name})', (tester) async {
        await _open(
          tester,
          textDirection: direction,
          items: const [
            StratumMenuItem.groupHeading(
              'Favorites',
              badge: StratumMenuItemBadge.count(3),
              right: SizedBox(key: _slotKey, width: 40, height: 24),
              morePopover: Text(_detail),
              moreButtonLabel: 'More about Favorites',
            ),
            _alpha,
          ],
        );
        final space = StratumTheme.of(tester.element(_row('Favorites'))).space;
        final heading = tester.getRect(_row('Favorites'));
        final badge = tester.getRect(find.byType(StratumCounter));
        final slot = tester.getRect(find.byKey(_slotKey));
        final drawn = _drawnRect(tester, 'Favorites');
        final isLtr = direction == TextDirection.ltr;

        expect(
          isLtr ? heading.right - drawn.right : drawn.left - heading.left,
          space.md,
        );
        expect(
          isLtr ? drawn.left - slot.right : slot.left - drawn.right,
          space.xs2,
        );
        expect(
          isLtr ? slot.left - badge.right : badge.left - slot.right,
          space.xs2,
        );
        expect(drawn.center.dy, slot.center.dy);
      });
    }

    testWidgets('mouse cursor: a mouse on the button shows the enabled tap '
        'cursor', (tester) async {
      _platform(TargetPlatform.macOS);
      final menu = _Menu(const [_alpha, _favorites, _omega]);
      addTearDown(menu.dispose);
      await tester.pumpWidget(withCursorSentinel(_app(menu)));
      await tester.tap(find.byKey(_triggerKey));
      await tester.pumpAndSettle();

      expect(
        await cursorAt(tester, _drawnRect(tester, 'Favorites').center),
        enabledTapCursor,
      );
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
            morePopover: Text(_detail),
            moreButtonLabel: 'More about Favorites',
          ),
          _alpha,
        ],
      );
      final heading = tester.getRect(_row('Favorite people and teams'));

      expect(tester.takeException(), isNull);
      expect(
        heading.expandToInclude(tester.getRect(_buttonOf('Favorites'))),
        heading,
      );
    });
  });
}
