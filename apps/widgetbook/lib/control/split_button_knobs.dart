import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/progress_bar/stratum_progress_bar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/split_button/stratum_split_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/split_button/stratum_split_button_metrics.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumSplitButton` constructor param, the `argsType` of its
/// stories.
///
/// `onPressed` and `onMenuPressed` have no field: the story passes callbacks
/// that report `onPressed called` and `onMenuPressed called`.
class SplitButtonKnobs {
  const SplitButtonKnobs({
    this.label = 'Save changes',
    this.menuLabel = 'More save options',
    this.semanticLabel,
    required this.leadingIcon,
    required this.trailingIcon,
    required this.badgeText,
    required this.badgeIcon,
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

  final String label;
  final String menuLabel;
  final String? semanticLabel;
  final Preset<IconData> leadingIcon;
  final Preset<IconData> trailingIcon;
  final Preset<String> badgeText;
  final Preset<IconData> badgeIcon;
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
  final Preset<StratumSplitButtonCustomStyle> customStyle;
  final Preset<StratumSplitButtonMetrics> metrics;
  final Preset<StratumSpinnerMetrics> spinnerMetrics;
  final Preset<StratumProgressBarMetrics> progressBarMetrics;
}

/// `None`, which leaves a button on the step its size picks, then three models
/// built by `copyWith` on the medium step: a taller box, larger type, and a
/// wider caret part.
final splitButtonMetricsPresets = <Preset<StratumSplitButtonMetrics>>[
  const Preset.none(),
  Preset(
    'Taller',
    (context) =>
        StratumSplitButtonMetrics.of(WidgetSize.medium).copyWith(height: 56),
  ),
  Preset(
    'Larger type',
    (context) =>
        StratumSplitButtonMetrics.of(WidgetSize.medium)
            .copyWith(labelSize: FontSize.s18),
  ),
  Preset(
    'Wider caret part',
    (context) =>
        StratumSplitButtonMetrics.of(WidgetSize.medium)
            .copyWith(caretPadding: 16),
  ),
];

/// The `customWidth` presets of the a split button: `None`, then 280, 340, 420 px.
///
/// Each is wider than the content of the default label, so it never wraps it.
final splitButtonCustomWidthPresets = customSizePresets(const [
  280.0,
  340.0,
  420.0,
]);

/// The `customHeight` presets of the a split button: `None`, then 28, 36, 44, 52, 64 px.
///
/// One sits under the smallest step, one above the largest, and the rest
/// between steps.
final splitButtonCustomHeightPresets = customSizePresets(const [
  28.0,
  36.0,
  44.0,
  52.0,
  64.0,
]);
