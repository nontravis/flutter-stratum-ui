import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_vertical_button_metrics.freezed.dart';

/// The lengths of one vertical button step, in logical px.
///
/// [StratumVerticalButtonMetrics.of] gives the Figma step of a widget size; a
/// `copyWith` of it passed as one button's `metrics` retunes that button
/// alone. The corner radius is not here: it follows the theme's radius
/// tokens.
@valueModel
abstract class StratumVerticalButtonMetrics
    with _$StratumVerticalButtonMetrics {
  const factory({
    /// The least height of the box; a wrapped label or a larger text scale
    /// grows the box past it.
    required double height,

    /// The side of the icon, which is also the side of the busy spinner and
    /// the height of the busy bar's row.
    required double iconSide,

    /// The space between the icon's box and the label; negative pulls the
    /// label up under the icon.
    required double gap,

    /// The size of the label's type.
    required FontSize labelSize,

    /// The space between the box's top edge and the icon; null takes the
    /// design's padding for the step, a theme space token, and 0 draws none.
    double? topPadding,

    /// The space between the label and the box's bottom edge; null takes the
    /// design's padding for the step, a theme space token, and 0 draws none.
    double? bottomPadding,

    /// The space between the box's start and end edges and its content; null
    /// takes the design's padding for the step, a theme space token, and 0
    /// draws none.
    double? horizontalPadding,
  }) = _StratumVerticalButtonMetrics;

  const new _();

  /// The step of [size]; the three drawn steps are small, medium, and large,
  /// a smaller size takes small, and a larger one takes large.
  static StratumVerticalButtonMetrics of(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny => _small,
    WidgetSize.tiny => _small,
    WidgetSize.small => _small,
    WidgetSize.medium => _medium,
    WidgetSize.large => _large,
    WidgetSize.huge => _large,
    WidgetSize.extraHuge => _large,
  };

  static const _small = StratumVerticalButtonMetrics(
    height: 48,
    iconSide: 16,
    gap: 2,
    labelSize: FontSize.s12,
  );

  static const _medium = StratumVerticalButtonMetrics(
    height: 56,
    iconSide: 20,
    gap: 0,
    labelSize: FontSize.s14,
  );

  static const _large = StratumVerticalButtonMetrics(
    height: 68,
    iconSide: 24,
    gap: -2,
    labelSize: FontSize.s14,
  );
}
