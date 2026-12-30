/// The times and the seek track that the media players hold, and what the
/// audio players measure of them.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/media_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_value.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_slider_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_player_sizing.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_time_text.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_value_part.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:meta/meta.dart';

/// The least width of a scrubber beside the times; a narrower one moves to its
/// own line above them.
@internal
const double kMediaLeastScrubberWidth = 48;

/// The past time of [value]; a position past the length reads as the length.
@internal
Duration mediaPastOf(MediaPlaybackValue value) {
  final duration = value.duration;
  return duration != null && value.position > duration
      ? duration
      : value.position;
}

/// What decides the widths of the two times: the length, and the form of the
/// past time, which grows at an hour and at ten. A live stream has neither.
@internal
@immutable
final class MediaTimeForms {
  new(MediaPlaybackValue value)
    : isLive = value.isLive,
      duration = value.duration,
      // Tabular digits are one width, so a zero stands for each.
      past = value.isLive
          ? null
          : mediaTimeText(
              mediaPastOf(value),
              duration: value.duration,
            ).replaceAll(RegExp(r'\d'), '0');

  final bool isLive;
  final Duration? duration;

  /// The past time with each digit as a zero; null on a live stream.
  final String? past;

  @override
  bool operator ==(Object other) =>
      other is MediaTimeForms &&
      other.isLive == isLive &&
      other.duration == duration &&
      other.past == past;

  @override
  int get hashCode => Object.hash(isLive, duration, past);
}

/// The measured times and seek track, which decide whether the times sit
/// beside the track and give the height of both arrangements.
///
/// Internal: no barrel exports this file.
@internal
@immutable
final class MediaTimelineLengths {
  const new({
    required this.past,
    required this.total,
    required this.gap,
    required this.line,
  });

  /// Measures the two times as their `Text`s draw, each in its own form.
  factory of(
    BuildContext context,
    MediaTimeForms forms, {
    required TextStyle style,
    required double gap,
    required double lineHeight,
    required WidgetSize trackSize,
  }) {
    final drawn = style.copyWith(fontFeatures: mediaTimeFeatures);
    Size measure(String time) => measureMediaText(context, time, drawn);
    final duration = forms.duration;
    final past = forms.past;
    return MediaTimelineLengths(
      past: past == null ? null : measure(past),
      total: duration == null
          ? null
          : measure(mediaTimeText(duration, duration: duration)),
      gap: gap,
      line: math.max(lineHeight, StratumSliderMetrics.thicknessOf(trackSize)),
    );
  }

  /// The size of the past time; null on a live stream, which shows none.
  final Size? past;

  /// The size of the length; null with no known length, which shows none.
  final Size? total;

  /// The space between the track and a time.
  final double gap;

  /// The least height of the line that holds the scrubber.
  final double line;

  /// The least width that holds the track with the times beside it.
  double get inlineWidth {
    final past = this.past;
    final total = this.total;
    return (past == null ? 0 : past.width + gap) +
        kMediaLeastScrubberWidth +
        (total == null ? 0 : total.width + gap);
  }

  /// The least width that holds the track with the times under it.
  double get stackedWidth => math.max(
    kMediaLeastScrubberWidth,
    math.max(past?.width ?? 0, total?.width ?? 0),
  );

  /// The height of the line with the times beside the track.
  double get inlineHeight => math.max(line, past?.height ?? 0);

  /// The height of the times, and [extra], wrapped in [width] under the track.
  double timesHeight(double width, {List<Size> extra = const []}) =>
      mediaWrappedHeight(width, gap, [?past, ?total, ...extra]);

  @override
  bool operator ==(Object other) =>
      other is MediaTimelineLengths &&
      other.past == past &&
      other.total == total &&
      other.gap == gap &&
      other.line == line;

  @override
  int get hashCode => Object.hash(past, total, gap, line);
}

/// The past time, the [scrubber], and the length: in one line, or with the
/// times wrapped under the scrubber's line.
///
/// Internal: no barrel exports this file.
@internal
class MediaTimeline extends StatelessWidget {
  const new({
    super.key,
    required this.controller,
    required this.duration,
    this.isLive = false,
    required this.scrubber,
    required this.gap,
    required this.lineHeight,
    required this.isInline,
    this.totalStyle,
    this.showsTotal = true,
    this.around,
    this.extra = const [],
    required this.style,
  });

  // MARK: - Properties

  final MediaPlaybackController controller;
  final Duration? duration;

  /// Whether the clip is a live stream, which shows the track and no time.
  final bool isLive;

  final TextStyle style;

  /// The style of the length; null draws it as [style].
  final TextStyle? totalStyle;

  /// Whether the length shows; the past time keeps the form [duration] gives
  /// it either way.
  final bool showsTotal;

  final Widget scrubber;

  /// The space between the track and a time, and between wrapped parts.
  final double gap;

  /// The least height of the line that holds the scrubber.
  final double lineHeight;

  /// Whether the times sit beside the track.
  final bool isInline;

  /// Puts other parts beside the scrubber's line while the times are under it.
  final Widget Function(Widget line)? around;

  /// Parts that wrap with the times under the track.
  final List<Widget> extra;

  // MARK: - Build

  @override
  Widget build(BuildContext context) {
    final past = isLive
        ? null
        : MediaPastTime(
            controller: controller,
            duration: duration,
            style: style,
          );
    final length = duration;
    final total = length == null || !showsTotal
        ? null
        : ExcludeSemantics(
            child: MediaTimeText(
              time: length,
              duration: length,
              style: totalStyle ?? style,
            ),
          );
    // A min column centers without taking all of a bounded height.
    final line = ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      style: WidgetStyle(minHeight: lineHeight),
      children: [scrubber],
    );
    if (isInline) {
      return RowLayout(
        gap: gap,
        children: [
          ?past,
          Expanded(child: line),
          ?total,
        ],
      );
    }
    return ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        around?.call(line) ?? line,
        if (past != null || total != null || extra.isNotEmpty)
          WrapLayout(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            gap: gap,
            children: [?past, ?total, ...extra],
          ),
      ],
    );
  }
}

/// The past time of a media player, which alone follows the position.
///
/// Internal: no barrel exports this file.
@internal
class MediaPastTime extends StatelessWidget {
  const new({
    super.key,
    required this.controller,
    required this.duration,
    required this.style,
  });

  // MARK: - Properties

  final MediaPlaybackController controller;

  /// The length of the clip, which picks the form; null while not known.
  final Duration? duration;

  final TextStyle style;

  // MARK: - Build

  @override
  Widget build(BuildContext context) => MediaValuePart<int>(
    controller: controller,
    select: (value) => mediaPastOf(value).inSeconds,
    builder: (context, seconds) => ExcludeSemantics(
      child: MediaTimeText(
        time: Duration(seconds: seconds),
        duration: duration,
        style: style,
      ),
    ),
  );
}
