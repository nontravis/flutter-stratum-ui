import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_comment_custom_style.freezed.dart';

/// One `StratumComment`'s own text colors, laid over the theme's; each field a
/// comment leaves null keeps the themed value, and a null field never hides
/// the others.
@valueModel
abstract class StratumCommentCustomStyle with _$StratumCommentCustomStyle {
  const factory({
    /// The color of the author's name.
    Color? authorColor,

    /// The color of the time line.
    Color? timeColor,

    /// The color of the body text.
    Color? bodyColor,
  }) = _StratumCommentCustomStyle;
}
