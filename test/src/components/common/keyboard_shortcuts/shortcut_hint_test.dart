import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/reserved_web_keys.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_hint.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_setup.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shown_shortcuts.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_shortcut_hint_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_shortcut_override.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_cap.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_group.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../fakes/assertion_matchers.dart';
import '../fakes/fake_stratum_theme.dart';

const _hostKey = Key('host');

const _primaryS = [StratumKey.primary(), StratumKey.character('S')];

final _macOS = TargetPlatformVariant.only(TargetPlatform.macOS);

/// Counts the runs of a "save" shortcut and of a host's own action.
class _Runs {
  int save = 0;
  int own = 0;

  StratumKeyboardShortcut shortcut({bool disabled = false}) =>
      StratumKeyboardShortcut(
        id: 'save',
        keys: _primaryS,
        disabled: disabled,
        onInvoked: () => save++,
      );

  void ownAction() => own++;
}

/// A component labeled "Save" that draws [shortcut]'s caps on a tap surface,
/// as each component reads its hint.
class _Host extends StatelessWidget {
  const new({
    this.shortcut,
    this.ownAction,
    this.disabled = false,
    this.hidesOwnCaps = false,
    this.registersWithTrigger = true,
    this.skipsDeclaredCheck = false,
  });

  final StratumKeyboardShortcut? shortcut;
  final VoidCallback? ownAction;
  final bool disabled;
  final bool hidesOwnCaps;
  final bool registersWithTrigger;
  final bool skipsDeclaredCheck;

  @override
  Widget build(BuildContext context) {
    final hint = ShortcutHint.of(
      context,
      shortcut,
      componentDisabled: disabled,
      ownAction: ownAction,
      registersWithTrigger: registersWithTrigger,
      debugSkipsDeclaredCheck: skipsDeclaredCheck,
    );
    final isOff = disabled || hint.isInert;
    final caps = hint.capsKeys;
    return ShownShortcutReporter(
      id: hint.shownId,
      keyPhrase: hint.keyPhrase,
      child: StratumDisabled(
        disabled: isOff,
        child: StratumInkWell(
          key: _hostKey,
          disabled: isOff,
          tapTargetSize: TapTargetSize.shrinkWrap,
          onTap: hint.tap,
          semantics: SemanticsProperties(label: 'Save${hint.nameSuffix ?? ''}'),
          child: ExcludeSemantics(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Save'),
                if (caps != null && !hidesOwnCaps)
                  StratumDisabled(
                    disabled: hint.capsDimmed,
                    child: StratumShortcutGroup(keys: caps),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Reads the key names after "Save" only while no component below shows the
/// "save" shortcut, as a tooltip trigger does; rebuilds only when told to.
class _Trigger extends StatefulWidget {
  const new({required this.child});

  final Widget child;

  @override
  State<_Trigger> createState() => _TriggerState();
}

class _TriggerState extends State<_Trigger> {
  late final ShownShortcuts _shown = ShownShortcuts()..addListener(_onShown);

  void _onShown() => setState(() {});

  @override
  void dispose() {
    _shown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(_shown.shows('save') ? 'trigger: Save' : 'trigger: Save, Command S'),
      ShownShortcutsScope(shortcuts: _shown, child: widget.child),
    ],
  );
}

/// The registry of the [_Trigger] above the host.
ShownShortcuts _shownOf(WidgetTester tester) => tester
    .widget<ShownShortcutsScope>(find.byType(ShownShortcutsScope))
    .shortcuts;

/// [host] beside a focused box, under a scope declaring [declared] and a
/// setup with [visibility] and [overrides].
Widget _app(
  Widget host, {
  List<StratumKeyboardShortcut> declared = const [],
  StratumShortcutHintVisibility visibility = .always,
  Map<String, StratumShortcutOverride> overrides = const {},
  bool skipsReservedKeysCheck = false,
}) => themedHost(
  ShortcutSetup(
    overrides: overrides,
    hintVisibility: visibility,
    child: StratumShortcutScope(
      shortcuts: declared,
      debugSkipsReservedKeysCheck: skipsReservedKeysCheck,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Focus(autofocus: true, child: SizedBox.square(dimension: 10)),
          host,
        ],
      ),
    ),
  ),
);

Future<void> _pressPrimaryS(WidgetTester tester) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
  await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
  await tester.pump();
}

List<StratumKey> _drawnKeys(WidgetTester tester) =>
    tester.widget<StratumShortcutGroup>(find.byType(StratumShortcutGroup)).keys;

/// Whether the caps draw in the disabled look.
bool _capsDim(WidgetTester tester) =>
    StratumDisabled.fadesOf(tester.element(find.byType(ShortcutCap).first));

/// Whether the host draws in the disabled look.
bool _hostDims(WidgetTester tester) =>
    StratumDisabled.fadesOf(tester.element(find.text('Save')));

/// Whether the next Tab stop after the focused box is the host.
Future<bool> _tabReachesHost(WidgetTester tester) async {
  FocusManager.instance.primaryFocus!.nextFocus();
  await tester.pump();
  final focused = FocusManager.instance.primaryFocus?.context;
  if (focused == null) return false;
  var isInHost = focused.widget.key == _hostKey;
  focused.visitAncestorElements((element) {
    isInHost = isInHost || element.widget.key == _hostKey;
    return !isInHost;
  });
  return isInHost;
}

void main() {
  group('caps', () {
    testWidgets('a primary and S shortcut shows command and S on macOS', (
      tester,
    ) async {
      final runs = _Runs();
      final save = runs.shortcut();
      await tester.pumpWidget(_app(_Host(shortcut: save), declared: [save]));

      expect(_drawnKeys(tester), const [
        StratumKey.command(),
        StratumKey.character('S'),
      ]);
      expect(find.byType(ShortcutCap), findsNWidgets(2));
    }, variant: _macOS);

    testWidgets("an override's keys show in place of the declared keys", (
      tester,
    ) async {
      final save = _Runs().shortcut();
      await tester.pumpWidget(
        _app(
          _Host(shortcut: save),
          declared: [save],
          overrides: {
            'save': StratumShortcutOverride.keys(const [
              StratumKey.control(),
              StratumKey.character('P'),
            ]),
          },
        ),
      );

      expect(_drawnKeys(tester), const [
        StratumKey.control(),
        StratumKey.character('P'),
      ]);
    }, variant: _macOS);

    testWidgets('a shortcut turned off shows no caps', (tester) async {
      final runs = _Runs();
      final save = runs.shortcut();
      await tester.pumpWidget(
        _app(
          _Host(shortcut: save, ownAction: runs.ownAction),
          declared: [save],
          overrides: const {'save': StratumShortcutOverride.off()},
        ),
      );

      expect(find.byType(StratumShortcutGroup), findsNothing);
      expect(tester.takeException(), isNull);
    }, variant: _macOS);

    testWidgets('a shortcut no scope above declares shows no caps and no key '
        'names on a host with its own action', (tester) async {
      final runs = _Runs();
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          _Host(
            shortcut: runs.shortcut(),
            ownAction: runs.ownAction,
            skipsDeclaredCheck: true,
          ),
        ),
      );

      expect(find.byType(StratumShortcutGroup), findsNothing);
      expect(tester.getSemantics(find.byKey(_hostKey)).label, 'Save');
      handle.dispose();
    }, variant: _macOS);

    testWidgets('caps hidden by the hint visibility take no width', (
      tester,
    ) async {
      final runs = _Runs();
      final save = runs.shortcut();
      await tester.pumpWidget(
        _app(_Host(ownAction: runs.ownAction), declared: [save]),
      );
      final bare = tester.getSize(find.byKey(_hostKey)).width;

      await tester.pumpWidget(
        _app(
          _Host(shortcut: save, ownAction: runs.ownAction),
          declared: [save],
          visibility: .never,
        ),
      );

      final hint = ShortcutHint.of(
        tester.element(find.byKey(_hostKey)),
        save,
        componentDisabled: false,
        ownAction: runs.ownAction,
      );
      expect(hint.capsKeys, isNull);
      expect(find.byType(StratumShortcutGroup), findsNothing);
      expect(tester.getSize(find.byKey(_hostKey)).width, bare);
    }, variant: _macOS);
  });

  group('tap', () {
    testWidgets('a tap with no own action runs the shortcut once', (
      tester,
    ) async {
      final runs = _Runs();
      final save = runs.shortcut();
      await tester.pumpWidget(_app(_Host(shortcut: save), declared: [save]));

      await tester.tap(find.byKey(_hostKey));

      expect(runs.save, 1);
    }, variant: _macOS);

    testWidgets('a tap with an own action runs that action', (tester) async {
      final runs = _Runs();
      final save = runs.shortcut();
      await tester.pumpWidget(
        _app(
          _Host(shortcut: save, ownAction: runs.ownAction),
          declared: [save],
        ),
      );

      await tester.tap(find.byKey(_hostKey));

      expect((runs.own, runs.save), (1, 0));
    }, variant: _macOS);

    final inertCases = <String, Widget Function(_Runs runs)>{
      'set disabled': (runs) {
        final save = runs.shortcut(disabled: true);
        return _app(_Host(shortcut: save), declared: [save]);
      },
      'turned off': (runs) {
        final save = runs.shortcut();
        return _app(
          _Host(shortcut: save),
          declared: [save],
          overrides: const {'save': StratumShortcutOverride.off()},
        );
      },
      'declared in no scope above': (runs) =>
          _app(_Host(shortcut: runs.shortcut(), skipsDeclaredCheck: true)),
      'on a reserved web key': (runs) {
        debugIsWebOverride = true;
        final close = StratumKeyboardShortcut(
          id: 'close',
          keys: const [StratumKey.primary(), StratumKey.character('W')],
          onInvoked: () => runs.save++,
        );
        return _app(
          _Host(shortcut: close),
          declared: [close],
          skipsReservedKeysCheck: true,
        );
      },
    };
    for (final MapEntry(key: name, value: app) in inertCases.entries) {
      testWidgets('with no own action, a shortcut $name leaves the host '
          'dimmed, off the Tab order, and running nothing on a tap', (
        tester,
      ) async {
        addTearDown(() => debugIsWebOverride = null);
        final runs = _Runs();
        await tester.pumpWidget(app(runs));

        await tester.tap(find.byKey(_hostKey), warnIfMissed: false);

        expect(_hostDims(tester), isTrue);
        expect(await _tabReachesHost(tester), isFalse);
        expect(runs.save, 0);
      }, variant: _macOS);
    }

    testWidgets('a host with no shortcut keeps its own look and Tab stop', (
      tester,
    ) async {
      final runs = _Runs();
      await tester.pumpWidget(_app(_Host(ownAction: runs.ownAction)));

      expect(_hostDims(tester), isFalse);
      expect(await _tabReachesHost(tester), isTrue);
    }, variant: _macOS);

    testWidgets('a shortcut no scope above declares fails an assert', (
      tester,
    ) async {
      late BuildContext host;
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) {
              host = context;
              return const SizedBox();
            },
          ),
        ),
      );

      expect(
        () => ShortcutHint.of(
          host,
          _Runs().shortcut(),
          componentDisabled: false,
          ownAction: null,
        ),
        throwsAssertionNaming("'save'"),
      );
    }, variant: _macOS);
  });

  group('name', () {
    testWidgets('the name ends with a comma and the key phrase while caps '
        'show, also when the host hides its own caps', (tester) async {
      final runs = _Runs();
      final save = runs.shortcut();
      final handle = tester.ensureSemantics();
      for (final hidesOwnCaps in [false, true]) {
        await tester.pumpWidget(
          _app(
            _Host(
              shortcut: save,
              ownAction: runs.ownAction,
              hidesOwnCaps: hidesOwnCaps,
            ),
            declared: [save],
          ),
        );

        expect(
          tester.getSemantics(find.byKey(_hostKey)),
          matchesSemantics(
            label: 'Save, Command S',
            isButton: true,
            hasEnabledState: true,
            isEnabled: true,
            isFocusable: true,
            hasTapAction: true,
            hasFocusAction: true,
          ),
        );
      }
      handle.dispose();
    }, variant: _macOS);

    testWidgets('the name holds no key names under never', (tester) async {
      final runs = _Runs();
      final save = runs.shortcut();
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          _Host(shortcut: save, ownAction: runs.ownAction),
          declared: [save],
          visibility: .never,
        ),
      );

      expect(tester.getSemantics(find.byKey(_hostKey)).label, 'Save');
      handle.dispose();
    }, variant: _macOS);
  });

  group('disabled', () {
    testWidgets('a disabled shortcut dims the caps and its keys run nothing', (
      tester,
    ) async {
      final runs = _Runs();
      final save = runs.shortcut(disabled: true);
      await tester.pumpWidget(
        _app(
          _Host(shortcut: save, ownAction: runs.ownAction),
          declared: [save],
        ),
      );

      await _pressPrimaryS(tester);

      expect(_capsDim(tester), isTrue);
      expect(runs.save, 0);
    }, variant: _macOS);

    testWidgets('a disabled host dims the caps and refuses the tap, while the '
        'keys still run', (tester) async {
      final runs = _Runs();
      final save = runs.shortcut();
      await tester.pumpWidget(
        _app(_Host(shortcut: save, disabled: true), declared: [save]),
      );

      await tester.tap(find.byKey(_hostKey), warnIfMissed: false);
      expect(_capsDim(tester), isTrue);
      expect(runs.save, 0);

      await _pressPrimaryS(tester);
      expect(runs.save, 1);
    }, variant: _macOS);
  });

  group('shown to a trigger', () {
    /// [host] under a trigger, beside a scope declaring [save].
    Widget triggered(Widget host, StratumKeyboardShortcut save) =>
        _app(_Trigger(child: host), declared: [save]);

    testWidgets('a host whose name holds the key names reports its '
        'shortcut, also while it hides its own caps, unless it opts out', (
      tester,
    ) async {
      final save = _Runs().shortcut();
      final cases = {
        const _Host(registersWithTrigger: false): false,
        const _Host(hidesOwnCaps: true): true,
        const _Host(): true,
      };
      for (final MapEntry(key: host, value: shows) in cases.entries) {
        await tester.pumpWidget(
          triggered(
            _Host(
              shortcut: save,
              registersWithTrigger: host.registersWithTrigger,
              hidesOwnCaps: host.hidesOwnCaps,
            ),
            save,
          ),
        );
        await tester.pump();

        expect(_shownOf(tester).shows('save'), shows);
      }
    }, variant: _macOS);

    testWidgets('a host whose shortcut turns null stops reporting it', (
      tester,
    ) async {
      final save = _Runs().shortcut();
      await tester.pumpWidget(triggered(_Host(shortcut: save), save));
      await tester.pump();

      await tester.pumpWidget(triggered(const _Host(), save));
      await tester.pump();

      expect(_shownOf(tester).shows('save'), isFalse);
      expect(find.text('trigger: Save, Command S'), findsOneWidget);
    }, variant: _macOS);

    testWidgets('a host that leaves the tree gives the trigger back its key '
        'names with no other rebuild', (tester) async {
      final save = _Runs().shortcut();
      final host = ValueNotifier<bool>(true);
      addTearDown(host.dispose);
      await tester.pumpWidget(
        triggered(
          ValueListenableBuilder<bool>(
            valueListenable: host,
            builder: (_, hasHost, _) =>
                hasHost ? _Host(shortcut: save) : const SizedBox(),
          ),
          save,
        ),
      );
      await tester.pump();
      expect(find.text('trigger: Save'), findsOneWidget);

      host.value = false;
      await tester.pump();
      await tester.pump();

      expect(find.text('trigger: Save, Command S'), findsOneWidget);
    }, variant: _macOS);
  });

  group('disabled tap', () {
    testWidgets('a disabled component gets no tap, own action or not', (
      tester,
    ) async {
      final runs = _Runs();
      final save = runs.shortcut();
      await tester.pumpWidget(_app(_Host(shortcut: save), declared: [save]));
      final context = tester.element(find.byKey(_hostKey));

      for (final ownAction in [null, runs.ownAction]) {
        expect(
          ShortcutHint.of(
            context,
            save,
            componentDisabled: true,
            ownAction: ownAction,
          ).tap,
          isNull,
        );
      }
    }, variant: _macOS);
  });
}
