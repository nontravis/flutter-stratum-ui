import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_slider_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_track_custom_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/preset.dart';

/// One field per `StratumTrackHorizontal` constructor param, the `argsType` of its
/// stories, then the helpers.
///
/// `onChanged` and `onChangeEnd` have no field: `selectable` decides whether
/// the story passes callbacks that keep the picked value and report each call.
/// `range` switches to the `.range` form, which reads `startValue`,
/// `endValue`, `minimumName`, and `maximumName` in place of `value`.
class TrackHorizontalKnobs {
  const TrackHorizontalKnobs({
    this.value = 50,
    this.minimum = 0,
    this.maximum = 100,
    this.step,
    this.keyStep,
    this.colored = true,
    required this.valueText,
    required this.semanticValueText,
    this.showTooltip = false,
    this.showHandleOnlyInUse = false,
    required this.semanticLabel,
    this.size,
    required this.customWidth,
    required this.customHeight,
    this.disabled = false,
    this.themeMode,
    required this.customStyle,
    required this.metrics,
    this.selectable = true,
    this.range = false,
    this.startValue = 25,
    this.endValue = 75,
    required this.minimumName,
    required this.maximumName,
  });

  final double value;
  final double minimum;
  final double maximum;
  final double? step;
  final double? keyStep;
  final bool colored;
  final Preset<String Function(double value)> valueText;
  final Preset<String Function(double value)> semanticValueText;
  final bool showTooltip;
  final bool showHandleOnlyInUse;
  final Preset<String> semanticLabel;
  final WidgetSize? size;
  final Preset<double> customWidth;
  final Preset<double> customHeight;
  final bool disabled;
  final ThemeMode? themeMode;
  final Preset<StratumTrackCustomStyle> customStyle;
  final Preset<StratumSliderMetrics> metrics;
  final bool selectable;
  final bool range;
  final double startValue;
  final double endValue;
  final Preset<String> minimumName;
  final Preset<String> maximumName;
}
