import 'package:flutter/painting.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/media_ground_look.freezed.dart';

/// The colors a component takes from the picture it lies on.
@valueModel
abstract class MediaGroundLook with _$MediaGroundLook {
  const factory({
    /// The fill at rest.
    required Color fill,

    /// The fill while a pointer is over the component.
    required Color hoverFill,

    /// The fill while the component is held down.
    required Color pressFill,

    /// The color of the glyph and the text.
    required Color content,
  }) = _MediaGroundLook;
}
