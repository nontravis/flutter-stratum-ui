import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_track_custom_style.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_video_player_custom_style.freezed.dart';

/// One video player's own look, laid over the theme's; each field left null
/// keeps the themed value.
@valueModel
abstract class StratumVideoPlayerCustomStyle
    with _$StratumVideoPlayerCustomStyle {
  const factory({
    /// The color behind the controls: the floating bar's fill, and the opaque
    /// end of the faded style's gradient, which still fades out above it.
    Color? controlsBackground,

    /// The color of the time and the button glyphs.
    Color? foreground,

    /// The color of the player's border.
    Color? border,

    /// The corner radius of the player.
    BorderRadiusGeometry? borderRadius,

    /// The look of the scrubber's track.
    StratumTrackCustomStyle? track,

    /// The look of the icon buttons.
    StratumIconButtonCustomStyle? button,

    /// The fill behind a caption.
    Color? captionBackground,

    /// The text style of a caption.
    TextStyle? captionStyle,
  }) = _StratumVideoPlayerCustomStyle;
}
