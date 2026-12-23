import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_slider_min_max_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_asserts.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_frame.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_marks.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_scale.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_track.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The name an assertion gives this component.
const String _kOwner = 'StratumHorizontalSlider';

/// The steps Figma draws, smallest first.
const List<WidgetSize> _kSteps = [
  WidgetSize.small,
  WidgetSize.medium,
  WidgetSize.large,
];

/// A horizontal slider with a label, a helper text, boundary labels, and ticks,
/// for one value, or two on a range.
///
/// Also called: Range Slider, Seek Bar.
///
/// It keeps no value: pass each value of `onChanged` back as [value], or as
/// [startValue] and [endValue] on a [StratumHorizontalSlider.range]. A drag, a
/// tap on the track, a key, and a screen reader's increase or decrease change a
/// value, calling `onChanged` and then `onChangeEnd`; a drag calls
/// `onChangeEnd` once on lift. With no `onChanged` the slider only shows its
/// values. A range's handles stop against each other.
///
/// The app needs a `StratumApplication`, or a `HitOnlyRegion` of its own,
/// above the slider: a debug build stops on an assertion without one, and a
/// release build gets no grown touch area.
///
/// The slider fills a width its parent bounds, else its track is 280 px wide.
/// [customWidth] is the most the track takes; a narrower parent, or boundary
/// labels beside it, make it shorter. [customHeight] sets the rail's
/// thickness, and the handles and texts take the largest step whose thickness
/// fits it.
///
/// ## Use when
///
/// - The place on a scale says more than the number, such as volume, price, or
///   an age
/// - A lower and an upper limit are set together, on the range form
///
/// ## Don't use when
///
/// - The exact number is known; use a number field
/// - Picking along a vertical axis; use `StratumVerticalSlider`
/// - A control brings its own text; use `StratumTrackHorizontal`
///
/// ## Accessibility
///
/// - Reads each handle as one slider named by [semanticLabel], else by
///   [label], with its value text and actions to raise and lower it; a range
///   adds "Minimum" or "Maximum", in English or Thai, or [minimumName] and
///   [maximumName]; no tick or tick label is read
/// - Holds one Tab stop per handle, the start one first; the arrows move it by
///   a step, Page Up and Page Down by ten, and Home and End as far as it may
///   go; Left and Right swap under right-to-left text
/// - Takes a tap or a drag along the track, also in the platform's minimum
///   target around it
/// - Fades once while [disabled], with no input and no Tab stop
/// - Leaves out middle tick labels that would touch, keeping the two ends
/// - Jumps to a new value, with no glide, when motion is reduced
/// - Asserts in a debug build with no name, on a scale with no room or no
///   finite numbers, and on a range that starts above its end
class StratumHorizontalSlider extends StratumStatelessWidget {
  /// A slider with one handle at [value].
  const new({
    super.key,
    this.label,
    this.helperText,
    this.minLabel,
    this.maxLabel,
    this.minMaxPosition = StratumSliderMinMaxPosition.none,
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
    this.label,
    this.helperText,
    this.minLabel,
    this.maxLabel,
    this.minMaxPosition = StratumSliderMinMaxPosition.none,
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
  }) : value = null,
       _end = endValue,
       _onChanged = null,
       _onChangeEnd = null,
       _onRangeChanged = onChanged,
       _onRangeChangeEnd = onChangeEnd;

  // MARK: - Properties

  /// The text above the track, which also names the slider.
  final String? label;

  /// The text below the slider.
  final String? helperText;

  /// The text of the minimum end.
  final String? minLabel;

  /// The text of the maximum end.
  final String? maxLabel;

  /// Where [minLabel] and [maxLabel] stand.
  final StratumSliderMinMaxPosition minMaxPosition;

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

  /// The name a screen reader reads, in place of [label]. Required with no
  /// [label].
  final String? semanticLabel;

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
    final name = semanticLabel ?? label;
    assertSliderNamed(owner: _kOwner, semanticLabel: name);
    final fit = resolveBoxSize(context, boxOf: _thicknessOf, steps: _kSteps);
    final size = sliderStepOf(
      fit.height,
      thicknessOf: _thicknessOf,
      steps: _kSteps,
      orElse: resolveDefaultSize(context),
    );
    final drawn = sliderTrackLengthsOf(size);
    final theme = resolveTheme(context);
    final colors = theme.color;
    final track = SliderTrack(
      axis: Axis.horizontal,
      scale: scale,
      start: start,
      end: _end,
      lengths: (
        thickness: fit.height ?? drawn.thickness,
        handle: drawn.handle,
        rangeHandle: drawn.rangeHandle,
        ringWidth: drawn.ringWidth,
        rangeRingWidth: drawn.rangeRingWidth,
        railRadius: drawn.railRadius,
        rangeCornerRadius: drawn.rangeCornerRadius,
      ),
      look: SliderTrackLook.of(colors, colored: colored),
      length: fit.width,
      semanticLabel: name ?? '',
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
            axis: Axis.horizontal,
            scale: scale,
            handleExtent: start == null ? drawn.handle : drawn.rangeHandle,
            isRange: start != null,
            labels: tickLabels,
            tickColor: colors.icon.defaults.tertiary,
            labelStyle: _styleOf(
              context,
              StratumTextStyle.body.s12.regular.color(
                colors.icon.defaults.tertiary,
              ),
            ),
            textScaler: MediaQuery.textScalerOf(context),
            textDirection: Directionality.of(context),
          )
        : null;
    final isSmall = switch (size) {
      WidgetSize.extraTiny || WidgetSize.tiny || WidgetSize.small => true,
      WidgetSize.medium ||
      WidgetSize.large ||
      WidgetSize.huge ||
      WidgetSize.extraHuge => false,
    };
    final sized = isSmall
        ? StratumTextStyle.body.s12
        : StratumTextStyle.body.s14;
    final frame = HorizontalSliderFrame(
      label: label,
      helperText: helperText,
      minLabel: minLabel,
      maxLabel: maxLabel,
      minMaxPosition: minMaxPosition,
      track: track,
      marks: marks,
      lengths: _frameLengthsOf(
        size,
        minMaxPosition,
        gap: context.theme.space.xs3,
      ),
      labelStyle: _styleOf(context, sized.semiBold),
      helperStyle: _styleOf(
        context,
        StratumTextStyle.body.s12.regular.colorSecondary,
      ),
      boundaryStyle: _styleOf(context, sized.regular),
      keepsOwnWidth: fit.width != null,
    );
    if (fit.width == null) return frame;
    // A frame that keeps its own width needs a parent that leaves the minimum
    // at 0, also where the slider's own parent stretches it.
    return Align(
      alignment: AlignmentDirectional.topStart,
      widthFactor: 1,
      heightFactor: 1,
      child: frame,
    );
  }

  // MARK: - Private Methods

  TextStyle _styleOf(BuildContext context, StratumTextStyle style) {
    final mode = themeMode;
    return (mode == null ? style : style.themeMode(mode)).build(context);
  }

  static double _thicknessOf(WidgetSize step) =>
      sliderTrackLengthsOf(step).thickness;
}

/// The spaces of the frame at [step]; [gap] is the theme's space between its
/// rows.
SliderFrameLengths _frameLengthsOf(
  WidgetSize step,
  StratumSliderMinMaxPosition position, {
  required double gap,
}) => (
  gap: gap,
  marksGap: 6,
  marksInset: 0,
  sideTrackBottomInset: switch (step) {
    WidgetSize.extraTiny || WidgetSize.tiny || WidgetSize.small => 6,
    WidgetSize.medium ||
    WidgetSize.large ||
    WidgetSize.huge ||
    WidgetSize.extraHuge => 8,
  },
  boundaryGap: position == StratumSliderMinMaxPosition.leftRight ? 16 : 24,
  helperInset: position == StratumSliderMinMaxPosition.bottom ? 0 : 6,
);
