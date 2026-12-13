import 'package:flutter/painting.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_visibility.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_scrollbar_style.freezed.dart';

/// The scrollbar's own style, a style type of its own: it shows only these
/// fields, whatever the look. A field left null takes the app-wide value
/// under `StratumScrollbar` in `componentPartDefaults`, else the look's.
@valueModel
abstract class StratumScrollbarStyle with _$StratumScrollbarStyle {
  const factory({
    /// The thumb's color at rest; hover and drag emphasize it.
    Color? thumbColor,

    /// The track's fill.
    Color? trackColor,

    /// The thumb's corner radius in logical px.
    double? thumbRadius,

    /// When the thumb shows; null keeps the next lower level's value.
    StratumScrollbarVisibility? visibility,
  }) = _StratumScrollbarStyle;

  const new _();

  /// This style with each field of [other] that is set replacing this one's.
  StratumScrollbarStyle merge(StratumScrollbarStyle? other) => other == null
      ? this
      : StratumScrollbarStyle(
          thumbColor: other.thumbColor ?? thumbColor,
          trackColor: other.trackColor ?? trackColor,
          thumbRadius: other.thumbRadius ?? thumbRadius,
          visibility: other.visibility ?? visibility,
        );
}
