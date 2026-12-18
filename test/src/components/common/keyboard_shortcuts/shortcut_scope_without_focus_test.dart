import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/reserved_web_keys.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../fakes/fake_stratum_theme.dart';

final _macOS = TargetPlatformVariant.only(TargetPlatform.macOS);

/// Counts the runs of each shortcut id.
class _Runs {
  final Map<String, int> _counts = {};

  int of(String id) => _counts[id] ?? 0;

  /// A shortcut [id] on primary plus [character] that counts its runs.
  StratumKeyboardShortcut shortcut(String id, {String character = 'S'}) =>
      on(id, [const StratumKey.primary(), StratumKey.character(character)]);

  /// A shortcut [id] on [keys] that counts its runs.
  StratumKeyboardShortcut on(String id, List<StratumKey> keys) =>
      StratumKeyboardShortcut(
        id: id,
        keys: keys,
        onInvoked: () => _counts[id] = of(id) + 1,
      );
}

/// An app with [appShortcuts] in a scope above its navigator and [home] as its
/// first page; [aboveNavigator] is a focus node wrapping the navigator.
Widget _app({
  required Widget home,
  List<StratumKeyboardShortcut> appShortcuts = const [],
  FocusNode? aboveNavigator,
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
      child: StratumShortcutScope(
        shortcuts: appShortcuts,
        child: aboveNavigator == null
            ? child!
            : Focus(focusNode: aboveNavigator, child: child!),
      ),
    ),
  ),
  home: home,
);

/// A page whose scope declares [shortcuts] and holds nothing focusable.
Widget _page(List<StratumKeyboardShortcut> shortcuts) => StratumShortcutScope(
  shortcuts: shortcuts,
  child: const SizedBox.square(dimension: 10),
);

/// Pushes [page] over the current page and lets the route settle.
Future<void> _push(WidgetTester tester, Widget page) async {
  Navigator.of(tester.element(find.byType(SizedBox).first))
      .push(PageRouteBuilder<void>(pageBuilder: (_, _, _) => page));
  await tester.pumpAndSettle();
}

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

/// Presses command, Shift, and P together as a browser reports them.
Future<void> _pressCommandShiftP(WidgetTester tester) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft, platform: 'web');
  await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft, platform: 'web');
  await tester.sendKeyDownEvent(
    LogicalKeyboardKey.keyP,
    character: 'P',
    platform: 'web',
  );
  await tester.sendKeyUpEvent(LogicalKeyboardKey.keyP, platform: 'web');
  await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft, platform: 'web');
  await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft, platform: 'web');
  await tester.pump();
}

/// Expects the focus to rest on a focus scope, nothing inside it focused.
void _expectFocusRestsOnScope() =>
    expect(FocusManager.instance.primaryFocus, isA<FocusScopeNode>());

void main() {
  tearDown(() => debugIsWebOverride = null);

  group('StratumShortcutScope with nothing focused inside', () {
    testWidgets('a scope on a pushed page runs its keys once the page shows, '
        'after a tap on a button that takes no focus', (tester) async {
      final runs = _Runs();
      var presses = 0;
      final palette = runs.on('palette', const [
        StratumKey.primary(),
        StratumKey.shift(),
        StratumKey.character('P'),
      ]);
      await tester.pumpWidget(_app(home: const SizedBox.square(dimension: 10)));
      await _push(
        tester,
        StratumShortcutScope(
          shortcuts: [palette],
          child: Center(
            child: StratumButton(
              label: 'Save',
              shortcut: palette,
              onPressed: () => presses++,
            ),
          ),
        ),
      );
      await tester.tap(find.byType(StratumButton));
      await tester.pumpAndSettle();
      _expectFocusRestsOnScope();

      await _pressCommandShiftP(tester);

      expect(presses, 1);
      expect(runs.of('palette'), 1);
    }, variant: _macOS);

    testWidgets('the inner of two scopes on a page runs keys both declare, '
        'and the outer one does not', (tester) async {
      final runs = _Runs();
      await tester.pumpWidget(
        _app(
          home: StratumShortcutScope(
            shortcuts: [runs.shortcut('outer save')],
            child: _page([runs.shortcut('inner save')]),
          ),
        ),
      );
      _expectFocusRestsOnScope();

      await _pressPrimary(tester);

      expect(runs.of('inner save'), 1);
      expect(runs.of('outer save'), 0);
    });

    testWidgets('the screen scope runs keys the app scope above the navigator '
        'also declares, and the app one does not', (tester) async {
      final runs = _Runs();
      await tester.pumpWidget(
        _app(
          appShortcuts: [runs.shortcut('app save')],
          home: _page([runs.shortcut('screen save')]),
        ),
      );
      _expectFocusRestsOnScope();

      await _pressPrimary(tester);

      expect(runs.of('screen save'), 1);
      expect(runs.of('app save'), 0);
    });

    for (final hasAppScope in [false, true]) {
      testWidgets('two scopes side by side each run their own keys '
          '(app scope above the navigator: $hasAppScope)', (tester) async {
        final runs = _Runs();
        await tester.pumpWidget(
          _app(
            appShortcuts: [if (hasAppScope) runs.shortcut('app save')],
            home: Row(
              children: [
                _page([runs.shortcut('list', character: 'L')]),
                _page([runs.shortcut('detail', character: 'D')]),
              ],
            ),
          ),
        );
        _expectFocusRestsOnScope();

        await _pressPrimary(tester, LogicalKeyboardKey.keyL);
        await _pressPrimary(tester, LogicalKeyboardKey.keyD);

        expect(runs.of('list'), 1);
        expect(runs.of('detail'), 1);
      });
    }

    testWidgets('of two scopes side by side declaring the same keys, only the '
        'first in tree order runs, once', (tester) async {
      final runs = _Runs();
      final second = KeyedSubtree(
        key: const ValueKey('second'),
        child: _page([runs.shortcut('second save')]),
      );
      await tester.pumpWidget(_app(home: Row(children: [second])));
      await tester.pumpWidget(
        _app(
          home: Row(
            children: [
              _page([runs.shortcut('first save')]),
              second,
            ],
          ),
        ),
      );

      await _pressPrimary(tester);

      expect(runs.of('first save'), 1);
      expect(runs.of('second save'), 0);
    });

    for (final hasFocusInPaneA in [false, true]) {
      testWidgets('a pane scope beats the app scope for keys both declare '
          '(focus in the other pane: $hasFocusInPaneA)', (tester) async {
        final runs = _Runs();
        final paneA = StratumShortcutScope(
          shortcuts: [runs.shortcut('list', character: 'L')],
          child: Focus(
            autofocus: hasFocusInPaneA,
            child: const SizedBox.square(dimension: 10),
          ),
        );
        await tester.pumpWidget(
          _app(
            appShortcuts: [runs.shortcut('app save')],
            home: Row(
              children: [
                paneA,
                _page([runs.shortcut('detail save')]),
              ],
            ),
          ),
        );
        await tester.pump();
        expect(
          FocusManager.instance.primaryFocus,
          hasFocusInPaneA
              ? isNot(isA<FocusScopeNode>())
              : isA<FocusScopeNode>(),
        );

        await _pressPrimary(tester);

        expect(runs.of('detail save'), 1);
        expect(runs.of('app save'), 0);
      });
    }

    final hiders = <String, Widget Function(Widget scope)>{
      'an IndexedStack child not selected': (scope) =>
          IndexedStack(children: [const SizedBox.square(dimension: 10), scope]),
      'an Offstage subtree': (scope) => Offstage(child: scope),
      'a TickerMode subtree turned off': (scope) =>
          TickerMode(enabled: false, child: scope),
      'an ExcludeFocus subtree': (scope) => ExcludeFocus(child: scope),
      'a Visibility hidden with its state, size, and focus kept': (scope) =>
          Visibility(
            visible: false,
            maintainState: true,
            maintainAnimation: true,
            maintainSize: true,
            maintainFocusability: true,
            child: scope,
          ),
    };
    for (final MapEntry(key: name, value: hide) in hiders.entries) {
      testWidgets('a scope in $name runs nothing while a shown scope runs its '
          'keys', (tester) async {
        final runs = _Runs();
        await tester.pumpWidget(
          _app(
            home: Column(
              children: [
                hide(_page([runs.shortcut('hidden save')])),
                _page([runs.shortcut('open', character: 'O')]),
              ],
            ),
          ),
        );
        _expectFocusRestsOnScope();

        await _pressPrimary(tester);
        await _pressPrimary(tester, LogicalKeyboardKey.keyO);

        expect(runs.of('hidden save'), 0);
        expect(runs.of('open'), 1);
      });
    }

    testWidgets('switching an IndexedStack tab moves the keys to the tab '
        'shown', (tester) async {
      final runs = _Runs();
      final tab = ValueNotifier(0);
      addTearDown(tab.dispose);
      await tester.pumpWidget(
        _app(
          home: ValueListenableBuilder(
            valueListenable: tab,
            builder: (context, index, _) => IndexedStack(
              index: index,
              children: [
                _page([runs.shortcut('zero', character: 'Z')]),
                _page([runs.shortcut('one', character: 'O')]),
              ],
            ),
          ),
        ),
      );
      await _pressPrimary(tester, LogicalKeyboardKey.keyZ);
      await _pressPrimary(tester, LogicalKeyboardKey.keyO);
      expect(runs.of('zero'), 1);
      expect(runs.of('one'), 0);

      tab.value = 1;
      await tester.pump();
      await _pressPrimary(tester, LogicalKeyboardKey.keyZ);
      await _pressPrimary(tester, LogicalKeyboardKey.keyO);

      expect(runs.of('zero'), 1);
      expect(runs.of('one'), 1);
    });

    testWidgets('a key only the app scope declares runs its shortcut once', (
      tester,
    ) async {
      final runs = _Runs();
      await tester.pumpWidget(
        _app(
          appShortcuts: [runs.shortcut('open', character: 'O')],
          home: _page([runs.shortcut('save')]),
        ),
      );

      await _pressPrimary(tester, LogicalKeyboardKey.keyO);

      expect(runs.of('open'), 1);
      expect(runs.of('save'), 0);
    });

    testWidgets('a scope on a page another page covers runs nothing', (
      tester,
    ) async {
      final runs = _Runs();
      final aboveNavigator = FocusNode();
      addTearDown(aboveNavigator.dispose);
      await tester.pumpWidget(
        _app(
          aboveNavigator: aboveNavigator,
          home: _page([runs.shortcut('save')]),
        ),
      );
      aboveNavigator.requestFocus();
      await tester.pump();
      await _pressPrimary(tester);
      expect(runs.of('save'), 1);

      await _push(tester, const SizedBox.square(dimension: 10));
      aboveNavigator.requestFocus();
      await tester.pump();
      await _pressPrimary(tester);

      expect(runs.of('save'), 1);
    });

    testWidgets('a disabled shortcut in the screen scope runs nothing and '
        'keeps the app scope from running its keys', (tester) async {
      final runs = _Runs();
      final disabled = runs.shortcut('screen save').copyWith(disabled: true);
      await tester.pumpWidget(
        _app(
          appShortcuts: [runs.shortcut('app save')],
          home: _page([disabled]),
        ),
      );
      _expectFocusRestsOnScope();

      await _pressPrimary(tester);

      expect(runs.of('screen save'), 0);
      expect(runs.of('app save'), 0);
    });

    testWidgets('on the web a reserved key binds nothing while another key of '
        'the scope runs', (tester) async {
      debugIsWebOverride = true;
      final runs = _Runs();
      await tester.pumpWidget(
        _app(
          home: StratumShortcutScope(
            shortcuts: [
              runs.shortcut('close', character: 'W'),
              runs.shortcut('save'),
            ],
            debugSkipsReservedKeysCheck: true,
            child: const SizedBox.square(dimension: 10),
          ),
        ),
      );

      await _pressPrimary(tester, LogicalKeyboardKey.keyW);
      await _pressPrimary(tester);

      expect(runs.of('close'), 0);
      expect(runs.of('save'), 1);
    });

    testWidgets('a text field focused beside the scope keeps a letter key it '
        'types', (tester) async {
      final runs = _Runs();
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _app(
          home: Column(
            children: [
              _page([
                runs.on('mark', const [StratumKey.character('K')]),
              ]),
              StratumTextInput(controller: controller, autofocus: true),
            ],
          ),
        ),
      );
      await tester.pump();

      final isHandled = await tester.sendKeyEvent(LogicalKeyboardKey.keyK);

      expect(runs.of('mark'), 0);
      expect(isHandled, isFalse);
    });
  });
}
