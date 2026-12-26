import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_ratio.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_value.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_style.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_player.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/media_playback/fake_playback_controller.dart';

/// A video controller of a clip that is ready, disposed of with the test.
FakeVideoPlaybackController readyVideo({
  Duration? duration = const Duration(seconds: 100),
  Duration position = Duration.zero,
}) {
  final controller = idleVideo()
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
);
