import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_variant.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge_close_button/stratum_badge_close_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chip_style/stratum_chip_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';
import '../kit/slot_preset.dart';

/// One field per `StratumBadge` constructor param, the `argsType` of its
/// stories.
///
/// `onRemove` has no field: `removable` decides whether the story passes a
/// callback that reports `onRemove called`.
class BadgeKnobs {
  const BadgeKnobs({
    required this.label,
    this.icon = SlotPreset.none,
    this.maxLines,
    required this.removeLabel,
    this.variant = StratumBadgeVariant.filled,
    this.color = StratumBadgeColor.brand,
    this.size,
    required this.customWidth,
    required this.customHeight,
    this.disabled = false,
    required this.customStyle,
    required this.metrics,
    required this.closeButtonMetrics,
    this.removable = false,
  });

  final RequiredPreset<String> label;
  final SlotPreset icon;
  final int? maxLines;
  final Preset<String> removeLabel;
  final StratumBadgeVariant variant;
  final StratumBadgeColor color;
  final WidgetSize? size;
  final Preset<double> customWidth;
  final Preset<double> customHeight;
  final bool disabled;
  final Preset<StratumChipStyle> customStyle;
  final Preset<StratumBadgeMetrics> metrics;
  final Preset<StratumBadgeCloseButtonMetrics> closeButtonMetrics;
  final bool removable;
}

/// The `customHeight` presets of the badge: `None`, then 14, 18, 22, 32 px.
///
/// One sits under the smallest step, the rest between steps and above the
/// largest.
final badgeCustomHeightPresets = customSizePresets(const [
  14.0,
  18.0,
  22.0,
  32.0,
]);

/// The `customWidth` presets of the badge: `None`, then 40, 72, 120 px.
///
/// One is narrower than the default content, the rest wider.
final badgeCustomWidthPresets = customSizePresets(const [40.0, 72.0, 120.0]);

/// `None`, which leaves a badge on the Figma step of its size, then the
/// small step's lengths, and the medium step with wider label padding.
final badgeMetricsPresets = <Preset<StratumBadgeMetrics>>[
  const Preset.none(),
  Preset('Small step', (context) => StratumBadgeMetrics.of(WidgetSize.small)),
  Preset(
    'Wide padding',
    (context) =>
        StratumBadgeMetrics.of(WidgetSize.medium)
            .copyWith(labelPadding: 8, ghostIconSpace: 8),
  ),
];

/// `None`, which leaves the close button on its Figma step, then a larger
/// glyph, and a 28 px box whose tap area grows with it.
final badgeCloseButtonMetricsPresets = <Preset<StratumBadgeCloseButtonMetrics>>[
  const Preset.none(),
  Preset(
    'Large glyph',
    (context) =>
        StratumBadgeCloseButtonMetrics.of(WidgetSize.medium)
            .copyWith(glyph: 10),
  ),
  Preset(
    'Wide box',
    (context) =>
        StratumBadgeCloseButtonMetrics.of(WidgetSize.medium).copyWith(box: 28),
  ),
];
