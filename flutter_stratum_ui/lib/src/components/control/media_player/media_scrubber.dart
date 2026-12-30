import 'dart:async';

import 'package:flutter/rendering.dart' show HitTestResult, RenderMetaData;
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/media_player_words.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/media_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_value.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_slider_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_track_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_time_text.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_value_part.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/track_handle_scope.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/track_horizontal.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:meta/meta.dart';

/// The move of one arrow key or screen reader action, in milliseconds.
const double _kKeyStepMillis = 5000;

/// Marks the box of a scrubber in a hit path.
const Object _kScrubberMark = 'MediaScrubber';

/// Whether a press that [hit] tells of lands on a scrubber.
@internal
bool isScrubberHit(HitTestResult hit) => hit.path.any(
  (entry) => switch (entry.target) {
    RenderMetaData(:final metaData) => identical(metaData, _kScrubberMark),
    _ => false,
  },
);

/// What the scrubber draws from a playback value.
@immutable
final class _SeekState {
  new(MediaPlaybackValue value)
    : position = value.position,
      duration = value.duration,
      isLive = value.isLive,
      isFailed = value.phase == MediaPlaybackPhase.failed;

  final Duration position;
  final Duration? duration;
  final bool isLive;
  final bool isFailed;

  @override
  bool operator ==(Object other) =>
      other is _SeekState &&
      other.position == position &&
      other.duration == duration &&
      other.isLive == isLive &&
      other.isFailed == isFailed;

  @override
  int get hashCode => Object.hash(position, duration, isLive, isFailed);
}

/// The seek track of a media player. A drag shows its time and seeks once, at
/// the lift, and the handle never glides to a new time. It takes no input after
/// a failure, with no length, or once the controller is disposed of, and each
/// of these drops a drag, as a swapped controller does. On a live stream it is
/// an empty rail that a screen reader does not meet.
///
/// Internal: no barrel exports this file.
@internal
class MediaScrubber extends StatefulWidget {
  const new({
    super.key,
    required this.controller,
    required this.words,
    this.showsHandleAtRest = false,
    this.thickness,
    required this.size,
    this.customStyle,
  });

  // MARK: - Properties

  final MediaPlaybackController controller;
  final MediaPlayerWords words;
  final WidgetSize size;

  /// Whether the handle shows also at rest; false shows it only in use.
  final bool showsHandleAtRest;

  /// The thickness of the rail in place of the one of [size]; the handle
  /// keeps the length of [size].
  final double? thickness;

  final StratumTrackCustomStyle? customStyle;

  @override
  State<MediaScrubber> createState() => _MediaScrubberState();
}

class _MediaScrubberState extends State<MediaScrubber> {
  // MARK: - Properties

  /// Where the drag in progress is, in milliseconds; the controller does not
  /// move before the lift.
  double? _dragged;

  // MARK: - Lifecycle

  @override
  void didUpdateWidget(MediaScrubber oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) _dragged = null;
  }

  // MARK: - Build

  /// Lays the track left to right in every language, as media controls read.
  @override
  Widget build(BuildContext context) => MetaData(
    metaData: _kScrubberMark,
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: TrackHandleScope(
        glides: false,
        child: MediaValuePart<_SeekState>(
          controller: widget.controller,
          select: _SeekState.new,
          builder: _buildTrack,
        ),
      ),
    ),
  );

  Widget _buildTrack(BuildContext context, _SeekState state) {
    final duration = state.duration;
    final length = duration?.inMilliseconds ?? 0;
    // A disabled track drops a drag with no end call, so the value goes here.
    final takes =
        !StratumDisabledScope.of(context) &&
        !widget.controller.isDisposed &&
        !state.isFailed &&
        length > 0;
    if (!takes) _dragged = null;
    Duration at(double millis) => Duration(milliseconds: millis.round());

    final track = StratumTrackHorizontal(
      // A new controller takes a new track, so an old drag never reports.
      key: ObjectKey(widget.controller),
      value:
          _dragged ??
          (length > 0 ? state.position.inMilliseconds.toDouble() : 0),
      // A scale needs room, which a clip with no length does not give.
      maximum: length > 0 ? length.toDouble() : 1,
      keyStep: _kKeyStepMillis,
      colored: false,
      showTooltip: true,
      // A rail with no input is never in use, so a stream draws no handle.
      showHandleOnlyInUse: state.isLive || !widget.showsHandleAtRest,
      size: widget.size,
      metrics: widget.thickness == null
          ? null
          : StratumSliderMetrics.of(widget.size)
                .copyWith(thickness: widget.thickness!),
      // A stream has no place to show, so its rail draws alone.
      customStyle: state.isLive
          ? (widget.customStyle ?? const StratumTrackCustomStyle()).copyWith(
              fill: const Color(0x00000000),
            )
          : widget.customStyle,
      semanticLabel: widget.words.playbackPosition,
      valueText: duration == null
          ? (_) => mediaTimeText(state.position, duration: null)
          : (millis) => mediaTimeText(at(millis), duration: duration),
      semanticValueText: duration == null
          ? (_) => widget.words.timeReading(state.position)
          : (millis) => widget.words.seekReading(at(millis), duration),
      onChanged: takes ? (millis) => setState(() => _dragged = millis) : null,
      onChangeEnd: takes
          ? (millis) {
              unawaited(widget.controller.seek(at(millis)));
              setState(() => _dragged = null);
            }
          : null,
    );
    return ExcludeSemantics(excluding: state.isLive, child: track);
  }
}
