import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_value.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_player_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_floated_audio_player_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_floated_audio_player_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_floated_audio_player_platform.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/preset.dart';

/// One field per `StratumFloatedAudioPlayer` constructor param, the `argsType`
/// of its stories, then the knobs that switch what the player draws.
///
/// `controller` picks the state of the controller the story makes and disposes
/// of; its first choice plays the sample file. `hasBack`, `hasNext`, and
/// `closable` set or clear the callbacks, which draw their buttons.
class FloatedAudioPlayerKnobs {
  const FloatedAudioPlayerKnobs({
    required this.controller,
    required this.semanticLabel,
    required this.track,
    required this.artist,
    required this.cover,
    required this.thumbHash,
    this.showVolume = true,
    this.platform,
    required this.labels,
    required this.customWidth,
    this.disabled = false,
    this.themeMode,
    required this.customStyle,
    required this.metrics,
    this.hasBack = true,
    this.hasNext = true,
    this.closable = false,
  });

  final Preset<MediaPlaybackValue> controller;
  final RequiredPreset<String> semanticLabel;
  final Preset<String> track;
  final Preset<String> artist;
  final Preset<ImageProvider> cover;
  final Preset<String> thumbHash;
  final bool showVolume;
  final StratumFloatedAudioPlayerPlatform? platform;
  final Preset<MediaPlayerLabels> labels;
  final Preset<double> customWidth;
  final bool disabled;
  final ThemeMode? themeMode;
  final Preset<StratumFloatedAudioPlayerCustomStyle> customStyle;
  final Preset<StratumFloatedAudioPlayerMetrics> metrics;
  final bool hasBack;
  final bool hasNext;
  final bool closable;
}
