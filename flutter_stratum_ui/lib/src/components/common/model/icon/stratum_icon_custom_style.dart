import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_icon_custom_style.freezed.dart';

/// One `StratumIcon`'s own look, laid over the theme's; each field an icon
/// leaves null keeps the themed value, and a null field never hides the
/// others.
///
/// A ghost icon has no fill and no border, so [background], [borderColor],
/// and [radius] change only a subtle or filled tile.
@valueModel
abstract class StratumIconCustomStyle with _$StratumIconCustomStyle {
  const factory({
    /// The tile's fill.
    Color? background,

    /// The glyph's color.
    Color? foreground,

    /// The tile's border color.
    Color? borderColor,

    /// The tile's corner radius.
    BorderRadiusGeometry? radius,
  }) = _StratumIconCustomStyle;
}
