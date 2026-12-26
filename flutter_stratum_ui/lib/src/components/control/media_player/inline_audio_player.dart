import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/media_player_words.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/media_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_failure.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_player_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_inline_audio_player_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_inline_audio_player_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_track_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button_focus_node.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button_frame.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_failure_line.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_play_button.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_play_focus.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_player_group.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_player_keys.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_player_sizing.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_scrubber.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_timeline.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_value_part.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_volume_button.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Plays one piece of audio inside the content that holds it: a play button, a
/// seek track with the time, and a volume button, in one row.
///
/// The app makes [controller] and disposes of it; the player does neither, and
/// starts playback only on a press. It fills the width its parent bounds, else
/// takes the width of its metrics, and [customWidth] sets it.
/// [customHeight] sets the least height of its box, which grows with its text.
///
/// The app needs a `StratumApplication`, or a `HitOnlyRegion` of its own,
/// above the player: a debug build stops on an assertion without one, and a
/// release build gets no grown touch area.
///
/// ## Use when
///
/// - An article or post has an audio version beside its text
///
/// ## Don't use when
///
/// - Playback must go on as the user moves to another page
/// - The clip has a picture
///
/// ## Accessibility
///
/// - The player is one group named [semanticLabel]; the load and a failure are
///   each announced once
/// - The play button reads what the next press does: Play, Pause, or Replay,
///   and the volume button Mute or Unmute
/// - With the focus inside, Space or K plays and pauses, M mutes, Left and
///   Right seek 5 s, and Up and Down change the volume by 5%
/// - Tab goes to the play button, the track, the volume button, and the volume
///   slider that opens on a desktop or the web
/// - The track is one slider named "Playback position", whose arrows seek 5 s;
///   it stays left to right under right-to-left text, while the row mirrors
/// - A failure shows as a message, with a Retry button where a retry can help
class StratumInlineAudioPlayer extends StratumStatelessWidget {
  const new({
    super.key,
    required this.controller,
    required this.semanticLabel,
    this.labels,
    this.style = StratumFieldStyle.outline,
    super.size,
    super.customWidth,
    super.customHeight,
    super.disabled,
    super.themeMode,
    this.customStyle,
    this.metrics,
  }) : assert(
         semanticLabel != '',
         'StratumInlineAudioPlayer.semanticLabel must not be empty.',
       );

  // MARK: - Properties

  /// Plays and reports the audio; the app disposes of it.
  final MediaPlaybackController controller;

  /// The name of this player, such as "Article audio", which tells the players
  /// of one page apart.
  final String semanticLabel;

  /// Words in place of the built-in ones.
  final MediaPlayerLabels? labels;

  final StratumFieldStyle style;

  /// This player's own look, over the theme's.
  final StratumInlineAudioPlayerCustomStyle? customStyle;

  /// The lengths this player draws in place of its step's.
  final StratumInlineAudioPlayerMetrics? metrics;

  // MARK: - Build

  @override
  Widget build(BuildContext context) {
    final fit = resolveBoxSize(
      context,
      boxOf: StratumInlineAudioPlayerMetrics.heightOf,
      steps: StratumInlineAudioPlayerMetrics.steps,
    );
    final drawn = metrics ?? StratumInlineAudioPlayerMetrics.of(fit.step);
    final theme = StratumTheme.of(context, themeMode: themeMode);
    final colors = theme.color;
    final custom = customStyle;
    final words = MediaPlayerWords.of(context, labels);
    final shaded = style == StratumFieldStyle.shaded;
    final foreground = custom?.foreground ?? colors.text.defaults.primary;
    final textStyle = drawn.timeStyle
        .build(context)
        .copyWith(color: foreground);
    final button = custom?.foreground == null
        ? custom?.button
        : (custom?.button ?? const StratumIconButtonCustomStyle()).copyWith(
            foreground: custom?.button?.foreground ?? custom?.foreground,
          );
    final gap = switch (drawn.step) {
      WidgetSize.large => theme.space.xs4,
      _ => theme.space.xs2,
    };
    final isSmall = drawn.step == WidgetSize.small;
    final padding = isSmall ? theme.space.xs4 : theme.space.xs2;

    final box = ContainerLayout(
      style: WidgetStyle(
        minHeight: fit.height ?? drawn.height,
        padding: EdgeInsets.all(padding),
        backgroundColor:
            custom?.background ??
            (shaded
                ? colors.button.shaded.normal
                : colors.background.control.input),
        borderRadius:
            custom?.borderRadius ??
            BorderRadius.circular(isSmall ? theme.radius.sm : theme.radius.md),
        border: Border.all(
          color:
              custom?.border ??
              (shaded
                  ? colors.border.control.shaded
                  : colors.border.defaults.normal),
          width: theme.border.md,
        ),
      ),
      child: MediaPlayFocus(
        builder: (context, playNode) => MediaValuePart<MediaPlaybackFailure?>(
          controller: controller,
          select: (value) => value.phase == MediaPlaybackPhase.failed
              ? value.failure ?? const MediaPlaybackFailure(canRetry: false)
              : null,
          builder: (context, failure) => failure == null
              ? _Controls(
                  controller: controller,
                  words: words,
                  labels: labels,
                  metrics: drawn,
                  gap: gap,
                  width: drawn.width - padding * 2,
                  textStyle: textStyle,
                  customStyle: custom,
                  buttonStyle: button,
                  playNode: playNode,
                  themeMode: themeMode,
                )
              : MediaSizedForParent(
                  width: drawn.width - padding * 2,
                  // Retry takes the play button's node, so the focus stays in
                  // its place.
                  child: ButtonFocusNode(
                    focusNode: playNode,
                    child: MediaFailureLine(
                      message: words.audioUnavailable,
                      messageStyle: textStyle,
                      retryLabel: words.retry,
                      onRetry: failure.canRetry ? controller.load : null,
                      size: drawn.buttonSize,
                      gap: gap,
                    ),
                  ),
                ),
        ),
      ),
    );

    final width = fit.width;
    return MediaPlayerGroup(
      controller: controller,
      semanticLabel: semanticLabel,
      labels: labels,
      child: MediaPlayerKeys(
        controller: controller,
        isEnabled: !disabled,
        child: width != null
            ? SizedBox(width: width, child: box)
            : LimitedBox(
                maxWidth: drawn.width,
                child: SizedBox(width: double.infinity, child: box),
              ),
      ),
    );
  }
}

/// The play button, the past time, the scrubber, the length, and the volume
/// button: in one row; or with the times on a line of their own, under the
/// whole row, where enlarged text leaves the scrubber no room; where the two
/// buttons alone leave it none, the volume button joins that line.
class _Controls extends StatefulWidget {
  const new({
    required this.controller,
    required this.words,
    required this.labels,
    required this.metrics,
    required this.gap,
    required this.width,
    required this.textStyle,
    required this.customStyle,
    required this.buttonStyle,
    required this.playNode,
    required this.themeMode,
  });

  // MARK: - Properties

  final MediaPlaybackController controller;
  final MediaPlayerWords words;
  final MediaPlayerLabels? labels;
  final FocusNode playNode;
  final ThemeMode? themeMode;
  final StratumInlineAudioPlayerMetrics metrics;

  /// The space between a button and the line of the scrubber.
  final double gap;

  /// The width inside the box that a parent asking for an intrinsic width
  /// gets.
  final double width;

  final TextStyle textStyle;
  final StratumInlineAudioPlayerCustomStyle? customStyle;
  final StratumIconButtonCustomStyle? buttonStyle;

  @override
  State<_Controls> createState() => _ControlsState();
}

class _ControlsState extends State<_Controls> {
  // MARK: - Properties

  /// Keep the focus, the stall timer, and a drag as the layout changes.
  final GlobalKey _buttonKey = GlobalKey();
  final GlobalKey _scrubberKey = GlobalKey();
  final GlobalKey _volumeKey = GlobalKey();

  // MARK: - Build

  @override
  Widget build(BuildContext context) => MediaValuePart<MediaTimeForms>(
    controller: widget.controller,
    select: MediaTimeForms.new,
    builder: (context, forms) {
      final lengths = _lengthsOf(context, forms);
      return MediaSizedForParent(
        width: widget.width,
        heights: lengths,
        child: LayoutBuilder(
          builder: (context, constraints) => _buildControls(
            forms.duration,
            inLine: lengths.fitsInLine(constraints.maxWidth),
            volumeInRow: lengths.fitsVolume(constraints.maxWidth),
          ),
        ),
      );
    },
  );

  Widget _buildControls(
    Duration? duration, {
    required bool inLine,
    required bool volumeInRow,
  }) {
    final metrics = widget.metrics;
    final gap = metrics.timelineGap;
    final colors = StratumTheme.of(context, themeMode: widget.themeMode).color;
    final track = widget.customStyle?.track ?? const StratumTrackCustomStyle();
    final button = MediaPlayButton(
      key: _buttonKey,
      controller: widget.controller,
      words: widget.words,
      size: metrics.buttonSize,
      customStyle: widget.buttonStyle,
      focusNode: widget.playNode,
    );
    final volume = MediaVolumeButton(
      key: _volumeKey,
      controller: widget.controller,
      labels: widget.labels,
      size: metrics.buttonSize,
      customStyle: widget.buttonStyle,
      themeMode: widget.themeMode,
    );
    final scrubber = MediaScrubber(
      key: _scrubberKey,
      controller: widget.controller,
      words: widget.words,
      size: metrics.trackSize,
      // The design's audio player draws its own rail and fill.
      customStyle: track.copyWith(
        rail: track.rail ?? colors.background.control.progress,
        fill: track.fill ?? colors.background.defaults.normalInverse,
      ),
    );
    final timeline = MediaTimeline(
      controller: widget.controller,
      duration: duration,
      style: widget.textStyle,
      scrubber: scrubber,
      gap: gap,
      lineHeight: metrics.timelineHeight,
      isInline: inLine,
      around: (line) => RowLayout(
        gap: widget.gap,
        children: [
          button,
          Expanded(child: line),
          if (volumeInRow) volume,
        ],
      ),
      extra: [if (!volumeInRow) volume],
    );
    if (!inLine) return timeline;
    return RowLayout(
      gap: widget.gap,
      children: [
        button,
        Expanded(child: timeline),
        volume,
      ],
    );
  }

  // MARK: - Private Methods

  /// Measures the parts as their `Text`s draw, each time in its own form.
  _Lengths _lengthsOf(BuildContext context, MediaTimeForms forms) {
    final metrics = widget.metrics;
    return _Lengths(
      button: IconButtonFrame.boxSide(
        IconButtonFrame.threeStepMetricsOf(metrics.buttonSize),
        widget.buttonStyle,
        null,
      ),
      buttonGap: widget.gap,
      timeline: MediaTimelineLengths.of(
        context,
        forms,
        style: widget.textStyle,
        gap: metrics.timelineGap,
        lineHeight: metrics.timelineHeight,
        trackSize: metrics.trackSize,
      ),
    );
  }
}

/// The measured parts of the controls, which decide between one line and two
/// and give the height of each.
@immutable
final class _Lengths implements MediaHeights {
  const new({
    required this.button,
    required this.buttonGap,
    required this.timeline,
  });

  /// The side of the play button and of the volume button.
  final double button;
  final double buttonGap;

  final MediaTimelineLengths timeline;

  /// Whether the buttons and the times leave the scrubber its least width.
  bool fitsInLine(double width) =>
      width - 2 * (button + buttonGap) >= timeline.inlineWidth;

  /// Whether both buttons leave the scrubber its least width beside them.
  bool fitsVolume(double width) =>
      width - 2 * (button + buttonGap) >= kMediaLeastScrubberWidth;

  @override
  double heightFor(double width) {
    if (fitsInLine(width)) return math.max(button, timeline.inlineHeight);
    return math.max(button, timeline.line) +
        timeline.timesHeight(
          width,
          extra: [if (!fitsVolume(width)) Size.square(button)],
        );
  }

  @override
  bool operator ==(Object other) =>
      other is _Lengths &&
      other.button == button &&
      other.buttonGap == buttonGap &&
      other.timeline == timeline;

  @override
  int get hashCode => Object.hash(button, buttonGap, timeline);
}
