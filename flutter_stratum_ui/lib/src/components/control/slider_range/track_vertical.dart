import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_slider_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_track_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_asserts.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_lengths.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_setup.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_track.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The name an assertion gives this component.
const String _kOwner = 'StratumTrackVertical';

/// A bare vertical slider track: a rail, its fill, and one handle, or two on a
/// range, to place inside a control of your own, such as a mixer channel.
///
/// Also called: Fader, Vertical Slider Rail.
///
/// It draws no label, helper text, boundary labels, or ticks, and keeps no
/// value: pass each value of `onChanged` back as [value], or as [startValue]
/// and [endValue] on a [StratumTrackVertical.range]. A drag, a tap on the
/// track, a key, and a screen reader's increase or decrease change a value,
/// calling `onChanged` and then `onChangeEnd`; a drag calls `onChangeEnd` once
/// on lift. With no `onChanged` the track only shows its values. A range's
/// handles stop against each other.
///
/// The app needs a `StratumApplication`, or a `HitOnlyRegion` of its own,
/// above the track: a debug build stops on an assertion without one, and a
/// release build gets no grown touch area.
///
/// The minimum is at the bottom. The track fills a height its parent fixes,
/// else it takes the track length of its metrics, 280 px by default, and
/// [customHeight] sets that length. [customWidth] sets the rail's thickness.
/// With no [metrics], the handles take the largest step whose thickness fits
/// it.
///
/// ## Use when
///
/// - Building a control that brings its own text, such as a mixer channel or
///   an equalizer band
/// - Fitting a slider into a dense layout with no room for a label
///
/// ## Don't use when
///
/// - Placing a slider in a form; use a slider with its label and scale
/// - Picking along a horizontal axis; use `StratumTrackHorizontal`
///
/// ## Accessibility
///
/// - Reads each handle as one slider named by [semanticLabel], with its value
///   text and actions to raise and lower it; a range adds "Minimum" or
///   "Maximum", in English or Thai, or [minimumName] and [maximumName]
/// - Holds one Tab stop per handle, the start one first; the arrows move it by
///   a step, or [keyStep], Page Up and Page Down by ten, and Home and End as
///   far as it may go; no arrow swaps under right-to-left text
/// - Reads [semanticValueText] for a value when given, and keeps a handle
///   hidden by [showHandleOnlyInUse] as a Tab stop and a slider
/// - Shows the focus border around a handle the keyboard moves, never after a
///   pointer press
/// - Takes a tap or a drag along the track, also in the platform's minimum
///   target around it, and across it on the whole of a larger handle
/// - Fades once while [disabled], with no input and no Tab stop
/// - Jumps to a new value, with no glide, when motion is reduced
/// - Asserts in a debug build with no [semanticLabel], on a scale with no room,
///   no finite numbers, or a [step] or [keyStep] of 0 or below, and on a range
///   that starts above its end
class StratumTrackVertical extends StratumStatelessWidget {
  /// A track with one handle at [value].
  const new({
    super.key,
    required double this.value,
    this.minimum = 0,
    this.maximum = 100,
    this.step,
    this.keyStep,
    this.colored = true,
    this.valueText,
    this.semanticValueText,
    this.showTooltip = false,
    this.showHandleOnlyInUse = false,
    this.semanticLabel,
    super.size,
    super.customWidth,
    super.customHeight,
    super.disabled,
    super.themeMode,
    this._onChanged,
    this._onChangeEnd,
    this.customStyle,
    this.metrics,
  }) : startValue = null,
       endValue = null,
       minimumName = null,
       maximumName = null,
       _end = value,
       _onRangeChanged = null,
       _onRangeChangeEnd = null;

  /// A range: a track with a handle at [startValue] and one at [endValue].
  const new range({
    super.key,
    required double this.startValue,
    required double this.endValue,
    this.minimum = 0,
    this.maximum = 100,
    this.step,
    this.keyStep,
    this.colored = true,
    this.valueText,
    this.semanticValueText,
    this.minimumName,
    this.maximumName,
    this.showTooltip = false,
    this.showHandleOnlyInUse = false,
    this.semanticLabel,
    super.size,
    super.customWidth,
    super.customHeight,
    super.disabled,
    super.themeMode,
    ValueChanged<RangeValues>? onChanged,
    ValueChanged<RangeValues>? onChangeEnd,
    this.customStyle,
    this.metrics,
  }) : value = null,
       _end = endValue,
       _onChanged = null,
       _onChangeEnd = null,
       _onRangeChanged = onChanged,
       _onRangeChangeEnd = onChangeEnd;

  // MARK: - Properties

  /// The held value of a one-value track; null on a range.
  final double? value;

  /// The held start value of a range; null on a one-value track.
  final double? startValue;

  /// The held end value of a range; null on a one-value track.
  final double? endValue;

  /// The lowest value of the scale.
  final double minimum;

  /// The highest value of the scale, above [minimum].
  final double maximum;

  /// The distance between two stops, above 0; null keeps the value
  /// continuous.
  final double? step;

  /// The move of one arrow key or screen reader action, above 0, with ten of
  /// them for Page Up and Page Down. It is clamped to the scale and never
  /// snapped to [step], which a drag and a tap keep to; null moves by [step].
  final double? keyStep;

  /// Whether the fill and handles take the brand color, else the neutral one.
  final bool colored;

  /// The text of a value, for the tooltip and the screen reader; null gives
  /// the number. An empty text opens no tooltip and reads as the number.
  final String Function(double value)? valueText;

  /// The words a screen reader reads for a value in place of [valueText], such
  /// as "25 seconds of 51 seconds" beside a tooltip of "0:25"; null or an empty
  /// text reads as [valueText] does.
  final String Function(double value)? semanticValueText;

  /// The word a screen reader adds to the start handle of a range; null gives
  /// the built-in minimum word.
  final String? minimumName;

  /// The word a screen reader adds to the end handle of a range; null gives
  /// the built-in maximum word.
  final String? maximumName;

  /// Whether a handle in use shows its value in a tooltip.
  final bool showTooltip;

  /// Whether the handles are invisible until a hover, the keyboard's focus, or
  /// a drag; a hidden handle keeps its Tab stop and screen reader node.
  final bool showHandleOnlyInUse;

  /// The name a screen reader reads. Required, since the track draws no text.
  final String? semanticLabel;

  /// This track's own colors, over the theme's; each null field keeps the
  /// themed color.
  final StratumTrackCustomStyle? customStyle;

  /// The lengths this track draws in place of its step's; null draws the step.
  /// [customWidth] still wins over the thickness, and [customHeight] or a
  /// height the parent fixes over the track length.
  final StratumSliderMetrics? metrics;

  /// The value of a one-value track, else the end value of a range.
  final double _end;

  final ValueChanged<double>? _onChanged;
  final ValueChanged<double>? _onChangeEnd;
  final ValueChanged<RangeValues>? _onRangeChanged;
  final ValueChanged<RangeValues>? _onRangeChangeEnd;

  // MARK: - Build

  @override
  Widget build(BuildContext context) {
    assertSliderKeyStep(owner: _kOwner, keyStep: keyStep);
    final start = startValue;
    final fit = resolveBoxSize(
      context,
      boxOf: StratumSliderMetrics.thicknessOf,
      steps: StratumSliderMetrics.steps,
    );
    final (:scale, metrics: drawn) = sliderSetupOf(
      owner: _kOwner,
      axis: Axis.vertical,
      minimum: minimum,
      maximum: maximum,
      step: step,
      start: start,
      end: _end,
      semanticLabel: semanticLabel,
      fit: fit,
      metrics: metrics,
      defaultSize: resolveDefaultSize(context),
    );
    return SliderTrack(
      axis: Axis.vertical,
      scale: scale,
      start: start,
      end: _end,
      lengths: sliderTrackLengths(drawn),
      look: sliderTrackLook(
        resolveTheme(context).color,
        colored: colored,
        rail: customStyle?.rail,
        fill: customStyle?.fill,
        handle: customStyle?.handle,
        handleRing: customStyle?.handleRing,
      ),
      length: fit.height,
      semanticLabel: semanticLabel ?? '',
      startWord: minimumName,
      endWord: maximumName,
      keyStep: keyStep,
      valueText: valueText,
      semanticValueText: semanticValueText,
      showTooltip: showTooltip,
      showHandleOnlyInUse: showHandleOnlyInUse,
      themeMode: themeMode,
      onChanged: sliderReportOf(_onChanged, _onRangeChanged),
      onChangeEnd: sliderReportOf(_onChangeEnd, _onRangeChangeEnd),
    );
  }
}
