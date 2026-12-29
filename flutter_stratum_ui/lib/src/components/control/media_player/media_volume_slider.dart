import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/media_player_words.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/loading_fraction.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/media_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/media_volume.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_floated_audio_player_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_floated_audio_player_platform.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_track_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_value_part.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/track_handle_scope.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/track_horizontal.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/track_vertical.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:meta/meta.dart';

/// The move of one arrow key or screen reader action, of a volume from 0 to 1.
const double kMediaVolumeStep = 0.05;

/// The volume track of a media player, over the volume that sounds: upright,
/// or lying where [axis] says so. It takes the length and size of the volume
/// track of the floated player, the one the design draws. A press on its handle
/// changes nothing until the pointer moves.
///
/// Internal: no barrel exports this file.
@internal
class MediaVolumeSlider extends StatefulWidget {
  const new({
    super.key,
    required this.controller,
    required this.words,
    this.axis = Axis.vertical,
    this.length,
    this.size,
    this.themeMode,
    this.customStyle,
  });

  // MARK: - Properties

  final MediaPlaybackController controller;
  final MediaPlayerWords words;
  final Axis axis;

  /// The length of the track in place of the drawn one.
  final double? length;

  /// The step of the track in place of the drawn one.
  final WidgetSize? size;

  final StratumTrackCustomStyle? customStyle;
  final ThemeMode? themeMode;

  @override
  State<MediaVolumeSlider> createState() => _MediaVolumeSliderState();
}

class _MediaVolumeSliderState extends State<MediaVolumeSlider> {
  // MARK: - Lifecycle

  // A drag that is dropped reports no lift, so its run ends here.
  @override
  void didUpdateWidget(MediaVolumeSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      MediaVolume.settle(oldWidget.controller);
    }
  }

  @override
  void dispose() {
    MediaVolume.settle(widget.controller);
    super.dispose();
  }

  // MARK: - Private Methods

  static String _percent(double value) => loadingPercent(value)!;

  // MARK: - Build

  /// Keeps the arrows the same way round in every language, as the seek track.
  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final metrics = StratumFloatedAudioPlayerMetrics.of(
      StratumFloatedAudioPlayerPlatform.desktop,
    );
    final takes = !StratumDisabledScope.of(context) && !controller.isDisposed;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: TrackHandleScope(
        keepsGrip: true,
        child: MediaValuePart<double>(
          controller: controller,
          select: (_) => MediaVolume.audible(controller),
          builder: (context, volume) {
            // A new controller takes a new track, so an old drag never reports.
            final key = ObjectKey(controller);
            final size = widget.size ?? metrics.trackSize;
            final length = widget.length ?? metrics.volumeTrackWidth;
            void change(double value) =>
                unawaited(MediaVolume.change(controller, value));
            void settle(double _) => MediaVolume.settle(controller);
            final onChanged = takes ? change : null;
            final onChangeEnd = takes ? settle : null;
            return widget.axis == Axis.vertical
                ? StratumTrackVertical(
                    key: key,
                    value: volume,
                    maximum: 1,
                    keyStep: kMediaVolumeStep,
                    colored: false,
                    size: size,
                    customHeight: length,
                    customStyle: widget.customStyle,
                    semanticLabel: widget.words.volume,
                    valueText: _percent,
                    themeMode: widget.themeMode,
                    onChanged: onChanged,
                    onChangeEnd: onChangeEnd,
                  )
                : StratumTrackHorizontal(
                    key: key,
                    value: volume,
                    maximum: 1,
                    keyStep: kMediaVolumeStep,
                    colored: false,
                    size: size,
                    customWidth: length,
                    customStyle: widget.customStyle,
                    semanticLabel: widget.words.volume,
                    valueText: _percent,
                    themeMode: widget.themeMode,
                    onChanged: onChanged,
                    onChangeEnd: onChangeEnd,
                  );
          },
        ),
      ),
    );
  }
}
