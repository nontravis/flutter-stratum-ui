import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_ratio.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_caption_track.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_value.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_player_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/preset.dart';

/// One field per `StratumVideoPlayer` constructor param, the `argsType` of its
/// stories.
///
/// `controller` picks the state of the controller the story makes and disposes
/// of; its first choice plays the sample clip.
class VideoPlayerKnobs {
  const VideoPlayerKnobs({
    required this.controller,
    required this.semanticLabel,
    required this.poster,
    required this.thumbHash,
    this.ratio = StratumMediaRatio.r4x3,
    this.portrait = false,
    required this.captionTracks,
    required this.speeds,
    required this.labels,
    this.style = StratumVideoPlayerStyle.faded,
    this.size,
    required this.customWidth,
    required this.customHeight,
    this.disabled = false,
    this.themeMode,
    required this.customStyle,
    required this.metrics,
  });

  final Preset<MediaPlaybackValue> controller;
  final RequiredPreset<String> semanticLabel;
  final Preset<ImageProvider> poster;
  final Preset<String> thumbHash;
  final StratumMediaRatio ratio;
  final bool portrait;
  final Preset<List<MediaCaptionTrack>> captionTracks;
  final Preset<List<double>> speeds;
  final Preset<MediaPlayerLabels> labels;
  final StratumVideoPlayerStyle style;
  final WidgetSize? size;
  final Preset<double> customWidth;
  final Preset<double> customHeight;
  final bool disabled;
  final ThemeMode? themeMode;
  final Preset<StratumVideoPlayerCustomStyle> customStyle;
  final Preset<StratumVideoPlayerMetrics> metrics;
}
