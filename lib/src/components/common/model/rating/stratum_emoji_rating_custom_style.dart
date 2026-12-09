import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_emoji_rating_custom_style.freezed.dart';

/// One `StratumEmojiRating`'s own colors, laid over the theme's; each field a
/// rating leaves null keeps the themed value, and a null field never hides
/// the others.
@valueModel
abstract class StratumEmojiRatingCustomStyle
    with _$StratumEmojiRatingCustomStyle {
  const factory({
    /// The fill of the picked face's disc.
    Color? selectedFill,

    /// The fill of an unpicked face's disc.
    Color? unselectedFill,

    /// The line around the picked face's disc.
    Color? selectedStroke,

    /// The line around an unpicked face's disc.
    Color? unselectedStroke,

    /// The color of the picked face's eyes, brows, and mouth.
    Color? selectedParts,

    /// The color of an unpicked face's eyes, brows, and mouth.
    Color? unselectedParts,
  }) = _StratumEmojiRatingCustomStyle;
}
