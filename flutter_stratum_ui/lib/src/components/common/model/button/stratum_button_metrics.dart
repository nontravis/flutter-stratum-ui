import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_button_metrics.freezed.dart';

/// The lengths of one button step, in logical px.
///
/// [StratumButtonMetrics.of] gives the Figma step of a widget size; a
/// `copyWith` of it passed as one button's `metrics` retunes that button
/// alone. The corner radius is not here: it follows the theme's radius
/// tokens.
@valueModel
abstract class StratumButtonMetrics with _$StratumButtonMetrics {
  const factory({
    /// The least height of the box; a wrapped label or a larger text scale
    /// grows the box past it.
    required double height,

    /// The side of a leading or trailing icon.
    required double iconSide,

    /// The space on each side of the label, and after the badge text and the
    /// shortcut keys.
    required double labelPadding,

    /// The side of the busy spinner.
    required double spinnerSide,

    /// The size of the label's type.
    required FontSize labelSize,

    /// The space between the box's top and bottom edges and its content; null
    /// takes the design's padding for the step, a theme space token, or 14 px
    /// held by the huge step, and 0 draws none.
    double? verticalPadding,

    /// The space between the box's start and end edges and its content; null
    /// takes the design's padding for the step, a theme space token, and 0
    /// draws none.
    double? horizontalPadding,
  }) = _StratumButtonMetrics;

  const new _();

  /// The step of [size]; the extra tiny size takes the small step, and the
  /// extra huge size the huge one.
  static StratumButtonMetrics of(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny => _small,
    WidgetSize.tiny => _tiny,
    WidgetSize.small => _small,
    WidgetSize.medium => _medium,
    WidgetSize.large => _large,
    WidgetSize.huge => _huge,
    WidgetSize.extraHuge => _huge,
  };

  static const _tiny = StratumButtonMetrics(
    height: 24,
    iconSide: 16,
    labelPadding: 4,
    spinnerSide: 16,
    labelSize: FontSize.s12,
  );

  static const _small = StratumButtonMetrics(
    height: 32,
    iconSide: 16,
    labelPadding: 4,
    spinnerSide: 16,
    labelSize: FontSize.s12,
  );

  static const _medium = StratumButtonMetrics(
    height: 40,
    iconSide: 20,
    labelPadding: 6,
    spinnerSide: 24,
    labelSize: FontSize.s14,
  );

  static const _large = StratumButtonMetrics(
    height: 48,
    iconSide: 24,
    labelPadding: 8,
    spinnerSide: 24,
    labelSize: FontSize.s16,
  );

  static const _huge = StratumButtonMetrics(
    height: 56,
    iconSide: 24,
    labelPadding: 8,
    spinnerSide: 28,
    labelSize: FontSize.s18,
    verticalPadding: 14,
  );
}
