import 'package:flutter_stratum_ui/src/components/common/model/file/stratum_file_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/file/stratum_file_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/file/stratum_file_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';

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
    required this.loadingLabel,
    required this.details,
    this.kind,
    required this.kindLabel,
    required this.semanticsLabel,
    this.style = StratumFileStyle.outline,
    this.size,
    required this.customHeight,
    this.loading = false,
    required this.customStyle,
    required this.metrics,
  });

  final RequiredPreset<String> name;
  final Preset<String> loadingLabel;
  final Preset<String> details;
  final StratumFileKind? kind;
  final Preset<String> kindLabel;
  final Preset<String> semanticsLabel;
  final StratumFileStyle style;
  final WidgetSize? size;
  final Preset<double> customHeight;
  final bool loading;
  final Preset<WidgetStyle> customStyle;
  final Preset<StratumFileMetrics> metrics;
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

/// The `customHeight` presets of the file page: `None`, then 12, 30, 56 px.
///
/// One sits under the large step, one between steps, and one above the
/// largest.
final fileCustomHeightPresets = customSizePresets(const [12.0, 30.0, 56.0]);
