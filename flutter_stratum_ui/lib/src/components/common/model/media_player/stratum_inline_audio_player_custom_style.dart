import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_track_custom_style.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_inline_audio_player_custom_style.freezed.dart';

/// One inline audio player's own look, laid over the theme's; each field left
/// null keeps the themed value.
@valueModel
abstract class StratumInlineAudioPlayerCustomStyle
    with _$StratumInlineAudioPlayerCustomStyle {
  const factory({
    /// The fill of the player's box.
    Color? background,

    /// The color of the time and the button glyphs.
    Color? foreground,

    /// The color of the box's border.
    Color? border,

    /// The corner radius of the box.
    BorderRadiusGeometry? borderRadius,

    /// The look of the scrubber's track.
    StratumTrackCustomStyle? track,

    /// The look of the play and volume buttons; the Retry button keeps its own.
    StratumIconButtonCustomStyle? button,
  }) = _StratumInlineAudioPlayerCustomStyle;
}
