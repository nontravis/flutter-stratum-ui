import 'dart:math' as math;

import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_social_brand.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_wallet_brand.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../common/fakes/fake_stratum_theme.dart';

/// The WCAG ratio a label pair meets.
const _labelRatio = 4.5;

/// The WCAG ratio a mark pair meets.
const _markRatio = 3.0;

/// The pairs under their ratio whose colors Figma draws: the Figma look, each
/// with its measured ratio to two decimals.
const _figmaLook = <String, double>{
  'filled/Facebook/label': 4.23,
  'filled/LINE/label': 2.38,
  'filled/LINE/mark': 2.38,
  'filled/MetaMask/label': 2.37,
  'filled/MetaMask/mark': 2.37,
  'filled/WalletConnect/label': 3.02,
  'light/outline/Microsoft/mark': 1.72,
  'light/outline/LINE/mark': 2.38,
  'light/shaded/Microsoft/mark': 1.58,
  'light/shaded/LINE/mark': 2.18,
  'dark/shaded/Coinbase Wallet/mark': 2.33,
  'dark/shaded/WalletConnect/mark': 2.78,
  'highContrastLight/outline/Microsoft/mark': 1.72,
  'highContrastLight/outline/LINE/mark': 2.38,
  'highContrastLight/shaded/Microsoft/mark': 1.58,
  'highContrastLight/shaded/LINE/mark': 2.18,
  'highContrastDark/shaded/Coinbase Wallet/mark': 2.33,
  'highContrastDark/shaded/WalletConnect/mark': 2.78,
};

/// One measured pair: its id, the ratio it must meet, and what it measures.
typedef _Pair = ({String id, double needs, double ratio});

/// The main color of each fixed mark on the outline and shaded styles: the
/// largest shape of the Figma artwork, the Google gradient taking its blue,
/// and a mark of equal shapes listing each.
///
/// Copied by hand from the shipped artwork files under `tools/icons/artwork/`;
/// a mark whose color changes there needs its entry here updated.
const _fixedMarkColors = <String, List<Color>>{
  'Google': [Color(0xFF4285F4)],
  'Facebook': [Color(0xFF1877F2)],
  'Microsoft': [
    Color(0xFFF25022),
    Color(0xFF7FBA00),
    Color(0xFF00A4EF),
    Color(0xFFFFB900),
  ],
  'LINE': [Color(0xFF00C300)],
  'MetaMask': [Color(0xFFFA4B00)],
  'Coinbase Wallet': [Color(0xFF0052FF)],
  'WalletConnect': [Color(0xFF0666FF)],
};

/// The brands whose outline and shaded mark follows the foreground, which
/// the theme's icon color paints.
const _tokenBoundMarks = {'Apple', 'GitHub', 'X', 'Ledger'};

/// The WCAG contrast ratio of [a] and [b], both opaque.
double _ratio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

/// [top] laid over [under].
Color _over(Color top, Color under) => Color.alphaBlend(top, under);

/// The label and mark pairs of a filled button of brand [name] under [id],
/// the mark painting in [markForeground] when given, else in [foreground].
List<_Pair> _filledPairs(
  String id,
  String name,
  Color background,
  Color foreground, {
  Color? markForeground,
}) {
  final markColor = name == 'Google'
      ? _fixedMarkColors[name]!.single
      : markForeground ?? foreground;
  return [
    (
      id: '$id/label',
      needs: _labelRatio,
      ratio: _ratio(_over(foreground, background), background),
    ),
    (
      id: '$id/mark',
      needs: _markRatio,
      ratio: _ratio(_over(markColor, background), background),
    ),
  ];
}

/// Every pair of the four themes and the brands' own filled colors.
List<_Pair> _measure() {
  final themes = <String, StratumThemeData?>{
    'light': defaultThemeSet.light,
    'dark': defaultThemeSet.dark,
    'highContrastLight': defaultThemeSet.highContrastLight,
    'highContrastDark': defaultThemeSet.highContrastDark,
  };
  final brands = <(String, Color?, Color?, bool)>[
    for (final b in [
      StratumSocialBrand.google,
      StratumSocialBrand.x,
      StratumSocialBrand.facebook,
      StratumSocialBrand.apple,
      StratumSocialBrand.gitHub,
      StratumSocialBrand.microsoft,
      StratumSocialBrand.line,
    ])
      (b.name, b.filledBackground, b.filledForeground, true),
    for (final b in [
      StratumWalletBrand.metaMask,
      StratumWalletBrand.coinbaseWallet,
      StratumWalletBrand.ledger,
      StratumWalletBrand.walletConnect,
    ])
      (b.name, b.filledBackground, b.filledForeground, false),
  ];
  final pairs = <_Pair>[];
  for (final (name, background, foreground, _) in brands) {
    if (background == null || foreground == null) continue;
    pairs.addAll(_filledPairs('filled/$name', name, background, foreground));
  }
  for (final MapEntry(key: themeName, value: theme) in themes.entries) {
    if (theme == null) fail('the default theme ships no $themeName data');
    final color = theme.color;
    final page = color.background.defaults.normal;
    for (final (name, background, foreground, _) in brands) {
      if (background != null && foreground != null) continue;
      pairs.addAll(
        _filledPairs(
          '$themeName/filled/$name',
          name,
          background ?? color.button.filled.normal,
          foreground ?? color.text.defaults.primaryInverse,
          markForeground: foreground ?? color.icon.defaults.primaryInverse,
        ),
      );
    }
    final fills = {
      'outline': _over(color.background.control.input, page),
      'shaded': _over(color.button.shaded.normal, page),
    };
    for (final MapEntry(key: style, value: fill) in fills.entries) {
      final label = _over(color.text.defaults.primary, fill);
      for (final (name, _, _, _) in brands) {
        pairs.add((
          id: '$themeName/$style/$name/label',
          needs: _labelRatio,
          ratio: _ratio(label, fill),
        ));
        final marks = _tokenBoundMarks.contains(name)
            ? [color.icon.defaults.primary]
            : _fixedMarkColors[name]!;
        pairs.add((
          id: '$themeName/$style/$name/mark',
          needs: _markRatio,
          ratio: marks
              .map((mark) => _ratio(_over(mark, fill), fill))
              .reduce(math.min),
        ));
      }
    }
  }
  return pairs;
}

void main() {
  final pairs = _measure();

  test('each label pair meets its ratio and each mark pair its, but a Figma '
      'look', () {
    expect(pairs.map((pair) => pair.id).toSet(), hasLength(pairs.length));
    for (final pair in pairs) {
      debugPrint('contrast ${pair.id} ${pair.ratio.toStringAsFixed(2)}');
    }
    final short = [
      for (final pair in pairs)
        if (pair.ratio < pair.needs && !_figmaLook.containsKey(pair.id))
          '${pair.id} ${pair.ratio.toStringAsFixed(2)} < ${pair.needs}',
    ];

    expect(short.join('\n'), isEmpty);
  });

  test('each recorded Figma look still measures its recorded ratio', () {
    final measured = {for (final pair in pairs) pair.id: pair};
    for (final MapEntry(key: id, value: recorded) in _figmaLook.entries) {
      final pair = measured[id];
      expect(pair, isNotNull, reason: 'no pair $id');
      expect(pair!.ratio, lessThan(pair.needs), reason: '$id meets its ratio');
      expect(pair.ratio, closeTo(recorded, 0.006), reason: id);
    }
  });
}
