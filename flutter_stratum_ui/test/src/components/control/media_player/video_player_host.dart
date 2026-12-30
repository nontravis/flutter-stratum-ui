import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_ratio.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_caption_cue.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_caption_track.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_value.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_style.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_player.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_config.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_source.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/media_playback/fake_playback_controller.dart';

/// A video controller of a clip that is ready and paused at its start,
/// disposed of with the test. One that [wasPlayed] has its player's bar.
FakeVideoPlaybackController readyVideo({
  Duration? duration = const Duration(seconds: 100),
  Duration position = Duration.zero,
  bool wasPlayed = true,
}) {
  final controller = idleVideo()
    ..wasPlayedBefore = wasPlayed
    ..value = MediaPlaybackValue(
      phase: MediaPlaybackPhase.ready,
      duration: duration,
      position: position,
    );
  return controller;
}

/// A video controller with nothing loaded, disposed of with the test.
FakeVideoPlaybackController idleVideo() {
  final controller = FakeVideoPlaybackController();
  addTearDown(controller.dispose);
  return controller;
}

StratumVideoPlayer video(
  FakeVideoPlaybackController controller, {
  StratumVideoPlayerStyle style = StratumVideoPlayerStyle.faded,
  ImageProvider? poster,
  String? thumbHash,
  StratumMediaRatio ratio = StratumMediaRatio.r4x3,
  bool portrait = false,
  WidgetSize? size,
  double? customWidth,
  double? customHeight,
  bool disabled = false,
  List<MediaCaptionTrack> captionTracks = const [],
  List<double> speeds = StratumVideoPlayer.defaultSpeeds,
  StratumVideoPlayerCustomStyle? customStyle,
}) => StratumVideoPlayer(
  controller: controller,
  semanticLabel: 'Lesson 1',
  style: style,
  poster: poster,
  thumbHash: thumbHash,
  ratio: ratio,
  portrait: portrait,
  size: size,
  customWidth: customWidth,
  customHeight: customHeight,
  disabled: disabled,
  captionTracks: captionTracks,
  speeds: speeds,
  customStyle: customStyle,
);

/// An English and a Thai track, each with a cue from 0 s, a gap, and a two
/// line cue from 20 s.
const englishTrack = MediaCaptionTrack(
  label: 'English',
  language: Locale('en'),
  cues: [
    MediaCaptionCue(
      start: Duration.zero,
      end: Duration(seconds: 10),
      text: 'Hello',
    ),
    MediaCaptionCue(
      start: Duration(seconds: 20),
      end: Duration(seconds: 30),
      text: 'One line\nand a much longer second line',
    ),
  ],
);

const thaiTrack = MediaCaptionTrack(
  label: 'ไทย',
  language: Locale('th'),
  cues: [
    MediaCaptionCue(
      start: Duration.zero,
      end: Duration(seconds: 10),
      text: 'สวัสดี',
    ),
  ],
);

/// The default themes with Inter loaded in weight 500 too, which the default
/// theme's own weight set leaves out, so a medium text would draw as semibold.
final StratumThemeSet mediumThemes = StratumThemeSet.fromConfig(
  StratumThemeConfig.parse(
    base: StratumThemeSource(
      id: 'video-look',
      folder: 'packages/flutter_stratum_ui/assets/themes/default',
      yaml: defaultThemeSource.replaceFirst(
        '    code:\n      weight: 400',
        '    code:\n      weight: 500',
      ),
    ),
  ),
);
