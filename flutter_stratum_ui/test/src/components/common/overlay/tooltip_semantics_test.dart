import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_setup.dart';
import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_dropdown_option.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_shortcut_hint_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_touch_trigger.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/tooltip_trigger.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/dropdown.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/tag_dropdown.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip_container.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/fake_stratum_theme.dart';

const _triggerKey = Key('trigger');
const _name = 'Save';
const _hint = 'Save the draft';
const _other = 'Bold';
const _outer = 'Menu';
const _busy = 'Loading';
const _percent = '40%';

Widget _app(
  Widget child, {
  StratumShortcutHintVisibility visibility = .always,
}) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  home: themedHost(
    ShortcutSetup(
      overrides: const {},
      hintVisibility: visibility,
      child: StratumShortcutScope(shortcuts: [_save()], child: child),
    ),
  ),
);

/// The save shortcut a scope above the trigger declares.
StratumKeyboardShortcut _save() => StratumKeyboardShortcut(
  id: 'save',
  keys: const [StratumKey.primary(), StratumKey.character('S')],
  onInvoked: () {},
);

/// A bare glyph on the tap surface, with no name of its own.
Widget _glyph() => StratumInkWell(
  key: _triggerKey,
  onTap: () {},
  child: const SizedBox(width: 24, height: 24),
);

/// The same surface, named by its own semantics.
Widget _named({String label = _name, Key? key = _triggerKey}) => StratumInkWell(
  key: key,
  onTap: () {},
  semantics: SemanticsProperties(label: label),
  child: const SizedBox(width: 24, height: 24),
);

const _ownHint = 'Its own hint';

/// The named surface, with a tooltip of its own.
Widget _ownTip() => StratumInkWell(
  key: _triggerKey,
  onTap: () {},
  semantics: const SemanticsProperties(label: _other, tooltip: _ownHint),
  child: const SizedBox(width: 24, height: 24),
);

/// A tap surface whose name is its visible text.
Widget _visibleText() =>
    StratumInkWell(key: _triggerKey, onTap: () {}, child: const Text(_name));

/// Keeps a count in its State, so a rebuilt tree shows whether it survived.
class _Probe extends StatefulWidget {
  const new();

  @override
  State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends State<_Probe> {
  int taps = 0;

  @override
  Widget build(BuildContext context) => const SizedBox(width: 24, height: 24);
}

/// A trigger that names nothing, around [child].
Widget _unnaming(Widget child) => TooltipTrigger(
  controller: StratumOverlayController(),
  side: StratumOverlaySide.top,
  triggerLabel: _other,
  description: _other,
  namesTrigger: false,
  touchTrigger: StratumTouchTrigger.longPress,
  interactive: false,
  overlayBuilder: (context, side, arrowOffset) => const SizedBox(),
  child: child,
);

/// A child that is not a Stratum control.
Widget _plain() => const SizedBox(key: _triggerKey, width: 24, height: 24);

Widget _container(
  Widget child, {
  String triggerLabel = _name,
  String? text = _hint,
  StratumKeyboardShortcut? shortcut,
  StratumOverlayController? controller,
}) => StratumSimpleTooltipContainer(
  triggerLabel: triggerLabel,
  text: text,
  shortcut: shortcut,
  controller: controller,
  child: child,
);

/// Every semantics node of the screen as it reads, flagged by what it says.
List<SemanticsData> _nodes(WidgetTester tester) {
  final found = <SemanticsData>[];
  void visit(SemanticsNode node) {
    final data = node.getSemanticsData();
    if (data.label.isNotEmpty || data.tooltip.isNotEmpty) found.add(data);
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  final owner = tester.binding.renderViews.first.owner!.semanticsOwner!;
  visit(owner.rootSemanticsNode!);
  return found;
}

/// A widget test run with the semantics tree on, off again when it ends.
void _semanticsTest(
  String description,
  Future<void> Function(WidgetTester tester) body,
) {
  testWidgets(description, (tester) async {
    final handle = tester.ensureSemantics();
    try {
      await body(tester);
    } finally {
      handle.dispose();
    }
  });
}

Future<void> _open(
  WidgetTester tester,
  StratumOverlayController controller,
) async {
  controller.open();
  await tester.pumpAndSettle();
}

void main() {
  late StratumOverlayController controller;

  setUp(() {
    controller = StratumOverlayController();
    addTearDown(controller.dispose);
  });

  group('screen reader:', () {
    _semanticsTest('an unnamed icon-only trigger reads the hint as its name, '
        'once, with no description', (tester) async {
      await tester.pumpWidget(
        _app(_container(_glyph(), text: _name, controller: controller)),
      );
      await _open(tester, controller);

      final reading = _nodes(tester);

      expect(reading, hasLength(1));
      expect(reading.single.label, _name);
      expect(reading.single.tooltip, isEmpty);
    });

    _semanticsTest('a named trigger keeps its name and reads the hint as its '
        'description', (tester) async {
      await tester.pumpWidget(
        _app(_container(_named(), controller: controller)),
      );
      await _open(tester, controller);

      final reading = _nodes(tester);

      expect(reading, hasLength(1));
      expect(reading.single.label, _name);
      expect(reading.single.tooltip, _hint);
    });

    _semanticsTest('a hint equal to the name adds no node and no description', (
      tester,
    ) async {
      await tester.pumpWidget(_app(_named()));
      final bare = _nodes(tester);
      await tester.pumpWidget(
        _app(_container(_named(), text: _name, controller: controller)),
      );
      await _open(tester, controller);

      final reading = _nodes(tester);

      expect(reading, hasLength(bare.length));
      expect(reading.single.label, _name);
      expect(reading.single.tooltip, isEmpty);
    });

    for (final text in <String?>[null, '']) {
      _semanticsTest('an empty hint (${text == null ? 'null' : 'empty'}) adds '
          'no semantics and opens nothing', (tester) async {
        await tester.pumpWidget(_app(_named(label: _other)));
        final bare = _nodes(tester);
        await tester.pumpWidget(
          _app(
            _container(
              _named(label: _other),
              text: text,
              controller: controller,
            ),
          ),
        );
        controller.open();
        await tester.pumpAndSettle();

        final reading = _nodes(tester);

        expect(find.byType(StratumSimpleTooltip), findsNothing);
        expect(reading, hasLength(bare.length));
        expect(reading.single.label, _other);
        expect(reading.single.tooltip, isEmpty);
      });
    }

    _semanticsTest('a trigger that names nothing passes the name of the '
        'trigger above on to its child', (tester) async {
      await tester.pumpWidget(
        _app(
          TriggerSemanticsScope(
            label: _outer,
            description: null,
            isExpanded: null,
            claim: TriggerClaim(),
            isTooltip: false,
            child: _unnaming(_glyph()),
          ),
        ),
      );

      final reading = _nodes(tester);

      expect(reading, hasLength(1));
      expect(reading.single.label, _outer);
      expect(reading.single.tooltip, isEmpty);
    });

    _semanticsTest('a plain child gets one merged node named by the label', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(_container(_plain(), controller: controller)),
      );
      await _open(tester, controller);

      final reading = _nodes(tester);

      expect(reading, hasLength(1));
      expect(reading.single.label, _name);
      expect(reading.single.tooltip, _hint);
    });

    for (final open in [false, true]) {
      _semanticsTest('a declared shortcut ends the description with its key '
          'names while the caps show, bubble ${open ? 'open' : 'closed'}', (
        tester,
      ) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        await tester.pumpWidget(
          _app(_container(_named(), shortcut: _save(), controller: controller)),
        );
        if (open) await _open(tester, controller);

        final reading = _nodes(tester);

        expect(reading, hasLength(1));
        expect(reading.single.label, _name);
        expect(reading.single.tooltip, '$_hint, Command S');
      });
    }

    for (final text in <String?>[null, '']) {
      _semanticsTest('an empty hint (${text == null ? 'null' : 'empty'}) with '
          'a shortcut reads the child as it reads bare', (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        await tester.pumpWidget(_app(_ownTip()));
        final bare = _nodes(tester);
        await tester.pumpWidget(
          _app(
            _container(
              _ownTip(),
              text: text,
              shortcut: _save(),
              controller: controller,
            ),
          ),
        );

        final reading = _nodes(tester);

        List<(String, String)> read(List<SemanticsData> nodes) => [
          for (final node in nodes) (node.label, node.tooltip),
        ];
        expect(read(reading), read(bare));
        expect(read(reading), [(_other, _ownHint)]);
        expect(
          reading.any(
            (node) =>
                node.label.contains('Command') ||
                node.tooltip.contains('Command'),
          ),
          isFalse,
        );
      });
    }

    _semanticsTest('hint visibility never leaves the key names out of the '
        'description', (tester) async {
      await tester.pumpWidget(
        _app(
          _container(_named(), shortcut: _save(), controller: controller),
          visibility: StratumShortcutHintVisibility.never,
        ),
      );

      expect(_nodes(tester).single.tooltip, _hint);
    });

    _semanticsTest('a child that shows the same shortcut reads the key names '
        'once, in its name and not in the description', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      await tester.pumpWidget(
        _app(
          _container(
            StratumButton(label: _name, shortcut: _save()),
            shortcut: _save(),
            controller: controller,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(_nodes(tester).map((node) => (node.label, node.tooltip)), [
        ('$_name, Command S', _hint),
      ]);
    });

    for (final (name, text) in [('focused', ''), ('filled', 'ann')]) {
      _semanticsTest('a $name field that shows the same shortcut reads the '
          'key names once', (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);
        final textController = TextEditingController(text: text);
        addTearDown(textController.dispose);
        await tester.pumpWidget(
          _app(
            _container(
              SizedBox(
                width: 300,
                child: StratumTextInput(
                  label: _name,
                  focusNode: focusNode,
                  controller: textController,
                  shortcut: _save(),
                ),
              ),
              shortcut: _save(),
              controller: controller,
            ),
          ),
        );
        if (text.isEmpty) focusNode.requestFocus();
        await tester.pumpAndSettle();

        final nodes = _nodes(tester);
        expect(
          nodes.where((node) => node.tooltip.contains('Command S')),
          isEmpty,
          reason: 'the description repeats the key names',
        );
        expect(
          nodes.where((node) => node.label.contains('$_name, Command S')),
          isNotEmpty,
        );
      });
    }

    const options = [
      StratumDropdownOption(value: 0, label: 'Draft'),
      StratumDropdownOption(value: 1, label: 'Final'),
    ];
    final hiddenCaps = <String, Widget Function()>{
      'dropdown holding a value': () => StratumDropdown<int>(
        label: _name,
        options: options,
        value: 0,
        shortcut: _save(),
      ),
      'loading dropdown': () => StratumDropdown<int>(
        label: _name,
        options: options,
        loading: true,
        shortcut: _save(),
      ),
      'tag dropdown holding a tag': () => StratumTagDropdown<int>(
        label: _name,
        options: options,
        value: const {0},
        shortcut: _save(),
      ),
      'loading tag dropdown': () => StratumTagDropdown<int>(
        label: _name,
        options: options,
        loading: true,
        shortcut: _save(),
      ),
    };
    for (final MapEntry(key: name, value: field) in hiddenCaps.entries) {
      _semanticsTest('a $name, whose name keeps the same shortcut, reads the '
          'key names once', (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        await tester.pumpWidget(
          _app(
            _container(
              SizedBox(width: 300, child: field()),
              shortcut: _save(),
              controller: controller,
            ),
          ),
        );
        await tester.pump();

        final nodes = _nodes(tester);
        expect(
          nodes.where((node) => node.tooltip.contains('Command S')),
          isEmpty,
          reason: 'the description repeats the key names',
        );
        expect(
          nodes.where((node) => node.label.contains('Command S')),
          isNotEmpty,
        );
      });
    }

    _semanticsTest('a child that shows another shortcut reads its own key '
        "names in its name and the tooltip's in the description", (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final other = StratumKeyboardShortcut(
        id: 'other',
        keys: const [StratumKey.primary(), StratumKey.character('O')],
        onInvoked: () {},
      );
      await tester.pumpWidget(
        WidgetsApp(
          color: const Color(0xFF000000),
          pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (context, _, _) => builder(context),
          ),
          home: themedHost(
            ShortcutSetup(
              overrides: const {},
              hintVisibility: StratumShortcutHintVisibility.always,
              child: StratumShortcutScope(
                shortcuts: [_save(), other],
                child: _container(
                  StratumButton(label: _name, shortcut: other),
                  shortcut: _save(),
                  controller: controller,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(_nodes(tester).map((node) => (node.label, node.tooltip)), [
        ('$_name, Command O', '$_hint, Command S'),
      ]);
    });

    _semanticsTest('the open bubble adds no node', (tester) async {
      await tester.pumpWidget(
        _app(_container(_named(), controller: controller)),
      );
      final closed = _nodes(tester);
      await _open(tester, controller);

      final reading = _nodes(tester);

      expect(find.byType(StratumSimpleTooltip), findsOneWidget);
      expect(reading, hasLength(closed.length));
      expect(reading.where((data) => data.label.contains(_hint)), isEmpty);
    });
    _semanticsTest('a visible-text trigger reads the label once, whatever its '
        'own text says', (tester) async {
      await tester.pumpWidget(
        _app(_container(_visibleText(), controller: controller)),
      );
      await _open(tester, controller);

      final reading = _nodes(tester);

      expect(reading, hasLength(1));
      expect(reading.single.label, _name);
      expect(reading.single.tooltip, _hint);
    });

    _semanticsTest('an icon-only trigger reads exactly the label', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(_container(_glyph(), controller: controller)),
      );
      await _open(tester, controller);

      final reading = _nodes(tester);

      expect(reading, hasLength(1));
      expect(reading.single.label, _name);
      expect(reading.single.tooltip, _hint);
    });
    _semanticsTest('a trigger around two surfaces names one and leaves the '
        'other its own label', (tester) async {
      await tester.pumpWidget(
        _app(
          _container(
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _named(label: 'Bold', key: null),
                _named(label: 'Italic', key: null),
              ],
            ),
            triggerLabel: 'Format',
            controller: controller,
          ),
        ),
      );
      await _open(tester, controller);

      final reading = _nodes(tester);

      expect(
        reading.map((data) => data.label),
        unorderedEquals(['Format', 'Italic']),
      );
      final format = reading.singleWhere((data) => data.label == 'Format');
      expect(format.tooltip, _hint);
    });

    _semanticsTest('the next surface takes the name when its holder leaves', (
      tester,
    ) async {
      Widget app({required bool hasBold}) => _app(
        _container(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (hasBold) _named(label: 'Bold', key: const ValueKey('bold')),
              _named(label: 'Italic', key: const ValueKey('italic')),
            ],
          ),
          triggerLabel: 'Format',
          controller: controller,
        ),
      );
      await tester.pumpWidget(app(hasBold: true));

      await tester.pumpWidget(app(hasBold: false));
      await tester.pump();
      await tester.pump();

      final reading = _nodes(tester);
      expect(reading, hasLength(1));
      expect(reading.single.label, 'Format');
      expect(reading.single.tooltip, _hint);
    });

    _semanticsTest('a busy mark with its own node below the named surface '
        'stays a node, read after the name with its label and value', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          _container(
            StratumInkWell(
              key: _triggerKey,
              onTap: () {},
              semantics: const SemanticsProperties(label: _name),
              child: Semantics(
                container: true,
                role: SemanticsRole.loadingSpinner,
                label: _busy,
                value: _percent,
                child: const SizedBox(width: 24, height: 24),
              ),
            ),
            controller: controller,
          ),
        ),
      );
      await _open(tester, controller);

      final reading = _nodes(tester);

      expect(reading.map((data) => data.label), [_name, _busy]);
      expect(reading.first.tooltip, _hint);
      expect(reading.last.role, SemanticsRole.loadingSpinner);
      expect(reading.last.value, _percent);
    });

    _semanticsTest('a surface that excludes its own semantics is named by '
        'the trigger once', (tester) async {
      await tester.pumpWidget(
        _app(
          _container(
            StratumInkWell(
              key: _triggerKey,
              excludeFromSemantics: true,
              onTap: () {},
              child: const Text(_name),
            ),
            controller: controller,
          ),
        ),
      );
      await _open(tester, controller);

      final reading = _nodes(tester);

      expect(reading, hasLength(1));
      expect(reading.single.label, _name);
      expect(reading.single.tooltip, _hint);
    });

    _semanticsTest('a plain child holding the same text reads the label once', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(_container(const Text(_name, key: _triggerKey))),
      );

      final reading = _nodes(tester);

      expect(reading, hasLength(1));
      expect(reading.single.label, _name);
    });

    _semanticsTest('swapping a surface for a plain child names the plain child '
        'in the same frame', (tester) async {
      await tester.pumpWidget(
        _app(_container(_named(label: _other), controller: controller)),
      );
      await tester.pumpWidget(
        _app(_container(_plain(), controller: controller)),
      );

      final reading = _nodes(tester);

      expect(reading, hasLength(1));
      expect(reading.single.label, _name);
    });

    _semanticsTest('turning the text off while open closes the tooltip', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(_container(_named(), controller: controller)),
      );
      await _open(tester, controller);

      await tester.pumpWidget(
        _app(_container(_named(), text: '', controller: controller)),
      );
      await tester.pumpAndSettle();

      expect(controller.isOpen, isFalse);
      expect(find.byType(StratumSimpleTooltip), findsNothing);
    });
  });

  testWidgets('a child keeps its State and focus while the text flips between '
      'empty and set', (tester) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    Widget app(String? text) => _app(
      _container(
        StratumInkWell(
          key: _triggerKey,
          focusNode: node,
          onTap: () {},
          child: const _Probe(),
        ),
        text: text,
        controller: controller,
      ),
    );
    await tester.pumpWidget(app(''));
    final state = tester.state<_ProbeState>(find.byType(_Probe))..taps = 3;
    node.requestFocus();
    await tester.pump();

    for (final text in <String?>[_hint, '', null, _hint]) {
      await tester.pumpWidget(app(text));

      expect(tester.state<_ProbeState>(find.byType(_Probe)), same(state));
      expect(state.taps, 3);
      expect(node.hasFocus, isTrue);
    }
  });
}
