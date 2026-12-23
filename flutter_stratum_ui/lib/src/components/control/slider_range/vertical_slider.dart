import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_slider_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_slider_min_max_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_vertical_slider_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_asserts.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_frame.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_lengths.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_marks.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_scale.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_track.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The name an assertion gives this component.
const String _kOwner = 'StratumVerticalSlider';

/// The height of a slider with no custom height and no height from its parent,
/// its boundary labels included.
const double _kDefaultHeight = 280;

/// A vertical slider with boundary labels and ticks, for one value, or two on a
/// range.
///
/// Also called: Fader, Range Slider.
///
/// The minimum is at the bottom. It keeps no value: pass each value of
/// `onChanged` back as [value], or as [startValue] and [endValue] on a
/// [StratumVerticalSlider.range]. A drag, a tap on the track, a key, and a
/// screen reader's increase or decrease change a value, calling `onChanged`
/// and then `onChangeEnd`; a drag calls `onChangeEnd` once on lift. With no
/// `onChanged` the slider only shows its values. A range's handles stop
/// against each other.
///
/// The app needs a `StratumApplication`, or a `HitOnlyRegion` of its own,
/// above the slider: a debug build stops on an assertion without one, and a
/// release build gets no grown touch area.
///
/// The slider fills a height its parent fixes, else it is 280 px high with its
/// labels; [customHeight] is the most the track alone takes, and less room
/// makes it shorter. [customWidth]
/// sets the rail's thickness, and the handles and texts take the largest step
/// whose thickness fits it. The ticks stand past the trailing side, outside
/// the width the slider takes.
///
/// ## Use when
///
/// - The value maps to a control that goes up and down, such as a mixer channel
///   or a thermostat
/// - The space is taller than it is wide
///
/// ## Don't use when
///
/// - The slider needs a label and a helper text; use `StratumHorizontalSlider`
/// - A control brings its own text; use `StratumTrackVertical`
///
/// ## Accessibility
///
/// - Reads each handle as one slider named by [semanticLabel], with its value
///   text and actions to raise and lower it; a range adds "Minimum" or
///   "Maximum", in English or Thai, or [minimumName] and [maximumName]; no
///   tick or tick label is read
/// - Holds one Tab stop per handle, the start one first; the arrows move it by
///   a step, Page Up and Page Down by ten, and Home and End as far as it may
///   go; no arrow swaps under right-to-left text
/// - Takes a tap or a drag along the track, also in the platform's minimum
///   target around it
/// - Fades once while [disabled], with no input and no Tab stop
/// - Leaves out middle tick labels that would touch, keeping the two ends
/// - Jumps to a new value, with no glide, when motion is reduced
/// - Asserts in a debug build with no [semanticLabel], on a scale with no room
///   or no finite numbers, and on a range that starts above its end
class StratumVerticalSlider extends StratumStatelessWidget {
  /// A slider with one handle at [value].
  const new({
    super.key,
    this.maxLabel,
    this.minLabel,
    this.showTickMark = true,
    this.tickLabels,
    required double this.value,
    this.minimum = 0,
    this.maximum = 100,
    this.step,
    this.colored = true,
    this.valueText,
    this.showTooltip = false,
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

  /// A range: a slider with a handle at [startValue] and one at [endValue].
  const new range({
    super.key,
    this.maxLabel,
    this.minLabel,
    this.showTickMark = true,
    this.tickLabels,
    required double this.startValue,
    required double this.endValue,
    this.minimum = 0,
    this.maximum = 100,
    this.step,
    this.colored = true,
    this.valueText,
    this.minimumName,
    this.maximumName,
    this.showTooltip = false,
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

  /// The text above the track.
  final String? maxLabel;

  /// The text below the track.
  final String? minLabel;

  /// Whether tick lines stand at the stops of the scale. It governs the lines
  /// alone, so it never hides [tickLabels].
  final bool showTickMark;

  /// Two or more texts that take the place of the tick lines, from the minimum
  /// to the maximum; they show with [showTickMark] on or off.
  final List<String>? tickLabels;

  /// The held value of a one-value slider; null on a range.
  final double? value;

  /// The held start value of a range; null on a one-value slider.
  final double? startValue;

  /// The held end value of a range; null on a one-value slider.
  final double? endValue;

  /// The lowest value of the scale.
  final double minimum;

  /// The highest value of the scale, above [minimum].
  final double maximum;

  /// The distance between two stops, above 0; null keeps the value
  /// continuous.
  final double? step;

  /// Whether the fill and handles take the brand color, else the neutral one.
  final bool colored;

  /// The text of a value, for the tooltip and the screen reader; null gives
  /// the number.
  final String Function(double value)? valueText;

  /// The word a screen reader adds to the start handle of a range; null gives
  /// the built-in minimum word.
  final String? minimumName;

  /// The word a screen reader adds to the end handle of a range; null gives
  /// the built-in maximum word.
  final String? maximumName;

  /// Whether a handle in use shows its value in a tooltip.
  final bool showTooltip;

  /// The name a screen reader reads. Required, since no text names the slider.
  final String? semanticLabel;

  /// This slider's own colors, over the theme's; each null field keeps the
  /// themed color.
  final StratumVerticalSliderCustomStyle? customStyle;

  /// The lengths and text styles this slider draws in place of its step's;
  /// null draws the step. [customWidth] still wins over the thickness. The
  /// track length of these metrics is not read: the track takes at most
  /// [customHeight], else the slider is as high as a height its parent fixes,
  /// else 280 px with the labels. No value of a horizontal slider's rows is
  /// read either.
  final StratumSliderMetrics? metrics;

  /// The value of a one-value slider, else the end value of a range.
  final double _end;

  final ValueChanged<double>? _onChanged;
  final ValueChanged<double>? _onChangeEnd;
  final ValueChanged<RangeValues>? _onRangeChanged;
  final ValueChanged<RangeValues>? _onRangeChangeEnd;

  // MARK: - Build

  @override
  Widget build(BuildContext context) {
    final scale = SliderScale(min: minimum, max: maximum, step: step);
    final start = startValue;
    assertSliderScale(owner: _kOwner, scale: scale, values: [?start, _end]);
    if (start != null) {
      assertSliderRange(owner: _kOwner, start: start, end: _end);
    }
    assertSliderNamed(owner: _kOwner, semanticLabel: semanticLabel);
    final fit = resolveBoxSize(
      context,
      boxOf: StratumSliderMetrics.thicknessOf,
      steps: StratumSliderMetrics.steps,
    );
    final size = sliderStepOf(
      fit.width,
      thicknessOf: StratumSliderMetrics.thicknessOf,
      steps: StratumSliderMetrics.steps,
      orElse: resolveDefaultSize(context),
    );
    final drawn = metrics ?? StratumSliderMetrics.of(size);
    final lengths = sliderTrackLengths(
      drawn.copyWith(thickness: fit.width ?? drawn.thickness),
    );
    final theme = resolveTheme(context);
    final colors = theme.color;
    final track = SliderTrack(
      axis: Axis.vertical,
      scale: scale,
      start: start,
      end: _end,
      lengths: lengths,
      look: sliderTrackLook(
        colors,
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
      valueText: valueText,
      showTooltip: showTooltip,
      themeMode: themeMode,
      onChanged: sliderReportOf(_onChanged, _onRangeChanged),
      onChangeEnd: sliderReportOf(_onChangeEnd, _onRangeChangeEnd),
    );
    final hasMarks = showTickMark || (tickLabels?.length ?? 0) >= 2;
    final marks = hasMarks
        ? SliderMarks(
            axis: Axis.vertical,
            scale: scale,
            handleExtent: start == null ? drawn.handle : drawn.rangeHandle,
            isRange: start != null,
            labels: tickLabels,
            tickColor: customStyle?.marks ?? colors.icon.defaults.tertiary,
            labelStyle: _styleOf(
              context,
              drawn.markStyle.color(
                customStyle?.marks ?? colors.text.defaults.tertiary,
              ),
            ),
            textScaler: MediaQuery.textScalerOf(context),
            textDirection: Directionality.of(context),
          )
        : null;
    final gap = switch (drawn.step) {
      WidgetSize.extraTiny ||
      WidgetSize.tiny ||
      WidgetSize.small => context.theme.space.xs3,
      WidgetSize.medium ||
      WidgetSize.large ||
      WidgetSize.huge ||
      WidgetSize.extraHuge => context.theme.space.xs2,
    };
    final frameLengths = sliderFrameLengths(
      drawn,
      gap: gap,
      position: StratumSliderMinMaxPosition.none,
    );
    return VerticalSliderFrame(
      height: fit.height == null ? _kDefaultHeight : null,
      minLabel: minLabel,
      maxLabel: maxLabel,
      track: track,
      marks: marks,
      // The ticks of a vertical track stand their own distance from it.
      lengths: (
        gap: frameLengths.gap,
        marksGap: drawn.verticalMarksGap,
        marksInset: frameLengths.marksInset,
        sideTrackBottomInset: frameLengths.sideTrackBottomInset,
        boundaryGap: frameLengths.boundaryGap,
        helperInset: frameLengths.helperInset,
      ),
      boundaryStyle: _styleOf(
        context,
        drawn.boundaryLabelStyle,
      ).copyWith(color: customStyle?.boundaryLabel),
    );
  }

  // MARK: - Private Methods

  TextStyle _styleOf(BuildContext context, StratumTextStyle style) {
    final mode = themeMode;
    return (mode == null ? style : style.themeMode(mode)).build(context);
  }
}
