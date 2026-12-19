import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/radio/stratum_radio_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/radio/stratum_radio_metrics.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumRadio` constructor param, the `argsType` of its
/// stories.
///
/// The radio reports a pick through the `RadioGroup` above it, so the story
/// wraps it in one that reports `onChanged called`. `selected` has no param:
/// it decides whether the group value equals `value` when the story starts, and
/// the Playground keeps the pick the user makes until a knob changes it.
class RadioKnobs {
  const RadioKnobs({
    this.value = 'express',
    this.semanticLabel = 'Express shipping',
    this.feedbackState,
    this.style = StratumFieldStyle.outline,
    this.size,
    required this.customSize,
    this.state = FullWidgetState.normal,
    this.disabled = false,
    this.themeMode,
    required this.customStyle,
    required this.metrics,
    this.selected = false,
  });

  final String value;
  final String semanticLabel;
  final FeedbackState? feedbackState;
  final StratumFieldStyle style;
  final WidgetSize? size;
  final Preset<double> customSize;
  final FullWidgetState state;
  final bool disabled;
  final ThemeMode? themeMode;
  final Preset<StratumRadioCustomStyle> customStyle;
  final Preset<StratumRadioMetrics> metrics;
  final bool selected;
}

/// `None`, which leaves a circle on the step its size picks, then one model
/// built by `copyWith` on the large step: a larger circle with a larger knob.
final radioMetricsPresets = <Preset<StratumRadioMetrics>>[
  const Preset.none(),
  Preset(
    'Larger circle',
    (context) =>
        StratumRadioMetrics.of(WidgetSize.large).copyWith(side: 28, knob: 12),
  ),
];

/// The `customSize` presets of the radio: `None`, then 14, 24, and 32 px.
///
/// One sits between the small and medium steps, the others above the largest.
final radioCustomSizePresets = customSizePresets(const [14.0, 24.0, 32.0]);
