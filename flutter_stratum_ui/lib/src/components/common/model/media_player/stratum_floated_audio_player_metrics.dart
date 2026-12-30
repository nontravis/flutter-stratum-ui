import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_floated_audio_player_platform.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_floated_audio_player_metrics.freezed.dart';

/// The lengths of one floated audio player layout, in logical px; the lengths
/// bound to a theme token come from the theme.
///
/// [StratumFloatedAudioPlayerMetrics.of] gives the lengths of a layout.
@valueModel
abstract class StratumFloatedAudioPlayerMetrics
    with _$StratumFloatedAudioPlayerMetrics {
  const factory({
    /// The least height of the player, or null where the layout hugs its
    /// content.
    required double? minHeight,

    /// The width and height of the cover, which the desktop layout alone
    /// draws.
    required double coverSide,

    /// The space between the track description and the controls, or null
    /// where the layout draws no such gap.
    required double? descriptionGap,

    /// The space between the back and next pair and the play button, or null
    /// where the theme's `space.2xs` sets it.
    required double? navigationGap,

    /// The space between the scrubber and the time, or null where the theme's
    /// `space.sm` sets it.
    required double? timelineGap,

    /// The space before the title.
    required double titleInset,

    /// The widest the title grows; infinity where it fills.
    required double titleMaxWidth,

    /// The length of the volume track, which the desktop layout alone draws.
    required double volumeTrackWidth,

    /// The size of the play button.
    required WidgetSize playButtonSize,

    /// The size of the back, next, and close buttons; the volume button, which
    /// the desktop layout alone draws, has this size there too.
    required WidgetSize sideButtonSize,

    /// The size of the bare tracks of the scrubber and the volume.
    required WidgetSize trackSize,

    /// The width of the player under a parent that sets none.
    required double width,
  }) = _StratumFloatedAudioPlayerMetrics;

  /// The lengths of [platform]'s layout.
  static StratumFloatedAudioPlayerMetrics of(
    StratumFloatedAudioPlayerPlatform platform,
  ) {
    final isDesktop = platform == StratumFloatedAudioPlayerPlatform.desktop;
    return StratumFloatedAudioPlayerMetrics(
      minHeight: isDesktop ? 80 : null,
      coverSide: 80,
      descriptionGap: isDesktop ? 16 : null,
      navigationGap: isDesktop ? null : 8,
      timelineGap: isDesktop ? null : 12,
      titleInset: isDesktop ? 20 : 0,
      titleMaxWidth: isDesktop ? 180 : double.infinity,
      volumeTrackWidth: 100,
      playButtonSize: WidgetSize.large,
      sideButtonSize: isDesktop ? WidgetSize.medium : WidgetSize.large,
      trackSize: WidgetSize.medium,
      width: isDesktop ? 1366 : 320,
    );
  }
}
