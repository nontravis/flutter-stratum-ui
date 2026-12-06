import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumFile` constructor param, the `argsType` of its
/// stories.
///
/// `onPressed` has no field: the story passes a callback that reports
/// `onPressed called`.
class FileKnobs {
  const FileKnobs({
    required this.name,
    this.loading = false,
    required this.loadingLabel,
    required this.details,
    this.kind,
    required this.kindLabel,
    required this.semanticsLabel,
    this.style = StratumFileStyle.outline,
    this.size,
    required this.customSize,
    required this.metrics,
    required this.customStyle,
  });

  final RequiredPreset<String> name;
  final bool loading;
  final Preset<String> loadingLabel;
  final Preset<String> details;
  final StratumFileKind? kind;
  final Preset<String> kindLabel;
  final Preset<String> semanticsLabel;
  final StratumFileStyle style;
  final WidgetSize? size;
  final Preset<double> customSize;
  final Preset<StratumFileMetrics> metrics;
  final Preset<WidgetStyle> customStyle;
}

/// `None`, which leaves a file on the Figma step of its size, then a wider
/// tile and a larger glyph.
final fileMetricsPresets = <Preset<StratumFileMetrics>>[
  const Preset.none(),
  Preset(
    'Wide mark',
    (context) =>
        StratumFileMetrics.of(WidgetSize.large)
            .copyWith(markWidth: 48, markHeight: 60),
  ),
  Preset(
    'Large glyph',
    (context) =>
        StratumFileMetrics.of(WidgetSize.small)
            .copyWith(markWidth: 28, markHeight: 28),
  ),
];

/// The `customSize` presets of the file page: `None`, then 12, 30, 56 px.
///
/// One sits under the large step, one between steps, and one above the
/// largest.
final fileCustomSizePresets = customSizePresets(const [12.0, 30.0, 56.0]);
