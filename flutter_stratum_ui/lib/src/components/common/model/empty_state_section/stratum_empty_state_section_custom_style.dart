import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_empty_state_section_custom_style.freezed.dart';

/// One `StratumEmptyStateSection`'s own colors, laid over the look of its
/// accent; each field left null keeps the themed value, and a null field
/// never hides the others.
@valueModel
abstract class StratumEmptyStateSectionCustomStyle
    with _$StratumEmptyStateSectionCustomStyle {
  const factory({
    /// The color of the title.
    Color? titleColor,

    /// The color of the description.
    Color? descriptionColor,

    /// The color of the light accent's search icon, and of a passed icon drawn
    /// without a square; the state icon follows its own color.
    Color? iconColor,
  }) = _StratumEmptyStateSectionCustomStyle;
}
