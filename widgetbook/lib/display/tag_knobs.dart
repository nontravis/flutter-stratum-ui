import 'package:flutter_stratum_ui/src/components/common/model/badge_close_button/stratum_badge_close_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chip_style/stratum_chip_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tag/stratum_tag_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tag/stratum_tag_variant.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';
import '../kit/slot_preset.dart';

/// One field per `StratumTag` constructor param, the `argsType` of its
/// stories.
///
/// `onRemove` has no field: `removable` decides whether the story passes a
/// callback that reports `onRemove called`.
class TagKnobs {
  const TagKnobs({
    required this.label,
    this.icon = SlotPreset.none,
    this.avatar = SlotPreset.none,
    this.maxLines,
    required this.removeLabel,
    this.variant = StratumTagVariant.shaded,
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

  /// A `StratumSlot` placeholder stands in for the caller's avatar.
  final SlotPreset avatar;
  final int? maxLines;
  final Preset<String> removeLabel;
  final StratumTagVariant variant;
  final WidgetSize? size;

  final Preset<double> customWidth;
  final Preset<double> customHeight;
  final bool disabled;
  final Preset<StratumChipStyle> customStyle;
  final Preset<StratumTagMetrics> metrics;
  final Preset<StratumBadgeCloseButtonMetrics> closeButtonMetrics;
  final bool removable;
}

/// The `customHeight` presets of the tag: `None`, then 14, 20, 28, 40 px.
///
/// One sits under the smallest step, the rest between steps and above the
/// largest.
final tagCustomHeightPresets = customSizePresets(const [
  14.0,
  20.0,
  28.0,
  40.0,
]);

/// The `customWidth` presets of the tag: `None`, then 40, 72, 120 px.
///
/// One is narrower than the default content, the rest wider.
final tagCustomWidthPresets = customSizePresets(const [40.0, 72.0, 120.0]);

/// `None`, which leaves a tag on the Figma step of its size, then the small
/// step's lengths, and the medium step with wider padding.
final tagMetricsPresets = <Preset<StratumTagMetrics>>[
  const Preset.none(),
  Preset('Small step', (context) => StratumTagMetrics.of(WidgetSize.small)),
  Preset(
    'Wide padding',
    (context) =>
        StratumTagMetrics.of(WidgetSize.medium)
            .copyWith(labelPaddingStart: 10, labelPaddingEnd: 10),
  ),
];

/// `None`, which leaves the close glyph on its Figma step, then a larger
/// glyph. No preset sets `box`: a tag draws its own `closeBox`.
final tagCloseButtonMetricsPresets = <Preset<StratumBadgeCloseButtonMetrics>>[
  const Preset.none(),
  Preset(
    'Large glyph',
    (context) =>
        StratumBadgeCloseButtonMetrics.of(WidgetSize.medium)
            .copyWith(glyph: 10),
  ),
];
