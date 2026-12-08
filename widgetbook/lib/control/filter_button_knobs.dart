import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumFilterButton` constructor param, the `argsType` of its
/// stories.
///
/// `onPressed` has no field: the story passes a callback that reports
/// `onPressed called`.
class FilterButtonKnobs {
  const FilterButtonKnobs({
    this.semanticLabel = 'Filters',
    this.count = 3,
    this.size,
    this.style = StratumButtonStyle.ghost,
    this.showLeadingSpace = true,
    this.showTrailingSpace = false,
    required this.customSize,
    this.state = FullWidgetState.normal,
    this.disabled = false,
    this.themeMode,
    required this.customStyle,
    required this.metrics,
  });

  final String semanticLabel;
  final int count;
  final WidgetSize? size;
  final StratumButtonStyle style;
  final bool showLeadingSpace;
  final bool showTrailingSpace;
  final Preset<double> customSize;
  final FullWidgetState state;
  final bool disabled;
  final ThemeMode? themeMode;
  final Preset<StratumIconButtonCustomStyle> customStyle;
  final Preset<StratumIconButtonMetrics> metrics;
}

/// `None`, which leaves a button on the step its size picks, then two models
/// built by `copyWith` on the medium step: a larger glyph with no padding, and
/// a wider box.
final filterButtonMetricsPresets = <Preset<StratumIconButtonMetrics>>[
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

/// `None`, then three own looks: a larger box and glyph, square corners, and
/// brand colors.
final filterButtonCustomStylePresets = <Preset<StratumIconButtonCustomStyle>>[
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

/// The `customSize` presets of the filter button: `None`, then 28, 36, 52,
/// 64 px, one under the medium side and the rest around and above it.
final filterButtonCustomSizePresets = customSizePresets(const [
  28.0,
  36.0,
  52.0,
  64.0,
]);
