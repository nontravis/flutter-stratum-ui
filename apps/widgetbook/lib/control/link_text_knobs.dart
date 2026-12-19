import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/model/link_text/stratum_link_text_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/link_text/stratum_link_text_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumLinkText` constructor param, the `argsType` of its
/// stories.
///
/// `onPressed` has no field: the story passes a callback that reports
/// `onPressed called`.
class LinkTextKnobs {
  const LinkTextKnobs({
    required this.text,
    this.isExternal = false,
    required this.externalLabel,
    required this.semanticLabel,
    this.underlined = true,
    this.size,
    required this.customWidth,
    required this.customHeight,
    this.state = FullWidgetState.normal,
    this.disabled = false,
    this.themeMode,
    required this.customStyle,
    required this.metrics,
  });

  final RequiredPreset<String> text;
  final bool isExternal;
  final Preset<String> externalLabel;
  final Preset<String> semanticLabel;
  final bool underlined;
  final WidgetSize? size;
  final Preset<double> customWidth;
  final Preset<double> customHeight;
  final FullWidgetState state;
  final bool disabled;
  final ThemeMode? themeMode;
  final Preset<StratumLinkTextStyle> customStyle;
  final Preset<StratumLinkTextMetrics> metrics;
}

/// The `customHeight` presets of the link: `None`, then 12, 19, 22, 32 px.
///
/// One sits under the small step's line, the rest between the steps and above
/// the larger one.
final linkTextCustomHeightPresets = customSizePresets(const [
  12.0,
  19.0,
  22.0,
  32.0,
]);

/// The `customWidth` presets of the link: `None`, then 24, 80, 160 px.
///
/// The first is narrower than most words, the next wraps them, the last holds
/// them on one line.
final linkTextCustomWidthPresets = customSizePresets(const [24.0, 80.0, 160.0]);

/// `None`, which leaves a link on the step its size picks, then two models
/// built by `copyWith` on the medium step: a larger icon, and larger words.
final linkTextMetricsPresets = <Preset<StratumLinkTextMetrics>>[
  const Preset.none(),
  Preset(
    'Larger icon',
    (context) =>
        StratumLinkTextMetrics.of(WidgetSize.medium).copyWith(iconSize: 24),
  ),
  Preset(
    'Larger words',
    (context) =>
        StratumLinkTextMetrics.of(WidgetSize.medium)
            .copyWith(textSize: FontSize.s18),
  ),
];
