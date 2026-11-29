import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/utility/pressed_key_source.dart';
import 'package:flutter_stratum_ui/src/src.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../common/fakes/fake_stratum_theme.dart';

/// The drawn cap height, without its depth.
const _height = 48.0;

/// How far a cap sinks while its key is held.
const _depth = 4.0;

/// The drawn minimum width of each modifier cap.
const _shiftMinWidth = 104.0;
const _controlMinWidth = 58.0;
const _optionMinWidth = 58.0;
const _commandMinWidth = 80.0;

/// The drawn side inset of a modifier cap.
const _modifierInset = 8.0;

/// The drawn side inset of a character cap.
const _characterInset = 20.0;

/// The drawn plate insets around the caps: the sides, and above the caps.
const _plateSide = 8.0;
const _plateTop = 10.0;

/// The drawn gap between caps, along a line and between wrapped lines.
const _capGap = 8.0;

/// The drawn plate radius.
const _plateRadius = 14.0;

/// The drawn cap radius.
const _capRadius = 10.0;

const _commandShiftP = [
  StratumKey.command(),
  StratumKey.shift(),
  StratumKey.character('P'),
];

const _modifiers = [
  StratumKey.shift(),
  StratumKey.control(),
  StratumKey.option(),
  StratumKey.command(),
];

// Widget-specific: the widget under test and its moving part.
Widget _widget({
  List<StratumKey> keys = _commandShiftP,
  bool showBackground = true,
  bool darkKeys = false,
  bool pressesOnKey = false,
  String? semanticLabel,
  WidgetStyle? customStyle,
}) => StratumLargeShortcut(
  keys: keys,
  showBackground: showBackground,
  darkKeys: darkKeys,
  pressesOnKey: pressesOnKey,
  semanticLabel: semanticLabel,
  customStyle: customStyle,
);
Finder get _subject => find.byType(StratumLargeShortcut);

/// [child] inline in a line of rich text under [textScale].
Widget _inlineHost(Widget child, {double textScale = 1}) => MediaQuery(
  data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
  child: themedHost(
    Text.rich(
      TextSpan(
        text: 'Press ',
        children: [WidgetSpan(child: child)],
      ),
    ),
  ),
);

bool _isCapFill(Widget widget) =>
    widget is DecoratedBox &&
    widget.decoration is StyleDecoration &&
    (widget.decoration as StyleDecoration).gradient != null;

/// The face of the cap that shows [text]: its gradient-filled box.
Finder _face(String text) => find
    .ancestor(of: find.text(text), matching: find.byWidgetPredicate(_isCapFill))
    .first;

/// The border box of the cap that shows [text], painted over the fill.
Finder _borderBox(String text) => find
    .ancestor(
      of: find.text(text),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is DecoratedBox &&
            widget.decoration is BoxDecoration &&
            (widget.decoration as BoxDecoration).border != null,
      ),
    )
    .first;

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

Rect _faceRect(WidgetTester tester, String text) => tester.getRect(_face(text));

StyleDecoration _fill(WidgetTester tester, String text) =>
    tester.widget<DecoratedBox>(_face(text)).decoration as StyleDecoration;

BoxDecoration _border(WidgetTester tester, String text) =>
    tester.widget<DecoratedBox>(_borderBox(text)).decoration as BoxDecoration;

StyleDecoration _plateFill(WidgetTester tester) =>
    tester.widget<DecoratedBox>(_plate).decoration as StyleDecoration;

TextStyle _textStyle(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style!;

/// A mobile window, where the theme adds no window scale to text.
void _useMobileWindow(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(400, 800)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// [child] under the package default theme set in [mode].
Widget _modeHost(Widget child, ThemeMode mode) => StratumThemeApplication(
  themes: defaultThemeSet,
  themeMode: mode,
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Center(child: child),
  ),
);

/// [child] under the app's default Tab and activation keys, in a focused
/// scope so the first Tab press reaches the keys.
Widget _keyboardHost(Widget child) => themedHost(
  Shortcuts(
    shortcuts: WidgetsApp.defaultShortcuts,
    child: Actions(
      actions: WidgetsApp.defaultActions,
      child: FocusScope(autofocus: true, child: child),
    ),
  ),
);

/// [child] on [theme]'s `background.default.surface`: text contrast reads
/// against the surface an app paints behind the caps.
Widget _pageHost(Widget child, {required StratumThemeData theme}) => themedHost(
  ColoredBox(color: theme.color.background.defaults.surface, child: child),
  theme: theme,
);

/// [child] under the package default's high-contrast light theme.
Widget _highContrastHost(Widget child) => StratumThemeApplication(
  themes: defaultThemeSet,
  themeMode: ThemeMode.light,
  highContrast: StratumHighContrastMode.on,
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Center(child: child),
  ),
);

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

/// The lowest ratio [text] paints over any stop of [fill].
double _paintedRatio(Color text, List<Color> fill) => fill
    .map((stop) => _contrast(Color.alphaBlend(text, stop), stop))
    .reduce(math.min);

/// The lowest ratio the cap showing [text] paints over its gradient.
double _paintedCapRatio(WidgetTester tester, String text) => _paintedRatio(
  _textStyle(tester, text).color!,
  _fill(tester, text).gradient!.colors,
);

StratumThemeData get _darkTheme =>
    defaultThemeSet.dark ?? fail('the package default has a dark theme');

StratumThemeData get _highContrastLightTheme =>
    defaultThemeSet.highContrastLight ??
    fail('the package default has a high-contrast light theme');

StratumThemeData get _highContrastDarkTheme =>
    defaultThemeSet.highContrastDark ??
    fail('the package default has a high-contrast dark theme');

List<StratumThemeData> get _bundledThemes => [
  defaultThemeSet.light,
  _darkTheme,
  _highContrastLightTheme,
  _highContrastDarkTheme,
];

void main() {
  tearDown(PressedKeySource.resetForTesting);

  group('StratumLargeShortcut', () {
    testWidgets('each modifier cap shows its glyph above its lower-cased '
        'word, at its drawn width and height', (tester) async {
      _useMobileWindow(tester);

      for (final (key, glyph, word, width) in [
        (const StratumKey.shift(), '⇧', 'shift', _shiftMinWidth),
        (const StratumKey.control(), '⌃', 'control', _controlMinWidth),
        (const StratumKey.option(), '⌥', 'option', _optionMinWidth),
        (const StratumKey.command(), '⌘', 'command', _commandMinWidth),
      ]) {
        await tester.pumpWidget(themedHost(_widget(keys: [key])));
        await tester.pumpAndSettle();
        final face = _faceRect(tester, word);
        final glyphRect = tester.getRect(find.text(glyph));
        final wordRect = tester.getRect(find.text(word));
        expect(_faceRect(tester, glyph), face, reason: word);
        expect(glyphRect.bottom, lessThanOrEqualTo(wordRect.top), reason: word);
        // The test font draws wider than the theme's, so a long word may
        // widen its cap past the drawn width.
        expect(
          face.size,
          Size(math.max(width, wordRect.width + 2 * _modifierInset), _height),
          reason: word,
        );
        expect(_textStyle(tester, glyph).fontSize, 12, reason: glyph);
        expect(_textStyle(tester, word).fontSize, 12, reason: word);
      }
      expect(find.text('Shift'), findsNothing);
    });

    testWidgets('a character cap shows its character at the character size '
        'and hugs it inside its side insets', (tester) async {
      _useMobileWindow(tester);
      await tester.pumpWidget(
        themedHost(_widget(keys: const [StratumKey.character('S')])),
      );
      final face = _faceRect(tester, 'S');
      final text = tester.getRect(find.text('S'));

      expect(_textStyle(tester, 'S').fontSize, 24);
      expect(face.height, _height);
      expect(face.width, text.width + 2 * _characterInset);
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
      final rest = _faceRect(tester, 'Ctrl');

      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlRight);
      await tester.pumpAndSettle();

      expect(find.text('⌃'), findsOneWidget);
      expect(find.text('control'), findsNothing);
      expect(find.bySemanticsLabel('Ctrl C'), findsOneWidget);
      expect(_faceRect(tester, 'Ctrl'), rest.shift(const Offset(0, _depth)));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlRight);
      handle.dispose();
    });

    testWidgets('the plate sits behind the caps with its drawn fill, border, '
        'radius, and insets', (tester) async {
      await tester.pumpWidget(themedHost(_widget()));
      final plate = tester.getRect(_plate);
      final first = _faceRect(tester, '⌘');
      final last = _faceRect(tester, 'P');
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
      expect(plate.height, 68);
    });

    testWidgets('a theme whose plate inset is smaller than the depth lays out '
        'the plate with no inset below the caps', (tester) async {
      final theme = fakeTheme.copyWith(
        space: {
          ...fakeTheme.space,
          'xs': const StratumByWindowSize.all(StratumDimension.fixed(2)),
        },
      );
      await tester.pumpWidget(themedHost(_widget(), theme: theme));
      final plate = tester.getRect(_plate);
      final face = _faceRect(tester, 'command');

      expect(tester.takeException(), isNull);
      expect(face.top - plate.top, 2);
      expect(plate.bottom - face.bottom, _depth);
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
      expect(_faceRect(tester, '⌘').topLeft, box.topLeft);
      expect(_faceRect(tester, 'P').right, box.right);
    });

    testWidgets('under right to left the row mirrors, so the first key sits '
        'rightmost', (tester) async {
      await tester.pumpWidget(
        themedHost(_widget(), textDirection: TextDirection.rtl),
      );

      expect(
        _faceRect(tester, 'command').left,
        greaterThan(_faceRect(tester, 'shift').right),
      );
      expect(
        _faceRect(tester, 'shift').left,
        greaterThan(_faceRect(tester, 'P').right),
      );
    });

    testWidgets('the light caps take the light keycap gradient, the contrast '
        'border, the keycap shadow, and the primary text', (tester) async {
      await tester.pumpWidget(themedHost(_widget()));
      final colors = fakeTheme.color;

      expect(_fill(tester, 'command').gradient!.colors, [
        colors.keycap.lightTop,
        colors.keycap.lightBottom,
      ]);
      expect(
        _fill(tester, 'command').borderRadius,
        BorderRadius.circular(_capRadius),
      );
      expect(
        _border(tester, 'command').border,
        Border.all(color: colors.border.defaults.contrast, width: 0.5),
      );
      expect(_fill(tester, 'command').dropShadow, [
        BoxShadow(
          color: colors.keycap.lightShadow,
          offset: const Offset(0, _depth),
        ),
      ]);
      for (final text in ['⌘', 'command', 'P']) {
        expect(
          _textStyle(tester, text).color,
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

      expect(_fill(tester, 'command').gradient!.colors, [
        colors.keycap.darkTop,
        colors.keycap.darkBottom,
      ]);
      expect(
        _border(tester, 'command').border,
        Border.all(color: colors.border.defaults.onColor, width: 0.5),
      );
      expect(_fill(tester, 'command').dropShadow, [
        BoxShadow(
          color: colors.keycap.darkShadow,
          offset: const Offset(0, _depth),
        ),
      ]);
      for (final text in ['⌘', 'command', 'P']) {
        expect(
          _textStyle(tester, text).color,
          fakeTextColors[FontColor.primaryOnColor],
          reason: text,
        );
      }
      expect(_plateFill(tester).color, colors.background.defaults.surfaceLight);
    });

    testWidgets('light caps under a dark app theme take the light scheme '
        'tokens as the dark mode resolves them', (tester) async {
      await tester.pumpWidget(_modeHost(_widget(), ThemeMode.dark));
      final colors = _darkTheme.color;

      expect(_fill(tester, 'command').gradient!.colors, [
        colors.keycap.lightTop,
        colors.keycap.lightBottom,
      ]);
      expect(
        _border(tester, 'command').border,
        Border.all(color: colors.border.defaults.contrast, width: 0.5),
      );
      expect(_textStyle(tester, 'command').color, colors.text.defaults.primary);
      expect(_plateFill(tester).color, colors.background.defaults.surfaceLight);
    });

    testWidgets('with pressesOnKey the whole cap moves down its depth with no '
        'shadow while its key is held, and comes back on release', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_widget(pressesOnKey: true)));
      final size = tester.getSize(_subject);
      final command = _faceRect(tester, 'command');
      final p = _faceRect(tester, 'P');

      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.pumpAndSettle();
      final held = _faceRect(tester, 'command');
      final heldShadow = _fill(tester, 'command').dropShadow;
      final heldSize = tester.getSize(_subject);
      final heldP = _faceRect(tester, 'P');
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      await tester.pumpAndSettle();

      expect(held, command.shift(const Offset(0, _depth)));
      expect(heldShadow, isEmpty);
      expect(heldSize, size);
      expect(heldP, p);
      expect(_faceRect(tester, 'command'), command);
      expect(_fill(tester, 'command').dropShadow, isNotEmpty);
    });

    testWidgets('without pressesOnKey no cap reacts to a held key', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_widget()));
      final command = _faceRect(tester, 'command');

      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.pumpAndSettle();

      expect(_faceRect(tester, 'command'), command);
      expect(PressedKeySource.instance.hasHandler, isFalse);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    });

    testWidgets('the sink and its return run on the veryFast level with '
        'easeInOutSine', (tester) async {
      await tester.pumpWidget(themedHost(_widget(pressesOnKey: true)));
      final level = fakeTheme.animation.veryFast.duration!;
      final quarter = level ~/ 4;
      final rest = _faceRect(tester, 'command').top;
      final eased = _depth * Curves.easeInOutSine.transform(0.25);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.pump();
      await tester.pump(quarter);
      final down = _faceRect(tester, 'command').top - rest;
      await tester.pump(level - quarter);
      final settledDown = _faceRect(tester, 'command').top - rest;
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      await tester.pump();
      await tester.pump(quarter);
      final up = _faceRect(tester, 'command').top - rest;
      await tester.pump(level - quarter);

      expect(level, const Duration(milliseconds: 75));
      expect(down, moreOrLessEquals(eased, epsilon: 0.01));
      expect(settledDown, _depth);
      expect(up, moreOrLessEquals(_depth - eased, epsilon: 0.01));
      expect(_faceRect(tester, 'command').top, rest);
    });

    testWidgets('typing keys the shortcut does not name rebuilds no cap', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_widget(pressesOnKey: true)));
      Text text(String value) => tester.widget<Text>(find.text(value));
      final command = text('command');

      for (final key in [
        LogicalKeyboardKey.keyA,
        LogicalKeyboardKey.keyB,
        LogicalKeyboardKey.controlLeft,
      ]) {
        for (var i = 0; i < 10; i++) {
          await tester.sendKeyEvent(key);
        }
      }
      final afterOthers = text('command');
      await tester.sendKeyEvent(LogicalKeyboardKey.keyP);
      await tester.pump();

      expect(identical(afterOthers, command), isTrue);
      expect(identical(text('command'), command), isFalse);
    });

    testWidgets('turning pressesOnKey on with the key held sinks the cap at '
        'once, and off leaves it up with no handler', (tester) async {
      await tester.pumpWidget(themedHost(_widget()));
      final rest = _faceRect(tester, 'command');
      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);

      await tester.pumpWidget(themedHost(_widget(pressesOnKey: true)));
      await tester.pumpAndSettle();
      final held = _faceRect(tester, 'command');
      await tester.pumpWidget(themedHost(_widget()));
      await tester.pumpAndSettle();

      expect(held, rest.shift(const Offset(0, _depth)));
      expect(_faceRect(tester, 'command'), rest);
      expect(PressedKeySource.instance.hasHandler, isFalse);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    });

    testWidgets('an empty key list builds no cap and asserts in debug '
        'builds', (tester) async {
      await tester.pumpWidget(themedHost(_widget(keys: const [])));

      expect(tester.takeException(), isAssertionError);
      expect(find.byWidgetPredicate(_isCapFill), findsNothing);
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
        const keys = [..._modifiers, StratumKey.character('K')];
        await tester.pumpWidget(themedHost(_widget(keys: keys)));
        final restSizes = {
          for (final text in ['command', '⌘', 'K'])
            text: tester.getSize(find.text(text)),
        };
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: themedHost(_widget(keys: keys, pressesOnKey: true)),
          ),
        );
        final rest = _faceRect(tester, 'command');

        await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
        await tester.pumpAndSettle();
        final sunk = _faceRect(tester, 'command').top - rest.top;
        await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        for (final MapEntry(key: text, value: restSize) in restSizes.entries) {
          final scaled = tester.getSize(find.text(text));
          expect(scaled.width, greaterThan(restSize.width), reason: text);
          expect(scaled.height, greaterThan(restSize.height), reason: text);
        }
        expect(sunk, _depth);
        for (final (text, minWidth) in [
          ('shift', _shiftMinWidth),
          ('control', _controlMinWidth),
          ('option', _optionMinWidth),
          ('command', _commandMinWidth),
          ('⇧', _shiftMinWidth),
          ('K', 0.0),
        ]) {
          final face = _faceRect(tester, text);
          final painted = tester.getRect(find.text(text));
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

    testWidgets('an app-wide default style for StratumLargeShortcut reaches '
        'the plate', (tester) async {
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

      expect(_plateFill(tester).color, appFill);
    });

    for (final (name, theme) in [
      ('light', defaultThemeSet.light),
      ('dark', _darkTheme),
      ('high-contrast light', _highContrastLightTheme),
      ('high-contrast dark', _highContrastDarkTheme),
    ]) {
      testWidgets('the light caps keep the theme text-on-fill pair in the '
          '$name theme, at least 4.5:1, and paint that pair', (tester) async {
        final colors = theme.color;
        final tokenRatio = _paintedRatio(colors.text.defaults.primary, [
          colors.keycap.lightTop,
          colors.keycap.lightBottom,
        ]);
        await tester.pumpWidget(_pageHost(_widget(), theme: theme));
        await tester.pumpAndSettle();

        for (final text in ['⌘', 'command', 'P']) {
          expect(_paintedCapRatio(tester, text), tokenRatio, reason: text);
        }
        expect(tokenRatio, greaterThanOrEqualTo(4.5), reason: '$tokenRatio');
      });
    }
  });

  group('StratumLargeShortcut accessibility gate', () {
    for (final darkKeys in [false, true]) {
      testWidgets('contrast and labels: the ${darkKeys ? 'dark' : 'light'} '
          'caps pass text contrast', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _pageHost(
            _widget(keys: _modifiers, darkKeys: darkKeys),
            theme: defaultThemeSet.light,
          ),
        );
        await tester.pumpAndSettle();

        for (final text in ['⌘', 'command', 'shift']) {
          final painted = _paintedCapRatio(tester, text);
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
        _keyboardHost(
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
        final target = _faceRect(tester, 'command');
        await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
        // A fresh, idle tree; then the same press and one frame. A fade may
        // still run: only geometry is probed.
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpWidget(host());
        await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
        await tester.pump();
        final settled = rectMoreOrLessEquals(target);
        expect(
          _faceRect(tester, 'command'),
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
        _useMobileWindow(tester);
        const words = ['shift', 'control', 'option', 'command', 'K'];
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: themedHost(
              _widget(keys: const [..._modifiers, StratumKey.character('K')]),
              textDirection: direction,
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        final plate = tester.getRect(_plate);
        final lines = <List<Rect>>[];
        for (final word in words) {
          final face = _faceRect(tester, word);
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
          expect(gap, _capGap, reason: word);
          line.add(face);
        }
        expect(lines.length, greaterThan(1));
        for (var index = 1; index < lines.length; index++) {
          final above = lines[index - 1]
              .map((face) => face.bottom)
              .reduce(math.max);
          final below = lines[index].map((face) => face.top).reduce(math.min);
          expect(below - above - _depth, _capGap);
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
          tester.getRect(find.text(text)).width,
      ];
      await tester.pumpWidget(_inlineHost(shortcut));
      final inlineShortcut = tester.getRect(_subject).size;

      await tester.pumpWidget(_inlineHost(shortcut, textScale: 2));

      expect(tester.takeException(), isNull);
      expect([
        for (final text in ['⌘', 'command', 'K'])
          tester.getRect(find.text(text)).width,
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
      for (final theme in _bundledThemes) {
        await tester.pumpWidget(
          _pageHost(_widget(keys: _modifiers, darkKeys: true), theme: theme),
        );
        await tester.pumpAndSettle();

        for (final text in ['⌘', 'command']) {
          final painted = _paintedCapRatio(tester, text);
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
      for (final theme in _bundledThemes) {
        await tester.pumpWidget(
          _pageHost(_widget(keys: _modifiers), theme: theme),
        );
        await tester.pumpAndSettle();

        for (final text in ['⌘', 'command']) {
          final painted = _paintedCapRatio(tester, text);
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
      await tester.pumpWidget(_highContrastHost(_widget(pressesOnKey: true)));
      final rest = _faceRect(tester, 'command');
      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.pumpAndSettle();

      expect(_faceRect(tester, 'command').top, rest.top + _depth);
      expect(_fill(tester, 'command').dropShadow, isEmpty);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    });

    testWidgets('theme look: the plate fill differs between the light and '
        'dark themes', (tester) async {
      await tester.pumpWidget(
        _pageHost(_widget(), theme: defaultThemeSet.light),
      );
      final light = _plateFill(tester).color;
      await tester.pumpWidget(_pageHost(_widget(), theme: _darkTheme));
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
      expect(_fill(tester, 'command').gradient, isNotNull);
    });
  });
}
