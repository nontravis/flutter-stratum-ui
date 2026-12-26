import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_value.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_player_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_inline_audio_player_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_inline_audio_player_metrics.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/preset.dart';

/// One field per `StratumInlineAudioPlayer` constructor param, the `argsType`
/// of its stories.
///
/// `controller` picks the state of the controller the story makes and disposes
/// of; its first choice plays the sample file.
class InlineAudioPlayerKnobs {
  const InlineAudioPlayerKnobs({
    required this.controller,
    required this.semanticLabel,
    required this.labels,
    this.style = StratumFieldStyle.outline,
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
  final Preset<MediaPlayerLabels> labels;
  final StratumFieldStyle style;
  final WidgetSize? size;
  final Preset<double> customWidth;
  final Preset<double> customHeight;
  final bool disabled;
  final ThemeMode? themeMode;
  final Preset<StratumInlineAudioPlayerCustomStyle> customStyle;
  final Preset<StratumInlineAudioPlayerMetrics> metrics;
}
