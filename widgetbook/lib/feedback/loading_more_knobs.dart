import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumLoadingMore` constructor param, the `argsType` of its
/// stories.
class LoadingMoreKnobs {
  const LoadingMoreKnobs({
    this.size,
    required this.customHeight,
    required this.customWidth,
    this.themeMode,
    this.colored = false,
    this.label,
    required this.spinnerMetrics,
  });

  final WidgetSize? size;
  final Preset<double> customHeight;
  final Preset<double> customWidth;
  final ThemeMode? themeMode;
  final bool colored;
  final String? label;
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
