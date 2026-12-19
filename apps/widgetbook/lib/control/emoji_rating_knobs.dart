import 'package:flutter_stratum_ui/src/components/common/model/rating/stratum_emoji_rating_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/rating/stratum_rating_metrics.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumEmojiRating` constructor param, the `argsType` of its
/// stories.
///
/// `onChanged` has no field: `selectable` decides whether the story passes a
/// callback that keeps the picked face and reports `onChanged called`. A row
/// whose faces are under 24 px takes no input, so the story passes no callback
/// there and the row only shows.
class EmojiRatingKnobs {
  const EmojiRatingKnobs({
    this.score = 4,
    required this.semanticLabel,
    required this.itemLabels,
    this.size,
    required this.customSize,
    this.disabled = false,
    this.themeMode,
    required this.customStyle,
    required this.metrics,
    this.selectable = false,
  });

  final int score;
  final Preset<String> semanticLabel;
  final Preset<List<String>> itemLabels;
  final WidgetSize? size;
  final Preset<double> customSize;
  final bool disabled;
  final ThemeMode? themeMode;
  final Preset<StratumEmojiRatingCustomStyle> customStyle;
  final Preset<StratumRatingMetrics> metrics;
  final bool selectable;
}

/// The `customSize` presets of the emoji rating: `None`, then 20, 30, and
/// 56 px.
///
/// One sits under the 24 px that takes input, one between steps, and one above
/// the largest.
final emojiRatingCustomSizePresets = customSizePresets(const [
  20.0,
  30.0,
  56.0,
]);

/// `None`, which leaves the theme's colors, then a brand-colored picked face.
final emojiRatingCustomStylePresets = <Preset<StratumEmojiRatingCustomStyle>>[
  const Preset.none(),
  Preset(
    'Brand colors',
    (context) => StratumEmojiRatingCustomStyle(
      selectedFill: context.theme.color.icon.color.brand,
      selectedStroke: context.theme.color.border.color.brand,
      selectedParts: context.theme.transparent.white.p100,
    ),
  ),
];

/// `None`, which leaves a row on the step its size picks, then two models
/// built by `copyWith` on the medium step: wider gaps between faces, and a
/// larger box.
final emojiRatingMetricsPresets = <Preset<StratumRatingMetrics>>[
  const Preset.none(),
  Preset(
    'Wide gaps',
    (context) => StratumRatingMetrics.resolve(
      WidgetSize.medium,
      24,
    ).copyWith(symbolGap: 12),
  ),
  Preset(
    'Larger box',
    (context) =>
        StratumRatingMetrics.resolve(WidgetSize.medium, 24).copyWith(side: 32),
  ),
];
