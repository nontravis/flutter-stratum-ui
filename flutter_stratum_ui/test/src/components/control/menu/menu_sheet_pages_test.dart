import 'dart:async';

import 'package:flutter/foundation.dart'
    show TargetPlatform, debugDefaultTargetPlatformOverride;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/semantics.dart' show SemanticsAction;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_pages.dart'
    show ModalPage, ModalPageHeaderScope, ModalPages;
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/stratum_popover_scope.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/back_button.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/modal_page_header.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_item_row.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_list.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_more_button.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/popup_menu.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/popover.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../../common/fakes/fake_stratum_theme.dart';

const _triggerKey = Key('trigger');
const _afterKey = Key('after');

/// The side padding of the first page's title row.
const _titleRowInset = 20.0;

/// The home route and the one route the sheet shows in.
const _routesWithSheet = 2;
const _routesWithHomeOnly = 1;

/// The routes on the navigator now, kept by [_Routes].
class _Routes extends NavigatorObserver {
  final Set<Route<Object?>> open = {};

  @override
  void didPush(Route<Object?> route, Route<Object?>? previousRoute) =>
      open.add(route);

  @override
  void didRemove(Route<Object?> route, Route<Object?>? previousRoute) =>
      open.remove(route);

  @override
  void didPop(Route<Object?> route, Route<Object?>? previousRoute) =>
      open.remove(route);
}

/// One open menu test: its controller, the rows pressed, and the routes.
class _Menu {
  new({required this.isRtl});

  final bool isRtl;
  final StratumOverlayController controller = StratumOverlayController();
  final List<String> pressed = [];

  /// Whether the 'Email' row of the submenu is disabled.
  final ValueNotifier<bool> isEmailDisabled = ValueNotifier(false);
  final _Routes routes = _Routes();

  /// The arrow key toward the end of the text.
  LogicalKeyboardKey get towardEnd =>
      isRtl ? LogicalKeyboardKey.arrowLeft : LogicalKeyboardKey.arrowRight;

  /// The arrow key toward the start of the text.
  LogicalKeyboardKey get towardStart =>
      isRtl ? LogicalKeyboardKey.arrowRight : LogicalKeyboardKey.arrowLeft;
}

List<StratumMenuItem> _items(_Menu menu) => [
  StratumMenuItem.action(
    label: 'Share',
    submenu: [
      const StratumMenuItem.action(label: 'Hidden', disabled: true),
      StratumMenuItem.action(
        label: 'Email',
        disabled: menu.isEmailDisabled.value,
        onPressed: () => menu.pressed.add('Email'),
      ),
      StratumMenuItem.action(
        label: 'More',
        submenu: [
          StratumMenuItem.action(
            label: 'Deep',
            onPressed: () => menu.pressed.add('Deep'),
          ),
        ],
      ),
    ],
  ),
  StratumMenuItem.action(
    label: 'Copy',
    onPressed: () => menu.pressed.add('Copy'),
  ),
];

Widget _app(
  _Menu menu, {
  String? sheetTitle,
  bool isLazy = false,
  bool useRootNavigator = true,
  List<StratumMenuItem> Function(_Menu menu) itemsOf = _items,
}) => StratumThemeApplication(
  themes: StratumThemeSet(light: fakeStratumTheme()),
  themeMode: ThemeMode.light,
  child: ModalPageHeaderScope(
    builder: buildModalPageHeader,
    child: WidgetsApp(
      color: const Color(0xFF000000),
      navigatorObservers: [menu.routes],
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
      builder: (context, child) => Directionality(
        textDirection: menu.isRtl ? TextDirection.rtl : TextDirection.ltr,
        child: child!,
      ),
      home: _nested(
        useRootNavigator: useRootNavigator,
        child: Align(
          alignment: AlignmentDirectional.topStart,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ValueListenableBuilder<bool>(
                valueListenable: menu.isEmailDisabled,
                builder: (context, _, _) => StratumPopupMenu(
                  triggerLabel: 'Edit',
                  sheetTitle: sheetTitle,
                  matchesTriggerWidth: isLazy,
                  useRootNavigator: useRootNavigator,
                  controller: menu.controller,
                  items: itemsOf(menu),
                  child: StratumInkWell(
                    key: _triggerKey,
                    onTap: () {},
                    child: const SizedBox.square(dimension: 48),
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
  ),
);

/// Wraps [child] in a nested navigator unless the sheet opens on the root one.
Widget _nested({required bool useRootNavigator, required Widget child}) =>
    useRootNavigator
    ? child
    : Navigator(
        onGenerateRoute: (settings) => PageRouteBuilder<void>(
          settings: settings,
          pageBuilder: (_, _, _) => child,
        ),
      );

/// Opens the menu in a sheet on a phone-sized window; focus lands on 'Share'.
Future<_Menu> _open(
  WidgetTester tester, {
  bool isRtl = false,
  String? sheetTitle,
  bool isLazy = false,
  bool useRootNavigator = true,
  List<StratumMenuItem> Function(_Menu menu) itemsOf = _items,
}) async {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final menu = _Menu(isRtl: isRtl);
  addTearDown(menu.controller.dispose);
  await tester.pumpWidget(
    _app(
      menu,
      sheetTitle: sheetTitle,
      isLazy: isLazy,
      useRootNavigator: useRootNavigator,
      itemsOf: itemsOf,
    ),
  );
  await tester.tap(find.byKey(_triggerKey));
  await tester.pumpAndSettle();
  return menu;
}

Finder _row(String label) => find.widgetWithText(MenuItemRow, label);

/// The title in the header of the shown page past the first.
Finder _headerTitle(String title) => find.descendant(
  of: find.byType(ModalPageHeader),
  matching: find.text(title),
);

Finder get _overlayMenu => find.descendant(
  of: find.byType(Overlay),
  matching: find.byWidgetPredicate(
    (widget) => widget is MenuList && !widget.isBare,
  ),
);

Finder get _shownList => find.descendant(
  of: find.byType(ModalLayout),
  matching: find.byType(MenuList),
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

/// Presses Tab, with Shift held when [isBackward].
Future<void> _pressTab(WidgetTester tester, {bool isBackward = false}) async {
  if (isBackward) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  if (isBackward) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
  await tester.pump();
}

Finder get _handle => find.byWidgetPredicate(
  (widget) => widget is ContainerLayout && widget.semantics?.label == 'Dismiss',
);

Finder get _backButton => find.byType(StratumBackButton);

/// Opens the 'Share' page by a tap and waits for it to settle.
Future<void> _openSharePage(WidgetTester tester) async {
  await tester.tap(_row('Share'));
  await tester.pumpAndSettle();
}

void _expectSharePage(_Menu menu) {
  expect(find.byType(ModalLayout), findsOneWidget);
  expect(menu.routes.open, hasLength(_routesWithSheet));
  expect(_headerTitle('Share'), findsOneWidget);
  expect(_row('Email'), findsOneWidget);
  expect(_overlayMenu, findsNothing);
}

void _expectFirstPage(_Menu menu) {
  expect(find.byType(ModalLayout), findsOneWidget);
  expect(menu.routes.open, hasLength(_routesWithSheet));
  expect(_row('Email'), findsNothing);
  expect(_row('Share'), findsOneWidget);
  expect(_hasFocusIn(_row('Share')), isTrue);
  expect(menu.pressed, isEmpty);
}

void main() {
  group('a submenu row in a sheet', () {
    for (final isRtl in [false, true]) {
      final mode = isRtl ? 'rtl' : 'ltr';

      testWidgets('a tap on the row opens its submenu as a page titled with '
          'its label, $mode', (tester) async {
        final menu = await _open(tester, isRtl: isRtl);
        await _openSharePage(tester);
        _expectSharePage(menu);
      });

      testWidgets('Enter on the row opens its submenu as a page, $mode', (
        tester,
      ) async {
        final menu = await _open(tester, isRtl: isRtl);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        _expectSharePage(menu);
      });

      testWidgets('Space on the row opens its submenu as a page, $mode', (
        tester,
      ) async {
        final menu = await _open(tester, isRtl: isRtl);
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pumpAndSettle();
        _expectSharePage(menu);
      });

      testWidgets('the arrow key toward the end of the text opens the submenu '
          'as a page, $mode', (tester) async {
        final menu = await _open(tester, isRtl: isRtl);
        await tester.sendKeyEvent(menu.towardEnd);
        await tester.pumpAndSettle();
        _expectSharePage(menu);
      });

      testWidgets('the arrow key toward the start of the text on a page row '
          'shows the first page with focus on the row, $mode', (tester) async {
        final menu = await _open(tester, isRtl: isRtl);
        await _openSharePage(tester);
        await tester.sendKeyEvent(menu.towardStart);
        await tester.pumpAndSettle();
        _expectFirstPage(menu);
      });
    }

    testWidgets('a parent rebuild with a changed submenu row shows it on the '
        'open page', (tester) async {
      final menu = await _open(tester);
      await _openSharePage(tester);
      expect(
        (tester.widget<MenuItemRow>(_row('Email')).item
                as StratumMenuItemAction)
            .disabled,
        isFalse,
      );

      menu.isEmailDisabled.value = true;
      await tester.pumpAndSettle();

      expect(
        (tester.widget<MenuItemRow>(_row('Email')).item
                as StratumMenuItemAction)
            .disabled,
        isTrue,
      );
    });

    for (final isRtl in [false, true]) {
      testWidgets('the arrow key toward the start keeps the page when a pop '
          'scope in it refuses, ${isRtl ? 'rtl' : 'ltr'}', (tester) async {
        var guardHeard = 0;
        final menu = await _open(
          tester,
          isRtl: isRtl,
          itemsOf: (menu) => [
            StratumMenuItem.action(
              label: 'Share',
              submenu: [
                const StratumMenuItem.action(label: 'Email'),
                StratumMenuItem.slot(
                  child: PopScope<Object?>(
                    canPop: false,
                    onPopInvokedWithResult: (didPop, _) {
                      if (!didPop) guardHeard++;
                    },
                    child: const SizedBox.shrink(),
                  ),
                ),
              ],
            ),
          ],
        );
        await _openSharePage(tester);

        await tester.sendKeyEvent(menu.towardStart);
        await tester.pumpAndSettle();

        expect(_headerTitle('Share'), findsOneWidget);
        expect(_row('Email'), findsOneWidget);
        expect(guardHeard, 1);
      });
    }

    testWidgets('a submenu changed while its page was closed shows the new '
        'rows when the page opens', (tester) async {
      final menu = await _open(tester);
      menu.isEmailDisabled.value = true;
      await tester.pumpAndSettle();

      await _openSharePage(tester);

      expect(
        (tester.widget<MenuItemRow>(_row('Email')).item
                as StratumMenuItemAction)
            .disabled,
        isTrue,
      );
    });

    testWidgets('hovering the row longer than the open delay opens nothing', (
      tester,
    ) async {
      final menu = await _open(tester);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(_row('Share')));
      await tester.pump(menuSubmenuOpenDelay * 2);
      await tester.pumpAndSettle();
      expect(_row('Email'), findsNothing);
      expect(find.byType(ModalLayout), findsOneWidget);
      expect(menu.routes.open, hasLength(_routesWithSheet));
      expect(_overlayMenu, findsNothing);
    });

    testWidgets('a submenu row on a page opens a further page titled with its '
        'label, still one route and one layout', (tester) async {
      final menu = await _open(tester);
      await _openSharePage(tester);
      await tester.tap(_row('More'));
      await tester.pumpAndSettle();
      expect(find.byType(ModalLayout), findsOneWidget);
      expect(menu.routes.open, hasLength(_routesWithSheet));
      expect(_headerTitle('More'), findsOneWidget);
      expect(_row('Deep'), findsOneWidget);
      expect(_overlayMenu, findsNothing);

      await tester.tap(find.byType(StratumBackButton));
      await tester.pumpAndSettle();
      expect(_headerTitle('Share'), findsOneWidget);
      expect(_hasFocusIn(_row('More')), isTrue);
    });

    testWidgets('the page header takes the same top-slot padding and fill in '
        'an untitled and a titled sheet', (tester) async {
      Future<_HeaderBox> headerBox(String? title) async {
        await _open(tester, sheetTitle: title);
        await _openSharePage(tester);
        final box =
            find
                    .ancestor(
                      of: find.byType(ModalPageHeader),
                      matching: find.byType(ContainerLayout),
                    )
                    .evaluate()
                    .first
                    .widget
                as ContainerLayout;
        final parts = _HeaderBox(
          box.style?.padding,
          box.style?.backgroundColor,
        );
        await tester.pumpWidget(const SizedBox());
        return parts;
      }

      final untitled = await headerBox(null);
      final titled = await headerBox('Actions');
      expect(untitled.fill, isNotNull);
      expect(titled.padding, untitled.padding);
      expect(titled.fill, untitled.fill);
    });

    testWidgets('the page header sits edge to edge in the sheet, so only the '
        "bar's own insets apply, and the first page's title row keeps its "
        'padding', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      await _open(tester, sheetTitle: 'Actions');
      final sheetLeft = tester.getTopLeft(find.byType(ModalLayout)).dx;
      final titleLeft = tester.getTopLeft(find.text('Actions')).dx;
      expect(titleLeft - sheetLeft, _titleRowInset);

      await _openSharePage(tester);
      final headerRect = tester.getRect(find.byType(ModalPageHeader));
      final backLeft = tester.getTopLeft(find.byType(StratumBackButton)).dx;
      final pageTop = tester.getRect(
        find
            .ancestor(
              of: find.byType(ModalPageHeader),
              matching: find.byType(ContainerLayout),
            )
            .first,
      );
      final backOffset = backLeft - headerRect.left;
      expect(headerRect.left, sheetLeft);
      expect(headerRect.height, 64);
      expect(headerRect.right, tester.getRect(find.byType(ModalLayout)).right);
      expect(headerRect.top, pageTop.top);

      await tester.pumpWidget(
        StratumThemeApplication(
          themes: StratumThemeSet(light: fakeStratumTheme()),
          themeMode: ThemeMode.light,
          child: WidgetsApp(
            color: const Color(0xFF000000),
            pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
              settings: settings,
              pageBuilder: (context, _, _) => builder(context),
            ),
            home: Align(
              alignment: AlignmentDirectional.topStart,
              child: SizedBox(
                width: 390,
                child: ModalPageHeader(title: 'Share', onBack: () {}),
              ),
            ),
          ),
        ),
      );
      final bareHeader = tester.getTopLeft(find.byType(ModalPageHeader)).dx;
      expect(
        tester.getTopLeft(find.byType(StratumBackButton)).dx - bareHeader,
        backOffset,
      );
    });

    testWidgets('a lazy menu scrolls the page list itself and the page body '
        'has no scroll wrapper', (tester) async {
      await _open(tester, isLazy: true);
      await _openSharePage(tester);
      expect(_shownList, findsOneWidget);
      expect(
        find.descendant(of: _shownList, matching: find.byType(Scrollable)),
        findsOneWidget,
      );
      expect(
        find.ancestor(of: _shownList, matching: find.byType(Scrollable)),
        findsNothing,
      );
    });

    testWidgets('a menu that is not lazy scrolls the page list itself and '
        'the page body has no scroll wrapper', (tester) async {
      await _open(tester);
      await _openSharePage(tester);
      expect(
        find.descendant(of: _shownList, matching: find.byType(Scrollable)),
        findsOneWidget,
      );
      expect(
        find.ancestor(of: _shownList, matching: find.byType(Scrollable)),
        findsNothing,
      );
    });

    testWidgets('primary focus is the first page row that is not disabled', (
      tester,
    ) async {
      await _open(tester);
      await _openSharePage(tester);
      expect(_hasFocusIn(_row('Email')), isTrue);
    });

    for (final (name, leave)
        in <(String, Future<void> Function(WidgetTester, _Menu))>[
          (
            'Esc',
            (tester, menu) => tester.sendKeyEvent(LogicalKeyboardKey.escape),
          ),
          (
            'the Android back',
            (tester, menu) => tester.binding.handlePopRoute(),
          ),
          (
            'the Back button',
            (tester, menu) => tester.tap(find.byType(StratumBackButton)),
          ),
        ]) {
      testWidgets('$name on a page shows the first page with focus on the '
          'row, the sheet still open', (tester) async {
        final menu = await _open(tester);
        await _openSharePage(tester);
        await leave(tester, menu);
        await tester.pumpAndSettle();
        _expectFirstPage(menu);
      });
    }

    testWidgets('picking a page row closes the sheet and runs that row', (
      tester,
    ) async {
      final menu = await _open(tester);
      await _openSharePage(tester);
      await tester.tap(_row('Email'));
      await tester.pumpAndSettle();
      expect(find.byType(ModalLayout), findsNothing);
      expect(menu.routes.open, hasLength(_routesWithHomeOnly));
      expect(menu.pressed, ['Email']);
      expect(menu.controller.isOpen, isFalse);
    });

    testWidgets('picking a row on a further page closes the whole sheet', (
      tester,
    ) async {
      final menu = await _open(tester);
      await _openSharePage(tester);
      await tester.tap(_row('More'));
      await tester.pumpAndSettle();
      await tester.tap(_row('Deep'));
      await tester.pumpAndSettle();
      expect(find.byType(ModalLayout), findsNothing);
      expect(menu.pressed, ['Deep']);
    });

    final closers = <(String, Future<void> Function(WidgetTester tester))>[
      (
        'a drag to hidden',
        (tester) =>
            tester.fling(find.byType(ModalLayout), const Offset(0, 400), 3000),
      ),
      (
        'a handle tap',
        (tester) async {
          final semantics = tester.ensureSemantics();
          final handle = tester.getSemantics(
            find.byWidgetPredicate(
              (widget) =>
                  widget is ContainerLayout &&
                  widget.semantics?.label == 'Dismiss',
            ),
          );
          tester.semantics.performAction(
            find.semantics.byPredicate((node) => node.id == handle.id),
            SemanticsAction.tap,
          );
          semantics.dispose();
        },
      ),
      ('a scrim tap', (tester) => tester.tapAt(const Offset(5, 5))),
    ];
    for (final (name, close) in closers) {
      testWidgets('$name on a page closes the whole sheet with no row run and '
          'focus returns as from the first page', (tester) async {
        Future<(bool, bool)> focusAfter({required bool onPage}) async {
          final menu = await _open(tester);
          if (onPage) await _openSharePage(tester);
          await close(tester);
          await tester.pumpAndSettle();
          expect(find.byType(ModalLayout), findsNothing);
          expect(menu.pressed, isEmpty);
          expect(menu.controller.isOpen, isFalse);
          final result = (
            _hasFocusIn(find.byKey(_triggerKey)),
            _hasFocusIn(find.byKey(_afterKey)),
          );
          await tester.pumpWidget(const SizedBox());
          return result;
        }

        final fromFirst = await focusAfter(onPage: false);
        final fromPage = await focusAfter(onPage: true);
        expect(fromPage, fromFirst);
      });
    }

    for (final useRoot in [true, false]) {
      final host = 'a sheet opened with useRootNavigator $useRoot';

      Future<_Menu> openPage(WidgetTester tester, {bool isRtl = false}) async {
        final menu = await _open(
          tester,
          isRtl: isRtl,
          useRootNavigator: useRoot,
        );
        await _openSharePage(tester);
        return menu;
      }

      testWidgets('keyboard and focus: Shift+Tab from a page row reaches the '
          'Back button and the sheet stays open, with $host', (tester) async {
        final menu = await openPage(tester);

        await _pressTab(tester, isBackward: true);
        await tester.pumpAndSettle();

        expect(_hasFocusIn(_backButton), isTrue);
        expect(find.byType(ModalLayout), findsOneWidget);
        expect(menu.pressed, isEmpty);
      });

      for (final isRtl in [false, true]) {
        final mode = isRtl ? 'right-to-left text' : 'left-to-right text';

        testWidgets('keyboard and focus: Tab on a page under $mode goes Back '
            'button, list, handle, then wraps, with $host', (tester) async {
          await openPage(tester, isRtl: isRtl);
          await _pressTab(tester, isBackward: true);
          expect(_hasFocusIn(_backButton), isTrue);

          await _pressTab(tester);
          expect(_hasFocusIn(_shownList), isTrue);
          expect(_hasFocusIn(_row('Email')), isTrue);
          await _pressTab(tester);
          expect(_hasFocusIn(_handle), isTrue);
          await _pressTab(tester);
          expect(_hasFocusIn(_backButton), isTrue);
          await tester.pumpAndSettle();

          expect(find.byType(ModalLayout), findsOneWidget);
          expect(_hasFocusIn(find.byKey(_afterKey)), isFalse);
        });
      }

      testWidgets('keyboard and focus: a page row list takes one Tab stop, '
          'with $host', (tester) async {
        await openPage(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();
        expect(_hasFocusIn(_row('More')), isTrue);

        await _pressTab(tester);
        expect(_hasFocusIn(_handle), isTrue);
        await _pressTab(tester, isBackward: true);

        expect(_hasFocusIn(_row('More')), isTrue);
      });

      testWidgets('keyboard and focus: a page row list takes one Tab stop with '
          'no stop around the list, on a desktop platform, with $host', (
        tester,
      ) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        await openPage(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();
        expect(_hasFocusIn(_row('More')), isTrue);

        await _pressTab(tester);
        expect(_hasFocusIn(_handle), isTrue);
        await _pressTab(tester, isBackward: true);
        expect(_hasFocusIn(_row('More')), isTrue);

        await _pressTab(tester, isBackward: true);
        expect(_hasFocusIn(_backButton), isTrue);
      });

      testWidgets('keyboard and focus: after a page pops, Tab back into the '
          'list lands on the row that opened it, with $host', (tester) async {
        await _open(
          tester,
          useRootNavigator: useRoot,
          itemsOf: (menu) => [
            const StratumMenuItem.action(label: 'Copy'),
            ..._items(menu).take(1),
          ],
        );
        await tester.tap(_row('Share'));
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
        await tester.pumpAndSettle();
        expect(find.byType(ModalLayout), findsOneWidget);
        expect(_row('Email'), findsNothing);
        expect(_hasFocusIn(_row('Share')), isTrue);

        await _pressTab(tester);
        expect(_hasFocusIn(_handle), isTrue);
        await _pressTab(tester, isBackward: true);
        expect(_hasFocusIn(_row('Share')), isTrue);

        await _pressTab(tester);
        expect(_hasFocusIn(_handle), isTrue);
        await _pressTab(tester);
        expect(_hasFocusIn(_row('Share')), isTrue);
      });

      testWidgets('keyboard and focus: rows that arrive on a page leave focus '
          'on the Back button when the user moved there, with $host', (
        tester,
      ) async {
        final menu = await _open(
          tester,
          useRootNavigator: useRoot,
          itemsOf: (menu) => [
            StratumMenuItem.action(
              label: 'Share',
              submenu: [
                StratumMenuItem.action(
                  label: 'Email',
                  disabled: menu.isEmailDisabled.value,
                ),
              ],
            ),
          ],
        );
        await _openSharePage(tester);
        expect(_hasFocusIn(_row('Email')), isTrue);
        menu.isEmailDisabled.value = true;
        await tester.pumpAndSettle();
        expect(_hasFocusIn(_handle), isTrue);
        await _pressTab(tester, isBackward: true);
        expect(_hasFocusIn(_backButton), isTrue);

        menu.isEmailDisabled.value = false;
        await tester.pumpAndSettle();

        expect(_hasFocusIn(_backButton), isTrue);
        expect(_hasFocusIn(_row('Email')), isFalse);
      });
    }
  });

  group('a more button in a sheet', () {
    Future<_Menu> openMore(WidgetTester tester, {bool isRtl = false}) =>
        _open(tester, isRtl: isRtl, itemsOf: _moreItems);

    void expectMorePage(_Menu menu) {
      expect(find.byType(ModalLayout), findsOneWidget);
      expect(menu.routes.open, hasLength(_routesWithSheet));
      expect(_headerTitle('Item'), findsOneWidget);
      expect(find.text(_closeLabel), findsOneWidget);
      expect(find.byType(StratumPopover), findsNothing);
      expect(_overlayMenu, findsNothing);
    }

    testWidgets('a tap on it opens its content as a page titled with the '
        'row label in the same layout', (tester) async {
      final menu = await openMore(tester);
      await tester.tap(_moreButton);
      await tester.pumpAndSettle();
      expectMorePage(menu);
    });

    for (final (name, key) in [
      ('Enter', LogicalKeyboardKey.enter),
      ('Space', LogicalKeyboardKey.space),
    ]) {
      testWidgets('$name on it opens its content as a page', (tester) async {
        final menu = await openMore(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();
        expectMorePage(menu);
      });
    }

    testWidgets('the content close shows the first page with the sheet open '
        'and focus on the more button', (tester) async {
      final menu = await openMore(tester);
      await tester.tap(_moreButton);
      await tester.pumpAndSettle();
      await tester.tap(find.text(_closeLabel));
      await tester.pumpAndSettle();
      expect(find.byType(ModalLayout), findsOneWidget);
      expect(menu.routes.open, hasLength(_routesWithSheet));
      expect(find.text(_closeLabel), findsNothing);
      expect(_row('Item'), findsOneWidget);
      expect(_hasFocusIn(find.byType(MenuMoreButton)), isTrue);
    });

    testWidgets('a row picked in the content runs the row and the list '
        'close, then closes the whole sheet', (tester) async {
      final menu = await openMore(tester);
      await tester.tap(_moreButton);
      await tester.pumpAndSettle();
      await tester.tap(_row('Archive'));
      await tester.pumpAndSettle();
      expect(menu.pressed, ['Archive', 'onClose']);
      expect(find.byType(ModalLayout), findsNothing);
      expect(menu.routes.open, hasLength(_routesWithHomeOnly));
      expect(menu.controller.isOpen, isFalse);
    });

    testWidgets('the content close twice in one frame leaves only its own '
        'page', (tester) async {
      final menu = await openMore(tester);
      await tester.tap(_row('Share'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('More about Nested'));
      await tester.pumpAndSettle();
      expect(_headerTitle('Nested'), findsOneWidget);

      await tester.tap(find.text(_closeLabel));
      await tester.tap(find.text(_closeLabel));
      await tester.pumpAndSettle();

      expect(_headerTitle('Share'), findsOneWidget);
      expect(_row('Nested'), findsOneWidget);
      expect(find.byType(ModalLayout), findsOneWidget);
      expect(menu.routes.open, hasLength(_routesWithSheet));
    });

    testWidgets('the content close keeps its page when a pop scope in it '
        'refuses', (tester) async {
      var guardHeard = 0;
      final menu = await _open(
        tester,
        itemsOf: (menu) => [
          StratumMenuItem.action(
            label: 'Item',
            morePopover: PopScope<Object?>(
              canPop: false,
              onPopInvokedWithResult: (didPop, _) {
                if (!didPop) guardHeard++;
              },
              child: _MoreContent(menu: menu),
            ),
            moreButtonLabel: _moreLabel,
          ),
        ],
      );
      await tester.tap(_moreButton);
      await tester.pumpAndSettle();

      await tester.tap(find.text(_closeLabel));
      await tester.pumpAndSettle();

      expectMorePage(menu);
      expect(guardHeard, 1);
    });

    testWidgets('the content close after a deeper page was pushed keeps the '
        'deeper page', (tester) async {
      late VoidCallback closeContent;
      late ModalPages pages;
      await _open(
        tester,
        itemsOf: (menu) => [
          StratumMenuItem.action(
            label: 'Item',
            morePopover: Builder(
              builder: (context) {
                closeContent = StratumPopoverScope.maybeOf(context)!.close;
                pages = ModalPages.of(context);
                return const Text('content');
              },
            ),
            moreButtonLabel: _moreLabel,
          ),
        ],
      );
      await tester.tap(_moreButton);
      await tester.pumpAndSettle();
      unawaited(
        pages.push<void>(
          const ModalPage(title: 'Deeper', body: Text('deeper body')),
        ),
      );
      await tester.pumpAndSettle();

      closeContent();
      await tester.pumpAndSettle();

      expect(_headerTitle('Deeper'), findsOneWidget);
      expect(find.text('deeper body'), findsOneWidget);
    });

    testWidgets('a parent rebuild with other popover content shows it on the '
        'open page', (tester) async {
      final menu = await _open(
        tester,
        itemsOf: (menu) => [
          StratumMenuItem.action(
            label: 'Item',
            morePopover: Text(
              menu.isEmailDisabled.value ? 'content B' : 'content A',
            ),
            moreButtonLabel: _moreLabel,
          ),
        ],
      );
      await tester.tap(_moreButton);
      await tester.pumpAndSettle();
      expect(find.text('content A'), findsOneWidget);

      menu.isEmailDisabled.value = true;
      await tester.pumpAndSettle();

      expect(find.text('content B'), findsOneWidget);
      expect(find.text('content A'), findsNothing);
    });

    testWidgets('focus lands on a stop of the page content on open', (
      tester,
    ) async {
      await openMore(tester);
      await tester.tap(_moreButton);
      await tester.pumpAndSettle();
      expect(_hasFocusIn(find.byType(StratumButton)), isTrue);
    });

    for (final (name, leave) in <(String, Future<void> Function(WidgetTester))>[
      ('Esc', (tester) => tester.sendKeyEvent(LogicalKeyboardKey.escape)),
      ('the Android back', (tester) => tester.binding.handlePopRoute()),
      (
        'the Back button',
        (tester) => tester.tap(find.byType(StratumBackButton)),
      ),
    ]) {
      testWidgets('$name on the page shows the first page with the sheet '
          'open and focus on the more button', (tester) async {
        final menu = await openMore(tester);
        await tester.tap(_moreButton);
        await tester.pumpAndSettle();
        await leave(tester);
        await tester.pumpAndSettle();
        expect(find.byType(ModalLayout), findsOneWidget);
        expect(menu.routes.open, hasLength(_routesWithSheet));
        expect(find.text(_closeLabel), findsNothing);
        expect(_hasFocusIn(find.byType(MenuMoreButton)), isTrue);
      });
    }

    testWidgets('a row picked in the content completes the sheet future', (
      tester,
    ) async {
      final menu = await openMore(tester);
      await tester.tap(_moreButton);
      await tester.pumpAndSettle();
      await tester.tap(_row('Archive'));
      await tester.pumpAndSettle();
      expect(menu.controller.isOpen, isFalse);
      expect(find.byType(MenuMoreButton), findsNothing);
    });

    for (final isRtl in [false, true]) {
      testWidgets('on a page row, the arrow key toward the start moves focus '
          'from the more button to the row, then pops the page, '
          '${isRtl ? 'rtl' : 'ltr'}', (tester) async {
        final menu = await openMore(tester, isRtl: isRtl);
        await tester.tap(_row('Share'));
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(menu.towardEnd);
        await tester.pumpAndSettle();
        expect(_hasFocusIn(find.byType(MenuMoreButton)), isTrue);

        await tester.sendKeyEvent(menu.towardStart);
        await tester.pumpAndSettle();
        expect(_hasFocusIn(_row('Nested')), isTrue);
        expect(_headerTitle('Share'), findsOneWidget);

        await tester.sendKeyEvent(menu.towardStart);
        await tester.pumpAndSettle();
        expect(_headerTitle('Share'), findsNothing);
        expect(_row('Share'), findsOneWidget);
        expect(_hasFocusIn(_row('Share')), isTrue);
      });
    }
  });

  group('a row with a submenu and a more button in a sheet', () {
    Future<_Menu> openBoth(WidgetTester tester, {bool isRtl = false}) =>
        _open(tester, isRtl: isRtl, itemsOf: _bothItems);

    bool isRowFocused() =>
        _hasFocusIn(_row('Share')) && !_hasFocusIn(find.byType(MenuMoreButton));

    for (final (name, press) in <(String, Future<void> Function(WidgetTester))>[
      ('a tap', (tester) => tester.tap(find.text('Share'))),
      ('Enter', (tester) => tester.sendKeyEvent(LogicalKeyboardKey.enter)),
      ('Space', (tester) => tester.sendKeyEvent(LogicalKeyboardKey.space)),
    ]) {
      testWidgets('a row with both parts opens its submenu as a page titled '
          'with its label, by $name', (tester) async {
        final menu = await openBoth(tester);

        await press(tester);
        await tester.pumpAndSettle();

        _expectSharePage(menu);
      });
    }

    for (final isRtl in [false, true]) {
      testWidgets('the arrow toward the end reaches the button, then opens the '
          "submenu's page, and popping it returns focus to the row, "
          '${isRtl ? 'rtl' : 'ltr'}', (tester) async {
        final menu = await openBoth(tester, isRtl: isRtl);

        await tester.sendKeyEvent(menu.towardEnd);
        await tester.pumpAndSettle();
        expect(_hasFocusIn(find.byType(MenuMoreButton)), isTrue);
        expect(_row('Email'), findsNothing);

        await tester.sendKeyEvent(menu.towardEnd);
        await tester.pumpAndSettle();
        _expectSharePage(menu);

        await tester.sendKeyEvent(menu.towardStart);
        await tester.pumpAndSettle();
        _expectFirstPage(menu);
        expect(isRowFocused(), isTrue);
      });
    }

    testWidgets('the button of a row with both parts opens its content as a '
        'page, and popping it returns focus to the button', (tester) async {
      final menu = await openBoth(tester);

      await tester.tap(_moreButton);
      await tester.pumpAndSettle();

      expect(_headerTitle('Share'), findsOneWidget);
      expect(find.text(_closeLabel), findsOneWidget);
      expect(find.byType(StratumPopover), findsNothing);
      expect(menu.routes.open, hasLength(_routesWithSheet));

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(find.text(_closeLabel), findsNothing);
      expect(_hasFocusIn(find.byType(MenuMoreButton)), isTrue);
    });
  });

  group("a heading's more button in a sheet", () {
    Future<_Menu> openHeading(WidgetTester tester, {bool isRtl = false}) =>
        _open(tester, isRtl: isRtl, itemsOf: _headingItems);

    for (final (name, press) in <(String, Future<void> Function(WidgetTester))>[
      ('a tap', (tester) => tester.tap(_headingButton)),
      (
        'Enter',
        (tester) async {
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
          await tester.pump();
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        },
      ),
      (
        'Space',
        (tester) async {
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
          await tester.pump();
          await tester.sendKeyEvent(LogicalKeyboardKey.space);
        },
      ),
    ]) {
      testWidgets("a heading's more button opens its content as a page titled "
          "with the heading's label, by $name", (tester) async {
        final menu = await openHeading(tester);

        await press(tester);
        await tester.pumpAndSettle();

        expect(find.byType(ModalLayout), findsOneWidget);
        expect(menu.routes.open, hasLength(_routesWithSheet));
        expect(_headerTitle('Favorites'), findsOneWidget);
        expect(find.text(_closeLabel), findsOneWidget);
        expect(find.byType(StratumPopover), findsNothing);
        expect(_overlayMenu, findsNothing);
      });
    }

    for (final (name, leave) in <(String, Future<void> Function(WidgetTester))>[
      ('Esc', (tester) => tester.sendKeyEvent(LogicalKeyboardKey.escape)),
      ('the Back button', (tester) => tester.tap(_backButton)),
    ]) {
      testWidgets("popping that page returns focus to the heading's button, by "
          '$name', (tester) async {
        final menu = await openHeading(tester);
        await tester.tap(_headingButton);
        await tester.pumpAndSettle();
        expect(_headerTitle('Favorites'), findsOneWidget);

        await leave(tester);
        await tester.pumpAndSettle();

        expect(find.byType(ModalLayout), findsOneWidget);
        expect(menu.routes.open, hasLength(_routesWithSheet));
        expect(find.text(_closeLabel), findsNothing);
        expect(_hasFocusIn(find.byType(MenuMoreButton)), isTrue);
      });
    }

    for (final isRtl in [false, true]) {
      testWidgets("the arrow toward the start on a heading's button pops the "
          'page it sits on, ${isRtl ? 'rtl' : 'ltr'}', (tester) async {
        final menu = await openHeading(tester, isRtl: isRtl);
        await _openSharePage(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();
        expect(_hasFocusIn(find.byType(MenuMoreButton)), isTrue);

        await tester.sendKeyEvent(menu.towardStart);
        await tester.pumpAndSettle();

        expect(_headerTitle('Share'), findsNothing);
        expect(find.byType(ModalLayout), findsOneWidget);
        expect(_hasFocusIn(_row('Share')), isTrue);
      });
    }

    testWidgets('keyboard and focus: a page with only disabled rows and a '
        "heading's button opens on that button", (tester) async {
      await _open(
        tester,
        itemsOf: (menu) => [
          StratumMenuItem.action(
            label: 'Share',
            submenu: [
              const StratumMenuItem.action(label: 'Email', disabled: true),
              _heading(menu),
            ],
          ),
        ],
      );

      await _openSharePage(tester);

      expect(_headerTitle('Share'), findsOneWidget);
      expect(_hasFocusIn(find.byType(MenuMoreButton)), isTrue);
    });
  });

  group('a heading with a submenu in a sheet', () {
    void expectFavoritesPage(_Menu menu) {
      expect(find.byType(ModalLayout), findsOneWidget);
      expect(menu.routes.open, hasLength(_routesWithSheet));
      expect(_headerTitle('Favorites'), findsOneWidget);
      expect(_hasFocusIn(_row('Email')), isTrue);
      expect(_overlayMenu, findsNothing);
    }

    void expectBackOnHeading() {
      expect(_row('Email'), findsNothing);
      expect(find.byType(ModalLayout), findsOneWidget);
      expect(_hasFocusIn(_row('Favorites')), isTrue);
      expect(
        find.byType(MenuMoreButton).evaluate().isEmpty ||
            !_hasFocusIn(find.byType(MenuMoreButton)),
        isTrue,
      );
    }

    for (final (name, isRtl, press)
        in <(String, bool, Future<void> Function(WidgetTester, _Menu))>[
          ('a tap', false, (tester, _) => tester.tap(find.text('Favorites'))),
          (
            'Enter',
            false,
            (tester, _) => tester.sendKeyEvent(LogicalKeyboardKey.enter),
          ),
          (
            'Space',
            false,
            (tester, _) => tester.sendKeyEvent(LogicalKeyboardKey.space),
          ),
          for (final isRtl in [false, true])
            (
              'the arrow toward the end, ${isRtl ? 'rtl' : 'ltr'}',
              isRtl,
              (tester, menu) => tester.sendKeyEvent(menu.towardEnd),
            ),
        ]) {
      testWidgets("a heading's submenu opens as a page titled with the "
          "heading's label, and popping it returns focus to the heading, by "
          '$name', (tester) async {
        final menu = await _open(
          tester,
          isRtl: isRtl,
          itemsOf: (_) => const [
            StratumMenuItem.groupHeading(
              'Favorites',
              submenu: [StratumMenuItem.action(label: 'Email')],
            ),
            StratumMenuItem.action(label: 'Copy'),
          ],
        );

        await press(tester, menu);
        await tester.pumpAndSettle();
        expectFavoritesPage(menu);
        await tester.sendKeyEvent(menu.towardStart);
        await tester.pumpAndSettle();

        expectBackOnHeading();
      });
    }

    testWidgets('a heading with both parts reaches its button, then opens the '
        "submenu's page", (tester) async {
      final menu = await _open(tester, itemsOf: _bothHeadingItems);

      await tester.sendKeyEvent(menu.towardEnd);
      await tester.pumpAndSettle();
      expect(_hasFocusIn(find.byType(MenuMoreButton)), isTrue);
      await tester.sendKeyEvent(menu.towardEnd);
      await tester.pumpAndSettle();
      expectFavoritesPage(menu);
      await tester.sendKeyEvent(menu.towardStart);
      await tester.pumpAndSettle();

      expectBackOnHeading();
    });

    testWidgets('the button of a heading with both parts opens its own page', (
      tester,
    ) async {
      await _open(tester, itemsOf: _bothHeadingItems);

      await tester.tap(_headingButton);
      await tester.pumpAndSettle();

      expect(_headerTitle('Favorites'), findsOneWidget);
      expect(find.text(_closeLabel), findsOneWidget);
      expect(_row('Email'), findsNothing);
      expect(find.byType(StratumPopover), findsNothing);
    });
  });

  group('a mouse press on a more button in a sheet', () {
    // Frame by frame, as a page covers its row before a rest on it ends.
    Future<void> pumpFrames(WidgetTester tester) async {
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
    }

    /// Enters the row of [button] and presses the button before a rest.
    Future<TestGesture> press(WidgetTester tester, Finder button) async {
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      final center = tester.getCenter(button);
      await mouse.moveTo(center);
      await tester.pump(menuHoverRest ~/ 4);
      await mouse.down(center);
      await mouse.up();
      return mouse;
    }

    for (final (name, itemsOf, label, other) in [
      ('a row with both parts', _bothItems, _moreLabel, 'Copy'),
      ('a row with only a more button', _moreItems, _moreLabel, 'Share'),
      ('a group heading', _headingItems, _headingMoreLabel, 'Share'),
    ]) {
      Finder button() => find.bySemanticsLabel(label);

      void expectBackOnButton(_Menu menu) {
        expect(find.text(_closeLabel), findsNothing);
        expect(menu.controller.isOpen, isTrue);
        expect(_hasFocusIn(button()), isTrue);
      }

      testWidgets('keyboard and focus: Esc returns focus to the button of '
          '$name under a still pointer', (tester) async {
        final menu = await _open(tester, itemsOf: itemsOf);
        await press(tester, button());
        await pumpFrames(tester);
        expect(find.text(_closeLabel), findsOneWidget);

        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await pumpFrames(tester);

        expectBackOnButton(menu);
      });

      testWidgets('keyboard and focus: Esc returns focus to the button of '
          '$name when another row comes back under the pointer', (
        tester,
      ) async {
        final menu = await _open(tester, itemsOf: itemsOf);
        final otherRow = tester.getCenter(_row(other));
        final mouse = await press(tester, button());
        await pumpFrames(tester);
        await mouse.moveTo(otherRow);
        await pumpFrames(tester);

        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await pumpFrames(tester);

        expectBackOnButton(menu);
      });

      testWidgets('keyboard and focus: the pointer on another row as the page '
          'of $name slides in changes nothing under the page', (tester) async {
        final menu = await _open(tester, itemsOf: itemsOf);
        final mouse = await press(tester, button());
        await tester.pump();
        await mouse.moveTo(tester.getCenter(_row(other)));
        await pumpFrames(tester);
        expect(find.text(_closeLabel), findsOneWidget);

        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await pumpFrames(tester);

        expectBackOnButton(menu);
      });
    }

    testWidgets('a rest moves focus again once the pointer moves after the '
        'page closed, on the same row and on another', (tester) async {
      await _open(tester, itemsOf: _bothItems);
      final mouse = await press(tester, _moreButton);
      await pumpFrames(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await pumpFrames(tester);
      expect(_hasFocusIn(_moreButton), isTrue);

      await mouse.moveBy(const Offset(-1, 0));
      await tester.pump(menuHoverRest);
      expect(_hasFocusIn(_moreButton), isFalse);
      expect(_hasFocusIn(_row('Share')), isTrue);

      await mouse.moveTo(tester.getCenter(_row('Copy')));
      await tester.pump(menuHoverRest);
      expect(_hasFocusIn(_row('Copy')), isTrue);
    });
  });
}

/// A heading whose more button shows the same content as a row's does.
StratumMenuItem _heading(_Menu menu) => StratumMenuItem.groupHeading(
  'Favorites',
  morePopover: _MoreContent(menu: menu),
  moreButtonLabel: _headingMoreLabel,
);

List<StratumMenuItem> _headingItems(_Menu menu) => [
  StratumMenuItem.action(
    label: 'Share',
    submenu: [
      const StratumMenuItem.action(label: 'Email'),
      _heading(menu),
    ],
  ),
  _heading(menu),
];

/// A heading with both a submenu and a more button, above a row.
List<StratumMenuItem> _bothHeadingItems(_Menu menu) => [
  StratumMenuItem.groupHeading(
    'Favorites',
    submenu: const [StratumMenuItem.action(label: 'Email')],
    morePopover: _MoreContent(menu: menu),
    moreButtonLabel: _headingMoreLabel,
  ),
  const StratumMenuItem.action(label: 'Copy'),
];

const _headingMoreLabel = 'More about Favorites';

Finder get _headingButton => find.bySemanticsLabel(_headingMoreLabel);

const _moreLabel = 'More about Item';
const _closeLabel = 'Close actions';

/// What a more button's page shows: a closing button and a list of one row.
class _MoreContent extends StatefulWidget {
  const new({required this.menu});

  final _Menu menu;

  @override
  State<_MoreContent> createState() => _MoreContentState();
}

class _MoreContentState extends State<_MoreContent> {
  final FocusScopeNode _node = FocusScopeNode(skipTraversal: true);

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Builder(
        builder: (context) => StratumButton(
          label: _closeLabel,
          onPressed: () => StratumPopoverScope.maybeOf(context)?.close(),
        ),
      ),
      MenuList(
        items: [
          StratumMenuItem.action(
            label: 'Archive',
            onPressed: () => widget.menu.pressed.add('Archive'),
          ),
        ],
        size: WidgetSize.medium,
        scopeNode: _node,
        semanticLabel: 'Item actions',
        isBare: true,
        onClose: () => widget.menu.pressed.add('onClose'),
      ),
    ],
  );
}

List<StratumMenuItem> _moreItems(_Menu menu) => [
  StratumMenuItem.action(
    label: 'Item',
    morePopover: _MoreContent(menu: menu),
    moreButtonLabel: _moreLabel,
  ),
  StratumMenuItem.action(
    label: 'Share',
    submenu: [
      StratumMenuItem.action(
        label: 'Nested',
        morePopover: _MoreContent(menu: menu),
        moreButtonLabel: 'More about Nested',
      ),
    ],
  ),
];

/// A row with both a submenu and a more button.
List<StratumMenuItem> _bothItems(_Menu menu) => [
  StratumMenuItem.action(
    label: 'Share',
    submenu: const [StratumMenuItem.action(label: 'Email')],
    morePopover: _MoreContent(menu: menu),
    moreButtonLabel: _moreLabel,
  ),
  const StratumMenuItem.action(label: 'Copy'),
];

Finder get _moreButton => find.bySemanticsLabel(_moreLabel);

/// The fill and padding of a page header's top box.
class _HeaderBox {
  const new(this.padding, this.fill);

  final EdgeInsetsGeometry? padding;
  final Color? fill;
}
