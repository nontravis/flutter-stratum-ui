import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_state_section_custom_style.freezed.dart';

/// One `StratumStateSection`'s own colors, laid over the look of its accent;
/// each field left null keeps the themed value, and a null field never hides
/// the others.
@valueModel
abstract class StratumStateSectionCustomStyle
    with _$StratumStateSectionCustomStyle {
  const factory({
    /// The color of the title.
    Color? titleColor,

    /// The color of the description.
    Color? descriptionColor,

    /// The color of the icon graphic and of a package `StratumIllustration`,
    /// which draws it at the vector's 95% opacity; other widgets keep their
    /// colors, and the state icon follows `stateIconColor`.
    Color? iconColor,
  }) = _StratumStateSectionCustomStyle;
}
