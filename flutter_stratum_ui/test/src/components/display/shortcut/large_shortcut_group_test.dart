import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/large_shortcut/stratum_large_shortcut_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/pressed_key_source.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/large_shortcut_cap.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/large_shortcut_group.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import 'cap_glyph.dart';
import 'large_shortcut_test_support.dart';

/// The drawn plate insets around the caps: the sides and below, and above.
const _plateSide = 8.0;
const _plateBottom = 8.0;
const _plateTop = 4.0;

/// The drawn plate radius.
const _plateRadius = 14.0;

// Widget-specific: the widget under test and its moving part.
Widget _widget({
  List<StratumKey> keys = commandShiftP,
  bool showBackground = true,
  bool darkKeys = false,
  bool pressesOnKey = false,
  String? semanticLabel,
  WidgetStyle? customStyle,
  double? customWidth,
  double? customHeight,
  StratumLargeShortcutMetrics? largeShortcutMetrics,
}) => StratumLargeShortcutGroup(
  customWidth: customWidth,
  customHeight: customHeight,
  keys: keys,
  showBackground: showBackground,
  darkKeys: darkKeys,
  pressesOnKey: pressesOnKey,
  semanticLabel: semanticLabel,
  customStyle: customStyle,
  largeShortcutMetrics: largeShortcutMetrics,
);
Finder get _subject => find.byType(StratumLargeShortcutGroup);

/// The plate's fill: the outermost style box with no gradient.
Finder get _plate => find
    .descendant(
      of: _subject,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is DecoratedBox &&
            widget.decoration is StyleDecoration &&
            (widget.decoration as StyleDecoration).gradient == null,
      ),
    )
    .first;

/// The plate's border box, painted over its fill.
Finder get _plateBorder => find
    .descendant(
      of: _subject,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is DecoratedBox &&
            widget.decoration is BoxDecoration &&
            (widget.decoration as BoxDecoration).border != null,
      ),
    )
    .first;

StyleDecoration _plateFill(WidgetTester tester) =>
    tester.widget<DecoratedBox>(_plate).decoration as StyleDecoration;

void main() {
  tearDown(PressedKeySource.resetForTesting);

  group('StratumLargeShortcutGroup', () {
    testWidgets('modifier caps at a custom size below their content grow to '
        'fit it with no overflow', (tester) async {
      useMobileWindow(tester);

      await tester.pumpWidget(themedHost(_widget(customHeight: 40)));

      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(LargeShortcutCap).first).height,
        capHeight + capDepth,
      );
    });

    for (final custom in [60.0, 50.0]) {
      testWidgets('a group at custom size $custom draws every cap at that '
          'layout height with the drawn depth, and the plate hugs the caps', (
        tester,
      ) async {
        useMobileWindow(tester);

        await tester.pumpWidget(
          themedHost(
            _widget(
              keys: const [
                StratumKey.character('K'),
                StratumKey.character('S'),
                StratumKey.character('P'),
              ],
              customHeight: custom,
            ),
          ),
        );

        for (final glyph in ['K', 'S', 'P']) {
          expect(
            capFaceRect(tester, glyph).height,
            custom - capDepth,
            reason: glyph,
          );
        }
        final plate = tester.getRect(_plate);
        final caps = tester.getRect(find.byType(LargeShortcutCap).first);
        expect(caps.height, custom);
        expect(plate.height, _plateTop + custom + _plateBottom);
      });
    }

    testWidgets('each modifier cap shows its glyph above its lower-cased '
        'word, at its drawn width and height', (tester) async {
      useMobileWindow(tester);

      for (final (key, glyph, word, width) in [
        (const StratumKey.shift(), '⇧', 'shift', shiftMinWidth),
        (const StratumKey.control(), '⌃', 'control', controlMinWidth),
        (const StratumKey.option(), '⌥', 'option', optionMinWidth),
        (const StratumKey.command(), '⌘', 'command', commandMinWidth),
      ]) {
        await tester.pumpWidget(themedHost(_widget(keys: [key])));
        await tester.pumpAndSettle();
        final face = capFaceRect(tester, word);
        final glyphRect = tester.getRect(capGlyph(glyph));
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

    testWidgets('a character cap shows its character at the character size '
        'and hugs it inside its side insets', (tester) async {
      useMobileWindow(tester);
      await tester.pumpWidget(
        themedHost(_widget(keys: const [StratumKey.character('S')])),
      );
      final face = capFaceRect(tester, 'S');
      final text = tester.getRect(find.text('S'));

      expect(capTextStyle(tester, 'S').fontSize, 24);
      expect(face.height, capHeight);
      expect(face.width, text.width + 2 * characterInset);
      expect(face.center.dy, moreOrLessEquals(text.center.dy));
    });

    testWidgets("a key's label shows as given in place of the word and its "
        'name in the phrase, while the hardware key still sinks that cap', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          _widget(
            keys: const [
              StratumKey.control(label: 'Ctrl'),
              StratumKey.character('C'),
            ],
            pressesOnKey: true,
          ),
        ),
      );
      final rest = capFaceRect(tester, 'Ctrl');

      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlRight);
      await tester.pumpAndSettle();

      expect(capGlyph('⌃'), findsOneWidget);
      expect(find.text('control'), findsNothing);
      expect(find.bySemanticsLabel('Ctrl C'), findsOneWidget);
      expect(
        capFaceRect(tester, 'Ctrl'),
        rest.shift(const Offset(0, capDepth)),
      );
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlRight);
      handle.dispose();
    });

    testWidgets('a group draws exactly one cap per listed key and no other', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_widget()));

      expect(
        find.byType(LargeShortcutCap),
        findsNWidgets(commandShiftP.length),
      );
      expect(capGlyph('⌃'), findsNothing);
      expect(find.text('K'), findsNothing);
    });

    testWidgets('the plate sits behind the caps with its drawn fill, border, '
        'radius, and insets', (tester) async {
      await tester.pumpWidget(themedHost(_widget()));
      final plate = tester.getRect(_plate);
      final first = capFaceRect(tester, '⌘');
      final last = capFaceRect(tester, 'P');
      final colors = fakeTheme.color;

      expect(_plateFill(tester).color, colors.background.defaults.surfaceLight);
      expect(
        _plateFill(tester).borderRadius,
        BorderRadius.circular(_plateRadius),
      );
      expect(
        (tester.widget<DecoratedBox>(_plateBorder).decoration as BoxDecoration)
            .border,
        Border.all(color: colors.border.defaults.normal, width: 0.5),
      );
      expect(first.left - plate.left, _plateSide);
      expect(plate.right - last.right, _plateSide);
      expect(first.top - plate.top, _plateTop);
      expect(plate.bottom - first.bottom, capDepth + _plateBottom);
    });

    testWidgets("the plate sits behind the caps inside the widget's own box, "
        "so the widget is as tall as the caps plus the plate's top and bottom "
        'insets', (tester) async {
      await tester.pumpWidget(themedHost(_widget()));
      final box = tester.getRect(_subject);

      expect(tester.getRect(_plate), box);
      expect(box.height, capHeight + capDepth + _plateTop + _plateBottom);
      expect(box.height, 64);
    });

    testWidgets('a group in a scroll view keeps its caps and plate inside its '
        'own rect', (tester) async {
      await tester.pumpWidget(
        themedHost(SingleChildScrollView(child: _widget())),
      );
      final box = tester.getRect(_subject);

      expect(box.top, tester.getRect(find.byType(SingleChildScrollView)).top);
      expect(box.expandToInclude(tester.getRect(_plate)), box);
      for (final text in ['⌘', 'shift', 'P']) {
        expect(box.expandToInclude(capFaceRect(tester, text)), box);
      }
    });

    testWidgets('swapping the keys while one is held keeps the sunk cap under '
        'that key', (tester) async {
      const swapped = [StratumKey.character('P'), StratumKey.character('G')];
      await tester.pumpWidget(
        themedHost(
          _widget(
            keys: const [StratumKey.character('G'), StratumKey.character('P')],
            pressesOnKey: true,
          ),
        ),
      );
      await tester.sendKeyDownEvent(LogicalKeyboardKey.keyP);
      await tester.pumpAndSettle();
      final before =
          capFaceRect(tester, 'P').top - capFaceRect(tester, 'G').top;

      await tester.pumpWidget(
        themedHost(_widget(keys: swapped, pressesOnKey: true)),
      );
      await tester.pumpAndSettle();
      final after = capFaceRect(tester, 'P').top - capFaceRect(tester, 'G').top;

      expect(before, capDepth);
      expect(after, capDepth);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.keyP);
    });

    testWidgets('without showBackground no plate is drawn and the caps fill '
        'the widget', (tester) async {
      await tester.pumpWidget(themedHost(_widget(showBackground: false)));
      final box = tester.getRect(_subject);

      expect(
        find.descendant(
          of: _subject,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is DecoratedBox &&
                widget.decoration is StyleDecoration &&
                (widget.decoration as StyleDecoration).color ==
                    fakeTheme.color.background.defaults.surfaceLight,
          ),
        ),
        findsNothing,
      );
      expect(capFaceRect(tester, '⌘').topLeft, box.topLeft);
      expect(capFaceRect(tester, 'P').right, box.right);
    });

    testWidgets('under right to left the row mirrors, so the first key sits '
        'rightmost', (tester) async {
      await tester.pumpWidget(
        themedHost(_widget(), textDirection: TextDirection.rtl),
      );

      expect(
        capFaceRect(tester, 'command').left,
        greaterThan(capFaceRect(tester, 'shift').right),
      );
      expect(
        capFaceRect(tester, 'shift').left,
        greaterThan(capFaceRect(tester, 'P').right),
      );
    });

    testWidgets('the light caps take the light keycap gradient, the contrast '
        'border, the keycap shadow, and the primary text', (tester) async {
      await tester.pumpWidget(themedHost(_widget()));
      final colors = fakeTheme.color;

      expect(capFill(tester, 'command').gradient!.colors, [
        colors.keycap.lightTop,
        colors.keycap.lightBottom,
      ]);
      expect(
        capFill(tester, 'command').borderRadius,
        BorderRadius.circular(capRadius),
      );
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
      for (final text in ['⌘', 'command', 'P']) {
        expect(
          capTextStyle(tester, text).color,
          fakeTextColors[FontColor.primary],
          reason: text,
        );
      }
    });

    testWidgets('with darkKeys under a light app theme the caps take the dark '
        'keycap gradient, the on-color border and text, and the dark keycap '
        'shadow', (tester) async {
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
      for (final text in ['⌘', 'command', 'P']) {
        expect(
          capTextStyle(tester, text).color,
          fakeTextColors[FontColor.primaryOnColor],
          reason: text,
        );
      }
      expect(_plateFill(tester).color, colors.background.defaults.surfaceLight);
    });

    testWidgets('light caps under a dark app theme take the light scheme '
        'tokens as the dark mode resolves them', (tester) async {
      await tester.pumpWidget(modeHost(_widget(), ThemeMode.dark));
      final colors = darkTheme.color;

      expect(capFill(tester, 'command').gradient!.colors, [
        colors.keycap.lightTop,
        colors.keycap.lightBottom,
      ]);
      expect(
        capBorder(tester, 'command').border,
        Border.all(color: colors.border.defaults.contrast, width: 0.5),
      );
      expect(
        capTextStyle(tester, 'command').color,
        colors.text.defaults.primary,
      );
      expect(_plateFill(tester).color, colors.background.defaults.surfaceLight);
    });

    testWidgets('with pressesOnKey the whole cap moves down its depth with no '
        'shadow while its key is held, and comes back on release', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_widget(pressesOnKey: true)));
      final size = tester.getSize(_subject);
      final command = capFaceRect(tester, 'command');
      final p = capFaceRect(tester, 'P');

      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.pumpAndSettle();
      final held = capFaceRect(tester, 'command');
      final heldShadow = capFill(tester, 'command').dropShadow;
      final heldSize = tester.getSize(_subject);
      final heldP = capFaceRect(tester, 'P');
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      await tester.pumpAndSettle();

      expect(held, command.shift(const Offset(0, capDepth)));
      expect(heldShadow, isEmpty);
      expect(heldSize, size);
      expect(heldP, p);
      expect(capFaceRect(tester, 'command'), command);
      expect(capFill(tester, 'command').dropShadow, isNotEmpty);
    });

    testWidgets('with pressesOnKey false no cap reacts to a held key', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_widget()));
      final command = capFaceRect(tester, 'command');

      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.pumpAndSettle();

      expect(capFaceRect(tester, 'command'), command);
      expect(PressedKeySource.instance.hasHandler, isFalse);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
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

      expect(level, const Duration(milliseconds: 75));
      expect(down, moreOrLessEquals(eased, epsilon: 0.01));
      expect(settledDown, capDepth);
      expect(up, moreOrLessEquals(capDepth - eased, epsilon: 0.01));
      expect(capFaceRect(tester, 'command').top, rest);
    });

    testWidgets('typing keys the shortcut does not name rebuilds no cap', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          _widget(
            keys: const [StratumKey.character('G'), StratumKey.character('P')],
            pressesOnKey: true,
          ),
        ),
      );
      Text text(String value) => tester.widget<Text>(find.text(value));
      final g = text('G');
      final p = text('P');

      for (final key in [
        LogicalKeyboardKey.keyA,
        LogicalKeyboardKey.keyB,
        LogicalKeyboardKey.controlLeft,
      ]) {
        for (var i = 0; i < 10; i++) {
          await tester.sendKeyEvent(key);
        }
      }
      final afterOthers = text('P');
      await tester.sendKeyEvent(LogicalKeyboardKey.keyP);
      await tester.pump();

      expect(identical(afterOthers, p), isTrue);
      expect(identical(text('P'), p), isFalse);
      expect(identical(text('G'), g), isTrue);
    });

    testWidgets('turning pressesOnKey on with the key held sinks the cap at '
        'once, and off leaves it up with no handler', (tester) async {
      await tester.pumpWidget(themedHost(_widget()));
      final rest = capFaceRect(tester, 'command');
      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);

      await tester.pumpWidget(themedHost(_widget(pressesOnKey: true)));
      await tester.pumpAndSettle();
      final held = capFaceRect(tester, 'command');
      await tester.pumpWidget(themedHost(_widget()));
      await tester.pumpAndSettle();

      expect(held, rest.shift(const Offset(0, capDepth)));
      expect(capFaceRect(tester, 'command'), rest);
      expect(PressedKeySource.instance.hasHandler, isFalse);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    });

    testWidgets('an empty key list builds no cap and asserts in debug '
        'builds', (tester) async {
      await tester.pumpWidget(themedHost(_widget(keys: const [])));

      expect(tester.takeException(), isAssertionError);
      expect(find.byWidgetPredicate(isCapFill), findsNothing);
    });

    testWidgets(
      'at twice the text size every glyph and word grows, each cap holds its '
      'minimum width and its text with no clipping, and the depth stays',
      (tester) async {
        // A window wide enough for five caps at twice the text size.
        tester.view
          ..physicalSize = const Size(1600, 800)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        const keys = [...modifierKeys, StratumKey.character('K')];
        await tester.pumpWidget(themedHost(_widget(keys: keys)));
        final restSizes = {
          for (final text in ['command', '⌘', 'K'])
            text: tester.getSize(capGlyph(text)),
        };
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: themedHost(_widget(keys: keys, pressesOnKey: true)),
          ),
        );
        final rest = capFaceRect(tester, 'command');

        await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
        await tester.pumpAndSettle();
        final sunk = capFaceRect(tester, 'command').top - rest.top;
        await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        for (final MapEntry(key: text, value: restSize) in restSizes.entries) {
          final scaled = tester.getSize(capGlyph(text));
          expect(scaled.width, greaterThan(restSize.width), reason: text);
          expect(scaled.height, greaterThan(restSize.height), reason: text);
        }
        expect(sunk, capDepth);
        for (final (text, minWidth) in [
          ('shift', shiftMinWidth),
          ('control', controlMinWidth),
          ('option', optionMinWidth),
          ('command', commandMinWidth),
          ('⇧', shiftMinWidth),
          ('K', 0.0),
        ]) {
          final face = capFaceRect(tester, text);
          final painted = tester.getRect(capGlyph(text));
          expect(face.width, greaterThanOrEqualTo(minWidth), reason: text);
          expect(face.width, greaterThanOrEqualTo(painted.width), reason: text);
          expect(face.contains(painted.topLeft), isTrue, reason: text);
          expect(
            face.contains(painted.bottomRight - const Offset(0.1, 0.1)),
            isTrue,
            reason: text,
          );
        }
      },
    );

    testWidgets(
      'an app-wide default style for StratumLargeShortcutGroup reaches '
      'the plate',
      (tester) async {
        const appFill = Color(0xFF00AA00);
        await tester.pumpWidget(
          themedHost(
            StratumComponentDefaults(
              styles: const {
                StratumLargeShortcutGroup: WidgetStyle(
                  backgroundColor: appFill,
                ),
              },
              child: _widget(),
            ),
          ),
        );

        expect(_plateFill(tester).color, appFill);
      },
    );

    for (final (name, theme) in [
      ('light', defaultThemeSet.light),
      ('dark', darkTheme),
      ('high-contrast light', highContrastLightTheme),
      ('high-contrast dark', highContrastDarkTheme),
    ]) {
      testWidgets('the light caps keep the theme text-on-fill pair in the '
          '$name theme, at least 4.5:1, and paint that pair', (tester) async {
        final colors = theme.color;
        final tokenRatio = paintedRatio(colors.text.defaults.primary, [
          colors.keycap.lightTop,
          colors.keycap.lightBottom,
        ]);
        await tester.pumpWidget(pageHost(_widget(), theme: theme));
        await tester.pumpAndSettle();

        for (final text in ['⌘', 'command', 'P']) {
          expect(paintedCapRatio(tester, text), tokenRatio, reason: text);
        }
        expect(tokenRatio, greaterThanOrEqualTo(4.5), reason: '$tokenRatio');
      });
    }
  });

  group('StratumLargeShortcutGroup accessibility gate', () {
    for (final darkKeys in [false, true]) {
      testWidgets('contrast and labels: the ${darkKeys ? 'dark' : 'light'} '
          'caps pass text contrast', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          pageHost(
            _widget(keys: modifierKeys, darkKeys: darkKeys),
            theme: defaultThemeSet.light,
          ),
        );
        await tester.pumpAndSettle();

        for (final text in ['⌘', 'command', 'shift']) {
          final painted = paintedCapRatio(tester, text);
          expect(painted, greaterThanOrEqualTo(4.5), reason: '$text $painted');
        }
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      });
    }

    testWidgets('keyboard and focus: Tab passes the shortcut by and reaches '
        'the next focusable widget', (tester) async {
      const next = Key('next');
      await tester.pumpWidget(
        keyboardHost(
          ColumnLayout(
            mainAxisSize: MainAxisSize.min,
            children: [
              _widget(),
              StratumShortcut(
                key: next,
                keyboardKey: const StratumKey.character('K'),
                onPressed: () {},
              ),
            ],
          ),
        ),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final focused = FocusManager.instance.primaryFocus!.context!;
      bool isFocused(Element element) => identical(element, focused);

      expect(
        find.descendant(
          of: find.byKey(next),
          matching: find.byElementPredicate(isFocused),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: _subject,
          matching: find.byElementPredicate(isFocused),
        ),
        findsNothing,
      );
    });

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

    testWidgets('text scale: twice the text size shows no overflow', (
      tester,
    ) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: themedHost(
            _widget(
              keys: const [
                StratumKey.control(label: 'Ctrl'),
                StratumKey.shift(),
                StratumKey.character('Esc'),
              ],
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    for (final direction in TextDirection.values) {
      testWidgets('text scale: on a phone at twice the text size five caps '
          'wrap in key order onto lines that keep the gap, each cap whole '
          'inside the plate (${direction.name})', (tester) async {
        useMobileWindow(tester);
        const words = ['shift', 'control', 'option', 'command', 'K'];
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: themedHost(
              _widget(keys: const [...modifierKeys, StratumKey.character('K')]),
              textDirection: direction,
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        final plate = tester.getRect(_plate);
        final lines = <List<Rect>>[];
        for (final word in words) {
          final face = capFaceRect(tester, word);
          final painted = tester.getRect(find.text(word));
          expect(plate.expandToInclude(face), plate, reason: word);
          expect(face.expandToInclude(painted), face, reason: word);
          final line = lines.isEmpty ? null : lines.last;
          final startsLine =
              line == null ||
              switch (direction) {
                TextDirection.ltr => face.left < line.last.left,
                TextDirection.rtl => face.right > line.last.right,
              };
          if (startsLine) {
            lines.add([face]);
            continue;
          }
          final gap = switch (direction) {
            TextDirection.ltr => face.left - line.last.right,
            TextDirection.rtl => line.last.left - face.right,
          };
          expect(gap, capGap, reason: word);
          line.add(face);
        }
        expect(lines.length, greaterThan(1));
        for (var index = 1; index < lines.length; index++) {
          final above = lines[index - 1]
              .map((face) => face.bottom)
              .reduce(math.max);
          final below = lines[index].map((face) => face.top).reduce(math.min);
          expect(below - above - capDepth, capGap);
        }
      });
    }

    testWidgets('text scale: inline in rich text the caps grow with the text '
        'once, its glyphs and words as wide as in a standalone shortcut', (
      tester,
    ) async {
      final shortcut = _widget(
        keys: const [StratumKey.command(), StratumKey.character('K')],
      );
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: themedHost(shortcut),
        ),
      );
      final standalone = [
        for (final text in ['⌘', 'command', 'K'])
          tester.getRect(capGlyph(text)).width,
      ];
      await tester.pumpWidget(inlineHost(shortcut));
      final inlineShortcut = tester.getRect(_subject).size;

      await tester.pumpWidget(inlineHost(shortcut, textScale: 2));

      expect(tester.takeException(), isNull);
      expect([
        for (final text in ['⌘', 'command', 'K'])
          tester.getRect(capGlyph(text)).width,
      ], standalone);
      expect(tester.getRect(_subject).size, inlineShortcut * 2);
    });

    testWidgets('screen reader: the shortcut reads one phrase of the key '
        'names as text, with no node per cap and no pressed flag', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget(pressesOnKey: true)));
      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.pumpAndSettle();

      expect(
        tester.getSemantics(find.bySemanticsLabel('Command Shift P')),
        matchesSemantics(label: 'Command Shift P'),
      );
      expect(find.bySemanticsLabel('command'), findsNothing);
      expect(find.bySemanticsLabel('⌘'), findsNothing);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      handle.dispose();
    });

    test('an empty semanticLabel asserts in debug builds', () {
      expect(() => _widget(semanticLabel: ''), throwsAssertionError);
      expect(() => _widget(semanticLabel: ' '), returnsNormally);
    });

    testWidgets('screen reader: semanticLabel replaces the phrase', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(_widget(semanticLabel: 'Open the command palette')),
      );

      expect(
        tester.getSemantics(find.bySemanticsLabel('Open the command palette')),
        matchesSemantics(label: 'Open the command palette'),
      );
      expect(find.bySemanticsLabel('Command Shift P'), findsNothing);
      handle.dispose();
    });

    testWidgets('contrast in every theme: the dark caps pass text contrast in '
        'every bundled theme', (tester) async {
      final handle = tester.ensureSemantics();
      for (final theme in bundledThemes) {
        await tester.pumpWidget(
          pageHost(_widget(keys: modifierKeys, darkKeys: true), theme: theme),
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

    testWidgets('contrast in every theme: the light caps pass text contrast '
        'in every bundled theme', (tester) async {
      final handle = tester.ensureSemantics();
      for (final theme in bundledThemes) {
        await tester.pumpWidget(
          pageHost(_widget(keys: modifierKeys), theme: theme),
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

    testWidgets('theme look: the plate fill differs between the light and '
        'dark themes', (tester) async {
      await tester.pumpWidget(
        pageHost(_widget(), theme: defaultThemeSet.light),
      );
      final light = _plateFill(tester).color;
      await tester.pumpWidget(pageHost(_widget(), theme: darkTheme));
      await tester.pumpAndSettle();

      expect(_plateFill(tester).color, isNot(light));
    });

    testWidgets('custom style: backgroundColor shows on the plate and its '
        'borderRadius keeps the theme default', (tester) async {
      const fill = Color(0xFF123456);
      await tester.pumpWidget(
        themedHost(
          _widget(customStyle: const WidgetStyle(backgroundColor: fill)),
        ),
      );

      expect(_plateFill(tester).color, fill);
      expect(
        _plateFill(tester).borderRadius,
        BorderRadius.circular(_plateRadius),
      );
      expect(capFill(tester, 'command').gradient, isNotNull);
    });
  });

  group('StratumLargeShortcutGroup custom width', () {
    Finder caps() => find.byType(LargeShortcutCap);

    for (final showBackground in [true, false]) {
      testWidgets('a group ${showBackground ? 'with' : 'without'} its plate at '
          'custom height 20 with an instance min height 60 draws every cap '
          'at 60', (tester) async {
        useMobileWindow(tester);

        await tester.pumpWidget(
          themedHost(
            _widget(
              showBackground: showBackground,
              customHeight: 20,
              customStyle: const WidgetStyle(minHeight: 60),
            ),
          ),
        );

        for (var i = 0; i < 3; i++) {
          expect(tester.getSize(caps().at(i)).height, 60, reason: '$i');
        }
      });
    }

    for (final (name, custom, lineCount, showBackground) in [
      ('wider than its caps', 380.0, 1, true),
      ('narrower than its caps', 250.0, 2, true),
      ('wider than its caps and with no plate', 380.0, 1, false),
    ]) {
      testWidgets('a row $name draws that width with each line of caps '
          'centered and every cap at its own width'
          '${showBackground ? ', the plate hugging the caps' : ''}', (
        tester,
      ) async {
        useMobileWindow(tester);
        await tester.pumpWidget(
          themedHost(_widget(showBackground: showBackground)),
        );
        final own = [for (var i = 0; i < 3; i++) tester.getSize(caps().at(i))];

        await tester.pumpWidget(
          themedHost(
            _widget(showBackground: showBackground, customWidth: custom),
          ),
        );
        await tester.pumpAndSettle();
        final row = tester.getRect(_subject);
        final rects = [
          for (var i = 0; i < 3; i++) tester.getRect(caps().at(i)),
        ];
        final lines = <List<Rect>>[];
        for (final cap in rects) {
          if (lines.isNotEmpty && lines.last.first.top == cap.top) {
            lines.last.add(cap);
          } else {
            lines.add([cap]);
          }
        }
        final extent = lines
            .map((line) => line.last.right - line.first.left)
            .reduce(math.max);

        expect(tester.takeException(), isNull);
        expect(row.width, custom);
        expect([for (final cap in rects) cap.size], own);
        expect(lines, hasLength(lineCount));
        expect(rects[0].left, lessThan(rects[1].left));
        expect(rects[0].top, lessThanOrEqualTo(rects[2].top));
        for (final line in lines) {
          expect(
            (line.first.left + line.last.right) / 2,
            moreOrLessEquals(row.center.dx),
          );
        }
        if (showBackground) {
          final plate = tester.getRect(_plate);
          expect(plate.width, moreOrLessEquals(extent + 2 * _plateSide));
          expect(plate.center.dx, moreOrLessEquals(row.center.dx));
        }
      });
    }

    testWidgets("the instance style's width beats customWidth on the row", (
      tester,
    ) async {
      useMobileWindow(tester);

      await tester.pumpWidget(
        themedHost(
          _widget(customWidth: 300, customStyle: const WidgetStyle(width: 200)),
        ),
      );

      expect(tester.getSize(_subject).width, 200);
    });

    testWidgets('a group with no customWidth in a parent wider than its caps '
        'starts its caps at the start edge of the plate', (tester) async {
      useMobileWindow(tester);

      await tester.pumpWidget(
        themedHost(SizedBox(width: 380, child: _widget())),
      );

      expect(tester.getSize(_subject).width, 380);
      expect(tester.getSize(_plate).width, 380);
      expect(
        tester.getRect(caps().first).left,
        tester.getRect(_plate).left + _plateSide,
      );
    });

    for (final showBackground in [true, false]) {
      testWidgets('a group ${showBackground ? 'with' : 'without'} its plate '
          'keeps every cap mounted when customWidth is set and cleared', (
        tester,
      ) async {
        useMobileWindow(tester);
        List<State> states() => [
          for (var i = 0; i < 3; i++) tester.state(caps().at(i)),
        ];
        await tester.pumpWidget(
          themedHost(_widget(showBackground: showBackground)),
        );
        final before = states();

        await tester.pumpWidget(
          themedHost(_widget(showBackground: showBackground, customWidth: 300)),
        );
        final set = states();
        await tester.pumpWidget(
          themedHost(_widget(showBackground: showBackground)),
        );

        for (var i = 0; i < 3; i++) {
          expect(set[i], same(before[i]), reason: 'set $i');
          expect(states()[i], same(before[i]), reason: 'cleared $i');
        }
      });
    }

    for (final (textScale, opening) in [
      (1.0, 'a row'),
      (2.0, 'text scale: at twice the text size a row'),
    ]) {
      for (final showBackground in [true, false]) {
        testWidgets('$opening ${showBackground ? 'with' : 'without'} its '
            'plate at custom width 12, narrower than one cap, draws as wide '
            'as its widest cap with no overflow and every cap at its own '
            'size, one per line', (tester) async {
          useMobileWindow(tester);
          Widget scaled(Widget child) => MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
            child: themedHost(child),
          );
          await tester.pumpWidget(
            scaled(_widget(showBackground: showBackground, customHeight: 20)),
          );
          final own = [
            for (var i = 0; i < 3; i++) tester.getSize(caps().at(i)),
          ];

          await tester.pumpWidget(
            scaled(
              _widget(
                showBackground: showBackground,
                customWidth: 12,
                customHeight: 20,
              ),
            ),
          );
          await tester.pumpAndSettle();
          final rects = [
            for (var i = 0; i < 3; i++) tester.getRect(caps().at(i)),
          ];
          final widest = own.map((size) => size.width).reduce(math.max);

          expect(tester.takeException(), isNull);
          expect([for (final cap in rects) cap.size], own);
          expect(
            tester.getSize(_subject).width,
            moreOrLessEquals(widest + (showBackground ? 2 * _plateSide : 0)),
          );
          expect(rects[0].top, lessThan(rects[1].top));
          expect(rects[1].top, lessThan(rects[2].top));
        });
      }
    }
  });

  group('StratumLargeShortcutGroup metrics', () {
    const characters = [
      StratumKey.character('A'),
      StratumKey.character('B'),
      StratumKey.character('C'),
    ];

    testWidgets('largeShortcutMetrics with another characterSize draws every '
        'one of the three character caps with it, while a sibling group '
        'keeps the constant', (tester) async {
      useMobileWindow(tester);
      final base = StratumLargeShortcutMetrics.of(WidgetSize.medium);
      await tester.pumpWidget(
        themedHost(
          Column(
            children: [
              StratumLargeShortcutGroup(
                key: const ValueKey('custom'),
                keys: characters,
                largeShortcutMetrics: base.copyWith(characterSize: 30),
              ),
              const StratumLargeShortcutGroup(
                key: ValueKey('plain'),
                keys: characters,
              ),
            ],
          ),
        ),
      );

      List<double?> sizes(String key) => [
        for (final text in tester.widgetList<Text>(
          find.descendant(
            of: find.byKey(ValueKey(key)),
            matching: find.byType(Text),
          ),
        ))
          text.style!.fontSize,
      ];
      expect(sizes('custom'), [30, 30, 30]);
      expect(sizes('plain'), [
        base.characterSize,
        base.characterSize,
        base.characterSize,
      ]);
    });

    testWidgets('largeShortcutMetrics with another shiftMinWidth draws the '
        'shift cap at it', (tester) async {
      useMobileWindow(tester);
      await tester.pumpWidget(
        themedHost(
          _widget(
            keys: const [StratumKey.shift()],
            largeShortcutMetrics: StratumLargeShortcutMetrics.of(
              WidgetSize.medium,
            ).copyWith(shiftMinWidth: 150),
          ),
        ),
      );

      expect(capFaceRect(tester, 'shift').width, 150);
    });

    testWidgets('largeShortcutMetrics with another height and depth draws '
        'that cap height on every key', (tester) async {
      useMobileWindow(tester);
      await tester.pumpWidget(
        themedHost(
          _widget(
            largeShortcutMetrics: StratumLargeShortcutMetrics.of(
              WidgetSize.medium,
            ).copyWith(height: 60, depth: 6),
          ),
        ),
      );

      for (final text in ['command', 'shift', 'P']) {
        final face = capFaceRect(tester, text);
        expect(face.height, 60, reason: text);
        expect(
          tester
              .getSize(
                find.ancestor(
                  of: capGlyph(text),
                  matching: find.byType(LargeShortcutCap),
                ),
              )
              .height,
          66,
          reason: text,
        );
      }
    });
  });
}
