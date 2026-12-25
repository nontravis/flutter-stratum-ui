import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_slider_metrics.freezed.dart';

/// The three steps the design draws a slider in, each the widget size it is
/// named by.
enum _SliderStep {
  small(WidgetSize.small),
  medium(WidgetSize.medium),
  large(WidgetSize.large);

  new(this.size);

  final WidgetSize size;

  /// The step that draws a widget [size]: a size the design lacks takes its
  /// nearest step.
  static _SliderStep of(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny || WidgetSize.tiny || WidgetSize.small => small,
    WidgetSize.medium => medium,
    WidgetSize.large || WidgetSize.huge || WidgetSize.extraHuge => large,
  };
}

/// The lengths and text styles of one slider step, lengths in logical px.
///
/// [StratumSliderMetrics.of] gives the step of a widget size; a `copyWith` of
/// it passed as one slider's `metrics` retunes that slider alone. A track
/// draws no text and no tick, so it reads only the rail and handle lengths.
@valueModel
abstract class StratumSliderMetrics with _$StratumSliderMetrics {
  const factory({
    /// The thickness of the rail and its fill.
    required double thickness,

    /// The length of a track that no parent bounds and no custom length sets.
    required double trackLength,

    /// The corner radius of the rail and its fill.
    required double railRadius,

    /// The side of the handle of a one-value slider, and the height across
    /// the rail of each handle of a range.
    required double handle,

    /// The corner radius of the handle of a one-value slider.
    required double handleRadius,

    /// The extent along the rail of each handle of a range.
    required double rangeHandle,

    /// The width of the ring around the handle of a one-value slider.
    required double ringWidth,

    /// The width of the ring around each handle of a range.
    required double rangeRingWidth,

    /// The radius of the outer corners of each handle of a range.
    required double rangeCornerRadius,

    /// The space between the ticks and a horizontal track.
    required double marksGap,

    /// The space between the ticks and a vertical track, on top of
    /// [verticalMarksGap].
    required double marksInset,

    /// The space below a horizontal track with its boundary labels beside it.
    required double sideTrackBottomInset,

    /// The space between a horizontal track and a boundary label beside it.
    required double sideLabelGap,

    /// The space between two boundary labels on one row.
    required double rowLabelGap,

    /// The space above the helper text.
    required double helperInset,

    /// The space between a vertical track and its ticks, before
    /// [marksInset] is added to it.
    required double verticalMarksGap,

    /// The style of the label, before its color.
    required StratumTextStyle labelStyle,

    /// The style of the boundary labels, before their color.
    required StratumTextStyle boundaryLabelStyle,

    /// The style of the helper text, before its color.
    required StratumTextStyle helperStyle,

    /// The style of the tick labels, before their color.
    required StratumTextStyle markStyle,

    /// The design step the other values belong to: small, medium, or large.
    required WidgetSize step,
  }) = _StratumSliderMetrics;

  const new _();

  /// The steps a slider draws, ascending, for `resolveBoxSize`.
  static const List<WidgetSize> steps = [
    WidgetSize.small,
    WidgetSize.medium,
    WidgetSize.large,
  ];

  /// The rail thickness of [size]'s step.
  static double thicknessOf(WidgetSize size) => switch (_SliderStep.of(size)) {
    _SliderStep.small => 2,
    _SliderStep.medium => 4,
    _SliderStep.large => 8,
  };

  /// The metrics of [size]'s step; a size the design lacks takes the nearest.
  static StratumSliderMetrics of(WidgetSize size) {
    final figma = _SliderStep.of(size);
    final (handle, rangeHandle, ringWidth, rangeCornerRadius) = switch (figma) {
      _SliderStep.small => (12.0, 8.0, 2.0, 2.0),
      _SliderStep.medium => (16.0, 10.0, 3.0, 4.0),
      _SliderStep.large => (20.0, 12.0, 3.0, 4.0),
    };
    final text = figma == _SliderStep.small
        ? StratumTextStyle.body.s12
        : StratumTextStyle.body.s14;
    return StratumSliderMetrics(
      thickness: thicknessOf(size),
      trackLength: 280,
      railRadius: 4,
      handle: handle,
      handleRadius: 99,
      rangeHandle: rangeHandle,
      ringWidth: ringWidth,
      rangeRingWidth: 3,
      rangeCornerRadius: rangeCornerRadius,
      marksGap: 6,
      marksInset: 4,
      sideTrackBottomInset: figma == _SliderStep.small ? 6 : 8,
      sideLabelGap: 16,
      rowLabelGap: 24,
      helperInset: 6,
      verticalMarksGap: 7,
      labelStyle: text.semiBold,
      boundaryLabelStyle: text.regular,
      helperStyle: StratumTextStyle.body.s12.regular,
      markStyle: StratumTextStyle.body.s12.regular,
      step: figma.size,
    );
  }
}
