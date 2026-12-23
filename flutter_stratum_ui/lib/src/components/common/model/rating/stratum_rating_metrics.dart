import 'dart:ui' show Rect, Size;

import 'package:flutter_stratum_ui/src/components/common/model/rating/stratum_rating_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_rating_metrics.freezed.dart';

/// The share of its height a dot's box is wide.
const double _kDotWidthShare = 3 / 4;

/// The three steps Figma draws a rating in, each the widget size it is named
/// by.
enum _RatingStep {
  small(WidgetSize.small),
  medium(WidgetSize.medium),
  large(WidgetSize.large);

  new(this.size);

  final WidgetSize size;

  /// The step that draws a widget [size]: a size Figma lacks takes its
  /// nearest step.
  static _RatingStep of(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny || WidgetSize.tiny || WidgetSize.small => small,
    WidgetSize.medium => medium,
    WidgetSize.large || WidgetSize.huge || WidgetSize.extraHuge => large,
  };
}

/// The lengths of one rating step, in logical px.
///
/// [StratumRatingMetrics.resolve] gives the Figma step of a widget size and
/// symbol side; a `copyWith` of it passed as one rating's `metrics` retunes
/// that rating alone.
@valueModel
abstract class StratumRatingMetrics with _$StratumRatingMetrics {
  const factory({
    /// The height of the box of each symbol: a star and a heart are square,
    /// and a dot is three quarters as wide.
    required double side,

    /// The space between two symbols.
    required double symbolGap,

    /// The space between the symbols and the label.
    required double labelGap,

    /// The number text of the label, before its color.
    required StratumTextStyle labelStyle,

    /// The Figma step the other lengths belong to: small, medium, or large.
    required WidgetSize step,
  }) = _StratumRatingMetrics;

  const new _();

  /// [step] as one of the three Figma steps, so a size Figma lacks reads the
  /// lengths of its nearest step.
  _RatingStep get _figmaStep => _RatingStep.of(step);

  /// The side of the Figma box of [step], which the drawn lengths below
  /// belong to; [side] scales them.
  ///
  /// Painters read this and the getters below; a Developer sets only the
  /// fields above.
  @internal
  double get stepSide => sideOf(step);

  /// The box one symbol of [style] draws in: square at [side], except a dot,
  /// which is three quarters as wide as it is high.
  @internal
  Size boxOf(StratumRatingStyle style) => switch (style) {
    StratumRatingStyle.dot => Size(side * _kDotWidthShare, side),
    StratumRatingStyle.star || StratumRatingStyle.heart => Size.square(side),
  };

  /// The box the Figma star fills in the box of [step].
  @internal
  Rect get starBox => switch (_figmaStep) {
    _RatingStep.small => const Rect.fromLTWH(2, 2, 12, 12),
    _RatingStep.medium => const Rect.fromLTWH(2, 2, 20, 19),
    _RatingStep.large => const Rect.fromLTWH(10 / 3, 10 / 3, 100 / 3, 95 / 3),
  };

  /// The box the Figma heart fills in the box of [step].
  @internal
  Rect get heartBox => switch (_figmaStep) {
    _RatingStep.small => const Rect.fromLTWH(2, 3, 12, 10.2426),
    _RatingStep.medium => const Rect.fromLTWH(3, 5, 18, 14.5208),
    _RatingStep.large => const Rect.fromLTWH(5, 8.33, 30, 24.2014),
  };

  /// Whether [step] draws a squatter star and a rounder heart of its own,
  /// as the small step does, instead of the large ones scaled.
  @internal
  bool get hasOwnShapes => _figmaStep == _RatingStep.small;

  /// The gap between the box of [step] and the disc of a face.
  @internal
  double get faceInset => 2;

  /// The side of the disc of a face in the box of [step].
  @internal
  double get faceDisc => switch (_figmaStep) {
    _RatingStep.small => 12,
    _RatingStep.medium => 20,
    _RatingStep.large => 36,
  };

  /// Whether the grinning teeth take the page background, as at the large
  /// step, instead of white.
  @internal
  bool get hasPageTeeth => _figmaStep == _RatingStep.large;

  /// The steps the rating draws, ascending, for `resolveBoxSize`.
  static const List<WidgetSize> steps = [
    WidgetSize.small,
    WidgetSize.medium,
    WidgetSize.large,
  ];

  /// The symbol side of [size]'s Figma step.
  static double sideOf(WidgetSize size) => switch (_RatingStep.of(size)) {
    _RatingStep.small => 16,
    _RatingStep.medium => 24,
    _RatingStep.large => 40,
  };

  /// The metrics of [size]'s Figma step, the symbol drawn at [side]; a size
  /// Figma lacks takes the nearest step, so a custom [side] between two
  /// steps takes the gap and text of the step it is given.
  static StratumRatingMetrics resolve(WidgetSize size, double side) {
    final figma = _RatingStep.of(size);
    return switch (figma) {
      _RatingStep.small => StratumRatingMetrics(
        side: side,
        symbolGap: 0,
        labelGap: 4,
        labelStyle: StratumTextStyle.number.s12,
        step: figma.size,
      ),
      _RatingStep.medium => StratumRatingMetrics(
        side: side,
        symbolGap: 0,
        labelGap: 8,
        labelStyle: StratumTextStyle.number.s14,
        step: figma.size,
      ),
      _RatingStep.large => StratumRatingMetrics(
        side: side,
        symbolGap: 0,
        labelGap: 16,
        labelStyle: StratumTextStyle.number.s24,
        step: figma.size,
      ),
    };
  }
}
