import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumBackButton` constructor param, the `argsType` of its
/// stories.
///
/// `onPressed` has no field: the story passes a callback that reports
/// `onPressed called`.
class BackButtonKnobs {
  const BackButtonKnobs({
    this.semanticLabel = 'Back to cart',
    required this.previousTitle,
    this.style = StratumButtonStyle.ghost,
    required this.customSize,
    this.state = FullWidgetState.normal,
    this.disabled = false,
    this.themeMode,
    required this.customStyle,
    required this.metrics,
    required this.titleCustomStyle,
    required this.titleMetrics,
  });

  final String semanticLabel;
  final Preset<String> previousTitle;
  final StratumButtonStyle style;
  final Preset<double> customSize;
  final FullWidgetState state;
  final bool disabled;
  final ThemeMode? themeMode;
  final Preset<StratumIconButtonCustomStyle> customStyle;
  final Preset<StratumIconButtonMetrics> metrics;
  final Preset<StratumButtonCustomStyle> titleCustomStyle;
  final Preset<StratumButtonMetrics> titleMetrics;
}

/// `None`, which draws the arrow alone, then a short title and a long one
/// that wraps; the title shows on a tablet window and wider.
final backButtonTitlePresets = <Preset<String>>[
  const Preset.none(),
  Preset('Cart', (context) => 'Cart'),
  Preset(
    'Long title',
    (context) =>
        'Your shopping cart with every saved item and the delivery '
        'notes you wrote',
  ),
];

/// `None`, which leaves the arrow-alone layout at its medium step, then two
/// models built by `copyWith` on the medium step: a larger glyph with no
/// padding, and a wider box.
final backButtonMetricsPresets = <Preset<StratumIconButtonMetrics>>[
  const Preset.none(),
  Preset(
    'Larger glyph',
    (context) =>
        StratumIconButtonMetrics.of(WidgetSize.medium)
            .copyWith(glyphSide: 28, padding: 6),
  ),
  Preset(
    'Wider box',
    (context) =>
        StratumIconButtonMetrics.of(WidgetSize.medium).copyWith(side: 56),
  ),
];

/// `None`, then three own looks of the arrow-alone layout: a larger box and
/// glyph, square corners, and brand colors.
final backButtonCustomStylePresets = <Preset<StratumIconButtonCustomStyle>>[
  const Preset.none(),
  Preset(
    'Larger',
    (context) => const StratumIconButtonCustomStyle(side: 64, glyphSide: 32),
  ),
  Preset(
    'Square corners',
    (context) =>
        const StratumIconButtonCustomStyle(borderRadius: BorderRadius.zero),
  ),
  Preset(
    'Brand colors',
    (context) => StratumIconButtonCustomStyle(
      background: context.theme.color.background.subtle.brand,
      foreground: context.theme.color.icon.color.brand,
      borderColor: context.theme.color.border.color.brand,
    ),
  ),
];

/// `None`, which leaves the arrow-and-title layout at its medium step, then
/// two models built by `copyWith` on the medium step: a wider label gap and a
/// taller box.
final backButtonTitleMetricsPresets = <Preset<StratumButtonMetrics>>[
  const Preset.none(),
  Preset(
    'Wider label gap',
    (context) =>
        StratumButtonMetrics.of(WidgetSize.medium).copyWith(labelPadding: 10),
  ),
  Preset(
    'Taller box',
    (context) =>
        StratumButtonMetrics.of(WidgetSize.medium).copyWith(height: 52),
  ),
];

/// `None`, then three own looks of the arrow-and-title layout: a taller box,
/// square corners, and brand colors.
final backButtonTitleCustomStylePresets = <Preset<StratumButtonCustomStyle>>[
  const Preset.none(),
  Preset('Taller', (context) => const StratumButtonCustomStyle(height: 56)),
  Preset(
    'Square corners',
    (context) =>
        const StratumButtonCustomStyle(borderRadius: BorderRadius.zero),
  ),
  Preset(
    'Brand colors',
    (context) => StratumButtonCustomStyle(
      background: context.theme.color.background.subtle.brand,
      foreground: context.theme.color.icon.color.brand,
      borderColor: context.theme.color.border.color.brand,
    ),
  ),
];

/// The `customSize` presets of the back button: `None`, then 28, 36, 52, 64
/// px; the side of the arrow-alone layout and the height of the other.
final backButtonCustomSizePresets = customSizePresets(const [
  28.0,
  36.0,
  52.0,
  64.0,
]);
