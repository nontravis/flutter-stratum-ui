import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_brand_button_metrics.freezed.dart';

/// The lengths of one social or wallet button step, in logical px.
///
/// [StratumBrandButtonMetrics.of] gives the Figma step of a widget size; a
/// `copyWith` of it passed as one button's `metrics` retunes that button
/// alone. The corner radius is not here: it follows the theme's radius
/// tokens.
@valueModel
abstract class StratumBrandButtonMetrics with _$StratumBrandButtonMetrics {
  const factory({
    /// The least height of the box; a wrapped label or a larger text scale
    /// grows the box past it.
    required double height,

    /// The side of the brand mark.
    required double markSide,

    /// The least space between the mark and the label.
    required double gap,

    /// The space between the box's edge and its content; null takes the
    /// step's own padding, and 0 draws none.
    EdgeInsetsGeometry? padding,

    /// The space between the box's top and bottom edges and its content; null
    /// takes the theme space token of the step, or 14 px held by the huge
    /// step. A `padding` wins over it.
    double? verticalPadding,
  }) = _StratumBrandButtonMetrics;

  const new _();

  /// The step of [size]: small, medium, large, or huge; extraTiny and tiny
  /// take small, and extraHuge takes huge.
  static StratumBrandButtonMetrics of(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny => _small,
    WidgetSize.tiny => _small,
    WidgetSize.small => _small,
    WidgetSize.medium => _medium,
    WidgetSize.large => _large,
    WidgetSize.huge => _huge,
    WidgetSize.extraHuge => _huge,
  };

  static const _small = StratumBrandButtonMetrics(
    height: 32,
    markSide: 20,
    gap: 6,
  );

  static const _medium = StratumBrandButtonMetrics(
    height: 40,
    markSide: 24,
    gap: 6,
  );

  static const _large = StratumBrandButtonMetrics(
    height: 48,
    markSide: 24,
    gap: 6,
  );

  static const _huge = StratumBrandButtonMetrics(
    height: 56,
    markSide: 24,
    gap: 6,
    verticalPadding: 14,
  );
}
