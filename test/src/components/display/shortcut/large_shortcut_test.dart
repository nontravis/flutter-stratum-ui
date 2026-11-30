import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/pressed_key_source.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/large_shortcut_cap.dart';
import 'package:flutter_stratum_ui/src/src.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../common/fakes/fake_stratum_theme.dart';
import 'large_shortcut_test_support.dart';

var _presses = 0;
void _press() => _presses++;

// Widget-specific: the widget under test and its moving part.
Widget _widget({
  StratumKey keyboardKey = const StratumKey.command(),
  bool darkKeys = false,
  FullWidgetState state = FullWidgetState.normal,
  bool disabled = false,
  bool pressesOnKey = false,
  VoidCallback? onPressed,
  String? semanticLabel,
  WidgetStyle? customStyle,
}) => StratumLargeShortcut(
  keyboardKey: keyboardKey,
  darkKeys: darkKeys,
  state: state,
  disabled: disabled,
  pressesOnKey: pressesOnKey,
  onPressed: onPressed,
  semanticLabel: semanticLabel,
  customStyle: customStyle,
);
Finder get _subject => find.byType(StratumLargeShortcut);

/// The ring color the cap's `StratumInkWell` paints, the last `drawDRRect`
/// under it.
Color _look(WidgetTester tester) {
  late Color color;
  expect(
    tester.renderObject(
      find.descendant(of: _subject, matching: find.byType(StratumFocusBorder)),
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

/// Whether the focused widget sits inside the cap.
bool _capHasFocus() =>
    FocusManager.instance.primaryFocus?.context
        ?.findAncestorWidgetOfExactType<StratumLargeShortcut>() !=
    null;

void main() {
  setUp(() => _presses = 0);
  tearDown(PressedKeySource.resetForTesting);

  group('StratumLargeShortcut', () {
    testWidgets('each modifier cap shows its glyph above its lower-cased word '
        'at its drawn minimum width', (tester) async {
      useMobileWindow(tester);

      for (final (key, glyph, word, width) in [
        (const StratumKey.shift(), '⇧', 'shift', shiftMinWidth),
        (const StratumKey.control(), '⌃', 'control', controlMinWidth),
        (const StratumKey.option(), '⌥', 'option', optionMinWidth),
        (const StratumKey.command(), '⌘', 'command', commandMinWidth),
      ]) {
        await tester.pumpWidget(themedHost(_widget(keyboardKey: key)));
        await tester.pumpAndSettle();
        final face = capFaceRect(tester, word);
        final glyphRect = tester.getRect(find.text(glyph));
        final wordRect = tester.getRect(find.text(word));
        expect(capFaceRect(tester, glyph), face, reason: word);
        expect(glyphRect.bottom, lessThanOrEqualTo(wordRect.top), reason: word);
        // The test font draws wider than the theme's, so a long word may
        // widen its cap past the drawn width.
        expect(
          face.size,
          Size(math.max(width, wordRect.width + 2 * modifierInset), capHeight),
          reason: word,
        );
        expect(capTextStyle(tester, glyph).fontSize, 12, reason: glyph);
        expect(capTextStyle(tester, word).fontSize, 12, reason: word);
      }
      expect(find.text('Shift'), findsNothing);
    });

    testWidgets("a key's label takes the word's place in the label's own "
        'case', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _widget(keyboardKey: const StratumKey.control(label: 'Ctrl')),
        ),
      );

      expect(find.text('Ctrl'), findsOneWidget);
      expect(find.text('ctrl'), findsNothing);
      expect(find.text('control'), findsNothing);
      expect(find.text('⌃'), findsOneWidget);
    });

    testWidgets('a character cap shows its character at the character size, '
        'as wide as the character plus its side insets', (tester) async {
      useMobileWindow(tester);
      await tester.pumpWidget(
        themedHost(_widget(keyboardKey: const StratumKey.character('S'))),
      );
      final face = capFaceRect(tester, 'S');
      final text = tester.getRect(find.text('S'));

      expect(capTextStyle(tester, 'S').fontSize, 24);
      expect(face.height, capHeight);
      expect(face.width, text.width + 2 * characterInset);
      expect(face.center.dy, moreOrLessEquals(text.center.dy));
    });

    testWidgets('the cap stands on its depth, so its layout is the face plus '
        'the depth tall', (tester) async {
      await tester.pumpWidget(themedHost(_widget()));

      expect(tester.getSize(_subject).height, capHeight + capDepth);
      expect(capFaceRect(tester, 'command').height, capHeight);
      expect(tester.getRect(_subject).top, capFaceRect(tester, 'command').top);
      expect(
        capFill(tester, 'command').borderRadius,
        BorderRadius.circular(capRadius),
      );
    });

    testWidgets('the light cap takes the light keycap gradient, the contrast '
        'border, the keycap shadow, and the primary text', (tester) async {
      await tester.pumpWidget(themedHost(_widget()));
      final colors = fakeTheme.color;

      expect(capFill(tester, 'command').gradient!.colors, [
        colors.keycap.lightTop,
        colors.keycap.lightBottom,
      ]);
      expect(
        capBorder(tester, 'command').border,
        Border.all(color: colors.border.defaults.contrast, width: 0.5),
      );
      expect(capFill(tester, 'command').dropShadow, [
        BoxShadow(
          color: colors.keycap.lightShadow,
          offset: const Offset(0, capDepth),
        ),
      ]);
      for (final text in ['⌘', 'command']) {
        expect(
          capTextStyle(tester, text).color,
          fakeTextColors[FontColor.primary],
          reason: text,
        );
      }
    });

    testWidgets('with darkKeys the cap takes the dark keycap gradient and '
        'on-color text', (tester) async {
      await tester.pumpWidget(themedHost(_widget(darkKeys: true)));
      final colors = fakeTheme.color;

      expect(capFill(tester, 'command').gradient!.colors, [
        colors.keycap.darkTop,
        colors.keycap.darkBottom,
      ]);
      expect(
        capBorder(tester, 'command').border,
        Border.all(color: colors.border.defaults.onColor, width: 0.5),
      );
      expect(capFill(tester, 'command').dropShadow, [
        BoxShadow(
          color: colors.keycap.darkShadow,
          offset: const Offset(0, capDepth),
        ),
      ]);
      for (final text in ['⌘', 'command']) {
        expect(
          capTextStyle(tester, text).color,
          fakeTextColors[FontColor.primaryOnColor],
          reason: text,
        );
      }
    });

    testWidgets('light caps under a dark app theme take the light keycap '
        'tokens as the dark mode resolves them', (tester) async {
      await tester.pumpWidget(modeHost(_widget(), ThemeMode.dark));
      final colors = darkTheme.color;

      expect(capFill(tester, 'command').gradient!.colors, [
        colors.keycap.lightTop,
        colors.keycap.lightBottom,
      ]);
      expect(
        capTextStyle(tester, 'command').color,
        colors.text.defaults.primary,
      );
    });

    testWidgets('a modifier cap pins its glyph and word to the start edge for '
        'shift and the end edge for the others, mirrored under right to '
        'left', (tester) async {
      for (final direction in TextDirection.values) {
        for (final (key, glyph, word, atStart) in [
          (const StratumKey.shift(), '⇧', 'shift', true),
          (const StratumKey.command(), '⌘', 'command', false),
        ]) {
          await tester.pumpWidget(
            themedHost(_widget(keyboardKey: key), textDirection: direction),
          );
          final glyphRect = tester.getRect(find.text(glyph));
          final wordRect = tester.getRect(find.text(word));
          final onLeft = atStart == (direction == TextDirection.ltr);
          final reason = '$word $direction';

          expect(
            onLeft ? glyphRect.left : glyphRect.right,
            moreOrLessEquals(onLeft ? wordRect.left : wordRect.right),
            reason: reason,
          );
          // The word is the wider line, so it sits against the cap's inset
          // on the pinned side and the glyph shares that edge.
          final face = capFaceRect(tester, word);
          expect(
            onLeft ? wordRect.left - face.left : face.right - wordRect.right,
            lessThan(
              onLeft ? face.right - wordRect.right : wordRect.left - face.left,
            ),
            reason: reason,
          );
        }
      }
    });

    testWidgets('with pressesOnKey the cap moves down its depth and drops its '
        'shadow while its key is down, and comes back on release', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_widget(pressesOnKey: true)));
      final size = tester.getSize(_subject);
      final rest = capFaceRect(tester, 'command');

      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.pumpAndSettle();
      final held = capFaceRect(tester, 'command');
      final heldShadow = capFill(tester, 'command').dropShadow;
      final heldSize = tester.getSize(_subject);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      await tester.pumpAndSettle();

      expect(held, rest.shift(const Offset(0, capDepth)));
      expect(heldShadow, isEmpty);
      expect(heldSize, size);
      expect(capFaceRect(tester, 'command'), rest);
      expect(capFill(tester, 'command').dropShadow, isNotEmpty);
    });

    testWidgets('without pressesOnKey the cap ignores a held key', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_widget()));
      final rest = capFaceRect(tester, 'command');

      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.pumpAndSettle();

      expect(capFaceRect(tester, 'command'), rest);
      expect(PressedKeySource.instance.hasHandler, isFalse);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    });

    testWidgets('a text field with focus still receives the typed character '
        'while the cap sinks', (tester) async {
      final controller = TextEditingController();
      final focus = FocusNode();
      addTearDown(controller.dispose);
      addTearDown(focus.dispose);
      final received = <KeyEvent>[];
      await tester.pumpWidget(
        themedHost(
          ColumnLayout(
            mainAxisSize: MainAxisSize.min,
            children: [
              _widget(
                keyboardKey: const StratumKey.character('K'),
                pressesOnKey: true,
              ),
              SizedBox(
                width: 100,
                child: Focus(
                  onKeyEvent: (node, event) {
                    received.add(event);
                    return KeyEventResult.ignored;
                  },
                  child: EditableText(
                    controller: controller,
                    focusNode: focus,
                    autofocus: true,
                    style: const TextStyle(),
                    cursorColor: const Color(0xFF000000),
                    backgroundCursorColor: const Color(0xFF000000),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
      final rest = capFaceRect(tester, 'K');

      await tester.sendKeyDownEvent(LogicalKeyboardKey.keyK);
      tester.testTextInput.enterText('k');
      await tester.pumpAndSettle();

      expect(capFaceRect(tester, 'K'), rest.shift(const Offset(0, capDepth)));
      expect(received.whereType<KeyDownEvent>(), hasLength(1));
      expect(controller.text, 'k');
      expect(focus.hasPrimaryFocus, isTrue);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.keyK);
    });

    testWidgets('a pressed state shows the pressed look with no key down', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_widget()));
      final rest = capFaceRect(tester, 'command');

      await tester.pumpWidget(
        themedHost(_widget(state: FullWidgetState.pressed)),
      );
      await tester.pumpAndSettle();

      expect(
        capFaceRect(tester, 'command'),
        rest.shift(const Offset(0, capDepth)),
      );
      expect(capFill(tester, 'command').dropShadow, isEmpty);
      expect(PressedKeySource.instance.hasHandler, isFalse);
    });

    testWidgets('a pressed state keeps the pressed look when its key goes '
        'up', (tester) async {
      await tester.pumpWidget(themedHost(_widget()));
      final rest = capFaceRect(tester, 'command');
      await tester.pumpWidget(
        themedHost(_widget(state: FullWidgetState.pressed, pressesOnKey: true)),
      );

      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.pumpAndSettle();
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      await tester.pumpAndSettle();

      expect(
        capFaceRect(tester, 'command'),
        rest.shift(const Offset(0, capDepth)),
      );
      expect(capFill(tester, 'command').dropShadow, isEmpty);
    });

    testWidgets('the sink and its return run on the veryFast level with '
        'easeInOutSine', (tester) async {
      await tester.pumpWidget(themedHost(_widget(pressesOnKey: true)));
      final level = fakeTheme.animation.veryFast.duration!;
      final quarter = level ~/ 4;
      final rest = capFaceRect(tester, 'command').top;
      final eased = capDepth * Curves.easeInOutSine.transform(0.25);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.pump();
      await tester.pump(quarter);
      final down = capFaceRect(tester, 'command').top - rest;
      await tester.pump(level - quarter);
      final settledDown = capFaceRect(tester, 'command').top - rest;
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      await tester.pump();
      await tester.pump(quarter);
      final up = capFaceRect(tester, 'command').top - rest;
      await tester.pump(level - quarter);

      expect(down, moreOrLessEquals(eased, epsilon: 0.01));
      expect(settledDown, capDepth);
      expect(up, moreOrLessEquals(capDepth - eased, epsilon: 0.01));
      expect(capFaceRect(tester, 'command').top, rest);
    });

    testWidgets('the cap forms a single semantics node labeled with its '
        "key's spokenName", (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget()));

      expect(
        tester.getSemantics(find.bySemanticsLabel('Command')),
        matchesSemantics(label: 'Command'),
      );
      expect(find.bySemanticsLabel('command'), findsNothing);
      expect(find.bySemanticsLabel('⌘'), findsNothing);
      handle.dispose();
    });

    testWidgets("a key's own label is the name the cap reads", (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          _widget(keyboardKey: const StratumKey.control(label: 'Ctrl')),
        ),
      );

      expect(
        tester.getSemantics(find.bySemanticsLabel('Ctrl')),
        matchesSemantics(label: 'Ctrl'),
      );
      handle.dispose();
    });

    test('an empty semanticLabel asserts in debug builds, with or without '
        'onPressed', () {
      for (final onPressed in [null, _press]) {
        expect(
          () => _widget(semanticLabel: '', onPressed: onPressed),
          throwsAssertionError,
        );
        expect(
          () => _widget(semanticLabel: ' ', onPressed: onPressed),
          returnsNormally,
        );
      }
    });

    testWidgets('semanticLabel replaces the spoken name', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(_widget(semanticLabel: 'Open the command palette')),
      );

      expect(
        tester.getSemantics(find.bySemanticsLabel('Open the command palette')),
        matchesSemantics(label: 'Open the command palette'),
      );
      expect(find.bySemanticsLabel('Command'), findsNothing);
      handle.dispose();
    });

    group('with onPressed', () {
      testWidgets('a tap runs the action and the cap shows pressed while the '
          'pointer is down', (tester) async {
        await tester.pumpWidget(themedHost(_widget(onPressed: _press)));
        final rest = capFaceRect(tester, 'command');

        final gesture = await tester.startGesture(tester.getCenter(_subject));
        await tester.pumpAndSettle();
        final down = capFaceRect(tester, 'command');
        final downShadow = capFill(tester, 'command').dropShadow;
        await gesture.up();
        await tester.pumpAndSettle();

        expect(down, rest.shift(const Offset(0, capDepth)));
        expect(downShadow, isEmpty);
        expect(capFaceRect(tester, 'command'), rest);
        expect(_presses, 1);
      });

      testWidgets('Enter and Space run the action of the focused cap', (
        tester,
      ) async {
        await tester.pumpWidget(keyboardHost(_widget(onPressed: _press)));

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        final focused = _capHasFocus();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pumpAndSettle();

        expect(focused, isTrue);
        expect(_presses, 2);
      });

      testWidgets('the target grows to the platform minimum', (tester) async {
        await tester.pumpWidget(themedHost(_widget(onPressed: _press)));
        final minimum = TapTargetSize.minimumFor(defaultTargetPlatform);

        expect(
          tester.getSize(_subject).height,
          greaterThanOrEqualTo(minimum.height),
        );
        expect(
          tester.getSize(_subject).width,
          greaterThanOrEqualTo(minimum.width),
        );
      }, variant: TargetPlatformVariant.all());

      testWidgets('a held key and a pointer press sink the same cap, and '
          'letting go of one keeps it down while the other holds', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(_widget(onPressed: _press, pressesOnKey: true)),
        );
        final rest = capFaceRect(tester, 'command');
        final sunk = rest.shift(const Offset(0, capDepth));

        await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
        final gesture = await tester.startGesture(tester.getCenter(_subject));
        await tester.pumpAndSettle();
        expect(capFaceRect(tester, 'command'), sunk);

        await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
        await tester.pumpAndSettle();
        expect(capFaceRect(tester, 'command'), sunk);

        await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
        await gesture.up();
        await tester.pumpAndSettle();
        expect(capFaceRect(tester, 'command'), sunk);

        await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
        await tester.pumpAndSettle();
        expect(capFaceRect(tester, 'command'), rest);
      });

      testWidgets('turning onPressed off while the pointer is down brings the '
          'cap up and drops it from the focus order', (tester) async {
        await tester.pumpWidget(keyboardHost(_widget(onPressed: _press)));
        final rest = capFaceRect(tester, 'command');
        final gesture = await tester.startGesture(tester.getCenter(_subject));
        await tester.pumpAndSettle();
        expect(capFaceRect(tester, 'command'), isNot(rest));

        await tester.pumpWidget(keyboardHost(_widget()));
        await tester.pumpAndSettle();
        final up = capFaceRect(tester, 'command');
        await gesture.up();
        await tester.pump(kDoubleTapTimeout);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();

        expect(up, rest);
        expect(_capHasFocus(), isFalse);
        expect(find.byType(StratumInkWell), findsNothing);
        expect(_presses, 0);
      });

      testWidgets('turning onPressed off while the pointer is down animates '
          'the cap up on the veryFast level instead of resting at once', (
        tester,
      ) async {
        await tester.pumpWidget(themedHost(_widget(onPressed: _press)));
        final rest = capFaceRect(tester, 'command').top;
        final gesture = await tester.startGesture(tester.getCenter(_subject));
        await tester.pumpAndSettle();
        final level = fakeTheme.animation.veryFast.duration!;

        await tester.pumpWidget(themedHost(_widget()));
        await tester.pump();
        await tester.pump(level ~/ 4);
        final midway = capFaceRect(tester, 'command').top - rest;
        await tester.pumpAndSettle();
        final settled = capFaceRect(tester, 'command').top - rest;
        await gesture.up();
        await tester.pump(kDoubleTapTimeout);

        expect(midway, inExclusiveRange(0, capDepth));
        expect(settled, 0);
      });

      testWidgets('under an ancestor StratumDisabled the action does not run '
          'and the cap shows the disabled look', (tester) async {
        Widget host({required bool disabled}) => keyboardHost(
          StratumDisabled(
            disabled: disabled,
            child: _widget(onPressed: _press),
          ),
        );
        Finder dimmer() =>
            find.ancestor(of: _subject, matching: find.byType(AnimatedOpacity));
        // The positive control: the same taps run the action while enabled.
        await tester.pumpWidget(host(disabled: false));
        await tester.tap(_subject);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(_presses, 2);
        expect(tester.widget<AnimatedOpacity>(dimmer().first).opacity, 1);

        await tester.pumpWidget(host(disabled: true));
        await tester.pumpAndSettle();
        _presses = 0;
        await tester.tap(_subject, warnIfMissed: false);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();

        expect(_presses, 0);
        expect(
          tester.widget<AnimatedOpacity>(dimmer().first).opacity,
          fakeTheme.opacity.disabled,
        );
      });
    });

    testWidgets('a cap without an action is skipped by Tab, ignores a tap, '
        'and has no button role', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(keyboardHost(_widget()));
      final rest = capFaceRect(tester, 'command');

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      final gesture = await tester.startGesture(tester.getCenter(_subject));
      await tester.pumpAndSettle();
      final down = capFaceRect(tester, 'command');
      await gesture.up();

      expect(_capHasFocus(), isFalse);
      expect(find.byType(StratumInkWell), findsNothing);
      expect(down, rest);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Command')),
        matchesSemantics(label: 'Command'),
      );
      handle.dispose();
    });

    testWidgets('a disabled cap with onPressed runs nothing on a tap, Enter, '
        'or Space and takes no focus', (tester) async {
      await tester.pumpWidget(
        keyboardHost(_widget(onPressed: _press, disabled: true)),
      );

      await tester.tap(_subject, warnIfMissed: false);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();

      expect(_presses, 0);
      expect(_capHasFocus(), isFalse);
    });

    testWidgets('screen reader: a disabled cap dims and reads as not '
        'enabled, with or without onPressed', (tester) async {
      final handle = tester.ensureSemantics();
      for (final onPressed in [null, _press]) {
        await tester.pumpWidget(
          themedHost(_widget(onPressed: onPressed, disabled: true)),
        );
        await tester.pumpAndSettle();
        final dimmer = find.ancestor(
          of: find.byType(LargeShortcutCap),
          matching: find.byType(AnimatedOpacity),
        );
        final reason = 'onPressed: $onPressed';

        expect(
          tester.widget<AnimatedOpacity>(dimmer.first).opacity,
          fakeTheme.opacity.disabled,
          reason: reason,
        );
        expect(
          tester.getSemantics(_subject),
          isSemantics(hasEnabledState: true, isEnabled: false),
          reason: reason,
        );
        expect(
          find.bySemanticsLabel('Command'),
          findsOneWidget,
          reason: reason,
        );
      }
      handle.dispose();
    });

    testWidgets('a focused cap that turns disabled loses focus', (
      tester,
    ) async {
      await tester.pumpWidget(keyboardHost(_widget(onPressed: _press)));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(_capHasFocus(), isTrue);

      await tester.pumpWidget(
        keyboardHost(_widget(onPressed: _press, disabled: true)),
      );
      await tester.pumpAndSettle();

      expect(_capHasFocus(), isFalse);
    });

    testWidgets('an app-wide default style for StratumLargeShortcut reaches '
        'the cap', (tester) async {
      const appFill = Color(0xFF00AA00);
      await tester.pumpWidget(
        themedHost(
          StratumComponentDefaults(
            styles: const {
              StratumLargeShortcut: WidgetStyle(backgroundColor: appFill),
            },
            child: _widget(),
          ),
        ),
      );

      expect(capFill(tester, 'command').color, appFill);
    });
  });

  group('StratumLargeShortcut accessibility gate', () {
    for (final darkKeys in [false, true]) {
      testWidgets('contrast and labels: the ${darkKeys ? 'dark' : 'light'} '
          'cap passes text contrast and has a labeled tap target', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          pageHost(
            _widget(darkKeys: darkKeys, onPressed: _press),
            theme: defaultThemeSet.light,
          ),
        );
        await tester.pumpAndSettle();

        for (final text in ['⌘', 'command']) {
          final painted = paintedCapRatio(tester, text);
          expect(painted, greaterThanOrEqualTo(4.5), reason: '$text $painted');
        }
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      });
    }

    for (final (source, app, platform) in [
      ('no', false, false),
      ('app', true, false),
      ('platform', false, true),
    ]) {
      final reduced = app || platform;
      testWidgets('reduced motion: with $source reduced motion one frame after '
          'the key press ${reduced ? 'shows' : 'still moves to'} the sunk '
          'position', (tester) async {
        if (platform) {
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(reduceMotion: true);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
        }
        Widget host() => MediaQuery(
          data: MediaQueryData(disableAnimations: app),
          child: themedHost(_widget(pressesOnKey: true)),
        );
        // The target: the sunk position once every animation has settled.
        await tester.pumpWidget(host());
        await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
        await tester.pumpAndSettle();
        final target = capFaceRect(tester, 'command');
        await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
        // A fresh, idle tree; then the same press and one frame. A fade may
        // still run: only geometry is probed.
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpWidget(host());
        await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
        await tester.pump();
        final settled = rectMoreOrLessEquals(target);
        expect(
          capFaceRect(tester, 'command'),
          reduced ? settled : isNot(settled),
        );
        await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      });
    }

    testWidgets('text scale: twice the text size shows no overflow and keeps '
        'the depth', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: themedHost(
            _widget(
              keyboardKey: const StratumKey.control(label: 'Ctrl'),
              pressesOnKey: true,
            ),
          ),
        ),
      );
      final rest = capFaceRect(tester, 'Ctrl');
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(capFaceRect(tester, 'Ctrl').top - rest.top, capDepth);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    });

    for (final (key, texts, minWidth, inset) in [
      (const StratumKey.shift(), ['⇧', 'shift'], shiftMinWidth, modifierInset),
      (
        const StratumKey.control(),
        ['⌃', 'control'],
        controlMinWidth,
        modifierInset,
      ),
      (
        const StratumKey.option(),
        ['⌥', 'option'],
        optionMinWidth,
        modifierInset,
      ),
      (
        const StratumKey.command(),
        ['⌘', 'command'],
        commandMinWidth,
        modifierInset,
      ),
      (const StratumKey.character('K'), ['K'], 0.0, characterInset),
    ]) {
      testWidgets('text scale: at twice the text size the ${texts.last} cap '
          'grows its text, keeps its minimum width, and clips nothing', (
        tester,
      ) async {
        useMobileWindow(tester);
        await tester.pumpWidget(themedHost(_widget(keyboardKey: key)));
        final restSizes = {
          for (final text in texts) text: tester.getSize(find.text(text)),
        };

        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: themedHost(_widget(keyboardKey: key)),
          ),
        );

        expect(tester.takeException(), isNull);
        for (final text in texts) {
          final scaled = tester.getSize(find.text(text));
          expect(scaled.width, greaterThan(restSizes[text]!.width));
          expect(scaled.height, greaterThan(restSizes[text]!.height));
          final face = capFaceRect(tester, text);
          expect(face.expandToInclude(tester.getRect(find.text(text))), face);
        }
        // The minimum width is drawn as given, not scaled with the text.
        final wordWidth = tester.getRect(find.text(texts.last)).width;
        expect(
          capFaceRect(tester, texts.last).width,
          moreOrLessEquals(math.max(minWidth, wordWidth + 2 * inset)),
        );
      });
    }

    testWidgets('text scale: inline in rich text the cap grows with the text '
        'once, its glyph and word as wide as in a standalone cap', (
      tester,
    ) async {
      final cap = _widget();
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: themedHost(cap),
        ),
      );
      final standalone = [
        for (final text in ['⌘', 'command'])
          tester.getRect(find.text(text)).width,
      ];
      await tester.pumpWidget(inlineHost(cap));
      final inlineSize = tester.getRect(_subject).size;

      await tester.pumpWidget(inlineHost(cap, textScale: 2));

      expect(tester.takeException(), isNull);
      expect([
        for (final text in ['⌘', 'command'])
          tester.getRect(find.text(text)).width,
      ], standalone);
      expect(tester.getRect(_subject).size, inlineSize * 2);
    });

    testWidgets('keyboard and focus: Tab reaches a cap with an action and '
        'changes its look, and passes a cap with none by', (tester) async {
      await tester.pumpWidget(keyboardHost(_widget(onPressed: _press)));
      final idle = _look(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final focused = _look(tester);
      final reached = _capHasFocus();

      await tester.pumpWidget(keyboardHost(_widget()));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      expect(focused, isNot(isSameColorAs(idle)));
      expect(reached, isTrue);
      expect(_capHasFocus(), isFalse);
    });

    testWidgets('pointer and drag: the action completes by a tap alone or '
        'by a key alone', (tester) async {
      await tester.pumpWidget(keyboardHost(_widget(onPressed: _press)));

      await tester.tap(_subject);
      await tester.pumpAndSettle();
      final byTap = _presses;
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(byTap, 1);
      expect(_presses, 2);
    });

    testWidgets('target size: every target meets the platform size', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget(onPressed: _press)));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(
        tester,
        meetsGuideline(
          const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
        ),
      );
      handle.dispose();
    });

    testWidgets('target size: the narrowest cap, one character, meets the '
        'platform size', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          _widget(
            keyboardKey: const StratumKey.character('W'),
            onPressed: _press,
          ),
        ),
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(
        tester,
        meetsGuideline(
          const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
        ),
      );
      handle.dispose();
    });

    testWidgets('screen reader: with an action the cap reads as a button '
        "labeled with its key's spoken name", (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget(onPressed: _press)));

      expect(
        tester.getSemantics(find.bySemanticsLabel('Command')),
        matchesSemantics(
          label: 'Command',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('screen reader: a pressed state adds nothing to the node', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(_widget(state: FullWidgetState.pressed)),
      );

      expect(
        tester.getSemantics(find.bySemanticsLabel('Command')),
        matchesSemantics(label: 'Command'),
      );
      handle.dispose();
    });

    testWidgets('screen reader: the cap reads as text with no pressed flag '
        'and no node per glyph', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget(pressesOnKey: true)));
      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.pumpAndSettle();

      expect(
        tester.getSemantics(find.bySemanticsLabel('Command')),
        matchesSemantics(label: 'Command'),
      );
      expect(find.bySemanticsLabel('⌘'), findsNothing);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      handle.dispose();
    });

    for (final darkKeys in [false, true]) {
      testWidgets('contrast in every theme: the ${darkKeys ? 'dark' : 'light'} '
          'cap passes text contrast in every bundled theme', (tester) async {
        final handle = tester.ensureSemantics();
        for (final theme in bundledThemes) {
          await tester.pumpWidget(
            pageHost(_widget(darkKeys: darkKeys), theme: theme),
          );
          await tester.pumpAndSettle();

          for (final text in ['⌘', 'command']) {
            final painted = paintedCapRatio(tester, text);
            expect(
              painted,
              greaterThanOrEqualTo(4.5),
              reason: '${theme.themeMode.name} $text: $painted',
            );
          }
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        }
        handle.dispose();
      });
    }

    testWidgets('color-only meaning: a held key shows its cap moved down '
        'with no shadow under high contrast', (tester) async {
      await tester.pumpWidget(highContrastHost(_widget(pressesOnKey: true)));
      final rest = capFaceRect(tester, 'command');
      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.pumpAndSettle();

      expect(capFaceRect(tester, 'command').top, rest.top + capDepth);
      expect(capFill(tester, 'command').dropShadow, isEmpty);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    });

    testWidgets('theme look: the cap text color differs between the light '
        'and dark themes', (tester) async {
      await tester.pumpWidget(
        pageHost(_widget(), theme: defaultThemeSet.light),
      );
      final light = capTextStyle(tester, 'command').color;
      await tester.pumpWidget(pageHost(_widget(), theme: darkTheme));
      await tester.pumpAndSettle();

      expect(capTextStyle(tester, 'command').color, isNot(light));
    });

    testWidgets('custom style: backgroundColor shows on the cap, its '
        'borderRadius keeps the theme default, and its margin adds to the '
        'depth', (tester) async {
      const fill = Color(0xFF123456);
      await tester.pumpWidget(themedHost(_widget()));
      final plain = tester.getSize(_subject);

      await tester.pumpWidget(
        themedHost(
          _widget(
            customStyle: const WidgetStyle(
              backgroundColor: fill,
              margin: EdgeInsets.only(bottom: 6),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(capFill(tester, 'command').color, fill);
      expect(
        capFill(tester, 'command').borderRadius,
        BorderRadius.circular(capRadius),
      );
      expect(tester.getSize(_subject).height, plain.height + 6);
    });
  });
}
