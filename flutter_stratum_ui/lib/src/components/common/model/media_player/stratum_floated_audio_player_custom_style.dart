import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_track_custom_style.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_floated_audio_player_custom_style.freezed.dart';

/// One floated audio player's own look, laid over the theme's; each field
/// left null keeps the themed value.
@valueModel
abstract class StratumFloatedAudioPlayerCustomStyle
    with _$StratumFloatedAudioPlayerCustomStyle {
  const factory({
    /// The fill of the bar.
    Color? background,

    /// The color of the title, the time, and the button glyphs, except the
    /// filled play button's, whose glyph sits on its own fill.
    Color? foreground,

    /// The color of the bar's border.
    Color? border,

    /// The corner radius of the bar.
    BorderRadiusGeometry? borderRadius,

    /// The look of the scrubber's and the volume's tracks.
    StratumTrackCustomStyle? track,

    /// The look of the icon buttons.
    StratumIconButtonCustomStyle? button,

    /// The back button's glyph, such as one of another weight.
    IconData? backIcon,

    /// The next button's glyph, such as one of another weight.
    IconData? nextIcon,
  }) = _StratumFloatedAudioPlayerCustomStyle;
}
