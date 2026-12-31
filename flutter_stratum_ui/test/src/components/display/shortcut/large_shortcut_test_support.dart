import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import 'cap_glyph.dart';

// Shared by the large shortcut group and cap tests: the drawn cap
// measurements, the key lists, and the finders, hosts, and contrast helpers.

/// The drawn cap height, without its depth.
const capHeight = 48.0;

/// How far a cap sinks while its key is held.
const capDepth = 4.0;

/// The drawn minimum width of each modifier cap.
const shiftMinWidth = 104.0;
const controlMinWidth = 58.0;
const optionMinWidth = 58.0;
const commandMinWidth = 80.0;

/// The drawn side inset of a modifier cap.
const modifierInset = 8.0;

/// The drawn side inset of a character cap.
const characterInset = 20.0;

/// The drawn gap between caps, along a line and between wrapped lines.
const capGap = 8.0;

/// The drawn cap radius.
const capRadius = 10.0;

const commandShiftP = [
  StratumKey.command(),
  StratumKey.shift(),
  StratumKey.character('P'),
];

const modifierKeys = [
  StratumKey.shift(),
  StratumKey.control(),
  StratumKey.option(),
  StratumKey.command(),
];

/// [child] inline in a line of rich text under [textScale].
Widget inlineHost(Widget child, {double textScale = 1}) => MediaQuery(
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

bool isCapFill(Widget widget) =>
    widget is DecoratedBox &&
    widget.decoration is StyleDecoration &&
    (widget.decoration as StyleDecoration).gradient != null;

/// The face of the cap that shows [text]: its gradient-filled box.
Finder capFace(String text) => find
    .ancestor(of: capGlyph(text), matching: find.byWidgetPredicate(isCapFill))
    .first;

/// The border box of the cap that shows [text], painted over the fill.
Finder capBorderBox(String text) => find
    .ancestor(
      of: capGlyph(text),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is DecoratedBox &&
            widget.decoration is BoxDecoration &&
            (widget.decoration as BoxDecoration).border != null,
      ),
    )
    .first;

Rect capFaceRect(WidgetTester tester, String text) =>
    tester.getRect(capFace(text));

StyleDecoration capFill(WidgetTester tester, String text) =>
    tester.widget<DecoratedBox>(capFace(text)).decoration as StyleDecoration;

BoxDecoration capBorder(WidgetTester tester, String text) =>
    tester.widget<DecoratedBox>(capBorderBox(text)).decoration as BoxDecoration;

TextStyle capTextStyle(WidgetTester tester, String text) =>
    capGlyphStyle(tester, text);

/// A mobile window, where the theme adds no window scale to text.
void useMobileWindow(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(400, 800)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// [child] under the package default theme set in [mode].
Widget modeHost(Widget child, ThemeMode mode) => StratumThemeApplication(
  themes: defaultThemeSet,
  themeMode: mode,
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Center(child: child),
  ),
);

/// [child] under the app's default Tab and activation keys, in a focused
/// scope so the first Tab press reaches the keys.
Widget keyboardHost(Widget child) => themedHost(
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
Widget pageHost(Widget child, {required StratumThemeData theme}) => themedHost(
  ColoredBox(color: theme.color.background.defaults.surface, child: child),
  theme: theme,
);

/// [child] under the package default's high-contrast light theme.
Widget highContrastHost(Widget child) => StratumThemeApplication(
  themes: defaultThemeSet,
  themeMode: ThemeMode.light,
  highContrast: StratumHighContrastMode.on,
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Center(child: child),
  ),
);

double contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

/// The lowest ratio [text] paints over any stop of [fill].
double paintedRatio(Color text, List<Color> fill) => fill
    .map((stop) => contrastRatio(Color.alphaBlend(text, stop), stop))
    .reduce(math.min);

/// The lowest ratio the cap showing [text] paints over its gradient.
double paintedCapRatio(WidgetTester tester, String text) => paintedRatio(
  capTextStyle(tester, text).color!,
  capFill(tester, text).gradient!.colors,
);

StratumThemeData get darkTheme =>
    defaultThemeSet.dark ?? fail('the package default has a dark theme');

StratumThemeData get highContrastLightTheme =>
    defaultThemeSet.highContrastLight ??
    fail('the package default has a high-contrast light theme');

StratumThemeData get highContrastDarkTheme =>
    defaultThemeSet.highContrastDark ??
    fail('the package default has a high-contrast dark theme');

List<StratumThemeData> get bundledThemes => [
  defaultThemeSet.light,
  darkTheme,
  highContrastLightTheme,
  highContrastDarkTheme,
];
