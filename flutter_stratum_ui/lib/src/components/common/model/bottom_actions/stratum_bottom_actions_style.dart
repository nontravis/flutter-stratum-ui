import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_bottom_actions_style.freezed.dart';

/// The bar's own style, a style type of its own: the bar honors only its
/// padding, its gaps, and the width of its vertical column, so each field
/// here is one it applies. Passed as one bar's `customStyle` it wins field
/// by field; a null field keeps the theme's value.
@valueModel
abstract class StratumBottomActionsStyle with _$StratumBottomActionsStyle {
  @Assert(
    'spacing == null ||'
        ' (spacing >= 0 && spacing < double.infinity)',
    'spacing must be null or a finite, '
        'non-negative number of logical pixels',
  )
  @Assert(
    'runSpacing == null ||'
        ' (runSpacing >= 0 && runSpacing < double.infinity)',
    'runSpacing must be null or a finite, '
        'non-negative number of logical pixels',
  )
  @Assert(
    'verticalSpacing == null ||'
        ' (verticalSpacing >= 0 && verticalSpacing < double.infinity)',
    'verticalSpacing must be null or a finite, '
        'non-negative number of logical pixels',
  )
  @Assert(
    'maxVerticalWidth == null ||'
        ' (maxVerticalWidth > 0 && maxVerticalWidth < double.infinity)',
    'maxVerticalWidth must be null or a finite, '
        'positive number of logical pixels',
  )
  const factory({
    /// Replaces the bar's padding on every side, top included.
    EdgeInsetsGeometry? padding,

    /// The gap in px between actions on a row of a horizontal bar.
    double? spacing,

    /// The gap in px between the rows of a wrapped horizontal bar.
    double? runSpacing,

    /// The gap in px between the actions of a vertical bar.
    double? verticalSpacing,

    /// The greatest width in px of a vertical bar's column.
    double? maxVerticalWidth,
  }) = _StratumBottomActionsStyle;
}
