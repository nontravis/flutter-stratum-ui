import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/model/checkbox/stratum_checkbox_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/checkbox/stratum_checkbox_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumCheckbox` constructor param, the `argsType` of its
/// stories.
///
/// `onChanged` has no field: the Playground keeps the value the user ticks
/// until a knob changes `value`, and reports `onChanged called`.
class CheckboxKnobs {
  const CheckboxKnobs({
    this.value = false,
    this.semanticLabel = 'Select Invoice 42',
    this.feedbackState,
    this.style = StratumFieldStyle.outline,
    this.size,
    required this.customSize,
    this.state = FullWidgetState.normal,
    this.disabled = false,
    this.themeMode,
    required this.customStyle,
    required this.metrics,
  });

  final bool? value;
  final String semanticLabel;
  final FeedbackState? feedbackState;
  final StratumFieldStyle style;
  final WidgetSize? size;
  final Preset<double> customSize;
  final FullWidgetState state;
  final bool disabled;
  final ThemeMode? themeMode;
  final Preset<StratumCheckboxCustomStyle> customStyle;
  final Preset<StratumCheckboxMetrics> metrics;
}

/// `None`, which leaves a box on the step its size picks, then one model built
/// by `copyWith` on the large step: a larger box with larger marks.
final checkboxMetricsPresets = <Preset<StratumCheckboxMetrics>>[
  const Preset.none(),
  Preset(
    'Larger box',
    (context) =>
        StratumCheckboxMetrics.of(WidgetSize.large)
            .copyWith(side: 28, markWidth: 16, markHeight: 12, mixedLength: 14),
  ),
];

/// The `customSize` presets of the checkbox: `None`, then 14, 24, and 32 px.
///
/// One sits between the small and medium steps, the others above the largest.
final checkboxCustomSizePresets = customSizePresets(const [14.0, 24.0, 32.0]);
