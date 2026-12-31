import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_hint.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_press.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_resolution.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope_bridge.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_setup.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_shortcut_override.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/fake_stratum_theme.dart';

final _macOS = TargetPlatformVariant.only(TargetPlatform.macOS);

/// Counts the runs of the shortcuts it makes, by id.
class _Runs {
  final Map<String, int> _countOf = {};

  int of(String id) => _countOf[id] ?? 0;

  StratumKeyboardShortcut shortcut(
    String id, {
    String key = 'S',
    bool disabled = false,
  }) => StratumKeyboardShortcut(
    id: id,
    keys: [StratumKey.character(key)],
    disabled: disabled,
    onInvoked: () => _countOf[id] = of(id) + 1,
  );
}

class _Builds {
  int count = 0;
}

/// An app in which the S key shows no press on the host.
class _SilentCase {
  const new({required this.app, required this.runs});

  final Widget Function(_Runs runs) app;

  /// The runs of the host's shortcut the key causes.
  final int runs;
}

/// A component that draws whether its hint shows a press, and counts its
/// builds in [builds].
class _Host extends StatelessWidget {
  const new(
    this.shortcut, {
    this.name = 'host',
    this.disabled = false,
    this.readsPress = true,
    this.builds,
  });

  final StratumKeyboardShortcut shortcut;
  final String name;
  final bool disabled;
  final bool readsPress;
  final _Builds? builds;

  @override
  Widget build(BuildContext context) {
    builds?.count++;
    final hint = ShortcutHint.of(
      context,
      shortcut,
      componentDisabled: disabled,
      ownAction: null,
      readsPress: readsPress,
    );
    return GestureDetector(
      onTap: hint.tap,
      child: Text(hint.isPressed ? 'pressed' : 'rest', key: ValueKey(name)),
    );
  }
}

const _focusedBox = Focus(
  autofocus: true,
  child: SizedBox.square(dimension: 10),
);

Widget _column(List<Widget> children) =>
    Column(mainAxisSize: MainAxisSize.min, children: children);

/// A scope that declares [shortcuts] over [children].
Widget _scope(List<StratumKeyboardShortcut> shortcuts, List<Widget> children) =>
    StratumShortcutScope(shortcuts: shortcuts, child: _column(children));

/// Sends the S key, down then up, and draws the next frame.
Future<void> _pressS(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
  await tester.pump();
}

String _lookOf(WidgetTester tester, [String name = 'host']) =>
    tester.widget<Text>(find.byKey(ValueKey(name))).data!;

Future<void> _pumpMs(WidgetTester tester, int milliseconds) =>
    tester.pump(Duration(milliseconds: milliseconds));

void main() {
  group('a run from the keys', () {
    testWidgets('the keys show the press on the next frame and end it 100 ms '
        'later', (tester) async {
      final save = _Runs().shortcut('save');
      await tester.pumpWidget(
        themedHost(_scope([save], [_focusedBox, _Host(save)])),
      );

      await _pressS(tester);
      expect(_lookOf(tester), 'pressed');

      await _pumpMs(tester, 99);
      expect(_lookOf(tester), 'pressed');

      await _pumpMs(tester, 1);
      expect(_lookOf(tester), 'rest');
    }, variant: _macOS);

    testWidgets('each component with the shortcut shows the press, and one '
        'with another shortcut does not rebuild', (tester) async {
      final runs = _Runs();
      final save = runs.shortcut('save');
      final print = runs.shortcut('print', key: 'P');
      final printBuilds = _Builds();
      await tester.pumpWidget(
        themedHost(
          _scope(
            [save, print],
            [
              _focusedBox,
              _Host(save, name: 'first'),
              _Host(save, name: 'second'),
              _Host(print, name: 'print', builds: printBuilds),
            ],
          ),
        ),
      );
      final buildsBefore = printBuilds.count;

      await _pressS(tester);

      expect(_lookOf(tester, 'first'), 'pressed');
      expect(_lookOf(tester, 'second'), 'pressed');
      expect(_lookOf(tester, 'print'), 'rest');
      expect(printBuilds.count, buildsBefore);
    }, variant: _macOS);

    testWidgets('a held key shows one press', (tester) async {
      final runs = _Runs();
      final save = runs.shortcut('save');
      await tester.pumpWidget(
        themedHost(_scope([save], [_focusedBox, _Host(save)])),
      );

      await tester.sendKeyDownEvent(LogicalKeyboardKey.keyS);
      await tester.pump();
      expect(_lookOf(tester), 'pressed');

      for (var elapsed = 50; elapsed <= 500; elapsed += 50) {
        await tester.sendKeyRepeatEvent(LogicalKeyboardKey.keyS);
        await _pumpMs(tester, 50);
        expect(
          _lookOf(tester),
          elapsed < 100 ? 'pressed' : 'rest',
          reason: 'at $elapsed ms',
        );
      }
      expect(runs.of('save'), 1);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.keyS);
    }, variant: _macOS);

    testWidgets('a second run inside the time holds the look with no gap', (
      tester,
    ) async {
      final save = _Runs().shortcut('save');
      await tester.pumpWidget(
        themedHost(_scope([save], [_focusedBox, _Host(save)])),
      );

      await _pressS(tester);
      await _pumpMs(tester, 60);
      await _pressS(tester);
      expect(_lookOf(tester), 'pressed', reason: 'at 60 ms');

      await _pumpMs(tester, 40);
      expect(_lookOf(tester), 'pressed', reason: 'at 100 ms');

      await _pumpMs(tester, 59);
      expect(_lookOf(tester), 'pressed', reason: 'at 159 ms');

      await _pumpMs(tester, 1);
      expect(_lookOf(tester), 'rest', reason: 'at 160 ms');
    }, variant: _macOS);

    testWidgets("a nearer scope's own shortcut of the same id shows on its "
        'component alone', (tester) async {
      final outerSave = _Runs().shortcut('save');
      final innerSave = _Runs().shortcut('save');
      await tester.pumpWidget(
        themedHost(
          _scope(
            [outerSave],
            [
              _Host(outerSave, name: 'outer'),
              _scope(
                [innerSave],
                [_focusedBox, _Host(innerSave, name: 'inner')],
              ),
            ],
          ),
        ),
      );

      await _pressS(tester);

      expect(_lookOf(tester, 'inner'), 'pressed');
      expect(_lookOf(tester, 'outer'), 'rest');
    }, variant: _macOS);

    testWidgets('a component behind a sheet bridge shows the press of its '
        "opener's scope", (tester) async {
      final save = _Runs().shortcut('save');
      final opener = GlobalKey();
      await tester.pumpWidget(
        themedHost(
          _column([
            _scope([save], [SizedBox(key: opener)]),
            Builder(
              builder: (_) => ShortcutScopeBridge(
                opener: ShortcutLinkScope.read(opener.currentContext!),
                onShortcutRun: () {},
                child: _column([_focusedBox, _Host(save)]),
              ),
            ),
          ]),
        ),
      );

      await _pressS(tester);

      expect(_lookOf(tester), 'pressed');
    }, variant: _macOS);
  });

  group('a run that is not from its keys', () {
    testWidgets('a tap on the component starts no key press', (tester) async {
      final runs = _Runs();
      final save = runs.shortcut('save');
      await tester.pumpWidget(
        themedHost(_scope([save], [_focusedBox, _Host(save)])),
      );

      await tester.tap(find.byType(_Host));

      expect(runs.of('save'), 1);
      for (final wait in [0, 50, 50]) {
        await _pumpMs(tester, wait);
        expect(_lookOf(tester), 'rest');
      }
    }, variant: _macOS);

    testWidgets('a hint that reads no press never rebuilds its host for a '
        'run', (tester) async {
      final runs = _Runs();
      final save = runs.shortcut('save');
      final builds = _Builds();
      await tester.pumpWidget(
        themedHost(
          _scope(
            [save],
            [_focusedBox, _Host(save, readsPress: false, builds: builds)],
          ),
        ),
      );
      final buildsBefore = builds.count;

      await _pressS(tester);

      expect(runs.of('save'), 1);
      expect(_lookOf(tester), 'rest');
      expect(builds.count, buildsBefore);
    }, variant: _macOS);

    final silentCases = <String, _SilentCase>{
      'the shortcut is disabled': _SilentCase(
        app: (runs) {
          final save = runs.shortcut('save', disabled: true);
          return _scope([save], [_focusedBox, _Host(save)]);
        },
        runs: 0,
      ),
      'an override turns the shortcut off': _SilentCase(
        app: (runs) {
          final save = runs.shortcut('save');
          return ShortcutSetup(
            overrides: const {'save': StratumShortcutOverride.off()},
            child: _scope([save], [_focusedBox, _Host(save)]),
          );
        },
        runs: 0,
      ),
      'a text field in focus keeps the key': _SilentCase(
        app: (runs) {
          final save = runs.shortcut('save');
          return _scope([save], [const _FocusedField(), _Host(save)]);
        },
        runs: 0,
      ),
      'a nearer scope declares the same keys under another id': _SilentCase(
        app: (runs) {
          final save = runs.shortcut('save');
          return _scope(
            [save],
            [
              _scope([runs.shortcut('print')], [_focusedBox, _Host(save)]),
            ],
          );
        },
        runs: 0,
      ),
      'the component is disabled': _SilentCase(
        app: (runs) {
          final save = runs.shortcut('save');
          return _scope([save], [_focusedBox, _Host(save, disabled: true)]);
        },
        runs: 1,
      ),
      'a disabled component sits above it': _SilentCase(
        app: (runs) {
          final save = runs.shortcut('save');
          return _scope(
            [save],
            [_focusedBox, StratumDisabled(disabled: true, child: _Host(save))],
          );
        },
        runs: 1,
      ),
    };
    for (final MapEntry(key: name, value: silent) in silentCases.entries) {
      testWidgets('no press shows when $name', (tester) async {
        final runs = _Runs();
        await tester.pumpWidget(themedHost(silent.app(runs)));
        await tester.pump();

        await _pressS(tester);

        expect(_lookOf(tester), 'rest');
        expect(runs.of('save'), silent.runs);
      }, variant: _macOS);
    }
  });

  group('leaving the tree', () {
    testWidgets('a component that leaves during the press leaves nothing '
        'behind', (tester) async {
      final save = _Runs().shortcut('save');
      await tester.pumpWidget(
        themedHost(_scope([save], [_focusedBox, _Host(save)])),
      );
      await _pressS(tester);
      await _pumpMs(tester, 50);
      expect(ShortcutPresses.instance.held, hasLength(1));

      await tester.pumpWidget(themedHost(_scope([save], [_focusedBox])));
      await _pumpMs(tester, 50);

      expect(tester.takeException(), isNull);
      expect(ShortcutPresses.instance.held, isEmpty);
    }, variant: _macOS);

    testWidgets('a scope that leaves during the press drops it at once', (
      tester,
    ) async {
      final save = _Runs().shortcut('save');
      await tester.pumpWidget(
        themedHost(
          _scope([], [
            _scope([save], [_focusedBox, _Host(save)]),
          ]),
        ),
      );
      await _pressS(tester);
      await _pumpMs(tester, 50);
      expect(ShortcutPresses.instance.held, hasLength(1));

      await tester.pumpWidget(themedHost(_scope([], [])));

      expect(ShortcutPresses.instance.held, isEmpty);
      await tester.pump();
      expect(tester.takeException(), isNull);
    }, variant: _macOS);
  });
}

/// An empty text field that holds the focus.
class _FocusedField extends StatefulWidget {
  const new();

  @override
  State<_FocusedField> createState() => _FocusedFieldState();
}

class _FocusedFieldState extends State<_FocusedField> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _node = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => EditableText(
    controller: _controller,
    focusNode: _node,
    autofocus: true,
    style: const TextStyle(fontSize: 14),
    cursorColor: const Color(0xFF000000),
    backgroundCursorColor: const Color(0xFF000000),
  );
}
