import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_rating_custom_style.freezed.dart';

/// One `StratumRating`'s own colors, laid over the theme's; each field a
/// rating leaves null keeps the themed value, and a null field never hides
/// the others.
@valueModel
abstract class StratumRatingCustomStyle with _$StratumRatingCustomStyle {
  const factory({
    /// The fill of a selected symbol.
    Color? selectedFill,

    /// The fill of an unselected symbol.
    Color? unselectedFill,

    /// The line around a selected symbol.
    Color? selectedStroke,

    /// The line around an unselected symbol.
    Color? unselectedStroke,

    /// The color of the number beside the symbols.
    Color? labelColor,
  }) = _StratumRatingCustomStyle;
}
