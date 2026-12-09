import 'package:flutter_stratum_ui/src/components/common/model/rating/stratum_rating_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/rating/stratum_rating_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/rating/stratum_rating_style.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumRating` constructor param, the `argsType` of its
/// stories.
///
/// `onChanged` has no field: `selectable` decides whether the story passes a
/// callback that keeps the picked score and reports `onChanged called`. A row
/// whose symbol boxes are under 24 px high takes no input, so the story passes
/// no callback there and the row only shows.
class RatingKnobs {
  const RatingKnobs({
    this.score = 4,
    required this.label,
    required this.semanticLabel,
    required this.itemLabels,
    this.style = StratumRatingStyle.star,
    this.size,
    required this.customSize,
    this.disabled = false,
    this.themeMode,
    required this.customStyle,
    required this.metrics,
    this.selectable = false,
  });

  final int score;
  final Preset<String> label;
  final Preset<String> semanticLabel;
  final Preset<List<String>> itemLabels;
  final StratumRatingStyle style;
  final WidgetSize? size;
  final Preset<double> customSize;
  final bool disabled;
  final ThemeMode? themeMode;
  final Preset<StratumRatingCustomStyle> customStyle;
  final Preset<StratumRatingMetrics> metrics;
  final bool selectable;
}

/// The `customSize` presets of the rating: `None`, then 20, 30, and 56 px.
///
/// One sits under the 24 px that takes input, one between steps, and one above
/// the largest.
final ratingCustomSizePresets = customSizePresets(const [20.0, 30.0, 56.0]);

/// `None`, which leaves the theme's colors, then a brand-colored row.
final ratingCustomStylePresets = <Preset<StratumRatingCustomStyle>>[
  const Preset.none(),
  Preset(
    'Brand colors',
    (context) => StratumRatingCustomStyle(
      selectedFill: context.theme.color.icon.color.brand,
      selectedStroke: context.theme.color.border.color.brand,
      labelColor: context.theme.color.icon.color.brand,
    ),
  ),
];

/// `None`, which leaves a row on the step its size picks, then two models
/// built by `copyWith` on the medium step: roomier gaps, and a larger box.
final ratingMetricsPresets = <Preset<StratumRatingMetrics>>[
  const Preset.none(),
  Preset(
    'Roomy gaps',
    (context) => StratumRatingMetrics.resolve(
      WidgetSize.medium,
      24,
    ).copyWith(symbolGap: 8, labelGap: 16),
  ),
  Preset(
    'Larger box',
    (context) =>
        StratumRatingMetrics.resolve(WidgetSize.medium, 24).copyWith(side: 32),
  ),
];
