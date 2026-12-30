import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart'
    show TapTargetSize;
import 'package:flutter_stratum_ui/src/components/common/l10n/media_player_words.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/media_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_caption_track.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_failure.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_player_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_track_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/tap_target_room.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button_focus_node.dart';
import 'package:flutter_stratum_ui/src/components/control/button_look.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button_frame.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_failure_line.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_play_button.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_player_sizing.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_scrubber.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_time_text.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_timeline.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_value_part.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_volume_button.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_controls_fit.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_controls_visibility.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_player_faded_bar.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_player_float_bar.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_scrubber_reach.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_settings_button.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/given_theme_mode.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

/// The bar of a video player in the faded or the floating style, always on the
/// dark theme: the controls a player of its width has room for, or what a
/// failure shows in their place. It knows nothing of the picture.
///
/// Internal: no barrel exports this file.
@internal
class VideoPlayerControls extends StratumStatefulWidget {
  const new({
    super.key,
    required this.controller,
    required this.labels,
    required this.playNode,
    this.visibility,
    this.captionTracks = const [],
    this.speeds = const [],
    this.isFullScreen = false,
    this.retryThemeMode,
    required this.style,
    this.onFullScreen,
    this.customStyle,
    required this.metrics,
  }) : super(themeMode: ThemeMode.dark);

  // MARK: - Properties

  final MediaPlaybackController controller;
  final MediaPlayerLabels? labels;

  /// The faded or the floating style.
  final StratumVideoPlayerStyle style;

  final StratumVideoPlayerMetrics metrics;

  /// The node of the control in play's place.
  final FocusNode playNode;

  final StratumVideoPlayerCustomStyle? customStyle;

  /// What the open volume slider or settings menu holds shown.
  final VideoControlsVisibility? visibility;

  /// The tracks and speeds of the settings menu.
  final List<MediaCaptionTrack> captionTracks;
  final List<double> speeds;

  /// Enters full screen, or leaves it while [isFullScreen]; null draws no
  /// button.
  final VoidCallback? onFullScreen;

  final bool isFullScreen;

  /// The theme mode of Retry in place of the one around these controls.
  final ThemeMode? retryThemeMode;

  @override
  State<VideoPlayerControls> createState() => _VideoPlayerControlsState();
}

class _VideoPlayerControlsState extends State<VideoPlayerControls> {
  // MARK: - Properties

  /// Keep the focus, the stall timer, and a drag as parts come and go.
  final GlobalKey _buttonKey = GlobalKey();
  final GlobalKey _scrubberKey = GlobalKey();
  final GlobalKey _volumeKey = GlobalKey();
  final GlobalKey _settingsKey = GlobalKey();
  final GlobalKey _fullScreenKey = GlobalKey();

  bool get _isFloat => widget.style == StratumVideoPlayerStyle.float;

  // MARK: - Build

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context, themeMode: widget.themeMode);
    final custom = widget.customStyle;
    final foreground =
        custom?.foreground ?? theme.color.text.defaults.primaryOnColor;
    final textStyle = widget.metrics.timeStyle
        .build(context)
        .copyWith(color: foreground);
    return MediaValuePart<MediaPlaybackFailure?>(
      controller: widget.controller,
      select: mediaFailureOf,
      builder: (context, failure) => failure == null
          ? _buildControls(textStyle)
          : _buildBar(theme, _buildFailure(failure, textStyle)),
    );
  }

  /// The failure, with the way out of full screen kept beside it, as some
  /// phones have no other.
  Widget _buildFailure(MediaPlaybackFailure failure, TextStyle textStyle) {
    final line = VideoFailure(
      controller: widget.controller,
      labels: widget.labels,
      failure: failure,
      metrics: widget.metrics,
      textStyle: textStyle,
      playNode: widget.playNode,
      isInBar: true,
      // Read above the dark scope of these controls.
      retryThemeMode: widget.retryThemeMode ?? GivenThemeMode.maybeOf(context),
    );
    if (!widget.isFullScreen) return line;
    return RowLayout(
      gap: widget.metrics.rightControlsGap,
      children: [
        Expanded(child: line),
        ?_buildFullScreenButton(),
      ],
    );
  }

  Widget? _buildFullScreenButton() {
    final onFullScreen = widget.onFullScreen;
    if (onFullScreen == null) return null;
    return _FullScreenButton(
      key: _fullScreenKey,
      labels: widget.labels,
      isFullScreen: widget.isFullScreen,
      onPressed: onFullScreen,
      size: widget.metrics.buttonSize,
      customStyle: _buttonStyle,
      themeMode: widget.themeMode,
    );
  }

  /// The player's button look, with its foreground where the button has none.
  StratumIconButtonCustomStyle? get _buttonStyle {
    final custom = widget.customStyle;
    if (custom?.foreground == null) return custom?.button;
    return (custom?.button ?? const StratumIconButtonCustomStyle()).copyWith(
      foreground: custom?.button?.foreground ?? custom?.foreground,
    );
  }

  Widget _buildBar(StratumTheme theme, Widget child) {
    final custom = widget.customStyle;
    final color = custom?.controlsBackground ?? theme.transparent.black.p80;
    if (!_isFloat) {
      return VideoFadedBar(metrics: widget.metrics, color: color, child: child);
    }
    return VideoFloatBar(
      metrics: widget.metrics,
      color: color,
      borderColor: theme.transparent.white.p25,
      borderWidth: theme.border.sm,
      borderRadius: BorderRadius.circular(
        widget.metrics.step == WidgetSize.large
            ? theme.radius.lg
            : theme.radius.md,
      ),
      child: child,
    );
  }

  Widget _buildControls(TextStyle textStyle) => MediaValuePart<MediaTimeForms>(
    controller: widget.controller,
    select: MediaTimeForms.new,
    builder: (context, forms) => _buildBar(
      StratumTheme.of(context, themeMode: widget.themeMode),
      LayoutBuilder(
        builder: (context, constraints) => _buildParts(
          context,
          forms,
          textStyle,
          // The width of the whole bar, which its padding and margin narrow.
          constraints.maxWidth + _outside,
        ),
      ),
    ),
  );

  Widget _buildParts(
    BuildContext context,
    MediaTimeForms forms,
    TextStyle textStyle,
    double width,
  ) {
    final metrics = widget.metrics;
    final duration = forms.duration;
    final drawn = textStyle.copyWith(fontFeatures: mediaTimeFeatures);
    // A faster play of a live stream only runs into its edge and waits.
    final speeds = forms.isLive ? const <double>[] : widget.speeds;
    double measure(String text) => measureMediaText(context, text, drawn).width;
    final past = forms.past;
    // Null on a live stream, which has no times to make room for.
    final timeWidth = past == null
        ? null
        : measure(
            duration == null
                ? past
                : mediaTimeText(duration, duration: duration),
          );
    final separatorWidth = _isFloat ? 0.0 : measure('/');
    final borderWidth = StratumTheme.of(
      context,
      themeMode: widget.themeMode,
    ).border.sm;
    final kept = fittingControls(
      width: width,
      step: metrics.step,
      wanted: {
        VideoControl.play,
        VideoControl.scrubber,
        VideoControl.volume,
        if (hasVideoSettings(tracks: widget.captionTracks, speeds: speeds))
          VideoControl.settings,
        if (duration != null) VideoControl.duration,
        if (widget.onFullScreen != null) VideoControl.fullScreen,
      },
      durationWidth: timeWidth,
      separatorWidth: separatorWidth,
      style: widget.style,
      metrics: metrics,
      borderWidth: borderWidth,
    );
    // Narrower than the controls that always stay, the past time goes too.
    final showsPast =
        videoControlsWidth(
          step: metrics.step,
          controls: kept,
          durationWidth: timeWidth,
          separatorWidth: separatorWidth,
          style: widget.style,
          metrics: metrics,
          borderWidth: borderWidth,
        ) <=
        width;
    final least = leastVideoControlsWidth(
      step: metrics.step,
      controls: kept,
      style: widget.style,
      metrics: metrics,
      borderWidth: borderWidth,
    );
    final arrangement = _buildArrangement(
      textStyle,
      duration: duration,
      speeds: speeds,
      kept: kept,
      showsPast: !forms.isLive && showsPast,
    );
    return FocusTraversalGroup(
      policy: OrderedTraversalPolicy(),
      // With nothing left to drop, the whole bar shrinks and nothing is cut.
      child: width < least
          ? FittedBox(
              child: ContainerLayout(
                style: WidgetStyle(width: least - _outside),
                child: arrangement,
              ),
            )
          : arrangement,
    );
  }

  Widget _buildArrangement(
    TextStyle textStyle, {
    required Duration? duration,
    required List<double> speeds,
    required Set<VideoControl> kept,
    required bool showsPast,
  }) {
    final metrics = widget.metrics;
    final custom = widget.customStyle;
    final theme = StratumTheme.of(context, themeMode: widget.themeMode);
    final button = _buttonStyle;
    final color = textStyle.color!;
    // The length reads lighter than the past time.
    final totalStyle = textStyle.copyWith(
      color: color.withValues(alpha: color.a * 0.6),
    );
    final track = custom?.track;
    final play = _ordered(
      1,
      MediaPlayButton(
        key: _buttonKey,
        controller: widget.controller,
        words: MediaPlayerWords.of(context, widget.labels),
        size: metrics.buttonSize,
        customStyle: button,
        focusNode: widget.playNode,
        themeMode: widget.themeMode,
      ),
    );
    final scrubber = _ordered(
      2,
      VideoScrubberMark(
        key: _scrubberKey,
        controller: widget.controller,
        child: MediaScrubber(
          controller: widget.controller,
          words: MediaPlayerWords.of(context, widget.labels),
          size: _isFloat ? metrics.floatTrackSize : metrics.fadedTrackSize,
          thickness: metrics.trackThickness,
          customStyle: StratumTrackCustomStyle(
            rail: track?.rail ?? theme.transparent.white.p40,
            fill: track?.fill,
            handle: track?.handle,
            handleRing: track?.handleRing,
          ),
        ),
      ),
    );
    final volume = kept.contains(VideoControl.volume)
        ? _ordered(
            3,
            MediaVolumeButton(
              key: _volumeKey,
              controller: widget.controller,
              labels: widget.labels,
              size: metrics.buttonSize,
              customStyle: button,
              themeMode: widget.themeMode,
              onSliderChanged: (isOpen) =>
                  widget.visibility?.hold(_volumeKey, isOn: isOpen),
            ),
          )
        : null;
    final settings = kept.contains(VideoControl.settings)
        ? _ordered(
            4,
            VideoSettingsButton(
              key: _settingsKey,
              controller: widget.controller,
              labels: widget.labels,
              captionTracks: widget.captionTracks,
              speeds: speeds,
              size: metrics.buttonSize,
              customStyle: button,
              themeMode: widget.themeMode,
              onMenuChanged: (isOpen) =>
                  widget.visibility?.hold(_settingsKey, isOn: isOpen),
            ),
          )
        : null;
    final fullScreen = switch (_buildFullScreenButton()) {
      final button? => _ordered(5, button),
      null => null,
    };
    final right = volume == null && settings == null && fullScreen == null
        ? null
        : RowLayout(
            mainAxisSize: MainAxisSize.min,
            gap: metrics.rightControlsGap,
            children: [?volume, ?settings, ?fullScreen],
          );
    final hasTotal = kept.contains(VideoControl.duration);
    if (_isFloat) {
      return VideoFloatControls(
        metrics: metrics,
        play: play,
        timeline: showsPast
            ? MediaTimeline(
                controller: widget.controller,
                duration: duration,
                style: textStyle,
                totalStyle: totalStyle,
                showsTotal: hasTotal,
                scrubber: scrubber,
                gap: metrics.timelineGap,
                lineHeight: 0,
                isInline: true,
              )
            : scrubber,
        right: right,
      );
    }
    return VideoFadedControls(
      metrics: metrics,
      play: play,
      scrubber: scrubber,
      past: showsPast
          ? MediaPastTime(
              controller: widget.controller,
              duration: duration,
              style: textStyle,
            )
          : null,
      separator: hasTotal
          ? ExcludeSemantics(child: Text('/', style: totalStyle))
          : null,
      total: hasTotal && duration != null
          ? ExcludeSemantics(
              child: MediaTimeText(
                time: duration,
                duration: duration,
                style: totalStyle,
              ),
            )
          : null,
      right: right,
    );
  }

  // MARK: - Private Methods

  /// The width of the bar beside the room its controls lay out in.
  double get _outside {
    final metrics = widget.metrics;
    if (!_isFloat) return metrics.fadedBarPadding.horizontal;
    final theme = StratumTheme.of(context, themeMode: widget.themeMode);
    return 2 *
        (metrics.floatBarMargin + metrics.floatBarPadding + theme.border.sm);
  }

  /// Tab goes to play, the scrubber, the volume button, the settings button,
  /// then full screen, whatever row each sits on.
  Widget _ordered(double order, Widget child) =>
      FocusTraversalOrder(order: NumericFocusOrder(order), child: child);
}

/// The button that enters or leaves full screen, drawn and named by what the
/// next press does.
class _FullScreenButton extends StratumStatefulWidget {
  const new({
    super.key,
    required this.labels,
    required this.isFullScreen,
    required this.onPressed,
    required super.size,
    super.themeMode,
    this.customStyle,
  });

  final MediaPlayerLabels? labels;
  final bool isFullScreen;
  final VoidCallback onPressed;
  final StratumIconButtonCustomStyle? customStyle;

  @override
  State<_FullScreenButton> createState() => _FullScreenButtonState();
}

class _FullScreenButtonState extends State<_FullScreenButton> {
  @override
  Widget build(BuildContext context) {
    final _FullScreenButton(:isFullScreen, :themeMode) = widget;
    final words = MediaPlayerWords.of(context, widget.labels);
    final name = isFullScreen ? words.exitFullScreen : words.fullScreen;
    return TapTargetRoom(
      child: IconButtonFrame(
        host: widget,
        steps: IconButtonFrame.threeSteps,
        metricsOf: IconButtonFrame.threeStepMetricsOf,
        semanticLabel: name,
        // The box keeps its drawn height, and the hit area still grows.
        tapTargetSize: TapTargetSize.hitOnly,
        look: buttonLookOf(
          StratumButtonStyle.ghost,
          StratumTheme.of(context, themeMode: themeMode),
        ),
        isShaded: false,
        content: (context, foreground, glyphSide) => Icon(
          isFullScreen
              ? PhosphorIconsRegular.cornersIn
              : PhosphorIconsRegular.cornersOut,
          size: glyphSide,
          color: foreground,
        ),
        customStyle: widget.customStyle,
        onPressed: widget.onPressed,
      ),
    );
  }
}

/// What a failed video player shows: the message, and Retry where a new try
/// can help, which takes the node of the control in play's place.
///
/// Internal: no barrel exports this file.
@internal
class VideoFailure extends StatelessWidget {
  const new({
    super.key,
    required this.controller,
    required this.labels,
    required this.failure,
    required this.textStyle,
    required this.playNode,
    this.isInBar = false,
    required this.retryThemeMode,
    required this.metrics,
  });

  // MARK: - Properties

  final MediaPlaybackController controller;
  final MediaPlayerLabels? labels;
  final MediaPlaybackFailure failure;
  final StratumVideoPlayerMetrics metrics;
  final TextStyle textStyle;
  final FocusNode playNode;

  /// Whether a bar holds this, whose whole line it takes: the message starts
  /// it, and Retry ends it.
  final bool isInBar;

  /// The theme mode of Retry, which is the app's own where null: it is the
  /// page's primary button, while the line around it stays dark.
  final ThemeMode? retryThemeMode;

  // MARK: - Build

  @override
  Widget build(BuildContext context) {
    final words = MediaPlayerWords.of(context, labels);
    final space = StratumTheme.of(context).space;
    // The message keeps the dark color its style holds.
    return GivenThemeMode(
      mode: retryThemeMode,
      child: ButtonFocusNode(
        focusNode: playNode,
        child: MediaFailureLine(
          message: words.videoUnavailable,
          messageStyle: textStyle,
          retryLabel: words.retry,
          onRetry: failure.canRetry ? controller.load : null,
          size: metrics.buttonSize,
          gap: metrics.leftControlsGap,
          // Alone, the message takes its start from the panel.
          messageStartGap: !isInBar
              ? (failure.canRetry ? 0 : null)
              : metrics.step == WidgetSize.large
              ? space.sm
              : space.xs2,
          spreads: isInBar,
        ),
      ),
    );
  }
}

/// The failure of a player with no controls, on the dark theme.
///
/// Internal: no barrel exports this file.
@internal
class VideoBareFailure extends StratumStatelessWidget {
  const new({
    super.key,
    required this.controller,
    required this.labels,
    required this.failure,
    required this.playNode,
    this.foreground,
    required this.retryThemeMode,
    required this.metrics,
  }) : super(themeMode: ThemeMode.dark);

  // MARK: - Properties

  final MediaPlaybackController controller;
  final MediaPlayerLabels? labels;
  final MediaPlaybackFailure failure;
  final StratumVideoPlayerMetrics metrics;
  final FocusNode playNode;

  /// The color of the message in place of the theme's.
  final Color? foreground;

  /// The theme mode of Retry; the app's own where null.
  final ThemeMode? retryThemeMode;

  // MARK: - Build

  @override
  Widget build(BuildContext context) => VideoFailure(
    controller: controller,
    labels: labels,
    failure: failure,
    metrics: metrics,
    retryThemeMode: retryThemeMode,
    textStyle: metrics.timeStyle
        .build(context)
        .copyWith(
          color:
              foreground ??
              StratumTheme.of(
                context,
                themeMode: themeMode,
              ).color.text.defaults.primaryOnColor,
        ),
    playNode: playNode,
  );
}
