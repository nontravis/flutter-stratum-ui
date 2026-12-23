import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

/// The WCAG contrast ratio of two opaque colors.
double contrastRatio(Color a, Color b) {
  final lighter = math.max(a.computeLuminance(), b.computeLuminance());
  final darker = math.min(a.computeLuminance(), b.computeLuminance());
  return (lighter + 0.05) / (darker + 0.05);
}

/// A text the chart paints and its contrast ratio over the page.
class PaintedText {
  const new(this.text, this.ratio);

  final String text;
  final double ratio;

  @override
  String toString() => '$text: $ratio';
}

/// Every text painted under [within], in paint order, with its contrast ratio
/// over [page]; a translucent text color blends over [page], and a text painted
/// in a color of [except] is left out.
List<PaintedText> paintedTextRatios(
  Color page, {
  required Finder within,
  Set<Color> except = const {},
}) {
  final texts = find.descendant(of: within, matching: find.byType(RichText));
  return [
    for (final element in texts.evaluate())
      if (!except.contains((element.widget as RichText).text.style!.color))
        PaintedText(
          (element.widget as RichText).text.toPlainText(),
          contrastRatio(
            Color.alphaBlend(
              (element.widget as RichText).text.style!.color!,
              page,
            ),
            page,
          ),
        ),
  ];
}

/// The painted text under [within] under the 4.5:1 WCAG ratio for small text.
List<PaintedText> lowContrastText(
  Color page, {
  required Finder within,
  Set<Color> except = const {},
}) => [
  for (final text in paintedTextRatios(page, within: within, except: except))
    if (text.ratio < 4.5) text,
];

/// The text colors a bundled [theme] draws under 4.5:1 as Figma does: light
/// secondary and tertiary, dark tertiary, none for high contrast.
Set<Color> listedTextGaps(StratumThemeData theme) {
  final text = theme.color.text.defaults;
  if (theme == defaultThemeSet.light) return {text.secondary, text.tertiary};
  if (theme == defaultThemeSet.dark) return {text.tertiary};
  return const {};
}

/// Expects each listed gap color of [theme] at the ratio the Figma file draws.
void expectListedTextGapRatios(StratumThemeData theme) {
  final text = theme.color.text.defaults;
  final page = theme.color.background.defaults.normal;
  final ratios = <Color, String>{
    if (theme == defaultThemeSet.light) ...{
      text.secondary: '3.98',
      text.tertiary: '1.83',
    },
    if (theme == defaultThemeSet.dark) text.tertiary: '2.25',
  };
  for (final MapEntry(:key, :value) in ratios.entries) {
    expect(
      contrastRatio(Color.alphaBlend(key, page), page).toStringAsFixed(2),
      value,
    );
  }
}
