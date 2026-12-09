import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumLoadingMore` constructor param, the `argsType` of its
/// stories.
class LoadingMoreKnobs {
  const LoadingMoreKnobs({
    this.colored = false,
    this.label,
    this.size,
    required this.customWidth,
    required this.customHeight,
    this.themeMode,
    required this.spinnerMetrics,
  });

  final bool colored;
  final String? label;
  final WidgetSize? size;
  final Preset<double> customWidth;
  final Preset<double> customHeight;
  final ThemeMode? themeMode;
  final Preset<StratumSpinnerMetrics> spinnerMetrics;
}

/// The `customHeight` presets of the loading more row: `None`, then 36, 44, 56,
/// 72 px, one under the smallest step, the rest between steps and above the
/// largest.
final loadingMoreCustomHeightPresets = customSizePresets(const [
  36.0,
  44.0,
  56.0,
  72.0,
]);

/// The `customWidth` presets of the loading more row: `None`, then 120, 240 px.
///
/// One is narrower than the default content, the rest wider.
final loadingMoreCustomWidthPresets = customSizePresets(const [120.0, 240.0]);
