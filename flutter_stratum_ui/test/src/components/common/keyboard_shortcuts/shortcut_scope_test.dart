import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_resolution.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope_bridge.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/popup_menu.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../fakes/fake_stratum_theme.dart';

const _triggerKey = Key('trigger');
const _screenFocusKey = Key('screen focus');

/// Counts the runs of each shortcut id.
class _Runs {
  final Map<String, int> _counts = {};

  int of(String id) => _counts[id] ?? 0;

  void _count(String id) => _counts[id] = of(id) + 1;

  /// A shortcut [id] on primary plus [character] that counts its runs.
  StratumKeyboardShortcut shortcut(String id, {String character = 'S'}) =>
      StratumKeyboardShortcut(
        id: id,
        keys: [const StratumKey.primary(), StratumKey.character(character)],
        onInvoked: () => _counts[id] = of(id) + 1,
      );
}

void _view(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// An app with [appShortcuts] in a scope above its navigator and [home] as its
/// first page.
Widget _app({
  required Widget home,
  List<StratumKeyboardShortcut> appShortcuts = const [],
}) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  builder: (context, child) => StratumThemeApplication(
    themes: defaultThemeSet,
    themeMode: ThemeMode.light,
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: StratumShortcutScope(shortcuts: appShortcuts, child: child!),
    ),
  ),
  home: home,
);

/// A screen whose [shortcuts] scope holds a focused box.
Widget _screen(List<StratumKeyboardShortcut> shortcuts, {Widget? extra}) =>
    StratumShortcutScope(
      shortcuts: shortcuts,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Focus(
            key: _screenFocusKey,
            autofocus: true,
            child: SizedBox.square(dimension: 10),
          ),
          ?extra,
        ],
      ),
    );

/// A popup menu whose trigger opens two plain rows.
Widget _menu(StratumOverlayController controller) => StratumPopupMenu(
  triggerLabel: 'Edit',
  controller: controller,
  items: const [
    StratumMenuItem.action(label: 'Copy'),
    StratumMenuItem.action(label: 'Paste'),
  ],
  child: StratumInkWell(
    key: _triggerKey,
    onTap: () {},
    child: const SizedBox.square(dimension: 48),
  ),
);

/// Presses Control and [key] together, Control being primary off Apple
/// platforms.
Future<void> _pressPrimary(
  WidgetTester tester, [
  LogicalKeyboardKey key = LogicalKeyboardKey.keyS,
]) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
  await tester.sendKeyEvent(key);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
  await tester.pump();
}

void main() {
  group('StratumShortcutScope', () {
    testWidgets('the keys run the action once with focus under the scope', (
      tester,
    ) async {
      final runs = _Runs();
      await tester.pumpWidget(_app(home: _screen([runs.shortcut('save')])));

      await _pressPrimary(tester);

      expect(runs.of('save'), 1);
    });

    testWidgets('a shortcut resolves as declared in the nearest scope, and '
        'one no scope declares cannot run', (tester) async {
      final runs = _Runs();
      final save = runs.shortcut('save');
      await tester.pumpWidget(_app(home: _screen([save])));
      final context = tester.element(find.byKey(_screenFocusKey));

      final declared = resolveShortcut(context, save);
      final undeclared = resolveShortcut(context, runs.shortcut('print'));
      declared.run!();

      expect(declared.keys, const [
        StratumKey.control(),
        StratumKey.character('S'),
      ]);
      expect(declared.canRun, isTrue);
      expect(declared.showsCaps, isTrue);
      expect(runs.of('save'), 1);
      expect(undeclared.canRun, isFalse);
      expect(undeclared.run, isNull);
    }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

    testWidgets('holding the keys down runs the action once', (tester) async {
      final runs = _Runs();
      await tester.pumpWidget(_app(home: _screen([runs.shortcut('save')])));

      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.keyS);
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.keyS);
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.keyS);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.keyS);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);

      expect(runs.of('save'), 1);
    });

    testWidgets('an extra modifier held with the keys runs nothing', (
      tester,
    ) async {
      final runs = _Runs();
      await tester.pumpWidget(_app(home: _screen([runs.shortcut('save')])));

      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await _pressPrimary(tester);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);

      expect(runs.of('save'), 0);
    });

    testWidgets('a character key runs on the character typed, with the shift '
        'it needs held', (tester) async {
      final runs = <String>[];
      await tester.pumpWidget(
        _app(
          home: _screen([
            StratumKeyboardShortcut(
              id: 'help',
              keys: const [StratumKey.character('?')],
              onInvoked: () => runs.add('help'),
            ),
          ]),
        ),
      );

      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.slash, character: '?');
      await tester.sendKeyUpEvent(LogicalKeyboardKey.slash);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);

      expect(runs, ['help']);
    });

    testWidgets('a letter shortcut runs only with the shift it declares', (
      tester,
    ) async {
      final runs = <String>[];
      await tester.pumpWidget(
        _app(
          home: _screen([
            StratumKeyboardShortcut(
              id: 'save',
              keys: const [StratumKey.primary(), StratumKey.character('S')],
              onInvoked: () => runs.add('save'),
            ),
            StratumKeyboardShortcut(
              id: 'save as',
              keys: const [
                StratumKey.primary(),
                StratumKey.shift(),
                StratumKey.character('S'),
              ],
              onInvoked: () => runs.add('save as'),
            ),
          ]),
        ),
      );

      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await _pressPrimary(tester);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await _pressPrimary(tester);

      expect(runs, ['save as', 'save']);
    });

    testWidgets('a named key with shift runs only with shift held', (
      tester,
    ) async {
      final runs = <String>[];
      await tester.pumpWidget(
        _app(
          home: _screen([
            StratumKeyboardShortcut(
              id: 'send',
              keys: const [StratumKey.shift(), StratumKey.character('Enter')],
              onInvoked: () => runs.add('send'),
            ),
          ]),
        ),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);

      expect(runs, ['send']);
    });

    testWidgets('a named key drawn as a glyph runs only with the shift it '
        'declares', (tester) async {
      final runs = <String>[];
      await tester.pumpWidget(
        _app(
          home: _screen([
            StratumKeyboardShortcut(
              id: 'select page up',
              keys: const [
                StratumKey.shift(),
                StratumKey.character(
                  '⇞',
                  logicalKey: LogicalKeyboardKey.pageUp,
                ),
              ],
              onInvoked: () => runs.add('select page up'),
            ),
          ]),
        ),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.pageUp);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.pageUp);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);

      expect(runs, ['select page up']);
    });

    testWidgets('a digit shortcut runs nothing with shift held', (
      tester,
    ) async {
      final runs = _Runs();
      await tester.pumpWidget(
        _app(home: _screen([runs.shortcut('first tab', character: '1')])),
      );

      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await _pressPrimary(tester, LogicalKeyboardKey.digit1);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      expect(runs.of('first tab'), 0);

      await _pressPrimary(tester, LogicalKeyboardKey.digit1);
      expect(runs.of('first tab'), 1);
    });

    testWidgets('a keypad symbol key runs with shift held and without', (
      tester,
    ) async {
      final runs = _Runs();
      await tester.pumpWidget(
        _app(
          home: _screen([
            StratumKeyboardShortcut(
              id: 'zoom in',
              keys: const [
                StratumKey.primary(),
                StratumKey.character(
                  '+',
                  logicalKey: LogicalKeyboardKey.numpadAdd,
                ),
              ],
              onInvoked: () => runs._count('zoom in'),
            ),
          ]),
        ),
      );

      await _pressPrimary(tester, LogicalKeyboardKey.numpadAdd);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await _pressPrimary(tester, LogicalKeyboardKey.numpadAdd);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);

      expect(runs.of('zoom in'), 2);
    });

    testWidgets('a letter of any script runs nothing with shift held', (
      tester,
    ) async {
      final runs = <String>[];
      // The key a French layout types é on.
      const eAcute = LogicalKeyboardKey.digit2;
      await tester.pumpWidget(
        _app(
          home: _screen([
            StratumKeyboardShortcut(
              id: 'accent',
              keys: const [StratumKey.character('é')],
              onInvoked: () => runs.add('accent'),
            ),
          ]),
        ),
      );

      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyDownEvent(eAcute, character: 'É');
      await tester.sendKeyUpEvent(eAcute);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyDownEvent(eAcute, character: 'é');
      await tester.sendKeyUpEvent(eAcute);

      expect(runs, ['accent']);
    });

    testWidgets('a disabled shortcut in the nearest scope runs nothing and '
        'keeps an outer scope from running its keys', (tester) async {
      final runs = _Runs();
      final disabled = runs.shortcut('screen save').copyWith(disabled: true);
      await tester.pumpWidget(
        _app(
          appShortcuts: [runs.shortcut('app save')],
          home: _screen([disabled]),
        ),
      );

      await _pressPrimary(tester);

      expect(runs.of('screen save'), 0);
      expect(runs.of('app save'), 0);
    });

    testWidgets('a component resolved through an outer scope rebuilds when '
        'the shortcuts of that scope change', (tester) async {
      final runs = _Runs();
      final save = runs.shortcut('save');
      final appShortcuts = ValueNotifier([save]);
      addTearDown(appShortcuts.dispose);
      final canRun = <bool>[];
      await tester.pumpWidget(
        WidgetsApp(
          color: const Color(0xFF000000),
          builder: (context, child) => Directionality(
            textDirection: TextDirection.ltr,
            child: ValueListenableBuilder(
              valueListenable: appShortcuts,
              builder: (context, shortcuts, child) =>
                  StratumShortcutScope(shortcuts: shortcuts, child: child!),
              child: StratumShortcutScope(
                shortcuts: const [],
                child: Builder(
                  builder: (context) {
                    canRun.add(resolveShortcut(context, save).canRun);
                    return const SizedBox();
                  },
                ),
              ),
            ),
          ),
        ),
      );

      appShortcuts.value = [];
      await tester.pump();

      expect(canRun, [true, false]);
    });

    testWidgets('with focus in a sibling scope, the other scope runs its '
        'keys', (tester) async {
      final runs = _Runs();
      await tester.pumpWidget(
        _app(
          home: Column(
            children: [
              StratumShortcutScope(
                shortcuts: [runs.shortcut('save')],
                child: const SizedBox.square(dimension: 10),
              ),
              _screen([runs.shortcut('open', character: 'O')]),
            ],
          ),
        ),
      );

      await _pressPrimary(tester);

      expect(runs.of('save'), 1);
    });

    testWidgets('a disabled shortcut in the focused scope runs nothing and '
        'keeps a sibling scope from running its keys', (tester) async {
      final runs = _Runs();
      final disabled = runs.shortcut('focused save').copyWith(disabled: true);
      await tester.pumpWidget(
        _app(
          home: Column(
            children: [
              _screen([disabled]),
              StratumShortcutScope(
                shortcuts: [runs.shortcut('sibling save')],
                child: const SizedBox.square(dimension: 10),
              ),
            ],
          ),
        ),
      );

      await _pressPrimary(tester);

      expect(runs.of('focused save'), 0);
      expect(runs.of('sibling save'), 0);
    });

    testWidgets('the nearest scope runs keys that an outer scope also '
        'declares, and the outer one does not', (tester) async {
      final runs = _Runs();
      await tester.pumpWidget(
        _app(
          appShortcuts: [runs.shortcut('app save')],
          home: _screen([runs.shortcut('screen save')]),
        ),
      );

      await _pressPrimary(tester);

      expect(runs.of('screen save'), 1);
      expect(runs.of('app save'), 0);
    });

    testWidgets('different keys in two scopes each run their own shortcut', (
      tester,
    ) async {
      final runs = _Runs();
      await tester.pumpWidget(
        _app(
          appShortcuts: [runs.shortcut('open', character: 'O')],
          home: _screen([runs.shortcut('save')]),
        ),
      );

      await _pressPrimary(tester);
      await _pressPrimary(tester, LogicalKeyboardKey.keyO);

      expect(runs.of('save'), 1);
      expect(runs.of('open'), 1);
    });

    testWidgets('with an anchored menu open the screen shortcut runs and the '
        'menu closes', (tester) async {
      _view(tester, const Size(1024, 768));
      final runs = _Runs();
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _app(home: _screen([runs.shortcut('save')], extra: _menu(controller))),
      );
      await tester.tap(find.byKey(_triggerKey));
      await tester.pumpAndSettle();
      expect(controller.isOpen, isTrue);
      expect(find.byType(ModalLayout), findsNothing);

      await _pressPrimary(tester);
      await tester.pumpAndSettle();

      expect(runs.of('save'), 1);
      expect(controller.isOpen, isFalse);
    });

    testWidgets('with a menu open as a sheet below the tablet width the '
        'screen shortcut runs from inside the sheet and the sheet closes', (
      tester,
    ) async {
      _view(tester, const Size(390, 844));
      final runs = _Runs();
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _app(
          appShortcuts: [runs.shortcut('app save')],
          home: _screen([runs.shortcut('save')], extra: _menu(controller)),
        ),
      );
      await tester.tap(find.byKey(_triggerKey));
      await tester.pumpAndSettle();
      expect(find.byType(ModalLayout), findsOneWidget);
      final focused = FocusManager.instance.primaryFocus!.context!;
      expect(
        find.ancestor(
          of: find.byWidget(focused.widget),
          matching: find.byType(ModalLayout),
        ),
        findsOneWidget,
      );

      await _pressPrimary(tester);
      await tester.pumpAndSettle();

      expect(runs.of('save'), 1);
      expect(runs.of('app save'), 0);
      expect(find.byType(ModalLayout), findsNothing);
      expect(controller.isOpen, isFalse);
    });

    testWidgets('a shortcut resolved inside a menu sheet runs once as its '
        'the opener scope declares it, and the sheet closes', (tester) async {
      _view(tester, const Size(390, 844));
      final runs = _Runs();
      final save = runs.shortcut('save');
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _app(home: _screen([save], extra: _menu(controller))),
      );
      await tester.tap(find.byKey(_triggerKey));
      await tester.pumpAndSettle();
      final row = find.descendant(
        of: find.byType(ModalLayout),
        matching: find.text('Copy'),
      );

      final resolved = resolveShortcut(tester.element(row), save);
      resolved.run!();
      await tester.pumpAndSettle();

      expect(resolved.canRun, isTrue);
      expect(runs.of('save'), 1);
      expect(find.byType(ModalLayout), findsNothing);
    });

    testWidgets('a component resolved through a bridge rebuilds when the '
        'shortcuts of the opener scope change', (tester) async {
      final runs = _Runs();
      final save = runs.shortcut('save');
      final openerShortcuts = ValueNotifier([save]);
      addTearDown(openerShortcuts.dispose);
      final opener = GlobalKey();
      final canRun = <bool>[];
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            children: [
              ValueListenableBuilder(
                valueListenable: openerShortcuts,
                builder: (context, shortcuts, _) => StratumShortcutScope(
                  shortcuts: shortcuts,
                  child: SizedBox(key: opener),
                ),
              ),
              Builder(
                builder: (context) => ShortcutScopeBridge(
                  opener: ShortcutLinkScope.read(opener.currentContext!),
                  onShortcutRun: () {},
                  child: Builder(
                    builder: (context) {
                      canRun.add(resolveShortcut(context, save).canRun);
                      return const SizedBox();
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      );

      openerShortcuts.value = [];
      await tester.pump();
      await tester.pump();

      expect(canRun, [true, false]);
    });

    testWidgets('keyboard and focus: Tab never stops on a scope', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          home: const Column(
            children: [
              Focus(autofocus: true, child: SizedBox.square(dimension: 10)),
              StratumShortcutScope(
                shortcuts: [],
                child: Focus(
                  key: _screenFocusKey,
                  child: SizedBox.square(dimension: 10),
                ),
              ),
            ],
          ),
        ),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      expect(
        FocusManager.instance.primaryFocus?.context?.widget.key,
        _screenFocusKey,
      );
    });

    testWidgets('with a modal route open the screen shortcut runs nothing and '
        'the app scope runs its own', (tester) async {
      final runs = _Runs();
      await tester.pumpWidget(
        _app(
          appShortcuts: [runs.shortcut('open', character: 'O')],
          home: _screen([runs.shortcut('save')]),
        ),
      );
      Navigator.of(tester.element(find.byKey(_screenFocusKey))).push(
        RawDialogRoute<void>(
          pageBuilder: (_, _, _) => const Focus(
            autofocus: true,
            child: SizedBox.square(dimension: 10),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await _pressPrimary(tester);
      await _pressPrimary(tester, LogicalKeyboardKey.keyO);

      expect(runs.of('save'), 0);
      expect(runs.of('open'), 1);
    });
  });
}
