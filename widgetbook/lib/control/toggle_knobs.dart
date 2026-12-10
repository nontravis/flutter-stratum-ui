import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toggle/stratum_toggle_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toggle/stratum_toggle_metrics.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumToggle` constructor param, the `argsType` of its
/// stories.
///
/// `onChanged` has no field: the Playground keeps the value the user switches
/// to until a knob changes `value`, and reports `onChanged called`.
class ToggleKnobs {
  const ToggleKnobs({
    this.value = false,
    this.semanticLabel = 'Dark mode',
    required this.mixedLabel,
    required this.loadingLabel,
    this.feedbackState,
    this.style = StratumFieldStyle.outline,
    this.size,
    required this.customWidth,
    required this.customHeight,
    this.state = FullWidgetState.normal,
    this.disabled = false,
    this.loading = false,
    this.themeMode,
    required this.customStyle,
    required this.metrics,
  });

  final bool? value;
  final String semanticLabel;
  final Preset<String> mixedLabel;
  final Preset<String> loadingLabel;
  final FeedbackState? feedbackState;
  final StratumFieldStyle style;
  final WidgetSize? size;
  final Preset<double> customWidth;
  final Preset<double> customHeight;
  final FullWidgetState state;
  final bool disabled;
  final bool loading;
  final ThemeMode? themeMode;
  final Preset<StratumToggleCustomStyle> customStyle;
  final Preset<StratumToggleMetrics> metrics;
}

/// `None`, which leaves a toggle on the step its size picks, then one model
/// built by `copyWith` on the medium step: a longer, taller track.
final toggleMetricsPresets = <Preset<StratumToggleMetrics>>[
  const Preset.none(),
  Preset(
    'Longer track',
    (context) =>
        StratumToggleMetrics.of(WidgetSize.medium)
            .copyWith(width: 56, height: 28),
  ),
];

/// The `customWidth` presets of the toggle: `None`, then 32, 48, and 64 px.
final toggleCustomWidthPresets = customSizePresets(const [32.0, 48.0, 64.0]);

/// The `customHeight` presets of the toggle: `None`, then 16, 24, and 32 px.
final toggleCustomHeightPresets = customSizePresets(const [16.0, 24.0, 32.0]);
