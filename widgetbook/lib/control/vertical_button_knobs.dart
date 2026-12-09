import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/progress_bar/stratum_progress_bar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/vertical_button/stratum_vertical_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/vertical_button/stratum_vertical_button_metrics.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumVerticalButton` constructor param, the `argsType` of
/// its stories.
///
/// `onPressed` has no field: the story passes a callback that reports
/// `onPressed called`.
class VerticalButtonKnobs {
  const VerticalButtonKnobs({
    required this.icon,
    this.label = 'Members',
    this.semanticLabel,
    required this.loadingLabel,
    this.progress,
    this.style = StratumButtonStyle.filledBrand,
    this.size,
    required this.customWidth,
    required this.customHeight,
    this.state = FullWidgetState.normal,
    this.disabled = false,
    this.loading = false,
    this.themeMode,
    required this.customStyle,
    required this.metrics,
    required this.spinnerMetrics,
    required this.progressBarMetrics,
  });

  final RequiredPreset<IconData> icon;
  final String label;
  final String? semanticLabel;
  final Preset<String> loadingLabel;
  final double? progress;
  final StratumButtonStyle style;
  final WidgetSize? size;
  final Preset<double> customWidth;
  final Preset<double> customHeight;
  final FullWidgetState state;
  final bool disabled;
  final bool loading;
  final ThemeMode? themeMode;
  final Preset<StratumVerticalButtonCustomStyle> customStyle;
  final Preset<StratumVerticalButtonMetrics> metrics;
  final Preset<StratumSpinnerMetrics> spinnerMetrics;
  final Preset<StratumProgressBarMetrics> progressBarMetrics;
}

/// `None`, which leaves a button on the step its size picks, then three models
/// built by `copyWith` on the medium step: a taller box, larger type, and
/// wider padding.
final verticalButtonMetricsPresets = <Preset<StratumVerticalButtonMetrics>>[
  const Preset.none(),
  Preset(
    'Taller',
    (context) =>
        StratumVerticalButtonMetrics.of(WidgetSize.medium).copyWith(height: 72),
  ),
  Preset(
    'Larger type',
    (context) =>
        StratumVerticalButtonMetrics.of(WidgetSize.medium)
            .copyWith(labelSize: FontSize.s18),
  ),
  Preset(
    'Wider padding',
    (context) =>
        StratumVerticalButtonMetrics.of(WidgetSize.medium)
            .copyWith(horizontalPadding: 28),
  ),
];

/// The `customWidth` presets of the a vertical button: `None`, then 96, 160, 240 px.
///
/// Each is wider than the content of the default label, so it never wraps it.
final verticalButtonCustomWidthPresets = customSizePresets(const [
  96.0,
  160.0,
  240.0,
]);

/// The `customHeight` presets of the a vertical button: `None`, then 40, 52, 62, 80 px.
///
/// One sits under the smallest step, one above the largest, and the rest
/// between steps.
final verticalButtonCustomHeightPresets = customSizePresets(const [
  40.0,
  52.0,
  62.0,
  80.0,
]);
