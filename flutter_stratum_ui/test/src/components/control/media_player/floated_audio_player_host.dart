import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_floated_audio_player_platform.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/floated_audio_player.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/track_horizontal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/media_playback/fake_playback_controller.dart';

const StratumFloatedAudioPlayerPlatform desktop =
    StratumFloatedAudioPlayerPlatform.desktop;
const StratumFloatedAudioPlayerPlatform mobile =
    StratumFloatedAudioPlayerPlatform.mobile;

const longTitle =
    'The story behind Inter, and every choice its designers made on the way';

void noop() {}

/// A screen wide enough for the desktop layout.
Future<void> wideScreen(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(1600, 1200));
  addTearDown(() => tester.binding.setSurfaceSize(null));
}

StratumFloatedAudioPlayer floated(
  FakePlaybackController controller, {
  StratumFloatedAudioPlayerPlatform? platform,
  String? track = 'The story behind Inter',
  String? artist = 'Changelog',
  ImageProvider? cover,
  String? thumbHash,
  bool showVolume = true,
  bool disabled = false,
  VoidCallback? onBack = noop,
  VoidCallback? onNext = noop,
  VoidCallback? onClose,
  double? customWidth,
}) => StratumFloatedAudioPlayer(
  controller: controller,
  semanticLabel: 'Podcast player',
  platform: platform,
  track: track,
  artist: artist,
  cover: cover,
  thumbHash: thumbHash,
  showVolume: showVolume,
  disabled: disabled,
  onBack: onBack,
  onNext: onNext,
  onClose: onClose,
  customWidth: customWidth,
);

final Finder floatedPlayer = find.byType(StratumFloatedAudioPlayer);

/// The bare tracks: the scrubber, then the volume's where it is drawn.
final Finder tracks = find.byType(StratumTrackHorizontal);

final Finder retry = find.widgetWithText(StratumButton, 'Retry');
