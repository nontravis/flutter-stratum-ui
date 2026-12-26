import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/media_player_words.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/media_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_failure.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_value.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_player_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_inline_audio_player_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_inline_audio_player_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_slider_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button_focus_node.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button_frame.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_failure_line.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_play_button.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_play_focus.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_player_group.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_player_keys.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_scrubber.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_time_text.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_value_part.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_volume_button.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The least width of a scrubber beside the times; a narrower one moves to its
/// own line above them.
const double _kLeastScrubberWidth = 48;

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
              : _SizedForParent(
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
  Widget build(BuildContext context) => MediaValuePart<_TimeForms>(
    controller: widget.controller,
    select: _TimeForms.new,
    builder: (context, forms) {
      final lengths = _lengthsOf(context, forms);
      return _SizedForParent(
        width: widget.width,
        lengths: lengths,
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
    final past = MediaValuePart<int>(
      controller: widget.controller,
      select: (value) => _pastOf(value).inSeconds,
      builder: (context, seconds) => ExcludeSemantics(
        child: MediaTimeText(
          time: Duration(seconds: seconds),
          duration: duration,
          style: widget.textStyle,
        ),
      ),
    );
    final total = duration == null
        ? null
        : ExcludeSemantics(
            child: MediaTimeText(
              time: duration,
              duration: duration,
              style: widget.textStyle,
            ),
          );
    final scrubber = MediaScrubber(
      key: _scrubberKey,
      controller: widget.controller,
      words: widget.words,
      size: metrics.trackSize,
      customStyle: widget.customStyle?.track,
    );

    final lineStyle = WidgetStyle(minHeight: metrics.timelineHeight);
    if (inLine) {
      return RowLayout(
        gap: widget.gap,
        children: [
          button,
          Expanded(
            child: ContainerLayout(
              style: lineStyle,
              child: RowLayout(
                gap: gap,
                children: [
                  past,
                  Expanded(child: scrubber),
                  ?total,
                ],
              ),
            ),
          ),
          volume,
        ],
      );
    }
    return ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RowLayout(
          gap: widget.gap,
          children: [
            button,
            Expanded(
              child: ContainerLayout(
                style: lineStyle.copyWith(alignment: Alignment.center),
                child: scrubber,
              ),
            ),
            if (volumeInRow) volume,
          ],
        ),
        WrapLayout(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          gap: gap,
          children: [past, ?total, if (!volumeInRow) volume],
        ),
      ],
    );
  }

  // MARK: - Private Methods

  /// Measures the parts with the text settings their `Text`s draw with, each
  /// time in its own form.
  _Lengths _lengthsOf(BuildContext context, _TimeForms forms) {
    var style = DefaultTextStyle.of(context).style.merge(widget.textStyle);
    style = style.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
      fontWeight: MediaQuery.boldTextOf(context) ? FontWeight.bold : null,
    );
    Size measure(String time) {
      final painter = TextPainter(
        text: TextSpan(text: time, style: style),
        textDirection: TextDirection.ltr,
        textScaler: MediaQuery.textScalerOf(context),
        textHeightBehavior: DefaultTextHeightBehavior.maybeOf(context),
        maxLines: 1,
      )..layout();
      final size = painter.size;
      painter.dispose();
      return size;
    }

    final duration = forms.duration;
    final metrics = widget.metrics;
    final side = IconButtonFrame.boxSide(
      IconButtonFrame.threeStepMetricsOf(metrics.buttonSize),
      widget.buttonStyle,
      null,
    );
    return _Lengths(
      button: side,
      buttonGap: widget.gap,
      past: measure(forms.past),
      total: duration == null
          ? null
          : measure(mediaTimeText(duration, duration: duration)),
      timeGap: metrics.timelineGap,
      scrubberLine: math.max(
        metrics.timelineHeight,
        StratumSliderMetrics.thicknessOf(metrics.trackSize),
      ),
    );
  }
}

/// The past time of [value]; a position past the length reads as the length.
Duration _pastOf(MediaPlaybackValue value) {
  final duration = value.duration;
  return duration != null && value.position > duration
      ? duration
      : value.position;
}

/// What decides the widths of the two times: the length, and the form of the
/// past time, which grows at an hour and at ten.
@immutable
final class _TimeForms {
  new(MediaPlaybackValue value)
    : duration = value.duration,
      // Tabular digits are one width, so a zero stands for each.
      past = mediaTimeText(
        _pastOf(value),
        duration: value.duration,
      ).replaceAll(RegExp(r'\d'), '0');

  final Duration? duration;

  /// The past time with each digit as a zero.
  final String past;

  @override
  bool operator ==(Object other) =>
      other is _TimeForms && other.duration == duration && other.past == past;

  @override
  int get hashCode => Object.hash(duration, past);
}

/// The measured parts of the controls, which decide between one line and two
/// and give the height of each.
@immutable
final class _Lengths {
  const new({
    required this.button,
    required this.buttonGap,
    required this.past,
    required this.total,
    required this.timeGap,
    required this.scrubberLine,
  });

  /// The side of the play button and of the volume button.
  final double button;
  final double buttonGap;

  /// The size of the past time.
  final Size past;

  /// The size of the length; null with no known length, which shows none.
  final Size? total;

  final double timeGap;

  /// The least height of the line that holds the scrubber.
  final double scrubberLine;

  /// Whether the buttons and the times leave the scrubber its least width.
  bool fitsInLine(double width) {
    var taken = 2 * (button + buttonGap) + past.width + timeGap;
    if (total case final total?) taken += total.width + timeGap;
    return width - taken >= _kLeastScrubberWidth;
  }

  /// Whether both buttons leave the scrubber its least width beside them.
  bool fitsVolume(double width) =>
      width - 2 * (button + buttonGap) >= _kLeastScrubberWidth;

  double heightFor(double width) {
    if (fitsInLine(width)) {
      return math.max(button, math.max(scrubberLine, past.height));
    }
    return math.max(button, scrubberLine) +
        _wrappedHeight(width, [
          past,
          ?total,
          if (!fitsVolume(width)) Size.square(button),
        ]);
  }

  /// The height of [parts] wrapped in [width], [timeGap] apart along a line.
  double _wrappedHeight(double width, List<Size> parts) {
    var height = 0.0;
    var lineWidth = 0.0;
    var lineHeight = 0.0;
    for (final part in parts) {
      if (lineWidth > 0 && lineWidth + timeGap + part.width > width) {
        height += lineHeight + timeGap;
        lineWidth = 0;
        lineHeight = 0;
      }
      lineWidth += (lineWidth > 0 ? timeGap : 0) + part.width;
      lineHeight = math.max(lineHeight, part.height);
    }
    return height + lineHeight;
  }

  @override
  bool operator ==(Object other) =>
      other is _Lengths &&
      other.button == button &&
      other.buttonGap == buttonGap &&
      other.past == past &&
      other.total == total &&
      other.timeGap == timeGap &&
      other.scrubberLine == scrubberLine;

  @override
  int get hashCode =>
      Object.hash(button, buttonGap, past, total, timeGap, scrubberLine);
}

/// Gives a parent that asks for an intrinsic width the step's width in every
/// state. With [lengths] it also answers for the height and the dry size,
/// which the `LayoutBuilder` below it can not.
class _SizedForParent extends SingleChildRenderObjectWidget {
  const new({required this.width, this.lengths, required super.child});

  final double width;

  /// The measured controls; null where the child answers for itself.
  final _Lengths? lengths;

  @override
  _RenderSizedForParent createRenderObject(BuildContext context) =>
      _RenderSizedForParent(width, lengths);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderSizedForParent renderObject,
  ) => renderObject.update(width, lengths);
}

class _RenderSizedForParent extends RenderProxyBox {
  new(this._width, this._lengths);

  double _width;
  _Lengths? _lengths;

  void update(double width, _Lengths? lengths) {
    if (width == _width && lengths == _lengths) return;
    _width = width;
    _lengths = lengths;
    markNeedsLayout();
  }

  @override
  double computeMinIntrinsicWidth(double height) => _width;

  @override
  double computeMaxIntrinsicWidth(double height) => _width;

  @override
  double computeMinIntrinsicHeight(double width) =>
      _lengths?.heightFor(width.isFinite ? width : _width) ??
      super.computeMinIntrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _lengths == null
      ? super.computeMaxIntrinsicHeight(width)
      : computeMinIntrinsicHeight(width);

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) =>
      _lengths == null ? super.computeDryBaseline(constraints, baseline) : null;

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final lengths = _lengths;
    if (lengths == null) return super.computeDryLayout(constraints);
    final width = constraints.hasBoundedWidth ? constraints.maxWidth : _width;
    return constraints.constrain(Size(width, lengths.heightFor(width)));
  }
}
