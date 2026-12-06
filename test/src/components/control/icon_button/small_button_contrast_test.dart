import 'package:flutter_stratum_ui/src/components/control/button_look.dart';
import 'package:flutter_stratum_ui/src/src.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../common/fakes/fake_stratum_theme.dart';

const double _minimumRatio = 3;

/// The Owner-accepted pairs, each `<theme>/<style>` with its measured ratio
/// to two decimals; the pale rest glyph keeps its Figma color there.
const Map<String, double> _acceptedPairs = {};

/// The styles a small button draws its own pale rest glyph in.
const List<StratumButtonStyle> _styles = [
  StratumButtonStyle.ghost,
  StratumButtonStyle.outline,
  StratumButtonStyle.shaded,
];

double _luminanceRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final lighter = la > lb ? la : lb;
  final darker = la > lb ? lb : la;
  return (lighter + 0.05) / (darker + 0.05);
}

Future<StratumTheme> _themeOf(
  WidgetTester tester,
  StratumThemeData data,
) async {
  late StratumTheme read;
  await tester.pumpWidget(
    themedHost(
      Builder(
        builder: (context) {
          read = StratumTheme.of(context);
          return const SizedBox.shrink();
        },
      ),
      theme: data,
    ),
  );
  return read;
}

void main() {
  final themes = <String, StratumThemeData?>{
    'light': defaultThemeSet.light,
    'dark': defaultThemeSet.dark,
    'highContrastLight': defaultThemeSet.highContrastLight,
    'highContrastDark': defaultThemeSet.highContrastDark,
  };

  for (final entry in themes.entries) {
    testWidgets('the ${entry.key} small glyph is the icon tokens as they are', (
      tester,
    ) async {
      final data = entry.value;
      if (data == null) fail('The default theme ships no ${entry.key}.');
      final theme = await _themeOf(tester, data);
      final icon = theme.color.icon;
      for (final style in _styles) {
        final glyph = smallGlyphOf(style, theme);
        expect(glyph.rest, icon.defaults.secondary);
        expect(glyph.active, icon.defaults.primary);
      }
      final destructive = smallGlyphOf(StratumButtonStyle.destructive, theme);
      expect(destructive.rest, icon.color.negative);
      expect(destructive.active, icon.color.negative);
    });

    for (final style in _styles) {
      final pair = '${entry.key}/${style.name}';
      testWidgets(
        'the pale rest glyph on a $pair fill meets 3:1 unless the Owner '
        'accepted the pair',
        (tester) async {
          final data = entry.value;
          if (data == null) fail('The default theme ships no ${entry.key}.');
          final theme = await _themeOf(tester, data);
          final page = theme.color.background.defaults.normal;
          final idle = buttonLookOf(style, theme).fill;
          final fill = idle == null ? page : Color.alphaBlend(idle, page);
          final rest = smallGlyphOf(style, theme).rest;
          final ratio = _luminanceRatio(Color.alphaBlend(rest, fill), fill);
          printOnFailure('$pair ${ratio.toStringAsFixed(2)}');
          final accepted = _acceptedPairs[pair];
          if (accepted != null) {
            expect(ratio, closeTo(accepted, 0.005));
          } else {
            expect(ratio, greaterThanOrEqualTo(_minimumRatio));
          }
        },
      );
    }
  }
}
