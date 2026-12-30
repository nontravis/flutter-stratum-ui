import 'dart:math' as math;

import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/services.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_shortcut_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_shortcut_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/pressed_key_source.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_cap.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:flutter_stratum_ui/src/themes/typography/dimension.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import 'cap_glyph.dart';

/// An opaque glyph color that passes text contrast on the light caps.
const _accessibleLightGlyph = Color(0xFF4D4D4D);

/// An opaque glyph color that passes text contrast on the dark caps.
const _accessibleDarkGlyph = Color(0xFFCCCCCC);

/// [theme] with an app theme's AA `text.default.secondary` for its mode,
/// the escape hatch of the raised look's contrast exception.
StratumThemeData _withAccessibleSecondary(StratumThemeData theme) =>
    theme.copyWith(
      color: StratumColorTokens.fromMap({
        ...theme.color.byName,
        'text.default.secondary': theme.themeMode == ThemeMode.dark
            ? _accessibleDarkGlyph
            : _accessibleLightGlyph,
      }),
    );

bool _capHasFocus() =>
    FocusManager.instance.primaryFocus?.context
        ?.findAncestorWidgetOfExactType<StratumShortcut>() !=
    null;

var _presses = 0;
void _press() => _presses++;

// Widget-specific: the widget under test and its moving part.
Widget _widget({
  StratumKey keyboardKey = const StratumKey.command(),
  StratumShortcutStyle style = StratumShortcutStyle.button,
  WidgetSize? size,
  double? customWidth,
  double? customHeight,
  FullWidgetState state = FullWidgetState.normal,
  bool pressesOnKey = false,
  VoidCallback? onPressed,
  String? semanticLabel,
  WidgetStyle? customStyle,
  bool disabled = false,
  StratumShortcutMetrics? metrics,
}) => StratumShortcut(
  keyboardKey: keyboardKey,
  style: style,
  size: size,
  customWidth: customWidth,
  customHeight: customHeight,
  state: state,
  pressesOnKey: pressesOnKey,
  onPressed: onPressed,
  semanticLabel: semanticLabel,
  customStyle: customStyle,
  disabled: disabled,
  metrics: metrics,
);

/// The default theme's cap radius of [step]: `radius.sm` at large, `radius.xs`
/// below.
double _radiusOf(WidgetSize step) => step == WidgetSize.large ? 8 : 6;

/// The command icon's ink width, in em of the glyph size.
const _commandInk = 0.607;

Finder get _subject => find.byType(StratumShortcut);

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

/// The cap's face: the filled box nearest its glyph, inside its depth.
Finder get _face => find
    .ancestor(
      of: find.descendant(of: _subject, matching: anyCapGlyph),
      matching: find.byType(DecoratedBox),
    )
    .first;

/// The face's border box, painted over the fill.
Finder get _borderBox => find
    .ancestor(
      of: find.descendant(of: _subject, matching: anyCapGlyph),
      matching: find.byType(DecoratedBox),
    )
    .at(1);

Rect _faceRect(WidgetTester tester) => tester.getRect(_face);

StyleDecoration _fill(WidgetTester tester) =>
    tester.widget<DecoratedBox>(_face).decoration as StyleDecoration;

BoxDecoration _border(WidgetTester tester) =>
    tester.widget<DecoratedBox>(_borderBox).decoration as BoxDecoration;

TextStyle _glyphStyle(WidgetTester tester) => glyphStyleOf(
  tester.widget(find.descendant(of: _subject, matching: anyCapGlyph)),
);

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

/// [child] on the `background.default.surface` of [theme], else
/// [fakeTheme]: text contrast reads against the surface an app paints
/// behind the cap.
Widget _pageHost(Widget child, {StratumThemeData? theme}) {
  final data = theme ?? fakeTheme;
  return themedHost(
    ColoredBox(color: data.color.background.defaults.surface, child: child),
    theme: data,
  );
}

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

/// The glyph-on-fill ratio of [glyph] over [fill], both laid over
/// [backdrop].
double _paintedRatio(Color glyph, Color fill, Color backdrop) {
  final face = Color.alphaBlend(fill, backdrop);
  return _contrast(Color.alphaBlend(glyph, face), face);
}

StratumThemeData get _darkTheme =>
    defaultThemeSet.dark ?? fail('the package default has a dark theme');

StratumThemeData get _highContrastLightTheme =>
    defaultThemeSet.highContrastLight ??
    fail('the package default has a high-contrast light theme');

StratumThemeData get _highContrastDarkTheme =>
    defaultThemeSet.highContrastDark ??
    fail('the package default has a high-contrast dark theme');

void main() {
  setUp(() => _presses = 0);
  tearDown(PressedKeySource.resetForTesting);

  group('StratumShortcut', () {
    for (final (size, side, glyphSize) in [
      (WidgetSize.small, 14.0, 12.0),
      (WidgetSize.medium, 18.0, 14.0),
      (WidgetSize.large, 22.0, 16.0),
    ]) {
      final box = side + 2;
      testWidgets(
        'a raised ${size.name} cap draws a ${box}x$side face on its depth '
        'with the Figma tokens',
        (tester) async {
          // A mobile window, where the theme adds no window scale to text.
          tester.view
            ..physicalSize = const Size(400, 800)
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(themedHost(_widget(size: size)));
          final colors = fakeTheme.color;

          expect(tester.getSize(_subject), Size(box, box));
          expect(_faceRect(tester).size, Size(box, side));
          expect(_faceRect(tester).top, tester.getRect(_subject).top);
          expect(_fill(tester).color, colors.transparent.p6Inverse);
          expect(_fill(tester).dropShadow, [
            BoxShadow(
              color: colors.transparent.p10Inverse,
              offset: const Offset(0, 2),
            ),
          ]);
          expect(
            _border(tester).border,
            Border.all(color: colors.border.defaults.normal, width: 0.5),
          );
          expect(
            _fill(tester).borderRadius,
            BorderRadius.circular(size == WidgetSize.large ? 8 : 6),
          );
          final glyph = _glyphStyle(tester);
          expect(glyph.fontSize, glyphSize);
          expect(glyph.fontWeight, FontWeight.w600);
          expect(glyph.color, fakeTextColors[FontColor.secondary]);
        },
      );

      testWidgets('a subtle ${size.name} cap draws a flat ${box}x$box face', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(_widget(size: size, style: StratumShortcutStyle.subtle)),
        );
        final colors = fakeTheme.color;

        expect(_faceRect(tester).size, Size(box, box));
        expect(_fill(tester).color, colors.button.shaded.normal);
        expect(_fill(tester).dropShadow, isNull);
        expect(
          _border(tester).border,
          Border.all(color: colors.border.control.shaded, width: 0.5),
        );
      });
    }

    testWidgets('takes the theme default size when no size is given', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_widget()));

      expect(tester.getSize(_subject), const Size(20, 20));
    });

    testWidgets(
      "a key's label replaces the glyph and the spoken name, while the "
      'hardware key still sinks the cap',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          themedHost(
            _widget(
              keyboardKey: const StratumKey.control(label: 'Ctrl'),
              pressesOnKey: true,
            ),
          ),
        );
        final rest = _faceRect(tester).top;

        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlRight);
        await tester.pumpAndSettle();

        expect(find.text('Ctrl'), findsOneWidget);
        expect(capGlyph('⌃'), findsNothing);
        expect(find.bySemanticsLabel('Ctrl'), findsOneWidget);
        expect(_faceRect(tester).top, rest + 2);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlRight);
        handle.dispose();
      },
    );

    testWidgets('a one-character cap is held square; more characters hug '
        'their text', (tester) async {
      await tester.pumpWidget(
        themedHost(_widget(keyboardKey: const StratumKey.character('K'))),
      );
      final single = tester.getSize(_subject);
      await tester.pumpWidget(
        themedHost(_widget(keyboardKey: const StratumKey.character('Esc'))),
      );
      await tester.pumpAndSettle();
      final text = tester.getSize(find.text('Esc'));

      expect(single.width, single.height);
      expect(_faceRect(tester).width, text.width + 2 * 3);
      expect(_faceRect(tester).width, greaterThan(single.width));
    });

    for (final style in StratumShortcutStyle.values) {
      testWidgets('a narrow several-character ${style.name} cap is at least as '
          'wide as it is tall', (tester) async {
        await tester.pumpWidget(
          themedHost(
            _widget(
              keyboardKey: const StratumKey.character('il'),
              style: style,
              metrics: StratumShortcutMetrics.of(WidgetSize.small)
                  .copyWith(side: 60, glyph: 6, inset: 0),
            ),
          ),
        );
        final size = tester.getSize(_subject);

        expect(size.width, greaterThanOrEqualTo(size.height));
      });
    }

    testWidgets(
      'the whole cap, fill and border, moves down its depth with no shadow '
      'while its key is held, and comes back on release',
      (tester) async {
        await tester.pumpWidget(themedHost(_widget(pressesOnKey: true)));
        final face = _faceRect(tester);
        final border = tester.getRect(_borderBox);
        final layout = tester.getSize(_subject);

        await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
        await tester.pumpAndSettle();
        final held = _faceRect(tester);
        final heldBorder = tester.getRect(_borderBox);
        final heldShadow = _fill(tester).dropShadow;
        await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
        await tester.pumpAndSettle();

        expect(held, face.shift(const Offset(0, 2)));
        expect(heldBorder, border.shift(const Offset(0, 2)));
        expect(heldShadow, isEmpty);
        expect(tester.getSize(_subject), layout);
        expect(_faceRect(tester), face);
        expect(_fill(tester).dropShadow, isNotEmpty);
      },
    );

    testWidgets('the sink and its return run on the veryFast level with '
        'easeInOutSine', (tester) async {
      await tester.pumpWidget(themedHost(_widget(pressesOnKey: true)));
      final level = fakeTheme.animation.veryFast.duration!;
      final quarter = level ~/ 4;
      final rest = _faceRect(tester).top;
      final eased = 2 * Curves.easeInOutSine.transform(0.25);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.pump();
      await tester.pump(quarter);
      final down = _faceRect(tester).top - rest;
      await tester.pump(level - quarter);
      final settledDown = _faceRect(tester).top - rest;
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      await tester.pump();
      await tester.pump(quarter);
      final up = _faceRect(tester).top - rest;
      await tester.pump(level - quarter);

      expect(level, const Duration(milliseconds: 75));
      expect(down, moreOrLessEquals(eased, epsilon: 0.01));
      expect(settledDown, 2);
      expect(up, moreOrLessEquals(2 - eased, epsilon: 0.01));
      expect(_faceRect(tester).top, rest);
    });

    testWidgets(
      'a subtle cap never sinks: not on its key, its pressed state, or a '
      'pointer down',
      (tester) async {
        Widget subtle({FullWidgetState state = FullWidgetState.normal}) =>
            themedHost(
              _widget(
                style: StratumShortcutStyle.subtle,
                state: state,
                pressesOnKey: true,
                onPressed: _press,
              ),
            );
        await tester.pumpWidget(subtle());
        final rest = _faceRect(tester);

        await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
        await tester.pumpAndSettle();
        final onKey = _faceRect(tester);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
        final gesture = await tester.startGesture(tester.getCenter(_subject));
        await tester.pumpAndSettle();
        final onPointer = _faceRect(tester);
        await gesture.up();
        await tester.pumpWidget(subtle(state: FullWidgetState.pressed));
        await tester.pumpAndSettle();

        expect(onKey, rest);
        expect(onPointer, rest);
        expect(_faceRect(tester), rest);
      },
    );

    testWidgets('a pressed state sinks a raised cap with no key held', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_widget()));
      final rest = _faceRect(tester);
      await tester.pumpWidget(
        themedHost(_widget(state: FullWidgetState.pressed)),
      );
      await tester.pumpAndSettle();

      expect(_faceRect(tester), rest.shift(const Offset(0, 2)));
    });

    group('with onPressed', () {
      testWidgets('the cap sinks while the pointer is down and comes back '
          'on release', (tester) async {
        await tester.pumpWidget(themedHost(_widget(onPressed: _press)));
        final rest = _faceRect(tester);

        final gesture = await tester.startGesture(tester.getCenter(_face));
        await tester.pumpAndSettle();
        final down = _faceRect(tester);
        await gesture.up();
        await tester.pumpAndSettle();

        expect(down, rest.shift(const Offset(0, 2)));
        expect(_faceRect(tester), rest);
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

      testWidgets('mouse cursor: a mouse on the cap shows the enabled tap '
          'cursor, the forbidden cursor while disabled', (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);

        await tester.pumpWidget(
          themedHost(withCursorSentinel(_widget(onPressed: _press))),
        );
        expect(
          await cursorAt(tester, tester.getCenter(_subject)),
          enabledTapCursor,
        );

        await tester.pumpWidget(
          themedHost(
            withCursorSentinel(_widget(onPressed: _press, disabled: true)),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          await cursorAt(tester, tester.getCenter(_subject)),
          SystemMouseCursors.forbidden,
        );
      });
    });

    testWidgets('without onPressed the cap takes no focus and no tap, and '
        'keeps its drawn size', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_keyboardHost(_widget()));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      expect(
        FocusManager.instance.primaryFocus?.context
            ?.findAncestorWidgetOfExactType<StratumShortcut>(),
        isNull,
      );
      expect(find.byType(StratumInkWell), findsNothing);
      expect(tester.getSize(_subject), const Size(20, 20));
      expect(
        tester.getSemantics(find.bySemanticsLabel('Command')),
        matchesSemantics(label: 'Command'),
      );
      handle.dispose();
    });

    testWidgets('a disabled cap with onPressed runs nothing on a tap or '
        'Enter and reports disabled', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _keyboardHost(_widget(onPressed: _press, disabled: true)),
      );

      await tester.tap(_subject, warnIfMissed: false);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(_presses, 0);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Command')),
        isSemantics(hasEnabledState: true, isEnabled: false),
      );
      handle.dispose();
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
          of: find.byType(ShortcutCap),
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
      await tester.pumpWidget(_keyboardHost(_widget(onPressed: _press)));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(_capHasFocus(), isTrue);

      await tester.pumpWidget(
        _keyboardHost(_widget(onPressed: _press, disabled: true)),
      );
      await tester.pumpAndSettle();

      expect(_capHasFocus(), isFalse);
    });

    testWidgets('under right to left the side insets mirror and the glyph '
        'stays centered', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _widget(keyboardKey: const StratumKey.character('Esc')),
          textDirection: TextDirection.rtl,
        ),
      );
      final face = _faceRect(tester);
      final glyph = tester.getRect(find.text('Esc'));

      expect(glyph.left - face.left, 3);
      expect(face.right - glyph.right, 3);
      expect(glyph.center.dx, face.center.dx);
      expect(
        tester
            .widget<Padding>(
              find
                  .ancestor(
                    of: find.text('Esc'),
                    matching: find.byType(Padding),
                  )
                  .first,
            )
            .padding,
        isA<EdgeInsetsDirectional>(),
      );
    });

    testWidgets('turning pressesOnKey off with the key held leaves the cap '
        'up', (tester) async {
      await tester.pumpWidget(themedHost(_widget(pressesOnKey: true)));
      final rest = _faceRect(tester);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.pumpAndSettle();

      await tester.pumpWidget(themedHost(_widget()));
      await tester.pumpAndSettle();

      expect(_faceRect(tester), rest);
      expect(PressedKeySource.instance.hasHandler, isFalse);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    });

    testWidgets('turning pressesOnKey on with the key held sinks the cap at '
        'once', (tester) async {
      await tester.pumpWidget(themedHost(_widget()));
      final rest = _faceRect(tester);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);

      await tester.pumpWidget(themedHost(_widget(pressesOnKey: true)));
      await tester.pumpAndSettle();

      expect(_faceRect(tester), rest.shift(const Offset(0, 2)));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    });

    testWidgets('a subtle cap with pressesOnKey adds no keyboard handler, and '
        'turning it raised with the key held sinks it at once', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _widget(style: StratumShortcutStyle.subtle, pressesOnKey: true),
        ),
      );
      final subtleHasHandler = PressedKeySource.instance.hasHandler;
      await tester.pumpWidget(themedHost(_widget()));
      await tester.pumpAndSettle();
      final rest = _faceRect(tester);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.pumpWidget(
        themedHost(
          _widget(style: StratumShortcutStyle.subtle, pressesOnKey: true),
        ),
      );

      await tester.pumpWidget(themedHost(_widget(pressesOnKey: true)));
      await tester.pumpAndSettle();

      expect(subtleHasHandler, isFalse);
      expect(_faceRect(tester), rest.shift(const Offset(0, 2)));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    });

    testWidgets('typing rebuilds only the cap of the typed key', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          const RowLayout(
            children: [
              StratumShortcut(
                keyboardKey: StratumKey.character('K'),
                pressesOnKey: true,
              ),
              StratumShortcut(
                keyboardKey: StratumKey.command(),
                pressesOnKey: true,
              ),
            ],
          ),
        ),
      );
      Widget glyph(String text) => tester.widget(capGlyph(text));
      final command = glyph('⌘');
      final k = glyph('K');

      for (final key in [
        LogicalKeyboardKey.keyA,
        LogicalKeyboardKey.keyB,
        LogicalKeyboardKey.shiftLeft,
      ]) {
        for (var i = 0; i < 10; i++) {
          await tester.sendKeyEvent(key);
        }
      }
      final commandAfterOthers = glyph('⌘');
      final kAfterOthers = glyph('K');
      await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
      await tester.pump();

      expect(identical(commandAfterOthers, command), isTrue);
      expect(identical(kAfterOthers, k), isTrue);
      expect(identical(glyph('⌘'), command), isTrue);
      expect(identical(glyph('K'), k), isFalse);
    });

    testWidgets('the cap stops listening when it leaves the tree while '
        'sunk', (tester) async {
      await tester.pumpWidget(themedHost(_widget(pressesOnKey: true)));
      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.pump();

      await tester.pumpWidget(themedHost(const SizedBox()));

      expect(PressedKeySource.instance.hasHandler, isFalse);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    });

    testWidgets('at twice the text size the glyph and the cap grow with no '
        'clipping, and the depth stays', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: themedHost(_widget(pressesOnKey: true)),
        ),
      );
      final face = _faceRect(tester);
      final glyph = tester.getRect(capGlyph('⌘'));
      final layout = tester.getSize(_subject);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.pumpAndSettle();
      final sunk = _faceRect(tester).top - face.top;
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);

      expect(tester.takeException(), isNull);
      expect(face.height, greaterThan(18));
      expect(face.contains(glyph.topLeft), isTrue);
      expect(face.contains(glyph.bottomRight - const Offset(0.1, 0.1)), isTrue);
      expect(layout.height - face.height, 2);
      expect(sunk, 2);
    });

    for (final style in StratumShortcutStyle.values) {
      testWidgets('at twice the text size a one-character ${style.name} cap '
          'is held at least as wide as it is tall', (tester) async {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: themedHost(_widget(style: style)),
          ),
        );
        final layout = tester.getSize(_subject);
        final minWidth = tester
            .widget<ConstrainedBox>(
              find
                  .ancestor(
                    of: capGlyph('⌘'),
                    matching: find.byType(ConstrainedBox),
                  )
                  .first,
            )
            .constraints
            .minWidth;

        expect(layout.height, greaterThan(20));
        expect(minWidth, layout.height);
      });
    }

    for (final style in StratumShortcutStyle.values) {
      testWidgets(
        'the ${style.name} look keeps the Figma glyph-on-fill pair, under '
        '4.5:1 in the light theme, and paints that pair',
        (tester) async {
          for (final (theme, isGap) in [
            (defaultThemeSet.light, true),
            (_darkTheme, false),
            (_highContrastLightTheme, false),
            (_highContrastDarkTheme, false),
          ]) {
            final colors = theme.color;
            final backdrop = colors.background.defaults.surface;
            final tokenRatio = _paintedRatio(
              colors.text.defaults.secondary,
              style == StratumShortcutStyle.button
                  ? colors.transparent.p6Inverse
                  : colors.button.shaded.normal,
              backdrop,
            );
            await tester.pumpWidget(
              _pageHost(_widget(style: style), theme: theme),
            );
            await tester.pumpAndSettle();
            final painted = _paintedRatio(
              _glyphStyle(tester).color!,
              _fill(tester).color!,
              backdrop,
            );

            expect(painted, tokenRatio, reason: theme.themeMode.name);
            expect(
              tokenRatio,
              isGap ? lessThan(4.5) : greaterThanOrEqualTo(4.5),
              reason: '${theme.themeMode.name}: $tokenRatio',
            );
          }
        },
      );
    }

    for (final style in StratumShortcutStyle.values) {
      testWidgets('custom style: a custom margin shows around a ${style.name} '
          'cap, and a raised cap still sinks', (tester) async {
        const gap = 8.0;
        await tester.pumpWidget(
          themedHost(
            _widget(
              style: style,
              pressesOnKey: true,
              customStyle: const WidgetStyle(margin: EdgeInsets.all(gap)),
            ),
          ),
        );
        final rest = _faceRect(tester);
        final layout = tester.getRect(_subject);

        await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
        await tester.pumpAndSettle();
        final held = _faceRect(tester);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);

        expect(layout.size, const Size(20 + 2 * gap, 20 + 2 * gap));
        expect(rest.left - layout.left, gap);
        expect(rest.top - layout.top, gap);
        expect(
          held,
          style == StratumShortcutStyle.button
              ? rest.shift(const Offset(0, 2))
              : rest,
        );
      });
    }

    testWidgets('an app-wide default style for StratumShortcut reaches the '
        'cap', (tester) async {
      const appFill = Color(0xFF00AA00);
      await tester.pumpWidget(
        themedHost(
          StratumComponentDefaults(
            styles: const {
              StratumShortcut: WidgetStyle(backgroundColor: appFill),
            },
            child: _widget(),
          ),
        ),
      );

      expect(_fill(tester).color, appFill);
    });
  });

  group('StratumShortcut accessibility gate', () {
    for (final style in StratumShortcutStyle.values) {
      testWidgets(
        "contrast and labels: exception, the theme's text.default.secondary "
        'escape hatch makes the ${style.name} glyph pass, and the tap target '
        'is labeled',
        (tester) async {
          final handle = tester.ensureSemantics();
          final theme = _withAccessibleSecondary(defaultThemeSet.light);
          await tester.pumpWidget(
            _pageHost(
              _widget(style: style, onPressed: _press),
              theme: theme,
            ),
          );
          await tester.pumpAndSettle();
          final painted = _paintedRatio(
            _glyphStyle(tester).color!,
            _fill(tester).color!,
            theme.color.background.defaults.surface,
          );

          expect(_glyphStyle(tester).color, _accessibleLightGlyph);
          expect(painted, greaterThanOrEqualTo(4.5), reason: '$painted');
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          handle.dispose();
        },
      );
    }

    testWidgets('keyboard and focus: Tab reaches the cap and changes its '
        'look', (tester) async {
      await tester.pumpWidget(_keyboardHost(_widget(onPressed: _press)));
      final idle = _look(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(_look(tester), isNot(isSameColorAs(idle)));
    });

    testWidgets('pointer and drag: a tap runs onPressed, and Enter and Space '
        'run it too once Tab focuses the cap', (tester) async {
      await tester.pumpWidget(_keyboardHost(_widget(onPressed: _press)));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final focused = FocusManager.instance.primaryFocus?.context
          ?.findAncestorWidgetOfExactType<StratumShortcut>();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.tap(_subject);
      await tester.pumpAndSettle();

      expect(focused, isNotNull);
      expect(_presses, 3);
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
        final target = _faceRect(tester);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
        // A fresh, idle tree; then the same press and one frame. A fade may
        // still run: only geometry is probed.
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpWidget(host());
        await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
        await tester.pump();
        final settled = rectMoreOrLessEquals(target);
        expect(_faceRect(tester), reduced ? settled : isNot(settled));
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
            _widget(keyboardKey: const StratumKey.character('Esc')),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('text scale: inline in rich text the cap grows with the text '
        'once, its glyph as large as a standalone cap', (tester) async {
      final cap = _widget(keyboardKey: const StratumKey.character('K'));
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: themedHost(cap),
        ),
      );
      final standaloneGlyph = tester.getRect(find.text('K')).size;
      await tester.pumpWidget(_inlineHost(cap));
      final inlineCap = tester.getRect(_subject).size;

      await tester.pumpWidget(_inlineHost(cap, textScale: 2));

      expect(tester.takeException(), isNull);
      expect(tester.getRect(find.text('K')).size, standaloneGlyph);
      expect(tester.getRect(_subject).size, inlineCap * 2);
    });

    for (final (custom, step) in [
      (19.0, WidgetSize.small),
      (23.0, WidgetSize.medium),
      (27.0, WidgetSize.large),
    ]) {
      for (final style in StratumShortcutStyle.values) {
        testWidgets('a ${style.name} cap at custom size $custom draws that '
            'layout height with the ${step.name} step depth and glyph', (
          tester,
        ) async {
          // A mobile window, where the theme adds no window scale to text.
          tester.view
            ..physicalSize = const Size(400, 800)
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final metrics = StratumShortcutMetrics.of(step);
          final depth = style == StratumShortcutStyle.button
              ? metrics.depth
              : 0.0;

          await tester.pumpWidget(
            themedHost(_widget(style: style, customHeight: custom)),
          );

          expect(tester.getSize(_subject).height, custom);
          expect(
            tester.getSize(_subject).height - _faceRect(tester).height,
            depth,
          );
          expect(_glyphStyle(tester).fontSize, metrics.glyph);
          expect(
            _fill(tester).borderRadius,
            BorderRadius.circular(_radiusOf(step)),
          );
        });
      }
    }

    testWidgets('text scale: at twice the text size a cap at a custom size '
        'keeps its depth at the picked step', (tester) async {
      const custom = 23.0;
      final depth = StratumShortcutMetrics.of(WidgetSize.medium).depth;
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: themedHost(_widget(customHeight: custom, pressesOnKey: true)),
        ),
      );
      final face = _faceRect(tester);
      final layout = tester.getSize(_subject);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.pumpAndSettle();
      final sunk = _faceRect(tester).top - face.top;
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);

      expect(tester.takeException(), isNull);
      expect(face.height, greaterThan(custom - depth));
      expect(layout.height - face.height, depth);
      expect(sunk, depth);
    });

    testWidgets('target size: a cap with an action at custom size 16 meets '
        'the platform size', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(_widget(onPressed: _press, customHeight: 16)),
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('target size: a cap with an action at custom width 12 meets '
        'the platform size', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(_widget(onPressed: _press, customWidth: 12)),
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      handle.dispose();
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

    testWidgets('screen reader: the cap reads its key name as text, with no '
        'pressed flag', (tester) async {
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

    testWidgets('screen reader: semanticLabel replaces the key name', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(_widget(semanticLabel: 'Command key')),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Command key')),
        matchesSemantics(label: 'Command key'),
      );
      expect(find.bySemanticsLabel('Command'), findsNothing);
      handle.dispose();
    });

    testWidgets('screen reader: with onPressed the cap reads as a labeled '
        'button', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          _widget(
            keyboardKey: const StratumKey.character('Esc'),
            onPressed: _press,
          ),
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Escape')),
        matchesSemantics(
          label: 'Escape',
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

    for (final style in StratumShortcutStyle.values) {
      testWidgets("contrast in every theme: exception, the theme's "
          'text.default.secondary escape hatch makes the ${style.name} glyph '
          'pass in every bundled theme', (tester) async {
        final handle = tester.ensureSemantics();
        final themes = [
          defaultThemeSet.light,
          _darkTheme,
          _highContrastLightTheme,
          _highContrastDarkTheme,
        ];
        for (final theme in themes) {
          await tester.pumpWidget(
            _pageHost(
              _widget(style: style),
              theme: _withAccessibleSecondary(theme),
            ),
          );
          await tester.pumpAndSettle();
          final painted = _paintedRatio(
            _glyphStyle(tester).color!,
            _fill(tester).color!,
            theme.color.background.defaults.surface,
          );

          expect(painted, greaterThanOrEqualTo(4.5), reason: '$painted');
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        }
        handle.dispose();
      });
    }

    testWidgets('color-only meaning: the pressed state shows the cap moved '
        'down under high contrast', (tester) async {
      await tester.pumpWidget(_highContrastHost(_widget()));
      final rest = _faceRect(tester);
      await tester.pumpWidget(
        _highContrastHost(_widget(state: FullWidgetState.pressed)),
      );
      await tester.pumpAndSettle();

      expect(_faceRect(tester).top, rest.top + 2);
      expect(_fill(tester).dropShadow, isEmpty);
    });

    testWidgets('theme look: the fill differs between the light and dark '
        'themes', (tester) async {
      await tester.pumpWidget(
        _pageHost(_widget(), theme: defaultThemeSet.light),
      );
      final light = _fill(tester).color;
      await tester.pumpWidget(_pageHost(_widget(), theme: _darkTheme));
      await tester.pumpAndSettle();

      expect(_fill(tester).color, isNot(light));
    });

    testWidgets('custom style: backgroundColor shows and borderRadius keeps '
        'the theme default', (tester) async {
      const fill = Color(0xFF123456);
      await tester.pumpWidget(
        themedHost(
          _widget(customStyle: const WidgetStyle(backgroundColor: fill)),
        ),
      );

      expect(_fill(tester).color, fill);
      expect(_fill(tester).borderRadius, BorderRadius.circular(6));
    });
  });

  group('StratumShortcut custom width', () {
    final text = find.descendant(of: _subject, matching: anyCapGlyph);

    for (final (name, key, custom, widens, wraps) in [
      ('wider than its glyph', const StratumKey.command(), 60.0, false, false),
      (
        'narrower than its word',
        const StratumKey.character('Enter'),
        30.0,
        false,
        true,
      ),
      ('narrower than its glyph', const StratumKey.command(), 4.0, true, false),
    ]) {
      testWidgets('a cap $name draws ${widens ? 'its glyph' : 'that'} width '
          'with its text centered${wraps ? ', wrapped, and taller' : ''}', (
        tester,
      ) async {
        // A mobile window, where the theme adds no window scale to text.
        tester.view
          ..physicalSize = const Size(400, 800)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(themedHost(_widget(keyboardKey: key)));
        final rest = _faceRect(tester);
        final restText = tester.getSize(text);
        final restStyle = _glyphStyle(tester);

        await tester.pumpWidget(
          themedHost(_widget(keyboardKey: key, customWidth: custom)),
        );
        await tester.pumpAndSettle();
        final face = _faceRect(tester);

        expect(tester.takeException(), isNull);
        expect(
          face.width,
          widens
              ? moreOrLessEquals(
                  _commandInk * restStyle.fontSize!,
                  epsilon: 1e-5,
                )
              : custom,
        );
        expect(
          tester.getRect(text).center.dx,
          moreOrLessEquals(face.center.dx),
        );
        expect(_glyphStyle(tester), restStyle);
        if (wraps) {
          expect(tester.getSize(text).height, greaterThan(restText.height));
          expect(face.height, greaterThan(rest.height));
        } else {
          expect(face.height, rest.height);
        }
      });
    }

    testWidgets('a one-glyph cap at a width between its glyph and a square '
        'draws that width', (tester) async {
      // A mobile window, where the theme adds no window scale to text.
      tester.view
        ..physicalSize = const Size(400, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(themedHost(_widget()));
      final glyph = tester.getSize(text).width;
      final square = _faceRect(tester).width;
      expect(glyph, lessThan(square - 2));
      final custom = (glyph + square) / 2;

      await tester.pumpWidget(themedHost(_widget(customWidth: custom)));
      await tester.pumpAndSettle();

      expect(_faceRect(tester).width, custom);
    });

    for (final (name, custom, style, face, step) in [
      (
        'min face height 26',
        18.0,
        const WidgetStyle(minHeight: 26),
        26.0,
        WidgetSize.large,
      ),
      (
        'max face height 20',
        40.0,
        const WidgetStyle(maxHeight: 20),
        20.0,
        WidgetSize.medium,
      ),
    ]) {
      testWidgets('an instance style with $name bounds the layout height '
          'at the face plus the depth, and picks the step', (tester) async {
        // A mobile window, where the theme adds no window scale to text.
        tester.view
          ..physicalSize = const Size(400, 800)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final metrics = StratumShortcutMetrics.of(step);

        await tester.pumpWidget(
          themedHost(_widget(customHeight: custom, customStyle: style)),
        );

        expect(_faceRect(tester).height, face);
        expect(tester.getSize(_subject).height, face + metrics.depth);
        expect(_glyphStyle(tester).fontSize, metrics.glyph);
      });
    }

    testWidgets('a custom face height plus metrics with another depth adds '
        'that depth to the layout height', (tester) async {
      // A mobile window, where the theme adds no window scale to text.
      tester.view
        ..physicalSize = const Size(400, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const depth = 6.0;

      await tester.pumpWidget(
        themedHost(
          StratumShortcut(
            keyboardKey: const StratumKey.command(),
            customHeight: 40,
            customStyle: const WidgetStyle(maxHeight: 26),
            metrics: StratumShortcutMetrics.of(WidgetSize.large)
                .copyWith(depth: depth),
          ),
        ),
      );

      expect(_faceRect(tester).height, 26);
      expect(tester.getSize(_subject).height, 26 + depth);
    });

    testWidgets('a key of several characters at custom width 4 keeps every '
        'line inside the face and its insets', (tester) async {
      // A mobile window, where the theme adds no window scale to text.
      tester.view
        ..physicalSize = const Size(400, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final inset = StratumShortcutMetrics.of(WidgetSize.medium).inset;

      await tester.pumpWidget(
        themedHost(
          _widget(
            keyboardKey: const StratumKey.character('Enter'),
            customWidth: 4,
          ),
        ),
      );
      final face = _faceRect(tester);
      final lines = tester.getRect(text);

      expect(tester.takeException(), isNull);
      expect(face.width, greaterThan(2 * inset));
      expect(lines.width, greaterThan(0));
      expect(lines.left, greaterThanOrEqualTo(face.left + inset));
      expect(lines.right, lessThanOrEqualTo(face.right - inset));
    });

    testWidgets('an instance min face height below a custom height keeps '
        'that layout height', (tester) async {
      // A mobile window, where the theme adds no window scale to text.
      tester.view
        ..physicalSize = const Size(400, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        themedHost(
          _widget(
            customHeight: 40,
            customStyle: const WidgetStyle(minHeight: 10),
          ),
        ),
      );

      expect(tester.getSize(_subject).height, 40);
    });

    testWidgets('a customStyle face height 20 on a cap at custom size 40 '
        'wins', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _widget(customHeight: 40, customStyle: const WidgetStyle(height: 20)),
        ),
      );

      expect(_faceRect(tester).height, 20);
    });

    testWidgets('an instance min width below a custom width narrower than '
        'the glyph keeps the glyph width', (tester) async {
      // A mobile window, where the theme adds no window scale to text.
      tester.view
        ..physicalSize = const Size(400, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(themedHost(_widget(customWidth: 300)));
      final glyph = _commandInk * _glyphStyle(tester).fontSize!;

      await tester.pumpWidget(
        themedHost(
          _widget(customWidth: 4, customStyle: const WidgetStyle(minWidth: 2)),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(_faceRect(tester).width, moreOrLessEquals(glyph, epsilon: 1e-5));
    });

    for (final (name, style, width) in [
      ('width 80', const WidgetStyle(width: 80), 80.0),
      ('min width 70', const WidgetStyle(minWidth: 70), 70.0),
      ('max width 40', const WidgetStyle(maxWidth: 40), 40.0),
    ]) {
      testWidgets('custom style: an instance $name with custom width 60 draws '
          'a face $width wide', (tester) async {
        await tester.pumpWidget(
          themedHost(_widget(customWidth: 60, customStyle: style)),
        );
        await tester.pumpAndSettle();

        expect(_faceRect(tester).width, width);
      });
    }

    testWidgets('text scale: at twice the text size a cap at custom width 12 '
        'and custom height 20 shows no overflow and keeps its glyph whole '
        'inside the face', (tester) async {
      Widget scaled(Widget child) => MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: themedHost(child),
      );
      await tester.pumpWidget(scaled(_widget()));
      final glyph = _commandInk * 2 * _glyphStyle(tester).fontSize!;

      await tester.pumpWidget(
        scaled(_widget(customWidth: 12, customHeight: 20)),
      );
      await tester.pumpAndSettle();
      final face = _faceRect(tester);
      final lines = tester.getRect(text);

      expect(tester.takeException(), isNull);
      expect(lines.width, moreOrLessEquals(glyph, epsilon: 1e-5));
      expect(lines.left, greaterThanOrEqualTo(face.left));
      expect(lines.right, lessThanOrEqualTo(face.right));
      expect(lines.top, greaterThanOrEqualTo(face.top));
      expect(lines.bottom, lessThanOrEqualTo(face.bottom));
    });
  });

  group('StratumShortcut metrics', () {
    testWidgets('metrics with another glyph draws it while a sibling keeps '
        'the step glyph', (tester) async {
      // A mobile window, where the theme adds no window scale to text.
      tester.view
        ..physicalSize = const Size(400, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final base = StratumShortcutMetrics.of(WidgetSize.medium);
      await tester.pumpWidget(
        themedHost(
          Column(
            children: [
              StratumShortcut(
                key: const ValueKey('custom'),
                keyboardKey: const StratumKey.command(),
                metrics: base.copyWith(glyph: 20),
              ),
              const StratumShortcut(
                key: ValueKey('plain'),
                keyboardKey: StratumKey.command(),
              ),
            ],
          ),
        ),
      );

      TextStyle glyphOf(String key) => glyphStyleOf(
        tester.widget(
          find.descendant(of: find.byKey(ValueKey(key)), matching: anyCapGlyph),
        ),
      );
      expect(glyphOf('custom').fontSize, 20);
      expect(glyphOf('plain').fontSize, base.glyph);
    });

    testWidgets('metrics with another side draws that face height', (
      tester,
    ) async {
      final base = StratumShortcutMetrics.of(WidgetSize.medium);
      await tester.pumpWidget(
        themedHost(_widget(metrics: base.copyWith(side: 30))),
      );

      expect(_faceRect(tester).height, 30);
    });

    testWidgets('a custom height still sets the layout height over metrics', (
      tester,
    ) async {
      // A mobile window, where the theme adds no window scale to text.
      tester.view
        ..physicalSize = const Size(400, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final base = StratumShortcutMetrics.of(WidgetSize.medium);
      await tester.pumpWidget(
        themedHost(_widget(customHeight: 40, metrics: base.copyWith(side: 30))),
      );

      expect(tester.getSize(_subject).height, 40);
    });

    testWidgets('a custom style height wins over metrics', (tester) async {
      final base = StratumShortcutMetrics.of(WidgetSize.medium);
      await tester.pumpWidget(
        themedHost(
          _widget(
            metrics: base.copyWith(side: 30),
            customStyle: const WidgetStyle(height: 50),
          ),
        ),
      );

      expect(_faceRect(tester).height, 50);
    });

    for (final MapEntry(key: size, value: token) in {
      WidgetSize.small: 'xs',
      WidgetSize.medium: 'xs',
      WidgetSize.large: 'sm',
    }.entries) {
      testWidgets("a ${size.name} cap's radius takes the theme's radius.$token "
          'token', (tester) async {
        final themed = fakeTheme.copyWith(
          radius: {
            ...fakeTheme.radius,
            token: const StratumByWindowSize.all(StratumDimension.fixed(3)),
          },
        );
        await tester.pumpWidget(themedHost(_widget(size: size), theme: themed));

        expect(_fill(tester).borderRadius, BorderRadius.circular(3));
      });
    }
  });
}
