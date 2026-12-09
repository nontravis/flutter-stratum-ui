import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_split_button_metrics.freezed.dart';

/// The lengths of one split button step, in logical px.
///
/// [StratumSplitButtonMetrics.of] gives the Figma step of a widget size; a
/// `copyWith` of it passed as one button's `metrics` retunes that button
/// alone. The corner radius is not here: it follows the theme's radius
/// tokens.
@valueModel
abstract class StratumSplitButtonMetrics with _$StratumSplitButtonMetrics {
  const factory({
    /// The least height of both parts; a wrapped label or a larger text scale
    /// grows both past it.
    required double height,

    /// The side of a leading or trailing icon.
    required double iconSide,

    /// The space on each side of the label, and after the badge text.
    required double labelPadding,

    /// The side of the busy spinner.
    required double spinnerSide,

    /// The size of the label's type.
    required FontSize labelSize,

    /// The space between the main part's start edge and its content; null
    /// takes the design's padding for the step, a theme space token, and 0
    /// draws none.
    double? startPadding,

    /// The space between the main part's end edge and its content; null takes
    /// the design's padding for the step, a theme space token, and 0 draws
    /// none.
    double? endPadding,

    /// The space between the main part's top and bottom edges and its
    /// content; null takes the design's padding for the step, a theme space
    /// token, or 14 px held by the huge step, and 0 draws none.
    double? verticalPadding,

    /// The side of the caret glyph.
    required double caretSide,

    /// The space on each side of the caret glyph, which sets the caret part's
    /// width; null takes the design's padding for the step, a theme space
    /// token, or 12 px held by the huge step, and 0 draws none.
    double? caretPadding,

    /// The height of the divider line at the caret part's start edge.
    required double dividerHeight,
  }) = _StratumSplitButtonMetrics;

  const new _();

  /// The step of [size]; the undrawn sizes take the nearest drawn step, the
  /// smaller on a tie.
  static StratumSplitButtonMetrics of(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny => _small,
    WidgetSize.tiny => _small,
    WidgetSize.small => _small,
    WidgetSize.medium => _medium,
    WidgetSize.large => _large,
    WidgetSize.huge => _huge,
    WidgetSize.extraHuge => _huge,
  };

  static const _small = StratumSplitButtonMetrics(
    height: 32,
    iconSide: 16,
    labelPadding: 4,
    spinnerSide: 16,
    labelSize: FontSize.s12,
    caretSide: 24,
    dividerHeight: 22,
  );

  static const _medium = StratumSplitButtonMetrics(
    height: 40,
    iconSide: 20,
    labelPadding: 6,
    spinnerSide: 24,
    labelSize: FontSize.s14,
    caretSide: 24,
    dividerHeight: 24,
  );

  static const _large = StratumSplitButtonMetrics(
    height: 48,
    iconSide: 24,
    labelPadding: 8,
    spinnerSide: 24,
    labelSize: FontSize.s16,
    caretSide: 24,
    dividerHeight: 32,
  );

  static const _huge = StratumSplitButtonMetrics(
    height: 56,
    iconSide: 24,
    labelPadding: 8,
    spinnerSide: 28,
    labelSize: FontSize.s18,
    verticalPadding: 14,
    caretSide: 28,
    caretPadding: 12,
    dividerHeight: 40,
  );
}
