@TestOn('vm')
library;

import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_builder.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../fakes/cursor_probe.dart'
    show cursorAt, sentinelCursor, withCursorSentinel;
import '../fakes/fake_stratum_theme.dart';

// Build Gate rows of FocusBuilder:
// Contrast and labels, contrast in every theme n/a: no paint of its own and
//   no focus ring.
// Keyboard and focus n/a: an observer takes no focus and adds no Tab stop; the
//   wrapped widgets keep their own Tab order and focused looks.
// Reduced motion n/a: it runs no animation and paints nothing.
// Text scale n/a: no text of its own and no footprint of its own.
// Target size n/a: not interactive; the wrapped widgets keep their own targets.
// Pointer and drag n/a: it handles no gesture and no tap.
// Theme look, custom style n/a: a primitive, not a component; it draws no
//   visual value and takes no customStyle.

/// A component on the stateless base, which gives its child the disabled
/// scope of a disabled component.
class _Component extends StratumStatelessWidget {
  const new({super.disabled, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// [child], counting its own builds through [onBuild].
class _Counted extends StatelessWidget {
  const new({required this.onBuild, required this.child});

  final VoidCallback onBuild;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    onBuild();
    return child;
  }
}

FocusNode _node(String label) {
  final node = FocusNode(debugLabel: label);
  addTearDown(node.dispose);
  return node;
}

/// [child] under a [MaterialApp], which a [TextField] needs, with the test
/// theme.
Widget _app(Widget child) =>
    MaterialApp(home: Material(child: themedHost(child)));

/// The delivery address group: a focus builder around a street and a city
/// field, whose look reads 'group focused' or 'group idle'.
Widget _addressGroup({
  required FocusNode street,
  required FocusNode city,
  List<bool>? changes,
  List<bool>? seen,
}) => FocusBuilder(
  onFocusChange: changes?.add,
  builder: (context, focused, child) {
    seen?.add(focused);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [Text(focused ? 'group focused' : 'group idle'), child!],
    );
  },
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox(width: 200, child: TextField(focusNode: street)),
      SizedBox(width: 200, child: TextField(focusNode: city)),
    ],
  ),
);

void main() {
  group('FocusBuilder', () {
    testWidgets('a tap on a field '
        'inside builds the focused look and calls onFocusChange(true)', (
      tester,
    ) async {
      final changes = <bool>[];
      final street = _node('street');
      await tester.pumpWidget(
        _app(
          _addressGroup(street: street, city: _node('city'), changes: changes),
        ),
      );
      expect(find.text('group idle'), findsOneWidget);

      await tester.tap(find.byType(TextField).first);
      await tester.pump();

      expect(street.hasPrimaryFocus, isTrue);
      expect(find.text('group focused'), findsOneWidget);
      expect(changes, [true]);
    });

    testWidgets('Tab from the street field to the '
        'city field keeps the look and calls nothing', (tester) async {
      final changes = <bool>[];
      final seen = <bool>[];
      final city = _node('city');
      await tester.pumpWidget(
        _app(
          _addressGroup(
            street: _node('street'),
            city: city,
            changes: changes,
            seen: seen,
          ),
        ),
      );
      await tester.tap(find.byType(TextField).first);
      await tester.pump();
      final calls = seen.length;

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      expect(city.hasPrimaryFocus, isTrue);
      expect(find.text('group focused'), findsOneWidget);
      expect(seen, hasLength(calls));
      expect(changes, [true]);
    });

    testWidgets('focus leaving the group builds the idle look and '
        'calls onFocusChange(false)', (tester) async {
      final changes = <bool>[];
      final outside = _node('outside');
      await tester.pumpWidget(
        _app(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _addressGroup(
                street: _node('street'),
                city: _node('city'),
                changes: changes,
              ),
              SizedBox(width: 200, child: TextField(focusNode: outside)),
            ],
          ),
        ),
      );
      await tester.tap(find.byType(TextField).first);
      await tester.pump();

      outside.requestFocus();
      await tester.pump();

      expect(find.text('group idle'), findsOneWidget);
      expect(changes, [true, false]);
    });

    testWidgets('the builder and onFocusChange see the new '
        'value in the same frame', (tester) async {
      final changes = <bool>[];
      final seen = <bool>[];
      final street = _node('street');
      await tester.pumpWidget(
        _app(
          _addressGroup(
            street: street,
            city: _node('city'),
            changes: changes,
            seen: seen,
          ),
        ),
      );

      street.requestFocus();
      await tester.pump();

      expect(changes, [true]);
      expect(seen.last, isTrue);
    });

    testWidgets('mouse cursor: the wrapped widget keeps its own cursor, and '
        'taps reach it, and the footprint stays the same', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        themedHost(
          FocusBuilder(
            builder: (context, focused, child) => child!,
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                // A childless box takes no hit of its own.
                behavior: HitTestBehavior.opaque,
                onTap: () => taps++,
                child: const SizedBox(width: 40, height: 40),
              ),
            ),
          ),
        ),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await tester.pump();

      await mouse.moveTo(tester.getCenter(find.byType(FocusBuilder)));
      await tester.pump();
      await tester.tap(find.byType(FocusBuilder));

      expect(tester.getSize(find.byType(FocusBuilder)), const Size(40, 40));
      expect(
        tester.binding.mouseTracker.debugDeviceActiveCursor(1),
        SystemMouseCursors.click,
      );
      expect(taps, 1);
    });

    testWidgets('mouse cursor: a wrapped widget with no cursor of its own '
        'shows the cursor behind the builder, so the builder adds none', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          withCursorSentinel(
            Center(
              child: FocusBuilder(
                builder: (context, focused, child) => child!,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {},
                  child: const SizedBox(width: 40, height: 40),
                ),
              ),
            ),
          ),
        ),
      );

      expect(
        await cursorAt(tester, tester.getCenter(find.byType(FocusBuilder))),
        sentinelCursor,
      );
    });

    testWidgets('Tab lands straight in '
        'a wrapped text field, with no stop and no ring on the wrapper', (
      tester,
    ) async {
      final before = _node('before');
      final field = _node('field');
      await tester.pumpWidget(
        _app(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(width: 200, child: TextField(focusNode: before)),
              FocusBuilder(
                builder: (context, focused, child) => child!,
                child: SizedBox(width: 200, child: TextField(focusNode: field)),
              ),
            ],
          ),
        ),
      );
      before.requestFocus();
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      expect(field.hasPrimaryFocus, isTrue);
      expect(find.byType(StratumFocusBorder), findsNothing);
    });

    testWidgets('a subtree with no node that takes focus '
        'stays unfocused', (tester) async {
      final seen = <bool>[];
      final outside = _node('outside');
      await tester.pumpWidget(
        _app(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FocusBuilder(
                builder: (context, focused, child) {
                  seen.add(focused);
                  return const Text('label');
                },
              ),
              SizedBox(width: 200, child: TextField(focusNode: outside)),
            ],
          ),
        ),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      expect(outside.hasPrimaryFocus, isTrue);
      expect(seen, everyElement(isFalse));
    });

    testWidgets('child reaches builder as the same '
        'widget on every call and does not rebuild', (tester) async {
      var childBuilds = 0;
      final inner = _node('inner');
      final counted = _Counted(
        onBuild: () => childBuilds++,
        child: Focus(
          focusNode: inner,
          child: const SizedBox(width: 40, height: 20),
        ),
      );
      final received = <Widget?>[];
      await tester.pumpWidget(
        themedHost(
          FocusBuilder(
            builder: (context, focused, child) {
              received.add(child);
              return child!;
            },
            child: counted,
          ),
        ),
      );

      inner.requestFocus();
      await tester.pump();
      // The focus change lands in a microtask (FocusManager
      // .applyFocusChangesIfNeeded), which the preceding bare pump() checked
      // for a frame before flushing; one more pump drains it. The first bare
      // requestFocus() has the same gap when no frame is already scheduled.
      await tester.pump();
      inner.unfocus();
      await tester.pump();
      await tester.pump();

      expect(received, hasLength(3));
      expect(received, everyElement(same(counted)));
      expect(childBuilds, 1);
    });

    testWidgets('removing a focused builder calls no listener and '
        'throws nothing', (tester) async {
      final changes = <bool>[];
      await tester.pumpWidget(
        _app(
          _addressGroup(
            street: _node('street'),
            city: _node('city'),
            changes: changes,
          ),
        ),
      );
      await tester.tap(find.byType(TextField).first);
      await tester.pump();

      await tester.pumpWidget(_app(const SizedBox()));
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(changes, [true]);
    });

    testWidgets('screen reader: the group label reads '
        'before its street field', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          FocusBuilder(
            semantics: const SemanticsProperties(label: 'ที่อยู่จัดส่ง'),
            builder: (context, focused, child) => child!,
            child: Semantics(
              container: true,
              textField: true,
              label: 'ถนน',
              child: const SizedBox(width: 80, height: 20),
            ),
          ),
        ),
      );

      expect(
        tester.getSemantics(find.bySemanticsLabel('ที่อยู่จัดส่ง')),
        matchesSemantics(
          label: 'ที่อยู่จัดส่ง',
          children: [matchesSemantics(label: 'ถนน', isTextField: true)],
        ),
      );
      handle.dispose();
    });

    testWidgets('screen reader: null semantics adds no node; '
        'the wrapped node reads unchanged', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          FocusBuilder(
            builder: (context, focused, child) => child!,
            child: Semantics(
              container: true,
              textField: true,
              label: 'Field',
              child: const SizedBox(width: 80, height: 20),
            ),
          ),
        ),
      );

      expect(
        tester.getSemantics(find.bySemanticsLabel('Field')),
        matchesSemantics(label: 'Field', isTextField: true),
      );
      expect(
        find.descendant(
          of: find.byType(FocusBuilder),
          matching: find.byType(Semantics),
        ),
        // FocusBuilder always builds its own `container: false`
        // `Semantics.fromProperties` wrapper (one), plus the wrapped
        // field's own `Semantics` (one) — two widgets, but still no extra
        // accessibility node, proven above by the unchanged 'Field' node.
        findsNWidgets(2),
      );
      handle.dispose();
    });

    testWidgets('toggling semantics null <-> a value '
        "keeps a focused field's State and focus, instead of remounting "
        'it', (tester) async {
      SemanticsProperties? semantics;
      late StateSetter setSemantics;
      final field = _node('field');
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (context, setter) {
              setSemantics = setter;
              return FocusBuilder(
                semantics: semantics,
                builder: (context, focused, child) => child!,
                child: SizedBox(width: 200, child: TextField(focusNode: field)),
              );
            },
          ),
        ),
      );
      field.requestFocus();
      await tester.pump();
      final before = tester.state(find.byType(EditableText));

      setSemantics(() => semantics = const SemanticsProperties(label: 'Field'));
      await tester.pump();
      expect(tester.state(find.byType(EditableText)), same(before));
      expect(field.hasFocus, isTrue);

      setSemantics(() => semantics = null);
      await tester.pump();
      expect(tester.state(find.byType(EditableText)), same(before));
      expect(field.hasFocus, isTrue);
    });

    testWidgets('a focused field whose component turns '
        'disabled loses focus, reads false, and calls nothing', (tester) async {
      final changes = <bool>[];
      final street = _node('street');
      final group = _addressGroup(
        street: street,
        city: _node('city'),
        changes: changes,
      );
      await tester.pumpWidget(_app(_Component(disabled: false, child: group)));
      await tester.tap(find.byType(TextField).first);
      await tester.pump();
      expect(changes, [true]);

      await tester.pumpWidget(_app(_Component(disabled: true, child: group)));
      await tester.pump();

      expect(street.hasFocus, isFalse);
      expect(find.text('group idle'), findsOneWidget);
      expect(changes, [true]);
    });

    testWidgets(
      "color-only meaning: under high contrast the app's text cue for focus "
      'shows',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Material(
              child: StratumThemeApplication(
                themes: defaultThemeSet,
                themeMode: ThemeMode.light,
                highContrast: StratumHighContrastMode.on,
                child: Center(
                  child: _addressGroup(
                    street: _node('street'),
                    city: _node('city'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.byType(TextField).first);
        await tester.pump();

        expect(find.text('group focused'), findsOneWidget);
      },
    );

    test('the dartdoc names the '
        "observer's limits and warns against color-only state", () {
      final source = File(
        'lib/src/components/common/utility/focus_builder.dart',
      ).readAsStringSync();

      for (final text in [
        '(WCAG 1.4.1)',
        '`ContainerLayout(interaction:)`',
        '`InteractionState.focused`',
      ]) {
        expect(source, contains(text), reason: text);
      }
    });
  });
}
