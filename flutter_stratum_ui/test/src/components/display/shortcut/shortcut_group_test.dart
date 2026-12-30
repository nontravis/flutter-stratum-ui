import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_shortcut_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_shortcut_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut_group/stratum_shortcut_group_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/pressed_key_source.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_cap.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_group.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

/// An opaque glyph color that passes text contrast on the light caps.
const _accessibleLightGlyph = Color(0xFF4D4D4D);

/// An opaque glyph color that passes text contrast on the dark caps.
const _accessibleDarkGlyph = Color(0xFFCCCCCC);

/// [theme] with an app theme's AA `text.default.secondary` for its mode,
/// the escape hatch of the caps' contrast exception.
StratumThemeData _withAccessibleSecondary(StratumThemeData theme) =>
    theme.copyWith(
      color: StratumColorTokens.fromMap({
        ...theme.color.byName,
        'text.default.secondary': theme.themeMode == ThemeMode.dark
            ? _accessibleDarkGlyph
            : _accessibleLightGlyph,
      }),
    );

/// A brand color dark enough for the on-color glyph to pass text contrast.
const _accessibleBrand = Color(0xFF1D4ED8);

/// [theme] with an app theme's darker `brand.normal`, the escape hatch of
/// the on-color look's contrast exception on the brand surface.
StratumThemeData _withAccessibleBrand(StratumThemeData theme) => theme.copyWith(
  color: StratumColorTokens.fromMap({
    ...theme.color.byName,
    'brand.normal': _accessibleBrand,
  }),
);

/// The drawn gap between the caps of a medium group, the default size,
/// along a line and between wrapped lines.
const _mediumGap = 3.0;

const _commandShiftP = [
  StratumKey.command(),
  StratumKey.shift(),
  StratumKey.character('P'),
];

// Widget-specific: the widget under test and its moving part.
Widget _widget({
  List<StratumKey> keys = _commandShiftP,
  StratumShortcutStyle style = StratumShortcutStyle.button,
  WidgetSize? size,
  double? customWidth,
  double? customHeight,
  bool onColor = false,
  bool pressesOnKey = false,
  String? semanticLabel,
  WidgetStyle? customStyle,
  StratumShortcutGroupMetrics? metrics,
  StratumShortcutMetrics? shortcutMetrics,
}) => StratumShortcutGroup(
  keys: keys,
  style: style,
  size: size,
  customWidth: customWidth,
  customHeight: customHeight,
  onColor: onColor,
  pressesOnKey: pressesOnKey,
  semanticLabel: semanticLabel,
  customStyle: customStyle,
  metrics: metrics,
  shortcutMetrics: shortcutMetrics,
);
Finder get _subject => find.byType(StratumShortcutGroup);

/// A house subclass of the group, whose default style an app registers
/// under the subclass's own type.
class _HouseShortcutGroup extends StratumShortcutGroup {
  const new({super.customWidth}) : super(keys: _commandShiftP);
}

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

/// The cap that shows [glyph].
Finder _cap(String glyph) =>
    find.ancestor(of: find.text(glyph), matching: find.byType(ShortcutCap));

/// The face of the cap that shows [glyph]: the filled box nearest it.
Finder _face(String glyph) => find
    .ancestor(of: find.text(glyph), matching: find.byType(DecoratedBox))
    .first;

/// The border box of the cap that shows [glyph], painted over the fill.
Finder _borderBox(String glyph) => find
    .ancestor(of: find.text(glyph), matching: find.byType(DecoratedBox))
    .at(1);

Rect _faceRect(WidgetTester tester, String glyph) =>
    tester.getRect(_face(glyph));

StyleDecoration _fill(WidgetTester tester, String glyph) =>
    tester.widget<DecoratedBox>(_face(glyph)).decoration as StyleDecoration;

BoxDecoration _border(WidgetTester tester, String glyph) =>
    tester.widget<DecoratedBox>(_borderBox(glyph)).decoration as BoxDecoration;

TextStyle _glyphStyle(WidgetTester tester, String glyph) =>
    tester.widget<Text>(find.text(glyph)).style!;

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

/// [child] on [backdrop] of [theme], else [fakeTheme]'s
/// `background.default.surface`: text contrast reads against the surface an
/// app paints behind the group.
Widget _pageHost(
  Widget child, {
  StratumThemeData? theme,
  Color Function(StratumThemeData theme)? backdrop,
}) {
  final data = theme ?? fakeTheme;
  final color = (backdrop ?? _surface)(data);
  return themedHost(
    ColoredBox(color: color, child: child),
    theme: data,
  );
}

Color _surface(StratumThemeData theme) =>
    theme.color.background.defaults.surface;

/// The dark surface of [theme] an on-color group sits on: the inverse
/// surface of a light theme, the surface of a dark one.
Color _darkSurface(StratumThemeData theme) => theme.themeMode == ThemeMode.dark
    ? theme.color.background.defaults.surface
    : theme.color.background.defaults.surfaceInverse;

/// The brand surface an on-color group sits on.
Color _brand(StratumThemeData theme) => theme.color.brand.normal;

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

/// The ratio the cap showing [glyph] paints over [backdrop].
double _paintedCapRatio(WidgetTester tester, String glyph, Color backdrop) =>
    _paintedRatio(
      _glyphStyle(tester, glyph).color!,
      _fill(tester, glyph).color!,
      backdrop,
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

  group('StratumShortcutGroup', () {
    for (final (size, gap) in [
      (WidgetSize.small, 2.0),
      (WidgetSize.medium, 3.0),
      (WidgetSize.large, 4.0),
    ]) {
      testWidgets(
        'a ${size.name} group draws one cap per key in the list order, '
        '$gap px apart, and no key the list leaves out',
        (tester) async {
          await tester.pumpWidget(themedHost(_widget(size: size)));
          final caps = [
            for (final glyph in ['⌘', '⇧', 'P']) tester.getRect(_cap(glyph)),
          ];

          expect(find.byType(ShortcutCap), findsNWidgets(3));
          expect(find.text('⌃'), findsNothing);
          expect(find.text('⌥'), findsNothing);
          expect(caps[1].left - caps[0].right, gap);
          expect(caps[2].left - caps[1].right, gap);
          expect(
            tester.getSize(_subject).width,
            caps.fold<double>(0, (sum, cap) => sum + cap.width) + 2 * gap,
          );
        },
      );
    }

    for (final (custom, step) in [
      (19.0, WidgetSize.small),
      (23.0, WidgetSize.medium),
      (27.0, WidgetSize.large),
    ]) {
      testWidgets('a group at custom size $custom draws every cap at that '
          'layout height with the ${step.name} step depth, glyph, and gap', (
        tester,
      ) async {
        // A mobile window, where the theme adds no window scale to text.
        tester.view
          ..physicalSize = const Size(400, 800)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final metrics = StratumShortcutMetrics.of(step);
        final gap = StratumShortcutGroupMetrics.of(step).gap;

        await tester.pumpWidget(themedHost(_widget(customHeight: custom)));

        final glyphs = ['⌘', '⇧', 'P'];
        for (final glyph in glyphs) {
          expect(tester.getSize(_cap(glyph)).height, custom, reason: glyph);
          expect(
            custom - _faceRect(tester, glyph).height,
            metrics.depth,
            reason: glyph,
          );
          expect(
            _glyphStyle(tester, glyph).fontSize,
            metrics.glyph,
            reason: glyph,
          );
        }
        expect(
          tester.getRect(_cap('⇧')).left - tester.getRect(_cap('⌘')).right,
          gap,
        );
        expect(tester.getSize(_subject).height, custom);
      });
    }

    testWidgets('under right to left the row mirrors, so the first key sits '
        'rightmost', (tester) async {
      await tester.pumpWidget(
        themedHost(_widget(), textDirection: TextDirection.rtl),
      );

      expect(
        tester.getRect(_cap('⌘')).left,
        greaterThan(tester.getRect(_cap('⇧')).right),
      );
      expect(
        tester.getRect(_cap('⇧')).left,
        greaterThan(tester.getRect(_cap('P')).right),
      );
    });

    for (final (style, borderOf) in [
      (
        StratumShortcutStyle.button,
        (StratumColorTokens colors) => colors.border.defaults.onColor,
      ),
      (
        StratumShortcutStyle.subtle,
        (StratumColorTokens colors) => colors.border.control.shadedOnColor,
      ),
    ]) {
      testWidgets('with onColor every ${style.name} cap takes the on-color '
          'fill, border, and glyph', (tester) async {
        await tester.pumpWidget(
          themedHost(_widget(style: style, onColor: true)),
        );
        final colors = fakeTheme.color;

        for (final glyph in ['⌘', '⇧', 'P']) {
          expect(
            _fill(tester, glyph).color,
            fakeTheme.transparent.white.p12,
            reason: glyph,
          );
          expect(
            _border(tester, glyph).border,
            Border.all(color: borderOf(colors), width: 0.5),
            reason: glyph,
          );
          expect(
            _glyphStyle(tester, glyph).color,
            fakeTextColors[FontColor.primaryOnColor],
            reason: glyph,
          );
        }
      });
    }

    testWidgets('an app-wide default style for StratumShortcutGroup reaches '
        'the row box', (tester) async {
      const appFill = Color(0xFF00AA00);
      await tester.pumpWidget(
        themedHost(
          StratumComponentDefaults(
            styles: const {
              StratumShortcutGroup: WidgetStyle(backgroundColor: appFill),
            },
            child: _widget(),
          ),
        ),
      );
      final row = find
          .ancestor(of: _cap('⌘'), matching: find.byType(DecoratedBox))
          .first;

      expect(
        (tester.widget<DecoratedBox>(row).decoration as StyleDecoration).color,
        appFill,
      );
    });

    testWidgets("a key's label replaces its cap's glyph and its word in the "
        'phrase, while the hardware key still sinks that cap', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          _widget(
            keys: const [
              StratumKey.command(),
              StratumKey.control(label: 'Ctrl'),
              StratumKey.character('C'),
            ],
            pressesOnKey: true,
          ),
        ),
      );
      final command = _faceRect(tester, '⌘');
      final control = _faceRect(tester, 'Ctrl');

      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlRight);
      await tester.pumpAndSettle();

      expect(find.text('⌃'), findsNothing);
      expect(find.bySemanticsLabel('Command Ctrl C'), findsOneWidget);
      expect(_faceRect(tester, 'Ctrl'), control.shift(const Offset(0, 2)));
      expect(_faceRect(tester, '⌘'), command);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlRight);
      handle.dispose();
    });

    testWidgets('with pressesOnKey two caps sink while both keys are held, '
        'and come back on release', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _widget(
            keys: const [StratumKey.command(), StratumKey.character('S')],
            pressesOnKey: true,
          ),
        ),
      );
      final command = _faceRect(tester, '⌘');
      final s = _faceRect(tester, 'S');

      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.keyS);
      await tester.pumpAndSettle();
      final heldCommand = _faceRect(tester, '⌘');
      final heldS = _faceRect(tester, 'S');
      await tester.sendKeyUpEvent(LogicalKeyboardKey.keyS);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      await tester.pumpAndSettle();

      expect(heldCommand, command.shift(const Offset(0, 2)));
      expect(heldS, s.shift(const Offset(0, 2)));
      expect(_faceRect(tester, '⌘'), command);
      expect(_faceRect(tester, 'S'), s);
    });

    testWidgets('with pressesOnKey false no cap reacts to a held key', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_widget()));
      final command = _faceRect(tester, '⌘');

      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.pumpAndSettle();

      expect(_faceRect(tester, '⌘'), command);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    });

    testWidgets('an empty key list builds no cap and asserts in debug '
        'builds', (tester) async {
      await tester.pumpWidget(themedHost(_widget(keys: const [])));

      expect(tester.takeException(), isAssertionError);
      expect(find.byType(ShortcutCap), findsNothing);
    });

    testWidgets(
      'at twice the text size every glyph and cap grows with no clipping, '
      'a labelled cap stays wider than its text, and the depth stays',
      (tester) async {
        const keys = [
          StratumKey.command(),
          StratumKey.shift(),
          StratumKey.control(label: 'Ctrl'),
          StratumKey.character('K'),
        ];
        await tester.pumpWidget(
          themedHost(_widget(keys: keys, pressesOnKey: true)),
        );
        final restHeight = _faceRect(tester, '⌘').height;
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: themedHost(_widget(keys: keys, pressesOnKey: true)),
          ),
        );
        final rest = _faceRect(tester, '⌘');

        await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
        await tester.pumpAndSettle();
        final sunk = _faceRect(tester, '⌘').top - rest.top;
        await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);

        expect(tester.takeException(), isNull);
        expect(rest.height, greaterThan(restHeight));
        expect(sunk, 2);
        for (final glyph in ['⌘', '⇧', 'Ctrl', 'K']) {
          final face = _faceRect(tester, glyph);
          final text = tester.getRect(find.text(glyph));
          expect(face.width, greaterThan(text.width), reason: glyph);
          expect(face.contains(text.topLeft), isTrue, reason: glyph);
          expect(
            face.contains(text.bottomRight - const Offset(0.1, 0.1)),
            isTrue,
            reason: glyph,
          );
          expect(
            tester.getSize(_cap(glyph)).height - face.height,
            2,
            reason: glyph,
          );
        }
      },
    );

    for (final style in StratumShortcutStyle.values) {
      testWidgets(
        'the ${style.name} caps keep the Figma glyph-on-fill pair, under '
        '4.5:1 in the light theme, and paint that pair',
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

            for (final glyph in ['⌘', '⇧', 'P']) {
              expect(
                _paintedCapRatio(tester, glyph, backdrop),
                tokenRatio,
                reason: '${theme.themeMode.name} $glyph',
              );
            }
            expect(
              tokenRatio,
              isGap ? lessThan(4.5) : greaterThanOrEqualTo(4.5),
              reason: '${theme.themeMode.name}: $tokenRatio',
            );
          }
        },
      );
    }

    testWidgets('the on-color caps keep the Figma pair on the brand surface, '
        'under 4.5:1 in every bundled theme, and paint that pair', (
      tester,
    ) async {
      for (final theme in _bundledThemes) {
        final backdrop = _brand(theme);
        final tokenRatio = _paintedRatio(
          theme.color.text.defaults.primaryOnColor,
          theme.transparent.white.p12,
          backdrop,
        );
        await tester.pumpWidget(
          _pageHost(_widget(onColor: true), theme: theme, backdrop: _brand),
        );
        await tester.pumpAndSettle();

        expect(
          _paintedCapRatio(tester, '⌘', backdrop),
          tokenRatio,
          reason: theme.themeMode.name,
        );
        expect(
          tokenRatio,
          lessThan(4.5),
          reason: '${theme.themeMode.name}: $tokenRatio',
        );
      }
    });
  });

  group('StratumShortcutGroup accessibility gate', () {
    for (final style in StratumShortcutStyle.values) {
      testWidgets(
        "contrast and labels: exception, the theme's text.default.secondary "
        'escape hatch makes every ${style.name} glyph pass',
        (tester) async {
          final handle = tester.ensureSemantics();
          final theme = _withAccessibleSecondary(defaultThemeSet.light);
          await tester.pumpWidget(
            _pageHost(_widget(style: style), theme: theme),
          );
          await tester.pumpAndSettle();
          final backdrop = theme.color.background.defaults.surface;

          for (final glyph in ['⌘', '⇧', 'P']) {
            final painted = _paintedCapRatio(tester, glyph, backdrop);
            expect(_glyphStyle(tester, glyph).color, _accessibleLightGlyph);
            expect(painted, greaterThanOrEqualTo(4.5), reason: '$painted');
          }
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          handle.dispose();
        },
      );
    }

    testWidgets('contrast and labels: the on-color look passes text contrast '
        'on a dark surface', (tester) async {
      final handle = tester.ensureSemantics();
      final theme = defaultThemeSet.light;
      await tester.pumpWidget(
        _pageHost(_widget(onColor: true), theme: theme, backdrop: _darkSurface),
      );
      await tester.pumpAndSettle();

      for (final glyph in ['⌘', '⇧', 'P']) {
        final painted = _paintedCapRatio(tester, glyph, _darkSurface(theme));
        expect(painted, greaterThanOrEqualTo(4.5), reason: '$painted');
      }
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets(
      "contrast and labels: exception, the theme's brand.normal escape hatch "
      'makes the on-color glyph pass on the brand surface',
      (tester) async {
        final handle = tester.ensureSemantics();
        final theme = _withAccessibleBrand(defaultThemeSet.light);
        await tester.pumpWidget(
          _pageHost(_widget(onColor: true), theme: theme, backdrop: _brand),
        );
        await tester.pumpAndSettle();

        expect(_brand(theme), _accessibleBrand);
        for (final glyph in ['⌘', '⇧', 'P']) {
          final painted = _paintedCapRatio(tester, glyph, _brand(theme));
          expect(painted, greaterThanOrEqualTo(4.5), reason: '$painted');
        }
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      },
    );

    testWidgets('keyboard and focus: Tab passes the group by and reaches the '
        'next focusable widget', (tester) async {
      const next = Key('next');
      await tester.pumpWidget(
        _keyboardHost(
          RowLayout(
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
        final target = _faceRect(tester, '⌘');
        await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
        // A fresh, idle tree; then the same press and one frame. A fade may
        // still run: only geometry is probed.
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpWidget(host());
        await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
        await tester.pump();
        final settled = rectMoreOrLessEquals(target);
        expect(_faceRect(tester, '⌘'), reduced ? settled : isNot(settled));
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
      testWidgets('text scale: on a phone at twice the text size five '
          'labeled caps wrap in key order onto lines that keep the gap, each '
          'cap whole inside the window (${direction.name})', (tester) async {
        tester.view
          ..physicalSize = const Size(400, 800)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        const labels = ['Ctrl', 'Option', 'Command', 'Shift', 'Esc'];
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: themedHost(
              _widget(
                keys: const [
                  StratumKey.control(label: 'Ctrl'),
                  StratumKey.option(label: 'Option'),
                  StratumKey.command(label: 'Command'),
                  StratumKey.shift(label: 'Shift'),
                  StratumKey.character('Esc'),
                ],
              ),
              textDirection: direction,
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        final window = Offset.zero & tester.view.physicalSize;
        final lines = <List<Rect>>[];
        for (final label in labels) {
          final cap = tester.getRect(_cap(label));
          final painted = tester.getRect(find.text(label));
          expect(window.expandToInclude(cap), window, reason: label);
          expect(cap.expandToInclude(painted), cap, reason: label);
          final line = lines.isEmpty ? null : lines.last;
          final startsLine =
              line == null ||
              switch (direction) {
                TextDirection.ltr => cap.left < line.last.left,
                TextDirection.rtl => cap.right > line.last.right,
              };
          if (startsLine) {
            lines.add([cap]);
            continue;
          }
          final gap = switch (direction) {
            TextDirection.ltr => cap.left - line.last.right,
            TextDirection.rtl => line.last.left - cap.right,
          };
          expect(gap, _mediumGap, reason: label);
          line.add(cap);
        }
        expect(lines.length, greaterThan(1));
        for (var index = 1; index < lines.length; index++) {
          final above = lines[index - 1]
              .map((cap) => cap.bottom)
              .reduce(math.max);
          final below = lines[index].map((cap) => cap.top).reduce(math.min);
          expect(below - above, _mediumGap);
        }
      });
    }

    testWidgets('text scale: inline in rich text the caps grow with the text '
        'once, each glyph as large as in a standalone group', (tester) async {
      final group = _widget(
        keys: const [StratumKey.command(), StratumKey.character('K')],
      );
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: themedHost(group),
        ),
      );
      final standaloneGlyph = tester.getRect(find.text('K')).size;
      await tester.pumpWidget(_inlineHost(group));
      final inlineGroup = tester.getRect(_subject).size;

      await tester.pumpWidget(_inlineHost(group, textScale: 2));

      expect(tester.takeException(), isNull);
      expect(tester.getRect(find.text('K')).size, standaloneGlyph);
      expect(tester.getRect(_subject).size, inlineGroup * 2);
    });

    testWidgets('screen reader: the group reads one phrase of the key names '
        'as text, with no node per cap and no pressed flag', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget(pressesOnKey: true)));
      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.pumpAndSettle();

      expect(
        tester.getSemantics(find.bySemanticsLabel('Command Shift P')),
        matchesSemantics(label: 'Command Shift P'),
      );
      expect(find.bySemanticsLabel('Command'), findsNothing);
      expect(find.bySemanticsLabel('Shift'), findsNothing);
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

    for (final style in StratumShortcutStyle.values) {
      testWidgets("contrast in every theme: exception, the theme's "
          'text.default.secondary escape hatch makes every ${style.name} glyph '
          'pass in every bundled theme', (tester) async {
        final handle = tester.ensureSemantics();
        for (final theme in _bundledThemes) {
          await tester.pumpWidget(
            _pageHost(
              _widget(style: style),
              theme: _withAccessibleSecondary(theme),
            ),
          );
          await tester.pumpAndSettle();
          final backdrop = theme.color.background.defaults.surface;

          for (final glyph in ['⌘', '⇧', 'P']) {
            final painted = _paintedCapRatio(tester, glyph, backdrop);
            expect(painted, greaterThanOrEqualTo(4.5), reason: '$painted');
          }
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        }
        handle.dispose();
      });
    }

    testWidgets('contrast in every theme: the on-color look passes text '
        'contrast on a dark surface in every bundled theme', (tester) async {
      final handle = tester.ensureSemantics();
      for (final theme in _bundledThemes) {
        await tester.pumpWidget(
          _pageHost(
            _widget(onColor: true),
            theme: theme,
            backdrop: _darkSurface,
          ),
        );
        await tester.pumpAndSettle();

        for (final glyph in ['⌘', '⇧', 'P']) {
          final painted = _paintedCapRatio(tester, glyph, _darkSurface(theme));
          expect(
            painted,
            greaterThanOrEqualTo(4.5),
            reason: '${theme.themeMode.name} $glyph: $painted',
          );
        }
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }
      handle.dispose();
    });

    testWidgets(
      "contrast in every theme: exception, the theme's brand.normal escape "
      'hatch makes the on-color glyph pass on the brand surface in every '
      'bundled theme',
      (tester) async {
        final handle = tester.ensureSemantics();
        for (final bundled in _bundledThemes) {
          final theme = _withAccessibleBrand(bundled);
          await tester.pumpWidget(
            _pageHost(_widget(onColor: true), theme: theme, backdrop: _brand),
          );
          await tester.pumpAndSettle();

          for (final glyph in ['⌘', '⇧', 'P']) {
            final painted = _paintedCapRatio(tester, glyph, _brand(theme));
            expect(
              painted,
              greaterThanOrEqualTo(4.5),
              reason: '${theme.themeMode.name} $glyph: $painted',
            );
          }
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        }
        handle.dispose();
      },
    );

    testWidgets('color-only meaning: a held key shows its cap moved down '
        'with no shadow under high contrast', (tester) async {
      await tester.pumpWidget(_highContrastHost(_widget(pressesOnKey: true)));
      final rest = _faceRect(tester, '⌘');
      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.pumpAndSettle();

      expect(_faceRect(tester, '⌘').top, rest.top + 2);
      expect(_fill(tester, '⌘').dropShadow, isEmpty);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    });

    testWidgets('theme look: the cap fill differs between the light and dark '
        'themes', (tester) async {
      await tester.pumpWidget(
        _pageHost(_widget(), theme: defaultThemeSet.light),
      );
      final light = _fill(tester, '⌘').color;
      await tester.pumpWidget(_pageHost(_widget(), theme: _darkTheme));
      await tester.pumpAndSettle();

      expect(_fill(tester, '⌘').color, isNot(light));
    });

    testWidgets('custom style: backgroundColor shows on the row box and its '
        'padding keeps the theme default', (tester) async {
      const fill = Color(0xFF123456);
      await tester.pumpWidget(
        themedHost(
          _widget(customStyle: const WidgetStyle(backgroundColor: fill)),
        ),
      );
      final row = find
          .ancestor(of: _cap('⌘'), matching: find.byType(DecoratedBox))
          .first;
      final box = tester.getRect(_subject);

      expect(
        (tester.widget<DecoratedBox>(row).decoration as StyleDecoration).color,
        fill,
      );
      expect(tester.getRect(_cap('⌘')).topLeft, box.topLeft);
      expect(tester.getRect(_cap('P')).right, box.right);
    });
  });

  group('StratumShortcutGroup custom width', () {
    for (final style in StratumShortcutStyle.values) {
      testWidgets('a ${style.name} row at custom height 20 with an instance '
          'min height 40 draws every cap at 40', (tester) async {
        await tester.pumpWidget(
          themedHost(
            _widget(
              style: style,
              customHeight: 20,
              customStyle: const WidgetStyle(minHeight: 40),
            ),
          ),
        );

        for (final glyph in ['⌘', '⇧', 'P']) {
          expect(tester.getSize(_cap(glyph)).height, 40, reason: glyph);
        }
      });
    }

    for (final (name, custom, lineCount) in [
      ('wider than its caps', 200.0, 1),
      ('narrower than its caps', 50.0, 2),
    ]) {
      testWidgets('a row $name draws that width with each line of caps '
          'centered, every cap at its own width, and the first key first', (
        tester,
      ) async {
        await tester.pumpWidget(themedHost(_widget()));
        final own = [
          for (final glyph in ['⌘', '⇧', 'P']) tester.getSize(_cap(glyph)),
        ];

        await tester.pumpWidget(themedHost(_widget(customWidth: custom)));
        await tester.pumpAndSettle();
        final row = tester.getRect(_subject);
        final caps = [
          for (final glyph in ['⌘', '⇧', 'P']) tester.getRect(_cap(glyph)),
        ];
        final lines = <List<Rect>>[];
        for (final cap in caps) {
          if (lines.isNotEmpty && lines.last.first.top == cap.top) {
            lines.last.add(cap);
          } else {
            lines.add([cap]);
          }
        }

        expect(tester.takeException(), isNull);
        expect(row.width, custom);
        expect([for (final cap in caps) cap.size], own);
        expect(lines, hasLength(lineCount));
        expect(caps[0].left, lessThan(caps[1].left));
        expect(caps[0].top, lessThanOrEqualTo(caps[2].top));
        for (final line in lines) {
          expect(
            line.first.left - row.left,
            moreOrLessEquals(row.right - line.last.right),
          );
        }
      });
    }

    testWidgets("the instance style's width beats customWidth on the row", (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          _widget(customWidth: 200, customStyle: const WidgetStyle(width: 120)),
        ),
      );

      expect(tester.getSize(_subject).width, 120);
    });

    for (final (name, type, group) in [
      ('the group', StratumShortcutGroup, _widget(customWidth: 200)),
      (
        'a subclass of the group',
        _HouseShortcutGroup,
        const _HouseShortcutGroup(customWidth: 200),
      ),
    ]) {
      testWidgets('the default style width of $name loses to customWidth', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(
            StratumComponentDefaults(
              styles: {type: const WidgetStyle(width: 150)},
              child: group,
            ),
          ),
        );

        expect(tester.getSize(find.byType(type)).width, 200);
      });
    }

    testWidgets('a group with no customWidth in a parent wider than its caps '
        'starts its caps at the start edge', (tester) async {
      await tester.pumpWidget(
        themedHost(SizedBox(width: 200, child: _widget())),
      );

      expect(tester.getSize(_subject).width, 200);
      expect(tester.getRect(_cap('⌘')).left, tester.getRect(_subject).left);
    });

    for (final (textScale, opening) in [
      (1.0, 'a row'),
      (2.0, 'text scale: at twice the text size a row'),
    ]) {
      testWidgets('$opening at custom width 12, narrower than one cap, draws '
          'as wide as its widest cap with no overflow and every cap at its '
          'own size, one per line', (tester) async {
        Widget scaled(Widget child) => MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
          child: themedHost(child),
        );
        await tester.pumpWidget(scaled(_widget(customHeight: 20)));
        final own = [
          for (final glyph in ['⌘', '⇧', 'P']) tester.getSize(_cap(glyph)),
        ];

        await tester.pumpWidget(
          scaled(_widget(customWidth: 12, customHeight: 20)),
        );
        await tester.pumpAndSettle();
        final caps = [
          for (final glyph in ['⌘', '⇧', 'P']) tester.getRect(_cap(glyph)),
        ];

        expect(tester.takeException(), isNull);
        expect([for (final cap in caps) cap.size], own);
        expect(
          tester.getSize(_subject).width,
          own.map((size) => size.width).reduce(math.max),
        );
        expect(caps[0].top, lessThan(caps[1].top));
        expect(caps[1].top, lessThan(caps[2].top));
      });
    }
  });

  group('StratumShortcutGroup metrics', () {
    testWidgets('metrics with another gap draws it between the caps while a '
        'sibling group keeps the step gap', (tester) async {
      // A mobile window, where the theme adds no window scale to text.
      tester.view
        ..physicalSize = const Size(400, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        themedHost(
          Column(
            children: [
              StratumShortcutGroup(
                key: const ValueKey('custom'),
                keys: _commandShiftP,
                metrics: StratumShortcutGroupMetrics.of(WidgetSize.medium)
                    .copyWith(gap: 11),
              ),
              const StratumShortcutGroup(
                key: ValueKey('plain'),
                keys: _commandShiftP,
              ),
            ],
          ),
        ),
      );

      double gapOf(String key, String first, String second) {
        Rect rect(String glyph) => tester.getRect(
          find.descendant(of: find.byKey(ValueKey(key)), matching: _cap(glyph)),
        );
        return rect(second).left - rect(first).right;
      }

      expect(gapOf('custom', '⌘', '⇧'), 11);
      expect(gapOf('plain', '⌘', '⇧'), _mediumGap);
    });

    testWidgets('shortcutMetrics with another glyph draws every one of the '
        'three caps with it, while a sibling group keeps the step glyph', (
      tester,
    ) async {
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
              StratumShortcutGroup(
                key: const ValueKey('custom'),
                keys: _commandShiftP,
                shortcutMetrics: base.copyWith(glyph: 20),
              ),
              const StratumShortcutGroup(
                key: ValueKey('plain'),
                keys: _commandShiftP,
              ),
            ],
          ),
        ),
      );

      List<double?> glyphSizes(String key) => [
        for (final text in tester.widgetList<Text>(
          find.descendant(
            of: find.byKey(ValueKey(key)),
            matching: find.byType(Text),
          ),
        ))
          text.style!.fontSize,
      ];
      expect(glyphSizes('custom'), [20, 20, 20]);
      expect(glyphSizes('plain'), [base.glyph, base.glyph, base.glyph]);
    });

    testWidgets('a custom height still sets every cap height over metrics', (
      tester,
    ) async {
      // A mobile window, where the theme adds no window scale to text.
      tester.view
        ..physicalSize = const Size(400, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        themedHost(
          _widget(
            customHeight: 40,
            shortcutMetrics: StratumShortcutMetrics.of(WidgetSize.medium)
                .copyWith(side: 30),
          ),
        ),
      );

      expect(tester.getSize(_cap('⌘')).height, 40);
    });

    testWidgets('shortcutMetrics with another side draws that face height on '
        'every cap', (tester) async {
      // A mobile window, where the theme adds no window scale to text.
      tester.view
        ..physicalSize = const Size(400, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        themedHost(
          _widget(
            shortcutMetrics: StratumShortcutMetrics.of(WidgetSize.medium)
                .copyWith(side: 30),
          ),
        ),
      );

      for (final glyph in ['⌘', '⇧', 'P']) {
        expect(_faceRect(tester, glyph).height, 30, reason: glyph);
      }
    });
  });
}
