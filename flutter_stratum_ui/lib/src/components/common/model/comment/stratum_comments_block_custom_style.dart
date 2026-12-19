import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_comments_block_custom_style.freezed.dart';

/// One `StratumCommentsBlock`'s own text colors, laid over the theme's; each
/// field a block leaves null keeps the themed value, and a null field never
/// hides the others.
@valueModel
abstract class StratumCommentsBlockCustomStyle
    with _$StratumCommentsBlockCustomStyle {
  const factory({
    /// The color of the count header.
    Color? countColor,

    /// The color of the text shown while the block holds no comment.
    Color? emptyColor,
  }) = _StratumCommentsBlockCustomStyle;
}
