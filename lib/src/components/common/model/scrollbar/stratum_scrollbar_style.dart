import 'package:flutter/painting.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_scrollbar_style.freezed.dart';

/// The scrollbar's own style, a style type of its own: it shows only these
/// fields, whatever the look. A field left null keeps the look's value.
@valueModel
abstract class StratumScrollbarStyle with _$StratumScrollbarStyle {
  const factory({
    /// The thumb's color at rest; hover and drag emphasize it.
    Color? thumbColor,

    /// The track's fill.
    Color? trackColor,

    /// The thumb's corner radius in logical px.
    double? thumbRadius,
  }) = _StratumScrollbarStyle;

  const new _();
}
